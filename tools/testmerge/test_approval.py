"""Self-tests of approval.py. Run from any directory: python tools/testmerge/test_approval.py"""

import io
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import approval
import sets

BOT = {"__typename": "Bot", "login": "ss1984-testmerge"}
OLD, HEAD = "a" * 40, "b" * 40
MAIN, EXPERIMENTAL = sets.SETS


class Repo:
    """Stands in for GitHub: one pull request, #7, with its labels, label events and commit statuses."""

    def __init__(self, labels=(), statuses=None):
        self.labels = set(labels)
        self.commits = [OLD, HEAD]
        self.statuses = {sha: {"ss1984/testmerge/7": value} for sha, value in (statuses or {}).items()}
        self.label_events = []
        self.state = "open"
        self.minutes = 0

    def now(self):
        self.minutes += 1
        return f"2026-12-27T10:{self.minutes:02}:00Z"

    def gh_api(self, path, *args, data=None):
        if path == "graphql":
            context = data["variables"]["context"]
            nodes = [{"commit": {"oid": sha, "status": self.statuses.get(sha) and {
                "context": self.statuses[sha].get(context),
            }}} for sha in self.commits]
            return {"data": {"repository": {"pullRequest": {"commits": {"nodes": nodes}}}}}
        if path == "repos/o/r/issues/7/events":
            assert "--paginate" in args
            return [[{"event": "closed", "created_at": "2027"}]] + [[event] for event in self.label_events]
        if path == "repos/o/r/pulls/7":
            return {"head": {"sha": self.commits[-1]}}
        if path.startswith("repos/o/r/collaborators/"):
            return {"user": {"permissions": {"maintain": path.split("/")[4] == "boss"}}}
        if path.startswith("repos/o/r/statuses/"):
            sha = path.rsplit("/", 1)[1]
            self.statuses.setdefault(sha, {})[data["context"]] = status(data["state"].upper(), data["description"])
        elif path == "repos/o/r/issues/7/labels" and "POST" in args:
            self.labels |= set(data["labels"])
        elif path == "repos/o/r/issues/7/labels":
            return [{"name": name} for name in self.labels]
        elif path.startswith("repos/o/r/issues/7/labels/") and "DELETE" in args:
            name = path.rsplit("/", 1)[1].replace("%20", " ")
            if name not in self.labels:
                raise subprocess.CalledProcessError(1, "gh")
            self.labels.remove(name)
            self.label_events.append({"event": "unlabeled", "label": {"name": name}, "created_at": self.now()})
        else:
            raise AssertionError(f"unexpected call: {path} {args}")

    def approved(self, testmerge_set=MAIN):
        with mock.patch.object(approval, "gh_api", self.gh_api):
            return approval.approved_commits("o/r", testmerge_set, 7)

    def event(self, action, login, label=None):
        """The payload of an event that happens now."""
        event = {
            "action": action,
            "sender": {"login": login},
            "pull_request": {
                "number": 7, "state": self.state, "head": {"sha": self.commits[-1]}, "updated_at": self.now(),
                "labels": [{"name": name} for name in self.labels],
            },
        }
        if label:
            event["label"] = {"name": label}
        if label:
            self.label_events.append(event | {
                "event": action, "created_at": event["pull_request"]["updated_at"], "actor": event["sender"],
                "id": len(self.label_events),
            })
        return event

    def run(self, event):
        with mock.patch.object(approval, "gh_api", self.gh_api), redirect_stdout(io.StringIO()):
            approval.handle("o/r", event)

    def label(self, name, login):
        self.labels.add(name)
        event = self.event("labeled", login, name)
        self.run(event)
        return event

    def unlabel(self, name, login):
        self.labels.discard(name)
        event = self.event("unlabeled", login, name)
        self.run(event)
        return event


def status(state="SUCCESS", description="одобрено, boss, 2026-12-27T09:00:00Z", creator=BOT):
    return {"state": state, "description": description, "creator": creator}


