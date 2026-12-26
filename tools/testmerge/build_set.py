"""Builds the test-merge set: a base branch checkout plus every pull request with the set's label.

Usage: python -P build_set.py <tree>

<tree> is a checkout of the base branch, separate from the checkout this script runs from. Merging changes files in
<tree>, so every tool the build runs (merge drivers, changelog scripts) comes from this script's own checkout: code
from a pull request must not run here.

Environment: GITHUB_REPOSITORY, GH_TOKEN, REQUIRED_LABEL, BASE_BRANCH; GITHUB_OUTPUT and GITHUB_STEP_SUMMARY are optional.
"""

import html
import json
import os
import shlex
import subprocess
import sys
from pathlib import Path
from typing import NamedTuple

TOOLS = Path(__file__).resolve().parent.parent
MERGE_DRIVERS = {"dmi": "dmi.merge_driver", "dmm": "mapmerge2.merge_driver"}
CI_CHECK_NAME = "Completion Gate"
# Kept as they are on the base branch. The workflow token can't push commits that change workflows. Changelog files are
# written only by bots, and a broken one would stop the changelog script for the whole set.
BASE_ONLY = (".github/workflows", "html/changelogs")
MAX_LISTED_CONFLICTS = 5
SYMLINK_MODE = "120000"


class PullRequest(NamedTuple):
    number: int
    title: str
    sha: str
    login: str = ""
    body: str = ""
    base: str = ""
    ci_failed: bool = False


class Skipped(NamedTuple):
    pr: PullRequest
    reason: str


def git(tree, *args, check=True, **kwargs):
    # Hooks are off because a merged pull request can change the scripts they call.
    command = ["git", "-C", str(tree), "-c", "core.hooksPath=/dev/null", *args]
    return subprocess.run(
        command, check=check, text=True, encoding="utf-8", errors="replace", stdout=subprocess.PIPE, **kwargs
    )


def gh_api(path, *args):
    result = subprocess.run(["gh", "api", *args, path], check=True, text=True, encoding="utf-8", stdout=subprocess.PIPE)
    return json.loads(result.stdout)


def ci_failed(check_runs):
    """Whether the newest finished CI run failed. A missing or unfinished run doesn't count as a failure."""
    finished = [run for run in check_runs if run["status"] == "completed"]
    if not finished:
        return False
    return max(finished, key=lambda run: run["completed_at"])["conclusion"] == "failure"


def collect_prs(repo, label):
    """Open pull requests with the label, in order of number."""
    pages = gh_api(
        f"repos/{repo}/issues", "--method", "GET", "--paginate", "--slurp",
        "-f", f"labels={label}", "-f", "state=open", "-F", "per_page=100",
    )
    numbers = sorted(issue["number"] for page in pages for issue in page if "pull_request" in issue)
    prs = []
    for number in numbers:
        data = gh_api(f"repos/{repo}/pulls/{number}")
        sha = data["head"]["sha"]
        checks = gh_api(f"repos/{repo}/commits/{sha}/check-runs", "--method", "GET", "-f", f"check_name={CI_CHECK_NAME}")
        prs.append(PullRequest(
            number=number,
            title=data["title"],
            sha=sha,
            login=data["user"]["login"],
            body=data["body"] or "",
            base=data["base"]["ref"],
            ci_failed=ci_failed(checks["check_runs"]),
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


def merge_pr(tree, base, pr):
    """Adds the pull request to the tree as one commit. Returns why it was skipped, or None."""
    git(tree, "fetch", "--quiet", "--no-tags", "origin", pr.sha)
    if git(tree, "merge-base", "HEAD", pr.sha, check=False).returncode == 1:
        return "shares no history with the base branch"
    merge = git(tree, "merge", "--squash", pr.sha, check=False)
    if merge.returncode:
        conflicts = git(tree, "-c", "core.quotePath=false", "diff", "--name-only", "--diff-filter=U").stdout.splitlines()
        git(tree, "reset", "--quiet", "--hard")
        if not conflicts:
            raise RuntimeError(f"git could not merge #{pr.number}:\n{merge.stdout}")
        listed = ", ".join(conflicts[:MAX_LISTED_CONFLICTS])
        more = len(conflicts) - MAX_LISTED_CONFLICTS
        return f"conflict in {listed}" + (f" and {more} more" if more > 0 else "")

    git(tree, "restore", f"--source={base}", "--staged", "--worktree", "--", *BASE_ONLY)
    if git(tree, "diff", "--cached", "--quiet", check=False).returncode == 0:
        git(tree, "reset", "--quiet", "--hard")
        return "changes nothing in the game"
    # The scripts that run after the merges could follow a link out of the tree.
    if any(line.split()[1] == SYMLINK_MODE for line in git(tree, "diff", "--cached", "--raw").stdout.splitlines()):
        git(tree, "reset", "--quiet", "--hard")
        return "adds a symbolic link"
    message = f"{pr.title} (#{pr.number}) [testmerge][{pr.sha[:7]}]\n"
    git(tree, "commit", "--quiet", "--no-gpg-sign", "-F", "-", input=message)
    return None


def build_set(tree, prs, base_branch):
    """Merges the pull requests into the tree one by one. Returns the merged and the skipped ones."""
    configure(tree)
    base = git(tree, "rev-parse", "HEAD").stdout.strip()
    merged, skipped = [], []
    # The log gets no titles or file names: the runner would run a workflow command inside them.
    for pr in prs:
        if pr.base != base_branch:
            reason = f"targets {pr.base}, not {base_branch}"
        elif pr.ci_failed:
            reason = "its own CI failed"
        else:
            reason = merge_pr(tree, base, pr)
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


def summary(repo, base_branch, base, sha, merged, skipped):
    def cell(text):
        return html.escape(text).replace("|", "&#124;").replace("\n", " ")

    def link(pr):
        return f'<a href="https://github.com/{repo}/pull/{pr.number}">#{pr.number}</a> {cell(pr.title)}'

    lines = [f"Set `{sha[:11]}` on `{base_branch}` `{base[:11]}`: {len(merged)} merged, {len(skipped)} skipped.", ""]
    if skipped:
        lines += ["| Skipped | Why |", "|---|---|"]
        lines += [f"| {link(pr)} | {cell(reason)} |" for pr, reason in skipped] + [""]
    if merged:
        lines += ["| Merged | Commit | Author |", "|---|---|---|"]
        lines += [f"| {link(pr)} | `{pr.sha[:7]}` | {cell(pr.login)} |" for pr in merged] + [""]
    return "\n".join(lines)


def append_to(variable, text):
    path = os.environ.get(variable)
    if path:
        with open(path, "a", encoding="utf-8") as file:
            file.write(text + "\n")


def main():
    tree = Path(sys.argv[1]).resolve()
    repo = os.environ["GITHUB_REPOSITORY"]
    base_branch = os.environ["BASE_BRANCH"]
    base = git(tree, "rev-parse", "HEAD").stdout.strip()

    prs = collect_prs(repo, os.environ["REQUIRED_LABEL"])
    merged, skipped = build_set(tree, prs, base_branch)
    add_changelogs(tree, merged)

    sha = git(tree, "rev-parse", "HEAD").stdout.strip()
    append_to("GITHUB_OUTPUT", f"sha={sha}")
    append_to("GITHUB_STEP_SUMMARY", summary(repo, base_branch, base, sha, merged, skipped))


if __name__ == "__main__":
    main()
