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
    'to_chat(M, "You have been [muteunmute] from [mute_string].")',
    'to_chat(user, span_warning("You cannot send emotes (muted)."))',
    'to_chat(src, span_danger("You cannot speak in IC (Muted)."))',
    'to_chat(src, span_boldwarning("Вы не можете отправлять IC сообщения (мут)."))',
]
NOT_AFTER_MUTE_CHECK = [
    'if(!check_mute(ckey, MUTE_IC))\n\t\tto_chat(src, "Вы видите свет.")',
    'if(check_mute(ckey, MUTE_IC)) return\n\tto_chat(src, "Вы видите свет.")',
]
AFTER_MUTE_CHECK = [
    'if(check_mute(ckey, MUTE_INTERNET_REQUEST))\n\t\tto_chat(src, span_danger("Вы не можете заказывать музыку."))',
    'if(GLOB.admin_mutes_assoc[ckey] & MUTE_IC)\n\t\tto_chat(src, "Нельзя")',
]
WITH_ADDRESS = [
    'message_admins(span_adminnotice("IPIntel: [key_name_admin(src)] on IP [address] was rejected."))',
    'message_admins("[C.address] is known")',
    'to_chat(holder, "[M.lastKnownIP] is known")',
    'message_admins("Matched: [found["ckey"]], [found["address"]]")',
    'var/msg = "with IP: ([ip])"\tmessage_admins(msg)',
    'var/msg = "Matched: [found["computer_id"]]"\tmessage_admins(span_boldannounceooc(msg))',
    'message_admins("[C.address || "none"] is known")',
    'message_admins("[html_encode(C.address)] is known")',
    'message_admins("IP " + C.address)',
    'to_chat(usr, C.address)',
    'to_chat(usr, "[player_ip]", confidential = TRUE)',
    'var/a = "[C.address]"\tvar/b = "from [a]"\tmessage_admins(b)',
    'matches += "ID ([client.computer_id])"\tmessage_admins("has the same [matches] as")',
]
WITHOUT_ADDRESS = [
    'log_admin("[client.address]")',
    '// message_admins("[client.address]")',
    'message_admins_unrecorded("[client.address]")',
    'message_admins("the ip and the address of \\"[key]\\"")',
    'message_admins("The recipe [recipe] and the ship [ship]")',
    'var/msg = "[client.address]"\tmessage_admins("no address")',
    '/proc/a()\n\tvar/msg = "[client.address]"\n/proc/b(msg)\n\tmessage_admins(msg)',
    'var/token = md5("[rand(0,9)][address][rand(0,9)][computer_id]")\tto_chat(src, "[token]")',
    'if(address == "[client.address]")\tmessage_admins("[key] is back")',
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

    def test_receipt_needs_a_mark_and_can_be_public(self):
        for text in ("Message transmitted.", "Сообщение передано."):
            for mark, lines in (("null", [2]), ("confidential = is_secret", [2]), ("confidential = FALSE", []), ("confidential = TRUE", [])):
                with self.subTest(text=text, mark=mark):
                    self.assertEqual(find(f'\nto_chat(user, "{text}", {mark})'), lines)

    def test_message_after_a_mute_check_is_found(self):
        for source in AFTER_MUTE_CHECK:
            with self.subTest(source):
                self.assertEqual(find(source), [2])
                self.assertEqual(find(source[:-1] + ", confidential = TRUE)"), [])

        for source in NOT_AFTER_MUTE_CHECK:
            with self.subTest(source):
                self.assertEqual(find(source), [])

    def test_text_on_a_screen_needs_a_mark_in_admin_files(self):
        for mark, lines in (("null", [2]), ("is_from_staff = FALSE", [2]), ("is_from_staff = TRUE", [])):
            with self.subTest(mark):
                source = f"\nshow_blurb(target, 15, message, {mark})"
                self.assertEqual(check_staff_messages.find_open_blurbs(source, ADMIN_FILE), lines)
                self.assertEqual(check_staff_messages.find_open_blurbs(source, GAME_FILE), [])

    def test_address_is_found(self):
        for source in WITH_ADDRESS:
            with self.subTest(source):
                self.assertEqual(check_staff_messages.find_addresses("\n" + source), [2])
                self.assertEqual(check_staff_messages.find_addresses("\n" + source[:-1] + ", confidential = CHAT_NOT_RECORDED)"), [])
                self.assertNotEqual(check_staff_messages.find_addresses("\n" + source[:-1] + ", confidential = TRUE)"), [])

    def test_no_address_is_fine(self):
        for source in WITHOUT_ADDRESS:
            with self.subTest(source):
                self.assertEqual(check_staff_messages.find_addresses(source), [])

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
        for mark in ("MESSAGE_TYPE_ADMINPM", "confidential = TRUE", "confidential = CHAT_NOT_RECORDED", "confidential = confidential", "confidential = !!holder"):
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
