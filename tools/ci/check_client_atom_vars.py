"""
Fails on a `/client` var typed as an atom (`/atom`, `/area`, `/mob`, `/obj`, `/turf` or a subtype), or as a list
of them (`var/list/atom/...`).

A client outlives the atoms it looks at, and nothing clears its vars when such an atom is deleted, so a hard
reference there turns the atom's delete into a hard delete. Keep a `/datum/weakref` instead (see
`mouse_object_ref` in code/modules/client/client_defines.dm), or add the var to ALLOWED_VARS with the reason
its reference is cleared.

Reads every .dm file under code/. Run from the repository root.
"""

import glob
import os
import re
import sys
from collections import namedtuple

Failure = namedtuple("Failure", ["filename", "lineno", "message"])

RED = "\033[0;31m"
GREEN = "\033[0;32m"
NC = "\033[0m"

# Existing `/client` atom vars, by var name, each with the reason it is allowed.
ALLOWED_VARS = {
    "void": "The client's own click catcher screen object; /client/Destroy() deletes it with QDEL_NULL.",
    "debug_text_overlay": "The client's own debug screen text; SSdebugview creates it and deletes it with QDEL_NULL.",
    "parallax_rock": "The client's own parallax screen object; /client/Destroy() deletes it with QDEL_NULL.",
    "movingmob": (
        "SSparallax stores the outermost movable holding the client's eye (the eye itself, the mob, or a container "
        "or vehicle around it; code/controllers/subsystem/parallax.dm). A later fire replaces it only when it finds a "
        "different movable holder; with no eye or an eye that is not a movable it keeps the old one. It is cleared "
        "when the client's mob is deleted (/mob/Destroy()), on logout and in /client/Destroy(). Deleting the stored "
        "movable does not clear it. Not proven safe: a weakref is a follow-up."
    ),
    "selected_target": (
        "Autoclick: MouseDown stores the clicked atom in [1] while the button is held, MouseDrag replaces it and "
        "MouseUp clears it (code/_onclick/drag_drop.dm). A deleted atom stays referenced until the button is released."
    ),
    "previous_turf": "A turf, which is never garbage collected: changing a turf keeps the same turf object.",
}

ATOM_ROOTS = ("atom", "area", "mob", "obj", "turf")
VAR_MODIFIERS = {"static", "global", "tmp", "const", "final"}

CLIENT_BLOCK_RE = re.compile(r"^/client[ \t]*$")
CLIENT_ABSOLUTE_VAR_RE = re.compile(r"^/client/var/(\S+)")
INDENT_RE = re.compile(r"^(\t*)")


def print_error(failure):
    if os.getenv("GITHUB_ACTIONS") == "true":
        print(f"::error file={failure.filename},line={failure.lineno},title=Client atom var::{failure.filename}:{failure.lineno}: {failure.message}")
    else:
        print(f"{failure.filename}:{failure.lineno}: {RED}{failure.message}{NC}")


def strip_comments(line, in_block_comment, in_text_block):
    """
    Drops comments from one line: `//` to the end of the line, and `/* ... */` blocks that may span lines.
    Comment markers inside a string don't count, including a `{" ... "}` string that spans lines.

    Returns (the code left on the line, whether a block comment is still open at its end, whether a
    `{" ... "}` string is still open at its end).
    """
    code = []
    in_string = False
    i = 0
    while i < len(line):
        if in_block_comment:
            end = line.find("*/", i)
            if end == -1:
                return "".join(code), True, False
            in_block_comment = False
            i = end + 2
            continue
        char = line[i]
        if in_text_block or in_string:
            if char == "\\":
                code.append(line[i:i + 2])
                i += 2
                continue
            if in_text_block and line.startswith('"}', i):
                in_text_block = False
                code.append('"}')
                i += 2
                continue
            if in_string and char == '"':
                in_string = False
        elif line.startswith('{"', i):
            in_text_block = True
            code.append('{"')
            i += 2
            continue
        elif char == '"':
            in_string = True
        elif line.startswith("//", i):
            break
        elif line.startswith("/*", i):
            in_block_comment = True
            i += 2
            continue
        code.append(char)
        i += 1
    return "".join(code), in_block_comment, in_text_block


def parse_var_path(path):
    """
    Takes the part after `var/` (`static/mob/living/foo = null`) and returns (type segments, var name).
    """
    path = re.split(r"[\s=]", path.strip(), maxsplit=1)[0]
    segments = [segment for segment in path.split("/") if segment]
    while segments and segments[0] in VAR_MODIFIERS:
        segments.pop(0)
    if not segments:
        return [], None
    # `var/list/atom/selected_target[2]` declares a list of that size.
    return segments[:-1], re.sub(r"\[.*$", "", segments[-1])


def check_var(filename, lineno, path, failures):
    type_segments, name = parse_var_path(path)
    if not name or not type_segments:
        return
    # `var/list/mob/...` is a list that holds mobs.
    element_segments = type_segments[1:] if type_segments[0] == "list" else type_segments
    if not element_segments or element_segments[0] not in ATOM_ROOTS:
        return
    if name in ALLOWED_VARS:
        return
    typepath = "/" + "/".join(type_segments)
    holds = "a list of hard references to atoms" if type_segments[0] == "list" else "a hard reference to an atom"
    failures.append(Failure(
        filename,
        lineno,
        f"/client var '{name}' is typed {typepath}, {holds}. "
        "Use a /datum/weakref, or add it to ALLOWED_VARS in tools/ci/check_client_atom_vars.py with a reason.",
    ))


def check_file(filename, failures):
    with open(filename, encoding="utf-8", errors="replace") as file:
        lines = file.read().split("\n")

    in_client = False
    # Indentation of a bare `var` (or `var/static`...) block inside /client; its children are vars.
    var_block_indent = None
    in_block_comment = False
    in_text_block = False

    for lineno, raw_line in enumerate(lines, start=1):
        # The rest of a `{" ... "}` string: its text is not code, and its indentation is not the block's.
        continues_text_block = in_text_block
        line, in_block_comment, in_text_block = strip_comments(raw_line, in_block_comment, in_text_block)
        if continues_text_block:
            continue
        line = line.rstrip()
        if not line.strip():
            continue

        indent = len(INDENT_RE.match(line).group(1))
        text = line.strip()

        # `#ifdef` and the like sit at column 0 inside a block without ending it.
        if text.startswith("#"):
            continue

        if indent == 0:
            # `text`, not `line`: a leading `/* ... */` comment leaves a space before the code.
            in_client = bool(CLIENT_BLOCK_RE.match(text))
            var_block_indent = None
            absolute = CLIENT_ABSOLUTE_VAR_RE.match(text)
            if absolute:
                check_var(filename, lineno, absolute.group(1), failures)
            continue

        if not in_client:
            continue

        if var_block_indent is not None:
            if indent > var_block_indent:
                if indent == var_block_indent + 1:
                    check_var(filename, lineno, text, failures)
                continue
            var_block_indent = None

        if indent != 1:
            continue
        if text == "var" or (text.startswith("var/") and all(part in VAR_MODIFIERS for part in text[4:].split("/"))):
            var_block_indent = indent
        elif text.startswith("var/"):
            check_var(filename, lineno, text[4:], failures)


def main():
    failures = []
    for filename in sorted(glob.glob("code/**/*.dm", recursive=True)):
        check_file(filename.replace(os.sep, "/"), failures)

    for failure in failures:
        print_error(failure)
    if failures:
        print(f"{RED}{len(failures)} /client atom var(s) found.{NC}")
        return 1
    print(f"{GREEN}No new /client atom vars.{NC}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
