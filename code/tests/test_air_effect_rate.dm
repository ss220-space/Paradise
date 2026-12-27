/// The per-tile effects and hotspot updates keep one pass per `SSair.machinery_wait` of game time while the air cycle runs faster.
/datum/unit_test/room_test/air_effect_rate

/datum/unit_test/room_test/air_effect_rate/Run()
	// Tests start right after init: let SSair make its hotspot list and run a few machinery windows first.
	var/warmup_deadline = world.time + 60 SECONDS
	var/warmup_windows = SSair.machinery_tick + 4
	UNTIL((islist(SSair.hotspots) && SSair.machinery_tick >= warmup_windows) || world.time > warmup_deadline)
	TEST_ASSERT(islist(SSair.hotspots) && SSair.machinery_tick >= warmup_windows, "SSair did not run 4 machinery windows in 60 s")

	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_effect_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_effect_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")

	// Stands in for MILLA reporting condensation and a wind on this tile every cycle, strong enough to push with no gas in the record.
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = counter
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_CONDENSATION | MILLA_INTERESTING_REASON_WIND
	entry[MILLA_INDEX_TEMPERATURE] = T20C
	entry[MILLA_INDEX_AIRFLOW_X] = 1
	entry[MILLA_INDEX_AIRFLOW_Y] = 0
	entry[MILLA_INDEX_CONDENSED_MOLES] = 1
	SSair.test_interesting_tiles += entry
	SSair.hotspots += counter

	var/start_time = world.time
	var/start_milla = SSair.milla_tick
	UNTIL(world.time - start_time >= 8 SECONDS)
	SSair.test_interesting_tiles.Cut()
	counter.counting = FALSE
	var/elapsed_s = (world.time - start_time) / 10
	var/wash_rate = counter.washes / elapsed_s
	var/pours = counter.pours
	var/hotspot_rate = counter.hotspot_updates / elapsed_s
	var/cycles = SSair.milla_tick - start_milla
	var/wind_pushes = counter.wind_pushes
	var/cycle_rate = cycles / elapsed_s
	SSair.hotspots -= counter
	SSair.windy_tiles -= counter
	SSair.new_hotspots?.Remove(counter)
	counter.ChangeTurf(original_type)

	var/expected_rate = 10 / SSair.machinery_wait
	// Running them every cycle would follow the cycle rate, machinery_wait / self_wait times as often.
	if(wash_rate < expected_rate * 0.9 || wash_rate > expected_rate * 1.1)
		TEST_FAIL("condensation washed the tile [round(wash_rate, 0.01)] times per game second, expected about [expected_rate]")
	// The water itself lands in every cycle that reports some (an edge cycle may fall outside the count).
	if(pours < cycles - 2 || pours > cycles + 2)
		TEST_FAIL("condensed water landed [pours] times in [cycles] air cycles, expected once per cycle")
	if(hotspot_rate < expected_rate * 0.9 || hotspot_rate > expected_rate * 1.1)
		TEST_FAIL("hotspot updates ran [round(hotspot_rate, 0.01)] times per game second, expected about [expected_rate]")
	// Wind follows the air cycle: one push per cycle (an edge cycle may fall outside the count).
	if(wind_pushes < cycles - 2)
		TEST_FAIL("wind pushed [wind_pushes] times in [cycles] air cycles, expected one per cycle")
	if(cycle_rate <= expected_rate * 1.1)
		TEST_FAIL("the air cycle ran [round(cycle_rate, 0.01)] times per game second, not faster than the effects at [expected_rate]")
	// SSair targets one cycle per self_wait, which an idle test map keeps up with.
	var/target_rate = (1 SECONDS) / SSair.self_wait
	if(cycle_rate < target_rate * 0.8)
		TEST_FAIL("the air cycle ran [round(cycle_rate, 0.01)] times per game second, below the target of [target_rate]")
	if(!(SSair.cost_per_second.ms_per_second > 0))
		TEST_FAIL("SSair cost per second stayed [SSair.cost_per_second.ms_per_second] after [round(elapsed_s, 0.1)] s of cycles")

/// Counts the per-tile effects SSair runs on it instead of running them.
/turf/simulated/floor/plating/air_effect_counter
	/// While TRUE, add_floor_water(), wash_tg(), high_pressure_movements() and update_hotspot() count their calls; the test clears it to stop the count.
	var/counting = TRUE
	/// add_floor_water() calls counted
	var/pours = 0
	/// Water those calls brought, in litres
	var/litres = 0
	/// wash_tg() calls counted
	var/washes = 0
	/// update_hotspot() calls counted
	var/hotspot_updates = 0
	/// high_pressure_movements() calls counted
	var/wind_pushes = 0

