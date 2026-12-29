"""Checks that every chat message a staff tool sends, and every line of speech or action, says whom it is for.

Run from the repo root: python tools/ci/check_chat_marks.py [--code-dir code]

In a CI run started by hand, for a set of test merges or a Deploy, missing marks are only warnings: a pull request older than a rule here
would keep the whole set from the servers, and a message without a mark is never known to be public.

A `to_chat()`, `to_chat_immediate()` or `to_chat_safe()` call gives `confidential` or the type of a staff channel when it stands
1. in `code/modules/admin/` or `code/modules/buildmode/`,
2. in a staff tool elsewhere:
   - an `ADMIN_VERB`, or a `/client/proc` that one calls on its user,
   - a proc of `/datum/admins` or `/datum/admin_verb`,
   - a proc of a type whose `ui_state()` gives an admin state or whose `ui_status()` checks rights,
   - a proc that calls `check_rights()`, one of its variants or a macro of it, or `IsAdminAdvancedProcCall()`,
   - a proc that loops over `GLOB.admins`,
3. or anywhere, when its target is `GLOB.admins` or it shows `GLOB.admin_notice` or `GLOB.custom_event_msg`, which staff write.
A type that players get too, such as `MESSAGE_TYPE_INFO`, or one that a variable gives doesn't say whom the message is for.
A `null` counts as not given. A callback of `to_chat()` follows the same rule.

The shared procs that show what characters say and do, such as `hear_say()` and `visible_message()`, give `confidential` in every
such call and every `show_message()`: their lines are public, unless staff wrote the text. No type stands in for it there.
"""
import argparse
import os
import re
import sys
from dataclasses import dataclass

DEFAULT_CODE_DIR = "code"
STAFF_DIRS = ("modules/admin/", "modules/buildmode/")

# What the checked procs are called, with the position of the arguments that matter here.
CHAT_PROCS = {
    "to_chat": {"target": 0, "type": 2, "confidential": 7},
    "to_chat_immediate": {"target": 0, "type": 2, "confidential": 7},
    "to_chat_safe": {"target": 0, "confidential": 2},
}
# The types of staff channels.
STAFF_TYPES = frozenset({
    "MESSAGE_TYPE_ADMINPM",
    "MESSAGE_TYPE_MENTORPM",
    "MESSAGE_TYPE_ADMINCHAT",
    "MESSAGE_TYPE_MENTORCHAT",
    "MESSAGE_TYPE_DEVCHAT",
    "MESSAGE_TYPE_EVENTCHAT",
    "MESSAGE_TYPE_ADMINLOG",
    "MESSAGE_TYPE_ATTACKLOG",
    "MESSAGE_TYPE_DEBUG",
})
# Shows a line to a mob; it counts only inside the shared procs.
SHOW_PROCS = {"show_message": {"target": None, "type": 4, "confidential": 6}}
POSITIONS = CHAT_PROCS | SHOW_PROCS
_PROC_NAMES = "|".join(sorted(CHAT_PROCS, key=len, reverse=True))
CHAT_CALL = re.compile(rf"(?<![\w/])({_PROC_NAMES})[ \t]*\(")
# `/proc/to_chat` or `GLOBAL_PROC_REF(to_chat)` as an argument of `CALLBACK()` and the like.
CHAT_REFERENCE = re.compile(rf"(?:(?<![\w/])/proc/({_PROC_NAMES})\b(?!\s*\()|\w*PROC_REF\(\s*(?:[\w/]+\s*,\s*)?({_PROC_NAMES})\s*\))")

SHOW_CALL = re.compile(rf"(?<![\w/])({'|'.join(SHOW_PROCS)})[ \t]*\(")
# The shared procs that show what characters say and do.
SHARED_PROCS = (
    "hear_say", "hear_radio", "hear_sleep", "hear_holopad_talk", "relay_speech", "atom_say", "show_message", "visible_message", "audible_message",
    "runechat_emote", "manual_emote", "say_dead_direct", "send_to_observers", "relay_to_list_and_observers", "announce_message",
)
SHARED_HEAD = re.compile(rf"(?:/[\w/]+)?(?:/proc)?/(?:{'|'.join(SHARED_PROCS)})\(|/datum/language/(?:\w+/)*broadcast\(")

