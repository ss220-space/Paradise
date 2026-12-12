/// Hot tiles take their fire effects in the cycles their place's phase falls in, not all in the same cycle.
/datum/unit_test/room_test/air_effect_spread

/datum/unit_test/room_test/air_effect_spread/Run()
	var/deadline = world.time + 60 SECONDS
	var/warmup_windows = SSair.machinery_tick + 4
	UNTIL(SSair.machinery_tick >= warmup_windows || world.time > deadline)
	TEST_ASSERT(SSair.machinery_tick >= warmup_windows, "SSair did not run 4 machinery windows in 60 s")

	var/turf/corner = run_loc_floor_bottom_left
	var/list/tiles = list()
	for(var/turf/simulated/tile in block(locate(corner.x, corner.y, corner.z), locate(min(world.maxx, corner.x + 9), min(world.maxy, corner.y + 9), corner.z)))
		tiles += tile
	TEST_ASSERT(length(tiles) >= 50, "only [length(tiles)] simulated tiles near the test room")
	// Stands in for MILLA reporting every one of them hot. Room temperature, so the exposures do nothing.
	for(var/turf/simulated/tile as anything in tiles)
		SSair.test_interesting_tiles += air_effect_hot_record(tile)

	var/list/last = new /list(length(tiles))
	var/changing_cycles = 0
	var/crowded_cycles = 0
	// The first cycles take every tile at once: each one's first window. Count from the third.
	for(var/cycle in 1 to 22)
		var/milla_tick = SSair.milla_tick
		UNTIL(SSair.milla_tick != milla_tick || world.time > deadline)
		var/changed = 0
		for(var/i in 1 to length(tiles))
			var/turf/simulated/tile = tiles[i]
			if(tile.air_effect_time != last[i])
				changed++
				last[i] = tile.air_effect_time
		if(cycle <= 2 || !changed)
			continue
		changing_cycles++
		if(changed > length(tiles) * 0.8)
			crowded_cycles++
	SSair.test_interesting_tiles.Cut()

	TEST_ASSERT(changing_cycles >= 5, "hot tiles took their effects in only [changing_cycles] of 20 cycles")
	// A cycle as long as a whole machinery window takes every phase; more than a quarter of them means the phases are gone.
	TEST_ASSERT(crowded_cycles <= changing_cycles / 4, "[crowded_cycles] of [changing_cycles] cycles took the effects of more than 80 % of the hot tiles at once")

/// After SSair stalls for more than a window, a hot tile takes one pass in the stalled cycle and the one it owes in the next, as next_machinery_run gives machinery, then keeps its pace.
/datum/unit_test/room_test/air_effect_carry

/datum/unit_test/room_test/air_effect_carry/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_carry_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_carry_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	counter.air_effect_time = null
	var/saved_wait = SSair.machinery_wait
	var/saved_next = SSair.next_machinery_run
	var/saved_self_wait = SSair.self_wait
	var/wait = 2 SECONDS
	var/cycle_gap = 0.5 SECONDS
	SSair.machinery_wait = wait
	// Cycles far enough apart that each one is seen on its own.
	SSair.self_wait = cycle_gap
	var/phase = ((counter.x * 7 + counter.y * 13) % 5) * wait / 5
	SSair.test_interesting_tiles += air_effect_hot_record(counter)

	var/deadline = world.time + 40 SECONDS
	UNTIL(counter.exposures >= 2 || world.time > deadline)
	// Stall from a cycle early in the tile's window, so the cycle after the stall holds no boundary of its own: its pass can only be the owed one.
	UNTIL((!SSair.in_cycle && MODULUS(SSair.last_tick_start + phase, wait) >= wait * 0.1 && MODULUS(SSair.last_tick_start + phase, wait) <= wait * 0.5) || world.time > deadline)
	var/stall_from = SSair.milla_tick
	var/runs_before = counter.exposures
	SSair.self_wait = wait * 3
	UNTIL(SSair.milla_tick > stall_from || world.time > deadline + 10 SECONDS)
	SSair.self_wait = cycle_gap
	var/list/per_cycle = list()
	for(var/cycle in 1 to 4)
		UNTIL((SSair.milla_tick >= stall_from + cycle && !SSair.in_cycle) || world.time > deadline + 10 SECONDS)
		per_cycle += counter.exposures - runs_before
		runs_before = counter.exposures

	SSair.test_interesting_tiles.Cut()
	UNTIL(!SSair.in_cycle || world.time > deadline + 20 SECONDS)
	SSair.self_wait = saved_self_wait
	SSair.machinery_wait = saved_wait
	SSair.next_machinery_run = min(saved_next, world.time)
	counter.ChangeTurf(original_type)

	TEST_ASSERT(world.time <= deadline + 20 SECONDS, "timed out")
	log_world("air_effect_carry: passes per cycle after a [wait * 3 / 10] s stall [jointext(per_cycle, ",")]")
	TEST_ASSERT_EQUAL(per_cycle[1], 1, "passes in the stalled cycle")
	TEST_ASSERT_EQUAL(per_cycle[2], 1, "passes in the cycle after the stall, which owes the tile one window")
	// The next 1 s of cycles is shorter than a window: one boundary at most.
	TEST_ASSERT(per_cycle[3] + per_cycle[4] <= 1, "a hot tile took [per_cycle[3] + per_cycle[4]] passes in the two cycles after its owed one, more than one window's worth")

