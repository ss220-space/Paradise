/datum/pipeline
	/// The gases contained within this pipeline
	var/datum/gas_mixture/air
	/// The gas_mixtures of objects directly connected to this pipeline
	var/list/datum/gas_mixture/other_airs

	var/list/obj/machinery/atmospherics/pipe/members
	var/list/obj/machinery/atmospherics/components/other_atmos_machines
	/// List of other_atmos_machines that have custom_reconcilation set
	/// We're essentially caching this to avoid needing to filter over it when processing our machines
	var/list/obj/machinery/atmospherics/components/require_custom_reconcilation

	/// The weighted color blend of the gas mixture in this pipeline
	var/gasmix_color
	/// A named list of icon_file:overlay_object that gets automatically colored when the gasmix_color updates
	var/list/gas_visuals

	///Should we equalize air amoung all our members?
	var/update = TRUE
	///Is this pipeline being reconstructed?
	var/building = FALSE
	var/alert_pressure = 0

/datum/pipeline/New()
	other_airs = list()
	members = list()
	other_atmos_machines = list()
	require_custom_reconcilation = list()
	gas_visuals = list()
	SSair.networks += src

/datum/pipeline/Destroy()
	SSair.networks -= src
	if(building)
		SSair.remove_from_expansion(src)
	if(air?.volume)
		temporarily_store_air()
	for(var/obj/machinery/atmospherics/pipe/considered_pipe in members)
		considered_pipe.replace_pipenet(considered_pipe.parent, null)
		if(QDELETED(considered_pipe))
			continue
		SSair.add_to_rebuild_queue(considered_pipe)
	for(var/obj/machinery/atmospherics/components/considered_component in other_atmos_machines)
		considered_component.nullify_pipenet(src)
	return ..()

/datum/pipeline/process()
	if(!update || building)
		return
	reconcile_air()
	//Only react if the mix has changed, and don't keep updating if it hasn't
	update = air.react(src)
	CalculateGasmixColor(air)

/datum/pipeline/proc/set_air(datum/gas_mixture/new_air)
	if(new_air == air)
		return
	air = new_air
	CalculateGasmixColor(air)

///Preps a pipeline for rebuilding, insterts it into the rebuild queue
/datum/pipeline/proc/build_pipeline(obj/machinery/atmospherics/base)
	building = TRUE
	var/volume = 0
	if(istype(base, /obj/machinery/atmospherics/pipe))
		var/obj/machinery/atmospherics/pipe/considered_pipe = base
		volume = considered_pipe.volume
		alert_pressure = considered_pipe.alert_pressure
		members += considered_pipe
		if(considered_pipe.air_temporary)
			set_air(considered_pipe.air_temporary)
			considered_pipe.air_temporary = null
	else
		add_machinery_member(base)

	if(!air)
		set_air(new /datum/gas_mixture)

	air.volume = volume
	SSair.add_to_expansion(src, base)

///Has the same effect as build_pipeline(), but this doesn't queue its work, so overrun abounds. It's useful for the pregame
/datum/pipeline/proc/build_pipeline_blocking(obj/machinery/atmospherics/base)
	var/volume = 0
	if(istype(base, /obj/machinery/atmospherics/pipe))
		var/obj/machinery/atmospherics/pipe/considered_pipe = base
		volume = considered_pipe.volume
		members += considered_pipe
		if(considered_pipe.air_temporary)
			set_air(considered_pipe.air_temporary)
			considered_pipe.air_temporary = null
	else
		add_machinery_member(base)

	if(!air)
		set_air(new /datum/gas_mixture)
	var/list/possible_expansions = list(base)
	while(possible_expansions.len)
		for(var/obj/machinery/atmospherics/borderline in possible_expansions)
			var/list/result = borderline.pipeline_expansion(src)
			if(!result?.len)
				possible_expansions -= borderline
				continue
			for(var/obj/machinery/atmospherics/considered_device in result)
				if(!istype(considered_device, /obj/machinery/atmospherics/pipe))
					considered_device.set_pipenet(src, borderline)
					add_machinery_member(considered_device)
					continue
				var/obj/machinery/atmospherics/pipe/item = considered_device
				if(members.Find(item))
					continue
				if(item.parent)
					var/static/pipenetwarnings = 10
					if(pipenetwarnings > 0)
						//log_mapping("build_pipeline(): [item.type] added to a pipenet while still having one. (pipes leading to the same spot stacking in one turf) around [AREACOORD(item)].")
						pipenetwarnings--
						//if(pipenetwarnings == 0)
							//log_mapping("build_pipeline(): further messages about pipenets will be suppressed")

				members += item
				possible_expansions += item

				volume += item.volume
				alert_pressure = min(alert_pressure, item.alert_pressure)
				item.replace_pipenet(item.parent, src)

				if(item.air_temporary)
					air.merge(item.air_temporary)
					item.air_temporary = null

			possible_expansions -= borderline

	air.volume = volume