STAFF_HEAD = re.compile(r"_?ADMIN_VERB\w*\(|/datum/(?:admins|admin_verb)/")
RIGHTS_CHECK = re.compile(r"(?<![\w/.])(?:check_rights(?:_\w+)?|is_admin|is_developer|(?:FULL_)?ADMIN_CHECK|IsAdminAdvancedProcCall)\(")
ADMIN_VERB_HEAD = re.compile(r"_?ADMIN_VERB\w*\(")
# A proc called on the client that uses an admin verb.
USER_CALL = re.compile(r"(?<![\w.])user\??\.(\w+)\(")
CLIENT_PROC_HEAD = re.compile(r"/client/proc/(\w+)\(")
UI_STATE_HEAD = re.compile(r"(/[\w/]+?)(?:/proc)?/ui_state\(")
ADMIN_STATE = re.compile(r"\bADMIN_STATE\(")
UI_STATUS_HEAD = re.compile(r"(/[\w/]+?)(?:/proc)?/ui_status\(")
PROC_HEAD = re.compile(r"(/[\w/]+?)(?:/proc)?/\w+\(")
LOOP = re.compile(r"\bfor[ \t]*\(")
# `GLOB.admins` or a list made from it, such as `(GLOB.admins - src)`.
IN_ADMINS = re.compile(r"\bin[\s(]+GLOB\.admins\b")
ADMINS_LIST = re.compile(r"\bGLOB\.admins\b")
# Texts that staff write and that the game shows to players.
STAFF_TEXT = re.compile(r"\bGLOB\.(?:admin_notice|custom_event_msg)\b")

# Anything that starts a string, a comment or a bracket while reading code.
CODE_TOKEN = re.compile(r"//|/\*|@?\{\"|@?\"|@?'|@\(|[\[\]]|^[ \t]*#[ \t]*(?:error|warn)\b[^\n]*", re.MULTILINE)
COMMENT_TOKEN = re.compile(r"/\*|\*/")
NOT_NEWLINE = re.compile(r"[^\n]")
DEFINE = re.compile(r"^[ \t]*#[ \t]*define\b(?:[^\n]*\\\n)*[^\n]*", re.MULTILINE)
DEFINITION_HEAD = re.compile(r"^[/A-Za-z_]", re.MULTILINE)
NAMED_ARGUMENT = re.compile(r"\s*(\w+)\s*=(?!=)(.*)", re.DOTALL)
NOT_GIVEN = re.compile(r"[\s()]*(?:null[\s()]*)?")

MESSAGE = ("{name}() with a message of staff doesn't say whom it is for: add `confidential = TRUE` if it is only for staff or staff wrote it, "
    "`confidential = FALSE` if it is a text of the game for a player; of the types only those of staff channels say it, such as `MESSAGE_TYPE_ADMINLOG`")
MESSAGE_REFERENCE = ("the callback of {name}() with a message of staff doesn't say whom it is for: call a proc that calls {name}() "
    "with `confidential = TRUE` if it is only for staff or staff wrote it, `confidential = FALSE` if it is a text of the game for a player")

MESSAGE_SHARED = ("{name}() in a shared proc for speech and actions doesn't say whom the line is for: add `confidential = ` with whether staff wrote the text, "
    "from `is_staff_speech()` of the speaker or `has_staff_text()` of the message pieces")


@dataclass(frozen=True)
class Failure:
    filename: str
    lineno: int
    message: str

    def __str__(self):
        return f"{self.filename}:{self.lineno}: {self.message}"


@dataclass(frozen=True)
class Call:
    name: str
    # Offset of the call in the source.
    start: int
    # Offset just after the last argument.
    end: int
    # The arguments without the text of their strings.
    arguments: tuple[str, ...]
    is_reference: bool = False

    def argument(self, name):
        """Returns the value given for the parameter `name`, or None if it isn't given or is `null`."""
        value = None
        for position, argument in enumerate(self.arguments):
            named = NAMED_ARGUMENT.fullmatch(argument)
            if named:
                if named.group(1) == name:
                    value = named.group(2)
            elif position == POSITIONS[self.name].get(name):
                value = argument
        return None if value is None or NOT_GIVEN.fullmatch(value) else value.strip()

    def is_marked(self):
        return self.argument("confidential") is not None or self.argument("type") in STAFF_TYPES


def blank(text):
    return NOT_NEWLINE.sub(" ", text)


