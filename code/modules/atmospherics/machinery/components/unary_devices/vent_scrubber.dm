#define SCRUBBER_IDLE_POWER_USAGE 10

/obj/machinery/atmospherics/components/unary/vent_scrubber
	icon_state = "scrub_map-3"

	name = "air scrubber"
	desc = "Has a valve and pump attached to it."
	construction_type = /obj/item/pipe/directional/scrubber
	use_power = IDLE_POWER_USE
	idle_power_usage = BASE_MACHINE_IDLE_CONSUMPTION * 0.1
	active_power_usage = BASE_MACHINE_ACTIVE_CONSUMPTION * 0.15
	can_unwrench = TRUE
	welded = FALSE
	weldable = TRUE
	layer = GAS_SCRUBBER_LAYER
	hide = TRUE
	shift_underlay_only = FALSE
	pipe_state = "scrubber"
	has_cap_visuals = TRUE
	vent_movement = VENTCRAWL_ALLOWED | VENTCRAWL_CAN_SEE | VENTCRAWL_ENTRANCE_ALLOWED
	processing_flags = NONE
	interaction_flags_click = NEED_VENTCRAWL

	///The mode of the scrubber (ATMOS_DIRECTION_SCRUBBING or ATMOS_DIRECTION_SIPHONING)
	var/scrubbing = ATMOS_DIRECTION_SCRUBBING
	///The list of gases we are filtering
	var/list/filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	///Rate of the scrubber to remove gases from the air
	var/volume_rate = 200
	///is this scrubber acting on the 3x3 area around it.
	var/widenet = FALSE
	///List of the turfs near the scrubber, used for widenet
	var/list/turf/adjacent_turfs = list()
	///The area this scrubber is assigned to
	var/area/assigned_area

	COOLDOWN_DECLARE(check_turfs_cooldown)

	var/static/list/gas_power_costs = list(
		/datum/gas/oxygen = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/nitrogen = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/carbon_dioxide = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/plasma = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/nitrous_oxide = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/hydrogen = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/water_vapor = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/tritium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/bz = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/pluoxium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/miasma = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/freon = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/nitrium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/healium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/proto_nitrate = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/zauker = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/halon = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/helium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/antinoblium = SCRUBBER_IDLE_POWER_USAGE,
		/datum/gas/hypernoblium = SCRUBBER_IDLE_POWER_USAGE
	)


/obj/machinery/atmospherics/components/unary/vent_scrubber/Initialize(mapload)
	. = ..()
	for(var/to_filter in filter_types)
		if(istext(to_filter))
			filter_types -= to_filter
			filter_types[gas_id2path(to_filter)] = TRUE

	assign_to_area()

/obj/machinery/atmospherics/components/unary/vent_scrubber/Destroy()
	disconnect_from_area()
	adjacent_turfs.Cut()
	return ..()

/obj/machinery/atmospherics/components/unary/vent_scrubber/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()

	var/area/old_area = get_area(old_loc)
	var/area/new_area = get_area(src)

	if (old_area == new_area)
		return

	disconnect_from_area(old_area)
	assign_to_area(new_area)

/obj/machinery/atmospherics/components/unary/vent_scrubber/on_enter_area(datum/source, area/area_to_register)
	assign_to_area(area_to_register)
	return ..()

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/assign_to_area(area/target_area = get_area(src))
	//this scrubber is already assigned to an area. Unassign it from here first before reassigning it to an new area
	if(isnull(target_area) || !isnull(assigned_area))
		return
	assigned_area = target_area
	assigned_area.air_scrubs += src
	update_appearance(UPDATE_NAME)

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/disconnect_from_area(area/target_area = get_area(src))
	//you cannot unassign from an area we never were assigned to
	if(isnull(target_area) || assigned_area != target_area)
		return
	assigned_area.air_scrubs -= src
	assigned_area = null

/obj/machinery/atmospherics/components/unary/vent_scrubber/on_exit_area(datum/source, area/area_to_unregister)
	. = ..()
	disconnect_from_area(area_to_unregister)

///remove a gas or list of gases from our filter_types.used so that the scrubber can check if its supposed to be processing after each change
/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/remove_filters(filter_or_filters)
	if(!islist(filter_or_filters))
		filter_or_filters = list(filter_or_filters)

	for(var/gas_to_filter in filter_or_filters)
		var/translated_gas = istext(gas_to_filter) ? gas_id2path(gas_to_filter) : gas_to_filter

		if(ispath(translated_gas, /datum/gas))
			filter_types -= translated_gas
			continue

	return TRUE

// WARNING: This proc takes untrusted user input from toggle_filter in air alarm's ui_act
/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/toggle_filters(filter_or_filters)
	if(!islist(filter_or_filters))
		filter_or_filters = list(filter_or_filters)

	for(var/gas_to_filter in filter_or_filters)
		var/translated_gas = istext(gas_to_filter) ? gas_id2path(gas_to_filter) : gas_to_filter

		if(ispath(translated_gas, /datum/gas))
			if(translated_gas in filter_types)
				filter_types -= translated_gas
			else
				filter_types[translated_gas] = TRUE
	return TRUE

