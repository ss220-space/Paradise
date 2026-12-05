/// Stands in for a clicked atom and a movement focus: records what SSinput reported while it ran.
/datum/input_watch_test_target
	var/seen_kind
	var/seen_item_matches = FALSE
	var/datum/expected_item

/// A click that SSinput sees as taking 2 seconds: moves the start time back instead of busy-waiting.
/datum/input_watch_test_target/proc/slow_click()
	seen_kind = GLOB.input_watch_kind
	seen_item_matches = (GLOB.input_watch_item == expected_item)
	GLOB.input_watch_started -= 2 SECONDS

/// A slow click that ends in a runtime, so it never reaches INPUT_WATCH_END.
/datum/input_watch_test_target/proc/crashing_click()
	GLOB.input_watch_started -= 2 SECONDS
	CRASH("planted runtime for the input_watch unit test")

/datum/input_watch_test_target/proc/fast_click()
	seen_kind = GLOB.input_watch_kind

/// A movement step that SSinput sees as taking 2 seconds.
/datum/input_watch_test_target/keyLoop(client/user)
	seen_kind = GLOB.input_watch_kind
	seen_item_matches = (GLOB.input_watch_item == expected_item)
	GLOB.input_watch_started -= 2 SECONDS
	return 0

/// Queued clicks and movement steps are marked while they run and logged only when slow.
/datum/unit_test/input_watch

