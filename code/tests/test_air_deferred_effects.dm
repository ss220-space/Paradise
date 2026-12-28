/// The fire effects of a machinery cycle (HOT tile exposures, hotspot exposures and redraws) run while that cycle's MILLA tick runs, still once per `SSair.machinery_wait` of game time.
/datum/unit_test/room_test/air_deferred_effects

/datum/unit_test/room_test/air_deferred_effects/Run()
	// Tests start right after init: let SSair make its hotspot list and run a few machinery windows first.
	var/warmup_deadline = world.time + 60 SECONDS
	var/warmup_windows = SSair.machinery_tick + 4
	UNTIL((islist(SSair.hotspots) && SSair.machinery_tick >= warmup_windows) || world.time > warmup_deadline)
	TEST_ASSERT(islist(SSair.hotspots) && SSair.machinery_tick >= warmup_windows, "SSair did not run 4 machinery windows in 60 s")

	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_deferred_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_deferred_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")
	var/obj/effect/hotspot/air_deferred_probe/hotspot = allocate(/obj/effect/hotspot/air_deferred_probe, counter)
	var/obj/air_deferred_probe/item = allocate(/obj/air_deferred_probe, counter)
	counter.active_hotspot = hotspot
	// A hotspot update that comes before the first HOT record reads no fuel from the tile's air; keep the hotspot through it.
	hotspot.death_timer = SSair.machinery_tick + 100

	// Stands in for MILLA reporting fuel burning on this tile every cycle. Just above room temperature, so the walls next to it take no damage.
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = counter
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_HOT
	entry[MILLA_INDEX_TEMPERATURE] = T20C + 50
	entry[MILLA_INDEX_FUEL_BURNT] = 1
	entry[MILLA_INDEX_HOTSPOT_TEMPERATURE] = 0
	entry[MILLA_INDEX_HOTSPOT_VOLUME] = 0
	entry[MILLA_INDEX_FREON] = 0
	SSair.test_interesting_tiles += entry
	SSair.hotspots += counter

	var/start_time = world.time
	UNTIL(world.time - start_time >= 6 SECONDS)
	SSair.test_interesting_tiles.Cut()
	var/elapsed_s = (world.time - start_time) / 10
	var/list/counts = list(
		"HOT tile exposures" = counter.exposures,
		"HOT item exposures" = item.exposures,
		"hotspot exposures" = hotspot.exposures,
		"hotspot redraws" = hotspot.redraws,
	)
	var/list/during = list(
		"HOT tile exposures" = counter.exposures_during_milla,
		"HOT item exposures" = item.exposures_during_milla,
		"hotspot exposures" = hotspot.exposures_during_milla,
		"hotspot redraws" = hotspot.redraws_during_milla,
	)
	counter.counting = FALSE
	item.counting = FALSE
	hotspot.counting = FALSE
	// Let the cycle that may still hold this tile's effects end before the tile goes back.
	var/deadline = world.time + 10 SECONDS
	UNTIL(!SSair.in_cycle || world.time > deadline)
	SSair.hotspots -= counter
	SSair.new_hotspots?.Remove(counter)
	counter.active_hotspot = null
	counter.ChangeTurf(original_type)

	var/expected_rate = 10 / SSair.machinery_wait
	for(var/effect in counts)
		var/count = counts[effect]
		var/rate = count / elapsed_s
		if(rate < expected_rate * 0.85 || rate > expected_rate * 1.15)
			TEST_FAIL("[effect] ran [round(rate, 0.01)] times per game second, expected about [expected_rate]")
		// The stage runs right after the spawn in the same fire, so only an MC pause can let a few run after the tick.
		if(during[effect] < count * 0.9)
			TEST_FAIL("[during[effect]] of [count] [effect] ran while the MILLA tick ran, expected at least 90%")

/// Counts the HOT exposures SSair runs on it instead of running them.
/turf/simulated/floor/plating/air_deferred_counter
	/// While TRUE, temperature_expose() counts its calls; Run() clears it to stop the count.
	var/counting = TRUE
	/// temperature_expose() calls counted
	var/exposures = 0
	/// The counted temperature_expose() calls that came while a MILLA tick ran (SSair.milla_idle FALSE)
	var/exposures_during_milla = 0

/turf/simulated/floor/plating/air_deferred_counter/temperature_expose(exposed_temperature, exposed_volume)
	if(!counting)
		return
	exposures++
	if(!SSair.milla_idle)
		exposures_during_milla++

/// Counts the HOT exposures of the contents of the tile it sits on.
/obj/air_deferred_probe
	cares_about_temperature = TRUE
	/// While TRUE, temperature_expose() counts its calls; Run() clears it to stop the count.
	var/counting = TRUE
	/// temperature_expose() calls counted
	var/exposures = 0
	/// The counted temperature_expose() calls that came while a MILLA tick ran (SSair.milla_idle FALSE)
	var/exposures_during_milla = 0

/obj/air_deferred_probe/temperature_expose(exposed_temperature, exposed_volume)
	if(!counting)
		return
	exposures++
	if(!SSair.milla_idle)
		exposures_during_milla++

/// Counts its fire exposures and redraws instead of running them.
/obj/effect/hotspot/air_deferred_probe
	/// While TRUE, perform_exposure() and update_visuals() count their calls; Run() clears it to stop the count.
	var/counting = TRUE
	/// perform_exposure() calls counted
	var/exposures = 0
	/// The counted perform_exposure() calls that came while a MILLA tick ran (SSair.milla_idle FALSE)
	var/exposures_during_milla = 0
	/// update_visuals() calls counted
	var/redraws = 0
	/// The counted update_visuals() calls that came while a MILLA tick ran (SSair.milla_idle FALSE)
	var/redraws_during_milla = 0

/obj/effect/hotspot/air_deferred_probe/perform_exposure()
	if(!counting)
		return
	exposures++
	if(!SSair.milla_idle)
		exposures_during_milla++

/obj/effect/hotspot/air_deferred_probe/update_visuals(fuel_burnt)
	if(!counting)
		return
	redraws++
	if(!SSair.milla_idle)
		redraws_during_milla++
