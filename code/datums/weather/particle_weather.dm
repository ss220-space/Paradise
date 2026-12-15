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
	/// Fraction of min_severity the telegraph starts at, so drops never stop spawning mid-storm.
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
	return ..()

/datum/weather/particle/telegraph(list/weather_data)
	..()
	animate_severity(0)

/datum/weather/particle/end()
	. = ..()
	if(!.)
		return
	animate_severity(0)
	clear_weather_objects()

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

	if(last_severity_tick + severity_cooldown <= world.time)
		last_severity_tick = world.time
		var/stage_progress = 0
		var/new_severity = severity
		switch(stage)
			if(STARTUP_STAGE)
				// Ramp from a small floor straight to the peak across the telegraph, so MAIN_STAGE opens at full intensity.
				stage_progress = INVERSE_LERP(0, max(telegraph_duration, 1), world.time - stage_started_at)
				new_severity = optimal_severity * (severity_telegraph_floor + (1 - severity_telegraph_floor) * stage_progress)
			if(MAIN_STAGE)
				// Hold the peak; the jitter below keeps it from looking frozen.
				new_severity = optimal_severity
			if(WIND_DOWN_STAGE)
				// Fade from wherever the storm actually got to, so short storms don't jump back up.
				stage_progress = INVERSE_LERP(0, max(end_duration, 1), world.time - stage_started_at)
				new_severity = stage_start_severity * (1 - stage_progress)

		// A little symmetric jitter so the rain doesn't fall metronomically.
		new_severity += (rand() * severity_variation) - (severity_variation * 0.5)
		new_severity = clamp(new_severity, 0, max_severity)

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
		for(var/obj/effect/abstract/weather_holder/holder as anything in weather_objects[z_level])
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

	// Change alpha of overlays on the particle weather plane
	for(var/mutable_appearance/overlay as anything in .)
		if (PLANE_TO_TRUE(overlay.plane) == PARTICLE_WEATHER_PLANE)
			overlay.alpha = particle_weather_alpha

	var/weather_state = ""
	switch(stage)
		if(STARTUP_STAGE)
			weather_state = telegraph_overlay
		if(MAIN_STAGE)
			weather_state = weather_overlay
		if(WIND_DOWN_STAGE)
			weather_state = end_overlay

	if(weather_state)
		for(var/offset in 0 to SSmapping.max_plane_offset)
			var/mutable_appearance/old_weather = mutable_appearance('icons/effects/weather_effects.dmi', weather_state, overlay_layer, plane = WEATHER_PLANE, offset_const = offset)
			old_weather.color = weather_color
			. += old_weather

	for (var/offset in 0 to SSmapping.max_plane_offset)
		. += mutable_appearance('icons/effects/weather_overlay.dmi', "weather_overlay", overlay_layer, plane = WEATHER_MASK_PLANE, offset_const = offset)
