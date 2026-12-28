"""Checks that the includes of paradise.dme are in Dream Maker's order. A misplaced one makes unrelated pull requests conflict.

Usage: python tools/ci/check_dme_order.py [file]
"""

import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from dme import INCLUDE, find_double, order_key


def find_error(lines):
    """The number of a line that breaks the order and what is wrong with it, or None."""
    numbers = [number for number, line in enumerate(lines, 1) if line.startswith(INCLUDE)]
    found = [lines[number - 1].rstrip() for number in numbers]
    double = find_double(found)
    if double:
        last = len(found) - 1 - found[::-1].index(double)
        return numbers[last], f"{double} is included twice."

    ordered = sorted(found, key=order_key)
    for position, (line, expected) in enumerate(zip(found, ordered)):
        if line != expected:
            # Either this line is too early or the expected one is too late: the one that is further from its place.
            late = found.index(expected)
            misplaced, at = (line, position) if ordered.index(line) > late else (expected, late)
            place = ordered.index(misplaced)
            where = f"after {ordered[place - 1]}" if place else "first"
            return numbers[at], f"{misplaced} is out of order, it goes {where}. Files go before folders, both by name."
    return None


def main(path="paradise.dme"):
    error = find_error(Path(path).read_text("utf-8").splitlines())
    if not error:
        print(f"The includes of {path} are in order.")
        return 0
    number, message = error
    if os.getenv("GITHUB_ACTIONS") == "true":
        print(f"::error file={path},line={number},title=DME Include Order::{message}")
    else:
        print(f"{path}:{number}: {message}")
    return 1


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