/obj/machinery/atmospherics/components/unary/vent_scrubber/atmos_init()
	..()
	check_turfs()

/obj/machinery/atmospherics/components/unary/vent_scrubber/update_icon_nopipes()
	cut_overlays()
	if(underfloor_state)
		var/image/cap = get_pipe_image(icon, "scrub_cap", initialize_directions)
		add_overlay(cap)
	else
		PIPING_LAYER_SHIFT(src, PIPING_LAYER_DEFAULT)

	if(welded)
		icon_state = "scrub_welded"
		return

	if(!nodes[1] || !on || !is_operational)
		icon_state = "scrub_off"
		return

	if(scrubbing == ATMOS_DIRECTION_SCRUBBING)
		if(widenet)
			icon_state = "scrub_wide"
		else
			icon_state = "scrub_on"
	else //scrubbing == SIPHONING
		icon_state = "scrub_purge"

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/update_power_usage()
	idle_power_usage = initial(idle_power_usage)
	active_power_usage = initial(idle_power_usage)

	var/new_power_usage = 0
	if(scrubbing == ATMOS_DIRECTION_SCRUBBING)
		new_power_usage = idle_power_usage + values_dot(gas_power_costs, filter_types)
		update_use_power(IDLE_POWER_USE)
	else
		new_power_usage = active_power_usage
		update_use_power(ACTIVE_POWER_USE)

	if(widenet)
		new_power_usage += new_power_usage * (length(adjacent_turfs) * (length(adjacent_turfs) / 2))

	update_mode_power_usage(scrubbing == ATMOS_DIRECTION_SCRUBBING ? IDLE_POWER_USE : ACTIVE_POWER_USE, new_power_usage)

/obj/machinery/atmospherics/components/unary/vent_scrubber/examine(mob/user)
	. = ..()
	if(welded)
		. += span_notice("It seems welded shut.")

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/set_scrubbing(scrubbing, mob/user)
	if (src.scrubbing != scrubbing)
		investigate_log("was toggled to [scrubbing ? "scrubbing" : "siphon"] mode by [isnull(user) ? "the game" : key_name(user)]", INVESTIGATE_ATMOS)

	src.scrubbing = scrubbing
	update_power_usage()
	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/set_widenet(widenet)
	src.widenet = widenet
	update_power_usage()
	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/components/unary/vent_scrubber/update_name()
	. = ..()
	if(override_naming)
		return
	name = "[get_area_name(src)] [name]"

/obj/machinery/atmospherics/components/unary/vent_scrubber/process_atmos(seconds)
	if(welded || !is_operational)
		return FALSE

	if(!nodes[1] || !on || (!filter_types && scrubbing != ATMOS_DIRECTION_SIPHONING))
		set_on(FALSE)
		return FALSE

	scrub(loc)
	if(widenet)
		if(COOLDOWN_FINISHED(src, check_turfs_cooldown))
			check_turfs()
			COOLDOWN_START(src, check_turfs_cooldown, 2 SECONDS)
		for(var/turf/simulated/tile as anything in adjacent_turfs)
			scrub(tile)

//we populate a list of turfs with nonatmos-blocked cardinal turfs AND
//	diagonal turfs that can share atmos with *both* of the cardinal turfs
/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/check_turfs()
	adjacent_turfs.Cut()
	var/turf/turf = loc
	if(istype(turf))
		adjacent_turfs = turf.GetAtmosAdjacentTurfs(TRUE)

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/scrub(turf/simulated/tile)
	if(!tile || !istype(tile))
		return FALSE

	if(scrubbing == ATMOS_DIRECTION_SCRUBBING && !should_scrub(tile.get_air()))
		return FALSE

	var/datum/milla_safe/vent_scrubber_process/milla = new()
	milla.invoke_async(src, tile)

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/should_scrub(datum/gas_mixture/environment)
	if(!scrubbing)
		return FALSE

	return values_dot(filter_types, environment.moles) > MINIMUM_MOLE_COUNT

#define MINIMUM_MOLES_TO_SCRUB (MOLAR_ACCURACY * 100)
/datum/milla_safe/vent_scrubber_process

/datum/milla_safe/vent_scrubber_process/on_run(obj/machinery/atmospherics/components/unary/vent_scrubber/scrubber, turf/simulated/tile)
	scrubber.vent_scrubber_process(tile)

