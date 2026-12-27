/// Holds someone in the water of a pool under its sheet of ice. The pool does the drowning.
/datum/status_effect/under_ice
	id = "under_ice"
	tick_interval = STATUS_EFFECT_NO_TICK
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/under_ice
	/// Whether the owner is anchored once they are free
	var/was_anchored = FALSE

/atom/movable/screen/alert/status_effect/under_ice
	name = "Подо льдом"
	desc = "Над вами сомкнулся лёд, и вы тонете! Сопротивляйтесь, чтобы пробить его снизу, или ждите, пока его разобьют сверху."
	icon_state = "frozen"

/datum/status_effect/under_ice/on_apply()
	was_anchored = owner.anchored
	owner.set_anchored(TRUE)
	owner.add_traits(list(TRAIT_IMMOBILIZED, TRAIT_FLOORED), TRAIT_STATUS_EFFECT(id))
	owner.add_filter(id, 2, gauss_blur_filter(1))
	owner.AddComponentFrom(TRAIT_STATUS_EFFECT(id), /datum/component/water_bubbles)
	RegisterSignal(owner, COMSIG_LIVING_RESIST, PROC_REF(on_resist))
	RegisterSignal(owner, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_pre_move))
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(owner, COMSIG_MOVABLE_SET_ANCHORED, PROC_REF(on_set_anchored))
	RegisterSignal(owner, COMSIG_MOUSEDROP_ONTO, PROC_REF(on_mousedrop))
	to_chat(owner, span_userdanger("Над вами смыкается лёд!"))
	return TRUE

/datum/status_effect/under_ice/on_remove()
	UnregisterSignal(owner, list(COMSIG_LIVING_RESIST, COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_SET_ANCHORED, COMSIG_MOUSEDROP_ONTO))
	owner.set_anchored(was_anchored)
	owner.remove_filter(id)
	if(owner.GetComponent(/datum/component/water_bubbles))
		owner.RemoveComponentSource(TRAIT_STATUS_EFFECT(id), /datum/component/water_bubbles)
	owner.remove_traits(list(TRAIT_IMMOBILIZED, TRAIT_FLOORED), TRAIT_STATUS_EFFECT(id))

/datum/status_effect/under_ice/get_examine_text()
	return span_warning("Находится подо льдом!")

/// Nobody carries the owner off through the ice. Teleports take them out.
/datum/status_effect/under_ice/proc/on_pre_move(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/datum/status_effect/under_ice/proc/on_moved(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/// Keeps the owner anchored, as unbuckling a mob makes it loose
/datum/status_effect/under_ice/proc/on_set_anchored(datum/source, anchorvalue)
	SIGNAL_HANDLER
	was_anchored = anchorvalue
	owner.anchored = TRUE

/// Nobody drags the owner into a machine, through the ice
/datum/status_effect/under_ice/proc/on_mousedrop(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_CANCEL_MOUSEDROP_ONTO

/datum/status_effect/under_ice/proc/on_resist(datum/source)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(break_out))

/// Breaks the ice from below after a while
/datum/status_effect/under_ice/proc/break_out()
	var/turf/simulated/floor/pool/tile = owner.loc
	if(!istype(tile))
		return
	to_chat(owner, span_warning("Вы начинаете пробивать лёд снизу!"))
	if(!do_after(owner, POOL_ICE_ESCAPE_TIME, tile, max_interact_count = 1))
		return
	if(QDELETED(src) || owner.loc != tile)
		return
	owner.visible_message(
		span_warning("[DECLENT_RU_CAP(owner, NOMINATIVE)] пробива[PLUR_ET_YUT(owner)] лёд снизу!"),
		span_notice("Вы пробиваете лёд!"),
	)
	tile.break_ice()
