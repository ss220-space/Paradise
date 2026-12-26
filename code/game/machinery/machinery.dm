/**
 * Machines in the world, such as computers, pipes, and airlocks.
 *
 *Overview:
 *  Used to create objects that need a per step proc call.  Default definition of 'Initialize()'
 *  stores a reference to src machine in global 'machines list'.  Default definition
 *  of 'Destroy' removes reference to src machine in global 'machines list'.
 *
 *Class Variables:
 *  use_power (num)
 *     current state of auto power use.
 *     Possible Values:
 *        NO_POWER_USE -- no auto power use
 *        IDLE_POWER_USE -- machine is using power at its idle power level
 *        ACTIVE_POWER_USE -- machine is using power at its active power level
 *
 *  active_power_usage (num)
 *     Value for the amount of power to use when in active power mode
 *
 *  idle_power_usage (num)
 *     Value for the amount of power to use when in idle power mode
 *
 *  power_channel (num)
 *     What channel to draw from when drawing power for power mode
 *     Possible Values:
 *        AREA_USAGE_EQUIP:1 -- Equipment Channel
 *        AREA_USAGE_LIGHT:2 -- Lighting Channel
 *        AREA_USAGE_ENVIRON:3 -- Environment Channel
 *
 *  component_parts (list)
 *     A list of component parts of machine used by frame based machines.
 *
 *  stat (bitflag)
 *     Machine status bit flags.
 *     Possible bit flags:
 *        BROKEN -- Machine is broken
 *        NOPOWER -- No power is being supplied to machine.
 *        MAINT -- machine is currently under going maintenance.
 *        EMPED -- temporary broken by EMP pulse
 *
 *Class Procs:
 *  Initialize()
 *
 *  Destroy()
 *
 *	update_mode_power_usage()
 *		updates the static_power_usage var of this machine and makes its static power usage from its area accurate.
 *		called after the idle or active power usage has been changed.
 *
 *	update_power_channel()
 *		updates the static_power_usage var of this machine and makes its static power usage from its area accurate.
 *		called after the power_channel var has been changed or called to change the var itself.
 *
 *	unset_static_power()
 *		completely removes the current static power usage of this machine from its area.
 *		used in the other power updating procs to then readd the correct power usage.
 *
 *
 *     Default definition uses 'use_power', 'power_channel', 'active_power_usage',
 *     'idle_power_usage', 'powered()', and 'use_energy()' implement behavior.
 *
 *  powered(chan = -1)         'modules/power/power.dm'
 *     Checks to see if area that contains the object has power available for power
 *     channel given in 'chan'. -1 defaults to power_channel
 *
 *  use_energy(amount, chan=-1)   'modules/power/power.dm'
 *     Deducts 'amount' from the power channel 'chan' of the area that contains the object.
 *
 *  power_change()               'modules/power/power.dm'
 *     Called by the area that contains the object when ever that area under goes a
 *     power state change (area runs out of power, or area channel is turned off).
 *
 *  RefreshParts()               'game/machinery/machine.dm'
 *     Called to refresh the variables in the machine that are contributed to by parts
 *     contained in the component_parts list. (example: glass and material amounts for
 *     the autolathe)
 *
 *     Default definition does nothing.
 *
 *  process()                  'game/machinery/machine.dm'
 *     Called by the 'machinery subsystem' once per machinery tick for each machine that is listed in its 'machines' list.
 *
 *  process_atmos()
 *     Called by the 'air subsystem' once per atmos tick for each machine that is listed in its 'atmos_machines' list.
 * Compiled by Aygar
 */

