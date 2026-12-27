"""Self-test for check_config_keys.py. Run from the repo root: python tools/ci/test_check_config_keys.py"""
import contextlib
import io
import os
import sys
import tempfile
import textwrap
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_config_keys

BASE_DM = """\
/datum/config_entry
	var/protection = NONE
	var/abstract_type = /datum/config_entry

/datum/config_entry/string
	default = ""
	abstract_type = /datum/config_entry/string

/datum/config_entry/string/ValidateAndSet(str_val)
	return TRUE

/datum/config_entry/number
	abstract_type = /datum/config_entry/number

/datum/config_entry/flag
	abstract_type = /datum/config_entry/flag

/datum/config_entry/str_list
	abstract_type = /datum/config_entry/str_list
"""

ENTRIES_DM = """\
/datum/config_entry/flag/alpha

/datum/config_entry/string/beta

	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_SECRET

/datum/config_entry/flag/gamma // a trailing comment on the type line

/datum/config_entry/number/movedelay
	abstract_type = /datum/config_entry/number/movedelay

/datum/config_entry/number/movedelay/run_delay
	default = 1

/datum/config_entry/str_list/hooks
	abstract_type = /datum/config_entry/str_list/hooks
	protection = CONFIG_ENTRY_SECRET // webhook URLs

/datum/config_entry/str_list/hooks/admin_hook

/datum/config_entry/str_list/hooks/public_hook
	protection = CONFIG_ENTRY_LOCKED

/datum/config_entry/flag/delta
	var/static/list/cache

	ValidateAndSet(str_val)
		protection = CONFIG_ENTRY_SECRET
		return ..()

/datum/config_entry/flag/delta/proc/reset()
	protection = CONFIG_ENTRY_SECRET
"""

ALL_KEYS = """\
ALPHA
BETA
# GAMMA
RUN_DELAY 2
ADMIN_HOOK
PUBLIC_HOOK https://example.org
DELTA
"""

HIDDEN_ONLY_DM = """\
/datum/config_entry/string/host
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_HIDDEN
"""


class Tree:
    """A temp repo layout: `code/` and `config/`, written from {relative path: text}."""

    def __init__(self, testcase, config=None, code=None):
        self.dir = testcase.enterContext(tempfile.TemporaryDirectory())
        self.code_dir = os.path.join(self.dir, "code")
        self.root = os.path.join(self.dir, "config", "config.txt")
        self.write({"code/config_entry.dm": BASE_DM, "code/entries/entries.dm": ENTRIES_DM, **(code or {})})
        self.write({"config/config.txt": ALL_KEYS} if config is None else config)

    def write(self, files):
        for relative, text in files.items():
            path = os.path.join(self.dir, relative)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as file:
                file.write(textwrap.dedent(text))

    def path(self, relative):
        return os.path.join(self.dir, relative)

    def check(self):
        return check_config_keys.check(self.root, self.code_dir)


def located(failures, rule=None):
    return [(os.path.basename(f.filename), f.lineno) for f in failures if rule is None or f.rule == rule]


class Clean(unittest.TestCase):
    def test_full_config_passes(self):
        self.assertEqual(Tree(self).check(), [])

    def test_main_exits_zero(self):
        tree = Tree(self)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = check_config_keys.main([tree.root, "--code-dir", tree.code_dir])
        self.assertEqual(code, 0, out.getvalue())


