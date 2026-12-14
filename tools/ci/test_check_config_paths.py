"""Self-test for check_config_paths.py. Run from the repo root: python tools/ci/test_check_config_paths.py"""
import contextlib
import io
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_config_paths


class CheckConfigPathsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.code_dir = os.path.join(self.tmp.name, "code")

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, path, text):
        filename = os.path.join(self.code_dir, path)
        os.makedirs(os.path.dirname(filename), exist_ok=True)
        with open(filename, "w", encoding="utf-8") as file:
            file.write(text)
        return filename

    def run_main(self):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = check_config_paths.main(["--code-dir", self.code_dir])
        return code, out.getvalue()

    def test_literal_fails_with_file_and_line(self):
        filename = self.write("modules/reader.dm", '/proc/read()\n\treturn file2text("config/motd.txt")\n')
        code, out = self.run_main()
        self.assertEqual(code, 1)
        self.assertIn(f"{filename}:2:", out)
        self.assertIn("1 error(s)", out)

    def test_define_and_every_line_are_reported(self):
        filename = self.write("defines.dm", '#define PLACE "config/images/"\n\nvar/a = "config/a.txt"; var/b = "x"\n')
        failures = check_config_paths.check(self.code_dir)
        self.assertEqual([(f.filename, f.lineno) for f in failures], [(filename, 1), (filename, 3)])

    def test_config_file_path_passes(self):
        self.write("modules/reader.dm", '/proc/read()\n\treturn file2text(config_file_path("motd.txt"))\n')
        code, out = self.run_main()
        self.assertEqual(code, 0)
        self.assertIn("no errors", out)

    def test_fixed_file_after_config_folder_fails(self):
        filename = self.write(
            "modules/reader.dm",
            '\tvar/a = file2text("[config.directory]/motd.txt")\n'
            '\tvar/b = world.file2list("[directory]/isp_blacklist.txt")\n'
            '#define C "[global.config.directory]/sub/custom.json"\n'
            '\tvar/d = "Error: [config.directory]/jobs.txt"\n'
            '\tvar/e = file2text("[target_directory]/motd.txt")\n'
            '\tvar/f = file2text("[ src.directory ]\\\\motd.txt")\n',
        )
        failures = check_config_paths.check(self.code_dir)
        self.assertEqual([f.lineno for f in failures], [1, 2, 3, 4, 5, 6])
        self.assertEqual({f.filename for f in failures}, {filename})
        self.assertTrue(all(f.rule == check_config_paths.RULE_FIXED_FILE for f in failures))
        code, out = self.run_main()
        self.assertEqual(code, 1)
        self.assertIn(f"{filename}:1: fixed config file path", out)

    def test_folders_variables_and_other_directories_pass(self):
        self.write(
            "modules/reader.dm",
            '#define SCREENS "[global.config.directory]/title_screens/images/"\n'
            '\tvar/a = world.file2list("[directory]/[filename]")\n'
            '\tvar/b = "[directory]/[CONFIG_ROOT_FILE]"\n'
            '\tvar/c = "[GLOB.log_directory]/game.log"\n'
            '\tlog_config("[censor_path] does not exist")\n',
        )
        self.assertEqual(check_config_paths.check(self.code_dir), [])

    def test_resource_and_other_paths_pass(self):
        self.write("turfs.dm", "\ticon = 'config/title_screens/images/blank.png'\n\tvar/x = \"data/config/x.txt\"\n\tvar/datum/greyscale_config/y\n")
        self.assertEqual(check_config_paths.check(self.code_dir), [])

    def test_tests_folder_is_skipped(self):
        self.write("tests/test_reader.dm", '\tvar/x = "config/motd.txt"\n')
        self.write("modules/tests/reader.dm", '\tvar/x = "config/motd.txt"\n')
        failures = check_config_paths.check(self.code_dir)
        self.assertEqual([f.filename for f in failures], [os.path.join(self.code_dir, "modules", "tests", "reader.dm")])

    def test_only_dm_files_are_read(self):
        self.write("readme.md", 'Read "config/motd.txt"\n')
        self.write("map.dmm", '"config/motd.txt"\n')
        self.assertEqual(check_config_paths.check(self.code_dir), [])

    def test_missing_code_dir_fails(self):
        code, out = self.run_main()
        self.assertEqual(code, 1)
        self.assertIn("is not a folder", out)


if __name__ == "__main__":
    unittest.main()
