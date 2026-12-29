/datum/buildmode_mode/atmos
	key = "atmos"

	use_corner_selection = TRUE
	var/pressure = ONE_ATMOSPHERE
	var/temperature = T20C
	var/list/gas_ratio = list()

/datum/buildmode_mode/atmos/New(datum/click_intercept/buildmode/newBM)
	for(var/gas_type, gas_id in GLOB.meta_gas_info[META_GAS_ID])
		gas_ratio[gas_id] = 0
	gas_ratio[GAS_O2] = O2STANDARD
	gas_ratio[GAS_N2] = N2STANDARD
	return ..()

/datum/buildmode_mode/atmos/ui_data(mob/user)
	var/list/data = ..()
	data["temperature"] = temperature
	data["pressure"] = pressure
	data["gas_ratios"] = gas_ratio
	return data

/datum/buildmode_mode/atmos/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AtmosBuildMode", "Настройка атмос режима")
		ui.open()

/datum/buildmode_mode/atmos/ui_state(mob/user)
	return ADMIN_STATE(R_BUILDMODE)

/datum/buildmode_mode/atmos/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	switch(action)
		if("set_pressure")
			pressure = params["pressure"]

		if("set_temperature")
			temperature = params["temperature"]

		if("set_gas_ratio")
			gas_ratio[params["gas_id"]] = params["ratio"]

	return TRUE


/datum/buildmode_mode/atmos/show_help(mob/user)
	to_chat(user, span_purple(boxed_message(
		"[span_bold("Select corner")] -> Left Mouse Button on turf\n\
		[span_bold("Adjust target atmos")] -> Right Mouse Button on buildmode button\n\
		\n\
		Starts out with standard breathable/liveable defaults.")), confidential = TRUE
	)

// FIXME this is a little tedious, something where you don't have to fill in each field would be cooler
// maybe some kind of stat panel thing?
/datum/buildmode_mode/atmos/change_settings(mob/user)
	ui_interact(user)

/datum/buildmode_mode/atmos/proc/ppratio_to_moles(ppratio)
	// ideal gas equation: Pressure * Volume = Moles * r * Temperature
	// air datum fields are in moles, we have partial pressure ratios
	// Moles = (Pressure * Volume) / (r * Temperature)
	return ((ppratio * pressure) * CELL_VOLUME) / (temperature * R_IDEAL_GAS_EQUATION)

/datum/buildmode_mode/atmos/handle_selected_area(mob/user, params)
	var/list/modifiers = params2list(params)

	var/ctrl_click = LAZYACCESS(modifiers, CTRL_CLICK)
	var/list/gas_ids = GAS_META[META_GAS_ID]
	if(LAZYACCESS(modifiers, LEFT_CLICK))
		var/datum/gas_mixture/air = new()
		air.set_temperature(temperature)
		for(var/gas_type, gas_id in gas_ids)
			if(gas_ratio[gas_id] > 0)
				air.set_gas(gas_type, ppratio_to_moles(gas_ratio[gas_id]))

		for(var/turf/turf in block(cornerA, cornerB))
			if(issimulatedturf(turf))
				// fill the turf with the appropriate gasses
				var/turf/simulated/simulated_turf = turf
				if(!simulated_turf.blocks_air)
					turf.blind_set_air(air)

		// admin log
		var/list/log_string = list("Build Mode: [key_name(user)] changed the atmos of region [COORD(cornerA)] to [COORD(cornerB)]. T: [temperature], P: [pressure]")
		for(var/gas_id, value in gas_ratio)
			if(value > 0)
				log_string += ", [gas_id]: [value]%"

		if(ctrl_click)
			log_string += ". Overwrote base space turf gases."

		log_admin(log_string.Join(""))
