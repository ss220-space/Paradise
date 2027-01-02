"""Tells pull requests why they are not in their test-merge set.

A pull request has one comment for a set while it is left out; the comment is deleted once the pull request is in the set again.
A build that stopped because of the ones left out publishes no set, so it deletes no comment of the others.

Environment: GITHUB_REPOSITORY, GH_TOKEN, SET, and RESULT and STOPPED with the outputs `result` and `stopped` of build_set.py.
"""

import json
import os
import subprocess
import sys

from gh import gh_api
from sets import SETS, set_of

# Anyone can copy the marker, so only comments of the workflow token's account count.
BOT = "github-actions[bot]"


def marker(branch):
    return f"<!-- ss1984-{branch} -->"


def comment_body(branch, sha, reason):
    return (
        f"{marker(branch)}\n**Этот ПР не вошёл в набор `{branch}`** (коммит `{sha[:7]}`).\n\n{reason}\n\n"
        "Комментарий исчезнет, когда ПР попадёт в набор."
    )


def own_comments(repo, branch, number):
    pages = gh_api(f"repos/{repo}/issues/{number}/comments", "--method", "GET", "--paginate", "--slurp", "-F", "per_page=100")
    return [
        comment for page in pages for comment in page
        if comment["user"] and comment["user"]["login"] == BOT and comment["body"].startswith(marker(branch))
    ]


def sync(repo, branch, number, body):
    """Makes the pull request's comment match body. None means the pull request is in the set."""
    comments = own_comments(repo, branch, number)
    if body is None:
        for comment in comments:
            gh_api(f"repos/{repo}/issues/comments/{comment['id']}", "--method", "DELETE")
    elif not comments:
        gh_api(f"repos/{repo}/issues/{number}/comments", "--method", "POST", data={"body": body})
    elif comments[0]["body"] != body:
        gh_api(f"repos/{repo}/issues/comments/{comments[0]['id']}", "--method", "PATCH", data={"body": body})


def is_in(repo, branch, number):
    """Whether the pull request still belongs to the set. Its label can change while the set is built and tested."""
    current = set_of({label["name"] for label in gh_api(f"repos/{repo}/issues/{number}/labels?per_page=100")})
    return current is not None and current.branch == branch


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    branch = os.environ["SET"]
    result = json.loads(os.environ["RESULT"])
    bodies = {} if os.environ["STOPPED"] == "true" else {number: None for number in result["merged"]}
    bodies |= {pr["number"]: comment_body(branch, pr["sha"], pr["reason"]) for pr in result["skipped"]}
    failed = []
    for number, body in bodies.items():
        try:
            if not is_in(repo, branch, number):
                continue
            # A pull request that came from another set may still have that one's comment.
            for one in SETS:
                sync(repo, one.branch, number, body if one.branch == branch else None)
        except subprocess.CalledProcessError:
            failed.append(f"#{number}")
    if failed:
        sys.exit(f"Could not update the comments of {', '.join(failed)}")


if __name__ == "__main__":
    main()
