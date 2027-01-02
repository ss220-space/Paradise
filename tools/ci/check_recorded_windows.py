"""Fail when a window of an admin tool has no rule for the round recorder, or a rule has no window.

The recorder writes the windows players see to its log. Windows with account data or tokens must stay out, and nothing in the game
shows when one gets in. The rules are in `is_recorded_window()` of RULES_FILE.
"""
import glob
import os
import re
import sys

RED = "\033[0;31m"
GREEN = "\033[0;32m"
NC = "\033[0m"

RULES_FILE = "code/controllers/subsystem/non-firing/replay_windows.dm"
ADMIN_FOLDER = "code/modules/admin/"
ADMIN_RE = re.compile(r"\bADMIN_STATE\(|\badmin_state\b|\bcheck_rights(?:_client|_for)?\(")

TEXT = r'"(?:[^"\[\\]|\\.|\[[^\]]*\])*"'
TGUI_RE = re.compile(r"\bui\s*=\s*new\s*(?:/datum/tgui)?\s*\(\s*[^,\n]+,\s*[^,\n]+,\s*(" + TEXT + r"|[\w.]+)")
MODAL_RE = re.compile(r"\bmodal_type\s*=\s*(" + TEXT + ")")
BROWSER_ARGUMENTS = r"\s*\(\s*[^,\n]+,\s*(" + TEXT + r"|[\w.]+)"
# `new` with the type of a browser, wherever its value goes
BROWSER_RE = re.compile(r"\bnew\s*/datum/browser\b[\w/]*" + BROWSER_ARGUMENTS)
# `new` without a type, for a variable that is declared as a browser: in the same place or elsewhere in the file
UNTYPED_NEW_RE = re.compile(r"\b(\w+)\s*=\s*new" + BROWSER_ARGUMENTS)
BROWSER_VARIABLE_RE = re.compile(r"/?\bdatum/browser(?:/\w+)*/(\w+)\b(?!\s*\()")
RULE_RE = re.compile(r'^\t\t("[^"]+"|\w+) = REPLAY_WINDOWS_(?:NEVER|ALWAYS|NOT_FOR_STAFF),', re.MULTILINE)

# Window ids that are no text where the window is made, and what they can be there
VARIABLE_NAMES = {
    ("code/modules/admin/verbs/adminpm.dm", "window_id"): ['"pms_window"'],
    ("code/modules/admin/verbs/asays.dm", "title"): ['"asay"', '"msay"', '"devsay"'],
    ("code/controllers/subsystem/tickets/tickets.dm", "ticket_system_name"): ["ADMINHELP_SYSTEM_NAME", "MENTORHELP_SYSTEM_NAME"],
    ("code/controllers/subsystem/tickets/tickets.dm", '"[ticket_system_name]detail"'): ["ADMINHELP_SYSTEM_NAME", "MENTORHELP_SYSTEM_NAME"],
    ("code/controllers/subsystem/tickets/tickets.dm", '"[ticket_system_name]userticketsdetail"'): ["ADMINHELP_SYSTEM_NAME", "MENTORHELP_SYSTEM_NAME"],
    ("code/modules/arcade/claw_game.dm", "window_name"): ['"Claw Game"'],
    ("code/modules/tgui/tgui_input/text_input.dm", "interface"): ['"TextInputModal"', '"RequestInputModal"'],
    ("code/__HELPERS/stat_tracking.dm", '"[url_encode("stats:[text_ref(stats)]"'): ['"stats"'],
}


def print_error(message: str, filename: str, line_number: int):
    if os.getenv("GITHUB_ACTIONS") == "true":
        print(f"::error file={filename},line={line_number},title=Check recorded windows::{filename}:{line_number}: {message}")
    else:
        print(f"{filename}:{line_number}: {RED}{message}{NC}")


def read(path: str) -> str:
    with open(path, encoding="utf-8-sig", errors="replace") as file:
        return file.read()


def find_windows(source: str) -> list[tuple[str, int]]:
    """Return the name of each window the source makes, as it is written there, and its position."""
    windows = [(match.group(1), match.start()) for pattern in (TGUI_RE, MODAL_RE, BROWSER_RE) for match in pattern.finditer(source)]
    browser_variables = set(BROWSER_VARIABLE_RE.findall(source))
    windows += [(match.group(2), match.start()) for match in UNTYPED_NEW_RE.finditer(source) if match.group(1) in browser_variables]
    return windows


def main():
    rules_source = read(RULES_FILE)
    split_at = rules_source.index("var/static/list/prefix_rules")
    exact = {match.group(1): match.start() for match in RULE_RE.finditer(rules_source, 0, split_at)}
    prefixes = {match.group(1): match.start() for match in RULE_RE.finditer(rules_source, split_at)}
    used = set()
    failed = False
    if not exact or not prefixes:
        failed = True
        print_error("found no rules; did is_recorded_window() change?", RULES_FILE, 1)

    for path in sorted(glob.glob("code/**/*.dm", recursive=True)):
        path = path.replace(os.sep, "/")
        if path.startswith("code/tests/"):
            continue
        source = read(path)
        is_admin_file = path.startswith(ADMIN_FOLDER) or ADMIN_RE.search(source) is not None
        for name, position in find_windows(source):
            for possible_name in VARIABLE_NAMES.get((path, name), [name]):
                # The text of the id before its first variable part
                fixed = possible_name.split("[")[0].strip('"')
                has_variable_part = "[" in possible_name
                rule = None
                if not has_variable_part and possible_name in exact:
                    rule = possible_name
                else:
                    rule = next((prefix for prefix in prefixes if fixed.startswith(prefix.strip('"')) and prefix.startswith('"')), None)
                    if rule is None and possible_name in prefixes:
                        rule = possible_name
                if rule is not None:
                    used.add(rule)
                elif is_admin_file:
                    failed = True
                    print_error(f"the window {possible_name} of an admin tool has no rule in is_recorded_window() ({RULES_FILE}): add it as REPLAY_WINDOWS_NEVER if it can show account data or tokens, else as REPLAY_WINDOWS_ALWAYS", path, source.count("\n", 0, position) + 1)

    for name, position in {**prefixes, **exact}.items():
        if name not in used:
            failed = True
            print_error(f"no window is named {name} any more; remove or rename its rule", RULES_FILE, rules_source.count("\n", 0, position) + 1)

    if failed:
        sys.exit(1)
    print(f"{GREEN}Every window of an admin tool has a rule for the round recorder.{NC}")


if __name__ == "__main__":
    main()
