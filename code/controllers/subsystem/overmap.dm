SUBSYSTEM_DEF(overmap)
	name = "Overmap"
	wait = OVERMAP_FLIGHT_TICK
	ss_flags = SS_KEEP_TIMING
	runlevels = RUNLEVEL_SETUP|RUNLEVEL_GAME|RUNLEVEL_POSTGAME
	dependencies = list(
		/datum/controller/subsystem/mapping,
		/datum/controller/subsystem/atoms,
		/datum/controller/subsystem/shuttle,
	)

	var/list/datum/overmap_sector_message/comms_messages = list()
	var/list/datum/overmap_sector/sectors = list()

	var/list/datum/overmap_sector/sector_order = list()

	var/galaxy_revision = 0
	var/galaxy_snapshot_tick = -1
	var/galaxy_snapshot_revision = -1
	var/list/galaxy_snapshot
	var/list/galaxy_positions
	var/list/galaxy_layout
	var/list/galaxy_systems = list()

	var/datum/overmap_sector/local_sector
	var/datum/overmap_sector/station_sector
	var/datum/overmap_sector/service_sector
	var/datum/overmap_sector/wilderness_sector
	var/obj/overmap/entity/station_entity
	var/obj/overmap/entity/taipan_site/taipan_entity
	var/obj/overmap/planet/lavaland_planet
	var/obj/overmap/entity/planet_station/lavaland_entity
	var/list/obj/overmap/entity/service_site/service_sites = list()
	var/list/obj/overmap/entity/service_site/service_sites_by_area = list()
	var/list/obj/overmap/entity/vessels = list()
	var/list/obj/overmap/entity/shuttle_vessels = list()
	var/list/obj/overmap/entity/pod_vessels = list()
	var/list/obj/overmap/feature/hazard/hazards = list()
	var/list/ruin_space_zs = list()
	var/list/ruin_lighting_turfs = list()
	var/scatter_revision = 0
	var/list/datum/overmap_space_region/pooled_medium_cells = list()
	var/list/datum/overmap_space_region/pooled_large_cells = list()
	var/list/datum/component/overmap_flight/flights = list()
	var/list/client/drifting_viewers = list()

	var/list/client_eyes = list()
	var/list/viewports_by_frame = list()
	var/list/visual_eyes = list()
	var/list/datum/overmap_bubble/bubbles = list()
	var/list/datum/overmap_bubble/stored_bubbles = list()
	var/list/obj/overmap/entity/flying_vessels = list()
	var/list/obj/overmap/entity/flight_reservations = list()
	var/datum/turf_reservation/spare_bubble_space
	var/mirroring_explosion = FALSE
	var/preparing_bubble_space = FALSE
	var/list/datum/overmap_bubble/bubbles_by_reservation = list()
	var/list/static_bubbles_by_z = list()
	var/list/obj/overmap/entity/dock_hosts = list()
	var/list/obj/docking_port/mobile/area_shuttles = list()
	var/area_shuttle_cache_ready = FALSE
	var/last_fire_time = 0
	var/list/relay_drifter_positions = list()
	var/list/relay_drifter_captures = list()
	var/slow_elapsed = 0
	var/list/faction_comms_keys = list()
	var/observation_comms_key
	var/obj/overmap/entity/virtual_structure/observation_post/observation_post
	var/list/factions = list()
	var/list/faction_options = list("neutral" = "Нейтральные", "unknown" = "Неизвестные / без транспондера")
	var/list/faction_iff_keys = list()
	var/list/iff_factions = list()
	var/list/used_comms_keys = list()
	var/list/admin_shuttle_spawns = list()
	var/list/obj/item/overmap_hull_grip/hull_grips = list()
	var/obj/overmap/entity/station_docking_zone/station_docking_zone
	var/list/proxy_hud_tiles = list()
	var/list/proxy_hud_views = list()
	var/list/radar_vessels = list()
	var/radar_frame_time = 0
	var/list/obj/overmap/entity/pod/flying_pods = list()
	var/weapon_targets_until = 0
	var/list/weapon_targets = list()
	var/list/weapons_by_vessel = list()
	var/weapon_index_until = 0
	var/collision_revision = 0
	var/datum/overmap_spatial_index/flight_index = new
	var/list/projectile_poses = list()
	var/projectile_snapshot_tick = -1
	var/list/projectile_snapshots = list()
	var/list/datum/overmap_projectile/sector_projectiles = list()
	var/datum/overmap_ai_controller/ai_controller

