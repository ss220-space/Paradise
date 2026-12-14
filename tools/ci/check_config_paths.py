"""Checks that DM code reads config files through `config.directory`, not a hard-coded `config/` path.

Run from the repo root: python tools/ci/check_config_paths.py [--code-dir code]

A `"config/` string literal in a `.dm` file under the code folder fails, so that tests and a
config reload can point the game at another folder. `code/tests` is skipped: tests write their
own fixtures. A single-quoted `'config/...'` resource is compiled into the game, not read at
runtime, and is not checked.
"""
import argparse
import os
import sys
from dataclasses import dataclass

DEFAULT_CODE_DIR = "code"
SKIPPED_SUBDIRS = ("tests",)
LITERAL = '"config/'


@dataclass(frozen=True)
class Failure:
    filename: str
    lineno: int

    def __str__(self):
        return f'{self.filename}:{self.lineno}: hard-coded "config/ path; read the file from "[config.directory]/..." instead'


def check(code_dir):
    """Returns a Failure for each line under `code_dir` that holds a `"config/` literal, in path and line order."""
    skipped = {os.path.normpath(os.path.join(code_dir, subdir)) for subdir in SKIPPED_SUBDIRS}
    failures = []
    for dirpath, dirnames, filenames in os.walk(code_dir):
        dirnames[:] = sorted(name for name in dirnames if os.path.normpath(os.path.join(dirpath, name)) not in skipped)
        for basename in sorted(filenames):
            if not basename.endswith(".dm"):
                continue
            filename = os.path.join(dirpath, basename)
            with open(filename, encoding="utf-8", errors="replace") as file:
                for lineno, line in enumerate(file, 1):
                    if LITERAL in line:
                        failures.append(Failure(filename, lineno))
    return failures


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--code-dir", default=DEFAULT_CODE_DIR, help=f"folder with the DM code (default {DEFAULT_CODE_DIR})")
    args = parser.parse_args(argv)

    if not os.path.isdir(args.code_dir):
        print(f"check_config_paths: {args.code_dir} is not a folder")
        return 1
    failures = check(args.code_dir)
    for failure in failures:
        print(failure)
    if not failures:
        print("check_config_paths: no errors")
        return 0
    print(f"check_config_paths: {len(failures)} error(s)")
    return 1


if __name__ == "__main__":
    sys.exit(main())
