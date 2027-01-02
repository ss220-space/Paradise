"""Fail when a message or a sound between staff and players is not marked for the round recorder.

The recorder writes a chat message to the track players may see if it has `confidential = FALSE` or the type of a player channel.
It writes who hears a sound too, unless the sound is listed in its `get_quiet_sounds()`.
A message with a player's address or computer id has to stay out of it, as not all staff may see these.
A lost mark changes nothing in the game, so nothing but this check shows it.
"""
import glob
import os
import re
import sys

RED = "\033[0;31m"
GREEN = "\033[0;32m"
NC = "\033[0m"

# Every message of these files is between staff and players, or differs for staff
STAFF_FILES = [
    "code/controllers/subsystem/tickets/*.dm",
    "code/game/verbs/who.dm",
    "code/modules/admin/verbs/adminpm.dm",
    "code/modules/admin/verbs/pray.dm",
    "code/modules/antagonists/_common/antag_team.dm",
    "code/modules/requests/request_manager.dm",
    "code/modules/world_topic/adminmsg.dm",
]
# A message with one of these texts carries what staff typed, or tells of an address or a mute, in any file
STAFF_TEXT_RE = re.compile(
    r"message as follows|message ends|\b(?:PM|message) from\b[^\"]*\badmin|\badmin\w* (?:PM|message)\b"
    r"|\bISP\b|\bsame IP\b|\[[^\[\]]*(?:\.address|\bcomputer_id|\blastKnownIP|\bisp|\ba_?ckey)\b|\((?:muted|мут)\)|\[muteunmute\]",
    re.IGNORECASE,
)
# This answers a message to staff. It is public only where its call says so, as for a captain who writes to Central Command
RECEIPT_RE = re.compile(r"message transmitted|сообщение передано", re.IGNORECASE)
PUBLIC_MARK_RE = re.compile(r"\bconfidential\s*=\s*FALSE\b")
# A line with one of these checks is followed by the message that tells a player of a mute, unless it returns by itself
MUTE_RE = re.compile(r"(?:(?<!!)\bcheck_mute\(|(?<!!)\badmin_mutes_assoc\[)(?![^\n]*\breturn\b)[^\n]*\n\s*$")
# A text that staff put on a player's screen
BLURB_RE = re.compile(r"(?<![\w/])show_blurb\(")
BLURB_MARK_RE = re.compile(r"\bis_from_staff\s*=\s*TRUE\b")
# A message made of one of these values tells a player's address or computer id
ADDRESS_RE = re.compile(r"(?<![\w/])(?:address|computer_id|lastKnownIP|(?:\w+_)?ip)\b(?!\()", re.IGNORECASE)
ADDRESS_KEY_RE = re.compile(r"\[\"(?:address|computer_id|ip)\"\]", re.IGNORECASE)
ADDRESS_CALL_RE = re.compile(r"(?<![\w/])(?:to_chat(?:_immediate|_safe)?|log_and_message_admins|message_admin(?!s_unrecorded\b)\w*|message_mentor\w+)\(")
ADDRESS_MARK_RE = re.compile(r"\bconfidential\s*=\s*CHAT_NOT_RECORDED\b")
VARIABLE_RE = re.compile(r"(?<![\w./])[a-z_]\w*\b(?!\()")
# Where the procs are that keep a notice to the admins out of the recording
NOTICE_FILE = "code/modules/admin/admin.dm"
NOTICE_RES = [
    re.compile(r"^/proc/message_admins\(msg\)\n\tsend_admin_notice\(msg, TRUE\)$", re.MULTILINE),
    re.compile(r"^/proc/message_admins_unrecorded\(msg\)\n\tsend_admin_notice\(msg, CHAT_NOT_RECORDED\)$", re.MULTILINE),
    re.compile(r"^/proc/send_admin_notice\(msg, confidential\)\n(?:\t[^\n]*\n)*\t+to_chat\([^\n]*\bconfidential = confidential\)$", re.MULTILINE),
]
# In these files a message with one of these words tells of a ban. Elsewhere it is a role that is closed to the player, or a word of the game
ADMIN_FILES_RE = re.compile(r"code/modules/admin/|code/modules/client/")
BAN_RE = re.compile(r"\bbanned\b|забанен", re.IGNORECASE)
# In these files a message with one of these values shows what an admin typed, or who the admin is
ADMIN_VALUE_RE = re.compile(r"\[[^\[\]\"]*\b(?:reason|input|\w*mission|admin|usr|usr\.c?key|usr\.client\.c?key)\b(?!\.)[^\[\]]*\]")