class ApprovedCommitsTest(unittest.TestCase):
    def test_reads_only_statuses_of_the_app(self):
        for creator in ({"__typename": "User", "login": "ss1984-testmerge"}, {"__typename": "Bot", "login": "github-actions"}, None):
            self.assertEqual(Repo(statuses={HEAD: status(creator=creator)}).approved(), [], creator)
        self.assertEqual(Repo(statuses={OLD: status(), HEAD: status()}).approved(), [OLD, HEAD])

    def test_ignores_other_states_and_pull_requests(self):
        self.assertEqual(Repo(statuses={HEAD: status("PENDING")}).approved(), [])
        repo = Repo()
        repo.statuses = {HEAD: {"ss1984/testmerge/77": status()}}
        self.assertEqual(repo.approved(), [])

    def test_only_the_removal_of_testmerge_withdraws(self):
        repo = Repo(["Testmerge"], {OLD: status()})
        repo.event("unlabeled", "boss", "Fix")
        self.assertEqual(repo.approved(), [OLD])
        repo.event("unlabeled", "boss", "Testmerge")
        self.assertEqual(repo.approved(), [])

    def test_the_newest_removal_counts(self):
        repo = Repo(["Testmerge"])
        repo.event("unlabeled", "boss", "Testmerge")
        repo.label("Testmerge", "boss")
        self.assertEqual(repo.approved(), [HEAD])
        repo.event("unlabeled", "boss", "Testmerge")
        self.assertEqual(repo.approved(), [])

    def test_removal_in_the_second_of_the_approval_withdraws(self):
        repo = Repo(["Testmerge"], {OLD: status(description="одобрено, boss, 2026-12-27T10:01:00Z")})
        repo.event("unlabeled", "boss", "Testmerge")
        self.assertEqual(repo.approved(), [])


class SwitchTest(unittest.TestCase):
    def test_only_a_workflow_disabled_by_hand_switches_approvals_off(self):
        for state, required in (("active", True), ("disabled_inactivity", True), ("disabled_fork", True), ("disabled_manually", False)):
            answers = {"repos/o/r/actions/workflows/testmerge_approval.yml": {"state": state}}
            with mock.patch.object(approval, "gh_api", answers.__getitem__):
                self.assertEqual(approval.approvals_required("o/r"), required, state)

    def test_the_workflow_is_the_one_that_keeps_the_approvals(self):
        text = (Path(__file__).resolve().parents[2] / ".github/workflows" / approval.WORKFLOW).read_text("utf-8")
        self.assertIn("run: python3 tools/testmerge/approval.py\n", text)