/datum/controller/subsystem/overmap/Initialize()
	station_sector = new /datum/overmap_sector/station
	local_sector = station_sector
	sectors[station_sector.id] = station_sector
	sector_order |= station_sector
	service_sector = create_typed_sector(/datum/overmap_sector/service)
	spawn_wilderness()
	initialize_galaxy_layout(FALSE)
	seed_reserved_space()
	apply_overmap_map_config()
	spawn_lavaland()
	spawn_station()
	spawn_galaxy_relays()
	spawn_taipan()
	spawn_service_sites()
	register_roundstart_shuttles()
	register_roundstart_pods()
	stamp_pad_hosts()
	relink_hardware()
	ensure_station_transponder()
	spawn_overmap_ruins(sector_order)
	station_sector.populate(galaxy_systems[station_sector.id]?["generation"])
	for(var/datum/overmap_sector/sector as anything in shuffle(sector_order - station_sector))
		sector.populate(galaxy_systems[sector.id]?["generation"])
		CHECK_TICK
	register_roundstart_pods()
	create_local_spaces()
	create_station_docking_zone()
	clear_scatter_for_host(taipan_entity)
	spawn_observation_post()
	start_programmed_roundstart_routes()
	snap_roundstart_docks()
	seed_shuttle_helm_waypoints()
	refresh_ruin_space_lighting()
	RegisterSignal(SSdcs, COMSIG_GLOB_EXPLOSION, PROC_REF(mirror_explosion))
	print_roundstart_comms_keys()
	addtimer(CALLBACK(src, PROC_REF(log_memory_sample)), 1 MINUTES, TIMER_LOOP|TIMER_DELETE_ME)
	last_fire_time = world.time
	return SS_INIT_SUCCESS

/datum/controller/subsystem/overmap/proc/log_memory_sample()
	if(!CONFIG_GET(flag/log_game))
		return
	var/fog_views = 0
	var/fog_images = 0
	for(var/client/viewer, views in GLOB.fog_attached_views)
		var/list/frames = views
		fog_views += length(frames)
		for(var/frame, entry in frames)
			var/datum/fog_view/view = entry
			fog_images += length(view?.tiles)
	var/radar_windows = 0
	var/queued_messages = 0
	var/scatter_chunks = 0
	for(var/obj/overmap/feature/hazard/hazard as anything in hazards)
		scatter_chunks += length(hazard.scatter_radar_chunks)
	for(var/obj/overmap/entity/vessel as anything in radar_vessels)
		radar_windows += length(vessel.radar_uis)
		for(var/datum/tgui/ui as anything in vessel.radar_uis)
			queued_messages += length(ui.window?.message_queue)
	var/list/sample = list(
		"rss_mib" = SSserver_maint.memory,
		"virtual_mib" = SSserver_maint.virtual_memory,
		"clients" = length(GLOB.clients),
		"z_levels" = world.maxz,
		"reservations" = length(SSmapping.turf_reservations),
		"vessels" = length(vessels),
		"projectiles" = length(sector_projectiles),
		"bubbles" = length(bubbles),
		"stored_bubbles" = length(stored_bubbles),
		"scatter_chunks" = scatter_chunks,
		"registered_uids" = RUSTLIB_CALL(get_uuid_counter_value),
		"fog_views" = fog_views,
		"fog_images" = fog_images,
		"radar_windows" = radar_windows,
		"radar_queued_messages" = queued_messages,
		"gc_check_queue" = length(SSgarbage.queues[GC_QUEUE_CHECK]),
		"hard_deletes" = SSgarbage.totaldels,
	)
	log_game("Overmap memory [json_encode(sample)]")

/datum/controller/subsystem/overmap/proc/refresh_ruin_space_lighting()
	if(!SSlighting?.initialized)
		return
	var/list/pending = ruin_lighting_turfs
	ruin_lighting_turfs = list()
	for(var/turf/spot as anything in pending)
		for(var/atom/movable/source as anything in spot)
			if(!source.light && source.light_system == COMPLEX_LIGHT && source.light_on && source.light_range && source.light_power)
				source.update_light()
			if(source.light)
				source.light.force_update()
		if(!spot.space_lit)
			var/atom/movable/lighting_object/object = spot.lighting_object
			if(object)
				if(!object.needs_update)
					object.needs_update = TRUE
					SSlighting.objects_queue += object
			else
				new /atom/movable/lighting_object(null, spot)
		CHECK_TICK

/datum/controller/subsystem/overmap/fire(resumed)
	var/elapsed = world.time - last_fire_time
	last_fire_time = world.time
	if(elapsed <= 0)
		return
	slow_elapsed += elapsed
	if(slow_elapsed >= OVERMAP_SLOW_TICK)
		process_slow_tick(slow_elapsed)
		slow_elapsed = 0
	projectile_poses = list()
	for(var/obj/overmap/entity/vessel as anything in flying_vessels)
		if(!QDELETED(vessel) && !vessel.atmosphere)
			projectile_poses[vessel] = list(vessel.get_world_x(), vessel.get_world_y(), vessel.get_facing(), vessel.sector)
	ai_controller?.process_tick()
	for(var/datum/component/overmap_flight/flight as anything in flights)
		if(QDELETED(flight))
			continue
		flight.process_tick(elapsed)
	process_hyperrelay_portals(elapsed)
	process_flight_views(elapsed)
	if(length(sector_projectiles))
		flight_index.rebuild(flying_vessels)
		process_sector_projectiles(elapsed)
		if(length(sector_projectiles))
			draw_sector_projectiles(elapsed)
	push_radars()

