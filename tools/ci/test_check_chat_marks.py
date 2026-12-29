"""Self-test for check_chat_marks.py. Run from the repo root: python tools/ci/test_check_chat_marks.py"""
import contextlib
import io
import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_chat_marks


def lines(source, in_staff_dir=True, tools=None):
    """Returns the lines of the calls that fail."""
    code = check_chat_marks.strip_text(source)
    if tools is None:
        tools = check_chat_marks.find_tools([code])
    return [failure.lineno for failure in check_chat_marks.check_code(code, "file.dm", in_staff_dir, tools)]


def in_proc(body, head="/proc/example(mob/user)"):
    return head + "\n" + "".join(f"\t{line}\n" for line in body.split("\n"))


class Marks(unittest.TestCase):
    """What a call in a staff folder has to give."""

    def assert_fails(self, call):
        self.assertEqual(lines(in_proc(call)), [2], call)

    def assert_passes(self, call):
        self.assertEqual(lines(in_proc(call)), [], call)

    def test_no_mark(self):
        self.assert_fails('to_chat(user, "text")')
        self.assert_fails('to_chat_immediate(user, "text")')
        self.assert_fails('to_chat (user, "text")')
        self.assert_fails('SStickets.to_chat_safe(user, "text")')

    def test_named(self):
        self.assert_passes('to_chat(user, "text", confidential = TRUE)')
        self.assert_passes('to_chat(user, "text", confidential = FALSE)')
        self.assert_passes('to_chat(user, "text", confidential=!!holder)')
        self.assert_passes('to_chat(confidential = TRUE, target = user, html = "text")')
        self.assert_passes('to_chat_immediate(user, "text", confidential = TRUE)')

    def test_positional(self):
        self.assert_passes('to_chat(user, "text", MESSAGE_TYPE_ADMINLOG)')
        self.assert_passes('to_chat(user, "text", null, null, FALSE, TRUE, TRUE, TRUE)')
        self.assert_fails('to_chat(user, "text", null, null, FALSE, TRUE, TRUE)')
        self.assert_fails('to_chat(user, "text", null, MESSAGE_TYPE_ADMINLOG)')
        self.assert_passes('to_chat_safe(user, "text", TRUE)')

    def test_staff_types(self):
        for channel in ("ADMINPM", "MENTORPM", "ADMINCHAT", "MENTORCHAT", "DEVCHAT", "EVENTCHAT", "ADMINLOG", "ATTACKLOG", "DEBUG"):
            self.assert_passes(f'to_chat(user, "text", MESSAGE_TYPE_{channel})')
            self.assert_passes(f'to_chat(user, "text", type = MESSAGE_TYPE_{channel})')

    def test_public_types(self):
        for channel in ("SYSTEM", "LOCALCHAT", "RADIO", "INFO", "WARNING", "DEADCHAT", "OOC", "COMBAT"):
            self.assert_fails(f'to_chat(user, "text", MESSAGE_TYPE_{channel})')
            self.assert_fails(f'to_chat(user, "text", type = MESSAGE_TYPE_{channel})')
        self.assert_passes('to_chat(user, "text", MESSAGE_TYPE_INFO, confidential = TRUE)')
        self.assert_passes('to_chat(user, "text", type = MESSAGE_TYPE_INFO, confidential = FALSE)')

    def test_types_not_known_here(self):
        self.assert_fails('to_chat(user, "text", message_type)')
        self.assert_fails('to_chat(user, "text", type = message_type)')
        self.assert_fails('to_chat(user, "text", type = "adminlog")')
        self.assert_fails('to_chat(user, "text", type = is_mentor ? MESSAGE_TYPE_MENTORPM : MESSAGE_TYPE_ADMINPM)')
        self.assert_passes('to_chat(user, "text", type = message_type, confidential = TRUE)')

    def test_null(self):
        self.assert_fails('to_chat(user, "text", type = null)')
        self.assert_fails('to_chat(user, "text", null)')
        self.assert_fails('to_chat(user, "text", confidential = null)')
        self.assert_fails('to_chat(user, "text", confidential = (null))')
        self.assert_fails('to_chat(user, "text", confidential = ( (null) ))')
        self.assert_fails('to_chat(user, "text", null, null, FALSE, TRUE, TRUE, (null))')
        self.assert_passes('to_chat(user, "text", type = null, confidential = TRUE)')
        self.assert_passes('to_chat(user, "text", confidential = (null_check))')

    def test_comparison(self):
        self.assert_fails('to_chat(user, "text", confidential == TRUE)')
        self.assert_fails('to_chat(user, "text", type == MESSAGE_TYPE_ADMINLOG)')

    def test_other_arguments(self):
        self.assert_fails('to_chat(user, html = "text")')
        self.assert_fails('to_chat(user, "text", avoid_highlighting = TRUE)')
        self.assert_fails('to_chat(user, "text", ticket_id = 1)')

    def test_mark_in_the_text(self):
        self.assert_fails('to_chat(user, "text, confidential = TRUE")')
        self.assert_fails('to_chat(user, "text", text = "MESSAGE_TYPE_ADMINLOG, type = MESSAGE_TYPE_ADMINLOG")')
        self.assert_fails('to_chat(user, "a \\", confidential = TRUE")')

    def test_mark_of_an_inner_call(self):
        self.assert_fails('to_chat(user, get_text(user, "text", confidential = TRUE))')
        self.assert_fails('to_chat(user, "[get_text(user, confidential = TRUE)]")')

    def test_mark_in_a_comment(self):
        self.assert_fails('to_chat(user, "text") // confidential = TRUE')
        self.assert_fails('to_chat(user, "text" /*, confidential = TRUE */)')

    def test_brackets_in_strings(self):
        self.assert_passes('to_chat(user, "a) b", confidential = TRUE)')
        self.assert_passes('to_chat(user, "a ( b", confidential = TRUE)')
        self.assert_passes('to_chat(user, "\\[ \\"", confidential = TRUE)')
        self.assert_passes('to_chat(user, "[x ? "a)" : "b, [y["("]]"]", confidential = TRUE)')
        self.assert_passes('to_chat(user, "[get_text("b))")]", confidential = TRUE)')
        self.assert_passes("to_chat(user, icon('icons/a(b.dmi'), confidential = TRUE)")
        self.assert_passes('to_chat(user, {"a " ) b"}, confidential = TRUE)')
        self.assert_passes('to_chat(user, {"a\n) b"}, confidential = TRUE)')
        self.assert_passes('to_chat(user, @"a\\", confidential = TRUE)')
        self.assert_passes('to_chat(user, @{"a " [ ) b"}, confidential = TRUE)')
        self.assert_fails('to_chat(user, "a, b, c, d, e, f, g, h, i")')
        self.assert_fails('to_chat(user, "[pick(1, 2, 3)], [list(4, 5, 6, 7)[1]]")')

    def test_several_lines(self):
        self.assertEqual(lines(in_proc('to_chat(\n\tuser,\n\t"text",\n\tconfidential = TRUE,\n)')), [])
        self.assertEqual(lines(in_proc('to_chat(user, "a\\\n\tb \\\n\tc", \\\n\tconfidential = TRUE)')), [])
        self.assertEqual(lines(in_proc('return\nto_chat(\n\tuser,\n\t"text",\n)\nto_chat(user, "a\\\n\tb")')), [3, 7])

    def test_comments(self):
        self.assert_passes('// to_chat(user, "text")')
        self.assert_passes('/* to_chat(user, "text") /* inner */ to_chat(user, "text") */')
        self.assertEqual(lines(in_proc("// don't \"\nto_chat(user, \"text\")\n/* it's */ to_chat(user, \"text\")")), [3, 4])
        self.assertEqual(lines(in_proc('#warn don\'t\nto_chat(user, "text")')), [3])
        self.assertEqual(lines(in_proc('var/url = "byond://?a"\nto_chat(user, "text")')), [3])

    def test_string_without_an_end(self):
        self.assertEqual(lines(in_proc('log("text)\nto_chat(user, "text")')), [3])

    def test_names(self):
        self.assert_passes('not_to_chat(user, "text")')
        self.assert_passes('to_chat_check_changed_vars(user)')
        self.assertEqual(lines('/proc/to_chat(target, html)\n\treturn\n'), [])

    def test_callback(self):
        self.assert_fails('addtimer(CALLBACK(GLOBAL_PROC, /proc/to_chat, user, "text"), 1 SECONDS)')
        self.assert_fails('addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), user, "text"), 1 SECONDS)')
        self.assert_passes('addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), user, "text", MESSAGE_TYPE_ADMINLOG), 1 SECONDS)')
        self.assert_fails('addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), user, "text", MESSAGE_TYPE_INFO), 1 SECONDS)')
        self.assert_fails('addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat)), 1 SECONDS)')


