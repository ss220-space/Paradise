/// The effects of weather occur across an entire z-level. For instance, lavaland has periodic ash storms that scorch most unprotected creatures.
///
/// Weather always occurs on different z levels at different times, regardless of weather type.
/// Can have custom durations, targets, and can automatically protect indoor areas.
/datum/weather
	abstract_type = /datum/weather
	/// Name of weather
	var/name = "космический ветер"
	/// Description of weather
	var/desc = "Мощные порывы ветра охватывают местность, время от времени сбивая с ног всех, кто оказывается на открытом пространстве."
	/// The message displayed in chat to foreshadow the weather's beginning
	var/telegraph_message = span_warning_alt("Ветер начинает усиливаться.")
	/// How long from the beginning of the telegraph until the weather begins
	var/telegraph_duration = 30 SECONDS
	/// The sound file played to everyone on an affected z-level
	var/telegraph_sound
	/// Volume of the telegraph sound
	var/telegraph_sound_vol
	/// The overlay applied to all tiles on the z-level
	var/telegraph_overlay

	/// Displayed in chat once the weather begins in earnest
	var/weather_message = span_userdanger_alt("Ветер начинает дуть с неистовой силой.!")
	/// How long the weather lasts once it begins
	var/weather_duration = 120 SECONDS
	/// See above - this is the lowest possible duration
	var/weather_duration_lower = 120 SECONDS
	/// See above - this is the highest possible duration
	var/weather_duration_upper = 150 SECONDS
	/// The sound played to everyone on an affected z-level when weather is occuring (does not loop)
	var/weather_sound
	/// Area overlay while the weather is occuring
	var/weather_overlay
	/// Color to apply to the area while weather is occuring
	var/weather_color = null
	/// Alpha of the weather overlay
	var/weather_alpha = 255

	/// Displayed once the weather is over
	var/end_message = span_danger_alt("Ветер ослабевает.")
	/// How long the "wind-down" graphic will appear before vanishing entirely
	var/end_duration = 30 SECONDS
	/// Sound that plays while weather is ending
	var/end_sound
	/// Volume of the sound that plays while weather is ending
	var/end_sound_vol
	/// Area overlay while weather is ending
	var/end_overlay

	/// Types of area to affect
	var/area_type = /area/space
	/// Areas to be affected by the weather, calculated when the weather begins
	var/list/impacted_areas = list()
	/// A weighted list of areas impacted by weather, where weights reflect the total turf count in each area.
	VAR_FINAL/list/impacted_areas_weighted = list()
	/// The total number of turfs impacted by weather across all z-levels and areas.
	VAR_FINAL/total_impacted_turfs = 0
	/// Areas affected by weather have their blend modes changed
	var/list/impacted_areas_blend_modes = list()
	/// Areas that are protected and excluded from the affected areas.
	var/list/protected_areas = list()
	/// The list of z-levels that this weather is actively affecting
	var/impacted_z_levels
	/// A weighted list of z-levels impacted by weather, where weights reflect the total turf count on each level
	VAR_FINAL/list/impacted_z_levels_weighted = list()

	/// Since it's above everything else, this is the layer used by default.
	var/overlay_layer = AREA_LAYER
	/// If the weather has no purpose other than looks
	var/aesthetic = FALSE
	/// Planes for the overlay
	/// Base visuals should always render to both particle and non-particle planes as to work regardless of the toggle
	var/list/overlay_planes = list(WEATHER_PLANE, PARTICLE_WEATHER_PLANE)
	/// Used by mobs (or movables containing mobs, such as enviro bags) to prevent them from being affected by the weather.
	var/immunity_type
	/// If this bit of weather should also draw an overlay that's uneffected by lighting onto the area
	/// Taken from weather_glow.dmi
	var/use_glow = TRUE
	/// List of all overlays to apply to our turfs
	var/list/overlay_cache

	/// The stage of the weather, from 1-4
	var/stage = END_STAGE
	/// If TRUE, this weather progressively washes away /obj/effect/decal/cleanable in its impacted areas.
	var/cleaning = FALSE
	/// Per-fire-tick chance (0-100) to wash each eligible cleanable while cleaning is active.
	/// SSweather fires once per second, so clean_chance = 1 is roughly 5% per 5 seconds.
	var/clean_chance = 1
	/// How many cleanables one fire pass may look at. The wash runs as a bounded batch so a dense
	/// mess cannot eat the whole tick; the leftovers are picked up next pass from the saved cursor.
	var/clean_per_tick = 200
	/// Cursor into the impacted areas for the current wash pass, as an index into [impacted_areas].
	VAR_FINAL/clean_area_index = 1
	/// Cursor into the cleanables of the bucket at [clean_area_index].
	VAR_FINAL/clean_decal_index = 1
	/// Length of the current bucket when it was last walked, so a shrink from deletions can be compensated
	/// instead of silently shifting the cursor past decals that are still there.
	VAR_FINAL/clean_bucket_len = 0

	// These are read by the weather subsystem and used to determine when and where to run the weather.
	/// Weight amongst other eligible weather. If zero, will never happen randomly.
	var/probability = 0
	/// The z-level trait to affect when run randomly or when not overridden.
	var/target_trait = STATION_LEVEL

	var/barometer_predictable = FALSE
	var/next_hit_time = 0 //For barometers to know when the next storm will hit
	/// Has special firing
	var/self_fire = FALSE
	var/weather_cooldown_upper = 10 MINUTES
	var/weather_cooldown_lower = 5 MINUTES
	/// Pending stage-transition timers (start, wind_down, end), so Destroy() can cancel the ones that
	/// have not fired yet. A deleted weather must not be called back to advance its stage.
	var/start_timer
	var/wind_down_timer
	var/end_timer
	/// Per-tick chance (0-100) of thunder playing during the storm
	var/lightning_chance = 0

	/// Relative frequency of each thunder severity, keyed by the SFX_THUNDER_* sound keys
	var/list/thunder_severity_weights = list(
		SFX_THUNDER_LOW = 15,
		SFX_THUNDER_MEDIUM = 6,
		SFX_THUNDER_HEAVY = 1,
	)
	/// How bright the lightning flash is (0-255) per thunder severity. Heavy thunder lights up the whole screen, a distant rumble only faintly.
	var/list/thunder_flash_alphas = list(
		SFX_THUNDER_LOW = 77, // 30%
		SFX_THUNDER_MEDIUM = 154, // 60%
		SFX_THUNDER_HEAVY = 255, // 100%
	)

	/// The temperature of our weather that is applied to weather reagents and mobs using adjust_bodytemperature()
	var/weather_temperature = T20C

	/// List of weather bitflags that determines effects (see \\code\\__DEFINES\\weather.dm)
	var/weather_flags = NONE

	/// How far into GLOB.mob_living_list the current mob batch got, so an interrupted batch resumes at the
	/// next unprocessed entry instead of restarting the walk.
	VAR_FINAL/mob_iteration = 1
	/// The weather turf counter to keep track of how many turfs we have processed so far
	VAR_FINAL/turf_iteration = 0
	/// The weather thunder counter to keep track of how much thunder we have processed so far
	VAR_FINAL/thunder_iteration = 0
	/// Index of the current section our weather subsystem is processing from our subsystem_tasks
	VAR_FINAL/task_index = 1
	/// The list of allowed tasks our weather subsystem is allowed to process (determined by weather_flags)
	VAR_FINAL/list/subsystem_tasks = list()

	/// A list (supports regular, nested, and weighted) of reagents that fall from the sky. Every entry is mixed
	/// into what a container collects, in the listed proportion, so a rain can carry several reagents at once.
	var/list/whitelist_weather_reagents
	/// A list of reagents that are forbidden from being selected when there is no
	/// whitelist and the reagents are randomized
	var/list/blacklist_weather_reagents
	/// The reagents this weather puts into containers, as reagent path -> units per fill.
	var/list/weather_reagent_mix = list()
	/// The selected reagent that will be rained down, for code that wants a single representative colour.
	var/datum/reagent/weather_reagent
	/// The actual atom that holds our reagents that is held in nullspace
	var/obj/effect/abstract/weather_reagent_holder

	/// The chance, per tick, a turf will have a thunder strike applied to it. This is a decimal value, 1.00 = 100%, 0.50 = 50%, etc.
	/// Recommend setting this really low near 0.001 (results in 1 in 1000 affected turfs having thunder strikes applied per tick)
	var/turf_thunder_chance = THUNDER_CHANCE_AVERAGE // does nothing without the WEATHER_THUNDER weather_flag
	/// The calculated amount of turfs that get thunder effects processed each tick (this gets calculated do not manually set this var)
	var/thunder_turfs_per_tick = 0
	/// Containers still to fill in this pass, rebuilt when a pass starts and drained as it goes.
	var/list/weather_containers = list()
	/// Color to apply to thunder while weather is occuring
	var/thunder_color = null

