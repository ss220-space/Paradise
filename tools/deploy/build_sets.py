"""Builds the test-merge sets that a Deploy needs: starts the Testmerge Worker and waits until they are published.

The worker is a run of its own, so the workflow that holds the key for the host gets no right to push. Does nothing when
the form doesn't ask for it, or when no server gets a set. Before the wait, the rest of the form is checked.

Environment: GITHUB_REPOSITORY, GH_TOKEN, GITHUB_REF_NAME, GITHUB_SERVER_URL, the fields of the form (those of plan.py,
BUILD_SETS, REQUIRE_ALL); GITHUB_OUTPUT and GITHUB_STEP_SUMMARY are optional.
Output: worker_run, the id of the worker's run. Deploy stops that run when it is cancelled during the wait.
"""

import os
import subprocess
import sys
import time

# plan.py makes the scripts of the worker importable.
from plan import SET_BRANCHES, Refused, append_to, as_error, chosen, make_plan

from gh import gh_api

WORKER = "testmerge.yml"
# The jobs of a set that Deploy has to wait for. The comments in the pull requests come later.
READY_JOBS = ("Update the branch", "Record the set in Deployments")
POLL_SECONDS = 15
# GitHub's API fails now and then. One bad answer must not stop a Deploy that has waited for ten minutes.
MAX_FAILED_READS = 8


def start(repo, ref, require_all):
    """Starts the worker. Returns the id of its run."""
    answer = gh_api(f"repos/{repo}/actions/workflows/{WORKER}/dispatches", "--method", "POST", data={
        "ref": ref, "inputs": {"require_all": require_all}, "return_run_details": True,
    })
    return answer["workflow_run_id"]


def published(repo, run_id, branches):
    """Whether the run has published all these sets, or None while that is not clear yet."""
    # The run comes first: a job that ends between the two answers then counts.
    ended = gh_api(f"repos/{repo}/actions/runs/{run_id}")["status"] == "completed"
    pages = gh_api(f"repos/{repo}/actions/runs/{run_id}/jobs?per_page=100", "--paginate", "--slurp")
    passed = {job["name"] for page in pages for job in page["jobs"] if job["conclusion"] == "success"}
    if all(f"{branch} / {job}" in passed for branch in branches for job in READY_JOBS):
        return True
    return False if ended else None


def wait(repo, run_id, branches):
    failed_reads = 0
    while True:
        try:
            result = published(repo, run_id, branches)
            failed_reads = 0
        except subprocess.CalledProcessError:
            result = None
            failed_reads += 1
            if failed_reads == MAX_FAILED_READS:
                raise
        if result is not None:
            return result
        time.sleep(POLL_SECONDS)


def build_sets(repo, form):
    branches = [branch for branch in SET_BRANCHES if branch in {branch for _, branch, _ in chosen(form)}]
    if form["BUILD_SETS"] != "true" or not branches:
        print("No set to build.")
        return
    make_plan(repo, form, sets_ready=False)
    run_id = start(repo, form["GITHUB_REF_NAME"], form["REQUIRE_ALL"])
    append_to("GITHUB_OUTPUT", f"worker_run={run_id}")
    url = f"{form['GITHUB_SERVER_URL']}/{repo}/actions/runs/{run_id}"
    print(f"Waiting for {', '.join(branches)}: {url}", flush=True)
    append_to("GITHUB_STEP_SUMMARY", f"Набор собирает [этот запуск Testmerge Worker]({url}). В его сводке написано, какие ПР вошли.\n")
    if not wait(repo, run_id, branches):
        raise Refused(f"The Testmerge Worker did not publish {' and '.join(branches)}, so no server was changed. The reason is in its run: {url}")


def main():
    try:
        build_sets(os.environ["GITHUB_REPOSITORY"], os.environ)
    except Refused as error:
        sys.exit(as_error(error))


if __name__ == "__main__":
    main()
