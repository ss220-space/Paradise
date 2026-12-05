// SSair.stop_milla(), which a world stop or reboot calls before BYOND unloads rustlibs.

/// stop_milla() stops SSair firing, skips the wait after a MILLA crash and gives up on a tick that never calls back
/datum/unit_test/air_stop_milla

/datum/unit_test/air_stop_milla/Run()
	var/old_can_fire = SSair.can_fire
	var/old_flags = SSair.ss_flags
	// Waits out a real tick first, so the fake ones below never overwrite its callback.
	var/start = REALTIMEOFDAY
	SSair.stop_milla()
	var/real_wait = REALTIMEOFDAY - start
	var/stopped_firing = !SSair.can_fire
	if(!SSair.milla_idle)
		// A real tick is still running or MILLA crashed: faking the state below would hide it from the rest of the run.
		SSair.can_fire = old_can_fire
		TEST_FAIL("stop_milla() returned while a MILLA tick was still running")
		return

	// A crashed MILLA: milla_tick_error() left milla_idle FALSE and set SS_NO_FIRE.
	SSair.milla_idle = FALSE
	SSair.ss_flags |= SS_NO_FIRE
	start = REALTIMEOFDAY
	SSair.stop_milla(3 SECONDS)
	var/crash_wait = REALTIMEOFDAY - start

	// A tick that never calls back, MILLA not crashed.
	SSair.ss_flags = old_flags
	start = REALTIMEOFDAY
	SSair.stop_milla(1 SECONDS)
	var/stuck_wait = REALTIMEOFDAY - start

	SSair.milla_idle = TRUE
	SSair.can_fire = old_can_fire

	TEST_ASSERT(real_wait < 5 SECONDS, "stop_milla() waited [real_wait / 10] s for a MILLA tick that should end within one tick")
	TEST_ASSERT(stopped_firing, "stop_milla() left SSair firing")
	TEST_ASSERT(crash_wait < 2 SECONDS, "stop_milla() waited [crash_wait / 10] s for a tick that crashed")
	TEST_ASSERT(stuck_wait >= 1 SECONDS && stuck_wait < 3 SECONDS, "stop_milla() waited [stuck_wait / 10] s for a stuck tick, not its 1 s limit")