/**
	 *  For a machine to properly "connect" to a pipeline and share gases,
	 *  the pipeline needs to acknowledge a gas mixture as its member.
	 *  This is currently handled by the other_airs list in the pipeline datum.
	 *
	 *	Other_airs itself is populated by gas mixtures through the parents list that each machineries have.
	 *	This parents list is populated when a machinery calls update_parents and is then added into the queue by the controller.
	 */

/datum/pipeline/proc/add_machinery_member(obj/machinery/atmospherics/components/considered_component)
	other_atmos_machines |= considered_component
	if(considered_component.custom_reconcilation)
		require_custom_reconcilation |= considered_component
	var/list/returned_airs = considered_component.return_pipenet_airs(src)
	if (!length(returned_airs) || (null in returned_airs))
		stack_trace("addMachineryMember: Nonexistent (empty list) or null machinery gasmix added to pipeline datum from [considered_component] \
		which is of type [considered_component.type]. Nearby: ([considered_component.x], [considered_component.y], [considered_component.z])")
	other_airs |= returned_airs

/datum/pipeline/proc/add_member(obj/machinery/atmospherics/reference_device, obj/machinery/atmospherics/device_to_add)
	if(!istype(reference_device, /obj/machinery/atmospherics/pipe))
		reference_device.set_pipenet(src, device_to_add)
		add_machinery_member(reference_device)
	else
		var/obj/machinery/atmospherics/pipe/reference_pipe = reference_device
		if(reference_pipe.parent)
			merge(reference_pipe.parent)
		reference_pipe.replace_pipenet(reference_pipe.parent, src)
		var/list/adjacent = reference_pipe.pipeline_expansion()
		for(var/obj/machinery/atmospherics/pipe/adjacent_pipe in adjacent)
			if(adjacent_pipe.parent == src)
				continue
			var/datum/pipeline/parent_pipeline = adjacent_pipe.parent
			merge(parent_pipeline)
		if(!members.Find(reference_pipe))
			members += reference_pipe
			air.volume += reference_pipe.volume

/datum/pipeline/proc/merge(datum/pipeline/parent_pipeline)
	if(parent_pipeline == src)
		return
	air.volume += parent_pipeline.air.volume
	members.Add(parent_pipeline.members)
	for(var/obj/machinery/atmospherics/pipe/reference_pipe in parent_pipeline.members)
		reference_pipe.replace_pipenet(reference_pipe.parent, src)
	air.merge(parent_pipeline.air)
	for(var/obj/machinery/atmospherics/components/reference_component in parent_pipeline.other_atmos_machines)
		reference_component.replace_pipenet(parent_pipeline, src)
		if(reference_component.custom_reconcilation)
			require_custom_reconcilation |= reference_component
	other_atmos_machines |= parent_pipeline.other_atmos_machines
	other_airs |= parent_pipeline.other_airs
	parent_pipeline.members.Cut()
	parent_pipeline.other_atmos_machines.Cut()
	parent_pipeline.require_custom_reconcilation.Cut()
	update = TRUE
	qdel(parent_pipeline)


/obj/machinery/atmospherics/proc/add_member(obj/machinery/atmospherics/considered_device)
	return

/obj/machinery/atmospherics/pipe/add_member(obj/machinery/atmospherics/considered_device)
	parent.add_member(considered_device, src)

/obj/machinery/atmospherics/components/add_member(obj/machinery/atmospherics/considered_device)
	var/datum/pipeline/device_pipeline = return_pipenet(considered_device)
	if(!device_pipeline)
		CRASH("null.add_member() called by [type] on [COORD(src)]")
	device_pipeline.add_member(considered_device, src)