/datum/controller/subsystem/overmap/proc/process_slow_tick(elapsed)
	for(var/obj/overmap/entity/vessel as anything in vessels)
		if(QDELETED(vessel))
			continue
		if(vessel.identity_distress)
			vessel.process_transponder_fx()
		vessel.process_sensors()
		vessel.programmed_mission?.process_mission()
	for(var/obj/overmap/feature/hazard/hazard as anything in hazards)
		if(QDELETED(hazard))
			continue
		hazard.process_tick(elapsed)
	expire_bubbles()

/datum/controller/subsystem/overmap/proc/create_typed_sector(sector_type)
	var/datum/overmap_sector/sector = new sector_type
	if(sectors[sector.id])
		qdel(sector)
		return sectors[sector.id]
	sectors[sector.id] = sector
	sector_order |= sector
	bump_galaxy()
	return sector

/datum/controller/subsystem/overmap/proc/spawn_station()
	if(!local_sector)
		return
	var/datum/map/settings = SSmapping.map_datum
	if(settings.overmap_station_is_planetary() && spawn_planetary_station(settings))
		return
	var/turf/spawn_turf
	if(settings.overmap_station_position)
		spawn_turf = configured_station_turf(settings.overmap_station_position)
	var/turf/dock = lavaland_entity?.get_overmap_turf()
	if(!spawn_turf && lavaland_entity?.sector == local_sector && dock)
		spawn_turf = local_sector.get_turf_near(dock, OVERMAP_STATION_MIN_SEPARATION, OVERMAP_STATION_MAX_SEPARATION, lavaland_planet)
	if(!spawn_turf)
		spawn_turf = local_sector.get_random_open_turf()
	station_entity = new /obj/overmap/entity/station(spawn_turf)
	station_entity.status = OVERMAP_STATUS_OVERMAP
	station_entity.apply_overmap_identity(station_name(), COLOR_WHITE, "station", FALSE, settings.overmap_station_broadcasting, null, TRUE)
	local_sector.add_object(station_entity, spawn_turf)

/datum/controller/subsystem/overmap/proc/lavaland_enabled()
	if(CONFIG_GET(flag/disable_lavaland))
		return FALSE
	if(SSmapping?.map_datum?.disables & DISABLE_LAVALAND)
		return FALSE
	return length(levels_by_trait(ORE_LEVEL)) > 0

/datum/controller/subsystem/overmap/proc/spawn_lavaland()
	if(!local_sector || !lavaland_enabled())
		return
	var/datum/overmap_sector/target_sector = configured_map_sector(SSmapping.map_datum.overmap_lavaland_sector_id, local_sector, "Lavaland")
	var/turf/origin = target_sector.get_centered_footprint_origin(OVERMAP_LAVALAND_FOOTPRINT)
	if(!origin)
		log_world("Overmap: failed to place Lavaland at sector center.")
		return
	lavaland_planet = new /obj/overmap/planet/lavaland(origin)
	target_sector.add_object(lavaland_planet, origin)
	var/list/footprint = lavaland_planet.footprint_turfs()
	if(!length(footprint))
		footprint = list(origin)
	var/turf/outpost_turf = pick(footprint)
	lavaland_entity = new /obj/overmap/entity/planet_station/lavaland(outpost_turf)
	lavaland_entity.planet = lavaland_planet
	lavaland_planet.outpost = lavaland_entity
	lavaland_entity.name = "Лаваленд"
	lavaland_entity.movable = FALSE
	lavaland_entity.halted = TRUE
	target_sector.add_object(lavaland_entity, outpost_turf)

/datum/controller/subsystem/overmap/proc/rebuild_area_shuttle_cache()
	area_shuttles = list()
	for(var/obj/docking_port/mobile/shuttle as anything in SSshuttle.mobile)
		for(var/area/place as anything in shuttle.shuttle_areas)
			area_shuttles[place] = shuttle
	area_shuttle_cache_ready = TRUE

/datum/controller/subsystem/overmap/proc/get_shuttle_at(atom/source)
	var/area/here = get_area(source)
	if(!here)
		return null
	if(!area_shuttle_cache_ready)
		rebuild_area_shuttle_cache()
	return area_shuttles[here]

