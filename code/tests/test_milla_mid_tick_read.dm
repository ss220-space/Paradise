/// Oxygen, in moles, MILLA holds on the test tiles when the faked tick starts.
#define MID_TICK_O2_BEFORE 11
/// Oxygen, in moles, MILLA holds on the test tiles when the faked tick ends: the tick's result.
#define MID_TICK_O2_AFTER 22

/**
 * A tile's air read from MILLA while a MILLA tick runs is not stamped as read for that tick: the first read
 * after the tick returns the tick's result, and the watched-tile summary still counts as current. The tick is faked
 * inside one MILLA-safe callback, which can't sleep, so SSair can't start a real tick on the faked state: SSair is set
 * to "tick running", MILLA's oxygen on the tiles goes from MID_TICK_O2_BEFORE to MID_TICK_O2_AFTER, then SSair is set
 * to "idle". Three tiles cover the three ways a mid-tick read stores air: get_air() refetching a bound tile, get_air()
 * binding an unbound tile, and a mid-tick get_air() followed by a milla-safe get_turf_air() after the tick.
 */
/datum/unit_test/room_test/milla_mid_tick_read

/datum/unit_test/room_test/milla_mid_tick_read/Run()
	var/turf/refetched = run_loc_floor_bottom_left
	var/turf/unbound = get_step(refetched, EAST)
	var/turf/safe = run_loc_floor_top_right
	TEST_ASSERT(issimulatedturf(unbound) && unbound != safe, "no third floor tile next to the bottom left one")
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would overwrite our writes.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/datum/milla_safe/milla_mid_tick_read/probe = new()
	probe.invoke_async(refetched, unbound, safe)
	UNTIL(probe.done || world.time > deadline)
	TEST_ASSERT(probe.done, "the MILLA-safe callback did not run")
	TEST_ASSERT(isnull(probe.error), "the callback stopped: [probe.error]")
	TEST_ASSERT(probe.restored, "SSair was not put back: milla_tick [SSair.milla_tick], milla_idle [SSair.milla_idle]")

	var/list/seen = probe.seen
	var/list/failures = list()
	expect(failures, seen, "refetched during", MID_TICK_O2_BEFORE, "get_air() during the tick did not read MILLA")
	expect(failures, seen, "unbound during", MID_TICK_O2_BEFORE, "binding a tile during the tick did not read MILLA")
	expect(failures, seen, "unbound after idle bind", MID_TICK_O2_BEFORE, "get_air() right after a bind with MILLA idle read MILLA again")
	expect(failures, seen, "refetched again during", MID_TICK_O2_BEFORE, "a second get_air() during the same tick read MILLA again")
	for(var/tile in list("refetched", "unbound", "safe"))
		expect(failures, seen, "[tile] newer than summary", FALSE, "the [tile] tile's read during the tick counts as a read of that tick")
	expect(failures, seen, "refetched after", MID_TICK_O2_AFTER, "get_air() after the tick returned the copy read during it")
	expect(failures, seen, "unbound after", MID_TICK_O2_AFTER, "get_air() after the tick returned the air bound during it")
	expect(failures, seen, "safe after", MID_TICK_O2_AFTER, "get_turf_air() after the tick returned the copy read during it")
	expect(failures, seen, "refetched again after", MID_TICK_O2_AFTER, "a second get_air() with MILLA idle read MILLA again")
	if(length(failures))
		TEST_FAIL(jointext(failures, "\n"))

/// Adds a line to `failures` when the value seen under `name` is not the expected one.
/datum/unit_test/room_test/milla_mid_tick_read/proc/expect(list/failures, list/seen, name, expected, message)
	if(seen[name] != expected)
		failures += "[message]: [name] is [seen[name]], expected [expected]"

/// Fakes one MILLA tick around get_air() reads and records what each read saw; puts SSair, MILLA and the tiles back.
/datum/milla_safe/milla_mid_tick_read
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// SSair's milla_tick and milla_idle are what they were before the callback.
	var/restored = FALSE
	/// The runtime that stopped the measurement, if any.
	var/error
	/// What the reads saw, by name.
	var/list/seen = list()