class HandleTest(unittest.TestCase):
    def test_maintainer_sets_testmerge(self):
        repo = Repo(["Testmerge Candidate", "Fix"])
        repo.label("Testmerge", "boss")
        self.assertEqual((repo.approved(), repo.labels), ([HEAD], {"Testmerge", "Fix"}))
        self.assertEqual(repo.statuses[HEAD]["ss1984/testmerge/7"]["description"], "одобрено, boss, 2026-12-27T10:01:00Z")

    def test_others_get_a_candidate(self):
        repo = Repo()
        repo.label("Testmerge", "someone")
        self.assertEqual((repo.approved(), repo.labels), ([], {"Testmerge Candidate"}))

    def test_push_leaves_the_approved_commit(self):
        for action in ("synchronize", "reopened"):
            repo = Repo(["Testmerge"], {OLD: status()})
            repo.run(repo.event(action, "someone"))
            self.assertEqual((repo.approved(), repo.labels), ([OLD], {"Testmerge", "Testmerge Candidate"}), action)

    def test_push_back_to_an_approved_commit(self):
        repo = Repo(["Testmerge"], {HEAD: status()})
        repo.run(repo.event("synchronize", "someone"))
        self.assertEqual(repo.labels, {"Testmerge"})

    def test_push_without_the_label(self):
        repo = Repo(["Fix"])
        repo.run(repo.event("synchronize", "someone"))
        self.assertEqual(repo.labels, {"Fix"})

    def test_maintainer_removes_the_candidate(self):
        repo = Repo(["Testmerge", "Testmerge Candidate"], {OLD: status()})
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.labels), ([OLD, HEAD], {"Testmerge"}))

    def test_candidate_of_a_newer_push_stays(self):
        repo = Repo(["Testmerge", "Testmerge Candidate"])
        event = repo.event("labeled", "boss", "Testmerge")
        repo.commits.append("c" * 40)
        repo.run(event)
        self.assertEqual((repo.approved(), repo.labels), ([HEAD], {"Testmerge", "Testmerge Candidate"}))

    def test_others_get_the_candidate_back(self):
        repo = Repo(["Testmerge", "Testmerge Candidate"], {OLD: status()})
        repo.unlabel("Testmerge Candidate", "someone")
        self.assertEqual((repo.approved(), repo.labels), ([OLD], {"Testmerge", "Testmerge Candidate"}))

    def test_candidate_alone_is_free_to_remove(self):
        repo = Repo(["Testmerge Candidate"])
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.labels), ([], set()))

    def test_new_approval_after_a_withdrawal(self):
        repo = Repo(["Testmerge"], {OLD: status()})
        repo.unlabel("Testmerge", "someone")
        repo.label("Testmerge", "boss")
        self.assertEqual(repo.approved(), [HEAD])

    def test_rerun_does_not_renew_a_withdrawn_approval(self):
        repo = Repo()
        approved = repo.label("Testmerge", "boss")
        repo.unlabel("Testmerge", "boss")
        repo.labels.add("Testmerge")
        repo.run(approved)
        self.assertEqual(repo.approved(), [])

    def test_rerun_leaves_a_newer_approval(self):
        repo = Repo()
        approved = repo.label("Testmerge", "boss")
        repo.unlabel("Testmerge", "boss")
        repo.label("Testmerge", "boss")
        repo.run(approved)
        self.assertEqual(repo.approved(), [HEAD])

    def test_event_filled_in_after_the_withdrawal(self):
        repo = Repo()
        event = repo.event("labeled", "boss", "Testmerge")
        repo.event("unlabeled", "boss", "Testmerge")
        event["pull_request"]["updated_at"] = repo.now()
        repo.run(event)
        self.assertEqual(repo.approved(), [])

    def test_run_later_than_the_withdrawal(self):
        repo = Repo(["Testmerge"])
        approved = repo.event("labeled", "boss", "Testmerge")
        repo.unlabel("Testmerge", "boss")
        repo.run(approved)
        self.assertEqual(repo.approved(), [])

    def test_withdrawal_reaches_a_commit_that_was_pushed_away(self):
        repo = Repo(["Testmerge"], {OLD: status()})
        repo.commits = [HEAD]
        repo.unlabel("Testmerge", "boss")
        repo.label("Testmerge", "boss")
        repo.commits = [OLD]
        repo.run(repo.event("synchronize", "someone"))
        self.assertEqual((repo.approved(), repo.labels), ([], {"Testmerge", "Testmerge Candidate"}))

    def test_candidate_that_is_gone_already(self):
        repo = Repo(["Testmerge", "Testmerge Candidate"])
        event = repo.event("labeled", "boss", "Testmerge")
        repo.labels.remove("Testmerge Candidate")
        repo.run(event)
        self.assertEqual(repo.approved(), [HEAD])

    def test_label_that_stays_is_an_error(self):
        repo = Repo(["Testmerge"])

        def gh_api(path, *args, **kwargs):
            if "DELETE" in args:
                raise subprocess.CalledProcessError(1, "gh")
            return repo.gh_api(path, *args, **kwargs)

        with mock.patch.object(approval, "gh_api", gh_api), self.assertRaises(subprocess.CalledProcessError):
            approval.remove_label("o/r", 7, "Testmerge")

    def test_other_labels_change_nothing(self):
        repo = Repo(["Testmerge"])
        repo.label("Fix", "boss")
        self.assertEqual(repo.approved(), [])