def strip_text(source):
    """Returns `source` with comments and the text of strings blanked out; every offset and line stays where it was.

    The expressions embedded in strings stay, with their brackets.
    """
    result = []
    # The closing quote of each string that is open around the current offset; None stands for a bracket.
    stack = []
    position = 0
    while position < len(source):
        if stack and stack[-1]:
            closer = stack[-1]
            # A string on one line can't go on after a line end without a backslash.
            end = re.compile(r"\\.|\[|" + re.escape(closer) + ("" if closer == '"}' else r"|\n"), re.DOTALL).search(source, position)
            if not end:
                result.append(blank(source[position:]))
                break
            result.append(blank(source[position:end.start()]))
            token = end.group()
            if token == "[":
                stack.append(None)
                result.append("[")
            elif token.startswith("\\"):
                result.append(blank(token))
            else:
                stack.pop()
                result.append("\n" if token == "\n" else '"'.ljust(len(token)))
            position = end.end()
            continue
        match = CODE_TOKEN.search(source, position)
        if not match:
            result.append(source[position:])
            break
        result.append(source[position:match.start()])
        token = match.group()
        position = match.end()
        if token == "[":
            stack.append(None)
            result.append(token)
        elif token == "]":
            if stack:
                stack.pop()
            result.append(token)
        elif token in ('"', '{"'):
            stack.append('"' if token == '"' else '"}')
            result.append('"'.rjust(len(token)))
        else:
            end = find_end(source, token, position)
            if token[0] in "@'":
                result.append('"' + blank(source[match.start() + 1:end]))
            else:
                result.append(blank(source[match.start():end]))
            position = end
    return "".join(result)


def find_end(source, token, position):
    """Returns the offset after the comment, the raw string or the file name that `token` starts; `position` is just after it."""
    if token == "/*":
        depth = 1
        while depth:
            match = COMMENT_TOKEN.search(source, position)
            if not match:
                return len(source)
            depth += 1 if match.group() == "/*" else -1
            position = match.end()
        return position
    if token == "//":
        end = source.find("\n", position)
        return len(source) if end < 0 else end
    if token.lstrip().startswith("#"):
        return position
    if token == "@(":
        delimiter_end = source.find(")", position)
        if delimiter_end < 0:
            return len(source)
        closer = source[position:delimiter_end]
        position = delimiter_end + 1
    else:
        closer = {'@{"': '"}', '@"': '"', "@'": "'", "'": "'"}[token]
    end = source.find(closer, position)
    return len(source) if end < 0 else end + len(closer)


def split_arguments(code, position):
    """Returns the arguments of the call whose bracket opens just before `position`, and the offset of its closing bracket.

    `code` is what `strip_text()` returns.
    """
    arguments = []
    depth = 0
    start = position
    for match in re.compile(r"[(\[{)\]},]").finditer(code, position):
        character = match.group()
        if character in "([{":
            depth += 1
        elif character == ",":
            if not depth:
                arguments.append(code[start:match.start()])
                start = match.end()
        elif depth:
            depth -= 1
        else:
            arguments.append(code[start:match.start()])
            return tuple(clean(argument) for argument in arguments), match.start()
    return tuple(clean(argument) for argument in arguments), len(code)


def clean(argument):
    """Returns an argument without the backslashes that continue a line."""
    return argument.replace("\\\n", " ").strip()


def find_calls(code):
    for match in CHAT_CALL.finditer(code):
        arguments, end = split_arguments(code, match.end())
        yield Call(match.group(1), match.start(), end, arguments)
    for match in CHAT_REFERENCE.finditer(code):
        # The arguments of the callback after the proc are those of the call.
        rest = re.compile(r"\s*,").match(code, match.end())
        arguments, end = split_arguments(code, rest.end()) if rest else ((), match.end())
        yield Call(match.group(1) or match.group(2), match.start(), end, arguments, is_reference=True)


def find_shared_calls(code):
    """Yields each chat call and `show_message()` in the shared procs with its offset. `code` is what `strip_text()` returns."""
    for offset, block in split_blocks(code):
        if not SHARED_HEAD.match(block):
            continue
        for call in find_calls(block):
            yield offset + call.start, call
        for match in SHOW_CALL.finditer(block):
            arguments, end = split_arguments(block, match.end())
            yield offset + match.start(), Call(match.group(1), match.start(), end, arguments)


def split_blocks(code):
    """Yields the text of every definition and macro with its offset. A macro inside a proc isn't part of the proc."""
    for match in DEFINE.finditer(code):
        yield match.start(), match.group()
    code = DEFINE.sub(lambda match: blank(match.group()), code)
    starts = [match.start() for match in DEFINITION_HEAD.finditer(code)]
    for start, end in zip(starts, starts[1:] + [len(code)]):
        yield start, code[start:end]


@dataclass(frozen=True)
class Tools:
    """The staff tools that only another definition tells."""
    # Names of the `/client/proc`s that an admin verb calls on its user.
    client_procs: frozenset[str] = frozenset()
    # Types with an interface only for admins.
    ui_types: frozenset[str] = frozenset()


