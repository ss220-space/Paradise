/obj/machinery/optable
	name = "operating table"
	desc = "Многофункциональный операционный стол, предназначенный для выполнения хирургических операций. \
			Оснащён системой датчиков, подключаемых к хирургическому компьютеру для отслеживания жизненных показателей пациента в реальном времени. \
			Встроенные анатомические фиксаторы исключают непроизвольные движения пациента и обеспечивают удобство для оперирующего хирурга."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "table2-idle"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 1
	active_power_usage = 5
	can_buckle = TRUE
	buckle_lying = 90
	var/mob/living/carbon/patient
	var/obj/machinery/computer/operating/computer
	var/no_icon_updates = FALSE //set this to TRUE if you don't want the icons ever changing
	var/list/injected_reagents
	var/reagent_target_amount = 1
	var/inject_amount = 1
	/// Tank attached under the table
	var/obj/item/tank/air_tank = null
	/// Mask attached *to* the table, doesn't mean its inside the table as it can be worn by the patient
	var/obj/item/clothing/mask/breath/breath_mask = null

/obj/machinery/optable/get_ru_names()
	return alist(
		NOMINATIVE = "операционный стол",
		GENITIVE = "операционного стола",
		DATIVE = "операционному столу",
		ACCUSATIVE = "операционный стол",
		INSTRUMENTAL = "операционным столом",
		PREPOSITIONAL = "операционном столе",
	)

/obj/machinery/optable/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/elevation, pixel_shift = 6)

/obj/machinery/optable/Initialize(mapload)
	. = ..()
	for(var/direction in GLOB.alldirs)
		computer = locate(/obj/machinery/computer/operating, get_step(src, dir))
		if(computer)
			computer.table = src
			break
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(mark_patient),
		COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON = PROC_REF(mark_patient),
		COMSIG_ATOM_EXITED = PROC_REF(unmark_patient),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

	for (var/mob/living/carbon/potential_patient in loc)
		mark_patient(potential_patient = potential_patient)

/obj/machinery/optable/Destroy()
	if(computer && computer.table == src)
		computer.table = null
	computer = null
	set_patient(null)
	QDEL_NULL(air_tank)
	if(breath_mask?.loc == src)
		qdel(breath_mask)
	breath_mask = null
	return ..()

/obj/machinery/optable/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()
	if(isnull(held_item))
		if (breath_mask?.loc == src)
			context[SCREENTIP_CONTEXT_RMB] = "Take mask"
			. |= CONTEXTUAL_SCREENTIP_SET
		return

	if(breath_mask && breath_mask != held_item)
		if (held_item.tool_behaviour == TOOL_SCREWDRIVER)
			context[SCREENTIP_CONTEXT_LMB] = "Detach mask"
			. |= CONTEXTUAL_SCREENTIP_SET
	else if (istype(held_item, /obj/item/clothing/mask/breath))
		context[SCREENTIP_CONTEXT_LMB] = "Attach mask"
		. |= CONTEXTUAL_SCREENTIP_SET

	if(air_tank)
		if (held_item.tool_behaviour == TOOL_WRENCH)
			context[SCREENTIP_CONTEXT_LMB] = "Detach tank"
			. |= CONTEXTUAL_SCREENTIP_SET
	else if (istype(held_item, /obj/item/tank))
		var/obj/item/tank/as_tank = held_item
		if (as_tank.tank_holder_icon_state)
			context[SCREENTIP_CONTEXT_LMB] = "Attach tank"
			. |= CONTEXTUAL_SCREENTIP_SET

	if (held_item.tool_behaviour == TOOL_CROWBAR)
		context[SCREENTIP_CONTEXT_LMB] = "Deconstruct"
		. |= CONTEXTUAL_SCREENTIP_SET

/obj/machinery/optable/deconstruct(disassembled)
	. = ..()
	var/atom/drop_loc = drop_location()
	if (!drop_loc)
		return

	new /obj/item/stack/sheet/plasteel(drop_loc, 5)

	if (air_tank)
		air_tank.forceMove(drop_loc)
		air_tank = null

	if (!breath_mask)
		return
	UnregisterSignal(breath_mask, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_DROPPED))
	if (breath_mask.loc == src)
		breath_mask.forceMove(drop_loc)
	else if (breath_mask.loc)
		UnregisterSignal(breath_mask.loc, COMSIG_MOVABLE_MOVED)
	breath_mask = null

///Align the mob with the table when buckled.
/obj/machinery/optable/post_buckle_mob(mob/living/buckled)
	buckled.add_offsets(type, z_add = 6)

///Disalign the mob with the table when unbuckled.
/obj/machinery/optable/post_unbuckle_mob(mob/living/buckled)
	buckled.remove_offsets(type)

/// Any mob that enters our tile will be marked as a potential patient. They will be turned into a patient if they lie down.
/obj/machinery/optable/proc/mark_patient(datum/source, mob/living/potential_patient)
	SIGNAL_HANDLER
	if(!istype(potential_patient))
		return
	RegisterSignal(potential_patient, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(recheck_patient), TRUE)
	recheck_patient(potential_patient) // In case the mob is already lying down before they entered.

