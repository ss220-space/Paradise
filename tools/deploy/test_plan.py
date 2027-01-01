"""Self-tests of plan.py on a made-up repository."""

import base64
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import textwrap
import unittest
from pathlib import Path
from unittest import mock
from urllib.parse import unquote

import plan

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "tools/testmerge"))

import sets

REPO = "org/repo"
FORM = {
    "MAIN_BRANCH": "testmerge", "MAIN_OTHER_BRANCH": "", "MAIN_BYOND": "stable",
    "SECONDARY_BRANCH": plan.NO_DEPLOY, "SECONDARY_OTHER_BRANCH": "", "SECONDARY_BYOND": "stable",
    "RUN_CI_AGAIN": "false", "SKIP_CI_REASON": "",
}
SET, SET_TESTED, MASTER, MASTER_BELOW, FEATURE = (letter * 40 for letter in "abcde")


def commit(message="change", parents=("0" * 40,), files=("code/a.dm",)):
    return {
        "commit": {"message": message},
        "parents": [{"sha": sha} for sha in parents],
        "files": [name if isinstance(name, dict) else {"filename": name} for name in files],
    }


def production_commit(message=plan.PRODUCTION_COMMIT, line=plan.PRODUCTION_LINE, additions=1, deletions=0):
    patch = f"@@ -1,2 +1,3 @@\n{line}\n // DM Environment file"
    return commit(message, (SET_TESTED,), ({"filename": "paradise.dme", "additions": additions, "deletions": deletions, "patch": patch},))


def at(minute):
    return f"2026-12-27T10:{minute:02}:00Z"


def status(context="ss1984/testmerge-ci", state="success", creator=plan.ACTIONS_BOT_ID, minute=1, run_id=100):
    url = f"https://github.com/{REPO}/actions/runs/{run_id}" if run_id else None
    return {"context": context, "state": state, "creator": {"id": creator}, "created_at": at(minute), "target_url": url}


def dependencies(stable="516.1", beta=None):
    lines = ["export RUSTG_VERSION=7.1"]
    for slot, version in (("STABLE", stable), ("BETA", beta)):
        major, minor = version.split(".") if version else ("516", "")
        lines += [f"{'' if version else '#'}export {slot}_BYOND_{part}={number}" for part, number in (("MAJOR", major), ("MINOR", minor))]
    return "\n".join(lines) + "\n"


def beta_jobs(prefix="", **conclusions):
    """The jobs of a CI run by their last name: BETA ones pass, unless told otherwise."""
    names = {"build": "Setup build artifacts / Setup build artifact (BETA)", "station": "Station Tests / Station Test (cyberiad; BETA)"}
    jobs = [{"name": f"{prefix}Unit Tests (STABLE)", "conclusion": "success"}, {"name": f"{prefix}BETAMAX", "conclusion": "failure"}]
    return jobs + [{"name": prefix + name, "conclusion": conclusions.get(key, "success")} for key, name in names.items()]


def run(conclusion="success", event="push", minute=1, end=None, run_id=200):
    """A run that takes no time, unless it has an end. GitHub's later change of updated_at must not renew a success."""
    end = "2027" if conclusion == "success" else at(end or minute)
    return {"id": run_id, "event": event, "conclusion": conclusion, "run_started_at": at(minute), "updated_at": end}