/datum/milla_safe/milla_mid_tick_read/on_run(turf/refetched, turf/unbound, turf/safe)
	var/list/tiles = list(refetched, unbound, safe)
	var/saved_tick = SSair.milla_tick
	var/saved_idle = SSair.milla_idle
	var/list/saved_o2 = list()
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	for(var/turf/tile as anything in tiles)
		get_tile_atmos(tile, milla_tile)
		saved_o2[tile] = milla_tile[MILLA_INDEX_OXYGEN]
	var/datum/gas_mixture/bound_to_turf/saved_unbound_air = unbound.bound_air
	try
		measure(refetched, unbound, safe, saved_tick)
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	// Put back what the test changed, whatever happened above.
	SSair.milla_tick = saved_tick
	SSair.milla_idle = saved_idle
	for(var/turf/tile as anything in tiles)
		set_tile_atmos(tile, o2 = saved_o2[tile])
	unbound.bound_air = saved_unbound_air
	for(var/turf/tile as anything in tiles)
		// The DM copies hold the test's oxygen, so the next read fetches MILLA's again.
		if(tile.bound_air)
			tile.bound_air.lastread = 0
	restored = SSair.milla_tick == saved_tick && SSair.milla_idle == saved_idle
	done = TRUE

/// Changes three tiles as if a tick were running and stores in `seen` the oxygen each way of reading them gives.
/datum/milla_safe/milla_mid_tick_read/proc/measure(turf/refetched, turf/unbound, turf/safe, saved_tick)
	var/list/tiles = list(refetched, unbound, safe)
	for(var/turf/tile as anything in tiles)
		set_tile_atmos(tile, o2 = MID_TICK_O2_BEFORE)
	// As at the start of a tick: the bound tiles' copies are from the last tick, and one tile was never read.
	refetched.get_air()
	refetched.bound_air.lastread = saved_tick - 1
	safe.get_air()
	safe.bound_air.lastread = saved_tick - 1
	// A bind with MILLA idle counts as a read of this tick: get_air() right after it keeps the bound copy.
	unbound.bound_air = null
	SSair.bind_turf(unbound)
	set_tile_atmos(unbound, o2 = MID_TICK_O2_AFTER)
	seen["unbound after idle bind"] = oxygen(unbound.get_air())
	set_tile_atmos(unbound, o2 = MID_TICK_O2_BEFORE)
	unbound.bound_air = null

	// The tick starts, as in SSair's SSAIR_MILLA_TICK stage.
	SSair.milla_tick = saved_tick + 1
	SSair.milla_idle = FALSE
	seen["refetched during"] = oxygen(refetched.get_air())
	seen["unbound during"] = oxygen(unbound.get_air())
	safe.get_air()
	// MILLA's tick changes the air.
	for(var/turf/tile as anything in tiles)
		set_tile_atmos(tile, o2 = MID_TICK_O2_AFTER)
	seen["refetched again during"] = oxygen(refetched.get_air())

	// The tick ends, as in on_milla_tick_finished().
	SSair.milla_idle = TRUE
	seen["refetched newer than summary"] = refetched.bound_air.lastread >= SSair.milla_tick
	seen["unbound newer than summary"] = unbound.bound_air.lastread >= SSair.milla_tick
	seen["safe newer than summary"] = safe.bound_air.lastread >= SSair.milla_tick
	seen["refetched after"] = oxygen(refetched.get_air())
	seen["unbound after"] = oxygen(unbound.get_air())
	seen["safe after"] = oxygen(get_turf_air(safe))
	// With MILLA idle, a tile read this tick is not read again.
	set_tile_atmos(refetched, o2 = MID_TICK_O2_BEFORE)
	seen["refetched again after"] = oxygen(refetched.get_air())

/// Returns the oxygen of a mixture, in moles.
/datum/milla_safe/milla_mid_tick_read/proc/oxygen(datum/gas_mixture/air)
	return air.moles[/datum/gas/oxygen]

#undef MID_TICK_O2_BEFORE
#undef MID_TICK_O2_AFTER
