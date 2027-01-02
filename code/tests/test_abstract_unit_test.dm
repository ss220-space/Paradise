/// A base type for tests, not a test itself: the runner must skip it.
/datum/unit_test/abstract_unit_test_base
	abstract_type = /datum/unit_test/abstract_unit_test_base

/datum/unit_test/abstract_unit_test_base/Run()
	TEST_FAIL("The runner ran [type], an abstract test type")

/// A test under an abstract base: the runner runs it.
/datum/unit_test/abstract_unit_test_base/concrete

/datum/unit_test/abstract_unit_test_base/concrete/Run()
	return

/// Checks the runner's list from a test outside any abstract base, which still runs if the runner drops the tests under one.
/datum/unit_test/test_runner_skips_only_abstract_types

/datum/unit_test/test_runner_skips_only_abstract_types/Run()
	var/list/tests = GLOB.test_runner.get_tests_to_run()
	TEST_ASSERT(!(/datum/unit_test/abstract_unit_test_base in tests), "The runner lists the abstract test base")
	TEST_ASSERT(!(/datum/unit_test/room_test in tests), "The runner lists /datum/unit_test/room_test, an abstract test base")
	TEST_ASSERT(/datum/unit_test/abstract_unit_test_base/concrete in tests, "The runner skips a concrete test under an abstract base")
	TEST_ASSERT(/datum/unit_test/room_test/create_and_destroy in tests, "The runner skips the room tests")
