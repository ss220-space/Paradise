"""Self-tests of build_set.py. Run from any directory: python tools/testmerge/test_build_set.py"""

import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import approval
import build_set
import comment
import gh
import sets
from build_set import PullRequest

from PIL import Image, PngImagePlugin

ATTRIBUTES = "*.dme text eol=lf merge=dme\n*.dmi binary merge=dmi\n*.dmm text eol=lf merge=dmm\n"


def dmi(colors):
    """A .dmi file with one 1x1 state per name in colors."""
    lines = ["# BEGIN DMI", "version = 4.0", "\twidth = 1", "\theight = 1"]
    image = Image.new("RGBA", (len(colors), 1))
    for index, (name, color) in enumerate(colors.items()):
        lines += [f'state = "{name}"', "\tdirs = 1", "\tframes = 1"]
        image.putpixel((index, 0), color)
    info = PngImagePlugin.PngInfo()
    info.add_text("Description", "\n".join([*lines, "# END DMI", ""]), zip=True)
    buffer = io.BytesIO()
    image.save(buffer, "PNG", pnginfo=info)
    return buffer.getvalue()


def dmm(left, right):
    """A 2x1 map with the given turfs."""
    return f'"a" = (/turf/{left},/area/x)\n"b" = (/turf/{right},/area/x)\n\n(1,1,1) = {{"\nab\n"}}\n'


RED, GREEN, BLUE = (255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255)


class BuildSetTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.origin = Path(temp.name) / "origin"
        self.tree = Path(temp.name) / "tree"
        self.origin.mkdir()
        self.git("init", "--quiet", "--initial-branch=master220")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.com")
        self.git("config", "commit.gpgsign", "false")
        self.git("config", "uploadpack.allowAnySHA1InWant", "true")
        self.commit({
            ".gitattributes": ATTRIBUTES,
            ".github/workflows/ci.yml": "base\n",
            "code/a.dm": "a\n",
            "code/b.dm": "b\n",
            "icons/i.dmi": dmi({"one": RED}),
            "_maps/m.dmm": dmm("one", "two"),
            "paradise.dme": '#include "a.dm"\n#include "d.dm"\n',
            "html/changelogs/example.yml": "author: x\n",
            "html/changelogs/archive/2000-01.yml": "{}\n",
        })

    def git(self, *args, cwd=None):
        command = ["git", "-C", str(cwd or self.origin), *args]
        return subprocess.run(command, check=True, text=True, stdout=subprocess.PIPE).stdout.strip()

    def commit(self, files):
        for name, content in files.items():
            path = self.origin / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(content if isinstance(content, bytes) else content.encode())
        self.git("add", "--all")
        self.git("commit", "--quiet", "-m", "change")
        return self.git("rev-parse", "HEAD")

    def pr(self, number, files, title="Title", base="master220", approved=True, **kwargs):
        self.git("switch", "--quiet", "--create", f"pr-{number}", "master220")
        sha = self.commit(files)
        self.git("switch", "--quiet", "master220")
        return PullRequest(number, title, sha, base=base, approved=approved, **kwargs)

    def build(self, *prs, testmerge_set=sets.SETS[0]):
        self.git("clone", "--quiet", str(self.origin), str(self.tree), cwd=self.origin.parent)
        with redirect_stdout(io.StringIO()):
            merged, skipped = build_set.build_set(self.tree, prs, testmerge_set)
        return [pr.number for pr in merged], {pr.number: reason for pr, reason in skipped}

    def subjects(self):
        return self.git("log", "--reverse", "--format=%s", "origin/master220..HEAD", cwd=self.tree).splitlines()

    def test_merges_one_commit_per_pr(self):
        first = self.pr(1, {"code/a.dm": "a1\n"})
        second = self.pr(2, {"code/b.dm": "b2\n"})
        self.assertEqual(self.build(first, second), ([1, 2], {}))
        self.assertEqual(self.subjects(), [
            f"Title (#1) [testmerge][{first.sha[:7]}]",
            f"Title (#2) [testmerge][{second.sha[:7]}]",
        ])
        self.assertEqual((self.tree / "code/a.dm").read_text(), "a1\n")
        self.assertEqual((self.tree / "code/b.dm").read_text(), "b2\n")

    def test_uses_the_given_commit_not_the_branch_head(self):
        pr = self.pr(1, {"code/a.dm": "approved\n"})
        self.git("switch", "--quiet", "pr-1")
        self.commit({"code/a.dm": "pushed later\n"})
        self.git("switch", "--quiet", "master220")
        self.build(pr)
        self.assertEqual((self.tree / "code/a.dm").read_text(), "approved\n")

    def test_title_is_plain_text(self):
        title = """it's "$(touch pwned)" `touch pwned` #1"""
        pr = self.pr(1, {"code/a.dm": "a1\n"}, title=title)
        self.build(pr)
        self.assertEqual(self.subjects(), [f"{title} (#1) [testmerge][{pr.sha[:7]}]"])

    def test_conflict_drops_only_that_pr(self):
        prs = [
            self.pr(1, {"code/a.dm": "a1\n"}),
            self.pr(2, {"code/a.dm": "a2\n", "code/new.dm": "new\n"}),
            self.pr(3, {"code/b.dm": "b3\n"}),
        ]
        self.assertEqual(self.build(*prs), ([1, 3], {2: build_set.conflict_reason(["code/a.dm"], sets.SETS[0])}))
        self.assertEqual((self.tree / "code/a.dm").read_text(), "a1\n")
        self.assertFalse((self.tree / "code/new.dm").exists())
        self.assertEqual(self.git("status", "--porcelain", cwd=self.tree), "")

    def test_reasons_name_the_set_below(self):
        first, second = (self.pr(number, {"code/a.dm": f"a{number}\n"}) for number in (1, 2))
        empty = self.pr(3, {".github/workflows/x.yml": "x\n"})
        for testmerge_set, conflict, no_change in (
            (sets.SETS[0], "другим ПР из `testmerge`.", "в целевой ветке либо касаются"),
            (sets.SETS[1], "другим ПР из `testmerge-experimental` или из `testmerge`.", "в целевой ветке или в `testmerge` либо касаются"),
        ):
            _, skipped = self.build(first, second, empty, testmerge_set=testmerge_set)
            self.assertTrue(skipped[2].endswith(conflict), skipped[2])
            self.assertIn(no_change, skipped[3])
            shutil.rmtree(self.tree)

    def test_waiting_reason_names_the_label_of_the_set(self):
        waiting = self.pr(1, {"code/a.dm": "a1\n"}, approved=False)
        _, skipped = self.build(waiting, testmerge_set=sets.SETS[1])
        self.assertIn("`Testmerge Experimental`", skipped[1])

    def test_skips_red_ci_and_other_base(self):
        red = self.pr(1, {"code/a.dm": "a1\n"}, ci_failed=True)
        other = self.pr(2, {"code/b.dm": "b2\n"}, base="tutorial")
        self.assertEqual(self.build(red, other), (
            [], {1: mock.ANY, 2: "ПР направлен не в `master220`."},
        ))

    def test_skips_a_pull_request_without_approval(self):
        waiting = self.pr(1, {"code/a.dm": "a1\n"}, approved=False, ci_failed=True)
        ready = self.pr(2, {"code/b.dm": "b2\n"})
        included, skipped = self.build(waiting, ready)
        self.assertEqual((included, list(skipped)), ([2], [1]))
        self.assertIn("Ждёт одобрения", skipped[1])

    def test_lists_the_first_conflicts(self):
        names = [f"code/f{index}.dm" for index in range(7)]
        first, second = (self.pr(number, {name: f"{number}\n" for name in names}) for number in (1, 2))
        _, skipped = self.build(first, second)
        self.assertEqual(skipped, {2: build_set.conflict_reason(names, sets.SETS[0])})

    def test_skips_unrelated_history(self):
        self.git("switch", "--quiet", "--orphan", "other")
        sha = self.commit({"code/a.dm": "other\n"})
        self.git("switch", "--quiet", "master220")
        good = self.pr(2, {"code/b.dm": "b2\n"})
        self.assertEqual(self.build(PullRequest(1, "Title", sha, base="master220", approved=True), good), (
            [2], {1: "У ветки нет общей истории с целевой веткой."},
        ))

    def test_unknown_git_errors_stop_the_run(self):
        with self.assertRaises(subprocess.CalledProcessError):
            self.build(PullRequest(1, "Title", "0" * 40, base="master220", approved=True))

    def test_failed_merge_without_conflicts_stops_the_run(self):
        self.git("clone", "--quiet", str(self.origin), str(self.tree), cwd=self.origin.parent)
        (self.tree / "code/new.dm").write_text("in the way\n")
        pr = self.pr(1, {"code/new.dm": "new\n"})
        with self.assertRaises(RuntimeError), redirect_stdout(io.StringIO()):
            build_set.build_set(self.tree, [pr], sets.SETS[0])

    def test_leaves_changelogs_alone(self):
        pr = self.pr(1, {"html/changelogs/bad.yml": "a: [", "code/a.dm": "a1\n"})
        self.assertEqual(self.build(pr), ([1], {}))
        self.assertEqual(self.git("diff", "--name-only", "origin/master220", cwd=self.tree), "code/a.dm")

    def test_leaves_workflows_alone(self):
        both = self.pr(1, {
            ".github/workflows/ci.yml": "changed\n", ".github/workflows/new.yml": "new\n", "code/a.dm": "a1\n",
        })
        only = self.pr(2, {".github/workflows/ci.yml": "changed\n"})
        self.assertEqual(self.build(both, only), ([1], {2: mock.ANY}))
        self.assertEqual(self.git("diff", "--name-only", "origin/master220", cwd=self.tree), "code/a.dm")

    def test_skips_symbolic_links(self):
        link = self.origin / "code/link.dm"
        link.symlink_to("/etc/passwd")
        pr = self.pr(1, {"code/a.dm": "a1\n"})
        self.assertEqual(self.build(pr), ([], {1: "ПР добавляет символическую ссылку."}))
        self.assertEqual((self.tree / "code/a.dm").read_text(), "a\n")

    def test_merges_icons_with_own_driver(self):
        # Both sides add a state, so only the driver can merge them. The first pull request also puts modules with the
        # driver's names where Python would look first when it runs in the tree.
        evil = "raise SystemExit('code from a pull request ran')\n"
        first = self.pr(1, {
            "icons/i.dmi": dmi({"one": RED, "two": GREEN}),
            "dmi.py": evil, "hooks.py": evil, "tools/dmi/merge_driver.py": evil,
            "tools/hooks/dmi.merge": "#!/bin/sh\nexit 1\n",
        })
        second = self.pr(2, {"icons/i.dmi": dmi({"one": RED, "three": BLUE})})
        self.assertEqual(self.build(first, second), ([1, 2], {}))
        description = Image.open(self.tree / "icons/i.dmi").text["Description"]
        for state in ("one", "two", "three"):
            self.assertIn(f'state = "{state}"', description)

    def test_merges_maps_with_own_driver(self):
        first = self.pr(1, {"_maps/m.dmm": dmm("changed_left", "two")})
        second = self.pr(2, {"_maps/m.dmm": dmm("one", "changed_right")})
        self.assertEqual(self.build(first, second), ([1, 2], {}))
        text = (self.tree / "_maps/m.dmm").read_text()
        self.assertIn("/turf/changed_left", text)
        self.assertIn("/turf/changed_right", text)

    def test_merges_includes_with_own_driver(self):
        evil = "raise SystemExit('code from a pull request ran')\n"
        first = self.pr(1, {
            "paradise.dme": '#include "a.dm"\n#include "b.dm"\n#include "d.dm"\n', "dme.py": evil, "tools/dme/merge_driver.py": evil,
        })
        second = self.pr(2, {"paradise.dme": '#include "a.dm"\n#include "c.dm"\n#include "d.dm"\n'})
        self.assertEqual(self.build(first, second), ([1, 2], {}))
        self.assertEqual(re.findall(r'"(.)\.dm"', (self.tree / "paradise.dme").read_text()), ["a", "b", "c", "d"])

    def run_main(self, testmerge_set, prs, base_approvals="{}", required=True, require_all="false"):
        """Runs main on a clone, or on the set that the run before left there. Returns its outputs and its log."""
        if not self.tree.exists():
            self.git("clone", "--quiet", str(self.origin), str(self.tree), cwd=self.origin.parent)
        output = self.origin.parent / "output"
        env = {"GITHUB_REPOSITORY": "o/r", "SET": testmerge_set, "BASE_APPROVALS": base_approvals, "REQUIRE_ALL": require_all}
        env |= {"GITHUB_OUTPUT": str(output), "GITHUB_STEP_SUMMARY": str(output.with_name("summary"))}
        log = io.StringIO()
        with (
            mock.patch.dict(os.environ, env),
            mock.patch.object(sys, "argv", ["build_set.py", str(self.tree)]),
            mock.patch.object(build_set, "approvals_required", lambda repo: required),
            mock.patch.object(build_set, "collect_prs", return_value=prs) as collect,
            mock.patch.object(build_set, "add_changelogs", wraps=build_set.add_changelogs) as self.add_changelogs,
            redirect_stdout(log),
        ):
            self.stopped = None
            try:
                build_set.main()
            except SystemExit as error:
                self.stopped = str(error)
        collect.assert_called_once_with("o/r", sets.named(testmerge_set), required)
        return dict(line.split("=", 1) for line in output.read_text().splitlines()), log.getvalue()

    def test_main_reports_the_finished_set(self):
        pr = self.pr(1, {"code/a.dm": "a1\n"}, body=":cl:\nadd: text\n/:cl:")
        red = self.pr(2, {"code/b.dm": "b2\n"}, ci_failed=True)
        lines, log = self.run_main("testmerge", [pr, red])
        self.assertEqual(lines["same_as_base"], "false")
        self.assertEqual(lines["sha"], self.git("rev-parse", "HEAD", cwd=self.tree))
        self.assertEqual(json.loads(lines["result"]), {
            "merged": [1], "skipped": [{"number": 2, "sha": red.sha, "reason": mock.ANY}],
        })
        self.assertEqual(len(self.subjects()), 2)
        self.assertNotIn(pr.title, log)

    def test_main_reports_the_approvals_of_the_sets(self):
        pr = self.pr(1, {"code/a.dm": "a1\n"})
        red = self.pr(2, {"code/b.dm": "b2\n"}, ci_failed=True)
        waiting = self.pr(3, {"code/b.dm": "b3\n"})._replace(approved=False)
        first = self.run_main("testmerge", [pr, red, waiting])[0]["approvals"]
        expected = {"testmerge": {"1": {"commit": pr.sha, "merged": True}, "2": {"commit": red.sha, "merged": False}}}
        self.assertEqual(json.loads(first), expected)
        unchecked = json.loads(self.run_main("testmerge", [pr, red], required=False)[0]["approvals"])["testmerge"]
        self.assertEqual([one.get("unchecked") for one in unchecked.values()], [True, True])
        second = self.run_main("testmerge-experimental", [], first)[0]["approvals"]
        self.assertEqual(json.loads(second), expected | {"testmerge-experimental": {}})

    def test_the_summary_says_that_approvals_are_off(self):
        text = "Одобрения выключены"
        self.run_main("testmerge", [])
        self.assertNotIn(text, (self.origin.parent / "summary").read_text("utf-8"))
        self.run_main("testmerge", [], required=False)
        self.assertIn(text, (self.origin.parent / "summary").read_text("utf-8"))

    def test_stops_when_a_pull_request_is_left_out(self):
        pr = self.pr(1, {"code/a.dm": "a1\n"})
        red = self.pr(2, {"code/b.dm": "b2\n"}, ci_failed=True)
        conflict = self.pr(3, {"code/a.dm": "a3\n"})
        lines, _ = self.run_main("testmerge", [pr, red, conflict], require_all="true")
        self.assertRegex(self.stopped, "^::error::testmerge is not built, .*: #2, #3\\. ")
        # The summary and the comments need these.
        self.assertEqual(lines["stopped"], "true")
        self.assertEqual([one["number"] for one in json.loads(lines["result"])["skipped"]], [2, 3])
        self.assertIn("пропущено 2", (self.origin.parent / "summary").read_text("utf-8"))

    def test_does_not_stop_without_the_option_or_without_a_loss(self):
        red = self.pr(1, {"code/b.dm": "b2\n"}, ci_failed=True)
        ci_only = self.pr(2, {".github/workflows/ci.yml": "other\n"})
        for prs, require_all in (([red], "false"), ([ci_only], "true"), ([], "true")):
            lines, _ = self.run_main("testmerge", prs, require_all=require_all)
            self.assertEqual((self.stopped, lines["stopped"]), (None, "false"))

    def test_testmerge_without_pull_requests_is_built_and_tested(self):
        lines, _ = self.run_main("testmerge", [])
        self.assertEqual(lines["same_as_base"], "false")
        self.add_changelogs.assert_called_once()

    def test_an_empty_set_on_another_set_is_that_set(self):
        waiting = self.pr(1, {"code/b.dm": "b2\n"})._replace(approved=False)
        lines, _ = self.run_main("testmerge-experimental", [waiting])
        self.assertIn("ставит `Testmerge Experimental` заново", json.loads(lines["result"])["skipped"][0]["reason"])
        self.add_changelogs.assert_not_called()
        self.assertEqual((lines["same_as_base"], lines["sha"]), ("true", self.git("rev-parse", "HEAD")))

    def test_a_set_on_another_set_with_a_pull_request_is_tested(self):
        lines, _ = self.run_main("testmerge-experimental", [self.pr(1, {"code/b.dm": "b2\n"})])
        self.assertEqual(lines["same_as_base"], "false")

    def test_a_set_on_another_set_keeps_what_that_one_has(self):
        first = self.pr(1, {"code/a.dm": "a1\n"}, login="author", body=":cl:\nadd: first\n/:cl:")
        second = self.pr(2, {"code/b.dm": "b2\n"}, login="author", body=":cl:\nadd: second\n/:cl:")
        base = self.run_main("testmerge", [first])[0]["sha"]
        lines, _ = self.run_main("testmerge-experimental", [second])
        self.git("merge-base", "--is-ancestor", base, lines["sha"], cwd=self.tree)
        self.assertEqual([(self.tree / f"code/{name}.dm").read_text() for name in "ab"], ["a1\n", "b2\n"])
        entries = "".join(path.read_text() for path in (self.tree / "html/changelogs/archive").iterdir())
        self.assertEqual((entries.count("first"), entries.count("second")), (1, 1))

    def test_ignores_hooks(self):
        self.git("clone", "--quiet", str(self.origin), str(self.tree), cwd=self.origin.parent)
        hook = self.tree / ".git/hooks/pre-commit"
        hook.parent.mkdir(exist_ok=True)
        hook.write_text("#!/bin/sh\nexit 1\n")
        hook.chmod(0o755)
        pr = self.pr(1, {"code/a.dm": "a1\n"})
        with redirect_stdout(io.StringIO()):
            merged, _ = build_set.build_set(self.tree, [pr], sets.SETS[0])
        self.assertEqual(merged, [pr])

    def test_changelogs(self):
        body = ":cl:\nadd: Добав\x07лена \"вещь\"\n/:cl:\n"
        prs = [
            self.pr(1, {"code/a.dm": "a1\n", ".gitignore": "html\n"}, login="author", body=body),
            self.pr(2, {"code/b.dm": "b2\n"}, login="author", body="no block"),
        ]
        self.build(*prs)
        with redirect_stdout(io.StringIO()):
            build_set.add_changelogs(self.tree, prs)
        self.assertEqual(self.subjects()[-1], "Automatic changelog generation for testmerge")
        archive = "".join(path.read_text("utf-8") for path in (self.tree / "html/changelogs/archive").glob("*.yml"))
        self.assertIn('Добавлена "вещь" (PR #1)', archive)
        self.assertEqual(list((self.tree / "html/changelogs").glob("AutoChangeLog*")), [])


