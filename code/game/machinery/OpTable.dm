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
	var/ventilating = FALSE
	var/next_machine_breath = 0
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
		computer = locate(/obj/machinery/computer/operating, get_step(src, direction))
		if(computer)
			computer.table = src
			break
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(mark_patient),
		COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON = PROC_REF(mark_patient),
		COMSIG_ATOM_EXITED = PROC_REF(unmark_patient),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

	for(var/mob/living/carbon/potential_patient in loc)
		mark_patient(potential_patient = potential_patient)
	register_context()

/obj/machinery/optable/Destroy()
	if(computer && computer.table == src)
		computer.table = null
		computer.refresh_pulse_monitor()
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
		if(scan_patient())
			context[SCREENTIP_CONTEXT_LMB] = "Карта повреждений"
			. |= CONTEXTUAL_SCREENTIP_SET
		if(breath_mask?.loc == src)
			context[SCREENTIP_CONTEXT_RMB] = "Взять маску"
			. |= CONTEXTUAL_SCREENTIP_SET
		return

	if(breath_mask && breath_mask != held_item)
		if(held_item.tool_behaviour == TOOL_SCREWDRIVER)
			context[SCREENTIP_CONTEXT_LMB] = "Отсоединить маску"
			. |= CONTEXTUAL_SCREENTIP_SET
	else if(istype(held_item, /obj/item/clothing/mask/breath))
		context[SCREENTIP_CONTEXT_LMB] = "Присоединить маску"
		. |= CONTEXTUAL_SCREENTIP_SET

	if(air_tank)
		if(held_item.tool_behaviour == TOOL_WRENCH)
			context[SCREENTIP_CONTEXT_LMB] = "Отсоединить баллон"
			. |= CONTEXTUAL_SCREENTIP_SET
	else if(istype(held_item, /obj/item/tank))
		var/obj/item/tank/as_tank = held_item
		if(as_tank.tank_holder_icon_state)
			context[SCREENTIP_CONTEXT_LMB] = "Присоединить баллон"
			. |= CONTEXTUAL_SCREENTIP_SET

	if(held_item.tool_behaviour == TOOL_CROWBAR)
		context[SCREENTIP_CONTEXT_LMB] = "Разобрать"
		. |= CONTEXTUAL_SCREENTIP_SET

/obj/machinery/optable/deconstruct(disassembled)
	var/atom/drop_loc = drop_location()
	if(!drop_loc)
		return ..()

	if(patient)
		set_patient(null)

	new /obj/item/stack/sheet/plasteel(drop_loc, 5)

	if(air_tank)
		air_tank.forceMove(drop_loc)
		air_tank = null

	if(!breath_mask)
		return ..()
	UnregisterSignal(breath_mask, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_DROPPED))
	if(breath_mask.loc == src)
		breath_mask.forceMove(drop_loc)
	else if(breath_mask.loc)
		UnregisterSignal(breath_mask.loc, COMSIG_MOVABLE_MOVED)
	breath_mask = null
	return ..()

///Align the mob with the table when buckled.
/obj/machinery/optable/post_buckle_mob(mob/living/buckled)
	buckled.add_offsets(type, w_add = 3, z_add = 4)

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
	for(var/mob/living/replacement_patient in loc)
		if(!IS_LYING_OR_CANNOT_LIE(replacement_patient))
			continue
		found_replacement = replacement_patient
		if(iscarbon(replacement_patient))
			break

	set_patient(found_replacement)


/// Updates [var/patient] with out new patient, re-registers surgery related signals, updates UI data for operation computers and vital monitors if those connected.
/obj/machinery/optable/proc/set_patient(mob/living/new_patient)
	if(new_patient != patient)
		stop_ventilator()
	if(patient)

		var/mob/living/carbon/breather_patient = patient
		if(iscarbon(breather_patient) && breather_patient.external && breather_patient.external == air_tank)
			breather_patient.close_externals()

	SEND_SIGNAL(src, COMSIG_OPERATING_TABLE_SET_PATIENT, new_patient)
	patient = new_patient
	update_appearance()
	computer?.refresh_pulse_monitor()
	computer?.update_static_data_for_all_viewers()