/// Unmark the potential patient.
/obj/machinery/optable/proc/unmark_patient(datum/source, mob/living/potential_patient)
	SIGNAL_HANDLER
	if(!istype(potential_patient))
		return
	if(potential_patient == patient)
		recheck_patient(patient) // Can just set patient to null, but doing the recheck lets us find a replacement patient.
	UnregisterSignal(potential_patient, COMSIG_LIVING_SET_BODY_POSITION)

/// Someone on our tile just lied down, got up, moved in, or moved out.
/// potential_patient is the mob that had one of those four things change.
/// The check is a bit broad so we can find a replacement patient.
/obj/machinery/optable/proc/recheck_patient(mob/living/carbon/potential_patient)
	SIGNAL_HANDLER

	if(patient && patient != potential_patient)
		return

	if(IS_LYING_OR_CANNOT_LIE(potential_patient) && potential_patient.loc == loc)
		set_patient(potential_patient)
		return

	// Find another lying mob as a replacement.
	var/found_replacement
	for (var/mob/living/replacement_patient in loc)
		if(!IS_LYING_OR_CANNOT_LIE(replacement_patient))
			continue
		if(iscarbon(found_replacement))
			break
		else if(isliving(found_replacement) && !iscarbon(replacement_patient))
			continue // Prefer carbons over non-carbons.
		found_replacement = replacement_patient

	set_patient(found_replacement)


/// Updates [var/patient] with out new patient, re-registers surgery related signals, updates UI data for operation computers and vital monitors if those connected.
/obj/machinery/optable/proc/set_patient(mob/living/new_patient)
	if (patient)

		var/mob/living/carbon/breather_patient = patient
		if (iscarbon(breather_patient) && breather_patient.external && breather_patient.external == air_tank)
			breather_patient.close_externals()

	SEND_SIGNAL(src, COMSIG_OPERATING_TABLE_SET_PATIENT, new_patient)
	patient = new_patient
	update_appearance()
	computer?.update_static_data_for_all_viewers()