class Tools(unittest.TestCase):
    """What makes a call outside of the staff folders one of staff."""

    CALL = 'to_chat(user, "text")'

    def assert_tool(self, source, expected):
        self.assertEqual(lines(source, in_staff_dir=False), expected, source)

    def test_player_proc(self):
        self.assert_tool(in_proc(self.CALL), [])
        self.assert_tool(in_proc("if(user.client.holder)\n\treturn\n" + self.CALL), [])

    def test_definition(self):
        self.assert_tool(in_proc(self.CALL, 'ADMIN_VERB(example, R_ADMIN, "Example", "Text.", ADMIN_CATEGORY_MAIN)'), [2])
        self.assert_tool(in_proc(self.CALL, 'ADMIN_VERB_ONLY_CONTEXT_MENU(example, R_ADMIN, "Example", /mob)'), [2])
        self.assert_tool(in_proc(self.CALL, "/datum/admins/proc/example(mob/user)"), [2])
        self.assert_tool(in_proc(self.CALL, "/datum/admin_verb/example/run(mob/user)"), [2])
        self.assert_tool(in_proc(self.CALL, 'GAME_VERB(/client, example, "Example", VERB_CATEGORY_OOC)'), [])

    def test_check_of_rights(self):
        for check in ("check_rights(R_ADMIN)", "check_rights_for(user, R_ADMIN)", "check_rights_client(R_ADMIN, FALSE, user)",
                "check_rights_all(R_ADMIN)", "is_admin(user)", "is_developer(user)", "ADMIN_CHECK(user)", "FULL_ADMIN_CHECK(user)",
                "IsAdminAdvancedProcCall()"):
            self.assert_tool(in_proc(f"if(!{check})\n\treturn\n{self.CALL}"), [4])
            self.assert_tool(in_proc(f"{self.CALL}\nif(!{check})\n\treturn"), [2])
        self.assert_tool(in_proc(f'log("check_rights(R_ADMIN)") // check_rights(R_ADMIN)\n{self.CALL}'), [])

    def test_admins(self):
        self.assert_tool(in_proc("for(var/client/C in GLOB.admins)\n\tto_chat(C, \"text\")"), [3])
        self.assert_tool(in_proc("for(var/client/C as anything in GLOB.admins)\n\tto_chat(C, \"text\")"), [3])
        self.assert_tool(in_proc(f'to_chat(GLOB.admins, "text")\n{self.CALL}'), [2])
        self.assert_tool(in_proc('to_chat_immediate(GLOB.admins, "text")'), [2])
        self.assert_tool(in_proc('to_chat_safe(GLOB.admins, "text")'), [2])
        self.assert_tool(in_proc(f"GLOB.admins += user\n{self.CALL}"), [])
        self.assert_tool(in_proc(f"for(var/i in 1 to length(GLOB.admins))\n\t{self.CALL}"), [])
        self.assert_tool(in_proc(f"for(var/client/C in GLOB.clients - GLOB.admins)\n\t{self.CALL}"), [])
        self.assert_tool(in_proc(f"for(var/client/C in GLOB.clients)\n\tif(C in GLOB.admins)\n\t\t{self.CALL}"), [])

    def test_list_made_from_the_admins(self):
        self.assert_tool(in_proc(f"for(var/client/C in (GLOB.admins - src))\n\t{self.CALL}"), [3])
        self.assert_tool(in_proc(f"for(var/client/C as anything in ( (GLOB.admins) | user.client))\n\t{self.CALL}"), [3])
        self.assert_tool(in_proc('to_chat((GLOB.admins - src), "text")'), [2])

    def test_loop_on_several_lines(self):
        self.assert_tool(in_proc(f"for(var/client/C in \\\n\tGLOB.admins)\n\t{self.CALL}"), [4])
        self.assert_tool(in_proc(f"for(var/client/C \\\n\tin GLOB.admins)\n\t{self.CALL}"), [4])
        self.assert_tool(in_proc(f"for(\n\tvar/client/C in GLOB.admins\n)\n\t{self.CALL}"), [5])

    def test_named_target(self):
        self.assert_tool(in_proc('to_chat(html = "text", target = GLOB.admins)'), [2])
        self.assert_tool(in_proc('to_chat(target = GLOB.admins, html = "text")'), [2])
        self.assert_tool(in_proc('to_chat(html = length(GLOB.admins), target = user)'), [])

    def test_text_of_staff(self):
        for name in ("GLOB.admin_notice", "GLOB.custom_event_msg"):
            self.assert_tool(in_proc(f'to_chat(user, {name})\n{self.CALL}'), [2])
            self.assert_tool(in_proc(f'to_chat(user, span_alert("Text: [html_encode({name})]"))'), [2])
            self.assert_tool(in_proc(f'to_chat(user, "[{name}]", MESSAGE_TYPE_INFO)'), [2])
            self.assert_tool(in_proc(f'to_chat(user, "[{name}]", confidential = TRUE)'), [])
            self.assert_tool(in_proc(f'if({name})\n\tto_chat(user, "{name}")'), [])

    def test_end_of_a_proc(self):
        tool = in_proc("check_rights(R_ADMIN)", "/proc/tool(mob/user)")
        self.assert_tool(tool + "\n" + in_proc(self.CALL), [])
        self.assert_tool(in_proc(self.CALL) + tool, [])
        self.assert_tool(tool + "\n// a comment\n\n#ifdef TESTING\n\t" + self.CALL + "\n#endif\n", [7])
        self.assert_tool("/proc/tool(\n\tmob/user,\n)\n\tcheck_rights(R_ADMIN)\n\t" + self.CALL + "\n", [5])

    def test_macro(self):
        self.assert_tool('#define NOTIFY(text) to_chat(GLOB.admins, \\\n\ttext)\n', [1])
        self.assert_tool('#define NOTIFY(user) if(check_rights(R_ADMIN)) \\\n\tto_chat(user, "text")\n', [2])
        # The macro isn't part of the proc around it, and doesn't end the proc
        self.assert_tool(in_proc(f"check_rights(R_ADMIN)\n#define NUMBER 1\n{self.CALL}"), [4])
        self.assert_tool(in_proc(self.CALL) + "#define CAN_USE(user) check_rights(R_ADMIN)\n", [])

    def test_called_by_an_admin_verb(self):
        verb = in_proc("user.example()", 'ADMIN_VERB(verb, R_ADMIN, "Verb", "Text.", ADMIN_CATEGORY_MAIN)')
        self.assert_tool(verb + in_proc(self.CALL, "/client/proc/example()"), [4])
        self.assert_tool(verb + in_proc(self.CALL, "/client/proc/other()"), [])
        self.assert_tool(verb + in_proc(self.CALL, "/mob/proc/example()"), [])

    def test_admin_interface(self):
        panel = in_proc("return ADMIN_STATE(R_ADMIN)", "/datum/panel/ui_state(mob/user)")
        self.assert_tool(panel + in_proc(self.CALL, "/datum/panel/ui_act(action)"), [4])
        self.assert_tool(panel + in_proc(self.CALL, "/datum/panel/proc/example(mob/user)"), [4])
        self.assert_tool(panel + in_proc(self.CALL, "/datum/panel/small/proc/example(mob/user)"), [4])
        self.assert_tool(panel + in_proc(self.CALL, "/datum/panel_other/proc/example(mob/user)"), [])
        everyone = in_proc("return GLOB.always_state", "/datum/panel/ui_state(mob/user)")
        self.assert_tool(everyone + in_proc(self.CALL, "/datum/panel/ui_act(action)"), [])

    def test_interface_that_checks_rights(self):
        for check in ("check_rights_client(R_ADMIN, FALSE, user)", "is_admin(user)"):
            panel = in_proc(f"return {check} ? UI_INTERACTIVE : UI_CLOSE", "/datum/panel/ui_status(mob/user)")
            self.assert_tool(panel + in_proc(self.CALL, "/datum/panel/ui_act(action)"), [4])
            self.assert_tool(panel + in_proc(self.CALL, "/datum/panel_other/ui_act(action)"), [])
        everyone = in_proc("return UI_INTERACTIVE", "/datum/panel/ui_status(mob/user)")
        self.assert_tool(everyone + in_proc(self.CALL, "/datum/panel/ui_act(action)"), [])