/datum/weather/New(list/z_levels, list/weather_data)
	..()
	impacted_z_levels = z_levels.Copy()
	weather_flags = isnull(weather_data?[WEATHER_FORCED_FLAGS]) ? weather_flags : weather_data[WEATHER_FORCED_FLAGS]
	turf_thunder_chance = isnull(weather_data?[WEATHER_FORCED_THUNDER]) ? turf_thunder_chance : weather_data[WEATHER_FORCED_THUNDER]
	telegraph_duration = isnull(weather_data?[WEATHER_FORCED_TELEGRAPH]) ? telegraph_duration : weather_data[WEATHER_FORCED_TELEGRAPH]
	end_duration = isnull(weather_data?[WEATHER_FORCED_END]) ? end_duration : weather_data[WEATHER_FORCED_END]

	var/datum/reagent/custom_reagent = weather_data?[WEATHER_FORCED_REAGENT]
	var/list/reagent_ids = list()
	if(custom_reagent)
		reagent_ids[custom_reagent] = 1
	else if(whitelist_weather_reagents)
		// Every listed reagent goes into the mix in its listed proportion, so acid rain can carry fluorine
		// and acid at once instead of rolling once and picking a single one for the whole storm.
		for(var/reagent_path, weight in whitelist_weather_reagents)
			reagent_ids[reagent_path] = weight
	else if(blacklist_weather_reagents) // a single random reagent, as before
		reagent_ids[get_random_reagent_id(blacklist = blacklist_weather_reagents)] = 1

	if(length(reagent_ids))
		build_weather_reagent_mix(reagent_ids)

