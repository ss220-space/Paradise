/// No floor of the station that is mapped with air is open up to space: a missing ceiling vents the room below it into space.
/// Needs a station level with a level above it; elsewhere it is skipped.
/datum/unit_test/air_station_floors_have_a_roof

/datum/unit_test/air_station_floors_have_a_roof/Run()
	var/list/candidates = list()
	for(var/z in 1 to world.maxz)
		if(!is_station_level(z) || !SSmapping.multiz_levels[z][Z_LEVEL_UP])
			continue
		for(var/turf/simulated/T in block(locate(1, 1, z), locate(world.maxx, world.maxy, z)))
			// Airless floors (solar arrays, test chambers) are open to space by design.
			if(T.blocks_air || T.initial_gas_mix == AIRLESS_ATMOS || isspacearea(get_area(T)))
				continue
			if(isspaceturf(GET_TURF_ABOVE(T)))
				candidates += T
	if(!length(candidates))
		log_world("air_station_floors_have_a_roof: no station floor under space, or no linked station level")
		return

	var/datum/milla_safe_must_sleep/air_roof_probe/probe = new()
	var/deadline = world.time + 30 SECONDS
	probe.invoke_async(candidates)
	UNTIL(probe.open || world.time > deadline)
	TEST_ASSERT(probe.open, "the probe never ran")
	for(var/turf/T as anything in probe.open)
		TEST_FAIL("[T.type] at [T.x],[T.y],[T.z] in [get_area(T)] is open up to [GET_TURF_ABOVE(T)]: it vents into space")

/datum/milla_safe_must_sleep/air_roof_probe
	/// The candidates whose MILLA tile is open up.
	var/list/open

/datum/milla_safe_must_sleep/air_roof_probe/on_run(list/candidates)
	var/list/found = list()
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	for(var/turf/T as anything in candidates)
		get_tile_atmos(T, milla_tile)
		if(milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & MILLA_OPEN_UP)
			found += T
	open = found
