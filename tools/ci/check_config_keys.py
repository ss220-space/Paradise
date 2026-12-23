"""Checks the tracked config files against the DM config entry types.

Run from the repo root: python tools/ci/check_config_keys.py [config/config.txt]

The files checked are the root config file and its `$include` chain, read the way
`/datum/controller/configuration/proc/LoadEntries` reads them. Rules:
1. Every active key line names a config entry the game defines; a `$` line is `$include` or a
   `$reset` of such an entry.
2. A secret entry (`protection` has `CONFIG_ENTRY_SECRET`) has no value on an active line,
   and a commented-out line shows at most the placeholder `CHANGEME`.
3. Every non-abstract config entry appears in these files, active or commented out.
Values are never printed.
"""
import argparse
import os
import re
import sys
from dataclasses import dataclass

DEFAULT_ROOT = "config/config.txt"
DEFAULT_CODE_DIR = "code"
BASE_TYPE = "/datum/config_entry"
# Per-server files that are not tracked, as paths relative to the config folder: they may be missing and are never read.
UNTRACKED_INCLUDES = frozenset({"overrides.txt"})

# A type definition line; DM allows a trailing `//` comment after the path.
TYPE_LINE = re.compile(r"^(/datum/config_entry(?:/\w+)*)\s*(?://.*)?$")
ABSTRACT_ASSIGNMENT = re.compile(r"\babstract_type\s*=\s*(/datum/config_entry(?:/\w+)*)")
# A var override one tab deep inside a type block; deeper lines belong to procs.
PROTECTION_LINE = re.compile(r"^\tprotection\s*=(.*)$")
HIDDEN_FLAG = re.compile(r"\bCONFIG_ENTRY_(?:HIDDEN|SECRET)\b")
SECRET_FLAG = re.compile(r"\bCONFIG_ENTRY_SECRET\b")
# The one value a commented-out secret line may show.
SECRET_PLACEHOLDER = "CHANGEME"
# `# KEY`, `## @KEY value`: an upper-case key, so prose such as `# hub is ...` is not one.
COMMENTED_KEY = re.compile(r"^#+ ?@?([A-Z0-9_]+)(?:\s|$)")
# Any word after the hashes, in any case, for the secret check: a commented-out secret may be written loosely.
COMMENTED_WORD = re.compile(r"^#+\s*@?\s*([A-Za-z0-9_]+)(.*)$")
# A key safe to print; anything else may hold a value glued on with `=`, `:` or a tab.
PRINTABLE_KEY = re.compile(r"^[a-z0-9_]+$")

RULE_INCLUDE = "include"
RULE_UNKNOWN = "unknown key"
RULE_SECRET = "secret value"
RULE_UNDOCUMENTED = "undocumented entry"
RULES = (RULE_INCLUDE, RULE_UNKNOWN, RULE_SECRET, RULE_UNDOCUMENTED)


@dataclass(frozen=True)
class Entry:
    type_path: str
    name: str
    filename: str
    lineno: int
    hidden: bool
    secret: bool


@dataclass(frozen=True)
class Failure:
    filename: str
    lineno: int
    rule: str
    message: str

    def __str__(self):
        return f"{self.filename}:{self.lineno}: {self.message}"


def parent_type(type_path):
    return type_path.rsplit("/", 1)[0]


def read_lines(filename):
    # Only `\n` ends a line, as in `file2list`; `splitlines()` also splits on form feeds and other separators.
    with open(filename, encoding="utf-8", errors="replace", newline="") as file:
        return [line.removesuffix("\r") for line in file.read().split("\n")]