/// Splits the configured proportions into per-fill doses and builds the reagent holder that backs them.
/datum/weather/proc/build_weather_reagent_mix(list/reagent_ids)
	var/total_weight = 0
	for(var/reagent_path in reagent_ids)
		total_weight += reagent_ids[reagent_path]

	weather_reagent_mix = list()
	for(var/reagent_path in reagent_ids)
		var/units = WEATHER_REAGENT_VOLUME * reagent_ids[reagent_path] / total_weight
		if(units <= 0)
			continue
		weather_reagent_mix[reagent_path] = units

	var/list/mix_paths = weather_reagent_mix
	if(isnull(weather_color) && length(mix_paths))
		var/datum/reagent/representative = GLOB.chemical_reagents_list[mix_paths[1]]
		if(representative)
			weather_color = representative.color

	// Kept for callers that want one reagent, and to remember the flavour of the rain.
	weather_reagent = GLOB.chemical_reagents_list[mix_paths[1]]

	weather_reagent_holder = new(null) // spawns in nullspace
	weather_reagent_holder.create_reagents(WEATHER_REAGENT_VOLUME)
	for(var/reagent_path in weather_reagent_mix)
		weather_reagent_holder.reagents.add_reagent(reagent_path, weather_reagent_mix[reagent_path])

	if(weather_flags & WEATHER_MOBS)
		subsystem_tasks += SSWEATHER_MOBS
	if(weather_flags & WEATHER_TURFS)
		subsystem_tasks += SSWEATHER_REAGENTS
	if(weather_flags & WEATHER_THUNDER)
		subsystem_tasks += SSWEATHER_THUNDER

/datum/weather/Destroy()
	// Cancel the pending stage transitions first: they would otherwise call start()/wind_down()/end()
	// on a datum that is already being deleted.
	cancel_stage_timers()
	if(stage != END_STAGE && SSdcs)
		SEND_GLOBAL_SIGNAL(COMSIG_WEATHER_END(type), src)
		UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_CREATED)
		for(var/area/impacted as anything in impacted_areas)
			if(!QDELETED(impacted))
				SEND_SIGNAL(impacted, COMSIG_WEATHER_ENDED_IN_AREA(type), src)
	revert_effects()
	if(length(overlay_cache))
		for(var/area/impacted as anything in impacted_areas)
			if(QDELETED(impacted))
				continue
			impacted.overlays -= overlay_cache
			if(impacted_areas_blend_modes[impacted])
				impacted.blend_mode = impacted_areas_blend_modes[impacted]
	overlay_cache = null
	impacted_areas_blend_modes = null
	SSweather.processing -= src
	QDEL_NULL(weather_reagent_holder)
	return ..()

/**
 * Undoes every reversible side effect this weather applied to the world: changed access, modified
 * subsystem rates, replaced sound playlists, terrain it refilled. Safe to call more than once and
 * before the weather ever started, so both [end][/datum/weather/proc/end] and [Destroy][/datum/weather/Destroy]
 * can rely on it.
 *
 * Do NOT put one-shot consequences of a normal finish here (victory conditions, announcements,
 * rewards): Destroy() calls this for weather that was removed early, and those must not fire then.
 */