/// A tile hot in short spans two windows apart takes one HOT pass and one hotspot update per span, however long it was cold.
/datum/unit_test/room_test/air_effect_cold_gap

/datum/unit_test/room_test/air_effect_cold_gap/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_carry_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_carry_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	var/obj/effect/hotspot/air_deferred_probe/hotspot = allocate(/obj/effect/hotspot/air_deferred_probe, counter)
	air_effect_attach_hotspot(counter, hotspot)
	var/saved_wait = SSair.machinery_wait
	var/saved_next = SSair.next_machinery_run
	var/wait = 2 SECONDS
	SSair.machinery_wait = wait
	var/phase = ((counter.x * 7 + counter.y * 13) % 5) * wait / 5
	var/list/entry = air_effect_hot_record(counter, 1)

	var/deadline = world.time + 40 SECONDS
	var/first_window = floor((world.time + phase) / wait) + 1
	var/list/hot_per_span = list()
	var/list/hotspot_per_span = list()
	for(var/span in 0 to 2)
		var/window_start = (first_window + span * 2) * wait - phase
		// Between cycles, so a cycle takes both the record and the hotspot or neither.
		UNTIL((world.time >= window_start + wait * 0.3 && !SSair.in_cycle) || world.time > deadline)
		var/hot_before = counter.exposures
		var/hotspot_before = hotspot.exposures
		SSair.test_interesting_tiles += entry
		SSair.hotspots += counter
		UNTIL((world.time >= window_start + wait * 0.7 && !SSair.in_cycle) || world.time > deadline)
		SSair.test_interesting_tiles.Cut()
		air_effect_drop_hotspot(counter)
		hot_per_span += counter.exposures - hot_before
		hotspot_per_span += hotspot.exposures - hotspot_before
	SSair.machinery_wait = saved_wait
	SSair.next_machinery_run = min(saved_next, world.time)
	counter.active_hotspot = null
	counter.ChangeTurf(original_type)

	TEST_ASSERT(world.time <= deadline, "timed out")
	TEST_ASSERT_EQUAL(jointext(hot_per_span, ","), "1,1,1", "HOT passes per hot span, spans two windows apart")
	TEST_ASSERT_EQUAL(jointext(hotspot_per_span, ","), "1,1,1", "hotspot updates per hot span, spans two windows apart")

/// After machinery_wait is raised or lowered at runtime, a hot tile takes one HOT pass and one hotspot update per new window, with at most one more at the change.
/datum/unit_test/room_test/air_effect_wait_change