/datum/controller/subsystem/overmap/proc/overmap_world_ready()
	return !!local_sector

/datum/controller/subsystem/overmap/proc/ensure_shuttle_overmap_placement(obj/overmap/entity/vessel)
	if(QDELETED(vessel) || vessel.is_jumping() || !overmap_world_ready())
		return
	if(vessel.docked_to && !vessel.sector)
		vessel.docked_to.sector?.add_object(vessel)
		return
	if(isturf(vessel.loc) && vessel.sector)
		return
	if(vessel.docked_to)
		return
	attach_shuttle_to_resolved_host(vessel)

/datum/controller/subsystem/overmap/proc/get_or_register_shuttle(obj/docking_port/mobile/shuttle)
	if(!shuttle)
		return null
	var/obj/overmap/entity/existing = shuttle_vessels[shuttle]
	if(existing && !QDELETED(existing))
		ensure_shuttle_overmap_placement(existing)
		return existing
	if(!overmap_world_ready())
		return null
	var/obj/overmap/entity/shuttle/vessel = new /obj/overmap/entity/shuttle
	vessel.name = shuttle.name || "Shuttle"
	vessel.shuttle = shuttle
	shuttle_vessels[shuttle] = vessel
	var/datum/overmap_shuttle_profile/profile = GLOB.overmap_shuttle_profiles[shuttle.id]
	if(profile)
		profile.apply_to(vessel)
	else
		vessel.apply_overmap_identity(shuttle.name, COLOR_WHITE, "shuttle_c", FALSE, TRUE, null, FALSE)
	vessel.last_dock_id = shuttle.getDockedId()
	vessel.selected_dock_id = vessel.last_dock_id
	area_shuttle_cache_ready = FALSE
	vessel.bind_shuttle_signals()
	attach_shuttle_to_resolved_host(vessel)
	vessel.setup_programmed_defaults()
	var/list/mapped = vessel.mapped_ship_identity()
	if(mapped["name"])
		vessel.assign_ship_name(mapped["faction"])
	notify_vessel_registered(vessel)
	return vessel

/datum/controller/subsystem/overmap/proc/register_roundstart_pods()
	for(var/obj/spacepod/craft as anything in GLOB.spacepods_list)
		if(QDELETED(craft))
			continue
		var/obj/overmap/entity/pod/vessel = pod_vessels[craft]
		if(QDELETED(vessel))
			get_or_register_pod(craft)
		else
			attach_pod_to_host(vessel)

/datum/controller/subsystem/overmap/proc/get_or_register_pod(obj/spacepod/craft)
	if(!craft)
		return null
	var/obj/overmap/entity/pod/existing = pod_vessels[craft]
	if(existing && !QDELETED(existing))
		return existing
	var/obj/overmap/entity/pod/vessel = new /obj/overmap/entity/pod
	vessel.pod = craft
	vessel.name = craft.name || "spacepod"
	craft.overmap_vessel = vessel
	craft.anchored = TRUE
	pod_vessels[craft] = vessel
	var/list/pod_iff
	var/pod_broadcast = TRUE
	if(istype(craft, /obj/spacepod/syndi))
		pod_iff = list(OVERMAP_IFF_SYNDICATE)
		pod_broadcast = FALSE
	vessel.apply_overmap_identity(craft.name || "Пода", COLOR_WHITE, "pod", FALSE, pod_broadcast, pod_iff, FALSE)
	craft.ensure_overmap_gear()
	attach_pod_to_host(vessel)
	notify_vessel_registered(vessel)
	return vessel

/datum/controller/subsystem/overmap/proc/resolve_pod_host(obj/spacepod/craft)
	if(!craft)
		return null
	var/obj/docking_port/mobile/shuttle = get_shuttle_at(craft)
	if(shuttle)
		return get_or_register_shuttle(shuttle)
	var/obj/overmap/entity/service_site/site = get_service_site(craft)
	if(site)
		return site
	var/turf/spot = get_turf(craft)
	if(!spot)
		return null
	var/datum/overmap_space_region/region = get_space_region(spot)
	if(region?.token)
		return region.token
	if(is_station_level(spot.z))
		return station_entity
	if(is_mining_level(spot.z))
		return lavaland_entity
	return null

/datum/controller/subsystem/overmap/proc/attach_pod_to_host(obj/overmap/entity/pod/vessel)
	if(!vessel?.pod)
		return
	if(vessel.overmap_pod?.is_in_own_pocket())
		return
	var/obj/overmap/entity/host = resolve_pod_host(vessel.pod)
	if(!host || host == vessel)
		vessel.docked_to = null
		vessel.sector?.remove_object(vessel)
		vessel.moveToNullspace()
		vessel.status = OVERMAP_STATUS_DOCKED
		return
	vessel.nest_inside(host)

