"""Checks that DM code reads config files through `config.directory` and `config_file_path()`.

Run from the repo root: python tools/ci/check_config_paths.py [--code-dir code]

In a `.dm` file under the code folder, these fail:
- a `"config/` string literal, so that tests and a config reload can point the game at another folder;
- a fixed file name after a config folder value, such as `"[config.directory]/motd.txt"`, so that a
  server's untracked `motd.local.txt` can replace the tracked file (`config_file_path()` picks it).
`code/tests` is skipped: tests write their own fixtures. A single-quoted `'config/...'` resource is
compiled into the game, not read at runtime, and is not checked. A folder path (ending in `/`) and
a file name held in a variable (`"[directory]/[filename]"`) pass.
"""
import argparse
import os
import re
import sys
from dataclasses import dataclass

DEFAULT_CODE_DIR = "code"
SKIPPED_SUBDIRS = ("tests",)
LITERAL = '"config/'
# A fixed file name after any bracketed `...directory` value except the log folder: `[config.directory]/motd.txt`,
# `[target_directory]/jobs.txt`, `[ src.directory ]\x.txt`.
FIXED_FILE = re.compile(r'\[\s*(?:[\w.]*\.)?(?!log_directory\b)\w*directory\s*\]\s*[/\\][^"\[\]]*\.\w+"')
RULE_LITERAL = 'hard-coded "config/ path; read the file from "[config.directory]/..." instead'
RULE_FIXED_FILE = "fixed config file path; read it through config_file_path() so a server's .local copy can replace it"


@dataclass(frozen=True)
class Failure:
    filename: str
    lineno: int
    rule: str = RULE_LITERAL

    def __str__(self):
        return f"{self.filename}:{self.lineno}: {self.rule}"


def check(code_dir):
    """Returns a Failure for each line under `code_dir` that breaks a rule, in path and line order."""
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
                    elif FIXED_FILE.search(line):
                        failures.append(Failure(filename, lineno, RULE_FIXED_FILE))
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
