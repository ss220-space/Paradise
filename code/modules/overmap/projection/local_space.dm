/obj/overmap/entity/proc/update_terrain_view(elapsed)
	if(!local_space)
		QDEL_NULL(terrain_view)
		return

	if(shuttle && hull_z != shuttle.z && world.time >= next_hull_resync)
		next_hull_resync = world.time + OVERMAP_SLOW_TICK
		remap_hull()
	var/datum/terrain_mirror/mirror = terrain_view
	if(mirror?.local_space != local_space)
		QDEL_NULL(terrain_view)
		terrain_view = atmosphere ? new /datum/terrain_mirror/atmosphere(src, local_space) : new /datum/terrain_mirror(src, local_space)
		mirror = terrain_view
	mirror.update(elapsed)

/obj/overmap/entity/proc/station_approach_region()
	var/obj/overmap/entity/station = SSovermap.station_entity
	if(!sector || station?.sector != sector || station.dock_host?.planet_landing)
		return null
	return station.physical_space?.ensure_region()

/obj/overmap/entity/proc/in_station_approach_range()
	var/list/region = station_approach_region()
	if(!region)
		return FALSE
	var/x_pos = get_world_x()
	var/y_pos = get_world_y()
	var/left = region[1] - OVERMAP_STATION_APPROACH_MARGIN
	var/right = region[3] + OVERMAP_STATION_APPROACH_MARGIN
	var/bottom = region[2] - OVERMAP_STATION_APPROACH_MARGIN
	var/top = region[4] + OVERMAP_STATION_APPROACH_MARGIN
	if(x_pos >= left && x_pos <= right && y_pos >= bottom && y_pos <= top)
		return TRUE
	if(x_pos < left - hull_radius || x_pos > right + hull_radius || y_pos < bottom - hull_radius || y_pos > top + hull_radius)
		return FALSE
	var/facing = get_facing()
	var/cosine = cos(facing)
	var/sine = sin(facing)
	var/half_tile = (abs(cosine) + abs(sine)) / 2
	for(var/turf/edge as anything in hull_edge)
		var/dx = edge.x - hull_center_x
		var/dy = edge.y - hull_center_y
		var/x_edge = x_pos + dx * cosine + dy * sine
		var/y_edge = y_pos - dx * sine + dy * cosine
		if(x_edge >= left - half_tile && x_edge <= right + half_tile && y_edge >= bottom - half_tile && y_edge <= top + half_tile)
			return TRUE
	return FALSE

/obj/overmap/entity/proc/can_approach_station()
	return shuttle && !below_station && !atmosphere && !relay_capture && !docked_ship && !length(docked_guests) && !docking_approach?.aligning && in_free_flight() && in_station_approach_range()

/obj/overmap/entity/proc/leave_station_approach()
	if(!below_station || !in_free_flight() || programmed_mission || relay_capture || docked_ship || length(docked_guests) || docking_approach?.aligning)
		return "Сейчас нельзя отдалиться от станции."
	var/datum/overmap_bubble/space = local_space
	if(!space)
		return "Станция недоступна."
	var/list/center = space.to_bubble(get_world_x(), get_world_y())
	var/cosine = cos(get_facing())
	var/sine = sin(get_facing())
	for(var/turf/tile as anything in hull_turfs)
		var/dx = tile.x - hull_center_x
		var/dy = tile.y - hull_center_y
		var/projected_x = center[1] + dx * cosine + dy * sine
		var/projected_y = center[2] - dx * sine + dy * cosine
		var/x = FLOOR(projected_x + 0.5, 1)
		var/y = FLOOR(projected_y + 0.5, 1)
		for(var/column in x - 1 to x + 1)
			for(var/row in y - 1 to y + 1)
				var/turf/spot = locate(column, row, space.bubble_z)
				if(!spot || !overmap_tiles_overlap(projected_x - column, projected_y - row, cosine, sine))
					continue
				if(!isspaceturf(spot) || spot.is_blocked_turf() || space.hull_under(spot))
					return "Для выхода выведите весь корпус шаттла в свободный космос."
	QDEL_NULL(docking_approach)
	set_below_station(FALSE)
	remember_pose()
	return TRUE

