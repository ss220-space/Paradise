"""Decides what a Deploy does: which commit each server gets, and which commits CI has to test first.

A test-merge set is refused when a pull request was approved or taken out after the set was built (tools/testmerge/outdated.py).

The form names the BYOND version by its slot, stable or beta; the number is in _build_dependencies.sh of the commit. The
beta slot needs green BETA jobs, which CI itself does not wait for.

Everything is checked before anything is built, so a wrong form changes no server.

Environment: GITHUB_REPOSITORY, GH_TOKEN, the fields of the form (MAIN_BRANCH, MAIN_OTHER_BRANCH, MAIN_BYOND, the same
three for SECONDARY, RUN_CI_AGAIN, SKIP_CI_REASON); GITHUB_OUTPUT and GITHUB_STEP_SUMMARY are optional.
"""

import base64
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import NamedTuple
from urllib.parse import quote

sys.path.append(str(Path(__file__).resolve().parent.parent / "testmerge"))

from approval import approvals_required
from outdated import outdated

SERVERS = ("main", "secondary")
NO_DEPLOY = "no deploy"
STABLE, BETA = "stable", "beta"
# Only the Testmerge Worker fills these branches, and it tests a set before the branch moves.
SET_BRANCHES = ("testmerge", "testmerge-experimental")
# The worker puts this commit on top of a tested set. With it the server loads a library that crashes on GitHub's runners.
PRODUCTION_COMMIT = "Add PARADISE_PRODUCTION_HARDWARE"
PRODUCTION_LINE = "+#define PARADISE_PRODUCTION_HARDWARE"
# Made by the worker and by deploy.yml after CI passed.
CI_STATUSES = ("ss1984/testmerge-ci", "ss1984/deploy-ci")
ACTIONS_BOT_ID = 41898282
CHANGELOGS = "html/changelogs/"
MAX_CHANGELOG_COMMITS = 20
# A run of CI has about 20 jobs, and one of the Testmerge Worker about 50.
MAX_JOB_PAGES = 5
# GitHub lists this many files of a commit at once, and the rest on more pages.
MAX_LISTED_FILES = 300
MAX_DESCRIPTION = 140
# A longer name would push the note about CI out of the description.
MAX_BRANCH_IN_DESCRIPTION = 40


class Refused(Exception):
    """The form asks for something that is not allowed. The message goes to the admin."""


class Target(NamedTuple):
    server: str
    branch: str
    sha: str
    # The commit CI has to test first, or an empty string.
    ci_sha: str
    note: str
    # stable or beta, and the version it stands for in this commit.
    slot: str
    byond: str
    # The version of the last successful Deploy, or an empty string.
    last_byond: str


def gh_api(path):
    """The parsed answer of a GET, or None when there is no such thing."""
    result = subprocess.run(["gh", "api", path], text=True, encoding="utf-8", capture_output=True)
    if result.returncode:
        if "(HTTP 404)" in result.stderr:
            return None
        raise RuntimeError(f"GitHub API, {path}: {result.stderr.strip()}")
    return json.loads(result.stdout)


def branch_head(repo, branch):
    data = gh_api(f"repos/{repo}/branches/{quote(branch, safe='')}")
    # GitHub answers for the new name of a renamed branch.
    if data is None or data["name"] != branch:
        raise Refused(f"There is no branch {branch!r} in {repo}.")
    return data["commit"]["sha"]


def byond_version(repo, sha, slot):
    """The BYOND version in the commit's slot, or None when the slot is empty."""
    file = gh_api(f"repos/{repo}/contents/_build_dependencies.sh?ref={sha}")
    text = base64.b64decode(file["content"]).decode(errors="replace") if file else ""
    parts = [re.findall(rf"^export {slot.upper()}_BYOND_{part}=([0-9]+)$", text, re.MULTILINE) for part in ("MAJOR", "MINOR")]
    return ".".join(part[0] for part in parts) if all(len(part) == 1 for part in parts) else None


def last_byond(repo, server):
    """The version that the last successful Deploy gave the server, or an empty string."""
    for deployment in gh_api(f"repos/{repo}/deployments?environment={server.capitalize()}&per_page=10"):
        # Any account with write access can create an entry.
        if not deployment["creator"] or deployment["creator"]["id"] != ACTIONS_BOT_ID:
            continue
        statuses = gh_api(f"repos/{repo}/deployments/{deployment['id']}/statuses?per_page=1")
        if statuses and statuses[0]["state"] == "success":
            # Before the form had the field, every server got the stable version.
            return deployment["payload"].get("byond") or byond_version(repo, deployment["sha"], STABLE) or ""
    return ""


