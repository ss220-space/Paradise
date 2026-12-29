"""The test-merge sets: which label puts a pull request into which branch.

A new set also needs:
- its label in the repository, in the conditions of testmerge_approval.yml and in the exceptions of stale.yml;
- a job in testmerge.yml, after the set it is built on;
- a branch option in deploy.yml and its name in SET_BRANCHES of tools/deploy/plan.py.

Run by testmerge_set.yml to find the commit a set is built on.

Environment: GITHUB_REPOSITORY, GH_TOKEN, SET; BASE_SHA (the head that the base branch must have) and GITHUB_OUTPUT are optional.
"""

import os
import sys
from typing import NamedTuple

from gh import gh_api

# Pull requests of every set target this branch.
TARGET_BRANCH = "master220"
# The worker puts this commit on top of a set after CI, so a set built on another one starts below it.
PRODUCTION_COMMIT = "Add PARADISE_PRODUCTION_HARDWARE"


class TestmergeSet(NamedTuple):
    label: str
    # Also the name of the set and of its environment in Deployments.
    branch: str
    # The branch it is built on: TARGET_BRANCH or another set.
    base: str


# A pull request with the labels of several sets belongs to the first of them. The later ones get it through their base.
SETS = (
    TestmergeSet("Testmerge", "testmerge", TARGET_BRANCH),
    TestmergeSet("Testmerge Experimental", "testmerge-experimental", "testmerge"),
)


def named(branch):
    return next(one for one in SETS if one.branch == branch)


def set_of(labels):
    """The set of a pull request with these labels, or None."""
    return next((one for one in SETS if one.label in labels), None)


def find_base(repo, branch):
    """The head of a set's base branch, and the commit under it that the set is built on."""
    commit = gh_api(f"repos/{repo}/branches/{branch}")["commit"]
    if branch != TARGET_BRANCH and commit["commit"]["message"] == PRODUCTION_COMMIT:
        return commit["sha"], commit["parents"][0]["sha"]
    return commit["sha"], commit["sha"]


def append_to(variable, text):
    path = os.environ.get(variable)
    if path:
        with open(path, "a", encoding="utf-8") as file:
            file.write(text + "\n")


def main():
    head, sha = find_base(os.environ["GITHUB_REPOSITORY"], named(os.environ["SET"]).base)
    # A re-run of an old run has the approvals of the base that it built, and the branch may have moved since.
    if os.environ.get("BASE_SHA") not in (None, "", head):
        sys.exit("::error::The set below was built again after this run. Start a new run of the Testmerge Worker.")
    append_to("GITHUB_OUTPUT", f"head={head}\nsha={sha}")


if __name__ == "__main__":
    main()
