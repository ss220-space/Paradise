/obj/machinery/atmospherics/binary
	initialize_directions = SOUTH|NORTH

	layer = GAS_PIPE_VISIBLE_LAYER + GAS_PUMP_OFFSET
	layer_offset = GAS_PUMP_OFFSET

	var/datum/gas_mixture/air1
	var/datum/gas_mixture/air2

	var/obj/machinery/atmospherics/node1
	var/obj/machinery/atmospherics/node2

	var/datum/pipeline/parent1
	var/datum/pipeline/parent2

/obj/machinery/atmospherics/binary/Initialize(mapload)
	. = ..()
	switch(dir)
		if(NORTH, SOUTH)
			initialize_directions = NORTH|SOUTH
		if(EAST, WEST)
			initialize_directions = EAST|WEST

	air1 = new
	air2 = new

	air1.volume = 200
	air2.volume = 200


/obj/machinery/atmospherics/binary/Destroy()
	if(node1)
		node1.disconnect(src)
		node1 = null
		nullifyPipenet(parent1)
	if(node2)
		node2.disconnect(src)
		node2 = null
		nullifyPipenet(parent2)
	return ..()

/obj/machinery/atmospherics/binary/default_change_direction_wrench(mob/user, obj/item/wrench/W)
	if(..())
		switch(dir)
			if(NORTH, SOUTH)
				initialize_directions = NORTH|SOUTH
			if(EAST, WEST)
				initialize_directions = EAST|WEST
		if(node1)
			node1.disconnect(src)
		node1 = null
		if(node2)
			node2.disconnect(src)
		node2 = null
		nullifyPipenet(parent1)
		nullifyPipenet(parent2)
		atmos_init()
		if(node1)
			node1.atmos_init()
			node1.addMember(src)
		if(node2)
			node2.atmos_init()
			node2.addMember(src)
		build_network()
		. = 1

/obj/machinery/atmospherics/binary/atmos_init()
	..()
	var/node2_connect = dir
	var/node1_connect = turn(dir, 180)

	for(var/obj/machinery/atmospherics/target in get_step(src,node1_connect))
		if(target.initialize_directions & get_dir(target,src))
			var/c = check_connect_types(target,src)
			if(c)
				target.connected_to = c
				connected_to = c
				node1 = target
				break

	for(var/obj/machinery/atmospherics/target in get_step(src,node2_connect))
		if(target.initialize_directions & get_dir(target,src))
			var/c = check_connect_types(target,src)
			if(c)
				target.connected_to = c
				connected_to = c
				node2 = target
				break

	update_icon()
	update_underlays()

/obj/machinery/atmospherics/binary/build_network()
	if(!parent1 && node1)
		parent1 = new /datum/pipeline()
		parent1.build_pipeline(src)

	if(!parent2 && node2)
		parent2 = new /datum/pipeline()
		parent2.build_pipeline(src)
	..()

/obj/machinery/atmospherics/binary/disconnect(obj/machinery/atmospherics/reference)
	// The pipe on that side is gone, the pipenet it was on keeps going without that side
	if(reference == node1)
		node1 = null
		if(istype(reference, /obj/machinery/atmospherics/pipe))
			var/datum/pipeline/old = parent1
			parent1 = null
			old?.machine_side_left(src, air1)
	else if(reference == node2)
		node2 = null
		if(istype(reference, /obj/machinery/atmospherics/pipe))
			var/datum/pipeline/old = parent2
			parent2 = null
			old?.machine_side_left(src, air2)
	if((!parent1 || !parent2) && !QDELETED(src))
		build_network()
	update_icon()

/obj/machinery/atmospherics/binary/nullifyPipenet(datum/pipeline/P)
	..()
	if(!P)
		return
	if(P == parent1)
		parent1.other_airs -= air1
		parent1 = null
	else if(P == parent2)
		parent2.other_airs -= air2
		parent2 = null

/obj/machinery/atmospherics/binary/returnPipenetAir(datum/pipeline/P)
	if(P == parent1)
		return air1
	else if(P == parent2)
		return air2

/obj/machinery/atmospherics/binary/pipeline_expansion(datum/pipeline/P)
	if(P)
		if(parent1 == P)
			return list(node1)
		else if(parent2 == P)
			return list(node2)
	else
		return list(node1, node2)

/obj/machinery/atmospherics/binary/setPipenet(datum/pipeline/P, obj/machinery/atmospherics/A)
	if(A == node1)
		parent1 = P
	else if(A == node2)
		parent2 = P

/obj/machinery/atmospherics/binary/returnPipenet(obj/machinery/atmospherics/A)
	if(A == node1)
		return parent1
	else if(A == node2)
		return parent2

/obj/machinery/atmospherics/binary/return_pipenets()
	return list(parent1, parent2)

/obj/machinery/atmospherics/binary/replacePipenet(datum/pipeline/Old, datum/pipeline/New)
	if(Old == parent1)
		parent1 = New
	else if(Old == parent2)
		parent2 = New

/obj/machinery/atmospherics/binary/unsafe_pressure_release(mob/user, pressures)
	..()

	var/turf/T = get_turf(src)
	if(T)
		//Remove the gas from air1+air2 and assume it
		var/lost = pressures * CELL_VOLUME / (air1.temperature() * R_IDEAL_GAS_EQUATION)
		lost += pressures * CELL_VOLUME / (air2.temperature() * R_IDEAL_GAS_EQUATION)
		var/shared_loss = lost / 2

		var/datum/gas_mixture/to_release = air1.remove(shared_loss)
		to_release.merge(air2.remove(shared_loss))
		T.blind_release_air(to_release)

/**
 * Handles machinery deconstruction and unsafe pressure release
 */
/obj/machinery/atmospherics/binary/proc/crowbar_deconstruction_act(mob/living/user, obj/item/tool, internal_pressure = 0)
	if(!panel_open)
		balloon_alert(user, "open panel!")
		return ITEM_INTERACT_SUCCESS

	var/unsafe_wrenching = FALSE
	var/filled_pipe = FALSE
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/environment_air = location.get_air()

	var/datum/gas_mixture/inside_air = air1
	if(inside_air.total_moles() > 0 || internal_pressure)
		filled_pipe = TRUE
	if(!node1 || (istype(node1, /obj/machinery/atmospherics/unary/portables_connector)))
		internal_pressure = internal_pressure > air1.return_pressure() ? internal_pressure : air1.return_pressure()

	inside_air = air2
	if(inside_air.total_moles() > 0 || internal_pressure)
		filled_pipe = TRUE
	if(!node2 || (istype(node2, /obj/machinery/atmospherics/unary/portables_connector)))
		internal_pressure = internal_pressure > air2.return_pressure() ? internal_pressure : air2.return_pressure()


	if(!filled_pipe)
		return default_deconstruction_crowbar(user, tool)

	to_chat(user, span_notice("You begin to unfasten \the [src]..."))

	internal_pressure -= environment_air.return_pressure()

	if(internal_pressure > 2 * ONE_ATMOSPHERE)
		to_chat(user, span_warning("As you begin deconstructing \the [src] a gush of air blows in your face... maybe you should reconsider?"))
		unsafe_wrenching = TRUE

	if(!do_after(user, 2 SECONDS, src))
		return
	if(unsafe_wrenching)
		unsafe_pressure_release(user, internal_pressure)
	tool.play_tool_sound(src, 50)
	deconstruct(TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/atmospherics/binary/return_analyzable_air()
	return list(air1, air2)