/turf/simulated/floor/plating/air_effect_counter/add_floor_water(new_litres, temperature)
	if(counting)
		pours++
		litres += new_litres
	return new_litres

/turf/simulated/floor/plating/air_effect_counter/wash_tg(clean_types, all_contents = FALSE)
	if(counting)
		washes++
	return ..()

/turf/simulated/floor/plating/air_effect_counter/high_pressure_movements(flow_x, flow_y, wind_strength)
	if(counting)
		wind_pushes++

/// No wind effect object: drop the tile from the windy list every cycle.
/turf/simulated/floor/plating/air_effect_counter/update_wind()
	wind_tick = null
	return FALSE

/turf/simulated/floor/plating/air_effect_counter/update_hotspot(update_interval)
	if(!counting)
		return FALSE
	hotspot_updates++
	return TRUE

/// A hotspot whose fuel ran out lives for 4 more hotspot updates, counted in machinery windows, not in air cycles.
/datum/unit_test/room_test/air_hotspot_linger

/datum/unit_test/room_test/air_hotspot_linger/Run()
	var/turf/simulated/tile = run_loc_floor_bottom_left
	TEST_ASSERT(istype(tile), "the test tile is not simulated")
	var/obj/effect/hotspot/hotspot = allocate(/obj/effect/hotspot, tile)
	tile.active_hotspot = hotspot
	// Fresh data for this cycle, so update_hotspot() does not read MILLA.
	hotspot.data_tick = SSair.milla_tick
	// A cold fire that cannot burn skips the fire exposure of the tile's contents.
	hotspot.coldfire_possible = TRUE
	hotspot.temperature = T0C
	// Not 0, so the visual update is skipped.
	hotspot.update_tick = 1

	var/saved_machinery_tick = SSair.machinery_tick
	hotspot.fuel_burnt = 1
	var/burning_kept = tile.update_hotspot(1000)
	var/timer_offset = hotspot.death_timer - SSair.machinery_tick

	hotspot.fuel_burnt = 0
	var/lingering_updates = 0
	while(lingering_updates < 10 && tile.update_hotspot(1000))
		lingering_updates++
		SSair.machinery_tick++
	SSair.machinery_tick = saved_machinery_tick
	tile.active_hotspot = null

	TEST_ASSERT(burning_kept, "a burning hotspot was dropped")
	TEST_ASSERT_EQUAL(timer_offset, 4, "a burning hotspot's death timer is not 4 machinery windows ahead")
	TEST_ASSERT_EQUAL(lingering_updates, 5, "a hotspot without fuel lingered another number of machinery windows")

/// Halon resin reported on a cycle without machinery still spawns: MILLA keeps the flag for one tick only.
/datum/unit_test/room_test/air_resin_on_skipped_cycle

/datum/unit_test/room_test/air_resin_on_skipped_cycle/Run()
	var/turf/simulated/tile = run_loc_floor_bottom_left
	TEST_ASSERT(istype(tile), "the test tile is not simulated")
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = tile
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_CREATE_RESIN
	entry[MILLA_INDEX_TEMPERATURE] = T20C
	entry[MILLA_INDEX_AIRFLOW_X] = 0
	entry[MILLA_INDEX_AIRFLOW_Y] = 0

	// Every cycle from now on skips machinery.
	var/saved_next_run = SSair.next_machinery_run
	SSair.next_machinery_run = world.time + 10 MINUTES
	// A machinery cycle already under way would apply every reason; wait it out.
	var/deadline = world.time + 10 SECONDS
	UNTIL(!SSair.machinery_this_cycle || world.time > deadline)
	var/start_machinery = SSair.machinery_tick
	var/start_milla = SSair.milla_tick
	SSair.test_interesting_tiles += entry
	deadline = world.time + 10 SECONDS
	UNTIL(has_resin(tile) || (SSair.milla_tick - start_milla >= 10) || world.time > deadline)
	SSair.test_interesting_tiles.Cut()
	var/found = has_resin(tile)
	var/cycles = SSair.milla_tick - start_milla
	var/machinery_runs = SSair.machinery_tick - start_machinery
	SSair.next_machinery_run = saved_next_run
	for(var/turf/nearby in range(3, tile))
		for(var/obj/effect/particle_effect/fluid/foam/foam in nearby)
			qdel(foam)
		for(var/obj/structure/foamedmetal/resin in nearby)
			qdel(resin)

	TEST_ASSERT_EQUAL(machinery_runs, 0, "a machinery pass ran while the test held them off")
	TEST_ASSERT(found, "no halon resin after [cycles] air cycles without machinery")

