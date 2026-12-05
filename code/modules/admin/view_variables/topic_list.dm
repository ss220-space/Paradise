/**
 * Lists are not /datum objects and therefore lack a Topic() proc.
 * All View‑Variables interactions for lists go through this dedicated handler instead.
 *
 * `target` was found by its VV list address, `address`. A list has no VV checks of its own, so every edit
 * is made on a copy that the owner's `vv_edit_var` then accepts or refuses, as with any other var edit.
 */
/client/proc/vv_do_list(list/target, href_list, address)
	var/target_index = text2num(GET_VV_VAR_TARGET)
	if(target_index)
		// MARK: edit, change
		if(href_list[VV_HK_LIST_EDIT] || href_list[VV_HK_LIST_CHANGE])
			var/list/edit = vv_list_edit_target(target, address, target_index)
			if(!edit)
				return
			mod_list(target, edit[1], html_encode("[edit[1]]"), edit[2], target_index, autodetect_class = !!href_list[VV_HK_LIST_EDIT])

		// MARK: remove
		if(href_list[VV_HK_LIST_REMOVE])
			var/list/edit = vv_list_edit_target(target, address, target_index)
			if(!edit)
				return
			var/datum/owner = edit[1]
			var/var_name = edit[2]
			var/variable = target[target_index]
			var/prompt = tgui_alert(usr,"Do you want to remove item number [target_index] from list?", "Confirm", list("Yes", "No"))
			if(prompt != "Yes")
				return
			if(vv_list_var_replaced(owner, var_name, null))
				return
			if(target_index > length(target) || (vv_var_reads_same_list(owner, var_name) && target[target_index] != variable))
				to_chat(src, "The list changed while you were editing it: open it again.", confidential = TRUE)
				return
			var/list/edited = target.Copy()
			edited.Cut(target_index, target_index + 1)
			vv_edit_list_var(owner, var_name, target, edited, "REMOVED=[variable]")

	// MARK: add
	if(href_list[VV_HK_LIST_ADD])
		var/list/edit = vv_list_edit_target(target, address)
		if(!edit)
			return
		mod_list_add(target, edit[1], html_encode("[edit[1]]"), edit[2])

	// MARK: erase dupes
	if(href_list[VV_HK_LIST_ERASE_DUPES])
		var/list/edit = vv_list_edit_target(target, address)
		if(!edit)
			return
		var/list/edited = target.Copy()
		unique_list_in_place(edited)
		vv_edit_list_var(edit[1], edit[2], target, edited, "CLEAR DUPES")

	// MARK: erase nulls
	if(href_list[VV_HK_LIST_ERASE_NULLS])
		var/list/edit = vv_list_edit_target(target, address)
		if(!edit)
			return
		var/list/edited = target.Copy()
		list_clear_nulls(edited)
		vv_edit_list_var(edit[1], edit[2], target, edited, "CLEAR NULLS")

	// MARK: set length
	if(href_list[VV_HK_LIST_SET_LENGTH])
		var/list/edit = vv_list_edit_target(target, address)
		if(!edit)
			return
		var/value = vv_get_value(VV_NUM)
		if(value["class"] != VV_NUM || value["value"] > max(50000, length(target))) //safety - would rather someone not put an extra 0 and erase the server's memory lmao.
			return
		var/list/edited = target.Copy()
		edited.len = value["value"]
		vv_edit_list_var(edit[1], edit[2], target, edited, "LEN=[length(edited)]")

	// MARK: shuffle
	if(href_list[VV_HK_LIST_SHUFFLE])
		var/list/edit = vv_list_edit_target(target, address)
		if(!edit)
			return
		vv_edit_list_var(edit[1], edit[2], target, shuffle(target), "SHUFFLE")

/**
 * Checks that the admin may edit `target`, found by its VV list address `address`, and, with `index`, that the index
 * is in the list. Returns `list(owner, var name)` of the var that holds `target`, or null after telling the admin why not.
 *
 * Every list action calls this before its prompts, and writes its edit back only through the owner it returns.
 * Called per action rather than once per href, since Refresh and Show VV To Player also come through vv_do_list.
 */
/client/proc/vv_list_edit_target(list/target, address, index)
	if(!check_rights(R_VAREDIT))
		return null
	// The edits rebuild the list with list procs, which would turn an alist into a plain list.
	if(isalist(target))
		to_chat(src, "An alist can't be edited here.", confidential = TRUE)
		return null
	var/list/owner_and_var = vv_list_address_var(address)
	if(!owner_and_var)
		to_chat(src, "Only a list held directly in a var can be edited here: open the list that holds this one.", confidential = TRUE)
		return null
	if(!vv_varname_lockcheck(owner_and_var[2]))
		return null
	if(!isnull(index) && (index < 1 || index > length(target)))
		return null
	return owner_and_var

/**
 * Hands `edited`, an edited copy of `source`, to `owner`'s `vv_edit_var` for its var `var_name`, and logs the edit
 * when the owner takes it. Returns whether it did.
 */
/client/proc/vv_edit_list_var(datum/owner, var_name, list/source, list/edited, what)
	if(vv_list_var_replaced(owner, var_name, source))
		return FALSE
	if(!owner.vv_edit_var(var_name, edited))
		to_chat(src, "Your edit was rejected by the object.", confidential = TRUE)
		return FALSE
	log_world("### ListVarEdit by [src]: [owner.type] [var_name]: [html_encode(what)]")
	log_admin("[key_name(src)] modified [html_encode("[owner]")]'s [var_name]: [html_encode(what)]")
	message_admins("[key_name_admin(src)] modified [html_encode("[owner]")]'s list [var_name]: [html_encode(what)]")
	return TRUE

/**
 * Returns TRUE, and tells the admin, when an edit of `source`, read from `owner`'s var `var_name`, can't be written back.
 */
/client/proc/vv_list_var_replaced(datum/owner, var_name, list/source)
	var/reason = vv_list_var_change(owner, var_name, source)
	if(!reason)
		return FALSE
	to_chat(src, reason, confidential = TRUE)
	return TRUE

/**
 * Returns why an edited copy of `source`, read from `owner`'s var `var_name`, can't be written back, or null when it can.
 * A null `source` checks only that `owner` still exists.
 * An edit is written back as a whole copy, so a copy of a list that was replaced meanwhile would undo that change.
 */
/proc/vv_list_var_change(datum/owner, var_name, list/source)
	if(QDELETED(owner))
		return "The object was deleted while you were editing it."
	if(isnull(source))
		return null
	if(owner.vars[var_name] == source || !vv_var_reads_same_list(owner, var_name))
		return null
	return "The list was replaced while you were editing it: open it again."

/// Whether two reads of `owner`'s var `var_name` give the same list. Special vars such as `filters` and `locs` build a new one on each read, so nothing read from them can be compared.
/proc/vv_var_reads_same_list(datum/owner, var_name)
	return owner.vars[var_name] == owner.vars[var_name]