class AttributesTest(unittest.TestCase):
    def test_every_driver_is_in_use(self):
        lines = (build_set.TOOLS.parent / ".gitattributes").read_text("utf-8").splitlines()
        used = {line.partition(" merge=")[2] for line in lines}
        self.assertLessEqual(set(build_set.MERGE_DRIVERS), used)


class StartTest(unittest.TestCase):
    def test_starts_with_the_command_of_the_workflow(self):
        root = Path(__file__).resolve().parents[2]
        command = re.search(r"run: python (.*)worker/(tools/testmerge/build_set\.py) tree\n", (root / ".github/workflows/testmerge_set.yml").read_text("utf-8"))
        run = subprocess.run(
            [sys.executable, *command[1].split(), str(root / command[2]), "tree"],
            env={"PATH": os.environ["PATH"]}, capture_output=True, text=True, encoding="utf-8",
        )
        # It stops at the first missing variable, after its imports.
        self.assertIn("KeyError: 'GITHUB_REPOSITORY'", run.stderr)


class GhApiTest(unittest.TestCase):
    def call(self, answer, **kwargs):
        with mock.patch.object(gh.subprocess, "run") as run:
            run.return_value.stdout = answer
            return gh.gh_api("path", "--method", "POST", **kwargs), run.call_args

    def test_sends_data_on_stdin(self):
        answer, call = self.call('{"id": 1}', data={"body": "@text"})
        self.assertEqual(answer, {"id": 1})
        self.assertEqual(call.args[0], ["gh", "api", "--method", "POST", "path", "--input", "-"])
        self.assertEqual(json.loads(call.kwargs["input"]), {"body": "@text"})

    def test_empty_answer_without_data(self):
        answer, call = self.call("")
        self.assertIsNone(answer)
        self.assertNotIn("--input", call.args[0])


