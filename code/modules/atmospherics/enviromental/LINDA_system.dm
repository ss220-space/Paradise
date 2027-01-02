/turf/can_atmos_pass(direction, vertical = FALSE)
	var/can_pass = TRUE
	if(blocks_air)
		return FALSE

	//Can't just return if canpass is false here, we need to set superconductivity
	for(var/obj/checked_object in contents) //from our turf to T
		if(isitem(checked_object))
			// Items can't block atmos.
			continue
		if(!CANATMOSPASS(checked_object, direction, vertical))
			return FALSE

	return can_pass

/atom/proc/can_atmos_pass(direction, vertical = FALSE)
	switch(can_atmos_pass)
		if(ATMOS_PASS_PROC)
			return ATMOS_PASS_YES
		if(ATMOS_PASS_DENSITY)
			return !density
		else
			return can_atmos_pass

/atom/movable/proc/get_superconductivity(direction)
	return OPEN_HEAT_TRANSFER_COEFFICIENT

/atom/movable/proc/recalculate_atmos_connectivity()
	for(var/turf/location in locs) // used by double wide doors and other nonexistant multitile structures
		location.recalculate_atmos_connectivity()

/atom/movable/proc/move_update_air(turf/turf)
	if(istype(turf))
		turf.recalculate_atmos_connectivity()
	recalculate_atmos_connectivity()

//returns a list of adjacent turfs that can share air with this one.
//alldir includes adjacent diagonal tiles that can share
//	air with both of the related adjacent cardinal tiles
/turf/proc/GetAtmosAdjacentTurfs(alldir = FALSE)
	if(!issimulatedturf(src))
		return list()

	var/adjacent_turfs = list()
	for(var/direction in GLOB.cardinal)
		var/turf/turf = get_step(src, direction)

		if(!turf)
			continue

		if(!can_atmos_pass(direction))
			continue

		if(!turf.can_atmos_pass(turn(direction, 180)))
			continue

		adjacent_turfs += turf

	if(!alldir)
		return adjacent_turfs

	for(var/turf/turf as anything in RANGE_TURFS(1, src))
		var/direction = get_dir(src, turf)
		if(direction in GLOB.cardinal)
			continue
		// check_direction is the first way we move, from src
		for(var/check_direction in GLOB.cardinal)
			if(!(check_direction & direction))
				// Wrong way.
				continue

			var/turf/intermediate = get_step(src, check_direction)
			if(!(intermediate in adjacent_turfs))
				continue

			// other_direction is the second way we move, from intermediate.
			var/other_direction = direction & ~check_direction

			// We already know we can reach intermediate, so now we just need to check the second step.
			if(!intermediate.can_atmos_pass(other_direction))
				continue
			if(!turf.can_atmos_pass(turn(other_direction, 180)))
				continue

			adjacent_turfs += turf
			break

	return adjacent_turfs


/atom/proc/atmos_spawn_air(text) //because a lot of people loves to copy paste awful code lets just make an easy proc to spawn your plasma fires
	var/turf/simulated/local_turf = get_turf(src)
	if(!istype(local_turf))
		return
	local_turf.atmos_spawn_air(text)

/turf/simulated/atmos_spawn_air(text)
	if(!text)
		return

	var/datum/gas_mixture/turf_mixture = SSair.parse_gas_string(text, /datum/gas_mixture)
	blind_release_air(turf_mixture)
