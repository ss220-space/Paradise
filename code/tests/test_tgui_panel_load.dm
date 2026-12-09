/// A tgui window that opens nothing and reports the ready state the test sets.
/datum/tgui_window/load_test
	/// Whether is_ready() reports the panel as loaded.
	var/ready = FALSE

/datum/tgui_window/load_test/New()
	return

/datum/tgui_window/load_test/is_ready()
	return ready

/// A tgui panel with the stand-in window that keeps its old-chat messages instead of sending them.
/datum/tgui_panel/load_test
	/// The messages send_load_message() got, in order.
	var/list/sent = list()

/datum/tgui_panel/load_test/New()
	window = new /datum/tgui_window/load_test

/datum/tgui_panel/load_test/send_load_message(text)
	sent += text

/**
 * Runs the newest timer the panel scheduled, as the timer subsystem would when it fires.
 *
 * Returns FALSE when the panel has no scheduled timer.
 */
/datum/tgui_panel/load_test/proc/run_last_timer()
	if(!length(_active_timers))
		return FALSE
	var/datum/timedevent/timer = _active_timers[length(_active_timers)]
	timer.callBack.Invoke()
	return TRUE

/// The chat panel's load check sends one loading note while the panel may still be loading,
/// keeps checking through the timers it schedules, sends the failure message only after
/// TGUI_PANEL_LOAD_LIMIT, and stops once the panel is ready, the client is gone
/// or a newer initialize() call started its own count.
/datum/unit_test/tgui_panel_load_check

/datum/unit_test/tgui_panel_load_check/Run()
	var/datum/tgui_panel/load_test/panel = new
	var/datum/tgui_window/load_test/window = panel.window
	// Any non-null client: the check stops once the client is gone.
	panel.client = "tgui_panel_load_test"
	panel.initialize_serial = 2
	panel.initialized_at = world.time

	panel.on_initialize_timed_out(2, TRUE)
	var/list/after_first = panel.sent.Copy()
	var/timers_after_first = length(panel._active_timers)

	var/ran_recheck = panel.run_last_timer()
	var/after_recheck = length(panel.sent)
	var/timers_after_recheck = length(panel._active_timers)

	panel.on_initialize_timed_out(1, TRUE)
	var/after_stale = length(panel.sent)

	panel.client = null
	panel.run_last_timer()
	var/after_gone = length(panel.sent)
	var/timers_after_gone = length(panel._active_timers)
	panel.client = "tgui_panel_load_test"

	panel.initialized_at = world.time - TGUI_PANEL_LOAD_LIMIT
	panel.run_last_timer()
	var/list/after_limit = panel.sent.Copy()

	window.ready = TRUE
	panel.on_initialize_timed_out(2, TRUE)
	var/after_ready = length(panel.sent)

	panel.client = null
	// qdel() also drops the rechecks the panel scheduled; the window isn't qdel'd, as /datum/tgui_window/Destroy() needs a client.
	qdel(panel)

	TEST_ASSERT_EQUAL(length(after_first), 1, "the first check while loading didn't send exactly one message")
	TEST_ASSERT(findtext(after_first[1], "Чат загружается"), "the first check while loading didn't send the loading note")
	TEST_ASSERT(!findtext(after_first[1], "Failed to load fancy chat"), "the first check while loading sent the failure message")
	TEST_ASSERT_EQUAL(timers_after_first, 1, "the first check while loading didn't schedule a recheck")
	TEST_ASSERT(ran_recheck, "no recheck was scheduled to run")
	TEST_ASSERT_EQUAL(after_recheck, 1, "a recheck while loading sent another message")
	TEST_ASSERT_EQUAL(timers_after_recheck, 2, "a recheck while loading didn't schedule the next one")
	TEST_ASSERT_EQUAL(after_stale, 1, "a check from an earlier initialize() sent a message")
	TEST_ASSERT_EQUAL(after_gone, 1, "a check after the client left sent a message")
	TEST_ASSERT_EQUAL(timers_after_gone, timers_after_recheck, "a check after the client left scheduled another recheck")
	TEST_ASSERT_EQUAL(length(after_limit), 2, "the scheduled recheck after the load limit didn't send exactly one message")
	TEST_ASSERT(findtext(after_limit[2], "Failed to load fancy chat"), "the scheduled recheck after the load limit didn't send the failure message")
	TEST_ASSERT_EQUAL(after_ready, 2, "a check of a ready panel sent a message")
