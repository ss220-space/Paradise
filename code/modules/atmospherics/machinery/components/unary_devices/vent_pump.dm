#define EXTERNAL_PRESSURE_BOUND ONE_ATMOSPHERE
#define INTERNAL_PRESSURE_BOUND 0
#define DEFAULT_PRESSURE_CHECKS ONLY_CHECK_EXT_PRESSURE
/// A vent only moves air when the pressure is more than this many kPa off from what it wants
#define VENT_MIN_PRESSURE_DELTA 0.5
/// How much closer than VENT_MIN_PRESSURE_DELTA the pressure MILLA told us must be before we skip reading the air.
/// MILLA adds the gases up in another order, so near the line the normal check decides.
#define VENT_WATCHED_PRESSURE_MARGIN 0.05

/obj/machinery/atmospherics/unary/vent_pump
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/vent_pump.dmi'
	icon_state = "map_vent"

	name = "air vent"
	desc = "Has a valve and pump attached to it"

	layer = GAS_PIPE_VISIBLE_LAYER + GAS_SCRUBBER_OFFSET
	layer_offset = GAS_SCRUBBER_OFFSET

	vent_movement = VENTCRAWL_ALLOWED|VENTCRAWL_CAN_SEE|VENTCRAWL_ENTRANCE_ALLOWED

	can_unwrench = TRUE

	var/id_tag
	var/open = FALSE

	var/area/current_area
	/// TRUE for a vent of a gas tank with a console, which the room's air alarm must not control
	var/serves_tank = FALSE

	var/releasing = TRUE // FALSE = siphoning, TRUE = releasing
	/// Moles this vent has let out into its tile so far; a tank console reads the difference and keeps the count small
	var/released_moles = 0
	/// Moles this vent has taken from its tile so far, read the same way as `released_moles`
	var/siphoned_moles = 0
	var/max_transfer_joules = 200 /*kPa*/ * 2 * ONE_ATMOSPHERE

	var/external_pressure_bound = EXTERNAL_PRESSURE_BOUND
	var/internal_pressure_bound = INTERNAL_PRESSURE_BOUND

	var/pressure_checks = DEFAULT_PRESSURE_CHECKS
	var/pressure_checks_default = DEFAULT_PRESSURE_CHECKS
	//1: Do not pass external_pressure_bound
	//2: Do not pass internal_pressure_bound
	//3: Do not pass either

	// Used when handling incoming radio signals requesting default settings
	var/external_pressure_bound_default = EXTERNAL_PRESSURE_BOUND
	var/internal_pressure_bound_default = INTERNAL_PRESSURE_BOUND

	var/weld_burst_pressure = 50 * ONE_ATMOSPHERE	//the (internal) pressure at which welded covers will burst off

	connect_types = list(CONNECT_TYPE_NORMAL, CONNECT_TYPE_SUPPLY) //connects to regular and supply pipes

/obj/machinery/atmospherics/unary/vent_pump/on
	on = TRUE
	icon_state = "map_vent_out"

/obj/machinery/atmospherics/unary/vent_pump/siphon
	releasing = FALSE

/obj/machinery/atmospherics/unary/vent_pump/siphon/on
	on = TRUE
	icon_state = "map_vent_in"

/// Takes a server room's air to its freezer at any pressure.
/obj/machinery/atmospherics/unary/vent_pump/siphon/on/server
	name = "server vent"
	external_pressure_bound = 140
	external_pressure_bound_default = 140
	pressure_checks = 0

/obj/machinery/atmospherics/unary/vent_pump/high_volume
	name = "large air vent"
	power_channel = EQUIP

/obj/machinery/atmospherics/unary/vent_pump/Initialize(mapload)
	. = ..()
	GLOB.all_vent_pumps += src
	icon = null
	if(id_tag)
		register_id(id_tag, src, GLOB.pumps_by_tag)
	asign_new_area(get_area(src))

/obj/machinery/atmospherics/unary/vent_pump/Destroy()
	GLOB.all_vent_pumps -= src
	if(id_tag && weak_reference == GLOB.pumps_by_tag[id_tag])
		GLOB.pumps_by_tag -= id_tag
	return ..()

/obj/machinery/atmospherics/unary/vent_pump/proc/asign_new_area(area/area)
	var/area/cached_current_area = current_area
	if(cached_current_area)
		cached_current_area.air_vents -= src
		current_area = null

	if(!area)
		return

	if(!serves_tank)
		area.air_vents |= src
	current_area = area
	update_appearance(UPDATE_NAME)

/// Takes the vent away from the room's air alarm while it serves a gas tank, and gives it back after that
/obj/machinery/atmospherics/unary/vent_pump/proc/set_serves_tank(new_serves_tank)
	if(serves_tank == new_serves_tank)
		return
	serves_tank = new_serves_tank
	if(!current_area)
		return
	if(serves_tank)
		current_area.air_vents -= src
	else
		current_area.air_vents |= src

/obj/machinery/atmospherics/unary/vent_pump/Destroy()
	asign_new_area(null)
	. = ..()

