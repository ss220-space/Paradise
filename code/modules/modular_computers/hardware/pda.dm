/obj/item/modular_computer/pda
	name = "модульный КПК"
	icon = 'icons/obj/pda.dmi'
	icon_state = "pda"
	slot_flags = ITEM_SLOT_ID | ITEM_SLOT_PDA | ITEM_SLOT_BELT
	starting_programs = list(/datum/computer_file/program/notepad, /datum/computer_file/program/crew_manifest)
	max_capacity = 64
	hardware_flag = PROGRAM_PDA
	w_class = WEIGHT_CLASS_SMALL
	light_on = FALSE
	light_system = OVERLAY_LIGHT_DIRECTIONAL
	light_range = 2
	flashlight_power_usage = 1 WATTS
	/// Installed utility that owns the current scan mode.
	var/datum/computer_file/program/pda_utility/scanner/scanner_source
	/// Local scan handler, independent of the foreground application.
	var/datum/data/pda/utility/scanmode/scanmode

/obj/item/modular_computer/pda/attackby(obj/item/item, mob/user, params)
	if(!istype(item, /obj/item/paicard))
		return ..()
	if(locate(/obj/item/paicard) in contents)
		balloon_alert(user, "слот пИИ занят!")
	else if(user.drop_transfer_item_to_loc(item, src))
		balloon_alert(user, "карта пИИ вставлена")
		SStgui.update_uis(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/modular_computer/pda/Destroy()
	var/turf/destination = get_turf(src)
	if(destination)
		for(var/obj/item/paicard/card in contents)
			if(!QDELETED(card))
				card.forceMove(destination)
	return ..()

/obj/item/modular_computer/pda/Exited(atom/movable/gone, direction)
	. = ..()
	if(istype(gone, /obj/item/paicard) && !QDELETED(src))
		SStgui.update_uis(src)

/obj/item/modular_computer/pda/update_overlays()
	. = ..()
	if(light_on)
		. += "pda-light"

/obj/item/modular_computer/pda/shutdown_computer(loud = TRUE)
	if(light_on)
		set_light_on(FALSE)
	return ..()

/obj/item/modular_computer/pda/install_default_programs()
	starting_programs |= /datum/computer_file/program/raingor_bank
	return ..()

/obj/item/modular_computer/pda/click_alt(mob/living/user)
	if(loc != user || user.incapacitated || (!isAI(user) && HAS_TRAIT(user, TRAIT_HANDS_BLOCKED)))
		return CLICK_ACTION_SUCCESS
	if(!stored_id)
		to_chat(user, span_warning("В КПК нет ID-карты!"))
		return CLICK_ACTION_SUCCESS
	if(eject_media(stored_id, user))
		playsound(src, 'sound/machines/terminal_eject.ogg', 50, TRUE)
		SStgui.update_uis(src)
	return CLICK_ACTION_SUCCESS

/// Release the selected scanner on shutdown, removal or mode change.
/obj/item/modular_computer/pda/proc/clear_scanner()
	scanner_source = null
	QDEL_NULL(scanmode)

/obj/item/modular_computer/pda/shutdown_computer(loud = TRUE)
	clear_scanner()
	return ..()

/obj/item/modular_computer/pda/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!enabled || !scanmode)
		return ..()
	if(iscarbon(target))
		scanmode.scan_mob(target, user)
		return ATTACK_CHAIN_PROCEED | ATTACK_CHAIN_SUCCESS
	return ATTACK_CHAIN_PROCEED

/obj/item/modular_computer/pda/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!enabled || !scanmode)
		return ..()
	if(proximity_flag)
		scanmode.scan_atom(target, user)

/obj/item/modular_computer/pda/syndicate
	name = "КПК Синдиката"
	starting_programs = list(/datum/computer_file/program/pda_utility/toggle_door)