/datum/unit_test/room_test/air_effect_wait_change/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_carry_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_carry_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	var/obj/effect/hotspot/air_deferred_probe/hotspot = allocate(/obj/effect/hotspot/air_deferred_probe, counter)
	air_effect_attach_hotspot(counter, hotspot)
	var/saved_wait = SSair.machinery_wait
	var/saved_next = SSair.next_machinery_run
	SSair.machinery_wait = 1 SECONDS

	var/deadline = world.time + 60 SECONDS
	UNTIL(!SSair.in_cycle || world.time > deadline)
	SSair.test_interesting_tiles += air_effect_hot_record(counter, 1)
	SSair.hotspots += counter
	UNTIL(counter.exposures >= 2 || world.time > deadline)
	var/settled = counter.exposures

	var/list/problems = list()
	for(var/new_wait in list(2 SECONDS, 0.5 SECONDS))
		UNTIL(!SSair.in_cycle || world.time > deadline)
		SSair.machinery_wait = new_wait
		var/phase = ((counter.x * 7 + counter.y * 13) % 5) * new_wait / 5
		var/clock_from = SSair.effect_clock
		var/hot_from = counter.exposures
		var/hotspot_from = hotspot.exposures
		var/start_time = world.time
		UNTIL((world.time - start_time >= 6 SECONDS && !SSair.in_cycle) || world.time > deadline)
		// The windows the tile's phase crossed between the two cycles, counted as SSair counts them.
		var/windows = floor((SSair.effect_clock + phase) / new_wait) - floor((clock_from + phase) / new_wait)
		var/hot = counter.exposures - hot_from
		var/hotspot_runs = hotspot.exposures - hotspot_from
		if(hot < windows || hot > windows + 1)
			problems += "HOT passes [hot] for [windows] windows after machinery_wait became [new_wait / 10] s"
		if(hotspot_runs < windows || hotspot_runs > windows + 1)
			problems += "hotspot updates [hotspot_runs] for [windows] windows after machinery_wait became [new_wait / 10] s"

	SSair.test_interesting_tiles.Cut()
	air_effect_drop_hotspot(counter)
	SSair.machinery_wait = saved_wait
	SSair.next_machinery_run = min(saved_next, world.time)
	counter.active_hotspot = null
	counter.ChangeTurf(original_type)

	TEST_ASSERT(world.time <= deadline, "timed out")
	TEST_ASSERT(settled >= 2, "the tile took only [settled] passes before the change")
	TEST_ASSERT(!length(problems), jointext(problems, "; "))

/// A tile rebuilt by ChangeTurf keeps the times of its last fire effects, so it takes no second pass in that window.
/datum/unit_test/room_test/air_effect_change_turf

/datum/unit_test/room_test/air_effect_change_turf/Run()
	var/turf/simulated/start = run_loc_floor_top_right
	var/original_type = start.type
	var/hot_time = world.time - 1
	var/hotspot_time = world.time - 2
	start.air_effect_time = hot_time
	start.hotspot_effect_time = hotspot_time
	var/turf/simulated/changed = start.ChangeTurf(/turf/simulated/floor/plating/air_carry_counter)
	var/kept_hot = changed.air_effect_time
	var/kept_hotspot = changed.hotspot_effect_time
	changed = changed.ChangeTurf(original_type)
	changed.air_effect_time = null
	changed.hotspot_effect_time = null

	TEST_ASSERT_EQUAL(kept_hot, hot_time, "the last HOT pass time after ChangeTurf")
	TEST_ASSERT_EQUAL(kept_hotspot, hotspot_time, "the last hotspot update time after ChangeTurf")

/// A tile MILLA reports hot before it burns gets its hotspot in the window it starts burning in, and still takes one HOT pass in that window.
/datum/unit_test/room_test/air_effect_late_ignition

