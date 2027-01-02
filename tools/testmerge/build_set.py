"""Builds a test-merge set: a checkout of its base plus every pull request with the set's label (sets.py).

Usage: python build_set.py <tree>

<tree> is a checkout of the commit the set is built on, separate from the checkout this script runs from. Merging changes files in
<tree>, so every tool the build runs (merge drivers, changelog scripts) comes from this script's own checkout: code
from a pull request must not run here.

Environment: GITHUB_REPOSITORY, GH_TOKEN, SET, BASE_APPROVALS (the approvals output of the set below);
REQUIRE_ALL ("true" fails the build when a pull request is left out), GITHUB_OUTPUT and GITHUB_STEP_SUMMARY are optional.
"""

import html
import json
import os
import shlex
import subprocess
import sys
from pathlib import Path
from typing import NamedTuple

from approval import approvals_required, approved_commits, labelled_prs
from gh import gh_api
from sets import TARGET_BRANCH, append_to, named

TOOLS = Path(__file__).resolve().parent.parent
MERGE_DRIVERS = {"dme": "dme.merge_driver", "dmi": "dmi.merge_driver", "dmm": "mapmerge2.merge_driver"}
CI_CHECK_NAME = "Completion Gate"
# Kept as they are on the base branch. The workflow token can't push commits that change workflows. Changelog files are
# written only by bots, and a broken one would stop the changelog script for the whole set.
BASE_ONLY = (".github/workflows", "html/changelogs")
MAX_LISTED_CONFLICTS = 5
# The only reason that leaves nothing out of the game.
NO_CHANGE = "ПР не меняет игру"
# The reasons travel in an environment variable, which Linux limits to 128 KiB.
MAX_NAME_LENGTH = 200
SYMLINK_MODE = "120000"


class PullRequest(NamedTuple):
    number: int
    title: str
    sha: str
    login: str = ""
    body: str = ""
    base: str = ""
    ci_failed: bool = False
    approved: bool = False


class Skipped(NamedTuple):
    pr: PullRequest
    reason: str


def git(tree, *args, check=True, **kwargs):
    # Hooks are off because a merged pull request can change the scripts they call.
    command = ["git", "-C", str(tree), "-c", "core.hooksPath=/dev/null", *args]
    return subprocess.run(
        command, check=check, text=True, encoding="utf-8", errors="replace", stdout=subprocess.PIPE, **kwargs
    )


def ci_failed(check_runs):
    """Whether the newest finished CI run failed. A missing or unfinished run doesn't count as a failure."""
    finished = [run for run in check_runs if run["status"] == "completed"]
    if not finished:
        return False
    return max(finished, key=lambda run: run["completed_at"])["conclusion"] == "failure"


def collect_prs(repo, testmerge_set, required):
    """Open pull requests of the set, in order of number, each at its newest approved commit, or at its head when no approval is required."""
    prs = []
    for number in labelled_prs(repo, testmerge_set):
        data = gh_api(f"repos/{repo}/pulls/{number}")
        approved = approved_commits(repo, testmerge_set, number) if required else [data["head"]["sha"]]
        sha = approved[-1] if approved else data["head"]["sha"]
        checks = gh_api(f"repos/{repo}/commits/{sha}/check-runs", "--method", "GET", "-f", f"check_name={CI_CHECK_NAME}")
        prs.append(PullRequest(
            number=number,
            title=data["title"],
            sha=sha,
            login=data["user"]["login"],
            body=data["body"] or "",
            base=data["base"]["ref"],
            ci_failed=ci_failed(checks["check_runs"]),
            approved=bool(approved),
        ))
    return prs


def configure(tree):
    """Points the merge drivers named in .gitattributes at this script's checkout."""
    git(tree, "config", "user.name", "Testmerge Worker")
    git(tree, "config", "user.email", "action@github.com")
    for name, module in MERGE_DRIVERS.items():
        # -P keeps the merged tree, which is the driver's working directory, out of Python's import path.
        command = f"PYTHONPATH={shlex.quote(str(TOOLS))} {shlex.quote(sys.executable)} -P -m {module} %P %O %A %B %L"
        git(tree, "config", f"merge.{name}.driver", command)