/obj/machinery/atmospherics/unary/vent_pump/high_volume/Initialize(mapload)
	. = ..()
	air_contents.volume = 1000

/obj/machinery/atmospherics/unary/vent_pump/update_name(updates)
	if(!serves_tank)
		name = "[current_area.name] Vent Pump #[current_area.air_vents.Find(src)]"
	. = ..()

/obj/machinery/atmospherics/unary/vent_pump/update_overlays()
	. = ..()
	SET_PLANE_IMPLICIT(src, FLOOR_PLANE)
	if(!check_icon_cache())
		return

	var/vent_icon = "vent"

	var/turf/T = get_turf(src)
	if(!istype(T))
		return

	if(T.intact && node && node.level == 1 && istype(node, /obj/machinery/atmospherics/pipe))
		vent_icon += "h"

	if(welded)
		vent_icon += "weld"
	else if(!powered())
		vent_icon += "off"
	else
		vent_icon += "[on ? "[releasing ? "out" : "in"]" : "off"]"

	. += SSair.icon_manager.get_atmos_icon("device", state = vent_icon)

	update_pipe_image()

/obj/machinery/atmospherics/unary/vent_pump/update_underlays()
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

/obj/machinery/atmospherics/unary/vent_pump/process_atmos(seconds)
	if(stat & (NOPOWER|BROKEN))
		return FALSE

	if(QDELETED(parent))
		// We're orphaned!
		return FALSE

	var/turf/T = get_turf(src)
	if(T.density) //No, you should not be able to get free air from walls
		return

	if(!node)
		on = FALSE

	if(!on)
		return FALSE

	if(welded)
		if(air_contents.return_pressure() >= weld_burst_pressure && prob(5))	//the weld is on but the cover is welded shut, can it withstand the internal pressure?
			visible_message(span_danger("The welded cover of [src] bursts open!"))
			for(var/mob/living/M in range(1, src))
				unsafe_pressure_release(M, air_contents.return_pressure())	//let's send everyone flying
			welded = FALSE
			update_icon()
		return FALSE

	if(releasing && pressure_checks == ONLY_CHECK_EXT_PRESSURE)
		// MILLA already told us this tile's pressure, so a vent with nothing to do doesn't have to read its air.
		var/pressure = watched_tile_value(T, MILLA_WATCHED_PRESSURE)
		if(!isnull(pressure) && (external_pressure_bound - pressure) <= VENT_MIN_PRESSURE_DELTA - VENT_WATCHED_PRESSURE_MARGIN)
			return TRUE

	var/datum/gas_mixture/environment = T.get_air()
	if(releasing) //internal -> external
		var/pressure_delta = 10000
		if(pressure_checks == ONLY_CHECK_EXT_PRESSURE)
			// Only checks difference between set pressure and environment pressure
			pressure_delta = min(pressure_delta, (external_pressure_bound - environment.return_pressure()))
		if(pressure_checks == ONLY_CHECK_INT_PRESSURE)
			pressure_delta = min(pressure_delta, (air_contents.return_pressure() - internal_pressure_bound))

		if(pressure_delta > VENT_MIN_PRESSURE_DELTA && air_contents.temperature() > 0)
			// 1kPa * 1L = 1J
			var/wanted_joules = pressure_delta * environment.volume
			var/transfer_moles = min(max_transfer_joules, wanted_joules) / (air_contents.temperature() * R_IDEAL_GAS_EQUATION)
			var/datum/gas_mixture/removed = air_contents.remove(transfer_moles)
			// This isn't exactly "blind", but using the data from last tick is good enough for a vent.
			released_moles += removed?.total_moles()
			T.blind_release_air(removed)
			parent.update = TRUE

	else //external -> internal
		var/datum/milla_safe/vent_pump_siphon/milla = new()
		milla.invoke_async(src)

	return TRUE

/datum/milla_safe/vent_pump_siphon

/datum/milla_safe/vent_pump_siphon/on_run(obj/machinery/atmospherics/unary/vent_pump/vent_pump)
	var/turf/T = get_turf(vent_pump)
	var/datum/gas_mixture/environment = get_turf_air(T)
	var/pressure_delta = 10000
	if(vent_pump.pressure_checks == ONLY_CHECK_EXT_PRESSURE)
		pressure_delta = min(pressure_delta, (environment.return_pressure() - vent_pump.external_pressure_bound))
	if(vent_pump.pressure_checks == ONLY_CHECK_INT_PRESSURE)
		pressure_delta = min(pressure_delta, (vent_pump.internal_pressure_bound - vent_pump.air_contents.return_pressure()))

	if(pressure_delta > VENT_MIN_PRESSURE_DELTA && environment.temperature() > 0)
		// 1kPa * 1L = 1J
		var/wanted_joules = pressure_delta * environment.volume
		var/transfer_moles = min(vent_pump.max_transfer_joules, wanted_joules) / (environment.temperature() * R_IDEAL_GAS_EQUATION)
		var/datum/gas_mixture/removed = environment.remove(transfer_moles)
		vent_pump.siphoned_moles += removed?.total_moles()
		vent_pump.air_contents.merge(removed)
		vent_pump.parent.update = TRUE