/obj/machinery/atmospherics/components/unary/vent_scrubber/proc/vent_scrubber_process(turf/simulated/tile)
	if(!istype(tile))
		return FALSE
	var/datum/gas_mixture/environment = tile.get_air()
	var/datum/gas_mixture/air_contents = airs[1]
	var/list/env_cached_moles = environment.moles

	if(air_contents.return_pressure() >= 50 * ONE_ATMOSPHERE)
		return FALSE

	if(scrubbing == ATMOS_DIRECTION_SCRUBBING)
		var/total_moles_to_remove = values_dot(filter_types, env_cached_moles)
		if(total_moles_to_remove == 0)
			environment.garbage_collect()
			return FALSE
		///contains all of the gas we're sucking out of the tile, gets put into our parent pipenet
		var/datum/gas_mixture/filtered_out = new
		var/list/filtered_out_cached_moles = filtered_out.moles
		filtered_out.set_temperature(environment.temperature())

		///maximum percentage of the turfs gas we can filter
		var/removal_ratio = min(1, volume_rate / environment.volume)

		for(var/gas_id in filter_types & env_cached_moles)
			filtered_out.add_gas(gas_id)
			//take this gases portion of removal_ratio of the turfs air, or all of that gas_id if less than or equal to MINIMUM_MOLES_TO_SCRUB
			var/transferred_moles = max(QUANTIZE(env_cached_moles[gas_id] * removal_ratio * (env_cached_moles[gas_id] / total_moles_to_remove)), min(MINIMUM_MOLES_TO_SCRUB, env_cached_moles[gas_id]))

			filtered_out_cached_moles[gas_id] = transferred_moles
			env_cached_moles[gas_id] -= transferred_moles

		environment.garbage_collect()

		//Remix the resulting gases
		air_contents.merge(filtered_out)
		update_parents()

	else //Just siphoning all air

		var/transfer_moles = environment.total_moles() * (volume_rate / environment.volume)

		var/datum/gas_mixture/removed = environment.remove(transfer_moles)

		air_contents.merge(removed)
		update_parents()

	return TRUE

#undef MINIMUM_MOLES_TO_SCRUB


/obj/machinery/atmospherics/components/unary/vent_scrubber/get_data()
	var/list/data = list(
		"name" = name,
		"machine_type" = "AScr",
		"uid" = UID(),
		"power" = on,
		"scrubbing" = scrubbing,
		"widenet" = widenet,
		"filter" = filter_types,
	)

	return data

/obj/machinery/atmospherics/components/unary/vent_scrubber/update_params(list/params)
	if(!is_operational)
		return

	if("power" in params)
		set_on(params["power"])

	if("power_toggle" in params)
		set_on(!on)

	if("widenet" in params)
		set_widenet(params["widenet"])

	if("toggle_widenet" in params)
		set_widenet(!widenet)

	if("scrubbing" in params)
		set_scrubbing(params["scrubbing"])

	if("toggle_scrubbing" in params)
		set_scrubbing(!scrubbing)

	if("scrub" in params)
		var/scrub = text2path(params["scrub"])
		toggle_filters(scrub)

	if("scrub_list" in params)
		var/list/scrub = params["scrub_list"]
		if(!islist(scrub))
			return
		var/list/new_filter_types = list()
		for(var/gas_id in scrub)
			var/gas_path = ispath(gas_id) ? gas_id : text2path(gas_id)
			if(ispath(gas_path, /datum/gas) && scrub[gas_id])
				new_filter_types[gas_path] = TRUE
		filter_types = new_filter_types

	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/components/unary/vent_scrubber/power_change()
	. = ..()
	update_icon_nopipes()

/obj/machinery/atmospherics/components/unary/vent_scrubber/can_unwrench(mob/user)
	. = ..()
	if(. && on && is_operational)
		to_chat(user, span_warning("You cannot unwrench [src], turn it off first!"))
		return FALSE

/obj/machinery/atmospherics/components/unary/vent_scrubber/disconnect()
	..()
	set_on(FALSE)

#undef SCRUBBER_IDLE_POWER_USAGE

/obj/machinery/atmospherics/components/unary/vent_scrubber/layer2
	piping_layer = 2
	icon_state = "scrub_map-2"

/obj/machinery/atmospherics/components/unary/vent_scrubber/layer4
	piping_layer = 4
	icon_state = "scrub_map-4"

/obj/machinery/atmospherics/components/unary/vent_scrubber/on
	on = TRUE
	icon_state = "scrub_map_on-3"
	filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/nitrous_oxide= TRUE, /datum/gas/plasma = TRUE)

/obj/machinery/atmospherics/components/unary/vent_scrubber/on/layer2
	piping_layer = 2
	icon_state = "scrub_map_on-2"

/obj/machinery/atmospherics/components/unary/vent_scrubber/on/layer4
	piping_layer = 4
	icon_state = "scrub_map_on-4"

/obj/machinery/atmospherics/components/unary/vent_scrubber/on_tox
	on = TRUE
	icon_state = "scrub_map_on-3"
	filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/nitrous_oxide = TRUE)
