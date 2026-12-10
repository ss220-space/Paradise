// the SMES
// stores power

#define PORTABLE_SMES_LEVEL_ZERO 0.05
#define PORTABLE_SMES_LEVEL_LOW 0.30
#define PORTABLE_SMES_LEVEL_MIDDLE 0.50
#define PORTABLE_SMES_LEVEL_HIGH 0.70
#define PORTABLE_SMES_LEVEL_FULL 0.95

/obj/machinery/power/smes
	name = "power storage unit"
	desc = "A high-capacity superconducting magnetic energy storage (SMES) unit."
	icon_state = "smes"
	base_icon_state = "smes"
	density = TRUE
	use_power = NO_POWER_USE
	circuit = /obj/item/circuitboard/smes
	can_change_cable_layer = TRUE

	/// The initial charge of this smes.
	var/charge = 0
	/// Max capacity of all cells in this smes
	VAR_PROTECTED/total_capacity = 0

	/// TRUE = attempting to charge, FALSE = not attempting to charge
	var/input_attempt = TRUE
	/// TRUE = actually inputting, FALSE = not inputting
	var/inputting = TRUE
	/// amount of power the SMES attempts to charge by
	var/input_level = 50 KILO WATTS
	/// cap on input_level
	var/input_level_max = 200 KILO WATTS
	/// amount of charge available from input last tick
	var/input_available = 0

	/// TRUE = attempting to output, FALSE = not attempting to output
	var/output_attempt = TRUE
	/// TRUE = actually outputting, FALSE = not outputting
	var/outputting = TRUE
	/// amount of power the SMES attempts to output
	var/output_level = 50 KILO WATTS
	/// cap on output_level
	var/output_level_max = 200 KILO WATTS
	/// amount of power actually outputted. may be less than output_level if the powernet returns excess power
	var/output_used = 0
	/// the emissive light mask icon
	var/light_mask = "smes-emissive"
	///Should we show display lights
	var/show_display_lights = TRUE
	/// Terminal for charging this smes
	var/obj/machinery/power/terminal/terminal = null

/obj/machinery/power/smes/Initialize(mapload)
	. = ..()

	//screentips
	register_context()

	///initial charge
	if(charge)
		for(var/obj/item/stock_parts/cell/power_cell in component_parts)
			power_cell.use(power_cell.charge())
			if(charge)
				charge -= power_cell.give(charge)
		charge = 0

	//locate terminal
	dir_loop:
		for(var/direction in GLOB.cardinal)
			var/turf/turf = get_step(src, direction)
			for(var/obj/machinery/power/terminal/term in turf)
				if(term && term.dir == REVERSE_DIR(direction))
					terminal = term
					break dir_loop
	if(!terminal)
		obj_break()
		return
	terminal.master = src
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/power/smes/upgraded
	circuit = /obj/item/circuitboard/smes/up

/obj/machinery/power/smes/get_cell()
	var/obj/item/stock_parts/cell/lowest_charged_part
	for(var/obj/item/stock_parts/cell/power_cell in component_parts)
		if(lowest_charged_part && (power_cell.charge >= lowest_charged_part.charge || (power_cell.charge == power_cell.maxcharge)))
			continue
		lowest_charged_part = power_cell
	return lowest_charged_part

/obj/machinery/power/smes/on_construction(mob/user)
	var/obj/structure/cable/C = locate() in loc
	if(!QDELETED(C))
		cable_layer = C.cable_layer
		connect_to_network()

/obj/machinery/power/smes/disconnect_terminal()
	if(terminal)
		terminal.master = null
		terminal = null
		obj_break()

/obj/machinery/power/smes/Destroy()
	if(SSticker.IsRoundInProgress())
		var/turf/turf = get_turf(src)
		message_admins("[src] deleted at [ADMIN_VERBOSEJMP(turf)]")
		log_game("[src] deleted at [AREACOORD(turf)]")
		investigate_log("deleted at [AREACOORD(turf)]", INVESTIGATE_ENGINE)
	disconnect_terminal()
	return ..()

