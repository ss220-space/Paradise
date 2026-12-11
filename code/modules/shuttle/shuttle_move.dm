/// this is the main proc. It instantly moves our mobile port to stationary port new_dock
/// it handles all the generic behaviour, such as sanity checks, closing doors on the shuttle, stunning mobs, etc
/obj/docking_port/mobile/proc/dock(obj/docking_port/stationary/new_dock, force = FALSE, transit = FALSE)
	// Crashing this ship with NO SURVIVORS
	if(new_dock.get_docked() == src)
		remove_ripples()
		SEND_SIGNAL(src, COMSIG_SHUTTLE_DOCK, new_dock)
		return DOCKING_SUCCESS

	if(transfer_busy)
		return DOCKING_IMMOBILIZED

	if(!force)
		if(!check_dock(new_dock))
			return DOCKING_BLOCKED
		if(!canMove())
			remove_ripples()
			return DOCKING_IMMOBILIZED

	transfer_busy = TRUE
	var/datum/milla_safe_must_sleep/docking_port_dock/job = new()
	job.invoke_async(src, new_dock, force, transit)
	if(!job.finished && Master?.current_runlevel)
		var/deadline = world.time + 2 MINUTES
		UNTIL(job.finished || world.time > deadline)
	if(!job.finished)
		transfer_busy = FALSE
		return DOCKING_IMMOBILIZED
	return job.result

/datum/milla_safe_must_sleep/docking_port_dock
	var/finished = FALSE
	var/result = DOCKING_SUCCESS

/datum/milla_safe_must_sleep/docking_port_dock/on_run(obj/docking_port/mobile/mobile_port, obj/docking_port/stationary/new_dock, force, transit)
	result = DOCKING_BLOCKED
	if(!QDELETED(mobile_port) && !QDELETED(new_dock))
		result = mobile_port.run_dock_transfer(src, new_dock, force, transit)
	mobile_port.transfer_busy = FALSE
	finished = TRUE

/obj/docking_port/mobile/proc/run_dock_transfer(datum/milla_safe_must_sleep/docking_port_dock/job, obj/docking_port/stationary/new_dock, force, transit)
	if(new_dock.get_docked() == src)
		remove_ripples()
		SEND_SIGNAL(src, COMSIG_SHUTTLE_DOCK, new_dock)
		return DOCKING_SUCCESS
	if(!force)
		if(!check_dock(new_dock))
			return DOCKING_BLOCKED
		if(!canMove())
			remove_ripples()
			return DOCKING_IMMOBILIZED

	var/obj/docking_port/stationary/old_dock = get_docked()
	var/list/move_data = collect_move_pairs(new_dock)
	if(!move_data)
		return DOCKING_NULL_DESTINATION

	var/list/old_turfs = move_data["old_turfs"]
	var/list/new_turfs = move_data["new_turfs"]
	if(!length(old_turfs))
		return DOCKING_AREA_EMPTY
	var/has_dest = FALSE
	for(var/turf/newT as anything in new_turfs)
		if(newT)
			has_dest = TRUE
			break
	if(!has_dest)
		return DOCKING_NULL_DESTINATION

	var/turf_type = old_dock?.turf_type || /turf/space
	if(ispath(turf_type, /turf/space) || turf_type == /turf/baseturf_bottom)
		for(var/turf/departure_turf in old_turfs)
			var/level_turf = check_level_trait(departure_turf.z, ZTRAIT_BASETURF)
			if(ispath(level_turf, /turf/simulated/floor))
				turf_type = level_turf
			break
	var/area_type = ispath(turf_type, /turf/simulated/floor/planetoid) ? /area/planetoid : (old_dock?.area_type || /area/space)

	SEND_SIGNAL(src, COMSIG_SHUTTLE_PRE_DOCK, old_dock, new_dock, move_data)

	//close and lock the dock's airlocks
	closePortDoors(old_dock)

	// Removes ripples
	remove_ripples()
	//move or squish anything in the way ship at destination
	shuttle_smash(old_turfs, new_turfs, move_data["move_dir"], move_data["use_hull"])

	// begin transition
	var/list/starlight_turfs = list()
	var/list/touched = takeoff_turfs(job, old_turfs, new_turfs, move_data, area_type, starlight_turfs)
	restore_origin_turfs(old_turfs, turf_type, touched, starlight_turfs)
	for(var/turf/space/space_tile in starlight_turfs)
		space_tile.update_starlight()
	landing_ground = move_data["landing_ground"]
	job.flush_shuttle_atmos(touched)
	postflight_dock(new_dock, new_turfs, move_data, transit)
	var/obj/docking_port/stationary/overmap/landing/old_landing = old_dock
	if(istype(old_landing) && old_landing.beacon_corners)
		old_landing.update_beacon_doors()
	SEND_SIGNAL(src, COMSIG_SHUTTLE_DOCK, new_dock, old_dock)
	return DOCKING_SUCCESS