/datum/controller/subsystem/overmap/proc/register_roundstart_shuttles()
	for(var/obj/docking_port/mobile/shuttle as anything in SSshuttle.mobile)
		if(QDELETED(shuttle) || !shuttle.id)
			continue
		get_or_register_shuttle(shuttle)

/datum/controller/subsystem/overmap/proc/get_host_by_key(host_key)
	if(!host_key)
		return null
	switch(host_key)
		if(OVERMAP_HOST_STATION)
			return station_entity
		if(OVERMAP_HOST_LAVALAND)
			return lavaland_entity
		if(OVERMAP_HOST_TAIPAN)
			return taipan_entity
	return service_sites[host_key]

/datum/controller/subsystem/overmap/proc/sector_for_turf(turf/spot)
	if(!spot)
		return null
	for(var/sector_id, candidate_entry in sectors)
		var/datum/overmap_sector/candidate = candidate_entry
		if(candidate?.contains_turf(spot))
			return candidate
	return null

/datum/controller/subsystem/overmap/proc/stamp_pad_hosts()
	if(!SSshuttle)
		return
	for(var/obj/docking_port/stationary/pad as anything in SSshuttle.stationary)
		host_for_pad(pad)

/datum/controller/subsystem/overmap/proc/host_for_pad(obj/docking_port/stationary/pad, obj/docking_port/mobile/shuttle)
	if(!pad || istype(pad, /obj/docking_port/stationary/transit))
		return null
	if(pad.overmap_host_uid)
		var/obj/overmap/entity/bound = locateUID(pad.overmap_host_uid)
		if(istype(bound))
			return bound
	var/host_key = GLOB.overmap_dock_hosts[pad.id]
	if(!host_key && is_station_level(pad.z))
		host_key = OVERMAP_HOST_STATION
	else if(!host_key && is_mining_level(pad.z))
		host_key = OVERMAP_HOST_LAVALAND
	else if(!host_key && is_taipan(pad.z))
		host_key = OVERMAP_HOST_TAIPAN
	if(!host_key)
		var/obj/overmap/entity/site = get_ruin_host(pad) || get_service_site(pad)
		if(site)
			pad.overmap_host_uid = site.UID()
			return site
	if(!host_key && shuttle && is_admin_level(pad.z))
		host_key = GLOB.overmap_shuttle_admin_hosts[shuttle.id]
	var/obj/overmap/entity/host = get_host_by_key(host_key)
	if(host)
		pad.overmap_host_uid = host.UID()
	return host

/datum/controller/subsystem/overmap/proc/resolve_nest_host(obj/docking_port/mobile/shuttle, obj/docking_port/stationary/pad)
	RETURN_TYPE(/obj/overmap/entity)
	if(!pad)
		pad = shuttle?.get_docked()
	if(pad && !istype(pad, /obj/docking_port/stationary/transit))
		var/obj/overmap/entity/host = host_for_pad(pad, shuttle)
		if(host)
			return host
	var/turf/spot = get_turf(shuttle)
	if(!shuttle || !spot)
		return null
	if(is_admin_level(spot.z))
		return get_host_by_key(GLOB.overmap_shuttle_admin_hosts[shuttle.id])
	var/datum/overmap_space_region/region = get_space_region(spot)
	if(region?.token)
		return region.token
	if(is_station_level(spot.z))
		return station_entity
	if(is_mining_level(spot.z))
		return lavaland_entity
	if(is_taipan(spot.z))
		return taipan_entity
	return get_service_site(shuttle)

/datum/controller/subsystem/overmap/proc/start_programmed_roundstart_routes()
	for(var/shuttle_id, profile_entry in GLOB.overmap_programmed_profiles)
		var/datum/overmap_programmed_profile/profile = profile_entry
		if(!profile?.autostart_dock_id)
			continue
		var/obj/docking_port/mobile/shuttle = SSshuttle.getShuttle(shuttle_id)
		if(!shuttle)
			continue
		if(shuttle.getDockedId() == profile.autostart_dock_id)
			continue
		var/obj/overmap/entity/vessel = shuttle_vessels[shuttle]
		if(!vessel?.programmed)
			continue
		if(vessel.start_programmed_route(profile.autostart_dock_id, profile.autostart_skip_windup) == TRUE)
			vessel.programmed_mission?.process_mission()

/datum/controller/subsystem/overmap/proc/attach_shuttle_to_resolved_host(obj/overmap/entity/vessel)
	if(!vessel?.shuttle)
		return
	var/obj/overmap/entity/host = resolve_nest_host(vessel.shuttle)
	if(!host || host == vessel)
		if(local_sector && !vessel.loc)
			var/turf/fallback = local_sector.get_random_open_turf()
			local_sector.add_object(vessel, fallback)
			vessel.status = OVERMAP_STATUS_OVERMAP
		return
	vessel.nest_inside(host)