/obj/machinery
	name = "machinery"
	gender = MALE
	icon = 'icons/obj/stationobjs.dmi'
	pressure_resistance = 15
	max_integrity = 200
	layer = BELOW_OBJ_LAYER
	pass_flags_self = PASSMACHINE|LETPASSCLICKS
	pull_push_slowdown = 1.3
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING
	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND | INTERACT_ATOM_UI_INTERACT
	blocks_emissive = EMISSIVE_BLOCK_GENERIC

	var/machine_stat = 0
	var/use_power = IDLE_POWER_USE
	/// the amount of static power load this machine adds to its area's power_usage list when use_power = IDLE_POWER_USE
	var/idle_power_usage = BASE_MACHINE_IDLE_CONSUMPTION
	/// the amount of static power load this machine adds to its area's power_usage list when use_power = ACTIVE_POWER_USE
	var/active_power_usage = BASE_MACHINE_ACTIVE_CONSUMPTION
	/// the current amount of static power usage this machine is taking from its area
	VAR_PRIVATE/static_power_usage = 0
	var/power_channel = AREA_USAGE_EQUIP //EQUIP,ENVIRON or LIGHT
	var/list/component_parts = null //list of all the parts used to build it, if made from certain kinds of frames.
	var/custom_aghost_alerts=0
	var/panel_open = 0
	var/area/myArea
	var/interact_offline = 0 // Can the machine be interacted with while de-powered.
	var/list/use_log // Init this list if you wish to add logging to your machine - currently only viewable in VV
	atom_say_verb = list("бипает", "бупает", "заявляет", "гудит")
	var/siemens_strength = 0.7 // how badly will it shock you?
	/// The frequency on which the machine can communicate. Used with `/datum/radio_frequency`.
	var/frequency = NONE
	/// A reference to a `datum/radio_frequency`. Gives the machine the ability to interact with things using radio signals.
	var/datum/radio_frequency/radio_connection
	/// This is if the machinery is being repaired
	var/being_repaired = FALSE
	/// Viable flags to go here are START_PROCESSING_ON_INIT, or START_PROCESSING_MANUALLY. See code\__DEFINES\machines.dm for more information on these flags.
	var/processing_flags = START_PROCESSING_ON_INIT
	/// What subsystem this machine will use, which is generally SSmachines or SSfastprocess. By default all machinery use SSmachines. This fires a machine's process() roughly every 2 seconds.
	var/subsystem_type = /datum/controller/subsystem/machines
	/// Is this machine currently in the atmos machinery queue?
	var/atmos_processing = FALSE
	/// A combination of factors such as having power, not being broken and so on. Boolean.
	var/is_operational = TRUE
	/// Disables some optimizations
	var/always_area_sensitive = FALSE
	/// If this machine is critical to station operation and should have the area be excempted from power failures.
	var/critical_machine = FALSE
	///Circuit to be created and inserted when the machinery is created
	var/obj/item/circuitboard/circuit
	///What was our power state the last time we updated its appearance?
	///TRUE for on, FALSE for off, -1 for never checked
	var/appearance_power_state = -1

/// Needed by machine frame & flatpacker i.e the named arg board
/obj/machinery/New(location, obj/item/circuitboard/board, ...)
	if(istype(board))
		circuit = board
		//we don't want machines that override Initialize() have the board passed as a param e.g. atmos
		return ..(location)

	return ..()

/obj/machinery/Initialize(mapload)
	if(!armor)
		armor = list(melee = 25, bullet = 10, laser = 10, energy = 0, bomb = 0, bio = 0, fire = 50, acid = 70)
	. = ..()
	SSmachines.register_machine(src)
	if(ispath(circuit, /obj/item/circuitboard))
		circuit = new circuit(src)
	if(istype(circuit))
		circuit.apply_default_parts(src)
	myArea = get_area(src)
	if(myArea)
		LAZYADD(myArea.machinery_cache, src)

	if(processing_flags & START_PROCESSING_ON_INIT)
		begin_processing()

	if(critical_machine)
		AddElement(/datum/element/block_area_power_fail)

	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NEW_MACHINE, src)

	power_change()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/LateInitialize()
	SHOULD_NOT_OVERRIDE(TRUE)
	post_machine_initialize()

/**
 * Called in LateInitialize meant to be the machine replacement to it
 * This sets up power for the machine and requires parent be called,
 * ensuring power works on all machines unless exempted with NO_POWER_USE.
 * This is the proc to override if you want to do anything in LateInitialize.
 */
/obj/machinery/proc/post_machine_initialize()
	PROTECTED_PROC(TRUE)
	SHOULD_CALL_PARENT(TRUE)
	power_change()
	if(use_power == NO_POWER_USE)
		return
	update_current_power_usage()
	setup_area_power_relationship()

/obj/machinery/Destroy()
	if(myArea)
		LAZYREMOVE(myArea.machinery_cache, src)
		myArea = null
	UnregisterSignal(src, COMSIG_MOVABLE_EXITED_AREA)
	SSmachines.unregister_machine(src)
	end_processing()
	clear_components()
	unset_static_power()
	return ..()

/**
 * proc to call when the machine starts to require power after a duration of not requiring power
 * sets up power related connections to its area if it exists and becomes area sensitive
 * does not affect power usage itself
 *
 * Returns TRUE if it triggered a full registration, FALSE otherwise
 * We do this so machinery that want to sidestep the area sensitiveity optimization can
 */
