/// Used for all kinds of weather, ex. lavaland ash storms.
SUBSYSTEM_DEF(weather)
	name = "Weather"
	ss_flags = SS_BACKGROUND
	dependencies = list(
		/datum/controller/subsystem/mapping,
	)
	wait = 1 SECONDS
	runlevels = RUNLEVEL_GAME

	var/list/processing = list()
	/// Z levels on which weather can occur -> weather that can occur -> probability of said weather occuring
	var/list/eligible_zlevels = list()
	/// Used by barometers to know when the next storm is coming
	var/list/next_hit_by_zlevel = list()
	/// Alist of particle holder to display in the form z_level -> alist(plane -> holder)
	var/alist/z_particles = alist()
	/// Live cleanables bucketed by the area they occupy, so cleaning weathers only visit their own areas.
	var/alist/cleanables_by_area = alist()

/datum/controller/subsystem/weather/get_metrics()
	. = ..()
	var/list/custom_data = list()
	custom_data["processing"] = length(processing)
	.[ "custom"] = custom_data

/// Process active weather using a task-based system to prevent lag.
/datum/controller/subsystem/weather/fire(resumed = FALSE)
	if(!resumed)
		for(var/datum/weather/weather_event as anything in processing)
			if(istype(weather_event, /datum/weather/particle))
				var/datum/weather/particle/particle_event = weather_event
				particle_event.process_particles()

			// Aesthetic weather is purely visual: no turf or mob effects, no fire().
			if(weather_event.aesthetic)
				continue

			if(weather_event.cleaning && weather_event.stage == MAIN_STAGE)
				clean_impacted_areas(weather_event)

			if(weather_event.stage == MAIN_STAGE)
				weather_event.fire()

	// process active weather
	for(var/datum/weather/weather_event as anything in processing)
		if(!length(weather_event.subsystem_tasks) || weather_event.aesthetic)
			continue

		if(weather_event.stage != MAIN_STAGE)
			continue

		if(weather_event.subsystem_tasks[weather_event.task_index] == SSWEATHER_MOBS)
			if(!resumed)
				weather_event.current_mobs = GLOB.mob_living_list.Copy()
			var/list/current_mobs_cache = weather_event.current_mobs // cache for performance
			while(current_mobs_cache.len)
				var/mob/living/target = current_mobs_cache[current_mobs_cache.len]
				current_mobs_cache.len--
				if(QDELETED(target))
					continue
				if(weather_event.can_weather_act_mob(target))
					weather_event.weather_act_mob(target)
				if(MC_TICK_CHECK)
					return
			resumed = FALSE
			weather_event.task_index = WRAP_UP(weather_event.task_index, weather_event.subsystem_tasks.len)

		if(weather_event.subsystem_tasks[weather_event.task_index] == SSWEATHER_TURFS)
			if(!resumed)
				weather_event.turf_iteration = ROUND_PROB(weather_event.weather_turfs_per_tick)
			while(weather_event.turf_iteration)
				weather_event.turf_iteration--
				var/turf/selected_turf = weather_event.pick_turf()
				if(selected_turf && weather_event.can_weather_act_turf(selected_turf))
					weather_event.weather_act_turf(selected_turf)
				if(MC_TICK_CHECK)
					return
			resumed = FALSE
			weather_event.task_index = WRAP_UP(weather_event.task_index, weather_event.subsystem_tasks.len)

		if(weather_event.subsystem_tasks[weather_event.task_index] == SSWEATHER_THUNDER)
			if(!resumed)
				weather_event.thunder_iteration = ROUND_PROB(weather_event.thunder_turfs_per_tick)
			while(weather_event.thunder_iteration)
				weather_event.thunder_iteration--
				var/turf/selected_turf = weather_event.pick_turf()
				if(selected_turf && weather_event.can_weather_act_turf(selected_turf))
					weather_event.thunder_act_turf(selected_turf)
				if(MC_TICK_CHECK)
					return
			resumed = FALSE
			weather_event.task_index = WRAP_UP(weather_event.task_index, weather_event.subsystem_tasks.len)

	// start random weather on relevant levels
	for(var/z in eligible_zlevels)
		var/possible_weather = eligible_zlevels[z]
		var/datum/weather/weather_event = pickweight(possible_weather)
		run_weather(weather_event, list(text2num(z)))
		eligible_zlevels -= z
		var/randTime = rand(5 MINUTES, 10 MINUTES)
		next_hit_by_zlevel["[z]"] = addtimer(CALLBACK(src, PROC_REF(make_eligible), z, possible_weather), randTime + initial(weather_event.weather_duration_upper), TIMER_UNIQUE|TIMER_STOPPABLE)

/// Washes decals in the weather's impacted areas. Visits only those area buckets, never the whole world.
/datum/controller/subsystem/weather/proc/clean_impacted_areas(datum/weather/weather_event)
	for(var/area/impacted_area as anything in weather_event.impacted_areas)
		var/list/area_cleanables = cleanables_by_area[impacted_area]
		if(!length(area_cleanables))
			continue

		for(var/obj/effect/decal/cleanable/cleanable as anything in area_cleanables)
			if(QDELETED(cleanable) || cleanable.cleaning_animation || !cleanable.washable_by_rain)
				continue
			// A single area can span several z levels, so keep the per-z filter.
			if(!(cleanable.z in weather_event.impacted_z_levels))
				continue
			if(prob(weather_event.clean_chance))
				cleanable.fade_and_disappear()