/datum/weather/proc/revert_effects()
	return

/// Cancels whichever stage transitions are still pending and forgets their ids. Safe to call repeatedly
/// and before any timer exists, so Destroy() does not need to know how far the weather got.
/datum/weather/proc/cancel_stage_timers()
	if(start_timer)
		deltimer(start_timer)
		start_timer = null
	if(wind_down_timer)
		deltimer(wind_down_timer)
		wind_down_timer = null
	if(end_timer)
		deltimer(end_timer)
		end_timer = null

/**
 * Starts the telegraph phase. Resolving the areas and building the per-type state happen first, and only a
 * successful preparation reaches the announcement and the timer. Returns FALSE when the weather found nowhere
 * to happen, in which case nothing was announced, scheduled or changed.
 *
 * A weather type extends [prepare_weather][/datum/weather/proc/prepare_weather] to build its own state; that
 * hook runs before the start signal, so playlists and effects added there are never left behind by a failure.
 */
/datum/weather/proc/telegraph(list/weather_data)
	if(stage == STARTUP_STAGE)
		return FALSE
	// Resolve the areas before anything is announced or scheduled: a weather with nowhere to happen
	// must not sit in SSweather.processing waiting for a start() that never comes.
	setup_weather_areas(weather_data?[WEATHER_FORCED_AREAS])
	if(!length(impacted_areas))
		return FALSE
	if(!prepare_weather(weather_data))
		return FALSE
	stage = STARTUP_STAGE
	SEND_GLOBAL_SIGNAL(COMSIG_WEATHER_TELEGRAPH(type), src)
	weather_duration = isnull(weather_data?[WEATHER_FORCED_DURATION]) ? rand(weather_duration_lower, weather_duration_upper) : weather_data[WEATHER_FORCED_DURATION]
	SSweather.processing |= src
	update_areas()
	send_alert(telegraph_message, telegraph_sound, telegraph_sound_vol)
	start_timer = addtimer(CALLBACK(src, PROC_REF(start)), telegraph_duration, TIMER_UNIQUE|TIMER_STOPPABLE|TIMER_OVERRIDE)

	// so /datum/element/weather_listener relies on z traits to determine when to set up sound managers
	// thus if we force weather on a z level that doesn't match the target trait, we need to manually set up sound managers
	if(target_trait)
		manually_setup_sound_manager()
	return TRUE

/**
 * Builds the state this weather needs before it is announced, and returns FALSE to abort the telegraph.
 * Runs after the areas are known and before [COMSIG_WEATHER_TELEGRAPH] goes out, so anything that touches
 * the world belongs here rather than in the type's [telegraph][/datum/weather/proc/telegraph] override.
 * The base type has nothing to prepare.
 */
/datum/weather/proc/prepare_weather(list/weather_data)
	return TRUE

/// Manually add a sound manager to all mobs
/datum/weather/proc/manually_setup_sound_manager()
	var/list/filtered_zs = get_impacted_zs_without_trait()
	var/list/playlist = get_playlist_ref()
	// we only need to manually handle sound managers if there are zs without the trait being affected
	if(!length(filtered_zs) || isnull(playlist))
		return

	// add in dead mobs so we can get observers covered too
	for(var/mob/living/affected as anything in GLOB.mob_living_list | GLOB.dead_mob_list)
		if(isnull(affected.client))
			// this registers 400+ odd signals... maybe we should reconsider
			RegisterSignal(affected, COMSIG_MOB_LOGIN, PROC_REF(handle_mob_log_in))
			continue

		manually_setup_sound_manager_on_mob(affected, playlist, filtered_zs)

	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_CREATED, PROC_REF(handle_new_mob_sound_manager))

/// Returns a reference to the "sound playlist" for this weather type
/datum/weather/proc/get_playlist_ref()
	return null

/// Returns a list of z-levels impacted that do not have the target trait
/datum/weather/proc/get_impacted_zs_without_trait()
	var/list/zs_without_trait = list()
	for(var/z in impacted_z_levels)
		if(!check_level_trait(z, target_trait))
			zs_without_trait += z
	return zs_without_trait

/// Returns every area on the impacted z levels, including indoor areas that the effects skip.
/// Used for ambient sound playlists, which must cover shelters as well as the weather itself.
/datum/weather/proc/get_areas_in_impacted_zlevels()
	var/list/areas = list()
	for(var/z in impacted_z_levels)
		var/list/z_areas = SSmapping.areas_in_z["[z]"]
		if(z_areas)
			areas += z_areas
	return areas

