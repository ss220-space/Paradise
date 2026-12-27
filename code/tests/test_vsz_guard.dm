/// Counts the VSZ guard's actions instead of messaging admins, calling the shuttle or ending the round.
/datum/vsz_guard/test_stub
	var/warnings = 0
	var/evacuations = 0
	var/round_ends = 0

/datum/vsz_guard/test_stub/warn(vsz_mb, threshold_mb)
	warnings++

/datum/vsz_guard/test_stub/evacuate(vsz_mb, threshold_mb)
	evacuations++

/datum/vsz_guard/test_stub/end_round(vsz_mb, threshold_mb)
	round_ends++

/// Checks that each VSZ guard threshold acts once per round, that 0 turns it off,
/// that only the warning acts outside a round in progress, and that the defaults do not trip on the test server.
/datum/unit_test/vsz_guard
	var/old_warn_mb
	var/old_evac_mb
	var/old_end_mb

/datum/unit_test/vsz_guard/New()
	. = ..()
	old_warn_mb = CONFIG_GET(number/vsz_warn_mb)
	old_evac_mb = CONFIG_GET(number/vsz_evac_mb)
	old_end_mb = CONFIG_GET(number/vsz_end_mb)

/datum/unit_test/vsz_guard/Destroy()
	set_thresholds(old_warn_mb, old_evac_mb, old_end_mb)
	return ..()

/datum/unit_test/vsz_guard/proc/set_thresholds(warn_mb, evac_mb, end_mb)
	CONFIG_SET(number/vsz_warn_mb, warn_mb)
	CONFIG_SET(number/vsz_evac_mb, evac_mb)
	CONFIG_SET(number/vsz_end_mb, end_mb)

/datum/unit_test/vsz_guard/Run()
	var/vsz_mb = rustlib_process_virtual_memory()
	log_world("VSZ guard test: test server virtual memory is [vsz_mb] MiB.")
	TEST_ASSERT(vsz_mb > 1, "virtual memory read as [vsz_mb] MiB")
	TEST_ASSERT_NOTNULL(SSserver_maint.vsz_guard, "SSserver_maint has no VSZ guard")
	TEST_ASSERT(!old_warn_mb || vsz_mb < old_warn_mb, "test server virtual memory [vsz_mb] MiB is over the warning threshold [old_warn_mb] MiB")
	TEST_ASSERT_NOT(SSserver_maint.vsz_guard.warned || SSserver_maint.vsz_guard.evacuated || SSserver_maint.vsz_guard.ended, "the server's VSZ guard acted during the test run")

	set_thresholds(1, 1, 1)
	var/datum/vsz_guard/test_stub/guard = new
	guard.check(vsz_mb, TRUE)
	guard.check(vsz_mb, TRUE)
	TEST_ASSERT_EQUAL(guard.warnings, 1, "warnings over two checks")
	TEST_ASSERT_EQUAL(guard.evacuations, 1, "shuttle requests over two checks")
	TEST_ASSERT_EQUAL(guard.round_ends, 1, "round end requests over two checks")

	guard = new
	guard.check(vsz_mb, FALSE)
	TEST_ASSERT_EQUAL(guard.warnings, 1, "warnings outside a round in progress")
	TEST_ASSERT_EQUAL(guard.evacuations, 0, "shuttle requests outside a round in progress")
	TEST_ASSERT_EQUAL(guard.round_ends, 0, "round end requests outside a round in progress")

	set_thresholds(vsz_mb + 1, vsz_mb + 1, vsz_mb + 1)
	guard = new
	guard.check(vsz_mb, TRUE)
	TEST_ASSERT_EQUAL(guard.warnings + guard.evacuations + guard.round_ends, 0, "actions below every threshold")

	set_thresholds(0, 1, 0)
	guard = new
	guard.check(vsz_mb, TRUE)
	TEST_ASSERT_EQUAL(guard.warnings, 0, "warnings with VSZ_WARN_MB 0")
	TEST_ASSERT_EQUAL(guard.evacuations, 1, "shuttle requests with VSZ_EVAC_MB 1")
	TEST_ASSERT_EQUAL(guard.round_ends, 0, "round end requests with VSZ_END_MB 0")

	set_thresholds(1, 0, 1)
	guard = new
	guard.check(vsz_mb, TRUE)
	TEST_ASSERT_EQUAL(guard.warnings, 1, "warnings with VSZ_WARN_MB 1")
	TEST_ASSERT_EQUAL(guard.evacuations, 0, "shuttle requests with VSZ_EVAC_MB 0")
	TEST_ASSERT_EQUAL(guard.round_ends, 1, "round end requests with VSZ_END_MB 1")

	set_thresholds(vsz_mb, vsz_mb, vsz_mb)
	guard = new
	guard.check(vsz_mb, TRUE)
	TEST_ASSERT_EQUAL(guard.warnings + guard.evacuations + guard.round_ends, 3, "actions with every threshold equal to VSZ")

	check_call_site()
	check_evacuate()
	check_end_round()