/// TRUE when the tile holds resin foam, still flowing or already hard
/datum/unit_test/room_test/air_resin_on_skipped_cycle/proc/has_resin(turf/tile)
	return (locate(/obj/effect/particle_effect/fluid/foam) in tile) || (locate(/obj/structure/foamedmetal/resin) in tile)

/// Condensation reported on a cycle without machinery still wets the floor: MILLA can flag it for one tick only.
/datum/unit_test/room_test/air_condensation_on_skipped_cycle

/datum/unit_test/room_test/air_condensation_on_skipped_cycle/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_effect_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_effect_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	// A tile that never condensed is due at once, whatever its phase.
	counter.condensation_effect_time = null
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = counter
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_CONDENSATION
	entry[MILLA_INDEX_TEMPERATURE] = T0C + 10
	entry[MILLA_INDEX_CONDENSED_MOLES] = POOL_MOLES_PER_LITRE
	entry[MILLA_INDEX_AIRFLOW_X] = 0
	entry[MILLA_INDEX_AIRFLOW_Y] = 0

	// Every cycle from now on skips machinery.
	var/saved_next_run = SSair.next_machinery_run
	SSair.next_machinery_run = world.time + 10 MINUTES
	// A machinery cycle already under way would apply every reason; wait it out.
	var/deadline = world.time + 10 SECONDS
	UNTIL(!SSair.machinery_this_cycle || world.time > deadline)
	var/start_machinery = SSair.machinery_tick
	var/start_milla = SSair.milla_tick
	SSair.test_interesting_tiles += entry
	deadline = world.time + 10 SECONDS
	UNTIL(counter.pours || (SSair.milla_tick - start_milla >= 10) || world.time > deadline)
	SSair.test_interesting_tiles.Cut()
	var/pours = counter.pours
	var/litres = counter.litres
	var/washes = counter.washes
	var/cycles = SSair.milla_tick - start_milla
	var/machinery_runs = SSair.machinery_tick - start_machinery
	SSair.next_machinery_run = saved_next_run
	counter.counting = FALSE
	var/stamp = counter.condensation_effect_time
	var/turf/simulated/restored = counter.ChangeTurf(original_type)
	var/carried_stamp = istype(restored) ? restored.condensation_effect_time : null
	if(istype(restored))
		restored.condensation_effect_time = null

	TEST_ASSERT_EQUAL(machinery_runs, 0, "a machinery pass ran while the test held them off")
	TEST_ASSERT(pours, "condensation did not wet the floor after [cycles] air cycles without machinery")
	TEST_ASSERT_EQUAL(litres, pours, "litres of water from [pours] reports of as many litres in vapor")
	TEST_ASSERT(washes, "condensation did not wash the tile")
	TEST_ASSERT(!isnull(stamp), "the tile did not record when it condensed")
	TEST_ASSERT_EQUAL(carried_stamp, stamp, "rebuilding the tile lost when it last condensed")

/// Fog fed on one tile every air cycle wets the floor within a second, then about once a second, and warms the air as it condenses.
/datum/unit_test/room_test/air_fog_wets_floor_once_a_second

/datum/unit_test/room_test/air_fog_wets_floor_once_a_second/Run()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_effect_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_effect_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs, which would open the sealed tile again.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	counter.condensation_effect_time = null

	var/datum/milla_safe/air_fog_feed/feed = new()
	feed.invoke_async(counter)
	UNTIL(feed.feeds || world.time > deadline)
	var/start_time = world.time
	var/first_slip
	while(world.time - start_time < 6 SECONDS)
		if(isnull(first_slip) && counter.pours)
			first_slip = world.time - start_time
		if(feed.ran)
			feed.ran = FALSE
			feed.invoke_async(counter)
		stoplag()
	var/feeds = feed.feeds
	var/slips = counter.pours
	var/warmest = feed.warmest
	counter.counting = FALSE
	UNTIL(feed.ran || world.time > deadline)
	var/turf/simulated/restored = counter.ChangeTurf(original_type)
	if(istype(restored))
		restored.condensation_effect_time = null
		restored.recalculate_atmos_connectivity()

	TEST_ASSERT(feeds >= 20, "the fog was fed only [feeds] times in 6 s")
	TEST_ASSERT(!isnull(first_slip) && first_slip <= 1 SECONDS, "the fog wet the floor after [isnull(first_slip) ? "more than 60" : first_slip] ds, expected at most 10")
	TEST_ASSERT(slips >= 5 && slips <= 8, "fog fed [feeds] times in 6 s wet the floor [slips] times, expected about once a second")
	TEST_ASSERT(warmest > T20C + 2, "condensing fog warmed the tile to [warmest] K only")