/datum/weather/proc/handle_new_mob_sound_manager(datum/source, mob/the_mob)
	SIGNAL_HANDLER

	if(isnull(the_mob.client))
		RegisterSignal(the_mob, COMSIG_MOB_LOGIN, PROC_REF(handle_mob_log_in))
		return

	manually_setup_sound_manager_on_mob(the_mob)

/datum/weather/proc/handle_mob_log_in(mob/source)
	SIGNAL_HANDLER

	if(stage >= END_STAGE)
		stack_trace("Attempted to add a sound manager to a mob after weather ended")
		UnregisterSignal(source, COMSIG_MOB_LOGIN)
		return

	manually_setup_sound_manager_on_mob(source)

/datum/weather/proc/manually_setup_sound_manager_on_mob(mob/living/affected, list/playlist = get_playlist_ref(), list/filtered_zs = get_impacted_zs_without_trait())
	PRIVATE_PROC(TRUE)

	var/list/sound_change_signals = list(
		COMSIG_WEATHER_TELEGRAPH(type),
		COMSIG_WEATHER_START(type),
		COMSIG_WEATHER_WINDDOWN(type),
	)

	var/datum/component/our_comp = affected.AddComponent( \
		/datum/component/area_sound_manager, \
		area_loop_pairs = playlist, \
		acceptable_zs = filtered_zs, \
	)
	our_comp.RegisterSignals(SSdcs, sound_change_signals, TYPE_PROC_REF(/datum/component/area_sound_manager, handle_change))
	our_comp.RegisterSignal(SSdcs, COMSIG_WEATHER_END(type), TYPE_PROC_REF(/datum/component/area_sound_manager, handle_removal))

/datum/weather/proc/setup_weather_areas(list/forced_areas)
	// Called exactly once, from telegraph(). Areas and the weight lists are accumulated here, and the
	// fields that hold them are final, so a second call would both double count and be rejected.
	var/list/candidates = forced_areas || get_candidate_areas()
	for(var/area/affected_area as anything in candidates)
		if(is_type_in_list(affected_area, protected_areas))
			continue
		if(!(weather_flags & WEATHER_INDOORS) && !affected_area.outdoors && !is_weather_exposed_area(affected_area))
			continue

		for(var/z in impacted_z_levels)
			var/total_turfs = length(affected_area.turfs_by_zlevel) >= z && length(affected_area.turfs_by_zlevel[z])
			if(!total_turfs)
				continue

			impacted_areas |= affected_area

			if(!(weather_flags & (WEATHER_THUNDER|WEATHER_TURFS)))
				continue

			var/z_string = num2text(z)
			if(!impacted_z_levels_weighted[z_string])
				impacted_z_levels_weighted[z_string] = 0
			if(!impacted_areas_weighted[z_string])
				impacted_areas_weighted[z_string] = list()

			impacted_z_levels_weighted[z_string] += total_turfs
			impacted_areas_weighted[z_string][affected_area] = total_turfs
			total_impacted_turfs += total_turfs

/**
 * Returns the areas this weather may affect, before protection and indoor rules are applied.
 * Override and extend the parent's result to target areas that do not fit [area_type], such as a
 * weather that also touches every solar array.
 * Includes the z-level filter, so areas on z levels this weather is not running on are dropped here.
 */
/datum/weather/proc/get_candidate_areas()
	var/list/candidates = list()
	for(var/area/candidate as anything in get_areas(area_type))
		if(!(candidate.z in impacted_z_levels))
			continue
		candidates += candidate
	return candidates

/**
 * Returns TRUE if [checked_area] has to be treated as exposed to this weather even though it is not flagged
 * [outdoors][/area/var/outdoors]. Solar arrays are the case this exists for: they sit on the hull, but their
 * areas are plain station areas, so the outdoor-only rule would otherwise skip them.
 */
/datum/weather/proc/is_weather_exposed_area(area/checked_area)
	return FALSE

/// Selects a turf impacted by weather, if available, otherwise returns null
/datum/weather/proc/pick_turf()
	var/z_string = pick_weight_recursive(impacted_z_levels_weighted)
	var/area/selected_area = pick_weight_recursive(impacted_areas_weighted[z_string])
	var/z = text2num(z_string)
	var/list/available_turfs = selected_area.get_turfs_by_zlevel(z)
	// Areas or turfs may change during weather events. For example, a shuttle
	// landing and departing might leave an area in 'impacted_areas' but without
	// turfs on the expected z-level, resulting in an empty 'available_turfs' list.
	if(length(available_turfs))
		return pick(available_turfs)
	return