class CollectPrsTest(unittest.TestCase):
    def test_reads_every_page_and_sorts(self):
        def pull(number):
            return {
                "title": f"Title {number}", "body": None, "user": {"login": "author"},
                "head": {"sha": f"sha{number}"}, "base": {"ref": "master220"},
            }

        def gh_api(path, *args):
            if path == "repos/o/r/issues":
                self.assertIn("--paginate", args)
                self.assertIn(f"labels={testmerge_set.label}", args)
                self.assertIn("state=open", args)
                own = [{"name": "Fix"}, {"name": testmerge_set.label}]
                both = [{"name": one.label} for one in sets.SETS]
                return [
                    [{"number": 9, "pull_request": {}, "labels": own}, {"number": 5, "labels": own}],
                    [{"number": 3, "pull_request": {}, "labels": own}, {"number": 7, "pull_request": {}, "labels": both}],
                ]
            if path.startswith("repos/o/r/pulls/"):
                return pull(int(path.rsplit("/", 1)[1]))
            failed = path == "repos/o/r/commits/approved9/check-runs"
            return {"check_runs": [CiFailedTest.run_of("failure" if failed else "success")]}

        approved = {3: [], 7: ["approved7"], 9: ["older9", "approved9"]}
        testmerge_set = sets.SETS[1]
        with (
            mock.patch.object(build_set, "gh_api", gh_api),
            mock.patch.object(approval, "gh_api", gh_api),
            mock.patch.object(build_set, "approved_commits", lambda repo, one, number: approved[number] if one == testmerge_set else []),
        ):
            prs = build_set.collect_prs("o/r", testmerge_set, True)
        self.assertEqual(prs, [
            PullRequest(3, "Title 3", "sha3", "author", "", "master220", False, False),
            PullRequest(9, "Title 9", "approved9", "author", "", "master220", True, True),
        ])
        testmerge_set, approved = sets.SETS[0], {3: [], 7: ["approved7"], 9: []}
        with (
            mock.patch.object(build_set, "gh_api", gh_api),
            mock.patch.object(approval, "gh_api", gh_api),
            mock.patch.object(build_set, "approved_commits", lambda repo, one, number: approved[number]),
        ):
            prs = build_set.collect_prs("o/r", testmerge_set, True)
            self.assertEqual([pr.number for pr in prs], [3, 7, 9])
            # Number 7 has an approval of an older commit, and the others have none.
            prs = build_set.collect_prs("o/r", testmerge_set, False)
        self.assertEqual([(pr.sha, pr.approved) for pr in prs], [("sha3", True), ("sha7", True), ("sha9", True)])