class ExperimentalTest(unittest.TestCase):
    """The second set, and pull requests with both labels."""

    LABEL = "Testmerge Experimental"

    def test_its_approval_does_not_count_for_testmerge(self):
        repo = Repo()
        repo.label(self.LABEL, "boss")
        self.assertEqual((repo.approved(EXPERIMENTAL), repo.approved()), ([HEAD], []))
        self.assertEqual(list(repo.statuses[HEAD]), ["ss1984/testmerge-experimental/7"])

    def test_others_get_a_candidate(self):
        repo = Repo()
        repo.label(self.LABEL, "someone")
        self.assertEqual((repo.approved(EXPERIMENTAL), repo.labels), ([], {"Testmerge Candidate"}))

    def test_push_and_candidate(self):
        repo = Repo([self.LABEL], {OLD: status()})
        repo.statuses = {OLD: {"ss1984/testmerge-experimental/7": status()}}
        repo.run(repo.event("synchronize", "someone"))
        self.assertEqual(repo.labels, {self.LABEL, "Testmerge Candidate"})
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(EXPERIMENTAL), repo.approved()), ([OLD, HEAD], []))

    def test_each_label_withdraws_its_own_approvals(self):
        repo = Repo(["Testmerge", self.LABEL])
        repo.statuses = {HEAD: {f"ss1984/{one.branch}/7": status() for one in sets.SETS}}
        repo.unlabel("Testmerge", "boss")
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([], [HEAD]))
        self.assertEqual(repo.labels, {self.LABEL})
        repo.unlabel(self.LABEL, "boss")
        self.assertEqual(repo.approved(EXPERIMENTAL), [])

    def test_push_back_to_an_approved_commit(self):
        repo = Repo([self.LABEL])
        repo.statuses = {HEAD: {"ss1984/testmerge-experimental/7": status()}}
        repo.run(repo.event("synchronize", "someone"))
        self.assertEqual(repo.labels, {self.LABEL})

    def test_approval_of_the_other_set_does_not_replace_its_own(self):
        repo = Repo(statuses={HEAD: status()})
        repo.label(self.LABEL, "boss")
        self.assertEqual(repo.approved(EXPERIMENTAL), [HEAD])

    def test_leaving_testmerge_at_a_commit_without_approval(self):
        repo = Repo(["Testmerge", self.LABEL], {HEAD: status()})
        repo.statuses[OLD] = {"ss1984/testmerge-experimental/7": status()}
        repo.unlabel("Testmerge", "boss")
        self.assertEqual(repo.labels, {self.LABEL, "Testmerge Candidate"})

    def test_candidate_removed_before_the_label_of_somebody_else(self):
        repo = Repo([self.LABEL, "Testmerge Candidate"])
        repo.labels.add("Testmerge")
        late = repo.event("labeled", "someone", "Testmerge")
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([], [HEAD]))
        repo.run(late)
        self.assertEqual((repo.approved(), repo.labels), ([], {self.LABEL, "Testmerge Candidate"}))

    def test_candidate_removed_with_both_labels_of_a_maintainer(self):
        repo = Repo([self.LABEL])
        repo.label("Testmerge", "someone")
        repo.label("Testmerge", "boss")
        repo.commits.append("c" * 40)
        repo.run(repo.event("synchronize", "someone"))
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([HEAD, "c" * 40], []))

    def test_candidate_removed_before_the_job_of_a_maintainers_label(self):
        repo = Repo([self.LABEL, "Testmerge Candidate"])
        repo.labels.add("Testmerge")
        repo.event("labeled", "boss", "Testmerge")
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([HEAD], []))

    def test_candidate_removed_after_two_labels_in_the_same_second(self):
        for logins, expected in ((("boss", "someone"), ([], [HEAD])), (("someone", "boss"), ([HEAD], []))):
            for order in (1, -1):
                repo = Repo(["Testmerge", self.LABEL, "Testmerge Candidate"])
                for login in logins:
                    repo.event("labeled", login, "Testmerge")
                repo.label_events[1]["created_at"] = repo.label_events[0]["created_at"]
                repo.label_events = repo.label_events[::order]
                repo.unlabel("Testmerge Candidate", "boss")
                self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), expected, (logins, order))

    def test_candidate_removed_in_testmerge_after_its_maintainer_left(self):
        repo = Repo([self.LABEL])
        repo.label("Testmerge", "boss")
        repo.label_events[-1]["actor"] = {"login": "former"}
        repo.commits.append("c" * 40)
        repo.run(repo.event("synchronize", "someone"))
        repo.unlabel("Testmerge Candidate", "boss")
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([HEAD, "c" * 40], []))

    def test_candidate_removed_when_nobody_is_known_to_have_set_testmerge(self):
        for actor in ("no event", None):
            repo = Repo(["Testmerge", self.LABEL, "Testmerge Candidate"])
            if actor is None:
                repo.event("labeled", "someone", "Testmerge")
                repo.label_events[-1]["actor"] = None
            repo.unlabel("Testmerge Candidate", "boss")
            self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([], [HEAD]), actor)

    def test_late_job_of_a_maintainers_label_approves_only_its_set(self):
        repo = Repo([self.LABEL])
        repo.labels.add("Testmerge")
        late = repo.event("labeled", "boss", "Testmerge")
        repo.event("labeled", "someone", "Testmerge")
        repo.run(late)
        self.assertEqual((repo.approved(), repo.approved(EXPERIMENTAL)), ([HEAD], []))

    def test_testmerge_wins(self):
        repo = Repo(["Testmerge"], {HEAD: status()})
        repo.label(self.LABEL, "boss")
        self.assertEqual(repo.approved(EXPERIMENTAL), [])
        repo.unlabel(self.LABEL, "boss")

    def test_moving_to_testmerge_needs_a_new_approval(self):
        repo = Repo()
        repo.label(self.LABEL, "boss")
        repo.label("Testmerge", "someone")
        self.assertEqual((repo.approved(), repo.labels), ([], {self.LABEL, "Testmerge Candidate"}))
        repo.label("Testmerge", "boss")
        self.assertEqual(repo.approved(), [HEAD])


