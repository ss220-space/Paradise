"""Self-test for check_recorded_windows.py. Run from the repo root: python tools/ci/test_check_recorded_windows.py"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_recorded_windows

SEEN = [
    'var/datum/browser/popup = new(user, "account", "Account")',
    'var/datum/browser/popup = new /datum/browser(user, "account", "Account")',
    'var/datum/browser/modal/popup = new /datum/browser/modal(user, "account", "Account")',
    'popup = new /datum/browser(user, "account", "Account")',
    'popup = new /datum/browser(\n\t\tuser,\n\t\t"account",\n\t)',
    'new /datum/browser(user, "account", "Account").open()',
    'return new /datum/browser(user, "account", "Account")',
    'var/datum/browser/popup\n\tif(user)\n\t\tpopup = new(user, "account", "Account")',
    'ui = new(user, src, "account", name)',
    'ui = new(user, src,\n\t\t"account", name)',
    'modal_type = "account"',
]
NOT_WINDOWS = [
    'menu = new(user, "account")',
    'var/datum/browser/popup\n\tmenu = new(user, "account")',
    '/datum/browser/proc/open(user, name)',
]


class CheckRecordedWindowsTest(unittest.TestCase):
    def test_windows_are_seen_once(self):
        for source in SEEN:
            with self.subTest(source):
                self.assertEqual([name for name, _ in check_recorded_windows.find_windows(source)], ['"account"'])

    def test_other_objects_are_no_windows(self):
        for source in NOT_WINDOWS:
            with self.subTest(source):
                self.assertEqual(check_recorded_windows.find_windows(source), [])


if __name__ == "__main__":
    unittest.main()