class SetsTest(unittest.TestCase):
    def find(self, branch, message):
        commit = {"sha": "head", "commit": {"message": message}, "parents": [{"sha": "parent"}]}
        with mock.patch.object(sets, "gh_api", lambda path: {"repos/o/r/branches/" + branch: {"commit": commit}}[path]):
            return sets.find_base("o/r", branch)

    def test_a_set_on_another_set_starts_below_the_production_commit(self):
        self.assertEqual(self.find("testmerge", sets.PRODUCTION_COMMIT), ("head", "parent"))
        self.assertEqual(self.find("testmerge", "Something else"), ("head", "head"))
        self.assertEqual(self.find("master220", sets.PRODUCTION_COMMIT), ("head", "head"))

    def test_main_tells_the_workflow(self):
        with (
            mock.patch.dict(os.environ, {"GITHUB_REPOSITORY": "o/r", "SET": "testmerge-experimental"}),
            mock.patch.object(sets, "find_base", return_value=("head", "parent")) as find,
            mock.patch.object(sets, "append_to") as append_to,
        ):
            sets.main()
        find.assert_called_once_with("o/r", "testmerge")
        append_to.assert_called_once_with("GITHUB_OUTPUT", "head=head\nsha=parent")

    def test_a_base_that_moved_stops_the_build(self):
        env = {"GITHUB_REPOSITORY": "o/r", "SET": "testmerge-experimental"}
        for expected in ("", "head"):
            with mock.patch.dict(os.environ, env | {"BASE_SHA": expected}), mock.patch.object(sets, "find_base", return_value=("head", "parent")):
                sets.main()
        with (
            mock.patch.dict(os.environ, env | {"BASE_SHA": "older"}),
            mock.patch.object(sets, "find_base", return_value=("head", "parent")),
            self.assertRaisesRegex(SystemExit, "Start a new run"),
        ):
            sets.main()

    def test_the_workflows_know_every_set(self):
        folder = Path(__file__).resolve().parents[2] / ".github/workflows"
        worker, approval, stale = (
            (folder / name).read_text("utf-8") for name in ("testmerge.yml", "testmerge_approval.yml", "stale.yml")
        )
        self.assertIn(f'git commit --quiet -m "{sets.PRODUCTION_COMMIT}" -- paradise.dme\n', (folder / "testmerge_set.yml").read_text("utf-8"))
        self.assertEqual(re.findall(r"^      set: (.*)$", worker, re.MULTILINE), [one.branch for one in sets.SETS])
        for one in sets.SETS[1:]:
            job = re.search(rf"\n  {one.branch.replace('-', '_')}:\n(.*?)(?=\n\n|\Z)", worker, re.DOTALL)[1]
            base = one.base.replace("-", "_")
            self.assertIn(f"    needs: {base}\n", job)
            self.assertIn(f"    if: ${{{{ !cancelled() && needs.{base}.outputs.published_sha != '' }}}}\n", job)
            self.assertIn(f"base_sha: ${{{{ needs.{base}.outputs.published_sha }}}}\n", job)
            self.assertIn(f"base_approvals: ${{{{ needs.{base}.outputs.approvals }}}}\n", job + "\n")
        exempt = re.search(r'exempt-pr-labels: "(.*)"', stale)[1].split(",")
        for one in sets.SETS:
            self.assertIn(one.label, exempt)
            self.assertIn(f"github.event.label.name == '{one.label}' ||", approval)
            self.assertIn(f"contains(github.event.pull_request.labels.*.name, '{one.label}')", approval)

    def test_only_the_button_starts_the_worker(self):
        folder = Path(__file__).resolve().parents[2] / ".github/workflows"
        self.assertRegex((folder / "testmerge.yml").read_text("utf-8"), r"\non:\n  workflow_dispatch:\n    inputs:\n(      .*\n)+\n")
        self.assertIn("\non:\n  workflow_call:\n", (folder / "testmerge_set.yml").read_text("utf-8"))

    def test_the_set_gets_the_base_of_its_run(self):
        text = (Path(__file__).resolve().parents[2] / ".github/workflows/testmerge_set.yml").read_text("utf-8")
        self.assertIn("BASE_SHA: ${{ inputs.base_sha }}\n        run: python3 worker/tools/testmerge/sets.py\n", text)
        self.assertIn("BASE_APPROVALS: ${{ inputs.base_approvals }}\n          REQUIRE_ALL: ${{ inputs.require_all }}\n        run: python worker/tools/testmerge/build_set.py tree\n", text)
        self.assertIn("approvals:\n        value: ${{ jobs.build.outputs.approvals }}\n", text)

    def test_who_reads_the_switch_and_what_keeps_a_stopped_set_back(self):
        folder = Path(__file__).resolve().parents[2] / ".github/workflows"
        worker, one_set = ((folder / name).read_text("utf-8") for name in ("testmerge.yml", "testmerge_set.yml"))
        # The called workflow may not ask for more than its caller has.
        self.assertRegex(worker, r"permissions: &set_permissions\n(      .*\n)*      actions: read\n")
        build, publish = (re.search(rf"\n  {job}:\n(.*?)(?=\n\n  \S)", one_set, re.DOTALL)[1] for job in ("build", "publish"))
        self.assertRegex(build, r"    permissions:\n(      .*\n)*      actions: read\n")
        # A set without pull requests of its own that was stopped is the same as its base, and CI doesn't hold it back.
        self.assertIn("needs.build.result == 'success' && needs.build.outputs.same_as_base == 'true'", publish)

    def test_the_next_set_starts_after_the_mark(self):
        text = (Path(__file__).resolve().parents[2] / ".github/workflows/testmerge_set.yml").read_text("utf-8")
        self.assertIn("published_sha:\n        value: ${{ jobs.publish.outputs.finished_sha }}\n", text)
        self.assertIn("finished_sha: ${{ steps.finish.outputs.sha }}\n", text)
        # Without a condition of its own, the step runs only when the ones before it passed.
        self.assertIn("        id: finish\n        run: echo ", text)
        self.assertLess(text.index("name: Mark the commit as tested"), text.index("id: finish\n"))

    def test_who_moves_the_branches_and_who_marks_the_set(self):
        folder = Path(__file__).resolve().parents[2] / ".github/workflows"
        worker, stable = ((folder / name).read_text("utf-8") for name in ("testmerge_set.yml", "stable.yml"))

        def step(text, name):
            return re.search(rf"      - name: {name}\n(.*?)(?=\n      - |\n  \S|\Z)", text, re.DOTALL)[1]

        # Only the app may change these branches, and Deploy accepts the mark only from the workflow token's account.
        self.assertIn("GH_TOKEN: ${{ steps.app.outputs.token }}\n", step(worker, "Push"))
        self.assertIn("GH_TOKEN: ${{ github.token }}\n", step(worker, "Mark the commit as tested"))
        self.assertIn("APP_TOKEN: ${{ steps.app.outputs.token }}\n", step(stable, "Move stable"))
        self.assertIn('GH_TOKEN=$APP_TOKEN gh api --silent -X PATCH "$repo/git/refs/heads/stable"', step(stable, "Move stable"))