# Files whose sounds for single clients can tell who is staff, or to whom staff wrote
SOUND_FILES = [
    "code/controllers/subsystem/afk.dm",
    "code/controllers/subsystem/tickets/**/*.dm",
    "code/game/verbs/**/*.dm",
    "code/modules/admin/**/*.dm",
    "code/modules/paperwork/faxmachine.dm",
    "code/modules/world_topic/**/*.dm",
]
# Sounds of these files that may be recorded: a path, or the file and the code of a sound that has no fixed path
ORDINARY_SOUNDS = {
    "sound/items/bikehorn.ogg": "players hear it all the time",
    "sound/effects/jackboot1.ogg": "a smite, with no word from staff",
    "sound/effects/jackboot2.ogg": "a smite, with no word from staff",
    "sound/music/thunderdome.ogg": "the music of an event everyone is in",
    ("code/modules/admin/topic.dm", "SSstation.announcer.event_sounds[ANNOUNCER_ANIMES]"): "an announcement for everyone",
    ("code/modules/admin/sound_emitter.dm", "sound_file"): "a file an admin chose, for everyone in reach",
    ("code/modules/admin/verbs/playsound.dm", "admin_sound"): "chosen when the game runs",
    ("code/modules/admin/verbs/jukebox_moderation.dm", "path"): "chosen when the game runs",
}
SOUND_CALL_RE = re.compile(r"\b(?:SEND_SOUND|playsound_local)\(|<<\s*(?=sound\()")
SOUND_PATH_RE = re.compile(r"'([^'\n]+\.(?:ogg|wav|mp3|mid))'", re.IGNORECASE)
QUIET_SOUNDS_RE = re.compile(r"\bquiet_sounds = list\((.*?)\n\t\)", re.DOTALL)

# A line that is only a comment
COMMENT_RE = re.compile(r"^[ \t]*//[^\n]*", re.MULTILINE)
CALL_RE = re.compile(r"(?<![\w/])to_chat(?:_immediate|_safe)?\(")
# A mark from a variable can be FALSE when the game runs. Fine are the own argument a proc passes on, and whether the reader is staff
MARK_RE = re.compile(r"\bconfidential\s*=\s*(?:TRUE\b|1\b|CHAT_NOT_RECORDED\b|confidential\b|!!holder\b)")
TYPE_RE = re.compile(r"\bMESSAGE_TYPE_\w+")

# Where the recorder lists the types of staff channels
RECORDER_FILE = "code/controllers/subsystem/non-firing/replays.dm"
STAFF_TYPES_RE = re.compile(r"/proc/get_chat_mark\(.*?\bif\((MESSAGE_TYPE_[^)]*)\)", re.DOTALL)


def print_error(message: str, filename: str, line_number: int):
    if os.getenv("GITHUB_ACTIONS") == "true":
        print(f"::error file={filename},line={line_number},title=Check staff messages::{filename}:{line_number}: {message}")
    else:
        print(f"{filename}:{line_number}: {RED}{message}{NC}")


def split_call(source: str, start: int) -> tuple[str, str]:
    """Return the text of a call whose arguments begin at `start`, and the part of it outside of strings and inner calls."""
    closers = [")"]
    position = start
    own = []
    while closers and position < len(source):
        character = source[position]
        if closers[-1] == '"':
            if character == "\\":
                position += 1
            elif character == "[":
                closers.append("]")
            elif character == '"':
                closers.pop()
        elif character == closers[-1]:
            closers.pop()
        elif character in "([":
            closers.append(")" if character == "(" else "]")
        elif character == '"':
            closers.append('"')
        elif len(closers) == 1:
            own.append(character)
        position += 1
    return source[start:position], "".join(own)


def get_code(text: str) -> str:
    """Return an expression without the plain text of its strings. The code in their brackets stays."""
    code = []
    closers = []
    position = 0
    while position < len(text):
        character = text[position]
        if closers and closers[-1] == '"':
            if character == "\\":
                position += 1
            elif character in '["':
                code.append(character)
                if character == "[":
                    closers.append("]")
                else:
                    closers.pop()
        else:
            code.append(character)
            if closers and character == closers[-1]:
                closers.pop()
            elif character in '["':
                closers.append("]" if character == "[" else '"')
        position += 1
    return "".join(code)


