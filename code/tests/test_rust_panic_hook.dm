/// Checks that a panic in rustlibs, in a worker thread and on BYOND's own, is written to a file and raises a runtime with its text and place.
/// The hook must not wait for BYOND's thread: a worker still holds its locks then, and BYOND's thread can be waiting for one of them.
/datum/unit_test/rust_panic_hook

/datum/unit_test/rust_panic_hook/Run()
	check_panic("a worker thread", FALSE)
	check_panic("BYOND's thread", TRUE)

/// Panics once and checks its reports.
/datum/unit_test/rust_panic_hook/proc/check_panic(name, on_byond_thread)
	// The time tells this run's panic file from one an earlier run left the same day.
	var/message = "expected panic of the rust_panic_hook unit test at [world.timeofday] in [name]"
	var/runtimes_before = GLOB.total_runtimes
	var/errors_before = length(GLOB.error_cache.errors)

	// Null after a panic on BYOND's thread: it ends the proc that called the library.
	var/got_lock = on_byond_thread ? panic_on_byond_thread(message) : rustlib_panic_hook_test(message)
	var/list/datum/error_viewer/error_entry/reports = list()
	var/give_up_at = REALTIMEOFDAY + 5 SECONDS
	while(!length(reports) && REALTIMEOFDAY < give_up_at)
		// The runtime comes once the library call is over.
		sleep(world.tick_lag)
		reports = find_reports(message, errors_before)

	// The library also raises a runtime without text in the proc that called it.
	var/expected_runtimes = on_byond_thread ? 2 : 1
	var/raised = GLOB.total_runtimes - runtimes_before
	// The expected runtimes must not fail the test run. Any other one still does.
	GLOB.total_runtimes -= min(raised, expected_runtimes)

	if(!on_byond_thread)
		TEST_ASSERT(got_lock, "The panic hook kept its thread's lock while it waited for BYOND's thread")
	TEST_ASSERT_EQUAL(length(reports), 1, "Runtimes with the text of a panic in [name]")
	TEST_ASSERT_EQUAL(raised, expected_runtimes, "Runtimes of a panic in [name]")
	// A library built on Windows names it with backslashes.
	var/file = replacetext("[reports[1].exc.file]", "\\", "/")
	TEST_ASSERT(findtext(file, "logging/mod.rs"), "The runtime of a panic in [name] names the file '[file]'")
	TEST_ASSERT(reports[1].exc.line > 0, "The runtime of a panic in [name] names no line")
	TEST_ASSERT(panic_file_exists(message), "No rustlibs_panic file holds the text of a panic in [name]")

/// The panic ends the proc that called the library, so it has its own.
/datum/unit_test/rust_panic_hook/proc/panic_on_byond_thread(message)
	rustlib_panic_hook_test_byond_thread(message)

/// Returns the entries logged after the first `errors_before` ones whose text holds `message`.
/datum/unit_test/rust_panic_hook/proc/find_reports(message, errors_before)
	. = list()
	for(var/i in errors_before + 1 to length(GLOB.error_cache.errors))
		var/datum/error_viewer/error_entry/entry = GLOB.error_cache.errors[i]
		if(findtext(entry.exc?.name, message))
			. += entry

/// Looks through the last day folder: the library names it by UTC.
/datum/unit_test/rust_panic_hook/proc/panic_file_exists(message)
	var/folder = "data/logs/[time2text(world.realtime, "YYYY/MM-Month/DD-Day", 0)]/"
	for(var/name in flist(folder))
		if(findtext(name, "rustlibs_panic_") == 1 && findtext(file2text("[folder][name]"), message))
			return TRUE
	return FALSE
