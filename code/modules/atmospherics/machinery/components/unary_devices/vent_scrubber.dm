#define SCRUBBER_IDLE_POWER_USAGE 10
/// The most MILLA_WATCHED_SCRUB_MOLES can be for a scrubber to skip reading its tile. MILLA and values_dot() may add the gases
/// in another order, so a sum a rounding error under MINIMUM_MOLE_COUNT could still be over it in should_scrub().
#define SCRUBBER_WATCHED_MOLES_LIMIT (MINIMUM_MOLE_COUNT * 0.9999)

/obj/machinery/atmospherics/unary/vent_scrubber
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/vent_scrubber.dmi'
	icon_state = "map_scrubber"

	name = "air scrubber"
	desc = "Has a valve and pump attached to it"
	layer = GAS_PIPE_VISIBLE_LAYER + GAS_SCRUBBER_OFFSET
	layer_offset = GAS_SCRUBBER_OFFSET

	idle_power_usage = SCRUBBER_IDLE_POWER_USAGE
	active_power_usage = 60

	can_unwrench = TRUE

	vent_movement = VENTCRAWL_ALLOWED|VENTCRAWL_CAN_SEE|VENTCRAWL_ENTRANCE_ALLOWED

	var/area/current_area

	var/list/turf/simulated/adjacent_turfs = list()

	var/scrubbing = TRUE //FALSE = siphoning, TRUE = scrubbing
	///The list of gases we are filtering
	var/list/filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	/// The MILLA_WATCHED_GASES bits of filter_types. Every bit until update_filter_gas_bits() first runs, so nothing gets skipped.
	var/filter_gas_bits = MILLA_WATCHED_ALL_GASES
	/// TRUE when filter_types holds only MILLA_WATCHED_SCRUB_GAS_BITS gases, each weighted at most 1, so MILLA_WATCHED_SCRUB_MOLES caps what should_scrub() can find.
	var/filter_in_scrub_moles = FALSE

	var/volume_rate = 200
	var/widenet = FALSE //is this scrubber acting on the 3x3 area around it.

	connect_types = list(1, 3) //connects to regular and scrubber pipes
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


/obj/machinery/atmospherics/unary/vent_scrubber/on
	on = TRUE
	filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/nitrous_oxide= TRUE, /datum/gas/plasma = TRUE)

/obj/machinery/atmospherics/unary/vent_scrubber/on_tox
	on = TRUE
	filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/nitrous_oxide = TRUE)

/obj/machinery/atmospherics/unary/vent_scrubber/Initialize(mapload)
	. = ..()
	icon = null
	asign_new_area(get_area(src))
	update_filter_gas_bits()

/obj/machinery/atmospherics/unary/vent_scrubber/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == NAMEOF(src, filter_types))
		update_filter_gas_bits()

/obj/machinery/atmospherics/unary/vent_scrubber/atmos_init()
	..()
	check_turfs()

/obj/machinery/atmospherics/unary/vent_scrubber/proc/asign_new_area(area/area)
	var/area/cached_current_area = current_area
	if(cached_current_area)
		cached_current_area.air_scrubs -= src
		current_area = null

	if(!area)
		return

	area.air_scrubs |= src
	current_area = area
	update_appearance(UPDATE_NAME)

/obj/machinery/atmospherics/unary/vent_scrubber/Destroy()
	asign_new_area(null)
	return ..()

/obj/machinery/atmospherics/unary/vent_scrubber/examine(mob/user)
	. = ..()
	if(welded)
		. += span_notice("It seems welded shut.")

/obj/machinery/atmospherics/unary/vent_scrubber/auto_use_power()
	if(!powered(power_channel))
		return 0
	if(!on || welded)
		return 0
	if(stat & (NOPOWER|BROKEN))
		return 0

	var/amount = idle_power_usage

	if(scrubbing)
		amount += values_dot(gas_power_costs, filter_types)
	else
		amount = active_power_usage

	if(widenet)
		amount += amount * (length(adjacent_turfs) * (length(adjacent_turfs) / 2))
	use_power(amount, power_channel)
	return 1

/obj/machinery/atmospherics/unary/vent_scrubber/update_name(updates)
	. = ..()
	name = "[current_area.name] Air Scrubber #[current_area.air_scrubs.Find(src)]"