/// Returns the turfs of the impacted areas that the weather may act on: interior, walkable floor only.
/// Walls, space and openspace are skipped, and only the impacted z levels are kept. Every weather that
/// builds its own list of turfs should go through this, so the filter cannot drift between types.
/datum/weather/proc/generate_turf_list()
	var/list/turf_list = list()
	for(var/area/affected_area as anything in impacted_areas)
		for(var/turf/affected_turf as anything in affected_area.get_turfs_from_all_zlevels())
			if(!(affected_turf.z in impacted_z_levels))
				continue
			if(is_space_or_openspace(affected_turf) || isclosedturf(affected_turf))
				continue
			turf_list += affected_turf
	return turf_list

/datum/weather/proc/setup_weather_turfs()
	if(!(weather_flags & WEATHER_THUNDER))
		return
	if(!total_impacted_turfs)
		return

	thunder_turfs_per_tick = total_impacted_turfs * turf_thunder_chance
	thunder_turfs_per_tick = min(thunder_turfs_per_tick, MAX_TURFS_PER_TICK)

/// Starts the actual weather and effects from it
/datum/weather/proc/start()
	if(stage >= MAIN_STAGE)
		return FALSE
	SEND_GLOBAL_SIGNAL(COMSIG_WEATHER_START(type), src)
	stage = MAIN_STAGE
	setup_weather_turfs()
	update_areas()
	send_alert(weather_message, weather_sound)
	if(!(weather_flags & WEATHER_ENDLESS))
		wind_down_timer = addtimer(CALLBACK(src, PROC_REF(wind_down)), weather_duration, TIMER_UNIQUE|TIMER_STOPPABLE|TIMER_OVERRIDE)
	for(var/area/impacted_area as anything in impacted_areas)
		SEND_SIGNAL(impacted_area, COMSIG_WEATHER_BEGAN_IN_AREA(type), src)
	return TRUE

/// Weather enters the winding down phase, stops effects
/datum/weather/proc/wind_down()
	if(stage >= WIND_DOWN_STAGE)
		return FALSE
	SEND_GLOBAL_SIGNAL(COMSIG_WEATHER_WINDDOWN(type), src)
	stage = WIND_DOWN_STAGE
	update_areas()
	send_alert(end_message, end_sound, end_sound_vol)
	end_timer = addtimer(CALLBACK(src, PROC_REF(end)), end_duration, TIMER_UNIQUE|TIMER_STOPPABLE|TIMER_OVERRIDE)
	return TRUE

/// Fully ends the weather
/datum/weather/proc/end()
	if(stage == END_STAGE)
		return FALSE
	// Undo reversible state before the end signal goes out. The signal is what sound managers listen to,
	// and they resolve the next track by looking their area up in the playlist: if the playlist still
	// held entries pointing at looping sounds, a shrink would drop every area and the loop could not be
	// replaced, leaving rain audio playing after the storm.
	revert_effects()
	SEND_GLOBAL_SIGNAL(COMSIG_WEATHER_END(type), src)
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_CREATED)
	stage = END_STAGE
	SSweather.processing -= src
	update_areas()
	for(var/area/impacted_area as anything in impacted_areas)
		SEND_SIGNAL(impacted_area, COMSIG_WEATHER_ENDED_IN_AREA(type), src)

	if(target_trait)
		for(var/mob/living/affected as anything in GLOB.mob_living_list | GLOB.dead_mob_list)
			UnregisterSignal(affected, COMSIG_MOB_LOGIN)
	return TRUE

// handles sending all alerts
/datum/weather/proc/send_alert(alert_msg, alert_sfx, alert_sfx_vol = 100)
	for(var/z_level in impacted_z_levels)
		for(var/mob/player as anything in SSmobs.clients_by_zlevel[z_level])
			if(!can_get_alert(player))
				continue
			if(alert_msg)
				to_chat(player, alert_msg)
			if(alert_sfx)
				player.stop_sound_channel(CHANNEL_WEATHER)
				SEND_SOUND(player, sound(alert_sfx, channel = CHANNEL_WEATHER, volume = alert_sfx_vol))

// the checks for if a mob should receive alerts, returns TRUE if can
/datum/weather/proc/can_get_alert(mob/player)
	var/turf/mob_turf = get_turf(player)
	if(isnull(mob_turf))
		return FALSE

	if((weather_flags & WEATHER_STRICT_ALERT) && !can_see_weather(player))
		return FALSE

	return TRUE