//Radio remote control

/obj/machinery/atmospherics/unary/vent_pump/get_data()
	var/list/data = list(
		"name" = name,
		"machine_type" = "AVP",
		"uid" = UID(),
		"power" = on,
		"direction" = releasing? "release" : "siphon",
		"checks" = pressure_checks,
		"internal" = internal_pressure_bound,
		"external" = external_pressure_bound,
	)
	return data

/obj/machinery/atmospherics/unary/vent_pump/update_params(list/params)
	if(stat & (NOPOWER|BROKEN))
		return

	if("purge" in params)
		pressure_checks &= ~ONLY_CHECK_EXT_PRESSURE
		releasing = FALSE

	if("stabilize" in params)
		pressure_checks |= ONLY_CHECK_EXT_PRESSURE
		releasing = TRUE

	if("power" in params)
		on = params["power"]

	if("power_toggle" in params)
		on = !on

	if("checks" in params)
		if(params["checks"] == "default")
			pressure_checks = pressure_checks_default
		else
			pressure_checks = params["checks"]

	if("checks_toggle" in params)
		pressure_checks = (pressure_checks == ONLY_CHECK_EXT_PRESSURE? ONLY_CHECK_EXT_PRESSURE : ONLY_CHECK_INT_PRESSURE)

	if("direction" in params)
		releasing = params["direction"]

	if("set_internal_pressure" in params)
		if(params["set_internal_pressure"] == "default")
			internal_pressure_bound = internal_pressure_bound_default
		else
			internal_pressure_bound = clamp(
				params["set_internal_pressure"],
				0,
				ONE_ATMOSPHERE * 50
			)

	if("set_external_pressure" in params)
		if(params["set_external_pressure"] == "default")
			external_pressure_bound = external_pressure_bound_default
		else
			external_pressure_bound = clamp(
				params["set_external_pressure"],
				0,
				ONE_ATMOSPHERE * 50
			)

	if("adjust_internal_pressure" in params)
		internal_pressure_bound = clamp(
			internal_pressure_bound + params["adjust_internal_pressure"],
			0,
			ONE_ATMOSPHERE * 50
		)

	if("adjust_external_pressure" in params)
		external_pressure_bound = clamp(
			external_pressure_bound + params["adjust_external_pressure"],
			0,
			ONE_ATMOSPHERE * 50
		)
	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/unary/vent_pump/attack_alien(mob/user)
	if(!welded || !do_after(user, 2 SECONDS, src))
		return
	user.visible_message(
		span_warning("[user] furiously claws at [src]!"),
		span_notice("You manage to clear away the stuff blocking the vent."),
		span_italics("You hear loud scraping noises."),
	)
	set_welded(FALSE)
	playsound(loc, 'sound/weapons/bladeslice.ogg', 100, TRUE)

/obj/machinery/atmospherics/unary/vent_pump/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(I, /obj/item/paper) || is_cash(I))
		add_fingerprint(user)
		if(welded)
			to_chat(user, span_warning("The vent is welded."))
			return .
		if(!open)
			to_chat(user, span_warning("You can't shove that down there when it is closed"))
			return .
		if(!user.drop_transfer_item_to_loc(I, src))
			return .
		return ATTACK_CHAIN_BLOCKED_ALL

/obj/machinery/atmospherics/unary/vent_pump/screwdriver_act(mob/user, obj/item/I)
	if(welded)
		return FALSE
	. = TRUE
	to_chat(user, span_notice("Now [open ? "closing" : "opening"] the vent."))
	if(!I.use_tool(src, user, 2 SECONDS, volume = I.tool_volume))
		return .
	open = !open
	user.visible_message(
		"[user] screwdrivers the vent [open ? "open" : "shut"].",
		"You screwdriver the vent [open ? "open" : "shut"].",
		"You hear a screwdriver.",
	)

/obj/machinery/atmospherics/unary/vent_pump/welder_act(mob/user, obj/item/I)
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

/obj/machinery/atmospherics/unary/vent_pump/attack_hand(mob/user)
	if(welded || !open)
		return ..()

	add_fingerprint(user)
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return

	for(var/obj/item/thing as anything in src)
		if(istype(thing, /obj/item/paper) || is_cash(thing))
			thing.forceMove(our_turf)
			user.put_in_hands(thing, ignore_anim = FALSE)

/obj/machinery/atmospherics/unary/vent_pump/examine(mob/user)
	. = ..()
	if(welded)
		. += span_notice("It seems welded shut.")

/obj/machinery/atmospherics/unary/vent_pump/power_change(forced = FALSE)
	if(!..())
		return
	update_icon()

#undef EXTERNAL_PRESSURE_BOUND
#undef INTERNAL_PRESSURE_BOUND
#undef VENT_MIN_PRESSURE_DELTA
#undef VENT_WATCHED_PRESSURE_MARGIN
#undef DEFAULT_PRESSURE_CHECKS