/obj/machinery/power/smes/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = NONE
	if(isnull(held_item))
		return

	if(istype(held_item, /obj/item/stack/cable_coil) && !terminal && can_place_terminal(user, held_item, silent = TRUE))
		context[SCREENTIP_CONTEXT_LMB] = "Install terminal"
		return CONTEXTUAL_SCREENTIP_SET

	if(held_item.tool_behaviour == TOOL_SCREWDRIVER)
		context[SCREENTIP_CONTEXT_LMB] = "[panel_open ? "Close" : "Open"] panel"
		return CONTEXTUAL_SCREENTIP_SET
	if(held_item.tool_behaviour == TOOL_WRENCH && panel_open)
		context[SCREENTIP_CONTEXT_LMB] = "Rotate"
		return CONTEXTUAL_SCREENTIP_SET
	else if(held_item.tool_behaviour == TOOL_WIRECUTTER && terminal && panel_open)
		context[SCREENTIP_CONTEXT_LMB] = "Cut terminal"
		return CONTEXTUAL_SCREENTIP_SET
	else if(held_item.tool_behaviour == TOOL_CROWBAR && !terminal && panel_open)
		context[SCREENTIP_CONTEXT_LMB] = "Deconstruct"
		return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/power/smes/examine(user)
	. = ..()

	. += span_notice("Its maintenance panel can be [EXAMINE_HINT("screwed")] [panel_open ? "closed" : "opened"].")
	if(panel_open)
		if(!terminal)
			. += span_notice("It can be [EXAMINE_HINT("pried")] apart.")
		. += span_notice("It can [EXAMINE_HINT("wrenched")] to rotate.")

	if(!terminal)
		. += span_warning("A terminal that requires [EXAMINE_HINT("10 cable pieces")] needs to be installed!.")
	else if(panel_open)
		. += span_notice("The terminal can be [EXAMINE_HINT("cut")] apart.")

/obj/machinery/power/smes/update_overlays()
	. = ..()
	if(panel_open || !is_operational)
		return

	if(show_display_lights)
		. += "smes-op[outputting ? 1 : 0]"

		if(inputting)
			. += "smes-oc1"
		else if(input_attempt)
			. += "smes-oc0"

		var/clevel = chargedisplay()
		if(clevel > 0)
			. += "smes-og[clevel]"

		. += emissive_appearance(icon, light_mask, src, alpha = src.alpha)

/// Returns the total charge of this smes
/obj/machinery/power/smes/proc/total_charge()
	PROTECTED_PROC(TRUE)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_BE_PURE(TRUE)

	for(var/obj/item/stock_parts/cell/power_cell in component_parts)
		. += power_cell.charge()

/**
 * Adjusts the total charge of this smes
 * Arguments
 *
 * * charge_adjust - the amount of give/take from this smes
 */
/obj/machinery/power/smes/proc/adjust_charge(charge_adjust)
	var/give = charge_adjust > 0
	charge_adjust = abs(charge_adjust)
	for(var/obj/item/stock_parts/cell/power_cell in component_parts)
		var/amount_adjusted
		if(give)
			amount_adjusted = power_cell.give(charge_adjust)
		else
			amount_adjusted = power_cell.use(charge_adjust, TRUE)

		. += amount_adjusted
		charge_adjust -= amount_adjusted
		if(!charge_adjust)
			return

/obj/machinery/power/smes/RefreshParts()
	SHOULD_CALL_PARENT(FALSE)

	var/power_coefficient = 0
	for(var/obj/item/stock_parts/capacitor/capacitor in component_parts)
		power_coefficient += capacitor.rating
	input_level_max = initial(input_level_max) * power_coefficient
	output_level_max = initial(output_level_max) * power_coefficient

	total_capacity = 0
	for(var/obj/item/stock_parts/cell/power_cell in component_parts)
		total_capacity += power_cell.max_charge()

	update_static_data_for_all_viewers()

/obj/machinery/power/smes/proc/get_capacity()
	return total_capacity

/obj/machinery/power/smes/should_have_node()
	return TRUE