/obj/overmap/entity/proc/set_below_station(enabled)
	if(below_station == enabled)
		return
	below_station = enabled
	if(enabled)
		local_space = SSovermap.station_entity.physical_space
		if(flight)
			flight.navigation_ignore_collisions = FALSE
	QDEL_NULL(terrain_view)
	flight?.navigation?.reset()
	radar_docks_until = 0
	radar_epoch++

/obj/overmap/entity/proc/keep_inside_local_space()
	if(atmosphere)
		return
	if(below_station)
		if(in_station_approach_range() && !is_jumping())
			return
		set_below_station(FALSE)
	var/static/next_retry = 0
	if(world.time > next_retry)
		next_retry = world.time + 5 SECONDS
		SSovermap.create_local_spaces()
	local_space = SSovermap.local_space_at(sector, get_world_x(), get_world_y()) || SSovermap.find_bubble(sector, get_world_x(), get_world_y(), restore_stored = FALSE)
	if(!local_space)
		QDEL_NULL(terrain_view)

/datum/controller/subsystem/overmap/proc/local_space_at(datum/overmap_sector/sector, world_x, world_y)

	var/datum/overmap_bubble/nearest
	var/nearest_distance
	for(var/datum/overmap_bubble/bubble as anything in bubbles)
		if(!bubble?.static_level)
			continue
		bubble.sync_host_region()
		if(bubble.sector != sector || !bubble.region)
			continue
		if(world_x >= bubble.region[1] && world_x <= bubble.region[3] && world_y >= bubble.region[2] && world_y <= bubble.region[4])
			return bubble

		var/gap_x = max(bubble.region[1] - world_x, world_x - bubble.region[3], 0)
		var/gap_y = max(bubble.region[2] - world_y, world_y - bubble.region[4], 0)
		var/gap = gap_x * gap_x + gap_y * gap_y
		if(isnull(nearest_distance) || gap < nearest_distance)
			nearest_distance = gap
			nearest = bubble
	if(nearest)
		return nearest
	for(var/datum/overmap_bubble/bubble as anything in bubbles)
		if(bubble?.sector == sector && bubble.covers(bubble.to_bubble(world_x, world_y), 0))
			return bubble

/datum/controller/subsystem/overmap/proc/create_local_spaces()

	ensure_host_space(station_entity)
	for(var/obj/overmap/entity/host as anything in dock_hosts)
		if(!QDELETED(host))
			ensure_host_space(host)

/obj/overmap/entity/proc/host_content_bounds(z_level)

	var/obj/overmap/entity/feature/ruin/ruin = src
	var/datum/overmap_space_region/space_region = istype(ruin) ? ruin.landing_region : null
	if(istype(space_region) && space_region.space_z == z_level)
		return list(space_region.space_origin_x + space_region.pad, space_region.space_origin_y + space_region.pad, space_region.space_origin_x + space_region.pad + space_region.size - 1, space_region.space_origin_y + space_region.pad + space_region.size - 1)
	var/min_x
	var/min_y
	var/max_x
	var/max_y
	for(var/area/place as anything in dock_host?.host_areas())
		for(var/turf/spot as anything in place.get_turfs_by_zlevel(z_level))
			if(isnull(min_x) || spot.x < min_x)
				min_x = spot.x
			if(isnull(min_y) || spot.y < min_y)
				min_y = spot.y
			if(isnull(max_x) || spot.x > max_x)
				max_x = spot.x
			if(isnull(max_y) || spot.y > max_y)
				max_y = spot.y
	if(istype(src, /obj/overmap/entity/taipan_site))
		for(var/turf/simulated/rock in block(locate(1 + TRANSITIONEDGE, 1 + TRANSITIONEDGE, z_level), locate(world.maxx - TRANSITIONEDGE, world.maxy - TRANSITIONEDGE, z_level)))
			if(!ismineralturf(rock) && !istype(rock, /turf/simulated/floor/plating/asteroid))
				continue
			min_x = isnull(min_x) ? rock.x : min(min_x, rock.x)
			max_x = isnull(max_x) ? rock.x : max(max_x, rock.x)
			min_y = isnull(min_y) ? rock.y : min(min_y, rock.y)
			max_y = isnull(max_y) ? rock.y : max(max_y, rock.y)
	if(isnull(min_x))

		return list(1 + TRANSITIONEDGE, 1 + TRANSITIONEDGE, world.maxx - TRANSITIONEDGE, world.maxy - TRANSITIONEDGE)
	return list(min_x, min_y, max_x, max_y)