class PlanCase(unittest.TestCase):
    def setUp(self):
        self.branches = {"testmerge": SET, "master220": MASTER, "stable": MASTER_BELOW, "my/fix": FEATURE}
        self.statuses = {SET: [status()]}
        self.runs = {MASTER_BELOW: [run()]}
        self.commits = {
            SET: production_commit(),
            MASTER: commit("Automatic changelog for PR #1 [ci skip]", (MASTER_BELOW,), ("html/changelogs/archive/2026-12.yml",)),
        }
        # The commits that have another _build_dependencies.sh, the jobs of a CI run, the Deploys of a server.
        self.dependencies = {}
        self.jobs = {}
        self.deployments = {}
        patch = mock.patch.object(plan, "gh_api", self.answer)
        patch.start()
        self.addCleanup(patch.stop)
        self.approvals = True
        patch = mock.patch.object(plan, "approvals_required", lambda repo: self.approvals)
        patch.start()
        self.addCleanup(patch.stop)
        # Why a set must be built again, by branch and commit.
        self.outdated = {("testmerge", SET): "", ("testmerge-experimental", SET): ""}
        patch = mock.patch.object(plan, "outdated", lambda repo, branch, sha: self.outdated[branch, sha])
        patch.start()
        self.addCleanup(patch.stop)

    def answer(self, path):
        prefix = f"repos/{REPO}/"
        self.assertTrue(path.startswith(prefix))
        path = path.removeprefix(prefix)
        if path.startswith("branches/"):
            name = path.removeprefix("branches/")
            self.assertNotIn("/", name)
            name = unquote(name)
            return {"name": name, "commit": {"sha": self.branches[name]}} if name in self.branches else None
        if path.startswith("contents/"):
            text = self.dependencies.get(path.removeprefix("contents/_build_dependencies.sh?ref="), dependencies())
            return None if text is None else {"content": base64.encodebytes(text.encode()).decode()}
        if path.startswith("deployments?"):
            return self.deployments.get(re.search(r"environment=(\w+)&", path)[1], [])
        if path.startswith("deployments/"):
            state = {str(d["id"]): d["state"] for each in self.deployments.values() for d in each}[path.split("/")[1]]
            return [{"state": state}] if state else []
        if found := re.fullmatch(r"actions/runs/(\d+)/jobs\?per_page=100&page=(\d+)", path):
            page = int(found[2]) * 100
            return {"jobs": self.jobs[int(found[1])][page - 100:page]} if int(found[1]) in self.jobs else None
        if path.startswith("actions/"):
            sha = path.split("head_sha=")[1].split("&")[0]
            return {"workflow_runs": self.runs.get(sha, [])}
        sha = path.split("/")[1]
        if "/statuses" in path:
            return self.statuses.get(sha, [])
        return self.commits.get(sha, commit())

    def plan(self, **changes):
        self.assertLessEqual(set(changes), set(FORM))
        return plan.make_plan(REPO, FORM | changes)

    def only(self, **changes):
        targets = self.plan(**changes)
        self.assertEqual(len(targets), 1)
        return targets[0]

    def refused(self, text, **changes):
        with self.assertRaisesRegex(plan.Refused, text):
            self.plan(**changes)

    # The branch

    def test_testmerge_by_default(self):
        target = self.only()
        self.assertEqual((target.server, target.branch, target.sha, target.ci_sha), ("main", "testmerge", SET, ""))

    def test_another_branch_replaces_the_choice(self):
        target = self.only(MAIN_OTHER_BRANCH=" my/fix ")
        self.assertEqual((target.branch, target.sha), ("my/fix", FEATURE))

    def test_another_branch_replaces_no_deploy(self):
        self.assertEqual([t.server for t in self.plan(SECONDARY_OTHER_BRANCH="my/fix")], ["main", "secondary"])

    def test_missing_branch(self):
        self.refused("no branch 'nope'", MAIN_OTHER_BRANCH="nope")

    def test_renamed_branch(self):
        with mock.patch.object(plan, "gh_api", return_value={"name": "new", "commit": {"sha": SET}}):
            self.refused("no branch 'old'", MAIN_OTHER_BRANCH="old")

    def test_each_server_gets_its_branch(self):
        targets = self.plan(SECONDARY_BRANCH="stable")
        self.assertEqual([(t.server, t.sha) for t in targets], [("main", SET), ("secondary", MASTER_BELOW)])

    def test_no_server(self):
        self.refused("No server", MAIN_BRANCH=plan.NO_DEPLOY)

    def test_one_wrong_server_stops_both(self):
        self.refused("no branch", SECONDARY_OTHER_BRANCH="nope")

    # Approvals

    def test_an_outdated_set_is_refused(self):
        self.outdated["testmerge", SET] = "#1 was taken out"
        for changes in ({}, {"SKIP_CI_REASON": "urgent"}, {"RUN_CI_AGAIN": "true"}, {"MAIN_BRANCH": "stable", "SECONDARY_BRANCH": "testmerge"}):
            with self.subTest(changes):
                self.refused("must be built again: #1 was taken out. Run the Testmerge Worker first", **changes)

    def test_the_second_set_can_be_outdated_too(self):
        self.branches["testmerge-experimental"] = SET
        self.outdated["testmerge-experimental", SET] = "#2 was taken out"
        self.refused("#2 was taken out", MAIN_BRANCH="testmerge-experimental")

    def test_a_rerun_of_a_deploy_job_alone_is_refused(self):
        form = (ROOT / ".github/workflows/deploy.yml").read_text(encoding="utf-8")
        self.assertIn("      attempt: ${{ github.run_attempt }}\n", form)
        steps = form[form.index("steps: &deploy_steps"):]
        check = steps[:steps.index("name: Mark the commit as tested")]
        self.assertRegex(check, r"if: needs\.plan\.outputs\.attempt != github\.run_attempt\n        run: \|\n.*\n          exit 1\n")

    def test_other_branches_have_no_approvals(self):
        self.outdated = {}
        self.assertEqual(self.only(MAIN_BRANCH="stable").sha, MASTER_BELOW)

    # CI

    def test_untested_testmerge_is_refused(self):
        self.statuses = {}
        self.refused("Run the Testmerge Worker")

    def test_status_of_a_user_does_not_count(self):
        self.statuses = {SET: [status(creator=1)]}
        self.refused("Run the Testmerge Worker")

    def test_other_statuses_do_not_count(self):
        self.statuses = {SET: [status(context="ss1984/testmerge/1")]}
        self.refused("Run the Testmerge Worker")

    def test_testmerge_again_without_the_production_commit(self):
        self.assertEqual(self.only(RUN_CI_AGAIN="true").ci_sha, SET_TESTED)

    def test_production_commit_with_other_changes_is_tested_itself(self):
        self.commits[SET] = commit(plan.PRODUCTION_COMMIT, (SET_TESTED,), ("paradise.dme", "code/a.dm"))
        self.assertEqual(self.only(RUN_CI_AGAIN="true").ci_sha, SET)

    def test_a_changed_production_commit_is_tested_itself(self):
        for changed in (
            production_commit(message="change"), production_commit(line="+#include x"), production_commit(line=plan.PRODUCTION_LINE + "_2"),
            production_commit(additions=2), production_commit(deletions=1),
        ):
            self.commits[SET] = changed
            self.assertEqual(self.only(RUN_CI_AGAIN="true").ci_sha, SET, changed)

    def test_a_production_commit_on_another_branch_is_tested_itself(self):
        self.commits[FEATURE] = production_commit()
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix", RUN_CI_AGAIN="true").ci_sha, FEATURE)

    def test_newest_status_counts(self):
        self.statuses = {SET: [status("ss1984/deploy-ci", "failure", minute=2), status()]}
        self.refused("failed CI")
        self.statuses = {SET: [status("ss1984/deploy-ci", minute=3), status("ss1984/deploy-ci", "failure", minute=2), status()]}
        self.assertEqual(self.only().ci_sha, "")

    def test_newest_of_a_status_and_a_run_counts(self):
        for state, conclusion, minutes, green in (
            ("success", "failure", (1, 2), False), ("success", "failure", (2, 1), True), ("success", "failure", (1, 1), False),
            ("failure", "success", (1, 2), True), ("failure", "success", (2, 1), False), ("failure", "success", (1, 1), False),
        ):
            self.statuses = {FEATURE: [status("ss1984/deploy-ci", state, minute=minutes[0])]}
            self.runs = {FEATURE: [run(conclusion, minute=minutes[1])]}
            with self.subTest(state=state, minutes=minutes):
                if green:
                    self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, "")
                else:
                    self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix")

    def test_a_failure_that_ends_after_a_green_status_counts(self):
        self.statuses = {FEATURE: [status("ss1984/deploy-ci", minute=2)]}
        self.runs = {FEATURE: [run("failure", minute=1, end=3)]}
        self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix")

    def test_a_run_that_was_green_before_a_red_status_ended_does_not_count(self):
        self.statuses = {FEATURE: [status("ss1984/deploy-ci", "failure", minute=2)]}
        self.runs = {FEATURE: [run("success", minute=1)]}
        self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix")

    def test_status_of_a_deleted_account_does_not_count(self):
        self.statuses = {SET: [status() | {"creator": None}]}
        self.refused("Run the Testmerge Worker")

    def test_green_run(self):
        self.assertEqual(self.only(MAIN_BRANCH="stable").ci_sha, "")

    def test_merge_queue_run_counts(self):
        self.runs = {FEATURE: [run(event="merge_group")]}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, "")

    def test_pull_request_run_does_not_count(self):
        self.runs = {FEATURE: [run(event="pull_request")]}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, FEATURE)

    def test_earlier_deploy_tested_it(self):
        self.statuses = {FEATURE: [status(context="ss1984/deploy-ci")]}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, "")

    def test_no_result_runs_ci(self):
        for conclusion in ("cancelled", None):
            self.runs = {FEATURE: [run(conclusion)]}
            self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, FEATURE)

    def test_red_is_refused(self):
        for conclusion in ("failure", "timed_out"):
            self.runs = {FEATURE: [run(conclusion)]}
            self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix")

    def test_newest_run_counts(self):
        self.runs = {FEATURE: [run("success", minute=1), run("failure", minute=2)]}
        self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix")
        self.runs = {FEATURE: [run("success", minute=3), run("failure", minute=2)]}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix").ci_sha, "")

    def test_changelog_commit_has_the_result_below(self):
        self.assertEqual(self.only(MAIN_BRANCH="master220").ci_sha, "")
        self.runs = {MASTER_BELOW: [run("failure")]}
        self.refused("failed CI", MAIN_BRANCH="master220")
        self.runs = {}
        self.assertEqual(self.only(MAIN_BRANCH="master220").ci_sha, MASTER)

    def test_the_second_set_is_a_set_too(self):
        self.branches["testmerge-experimental"] = SET
        form = {"MAIN_BRANCH": "testmerge-experimental"}
        self.assertEqual(self.only(**form).ci_sha, "")
        self.assertEqual(self.only(**form, RUN_CI_AGAIN="true").ci_sha, SET_TESTED)
        self.statuses = {}
        self.refused("Run the Testmerge Worker first", **form)

    def test_several_changelog_commits_in_a_row(self):
        shas = [str(number) * 40 for number in range(1, 5)]
        for sha, below in zip([MASTER, *shas], [*shas, MASTER_BELOW]):
            self.commits[sha] = commit("x [ci skip]", (below,), ("html/changelogs/a.yml",))
        self.assertEqual(self.only(MAIN_BRANCH="master220").ci_sha, "")

    def test_a_skipped_merge_or_a_cut_file_list_is_tested(self):
        for parents, count in (((MASTER_BELOW, FEATURE), 1), ((MASTER_BELOW,), plan.MAX_LISTED_FILES)):
            self.commits[MASTER] = commit("x [ci skip]", parents, ("html/changelogs/a.yml",) * count)
            self.assertEqual(self.only(MAIN_BRANCH="master220").ci_sha, MASTER, count)

    def test_other_skipped_commits_are_tested(self):
        moved = {"filename": "html/changelogs/a.dm", "previous_filename": "code/a.dm"}
        for message, files in (
            ("Automatic changelog", ("html/changelogs/a.yml",)),
            ("x [ci skip]", ("html/changelogs/a.yml", "code/a.dm")),
            ("x [ci skip]", (moved,)),
            ("x [ci skip]", ()),
        ):
            self.commits[MASTER] = commit(message, (MASTER_BELOW,), files)
            self.assertEqual(self.only(MAIN_BRANCH="master220").ci_sha, MASTER, (message, files))

    def test_a_reason_deploys_without_green_ci(self):
        for runs, note in (([], "без CI: server is down"), ([run("failure")], "CI красный: server is down")):
            self.runs = {FEATURE: runs}
            target = self.only(MAIN_OTHER_BRANCH="my/fix", SKIP_CI_REASON=" server\nis down ")
            self.assertEqual((target.ci_sha, target.note), ("", note))

    def test_a_reason_is_not_noted_on_a_green_commit(self):
        self.assertEqual(self.only(SKIP_CI_REASON="hurry").note, "CI уже был зелёным")

    def test_a_blank_reason_is_none(self):
        self.runs = {FEATURE: [run("failure")]}
        self.refused("failed CI", MAIN_OTHER_BRANCH="my/fix", SKIP_CI_REASON="  ")

    def test_again_and_without_ci_exclude_each_other(self):
        self.refused("Choose one", RUN_CI_AGAIN="true", SKIP_CI_REASON="x")

    def test_again_after_a_failure(self):
        self.runs = {FEATURE: [run("failure")]}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix", RUN_CI_AGAIN="true").ci_sha, FEATURE)

    def test_both_servers_wait_for_the_ci_of_their_commit(self):
        targets = self.plan(RUN_CI_AGAIN="true", SECONDARY_BRANCH="testmerge")
        self.assertEqual([t.ci_sha for t in targets], [SET_TESTED, SET_TESTED])
        targets = self.plan(RUN_CI_AGAIN="true", SECONDARY_BRANCH="stable")
        self.assertEqual([t.ci_sha for t in targets], [SET_TESTED, MASTER_BELOW])

    # The BYOND version

    def test_stable_by_default(self):
        self.dependencies[SET] = dependencies("516.5", "517.6")
        target = self.only()
        self.assertEqual((target.slot, target.byond), ("stable", "516.5"))

    def test_each_server_gets_its_version_of_one_commit(self):
        self.dependencies[SET] = dependencies("516.5", "517.6")
        self.jobs[100] = beta_jobs("testmerge / CI / ")
        targets = self.plan(SECONDARY_BRANCH="testmerge", SECONDARY_BYOND="beta")
        self.assertEqual([(t.sha, t.slot, t.byond) for t in targets], [(SET, "stable", "516.5"), (SET, "beta", "517.6")])

    def test_an_empty_slot_is_refused(self):
        for changes in ({}, {"SKIP_CI_REASON": "urgent"}, {"RUN_CI_AGAIN": "true"}):
            with self.subTest(changes):
                self.refused(r"Main: testmerge \(a+\) has no beta BYOND version", MAIN_BYOND="beta", **changes)
        for text in (None, "", dependencies(None), dependencies() + "export STABLE_BYOND_MINOR=2\n", dependencies().replace("=516", "=$(id)")):
            self.dependencies[SET] = text
            self.refused("has no stable BYOND version")

    def test_beta_needs_green_beta_jobs(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        for conclusion in ("failure", "cancelled", "skipped", None):
            self.jobs[100] = beta_jobs("testmerge / CI / ", station=conclusion)
            with self.subTest(conclusion):
                self.refused(rf"not green with the beta BYOND 517\.6: testmerge / CI / Station Tests / Station Test \(cyberiad; BETA\): {conclusion}\. ", MAIN_BYOND="beta")
                self.assertEqual(self.only().slot, "stable")

    def test_a_reason_replaces_green_beta_jobs(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        self.jobs[100] = beta_jobs(station="failure")
        target = self.only(MAIN_BYOND="beta", SKIP_CI_REASON="known bug")
        self.assertEqual((target.slot, target.ci_sha, target.note), ("beta", "", "CI на BETA не зелёный: known bug"))

    def test_ci_without_beta_jobs_is_refused(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        self.jobs[100] = beta_jobs()[:2]
        self.refused("CI has no BETA jobs", MAIN_BYOND="beta")
        for run_id in (None, 404):
            self.statuses = {SET: [status(run_id=run_id)]}
            self.refused("CI has no BETA jobs", MAIN_BYOND="beta")

    def test_a_job_name_gives_the_runner_no_commands(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        self.jobs[100] = [{"name": "Test (BETA ##[add-mask]e)", "conclusion": "failure"}]
        self.refused(r"Test \(BETA ## \[add-mask\]e\): failure", MAIN_BYOND="beta")

    def test_the_jobs_of_the_other_set_do_not_count(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        good, bad = beta_jobs("testmerge / CI / "), beta_jobs("testmerge-experimental / CI / ", build="failure")
        self.jobs[100] = good + bad
        self.assertEqual(self.only(MAIN_BYOND="beta").byond, "517.6")
        self.branches["testmerge-experimental"] = SET
        self.refused("testmerge-experimental / CI / .*: failure", MAIN_BRANCH="testmerge-experimental", MAIN_BYOND="beta")
        # A second set without pull requests of its own is the first one, and CI ran only there.
        own = (("Build the set", "success"), ("CI", "skipped"), ("Update the branch", "success"))
        self.jobs[100] = good + [{"name": f"testmerge-experimental / {name}", "conclusion": conclusion} for name, conclusion in own]
        self.assertEqual(self.only(MAIN_BRANCH="testmerge-experimental", MAIN_BYOND="beta").byond, "517.6")

    def test_every_page_of_jobs_is_read(self):
        self.dependencies[SET] = dependencies(beta="517.6")
        self.jobs[100] = [{"name": "x", "conclusion": "success"}] * 99 + beta_jobs(station="failure")
        self.refused("BETA.*: failure", MAIN_BYOND="beta")

    def test_the_run_that_gave_the_result_counts(self):
        self.dependencies |= {MASTER: dependencies(beta="517.6"), FEATURE: dependencies(beta="517.6")}
        # Below a changelog commit.
        self.jobs = {200: beta_jobs()}
        self.assertEqual(self.only(MAIN_BRANCH="master220", MAIN_BYOND="beta").ci_sha, "")
        self.jobs = {1: beta_jobs(build="failure"), 2: beta_jobs()}
        self.statuses[FEATURE] = [status("ss1984/deploy-ci", run_id=1)]
        self.runs[FEATURE] = [run(minute=2, run_id=2)]
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix", MAIN_BYOND="beta").ci_sha, "")
        self.runs[FEATURE] = [run(minute=0, run_id=2)]
        self.refused("not green with the beta", MAIN_OTHER_BRANCH="my/fix", MAIN_BYOND="beta")

    def test_ci_in_this_deploy_is_checked_later(self):
        self.dependencies |= {FEATURE: dependencies(beta="517.6"), SET: dependencies(beta="517.6")}
        self.assertEqual(self.only(MAIN_OTHER_BRANCH="my/fix", MAIN_BYOND="beta").ci_sha, FEATURE)
        self.assertEqual(self.only(MAIN_BYOND="beta", RUN_CI_AGAIN="true").ci_sha, SET_TESTED)

    def test_the_last_version_is_shown(self):
        def shown(*deployments, **changes):
            self.deployments = {"Main": [{"id": number, "creator": {"id": plan.ACTIONS_BOT_ID}, **d} for number, d in enumerate(deployments)]}
            return html.unescape(plan.summary(REPO, self.plan(**changes)).split("\n")[2].split(" | ")[3])

        self.dependencies = {SET: dependencies("516.5", "517.6"), "0" * 40: dependencies("516.4", "517.6")}
        self.jobs[100] = beta_jobs()
        old = {"sha": "0" * 40, "state": "success", "payload": {"branch": "x", "ci": "y"}}
        new = {"sha": SET, "state": "success", "payload": {"byond": "517.6"}}
        self.assertEqual(shown(), "516.5")
        self.assertEqual(shown(MAIN_BYOND="beta"), "517.6 (beta)")
        self.assertEqual(shown(old), "516.4 → 516.5")
        self.assertEqual(shown(new, old), "517.6 → 516.5")
        self.assertEqual(shown(new, old, MAIN_BYOND="beta"), "517.6 (beta)")
        self.assertEqual(shown({**new, "state": "failure"}, {**new, "state": None}, old, MAIN_BYOND="beta"), "516.4 → 517.6 (beta)")
        for creator in ({"id": 1}, None):
            self.assertEqual(shown({**new, "payload": "", "creator": creator}, old), "516.4 → 516.5")
        self.dependencies["0" * 40] = None
        self.assertEqual(shown(old), "516.5")

    # What the workflow reads

    def test_the_entry_in_deployments_names_the_version(self):
        self.dependencies[SET] = dependencies("516.5", "517.6")
        self.jobs[100] = beta_jobs()
        lines = plan.outputs(self.plan(SECONDARY_BRANCH="testmerge", SECONDARY_BYOND="beta")).split("\n")
        values = dict(line.split("=", 1) for line in lines)
        self.assertEqual((values["main_byond"], values["secondary_byond"]), ("stable", "beta"))
        payloads = [json.loads(values[f"{server}_payload"]) for server in plan.SERVERS]
        self.assertEqual([(p["byond"], p["release"]) for p in payloads], [("516.5", SET), ("517.6", f"{SET}-beta")])
        self.assertEqual(values["main_description"], "testmerge, CI уже был зелёным")
        self.assertEqual(values["secondary_description"], "testmerge, BYOND 517.6 beta, CI уже был зелёным")

    def test_outputs_are_one_line_each(self):
        targets = self.plan(MAIN_OTHER_BRANCH="my/fix", SKIP_CI_REASON="x\nmain_sha=1 " + "y" * 200)
        lines = plan.outputs(targets).split("\n")
        self.assertEqual([line.split("=")[0] for line in lines], ["main_sha", "main_ci_sha", "main_description", "main_payload", "main_byond"])
        self.assertEqual(len(lines[2].removeprefix("main_description=")), plan.MAX_DESCRIPTION)

    def test_a_long_branch_name_leaves_the_reason(self):
        self.branches["b" * 200] = FEATURE
        lines = plan.outputs(self.plan(MAIN_OTHER_BRANCH="b" * 200, SKIP_CI_REASON="сервер лежит")).split("\n")
        self.assertEqual(lines[2], "main_description=" + "b" * 39 + "…, без CI: сервер лежит")
        self.assertEqual(json.loads(lines[3].removeprefix("main_payload=")), {"branch": "b" * 200, "ci": "без CI: сервер лежит", "byond": "516.1", "release": FEATURE})

    def test_a_long_reason_stays_whole_in_the_payload(self):
        lines = plan.outputs(self.plan(MAIN_OTHER_BRANCH="my/fix", SKIP_CI_REASON="why " * 100)).split("\n")
        self.assertEqual(json.loads(lines[3].removeprefix("main_payload="))["ci"], "без CI: " + ("why " * 100).strip())

    def test_summary_escapes_the_form(self):
        self.branches["a|<b>"] = FEATURE
        self.deployments = {"Main": [{"id": 1, "creator": {"id": plan.ACTIONS_BOT_ID}, "sha": SET, "state": "success", "payload": {"byond": "[1](x)"}}]}
        text = plan.summary(REPO, self.plan(MAIN_OTHER_BRANCH="a|<b>", SKIP_CI_REASON="[ок_](x)"))
        self.assertIn("| &#91;1&#93;&#40;x&#41; ", text)
        self.assertIn("| a&#124;&#60;b&#62; |", text)
        self.assertIn("&#91;ок&#95;&#93;&#40;x&#41; |", text)

    def test_summary_says_that_approvals_are_off(self):
        text = "Одобрения тестмерджей выключены"
        self.assertNotIn(text, plan.summary(REPO, self.plan()))
        self.approvals = False
        self.assertIn(text, plan.summary(REPO, self.plan()))
        self.assertIn(text, plan.summary(REPO, self.plan(SECONDARY_BRANCH="stable")))
        self.assertNotIn(text, plan.summary(REPO, self.plan(MAIN_BRANCH="stable")))

    def test_an_error_leaves_no_outputs(self):
        # The servers' jobs would go on with them.
        with tempfile.TemporaryDirectory() as folder:
            files = {name: f"{folder}/{name}" for name in ("GITHUB_OUTPUT", "GITHUB_STEP_SUMMARY")}
            with (
                mock.patch.dict("os.environ", FORM | files | {"GITHUB_REPOSITORY": REPO}),
                mock.patch.object(plan, "approvals_required", side_effect=RuntimeError), self.assertRaises(RuntimeError),
            ):
                plan.main()
            self.assertEqual(list(Path(folder).iterdir()), [])

    def test_main_writes_both_files(self):
        with tempfile.TemporaryDirectory() as folder:
            files = {name: f"{folder}/{name}" for name in ("GITHUB_OUTPUT", "GITHUB_STEP_SUMMARY")}
            with mock.patch.dict("os.environ", FORM | files | {"GITHUB_REPOSITORY": REPO}):
                plan.main()
            texts = {name: Path(path).read_text(encoding="utf-8") for name, path in files.items()}
        self.assertIn(f"main_sha={SET}\n", texts["GITHUB_OUTPUT"])
        self.assertIn("| Main | testmerge |", texts["GITHUB_STEP_SUMMARY"])

    def test_error_is_one_line(self):
        with mock.patch.dict("os.environ", FORM | {"GITHUB_REPOSITORY": REPO, "MAIN_OTHER_BRANCH": "a\r\n::x::"}):
            with self.assertRaises(SystemExit) as caught:
                plan.main()
        self.assertNotRegex(str(caught.exception), "[\\r\\n]")
        self.assertTrue(str(caught.exception).startswith("::error::"))


class SetsCase(unittest.TestCase):
    def test_the_form_and_the_plan_know_every_set(self):
        branches = tuple(one.branch for one in sets.SETS)
        self.assertEqual(plan.SET_BRANCHES, branches)
        form = (ROOT / ".github/workflows/deploy.yml").read_text(encoding="utf-8")
        options = re.search(r"options: &branches \[(.+)\]", form)[1].split(", ")
        self.assertEqual(options, [*branches, "stable", "master220", plan.NO_DEPLOY])
        self.assertEqual(re.findall(r"options: (.+)\n +default: (.+)", form), [
            (f"&branches [{', '.join(options)}]", "testmerge"), (f"&byond [{plan.STABLE}, {plan.BETA}]", plan.STABLE),
            ("*branches", "testmerge"), ("*byond", plan.STABLE),
        ])


class ReachCase(unittest.TestCase):
    """The step of deploy.yml that hands a server over to a second machine. Stand-ins replace the connection and the web."""

    def setUp(self):
        form = (ROOT / ".github/workflows/deploy.yml").read_text(encoding="utf-8")
        self.jobs = dict(re.findall(r"^  (\w+):\n((?:(?:    .*)?\n)+)", form[form.index("\njobs:\n"):], re.MULTILINE))
        steps = self.jobs["main"].split("    steps: &deploy_steps\n")[1]
        self.steps = [step for step in re.split(r"^      (?=- |#)", steps, flags=re.MULTILINE) if step.startswith("- ")]
        self.script = self.script_of("id: reach")

    def script_of(self, text):
        return textwrap.dedent(next(step for step in self.steps if text in step).split("run: |\n")[1])

    def reach(self, second, answers):
        """Runs the step. Each answer is the exit code of one try to connect."""
        with tempfile.TemporaryDirectory() as folder:
            folder = Path(folder)
            (folder / "answers").write_text("".join(f"{answer}\n" for answer in answers))
            for name, text in {
                "timeout": f'echo "$*" >> {folder}/tries; code=$(head -1 {folder}/answers); sed -i 1d {folder}/answers; exit "$code"',
                "curl": "printf '192.0.2.7\\n::error::web\\n'",
            }.items():
                (folder / name).write_text(f"#!/bin/bash\n{text}\n")
                (folder / name).chmod(0o755)
            (folder / "output").touch()
            result = subprocess.run(["bash", "-e", "-c", self.script], text=True, capture_output=True, env={
                "PATH": f"{folder}:{os.environ['PATH']}", "SSH_HOST": " game.example\n", "SECOND_MACHINE": second, "GITHUB_OUTPUT": str(folder / "output"),
            })
            tries = (folder / "tries").read_text().splitlines()
            self.assertTrue(all(line == "30 bash -c exec 3<> '/dev/tcp/game.example/22'" for line in tries), tries)
            # What the web answers must not become a workflow command.
            self.assertLessEqual(len(result.stdout.splitlines()), 1, result.stdout)
            return result.returncode, (folder / "output").read_text(), len(tries), result.stdout

    def test_a_machine_that_connects_goes_on(self):
        self.assertEqual(self.reach("false", [0]), (0, "", 1, ""))
        self.assertEqual(self.reach("false", [124, 0]), (0, "", 2, ""))
        self.assertEqual(self.reach("true", [1, 0]), (0, "", 2, ""))

    def test_the_first_machine_hands_over(self):
        code, output, tries, text = self.reach("false", [124, 124])
        self.assertEqual((code, output, tries), (0, "unreachable=true\n", 2))
        self.assertRegex(text, r"^::warning::.*192\.0\.2\.7")

    def test_the_second_machine_fails(self):
        code, output, tries, text = self.reach("true", [124, 124])
        self.assertEqual((code, output, tries), (1, "", 2))
        self.assertRegex(text, r"^::error::.*192\.0\.2\.7")

    def test_nothing_is_done_on_a_machine_that_hands_over(self):
        after = self.steps[next(i for i, step in enumerate(self.steps) if "id: reach" in step) + 1:]
        conditions = [re.search(r"^        if: (.+)$", step, re.MULTILINE)[1] for step in after]
        reached = "steps.reach.outputs.unreachable == ''"
        # The last one runs only when the entry in Deployments was made.
        self.assertEqual(conditions, [
            f"{reached} && env.TESTED_SHA != ''", f"{reached} && env.TESTED_SHA != '' && env.BYOND == 'beta'",
            reached, reached, "always() && steps.deployment.outputs.id",
        ])

    def test_the_beta_jobs_of_ci_in_the_same_deploy(self):
        script = self.script_of("name: Check the BETA jobs of CI")
        jq = shutil.which("jq")
        self.assertTrue(jq)

        def check(jobs, ci_job="CI (Main)"):
            with tempfile.TemporaryDirectory() as folder:
                # gh prints what the filter gives, as jq -r does.
                Path(folder, "gh").write_text(f"#!/bin/bash\n[[ $* = 'api --paginate repos/org/repo/actions/runs/7/jobs?per_page=100 --jq '* ]] || exit 9\n{jq} -r \"${{@: -1}}\" {folder}/jobs\n")
                Path(folder, "gh").chmod(0o755)
                Path(folder, "jobs").write_text(json.dumps({"jobs": jobs}))
                env = {"PATH": f"{folder}:{os.environ['PATH']}", "GITHUB_REPOSITORY": REPO, "GITHUB_RUN_ID": "7", "CI_JOB": ci_job}
                result = subprocess.run(["bash", "-e", "-o", "pipefail", "-c", script], text=True, capture_output=True, env=env)
                self.assertEqual("::error::" in result.stdout, result.returncode == 1, result)
                self.assertNotIn("##[", result.stdout)
                return result.returncode

        main, secondary = beta_jobs("CI (Main) / "), beta_jobs("CI (Secondary) / ", build="failure")
        self.assertEqual(check(main), 0)
        self.assertEqual(check(main + secondary), 0)
        self.assertEqual(check(main + secondary, "CI (Secondary)"), 1)
        for conclusion in ("failure", "cancelled", "skipped", None):
            self.assertEqual(check(beta_jobs("CI (Main) / ", station=conclusion)), 1, conclusion)
        self.assertEqual(check([*main, {"name": "CI (Main) / Test (BETA ##[add-mask]e)", "conclusion": "success"}]), 0)
        self.assertEqual(check(main[:2]), 1)
        self.assertEqual(check([]), 1)

    def test_the_host_is_asked_for_the_chosen_version(self):
        script = self.script_of("name: Build and activate on the host")
        for slot, asked in (("stable", "deploy main abc"), ("beta", "deploy main abc beta")):
            with tempfile.TemporaryDirectory() as folder:
                Path(folder, "ssh").write_text(f'#!/bin/bash\necho "${{@: -1}}" >> {folder}/asked\n')
                Path(folder, "ssh").chmod(0o755)
                env = {"PATH": f"{folder}:{os.environ['PATH']}", "SERVER": "main", "SHA": "abc", "BYOND": slot, "SSH_HOST": "h", "SSH_USER": "u", "SSH_KEY": "k", "SSH_KNOWN_HOSTS": "n"}
                subprocess.run(["bash", "-e", "-c", script], check=True, capture_output=True, env=env)
                self.assertEqual(Path(folder, "asked").read_text().splitlines(), ["isp-lists", asked])

    def test_the_form_reaches_the_plan_and_the_plan_reaches_the_jobs(self):
        for field in FORM:
            self.assertIn(f"          {field}: ${{{{ inputs.{field.lower()} }}}}\n", self.jobs["plan"])
        for target in (plan.Target(server, "b", "s", "", "n", plan.BETA, "1.2", "") for server in plan.SERVERS):
            for name in (line.split("=")[0] for line in plan.outputs([target]).split("\n")):
                self.assertIn(f"      {name}: ${{{{ steps.plan.outputs.{name} }}}}\n", self.jobs["plan"])
        # For the jobs of the CI that ran in the same Deploy.
        self.assertRegex(self.jobs["main"], r"    permissions: &deploy_permissions\n(      .*\n)*      actions: read\n")

    def test_each_server_checks_the_ci_of_its_commit(self):
        self.assertIn("      BYOND: ${{ needs.plan.outputs.main_byond }}\n      CI_JOB: CI (Main)\n", self.jobs["main"])
        self.assertIn(
            "      BYOND: ${{ needs.plan.outputs.secondary_byond }}\n"
            "      CI_JOB: ${{ needs.plan.outputs.secondary_ci_sha == needs.plan.outputs.main_ci_sha && 'CI (Main)' || 'CI (Secondary)' }}\n",
            self.jobs["secondary"],
        )
        for server in plan.SERVERS:
            self.assertIn(f"    name: CI ({server.capitalize()})\n", self.jobs[f"ci_{server}"])

    def test_each_server_has_its_second_machine(self):
        for server in plan.SERVERS:
            with self.subTest(server):
                self.assertRegex(self.jobs[server], r"    outputs: (&reach_outputs\n      unreachable: \$\{\{ steps\.reach\.outputs\.unreachable \}\}|\*reach_outputs)\n")
                self.assertIn(f"    env: &{server}_env\n      SERVER: {server}\n", self.jobs[server])
                second = self.jobs[f"{server}_second_machine"]
                self.assertIn(f"    needs: [plan, {server}]\n    if: ${{{{ !cancelled() && needs.{server}.outputs.unreachable == 'true' }}}}\n", second)
                self.assertIn(f"    env: *{server}_env\n    steps: *deploy_steps\n", second)
        self.assertIn("SECOND_MACHINE: ${{ endsWith(github.job, '_second_machine') }}\n", self.jobs["main"])


class GhApiCase(unittest.TestCase):
    def answer(self, code, stdout="", stderr=""):
        return mock.patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], code, stdout, stderr))

    def test_only_a_missing_thing_is_none(self):
        with self.answer(1, stderr="gh: Branch not found (HTTP 404)"):
            self.assertIsNone(plan.gh_api("x"))
        with self.answer(1, stderr="gh: Server Error (HTTP 502)"), self.assertRaises(RuntimeError):
            plan.gh_api("x")
        with self.answer(0, stdout="{}"):
            self.assertEqual(plan.gh_api("x"), {})


if __name__ == "__main__":
    unittest.main()
