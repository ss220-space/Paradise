#define SWARM_GOAL_LOWER_BOUND	330
#define SWARM_GOAL_UPPER_BOUND	600

/datum/objective/swarms
	name = "Gain swarms"
	antag_menu_name = "Накопить рой"
	needs_target = FALSE

/datum/objective/swarms/New(text, datum/team/team_to_join)
	. = ..()
	gen_amount_goal()

/datum/objective/swarms/proc/gen_amount_goal(low = SWARM_GOAL_LOWER_BOUND, high = SWARM_GOAL_UPPER_BOUND)
	target_amount = round(rand(low, high), 5)
	update_explanation_text()
	return target_amount

/datum/objective/swarms/update_explanation_text()
	explanation_text = "Накопите не менее [target_amount] единиц роя."

/datum/objective/swarms/check_completion()
	if(..())
		return TRUE
	for(var/datum/mind/M in get_owners())
		var/datum/antagonist/mindflayer/flayer = M.has_antag_datum(/datum/antagonist/mindflayer)
		return flayer?.total_swarms_gathered >= target_amount

#undef SWARM_GOAL_LOWER_BOUND
#undef SWARM_GOAL_UPPER_BOUND

#define FLAYER_DOWNLOAD_MIN_CONSOLES 3
#define FLAYER_DOWNLOAD_MAX_CONSOLES 5

/datum/objective/flayer_download
	name = "Download Files"
	antag_menu_name = "Загрузить данные"
	needs_target = FALSE
	/// The console the flayer has to upload from right now.
	var/obj/machinery/computer/target_console = null
	/// Human-readable area name of target_console.
	var/target_console_room = null
	/// How many consoles the flayer has already uploaded from.
	var/scanned_consoles = 0
	/// Consoles already used by this objective, so every upload is a fresh one.
	var/list/used_consoles = list()
	/// Console types the objective never targets, so the flayer cannot pick an objective console that is trivial to complete.
	var/static/list/restricted_area_computer_types = list(
		/obj/machinery/computer/card,
		/obj/machinery/computer/card/minor/hos,
		/obj/machinery/computer/card/minor/cmo,
		/obj/machinery/computer/card/minor/qm,
		/obj/machinery/computer/card/minor/rd,
		/obj/machinery/computer/card/minor/ce,
		/obj/machinery/computer/prisoner,
		/obj/machinery/computer/brigcells,
		/obj/machinery/computer/communications,
		/obj/machinery/computer/teleporter,
		/obj/machinery/computer/message_monitor,
	)

/datum/objective/flayer_download/New(text, datum/team/team_to_join)
	. = ..(text, team_to_join)
	// The goal is stored in target_amount; it has to be reached before the objective is done.
	target_amount = rand(FLAYER_DOWNLOAD_MIN_CONSOLES, FLAYER_DOWNLOAD_MAX_CONSOLES)
	find_target(used_consoles)
	update_explanation_text()

/datum/objective/flayer_download/Destroy(force)
	if(target_console && !QDELETED(target_console))
		UnregisterSignal(target_console, COMSIG_QDELETING)
	target_console = null
	used_consoles.Cut()
	return ..()

/datum/objective/flayer_download/proc/establish_signals()
	if(target_console)
		RegisterSignal(target_console, COMSIG_QDELETING, PROC_REF(on_console_destroyed), override = TRUE)

/datum/objective/flayer_download/proc/on_console_destroyed()
	SIGNAL_HANDLER

	var/list/owners = get_owners()
	for(var/datum/mind/M in owners)
		if(!M.current)
			continue
		to_chat(M.current, "<br>[span_userdanger("Мы предполагаем, что целевая консоль скомпрометирована. Обнаружена новая уязвимость.")]")
		SEND_SOUND(M.current, sound('sound/ambience/misc/alarm4.ogg'))

	var/obj/machinery/computer/destroyed_console = target_console
	target_console = null
	target_console_room = null
	find_target(used_consoles + list(WEAKREF(destroyed_console)))
	if(!target_console)
		find_target(list(destroyed_console))
	if(!target_console)
		for(var/datum/mind/M in owners)
			M.remove_objective(src, TRUE)
		return

	update_explanation_text()

	for(var/datum/mind/M in owners)
		if(!M.current)
			continue
		var/list/messages = M.prepare_announce_objectives(FALSE)
		to_chat(M.current, custom_boxed_message("red_box center", messages.Join("<br>")))