/**
 * Can we place the terminal based on the players position
 *
 * Arguments
 * * mob/living/user - the player attempting to install the cable
 * * obj/item/stack/cable_coil/installing_cable - the cable coil used to install the terminal
 * * silent - should we display error messages
*/
/obj/machinery/power/smes/proc/can_place_terminal(mob/living/user, obj/item/stack/cable_coil/installing_cable, silent = TRUE)
	PRIVATE_PROC(TRUE)

	var/set_dir = get_dir(user, src)
	if(set_dir & (set_dir - 1))//we don't want diagonal click
		return FALSE

	var/turf/terminal_turf = get_turf(user)
	if(user.loc == loc)
		if(!silent && user)
			balloon_alert(user, "you're on the same tile!")
		return FALSE
	if(!terminal_turf.can_have_cabling())
		if(!silent && user)
			balloon_alert(user, "can't place cable here!")
		return FALSE
	if(!panel_open)
		if(!silent && user)
			balloon_alert(user, "open the maintenance panel!")
		return FALSE
	if(terminal_turf.underfloor_accessibility < UNDERFLOOR_INTERACTABLE)
		if(!silent && user)
			balloon_alert(user, "remove the floor plating!")
		return FALSE
	if(terminal)
		if(!silent && user)
			balloon_alert(user, "already wired!")
		return FALSE
	if(installing_cable.get_amount() < 10)
		if(!silent && user)
			balloon_alert(user, "need ten lengths of cable!")
		return FALSE
	return TRUE

/obj/machinery/power/smes/proc/check_electrocute(mob/user, power_source, obj/source)
	CALCULATE_SKILL_MOD(user, ELECTRICITY_NEGATIVE_CHANCE_MOD, prob_mod)
	if(prob(50 * prob_mod) && electrocute_mob(user, power_source, source, 1, TRUE))
		do_sparks(5, TRUE, src)
		return TRUE
	return FALSE

// adapted from APC item interacts for cable act handling
/obj/machinery/power/smes/item_interaction(mob/living/user, obj/item/stack/cable_coil/installing_cable, list/modifiers)
	. = NONE
	if(istype(installing_cable))
		. = ITEM_INTERACT_BLOCKING
		if(!can_place_terminal(user, installing_cable, silent = FALSE))
			return ITEM_INTERACT_BLOCKING

		//select cable layer
		var/terminal_cable_layer = installing_cable.target_layer
		if(LAZYACCESS(modifiers, RIGHT_CLICK))
			var/choice = tgui_input_list(user, "Select Power Input Cable Layer", "Select Cable Layer", GLOB.cable_name_to_layer)
			if(isnull(choice) \
				|| !user.is_in_hands(installing_cable) \
				|| !user.Adjacent(src) \
				|| user.incapacitated \
				|| !can_place_terminal(user, installing_cable, silent = TRUE) \
			)
				return ITEM_INTERACT_BLOCKING
			terminal_cable_layer = GLOB.cable_name_to_layer[choice]
		user.visible_message(span_notice("[user.name] starts adding cables to [src]."))
		balloon_alert(user, "adding cables...")
		playsound(src, 'sound/items/deconstruct.ogg', 50, TRUE)

		//use cable
		if(!do_after(user, 2 SECONDS, target = src))
			return ITEM_INTERACT_BLOCKING
		if(!can_place_terminal(user, installing_cable, silent = TRUE))
			return ITEM_INTERACT_BLOCKING
		var/obj/item/stack/cable_coil/cable = installing_cable
		var/turf/turf = get_turf(user)
		var/obj/structure/cable/connected_cable = turf.get_cable_node(terminal_cable_layer) //get the connecting node cable, if there's one
		if(check_electrocute(user, connected_cable, connected_cable))
			return ITEM_INTERACT_BLOCKING
		cable.use(10)
		user.visible_message(span_notice("[user.name] adds cables to [src]."))
		balloon_alert(user, "cables added")

		//build the terminal and link it to the network
		terminal = new(turf)
		terminal.master = src
		terminal.cable_layer = terminal_cable_layer
		terminal.setDir(get_dir(turf, src))
		terminal.connect_to_network()
		set_machine_stat(machine_stat & ~BROKEN)
		return ITEM_INTERACT_SUCCESS

/obj/machinery/power/smes/update_icon_state()
	. = ..()
	icon_state = panel_open ? "[base_icon_state]-o" : base_icon_state

/obj/machinery/power/smes/screwdriver_act(mob/living/user, obj/item/tool)
	return default_deconstruction_screwdriver(user, tool)