/// Buckets a cleanable under its current area, moving it out of the previous bucket first.
/datum/controller/subsystem/weather/proc/register_cleanable(obj/effect/decal/cleanable/cleanable)
	var/area/new_area = get_area(cleanable)
	if(new_area == cleanable.cleanable_area)
		return
	unregister_cleanable(cleanable)
	if(isnull(new_area))
		return
	cleanable.cleanable_area = new_area
	LAZYADD(cleanables_by_area[new_area], cleanable)

/// Removes a cleanable from the area bucket it was registered in.
/datum/controller/subsystem/weather/proc/unregister_cleanable(obj/effect/decal/cleanable/cleanable)
	var/area/old_area = cleanable.cleanable_area
	if(isnull(old_area))
		return
	var/list/area_cleanables = cleanables_by_area[old_area]
	if(area_cleanables)
		area_cleanables -= cleanable
		if(!length(area_cleanables))
			cleanables_by_area -= old_area
	cleanable.cleanable_area = null

/datum/controller/subsystem/weather/Initialize()
	generate_holders(1, world.maxz)
	for(var/datum/weather/weather as anything in subtypesof(/datum/weather))
		var/probability = initial(weather.probability)
		var/target_trait = initial(weather.target_trait)

		// any weather with a probability set may occur at random
		if(probability)
			for(var/z in levels_by_trait(target_trait))
				LAZYINITLIST(eligible_zlevels["[z]"])
				eligible_zlevels["[z]"][weather] = probability
	return SS_INIT_SUCCESS

/// Creates an empty per-z holder map for every existing z level.
/datum/controller/subsystem/weather/proc/generate_holders(z_min, z_max)
	if(z_max < z_min)
		return
	for(var/z_level in z_min to z_max)
		if(isnull(z_particles[z_level]))
			z_particles[z_level] = alist()

/// Registers weather holders under one shared screen-space container per (z, plane).
/datum/controller/subsystem/weather/proc/add_weather_objects(list/obj/effect/abstract/weather_holder/new_objects, z_level)
	var/alist/holders_by_plane = z_particles[z_level]
	if(isnull(holders_by_plane))
		// A z level created after SSweather.Initialize() has no slot yet.
		holders_by_plane = alist()
		z_particles[z_level] = holders_by_plane

	for(var/obj/effect/abstract/weather_holder/new_object as anything in new_objects)
		var/obj/effect/abstract/weather_holder/z_level/holder = holders_by_plane[new_object.plane]
		if(isnull(holder))
			holder = new()
			holder.plane = new_object.plane
			holders_by_plane[new_object.plane] = holder
		holder.vis_contents += new_object

/// Detaches weather holders from the shared container for this z level.
/// The container itself is kept: clients leave it in vis_contents, so the next storm on this z
/// only has to fill it again instead of waiting for a HUD refresh.
/datum/controller/subsystem/weather/proc/remove_weather_objects(list/old_objects, z_level)
	var/alist/holders_by_plane = z_particles[z_level]
	if(isnull(holders_by_plane))
		return
	for(var/plane in holders_by_plane)
		var/obj/effect/abstract/weather_holder/z_level/holder = holders_by_plane[plane]
		holder.vis_contents -= old_objects

/// Re-evaluate weather eligibility when a new z level appears (e.g. z-level travel)
/datum/controller/subsystem/weather/proc/update_z_level(datum/space_level/level)
	var/z = level.zpos
	for(var/datum/weather/weather as anything in subtypesof(/datum/weather))
		var/probability = initial(weather.probability)
		var/target_trait = initial(weather.target_trait)
		if(probability && check_level_trait(z, target_trait))
			LAZYINITLIST(eligible_zlevels["[z]"])
			eligible_zlevels["[z]"][weather] = probability

/datum/controller/subsystem/weather/proc/run_weather(datum/weather/weather_datum_type, z_levels, list/weather_data)
	if(istext(weather_datum_type))
		for(var/datum/weather/weather as anything in subtypesof(/datum/weather))
			if(initial(weather.name) == weather_datum_type)
				weather_datum_type = weather
				break
	if(!ispath(weather_datum_type, /datum/weather))
		CRASH("run_weather called with invalid weather_datum_type: [weather_datum_type]")

	if(isnull(z_levels))
		z_levels = levels_by_trait(initial(weather_datum_type.target_trait))
	else if(isnum(z_levels))
		z_levels = list(z_levels)
	else if(!islist(z_levels))
		CRASH("run_weather called with invalid z_levels: [z_levels]")

	var/datum/weather/weather = new weather_datum_type(z_levels, weather_data)
	weather.telegraph(weather_data)
	return weather

/datum/controller/subsystem/weather/proc/make_eligible(z, possible_weather)
	eligible_zlevels[z] = possible_weather
	next_hit_by_zlevel["[z]"] = null

/datum/controller/subsystem/weather/proc/get_weather(z, area/active_area)
	var/datum/weather/A
	for(var/V in processing)
		var/datum/weather/W = V
		if((z in W.impacted_z_levels) && W.area_type == active_area.type)
			A = W
			break
	return A

///Returns an active storm by its type
/datum/controller/subsystem/weather/proc/get_weather_by_type(type)
	return locate(type) in processing
