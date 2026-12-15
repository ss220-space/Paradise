/**
 * Subtype of /datum/weather that renders its visuals with screen-space particles (rain, ash, etc) instead of
 * relying purely on tiled area overlays. One shared emitter is created per (z level, plane), and each client's
 * particle weather rendering plate pulls the emitter for its current z level into vis_contents.
 */
/datum/weather/particle
	/// Particle type used for the primary weather visual. At least one of particle_type/emissive_type must be set.
	var/particles/weather/particle_type = null
	/// Optional secondary particle type rendered onto the emissive particle weather plane (for glowing embers etc).
	var/particles/weather/emissive_type = null
	/// If TRUE, the primary particle_type emitter stays silent during the telegraph,
	/// so the stage opens on the emissive_type alone and the main field joins at MAIN_STAGE.
	var/startup_emissive_only = FALSE

	/// Minimum possible severity, (0~100].
	var/min_severity = 1
	/// Maximum possible severity, (0~100].
	var/max_severity = MAXIMUM_WEATHER_SEVERITY
	/// Amplitude of the random jitter layered on top of the deterministic severity curve.
	var/severity_variation = 5
	/// Optimal severity the weather reaches at the peak of its main stage.
	var/optimal_severity = 70
	/// How often (in deciseconds) severity may change. Don't set this too low or it'll look jank.
	var/severity_cooldown = 2 SECONDS
	/// Fraction of optimal_severity the telegraph starts at, so drops never stop spawning mid-storm.
	var/severity_telegraph_floor = 0.2
	var/particle_weather_alpha = 255

	/// Current weather severity (0 to max_severity).
	var/severity = 0
	/// world.time of the last severity change.
	var/last_severity_tick = 0
	/// world.time the current stage began, so severity can follow a curve tied to the stage's real duration.
	var/stage_started_at = 0
	/// Stage we last saw, used to detect stage transitions.
	var/last_stage = END_STAGE
	/// Severity at the moment the current stage began, so wind-down can decay from wherever the storm actually got to.
	var/stage_start_severity = 0
	/// This weather's emitters, keyed by z level: z -> list(/obj/effect/abstract/weather_holder).
	var/alist/weather_objects = alist()
	/// Current wind direction sign (-1 or 1), picked once per storm.
	var/wind_sign = 0
	/// Render planes whose emitters are currently muted by [startup_emissive_only].
	var/list/muted_particle_planes = list()

/datum/weather/particle/New(list/z_levels, list/weather_data)
	. = ..()
	if(isnull(particle_type) && isnull(emissive_type))
		CRASH("[src] ([type]) attempted to initialize without normal or emissive particle types!")
	if(!islist(impacted_z_levels))
		return

	for(var/z_level in impacted_z_levels)
		var/offset = GET_Z_PLANE_OFFSET(z_level) || 0
		var/list/object_list = list()

		if(particle_type)
			var/obj/effect/abstract/weather_holder/holder = new()
			SET_PLANE_W_SCALAR(holder, RENDER_PLANE_PARTICLE_WEATHER, offset)
			holder.particles = new particle_type()
			object_list += holder

		if(emissive_type)
			var/obj/effect/abstract/weather_holder/holder = new()
			SET_PLANE_W_SCALAR(holder, RENDER_PLANE_EMISSIVE_PARTICLE_WEATHER, offset)
			holder.particles = new emissive_type()
			object_list += holder

		if(!length(object_list))
			continue

		weather_objects[z_level] += object_list
		SSweather.add_weather_objects(object_list, z_level)

/datum/weather/particle/Destroy()
	clear_weather_objects()
	weather_objects = null
	muted_particle_planes = null
	return ..()

/datum/weather/particle/telegraph(list/weather_data)
	var/stage_before = stage
	..(weather_data)
	if(stage == stage_before)
		// The base bailed out because nothing is impacted. New() already made the emitters, so drop them
		// rather than leaving holders registered with SSweather for a storm that will never start.
		if(stage_before == END_STAGE)
			clear_weather_objects()
		return
	animate_severity(0)
	update_particle_visibility()

/datum/weather/particle/start()
	. = ..()
	if(.)
		update_particle_visibility()
	return .

/datum/weather/particle/wind_down()
	. = ..()
	if(.)
		update_particle_visibility()
	return .

/datum/weather/particle/end()
	. = ..()
	if(!.)
		return
	animate_severity(0)
	clear_weather_objects()

/// Render plane an emitter for the given z level ends up on, after multiz offsetting.
/datum/weather/particle/proc/particle_plane_for_z(render_plane, z_level)
	return GET_NEW_PLANE(render_plane, GET_Z_PLANE_OFFSET(z_level) || 0)

/**
 * Mutes or unmutes every emitter rendered onto the given render plane.
 * A muted emitter keeps its place in vis_contents but stops spawning new particles;
 * those already alive finish their lifespan.
 * Returns TRUE if the mute state of any emitter actually changed.
 */