def tells_address(text: str, before: str) -> bool:
    """Return whether an expression is made of a player's address or computer id, given the code of the proc before it."""
    texts = [text]
    known = set()
    while texts:
        text = texts.pop()
        # A hash tells nobody the address
        while hashed := re.search(r"\bmd5\(", text):
            text = text[:hashed.start()] + text[hashed.end() + len(split_call(text, hashed.end())[0]):]
        code = get_code(text)
        if ADDRESS_RE.search(code) or ADDRESS_KEY_RE.search(text):
            return True
        for name in set(VARIABLE_RE.findall(code)) - known:
            known.add(name)
            texts += re.findall(rf"(?<![\w.]){name}\s*\+?=(?!=)([^\n]*)", before)
    return False


def get_staff_types(source: str) -> set[str]:
    """Return the message types the recorder's source counts as staff channels."""
    match = STAFF_TYPES_RE.search(source)
    return set(TYPE_RE.findall(match.group(1))) if match else set()


def find_unmarked(source: str, path: str, in_staff_file: bool, staff_types: set[str]) -> list[int]:
    """Return the line of each message that is between staff and players and isn't marked as such."""
    in_admin_file = ADMIN_FILES_RE.match(path.replace(os.sep, "/")) is not None
    if not in_staff_file and not in_admin_file and not STAFF_TEXT_RE.search(source) and not RECEIPT_RE.search(source) and "mute" not in source:
        return []
    lines = []
    source = COMMENT_RE.sub("", source)
    for match in CALL_RE.finditer(source):
        text, own = split_call(source, match.end())
        if MARK_RE.search(own) or staff_types.intersection(TYPE_RE.findall(own)):
            continue
        # Everyone reads these anyway
        is_for_everyone = re.match(r"\s*world\s*,", text) is not None
        is_receipt = RECEIPT_RE.search(text) and not PUBLIC_MARK_RE.search(own)
        is_private = STAFF_TEXT_RE.search(text) or is_receipt or MUTE_RE.search(source[max(0, match.start() - 300):match.start()]) or (in_admin_file and (ADMIN_VALUE_RE.search(text) or BAN_RE.search(text)))
        if in_staff_file or (is_private and not is_for_everyone):
            lines.append(source.count("\n", 0, match.start()) + 1)
    return lines


def find_addresses(source: str) -> list[int]:
    """Return the line of each message that tells a player's address or computer id and isn't kept out of the recording."""
    if not ADDRESS_RE.search(source) and not ADDRESS_KEY_RE.search(source):
        return []
    lines = []
    source = COMMENT_RE.sub("", source)
    for match in ADDRESS_CALL_RE.finditer(source):
        text, own = split_call(source, match.end())
        if ADDRESS_MARK_RE.search(own):
            continue
        # The proc up to this call, for the variables the message is made of
        before = source[source.rfind("\n/", 0, match.start()) + 1:match.start()]
        if tells_address(text, before):
            lines.append(source.count("\n", 0, match.start()) + 1)
    return lines


def find_open_blurbs(source: str, path: str) -> list[int]:
    """Return the line of each text that staff put on a player's screen and that isn't marked as such."""
    if not path.replace(os.sep, "/").startswith("code/modules/admin/"):
        return []
    source = COMMENT_RE.sub("", source)
    return [source.count("\n", 0, match.start()) + 1 for match in BLURB_RE.finditer(source) if not BLURB_MARK_RE.search(split_call(source, match.end())[1])]


def split_arguments(text: str) -> list[str]:
    """Return the arguments of a call, given the text `split_call()` returns."""
    arguments = [""]
    depth = 0
    in_text = False
    for character in text.rstrip()[:-1]:
        if character in "\"'":
            in_text = not in_text
        elif not in_text:
            depth += (character in "([") - (character in ")]")
        if character == "," and not depth and not in_text:
            arguments.append("")
        else:
            arguments[-1] += character
    return [argument.strip() for argument in arguments]