class WithdrawnTest(unittest.TestCase):
    def withdrawn(self, statuses, removed="", testmerge_set=MAIN):
        def gh_api(path, *args):
            self.assertIn("--paginate", args)
            if path == f"repos/o/r/commits/{OLD}/statuses":
                return [[], statuses]
            self.assertEqual(path, "repos/o/r/issues/7/events")
            return [[{"event": "unlabeled", "label": {"name": "Testmerge"}, "created_at": removed}]] if removed else [[]]

        with mock.patch.object(approval, "gh_api", gh_api):
            return approval.is_withdrawn("o/r", testmerge_set, 7, OLD)

    @staticmethod
    def rest_status(time, context="ss1984/testmerge/7", login="ss1984-testmerge[bot]"):
        return {"context": context, "description": f"одобрено, boss, {time}", "creator": login and {"login": login}}

    def test_only_a_removal_after_the_approval_counts(self):
        statuses = [self.rest_status("2026-12-27T09:00:00Z"), self.rest_status("2026-12-27T11:00:00Z")]
        self.assertFalse(self.withdrawn(statuses))
        self.assertFalse(self.withdrawn(statuses, "2026-12-27T10:00:00Z"))
        self.assertTrue(self.withdrawn(statuses, "2026-12-27T11:00:00Z"))

    def test_only_the_approval_of_the_app_for_the_set_counts(self):
        late = "2026-12-27T12:00:00Z"
        for other in (self.rest_status(late, login="anyone"), self.rest_status(late, login=None), self.rest_status(late, "ss1984/testmerge-experimental/7")):
            with self.subTest(other):
                self.assertTrue(self.withdrawn([other], "2026-12-27T10:00:00Z"))


class ClosedTest(unittest.TestCase):
    def test_leaving_a_set_asks_for_no_approval(self):
        for state, labels in (("open", {"Testmerge Experimental", "Testmerge Candidate"}), ("closed", {"Testmerge Experimental"})):
            with self.subTest(state):
                repo = Repo(["Testmerge", "Testmerge Experimental"], {HEAD: status()})
                repo.state = state
                repo.unlabel("Testmerge", "boss")
                self.assertEqual(repo.labels, labels)


class MainTest(unittest.TestCase):
    def test_reads_the_event(self):
        with tempfile.TemporaryDirectory() as folder:
            event = Path(folder, "event")
            event.write_text('{"action": "labeled"}')
            env = {"GITHUB_EVENT_PATH": str(event), "GITHUB_REPOSITORY": "o/r"}
            with mock.patch.dict("os.environ", env), mock.patch.object(approval, "handle") as handle:
                approval.main()
        handle.assert_called_once_with("o/r", {"action": "labeled"})


if __name__ == "__main__":
    unittest.main()
