/datum/controller/subsystem/overmap/proc/spatial_position(atom/source, shortwave = FALSE)
	var/turf/spot = get_turf(source)
	if(!initialized || !spot)
		return null
	var/datum/owner = frame_owner(spot)
	if(owner)
		var/obj/overmap/entity/vessel = owner
		var/datum/overmap_sector/sector
		if(shortwave && istype(vessel))
			if(vessel.is_jumping())
				return list(null, 0, 0, vessel)
			sector = vessel.sector
		else
			sector = frame_sector(owner)
		if(QDELETED(sector))
			return null
		var/list/point = frame_to_world(owner, spot)
		return list(sector, point[1], point[2], owner)
	var/obj/overmap/entity/host = resolve_vessel(spot)
	if(shortwave && host?.is_jumping())
		return list(null, 0, 0, host)
	if(!host?.sector)
		return null
	var/datum/overmap_bubble/space = host.physical_space
	var/list/point = space ? space.to_world(spot.x, spot.y) : list(host.get_world_x(), host.get_world_y())
	return list(host.sector, point[1], point[2], host)

/datum/controller/subsystem/overmap/proc/shortwave_position(turf/position)
	if(!position)
		return null
	return spatial_position(position, shortwave = TRUE) || list(null, 0, 0, SSmapping.used_turfs[position] || position.z)

/proc/overmap_radio_in_range(list/origin, list/target)
	if(!origin || !target || origin[1] != target[1])
		return FALSE
	var/datum/overmap_sector/sector = origin[1]
	if(!sector)
		return origin[4] == target[4]
	if(QDELETED(sector))
		return FALSE
	var/reach = 2 * OVERMAP_TILE_SPAN * sector.tile_travel
	return (target[2] - origin[2]) ** 2 + (target[3] - origin[3]) ** 2 <= reach ** 2

/obj/machinery/tcomms/core/proc/position_reachable(turf/position)
	if(!position || !active || (stat & (NOPOWER|BROKEN)) || ion)
		return FALSE
	var/list/target = SSovermap.spatial_position(position)
	if(!target)
		if(SSmapping.used_turfs[position])
			return FALSE
		return zlevel_reachable(position.z)
	if(coverage_tick != world.time)
		coverage_tick = world.time
		coverage_nodes = list()
		for(var/obj/machinery/tcomms/node as anything in list(src) + linked_relays)
			var/list/point = SSovermap.spatial_position(node)
			if(point)
				point.Cut(4)
				coverage_nodes += list(list(node, point))
	for(var/list/entry as anything in coverage_nodes)
		var/obj/machinery/tcomms/node = entry[1]
		if(QDELETED(node) || !node.active || (node.stat & (NOPOWER|BROKEN)) || node.ion)
			continue
		if(overmap_radio_in_range(entry[2], target))
			return TRUE
	return FALSE
