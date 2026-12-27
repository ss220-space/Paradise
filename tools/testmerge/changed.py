"""Tells the hourly run of the worker whether there is anything to build.

testmerge.yml keeps the key of each set it tried in an entry in the repository's Deployments.

Environment: GITHUB_REPOSITORY, GH_TOKEN, SET; GITHUB_OUTPUT is optional.
"""

import os

from build_set import collect_prs, set_key
from gh import gh_api
from sets import append_to, find_base, named


def is_done(repo, environment, key):
    """Whether the newest set has this key and needs no other try."""
    entries = gh_api(f"repos/{repo}/deployments", "--method", "GET", "-f", f"environment={environment}", "-F", "per_page=2")
    # Entries from before the keys have an empty payload.
    payloads = [entry["payload"] if isinstance(entry["payload"], dict) else {} for entry in entries]
    if not payloads or payloads[0].get("key") != key:
        return False
    # A hung download looks like a red set, so a set that was not published is tried once more.
    return payloads[0].get("published") is True or payloads[1:] != [] and payloads[1].get("key") == key


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    testmerge_set = named(os.environ["SET"])
    _, base = find_base(repo, testmerge_set.base)
    key = set_key(base, collect_prs(repo, testmerge_set))
    changed = not is_done(repo, testmerge_set.branch, key)
    print("A build is needed" if changed else "The newest set is up to date")
    append_to("GITHUB_OUTPUT", f"changed={str(changed).lower()}")


if __name__ == "__main__":
    main()