/datum/pipeline/proc/temporarily_store_air()
	//Update individual gas_mixtures by volume ratio

	for(var/obj/machinery/atmospherics/pipe/member in members)
		var/datum/gas_mixture/new_air = new
		new_air.volume = member.volume
		new_air.copy_from_ratio(air, member.volume / air.volume)

		new_air.set_temperature(air.temperature())
		member.air_temporary = new_air

/datum/pipeline/proc/return_air()
	. = other_airs + air
	if(list_clear_nulls(.))
		stack_trace("[src] has one or more null gas mixtures, which may cause bugs. Null mixtures will not be considered in reconcile_air().")

/datum/pipeline/proc/temperature_interact(turf/target, share_volume, thermal_conductivity)
	var/datum/milla_safe/pipeline_temperature_interact/milla = new()
	milla.invoke_async(src, target, share_volume, thermal_conductivity)

/datum/milla_safe/pipeline_temperature_interact

/datum/milla_safe/pipeline_temperature_interact/on_run(datum/pipeline/pipeline, turf/target, share_volume, thermal_conductivity)
	var/datum/gas_mixture/environment = get_turf_air(target)

	var/total_heat_capacity = pipeline.air.heat_capacity()
	var/partial_heat_capacity = total_heat_capacity * (share_volume / pipeline.air.volume)

	var/turf_temperature = target.GetTemperature()
	var/turf_heat_capacity = target.GetHeatCapacity()

	if(turf_heat_capacity <= 0 || partial_heat_capacity <= 0)
		return TRUE

	var/delta_temperature = pipeline.air.temperature() - turf_temperature

	var/heat = thermal_conductivity * CALCULATE_CONDUCTION_ENERGY(delta_temperature, partial_heat_capacity, turf_heat_capacity)

	if(!IS_IN_BOUNDS(heat, -1e10, 1e10))
		CRASH("Sharing [partial_heat_capacity] @ [pipeline.air.temperature()]K with [turf_heat_capacity] @ [turf_temperature]K produced out-of-bounds heat transfer [heat]!")

	pipeline.air.set_temperature(pipeline.air.temperature() - heat / total_heat_capacity)

	if(issimulatedturf(target))
		var/turf/simulated/modeled_location = target

		if(modeled_location.blocks_air)
			modeled_location.temperature += heat / modeled_location.heat_capacity
			modeled_location.temperature_expose(pipeline.air, modeled_location.temperature)
		else
			var/sharer_heat_capacity = environment.heat_capacity()

			if(sharer_heat_capacity > 0)
				environment.set_temperature(environment.temperature() + heat / sharer_heat_capacity)


	pipeline.update = TRUE

/*
/datum/pipeline/proc/reconcile_air()
	var/list/datum/gas_mixture/gas_mixtures = list()
	var/list/datum/pipeline/pipelines = list()
	pipelines += src

	for(var/i = 1; i <= length(pipelines); i++)
		var/datum/pipeline/pipeline = pipelines[i]

		if(QDELETED(pipeline) || isnull(pipeline.air))
			continue

		gas_mixtures += pipeline.air
		gas_mixtures += pipeline.other_airs

		for(var/atom/atm as anything in pipeline.other_atmosmch)
			if(QDELETED(atm))
				continue

			if(istype(atm, /obj/machinery/atmospherics/components/binary/valve))
				var/obj/machinery/atmospherics/components/binary/valve/valve = atm
				if(valve.open)
					pipelines |= valve.parent1
					pipelines |= valve.parent2
				continue

			if(istype(atm, /obj/machinery/atmospherics/components/unary/portables_connector))
				var/obj/machinery/atmospherics/components/unary/portables_connector/connector = atm
				if(connector.connected_device)
					gas_mixtures += connector.portableConnectorReturnAir()
				continue

			if(istype(atm, /obj/machinery/atmospherics/components/trinary/tvalve))
				var/obj/machinery/atmospherics/components/trinary/tvalve/triple_valve = atm
				if(!triple_valve.state)
					if(src != triple_valve.parent2) // otherwise dc'd side connects to both other sides!
						pipelines |= triple_valve.parent1
						pipelines |= triple_valve.parent3
				else
					if(src != triple_valve.parent3)
						pipelines |= triple_valve.parent1
						pipelines |= triple_valve.parent2
*/

