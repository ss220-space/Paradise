#!/usr/bin/env python3
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

from dme import INCLUDE, find_double, includes, order_key
from hooks.merge_frontend import MergeDriver

# git merge-file exits with the number of conflicts, at most 127. Anything above is an error, this one a wrong option.
MAX_CONFLICTS = 127
USAGE_ERROR = 129
LEFT, BASE, RIGHT, END = MARKERS = "<<<<<<< ours", "||||||| base", "=======", ">>>>>>> theirs"


def merge_file(left, base, right, *options):
    """Merges like git merge does. Returns whether there were no conflicts, and the text."""
    with tempfile.TemporaryDirectory() as folder:
        paths = []
        for name, content in (("left", left), ("base", base), ("right", right)):
            paths.append(Path(folder, name))
            paths[-1].write_bytes(content)
        labels = ["-L", "ours", "-L", "base", "-L", "theirs"]
        command = ["git", "merge-file", "-p", *options, *labels, *paths]
        # git merge compares files with this algorithm, git merge-file with another one unless told.
        merge = subprocess.run([*command[:2], "--diff-algorithm=histogram", *command[2:]], capture_output=True)
        if merge.returncode == USAGE_ERROR:
            # Git before 2.44 doesn't know the option.
            merge = subprocess.run(command, capture_output=True)
    if merge.returncode > MAX_CONFLICTS:
        merge.check_returncode()
    return merge.returncode == 0, merge.stdout


def to_lines(content):
    # Joined with \n again, the lines give the same bytes, whatever the encoding and the line endings are.
    return content.decode("utf-8", "surrogateescape").split("\n")


def three_way(left, base, right):
    """What both sides have, plus what either added. A line that either side removed is left out."""
    left, base, right = set(left), set(base), set(right)
    return (left & right) | (left - base) | (right - base)


def merge_includes(left, base, right):
    """Resolves conflicts between #include lines, whose order carries no edits. Returns None when that is not enough."""
    versions = [to_lines(content) for content in (left, base, right)]
    if any(line.rstrip("\r") in MARKERS for lines in versions for line in lines):
        return None
    _, text = merge_file(left, base, right, "--diff3")
    merged, sides, side = [], {}, None
    for line in to_lines(text):
        marker = line.rstrip("\r")
        if marker == LEFT:
            side = "left"
            sides = {"left": [], "base": [], "right": []}
        elif marker == BASE:
            side = "base"
        elif marker == RIGHT:
            side = "right"
        elif marker == END:
            side = None
            if any(not line.startswith(INCLUDE) for lines in sides.values() for line in lines):
                return None
            merged += sorted(three_way(**sides), key=order_key)
        elif side:
            sides[side].append(line)
        else:
            merged.append(line)

    # A line that a side moved far away can be in two places or in none.
    versions = [includes(lines) for lines in versions]
    if Counter(includes(merged)) != Counter(three_way(*versions)):
        return None
    # A file spelled in two ways looks like two files, so a removed one could come back.
    if find_double(set().union(*versions)):
        return None
    return "\n".join(merged).encode("utf-8", "surrogateescape")


class DmeDriver(MergeDriver):
    driver_id = "dme"

    def merge(self, base, left, right):
        versions = left.read(), base.read(), right.read()
        clean, text = merge_file(*versions)
        if clean:
            return True, text
        merged = merge_includes(*versions)
        return merged is not None, text if merged is None else merged


if __name__ == "__main__":
    sys.exit(DmeDriver().main())