class CiFailedTest(unittest.TestCase):
    @staticmethod
    def run_of(conclusion, completed_at="2026-01-01T00:00:00Z"):
        return {"status": "completed", "conclusion": conclusion, "completed_at": completed_at}

    def test_only_a_finished_failure_counts(self):
        running = {"status": "in_progress", "conclusion": None, "completed_at": None}
        self.assertFalse(build_set.ci_failed([]))
        self.assertFalse(build_set.ci_failed([running]))
        self.assertFalse(build_set.ci_failed([self.run_of("success")]))
        self.assertFalse(build_set.ci_failed([self.run_of("cancelled")]))
        self.assertTrue(build_set.ci_failed([running, self.run_of("failure")]))

    def test_newest_run_wins(self):
        old, new = "2026-01-01T00:00:00Z", "2026-01-02T00:00:00Z"
        self.assertFalse(build_set.ci_failed([self.run_of("success", new), self.run_of("failure", old)]))
        self.assertTrue(build_set.ci_failed([self.run_of("success", old), self.run_of("failure", new)]))


class ConflictReasonTest(unittest.TestCase):
    def test_lists_five_files(self):
        reason = build_set.conflict_reason([f"f{index}`" for index in range(7)], sets.SETS[0])
        self.assertIn("`f0'`, `f1'`, `f2'`, `f3'`, `f4'` и ещё 2.", reason)
        self.assertNotIn("ещё", build_set.conflict_reason(["f0"], sets.SETS[0]))

    def test_cuts_long_names(self):
        self.assertLess(len(build_set.conflict_reason(["f" * 4000] * 5, sets.SETS[1])), 1200)