/// Called when the pipenet needs to update and mix together all the air mixes
/datum/pipeline/proc/reconcile_air()
	var/list/datum/gas_mixture/gas_mixture_list = list()
	var/list/datum/pipeline/pipeline_list = list()
	pipeline_list += src

	for(var/i = 1; i <= length(pipeline_list); i++) //can't do a for-each here because we may add to the list within the loop
		var/datum/pipeline/pipeline = pipeline_list[i]
		if(!pipeline)
			continue
		gas_mixture_list += pipeline.other_airs
		gas_mixture_list += pipeline.air
		for(var/obj/machinery/atmospherics/components/atmos_machine as anything in pipeline.require_custom_reconcilation)
			pipeline_list |= atmos_machine.return_pipenets_for_reconcilation(src)
			gas_mixture_list += atmos_machine.return_airs_for_reconcilation(src)

	if(length(members))
		share_many_airs(gas_mixture_list, members[1])
	else if(length(other_atmos_machines))
		share_many_airs(gas_mixture_list, other_atmos_machines[1])
	// If neither has anything, GL will have no volumen, so nothing to share.


//--------------------
// GAS VISUALS STUFF
//
// Gas visuals use direct color + alpha on the gas_visual object rather than
// a color filter + KEEP_APART.
// Color filters are expensive.
// KEEP_APART forces a separate render.

/**
 * Used to create and/or get the gas visual overlay created using the given icon file.
 * The color is automatically kept up to date and expected to be used as a vis_contents object.
 */
/datum/pipeline/proc/GetGasVisual(icon/icon_file)
	if(gas_visuals[icon_file])
		return gas_visuals[icon_file]

	var/obj/effect/abstract/gas_visual/new_overlay = new
	new_overlay.icon = icon_file
	new_overlay.ChangeColor(gasmix_color)

	gas_visuals[icon_file] = new_overlay
	return new_overlay

/// Called when the gasmix color has changed and the gas visuals need to be updated.
/datum/pipeline/proc/UpdateGasVisuals()
	for(var/icon/source as anything in gas_visuals)
		var/obj/effect/abstract/gas_visual/overlay = gas_visuals[source]
		overlay.ChangeColor(gasmix_color)

/// After updating, this proc handles looking at the new gas mixture and blends the colors together according to percentage of the gas mix.
/datum/pipeline/proc/CalculateGasmixColor(datum/gas_mixture/source)
	SIGNAL_HANDLER

	var/current_weight = 0
	var/current_color
	for(var/datum/gas/gas_path as anything in air.moles)
		var/gas_weight = air.moles[gas_path]
		if(!gas_weight)
			continue
		var/gas_color = initial(gas_path.primary_color)
		current_weight += gas_weight
		if(!current_color)
			current_color = gas_color
		else
			current_color = BlendHSV(current_color, gas_color, gas_weight / current_weight)

	if(!current_color)
		current_color = COLOR_BLACK
	else
		// Empty weight is prety much arbitrary, just tuned to make the color change from black reasonably quickly without hitting max color immediately
		var/empty_weight = (air.volume * 1.5 - current_weight) / 10
		if(empty_weight > 0)
			current_color = BlendHSV(COLOR_BLACK, current_color, current_weight / (empty_weight + current_weight))

	if(gasmix_color != current_color)
		gasmix_color = current_color
		UpdateGasVisuals()

/obj/effect/abstract/gas_visual
	appearance_flags = RESET_COLOR
	vis_flags = VIS_INHERIT_ICON_STATE | VIS_INHERIT_LAYER | VIS_INHERIT_PLANE | VIS_INHERIT_ID
	color = COLOR_BLACK

/obj/effect/abstract/gas_visual/proc/ChangeColor(new_color)
	if(!new_color)
		new_color = COLOR_BLACK
	animate(src, color = new_color, time = 0.5 SECONDS)

//TODO Pipe critical pressure
/*
/datum/pipeline/think()//This use to be called called from the pipe networks
	//Check to see if pressure is within acceptable limits
	var/pressure = air.return_pressure()
	if(pressure > alert_pressure)
		for(var/obj/machinery/atmospherics/pipe/member in members)
			if(!member.check_pressure(pressure))
				members.Remove(member)
				break //Only delete 1 pipe per process

	set_next_think(world.time + 1.5 SECONDS)
*/
