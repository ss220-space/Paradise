/// The air cycle runs faster than the atmos machinery phase: machines keep one pass per `SSair.machinery_wait` of game time
/// and the same `seconds` per call, because most process_atmos() procs ignore `seconds`.
/datum/unit_test/air_machinery_rate

/datum/unit_test/air_machinery_rate/Run()
	var/datum/air_machinery_rate_counter/counter = new()
	SSair.atmos_machinery += counter
	var/start_time = world.time
	var/start_milla = SSair.milla_tick
	UNTIL(world.time - start_time >= 8 SECONDS)
	SSair.atmos_machinery -= counter
	var/elapsed_s = (world.time - start_time) / 10

	var/machinery_rate = counter.calls / elapsed_s
	var/expected_rate = 10 / SSair.machinery_wait
	// Running machines every cycle would be about 1.7x; dropping the carry between runs gives about 0.84x.
	TEST_ASSERT(machinery_rate >= expected_rate * 0.9 && machinery_rate <= expected_rate * 1.1, \
		"atmos machinery ran [round(machinery_rate, 0.01)] times per game second, expected about [expected_rate]")
	TEST_ASSERT_EQUAL(counter.last_seconds, SSair.wait * 0.1, "process_atmos() got a different seconds argument")

	var/cycle_rate = (SSair.milla_tick - start_milla) / elapsed_s
	TEST_ASSERT(cycle_rate > machinery_rate, \
		"the air cycle ran [round(cycle_rate, 0.01)] times per game second, not faster than atmos machinery at [round(machinery_rate, 0.01)]")

/// Stands in for an atmos machine in SSair.atmos_machinery and counts the calls it gets.
/datum/air_machinery_rate_counter
	/// process_atmos() calls counted
	var/calls = 0
	/// The `seconds` argument of the last process_atmos() call; null before the first
	var/last_seconds

/// Counts the call and keeps the time step it got.
/datum/air_machinery_rate_counter/proc/process_atmos(seconds)
	calls++
	last_seconds = seconds
