/// A tgui window that opens nothing and reports the ready state the test sets.
/datum/tgui_window/load_test
	/// Whether is_ready() reports the panel as loaded.
	var/ready = FALSE
	/// Whether initialize() sleeps, as the real one can while it checks the client's window.
	var/slow_initialize = FALSE

/datum/tgui_window/load_test/New()
	return

/datum/tgui_window/load_test/is_ready()
	return ready

/datum/tgui_window/load_test/initialize(
		strict_mode = FALSE,
		assets = list(),
		inline_html = "",
		inline_js = "",
		inline_css = "")
	if(slow_initialize)
		sleep(2)

/// A tgui panel with the stand-in window that keeps its old-chat messages instead of sending them.
/datum/tgui_panel/load_test
	/// The messages send_load_message() got, in order.
	var/list/sent = list()

/datum/tgui_panel/load_test/New()
	window = new /datum/tgui_window/load_test

/datum/tgui_panel/load_test/send_load_message(text)
	sent += text

/**
 * Fires the timers the panel has scheduled so far, as the timer subsystem would:
 * each one runs its callback and is then deleted. Timers the callbacks schedule stay pending.
 *
 * Returns the number of timers fired.
 */
/datum/tgui_panel/load_test/proc/fire_timers()
	var/list/due = LAZYCOPY(_active_timers)
	for(var/datum/timedevent/timer as anything in due)
		timer.callBack.Invoke()
		qdel(timer)
	return length(due)

/// The chat panel's load check sends one loading note while the panel may still be loading,
/// keeps checking through the timers it schedules, sends the failure message only after
/// TGUI_PANEL_LOAD_LIMIT, and stops once the panel is ready, the client is gone
/// or a newer initialize() call started its own count, overlapping calls included.
/datum/unit_test/tgui_panel_load_check

/datum/unit_test/tgui_panel_load_check/Run()
	// Any non-null client: the check stops once the client is gone.
	var/fake_client = "tgui_panel_load_test"

	var/datum/tgui_panel/load_test/chain = new
	chain.client = fake_client
	chain.initialize_serial = 2
	chain.initialized_at = world.time
	chain.on_initialize_timed_out(2, TRUE)
	var/list/chain_first = chain.sent.Copy()
	var/chain_first_timers = length(chain._active_timers)
	var/chain_fired = chain.fire_timers()
	var/chain_recheck = length(chain.sent)
	var/chain_recheck_timers = length(chain._active_timers)
	chain.on_initialize_timed_out(1, TRUE)
	var/chain_stale = length(chain.sent)
	chain.client = null
	chain.fire_timers()
	var/chain_gone = length(chain.sent)
	var/chain_gone_timers = length(chain._active_timers)
	qdel(chain)

	var/datum/tgui_panel/load_test/limit = new
	var/datum/tgui_window/load_test/limit_window = limit.window
	limit.client = fake_client
	limit.initialize_serial = 2
	limit.initialized_at = world.time
	limit.on_initialize_timed_out(2, TRUE)
	limit.initialized_at = world.time - TGUI_PANEL_LOAD_LIMIT
	limit.fire_timers()
	var/list/limit_sent = limit.sent.Copy()
	var/limit_timers = length(limit._active_timers)
	limit_window.ready = TRUE
	limit.on_initialize_timed_out(2, TRUE)
	var/limit_ready = length(limit.sent)
	var/limit_ready_timers = length(limit._active_timers)
	limit.client = null
	qdel(limit)

	var/datum/tgui_panel/load_test/overlap = new
	var/datum/tgui_window/load_test/overlap_window = overlap.window
	overlap_window.slow_initialize = TRUE
	overlap.client = fake_client
	overlap.initialize()
	overlap.initialize()
	// Both calls get past their window.initialize() well before the first check is due.
	sleep(1 SECONDS)
	var/overlap_scheduled = length(overlap._active_timers)
	overlap.fire_timers()
	var/overlap_sent = length(overlap.sent)
	var/overlap_timers = length(overlap._active_timers)
	overlap.client = null
	// qdel() also drops the rechecks the panels scheduled; the windows aren't qdel'd, as /datum/tgui_window/Destroy() needs a client.
	qdel(overlap)

	TEST_ASSERT_EQUAL(length(chain_first), 1, "the first check while loading didn't send exactly one message")
	TEST_ASSERT(findtext(chain_first[1], "Чат загружается"), "the first check while loading didn't send the loading note")
	TEST_ASSERT(!findtext(chain_first[1], "Не удалось загрузить чат"), "the first check while loading sent the failure message")
	TEST_ASSERT_EQUAL(chain_first_timers, 1, "the first check while loading didn't schedule exactly one recheck")
	TEST_ASSERT_EQUAL(chain_fired, 1, "the first check's recheck didn't fire")
	TEST_ASSERT_EQUAL(chain_recheck, 1, "a recheck while loading sent another message")
	TEST_ASSERT_EQUAL(chain_recheck_timers, 1, "a recheck while loading didn't schedule exactly one next recheck")
	TEST_ASSERT_EQUAL(chain_stale, 1, "a check from an earlier initialize() sent a message")
	TEST_ASSERT_EQUAL(chain_gone, 1, "a check after the client left sent a message")
	TEST_ASSERT_EQUAL(chain_gone_timers, 0, "a check after the client left scheduled another recheck")
	TEST_ASSERT_EQUAL(length(limit_sent), 2, "the scheduled recheck after the load limit didn't send exactly one message")
	TEST_ASSERT(findtext(limit_sent[2], "Не удалось загрузить чат"), "the scheduled recheck after the load limit didn't send the failure message")
	TEST_ASSERT_EQUAL(limit_timers, 0, "the check after the load limit scheduled another recheck")
	TEST_ASSERT_EQUAL(limit_ready, 2, "a check of a ready panel sent a message")
	TEST_ASSERT_EQUAL(limit_ready_timers, 0, "a check of a ready panel scheduled a recheck")
	TEST_ASSERT_EQUAL(overlap_scheduled, 2, "two initialize() calls didn't schedule a first check each")
	TEST_ASSERT_EQUAL(overlap_sent, 1, "overlapping initialize() calls sent the loading note more than once")
	TEST_ASSERT_EQUAL(overlap_timers, 1, "overlapping initialize() calls left more than one recheck chain")