/datum/unit_test/room_test/air_effect_late_ignition/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_effect_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_effect_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	var/saved_wait = SSair.machinery_wait
	var/saved_next = SSair.next_machinery_run
	// A window long enough to hold two cycles.
	var/wait = 2 SECONDS
	SSair.machinery_wait = wait
	var/phase = ((counter.x * 7 + counter.y * 13) % 5) * wait / 5

	var/deadline = world.time + 40 SECONDS
	var/same_window = FALSE
	var/heating_hot_time
	var/heating_updates
	var/burning_hot_time
	var/burning_updates
	for(var/attempt in 1 to 3)
		// Between cycles, early in the tile's window, so both reports below are likely to fall in it.
		UNTIL((!SSair.in_cycle && MODULUS(world.time + phase, wait) >= wait * 0.1 && MODULUS(world.time + phase, wait) <= wait * 0.5) || world.time > deadline)
		counter.air_effect_time = null
		counter.hotspot_effect_time = null
		counter.hotspot_updates = 0
		counter.counting = TRUE
		SSair.test_interesting_tiles += air_effect_hot_record(counter, 0)
		var/milla_tick = SSair.milla_tick
		UNTIL((SSair.milla_tick != milla_tick && !SSair.in_cycle) || world.time > deadline)
		var/heating_window = floor((SSair.effect_clock + phase) / wait)
		heating_hot_time = counter.air_effect_time
		heating_updates = counter.hotspot_updates

		SSair.test_interesting_tiles.Cut()
		SSair.test_interesting_tiles += air_effect_hot_record(counter, 1)
		milla_tick = SSair.milla_tick
		UNTIL((SSair.milla_tick != milla_tick && !SSair.in_cycle) || world.time > deadline)
		SSair.test_interesting_tiles.Cut()
		burning_hot_time = counter.air_effect_time
		burning_updates = counter.hotspot_updates
		counter.counting = FALSE
		air_effect_drop_hotspot(counter)
		if(floor((SSair.effect_clock + phase) / wait) == heating_window)
			same_window = TRUE
			break

	SSair.machinery_wait = saved_wait
	SSair.next_machinery_run = min(saved_next, world.time)
	var/turf/simulated/restored = counter.ChangeTurf(original_type)
	restored.air_effect_time = null
	restored.hotspot_effect_time = null

	TEST_ASSERT(world.time <= deadline, "timed out")
	TEST_ASSERT(same_window, "no two cycles in a row fell in one window of the tile in 3 tries")
	TEST_ASSERT(!isnull(heating_hot_time), "the hot report took no HOT pass")
	TEST_ASSERT_EQUAL(heating_updates, 0, "hotspot updates after a hot report with nothing burnt")
	TEST_ASSERT_EQUAL(burning_updates, 1, "hotspot updates after the tile started burning in the same window")
	TEST_ASSERT_EQUAL(burning_hot_time, heating_hot_time, "the HOT pass time after a second report in the same window")

/// A MILLA record of `tile` reported hot with `fuel_burnt` burning, at room temperature so its exposures change nothing.
/proc/air_effect_hot_record(turf/tile, fuel_burnt = 0)
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = tile
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_HOT
	entry[MILLA_INDEX_TEMPERATURE] = T20C
	entry[MILLA_INDEX_FUEL_BURNT] = fuel_burnt
	entry[MILLA_INDEX_HOTSPOT_TEMPERATURE] = 0
	entry[MILLA_INDEX_HOTSPOT_VOLUME] = 0
	entry[MILLA_INDEX_FREON] = 0
	return entry

/// Makes `hotspot` the hotspot of `tile` for the rest of the test, and clears the tile's last effect times so its HOT record and its hotspot start in the same cycle.
/proc/air_effect_attach_hotspot(turf/simulated/tile, obj/effect/hotspot/hotspot)
	tile.active_hotspot = hotspot
	hotspot.death_timer = SSair.machinery_tick + 100000
	tile.air_effect_time = null
	tile.hotspot_effect_time = null

/// Takes `tile` off SSair's hotspot lists, including the one a hotspot stage cut off by a pause is building.
/proc/air_effect_drop_hotspot(turf/simulated/tile)
	SSair.hotspots -= tile
	SSair.new_hotspots?.Remove(tile)

/// Counts its HOT exposures instead of running them.
/turf/simulated/floor/plating/air_carry_counter
	/// temperature_expose() calls on this tile
	var/exposures = 0

/turf/simulated/floor/plating/air_carry_counter/temperature_expose(exposed_temperature, exposed_volume)
	exposures++
