
#define MAX_RATE 10 * ONE_ATMOSPHERE
/// The pump will be siphoning gas.
#define DIRECTION_IN 0
/// The pump will be pumping gas out.
#define DIRECTION_OUT 1

/obj/machinery/portable_atmospherics/scrubber
	name = "Portable Air Scrubber"
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos.dmi'
	icon_state = "pscrubber_off"
	density = TRUE
	volume = 750
	/// Whether the scrubber is switched on or off.
	var/on = FALSE
	/// The volume of gas that can be scrubbed every time `process_atmos()` is called (0.5 seconds).
	var/volume_rate = 101.325
	/// Multiplier with ONE_ATMOSPHERE, if the enviroment pressure is higher than that, the scrubber won't work
	var/overpressure_m = 100
	/// Is this scrubber acting on the 3x3 area around it.
	var/widenet = FALSE
	///List of gases that can be scrubbed
	var/list/scrubbing = list(
		/datum/gas/plasma = TRUE,
		/datum/gas/carbon_dioxide = TRUE,
		/datum/gas/nitrous_oxide = TRUE,
		/datum/gas/bz = TRUE,
		/datum/gas/nitrium = TRUE,
		/datum/gas/tritium = TRUE,
		/datum/gas/hypernoblium = TRUE,
		/datum/gas/water_vapor = TRUE,
		/datum/gas/freon = TRUE,
		/datum/gas/hydrogen = TRUE,
		/datum/gas/healium = TRUE,
		/datum/gas/proto_nitrate = TRUE,
		/datum/gas/zauker = TRUE,
		/datum/gas/halon = TRUE,
		/datum/gas/helium = TRUE,
		/datum/gas/antinoblium = TRUE,
		/datum/gas/miasma = TRUE,
		/datum/gas/agent_b = TRUE,
	)

/obj/machinery/portable_atmospherics/scrubber/emp_act(severity)
	if(stat & (BROKEN|NOPOWER))
		..(severity)
		return

	if(prob(50 / severity))
		on = !on
		update_icon()

	..(severity)

/obj/machinery/portable_atmospherics/scrubber/update_icon_state()
	icon_state = "pscrubber_[on ? "on" : "off"]"

/obj/machinery/portable_atmospherics/scrubber/update_overlays()
	. = ..()
	if(holding)
		. += "scrubber_open"
	if(connected_port)
		. += "scrubber_connector"

/obj/machinery/portable_atmospherics/scrubber/process_atmos()
	..()
	if(!on)
		return
	if(holding)
		scrub(holding.air_contents)
		return

	var/datum/milla_safe/portable_scrubber_scrub/milla = new()
	milla.invoke_async(src)

/datum/milla_safe/portable_scrubber_scrub

/datum/milla_safe/portable_scrubber_scrub/on_run(obj/machinery/portable_atmospherics/scrubber/scrubber)
	var/turf/turf = get_turf(scrubber)
	scrubber.scrub(get_turf_air(turf))
	if(scrubber.widenet)
		for(var/turf/simulated/tile as anything in turf.GetAtmosAdjacentTurfs(alldir = TRUE))
			scrubber.scrub(get_turf_air(tile))

/obj/machinery/portable_atmospherics/scrubber/proc/scrub(datum/gas_mixture/environment)
	if(air_contents.return_pressure() >= overpressure_m * ONE_ATMOSPHERE)
		return FALSE

	var/list/cached_moles = environment.moles

	//contains all of the gas we're sucking out of the tile, gets put into our parent pipenet
	var/datum/gas_mixture/filtered_out = new

	filtered_out.set_temperature(environment.temperature())

	//maximum percentage of the turfs gas we can filter
	var/removal_ratio =  min(1, volume_rate / environment.volume)

	var/total_moles_to_remove = values_dot(cached_moles, scrubbing)

	if(!total_moles_to_remove)//no gases to remove
		return FALSE

	for(var/gas_id in cached_moles & scrubbing)
		var/value = cached_moles[gas_id]
		var/transferred_moles = max(QUANTIZE(value * removal_ratio * (value / total_moles_to_remove)), min(MOLAR_ACCURACY*1000, value))

		filtered_out.moles[gas_id] += transferred_moles
		cached_moles[gas_id] -= transferred_moles

	environment.garbage_collect()
	//Remix the resulting gases
	air_contents.merge(filtered_out)


