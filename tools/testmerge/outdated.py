"""Finds approvals that a published set doesn't have. Used by tools/deploy/plan.py."""

from functools import cache

from approval import approvals_required, approved_commits, is_withdrawn, labelled_prs
from gh import gh_api
from sets import named

ACTIONS_BOT_ID = 41898282


def recorded_approvals(repo, branch, sha):
    """The approvals a set was built with, by set and pull request, or None. testmerge_set.yml records them in Deployments."""
    for entry in gh_api(f"repos/{repo}/deployments", "--method", "GET", "-f", f"environment={branch}", "-f", f"sha={sha}"):
        # Any account with write access can create an entry.
        if entry["creator"] and entry["creator"]["id"] == ACTIONS_BOT_ID and entry["payload"]:
            return entry["payload"].get("approvals")
    return None


def changes(repo, testmerge_set, recorded, required):
    """What was approved or withdrawn in the set since the build with the recorded approvals. Without approvals, only what left the set."""
    labelled = labelled_prs(repo, testmerge_set)
    # The set has no code of the ones it skipped, so they can leave it.
    built = {int(number): approval["commit"] for number, approval in recorded.items() if approval["merged"]}
    if required and any(approval.get("unchecked") for approval in recorded.values() if approval["merged"]):
        return [f"{testmerge_set.branch} was built while approvals were off"]
    found = []
    for number in labelled if required else ():
        approved = approved_commits(repo, testmerge_set, number)
        if approved and approved[-1] != recorded.get(str(number), {}).get("commit"):
            found.append(f"#{number} was approved at {approved[-1][:7]}")
        # The label can be back without an approval. When it never left, the author pushed the approved commit away.
        elif not approved and number in built and is_withdrawn(repo, testmerge_set, number, built[number]):
            found.append(f"#{number} was taken out")
    for number in sorted(set(built) - set(labelled)):
        # A merge leaves the set's code as good as it was.
        if not gh_api(f"repos/{repo}/pulls/{number}")["merged"]:
            found.append(f"#{number} was taken out")
    return found


@cache
def outdated(repo, branch, sha):
    """Why the published set must be built again, or an empty string."""
    recorded = recorded_approvals(repo, branch, sha)
    if recorded is None:
        return "its approvals are not recorded"
    required = approvals_required(repo)
    return ", ".join(change for name, approvals in recorded.items() for change in changes(repo, named(name), approvals, required))