def find_open_sounds(source: str, path: str, quiet_sounds: set[str]) -> list[tuple[int, str]]:
    """Return the line and the name of each sound for single clients that is neither quiet nor ordinary."""
    path = path.replace(os.sep, "/")
    source = COMMENT_RE.sub("", source)
    found = []
    for match in SOUND_CALL_RE.finditer(source):
        start = match.end()
        # Everyone hears these
        if re.search(r"\bworld\s*$", source[max(0, match.start() - 20):match.start()]) or re.match(r"\s*world\s*,", source[start:]):
            continue
        if match.group().startswith("<<"):
            sound = "sound(" + split_call(source, start + len("sound("))[0]
        else:
            arguments = split_arguments(split_call(source, start)[0])
            sound = arguments[1] if len(arguments) > 1 else ""
        if sound.startswith("sound("):
            sound = split_arguments(sound[len("sound("):])[0]
        if sound == "null":
            continue
        names = SOUND_PATH_RE.findall(sound)
        if not names and sound.isidentifier():
            for assignment in re.finditer(rf"\b{sound}\s*=[^\n]*", source):
                names += SOUND_PATH_RE.findall(assignment.group())
        for name in names:
            if name not in quiet_sounds and name not in ORDINARY_SOUNDS:
                found.append((source.count("\n", 0, match.start()) + 1, name))
        if not names and (path, sound) not in ORDINARY_SOUNDS:
            found.append((source.count("\n", 0, match.start()) + 1, sound))
    return found


def main():
    staff_files = {os.path.normpath(path) for pattern in STAFF_FILES for path in glob.glob(pattern)}
    failed = False
    for pattern in STAFF_FILES:
        if not glob.glob(pattern):
            failed = True
            print_error("no such file; update STAFF_FILES in tools/ci/check_staff_messages.py", pattern, 1)
    with open(RECORDER_FILE, encoding="utf-8") as file:
        recorder = file.read()
    staff_types = get_staff_types(recorder)
    quiet_sounds = set(SOUND_PATH_RE.findall("".join(QUIET_SOUNDS_RE.findall(recorder))))
    if not staff_types:
        failed = True
        print_error("found no types of staff channels; did get_chat_mark() change?", RECORDER_FILE, 1)
    for path in sorted(glob.glob("code/**/*.dm", recursive=True)):
        with open(path, encoding="utf-8-sig", errors="replace") as file:
            source = file.read()
        for line_number in find_unmarked(source, path, os.path.normpath(path) in staff_files, staff_types):
            failed = True
            print_error("a message between staff and players needs `confidential = TRUE` or the type of a staff channel. If this one is neither, make the patterns in tools/ci/check_staff_messages.py more exact", path, line_number)
        for line_number in find_open_blurbs(source, path):
            failed = True
            print_error("a text that staff put on a player's screen needs `is_from_staff = TRUE` in show_blurb()", path, line_number)
        for line_number in find_addresses(source):
            failed = True
            print_error("a message with a player's address or computer id needs message_admins_unrecorded(), or `confidential = CHAT_NOT_RECORDED` in to_chat()", path, line_number)
    with open(NOTICE_FILE, encoding="utf-8-sig") as file:
        notices = file.read()
    if not all(pattern.search(notices) for pattern in NOTICE_RES):
        failed = True
        print_error("message_admins() has to pass TRUE on to to_chat(), and message_admins_unrecorded() CHAT_NOT_RECORDED. If they still do, update NOTICE_RES in tools/ci/check_staff_messages.py", NOTICE_FILE, 1)
    if not quiet_sounds:
        failed = True
        print_error("found no quiet sounds; did get_quiet_sounds() change?", RECORDER_FILE, 1)
    for pattern in SOUND_FILES:
        paths = sorted(glob.glob(pattern, recursive=True))
        if not paths:
            failed = True
            print_error("no such file; update SOUND_FILES in tools/ci/check_staff_messages.py", pattern, 1)
        for path in paths:
            with open(path, encoding="utf-8-sig", errors="replace") as file:
                source = file.read()
            for line_number, sound in find_open_sounds(source, path, quiet_sounds):
                failed = True
                print_error(f"the recorder would tell who hears {sound}: add it to get_quiet_sounds() ({RECORDER_FILE}) if it comes with staff contact, else to ORDINARY_SOUNDS in tools/ci/check_staff_messages.py", path, line_number)
    if failed:
        sys.exit(1)
    print(f"{GREEN}Messages and sounds between staff and players are marked.{NC}")


if __name__ == "__main__":
    main()
