/proc/overmap_safe_fall_turf(turf/spot)
	return isfloorturf(spot) && !isgroundlessturf(spot) && !spot.is_blocked_turf()

/proc/overmap_planet_fall_turf(level_trait)
	for(var/z_level in shuffle(levels_by_trait(level_trait)))
		for(var/attempt in 1 to 24)
			var/turf/spot = locate(rand(1, world.maxx), rand(1, world.maxy), z_level)
			if(overmap_exposed_surface(spot) && overmap_safe_fall_turf(spot))
				return spot
		for(var/area/place as anything in shuffle(SSmapping.areas_in_z["[z_level]"]))
			if(!place.outdoors)
				continue
			var/list/tiles = place.get_turfs_by_zlevel(z_level)
			var/count = length(tiles)
			if(!count)
				continue
			var/start = rand(1, count)
			for(var/offset in 0 to count - 1)
				var/turf/spot = tiles[1 + ((start - 1 + offset) % count)]
				if(spot.loc == place && overmap_safe_fall_turf(spot))
					return spot

/datum/overmap_space_region/proc/transit_fall_turf()
	for(var/list/footprint as anything in shuffle(placed_ruins))
		var/width = footprint[3] - footprint[1] + 1
		var/count = width * (footprint[4] - footprint[2] + 1)
		var/start = rand(0, count - 1)
		for(var/offset in 0 to count - 1)
			var/index = (start + offset) % count
			var/turf/spot = locate(footprint[1] + (index % width), footprint[2] + FLOOR(index / width, 1), space_z)
			if(contains_space_turf(spot) && overmap_safe_fall_turf(spot))
				return spot

/datum/controller/subsystem/overmap/proc/transit_ruin_turf(datum/overmap_sector/origin)
	var/list/remaining = shuffle(sector_order)
	var/list/positions = galaxy_positions()
	var/list/from = origin ? positions[origin.id] : null
	while(length(remaining))
		var/datum/overmap_sector/next = remaining[1]
		if(origin in remaining)
			next = origin
		else if(from)
			var/nearest = INFINITY
			for(var/datum/overmap_sector/candidate as anything in remaining)
				var/list/pos = positions[candidate.id]
				if(!pos)
					continue
				var/distance = (pos[1] - from[1]) ** 2 + (pos[2] - from[2]) ** 2
				if(distance < nearest)
					nearest = distance
					next = candidate
		remaining -= next
		var/list/ruins = list()
		for(var/obj/overmap/entity/feature/ruin/ruin in next.objects)
			if(length(ruin.landing_region?.placed_ruins))
				ruins += ruin
		for(var/obj/overmap/entity/feature/ruin/ruin as anything in shuffle(ruins))
			var/turf/spot = ruin.landing_region.transit_fall_turf()
			if(spot)
				return spot

/datum/controller/subsystem/overmap/proc/recover_transit_object(atom/movable/thing, obj/overmap/entity/vessel, datum/overmap_sector/origin)
	if(QDELETED(thing) || !isturf(thing.loc) || !thing.simulated || isobserver(thing) || isprojectile(thing) || iseffect(thing) || istype(thing, /obj/docking_port))
		return FALSE
	if(!origin)
		origin = vessel?.sector
	var/jumping = vessel?.is_jumping()
	var/turf/destination
	var/planet_name
	if(!jumping && origin)
		if(lavaland_planet?.sector == origin)
			destination = overmap_planet_fall_turf(ORE_LEVEL)
			if(destination)
				planet_name = lavaland_planet.get_visible_name()
		if(!destination)
			var/obj/overmap/planet/station_world/station_world = locate() in origin.objects
			if(station_world)
				destination = overmap_planet_fall_turf(STATION_LEVEL)
				if(destination)
					planet_name = station_world.get_visible_name()
	if(!destination)
		destination = transit_ruin_turf(jumping ? null : origin)
	if(!destination)
		destination = overmap_planet_fall_turf(ORE_LEVEL)
		planet_name = lavaland_planet?.get_visible_name() || "Лаваленд"
	if(!destination)
		return FALSE
	var/obj/overmap/entity/ruin = planet_name ? null : get_ruin_host(destination)
	var/display_name = thing.get_visible_name()
	var/turf/departure = thing.loc
	SEND_SIGNAL(thing, COMSIG_MOVABLE_NEWTONIAN_MOVE, NONE, 0)
	thing.forceMove(destination)
	if(thing.loc != destination)
		return QDELETED(thing) || thing.loc != departure
	if(planet_name)
		for(var/mob/living/faller as anything in thing.get_all_contents_type(/mob/living))
			overmap_apply_fall_damage(faller, OVERMAP_TRANSIT_BODY_DAMAGE)
	var/message = "За пределы безопасной зоны шаттла вышел объект «[display_name]». Место падения — [planet_name || ruin?.sector?.name]."
	if(jumping)
		vessel.add_sensor_journal(message, "overboard", ruin?.get_overmap_turf(), display_name, location_sector = ruin?.sector)
	else if(origin)
		for(var/obj/overmap/entity/listener as anything in vessels)
			if(listener.sector == origin && !listener.is_jumping() && length(listener.sensors))
				listener.add_sensor_journal(message, "overboard", ruin?.get_overmap_turf(), display_name, location_sector = ruin?.sector)
	return TRUE
