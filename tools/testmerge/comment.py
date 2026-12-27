"""Tells pull requests why they are not in the test-merge set.

A pull request has one comment while it is left out; the comment is deleted once the pull request is in the set again.

Environment: GITHUB_REPOSITORY, GH_TOKEN, and RESULT with the JSON that build_set.py puts into its `result` output.
"""

import json
import os
import subprocess
import sys

from build_set import gh_api

MARKER = "<!-- ss1984-testmerge -->"
# Anyone can copy the marker, so only comments of the workflow token's account count.
BOT = "github-actions[bot]"


def comment_body(sha, reason):
    return (
        f"{MARKER}\n**Этот ПР не вошёл в набор тестмерджей** (коммит `{sha[:7]}`).\n\n{reason}\n\n"
        "Комментарий исчезнет, когда ПР попадёт в набор."
    )


def own_comments(repo, number):
    pages = gh_api(f"repos/{repo}/issues/{number}/comments", "--method", "GET", "--paginate", "--slurp", "-F", "per_page=100")
    return [
        comment for page in pages for comment in page
        if comment["user"] and comment["user"]["login"] == BOT and comment["body"].startswith(MARKER)
    ]


def sync(repo, number, body):
    """Makes the pull request's comment match body. None means the pull request is in the set."""
    comments = own_comments(repo, number)
    if body is None:
        for comment in comments:
            gh_api(f"repos/{repo}/issues/comments/{comment['id']}", "--method", "DELETE")
    elif not comments:
        gh_api(f"repos/{repo}/issues/{number}/comments", "--method", "POST", data={"body": body})
    elif comments[0]["body"] != body:
        gh_api(f"repos/{repo}/issues/comments/{comments[0]['id']}", "--method", "PATCH", data={"body": body})


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    result = json.loads(os.environ["RESULT"])
    bodies = {number: None for number in result["merged"]}
    bodies |= {pr["number"]: comment_body(pr["sha"], pr["reason"]) for pr in result["skipped"]}
    failed = []
    for number, body in bodies.items():
        try:
            sync(repo, number, body)
        except subprocess.CalledProcessError:
            failed.append(f"#{number}")
    if failed:
        sys.exit(f"Could not update the comments of {', '.join(failed)}")


if __name__ == "__main__":
    main()
