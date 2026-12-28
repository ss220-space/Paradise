/obj/machinery/portable_atmospherics
	name = "atmoalter"
	use_power = NO_POWER_USE
	max_integrity = 250
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 60, ACID = 30)
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING | ALLOW_SILICON_REACH | NEED_DEXTERITY
	var/datum/gas_mixture/air_contents

	var/obj/machinery/atmospherics/unary/portables_connector/connected_port
	var/obj/item/tank/holding
	var/volume = 0
	var/maximum_pressure = 90 * ONE_ATMOSPHERE
	/// Should reactions inside the object be suppressed
	var/suppress_reactions = FALSE
	/// Is there a hypernoblium crystal inserted into this
	var/nob_crystal_inserted = FALSE

/obj/machinery/portable_atmospherics/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/climbable, climb_time = 3 SECONDS, climb_stun = 3 SECONDS)
	AddElement(/datum/element/elevation, pixel_shift = 16)

/obj/machinery/portable_atmospherics/Initialize(mapload)
	. = ..()
	SSair.atmos_machinery += src
	init_internal_atmos()

	if(mapload)
		return INITIALIZE_HINT_LATELOAD

	check_for_port()

// Late init this otherwise it shares with the port and it tries to div temperature by 0
/obj/machinery/portable_atmospherics/LateInitialize()
	check_for_port()

/obj/machinery/portable_atmospherics/proc/init_internal_atmos()
	air_contents = new
	air_contents.volume = volume
	air_contents.set_temperature(T20C)

/obj/machinery/portable_atmospherics/on_deconstruction(disassembled)
	if(nob_crystal_inserted)
		new /obj/item/hypernoblium_crystal(src)
	return ..()

/obj/machinery/portable_atmospherics/proc/check_for_port()
	var/obj/machinery/atmospherics/unary/portables_connector/port = locate() in loc
	if(port)
		connect(port)

/obj/machinery/portable_atmospherics/process_atmos()
	if(!connected_port && !suppress_reactions) //only react when pipe_network will ont it do it for you
		//Allow for reactions
		air_contents.react()
		return

/obj/machinery/portable_atmospherics/Destroy()
	SSair.atmos_machinery -= src
	disconnect()
	QDEL_NULL(air_contents)
	QDEL_NULL(holding)
	return ..()

/obj/machinery/portable_atmospherics/update_icon_state()
	return

/obj/machinery/portable_atmospherics/update_overlays()
	. = list()

/// Called by our connector every pass while we're connected: redraws what our air shows.
/obj/machinery/portable_atmospherics/proc/connected_air_changed()
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/portable_atmospherics/proc/connect(obj/machinery/atmospherics/unary/portables_connector/new_port)
	//Make sure not already connected to something else
	if(connected_port || !new_port || new_port.connected_device)
		return FALSE

	//Make sure are close enough for a valid connection
	if(new_port.loc != loc)
		return FALSE

	//Perform the connection
	connected_port = new_port
	connected_port.connected_device = src
	// To avoid a chicken-egg thing where pipes need to
	// be initialized before the atmos cans are
	if(!connected_port.parent)
		connected_port.build_network()
	connected_port.parent?.reconcile_air()

	set_anchored(TRUE) //Prevent movement

	return TRUE

/obj/machinery/portable_atmospherics/proc/disconnect()
	if(!connected_port)
		return FALSE

	set_anchored(FALSE)

	connected_port.connected_device = null
	connected_port = null

	return TRUE

/obj/machinery/portable_atmospherics/portableConnectorReturnAir()
	return air_contents

/obj/machinery/portable_atmospherics/click_alt(mob/living/user)
	if(!holding)
		return NONE
	to_chat(user, span_notice("You remove [holding] from [src]."))
	replace_tank(user, TRUE)
	return CLICK_ACTION_SUCCESS

/obj/machinery/portable_atmospherics/examine(mob/user)
	. = ..()
	if(holding)
		. += span_notice("\The [src] contains [holding]. Alt-click [src] to remove it.")
	if(nob_crystal_inserted)
		. += "There is a hypernoblium crystal inside it that allows for reactions inside to be suppressed."
	if(suppress_reactions)
		. += "The hypernoblium crystal inside is glowing with a faint blue colour, indicating reactions inside are currently being suppressed."

/obj/machinery/portable_atmospherics/return_analyzable_air()
	return air_contents

/obj/machinery/portable_atmospherics/proc/replace_tank(mob/living/user, close_valve, obj/item/tank/new_tank)
	if(holding)
		holding.forceMove(drop_location())
		if(Adjacent(user) && !issilicon(user))
			user.put_in_hands(holding, ignore_anim = FALSE)
	if(new_tank)
		holding = new_tank
	else
		holding = null
	update_icon()
	return TRUE

/obj/machinery/portable_atmospherics/attackby(obj/item/item, mob/user, params)
	if((stat & BROKEN) || user.a_intent == INTENT_HARM)
		return ..()

	if(istype(item, /obj/item/tank))
		add_fingerprint(user)
		var/obj/item/tank/new_tank = item
		if(!new_tank.fillable)
			to_chat(user, span_warning("The [new_tank.name] is incompatible with [src]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(new_tank, src))
			return ..()
		if(holding)
			to_chat(user, span_notice("In one smooth motion you pop [holding] out of [src]'s connector and replace it with [new_tank]"))
		else
			to_chat(user, span_notice("You insert [new_tank] into [src]"))
		replace_tank(user, FALSE, new_tank)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/portable_atmospherics/wrench_act(mob/user, obj/item/item)
	. = TRUE
	if(!item.use_tool(src, user, 0, volume = item.tool_volume))
		return
	if(connected_port)
		disconnect()
		to_chat(user, span_notice("You disconnect [name] from the port."))
		update_icon()
	else
		var/obj/machinery/atmospherics/unary/portables_connector/possible_port = locate(/obj/machinery/atmospherics/unary/portables_connector/) in loc
		if(possible_port)
			if(connect(possible_port))
				to_chat(user, span_notice("You connect [src] to the port."))
				update_icon()
				return
			else
				to_chat(user, span_notice("[src] failed to connect to the port."))
				return
		else
			to_chat(user, span_notice("Nothing happens."))

/obj/machinery/portable_atmospherics/proceed_attack_results(obj/item/item, mob/living/user, params, def_zone)
	if(item.get_final_force(user) < 10 && !(stat & BROKEN))
		user.visible_message(
			span_warning("[user] gently pokes [src] with [item]."),
			span_warning("You gently poke [src] with [item]."),
		)
		return ATTACK_CHAIN_BLOCKED

	return ..()

/// Insert Hypernob crystal into the machine
/obj/machinery/portable_atmospherics/proc/insert_nob_crystal()
	nob_crystal_inserted = TRUE