/// Checks if the player is in or can see an area affected by the weather
/datum/weather/proc/can_see_weather(mob/player)
	for(var/area/nearby in view(player))
		if(nearby in impacted_areas)
			return TRUE

	return FALSE

/** Returns TRUE if the living mob can be affected by the weather */
/datum/weather/proc/can_weather_act_mob(mob/living/mob_to_check)
	var/turf/mob_turf = get_turf(mob_to_check)

	if(!mob_turf)
		return

	if(!(mob_turf.z in impacted_z_levels))
		return

	if(!(mob_turf.loc in impacted_areas))
		return

	var/atom/to_check = mob_to_check
	while(!isturf(to_check))
		if(recursive_weather_protection_check(to_check))
			return
		to_check = to_check.loc
	return TRUE

/datum/weather/proc/fire()
	handle_lightning()
	return

/// Per-frame visual upkeep that has to run even for weather with no gameplay effects, such as a
/// purely aesthetic storm. SSweather calls this once per pass for every active weather, before the
/// tick-checked task batches. The base type has no visuals to advance.
/datum/weather/proc/process_visuals()
	return

/// Per-tick thunder: a distant rumble for everyone, a full flash and a shake for nearby outdoor players.
/// Driven by [lightning_chance] and the SFX_THUNDER_* weight/alpha tables.
/datum/weather/proc/handle_lightning()
	if(!lightning_chance || !prob(lightning_chance))
		return

	var/thunder_key = pickweight(thunder_severity_weights)
	var/thunder_sound = sound(get_sfx(thunder_key))
	var/flash_alpha = thunder_flash_alphas[thunder_key] || 255
	for(var/mob/viewer as anything in GLOB.player_list)
		if(isnewplayer(viewer) || !(viewer.z in impacted_z_levels))
			continue
		var/area/mob_area = get_area(viewer)
		var/thunder_volume = mob_area?.outdoors ? THUNDER_VOLUME : THUNDER_VOLUME * 0.5
		viewer.playsound_local(viewer, null, thunder_volume, FALSE, 0, null, 0, FALSE, thunder_sound)
		if(!mob_area?.outdoors)
			continue
		var/atom/movable/screen/fullscreen/flash = viewer.overlay_fullscreen("lightning_flash", /atom/movable/screen/fullscreen/lighting_backdrop)
		flash.alpha = flash_alpha
		flash.color = "#f7fcff"
		if(thunder_key == SFX_THUNDER_HEAVY)
			shake_camera(viewer, 1, 1)
	addtimer(CALLBACK(src, PROC_REF(clear_lightning_flash)), 0.05 SECONDS)

/// Drops the flash overlay the previous [handle_lightning] put up.
/datum/weather/proc/clear_lightning_flash()
	for(var/mob/viewer as anything in GLOB.player_list)
		viewer.clear_fullscreen("lightning_flash")

/** Returns TRUE if the atom should protect itself or its contents from weather */
/datum/weather/proc/recursive_weather_protection_check(atom/to_check)
	return HAS_TRAIT(to_check, TRAIT_WEATHER_IMMUNE) || (immunity_type && HAS_TRAIT(to_check, immunity_type))

/** Returns TRUE if the turf can be affected by the weather */
/datum/weather/proc/can_weather_act_turf(turf/valid_weather_turf)
	// applying weather effects to solid walls is a waste since nothing will happen
	if(isclosedturf(valid_weather_turf))
		return
	// same logic for space and openspace turfs
	if(is_space_or_openspace(valid_weather_turf))
		return
	// solid windows are also worth skipping
	var/obj/structure/window/window = locate() in valid_weather_turf
	if(window?.fulltile)
		return

	return TRUE

/** Affects the mob with whatever the weather does */
/datum/weather/proc/weather_act_mob(mob/living/living)
	var/temperature_delta = weather_temperature - living.bodytemperature
	if(iscarbon(living))
		var/mob/living/carbon/carbon_living = living
		var/insulation_flag = !(weather_flags & WEATHER_TEMPERATURE_BYPASS_CLOTHING)
		carbon_living.adjust_bodytemperature(temperature_delta, use_insulation=insulation_flag, use_steps=TRUE)
	else
		temperature_delta = (temperature_delta > 0) ? (temperature_delta / BODYTEMP_HEAT_DIVISOR) : (temperature_delta / BODYTEMP_COLD_DIVISOR)
		temperature_delta = (temperature_delta > 0) ? min(temperature_delta, BODYTEMP_HEATING_MAX) : max(temperature_delta, BODYTEMP_COOLING_MAX)
		living.adjust_bodytemperature(temperature_delta)

