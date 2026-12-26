/// SSair tells MILLA how much game time each tick covers, so air flows at the same speed per game second at any cycle rate; bounded on the first tick and after a long pause.
/datum/unit_test/milla_tick_seconds

/datum/unit_test/milla_tick_seconds/Run()
	// No sleep between setting and restoring, so SSair cannot spawn a tick in between.
	var/old_last_spawn = SSair.last_milla_spawn
	SSair.last_milla_spawn = null
	var/first = SSair.milla_tick_seconds(world.time)
	SSair.last_milla_spawn = world.time - 60 SECONDS
	var/after_pause = SSair.milla_tick_seconds(world.time)
	SSair.last_milla_spawn = world.time - 0.2 SECONDS
	var/normal = SSair.milla_tick_seconds(world.time)
	SSair.last_milla_spawn = world.time
	var/same_tick = SSair.milla_tick_seconds(world.time)
	SSair.last_milla_spawn = old_last_spawn

	TEST_ASSERT_EQUAL(first, SSair.self_wait / (1 SECONDS), "the first tick does not cover one self_wait")
	TEST_ASSERT_EQUAL(after_pause, SSair.milla_max_tick_time / (1 SECONDS), "a tick after a long pause is not bounded")
	TEST_ASSERT_EQUAL(normal, 0.2, "a tick 0.2 s after the last does not cover 0.2 s")
	TEST_ASSERT_EQUAL(same_tick, world.tick_lag / (1 SECONDS), "a tick in the same server tick does not cover one server tick")

/// Each spawn sends MILLA the game time since the last one, bounded: with a 0.5 s cycle, SSair sends milla_max_tick_time (0.25 s) and MILLA's last tick covered that, not its default 0.15 s.
/datum/unit_test/milla_tick_seconds_reach_milla

/datum/unit_test/milla_tick_seconds_reach_milla/Run()
	var/old_self_wait = SSair.self_wait
	SSair.self_wait = 0.5 SECONDS
	var/start_tick = SSair.milla_tick
	var/start_time = world.time
	UNTIL((SSair.milla_tick >= start_tick + 3 && SSair.milla_idle) || world.time - start_time > 10 SECONDS)
	var/sent = SSair.last_milla_tick_seconds
	var/list/settings = get_milla_air_model()
	SSair.self_wait = old_self_wait

	TEST_ASSERT(SSair.milla_tick >= start_tick + 3, "SSair ran [SSair.milla_tick - start_tick] MILLA ticks in 10 s")
	TEST_ASSERT_EQUAL(sent, SSair.milla_max_tick_time / (1 SECONDS), "SSair sent [sent] s for a 0.5 s cycle")
	TEST_ASSERT(abs(settings[MILLA_AIR_TICK_SECONDS] - sent) < 0.0001, "MILLA's last tick covered [settings[MILLA_AIR_TICK_SECONDS]] s, SSair sent [sent] s")