/datum/controller/subsystem/overmap/proc/spawn_wilderness()
	if(sectors[OVERMAP_SECTOR_ID_WILDERNESS_A])
		return
	wilderness_sector = create_typed_sector(/datum/overmap_sector/wilderness/alpha)
	if(!wilderness_sector)
		log_world("Overmap: failed to create wilderness sector.")
		return

/datum/controller/subsystem/overmap/proc/register_service_site(obj/overmap/entity/service_site/site)
	if(!site?.site_id)
		return
	service_sites[site.site_id] = site
	if(site.area_root)
		service_sites_by_area[site.area_root] = site

/datum/controller/subsystem/overmap/proc/unregister_service_site(obj/overmap/entity/service_site/site)
	if(!site)
		return
	if(service_sites[site.site_id] == site)
		service_sites -= site.site_id
	if(site.area_root && service_sites_by_area[site.area_root] == site)
		service_sites_by_area -= site.area_root

/datum/controller/subsystem/overmap/proc/get_service_site(atom/source)
	var/area/here = isarea(source) ? source : get_area(source)
	if(!here)
		return null
	var/obj/overmap/entity/service_site/best
	var/best_len = 0
	for(var/area_type in service_sites_by_area)
		if(!istype(here, area_type))
			continue
		var/type_len = length("[area_type]")
		if(type_len > best_len)
			best_len = type_len
			best = service_sites_by_area[area_type]
	return best

/datum/controller/subsystem/overmap/proc/resolve_vessel(atom/source)
	RETURN_TYPE(/obj/overmap/entity)
	if(SSshuttle.is_loading_ship_template(source))
		return null
	var/atom/cursor = source
	while(cursor && !isturf(cursor) && !isarea(cursor))
		if(isspacepod(cursor))
			return get_or_register_pod(cursor)
		cursor = cursor.loc
	var/obj/docking_port/mobile/shuttle = get_shuttle_at(source)
	if(shuttle)
		return get_or_register_shuttle(shuttle)
	var/obj/overmap/entity/ruin_token = get_ruin_host(source)
	if(ruin_token)
		return ruin_token
	var/obj/overmap/entity/service_site/site = get_service_site(source)
	if(site)
		return site
	if(is_station_level(source.z))
		return station_entity
	if(is_mining_level(source.z))
		return lavaland_entity
	if(is_taipan(source.z))
		return taipan_entity
	return null

/datum/controller/subsystem/overmap/proc/relink_hardware()
	for(var/obj/machinery/ship_engine/engine as anything in GLOB.ship_engines)
		if(!QDELETED(engine) && !engine.vessel)
			engine.link_vessel()
	for(var/obj/machinery/computer/ship_console/helm as anything in GLOB.ship_consoles)
		if(!QDELETED(helm) && !helm.vessel)
			helm.link_vessel()
	for(var/obj/machinery/transponder/transponder as anything in GLOB.transponders)
		if(!QDELETED(transponder) && !transponder.vessel)
			transponder.link_vessel()
	for(var/obj/machinery/computer/sensors/sensor as anything in GLOB.sensor_computers)
		if(!QDELETED(sensor) && !sensor.vessel)
			sensor.link_vessel()
	for(var/obj/machinery/sensor_array/array as anything in GLOB.sensor_arrays)
		if(!QDELETED(array) && !array.vessel)
			array.link_vessel()
	for(var/obj/machinery/computer/navmap/monitor as anything in GLOB.navmap_computers)
		if(!QDELETED(monitor) && !monitor.vessel)
			monitor.link_vessel()
	for(var/obj/machinery/overmap_intercom/panel as anything in GLOB.overmap_intercoms)
		if(!QDELETED(panel) && !panel.vessel)
			panel.link_vessel()
	for(var/obj/machinery/computer/shuttle/console as anything in GLOB.overmap_request_consoles)
		if(!QDELETED(console))
			console.bind_overmap_notices()

/datum/controller/subsystem/overmap/proc/notify_vessel_registered(obj/overmap/entity/vessel)
	if(!initialized || QDELETED(vessel))
		return
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_OVERMAP_VESSEL_REGISTERED, vessel)
	relink_hardware()

/datum/controller/subsystem/overmap/proc/ensure_station_transponder()
	for(var/obj/machinery/transponder/existing as anything in GLOB.transponders)
		if(QDELETED(existing) || existing.vessel != station_entity)
			continue
		return
	for(var/obj/machinery/computer/ship_console/helm as anything in GLOB.ship_consoles)
		if(QDELETED(helm) || istype(helm, /obj/machinery/computer/helm/pod) || isspacepod(helm.loc))
			continue
		if(get_shuttle_at(helm) || !is_station_level(helm.z))
			continue
		new /obj/machinery/transponder(get_turf(helm))
		return

