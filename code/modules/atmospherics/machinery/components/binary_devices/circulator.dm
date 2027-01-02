#define CIRC_LEFT WEST

// Creating a custom circulator pipe subtype to be delivered through cargo
/obj/item/pipe/circulator
	name = "circulator/heat exchanger fitting"

/obj/item/pipe/circulator/Initialize(mapload)
	var/obj/machinery/atmospherics/components/binary/circulator/C = new /obj/machinery/atmospherics/components/binary/circulator(null)
	. = ..(mapload, make_from = C)

/obj/machinery/atmospherics/components/binary/circulator
	name = "circulator/heat exchanger"
	desc = "A gas circulator pump and heat exchanger. Its input port is on the south side, and its output port is on the north side."
	icon_state = "circ1-off"
	pipe_flags = PIPING_ONE_PER_TURF | PIPING_DEFAULT_LAYER_ONLY
	vent_movement = VENTCRAWL_CAN_SEE
	density = TRUE
	can_unwrench = TRUE
	var/active = FALSE
	var/last_pressure_delta = 0
	var/flipped = 0
	/// Which circulator mode we are on, the generator requires one of each to work.
	var/mode = CIRCULATOR_HOT
	/// The generator we are connected to.
	var/obj/machinery/power/thermoelectric_generator/generator

	var/light_range_on = 1
	var/light_power_on = 0.1 //just dont want it to be culled by byond.

//default cold circ for mappers
/obj/machinery/atmospherics/components/binary/circulator/cold
	mode = CIRCULATOR_COLD

/obj/machinery/atmospherics/components/binary/circulator/Destroy()
	if(generator)
		disconnectFromGenerator()
	return ..()

/obj/machinery/atmospherics/components/binary/circulator/proc/return_transfer_air()

	var/datum/gas_mixture/air1 = airs[1]
	var/datum/gas_mixture/air2 = airs[2]

	var/output_starting_pressure = air1.return_pressure()
	var/input_starting_pressure = air2.return_pressure()

	if(output_starting_pressure >= input_starting_pressure-10)
		//Need at least 10 KPa difference to overcome friction in the mechanism
		last_pressure_delta = 0
		return null

	var/air2_temperature = air2.temperature()
	//Calculate necessary moles to transfer using PV = nRT
	if(air2_temperature <= 0)
		last_pressure_delta = 0

		return
	var/pressure_delta = (input_starting_pressure - output_starting_pressure) / 2
	var/transfer_moles = (pressure_delta * air1.volume) / (air2_temperature * R_IDEAL_GAS_EQUATION)
	last_pressure_delta = pressure_delta
	//Actually transfer the gas
	var/datum/gas_mixture/removed = air2.remove(transfer_moles)
	update_parents()
	return removed

/obj/machinery/atmospherics/components/binary/circulator/process_atmos()
	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/components/binary/circulator/update_icon_state()
	. = ..()
	if(!is_operational)
		icon_state = "circ[flipped]-p"
		return

	if(last_pressure_delta > 0)
		if(last_pressure_delta > ONE_ATMOSPHERE)
			icon_state = "circ[flipped]-run"
		else
			icon_state = "circ[flipped]-slow"
	else
		icon_state = "circ[flipped]-off"

/obj/machinery/atmospherics/components/binary/circulator/update_overlays()
	. = ..()
	add_overlay("panel_[panel_open]")

	if(!is_operational)
		return

	if(last_pressure_delta > 0)
		if(last_pressure_delta > ONE_ATMOSPHERE)
			add_overlay(emissive_appearance(icon, "emit[flipped]-run", src, alpha = src.alpha))
		else
			add_overlay(emissive_appearance(icon, "emit[flipped]-slow", src, alpha = src.alpha))
	else
		add_overlay(emissive_appearance(icon,"emit[flipped]-off", src, alpha = src.alpha))

/obj/machinery/atmospherics/components/binary/circulator/wrench_act(mob/living/user, obj/item/I)
	if(!panel_open)
		balloon_alert(user, "open the panel!")
		return
	set_anchored(!anchored)
	I.play_tool_sound(src)
	if(generator)
		disconnectFromGenerator()
	balloon_alert(user, "[anchored ? "secure" : "unsecure"]")

	var/obj/machinery/atmospherics/node1 = nodes[1]
	var/obj/machinery/atmospherics/node2 = nodes[2]

	if(node1)
		node1.disconnect(src)
		nodes[1] = null
		if(parents[1])
			nullify_pipenet(parents[1])

	if(node2)
		node2.disconnect(src)
		nodes[2] = null
		if(parents[2])
			nullify_pipenet(parents[2])

	if(anchored)
		set_init_directions()
		atmos_init()
		node1 = nodes[1]
		if(node1)
			node1.atmos_init()
			node1.add_member(src)
		node2 = nodes[2]
		if(node2)
			node2.atmos_init()
			node2.add_member(src)
		SSair.add_to_rebuild_queue(src)

	return TRUE

/obj/machinery/atmospherics/components/binary/circulator/set_init_directions()
	switch(dir)
		if(NORTH, SOUTH)
			initialize_directions = EAST|WEST
		if(EAST, WEST)
			initialize_directions = NORTH|SOUTH

/obj/machinery/atmospherics/components/binary/circulator/get_node_connects()
	if(flipped)
		return list(turn(dir, 270), turn(dir, 90))
	return list(turn(dir, 90), turn(dir, 270))

/obj/machinery/atmospherics/components/binary/circulator/can_be_node(obj/machinery/atmospherics/target)
	if(anchored)
		return ..(target)
	return FALSE

/obj/machinery/atmospherics/components/binary/circulator/multitool_act(mob/living/user, obj/item/I)
	if(generator)
		disconnectFromGenerator()
	mode = !mode
	balloon_alert(user, "set to [mode ? "cold" : "hot"]")
	return TRUE

/obj/machinery/atmospherics/components/binary/circulator/screwdriver_act(mob/user, obj/item/I)
	if(!anchored)
		balloon_alert(user, "anchor it down!")
		return
	toggle_panel_open()
	I.play_tool_sound(src)
	balloon_alert(user, "panel [panel_open ? "open" : "closed"]")
	return TRUE

/obj/machinery/atmospherics/components/binary/circulator/crowbar_act(mob/user, obj/item/I)
	if(default_deconstruction_crowbar(user, I))
		return TRUE
	return ..()

/obj/machinery/atmospherics/components/binary/circulator/on_deconstruction(disassembled)
	if(generator)
		disconnectFromGenerator()
	return ..()

/obj/machinery/atmospherics/components/binary/circulator/proc/disconnectFromGenerator()
	if(mode)
		generator.cold_circ = null
	else
		generator.hot_circ = null
	generator.update_appearance(UPDATE_ICON)
	generator = null

/obj/machinery/atmospherics/components/binary/circulator/set_piping_layer(new_layer)
	..()
	pixel_x = 0
	pixel_y = 0

/obj/machinery/atmospherics/components/binary/circulator/power_change()
	. = ..()
	if(is_operational)
		set_light(light_range_on, light_power_on)
	else
		set_light(0)
	update_appearance(UPDATE_ICON)