def parse_entries(code_dir):
    """Returns the non-abstract config entries defined in the `.dm` files under `code_dir`, keyed by name."""
    definitions = {}
    own_hidden = {}
    own_secret = {}
    abstract = {BASE_TYPE}
    for dirpath, dirnames, filenames in os.walk(code_dir):
        dirnames.sort()
        for basename in sorted(filenames):
            if not basename.endswith(".dm"):
                continue
            filename = os.path.join(dirpath, basename)
            current = None
            for lineno, line in enumerate(read_lines(filename), 1):
                for match in ABSTRACT_ASSIGNMENT.finditer(line):
                    abstract.add(match.group(1))
                type_match = TYPE_LINE.match(line)
                if type_match:
                    current = type_match.group(1)
                    definitions.setdefault(current, (filename, lineno))
                    continue
                if not line.strip() or line.startswith("//"):
                    continue
                if not line[0].isspace():
                    current = None
                    continue
                protection_match = PROTECTION_LINE.match(line)
                if current and protection_match:
                    value = protection_match.group(1).split("//", 1)[0]
                    own_hidden[current] = bool(HIDDEN_FLAG.search(value))
                    own_secret[current] = bool(SECRET_FLAG.search(value))

    def inherited(own, type_path):
        while type_path.startswith(BASE_TYPE):
            if type_path in own:
                return own[type_path]
            if type_path == BASE_TYPE:
                break
            type_path = parent_type(type_path)
        return False

    entries = {}
    for type_path, (filename, lineno) in definitions.items():
        if type_path in abstract:
            continue
        name = type_path.rsplit("/", 1)[1].lower()
        entries.setdefault(name, []).append(Entry(type_path, name, filename, lineno,
            inherited(own_hidden, type_path), inherited(own_secret, type_path)))
    return entries


def resolve_include(path, includer, root_dir):
    """Mirrors `resolve_include_path`: returns the included file's path, or None if it leaves `root_dir`."""
    path = path.replace("\\", "/")
    if ":" in path or path.startswith("/"):
        return None
    segments = os.path.relpath(includer, root_dir).replace("\\", "/").split("/")[:-1]
    for segment in path.split("/"):
        if not segment or segment == ".":
            continue
        if segment != "..":
            segments.append(segment)
            continue
        if not segments:
            return None
        segments.pop()
    if not segments:
        return None
    return os.path.join(root_dir, *segments)


@dataclass(frozen=True)
class KeyLine:
    filename: str
    lineno: int
    key: str
    has_value: bool
    placeholder: bool = False


def load_config(root):
    """Reads `root` and its `$include` chain.

    Returns (active key lines, commented-out keys, commented-out lines that may hold a value,
    `$reset` lines with the key they reset, lines of unknown `$` directives with the name after `$`, failures).
    """
    root_dir = os.path.dirname(root) or "."
    active = []
    commented = set()
    commented_values = []
    resets = []
    unknown_directives = []
    failures = []
    visited = set()

    def load(filename):
        normalized = os.path.normcase(os.path.normpath(filename))
        if normalized in visited:
            return
        visited.add(normalized)
        for lineno, raw in enumerate(read_lines(filename), 1):
            text = raw.strip()
            if not text:
                continue
            if text[0] == "#":
                match = COMMENTED_KEY.match(text)
                if match:
                    commented.add(match.group(1).lower())
                word = COMMENTED_WORD.match(text)
                if word:
                    rest = word.group(2)
                    value = rest[1:].strip() if rest[:1] in ("=", ":") else rest.strip()
                    commented_values.append(KeyLine(filename, lineno, word.group(1).lower(), bool(value), value == SECRET_PLACEHOLDER))
                continue
            if text[0] == "@":
                text = text[1:]
            key, _, value = text.partition(" ")
            key = key.lower()
            value = value.strip()
            if not key:
                continue
            if key == "$include":
                include(filename, lineno, value)
                continue
            if key == "$reset":
                resets.append(KeyLine(filename, lineno, value.lower(), bool(value)))
                continue
            if key.startswith("$"):
                unknown_directives.append(KeyLine(filename, lineno, key[1:], bool(value)))
                continue
            active.append(KeyLine(filename, lineno, key, bool(value)))

    def include(filename, lineno, value):
        if not value:
            failures.append(Failure(filename, lineno, RULE_INCLUDE, "$include without a path"))
            return
        target = resolve_include(value, filename, root_dir)
        if target is None:
            failures.append(Failure(filename, lineno, RULE_INCLUDE, f"$include {value} leaves the config folder"))
            return
        if os.path.relpath(target, root_dir).replace("\\", "/") in UNTRACKED_INCLUDES:
            return
        if not os.path.isfile(target):
            failures.append(Failure(filename, lineno, RULE_INCLUDE, f"$include {value}: {target} does not exist"))
            return
        load(target)

    load(root)
    return active, commented, commented_values, resets, unknown_directives, failures