/obj/machinery/power/smes/wirecutter_act(mob/living/user, obj/item/item)
	if(terminal && panel_open)
		if(HAS_TRAIT(terminal, TRAIT_UNDERFLOOR))
			balloon_alert(user, "expose the terminal first!")
			return ITEM_INTERACT_BLOCKING
		terminal.dismantle(user, item)
		return ITEM_INTERACT_SUCCESS
	return ITEM_INTERACT_BLOCKING

/obj/machinery/power/smes/crowbar_act(mob/living/user, obj/item/tool)
	if(terminal)
		balloon_alert(user, "remove the power terminal!")
		return ITEM_INTERACT_BLOCKING

	if(default_deconstruction_crowbar(user, tool))
		var/turf/ground = get_turf(src)
		message_admins("[src] has been deconstructed by [ADMIN_LOOKUPFLW(user)] in [ADMIN_VERBOSEJMP(ground)].")
		log_game("[key_name(user)] deconstructed [src]")
		investigate_log("deconstructed by [key_name(user)] at [AREACOORD(src)].", INVESTIGATE_ENGINE)
		return ITEM_INTERACT_SUCCESS

	return ITEM_INTERACT_BLOCKING

//changing direction using wrench
/obj/machinery/power/smes/wrench_act(mob/living/user, obj/item/tool)
	. = ITEM_INTERACT_FAILURE
	if(default_change_direction_wrench(user, tool))
		disconnect_terminal()
		for(var/obj/machinery/power/terminal/term in get_step(src, dir))
			if(term && term.dir == REVERSE_DIR(dir))
				terminal = term
				terminal.master = src
				to_chat(user, span_notice("Terminal found."))
				set_machine_stat(machine_stat & ~BROKEN)
				update_appearance(UPDATE_OVERLAYS)
				return ITEM_INTERACT_SUCCESS
		to_chat(user, span_alert("No power terminal found."))

/obj/machinery/power/smes/cable_layer_act(mob/living/user, obj/item/tool)
	if(!panel_open)
		balloon_alert(user, "open panel first!")
		return ITEM_INTERACT_BLOCKING
	return ..()

/obj/machinery/power/smes/multitool_act(mob/living/user, obj/item/tool)
	. = ..()
	if(. == ITEM_INTERACT_SUCCESS)
		connect_to_network()

///Returns the charge level this smes is at 0->5 for display purposes
/obj/machinery/power/smes/proc/chargedisplay()
	SHOULD_BE_PURE(TRUE)

	return clamp(round(5 * (total_charge() / total_capacity)), 0, 5)

/obj/machinery/power/smes/process(seconds_per_tick)
	if(!is_operational)
		return

	//store machine state to see if we need to update the icon overlays
	var/last_disp = chargedisplay()
	var/last_chrg = inputting
	var/last_onln = outputting

	//outputting
	if(output_attempt && powernet)
		var/output_energy = power_to_energy(output_level)

		output_used = 0
		if(output_energy <= 0)
			outputting = FALSE
		else
			outputting = TRUE

			// reduce the storage (may be recovered in /restore() if excessive)
			output_used = adjust_charge(-output_energy)
			if(output_used)
				add_avail(output_used)

				// either from no charge or set to 0
				if(output_used < 0.1)
					outputting = FALSE
					investigate_log("lost power and turned off", INVESTIGATE_ENGINE)
			else
				outputting = FALSE
	else
		outputting = FALSE

	//inputting
	if(input_attempt && terminal)
		var/input_energy = power_to_energy(input_level)

		input_available = terminal.surplus()
		if(input_energy <= 0)
			inputting = FALSE
		else
			inputting = TRUE

			// increase the charge
			var/load = adjust_charge(min(input_energy, input_available))
			if(load)
				terminal.add_load(load) // add the load to the terminal side network
			else
				inputting = FALSE
	else
		inputting = FALSE

	// only update icon if state changed
	if(last_disp != chargedisplay() || last_chrg != inputting || last_onln != outputting)
		update_appearance(UPDATE_OVERLAYS)

