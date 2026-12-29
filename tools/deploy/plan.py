"""Decides what a Deploy does: which commit each server gets, and which commits CI has to test first.

A test-merge set is refused when a pull request was approved or taken out after the set was built.

Everything is checked before anything is built, so a wrong form changes no server.

Environment: GITHUB_REPOSITORY, GH_TOKEN, the fields of the form (MAIN_BRANCH, MAIN_OTHER_BRANCH, the same two for
SECONDARY, RUN_CI_AGAIN, SKIP_CI_REASON); GITHUB_OUTPUT and GITHUB_STEP_SUMMARY are optional.
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import NamedTuple
from urllib.parse import quote

sys.path.append(str(Path(__file__).resolve().parent.parent / "testmerge"))

from outdated import outdated

SERVERS = ("main", "secondary")
NO_DEPLOY = "no deploy"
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


def ci_result(repo, sha):
    """The newest result of CI on exactly this commit: True, False, or None when it never finished."""
    results = [
        (status["created_at"], status["state"] == "success")
        for status in gh_api(f"repos/{repo}/commits/{sha}/statuses?per_page=100")
        # Any account with write access can create a status.
        if status["context"] in CI_STATUSES and status["creator"] and status["creator"]["id"] == ACTIONS_BOT_ID
    ]
    results += [
        # A run has no time of its end: GitHub changes updated_at again about three months later. So a success counts
        # from the start and a failure from updated_at: when it is not clear which came last, the failure wins.
        (run["run_started_at"], True) if run["conclusion"] == "success" else (run["updated_at"], False)
        for run in gh_api(f"repos/{repo}/actions/workflows/ci_suite.yml/runs?head_sha={sha}&per_page=100")["workflow_runs"]
        # A pull request's run tests a merge with the base branch, not the commit itself.
        if run["event"] in ("push", "merge_group") and run["conclusion"] in ("success", "failure", "timed_out")
    ]
    # Of two results from the same second, the failure counts.
    return max(results, key=lambda result: (result[0], not result[1]))[1] if results else None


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


def plan_server(repo, server, branch, run_again, skip_reason):
    sha = branch_head(repo, branch)
    where = f"{server.capitalize()}: {branch} ({sha[:11]})"
    if branch in SET_BRANCHES:
        reason = outdated(repo, branch, sha)
        if reason:
            raise Refused(f"{where} must be built again: {reason}. Run the Testmerge Worker first, or wait if it is running.")
    if run_again:
        return Target(server, branch, sha, commit_to_test(repo, branch, sha), "CI запущен заново")
    result = result_before_changelogs(repo, sha)
    if result:
        return Target(server, branch, sha, "", "CI уже был зелёным")
    if skip_reason:
        return Target(server, branch, sha, "", f"{'CI красный' if result is False else 'без CI'}: {skip_reason}")
    if result is False:
        raise Refused(f"{where} failed CI. Fix the branch, or run CI again if the failure was random.")
    if branch in SET_BRANCHES:
        raise Refused(f"{where} was not tested. Run the Testmerge Worker first.")
    return Target(server, branch, sha, sha, "CI запущен в этом Deploy")


def make_plan(repo, form):
    run_again = form["RUN_CI_AGAIN"] == "true"
    skip_reason = " ".join(form["SKIP_CI_REASON"].split())
    if run_again and skip_reason:
        raise Refused("Choose one: run CI again, or deploy without it.")
    targets = []
    for server in SERVERS:
        field = server.upper()
        branch = form[f"{field}_OTHER_BRANCH"].strip() or form[f"{field}_BRANCH"]
        if branch != NO_DEPLOY:
            targets.append(plan_server(repo, server, branch, run_again, skip_reason))
    if not targets:
        raise Refused("No server is chosen.")
    return targets


def shorten(text, length):
    return text if len(text) <= length else text[:length - 1] + "…"


def outputs(targets):
    lines = []
    for target in targets:
        description = shorten(f"{shorten(target.branch, MAX_BRANCH_IN_DESCRIPTION)}, {target.note}", MAX_DESCRIPTION)
        lines += [
            f"{target.server}_sha={target.sha}",
            f"{target.server}_ci_sha={target.ci_sha}",
            f"{target.server}_description={description}",
            f"{target.server}_payload={json.dumps({'branch': target.branch, 'ci': target.note}, ensure_ascii=False)}",
        ]
    return "\n".join(lines)


def summary(repo, targets):
    def cell(text):
        # Every punctuation mark: the text must not become a link, an image or a new cell.
        return re.sub(r"[^\w\s]|_", lambda mark: f"&#{ord(mark[0])};", text)

    lines = ["| Сервер | Ветка | Коммит | CI |", "|---|---|---|---|"]
    for target in targets:
        commit = f'<a href="https://github.com/{repo}/commit/{target.sha}">{target.sha[:11]}</a>'
        lines.append(f"| {target.server.capitalize()} | {cell(target.branch)} | {commit} | {cell(target.note)} |")
    return "\n".join(lines) + "\n\nСервер перейдёт на новую сборку со следующего раунда."


def append_to(variable, text):
    path = os.environ.get(variable)
    if path:
        with open(path, "a", encoding="utf-8") as file:
            file.write(text + "\n")


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    try:
        targets = make_plan(repo, os.environ)
    except Refused as error:
        # The text holds a branch name from the form: one line, so it can't start another workflow command.
        text = str(error).replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
        sys.exit(f"::error::{text}")
    append_to("GITHUB_OUTPUT", outputs(targets))
    append_to("GITHUB_STEP_SUMMARY", summary(repo, targets))


if __name__ == "__main__":
    main()
