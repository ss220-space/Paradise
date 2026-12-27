"""Self-test for check_staff_messages.py. Run from the repo root: python tools/ci/test_check_staff_messages.py"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_staff_messages

GAME_FILE = "code/game/verbs/new_file.dm"
ADMIN_FILE = "code/modules/admin/new_file.dm"
STAFF_TYPES = {"MESSAGE_TYPE_ADMINPM", "MESSAGE_TYPE_ADMINLOG"}

PRIVATE_IN_ANY_FILE = [
    'to_chat(client, span_danger("Reason: [reason]. Client ISP: ([isp])"))',
    'to_chat(client, "Your ISP is not allowed here")',
    'to_chat(target, "Admin PM from [key]: [msg]")',
    'to_chat(target, "PM from an admin: [msg]")',
    'to_chat(src, span_warning("You can\'t spend karma on someone connected from the same IP."))',
    'to_chat(target, "Your address is [target.client.address]")',
    'to_chat(target, "[target.computer_id] is known")',
]
PRIVATE_IN_ADMIN_FILES = [
    'to_chat(M, span_warning("You have been banned."))',
    'to_chat(M, "Вы забанены")',
    'to_chat(target, span_userdanger("Боги наказали вас за [reason]!"))',
    'to_chat(H.current, "murmurs, [span_cultlarge(input)]")',
    'to_chat(src, "You have been frozen by [admin]")',
    'to_chat(H, "[span_danger("<b>[themission]</b>")]")',
    'to_chat(H, "[usr.key] calls you")',
]
FINE = [
    '//\tto_chat(M, "You have been banned by [usr.ckey]")',
    'to_chat(world, "[usr.key] has banned the word [word]")',
    'to_chat(user, span_warning("[params] isn\'t a valid parameter for [key]."))',
    'to_chat(user, "You found an administrator\'s card, a message from the past.")',
    'to_chat(GLOB.banlist_savefile["reason"], reason)',
]

QUIET_SOUNDS = {"sound/quiet.ogg"}
OPEN_SOUNDS = [
    "SEND_SOUND(C, sound('sound/new.ogg'))",
    "SEND_SOUND(C, 'sound/new.ogg')",
    "SEND_SOUND(C, sound('sound/new.ogg', volume = 50))",
    "SEND_SOUND(get(C, D), sound('sound/new.ogg'))",
    "SEND_SOUND(C, pick('sound/quiet.ogg', 'sound/new.ogg'))",
    "H.playsound_local(H, 'sound/new.ogg', 50, FALSE)",
    "C << sound('sound/new.ogg')",
    "var/chosen = sound('sound/new.ogg')\tSEND_SOUND(C, chosen)",
]
CLOSED_SOUNDS = [
    "SEND_SOUND(world, sound('sound/new.ogg'))",
    "world << sound('sound/new.ogg')",
    "\t// SEND_SOUND(C, sound('sound/new.ogg'))",
    "SEND_SOUND(C, sound('sound/quiet.ogg'))",
    "SEND_SOUND(C, sound('sound/items/bikehorn.ogg'))",
    "SEND_SOUND(C, sound(null))",
    "H.playsound_local(H, null, 50)",
    "var/chosen = sound('sound/quiet.ogg')\tSEND_SOUND(C, chosen)",
    "playsound(src, 'sound/new.ogg', 50)",
]


def find(source: str, path: str = GAME_FILE, in_staff_file: bool = False) -> list[int]:
    return check_staff_messages.find_unmarked(source, path, in_staff_file, STAFF_TYPES)


class CheckStaffMessagesTest(unittest.TestCase):
    def test_private_text_is_found_in_any_file(self):
        for source in PRIVATE_IN_ANY_FILE:
            with self.subTest(source):
                self.assertEqual(find("\n" + source), [2])
                self.assertEqual(find(source[:-1] + ", confidential = TRUE)"), [])

    def test_admins_words_are_found_in_admin_files(self):
        for source in PRIVATE_IN_ADMIN_FILES:
            with self.subTest(source):
                self.assertEqual(find(source, ADMIN_FILE), [1])
                self.assertEqual(find(source[:-1] + ", confidential = TRUE)", ADMIN_FILE), [])
                self.assertEqual(find(source), [])

    def test_no_false_alarms(self):
        for source in FINE:
            with self.subTest(source):
                self.assertEqual(find(source, ADMIN_FILE), [])

    def test_staff_file_needs_a_mark_the_recorder_knows(self):
        for mark in ("MESSAGE_TYPE_ADMINPM", "confidential = TRUE", "confidential = confidential", "confidential = !!holder"):
            with self.subTest(mark):
                self.assertEqual(find(f"to_chat(C, msg, {mark})", in_staff_file=True), [])
        for mark in ("null", "MESSAGE_TYPE_ADMINNOTE", "MESSAGE_TYPE_INFO", "confidential = FALSE", "confidential = is_secret"):
            with self.subTest(mark):
                self.assertEqual(find(f"to_chat(C, msg, {mark})", in_staff_file=True), [1])

    def test_staff_types_come_from_the_recorder(self):
        with open(check_staff_messages.RECORDER_FILE, encoding="utf-8") as file:
            staff_types = check_staff_messages.get_staff_types(file.read())
        self.assertIn("MESSAGE_TYPE_ADMINPM", staff_types)
        self.assertNotIn("MESSAGE_TYPE_INFO", staff_types)

    def test_sound_that_is_not_listed_is_found(self):
        for source in OPEN_SOUNDS:
            with self.subTest(source):
                self.assertEqual(check_staff_messages.find_open_sounds("\n" + source, ADMIN_FILE, QUIET_SOUNDS), [(2, "sound/new.ogg")])
        self.assertEqual(check_staff_messages.find_open_sounds("SEND_SOUND(C, sound(path))", ADMIN_FILE, QUIET_SOUNDS), [(1, "path")])

    def test_listed_sound_is_fine(self):
        for source in CLOSED_SOUNDS:
            with self.subTest(source):
                self.assertEqual(check_staff_messages.find_open_sounds(source, ADMIN_FILE, QUIET_SOUNDS), [])


if __name__ == "__main__":
    unittest.main()