/datum/unit_test/input_watch/Run()
	var/list/saved_queue = SSinput.verb_queue.Copy()
	var/list/saved_keyloop = GLOB.keyloop_list.Copy()
	var/list/saved_slow = GLOB.input_watch_slow.Copy()
	var/saved_next_admin_message = GLOB.input_watch_next_admin_message
	GLOB.input_watch_next_admin_message = 0
	var/started_at = REALTIMEOFDAY
	SSinput.verb_queue.Cut()
	GLOB.keyloop_list.Cut()
	GLOB.input_watch_slow.Cut()
	var/datum/input_watch_test_target/target = new
	var/mob/mover = new

	// A slow queued click.
	var/datum/callback/verb_callback/slow = VERB_CALLBACK(target, TYPE_PROC_REF(/datum/input_watch_test_target, slow_click))
	target.expected_item = slow
	SSinput.verb_queue += slow
	SSinput.run_verb_queue()
	var/click_kind = target.seen_kind
	var/click_item_matches = target.seen_item_matches
	var/list/after_click = list(GLOB.input_watch_kind, GLOB.input_watch_item, GLOB.input_watch_started, input_watch_describe())
	var/list/kept_click = length(GLOB.input_watch_slow) == 1 ? GLOB.input_watch_slow[1] : null
	// The admins got a message for that click; the slow items below fall inside the window that holds the next one back.
	var/next_after_click = GLOB.input_watch_next_admin_message
	GLOB.input_watch_next_admin_message = started_at + 10 MINUTES

	// A fast queued click.
	target.seen_kind = null
	target.expected_item = null
	SSinput.verb_queue += VERB_CALLBACK(target, TYPE_PROC_REF(/datum/input_watch_test_target, fast_click))
	SSinput.run_verb_queue()
	var/fast_kind = target.seen_kind
	var/kept_after_fast = length(GLOB.input_watch_slow)

	// A slow movement step.
	target.seen_kind = null
	target.seen_item_matches = FALSE
	target.expected_item = mover
	mover.focus = target
	GLOB.keyloop_list += mover
	SSinput.fire(FALSE)
	GLOB.keyloop_list -= mover
	mover.focus = null
	var/move_kind = target.seen_kind
	var/move_item_matches = target.seen_item_matches
	var/list/kept_move = length(GLOB.input_watch_slow) == 2 ? GLOB.input_watch_slow[2] : null
	var/after_move_kind = GLOB.input_watch_kind

	// A slow click that ends in a runtime is logged when the next item starts.
	SSinput.verb_queue += VERB_CALLBACK(target, TYPE_PROC_REF(/datum/input_watch_test_target, crashing_click))
	var/caught = FALSE
	try
		SSinput.run_verb_queue()
	catch
		caught = TRUE
	SSinput.verb_queue.Cut()
	var/after_crash_kind = GLOB.input_watch_kind
	var/kept_after_crash = length(GLOB.input_watch_slow)
	SSinput.verb_queue += VERB_CALLBACK(target, TYPE_PROC_REF(/datum/input_watch_test_target, fast_click))
	SSinput.run_verb_queue()
	var/list/kept_crash = length(GLOB.input_watch_slow) == 3 ? GLOB.input_watch_slow[3] : null
	var/after_leftover_kind = GLOB.input_watch_kind

	// Six more slow clicks: only the last five slow items are kept.
	target.expected_item = null
	for(var/i in 1 to 6)
		SSinput.verb_queue += VERB_CALLBACK(target, TYPE_PROC_REF(/datum/input_watch_test_target, slow_click))
	SSinput.run_verb_queue()
	var/kept_after_six = length(GLOB.input_watch_slow)
	var/next_after_six = GLOB.input_watch_next_admin_message

	SSinput.verb_queue = saved_queue
	GLOB.keyloop_list = saved_keyloop
	GLOB.input_watch_slow = saved_slow
	GLOB.input_watch_next_admin_message = saved_next_admin_message
	target.expected_item = null
	qdel(target)
	qdel(mover)

	TEST_ASSERT_EQUAL(click_kind, INPUT_WATCH_CLICK, "the kind SSinput reported during a queued click")
	TEST_ASSERT(click_item_matches, "SSinput reported another item than the running click")
	TEST_ASSERT(isnull(after_click[1]) && isnull(after_click[2]) && isnull(after_click[3]) && isnull(after_click[4]), "the record is still set after the click")
	TEST_ASSERT_NOTNULL(kept_click, "no slow item kept after one slow click")
	TEST_ASSERT_EQUAL(kept_click["kind"], INPUT_WATCH_CLICK, "kind of the kept slow click")
	TEST_ASSERT_EQUAL(kept_click["proc"], "[TYPE_PROC_REF(/datum/input_watch_test_target, slow_click)]", "proc of the kept slow click")
	TEST_ASSERT_EQUAL(kept_click["target_type"], "[/datum/input_watch_test_target]", "target type of the kept slow click")
	TEST_ASSERT(kept_click["ms"] >= 2000, "the kept slow click took [kept_click["ms"]] ms, expected 2000 or more")
	TEST_ASSERT(isnum(kept_click["at"]), "the kept slow click has no time")
	TEST_ASSERT_EQUAL(fast_kind, INPUT_WATCH_CLICK, "the kind SSinput reported during a fast click")
	TEST_ASSERT_EQUAL(kept_after_fast, 1, "slow items kept after a fast click")
	TEST_ASSERT_EQUAL(move_kind, INPUT_WATCH_MOVE, "the kind SSinput reported during a movement step")
	TEST_ASSERT(move_item_matches, "SSinput reported another item than the moving mob")
	TEST_ASSERT_NULL(after_move_kind, "kind after the movement step")
	TEST_ASSERT_NOTNULL(kept_move, "no slow item kept after a slow movement step")
	TEST_ASSERT_EQUAL(kept_move["proc"], "keyLoop", "proc of the kept slow movement step")
	TEST_ASSERT_EQUAL(kept_move["target_type"], "[/datum/input_watch_test_target]", "focus type of the kept slow movement step")
	TEST_ASSERT(caught, "the planted runtime did not reach run_verb_queue's caller")
	TEST_ASSERT_EQUAL(after_crash_kind, INPUT_WATCH_CLICK, "kind right after a click that ended in a runtime")
	TEST_ASSERT_EQUAL(kept_after_crash, 2, "slow items kept right after a click that ended in a runtime")
	TEST_ASSERT_NOTNULL(kept_crash, "the slow click that ended in a runtime was not kept when the next item started")
	TEST_ASSERT_EQUAL(kept_crash["proc"], "[TYPE_PROC_REF(/datum/input_watch_test_target, crashing_click)]", "proc of the kept click that ended in a runtime")
	TEST_ASSERT(kept_crash["note"], "the kept click that ended in a runtime has no note")
	TEST_ASSERT_NULL(after_leftover_kind, "kind after the item that followed the runtime")
	TEST_ASSERT_EQUAL(kept_after_six, 5, "slow items kept after nine slow items")
	TEST_ASSERT(next_after_click >= started_at + 1 MINUTES, "a slow click with an admin message due did not hold the next one back for a minute")
	TEST_ASSERT_EQUAL(next_after_six, started_at + 10 MINUTES, "slow items inside the admin message window moved the next admin message time")