/obj/machinery/proc/setup_area_power_relationship()
	var/area/our_area = get_area(src)
	if(our_area)
		RegisterSignal(our_area, COMSIG_AREA_POWER_CHANGE, PROC_REF(power_change))

	if(HAS_TRAIT_FROM(src, TRAIT_AREA_SENSITIVE, INNATE_TRAIT)) // If we for some reason have not lost our area sensitivity, there's no reason to set it back up
		return FALSE

	become_area_sensitive(INNATE_TRAIT)
	RegisterSignal(src, COMSIG_ENTER_AREA, PROC_REF(on_enter_area))
	RegisterSignal(src, COMSIG_EXIT_AREA, PROC_REF(on_exit_area))
	return TRUE

/**
 * proc to call when the machine stops requiring power after a duration of requiring power
 * saves memory by removing the power relationship with its area if it exists and loses area sensitivity
 * does not affect power usage itself
 */
/obj/machinery/proc/remove_area_power_relationship()
	var/area/our_area = get_area(src)
	if(our_area)
		UnregisterSignal(our_area, COMSIG_AREA_POWER_CHANGE)

	if(always_area_sensitive)
		return

	lose_area_sensitivity(INNATE_TRAIT)
	UnregisterSignal(src, COMSIG_ENTER_AREA)
	UnregisterSignal(src, COMSIG_EXIT_AREA)

/obj/machinery/proc/on_enter_area(datum/source, area/area_to_register)
	SIGNAL_HANDLER
	LAZYADD(area_to_register.machinery_cache, src)
	// If we're always area sensitive, and this is called while we have no power usage, do nothing and return
	if(always_area_sensitive && use_power == NO_POWER_USE)
		return
	update_current_power_usage()
	power_change()
	RegisterSignal(area_to_register, COMSIG_AREA_POWER_CHANGE, PROC_REF(power_change))

/obj/machinery/proc/on_exit_area(datum/source, area/area_to_unregister)
	SIGNAL_HANDLER
	LAZYREMOVE(area_to_unregister.machinery_cache, src)
	// If we're always area sensitive, and this is called while we have no power usage, do nothing and return
	if(always_area_sensitive && use_power == NO_POWER_USE)
		return
	unset_static_power()
	UnregisterSignal(area_to_unregister, COMSIG_AREA_POWER_CHANGE)

/**
 * This should be called before mass qdeling components to make space for replacements.
 * If not done, things will go away as Exited() destroys the machine when it detects
 * even a single component exiting the atom.
 */
/obj/machinery/proc/clear_components()
	if(!component_parts)
		return
	var/list/old_components = component_parts
	component_parts = null
	for(var/atom/atom_part in old_components)
		qdel(atom_part)

/obj/machinery/add_debris_element()
	generate_debris_handler(null, -40, 8, 0.7)

/*
 * reimp, attempts to flicker this machinery if the behavior is supported.
 */
/obj/machinery/get_spooked()
	return flicker()

/*
 * Base class, attempt to flicker. Returns TRUE if we complete our 'flicker
 * behavior', false otherwise.
 */
/obj/machinery/proc/flicker()
	return FALSE

/// Helper proc for telling a machine to start processing with the subsystem type that is located in its `subsystem_type` var.
/obj/machinery/proc/begin_processing()
	if(speed_process)
		START_PROCESSING(SSfastprocess, src)
		return
	var/datum/controller/subsystem/processing/subsystem = locate(subsystem_type) in Master.subsystems
	START_PROCESSING(subsystem, src)

/// Helper proc for telling a machine to stop processing with the subsystem type that is located in its `subsystem_type` var.
/obj/machinery/proc/end_processing()
	if(speed_process)
		STOP_PROCESSING(SSfastprocess, src)
		return
	var/datum/controller/subsystem/processing/subsystem = locate(subsystem_type) in Master.subsystems
	STOP_PROCESSING(subsystem, src)

// gotta go fast
/obj/machinery/makeSpeedProcess()
	if(speed_process)
		return
	speed_process = TRUE
	var/datum/controller/subsystem/processing/subsystem = locate(subsystem_type) in Master.subsystems
	STOP_PROCESSING(subsystem, src)
	START_PROCESSING(SSfastprocess, src)

// gotta go slow
/obj/machinery/makeNormalProcess()
	if(!speed_process)
		return
	speed_process = FALSE
	var/datum/controller/subsystem/processing/subsystem = locate(subsystem_type) in Master.subsystems
	STOP_PROCESSING(SSfastprocess, src)
	START_PROCESSING(subsystem, src)

/obj/machinery/has_prints()
	return TRUE

/obj/machinery/proc/locate_machinery()
	return

/obj/machinery/proc/set_frequency()
	return

///Early process for machines added to SSmachines.processing_early to prioritize power draw
/obj/machinery/proc/process_early()
	set waitfor = FALSE
	return PROCESS_KILL

