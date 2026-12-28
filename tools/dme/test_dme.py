"""Self-tests of the .dme tools. Run from any directory: python tools/dme/test_dme.py"""

import io
import os
import shutil
import subprocess
import sys
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import mock

TOOLS = Path(__file__).resolve().parent.parent
sys.path[:0] = [str(TOOLS), str(TOOLS / "ci")]

import check_dme_order
from dme import order_key
from dme.merge_driver import DmeDriver


def dme(names, header="// BEGIN_INCLUDE"):
    return "".join([f"{header}\n", *(f'#include "code\\{name}.dm"\n' for name in names.split()), "// END_INCLUDE\n"])


def merge(base, left, right):
    return DmeDriver().merge(*(io.BytesIO(text.encode()) for text in (base, left, right)))


class MergeTest(unittest.TestCase):
    def check(self, base, left, right, expected):
        for ours, theirs in ((left, right), (right, left)):
            with self.subTest(ours=ours):
                success, text = merge(dme(base), dme(ours), dme(theirs))
                self.assertEqual((success, text.decode()), (True, dme(expected)))

    def test_far_edits(self):
        self.check("a c e g", "a b c e g", "a c e f g", "a b c e f g")

    def test_both_add_in_one_place(self):
        self.check("a d", "a b d", "a c d", "a b c d")

    def test_both_move_a_line_and_one_adds_in_its_old_place(self):
        # The conflict of #9953 and #10103.
        self.check("bed brain bsa body cleaning", "bed body brain bsa cleaning", "bed body brain bsa burn cleaning",
                   "bed body brain bsa burn cleaning")

    def test_a_removed_file_stays_removed(self):
        self.check("a b d", "a d", "a b c d", "a c d")

    def test_both_add_the_same_file(self):
        self.check("a d", "a b d", "a b c d", "a b c d")

    def test_other_lines_stay_a_conflict(self):
        success, text = merge(dme("a"), dme("a", header="#define ONE"), dme("a", header="#define TWO"))
        self.assertFalse(success)
        self.assertIn("<<<<<<< ours\n#define ONE\n=======\n#define TWO\n>>>>>>> theirs\n", text.decode())

    def test_a_line_moved_to_two_places_stays_a_conflict(self):
        # The conflict around b alone would resolve, with x in the file twice.
        success, text = merge(dme("x a b c d e f"), dme("a b1 c x d e f"), dme("a b2 c d e x f"))
        self.assertFalse(success)
        self.assertIn("<<<<<<< ours\n", text.decode())


    def test_a_removed_line_that_the_other_side_moved_stays_a_conflict(self):
        # The conflict around x alone would resolve, with x back in the file.
        self.assertFalse(merge(dme("a x b c d e f"), dme("a n b c d e f"), dme("a m b c d e x f"))[0])

    def test_the_same_file_in_two_spellings_stays_a_conflict(self):
        self.assertFalse(merge(dme("a d"), dme("a B d"), dme("a b d"))[0])
        # One side only changes the case, the other removes the file.
        self.assertFalse(merge(dme("a b d"), dme("a B d"), dme("a d"))[0])

    def test_the_rest_of_the_file_keeps_its_bytes(self):
        def windows(text):
            return text.replace(b"\n", b"\r\n")

        for name, change in {
            "not UTF-8": lambda text: text + b"// \xff\n",
            "other line separators": lambda text: text + "// \x0c \u2028 x\n".encode(),
            "no final newline": lambda text: text + b"// end",
            "Windows line endings": windows,
        }.items():
            with self.subTest(name):
                versions = (io.BytesIO(change(dme(names).encode())) for names in ("a d", "a b d", "a c d"))
                self.assertEqual(DmeDriver().merge(*versions), (True, change(dme("a b c d").encode())))

    def test_a_file_with_marker_lines_stays_a_conflict(self):
        for marker in ("<<<<<<< ours", "||||||| base", "=======", ">>>>>>> theirs"):
            with self.subTest(marker):
                versions = (dme(names) + f"{marker}\n// text\n" for names in ("a d", "a b d", "a c d"))
                self.assertFalse(merge(*versions)[0])

    def test_a_clean_merge_is_the_one_of_git(self):
        # Lines that moved: the default algorithm of git merge-file conflicts here, git merge doesn't.
        moved = [dme(" ".join(names)) for names in ("fghijklnop", "fgklmnohijp", "icfghjklnop")]
        without_newline = [text.rstrip("\n") for text in (dme("a b c d"), dme("a1 b c d"), dme("a b c d1"))]
        for base, left, right in (moved, without_newline):
            with self.subTest(base=base), TemporaryDirectory() as folder:
                def git(*args):
                    subprocess.run(["git", "-C", folder, "-c", "user.name=x", "-c", "user.email=x", "-c", "commit.gpgsign=false", *args],
                                   check=True, stdout=subprocess.DEVNULL)
                path = Path(folder, "x.dme")
                git("init", "--quiet", "--initial-branch=left")
                path.write_text(base)
                git("add", "x.dme")
                git("commit", "--quiet", "-m", "base")
                git("branch", "right")
                path.write_text(left)
                git("commit", "--quiet", "-am", "left")
                git("switch", "--quiet", "right")
                path.write_text(right)
                git("commit", "--quiet", "-am", "right")
                git("switch", "--quiet", "left")
                git("merge", "--quiet", "-m", "merge", "right")
                self.assertEqual(merge(base, left, right), (True, path.read_bytes()))

    def test_works_with_a_git_that_has_no_choice_of_algorithm(self):
        with TemporaryDirectory() as folder:
            old = Path(folder, "git")
            old.write_text(f'#!/bin/sh\ncase "$*" in *--diff-algorithm*) exit 129;; esac\nexec {shutil.which("git")} "$@"\n')
            old.chmod(0o755)
            with mock.patch.dict(os.environ, PATH=folder + os.pathsep + os.environ["PATH"]):
                self.check("a d", "a b d", "a c d", "a b c d")