// called after all power processes are finished
// restores charge level to smes if there was excess this ptick
/obj/machinery/power/smes/proc/restore()
	if(!is_operational)
		return

	if(!outputting)
		output_used = 0
		return

	var/excess = min(output_used, powernet.netexcess) // clamp it to how much was actually output by this SMES last ptick

	// now recharge this amount
	var/clev = chargedisplay()

	excess = adjust_charge(excess) // restore unused power
	powernet.netexcess -= excess // remove the excess from the powernet, so later SMESes don't try to use it

	output_used -= excess

	if(clev != chargedisplay()) //if needed updates the icons overlay
		update_appearance(UPDATE_OVERLAYS)

/obj/machinery/power/smes/attack_ai(mob/user)
	add_hiddenprint(user)
	ui_interact(user)

/obj/machinery/power/smes/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/power/smes/attack_hand(mob/user)
	if(..())
		return TRUE

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/power/smes/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Smes", name)
		ui.open()

/obj/machinery/power/smes/ui_static_data(mob/user)
	. = list(
		"capacity" = total_capacity,
		"inputLevelMax" = input_level_max,
		"outputLevelMax" = output_level_max,
	)

/obj/machinery/power/smes/ui_data()
	. = list(
		"charge" = total_charge(),
		"inputAttempt" = input_attempt,
		"inputting" = inputting,
		"inputLevel" = input_level,
		"inputAvailable" = energy_to_power(input_available),
		"outputAttempt" = output_attempt,
		"outputLevel" = output_level,
		"outputUsed" = energy_to_power(output_used),
		"outputting" = outputting,
	)

/obj/machinery/power/smes/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("tryinput")
			inputting(!input_attempt)
			log_smes(ui.user)
			update_appearance(UPDATE_OVERLAYS)
			return TRUE

		if("tryoutput")
			outputting(!output_attempt)
			log_smes(ui.user)
			update_appearance(UPDATE_OVERLAYS)
			return TRUE

		if("input")
			var/target = params["target"]
			var/adjust = text2num(params["adjust"])
			if(target == "min")
				target = 0
				. = TRUE
			else if(target == "max")
				target = input_level_max
				. = TRUE
			else if(adjust)
				target = input_level + adjust
				. = TRUE
			else if(text2num(target) != null)
				target = text2num(target)
				. = TRUE
			if(.)
				input_level = clamp(target, 0, input_level_max)
				log_smes(ui.user)
				return

		if("output")
			var/target = params["target"]
			var/adjust = text2num(params["adjust"])
			if(target == "min")
				target = 0
				. = TRUE
			else if(target == "max")
				target = output_level_max
				. = TRUE
			else if(adjust)
				target = output_level + adjust
				. = TRUE
			else if(text2num(target) != null)
				target = text2num(target)
				. = TRUE
			if(.)
				output_level = clamp(target, 0, output_level_max)
				log_smes(ui.user)

/obj/machinery/power/smes/proc/inputting(do_input)
	input_attempt = do_input
	if(!input_attempt)
		inputting = 0

/obj/machinery/power/smes/proc/outputting(do_output)
	output_attempt = do_output
	if(!output_attempt)
		outputting = 0

///Logs the current state of this smes
/obj/machinery/power/smes/proc/log_smes(mob/user)
	PRIVATE_PROC(TRUE)

	investigate_log("Input/Output: [input_level]/[output_level] | Charge: [total_charge()] | Output-mode: [output_attempt?"ON":"OFF"] | Input-mode: [input_attempt?"AUTO":"OFF"] by [user ? key_name(user) : "outside forces"]", INVESTIGATE_ENGINE)

/obj/machinery/power/smes/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	inputting(rand(0, 1))
	outputting(rand(0, 1))
	output_level = rand(0, output_level_max)
	input_level = rand(0, input_level_max)
	adjust_charge(-STANDARD_BATTERY_CHARGE / severity)
	update_appearance(UPDATE_OVERLAYS)
	log_smes()

/obj/machinery/power/smes/proc/ion_act()
	if(is_station_level(src.z))
		if(prob(1)) //explosion
			visible_message("The [src.name] is making strange noises!", span_warning("You hear sizzling electronics."))
			addtimer(CALLBACK(src, PROC_REF(post_ion)), pick(4, 5, 6, 7, 10, 14) SECONDS)
			return
		if(prob(15)) //Power drain
			do_sparks(3, TRUE, src)
			if(prob(50))
				emp_act(EMP_HEAVY)
			else
				emp_act(EMP_LIGHT)
		if(prob(5)) //smoke only
			var/datum/effect_system/fluid_spread/smoke/smoke = new
			smoke.set_up(amount = 3, location = src.loc)
			smoke.attach(src)
			smoke.start()