/// Returns the containers this weather should fill this pass: open ones standing in an impacted area.
/datum/weather/proc/collect_precipitation_containers()
	var/list/found = list()
	for(var/area/impacted_area as anything in impacted_areas)
		var/list/area_containers = SSweather.reagent_containers_by_area[impacted_area]
		if(!length(area_containers))
			continue
		for(var/obj/item/reagent_containers/container as anything in area_containers)
			if(QDELETED(container) || !can_weather_act_container(container))
				continue
			found += container
	return found

/// Returns TRUE if this weather may fill the given container: it has to be open, not full, and out in the open.
/datum/weather/proc/can_weather_act_container(obj/item/reagent_containers/container)
	if(!length(weather_reagent_mix))
		return FALSE
	if(!container.is_open_container() || container.reagents.holder_full())
		return FALSE
	// Only the surface gets rained on; a container under a roof stays dry.
	var/area/container_area = get_area(container)
	if(!container_area?.outdoors && !is_weather_exposed_area(container_area))
		return FALSE
	return TRUE

/// Adds this weather's reagent mix to one container.
/datum/weather/proc/weather_act_container(obj/item/reagent_containers/container)
	for(var/reagent_path in weather_reagent_mix)
		// Reactions on the receiving holder are the point of catching rain, so they are left enabled.
		container.reagents.add_reagent(reagent_path, weather_reagent_mix[reagent_path])

/** Affects the turf with thunder */
/datum/weather/proc/thunder_act_turf(turf/weather_turf)
	var/obj/effect/temp_visual/thunderbolt/thunder = new(weather_turf)
	thunder.flash_lighting_fx(6, 2, duration = thunder.duration)

	if(thunder_color)
		thunder.color = thunder_color

	for(var/mob/living/hit_mob in weather_turf)
		to_chat(hit_mob, span_userdanger("В вас ударила молния!"))
		hit_mob.electrocute_act(50, "thunder", flags = SHOCK_TESLA|SHOCK_NOGLOVES)

	for(var/obj/item/stack/ore/hit_ore in weather_turf)
		if(QDELETED(hit_ore))
			continue
		hit_ore.fire_act(30000)

	playsound(weather_turf, 'sound/magic/lightningbolt.ogg', 100, extrarange = 10, falloff_distance = 10)
	weather_turf.visible_message(span_danger("Молния ударяет в [weather_turf.declent_ru(ACCUSATIVE)]!"))
	new /obj/effect/hotspot(weather_turf)

/** Updates the overlays on impacted areas */
/datum/weather/proc/update_areas()
	var/list/new_overlay_cache = generate_overlay_cache()
	for(var/area/impacted as anything in impacted_areas)
		if(length(overlay_cache))
			impacted.overlays -= overlay_cache
			if(impacted_areas_blend_modes[impacted])
				impacted.blend_mode = impacted_areas_blend_modes[impacted]
				impacted_areas_blend_modes[impacted] = null
		if(length(new_overlay_cache))
			impacted.overlays += new_overlay_cache
			if(impacted.blend_mode > BLEND_OVERLAY)
				impacted_areas_blend_modes[impacted] = impacted.blend_mode
				impacted.blend_mode = BLEND_OVERLAY

	overlay_cache = new_overlay_cache

/// Returns a list of visual offset -> overlays to use
/datum/weather/proc/generate_overlay_cache()
	// We're ending, so no overlays at all
	if(stage == END_STAGE)
		return list()

	var/weather_state = ""
	switch(stage)
		if(STARTUP_STAGE)
			weather_state = telegraph_overlay
		if(MAIN_STAGE)
			weather_state = weather_overlay
		if(WIND_DOWN_STAGE)
			weather_state = end_overlay

	var/list/gen_overlay_cache = list()
	for(var/offset in 0 to SSmapping.max_plane_offset)
		if(use_glow)
			var/mutable_appearance/glow_overlay = mutable_appearance('icons/effects/glow_weather.dmi', weather_state, overlay_layer, null, WEATHER_GLOW_PLANE, 100 / 255 * weather_alpha, offset_const = offset)
			glow_overlay.color = weather_color
			gen_overlay_cache += glow_overlay

		// By default we render ourselves to both particle and non-particle weather
		for(var/overlay_plane in overlay_planes)
			var/mutable_appearance/new_weather_overlay = mutable_appearance('icons/effects/weather_effects.dmi', weather_state, overlay_layer, plane = overlay_plane, alpha = weather_alpha, offset_const = offset)
			new_weather_overlay.color = weather_color
			gen_overlay_cache += new_weather_overlay

	return gen_overlay_cache
