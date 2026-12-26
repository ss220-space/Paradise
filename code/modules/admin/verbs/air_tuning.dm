/// The least game time the panel measures the air cycle rate over.
#define AIR_CYCLE_RATE_WINDOW (1 SECONDS)

ADMIN_VERB(air_tuning, R_SERVER|R_EVENT, "Air Tuning", "Изменить скорость и силу воздуха в этом раунде.", ADMIN_CATEGORY_SERVER)
	var/datum/air_tuning_panel/panel = new
	panel.ui_interact(user.mob)

/// Shows an admin the air settings of the running round and changes them through SSair.set_air_setting(). The config entries hold the values, the panel keeps none.
/datum/air_tuning_panel
	/// SSair.milla_tick when the running measurement of the air cycle rate started.
	var/rate_start_tick
	/// world.time when the running measurement of the air cycle rate started; null before the first.
	var/rate_start_time
	/// Air cycles per game second over the last finished measurement; null before the first.
	var/cycles_per_second

/datum/air_tuning_panel/ui_state(mob/user)
	return ADMIN_STATE(R_SERVER|R_EVENT)

/// The rights alone decide: the default also lets every admin ghost in.
/datum/air_tuning_panel/ui_status(mob/user, datum/ui_state/state)
	return state.can_use_topic(src, user)

/datum/air_tuning_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AirTuning")
		ui.open()
		ui.set_autoupdate(TRUE)

/datum/air_tuning_panel/ui_close(mob/user)
	qdel(src)

/datum/air_tuning_panel/ui_static_data(mob/user)
	var/list/limits = list()
	for(var/entry_type in SSair.get_air_setting_entries())
		var/datum/config_entry/number/entry = global.config.entries_by_type[entry_type]
		limits[entry.name] = list(
			"min" = entry.min_val,
			"max" = entry.max_val,
			"default" = entry.default,
		)
	return list(
		"limits" = limits,
		"presets" = get_presets(),
	)

/datum/air_tuning_panel/ui_data(mob/user)
	measure_cycle_rate()
	var/list/air_model = get_milla_air_model()
	return list(
		"settings" = SSair.get_air_settings(),
		"live" = list(
			"breach" = air_model[MILLA_AIR_BREACH],
			"spread" = air_model[MILLA_AIR_SPREAD],
			"mixing" = air_model[MILLA_AIR_MIXING],
			"pull" = SSair.air_pull,
			"tick_seconds" = air_model[MILLA_AIR_TICK_SECONDS],
			"cycles_per_second" = cycles_per_second,
			"fallbacks" = air_model[MILLA_AIR_FALLBACKS],
			"milla_ms" = SSair.cost_milla_tick,
			"cost_per_second" = SSair.cost_per_second.ms_per_second,
			"windy_tiles" = SSair.windy_tile_count,
			"alarm_trips" = SSair.alarm_pressure_trips,
		),
		"push" = list(
			"force_scale" = CONFIG_GET(number/air_push_force_scale),
			"r_sound" = CONFIG_GET(number/air_push_r_sound),
			"r_stagger" = CONFIG_GET(number/air_push_r_stagger),
			"r_slip" = CONFIG_GET(number/air_push_r_slip),
			"r_throw" = CONFIG_GET(number/air_push_r_throw),
			"throw_cap" = CONFIG_GET(number/air_push_throw_cap),
		),
	)

/datum/air_tuning_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("set")
			SSair.set_air_setting(params["setting"], params["value"])
			return TRUE

		if("preset")
			var/list/presets = get_presets()
			var/preset = params["preset"]
			if(!(preset in presets))
				return TRUE
			var/list/values = presets[preset]
			for(var/setting in values)
				SSair.set_air_setting(setting, values[setting])
			return TRUE

/// The presets by name, each a list of the values it sets by config entry name.
/datum/air_tuning_panel/proc/get_presets()
	// Null until SSair has initialized.
	var/list/round_start = SSair.round_start_air_settings || SSair.get_air_settings()
	return list(
		"round_start" = axis_values(round_start["air_breach_speed"], round_start["air_spread"], round_start["air_pull"]),
		"default" = axis_values(
			/datum/config_entry/number/air_breach_speed::default,
			/datum/config_entry/number/air_spread::default,
			/datum/config_entry/number/air_pull::default,
		),
		"hardcore" = axis_values(3.65, 1, 1),
		"soft" = axis_values(0.5, 0.5, 1),
		"forgiving" = axis_values(0.25, 0.5, 0.5),
	)

/// Names a preset's three values by their config entries.
/datum/air_tuning_panel/proc/axis_values(breach, spread, pull)
	return list("air_breach_speed" = breach, "air_spread" = spread, "air_pull" = pull)

/// Updates `cycles_per_second` once the running measurement has lasted AIR_CYCLE_RATE_WINDOW, and starts the next one.
/datum/air_tuning_panel/proc/measure_cycle_rate()
	if(!isnull(rate_start_time))
		var/elapsed = world.time - rate_start_time
		if(elapsed < AIR_CYCLE_RATE_WINDOW)
			return
		cycles_per_second = (SSair.milla_tick - rate_start_tick) / (elapsed / (1 SECONDS))
	rate_start_tick = SSair.milla_tick
	rate_start_time = world.time

#undef AIR_CYCLE_RATE_WINDOW