/obj/machinery/optable/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if (istype(tool, /obj/item/clothing/mask/breath))
		if (breath_mask && breath_mask != tool)
			balloon_alert(user, "mask already attached!")
			return ITEM_INTERACT_BLOCKING

		if (!user.transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING

		if (breath_mask != tool)
			breath_mask = tool
			RegisterSignal(breath_mask, COMSIG_MOVABLE_MOVED, PROC_REF(on_mask_moved))

		balloon_alert(user, "mask attached")
		playsound(src, 'sound/machines/click.ogg', 50, TRUE)
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if (!istype(tool, /obj/item/tank))
		return NONE

	if (air_tank)
		balloon_alert(user, "tank already attached!")
		return ITEM_INTERACT_BLOCKING

	var/obj/item/tank/as_tank = tool
	if (!as_tank.tank_holder_icon_state)
		balloon_alert(user, "does not fit!")
		return ITEM_INTERACT_BLOCKING

	if (!user.transfer_item_to_loc(tool, src))
		return ITEM_INTERACT_BLOCKING

	air_tank = as_tank
	balloon_alert(user, "tank attached")
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/machinery/optable/screwdriver_act(mob/living/user, obj/item/tool)
	if (!breath_mask)
		return NONE

	if (breath_mask.loc != src)
		return ITEM_INTERACT_BLOCKING

	breath_mask.forceMove(drop_location())
	tool.play_tool_sound(src, 50)
	balloon_alert(user, "mask detached")
	UnregisterSignal(breath_mask, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_DROPPED))
	if (breath_mask.IsReachableBy(user))
		user.put_in_hands(breath_mask)
	breath_mask = null
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/machinery/optable/wrench_act(mob/living/user, obj/item/tool)
	if (!air_tank)
		return NONE
	balloon_alert(user, "detaching the tank...")
	if (!tool.use_tool(src, user, 3 SECONDS))
		return ITEM_INTERACT_BLOCKING
	air_tank.forceMove(drop_location())
	tool.play_tool_sound(src, 50)
	balloon_alert(user, "tank detached")
	if (air_tank.IsReachableBy(user))
		user.put_in_hands(air_tank)

	var/mob/living/carbon/carbon_patient = patient
	if (iscarbon(carbon_patient) && carbon_patient?.external && carbon_patient.external == air_tank)
		carbon_patient.close_externals()
	air_tank = null
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/machinery/optable/attack_hand_secondary(mob/living/user, list/modifiers)
	. = ..()
	if (. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return

	if (detach_mask(user))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/machinery/optable/examine(mob/user)
	. = ..()
	if (air_tank)
		. += span_notice("It has \a [air_tank] secured to it with a couple of [EXAMINE_HINT("bolts")].")
		if (patient)
			. += span_notice("You can connect [patient]'s internals to \the [air_tank] by dragging \the [src] onto them.")
	else
		. += span_notice("It has an attachment slot for an air tank underneath.")
	if (breath_mask)
		. += span_notice("It has \a [breath_mask] attached to its side, the tube secured with a single [EXAMINE_HINT("screw")].")
		if (breath_mask.loc == src)
			. += span_notice("You can detach the mask by right-clicking \the [src] with an empty hand.")
	else
		. += span_notice("There's a port for a breathing mask tube on its side.")

/obj/machinery/optable/proc/detach_mask(mob/living/user)
	if (!istype(user) || !IsReachableBy(user))
		return FALSE

	if (!breath_mask)
		balloon_alert(user, "no mask attached!")
		return TRUE

	if (!user.put_in_hands(breath_mask))
		balloon_alert(user, "hands busy!")
		return TRUE

	to_chat(user, span_notice("You pull out \the [breath_mask] from \the [src]."))
	update_appearance()
	return TRUE

/obj/machinery/optable/proc/on_mask_moved(datum/source, atom/oldloc, direction)
	SIGNAL_HANDLER
	if (oldloc != src)
		UnregisterSignal(oldloc, COMSIG_MOVABLE_MOVED)
	if (breath_mask.loc && breath_mask.loc != src)
		RegisterSignal(breath_mask.loc, COMSIG_MOVABLE_MOVED, PROC_REF(check_mask_range))
	check_mask_range()

/obj/machinery/optable/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if (breath_mask)
		check_mask_range()

/obj/machinery/optable/proc/check_mask_range()
	SIGNAL_HANDLER

	// Check if the mask is inside of us, or if its being *directly held* by someone and not in their backpack
	if (breath_mask.loc == src || (isturf(breath_mask.loc?.loc) && in_range(breath_mask, src)))
		return

	if(isliving(loc))
		var/mob/living/user = loc
		to_chat(user, span_warning("[breath_mask]'s tube overextends and it comes out of your hands!"))
	else
		visible_message(span_notice("[breath_mask] snaps back into \the [src]."))
	snap_mask_back()

/obj/machinery/optable/proc/snap_mask_back()
	SIGNAL_HANDLER
	if (ismob(breath_mask.loc))
		var/mob/as_mob = breath_mask.loc
		as_mob.temporarily_remove_item_from_inventory(breath_mask, force = TRUE)
	breath_mask.forceMove(src)
	update_appearance()

/obj/machinery/optable/update_overlays()
	. = ..()
	if (air_tank)
		. += mutable_appearance(icon, air_tank.tank_holder_icon_state)
	if (breath_mask?.loc == src)
		. += mutable_appearance(icon, "mask_[breath_mask.icon_state]")

/obj/machinery/optable/update_icon_state()
	icon_state = "table2-[(patient?.pulse) ? "active" : "idle"]"

/obj/machinery/optable/mouse_drop_dragged(atom/over, mob/living/user, src_location, over_location, params)

	if (over != patient || !istype(user) || !IsReachableBy(user))
		return

	if(!iscarbon(patient))
		balloon_alert(user, "no internals connector!")
		return

	if (!air_tank)
		balloon_alert(user, "no tank attached!")
		return

	var/mob/living/carbon/carbon_patient = patient
	var/internals = carbon_patient.can_breathe_internals()
	if (!internals)
		balloon_alert(user, "no internals connector!")
		return

	user.visible_message(span_notice("[user] begins connecting [src]'s [air_tank] to [patient]'s [internals]."), span_notice("You begin connecting [src]'s [air_tank] to [patient]'s [internals]..."), ignored_mobs = patient)
	to_chat(patient, span_userdanger("[user] begins connecting [src]'s [air_tank] to your [internals]!"))

	if (!do_after(user, 4 SECONDS, patient))
		return

	if (!air_tank || patient != over || !carbon_patient.can_breathe_internals())
		return

	carbon_patient.open_internals(air_tank, is_external = TRUE)
	to_chat(user, span_notice("You connect [src]'s [air_tank] to [patient]'s [internals]."))
	to_chat(patient, span_userdanger("[user] connects [src]'s [air_tank] to your [internals]!"))

/obj/machinery/optable/process()
	if(patient && LAZYLEN(injected_reagents))
		for(var/mob/living/carbon/C in get_turf(src))
			var/datum/reagents/R = C.reagents
			for(var/chemical in injected_reagents)
				R.check_and_add(chemical, reagent_target_amount, inject_amount)

/obj/machinery/optable/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = TRUE
	if(!iscarbon(grabbed_thing))
		return .
	add_fingerprint(grabber)
	mark_patient(potential_patient = grabbed_thing)

/obj/machinery/optable/crowbar_act(mob/living/user, obj/item/tool)
	. = ..()
	. = TRUE
	if(!tool.tool_start_check(src, user, 0))
		return
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(tool.use_tool(src, user, 2 SECONDS * construction_mod, volume = tool.tool_volume))
		default_deconstruction_crowbar(user, tool)
