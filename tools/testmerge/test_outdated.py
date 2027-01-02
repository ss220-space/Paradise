"""Self-tests of outdated.py. Run from any directory: python tools/testmerge/test_outdated.py"""

import re
import sys
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import outdated
import sets

SET, OLD, NEW = (letter * 40 for letter in "abc")
MERGED = {"commit": OLD, "merged": True}
MAIN, EXPERIMENTAL = sets.SETS


def entry(approvals, creator=outdated.ACTIONS_BOT_ID):
    return {"creator": {"id": creator}, "payload": {"approvals": approvals}}


class OutdatedTest(unittest.TestCase):
    """The set holds #1 at an approved commit. Each test changes something after the build."""

    def setUp(self):
        self.entries = [entry({"testmerge": {"1": MERGED}})]
        # The open pull requests of each set, with their approved commits, oldest first.
        self.open = {MAIN: {1: [OLD]}, EXPERIMENTAL: {}}
        self.merged = set()
        self.withdrawn = set()
        self.required = True
        outdated.outdated.cache_clear()
        for name, stub in (
            ("gh_api", self.gh_api),
            ("labelled_prs", lambda repo, one: sorted(self.open[one])),
            ("is_withdrawn", lambda repo, one, number, sha: (one, number, sha) in self.withdrawn),
            ("approvals_required", lambda repo: self.required),
            ("approved_commits", lambda repo, one, number: self.open[one][number]),
        ):
            patch = mock.patch.object(outdated, name, stub)
            patch.start()
            self.addCleanup(patch.stop)

    def gh_api(self, path, *args):
        if path == "repos/o/r/deployments":
            self.assertIn(f"environment={self.branch}", args)
            self.assertIn(f"sha={SET}", args)
            return self.entries
        return {"merged": int(re.fullmatch(r"repos/o/r/pulls/(\d+)", path)[1]) in self.merged}

    def reason(self, branch="testmerge"):
        self.branch = branch
        return outdated.outdated("o/r", branch, SET)

    def test_nothing_changed(self):
        self.assertEqual(self.reason(), "")

    def test_new_approvals(self):
        self.open[MAIN] = {1: [OLD, NEW], 2: [OLD]}
        self.assertEqual(self.reason(), "#1 was approved at ccccccc, #2 was approved at bbbbbbb")

    def test_a_pull_request_that_waits_for_its_first_approval(self):
        self.open[MAIN][2] = []
        self.assertEqual(self.reason(), "")

    def test_taken_out(self):
        self.open[MAIN] = {}
        self.assertEqual(self.reason(), "#1 was taken out")

    def test_merged(self):
        self.open[MAIN] = {}
        self.merged = {1}
        self.assertEqual(self.reason(), "")

    def test_the_author_pushed_the_approved_commit_away(self):
        self.open[MAIN] = {1: []}
        self.assertEqual(self.reason(), "")

    def test_a_skipped_pull_request(self):
        self.entries = [entry({"testmerge": {"1": {"commit": OLD, "merged": False}}})]
        self.withdrawn = {(MAIN, 1, OLD)}
        for now, reason in (({1: [OLD]}, ""), ({1: []}, ""), ({}, ""), ({1: [NEW]}, "#1 was approved at ccccccc")):
            with self.subTest(now):
                outdated.outdated.cache_clear()
                self.open[MAIN] = now
                self.assertEqual(self.reason(), reason)

    def test_the_label_is_back_without_an_approval(self):
        self.open[MAIN] = {1: [], 2: []}
        self.withdrawn = {(MAIN, 1, OLD)}
        self.assertEqual(self.reason(), "#1 was taken out")
        self.required = False
        outdated.outdated.cache_clear()
        self.assertEqual(self.reason(), "")

    def test_a_set_built_without_approvals_needs_them_to_be_off(self):
        unchecked = MERGED | {"unchecked": True}
        reason = "testmerge was built while approvals were off"
        for recorded, branch, expected in (
            ({"testmerge": {"1": unchecked}}, "testmerge", reason),
            ({"testmerge": {"1": unchecked}, "testmerge-experimental": {}}, "testmerge-experimental", reason),
            ({"testmerge": {"1": MERGED, "3": unchecked | {"merged": False}}}, "testmerge", ""),
        ):
            with self.subTest(recorded):
                self.entries = [entry(recorded)]
                # Number 1 is approved at this commit, and then merged.
                for self.open[MAIN], self.merged in (({1: [OLD]}, set()), ({}, {1})):
                    for self.required in (True, False):
                        outdated.outdated.cache_clear()
                        self.assertEqual(self.reason(branch), expected if self.required else "")

    def test_without_approvals_only_what_left_the_set_counts(self):
        self.required = False
        self.open[MAIN] = {1: [OLD, NEW], 2: [OLD]}
        self.assertEqual(self.reason(), "")
        outdated.outdated.cache_clear()
        self.open[MAIN] = {2: [OLD]}
        self.assertEqual(self.reason(), "#1 was taken out")
        outdated.outdated.cache_clear()
        self.merged = {1}
        self.assertEqual(self.reason(), "")

    def test_the_second_set_has_the_first_one_too(self):
        self.entries = [entry({"testmerge": {"1": MERGED}, "testmerge-experimental": {"2": MERGED}})]
        self.open = {MAIN: {1: [OLD, NEW]}, EXPERIMENTAL: {}}
        self.assertEqual(self.reason("testmerge-experimental"), "#1 was approved at ccccccc, #2 was taken out")

    def test_the_second_set_does_not_matter_for_the_first(self):
        self.open[EXPERIMENTAL] = {2: [NEW]}
        self.assertEqual(self.reason(), "")

    def test_moved_to_the_second_set(self):
        self.open = {MAIN: {}, EXPERIMENTAL: {1: [OLD]}}
        self.assertEqual(self.reason(), "#1 was taken out")

    def test_only_the_record_of_the_worker_counts(self):
        unknown = "its approvals are not recorded"
        old = {"creator": {"id": outdated.ACTIONS_BOT_ID}, "payload": {}}
        for entries in ([], [entry({}, creator=1)], [entry({}) | {"creator": None}], [old], [entry(None)]):
            with self.subTest(entries):
                outdated.outdated.cache_clear()
                self.entries = entries
                self.assertEqual(self.reason(), unknown)
        outdated.outdated.cache_clear()
        self.entries = [entry({}, creator=1), old, entry({"testmerge": {"1": MERGED}}), entry({"testmerge": {}})]
        self.assertEqual(self.reason(), "")

    def test_asks_github_once_for_both_servers(self):
        self.reason()
        self.entries = []
        self.assertEqual(self.reason(), "")


class WorkflowTest(unittest.TestCase):
    def test_the_worker_records_the_approvals(self):
        text = (Path(__file__).resolve().parents[2] / ".github/workflows/testmerge_set.yml").read_text("utf-8")
        self.assertIn("payload: {approvals: $approvals}", text)
        self.assertRegex(text, r'state=failure text="[^"]+" APPROVALS=null\n')
        self.assertIn("APPROVALS: ${{ needs.build.outputs.approvals }}\n", text)
        self.assertIn("approvals: ${{ steps.build.outputs.approvals }}\n", text)


if __name__ == "__main__":
    unittest.main()