/obj/machinery/atmospherics/unary/vent_scrubber/update_overlays()
	. = ..()
	SET_PLANE_IMPLICIT(src, FLOOR_PLANE)
	if(!check_icon_cache())
		return

	var/scrubber_icon = "scrubber"

	var/turf/T = get_turf(src)
	if(!istype(T))
		return

	if(!powered())
		scrubber_icon += "off"
	else
		scrubber_icon += "[on ? "[scrubbing ? "on" : "in"]" : "off"]"

	if(welded)
		scrubber_icon = "scrubberweld"

	. += SSair.icon_manager.get_atmos_icon("device", state = scrubber_icon)
	update_pipe_image()

/obj/machinery/atmospherics/unary/vent_scrubber/update_underlays()
	if(..())
		underlays.Cut()
		var/turf/T = get_turf(src)
		if(!istype(T))
			return
		if(T.intact && node && node.level == 1 && istype(node, /obj/machinery/atmospherics/pipe))
			return
		else
			if(node)
				add_underlay(T, node, dir, node.icon_connect_type)
			else
				add_underlay(T, direction = dir)


/obj/machinery/atmospherics/unary/vent_scrubber/get_data()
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

/obj/machinery/atmospherics/unary/vent_scrubber/update_params(list/params)
	if(stat & (NOPOWER|BROKEN))
		return

	if("power" in params)
		on = params["power"]

	if("power_toggle" in params)
		on = !on

	if("widenet" in params)
		widenet = params["widenet"]

	if("toggle_widenet" in params)
		widenet = !widenet

	if("scrubbing" in params)
		scrubbing = params["scrubbing"]

	if("toggle_scrubbing" in params)
		scrubbing = !scrubbing

	if("scrub" in params)
		var/scrub = text2path(params["scrub"])
		if(!ispath(scrub, /datum/gas))
			return
		if(scrub in filter_types)
			filter_types -= scrub
		else
			filter_types[scrub] = TRUE
		update_filter_gas_bits()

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
		update_filter_gas_bits()

	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/unary/vent_scrubber/process_atmos(seconds)
	if(widenet)
		check_turfs()

	if(stat & (NOPOWER|BROKEN))
		return

	if(!node)
		on = FALSE

	if(welded)
		return FALSE

	if(!on)
		return FALSE

	if(scrubbing && !widenet && issimulatedturf(loc))
		// MILLA already told us which gases are on this tile, so a scrubber with nothing to scrub doesn't have to read its air.
		var/gases = watched_tile_value(loc, MILLA_WATCHED_GASES)
		if(!isnull(gases))
			if(!(gases & filter_gas_bits))
				return
			// Our gases add up to no more than MILLA's sum of them, so should_scrub() would say no.
			if(filter_in_scrub_moles && SSair.watched_tiles[watched_offset + MILLA_WATCHED_SCRUB_MOLES] <= SCRUBBER_WATCHED_MOLES_LIMIT)
				return

	scrub(loc)
	if(widenet)
		for(var/turf/simulated/tile as anything in adjacent_turfs)
			scrub(tile)

//we populate a list of turfs with nonatmos-blocked cardinal turfs AND
//	diagonal turfs that can share atmos with *both* of the cardinal turfs
/obj/machinery/atmospherics/unary/vent_scrubber/proc/check_turfs()
	adjacent_turfs.Cut()
	var/turf/turf = loc
	if(istype(turf))
		adjacent_turfs = turf.GetAtmosAdjacentTurfs(TRUE)

/obj/machinery/atmospherics/unary/vent_scrubber/proc/scrub(turf/simulated/tile)
	if(!tile || !istype(tile))
		return FALSE

	if(scrubbing && !should_scrub(tile.get_air()))
		return FALSE

	var/datum/milla_safe/vent_scrubber_process/milla = new()
	milla.invoke_async(src, tile)

/obj/machinery/atmospherics/unary/vent_scrubber/proc/should_scrub(datum/gas_mixture/environment)
	if(!scrubbing)
		return FALSE

	return values_dot(filter_types, environment.moles) > MINIMUM_MOLE_COUNT

