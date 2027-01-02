"""Self-tests of build_sets.py."""

import os
import re
import subprocess
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest import mock

import yaml

import build_sets
import plan

WORKFLOWS = Path(__file__).resolve().parents[2] / ".github/workflows"
REPO = "org/repo"
RUN = f"repos/{REPO}/actions/runs/77"
FORM = {
    "MAIN_BRANCH": "testmerge", "MAIN_OTHER_BRANCH": "", "MAIN_BYOND": "stable",
    "SECONDARY_BRANCH": "testmerge", "SECONDARY_OTHER_BRANCH": "", "SECONDARY_BYOND": "stable",
    "RUN_CI_AGAIN": "false", "SKIP_CI_REASON": "", "BUILD_SETS": "true", "REQUIRE_ALL": "true",
    "GITHUB_REF_NAME": "master220", "GITHUB_SERVER_URL": "https://github.com",
}


def jobs(branch, **conclusions):
    names = {"publish": "Update the branch", "record": "Record the set in Deployments", "comment": "Comment on skipped pull requests"}
    return [{"name": f"{branch} / {name}", "conclusion": conclusions.get(key, "success")} for key, name in names.items()]


class BuildSetsTest(unittest.TestCase):
    def setUp(self):
        # What GitHub answers at each look: the status of the run and its jobs, or None for an error.
        self.looks = []
        self.started = []
        self.slept = 0
        for target, name, stub in (
            (build_sets, "gh_api", self.gh_api), (build_sets.time, "sleep", self.sleep), (plan, "gh_api", self.plan_api),
        ):
            patch = mock.patch.object(target, name, stub)
            patch.start()
            self.addCleanup(patch.stop)

    def gh_api(self, path, *args, data=None):
        if path.endswith("/dispatches"):
            self.assertEqual((path, args), (f"repos/{REPO}/actions/workflows/testmerge.yml/dispatches", ("--method", "POST")))
            self.started.append(data)
            return {"workflow_run_id": 77}
        look = self.looks[0]
        if callable(look):
            return look(path)
        if look is None:
            raise subprocess.CalledProcessError(1, "gh")
        if path == RUN:
            return {"status": look[0]}
        self.assertEqual((path, args), (f"{RUN}/jobs?per_page=100", ("--paginate", "--slurp")))
        # On two pages.
        return [{"jobs": look[1][:1]}, {"jobs": look[1][1:]}]

    def sleep(self, seconds):
        self.slept += 1
        self.looks.pop(0)

    def plan_api(self, path):
        """Knows one branch, my/fix, with green CI."""
        if "/branches/" in path:
            return {"name": "my/fix", "commit": {"sha": "f" * 40}} if path.endswith("my%2Ffix") else None
        if "/contents/" in path:
            return {"content": "ZXhwb3J0IFNUQUJMRV9CWU9ORF9NQUpPUj01MTYKZXhwb3J0IFNUQUJMRV9CWU9ORF9NSU5PUj0xCg=="}
        if "/workflows/" in path:
            return {"workflow_runs": [{"id": 1, "event": "push", "conclusion": "success", "run_started_at": "2027", "updated_at": "2027"}]}
        return []

    def run_it(self, **changes):
        self.assertLessEqual(set(changes), set(FORM))
        with redirect_stdout(StringIO()):
            build_sets.build_sets(REPO, FORM | changes)

    def test_waits_until_the_set_is_published_and_recorded(self):
        self.looks = [
            ("queued", []), ("in_progress", jobs("testmerge", publish=None, record=None)),
            ("in_progress", jobs("testmerge", record=None)), ("in_progress", jobs("testmerge", comment=None)),
        ]
        self.run_it()
        self.assertEqual(self.slept, 3)
        self.assertEqual(self.started, [{"ref": "master220", "inputs": {"require_all": "true"}, "return_run_details": True}])

    def test_the_second_set_is_waited_for_only_when_a_server_gets_it(self):
        first = jobs("testmerge")
        self.looks = [("in_progress", first), ("completed", first + jobs("testmerge-experimental"))]
        self.run_it()
        self.assertEqual(self.slept, 0)
        self.run_it(SECONDARY_BRANCH="testmerge-experimental")
        self.assertEqual(self.slept, 1)

    def test_a_set_of_another_branch_field(self):
        self.looks = [("completed", jobs("testmerge"))]
        self.run_it(MAIN_BRANCH="no deploy", MAIN_OTHER_BRANCH=" testmerge ", SECONDARY_BRANCH="no deploy")
        self.assertEqual(len(self.started), 1)

    def test_a_run_without_the_set_stops_the_deploy(self):
        failed = jobs("testmerge", publish="skipped", record="skipped", comment="success")
        for ended in ([], failed, jobs("testmerge", publish="failure"), jobs("testmerge", record="failure"), jobs("testmerge-experimental")):
            with self.subTest(ended):
                self.looks = [("completed", ended)]
                with self.assertRaisesRegex(plan.Refused, "did not publish testmerge, .*https://github.com/org/repo/actions/runs/77"):
                    self.run_it()

    def test_the_first_set_alone_is_not_enough_for_both(self):
        self.looks = [("completed", jobs("testmerge"))]
        with self.assertRaisesRegex(plan.Refused, "testmerge and testmerge-experimental"):
            self.run_it(SECONDARY_BRANCH="testmerge-experimental")

    def test_the_option_of_the_worker_is_passed_on(self):
        self.looks = [("completed", jobs("testmerge"))]
        self.run_it(REQUIRE_ALL="false")
        self.assertEqual(self.started[0]["inputs"], {"require_all": "false"})

    def test_starts_nothing_when_there_is_nothing_to_build(self):
        for changes in (
            {"BUILD_SETS": "false"}, {"MAIN_BRANCH": "stable", "SECONDARY_BRANCH": "no deploy"},
            {"MAIN_OTHER_BRANCH": "my/fix", "SECONDARY_BRANCH": "master220"},
        ):
            self.run_it(**changes)
            self.assertEqual(self.started, [], changes)

    def test_a_wrong_form_fails_before_the_wait(self):
        for text, changes in (
            ("no branch 'nope'", {"SECONDARY_OTHER_BRANCH": "nope"}), ("Choose one", {"RUN_CI_AGAIN": "true", "SKIP_CI_REASON": "x"}),
            ("no beta BYOND", {"SECONDARY_OTHER_BRANCH": "my/fix", "SECONDARY_BYOND": "beta"}),
        ):
            with self.subTest(text), self.assertRaisesRegex(plan.Refused, text):
                self.run_it(**changes)
            self.assertEqual(self.started, [])

    def test_a_set_is_not_checked_before_it_is_built(self):
        self.looks = [("completed", jobs("testmerge"))]
        with mock.patch.object(plan, "outdated", side_effect=AssertionError):
            self.run_it(SECONDARY_OTHER_BRANCH="my/fix")
        self.assertEqual(len(self.started), 1)

    def test_a_run_that_ends_between_two_answers(self):
        answers = [[], jobs("testmerge")]

        def ending(path):
            """The run ends after the first answer, whichever that is."""
            found = answers.pop(0)
            return {"status": "completed" if found else "in_progress"} if path == RUN else [{"jobs": found}]

        self.looks = [ending, ("completed", jobs("testmerge"))]
        self.run_it()

    def test_some_bad_answers_are_forgiven(self):
        self.looks = [*[None] * 7, ("in_progress", []), *[None] * 7, ("completed", jobs("testmerge"))]
        self.run_it()
        self.looks = [None] * 8
        with self.assertRaises(subprocess.CalledProcessError):
            self.run_it()

    def test_the_run_is_named_before_the_wait(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(f"{folder}/output")

            def first_look(path):
                self.assertEqual(output.read_text("utf-8"), "worker_run=77\n")
                return {"status": "completed"} if path == RUN else [{"jobs": jobs("testmerge")}]

            self.looks = [first_look]
            with mock.patch.dict(os.environ, {"GITHUB_OUTPUT": str(output)}):
                self.run_it()

    def test_main_shows_the_run_and_the_error(self):
        self.looks = [("completed", [])]
        with tempfile.TemporaryDirectory() as folder:
            env = FORM | {"GITHUB_REPOSITORY": REPO, "GITHUB_STEP_SUMMARY": f"{folder}/summary"}
            with mock.patch.dict(os.environ, env), redirect_stdout(StringIO()), self.assertRaisesRegex(SystemExit, "^::error::The Testmerge Worker"):
                build_sets.main()
            self.assertIn("(https://github.com/org/repo/actions/runs/77)", Path(f"{folder}/summary").read_text("utf-8"))


class WorkflowTest(unittest.TestCase):
    def test_the_worker_has_the_jobs_and_the_option(self):
        worker, one_set = ((WORKFLOWS / name).read_text("utf-8") for name in (build_sets.WORKER, "testmerge_set.yml"))
        for job in build_sets.READY_JOBS:
            self.assertIn(f"\n    name: {job}\n", one_set)
        for branch in plan.SET_BRANCHES:
            self.assertIn(f"\n    name: {branch}\n", worker)
            self.assertIn(f"\n      set: {branch}\n      require_all: ${{{{ inputs.require_all }}}}\n", worker)

    def test_both_forms_are_strict_by_default(self):
        for name in (build_sets.WORKER, "deploy.yml"):
            text = (WORKFLOWS / name).read_text("utf-8")
            self.assertRegex(text, r"\n      require_all:\n        description: .*\n        type: boolean\n        default: true\n")

    def test_deploy_builds_the_sets_before_it_checks_them(self):
        text = (WORKFLOWS / "deploy.yml").read_text("utf-8")
        sets, check = (re.search(rf"\n  {job}:\n(.*?)(?=\n  \w+:\n)", text, re.DOTALL)[1] for job in ("sets", "plan"))
        self.assertIn("    needs: sets\n", check)
        # A skipped job would take the CI jobs with it.
        self.assertNotRegex(sets, r"\n    if:")
        self.assertLess(sets.index("&admins_only"), sets.index("build_sets.py"))
        form = re.findall(r"^          ([A-Z_]+): \$\{\{ inputs\.", sets, re.MULTILINE)
        self.assertEqual(set(form), set(FORM) - {"GITHUB_REF_NAME", "GITHUB_SERVER_URL"})

    def test_a_cancelled_deploy_stops_its_worker_run(self):
        text = (WORKFLOWS / "deploy.yml").read_text("utf-8")
        build = text.index("\n        id: build\n")
        stop = text.index("\n        if: cancelled() && steps.build.outputs.worker_run != ''\n")
        self.assertLess(build, stop)
        self.assertLess(stop, text.index("\n  plan:\n"))
        self.assertIn("WORKER_RUN: ${{ steps.build.outputs.worker_run }}", text[stop:])
        self.assertIn('--method POST --silent "repos/$GITHUB_REPOSITORY/actions/runs/$WORKER_RUN/cancel"', text[stop:])

    def test_a_checkout_that_hangs_is_tried_once_more(self):
        for file, pairs in (("deploy.yml", 2), ("testmerge_set.yml", 4)):
            found = 0
            for name, job in yaml.safe_load((WORKFLOWS / file).read_text("utf-8"))["jobs"].items():
                steps = job.get("steps", [])
                checkouts = [index for index, step in enumerate(steps) if step.get("uses", "").startswith("actions/checkout@")]
                limits = 0
                for first, second in zip(checkouts[::2], checkouts[1::2], strict=True):
                    one, two = steps[first], steps[second]
                    with self.subTest(file=file, job=name, step=first):
                        self.assertEqual(second, first + 1)
                        self.assertIs(one["continue-on-error"], True)
                        self.assertNotIn("continue-on-error", two)
                        self.assertEqual(two["if"], f"steps.{one['id']}.outcome == 'failure'")
                        self.assertEqual((two["uses"], two["with"]), (one["uses"], one["with"]))
                    limits += one["timeout-minutes"] + two["timeout-minutes"]
                    found += 1
                # Both tries have to fit into the job.
                self.assertLess(limits, job.get("timeout-minutes", 360), name)
            self.assertEqual(found, pairs, file)

    def test_who_may_deploy_and_what_deploy_may_do(self):
        text = (WORKFLOWS / "deploy.yml").read_text("utf-8")
        found = {job: body for job, body in re.findall(r"\n  (\w+):\n(.*?)(?=\n  \w+:\n|\Z)", text[text.index("\njobs:"):], re.DOTALL)}
        self.assertIn("\n      actions: write\n", found["sets"])
        # It holds the key for the host, so it gets no right to push.
        self.assertNotIn("contents: write", text)
        self.assertNotIn("id-token", text)
        self.assertRegex(found["sets"], r"\n    steps:\n      - &admins_only\n")
        self.assertRegex(found["plan"], r"\n    steps:\n      - \*admins_only\n")
        self.assertRegex(found["main"], r"\n    steps: &deploy_steps\n(      #.*\n)*      - \*admins_only\n")
        for job in ("main_second_machine", "secondary", "secondary_second_machine"):
            self.assertIn("\n    steps: *deploy_steps", found[job])


if __name__ == "__main__":
    unittest.main()