/datum/controller/subsystem/overmap/proc/taipan_enabled()
	if(CONFIG_GET(flag/disable_taipan))
		return FALSE
	if(SSmapping?.map_datum?.disables & DISABLE_TAIPAN)
		return FALSE
	return length(levels_by_trait(TAIPAN)) > 0

/datum/controller/subsystem/overmap/proc/spawn_taipan()
	if(!local_sector || !taipan_enabled())
		return
	var/datum/overmap_sector/target_sector = configured_map_sector(OVERMAP_SECTOR_ID_FOX_FORD, local_sector, "Taipan")
	var/turf/spawn_turf = target_sector.get_edge_band_turf(OVERMAP_TAIPAN_EDGE_MIN, OVERMAP_TAIPAN_EDGE_MAX)
	if(!spawn_turf)
		spawn_turf = target_sector.get_random_open_turf()
	if(!spawn_turf)
		log_world("Overmap: failed to place Taipan.")
		return
	taipan_entity = new /obj/overmap/entity/taipan_site(spawn_turf)
	target_sector.add_object(taipan_entity, spawn_turf)

/datum/controller/subsystem/overmap/proc/overmap_coord_label(obj/overmap/token)
	if(!token)
		return "неизвестно"
	var/turf/here = token.get_overmap_turf()
	if(!here || !token.sector)
		return "неизвестно"
	return "[token.sector.name] ([token.sector.coord_x(here)]:[token.sector.coord_y(here)])"

/datum/controller/subsystem/overmap/proc/hijack_instruction_html()
	var/obj/overmap/entity/scc = service_sites?[OVERMAP_SITE_SYNDICATE]
	var/obj/overmap/entity/hyperrelay/station_relay = station_entity?.nearest_hyperrelay(scc?.sector)
	. = "Инструкция по реквизиции эвакуационного шаттла 'Харон':<br>\
	Приветствуем, агент. Вам выпала уникальная возможность выделиться на фоне остальных и совершить поистине грандиозный прыжок в карьерном росте.<br>\
	Ваша задача — реквизировать эвакуационный шаттл 'Харон', вызываемый Центральным Командованием \"Нанотрейзен\" для эвакуации персонала.<br>\
	У вас будет только одна попытка. Шаттл не должен быть уничтожен, но его маршрут обязан быть переписан на нужный нам. Действуйте строго по протоколу:<br>\
	<ol>\
	<li><b>Взлом систем навигации.</b> Для выполнения задачи вам выдан криптографический сиквенсер за счёт Мародёров Горлекса. Используйте его на навигационной \
	консоли шаттла для отключения протоколов автопилота и получения прямого управления. Обратите внимание: несмотря на то, что сиквенсер даёт контроль не более чем \
	на 10 минут, мы внедрили в систему 'Харона' червя, увеличивающего это время до 30 минут.</li>\
	<li><b>Получение точки реквизиции.</b> Ваш сиквенсер также способен получить доступ к транспондеру шаттла, открывая дополнительный канал. На эфире этого канала \
	будет находиться объект, к которому необходимо доставить шаттл. Вы можете также воспользоваться координатами, указанными ниже.</li>\
	<li><b>Доставка шаттла.</b> После получения контроля над навигацией, проложите курс по галактической карте к сектору точки реквизиции и доставьте шаттл по указанным ниже координатам.</li>\
	</ol>\
	Обратите внимание: после прибытия к точке реквизиции, эвакуационный шаттл будет дополнительно зачищен от нежелательных живых организмов. \
	Самостоятельно добивать выживший экипаж вам не обязательно.<br>\
	Помните: вам доступны абсолютно любые средства для исполнения ваших обязанностей.<br>\
	Удачи, агент.<br>\
	<b>Координаты:</b><br>\
	[station_relay ? "Первый гипертранслятор: [overmap_coord_label(station_relay)]<br>" : ""]\
	Точка реквизиции: [overmap_coord_label(scc)]"

#define OVERMAP_PARALLAX_SCROLL 1000

