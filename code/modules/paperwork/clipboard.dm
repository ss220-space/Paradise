
/*
 * Clipboard
 */
/obj/item/clipboard
	name = "clipboard"
	desc = "It looks like you're writing a letter. Want some help?"
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "clipboard"
	item_state = "clipboard"
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 3
	slot_flags = ITEM_SLOT_BELT
	resistance_flags = FLAMMABLE

	/// The stored pen
	var/obj/item/pen/containedpen
	/// Is the pen integrated?
	var/integrated_pen = FALSE
	/**
	 * Topmost piece of paper
	 * This is used for the paper displayed on the clipboard's icon
	 * and it is the one attacked, when attacking the clipboard.
	 */
	var/obj/item/paper/top_paper

/obj/item/clipboard/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins, item_path = /obj/item/clipboard)

/obj/item/clipboard/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] begins putting [user.p_their()] head into the clip of \the [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	return BRUTELOSS //The clipboard's clip is very strong. Industrial duty. Can kill a man easily.

/obj/item/clipboard/Initialize(mapload)
	update_appearance()
	. = ..()

/obj/item/clipboard/Destroy()
	set_top_paper(null)
	QDEL_NULL(containedpen)
	QDEL_NULL(top_paper)
	return ..()

/obj/item/clipboard/examine()
	. = ..()
	if(!integrated_pen && containedpen)
		. += span_notice("Right-click to remove [containedpen].")
	else if(top_paper)
		. += span_notice("Right-click to remove [top_paper].")

/obj/item/clipboard/proc/remove_paper(obj/item/paper/paper, mob/user)
	if(!istype(paper))
		return
	paper.forceMove(user.loc)
	user.put_in_hands(paper)
	to_chat(user, span_notice("You remove [paper] from [src]."))

/obj/item/clipboard/proc/remove_pen(mob/user)
	if(!containedpen)
		return
	var/obj/item/pen/pen = containedpen
	containedpen = null
	pen.forceMove(user.loc)
	user.put_in_hands(pen)
	to_chat(user, span_notice("You remove [pen] from [src]."))
	update_appearance()

/obj/item/clipboard/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != top_paper)
		return

	set_top_paper(locate(/obj/item/paper) in src)
	update_icon()

/obj/item/clipboard/update_overlays()
	. = ..()
	var/paper_to_add = get_paper_overlay()
	if(paper_to_add)
		. += paper_to_add
	if(containedpen)
		. += "clipboard_pen"
	. += "clipboard_over"

/obj/item/clipboard/proc/get_paper_overlay()
	if(isnull(top_paper))
		return

	var/mutable_appearance/paper_overlay = mutable_appearance(icon, top_paper.icon_state, offset_spokesman = src, appearance_flags = KEEP_APART)
	paper_overlay = top_paper.color_atom_overlay(paper_overlay)
	paper_overlay.overlays += top_paper.overlays
	return paper_overlay

/obj/item/clipboard/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return

	if(loc == user && user.is_in_hands(src))
		if(!integrated_pen && containedpen)
			remove_pen(user)
		else if(top_paper)
			remove_paper(top_paper, user)
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	return .

/obj/item/clipboard/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/paper))
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING
		set_top_paper(tool)
		to_chat(user, span_notice("You clip [tool] onto [src]."))
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(is_pen(tool) && !containedpen)
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING
		containedpen = tool
		to_chat(user, span_notice("You slot [tool] into [src]."))
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/hand_labeler))
		return tool.interact_with_atom(src, user)

	if(top_paper)
		top_paper.item_interaction(user, user.get_active_hand())
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	return NONE

/obj/item/clipboard/attack_self(mob/user)
	add_fingerprint(user)
	ui_interact(user)
	return

/obj/item/clipboard/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Clipboard")
		ui.open()

/obj/item/clipboard/ui_data(mob/user)
	var/list/data = list()
	data["pen"] = "[containedpen]"
	data["integrated_pen"] = integrated_pen

	data["top_paper"] = "[top_paper]"
	data["top_paper_ref"] = "[top_paper?.UID()]"

	data["paper"] = list()
	data["paper_ref"] = list()
	for(var/obj/item/paper/paper in src)
		if(paper == top_paper)
			continue
		data["paper"] += "[paper]"
		data["paper_ref"] += "[paper?.UID()]"

	return data

/obj/item/clipboard/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user

	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	switch(action)
		if("remove_pen")
			if(containedpen)
				if(!integrated_pen)
					remove_pen(user)
				else
					to_chat(user, span_warning("You can't seem to find a way to remove [src]'s [containedpen]."))
				. = TRUE
		if("remove_paper")
			var/obj/item/paper/paper = locateUID(params["ref"])
			if(istype(paper) && paper.loc == src)
				remove_paper(paper, user)
				. = TRUE
		if("edit_paper")
			var/obj/item/paper/paper = locateUID(params["ref"])
			if(istype(paper) && paper.loc == src)
				paper.ui_interact(user)
				update_icon()
				. = TRUE
		if("move_top_paper")
			var/obj/item/paper/paper = locateUID(params["ref"])
			if(istype(paper) && paper.loc == src)
				set_top_paper(paper)
				to_chat(user, span_notice("You move [paper] to the top."))
				update_icon()
				. = TRUE
		if("rename_paper")
			var/obj/item/paper/paper = locateUID(params["ref"])
			if(istype(paper) && paper.loc == src)
				paper.rename()
				update_icon()
				. = TRUE

/**
 * This is a simple proc to handle calling update_icon() upon receiving the top paper's `COMSIG_ATOM_UPDATE_APPEARANCE`.
 */
/obj/item/clipboard/proc/on_top_paper_change()
	SIGNAL_HANDLER
	update_appearance()

/obj/item/clipboard/IsContainedAtomAccessible(atom/contained, atom/movable/user)
	return ..() || (contained == top_paper)

/// Sets the new top paper of the clipboard, updating appearance signals and icon state.
/// Accepts a `/obj/item/paper` instance or `null` when the clipboard becomes empty.
/// Returns early if `new_top` is already the active top paper.
/obj/item/clipboard/proc/set_top_paper(obj/item/paper/new_top)
	if(top_paper == new_top)
		return
	if(top_paper)
		UnregisterSignal(top_paper, COMSIG_ATOM_UPDATED_ICON)
	top_paper = new_top
	if(top_paper)
		RegisterSignal(top_paper, COMSIG_ATOM_UPDATED_ICON, PROC_REF(on_top_paper_change))
