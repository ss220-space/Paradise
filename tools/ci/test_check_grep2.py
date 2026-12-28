"""Self-test for the patterns in check_grep2.py. Run from the repo root: python tools/ci/test_check_grep2.py"""
import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_grep2

RAW_WRITES = [
    "blackboard[key] = value",
    "blackboard[key]=value",
    "controller.blackboard[key] = null",
    "blackboard[BB_TARGET] += 1",
    "blackboard[BB_TARGET] -= 1",
    "blackboard[BB_TARGET] *= 2",
    "blackboard[BB_TARGET] /= 2",
    "blackboard[BB_TARGET] %= 2",
    "blackboard[BB_TARGET] %%= 2",
    "blackboard[BB_TARGET] |= FLAG",
    "blackboard[BB_TARGET] &= FLAG",
    "blackboard[BB_TARGET] ^= FLAG",
    "blackboard[BB_TARGET] <<= 1",
    "blackboard[BB_TARGET] >>= 1",
    "blackboard[BB_TARGET] ||= list()",
    "blackboard[BB_TARGET] &&= x",
    "blackboard[BB_TARGET] := x",
    "blackboard[BB_TARGET]++",
    "blackboard[BB_TARGET]--",
    "++blackboard[BB_TARGET]",
    "--controller.blackboard[BB_TARGET]",
    "++controller.pawn.ai_controller.blackboard[BB_TARGET]",
    "++ai_controller?.blackboard[BB_TARGET]",
    "blackboard[BB_LIST][index] = x",
    "blackboard[keys[i]] = x",
    "controller.blackboard[keys[i]][j] += 1",
]

READS = [
    "if(blackboard[key] == 1)",
    "if(blackboard[key] != null)",
    "if(blackboard[key] <= 2)",
    "if(blackboard[key] >= 2)",
    "x = blackboard[key] + 1",
    "var/atom/target = controller.blackboard[BB_TARGET]",
    "if(blackboard[keys[i]] == x)",
    "return blackboard[key]",
    "set_blackboard_key(BB_TARGET, blackboard[BB_OTHER])",
    "if(blackboard[key] < 2 || blackboard[key] > 5)",
    "if(blackboard[key] ~= x)",
    "blackboard[key].x = 1",
    "blackboard[key]:x = 1",
]


class RawBlackboardWritePattern(unittest.TestCase):
    def test_writes_match(self):
        for line in RAW_WRITES:
            with self.subTest(line=line):
                self.assertIsNotNone(check_grep2.RAW_BLACKBOARD_WRITE.search(line))

    def test_reads_do_not_match(self):
        for line in READS:
            with self.subTest(line=line):
                self.assertIsNone(check_grep2.RAW_BLACKBOARD_WRITE.search(line))


class RawBlackboardWriteCheck(unittest.TestCase):
    def run_check(self, lines, filename="code/datums/ai/test_file.dm"):
        return check_grep2.check_raw_blackboard_writes(lines, filename)

    def test_reports_line_number(self):
        failures = self.run_check(["/proc/a()", "\tvar/x = blackboard[key]", "\tblackboard[key] = 1"])
        self.assertEqual([failure.lineno for failure in failures], [3])

    def test_writes_in_comments_are_ignored(self):
        lines = [
            "// blackboard[key] = 1",
            "/* blackboard[key] = 1",
            "/* nested */ blackboard[key] = 1",
            "*/",
        ]
        self.assertEqual(self.run_check(lines), [])

    def test_owner_file_is_exempt(self):
        self.assertEqual(self.run_check(["\tblackboard[key] = 1"], check_grep2.RAW_BLACKBOARD_WRITE_OWNER), [])

    def test_code_after_block_comment_is_checked(self):
        failures = self.run_check(["/* note */ blackboard[key] = 1", "/* a", "*/ blackboard[key] = 1"])
        self.assertEqual([failure.lineno for failure in failures], [1, 3])

    def test_comment_marker_in_string_is_text(self):
        failures = self.run_check(['desc = "a /* b"', "blackboard[key] = 1"])
        self.assertEqual([failure.lineno for failure in failures], [2])

    def test_code_after_long_string_is_checked(self):
        failures = self.run_check(['desc = {"a', 'b"}; blackboard[key] = 1'])
        self.assertEqual([failure.lineno for failure in failures], [2])

    def test_owner_path_is_normalised(self):
        self.assertEqual(self.run_check(["\tblackboard[key] = 1"], "./" + check_grep2.RAW_BLACKBOARD_WRITE_OWNER), [])

    def test_allowlisted_line_is_exempt_once(self):
        with tempfile.TemporaryDirectory() as tmp:
            allowlist = os.path.join(tmp, "allowlist.txt")
            with open(allowlist, "w", encoding="UTF-8") as file:
                file.write("# header\ncode/a.dm:blackboard[key] = 1\ncode/a.dm:blackboard[key] = 1\n")
            with mock.patch.object(check_grep2, "RAW_BLACKBOARD_WRITE_ALLOWLIST", allowlist):
                self.assertEqual(self.run_check(["\tblackboard[key] = 1"] * 2, "code/a.dm"), [])
                self.assertEqual(len(self.run_check(["\tblackboard[key] = 1"] * 3, "./code/a.dm")), 1)
                self.assertEqual(len(self.run_check(["\tblackboard[key] = 1"], "code/b.dm")), 1)