/obj/overmap/entity/proc/region_from_rect(list/rect)
	if(!rect)
		return null
	var/center_x = (rect[1] + rect[3]) / 2
	var/center_y = (rect[2] + rect[4]) / 2
	var/world_x = get_world_x()
	var/world_y = get_world_y()
	return list(world_x - center_x + rect[1], world_y - center_y + rect[2], world_x - center_x + rect[3], world_y - center_y + rect[4])

/datum/controller/subsystem/overmap/proc/ensure_host_space(obj/overmap/entity/token)
	RETURN_TYPE(/datum/overmap_bubble)
	if(istype(token, /obj/overmap/entity/virtual_structure))
		return null

	if(!token?.dock_host || !token.project_terrain || token.dock_host.planet_landing)
		return null

	if(istype(token, /obj/overmap/entity/shuttle) || istype(token, /obj/overmap/entity/pod) || token.shuttle)
		return null
	if(token.physical_space && !QDELETED(token.physical_space))
		return token.physical_space

	var/z_level = token.dock_host.pick_landing_z()
	if(!z_level)
		return null

	var/list/rect = token.host_content_bounds(z_level)
	var/list/new_region = token.region_from_rect(rect)
	for(var/datum/overmap_bubble/other as anything in bubbles)
		if(QDELETED(other) || !other.static_level || other.host == token || other.sector != token.sector)
			continue
		other.sync_host_region()
		if(other.region && new_region && regions_overlap(other.region, new_region))
			return null
	var/datum/overmap_bubble/space = new(token.sector, token.get_world_x(), token.get_world_y(), 0, 0)
	space.host = token
	space.fill_level(z_level)
	if(rect)
		space.bounds = rect
		space.center_x = (rect[1] + rect[3]) / 2
		space.center_y = (rect[2] + rect[4]) / 2
	space.region = null
	space.region_z = null
	space.ensure_region()

	token.physical_space = space
	return space

/obj/overmap/entity/proc/record_undock_origin(obj/docking_port/stationary/pad, by_route)
	map_hull()

	if(docked_ship)
		undock_ship()
	undock_host = SSovermap.resolve_nest_host(shuttle, pad) || docked_to
	if(istype(undock_host, /obj/overmap/entity/service_site))
		undock_origin = null
		undock_zone = null
		undock_host = null
		return
	if(undock_host?.dock_host?.planet_landing)
		undock_zone = null
		undock_origin = list(hull_z, hull_center_x, hull_center_y, shuttle.overmap_origin()[2], FALSE)
		return
	undock_zone = SSovermap.station_docking_zone
	if(undock_zone?.accepts_pad(pad) && !by_route)
		undock_host = SSovermap.station_entity
		undock_origin = list(hull_z, hull_center_x, hull_center_y, shuttle.overmap_origin()[2], FALSE)
		return
	undock_zone = null

	var/datum/overmap_bubble/frame = undock_host?.physical_space
	if(!frame)
		frame = SSovermap.bubble_for_turf(get_turf(shuttle))
		undock_host = frame?.host
	if(!frame || frame.bubble_z != hull_z)
		undock_origin = null
		return
	undock_origin = list(hull_z, hull_center_x, hull_center_y, shuttle.overmap_origin()[2], by_route)

