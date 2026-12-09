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


if __name__ == "__main__":
    unittest.main()