/obj/machinery/power/smes/proc/post_ion()
	var/datum/effect_system/fluid_spread/smoke/smoke = new
	var/turf/location = get_turf(src)
	smoke.set_up(amount = 3, location = location)
	smoke.attach(src)
	smoke.start()
	explosion(location, devastation_range = -1, heavy_impact_range = 0, light_impact_range = 1, flash_range = 3, adminlog = TRUE, ignorecap = FALSE, cause = src)
	qdel(src)

// Variant of SMES that starts with super power cells for higher longevity
/obj/machinery/power/smes/super
	name = "super capacity power storage unit"
	desc = "A super-capacity superconducting magnetic energy storage (SMES) unit. Relatively rare, and typically installed in long-range outposts where minimal maintenance is expected."
	circuit = /obj/item/circuitboard/smes/super

/obj/machinery/power/smes/super/full
	charge = 100 * STANDARD_BATTERY_CHARGE

/obj/machinery/power/smes/full
	charge = 50 * STANDARD_BATTERY_CHARGE

/obj/machinery/power/smes/engineering
	charge = 50 * STANDARD_BATTERY_CHARGE // Engineering starts with some charge for singulo //sorry little one, singulo as engine is gone
	output_level = 90 KILO WATTS

/obj/machinery/power/smes/magical
	name = "magical power storage unit"
	desc = "A high-capacity superconducting magnetic energy storage (SMES) unit. Magically produces power."

/obj/machinery/power/smes/magical/adjust_charge(charge_adjust)
	//give charge without consuming anything
	if(charge_adjust < 0)
		return abs(charge_adjust)
	//no point charging this already infinite smes
	return 0

/obj/machinery/power/smes/vintage
	desc = "A high-capacity superconducting magnetic energy storage (SMES) unit. Old but not useless."
	icon_state = "oldsmes"
	base_icon_state = "oldsmes"

// MARK: Portable SMES

/obj/machinery/power/smes/portable
	name = "portable power storage unit"
	desc = "A high-capacity portable superconducting magnetic energy storage (Portable SMES) unit. Lower capacity then stationary variant, but can be moved to another place."
	icon_state = "minismes_0"
	base_icon_state = "minismes"
	interact_offline = TRUE
	anchored = FALSE

/obj/machinery/power/smes/portable/Initialize(mapload)
	. = ..()
	set_machine_stat(NONE)

/obj/machinery/power/smes/portable/wrench_act(mob/living/user, obj/item/tool)
	if(!anchored)
		return ITEM_INTERACT_BLOCKING
	. = ..()
	if(. != ITEM_INTERACT_SUCCESS)
		return
	inputting = FALSE
	qdel(terminal)
	disconnect_terminal()
	anchored = FALSE
	return ITEM_INTERACT_SUCCESS

/obj/machinery/power/smes/portable/screwdriver_act(mob/living/user, obj/item/tool)
	return ITEM_INTERACT_BLOCKING

/obj/machinery/power/smes/portable/update_icon_state()
	. = ..()
	var/clevel = chargedisplay()
	icon_state = "minismes_[clevel]"

/obj/machinery/power/smes/portable/chargedisplay()
	if(total_charge() >= PORTABLE_SMES_LEVEL_FULL * total_capacity)
		return 5
	if(total_charge() >= PORTABLE_SMES_LEVEL_HIGH * total_capacity)
		return 4
	if(total_charge() >= PORTABLE_SMES_LEVEL_MIDDLE * total_capacity)
		return 3
	if(total_charge() >= PORTABLE_SMES_LEVEL_LOW * total_capacity)
		return 2
	if(total_charge() >= PORTABLE_SMES_LEVEL_ZERO * total_capacity)
		return 1
	return 0

/obj/machinery/power/smes/portable/update_overlays()
	return

#undef PORTABLE_SMES_LEVEL_ZERO
#undef PORTABLE_SMES_LEVEL_LOW
#undef PORTABLE_SMES_LEVEL_MIDDLE
#undef PORTABLE_SMES_LEVEL_HIGH
#undef PORTABLE_SMES_LEVEL_FULL