/// Seals a tile and fills it with foggy air at room temperature.
/datum/milla_safe/air_fog_feed
	/// How many times on_run() has filled the tile.
	var/feeds = 0
	/// TRUE once on_run() has run; the test clears it before each invoke_async() call.
	var/ran = FALSE
	/// The highest temperature the tile had when on_run() came back to it.
	var/warmest = 0

/datum/milla_safe/air_fog_feed/on_run(turf/tile)
	if(feeds)
		var/list/milla_tile = new /list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, milla_tile)
		warmest = max(warmest, milla_tile[MILLA_INDEX_TEMPERATURE])
	set_tile_atmos(tile, airtight_north = TRUE, airtight_east = TRUE, airtight_south = TRUE, airtight_west = TRUE, o2 = MOLES_O2STANDARD, n2 = MOLES_N2STANDARD, water_vapor = 4, temperature = T20C)
	feeds++
	ran = TRUE

/// The SSair cost metric is the cost summed over a window of at least one game second, divided by the game time the window spanned.
/datum/unit_test/air_cost_per_second

/datum/unit_test/air_cost_per_second/Run()
	var/datum/windowed_cost_counter/counter = new()
	counter.add(7)
	counter.mark(100)
	counter.add(20)
	counter.mark(105)
	TEST_ASSERT_EQUAL(counter.ms_per_second, 0, "a window closed after 0.5 s")
	counter.add(10)
	counter.mark(110)
	TEST_ASSERT_EQUAL(counter.ms_per_second, 30, "30 ms over 1 s is not 30 ms per second, or cost from before the first mark counted")
	counter.add(5)
	counter.mark(112)
	counter.add(5)
	counter.mark(130)
	TEST_ASSERT_EQUAL(counter.ms_per_second, 5, "10 ms over a 2 s window is not 5 ms per second")

/// With the air cycle slower than the machinery window, the cost metric still equals the cost added per game second.
/datum/unit_test/air_cost_per_second_slow_cycle

/datum/unit_test/air_cost_per_second_slow_cycle/Run()
	var/saved_wait = SSair.self_wait
	var/datum/windowed_cost_counter/saved_counter = SSair.cost_per_second
	var/datum/windowed_cost_counter/recording/recorder = new()
	SSair.cost_per_second = recorder
	SSair.self_wait = 0.5 SECONDS
	var/deadline = world.time + 30 SECONDS
	UNTIL(length(recorder.closed) >= 4 || world.time > deadline)
	SSair.self_wait = saved_wait
	SSair.cost_per_second = saved_counter
	TEST_ASSERT(length(recorder.closed) >= 4, "SSair closed [length(recorder.closed)] cost windows in 30 s")

	var/cycles = 0
	for(var/list/window as anything in recorder.closed)
		var/span = window[2]
		cycles += window[4]
		if(span < 1 SECONDS || span > 3 SECONDS)
			TEST_FAIL("a cost window spanned [span] ds of game time, expected 1 to 3 s")
		var/expected = window[3] * (1 SECONDS / span)
		if(abs(window[1] - expected) > max(0.01, expected * 0.01))
			TEST_FAIL("SSair reported [window[1]] ms/s for [window[3]] ms over [span] ds")
	// At a 0.5 s cycle a 1 s window holds about 2 cycles, not the 4 machinery windows of a fixed divisor.
	if(cycles > length(recorder.closed) * 3)
		TEST_FAIL("[cycles] cycles in [length(recorder.closed)] windows: the cycle did not slow to self_wait")

/// Records each closed window: reported ms/s, game time spanned (measured here), cost added, cycles added.
/datum/windowed_cost_counter/recording
	/// One list per closed window: reported ms/s, deciseconds of game time since the last close, cost added in ms, cycles added.
	var/list/closed = list()
	/// Cost in ms added by add() since the last close
	var/added_ms = 0
	/// add() calls since the last close
	var/added_cycles = 0
	/// world.time of the last window close, or of the first mark(); null before the first mark()
	var/last_close = null

/datum/windowed_cost_counter/recording/add(cost_ms)
	..()
	added_ms += cost_ms
	added_cycles++

/datum/windowed_cost_counter/recording/mark(now)
	var/first = isnull(window_start)
	..()
	if(first)
		last_close = world.time
		added_ms = 0
		added_cycles = 0
		return
	if(window_start != now)
		return
	closed += list(list(ms_per_second, world.time - last_close, added_ms, added_cycles))
	last_close = world.time
	added_ms = 0
	added_cycles = 0