/obj/docking_port/mobile/proc/collect_move_pairs(obj/docking_port/stationary/new_dock)
	. = list()
	var/obj/docking_port/stationary/overmap/landing/landing = new_dock
	var/use_hull = uses_hull_fit() || (istype(landing) && landing.beacon_corners)
	var/list/origin = overmap_docking_origin(new_dock)
	var/turf/origin_turf = origin[1]
	var/origin_dir = origin[2]
	if(!origin_turf)
		origin_turf = get_turf(src)
		origin_dir = dir

	var/list/old_turfs
	var/list/new_turfs
	var/rotation = 0
	var/move_dir = new_dock.dir
	if(use_hull)
		var/list/pairs = overmap_move_pairs(new_dock)
		old_turfs = pairs[1]
		new_turfs = pairs[2]
		move_dir = overmap_dest_dir(new_dock, origin_dir)
		rotation = overmap_dir_rotation(origin_dir, move_dir)
	else
		old_turfs = return_ordered_turfs(origin_turf.x, origin_turf.y, origin_turf.z, origin_dir, areaInstance)
		new_turfs = return_ordered_turfs(new_dock.x, new_dock.y, new_dock.z, new_dock.dir)
		if(new_dock.dir != origin_dir)
			rotation = overmap_dir_rotation(origin_dir, new_dock.dir)

	.["use_hull"] = use_hull
	.["old_turfs"] = old_turfs
	.["new_turfs"] = new_turfs
	.["rotation"] = rotation
	.["move_dir"] = move_dir
	.["origin_dir"] = origin_dir

/obj/docking_port/mobile/proc/takeoff_turfs(datum/milla_safe_must_sleep/docking_port_dock/job, list/old_turfs, list/new_turfs, list/move_data, area_type, list/starlight_turfs)
	. = list()
	var/use_hull = move_data["use_hull"]
	var/rotation = move_data["rotation"]
	var/area/fallback_area
	if(length(areaInstance?.contents) || use_hull)
		fallback_area = locate(area_type)
		if(!fallback_area)
			fallback_area = new area_type(null)
		if(!use_hull)
			for(var/turf/oldT in old_turfs)
				if(oldT)
					var/area/old_place = get_area(oldT)
					var/area/ground_area = landing_ground?[oldT]?["area"] || fallback_area
					if(old_place != ground_area)
						oldT.change_area(old_place, ground_area)

	for(var/i in 1 to length(old_turfs))
		/* CHECKING */
		var/turf/oldT = old_turfs[i] //old turf
		if(!oldT)
			continue
		if(use_hull && !overmap_is_hull_turf(oldT))
			continue
		var/turf/newT = new_turfs[i] //new turf
		if(!newT)
			continue

		if(use_hull)
			var/area/old_place = get_area(oldT)
			var/area/ground_area = landing_ground?[oldT]?["area"] || fallback_area
			if(ground_area && old_place && old_place != ground_area)
				oldT.change_area(old_place, ground_area)
			var/area/new_place = get_area(newT)
			if(areaInstance && new_place != areaInstance)
				newT.change_area(new_place, areaInstance)
		else if(areaInstance)
			var/area/new_place = get_area(newT)
			if(new_place != areaInstance)
				newT.change_area(new_place, areaInstance)

		/* TAKEOFF */
		var/should_transit = !is_turf_blacklisted_for_transit(oldT)
		var/turf_changed = should_transit && newT.type != oldT.type
		if(should_transit) // Only move over stuff if the transfer actually happened
			for(var/mob/living/mob in oldT) //check for people leaned on anything
				if(mob.leaned_object)
					mob.stop_leaning()
			oldT.copyTurf(newT, CHANGETURF_IGNORE_AIR | CHANGETURF_SKIP_ATMOS_CONNECTIVITY | CHANGETURF_DEFER_STARLIGHT)
			if(turf_changed)
				for(var/turf/near_turf as anything in RANGE_TURFS(1, newT))
					starlight_turfs[near_turf] = TRUE
			//copy over air
			if(issimulatedturf(newT))
				job.get_turf_air(newT).copy_from(job.get_turf_air(oldT))
			//move mobile to new location
			for(var/atom/movable/moving as anything in oldT)
				if(!moving.beforeShuttleMove(newT, rotation, src))
					continue
				moving.onShuttleMove(oldT, newT, rotation, last_caller)
			SEND_SIGNAL(oldT, COMSIG_TURF_ON_SHUTTLE_MOVE, newT)
			//rotate turf
			if(rotation)
				newT.shuttleRotate(rotation)

		/* END TAKEOFF */

		/* GIVE CEILING */
		var/turf/new_ceiling = GET_TURF_ABOVE(newT) // Do it before atmos readjust.
		if(new_ceiling && (isspaceturf(new_ceiling) || isopenspaceturf(new_ceiling))) //Check for open one, not wall
			// generate ceiling
			new_ceiling.ChangeTurf(/turf/simulated/floor/engine/hull/ceiling)
			.[new_ceiling] = TRUE

		.[newT] = !turf_changed
		if(should_transit)
			.[oldT] = TRUE
		old_turfs[i] = should_transit ? oldT : null

