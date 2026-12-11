#define DOOR_TIMER_TEST_ID "unit_test_cell"
#define DOOR_TIMER_TEST_OTHER_ID "unit_test_other_cell"

/// A door timer links the flashers (subtypes too) and treadmill monitors that share its id, and no others.
/datum/unit_test/door_timer_links_by_id

/datum/unit_test/door_timer_links_by_id/Run()
	var/obj/machinery/door_timer/timer = allocate(/obj/machinery/door_timer)
	timer.id = DOOR_TIMER_TEST_ID
	var/obj/machinery/flasher/flasher = allocate(/obj/machinery/flasher)
	flasher.id = DOOR_TIMER_TEST_ID
	var/obj/machinery/flasher/portable/portable_flasher = allocate(/obj/machinery/flasher/portable)
	portable_flasher.id = DOOR_TIMER_TEST_ID
	var/obj/machinery/treadmill_monitor/monitor = allocate(/obj/machinery/treadmill_monitor)
	monitor.id = DOOR_TIMER_TEST_ID
	var/obj/machinery/flasher/other_flasher = allocate(/obj/machinery/flasher)
	other_flasher.id = DOOR_TIMER_TEST_OTHER_ID
	var/obj/machinery/treadmill_monitor/other_monitor = allocate(/obj/machinery/treadmill_monitor)
	other_monitor.id = DOOR_TIMER_TEST_OTHER_ID

	// Called directly: the timer that Initialize() queues fires only after the test is over.
	timer.delayed_update()

	TEST_ASSERT(flasher in timer.targets, "the door timer did not link a flasher with its id")
	TEST_ASSERT(portable_flasher in timer.targets, "the door timer did not link a portable flasher with its id")
	TEST_ASSERT(monitor in timer.targets, "the door timer did not link a treadmill monitor with its id")
	TEST_ASSERT_NOT(other_flasher in timer.targets, "the door timer linked a flasher with another id")
	TEST_ASSERT_NOT(other_monitor in timer.targets, "the door timer linked a treadmill monitor with another id")
	TEST_ASSERT_EQUAL(length(timer.targets), 3, "the door timer linked something besides its flashers and treadmill monitor")

/// get_by_type() returns every registered machine of a type and its subtypes, each exactly once.
/datum/unit_test/machines_get_by_type

/datum/unit_test/machines_get_by_type/Run()
	var/obj/machinery/flasher/portable/portable_flasher = allocate(/obj/machinery/flasher/portable)

	var/list/found = SSmachines.get_by_type(/obj/machinery)
	var/list/seen = list()
	for(var/obj/machinery/machine as anything in found)
		if(seen[machine])
			TEST_FAIL("get_by_type(/obj/machinery) lists [machine] ([machine.type]) more than once")
			continue
		seen[machine] = TRUE
	TEST_ASSERT(seen[portable_flasher], "get_by_type(/obj/machinery) misses a new machine")

	TEST_ASSERT(portable_flasher in SSmachines.get_by_type(/obj/machinery/flasher), "get_by_type(/obj/machinery/flasher) misses a subtype")
	TEST_ASSERT_NOT(portable_flasher in SSmachines.get_by_type(/obj/machinery/flasher, subtypes = FALSE), "get_by_type(/obj/machinery/flasher, subtypes = FALSE) lists a subtype")

/// GLOB.ai_displays holds every registered AI status display, so the AI status verb reaches them all through it.
/datum/unit_test/ai_displays_match_machines

/datum/unit_test/ai_displays_match_machines/Run()
	var/obj/machinery/ai_status_display/display = allocate(/obj/machinery/ai_status_display)

	var/list/registered = SSmachines.get_by_type(/obj/machinery/ai_status_display)
	TEST_ASSERT(display in registered, "get_by_type(/obj/machinery/ai_status_display) misses a new display")
	for(var/obj/machinery/ai_status_display/found as anything in registered)
		TEST_ASSERT(found in GLOB.ai_displays, "[found] ([found.type]) is a registered machine missing from GLOB.ai_displays")
	TEST_ASSERT_EQUAL(length(GLOB.ai_displays), length(registered), "GLOB.ai_displays and the registered AI status displays differ in length")

/// The AI status verb sets the emotion on every AI status display and the Friend Computer face on every status display.
/datum/unit_test/ai_status_displays_follow_emotion
	/// Emotion of each AI status display on the map before the test, put back in Destroy().
	var/list/old_emotions = list()
	/// Friend Computer flag of each status display on the map before the test, put back in Destroy().
	var/list/old_friendc = list()

/datum/unit_test/ai_status_displays_follow_emotion/Destroy()
	for(var/obj/machinery/ai_status_display/ai_display as anything in old_emotions)
		if(QDELETED(ai_display))
			continue
		ai_display.emotion = old_emotions[ai_display]
		ai_display.update_icon()
	for(var/obj/machinery/status_display/display as anything in old_friendc)
		if(!QDELETED(display))
			display.friendc = old_friendc[display]
	old_emotions = null
	old_friendc = null
	return ..()

/datum/unit_test/ai_status_displays_follow_emotion/Run()
	for(var/obj/machinery/ai_status_display/existing as anything in GLOB.ai_displays)
		old_emotions[existing] = existing.emotion
	for(var/obj/machinery/status_display/existing as anything in SSmachines.get_by_type(/obj/machinery/status_display))
		old_friendc[existing] = existing.friendc

	var/obj/machinery/ai_status_display/ai_display = allocate(/obj/machinery/ai_status_display)
	var/obj/machinery/status_display/display = allocate(/obj/machinery/status_display)
	ai_display.stat &= ~NOPOWER
	ai_display.mode = AI_DISPLAY_MODE_EMOTE

	set_ai_status_displays("Friend Computer")
	TEST_ASSERT_EQUAL(ai_display.emotion, "Friend Computer", "an AI status display did not take the chosen emotion")
	TEST_ASSERT(display.friendc, "a status display did not switch to the Friend Computer face")

	set_ai_status_displays("Happy")
	TEST_ASSERT_EQUAL(ai_display.emotion, "Happy", "an AI status display did not take the chosen emotion")
	TEST_ASSERT(has_overlay_state(ai_display, "ai_happy"), "an AI status display did not show the chosen emotion")
	TEST_ASSERT_NOT(display.friendc, "a status display kept the Friend Computer face after another emotion")

/// Returns TRUE when one of the atom's overlays has the given icon state.
/datum/unit_test/ai_status_displays_follow_emotion/proc/has_overlay_state(atom/checked, state)
	for(var/mutable_appearance/overlay as anything in checked.overlays)
		if(overlay.icon_state == state)
			return TRUE
	return FALSE

#undef DOOR_TIMER_TEST_ID
#undef DOOR_TIMER_TEST_OTHER_ID