def find_tools(codes):
    client_procs = set()
    ui_types = set()
    for code in codes:
        for _, block in split_blocks(code):
            if ADMIN_VERB_HEAD.match(block):
                client_procs.update(USER_CALL.findall(block))
            elif (head := UI_STATE_HEAD.match(block)) and ADMIN_STATE.search(block):
                ui_types.add(head.group(1))
            elif (head := UI_STATUS_HEAD.match(block)) and RIGHTS_CHECK.search(block):
                ui_types.add(head.group(1))
    return Tools(frozenset(client_procs), frozenset(ui_types))


def has_loop_over_admins(block):
    return any(IN_ADMINS.search(argument) for match in LOOP.finditer(block) for argument in split_arguments(block, match.end())[0])


def get_staff_sign(block, tools):
    """Returns what makes a definition a staff tool, or None."""
    if STAFF_HEAD.match(block):
        return "definition"
    if RIGHTS_CHECK.search(block):
        return "check of rights"
    if has_loop_over_admins(block):
        return "loop over the admins"
    client_proc = CLIENT_PROC_HEAD.match(block)
    if client_proc and client_proc.group(1) in tools.client_procs:
        return "called by an admin verb"
    head = PROC_HEAD.match(block)
    if head and any((head.group(1) + "/").startswith(ui_type + "/") for ui_type in tools.ui_types):
        return "admin interface"
    return None


def get_call_sign(block, call):
    """Returns what makes a call one of staff wherever it stands, or None."""
    if ADMINS_LIST.search(call.argument("target") or ""):
        return "target"
    if STAFF_TEXT.search(block, call.start, call.end):
        return "text"
    return None


def find_staff_calls(code, in_staff_dir, tools=Tools()):
    """Yields each chat call with a message of staff, its offset and what makes it one. `code` is what `strip_text()` returns."""
    for offset, block in split_blocks(code):
        calls = list(find_calls(block))
        if not calls:
            continue
        sign = "staff folder" if in_staff_dir else get_staff_sign(block, tools)
        for call in calls:
            call_sign = sign or get_call_sign(block, call)
            if call_sign:
                yield offset + call.start, call, call_sign


def check_code(code, filename, in_staff_dir, tools=Tools()):
    failures = []
    for offset, call, _ in find_staff_calls(code, in_staff_dir, tools):
        if call.is_marked():
            continue
        lineno = code.count("\n", 0, offset) + 1
        message = MESSAGE_REFERENCE if call.is_reference else MESSAGE
        failures.append(Failure(filename, lineno, message.format(name=call.name)))
    for offset, call in find_shared_calls(code):
        if call.argument("confidential") is None:
            lineno = code.count("\n", 0, offset) + 1
            failures.append(Failure(filename, lineno, MESSAGE_SHARED.format(name=call.name)))
    return sorted(failures, key=lambda failure: failure.lineno)


def read_codes(code_dir):
    """Returns {path: text without comments and the text of strings} of the `.dm` files that matter here."""
    codes = {}
    for dirpath, dirnames, filenames in os.walk(code_dir):
        dirnames.sort()
        for basename in sorted(filenames):
            if not basename.endswith(".dm"):
                continue
            filename = os.path.join(dirpath, basename)
            with open(filename, encoding="utf-8", errors="replace") as file:
                source = file.read()
            if any(name in source for name in ("to_chat", "show_message", "ADMIN_VERB", "ui_state(", "ui_status(")):
                codes[filename] = strip_text(source)
    return codes


def is_in_staff_dir(filename, code_dir):
    return os.path.relpath(filename, code_dir).replace("\\", "/").startswith(STAFF_DIRS)


def check(code_dir):
    codes = read_codes(code_dir)
    tools = find_tools(codes.values())
    failures = []
    for filename, code in codes.items():
        failures += check_code(code, filename.replace("\\", "/"), is_in_staff_dir(filename, code_dir), tools)
    return failures


def get_warning(failure):
    """Returns the workflow command that shows a failure as a warning. A file name can hold anything, so nothing in it may end the command."""
    text = str(failure).replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
    filename = failure.filename.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A").replace(":", "%3A").replace(",", "%2C")
    return f"::warning file={filename},line={failure.lineno}::{text}"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--code-dir", default=DEFAULT_CODE_DIR, help=f"folder with the DM code (default {DEFAULT_CODE_DIR})")
    args = parser.parse_args(argv)
    if not os.path.isdir(args.code_dir):
        print(f"check_chat_marks: no folder {args.code_dir}")
        return 1

    is_by_hand = os.environ.get("GITHUB_EVENT_NAME") == "workflow_dispatch"
    failures = check(args.code_dir)
    for failure in failures:
        print(get_warning(failure) if is_by_hand else failure)
    if failures:
        print(f"check_chat_marks: {len(failures)} {'warning' if is_by_hand else 'error'}(s)")
        return 0 if is_by_hand else 1
    print("check_chat_marks: no errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