/datum/objective/flayer_download/find_target(list/target_blacklist)
	if(target_console)
		return

	var/list/possible_computers = list()
	var/list/computer_areas = list()

	for(var/computer_type in restricted_area_computer_types)
		var/list/computers_of_type = SSmachines.get_by_type(computer_type, subtypes = FALSE)
		for(var/obj/machinery/computer/comp in computers_of_type)
			if(QDELETED(comp))
				continue
			if(target_blacklist && (WEAKREF(comp) in target_blacklist))
				continue
			var/turf/comp_turf = get_turf(comp)
			if(!comp_turf || !is_station_level(comp_turf.z))
				continue
			possible_computers += comp
			computer_areas[comp] = get_area_name(comp)

	if(length(possible_computers))
		target_console = pick(possible_computers)
		target_console_room = computer_areas[target_console]
		establish_signals()
	else
		target_console = null
		target_console_room = "неизвестное место"

/datum/objective/flayer_download/update_explanation_text()
	if(completed)
		explanation_text = "Данные загружены со всех [target_amount] нужных консолей. Задача выполнена."
		return
	if(!target_console)
		explanation_text = "Получите зарядный имплант и найдите подходящую консоль, чтобы загрузить данные. Прогресс: [scanned_consoles]/[target_amount]."
		return
	explanation_text = "Используйте свой зарядный имплант на \"[DECLENT_RU_CAP(target_console, PREPOSITIONAL)]\" ([target_console_room]), чтобы загрузить данные. Прогресс: [scanned_consoles]/[target_amount]."

/datum/objective/flayer_download/on_add_objective(datum/mind/new_owner)
	. = ..()
	enforce_charging_implant()

/datum/objective/flayer_download/proc/enforce_charging_implant()
	for(var/datum/mind/M in get_owners())
		var/mob/living/carbon/human/H = M.current
		if(!ishuman(H))
			continue

		var/obj/item/organ/internal/left_arm_implant = H.get_organ_slot(INTERNAL_ORGAN_L_ARM_DEVICE)
		var/obj/item/organ/internal/right_arm_implant = H.get_organ_slot(INTERNAL_ORGAN_R_ARM_DEVICE)

		if(istype(left_arm_implant, /obj/item/organ/internal/cyberimp/arm/power_cord) || istype(right_arm_implant, /obj/item/organ/internal/cyberimp/arm/power_cord))
			continue

		var/obj/item/organ/internal/cyberimp/arm/power_cord/implant = new /obj/item/organ/internal/cyberimp/arm/power_cord()

		if(!left_arm_implant)
			implant.parent_organ_zone = BODY_ZONE_L_ARM
			implant.slot = INTERNAL_ORGAN_L_ARM_DEVICE
			implant.update_transform()
			implant.insert(H)
		else if(!right_arm_implant)
			implant.parent_organ_zone = BODY_ZONE_R_ARM
			implant.slot = INTERNAL_ORGAN_R_ARM_DEVICE
			implant.update_transform()
			implant.insert(H)
		else
			left_arm_implant.remove(H)
			qdel(left_arm_implant)
			implant.parent_organ_zone = BODY_ZONE_L_ARM
			implant.slot = INTERNAL_ORGAN_L_ARM_DEVICE
			implant.update_transform()
			implant.insert(H)

/// Marks the console that the transfer was started on as scanned and advances the objective.
///
/// Arguments:
/// * expected_console - console the transfer was started on; the objective is only advanced if it is still the current target
///
/// Returns TRUE if the transfer was counted.
/datum/objective/flayer_download/proc/complete_objective(obj/machinery/computer/expected_console)
	if(completed)
		return FALSE
	if(expected_console && target_console != expected_console)
		return FALSE
	if(expected_console && QDELETED(expected_console))
		return FALSE
	if(target_console && !QDELETED(target_console))
		UnregisterSignal(target_console, COMSIG_QDELETING)
	if(target_console)
		used_consoles |= WEAKREF(target_console)
	target_console = null
	target_console_room = null

	scanned_consoles++
	var/finished = scanned_consoles >= target_amount
	if(finished)
		completed = TRUE
	else
		find_target(used_consoles)
		if(!target_console)
			find_target()
	update_explanation_text()

	var/list/owners = get_owners()
	for(var/datum/mind/M in owners)
		if(!M.current)
			continue

		var/datum/antagonist/mindflayer/flayer_datum = M.has_antag_datum(/datum/antagonist/mindflayer)
		if(!flayer_datum)
			continue

		to_chat(M.current, "<br>[span_warning("*gzzt* Аутентификация прошла успешно! Добро пожаловать, [M.current.name]. Спасибо за- за- за-...")]")
		if(finished)
			to_chat(M.current, span_notice("Все необходимые данные загружены. Наша задача выполнена."))

		SEND_SOUND(M.current, sound('sound/ambience/misc/alarm4.ogg'))
		var/list/messages = M.prepare_announce_objectives(FALSE)
		to_chat(M.current, custom_boxed_message("red_box center", messages.Join("<br>")))
	return TRUE

/datum/objective/flayer_download/check_completion()
	return completed

#undef FLAYER_DOWNLOAD_MIN_CONSOLES
#undef FLAYER_DOWNLOAD_MAX_CONSOLES