/datum/weather/particle/proc/set_particle_plane_active(render_plane, active)
	var/changed = FALSE
	for(var/z_level in weather_objects)
		var/target_plane = particle_plane_for_z(render_plane, z_level)
		var/was_muted = (target_plane in muted_particle_planes)
		if(active)
			muted_particle_planes -= target_plane
		else
			LAZYADD(muted_particle_planes, target_plane)
		if(was_muted != !active) // The plane was in the other state, so this call just switched it.
			changed = TRUE

		for(var/obj/effect/abstract/weather_holder/holder as anything in weather_objects[z_level])
			if(holder.plane != target_plane)
				continue
			var/particles/weather/particle_effect = holder.particles
			if(particle_effect && !active)
				particle_effect.animate_severity(0, wind_sign)
	return changed

/// Applies [startup_emissive_only]: the main field is kept silent through the telegraph and joins at MAIN_STAGE.
/datum/weather/particle/proc/update_particle_visibility()
	var/show_main_field = !(startup_emissive_only && stage == STARTUP_STAGE)
	if(!set_particle_plane_active(RENDER_PLANE_PARTICLE_WEATHER, show_main_field))
		return
	if(!show_main_field)
		return
	// Unmuting only lifts the block; push the current severity so the field appears at once instead of on the next fire.
	animate_severity(severity)

/**
 * Walks severity along a deterministic curve tied to each stage's real duration and applies it to the emitters.
 * Called by SSweather every fire (weather frame).
 */
/datum/weather/particle/proc/process_particles()
	// Stage transitions are driven by addtimer() in the base weather procs, so latch the clock here.
	if(stage != last_stage)
		last_stage = stage
		stage_started_at = world.time
		stage_start_severity = severity
		update_particle_visibility()

	if(last_severity_tick + severity_cooldown <= world.time)
		last_severity_tick = world.time
		var/stage_progress = 0
		var/new_severity = severity
		switch(stage)
			if(STARTUP_STAGE)
				// Ramp from a small floor straight to the peak across the telegraph, so MAIN_STAGE opens at full intensity.
				// The timer can fire late, so clamp the progress before it can overshoot the peak.
				stage_progress = clamp(INVERSE_LERP(0, max(telegraph_duration, 1), world.time - stage_started_at), 0, 1)
				new_severity = optimal_severity * (severity_telegraph_floor + (1 - severity_telegraph_floor) * stage_progress)
			if(MAIN_STAGE)
				// Hold the peak; the jitter below keeps it from looking frozen.
				new_severity = optimal_severity
			if(WIND_DOWN_STAGE)
				// Fade from wherever the storm actually got to, so short storms don't jump back up.
				stage_progress = clamp(INVERSE_LERP(0, max(end_duration, 1), world.time - stage_started_at), 0, 1)
				new_severity = stage_start_severity * (1 - stage_progress)

		// A little symmetric jitter so the rain doesn't fall metronomically.
		new_severity += (rand() * severity_variation) - (severity_variation * 0.5)
		// min_severity keeps an active stage from dying out mid-storm; the wind-down has to be allowed to reach 0.
		var/severity_floor = (stage == WIND_DOWN_STAGE) ? 0 : min_severity
		new_severity = clamp(new_severity, severity_floor, max_severity)

		animate_severity(new_severity)

/// Detaches and deletes every emitter this weather owns. Idempotent.
/datum/weather/particle/proc/clear_weather_objects()
	if(!length(weather_objects))
		return
	for(var/z_level in weather_objects)
		var/list/object_list = weather_objects[z_level]
		if(!length(object_list))
			continue
		SSweather.remove_weather_objects(object_list, z_level)
		QDEL_LIST(object_list)
	weather_objects = alist()

/// Pushes the given severity onto every particle emitter we own, driving spawning rate and wind.
/datum/weather/particle/proc/animate_severity(new_severity)
	if(!wind_sign)
		wind_sign = pick(-1, 1)

	severity = new_severity
	var/ratio = severity / MAXIMUM_WEATHER_SEVERITY
	for(var/z_level in weather_objects)
		var/main_plane = particle_plane_for_z(RENDER_PLANE_PARTICLE_WEATHER, z_level)
		var/main_muted = (main_plane in muted_particle_planes)
		for(var/obj/effect/abstract/weather_holder/holder as anything in weather_objects[z_level])
			if(main_muted && holder.plane == main_plane)
				continue
			var/particles/weather/particle_effect = holder.particles
			if(particle_effect)
				particle_effect.animate_severity(ratio, wind_sign)

/**
 * Adds a full-tile mask overlay on WEATHER_MASK_PLANE over impacted areas only. The particle weather render plate
 * masks its particles against this, so drops don't render over protected/indoor areas.
 */
/datum/weather/particle/generate_overlay_cache()
	. = ..()

	if(stage == END_STAGE)
		return

	// The base cache already draws weather_effects.dmi onto every plane in overlay_planes; in particle
	// mode the tiled copy on PARTICLE_WEATHER_PLANE is only a faint backdrop (particle_weather_alpha).
	for(var/mutable_appearance/overlay as anything in .)
		if(PLANE_TO_TRUE(overlay.plane) == PARTICLE_WEATHER_PLANE)
			overlay.alpha = particle_weather_alpha

	for(var/offset in 0 to SSmapping.max_plane_offset)
		. += mutable_appearance('icons/effects/weather_overlay.dmi', "weather_overlay", overlay_layer, plane = WEATHER_MASK_PLANE, offset_const = offset)