class Entries(unittest.TestCase):
    def test_parsed_names(self):
        entries = check_config_keys.parse_entries(Tree(self).code_dir)
        self.assertEqual(sorted(entries), ["admin_hook", "alpha", "beta", "delta", "gamma", "public_hook", "run_delay"])

    def test_hidden_flags(self):
        entries = check_config_keys.parse_entries(Tree(self).code_dir)
        hidden = sorted(name for name, found in entries.items() if any(e.hidden for e in found))
        self.assertEqual(hidden, ["admin_hook", "beta"])

    def test_secret_flags(self):
        tree = Tree(self, code={"code/entries/extra.dm": HIDDEN_ONLY_DM})
        entries = check_config_keys.parse_entries(tree.code_dir)
        self.assertEqual(sorted(name for name, found in entries.items() if any(e.secret for e in found)), ["admin_hook", "beta"])
        self.assertTrue(entries["host"][0].hidden)

    def test_comment_line_inside_type_block_keeps_block(self):
        tree = Tree(self, code={"code/entries/extra.dm": "/datum/config_entry/string/epsilon\n// a note\n\tprotection = CONFIG_ENTRY_HIDDEN\n"})
        self.assertTrue(check_config_keys.parse_entries(tree.code_dir)["epsilon"][0].hidden)

    def test_hidden_named_in_trailing_comment_is_not_hidden(self):
        tree = Tree(self, code={"code/entries/extra.dm": "/datum/config_entry/string/zeta\n\tprotection = CONFIG_ENTRY_LOCKED // not CONFIG_ENTRY_HIDDEN\n"})
        self.assertFalse(check_config_keys.parse_entries(tree.code_dir)["zeta"][0].hidden)

    def test_definition_location(self):
        entry = check_config_keys.parse_entries(Tree(self).code_dir)["gamma"][0]
        self.assertEqual((os.path.basename(entry.filename), entry.lineno), ("entries.dm", 7))


class UnknownKeys(unittest.TestCase):
    def rule_failures(self, extra):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + extra})
        return located(tree.check(), check_config_keys.RULE_UNKNOWN)

    def test_unknown_key_reported_with_line(self):
        self.assertEqual(self.rule_failures("BOGUS 1\n"), [("config.txt", 8)])

    def test_keys_are_case_insensitive(self):
        self.assertEqual(self.rule_failures("Alpha\nrun_delay 3\n"), [])

    def test_lock_marker_is_stripped(self):
        self.assertEqual(self.rule_failures("@ALPHA\n@BOGUS\n"), [("config.txt", 9)])

    def test_trailing_comment_type_is_known(self):
        self.assertEqual(self.rule_failures("GAMMA\n"), [])

    def test_abstract_type_is_not_a_key(self):
        self.assertEqual(self.rule_failures("MOVEDELAY 1\nHOOKS\n"), [("config.txt", 8), ("config.txt", 9)])

    def test_directives_are_not_keys(self):
        self.assertEqual(self.rule_failures("$reset ALPHA\n$RESET BETA\n"), [])

    def test_unknown_directive_reported(self):
        self.assertEqual(self.rule_failures("$inclde other.txt\n@$bogus\n$\n"), [("config.txt", 8), ("config.txt", 9), ("config.txt", 10)])

    def test_reset_of_unknown_key_reported(self):
        self.assertEqual(self.rule_failures("$reset BOGUS\n$reset\n$reset ALPHA\n"), [("config.txt", 8), ("config.txt", 9)])

    def test_directive_messages(self):
        failures = Tree(self, config={"config/config.txt": ALL_KEYS + "$inclde other.txt\n$reset BOGUS\n$reset\n"}).check()
        self.assertEqual([f.message for f in failures], [
            "$INCLDE is not a config directive; the loader knows $include and $reset",
            "$reset of BOGUS, which is not a config entry; the loader skips the line",
            "$reset without a config key",
        ])

    def test_directive_names_only_printable_keys(self):
        lines = "$reset hunter2!\n$s3cr3t!x\n$reset betahunter2\n$betahunter2\n"
        failures = Tree(self, config={"config/config.txt": ALL_KEYS + lines}).check()
        unknown = [f for f in failures if f.rule == check_config_keys.RULE_UNKNOWN]
        self.assertEqual(len(unknown), 4)
        for failure in unknown:
            self.assertNotIn("hunter2", failure.message.lower())
            self.assertNotIn("s3cr3t", failure.message.lower())

    def test_line_numbers_count_newlines_only(self):
        self.assertEqual(self.rule_failures("# page\x0cbreak\nBOGUS\n"), [("config.txt", 9)])

    def test_comments_and_blank_lines_are_skipped(self):
        self.assertEqual(self.rule_failures("\n   \n# BOGUS 1\n  #BOGUS\n"), [])