class OrderTest(unittest.TestCase):
    def test_order(self):
        lines = [f'#include "{name}"' for name in (
            "__odlint.dm", "code\\_a.dm", "code\\a.dm", "code\\a_b.dm", "code\\B.dm", "code\\a\\z.dm",
            "interface\\interface.dm", "interface\\menu.dm", "interface\\a.dmf", "interface\\fonts\\a.dm",
        )]
        self.assertEqual(sorted(reversed(lines), key=order_key), lines)

    def run_check(self, text, github="false"):
        with TemporaryDirectory() as folder, mock.patch.dict(os.environ, GITHUB_ACTIONS=github):
            path = Path(folder, "x.dme")
            path.write_text(text)
            output = io.StringIO()
            with redirect_stdout(output):
                code = check_dme_order.main(str(path))
            return code, output.getvalue().replace(str(path), "x.dme")

    def test_accepts_the_order(self):
        self.assertEqual(self.run_check(dme("a b c")), (0, "The includes of x.dme are in order.\n"))

    def test_names_the_line(self):
        for names, line, misplaced, where in (
            ("a c d e b", 6, "b", 'after #include "code\\a.dm"'),
            ("a e b c d", 3, "e", 'after #include "code\\d.dm"'),
            ("b c d a", 5, "a", "first"),
        ):
            with self.subTest(names=names):
                message = f'#include "code\\{misplaced}.dm" is out of order, it goes {where}. Files go before folders, both by name.\n'
                self.assertEqual(self.run_check(dme(names)), (1, f"x.dme:{line}: {message}"))
                self.assertEqual(self.run_check(dme(names), "true"), (1, f"::error file=x.dme,line={line},title=DME Include Order::{message}"))

    def test_rejects_a_file_included_twice(self):
        for names, line, double in (("a b b c", 4, "b"), ("a b c b", 5, "b"), ("a b B c", 4, "B")):
            with self.subTest(names=names):
                self.assertEqual(self.run_check(dme(names)), (1, f'x.dme:{line}: #include "code\\{double}.dm" is included twice.\n'))


if __name__ == "__main__":
    unittest.main()