class SharedProcs(unittest.TestCase):
    """The procs that show what characters say and do."""

    HEADS = (
        "/mob/proc/hear_say(list/message_pieces)",
        "/mob/living/simple_animal/parrot/hear_say(list/message_pieces)",
        "/mob/proc/hear_radio(list/message_pieces)",
        "/mob/proc/hear_sleep(message, confidential = FALSE)",
        "/mob/proc/hear_holopad_talk(list/message_pieces)",
        "/mob/living/silicon/ai/proc/relay_speech(mob/living/M, list/message_pieces, verb)",
        "/mob/proc/show_message(msg, type)",
        "/atom/proc/visible_message(message)",
        "/mob/visible_message(message)",
        "/atom/proc/audible_message(message)",
        "/atom/proc/atom_say(message)",
        "/mob/proc/manual_emote(text)",
        "/proc/runechat_emote(atom/user, text)",
        "/proc/say_dead_direct(message)",
        "/proc/send_to_observers(message)",
        "/proc/relay_to_list_and_observers(message)",
        "/datum/announcer/proc/announce_message(message)",
        "/datum/language/proc/broadcast(mob/living/speaker, message)",
        "/datum/language/binary/broadcast(mob/living/speaker, message)",
    )

    def test_mark_is_needed(self):
        for head in self.HEADS:
            for call in ('to_chat(src, "text")', 'to_chat(src, "text", MESSAGE_TYPE_RADIO)', "listener.show_message(message, 2)"):
                self.assertEqual(lines(in_proc(call, head), in_staff_dir=False), [2], (head, call))

    def test_marked(self):
        for head in self.HEADS:
            for call in ('to_chat(src, "text", confidential = FALSE)', "listener.show_message(message, 2, confidential = is_staff_speech())"):
                self.assertEqual(lines(in_proc(call, head), in_staff_dir=False), [], (head, call))

    def test_type_is_not_enough(self):
        self.assertEqual(lines(in_proc('to_chat(src, "text", MESSAGE_TYPE_ADMINLOG)', self.HEADS[0]), in_staff_dir=False), [2])

    def test_null(self):
        self.assertEqual(lines(in_proc("listener.show_message(message, confidential = null)", self.HEADS[0]), in_staff_dir=False), [2])

    def test_position(self):
        marked = "listener.show_message(message, 2, null, null, null, FALSE, TRUE)"
        self.assertEqual(lines(in_proc(marked, self.HEADS[0]), in_staff_dir=False), [])
        self.assertEqual(lines(in_proc("listener.show_message(message, 2, null, null, null, FALSE)", self.HEADS[0]), in_staff_dir=False), [2])

    def test_procs_exist(self):
        code_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "code")
        code = "\n".join(check_chat_marks.read_codes(code_dir).values())
        for name in (*check_chat_marks.SHARED_PROCS, "broadcast"):
            self.assertRegex(code, rf"(?m)^(?:/[\w/]+)?/proc/{name}\(", name)

    def test_every_call_counts(self):
        source = in_proc('to_chat(src, "text", confidential = FALSE)\nto_chat(src, "text")\nshow_message("text")', self.HEADS[0])
        self.assertEqual(lines(source, in_staff_dir=False), [3, 4])

    def test_other_procs(self):
        for head in ("/mob/proc/hear_say_again(message)", "/mob/proc/get_visible_message(message)", "/obj/item/radio/proc/broadcast(message)", "/mob/proc/other()"):
            source = in_proc('to_chat(src, "text")\nlistener.show_message("text")', head)
            self.assertEqual(lines(source, in_staff_dir=False), [], head)