/obj/machinery/optable/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/clothing/mask/breath))
		if(breath_mask && breath_mask != tool)
			balloon_alert(user, "маска уже присоединена!")
			return ITEM_INTERACT_BLOCKING

		if(!user.transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING

		if(breath_mask != tool)
			breath_mask = tool
			RegisterSignal(breath_mask, COMSIG_MOVABLE_MOVED, PROC_REF(on_mask_moved))

		balloon_alert(user, "маска присоединена")
		playsound(src, 'sound/machines/click.ogg', 50, TRUE)
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(!istype(tool, /obj/item/tank))
		return NONE

	if(air_tank)
		balloon_alert(user, "балон уже присоединён!")
		return ITEM_INTERACT_BLOCKING

	var/obj/item/tank/as_tank = tool
	if(!as_tank.tank_holder_icon_state)
		balloon_alert(user, "не подходит!")
		return ITEM_INTERACT_BLOCKING

	if(!user.transfer_item_to_loc(tool, src))
		return ITEM_INTERACT_BLOCKING

	air_tank = as_tank
	balloon_alert(user, "балон присоединён")
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/machinery/optable/screwdriver_act(mob/living/user, obj/item/tool)
	if(!breath_mask)
		return NONE

	if(breath_mask.loc != src)
		return ITEM_INTERACT_BLOCKING

	breath_mask.forceMove(drop_location())
	tool.play_tool_sound(src, 50)
	balloon_alert(user, "маска отсоединина")
	UnregisterSignal(breath_mask, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_DROPPED))
	if(breath_mask.IsReachableBy(user))
		user.put_in_hands(breath_mask)
	breath_mask = null
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/machinery/optable/wrench_act(mob/living/user, obj/item/tool)
	if(!air_tank)
		return NONE
	balloon_alert(user, "отсоединяем балон...")
	if(!tool.use_tool(src, user, 3 SECONDS))
		return ITEM_INTERACT_BLOCKING
	if(!air_tank)
		return ITEM_INTERACT_BLOCKING
	stop_ventilator()
	air_tank.forceMove(drop_location())
	tool.play_tool_sound(src, 50)
	balloon_alert(user, "балон отсоедининён")
	if(air_tank.IsReachableBy(user))
		user.put_in_hands(air_tank)

	var/mob/living/carbon/carbon_patient = patient
	if(iscarbon(carbon_patient) && carbon_patient?.external && carbon_patient.external == air_tank)
		carbon_patient.close_externals()
	air_tank = null
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/// Never scan a former occupant or the patient of an unrelated operating computer.
/obj/machinery/optable/proc/scan_patient()
	if((stat & (NOPOWER|BROKEN)) || !ishuman(patient) || QDELETED(patient) || patient.loc != loc)
		return null
	return patient

/obj/machinery/optable/attack_hand(mob/living/user)
	if(..())
		return TRUE
	var/mob/living/carbon/human/subject = scan_patient()
	if(!subject || !ishuman(user) || !user.Adjacent(src))
		return
	subject.show_trauma_report(user, TRUE)
	return TRUE