/obj/machinery/portable_atmospherics/scrubber/return_obj_air()
	RETURN_TYPE(/datum/gas_mixture)
	return air_contents

/obj/machinery/portable_atmospherics/scrubber/return_analyzable_air()
	return air_contents

/obj/machinery/portable_atmospherics/scrubber/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/portable_atmospherics/scrubber/attack_ghost(mob/user)
	return attack_hand(user)

/obj/machinery/portable_atmospherics/scrubber/attack_hand(mob/user)
	if(..())
		return TRUE

	add_fingerprint(user)
	ui_interact(user)
	return

/obj/machinery/portable_atmospherics/scrubber/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PortableScrubber", "Portable Scrubber")
		ui.open()
		ui.set_autoupdate(TRUE)

/obj/machinery/portable_atmospherics/scrubber/ui_data(mob/user)
	var/list/data = list(
		"on" = on,
		"port_connected" = connected_port ? TRUE : FALSE,
		"max_rate" = MAX_RATE,
		"rate" = round(volume_rate, 0.001),
		"tank_pressure" = air_contents.return_pressure() > 0 ? round(air_contents.return_pressure(), 0.001) : 0
	)
	data["hasHypernobCrystal"] = nob_crystal_inserted
	data["reactionSuppressionEnabled"] = suppress_reactions
	if(holding)
		data["has_holding_tank"] = TRUE
		data["holding_tank"] = list("name" = holding.name, "tank_pressure" = holding.air_contents.return_pressure() > 0 ? round(holding.air_contents.return_pressure(), 0.001) : 0)
	else
		data["has_holding_tank"] = FALSE

	return data

/obj/machinery/portable_atmospherics/scrubber/ui_act(action, list/params)
	if(..())
		return

	switch(action)
		if("power")
			on = !on
			update_icon()
			return TRUE

		if("remove_tank")
			if(holding)
				replace_tank(usr, FALSE)
			update_icon()
			return TRUE

		if("set_rate")
			volume_rate = clamp(text2num(params["rate"]), 0, MAX_RATE)
			return TRUE

		if("reaction_suppression")
			if(!nob_crystal_inserted)
				message_admins("[ADMIN_LOOKUPFLW(usr)] tried to toggle reaction suppression on a pipe scrubber without a noblium crystal inside, possible href exploit attempt.")
				return
			suppress_reactions = !suppress_reactions
			message_admins("[ADMIN_LOOKUPFLW(usr)] turned [suppress_reactions ? "on" : "off"] the [src] reaction suppression.")
			usr.investigate_log("turned [suppress_reactions ? "on" : "off"] the [src] reaction suppression.", INVESTIGATE_ATMOS)
			. = TRUE

	add_fingerprint(usr)

/obj/machinery/portable_atmospherics/scrubber/huge
	name = "Huge Air Scrubber"
	icon_state = "scrubber:0"
	anchored = TRUE
	volume = 50000
	volume_rate = 5000
	widenet = 1

	var/global/gid = 1
	var/id = 0
	var/stationary = 0

/obj/machinery/portable_atmospherics/scrubber/huge/Initialize(mapload)
	. = ..()

	id = gid
	gid++

	name = "[name] (ID [id])"

/obj/machinery/portable_atmospherics/scrubber/huge/attack_hand(mob/user)
	to_chat(usr, span_warning("You can't directly interact with this machine. Use the area atmos computer."))

/obj/machinery/portable_atmospherics/scrubber/huge/update_icon_state()
	icon_state = "scrubber:[on]"

/obj/machinery/portable_atmospherics/scrubber/huge/update_overlays()
	. = list()

/obj/machinery/portable_atmospherics/scrubber/huge/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(stationary)
		to_chat(user, span_warning("The bolts are too tight for you to unscrew!"))
		return
	if(on)
		to_chat(user, span_warning("Turn it off first!"))
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	set_anchored(!anchored)
	to_chat(user, span_notice("You [anchored ? "wrench" : "unwrench"] [src]."))

/obj/machinery/portable_atmospherics/scrubber/huge/stationary
	name = "Stationary Air Scrubber"
	stationary = 1

#undef MAX_RATE
#undef DIRECTION_IN
#undef DIRECTION_OUT