/// SSserver_maint passes the VSZ it read to the guard, and lets it end the round only with SHUTDOWN_ON_REBOOT.
/datum/unit_test/vsz_guard/proc/check_call_site()
	var/datum/vsz_guard/server_guard = SSserver_maint.vsz_guard
	var/old_shutdown_on_reboot = CONFIG_GET(flag/shutdown_on_reboot)
	var/rss_mb = rustlib_process_physical_memory()
	var/vsz_mb = rustlib_process_virtual_memory()
	var/between_mb = round((rss_mb + vsz_mb) / 2)
	TEST_ASSERT(rss_mb < between_mb && between_mb < vsz_mb, "no threshold fits between RSS [rss_mb] MiB and VSZ [vsz_mb] MiB")
	set_thresholds(between_mb, between_mb, between_mb)

	CONFIG_SET(flag/shutdown_on_reboot, FALSE)
	var/datum/vsz_guard/test_stub/soft_reboot_guard = new
	SSserver_maint.vsz_guard = soft_reboot_guard
	SSserver_maint.fire()

	CONFIG_SET(flag/shutdown_on_reboot, TRUE)
	var/datum/vsz_guard/test_stub/restart_guard = new
	SSserver_maint.vsz_guard = restart_guard
	SSserver_maint.fire()

	SSserver_maint.vsz_guard = server_guard
	CONFIG_SET(flag/shutdown_on_reboot, old_shutdown_on_reboot)
	TEST_ASSERT(SSticker.IsRoundInProgress(), "the round is not in progress during unit tests")
	TEST_ASSERT_EQUAL(soft_reboot_guard.warnings, 1, "warnings from SSserver_maint.fire() without SHUTDOWN_ON_REBOOT")
	TEST_ASSERT_EQUAL(soft_reboot_guard.evacuations + soft_reboot_guard.round_ends, 0, "evacuation or round end without SHUTDOWN_ON_REBOOT")
	TEST_ASSERT_EQUAL(restart_guard.warnings + restart_guard.evacuations + restart_guard.round_ends, 3, "actions from SSserver_maint.fire() with SHUTDOWN_ON_REBOOT")

/// The evacuation calls an idle shuttle with recall blocked, and blocks recall of an already called one.
/datum/unit_test/vsz_guard/proc/check_evacuate()
	var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
	TEST_ASSERT_NOTNULL(shuttle, "no emergency shuttle")
	var/old_mode = shuttle.mode
	var/old_timer = shuttle.timer
	var/old_can_recall = shuttle.canRecall
	var/old_last_timer_length = shuttle.last_timer_length
	var/old_last_call_loc = SSshuttle.emergencyLastCallLoc
	var/datum/vsz_guard/guard = new

	shuttle.mode = SHUTTLE_IDLE
	shuttle.canRecall = TRUE
	guard.evacuate(3800, 3700)
	var/idle_mode_after = shuttle.mode
	var/idle_can_recall_after = shuttle.canRecall

	shuttle.mode = SHUTTLE_CALL
	shuttle.canRecall = TRUE
	guard.evacuate(3800, 3700)
	var/called_mode_after = shuttle.mode
	var/called_can_recall_after = shuttle.canRecall

	shuttle.mode = old_mode
	shuttle.timer = old_timer
	shuttle.canRecall = old_can_recall
	shuttle.last_timer_length = old_last_timer_length
	SSshuttle.emergencyLastCallLoc = old_last_call_loc
	TEST_ASSERT_EQUAL(idle_mode_after, SHUTTLE_CALL, "an idle shuttle was not called")
	TEST_ASSERT(!idle_can_recall_after, "the called shuttle can be recalled")
	TEST_ASSERT_EQUAL(called_mode_after, SHUTTLE_CALL, "an already called shuttle changed mode")
	TEST_ASSERT(!called_can_recall_after, "an already called shuttle can still be recalled")

/// The round end goes through the ticker, and an ending round keeps its result.
/datum/unit_test/vsz_guard/proc/check_end_round()
	var/old_force_ending = SSticker.force_ending
	var/old_mode_result = SSticker.mode_result
	var/datum/vsz_guard/guard = new

	SSticker.force_ending = FALSE
	guard.end_round(3950, 3900)
	var/force_ending_after = SSticker.force_ending
	var/mode_result_after = SSticker.mode_result

	SSticker.force_ending = TRUE
	SSticker.mode_result = "test result"
	guard.end_round(3950, 3900)
	var/ending_mode_result_after = SSticker.mode_result

	SSticker.force_ending = old_force_ending
	SSticker.mode_result = old_mode_result
	TEST_ASSERT(force_ending_after, "the round end was not forced")
	TEST_ASSERT_EQUAL(mode_result_after, "server memory limit", "round result")
	TEST_ASSERT_EQUAL(ending_mode_result_after, "test result", "an ending round lost its result")