class SecretValues(unittest.TestCase):
    def rule_failures(self, config, code=None):
        tree = Tree(self, config={"config/config.txt": config}, code=code)
        return located(tree.check(), check_config_keys.RULE_SECRET)

    def test_secret_value_reported(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "BETA hunter2\n"), [("config.txt", 8)])

    def test_locked_secret_value_reported(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "@BETA hunter2\n"), [("config.txt", 8)])

    def test_active_placeholder_reported(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "BETA CHANGEME\n"), [("config.txt", 8)])

    def test_secret_without_value_passes(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "BETA\nBETA   \n# BETA\n#BETA CHANGEME\n## @ADMIN_HOOK CHANGEME\n"), [])

    def test_commented_secret_value_reported(self):
        config = ALL_KEYS + "# BETA hunter2\n## @ADMIN_HOOK https://hook\n#BETA\thunter2\n#BETA changeme\n"
        self.assertEqual(self.rule_failures(config), [("config.txt", n) for n in (8, 9, 10, 11)])

    def test_commented_prose_is_not_a_value(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "## Set in overrides.txt (private).\n# The BETA password\n"), [])

    def test_commented_secret_of_several_words_reported(self):
        config = ALL_KEYS + "## BETA: correct horse battery\n# BETA: set in overrides.txt\n"
        failures = self.rule_failures(config)
        self.assertEqual(failures, [("config.txt", 8), ("config.txt", 9)])

    def test_loose_commented_secret_reported(self):
        lines = ["## BETA: hunter2", "#BETA:\thunter2", "#  BETA hunter2", "#\tBETA hunter2", "# beta hunter2", "#BETA=hunter2", "#BETA:hunter2", "# @beta\thunter2", "#@ BETA hunter2", "#BETAhunter2", "## admin_hookx"]
        config = ALL_KEYS + "".join(line + "\n" for line in lines)
        self.assertEqual(self.rule_failures(config), [("config.txt", 8 + n) for n in range(len(lines))])

    def test_loose_commented_placeholder_passes(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "#BETA CHANGEME   \n#BETA=CHANGEME\n#BETA:CHANGEME\n# BETA: CHANGEME\n#  beta\n"), [])

    def test_inherited_secret_value_reported(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "ADMIN_HOOK https://hook\n"), [("config.txt", 8)])

    def test_subtype_override_is_not_secret(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "PUBLIC_HOOK https://hook\n# PUBLIC_HOOK https://hook\n"), [])

    def test_hidden_entry_may_have_value(self):
        config = ALL_KEYS + "HOST localhost\n# HOST 127.0.0.1\n"
        self.assertEqual(self.rule_failures(config, code={"code/entries/extra.dm": HIDDEN_ONLY_DM}), [])

    def test_protection_in_proc_body_is_ignored(self):
        self.assertEqual(self.rule_failures(ALL_KEYS + "DELTA 1\n# DELTA 1\n"), [])

    def test_value_is_never_printed(self):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + "BETA hunter2\nADMIN_HOOK s3cr3t\n# BETA t0psecret\n"})
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = check_config_keys.main([tree.root, "--code-dir", tree.code_dir])
        self.assertEqual(code, 1)
        self.assertIn("config.txt:8: BETA", out.getvalue())
        self.assertNotIn("hunter2", out.getvalue().lower())
        self.assertNotIn("s3cr3t", out.getvalue().lower())
        self.assertIn("config.txt:10: BETA", out.getvalue())
        self.assertNotIn("t0psecret", out.getvalue().lower())

    def test_value_glued_to_key_is_never_printed(self):
        for line in ["BETA=hunter2", "BETA\thunter2", "@BETA:hunter2", "BETA=hunter2 more", "BETAhunter2", "admin_hookS3CR3T x"]:
            with self.subTest(line=line):
                tree = Tree(self, config={"config/config.txt": ALL_KEYS + line + "\n"})
                out = io.StringIO()
                with contextlib.redirect_stdout(out):
                    code = check_config_keys.main([tree.root, "--code-dir", tree.code_dir])
                self.assertEqual(code, 1)
                self.assertIn("config.txt:8: ", out.getvalue())
                self.assertNotIn("hunter2", out.getvalue().lower())
                self.assertNotIn("s3cr3t", out.getvalue().lower())


