#define LOAD_MODE_TEST_FILE "data/unit_test_load_mode.txt"

/// `world.load_mode()` takes the admin-saved mode, then the DEFAULT_GAME_MODE config entry, then `extended`, and skips a saved or configured value that is no mode.
/datum/unit_test/load_mode
	/// `GLOB.master_mode` before the test, restored in Destroy()
	var/original_mode
	/// The DEFAULT_GAME_MODE value before the test, restored in Destroy()
	var/original_default
	/// How many config errors were logged before the test; the ones it adds are removed in Destroy()
	var/original_error_count

/datum/unit_test/load_mode/Run()
	var/datum/config_entry/string/default_game_mode/entry = config.entries_by_type[/datum/config_entry/string/default_game_mode]
	TEST_ASSERT(entry, "No DEFAULT_GAME_MODE config entry")
	original_mode = GLOB.master_mode
	original_default = entry.config_entry_value
	original_error_count = length(config.configuration_errors)

	TEST_ASSERT(entry.ValidateAndSet(" Random "), "DEFAULT_GAME_MODE refused \" Random \"")
	TEST_ASSERT_EQUAL(entry.config_entry_value, "random", "DEFAULT_GAME_MODE was not trimmed and lowercased")
	fdel(LOAD_MODE_TEST_FILE)
	world.load_mode(LOAD_MODE_TEST_FILE)
	TEST_ASSERT_EQUAL(GLOB.master_mode, "random", "Without a saved mode, DEFAULT_GAME_MODE was not used")

	world.save_mode("extended", LOAD_MODE_TEST_FILE)
	GLOB.master_mode = "secret"
	world.load_mode(LOAD_MODE_TEST_FILE)
	TEST_ASSERT_EQUAL(GLOB.master_mode, "extended", "The mode saved by save_mode() did not win over DEFAULT_GAME_MODE")

	rustlib_file_write(" Secret \nextended", LOAD_MODE_TEST_FILE)
	world.load_mode(LOAD_MODE_TEST_FILE)
	TEST_ASSERT_EQUAL(GLOB.master_mode, "secret", "A saved mode with spaces and capitals was not read as its tag")

	rustlib_file_write("no_such_mode", LOAD_MODE_TEST_FILE)
	world.load_mode(LOAD_MODE_TEST_FILE)
	TEST_ASSERT_EQUAL(GLOB.master_mode, "random", "An unknown saved mode was not skipped for DEFAULT_GAME_MODE")
	TEST_ASSERT_EQUAL(length(config.configuration_errors), original_error_count, "An unknown saved mode was logged as a config error")

	entry.config_entry_value = "no_such_mode"
	world.load_mode(LOAD_MODE_TEST_FILE)
	TEST_ASSERT_EQUAL(GLOB.master_mode, "extended", "An unknown DEFAULT_GAME_MODE did not fall back to extended")
	TEST_ASSERT_EQUAL(length(config.configuration_errors), original_error_count + 1, "An unknown DEFAULT_GAME_MODE was not logged as a config error")

/datum/unit_test/load_mode/Destroy()
	var/datum/config_entry/string/default_game_mode/entry = config.entries_by_type[/datum/config_entry/string/default_game_mode]
	if(entry && !isnull(original_default))
		entry.config_entry_value = original_default
	if(!isnull(original_mode))
		GLOB.master_mode = original_mode
	if(!isnull(original_error_count) && length(config.configuration_errors) > original_error_count)
		config.configuration_errors.Cut(original_error_count + 1)
	fdel(LOAD_MODE_TEST_FILE)
	return ..()

#undef LOAD_MODE_TEST_FILE
