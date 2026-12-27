"""Keeps the approvals of the test-merge set: a pull request is in the set at the commit an admin or maintainer approved.

An approval is a commit status made by the worker's GitHub App, so it belongs to one commit, and nobody else can make one.
Removing the label withdraws every approval made before that. Run by testmerge_approval.yml; see handle() for the events.

Environment: GITHUB_REPOSITORY, GITHUB_EVENT_PATH, GH_TOKEN (a token of the app); GITHUB_OUTPUT is optional.
"""

import json
import os
import subprocess

from gh import gh_api

LABEL = "Testmerge"
CANDIDATE_LABEL = "Testmerge Candidate"
APP = "ss1984-testmerge"
# Only the newest commits are searched for an approval.
APPROVALS_QUERY = """
query($owner: String!, $name: String!, $number: Int!, $context: String!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      commits(last: 100) {
        nodes { commit { oid status { context(name: $context) { state description creator { __typename login } } } } }
      }
    }
  }
}
"""


def status_context(number):
    # The number keeps an approval out of another pull request that has the same commit.
    return f"ss1984/testmerge/{number}"


def approval_text(login, time):
    return f"одобрено, {login}, {time}"


def last_withdrawal(repo, number):
    """Time of the newest removal of the label, or an empty string."""
    pages = gh_api(f"repos/{repo}/issues/{number}/events", "--method", "GET", "--paginate", "--slurp", "-F", "per_page=100")
    return max((
        event["created_at"] for page in pages for event in page
        if event["event"] == "unlabeled" and event["label"]["name"] == LABEL
    ), default="")


def approved_commits(repo, number):
    """Commits of the pull request with a valid approval, oldest first."""
    owner, name = repo.split("/")
    answer = gh_api("graphql", data={"query": APPROVALS_QUERY, "variables": {
        "owner": owner, "name": name, "number": number, "context": status_context(number),
    }})
    withdrawn = last_withdrawal(repo, number)
    approved = []
    for node in answer["data"]["repository"]["pullRequest"]["commits"]["nodes"]:
        status = (node["commit"]["status"] or {}).get("context")
        # A user can't be a Bot, whatever the login.
        if not status or status["state"] != "SUCCESS" or status["creator"] != {"__typename": "Bot", "login": APP}:
            continue
        # The time of the event, not of the status: a re-run or a late run must not renew a withdrawn approval.
        if status["description"].rsplit(" ", 1)[-1] > withdrawn:
            approved.append(node["commit"]["oid"])
    return approved


def is_maintainer(repo, login):
    return gh_api(f"repos/{repo}/collaborators/{login}/permission")["user"]["permissions"]["maintain"]


def approve(repo, number, sha, login, time):
    gh_api(f"repos/{repo}/statuses/{sha}", "--method", "POST", data={
        "state": "success", "context": status_context(number), "description": approval_text(login, time),
    })


def add_label(repo, number, label):
    gh_api(f"repos/{repo}/issues/{number}/labels", "--method", "POST", data={"labels": [label]})


def remove_label(repo, number, label):
    """Removes the label. Somebody else may have removed it already."""
    try:
        gh_api(f"repos/{repo}/issues/{number}/labels/{label.replace(' ', '%20')}", "--method", "DELETE")
    except subprocess.CalledProcessError:
        labels = gh_api(f"repos/{repo}/issues/{number}/labels")
        if any(entry["name"] == label for entry in labels):
            raise


def handle(repo, event):
    """Answers the event. Returns whether the set changes."""
    pr = event["pull_request"]
    number, sha = pr["number"], pr["head"]["sha"]
    labels = {label["name"] for label in pr["labels"]}
    action, login = event["action"], event["sender"]["login"]
    label = event.get("label", {}).get("name")

    if action in ("synchronize", "reopened"):
        # The approved commit stays in the set; the new ones wait.
        if LABEL in labels and sha not in approved_commits(repo, number):
            add_label(repo, number, CANDIDATE_LABEL)
            print(f"#{number}: new commits wait for an approval")
        return False
    if action == "unlabeled" and label == LABEL:
        print(f"#{number}: left the set")
        return pr["state"] == "open"

    set_testmerge = action == "labeled" and label == LABEL and LABEL in labels
    removed_candidate = action == "unlabeled" and label == CANDIDATE_LABEL and LABEL in labels
    if not set_testmerge and not removed_candidate:
        return False

    if is_maintainer(repo, login):
        # The commit of the event: a push that came right after it is not approved.
        # Without the check, a re-run would put its old time over a newer approval.
        if sha not in approved_commits(repo, number):
            approve(repo, number, sha, login, pr["updated_at"])
        # After a push that came in between, the label stands for the new commits.
        if CANDIDATE_LABEL in labels and gh_api(f"repos/{repo}/pulls/{number}")["head"]["sha"] == sha:
            remove_label(repo, number, CANDIDATE_LABEL)
        print(f"#{number}: {sha[:7]} approved")
        # Also when the approval was there: the run that stored it may have failed after that.
        return pr["state"] == "open"
    if set_testmerge:
        remove_label(repo, number, LABEL)
    add_label(repo, number, CANDIDATE_LABEL)
    print(f"#{number}: only an admin or maintainer can approve")
    return False


def main():
    with open(os.environ["GITHUB_EVENT_PATH"], encoding="utf-8") as file:
        changed = handle(os.environ["GITHUB_REPOSITORY"], json.load(file))
    if "GITHUB_OUTPUT" in os.environ:
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as file:
            file.write(f"changed={str(changed).lower()}\n")


if __name__ == "__main__":
    main()
