/obj/effect/abstract/bubble_storage
	var/list/offsets = list()

/obj/effect/abstract/bubble_storage/AllowDrop()
	return TRUE

/obj/effect/abstract/bubble_storage/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(offsets[old_loc])
		offsets[arrived] = offsets[old_loc]

/obj/effect/abstract/bubble_storage/Exited(atom/movable/gone, direction)
	. = ..()
	offsets -= gone

/obj/effect/abstract/bubble_storage/proc/unpack(datum/overmap_bubble/bubble)
	for(var/atom/movable/thing as anything in contents.Copy())
		var/list/offset = offsets[thing] || list(0, 0)
		var/turf/spot = locate(round(bubble.center_x + offset[1], 1), round(bubble.center_y + offset[2], 1), bubble.bubble_z)
		thing.forceMove(spot)
		if(thing.loc == spot)
			bubble.add_drifter(thing)

/datum/overmap_bubble/proc/has_nearby_ship()
	var/list/center = to_world(center_x, center_y)
	var/reach = OVERMAP_BUBBLE_SIZE / 2 + OVERMAP_DRIFTER_RANGE
	for(var/obj/overmap/entity/vessel as anything in SSovermap.flight_index.nearby(sector, center[1], center[2], reach))
		if(QDELETED(vessel) || vessel.sector != sector || (!vessel.movable && istype(vessel, /obj/overmap/entity/virtual_structure)))
			continue
		if(vessel.free_flight_view && !vessel.atmosphere && covers(to_bubble(vessel.get_world_x(), vessel.get_world_y()), vessel.hull_radius + OVERMAP_DRIFTER_RANGE))
			return TRUE
	return FALSE

/datum/overmap_bubble/proc/store_space()
	if(!reservation || storage)
		return
	for(var/client/viewer as anything in GLOB.clients)
		if(get_area(viewer.eye || viewer.mob) == bubble_area)
			return
	var/list/cargo = list()
	for(var/turf/tile as anything in reservation.reserved_turfs)
		if(tile.type != /turf/space || tile.loc != bubble_area)
			return
		for(var/atom/movable/thing as anything in tile)
			if(thing.loc != tile || QDELETED(thing))
				continue
			if(ismob(thing) || (length(thing.contents) && length(thing.get_all_contents_type(/mob))))
				return
			if(istype(thing, /obj/docking_port/stationary) && !length(thing.contents) && existing_ports?[thing.UID()] == tile)
				continue
			if(!isitem(thing) && !istype(thing, /obj/structure/closet))
				if(thing.simulated)
					return
				continue
			if(thing.inertia_moving || thing.throwing || SSovermap.relay_drifter_captures[thing])
				return
			cargo[thing] = list(tile.x - center_x, tile.y - center_y)
	if(!length(cargo))
		qdel(src)
		return
	storage = new(null)
	for(var/atom/movable/thing as anything in cargo)
		storage.offsets[thing] = cargo[thing]
		thing.forceMove(storage)
		if(thing.loc != storage)
			unpack_storage()
			return
	SSovermap.stored_bubbles += src
	sector.bubbles -= src
	release_space()
	bubble_z = null

/datum/overmap_bubble/proc/unpack_storage()
	storage.unpack(src)
	if(!length(storage.contents))
		QDEL_NULL(storage)

/datum/overmap_bubble/proc/restore_space()
	if(!SSovermap.spare_bubble_space)
		SSovermap.prepare_bubble_space()
		if(!SSovermap.spare_bubble_space)
			return FALSE
	var/datum/turf_reservation/space = SSovermap.spare_bubble_space
	SSovermap.spare_bubble_space = null
	SSovermap.stored_bubbles -= src
	fill_reservation(space)
	SSovermap.bubbles += src
	sector.bubbles += src
	last_occupied = world.time
	unpack_storage()
	return TRUE
