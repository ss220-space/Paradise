"""Keeps the approvals of the test-merge sets: a pull request is in its set at the commit an admin or maintainer approved.

An approval is a commit status made by the worker's GitHub App, so it belongs to one commit, and nobody else can make one.
Each set has its own approvals. Removing its label withdraws every approval made before that. Run by testmerge_approval.yml; see handle() for the events.

That workflow is also the switch: while it is disabled in Actions, a set takes the newest commit of every pull request with its label.

Environment: GITHUB_REPOSITORY, GITHUB_EVENT_PATH, GH_TOKEN (a token of the app).
"""

import json
import os
import subprocess

from gh import gh_api
from sets import SETS, set_of

CANDIDATE_LABEL = "Testmerge Candidate"
APP = "ss1984-testmerge"
WORKFLOW = "testmerge_approval.yml"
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


def approvals_required(repo):
    """Whether a set takes only approved commits. Any state except "disabled by hand" counts as yes."""
    return gh_api(f"repos/{repo}/actions/workflows/{WORKFLOW}")["state"] != "disabled_manually"


def status_context(testmerge_set, number):
    # The number keeps an approval out of another pull request that has the same commit.
    return f"ss1984/{testmerge_set.branch}/{number}"


def approval_text(login, time):
    return f"одобрено, {login}, {time}"


def label_events(repo, testmerge_set, number, kind):
    """Events of one kind, labeled or unlabeled, of the set's label."""
    pages = gh_api(f"repos/{repo}/issues/{number}/events", "--method", "GET", "--paginate", "--slurp", "-F", "per_page=100")
    return [event for page in pages for event in page if event["event"] == kind and event["label"]["name"] == testmerge_set.label]


def last_withdrawal(repo, testmerge_set, number):
    """Time of the newest removal of the set's label, or an empty string."""
    return max((event["created_at"] for event in label_events(repo, testmerge_set, number, "unlabeled")), default="")


def set_by_maintainer(repo, testmerge_set, number):
    """Whether an admin or maintainer was the last to set the set's label."""
    events = label_events(repo, testmerge_set, number, "labeled")
    actor = max(events, key=lambda event: (event["created_at"], event["id"]))["actor"] if events else None
    return actor is not None and is_maintainer(repo, actor["login"])


def approved_commits(repo, testmerge_set, number):
    """Commits of the pull request with a valid approval for the set, oldest first."""
    owner, name = repo.split("/")
    answer = gh_api("graphql", data={"query": APPROVALS_QUERY, "variables": {
        "owner": owner, "name": name, "number": number, "context": status_context(testmerge_set, number),
    }})
    withdrawn = last_withdrawal(repo, testmerge_set, number)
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


def labelled_prs(repo, testmerge_set):
    """Numbers of the open pull requests of the set, approved or not, in order."""
    pages = gh_api(
        f"repos/{repo}/issues", "--method", "GET", "--paginate", "--slurp",
        "-f", f"labels={testmerge_set.label}", "-f", "state=open", "-F", "per_page=100",
    )
    return sorted(
        issue["number"] for page in pages for issue in page
        if "pull_request" in issue and set_of({label["name"] for label in issue["labels"]}) == testmerge_set
    )


def is_withdrawn(repo, testmerge_set, number, sha):
    """Whether the set's label was removed after the approval of this commit, which may be gone from the pull request."""
    pages = gh_api(f"repos/{repo}/commits/{sha}/statuses", "--method", "GET", "--paginate", "--slurp", "-F", "per_page=100")
    approved = max((
        status["description"].rsplit(" ", 1)[-1] for page in pages for status in page
        if status["context"] == status_context(testmerge_set, number) and status["creator"] and status["creator"]["login"] == f"{APP}[bot]"
    ), default="")
    return approved <= last_withdrawal(repo, testmerge_set, number)


def is_maintainer(repo, login):
    return gh_api(f"repos/{repo}/collaborators/{login}/permission")["user"]["permissions"]["maintain"]


def approve(repo, testmerge_set, number, sha, login, time):
    gh_api(f"repos/{repo}/statuses/{sha}", "--method", "POST", data={
        "state": "success", "context": status_context(testmerge_set, number), "description": approval_text(login, time),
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
    """Answers the event."""
    pr = event["pull_request"]
    number, sha = pr["number"], pr["head"]["sha"]
    labels = {label["name"] for label in pr["labels"]}
    action, login = event["action"], event["sender"]["login"]
    label = event.get("label", {}).get("name")
    # A label of a later set changes nothing on a pull request that is in an earlier one.
    current = set_of(labels)

    if action in ("synchronize", "reopened"):
        # The approved commit stays in the set; the new ones wait.
        if current and sha not in approved_commits(repo, current, number):
            add_label(repo, number, CANDIDATE_LABEL)
            print(f"#{number}: new commits wait for an approval")
        return
    if action == "unlabeled" and label in {one.label for one in SETS}:
        left = set_of(labels | {label})
        if left == current or pr["state"] != "open":
            return
        # The pull request may have an older approval, or none, for the set it is in now.
        if current and sha not in approved_commits(repo, current, number):
            add_label(repo, number, CANDIDATE_LABEL)
        print(f"#{number}: left {left.branch}")
        return

    set_label = action == "labeled" and current and label == current.label
    removed_candidate = action == "unlabeled" and label == CANDIDATE_LABEL and current
    if not set_label and not removed_candidate:
        return

    if is_maintainer(repo, login):
        # Somebody else may have set the label of an earlier set a moment ago, and the job that takes it off is still
        # running. The maintainer means the set that the pull request was in before. An approval for the earlier set
        # shows that it is in that one: a new label of somebody else never has one.
        rest = set_of(labels - {current.label})
        if removed_candidate and rest and not approved_commits(repo, current, number) and not set_by_maintainer(repo, current, number):
            current = rest
        # The commit of the event: a push that came right after it is not approved.
        # Without the check, a re-run would put its old time over a newer approval.
        if sha not in approved_commits(repo, current, number):
            approve(repo, current, number, sha, login, pr["updated_at"])
        # After a push that came in between, the label stands for the new commits.
        if CANDIDATE_LABEL in labels and gh_api(f"repos/{repo}/pulls/{number}")["head"]["sha"] == sha:
            remove_label(repo, number, CANDIDATE_LABEL)
        print(f"#{number}: {sha[:7]} approved for {current.branch}")
        return
    if set_label:
        remove_label(repo, number, current.label)
    add_label(repo, number, CANDIDATE_LABEL)
    print(f"#{number}: only an admin or maintainer can approve")


def main():
    with open(os.environ["GITHUB_EVENT_PATH"], encoding="utf-8") as file:
        handle(os.environ["GITHUB_REPOSITORY"], json.load(file))


if __name__ == "__main__":
    main()
