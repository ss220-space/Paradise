
/obj/machinery/atmospherics/components/trinary/filter
	name = "gas filter"
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/filter.dmi'
	icon_state = "map"
	can_unwrench = TRUE
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING | ALLOW_SILICON_REACH
	/// Rate of transfer of the gases to the outputs
	var/transfer_rate = MAX_TRANSFER_RATE
	/// What gases are we filtering, by typepath
	var/list/filter_type = list(/datum/gas/plasma = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/CtrlClick(mob/living/user)
	if(!ishuman(user) && !issilicon(user))
		return
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		to_chat(user, span_warning("You can't do that right now!"))
		return
	if(!in_range(src, user) && !issilicon(user))
		return
	toggle()

/obj/machinery/atmospherics/components/trinary/filter/AICtrlClick()
	toggle()
	return ..()

/obj/machinery/atmospherics/components/trinary/filter/click_alt(mob/living/user)
	set_max(user)
	return CLICK_ACTION_SUCCESS

/obj/machinery/atmospherics/components/trinary/filter/ai_click_alt(mob/living/silicon/ai/user)
	set_max(user)
	return ..()

/obj/machinery/atmospherics/components/trinary/filter/proc/set_max(mob/living/user)
	if(transfer_rate == MAX_TRANSFER_RATE)
		return CLICK_ACTION_BLOCKING

	transfer_rate = MAX_TRANSFER_RATE
	investigate_log("was set to [transfer_rate] L/s by [key_name(user)]", INVESTIGATE_ATMOS)
	balloon_alert(user, "volume output set to [transfer_rate] L/s")
	return CLICK_ACTION_SUCCESS

/obj/machinery/atmospherics/components/trinary/filter/Destroy()
	if(SSradio)
		SSradio.remove_object(src, frequency)
	radio_connection = null
	return ..()

/obj/machinery/atmospherics/components/trinary/filter/flipped
	icon_state = "mmap"
	flipped = 1

/obj/machinery/atmospherics/components/trinary/filter/update_icon_state()
	..()

	if(flipped)
		icon_state = "m"
	else
		icon_state = ""

	if(!powered())
		icon_state += "off"
	else if(node2 && node3 && node1)
		icon_state += on ? "on" : "off"
	else
		icon_state += "off"
		on = FALSE

/obj/machinery/atmospherics/components/trinary/filter/update_underlays()
	if(..())
		underlays.Cut()
		var/turf/T = get_turf(src)
		if(!istype(T))
			return

		add_underlay(T, node1, turn(dir, -180))

		if(flipped)
			add_underlay(T, node2, turn(dir, 90))
		else
			add_underlay(T, node2, turn(dir, -90))

		add_underlay(T, node3, dir)

/obj/machinery/atmospherics/components/trinary/filter/power_change(forced = FALSE)
	if(!..())
		return
	update_icon()

/obj/machinery/atmospherics/components/trinary/filter/process_atmos(seconds)
	..()
	if(!on || !(node1 && node2 && node3) || (stat & (NOPOWER|BROKEN)))
		return

	//Early return
	var/datum/gas_mixture/air1 = src.air1
	if(!air1 || air1.temperature() <= 0)
		return

	var/datum/gas_mixture/air2 = src.air2
	var/datum/gas_mixture/air3 = src.air3

	var/transfer_ratio = transfer_rate / air1.volume

	if(transfer_ratio <= 0)
		return

	// Attempt to transfer the gas.

	// If the main output is full, we try to send filtered output to the side port (air2).
	// If the side output is full, we try to send the non-filtered gases to the main output port (air3).
	// Any gas that can't be moved due to its destination being too full is sent back to the input (air1).

	var/side_output_full = air2.return_pressure() >= MAX_OUTPUT_PRESSURE
	var/main_output_full = air3.return_pressure() >= MAX_OUTPUT_PRESSURE

	// If both output ports are full, there's nothing we can do. Don't bother removing anything from the input.
	if(side_output_full && main_output_full)
		return

	var/datum/gas_mixture/removed = air1.remove_ratio(transfer_ratio)

	if(!removed || !removed.total_moles())
		return

	var/filtering = TRUE
	if(!length(filter_type))
		filtering = FALSE

	// Process if we have a filter set.
	// If no filter is set, we just try to forward everything to air3 to avoid gas being outright lost.
	if(filtering && values_dot(removed.moles, filter_type))
		var/datum/gas_mixture/filtered_out = new

		for(var/gas in removed.moles & filter_type)
			var/datum/gas_mixture/removing = removed.remove_specific_ratio(gas, 1)
			if(removing)
				filtered_out.merge(removing)
		// Send things to the side output if we can, return them to the input if we can't.
		// This means that other gases continue to flow to the main output if the side output is blocked.
		if(side_output_full)
			air1.merge(filtered_out)
		else
			air2.merge(filtered_out)
		// Make sure we don't send any now-empty gas entries to the main output
		removed.garbage_collect()

	// Send things to the main output if we can, return them to the input if we can't.
	// This lets filtered gases continue to flow to the side output in a manner consistent with the main output behavior.
	if(main_output_full)
		air1.merge(removed)
	else
		air3.merge(removed)

	if(!QDELETED(parent1))
		parent1.update = TRUE

	if(!QDELETED(parent2))
		parent2.update = TRUE

	if(!QDELETED(parent3))
		parent3.update = TRUE

	return TRUE

/obj/machinery/atmospherics/components/trinary/filter/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/components/trinary/filter/attack_hand(mob/user)
	if(..())
		return

	if(!allowed(user))
		to_chat(user, span_alert("Access denied."))
		return

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/atmospherics/components/trinary/filter/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AtmosFilter", name)
		ui.open()

/obj/machinery/atmospherics/components/trinary/filter/ui_data(mob/user)
	var/list/data = list()
	data["on"] = on
	data["rate"] = round(transfer_rate)
	data["max_rate"] = round(MAX_TRANSFER_RATE)
	data["filter_types"] = filter_type
	return data

/obj/machinery/atmospherics/components/trinary/filter/ui_act(action, list/params)
	if(..())
		return

	switch(action)
		if("power")
			toggle()
			investigate_log("was turned [on ? "on" : "off"] by [key_name_log(usr)]", INVESTIGATE_ATMOS)
			return TRUE

		if("toggle_filter")
			var/value = text2path(params["val"])
			if(!ispath(value))
				return TRUE
			var/change
			if(value in filter_type)
				filter_type -= value
				change = "removed"
			else
				filter_type[value] = TRUE
				change = "added"
			var/gas_name = GAS_META[META_GAS_NAME][value]
			usr.investigate_log("[change] [gas_name] from the filter type.", INVESTIGATE_ATMOS)
			. = TRUE

		if("rate")
			var/rate = params["rate"]
			if(rate == "max")
				rate = MAX_TRANSFER_RATE
				. = TRUE
			else if(rate == "min")
				rate = 0
				. = TRUE
			else if(text2num(rate) != null)
				rate = text2num(rate)
				. = TRUE
			if(.)
				transfer_rate = clamp(rate, 0, MAX_TRANSFER_RATE)
				investigate_log("was set to [transfer_rate] L/s by [key_name(usr)]", INVESTIGATE_ATMOS)

/obj/machinery/atmospherics/components/trinary/filter/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	. |= ATTACK_CHAIN_SUCCESS
	rename_interactive(user, I)

//FROM MAPS

/obj/machinery/atmospherics/components/trinary/filter/o2
	filter_type = list(/datum/gas/oxygen = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/n2o
	filter_type = list(/datum/gas/nitrous_oxide = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/co2
	filter_type = list(/datum/gas/carbon_dioxide = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/n2
	filter_type = list(/datum/gas/nitrogen = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/flipped/n2o
	filter_type = list(/datum/gas/nitrous_oxide = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/flipped/co2
	filter_type = list(/datum/gas/carbon_dioxide = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/flipped/o2
	filter_type = list(/datum/gas/oxygen = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/flipped/n2
	filter_type = list(/datum/gas/nitrogen = TRUE)

/obj/machinery/atmospherics/components/trinary/filter/flipped/none
	filter_type = list()