/obj/machinery/process()//If you dont use process or power why are you here
	return PROCESS_KILL

///Late process for machines added to SSmachines.processing_late to gather accurate recordings
/obj/machinery/proc/process_late()
	set waitfor = FALSE
	return PROCESS_KILL

/obj/machinery/proc/process_atmos(seconds) //If you dont use process why are you here
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)
	return PROCESS_KILL

///Called when we want to change the value of the machine_stat variable. Holds bitflags.
/obj/machinery/proc/set_machine_stat(new_value)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(new_value == machine_stat)
		return
	. = machine_stat
	machine_stat = new_value
	on_set_machine_stat(.)

///Called when the value of `machine_stat` changes, so we can react to it.
/obj/machinery/proc/on_set_machine_stat(old_value)
	PROTECTED_PROC(TRUE)

	//From off to on.
	if((old_value & (NOPOWER|BROKEN|MAINT)) && !(machine_stat & (NOPOWER|BROKEN|MAINT)))
		set_is_operational(TRUE)
		return
	//From on to off.
	if(machine_stat & (NOPOWER|BROKEN|MAINT))
		set_is_operational(FALSE)

///Called when we want to change the value of the `is_operational` variable. Boolean.
/obj/machinery/proc/set_is_operational(new_value)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(new_value == is_operational)
		return
	. = is_operational
	is_operational = new_value
	on_set_is_operational(.)

///Called when the value of `is_operational` changes, so we can react to it.
/obj/machinery/proc/on_set_is_operational(old_value)
	PROTECTED_PROC(TRUE)

	return

/obj/machinery/emp_act(severity)
	. = ..()
	if(!use_power || machine_stat || (. & EMP_PROTECT_SELF))
		return
	use_energy(7.5 KILO JOULES / severity)
	new /obj/effect/temp_visual/emp(loc)

/obj/machinery/default_welder_repair(mob/user, obj/item/I)
	. = ..()
	if(.)
		set_machine_stat(machine_stat & ~BROKEN)

//sets the use_power var and then forces an area power update
///updates the use_power var for this machine and updates its static power usage from its area to reflect the new value
/obj/machinery/proc/update_use_power(new_use_power)
	SHOULD_CALL_PARENT(TRUE)
	if(new_use_power == use_power)
		return FALSE

	unset_static_power()

	var/new_usage = 0
	switch(new_use_power)
		if(IDLE_POWER_USE)
			new_usage = idle_power_usage
		if(ACTIVE_POWER_USE)
			new_usage = active_power_usage

	if(use_power == NO_POWER_USE)
		setup_area_power_relationship()
	else if(new_use_power == NO_POWER_USE)
		remove_area_power_relationship()

	static_power_usage = new_usage

	if(new_usage)
		var/area/our_area = get_area(src)
		our_area?.addStaticPower(new_usage, DYNAMIC_TO_STATIC_CHANNEL(power_channel))

	use_power = new_use_power

	if(use_power)
		power_change()

	return TRUE

///updates the power channel this machine uses. removes the static power usage from the old channel and readds it to the new channel
/obj/machinery/proc/update_power_channel(new_power_channel)
	SHOULD_CALL_PARENT(TRUE)
	if(new_power_channel == power_channel)
		return FALSE

	var/usage = unset_static_power()

	var/area/our_area = get_area(src)

	if(our_area && usage)
		our_area.addStaticPower(usage, DYNAMIC_TO_STATIC_CHANNEL(new_power_channel))

	power_channel = new_power_channel

	return TRUE

///internal proc that removes all static power usage from the current area
/obj/machinery/proc/unset_static_power()
	SHOULD_NOT_OVERRIDE(TRUE)

	var/old_usage = static_power_usage

	var/area/our_area = get_area(src)

	if(our_area && old_usage)
		our_area.removeStaticPower(old_usage, DYNAMIC_TO_STATIC_CHANNEL(power_channel))
		static_power_usage = 0

	return old_usage

/**
 * sets the power_usage linked to the specified use_power_mode to new_usage
 * e.g. update_mode_power_usage(ACTIVE_POWER_USE, 10) sets active_power_use = 10 and updates its power draw from the machines area if use_power == ACTIVE_POWER_USE
 *
 * Arguments:
 * * use_power_mode - the use_power power mode to change. if IDLE_POWER_USE changes idle_power_usage, ACTIVE_POWER_USE changes active_power_usage
 * * new_usage - the new value to set the specified power mode var to
 */
