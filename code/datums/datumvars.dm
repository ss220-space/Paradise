/**
 * Proc to check if a datum allows proc calls on it.
 *
 * Returns TRUE if you can call a proc on the datum, FALSE if you can't.
 */
/datum/proc/CanProcCall(procname)
	if((datum_protecting_flags & DPF_CANPROCCALL) && !check_rights(R_PERMISSIONS, FALSE))
		return FALSE
	return TRUE

/// Called when a var is edited with the new value to change to.
/datum/proc/can_vv_get(var_name)
	if((datum_protecting_flags & DPF_CAN_VV_GET) && !check_rights(R_PERMISSIONS, FALSE))
		return FALSE
	if(var_name == NAMEOF(src, vars))
		return FALSE
	return TRUE

/mob/can_vv_get(var_name)
	var/static/list/protected_vars = list(
		"lastKnownIP", "computer_id", "attack_log_old"
	)
	if(!check_rights(R_ADMIN, FALSE, usr) && (var_name in protected_vars))
		return FALSE
	return TRUE

/// Called when a var is edited with the new value to change to
/datum/proc/vv_edit_var(var_name, var_value)
	// Checked before anything else, so an edit can't clear the flag first.
	if(datum_flags & DF_SHARED_INSTANCE)
		if(usr)
			to_chat(usr, span_warning("Это общий экземпляр — его разделяют все владельцы, и правка изменит их всех. Редактируйте владельца."), confidential = TRUE)
		return FALSE
	// Set only by the cache that shares the instance: VV can't clear it again, so it can't set it either.
	if(var_name == NAMEOF(src, datum_flags) && (!isnum(var_value) || ((var_value ^ datum_flags) & DF_SHARED_INSTANCE)))
		return FALSE
	if(var_name == NAMEOF(src, datum_protecting_flags))
		return FALSE
	if((datum_protecting_flags & DPF_VV_EDIT_VAR) && !check_rights(R_PERMISSIONS, FALSE))
		return FALSE
	if(var_name == NAMEOF(src, vars))
		return FALSE
	vars[var_name] = var_value
	datum_flags |= DF_VAR_EDITED
	return TRUE

/datum/proc/vv_get_var(var_name)
	switch(var_name)
		if(NAMEOF(src, vars))
			return debug_variable(var_name, list(), 0, src)
	return debug_variable(var_name, vars[var_name], 0, src)

/datum/proc/can_vv_mark()
	return TRUE

/**
 * Whether admins may delete this datum through View Variables, SDQL `DELETE` or a proc call.
 *
 * FALSE is enough to refuse those deletes, an admin call of a self-deleting proc on the datum, an admin call of a `qdel()` proc
 * or an `SSgarbage` proc with the datum among its arguments, and a forced delete during an admin proc call. A type that
 * returns FALSE also returns `QDEL_HINT_LETMELIVE` from `Destroy()` when `refuse_admin_proccall_delete(src)` does, to
 * refuse a plain delete by a proc an admin calls on something else.
 * `DF_SHARED_INSTANCE` datums rely on the checks above only.
 */
/datum/proc/can_vv_delete()
	if(datum_flags & DF_SHARED_INSTANCE)
		return FALSE
	return TRUE

/**
 * Gets all the dropdown options in the vv menu.
 * When overriding, make sure to call . = ..() first and append to the result, that way parent items are always at the top and child items are further down.
 * Add separators by doing VV_DROPDOWN_OPTION("", "---")
 */
/datum/proc/vv_get_dropdown()
	SHOULD_CALL_PARENT(TRUE)

	. = list()
	VV_DROPDOWN_OPTION(VV_HK_CALLPROC, "Call Proc")
	VV_DROPDOWN_OPTION(VV_HK_MARK, "Mark Object")
	VV_DROPDOWN_OPTION(VV_HK_TAG, "Tag Datum")
	VV_DROPDOWN_OPTION(VV_HK_DELETE, "Delete")
	VV_DROPDOWN_OPTION(VV_HK_EXPOSE, "Show VV To Player")
	VV_DROPDOWN_OPTION(VV_HK_ADDCOMPONENT, "Add Component/Element")
	VV_DROPDOWN_OPTION(VV_HK_REMOVECOMPONENT, "Remove Component/Element")
	VV_DROPDOWN_OPTION(VV_HK_MASS_REMOVECOMPONENT, "Mass Remove Component/Element")
	VV_DROPDOWN_OPTION(VV_HK_MODIFY_TRAITS, "Modify Traits")

/**
 * This proc is only called if everything topic-wise is verified. The only verifications that should happen here is things like permission checks!
 * href_list is a reference, modifying it in these procs WILL change the rest of the proc in topic.dm of admin/view_variables!
 * This proc is for "high level" actions like admin heal/set species/etc/etc. The low level debugging things should go in admin/view_variables/topic_basic.dm in case this runtimes.
 */
/datum/proc/vv_do_topic(list/href_list)
	if(!usr || !usr.client || !usr.client.holder)
		return FALSE //This is VV, not to be called by anything else.
	if(SEND_SIGNAL(src, COMSIG_VV_TOPIC, usr, href_list) & COMPONENT_VV_HANDLED)
		return FALSE
	if(href_list[VV_HK_MODIFY_TRAITS])
		if(!check_rights(R_DEBUG|R_ADMIN|R_EVENT))
			return
		usr.client.holder.modify_traits(src)
	if(href_list[VV_HK_DEBUG_APPEARANCE]) // On base datum as it is shared by atoms and mutable_appearance/image VVs
		if(!check_rights(R_DEBUG))
			return
		usr.client.holder.appearance_debug.set_target(src)
		usr.client.holder.appearance_debug.ui_interact(usr)
	return TRUE

/datum/proc/vv_get_header()
	. = list()
	if(("name" in vars) && !isatom(src))
		. += "<b>[vars["name"]]</b><br>"