def conflict_reason(files, testmerge_set):
    listed = ", ".join("`" + name[:MAX_NAME_LENGTH].replace("`", "'") + "`" for name in files[:MAX_LISTED_CONFLICTS])
    more = len(files) - MAX_LISTED_CONFLICTS
    listed += f" и ещё {more}" if more > 0 else ""
    base_set = "" if testmerge_set.base == TARGET_BRANCH else f" или из `{testmerge_set.base}`"
    return (
        f"Конфликт: {listed}. Обновите ветку от целевой. Если с ней конфликтов нет, "
        f"ПР конфликтует с другим ПР из `{testmerge_set.branch}`{base_set}."
    )


def merge_pr(tree, base, pr, testmerge_set):
    """Adds the pull request to the tree as one commit. Returns why it was skipped, or None."""
    git(tree, "fetch", "--quiet", "--no-tags", "origin", pr.sha)
    if git(tree, "merge-base", "HEAD", pr.sha, check=False).returncode == 1:
        return "У ветки нет общей истории с целевой веткой."
    merge = git(tree, "merge", "--squash", pr.sha, check=False)
    if merge.returncode:
        conflicts = git(tree, "-c", "core.quotePath=false", "diff", "--name-only", "--diff-filter=U").stdout.splitlines()
        git(tree, "reset", "--quiet", "--hard")
        if not conflicts:
            raise RuntimeError(f"git could not merge #{pr.number}:\n{merge.stdout}")
        return conflict_reason(conflicts, testmerge_set)

    git(tree, "restore", f"--source={base}", "--staged", "--worktree", "--", *BASE_ONLY)
    if git(tree, "diff", "--cached", "--quiet", check=False).returncode == 0:
        git(tree, "reset", "--quiet", "--hard")
        base_set = "" if testmerge_set.base == TARGET_BRANCH else f" или в `{testmerge_set.base}`"
        return f"{NO_CHANGE}: его изменения уже есть в целевой ветке{base_set} либо касаются только CI."
    # The scripts that run after the merges could follow a link out of the tree.
    if any(line.split()[1] == SYMLINK_MODE for line in git(tree, "diff", "--cached", "--raw").stdout.splitlines()):
        git(tree, "reset", "--quiet", "--hard")
        return "ПР добавляет символическую ссылку."
    message = f"{pr.title} (#{pr.number}) [testmerge][{pr.sha[:7]}]\n"
    git(tree, "commit", "--quiet", "--no-gpg-sign", "-F", "-", input=message)
    return None


def build_set(tree, prs, testmerge_set):
    """Merges the pull requests into the tree one by one. Returns the merged and the skipped ones."""
    configure(tree)
    base = git(tree, "rev-parse", "HEAD").stdout.strip()
    merged, skipped = [], []
    # The log gets no titles or file names: the runner would run a workflow command inside them.
    for pr in prs:
        if pr.base != TARGET_BRANCH:
            reason = f"ПР направлен не в `{TARGET_BRANCH}`."
        elif not pr.approved:
            reason = (
                "Ждёт одобрения. Администратор или мейнтейнер одобряет последний коммит: снимает метку "
                f"`Testmerge Candidate`, а если её нет, ставит `{testmerge_set.label}` заново."
            )
        elif pr.ci_failed:
            reason = "CI этого ПР завершился с ошибкой. Когда CI пройдёт, ПР войдёт в следующую сборку набора. Её запускает кнопка Testmerge Worker."
        else:
            reason = merge_pr(tree, base, pr, testmerge_set)
        if reason:
            print(f"#{pr.number} skipped")
            skipped.append(Skipped(pr, reason))
        else:
            print(f"#{pr.number} merged at {pr.sha[:7]}")
            merged.append(pr)
    return merged, skipped