def hidden_entry_prefix(key, entries):
    """Returns the hidden entry whose name `key` starts with but is longer than, or None: such a key may carry a value."""
    return next((name for name, candidates in entries.items()
        if key.startswith(name) and key != name and any(entry.hidden for entry in candidates)), None)


def printable_name(key, entries):
    """Returns `key` upper-cased for a message, or None when it may carry a value."""
    if not PRINTABLE_KEY.match(key) or hidden_entry_prefix(key, entries):
        return None
    return key.upper()


def check(root, code_dir):
    if not os.path.isfile(root):
        return [Failure(root, 0, RULE_INCLUDE, "root config file does not exist")]
    entries = parse_entries(code_dir)
    active, commented, commented_values, resets, unknown_directives, failures = load_config(root)
    for line in unknown_directives:
        name = printable_name(line.key, entries)
        directive = f"${name}" if name else "this $ directive"
        failures.append(Failure(line.filename, line.lineno, RULE_UNKNOWN,
            f"{directive} is not a config directive; the loader knows $include and $reset"))
    for line in resets:
        if line.key in entries:
            continue
        if not line.has_value:
            message = "$reset without a config key"
        else:
            name = printable_name(line.key, entries)
            message = f"$reset of {name or 'a value'}, which is not a config entry; the loader skips the line"
        failures.append(Failure(line.filename, line.lineno, RULE_UNKNOWN, message))
    for line in active:
        found = entries.get(line.key)
        if not found:
            hidden_prefix = hidden_entry_prefix(line.key, entries)
            if hidden_prefix:
                message = (f"unknown key that starts with the hidden config entry {hidden_prefix.upper()}; "
                    "if it is that entry, put a space before its value")
            elif PRINTABLE_KEY.match(line.key):
                message = f"{line.key.upper()} is not a config entry"
            else:
                message = "line does not start with a config key followed by a space"
            failures.append(Failure(line.filename, line.lineno, RULE_UNKNOWN, message))
            continue
        if line.has_value and any(entry.secret for entry in found):
            failures.append(Failure(line.filename, line.lineno, RULE_SECRET,
                f"{line.key.upper()} is a secret config entry; set it only in an untracked file, never in the repo"))
    secret_names = [name for name, found in entries.items() if any(entry.secret for entry in found)]
    for line in commented_values:
        if line.key in entries:
            if line.has_value and not line.placeholder and line.key in secret_names:
                failures.append(Failure(line.filename, line.lineno, RULE_SECRET,
                    f"{line.key.upper()} is a secret config entry; a commented-out line shows no value or {SECRET_PLACEHOLDER}"))
            continue
        glued = next((name for name in secret_names if line.key.startswith(name)), None)
        if glued:
            failures.append(Failure(line.filename, line.lineno, RULE_SECRET,
                f"commented-out line starts with the secret config entry {glued.upper()}; it shows no value or {SECRET_PLACEHOLDER}"))
    mentioned = commented | {line.key for line in active}
    undocumented = [entry for found in entries.values() for entry in found if entry.name not in mentioned]
    for entry in sorted(undocumented, key=lambda entry: (entry.filename, entry.lineno)):
        failures.append(Failure(entry.filename, entry.lineno, RULE_UNDOCUMENTED,
            f"{entry.type_path} has no {entry.name.upper()} line, active or commented, in {root} or its includes"))
    return failures


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("root", nargs="?", default=DEFAULT_ROOT, help=f"root config file (default {DEFAULT_ROOT})")
    parser.add_argument("--code-dir", default=DEFAULT_CODE_DIR, help=f"folder with the DM code (default {DEFAULT_CODE_DIR})")
    args = parser.parse_args(argv)

    failures = check(args.root, args.code_dir)
    for failure in failures:
        print(failure)
    if not failures:
        print("check_config_keys: no errors")
        return 0
    counts = ", ".join(f"{rule}: {sum(f.rule == rule for f in failures)}" for rule in RULES)
    print(f"check_config_keys: {len(failures)} error(s) ({counts})")
    return 1


if __name__ == "__main__":
    sys.exit(main())
