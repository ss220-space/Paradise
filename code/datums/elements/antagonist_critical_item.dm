GLOBAL_LIST_EMPTY(antagonist_critical_items)
GLOBAL_LIST_EMPTY(antagonist_critical_item_fallback_types)

/datum/element/antagonist_critical_item
	element_flags = ELEMENT_DETACH_ON_HOST_DESTROY

/datum/element/antagonist_critical_item/Attach(datum/target, fallback_type = null)
	. = ..()
	if(!isatom(target))
		return ELEMENT_INCOMPATIBLE
	GLOB.antagonist_critical_items[target] = null
	if(fallback_type)
		GLOB.antagonist_critical_item_fallback_types[target] = fallback_type

/datum/element/antagonist_critical_item/Detach(datum/source)
	. = ..()
	GLOB.antagonist_critical_items.Remove(source)
	GLOB.antagonist_critical_item_fallback_types.Remove(source)

/**
 * Stores the mind a critical item was issued to, so the admin menu can keep showing its owner after the item is dropped or transferred.
 *
 * Arguments:
 * * target - Critical item already registered in GLOB.antagonist_critical_items.
 * * owner - Mind the item was issued to, or null to clear the stored owner.
 *
 * Returns TRUE if the item is tracked, FALSE otherwise.
 */
/proc/set_antagonist_critical_item_owner(atom/target, datum/mind/owner)
	if(!target || !(target in GLOB.antagonist_critical_items))
		return FALSE
	GLOB.antagonist_critical_items[target] = owner ? WEAKREF(owner) : null
	return TRUE