def add_changelogs(tree, merged):
    changelogs = Path(tree) / "html" / "changelogs"
    entries = json.dumps([{"number": pr.number, "login": pr.login, "body": pr.body} for pr in merged])
    subprocess.run(
        ["node", str(TOOLS / "testmerge" / "write_changelogs.mjs"), str(changelogs)],
        check=True, text=True, encoding="utf-8", input=entries,
    )
    subprocess.run([sys.executable, "-P", str(TOOLS / "ss13_genchangelog.py"), str(changelogs)], check=True)
    git(tree, "add", "--force", "--", "html/changelogs")
    if git(tree, "diff", "--cached", "--quiet", check=False).returncode:
        git(tree, "commit", "--quiet", "--no-gpg-sign", "-m", "Automatic changelog generation for testmerge")


def summary(repo, testmerge_set, base, sha, merged, skipped, required):
    def cell(text):
        return html.escape(text).replace("|", "&#124;").replace("\n", " ")

    def link(pr):
        return f'<a href="https://github.com/{repo}/pull/{pr.number}">#{pr.number}</a> {cell(pr.title)}'

    lines = [
        f"Набор `{testmerge_set.branch}` `{sha[:11]}` на `{testmerge_set.base}` `{base[:11]}`: вошло {len(merged)}, пропущено {len(skipped)}.", "",
    ]
    if not required:
        lines += ["Одобрения выключены: у каждого ПР взят последний коммит.", ""]
    if skipped:
        lines += ["| Пропущен | Причина |", "|---|---|"]
        lines += [f"| {link(pr)} | {cell(reason)} |" for pr, reason in skipped] + [""]
    if merged:
        lines += ["| Вошёл | Коммит | Автор |", "|---|---|---|"]
        lines += [f"| {link(pr)} | `{pr.sha[:7]}` | {cell(pr.login)} |" for pr in merged] + [""]
    return "\n".join(lines)


def main():
    tree = Path(sys.argv[1]).resolve()
    repo = os.environ["GITHUB_REPOSITORY"]
    testmerge_set = named(os.environ["SET"])
    base = git(tree, "rev-parse", "HEAD").stdout.strip()

    required = approvals_required(repo)
    prs = collect_prs(repo, testmerge_set, required)
    merged, skipped = build_set(tree, prs, testmerge_set)
    if merged or testmerge_set.base == TARGET_BRANCH:
        add_changelogs(tree, merged)

    sha = git(tree, "rev-parse", "HEAD").stdout.strip()
    append_to("GITHUB_OUTPUT", f"sha={sha}")
    # Without pull requests of its own, a set on another set is that set, which is tested already.
    append_to("GITHUB_OUTPUT", f"same_as_base={str(not merged and testmerge_set.base != TARGET_BRANCH).lower()}")
    result = {
        "merged": [pr.number for pr in merged],
        "skipped": [{"number": pr.number, "sha": pr.sha, "reason": reason} for pr, reason in skipped],
    }
    append_to("GITHUB_OUTPUT", f"result={json.dumps(result)}")
    # Of this set and the sets below it. The skipped ones are here too: this build has seen their approvals.
    unchecked = {} if required else {"unchecked": True}
    approvals = json.loads(os.environ["BASE_APPROVALS"]) | {
        testmerge_set.branch: {pr.number: {"commit": pr.sha, "merged": pr in merged} | unchecked for pr in prs if pr.approved},
    }
    append_to("GITHUB_OUTPUT", f"approvals={json.dumps(approvals)}")
    left_out = ", ".join(f"#{pr.number}" for pr, reason in skipped if not reason.startswith(NO_CHANGE))
    stop = os.environ.get("REQUIRE_ALL") == "true" and left_out
    append_to("GITHUB_OUTPUT", f"stopped={str(bool(stop)).lower()}")
    append_to("GITHUB_STEP_SUMMARY", summary(repo, testmerge_set, base, sha, merged, skipped, required))
    if stop:
        sys.exit(
            f"::error::{testmerge_set.branch} is not built, because these pull requests are left out: {left_out}. The reasons are in the summary. "
            "Fix them or take their label off, or start again without \"Stop if a pull request is left out\"."
        )


if __name__ == "__main__":
    main()