def failed_beta_jobs(repo, branch, run_id):
    """What is wrong with the BETA jobs of a CI run, or an empty string. They can fail in a run that passed.

    When one Deploy tested two commits, a red BETA job of either counts for both: the run does not tell which is whose.
    """
    jobs = []
    for page in range(1, MAX_JOB_PAGES + 1):
        found = (gh_api(f"repos/{repo}/actions/runs/{run_id}/jobs?per_page=100&page={page}") or {"jobs": []})["jobs"] if run_id else []
        jobs += found
        if len(found) < 100:
            break
    # One run of the Testmerge Worker tests both sets, and the names of its jobs start with the set. A second set that is
    # the same commit as the first has no CI of its own.
    jobs = [job for job in jobs if job["name"].startswith(f"{branch} / CI / ")] or jobs
    jobs = [job for job in jobs if re.search(r"\bBETA\b", job["name"])]
    if not jobs:
        return "CI has no BETA jobs"
    # A commit can choose a part of the names, and the runner obeys "##[command]" anywhere in a line.
    return ", ".join(f"{job['name']}: {job['conclusion']}" for job in jobs if job["conclusion"] != "success").replace("##[", "## [")


def ci_result(repo, sha):
    """The newest result of CI on exactly this commit: whether it passed and the run's id. None when it never finished."""
    results = [
        (status["created_at"], status["state"] == "success", (re.findall(r"/actions/runs/([0-9]+)", status["target_url"] or "") or [""])[0])
        for status in gh_api(f"repos/{repo}/commits/{sha}/statuses?per_page=100")
        # Any account with write access can create a status.
        if status["context"] in CI_STATUSES and status["creator"] and status["creator"]["id"] == ACTIONS_BOT_ID
    ]
    results += [
        # A run has no time of its end: GitHub changes updated_at again about three months later. So a success counts
        # from the start and a failure from updated_at: when it is not clear which came last, the failure wins.
        (run["run_started_at"], True, str(run["id"])) if run["conclusion"] == "success" else (run["updated_at"], False, str(run["id"]))
        for run in gh_api(f"repos/{repo}/actions/workflows/ci_suite.yml/runs?head_sha={sha}&per_page=100")["workflow_runs"]
        # A pull request's run tests a merge with the base branch, not the commit itself.
        if run["event"] in ("push", "merge_group") and run["conclusion"] in ("success", "failure", "timed_out")
    ]
    # Of two results from the same second, the failure counts.
    return max(results, key=lambda result: (result[0], not result[1]))[1:] if results else None


def result_before_changelogs(repo, sha):
    """Like ci_result(), but the bot's changelog commits, which CI skips, have the result of the commit below them."""
    for _ in range(MAX_CHANGELOG_COMMITS):
        result = ci_result(repo, sha)
        if result is not None:
            return result
        commit = gh_api(f"repos/{repo}/commits/{sha}")
        files = commit["files"]
        if "[ci skip]" not in commit["commit"]["message"] or len(commit["parents"]) != 1 or not 0 < len(files) < MAX_LISTED_FILES:
            return None
        if not all(name.startswith(CHANGELOGS) for file in files for name in (file["filename"], file.get("previous_filename", CHANGELOGS))):
            return None
        sha = commit["parents"][0]["sha"]
    return None


def commit_to_test(repo, branch, sha):
    """The commit itself, or the one below when the worker only added the production line."""
    if branch not in SET_BRANCHES:
        return sha
    commit = gh_api(f"repos/{repo}/commits/{sha}")
    if commit["commit"]["message"] != PRODUCTION_COMMIT or [file["filename"] for file in commit["files"]] != ["paradise.dme"]:
        return sha
    file = commit["files"][0]
    if (file["additions"], file["deletions"]) != (1, 0) or PRODUCTION_LINE not in file["patch"].splitlines():
        return sha
    return commit["parents"][0]["sha"]