class Run(unittest.TestCase):
    def run_check(self, files, event="pull_request"):
        with tempfile.TemporaryDirectory() as folder:
            for name, source in files.items():
                path = os.path.join(folder, name)
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "w", encoding="utf-8") as file:
                    file.write(source)
            output = io.StringIO()
            with contextlib.redirect_stdout(output), mock.patch.dict(os.environ, {"GITHUB_EVENT_NAME": event}):
                code = check_chat_marks.main(["--code-dir", folder])
            return code, output.getvalue().replace(folder.replace("\\", "/"), "code")

    def test_failure(self):
        code, output = self.run_check({"modules/admin/a.dm": in_proc('to_chat(user, "text")'), "game/b.dm": in_proc('to_chat(user, "text")')})
        self.assertEqual(code, 1)
        self.assertIn("code/modules/admin/a.dm:2: to_chat() with a message of staff", output)
        self.assertIn("confidential = TRUE", output)
        self.assertIn("confidential = FALSE", output)
        self.assertIn("of the types only those of staff channels say it", output)
        self.assertNotIn("b.dm", output)

    def test_run_by_hand(self):
        code, output = self.run_check({"modules/admin/a.dm": in_proc('to_chat(user, "text")')}, "workflow_dispatch")
        self.assertEqual(code, 0)
        self.assertIn("::warning file=code/modules/admin/a.dm,line=2::code/modules/admin/a.dm:2: to_chat() with a message of staff", output)
        self.assertIn("1 warning(s)", output)

    def test_other_events(self):
        for event in ("pull_request", "merge_group", "push", ""):
            code, output = self.run_check({"modules/admin/a.dm": in_proc('to_chat(user, "text")')}, event)
            self.assertEqual(code, 1, event)
            self.assertNotIn("::warning", output)

    def test_file_name_in_warning(self):
        failure = check_chat_marks.Failure("a,b:%\r\n::error::c.dm", 1, "text")
        self.assertEqual(check_chat_marks.get_warning(failure), "::warning file=a%2Cb%3A%25%0D%0A%3A%3Aerror%3A%3Ac.dm,line=1::a,b:%25%0D%0A::error::c.dm:1: text")

    def test_staff_folders(self):
        for folder in ("modules/admin", "modules/admin/verbs", "modules/buildmode/submodes"):
            code, output = self.run_check({f"{folder}/a.dm": in_proc('to_chat(user, "text")')})
            self.assertEqual(code, 1, folder)
        code, output = self.run_check({"modules/administration/a.dm": in_proc('to_chat(user, "text")')})
        self.assertEqual(code, 0)

    def test_success(self):
        code, output = self.run_check({"modules/admin/a.dm": in_proc('to_chat(user, "text", confidential = TRUE)')})
        self.assertEqual((code, output), (0, "check_chat_marks: no errors\n"))

    def test_tool_in_another_file(self):
        verb = in_proc("user.example()", 'ADMIN_VERB(verb, R_ADMIN, "Verb", "Text.", ADMIN_CATEGORY_MAIN)')
        code, output = self.run_check({"a.dm": in_proc('to_chat(src, "text")', "/client/proc/example()"), "b.dm": verb})
        self.assertEqual(code, 1)
        self.assertIn("code/a.dm:2:", output)

    def test_interface_in_another_file(self):
        act = in_proc('to_chat(user, "text")', "/datum/panel/ui_act(action)")
        for head, body in (("ui_state", "return ADMIN_STATE(R_ADMIN)"), ("ui_status", "return is_admin(user) ? UI_INTERACTIVE : UI_CLOSE")):
            code, output = self.run_check({"a.dm": act, "b.dm": in_proc(body, f"/datum/panel/{head}(mob/user)")})
            self.assertEqual(code, 1, head)
            self.assertIn("code/a.dm:2:", output)

    def test_shared_proc_without_chat_calls(self):
        code, output = self.run_check({"holder.dm": in_proc("listener.show_message(message)", "/obj/item/holder/proc/show_message(message)")})
        self.assertEqual(code, 1)
        self.assertIn("code/holder.dm:2: show_message() in a shared proc", output)

    def test_no_folder(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(check_chat_marks.main(["--code-dir", "no/such/folder"]), 1)


if __name__ == "__main__":
    unittest.main()