/obj/docking_port/mobile/proc/restore_origin_turfs(list/old_turfs, turf_type, list/touched, list/starlight_turfs)
	for(var/i in 1 to length(old_turfs))
		var/turf/oldT = old_turfs[i]
		if(!oldT)
			continue
		/* REMOVE OLD CEILING */
		var/turf/old_ceiling = GET_TURF_ABOVE(oldT)
		if(old_ceiling && istype(old_ceiling, /turf/simulated/floor/engine/hull/ceiling)) // check if a ceiling was generated previously
			// remove old ceiling
			var/turf/simulated/floor/engine/hull/ceiling/old_shuttle_ceiling = old_ceiling
			old_shuttle_ceiling.ChangeTurf(old_shuttle_ceiling.old_turf_type)
			touched[old_ceiling] = TRUE
		/* RESTORE OLD TURF */
		var/list/ground = landing_ground?[oldT]
		var/ground_type = ground?["type"] || turf_type
		var/turf_changed = oldT.type != ground_type
		oldT.ChangeTurf(ground_type, keep_icon = FALSE, after_flags = CHANGETURF_SKIP_ATMOS_CONNECTIVITY | CHANGETURF_DEFER_STARLIGHT)
		if(turf_changed || isspaceturf(oldT))
			for(var/turf/near_turf as anything in RANGE_TURFS(1, oldT))
				starlight_turfs[near_turf] = TRUE
		if(ground)
			oldT.baseturf = ground["baseturf"]
			oldT.icon = ground["icon"]
			oldT.icon_state = ground["state"]
			oldT.setDir(ground["dir"])
			oldT.color = ground["color"]
		touched[oldT] = !turf_changed

/datum/milla_safe_must_sleep/docking_port_dock/proc/flush_shuttle_atmos(list/turfs)
	for(var/turf/spot as anything in turfs)
		if(!spot)
			continue
		var/area/spot_area = spot.loc
		if(!spot.space_lit && spot_area.static_lighting && (turfs[spot] || !spot.lighting_object))
			spot.lighting_build_overlay()
		var/list/connectivity = spot.private_unsafe_recalculate_atmos_connectivity()
		set_tile_airtight(spot, connectivity[1])
		reset_superconductivity(spot)
		reduce_superconductivity(spot, connectivity[2])


/obj/docking_port/mobile/proc/postflight_dock(obj/docking_port/stationary/new_dock, list/new_turfs, list/move_data, transit)
	overmap_hull_rotation = SIMPLIFY_DEGREES(overmap_hull_rotation + move_data["rotation"])
	var/in_hyperspace = transit || istype(new_dock, /obj/docking_port/stationary/transit)
	for(var/area/shuttle/place as anything in shuttle_areas)
		place.moving = in_hyperspace
		if(in_hyperspace)
			place.parallax_movedir = preferred_direction
	if(areaInstance)
		areaInstance.moving = in_hyperspace
		areaInstance.parallax_movedir = preferred_direction
	for(var/turf/newT as anything in new_turfs)
		if(!newT)
			continue
		newT.postDock(new_dock)
		for(var/atom/movable/thing in newT)
			thing.postDock(new_dock)

	loc = new_dock.loc
	dir = move_data["move_dir"]
	#ifndef SKIP_LAVALAND
	// Update mining and labor shuttle ash storm audio
	if((id in list("mining", "laborcamp")) && !CONFIG_GET(flag/disable_lavaland) && !(SSmapping.map_datum.disables & DISABLE_LAVALAND))
		var/mining_zlevel = level_name_to_num(MINING)
		var/datum/weather/ash_storm/storm = SSweather.get_weather(mining_zlevel, /area/lavaland/surface/outdoors)
		if(storm)
			storm.update_eligible_areas()
			storm.update_audio()
	#endif
	unlockPortDoors(new_dock)