/obj/machinery/proc/update_mode_power_usage(use_power_mode, new_usage)
	SHOULD_CALL_PARENT(TRUE)
	if(use_power_mode == NO_POWER_USE)
		stack_trace("trying to set the power usage associated with NO_POWER_USE in update_mode_power_usage()!")
		return FALSE

	unset_static_power() //completely remove our static_power_usage from our area, then readd new_usage

	switch(use_power_mode)
		if(IDLE_POWER_USE)
			idle_power_usage = new_usage
		if(ACTIVE_POWER_USE)
			active_power_usage = new_usage

	if(use_power_mode == use_power)
		static_power_usage = new_usage

	var/area/our_area = get_area(src)

	if(our_area)
		our_area.addStaticPower(static_power_usage, DYNAMIC_TO_STATIC_CHANNEL(power_channel))

	return TRUE

///Get a valid powered area to reference for power use, mainly for wall-mounted machinery that isn't always mapped directly in a powered location.
/obj/machinery/proc/get_room_area()
	var/area/machine_area = get_area(src)
	if(isnull(machine_area))
		return null // ??

	// check our own loc first to see if its a powered area
	if(!machine_area.always_unpowered)
		return machine_area

	// loc area wasn't good, checking adjacent wall for a good area to use
	var/turf/mounted_wall = get_step(src, dir)
	if(isclosedturf(mounted_wall))
		var/area/wall_area = get_area(mounted_wall)
		if(!wall_area.always_unpowered)
			return wall_area

	// couldn't find a proper powered area on loc or adjacent wall, defaulting back to loc and blaming mappers
	return machine_area

///makes this machine draw power from its area according to which use_power mode it is set to
/obj/machinery/proc/update_current_power_usage()
	if(static_power_usage)
		unset_static_power()

	var/area/our_area = get_area(src)
	if(!our_area)
		return FALSE

	switch(use_power)
		if(IDLE_POWER_USE)
			static_power_usage = idle_power_usage
		if(ACTIVE_POWER_USE)
			static_power_usage = active_power_usage
		if(NO_POWER_USE)
			return

	if(static_power_usage)
		our_area.addStaticPower(static_power_usage, DYNAMIC_TO_STATIC_CHANNEL(power_channel))

	return TRUE

/obj/machinery/Topic(href, href_list, nowindow = 0, datum/ui_state/state = GLOB.default_state)
	if(..(href, href_list, nowindow, state))
		return TRUE
	return FALSE

/obj/machinery/ui_status(mob/user, datum/ui_state/state)
	if(!interact_offline && !is_operational)
		return UI_CLOSE

	return ..()

/obj/machinery/CouldUseTopic(mob/user)
	..()
	user.set_machine(src)

/obj/machinery/CouldNotUseTopic(mob/user)
	usr.unset_machine()

/obj/machinery/proc/dropContents()//putting for swarmers, occupent code commented out, someone can use later.
	var/turf/T = get_turf(src)
	for(var/atom/movable/AM in contents)
		AM.forceMove(T)

////////////////////////////////////////////////////////////////////////////////////////////

/obj/machinery/attack_ai(mob/user)
	if(iscogscarab(user))
		return
	if(isrobot(user))// For some reason attack_robot doesn't work
		var/mob/living/silicon/robot/R = user
		if(R.client && R.client.eye == R && !R.low_power_mode)// This is to stop robots from using cameras to remotely control machines; and from using machines when the borg has no power.
			return attack_hand(user)
	else
		return attack_hand(user)

/obj/machinery/attack_hand(mob/user)
	if(isobserver(user))
		return FALSE

	if(user.incapacitated)
		return TRUE

	if(!user.can_use_machinery(src))
		to_chat(user, span_warning("You don't have the dexterity to do this!"))
		return TRUE

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(!H.check_brain_for_complex_interactions())
			visible_message(span_warning("[H] stares cluelessly at [src] and drools."))
			to_chat(H, span_warning("You momentarily forget how to use [src]."))
			return TRUE

	if(panel_open)
		if(has_prints())
			add_fingerprint(user)
		return FALSE

	if(!interact_offline && !is_operational)
		return TRUE

	if(has_prints())
		add_fingerprint(user)

	return ..()

/obj/machinery/CheckParts(list/parts_list)
	..()
	RefreshParts()

/obj/machinery/proc/RefreshParts() //Placeholder proc for machines that are built using frames.
	return

/obj/machinery/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		on_deconstruction()
		if(component_parts && length(component_parts))
			spawn_frame(disassembled)
			for(var/obj/item/I in component_parts)
				I.forceMove(loc)
			component_parts.Cut()
	qdel(src)