/obj/overmap/entity/proc/place_at_undock_origin()
	var/list/origin = undock_origin

	undock_origin = null
	if(!length(origin))
		return
	if(undock_host?.dock_host?.planet_landing)
		flight?.set_facing(dir2angle(origin[4]) - dir2angle(shuttle.overmap_origin()[2]))
		enter_atmosphere(undock_host, origin[1], origin[2], origin[3], TRUE)
		undock_host = null
		return
	if(!QDELETED(undock_zone))
		undock_zone.place_departure(src)
		undock_zone = null
		undock_host = null
		return
	var/datum/overmap_bubble/origin_space = undock_host?.physical_space
	if(!origin_space)
		var/turf/departure = locate(round(origin[2]), round(origin[3]), origin[1])
		origin_space = SSovermap.static_bubble_at(departure, sector)
		if(!origin_space)
			SSovermap.create_local_spaces()
			origin_space = SSovermap.static_bubble_at(departure, sector)
	if(!origin_space)
		return

	if(!origin_space.sector)
		origin_space.set_sector(sector)
	else if(origin_space.sector != sector)
		return
	var/list/spot = origin_space.to_world(origin[2], origin[3])
	flight?.set_autopilot(FALSE, manual = FALSE)
	flight?.set_facing(dir2angle(origin[4]) - dir2angle(shuttle.overmap_origin()[2]))
	speed[1] = 0
	speed[2] = 0
	set_world_position(spot[1], spot[2])
	local_space = origin_space
	if(origin[5] && origin_space.host == SSovermap.station_entity && in_station_approach_range())
		set_below_station(TRUE)
	undock_origin = null
	undock_host = null

/obj/overmap/entity/proc/radar_terrain(reach = OVERMAP_RADAR_TERRAIN_RANGE)
	if(!local_space)
		return null
	var/list/origin = radar_world_origin()
	var/list/spot = local_space.to_bubble(origin[1], origin[2])
	var/list/walls = list()
	var/list/frames = list()
	var/list/floors = list()
	var/first_x = max(round((spot[1] - reach) / OVERMAP_RADAR_CHUNK), 0)
	var/last_x = round(min(spot[1] + reach, world.maxx) / OVERMAP_RADAR_CHUNK)
	var/first_y = max(round((spot[2] - reach) / OVERMAP_RADAR_CHUNK), 0)
	var/last_y = round(min(spot[2] + reach, world.maxy) / OVERMAP_RADAR_CHUNK)
	var/list/anchor = local_space.to_world(0, 0)
	var/key = "[local_space.UID()]:[first_x]:[last_x]:[first_y]:[last_y]:[anchor[1]]:[anchor[2]]"
	if(radar_cache.terrain_cache && radar_cache.terrain_key == key && world.time < radar_cache.terrain_until)
		return radar_cache.terrain_cache
	var/list/chunks = list()
	var/unchanged = radar_cache.terrain_cache && radar_cache.terrain_key == key
	for(var/chunk_x in first_x to last_x)
		for(var/chunk_y in first_y to last_y)
			var/list/chunk = local_space.radar_chunk(chunk_x, chunk_y)
			chunks += list(chunk)
			if(length(chunks) > length(radar_cache.terrain_chunks) || radar_cache.terrain_chunks[length(chunks)] != chunk)
				unchanged = FALSE
	radar_cache.terrain_key = key
	radar_cache.terrain_until = world.time + 1 SECONDS
	var/list/docks = radar_station_docks()
	var/dock_key = jointext(docks, ",")
	if(unchanged && length(chunks) == length(radar_cache.terrain_chunks) && dock_key == radar_cache.terrain_docks)
		return radar_cache.terrain_cache
	radar_cache.terrain_chunks = chunks
	radar_cache.terrain_docks = dock_key
	for(var/list/chunk as anything in chunks)
		walls += chunk[OVERMAP_RADAR_WALL]
		frames += chunk[OVERMAP_RADAR_FRAME]
		floors += chunk[OVERMAP_RADAR_FLOOR]
	var/revision = "[UID()]:[++radar_cache.terrain_revision]"
	radar_cache.terrain_cache = list("revision" = revision, "x" = anchor[1], "y" = anchor[2], "walls" = walls, "frames" = frames, "floors" = floors, "docks" = docks)
	return radar_cache.terrain_cache
