/obj/item/aicard
	name = "inteliCard"
	icon = 'icons/obj/aicards.dmi'
	icon_state = "aicard" // aicard-full
	item_state = "aicard"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	item_flags = NOBLUDGEON
	origin_tech = "programming=3;materials=3"
	var/flush = null

/// Returns the AI physically contained in this card, if it has not been deleted.
/obj/item/aicard/proc/get_stored_ai()
	RETURN_TYPE(/mob/living/silicon/ai)
	var/mob/living/silicon/ai/stored_ai = locate() in src
	return QDELETED(stored_ai) ? null : stored_ai

/obj/item/aicard/Destroy(force)
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(AI)
		AI.ghostize(can_reenter_corpse = FALSE)
		QDEL_NULL(AI)
	return ..()

/obj/item/aicard/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(QDELETED(src) || QDELETED(arrived) || !isAI(arrived) || arrived.loc != src)
		return
	RegisterSignal(arrived, COMSIG_MOB_STATCHANGE, PROC_REF(on_ai_stat_change))
	RegisterSignal(arrived, COMSIG_ATOM_UPDATE_ICON, PROC_REF(on_ai_icon_update))
	update_appearance()

/obj/item/aicard/Exited(atom/movable/gone, direction)
	. = ..()
	if(!isAI(gone) || gone.loc == src)
		return
	UnregisterSignal(gone, list(COMSIG_MOB_STATCHANGE, COMSIG_ATOM_UPDATE_ICON))
	if(!QDELETED(src))
		update_appearance()

/obj/item/aicard/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(get_stored_ai())
		if(upload_ai(interacting_with, user))
			return ITEM_INTERACT_SUCCESS
	else
		if(capture_ai(interacting_with, user))
			return ITEM_INTERACT_SUCCESS
	return NONE

/// Tries to get an AI from the atom clicked
/obj/item/aicard/proc/capture_ai(atom/from_what, mob/living/user)
	if(get_stored_ai())
		return FALSE
	from_what.transfer_ai(AI_TRANS_TO_CARD, user, null, src)
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(!AI)
		return FALSE
	AI.cancel_camera()
	return TRUE

/// Tries to upload the AI we have captured to the atom clicked
/obj/item/aicard/proc/upload_ai(atom/to_what, mob/living/user)
	var/mob/living/silicon/ai/old_ai = get_stored_ai()
	if(!old_ai)
		return FALSE
	to_what.transfer_ai(AI_TRANS_FROM_CARD, user, old_ai, src)
	if(QDELETED(old_ai) || old_ai.loc == src || get_stored_ai())
		return FALSE
	old_ai.cancel_camera()
	return TRUE

/obj/item/aicard/proc/on_ai_stat_change(mob/living/silicon/ai/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(!QDELETED(src) && source.loc == src && (new_stat == DEAD || old_stat == DEAD))
		update_appearance()

/obj/item/aicard/proc/on_ai_icon_update(mob/living/silicon/ai/source)
	SIGNAL_HANDLER
	if(!QDELETED(src) && source.loc == src)
		update_appearance()

/obj/item/aicard/update_icon_state()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(AI)
		if(AI.stat == DEAD)
			icon_state = "aicard-404"
		else
			icon_state = "aicard-full"
	else
		icon_state = "aicard"

/obj/item/aicard/update_overlays()
	. = ..()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(AI)
		. += "aicard-on"

/obj/item/aicard/update_name(updates = ALL)
	. = ..()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(AI)
		name = "intelliCard - [AI.name]"
	else
		name = "intelliCard"

/obj/item/aicard/proc/update_state()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	update_appearance(UPDATE_ICON|UPDATE_NAME)
	if(AI)
		AI.cancel_camera() //AI are forced to move when transferred, so do this whenver one is downloaded.

/obj/item/aicard/attack_self(mob/user)
	ui_interact(user)

/obj/item/aicard/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/aicard/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AICard", "[name]")
		ui.open()

/obj/item/aicard/ui_data(mob/user)
	var/list/data = list()

	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(istype(AI))
		data["has_ai"] = TRUE
		data["name"] = AI.name
		data["integrity"] = ((AI.health + 100) / 2)
		data["radio"] = !AI.aiRadio.disabledAi
		data["wireless"] = !AI.control_disabled
		data["operational"] = AI.stat != DEAD
		data["flushing"] = flush

		var/laws[0]
		for(var/datum/ai_law/law in AI.laws.all_laws())
			if(law in AI.laws.ion_laws) // If we're an ion law, give it an ion index code
				laws.Add(ionnum() + ". " + law.law)
			else
				laws.Add(num2text(law.get_index()) + ". " + law.law)
		data["laws"] = laws
		data["has_laws"] = length(AI.laws.all_laws())

	else
		data["has_ai"] = FALSE // If this isn't passed to tgui, it won't show there isn't a AI in the card.

	return data

/obj/item/aicard/ui_act(action, params)
	if(..())
		return

	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(!istype(AI))
		return

	var/user = usr
	switch(action)
		if("wipe")
			if(flush) // Don't doublewipe.
				to_chat(user, span_warning("You are already wiping this AI!"))
				return
			var/confirm = tgui_alert(user, "Are you sure you want to wipe this card's memory? This cannot be undone once started.", "Confirm Wipe", list("Yes", "No"))
			if(confirm == "Yes" && (ui_status(user, GLOB.inventory_state) == UI_INTERACTIVE)) // And make doubly sure they want to wipe (three total clicks)
				add_attack_logs(user, AI, "Wiped with [src].", ATKLOG_FEW)
				INVOKE_ASYNC(src, PROC_REF(wipe_ai))

		if("radio")
			AI.aiRadio.disabledAi = !AI.aiRadio.disabledAi
			to_chat(AI, span_warning("Your Subspace Transceiver has been [AI.aiRadio.disabledAi ? "disabled" : "enabled"]!"))
			to_chat(user, span_notice("You [AI.aiRadio.disabledAi ? "disable" : "enable"] the AI's Subspace Transceiver."))

		if("wireless")
			AI.control_disabled = !AI.control_disabled
			to_chat(AI, span_warning("Your wireless interface has been [AI.control_disabled ? "disabled" : "enabled"]!"))
			to_chat(user, span_notice("You [AI.control_disabled ? "disable" : "enable"] the AI's wireless interface."))
			update_icon()

	return TRUE

/obj/item/aicard/proc/wipe_ai()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	flush = TRUE
	AI.suiciding = TRUE
	to_chat(AI, "Your core files are being wiped!")
	while(AI && AI.stat != DEAD)
		AI.adjustOxyLoss(2)
		sleep(10)
	for(var/mob/living/silicon/robot/R in AI.connected_robots)
		R.disconnect_from_ai()
		R.show_laws()
	flush = FALSE

/obj/item/aicard/add_tape()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(!AI)
		return
	QDEL_NULL(AI.builtInCamera)

/obj/item/aicard/remove_tape()
	var/mob/living/silicon/ai/AI = get_stored_ai()
	if(!AI)
		return
	AI.builtInCamera = new(AI, list("SS13"), AI.name)