/datum/controller/subsystem/overmap/proc/process_flight_views(elapsed)
	var/list/flying = list()
	flying_pods = list()
	var/list/flying_areas = list()
	for(var/obj/docking_port/mobile/port as anything in shuttle_vessels)
		var/obj/overmap/entity/vessel = shuttle_vessels[port]
		if(QDELETED(vessel) || QDELETED(port))
			continue
		var/in_flight = vessel.in_free_flight()
		if(in_flight != vessel.free_flight_view)
			vessel.set_free_flight_view(in_flight)
		if(!in_flight)
			continue
		flying += vessel
		for(var/area/place as anything in port.shuttle_areas)
			flying_areas[place] = vessel.docked_ship || vessel
	for(var/obj/spacepod/craft as anything in pod_vessels)
		var/obj/overmap/entity/pod/pod_vessel = pod_vessels[craft]
		if(QDELETED(pod_vessel) || QDELETED(craft))
			continue
		var/in_pocket = SEND_SIGNAL(pod_vessel, COMSIG_OVERMAP_POD_STATE, COMPONENT_OVERMAP_POD_IN_POCKET, flying_areas) & COMPONENT_OVERMAP_POD_IN_POCKET
		var/in_flight = pod_vessel.in_free_flight(in_pocket)
		if(in_flight != pod_vessel.free_flight_view)
			pod_vessel.set_free_flight_view(in_flight)
		if(in_flight)
			flying += pod_vessel
			flying_pods += pod_vessel
	for(var/obj/overmap/entity/virtual_structure/structure as anything in GLOB.overmap_virtual_structures)
		if(!QDELETED(structure) && structure.sector && isturf(structure.loc))
			flying += structure
	flying_vessels = flying
	prepare_bubble_space()
	var/list/viewports = list()
	var/list/eyes = list()

	client_eyes = list()
	if(length(flying) || length(bubbles))
		for(var/client/viewer as anything in GLOB.clients)
			var/turf/eye_turf = get_turf(viewer.eye || viewer.mob)
			if(!eye_turf)
				continue
			eyes += eye_turf
			var/obj/overmap/entity/inside_vessel = flying_areas[eye_turf.loc]
			if(inside_vessel?.local_space && !inside_vessel.atmosphere)
				var/list/virtual_eye_world = inside_vessel.hull_to_world(eye_turf.x, eye_turf.y)
				var/turf/virtual_eye = inside_vessel.local_space.turf_at(virtual_eye_world[1], virtual_eye_world[2])
				if(virtual_eye)
					eyes += virtual_eye
			client_eyes[viewer] = eye_turf
			var/datum/eye_frame = frame_owner(eye_turf)
			if(eye_frame)
				var/list/frame_eyes = viewports[eye_frame]
				if(!frame_eyes)
					frame_eyes = list()
					viewports[eye_frame] = frame_eyes
				frame_eyes += list(list(eye_turf, (viewer.maxview() || world.view) + 4))
	viewports_by_frame = viewports
	visual_eyes = eyes
	process_encounters(flying, elapsed)
	var/drifting_bubble = FALSE
	for(var/datum/overmap_bubble/bubble as anything in bubbles)
		if(bubble.speed_x || bubble.speed_y)
			drifting_bubble = TRUE
			break
	if(!length(flying_areas) && !drifting_bubble && !length(drifting_viewers))
		return
	for(var/client/viewer as anything in drifting_viewers)
		if(QDELETED(viewer))
			drifting_viewers -= viewer
	for(var/client/viewer as anything in GLOB.clients)
		if(!viewer.parallax_rock?.displaying_layers)
			if(viewer in drifting_viewers)
				stop_drifting(viewer)
			continue
		var/turf/eye_turf = get_turf(viewer.eye)
		var/obj/overmap/entity/vessel = flying_areas[eye_turf?.loc]
		var/datum/overmap_bubble/bubble = bubbles_by_reservation[SSmapping.used_turfs[eye_turf]]
		if(vessel)
			drift_viewer(viewer, vessel.speed[1], vessel.speed[2], vessel.get_facing(), elapsed)
		else if(bubble && (bubble.speed_x || bubble.speed_y))
			drift_viewer(viewer, bubble.speed_x, bubble.speed_y, 0, elapsed)
		else if(viewer in drifting_viewers)
			stop_drifting(viewer)

/datum/controller/subsystem/overmap/proc/drift_viewer(client/viewer, speed_x, speed_y, facing, elapsed)
	drifting_viewers |= viewer
	var/scroll = OVERMAP_PARALLAX_SCROLL * elapsed
	for(var/atom/movable/screen/parallax_layer/layer as anything in viewer.parallax_rock.parallax_layers)
		if(!layer.absolute)
			layer.set_ship_drift(speed_x * scroll, speed_y * scroll, facing, elapsed)

/datum/controller/subsystem/overmap/proc/stop_drifting(client/viewer)
	drifting_viewers -= viewer
	for(var/atom/movable/screen/parallax_layer/layer as anything in viewer.parallax_rock?.parallax_layers)
		layer.clear_ship_drift()
	viewer.parallax_movedir = NONE
	if(viewer.parallax_rock?.displaying_layers)
		viewer.mob?.hud_used?.update_parallax()

#undef OVERMAP_PARALLAX_SCROLL