/obj/machinery/proc/spawn_frame(disassembled)
	var/obj/machinery/constructable_frame/machine_frame/M = new /obj/machinery/constructable_frame/machine_frame(loc)
	. = M
	M.set_anchored(anchored)
	if(!disassembled)
		M.update_integrity(M.max_integrity * 0.5) //the frame is already half broken
	transfer_fingerprints_to(M)
	M.state = 2	// STATE_WIRED
	M.update_icon(UPDATE_ICON_STATE)

/obj/machinery/obj_break(damage_flag)
	. = ..()
	if(!(obj_flags & NODECONSTRUCT))
		if(machine_stat & BROKEN)
			return
		set_machine_stat(machine_stat | BROKEN)
		SEND_SIGNAL(src, COMSIG_MACHINERY_BROKEN, damage_flag)
		update_appearance()
		return TRUE

/**
 * Checks if the machine is in a state where it can be deconstructed with a crowbar,
 * which is used by the default crowbar deconstruction method.
 */
/obj/machinery/proc/can_crowbar_deconstruct()
	PROTECTED_PROC(TRUE)
	return panel_open

/obj/machinery/proc/default_deconstruction_crowbar(mob/user, obj/item/I, ignore_panel = 0)
	add_fingerprint(user)
	if(I.tool_behaviour != TOOL_CROWBAR)
		return FALSE
	if(!can_crowbar_deconstruct())
		return ITEM_INTERACT_BLOCKING
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(!I.use_tool(src, user, 1 SECONDS * construction_mod, volume = 0))
		return FALSE
	if((panel_open || ignore_panel) && !(obj_flags & NODECONSTRUCT))
		deconstruct(TRUE)
		to_chat(user, span_notice("You disassemble [src]."))
		I.play_tool_sound(user, I.tool_volume)
		return TRUE
	return FALSE

/obj/machinery/proc/default_deconstruction_screwdriver(mob/user, obj/item/screwdriver)
	add_fingerprint(user)
	if(screwdriver.tool_behaviour != TOOL_SCREWDRIVER)
		return NONE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(!screwdriver.use_tool(src, user, 1 SECONDS * construction_mod, volume = 0))
		return NONE
	if(!(obj_flags & NODECONSTRUCT))
		toggle_panel_open()
		balloon_alert(user, "maintenance hatch [panel_open ? "opened" : "closed"]")
		screwdriver.play_tool_sound(user, screwdriver.tool_volume)
		return ITEM_INTERACT_SUCCESS
	return NONE

/obj/machinery/proc/default_change_direction_wrench(mob/user, obj/item/I)
	add_fingerprint(user)
	if(I.tool_behaviour != TOOL_WRENCH)
		return FALSE
	if(!I.use_tool(src, user, 0, volume = 0))
		return FALSE
	if(panel_open)
		setDir(turn(dir,-90))
		SEND_SIGNAL(src, COMSIG_MACHINERY_DEFAULT_ROTATE_WRENCH, user, I)
		to_chat(user, span_notice("You rotate [src]."))
		I.play_tool_sound(user, I.tool_volume)
		return TRUE
	return FALSE

/obj/machinery/default_unfasten_wrench(mob/user, obj/item/I, time)
	. = ..()
	if(.)
		power_change()