def plan_server(repo, server, branch, slot, run_again, skip_reason):
    sha = branch_head(repo, branch)
    where = f"{server.capitalize()}: {branch} ({sha[:11]})"
    if branch in SET_BRANCHES:
        reason = outdated(repo, branch, sha)
        if reason:
            raise Refused(f"{where} must be built again: {reason}. Run the Testmerge Worker first, or wait if it is running.")
    byond = byond_version(repo, sha, slot)
    if not byond:
        raise Refused(f"{where} has no {slot} BYOND version in _build_dependencies.sh.")

    def target(ci_sha, note):
        return Target(server, branch, sha, ci_sha, note, slot, byond, last_byond(repo, server))

    if run_again:
        return target(commit_to_test(repo, branch, sha), "CI запущен заново")
    passed, run_id = result_before_changelogs(repo, sha) or (None, "")
    if passed:
        failed = failed_beta_jobs(repo, branch, run_id) if slot == BETA else ""
        if not failed:
            return target("", "CI уже был зелёным")
        if skip_reason:
            return target("", f"CI на BETA не зелёный: {skip_reason}")
        raise Refused(f"{where} is not green with the beta BYOND {byond}: {failed}. Choose stable, or run CI again if the failure was random.")
    if skip_reason:
        return target("", f"{'CI красный' if passed is False else 'без CI'}: {skip_reason}")
    if passed is False:
        raise Refused(f"{where} failed CI. Fix the branch, or run CI again if the failure was random.")
    if branch in SET_BRANCHES:
        raise Refused(f"{where} was not tested. Run the Testmerge Worker first.")
    return target(sha, "CI запущен в этом Deploy")


def chosen(form):
    """The servers that get a build: the server, its branch and its BYOND slot."""
    for server in SERVERS:
        field = server.upper()
        branch = form[f"{field}_OTHER_BRANCH"].strip() or form[f"{field}_BRANCH"]
        if branch != NO_DEPLOY:
            yield server, branch, form[f"{field}_BYOND"]


def make_plan(repo, form, sets_ready=True):
    """What each server gets. Before the sets are built, sets_ready=False checks only the rest of the form."""
    run_again = form["RUN_CI_AGAIN"] == "true"
    skip_reason = " ".join(form["SKIP_CI_REASON"].split())
    if run_again and skip_reason:
        raise Refused("Choose one: run CI again, or deploy without it.")
    servers = list(chosen(form))
    if not servers:
        raise Refused("No server is chosen.")
    return [
        plan_server(repo, server, branch, slot, run_again, skip_reason)
        for server, branch, slot in servers if sets_ready or branch not in SET_BRANCHES
    ]


def shorten(text, length):
    return text if len(text) <= length else text[:length - 1] + "…"


def outputs(targets):
    lines = []
    for target in targets:
        beta = f"BYOND {target.byond} beta, " if target.slot == BETA else ""
        description = shorten(f"{shorten(target.branch, MAX_BRANCH_IN_DESCRIPTION)}, {beta}{target.note}", MAX_DESCRIPTION)
        # The release's name on the host: a rollback there shows only when somebody compares it with this one.
        release = target.sha + ("-beta" if target.slot == BETA else "")
        payload = {"branch": target.branch, "ci": target.note, "byond": target.byond, "release": release}
        lines += [
            f"{target.server}_sha={target.sha}",
            f"{target.server}_ci_sha={target.ci_sha}",
            f"{target.server}_description={description}",
            f"{target.server}_payload={json.dumps(payload, ensure_ascii=False)}",
            f"{target.server}_byond={target.slot}",
        ]
    return "\n".join(lines)


def summary(repo, targets):
    def cell(text):
        # Every punctuation mark: the text must not become a link, an image or a new cell.
        return re.sub(r"[^\w\s]|_", lambda mark: f"&#{ord(mark[0])};", text)

    lines = ["| Сервер | Ветка | Коммит | BYOND | CI |", "|---|---|---|---|---|"]
    for target in targets:
        commit = f'<a href="https://github.com/{repo}/commit/{target.sha}">{target.sha[:11]}</a>'
        byond = target.byond + (" (beta)" if target.slot == BETA else "")
        if target.last_byond not in ("", target.byond):
            byond = f"{target.last_byond} → {byond}"
        lines.append(f"| {target.server.capitalize()} | {cell(target.branch)} | {commit} | {cell(byond)} | {cell(target.note)} |")
    if any(target.branch in SET_BRANCHES for target in targets) and not approvals_required(repo):
        lines += ["", "**Одобрения тестмерджей выключены:** в наборе могут быть коммиты, которые никто не смотрел."]
    return "\n".join(lines) + "\n\nСервер перейдёт на новую сборку со следующего раунда."


def append_to(variable, text):
    path = os.environ.get(variable)
    if path:
        with open(path, "a", encoding="utf-8") as file:
            file.write(text + "\n")


def as_error(error):
    """A workflow command that shows the error."""
    # The text holds a branch name from the form: one line, so it can't start another workflow command.
    text = str(error).replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
    return f"::error::{text}"


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    try:
        targets = make_plan(repo, os.environ)
        text = summary(repo, targets)
    except Refused as error:
        sys.exit(as_error(error))
    # Last: the servers' jobs go by the outputs alone, also when this job fails after them.
    append_to("GITHUB_STEP_SUMMARY", text)
    append_to("GITHUB_OUTPUT", outputs(targets))


if __name__ == "__main__":
    main()