/// Works out filter_gas_bits and filter_in_scrub_moles again. Call it after every change to filter_types.
/// With none of the bits set, those gases add up to no more than 21 * 0.0004 moles, under MINIMUM_MOLE_COUNT, so should_scrub() would say no.
/obj/machinery/atmospherics/unary/vent_scrubber/proc/update_filter_gas_bits()
	var/bits = 0
	var/in_scrub_moles = TRUE
	var/list/milla_indexes = GAS_META[META_GAS_MILLA_INDEX]
	for(var/gas_path, weight in filter_types)
		var/milla_index = milla_indexes[gas_path]
		if(!milla_index)
			// Not a gas MILLA knows, so let the normal check decide.
			bits = MILLA_WATCHED_ALL_GASES
			break
		bits |= MILLA_WATCHED_GAS_BIT(milla_index)
		// values_dot() multiplies each gas by its weight, and only a weight of at most 1 keeps the sum under MILLA's.
		if(!isnum(weight) || weight > 1)
			in_scrub_moles = FALSE
	filter_gas_bits = bits
	filter_in_scrub_moles = in_scrub_moles && !(bits & ~MILLA_WATCHED_SCRUB_GAS_BITS)
	return bits

#define MINIMUM_MOLES_TO_SCRUB (MOLAR_ACCURACY * 100)
/datum/milla_safe/vent_scrubber_process

/datum/milla_safe/vent_scrubber_process/on_run(obj/machinery/atmospherics/unary/vent_scrubber/scrubber, turf/simulated/tile)
	if(!tile || !istype(tile))
		return FALSE

	var/datum/gas_mixture/environment = get_turf_air(tile)
	var/datum/gas_mixture/air_contents = scrubber.air_contents
	var/list/filter_types = scrubber.filter_types
	var/list/env_cached_moles = environment.moles
	var/volume_rate = scrubber.volume_rate

	if(scrubber.scrubbing)
		var/total_moles_to_remove = values_dot(env_cached_moles, filter_types)

		if(!total_moles_to_remove)//sometimes this gets non gc'd values
			environment.garbage_collect()
			return FALSE

		///contains all of the gas we're sucking out of the tile, gets put into our parent pipenet
		var/datum/gas_mixture/filtered_out = new
		var/list/filtered_out_cached_moles = filtered_out.moles
		filtered_out.set_temperature(environment.temperature())

		///maximum percentage of the turfs gas we can filter
		var/removal_ratio = min(1, volume_rate / environment.volume)

		for(var/gas_id in env_cached_moles & filter_types)
			filtered_out.add_gas(gas_id)
			//take this gases portion of removal_ratio of the turfs air, or all of that gas_id if less than or equal to MINIMUM_MOLES_TO_SCRUB
			var/transferred_moles = max(QUANTIZE(env_cached_moles[gas_id] * removal_ratio * (env_cached_moles[gas_id] / total_moles_to_remove)), min(MINIMUM_MOLES_TO_SCRUB, env_cached_moles[gas_id]))

			filtered_out_cached_moles[gas_id] = transferred_moles
			env_cached_moles[gas_id] -= transferred_moles

		environment.garbage_collect()

		//Remix the resulting gases
		air_contents.merge(filtered_out)

	else //Just siphoning all air
		if(scrubber.air_contents.return_pressure() >= (50 * ONE_ATMOSPHERE))
			return

		var/transfer_moles = environment.total_moles() * (scrubber.volume_rate / environment.volume)

		var/datum/gas_mixture/removed = environment.remove(transfer_moles)

		scrubber.air_contents.merge(removed)

	if(!QDELETED(scrubber.parent))
		scrubber.parent.update = TRUE

	return TRUE

#undef MINIMUM_MOLES_TO_SCRUB

/obj/machinery/atmospherics/unary/vent_scrubber/power_change(forced = FALSE)
	if(!..())
		return
	update_icon()

/obj/machinery/atmospherics/unary/vent_scrubber/attack_alien(mob/user)
	if(!welded || !do_after(user, 2 SECONDS, src))
		return
	user.visible_message(
		span_warning("[user] furiously claws at [src]!"),
		span_notice("You manage to clear away the stuff blocking the scrubber."),
		span_italics("You hear loud scraping noises."),
	)
	set_welded(FALSE)
	playsound(loc, 'sound/weapons/bladeslice.ogg', 100, TRUE)

/obj/machinery/atmospherics/unary/vent_scrubber/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return .
	WELDER_ATTEMPT_WELD_MESSAGE
	if(!I.use_tool(src, user, 2 SECONDS, volume = I.tool_volume))
		return .
	set_welded(!welded)
	if(welded)
		user.visible_message(
			span_notice("[user] welds [src] shut!"),
			span_notice("You weld [src] shut!"),
		)
	else
		user.visible_message(
			span_notice("[user] unwelds [src]!"),
			span_notice("You unweld [src]!"),
		)

#undef SCRUBBER_IDLE_POWER_USAGE
#undef SCRUBBER_WATCHED_MOLES_LIMIT