class Undocumented(unittest.TestCase):
    def rule_failures(self, config):
        tree = Tree(self, config={"config/config.txt": config})
        return [(os.path.basename(f.filename), f.lineno, f.message.split()[0])
            for f in tree.check() if f.rule == check_config_keys.RULE_UNDOCUMENTED]

    def without(self, key_line):
        return ALL_KEYS.replace(key_line + "\n", "")

    def test_missing_entry_names_definition(self):
        self.assertEqual(self.rule_failures(self.without("ALPHA")), [("entries.dm", 1, "/datum/config_entry/flag/alpha")])

    def test_trailing_comment_type_is_required(self):
        self.assertEqual(self.rule_failures(self.without("# GAMMA")), [("entries.dm", 7, "/datum/config_entry/flag/gamma")])

    def test_inherited_subtype_is_required(self):
        self.assertEqual(self.rule_failures(self.without("RUN_DELAY 2")),
            [("entries.dm", 12, "/datum/config_entry/number/movedelay/run_delay")])

    def test_commented_key_forms_count(self):
        for line in ["#GAMMA", "## GAMMA", "# @GAMMA 1", "#@GAMMA", "# GAMMA\tvalue"]:
            with self.subTest(line=line):
                self.assertEqual(self.rule_failures(self.without("# GAMMA") + line + "\n"), [])

    def test_prose_does_not_count(self):
        for line in ["# gamma is on", "# Gamma", "# GAMMA: on", "# GAMMAS", "#  GAMMA", "x # GAMMA"]:
            with self.subTest(line=line):
                self.assertEqual(len(self.rule_failures(self.without("# GAMMA") + line + "\n")), 1)

    def test_reset_does_not_count(self):
        self.assertEqual(len(self.rule_failures(self.without("ALPHA") + "$reset ALPHA\n")), 1)

    def test_abstract_types_not_required(self):
        names = [failure[2] for failure in self.rule_failures("")]
        self.assertNotIn("/datum/config_entry/number/movedelay", names)
        self.assertNotIn("/datum/config_entry/str_list/hooks", names)
        self.assertNotIn("/datum/config_entry/flag", names)
        self.assertEqual(len(names), 7)


class Includes(unittest.TestCase):
    def test_nested_include_is_relative_to_includer(self):
        tree = Tree(self, config={
            "config/config.txt": "$include sub/first.txt\nALPHA\n",
            "config/sub/first.txt": "$include second.txt\n",
            "config/sub/second.txt": ALL_KEYS + "BOGUS\n",
            "config/second.txt": "",
        })
        self.assertEqual(located(tree.check()), [("second.txt", 8)])
        self.assertEqual(os.path.relpath(tree.check()[0].filename, tree.dir), os.path.join("config", "sub", "second.txt"))

    def test_missing_overrides_is_allowed(self):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + "$include overrides.txt\n"})
        self.assertEqual(tree.check(), [])

    def test_present_overrides_is_not_read(self):
        tree = Tree(self, config={
            "config/config.txt": ALL_KEYS + "$include overrides.txt\n",
            "config/overrides.txt": "BETA hunter2\nBOGUS\n",
        })
        self.assertEqual(tree.check(), [])

    def test_nested_overrides_is_read(self):
        tree = Tree(self, config={
            "config/config.txt": ALL_KEYS + "$include sub/overrides.txt\n",
            "config/sub/overrides.txt": "BOGUS\n",
        })
        self.assertEqual(located(tree.check()), [("overrides.txt", 1)])

    def test_missing_nested_overrides_reported(self):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + "$include sub/overrides.txt\n"})
        self.assertEqual(located(tree.check(), check_config_keys.RULE_INCLUDE), [("config.txt", 8)])

    def test_missing_include_reported(self):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + "$include extra.txt\n"})
        self.assertEqual(located(tree.check(), check_config_keys.RULE_INCLUDE), [("config.txt", 8)])

    def test_include_leaving_config_reported(self):
        tree = Tree(self, config={"config/config.txt": ALL_KEYS + "$include ../outside.txt\n", "outside.txt": ""})
        self.assertEqual(located(tree.check(), check_config_keys.RULE_INCLUDE), [("config.txt", 8)])

    def test_include_loop_terminates(self):
        tree = Tree(self, config={
            "config/config.txt": "$include a.txt\n",
            "config/a.txt": ALL_KEYS + "$include config.txt\n$include a.txt\n",
        })
        self.assertEqual(tree.check(), [])

    def test_missing_root_reported(self):
        tree = Tree(self)
        os.remove(tree.root)
        failures = tree.check()
        self.assertEqual(len(failures), 1)
        self.assertEqual(failures[0].rule, check_config_keys.RULE_INCLUDE)


if __name__ == "__main__":
    unittest.main()