/obj/machinery/optable/attack_hand_secondary(mob/living/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return

	if(detach_mask(user))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/machinery/optable/examine(mob/user)
	. = ..()
	if(scan_patient())
		. += span_notice("Имеет монитор повреждений.")
	if(air_tank)
		. += span_notice("К нему [EXAMINE_HINT("болтами")] присоединён [air_tank.declent_ru(NOMINATIVE)].")
		if(patient)
			. += span_notice("Вы можете включить подачу газа [patient.declent_ru(GENITIVE)] к [air_tank.declent_ru(DATIVE)], перетащив [declent_ru(ACCUSATIVE)] на него.")
	else
		. += span_notice("Снизу у него есть крепление для газового баллона.")
	if(breath_mask)
		. += span_notice("Сбоку к нему присоединена [breath_mask.declent_ru(NOMINATIVE)], трубка закреплена одним [EXAMINE_HINT("винтом")].")
		if(breath_mask.loc == src)
			. += span_notice("Вы можете снять маску, щёлкнув правой кнопкой мыши пустой рукой по [declent_ru(DATIVE)].")
	else
		. += span_notice("Сбоку у него есть разъём для трубки дыхательной маски.")

/obj/machinery/optable/proc/detach_mask(mob/living/user)
	if(!istype(user) || !IsReachableBy(user))
		return FALSE

	if(!breath_mask)
		balloon_alert(user, "маска не присоединена!")
		return TRUE

	if(!user.put_in_hands(breath_mask))
		balloon_alert(user, "руки заняты!")
		return TRUE

	to_chat(user, span_notice("Вы вытаскиваете [breath_mask.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."))
	update_appearance()
	return TRUE

/obj/machinery/optable/proc/on_mask_moved(datum/source, atom/oldloc, direction)
	SIGNAL_HANDLER
	if(oldloc && oldloc != src)
		UnregisterSignal(oldloc, COMSIG_MOVABLE_MOVED)
	if(breath_mask.loc && breath_mask.loc != src)
		RegisterSignal(breath_mask.loc, COMSIG_MOVABLE_MOVED, PROC_REF(check_mask_range))
	check_mask_range()

/obj/machinery/optable/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(breath_mask)
		check_mask_range()

/obj/machinery/optable/proc/check_mask_range()
	SIGNAL_HANDLER

	// Check if the mask is inside of us, or if its being *directly held* by someone and not in their backpack
	if(breath_mask.loc == src || (isturf(breath_mask.loc?.loc) && in_range(breath_mask, src)))
		return

	if(isliving(loc))
		var/mob/living/user = loc
		to_chat(user, span_warning("Трубка [breath_mask.declent_ru(GENITIVE)] натягивается слишком сильно, и [breath_mask.declent_ru(NOMINATIVE)] выскальзывает у вас из рук!"))
	else
		visible_message(span_notice("[DECLENT_RU_CAP(breath_mask, NOMINATIVE)] со щелчком возвращается в [declent_ru(ACCUSATIVE)]."))
	snap_mask_back()

/obj/machinery/optable/proc/snap_mask_back()
	SIGNAL_HANDLER
	if(ismob(breath_mask.loc))
		var/mob/as_mob = breath_mask.loc
		as_mob.temporarily_remove_item_from_inventory(breath_mask, force = TRUE)
	breath_mask.forceMove(src)
	update_appearance()

/obj/machinery/optable/update_overlays()
	. = ..()
	if(air_tank)
		. += mutable_appearance(icon, air_tank.tank_holder_icon_state)
	if(breath_mask?.loc == src)
		. += mutable_appearance(icon, "mask_[breath_mask.icon_state]")

/obj/machinery/optable/update_icon_state()
	icon_state = "table2-[(patient?.pulse) ? "active" : "idle"]"

/obj/machinery/optable/mouse_drop_dragged(atom/over, mob/living/user, src_location, over_location, params)

	if(over != patient || !istype(user) || !IsReachableBy(user))
		return

	if(!iscarbon(patient))
		balloon_alert(user, "нет разъёма для подачи газа!")
		return

	if(!air_tank)
		balloon_alert(user, "баллон не присоединён!")
		return

	var/mob/living/carbon/carbon_patient = patient
	var/atom/internals = carbon_patient.can_breathe_internals()
	if(!internals)
		balloon_alert(user, "нет разъёма для подачи газа!")
		return

	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] подключать [air_tank.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)] к [internals.declent_ru(DATIVE)] [patient.declent_ru(GENITIVE)]."), span_notice("Вы начинаете подключать [air_tank.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)] к [internals.declent_ru(DATIVE)] [patient.declent_ru(GENITIVE)]..."), ignored_mobs = patient)
	to_chat(patient, span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] подключать [air_tank.declent_ru(ACCUSATIVE)] из [src.declent_ru(GENITIVE)] к вашему [internals.declent_ru(DATIVE)]!"))

	if(!do_after(user, 4 SECONDS, patient))
		return

	if(!air_tank || patient != over || !carbon_patient.can_breathe_internals())
		return

	carbon_patient.open_internals(air_tank, is_external = TRUE)
	to_chat(user, span_notice("Вы подключаете [air_tank.declent_ru(ACCUSATIVE)] из [src.declent_ru(GENITIVE)] к [internals.declent_ru(DATIVE)] [patient.declent_ru(GENITIVE)]."))
	to_chat(patient, span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] подключа[PLUR_ET_YUT(user)] [air_tank.declent_ru(ACCUSATIVE)] из [src.declent_ru(GENITIVE)] к вашему [internals.declent_ru(DATIVE)]!"))

