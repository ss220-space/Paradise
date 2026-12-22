"""Fail when two COMSIG_ defines share one signal string.

Components are keyed by the signal string, so two names with the same string
are one signal: sending either one runs the handlers registered for both.
"""
import glob
import os
import re
import sys

RED = "\033[0;31m"
GREEN = "\033[0;32m"
NC = "\033[0m"

SIGNAL_DEFINE_RE = re.compile(r'^\s*#define\s+(COMSIG_\w+)(?:\(([^)]*)\))?\s+"([^"]*)"')


def normalize_signal(signal: str, params: str | None) -> str:
    """Replace each `[param]` in a macro's string with its position, so `"a_[x]"` and `"a_[y]"` compare equal."""
    if not params:
        return signal
    for index, param in enumerate(name.strip() for name in params.split(",")):
        signal = signal.replace(f"[{param}]", f"[${index + 1}]")
    return signal


def print_error(message: str, filename: str, line_number: int):
    if os.getenv("GITHUB_ACTIONS") == "true":
        print(f"::error file={filename},line={line_number},title=Check signal strings::{filename}:{line_number}: {message}")
    else:
        print(f"{filename}:{line_number}: {RED}{message}{NC}")


def collect_signal_defines(root: str):
    """Return {signal string: [(name, file, line), ...]} for every COMSIG_ define or macro with a string value."""
    defines = {}
    for path in sorted(glob.glob(os.path.join(root, "code", "**", "*.dm"), recursive=True)):
        with open(path, encoding="utf-8-sig", errors="replace") as file:
            for line_number, line in enumerate(file, start=1):
                match = SIGNAL_DEFINE_RE.match(line)
                if not match:
                    continue
                name, params, signal = match.groups()
                defines.setdefault(normalize_signal(signal, params), []).append((name, os.path.relpath(path, root), line_number))
    return defines


def main():
    defines = collect_signal_defines(".")
    failed = False
    for signal, entries in defines.items():
        names = {name for name, _, _ in entries}
        if len(names) < 2:
            continue
        failed = True
        first_name, first_file, first_line = entries[0]
        for name, filename, line_number in entries[1:]:
            if name == first_name:
                continue
            print_error(
                f'{name} uses the signal string "{signal}" already used by {first_name} ({first_file}:{first_line}); give each signal its own string',
                filename,
                line_number,
            )
    if failed:
        sys.exit(1)
    print(f"{GREEN}No COMSIG_ defines share a signal string.{NC}")


if __name__ == "__main__":
    main()