DIRECT_DELS = [
    "\tdel(thing)",
    "\tdel (thing)",
    "\tdel thing",
    "\tif(thing) del(thing)",
    "\tthing ? foo() : del(thing)",
    "#define KILL(thing) do { del(thing); } while(FALSE)",
    "#define KILL del",
    "\tdel(client)",
    "\tdel(src)/* why */;\\",
    "\t/* why */del(src)",
    "\tlog(\"a\"); del(thing)",
    "\tlog('a.ogg'); del(thing)",
    "\tlog(\"[a[\"b\"]] \\\" c\"); del(thing)",
    "\tlog(\"[del(thing)]\")",
    "\tlog(@\"[a\"); del(thing)",
    "\tlog(@\"a\\\"); del(thing)",
    "\tlog(@{\"[a\" \\\"}); del(thing)",
]

NOT_DIRECT_DELS = [
    "\tqdel(thing)",
    "\tfoo_del(thing)",
    "\tthing.do_del(1)",
    "/datum/proc/foo_del(thing)",
    "\tvar/delay = deltimer(id)",
    "\tfoo() // del(thing)",
    "\tfoo() /* del(thing) */",
    "\tlog(\"del(thing)\")",
    "\tlog(\"\\[del(thing)\")",
    "\tlog(\"[thing] del(thing) [thing]\")",
    "\tlog(\"\\\" del(thing)\")",
    "\tlog({\"del(thing)\"})",
    "\tlog(@\"[del(thing)]\")",
    "\tlog(@{\"[del(thing)] \" del(thing)\"})",
    "\ticon = 'icons/del.dmi'",
    "\thtml += \"<del class='[color]'>[rank]</del>\"",
]


class DirectDelCheck(unittest.TestCase):
    def run_check(self, lines, filename="code/datums/test_file.dm"):
        return [failure.lineno for failure in check_grep2.check_direct_del(lines, filename)]

    def test_calls_are_found(self):
        for line in DIRECT_DELS:
            with self.subTest(line=line):
                self.assertEqual(self.run_check([line + "\n"]), [1])

    def test_other_text_is_ignored(self):
        for line in NOT_DIRECT_DELS:
            with self.subTest(line=line):
                self.assertEqual(self.run_check([line + "\n"]), [])

    def test_text_over_several_lines(self):
        cases = {
            "comment": ["/* a\n", "del(a)\n", "del(a) */ del(b)\n", "del(c)\n"],
            "long string": ["x = {\"a\n", "del(a)\n", "del(a) \"} + del(b)\n", "del(c)\n"],
            "raw long string": ["x = @{\"[a\n", "del(a) \\\n", "[del(a)]\\\"} + del(b)\n", "del(c)\n"],
            "continued string": ["x = \"a \\\n", "del(a) \\\n", "del(a) \" + del(b)\n", "del(c)\n"],
        }
        for name, lines in cases.items():
            with self.subTest(name):
                self.assertEqual(self.run_check(lines), [3, 4])

    def test_expression_in_a_continued_string(self):
        self.assertEqual(self.run_check(["x = \"a [foo( \\\n", "del(a))]\"\n"]), [2])

    def test_unclosed_quote_ends_with_its_line(self):
        self.assertEqual(self.run_check(["#error say \"a\n", "\tdel(a)\n"]), [2])
        self.assertEqual(self.run_check(["#define A don't \\\n", "\tdel(a)\n"]), [2])

    def test_unclosed_bracket_in_a_long_string_ends_with_its_line(self):
        self.assertEqual(self.run_check(["x = {\"[\n", "del(a)\n", "\"}; del(b)\n"]), [3])

    def test_raw_string_ends_with_its_line(self):
        self.assertEqual(self.run_check(["#define A @\"a \\\n", "\tdel(a)\n"]), [2])

    def test_message_names_the_replacement(self):
        failure = check_grep2.check_direct_del(["\tdel(a)\n"], "code/a.dm")[0]
        self.assertEqual(failure.filename, "code/a.dm")
        self.assertIn("Use qdel()", failure.message)

    def test_allowed_file_has_a_count(self):
        with mock.patch.object(check_grep2, "DIRECT_DEL_ALLOWED", {"code/a.dm": 2}):
            two = ["\tdel(a)\n", "\tfoo()\n", "\tdel(b)\n"]
            self.assertEqual(self.run_check(two, "./code/a.dm"), [])
            self.assertEqual(self.run_check(two + ["\tdel(c)\n"], "code/a.dm"), [1, 3, 4])
            self.assertEqual(self.run_check(["\tdel(a); del(b)\n", "\tdel(c)\n"], "code/a.dm"), [1, 1, 2])
            self.assertEqual(self.run_check(two, "code/b.dm"), [1, 3])
            failure = check_grep2.check_direct_del(two + ["\tdel(c)\n"], "code/a.dm")[0]
            self.assertIn("may have 2 of them (DIRECT_DEL_ALLOWED in tools/ci/check_grep2.py) and has 3", failure.message)

    def test_allowed_counts_match_the_tree(self):
        for path, count in check_grep2.DIRECT_DEL_ALLOWED.items():
            with self.subTest(path), mock.patch.object(check_grep2, "DIRECT_DEL_ALLOWED", {}):
                with open(path, encoding="UTF-8") as code:
                    self.assertEqual(len(self.run_check(code.readlines(), path)), count)

    def test_lint_file_runs_the_check(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "a.dm")
            with open(path, "w", encoding="UTF-8") as file:
                file.write("/proc/a(thing)\n\tdel(thing)\n")
            self.assertEqual([failure.lineno for failure in check_grep2.lint_file(path)], [2])


if __name__ == "__main__":
    unittest.main()