/obj/machinery/optable/proc/ventilator_blocker()
	if(stat & (NOPOWER|BROKEN))
		return "Стол обесточен или повреждён"
	var/mob/living/carbon/human/person = patient
	if(!istype(person) || !person.uses_field_trauma() || person.stat == DEAD || HAS_TRAIT(person, TRAIT_NO_BREATH))
		return "Нет подходящего пациента"
	var/obj/item/organ/internal/lungs/lungs = person.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(!istype(lungs) || lungs.is_dead())
		return "Нет функционирующих лёгких"
	if(!person.cpr_airway_accessible() && !(breath_mask && person.wear_mask == breath_mask && !(person.head?.flags_cover & HEADCOVERSMOUTH)))
		return "Лицо закрыто"
	if(air_tank && !air_tank.air_contents?.total_moles())
		return "Баллон пуст"

/obj/machinery/optable/proc/stop_ventilator()
	ventilating = FALSE
	var/mob/living/carbon/human/person = patient
	if(istype(person))
		person.ventilator_tank_active = FALSE

/obj/machinery/optable/proc/ventilator_breath()
	if(ventilator_blocker())
		stop_ventilator()
		return FALSE
	var/mob/living/carbon/human/person = patient
	var/obj/item/organ/internal/lungs/lungs = person.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(air_tank)
		var/datum/gas_mixture/breath = air_tank.remove_air_volume(BREATH_VOLUME)
		if(!breath?.total_moles())
			qdel(breath)
			stop_ventilator()
			return FALSE
		breath.volume = BREATH_VOLUME
		// Process the actual delivered mixture, including anaesthetic and other gas reactions.
		lungs.check_breath(breath, person, assisted = TRUE)
		qdel(breath)
		person.ventilator_tank_active = TRUE
	else
		var/turf/location = get_turf(src)
		lungs.sample_field_atmosphere(person, location.get_air(), assisted = TRUE)
	person.assisted_breath_rate = 15
	next_machine_breath = world.time + (1 MINUTES) / person.assisted_breath_rate
	return TRUE

/obj/machinery/optable/process()
	if(ventilating && world.time >= next_machine_breath)
		ventilator_breath()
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
	if(buckle_mob(grabbed_thing, check_loc = FALSE))
		mark_patient(potential_patient = grabbed_thing)

/obj/machinery/optable/crowbar_act(mob/living/user, obj/item/tool)
	. = ..()
	. = TRUE
	if(!tool.tool_start_check(src, user, 0))
		return
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(tool.use_tool(src, user, 2 SECONDS * construction_mod, volume = tool.tool_volume))
		default_deconstruction_crowbar(user, tool)
