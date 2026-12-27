"""Tells pull requests why they are not in their test-merge set.

A pull request has one comment for a set while it is left out; the comment is deleted once the pull request is in the set again.

Environment: GITHUB_REPOSITORY, GH_TOKEN, SET, and RESULT with the JSON that build_set.py puts into its `result` output.
"""

import json
import os
import subprocess
import sys

from gh import gh_api
from sets import SETS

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


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    branch = os.environ["SET"]
    result = json.loads(os.environ["RESULT"])
    # A pull request that came from another set may still have that one's comment.
    numbers = [*result["merged"], *(pr["number"] for pr in result["skipped"])]
    bodies = {(one.branch, number): None for one in SETS for number in numbers}
    bodies |= {(branch, pr["number"]): comment_body(branch, pr["sha"], pr["reason"]) for pr in result["skipped"]}
    failed = []
    for (owner, number), body in bodies.items():
        try:
            sync(repo, owner, number, body)
        except subprocess.CalledProcessError:
            failed.append(f"#{number} ({owner})")
    if failed:
        sys.exit(f"Could not update the comments of {', '.join(failed)}")


if __name__ == "__main__":
    main()