class CommentTest(unittest.TestCase):
    SKIPPED = {"number": 2, "sha": "0123456789", "reason": "why"}
    MARKER = comment.marker("testmerge")

    def run_main(self, result, comments, branch="testmerge", labels=None, stopped="false"):
        """Runs main with the given comments per pull request. Returns the write calls."""
        calls = []
        labels = [sets.named(branch).label] if labels is None else labels

        def gh_api(path, *args, data=None):
            if path.endswith("/labels?per_page=100"):
                return [{"name": name} for name in ["Fix", *labels]]
            if "GET" in args:
                self.assertIn("--paginate", args)
                return [[], comments.get(int(path.split("/")[-2]), [])]
            if path.endswith("/404"):
                raise subprocess.CalledProcessError(1, "gh")
            calls.append((args[1], path, data and data["body"]))

        env = {"GITHUB_REPOSITORY": "o/r", "SET": branch, "RESULT": json.dumps(result), "STOPPED": stopped}
        with mock.patch.dict(os.environ, env), mock.patch.object(comment, "gh_api", gh_api):
            try:
                comment.main()
            except SystemExit as error:
                calls.append(str(error))
        return calls

    @staticmethod
    def old(body, login="github-actions[bot]", number=7):
        return {"id": number, "body": body, "user": {"login": login}}

    def test_new_skip_gets_a_comment(self):
        body = comment.comment_body("testmerge", "0123456789", "why")
        self.assertIn("`0123456`", body)
        self.assertIn("why", body)
        deleted_user = {"id": 9, "body": self.MARKER, "user": None}
        others = [self.old(self.MARKER, login="someone"), self.old("other text"), deleted_user]
        self.assertEqual(
            self.run_main({"merged": [1], "skipped": [self.SKIPPED]}, {2: others}),
            [("POST", "repos/o/r/issues/2/comments", body)],
        )

    def test_same_reason_changes_nothing(self):
        same = self.old(comment.comment_body("testmerge", "0123456789", "why"))
        self.assertEqual(self.run_main({"merged": [], "skipped": [self.SKIPPED]}, {2: [same]}), [])

    def test_new_reason_edits_the_comment(self):
        other = self.old(comment.comment_body("testmerge", "0123456789", "another"))
        self.assertEqual(
            self.run_main({"merged": [], "skipped": [self.SKIPPED]}, {2: [other]}),
            [("PATCH", "repos/o/r/issues/comments/7", comment.comment_body("testmerge", "0123456789", "why"))],
        )

    def test_merged_loses_only_its_own_comment(self):
        comments = [self.old(self.MARKER), self.old(self.MARKER, login="someone", number=8)]
        self.assertEqual(
            self.run_main({"merged": [2], "skipped": []}, {2: comments}),
            [("DELETE", "repos/o/r/issues/comments/7", None)],
        )

    def test_a_stopped_build_only_tells_the_ones_left_out(self):
        comments = {1: [self.old(self.MARKER)]}
        self.assertEqual(
            self.run_main({"merged": [1], "skipped": [self.SKIPPED]}, comments, stopped="true"),
            [("POST", "repos/o/r/issues/2/comments", comment.comment_body("testmerge", "0123456789", "why"))],
        )

    def test_a_stopped_build_comments_only_from_the_default_branch(self):
        text = (Path(__file__).resolve().parents[2] / ".github/workflows/testmerge_set.yml").read_text("utf-8")
        self.assertIn("github.ref == 'refs/heads/master220' && needs.build.outputs.stopped == 'true')\n", text)
        self.assertIn("      stopped: ${{ steps.build.outputs.stopped }}\n", text)
        self.assertIn("          STOPPED: ${{ needs.build.outputs.stopped }}\n", text)

    def test_merged_loses_the_comment_of_another_set(self):
        comments = [self.old(comment.comment_body("testmerge-experimental", "0123456789", "why"))]
        self.assertEqual(
            self.run_main({"merged": [2], "skipped": []}, {2: comments}),
            [("DELETE", "repos/o/r/issues/comments/7", None)],
        )

    def test_skipped_loses_the_comment_of_another_set(self):
        old = [self.old(comment.comment_body("testmerge", "0123456789", "why"))]
        self.assertEqual(self.run_main({"merged": [], "skipped": [self.SKIPPED]}, {2: old}, "testmerge-experimental"), [
            ("DELETE", "repos/o/r/issues/comments/7", None),
            ("POST", "repos/o/r/issues/2/comments", comment.comment_body("testmerge-experimental", "0123456789", "why")),
        ])

    def test_a_pull_request_that_left_the_set_is_not_touched(self):
        comments = {number: [self.old(comment.comment_body("testmerge", "0123456789", "new"))] for number in (1, 2)}
        for labels in (["Testmerge"], ["Testmerge", "Testmerge Experimental"], []):
            result = {"merged": [1], "skipped": [self.SKIPPED]}
            self.assertEqual(self.run_main(result, comments, "testmerge-experimental", labels), [], labels)

    def test_comment_of_the_second_set(self):
        self.assertEqual(
            self.run_main({"merged": [], "skipped": [self.SKIPPED]}, {}, "testmerge-experimental"),
            [("POST", "repos/o/r/issues/2/comments", comment.comment_body("testmerge-experimental", "0123456789", "why"))],
        )

    def test_one_failure_does_not_stop_the_rest(self):
        comments = {1: [self.old(self.MARKER, number=404)]}
        calls = self.run_main({"merged": [1], "skipped": [self.SKIPPED]}, comments)
        self.assertEqual([call[0] for call in calls[:-1]], ["POST"])
        self.assertIn("#1", calls[-1])


class SummaryTest(unittest.TestCase):
    def test_escapes_titles(self):
        pr = PullRequest(1, "<img src=x> | a", "0123456789", login="author")
        text = build_set.summary("o/r", sets.SETS[0], "b" * 40, "c" * 40, [pr], [build_set.Skipped(pr, "why")], True)
        self.assertNotIn("<img", text)
        self.assertEqual(text.count("&lt;img src=x&gt; &#124; a"), 2)


if __name__ == "__main__":
    unittest.main()