/obj/machinery/attackby(obj/item/item, mob/living/user, list/modifiers)
	if(has_prints() && !(istype(item, /obj/item/detective_scanner)))
		add_fingerprint(user)

	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(item, /obj/item/stack/nanopaste))
		var/obj/item/stack/nanopaste/nanopaste = item
		if(machine_stat & BROKEN)
			to_chat(user, span_notice("[src] is too damaged to be fixed with nanopaste!"))
			return ATTACK_CHAIN_PROCEED
		if(obj_integrity == max_integrity)
			to_chat(user, span_notice("[src] is fully intact."))
			return ATTACK_CHAIN_PROCEED
		if(being_repaired)
			return ATTACK_CHAIN_PROCEED
		if(nanopaste.get_amount() < 1)
			to_chat(user, span_warning("You don't have enough to complete this task!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("You start applying [nanopaste] to [src]."))
		being_repaired = TRUE
		CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
		var/result = do_after(user, 3 SECONDS * construction_mod, src, category = DA_CAT_TOOL)
		being_repaired = FALSE
		if(!result || QDELETED(nanopaste))
			return ATTACK_CHAIN_PROCEED
		if(!nanopaste.use(1))
			to_chat(user, span_warning("You don't have enough nanopaste to complete this task!")) // this is here, as we don't want to use nanopaste until you finish applying
			return ATTACK_CHAIN_PROCEED
		update_integrity(min(obj_integrity + 50, max_integrity))
		user.visible_message(
			span_notice("[user] applied some [nanopaste.name] at [src]'s damaged areas."),
			span_notice("You apply some [nanopaste.name] at [src]'s damaged areas."),
		)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/proc/exchange_parts(mob/user, obj/item/storage/part_replacer/W)
	var/shouldplaysound = 0
	if(obj_flags & NODECONSTRUCT)
		return FALSE
	if(istype(W) && component_parts)
		if(panel_open || W.works_from_distance)
			if(!W.works_from_distance)
				add_fingerprint(user)
			var/obj/item/circuitboard/CB = locate(/obj/item/circuitboard) in component_parts
			var/P
			if(W.works_from_distance)
				to_chat(user, display_parts(user))
			for(var/obj/item/stock_parts/A in component_parts)
				for(var/D in CB.req_components)
					if(ispath(A.type, D))
						P = D
						break
				for(var/obj/item/stock_parts/B in W.contents)
					if(istype(B, P) && istype(A, P))
						if(ispath(B.type, /obj/item/stock_parts/cell))
							var/obj/item/stock_parts/cell/tA = A
							var/obj/item/stock_parts/cell/tB = B
							if(!(tB.maxcharge > tA.maxcharge) && !((tB.maxcharge == tA.maxcharge) && (tB.charge > tA.charge)))
								continue
						else if(B.rating <= A.rating)
							continue
						W.remove_from_storage(B, src)
						W.handle_item_insertion(A, 1)
						component_parts -= A
						component_parts += B
						B.loc = null
						to_chat(user, span_notice("[A.name] replaced with [B.name]."))
						shouldplaysound = 1
						break
			RefreshParts()
		else
			to_chat(user, display_parts(user))
		if(shouldplaysound)
			W.play_rped_sound()
		return 1
	else
		return 0

/obj/machinery/proc/display_parts(mob/user)
	. = list(span_notice("Following parts detected in the machine:"))
	for(var/obj/item/C in component_parts)
		. += span_notice("[icon2html(C, user)] [C.name]")
	. = jointext(., "\n")

/obj/machinery/examine(mob/user)
	. = ..()
	if(machine_stat & BROKEN)
		. += span_notice("It looks broken and non-functional.")
	if(!(resistance_flags & INDESTRUCTIBLE))
		if(resistance_flags & ON_FIRE)
			. += span_warning("It's on fire!")
		var/healthpercent = (obj_integrity/max_integrity) * 100
		switch(healthpercent)
			if(50 to 99)
				. +=  span_notice("It looks slightly damaged.")
			if(25 to 50)
				. +=  span_notice("It appears heavily damaged.")
			if(0 to 25)
				. +=  span_warning("It's falling apart!")

	if((user.research_scanner || user.check_smart_brain()) && component_parts)
		. += display_parts(user)

/obj/machinery/examine_descriptor(mob/user)
	return "машинерия"

/obj/machinery/examine_descriptor_gender()
	return "female"

/obj/machinery/proc/on_assess_perp(mob/living/carbon/human/perp)
	return 0

/obj/machinery/proc/is_assess_emagged()
	return (obj_flags & EMAGGED)

/obj/machinery/proc/assess_perp(mob/living/carbon/human/perp, check_access, auth_weapons, check_records, check_arrest)
	var/threatcount = 0	//the integer returned

	if(is_assess_emagged())
		return 10	//if emagged, always return 10.

	threatcount += on_assess_perp(perp)
	if(threatcount >= 10)
		return threatcount

	//Agent cards lower threatlevel.
	if(locate(/obj/item/card/id/syndicate) in perp.get_all_id_cards())
		threatcount -= 2
	// A proper	CentCom id is hard currency.
	else if(locate(/obj/item/card/id/centcom) in perp.get_all_id_cards())
		threatcount -= 2

	if(check_access && !allowed(perp))
		threatcount += 4
	if(auth_weapons && !(ACCESS_WEAPONS in perp.get_access()))
		if(check_for_weapons(perp.l_hand))
			threatcount += 4
		if(check_for_weapons(perp.r_hand))
			threatcount += 4
		if(check_for_weapons(perp.belt))
			threatcount += 4
		if(check_for_weapons(perp.s_store))
			threatcount += 4

	if(check_records || check_arrest)
		var/perpname = perp.get_visible_name(add_id_name = FALSE)

		var/datum/data/record/R = find_security_record("name", perpname)
		if(check_records && !R)
			threatcount += 4

		if(R && R.fields["criminal"])
			switch(R.fields["criminal"])
				if(SEC_RECORD_STATUS_EXECUTE)
					threatcount += 7
				if(SEC_RECORD_STATUS_ARREST)
					threatcount += 5

	return threatcount

/obj/machinery/proc/check_for_weapons(obj/item/slot_item)
	if(istype(slot_item) && slot_item.needs_permit)
		return TRUE
	return FALSE

/obj/machinery/proc/shock(mob/living/user, prb)
	if(!istype(user) || !is_operational)
		return FALSE
	CALCULATE_SKILL_MOD(user, ELECTRICITY_NEGATIVE_CHANCE_MOD, prob_mod)
	if(!prob(prb * prob_mod))
		return FALSE
	do_sparks(5, TRUE, src)
	if(electrocute_mob(user, get_area(src), src, siemens_strength, TRUE))
		return TRUE
	return FALSE

//called on machinery construction (i.e from frame to machinery) but not on initialization
/obj/machinery/proc/on_construction()
	return

/obj/machinery/proc/on_deconstruction()
	return

/obj/machinery/zap_act(power, zap_flags)
	if(prob(60) && (zap_flags & ZAP_MACHINE_EXPLOSIVE) && !(resistance_flags & INDESTRUCTIBLE))
		explosion(src, devastation_range = 1, heavy_impact_range = 2, light_impact_range = 4, adminlog = FALSE, smoke = FALSE)
		return ..()

	if(!(zap_flags & ZAP_OBJ_DAMAGE))
		return ..()

	take_damage(power * 5e-4, BURN, ENERGY)

	if(prob(40))
		emp_act(EMP_LIGHT)

	power -= power * 5e-4
	return ..()

/obj/machinery/proc/adjust_item_drop_location(atom/movable/dropped_atom) // Adjust item drop location to a 3x3 grid inside the tile, returns slot id from 0 to 8
	var/md5 = md5(dropped_atom.name) // Oh, and it's deterministic too. A specific item will always drop from the same slot.
	for(var/i in 1 to 32)
		. += hex2num(md5[i])
	. = . % 9
	dropped_atom.pixel_x = -8 + ((.%3)*8)
	dropped_atom.pixel_y = -8 + (round( . / 3)*8)

/**
 * Alerts the AI that a hack is in progress.
 *
 * Sends all AIs a message that a hack is occurring.  Specifically used for space ninja tampering as this proc was originally in the ninja files.
 * However, the proc may also be used elsewhere.
 */
/obj/machinery/proc/AI_notify_hack()
	var/alertstr = span_userdanger("Network Alert: Hacking attempt detected[get_area(src)?" in [get_area_name(src, TRUE)]":". Unable to pinpoint location"].")
	for(var/mob/living/silicon/ai/AI in GLOB.player_list)
		to_chat(AI, alertstr)

/obj/machinery/extinguish_light(force = FALSE)
	if(light_on)
		set_light_on(FALSE)


/**
 * Makes sure the user is allowed to interact with the machine when they use a shortcut, like Control or Alt-clicking.
 *
 * Arguments:
 * * user - the mob who is trying to interact with the machine.
 */
/obj/machinery/proc/can_use_shortcut(mob/living/user)
	if(user.incapacitated)
		to_chat(user, span_warning("You can't do that right now!"))
		return FALSE

	if(ishuman(user) && in_range(src, user))
		return TRUE

	if(issilicon(user))
		return TRUE

	return FALSE

///Called when we want to change the value of the `panel_open` variable. Boolean.
/obj/machinery/proc/set_panel_open(new_value)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(panel_open == new_value)
		return
	var/old_value = panel_open
	panel_open = new_value
	on_set_panel_open(old_value)
	update_appearance()

///Called when the value of `panel_open` changes, so we can react to it.
/obj/machinery/proc/on_set_panel_open(old_value)
	PROTECTED_PROC(TRUE)

	return

/// Toggles the panel_open var. Defined for convienience
/obj/machinery/proc/toggle_panel_open()
	SHOULD_NOT_OVERRIDE(TRUE)

	set_panel_open(!panel_open)

/obj/machinery/proc/create_logistics_adapter()
	if(GetComponent(/datum/component/material_container))
		return new /datum/logistics_adapter/material_container(src)
	return null

/obj/machinery/vv_edit_var(vname, vval)
	if(vname == NAMEOF(src, machine_stat))
		set_machine_stat(vval)
		datum_flags |= DF_VAR_EDITED
		return TRUE
	if(vname == NAMEOF(src, critical_machine))
		if(critical_machine == !!vval) // boolean cast in case a badmin tries to set it to 2 for some reason
			return FALSE
		critical_machine = !!vval
		if(critical_machine)
			AddElement(/datum/element/block_area_power_fail)
		else
			RemoveElement(/datum/element/block_area_power_fail)
		datum_flags |= DF_VAR_EDITED
		return TRUE

	return ..()

