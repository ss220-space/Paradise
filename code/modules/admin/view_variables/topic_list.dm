/**
 * Lists are not /datum objects and therefore lack a Topic() proc.
 * All View‑Variables interactions for lists go through this dedicated handler instead.
 *
 * `target` was found by its VV list address, `address`. A list has no VV checks of its own, so every edit
 * is made on a copy that the owner's `vv_edit_var` then accepts or refuses, as with any other var edit.
 */
/client/proc/vv_do_list(list/target, href_list, address)
	// Every list href comes here after vv_do_basic, Show VV To Player and Refresh included: only list edits go on.
	var/static/list/list_edit_keys = list(VV_HK_LIST_ADD, VV_HK_LIST_EDIT, VV_HK_LIST_CHANGE, VV_HK_LIST_REMOVE, VV_HK_LIST_ERASE_NULLS, VV_HK_LIST_ERASE_DUPES, VV_HK_LIST_SHUFFLE, VV_HK_LIST_SET_LENGTH)
	var/edit_asked = FALSE
	for(var/key in list_edit_keys)
		if(href_list[key])
			edit_asked = TRUE
			break
	if(!edit_asked)
		return
	if(!check_rights(R_VAREDIT))
		return
	// The edits below rebuild the list with list procs, which would turn an alist into a plain list.
	if(isalist(target))
		to_chat(src, "An alist can't be edited here.", confidential = TRUE)
		return

	var/list/owner_and_var = vv_list_address_var(address)
	if(!owner_and_var)
		to_chat(src, "Only a list held directly in a var can be edited here: open the list that holds this one.", confidential = TRUE)
		return
	var/datum/owner = owner_and_var[1]
	var/var_name = owner_and_var[2]
	if(!vv_varname_lockcheck(var_name))
		return
	var/owner_name = "[owner]"

	var/target_index = text2num(GET_VV_VAR_TARGET)
	if(target_index)
		// MARK: edit
		if(href_list[VV_HK_LIST_EDIT])
			mod_list(target, owner, owner_name, var_name, target_index, autodetect_class = TRUE)

		// MARK: change
		if(href_list[VV_HK_LIST_CHANGE])
			mod_list(target, owner, owner_name, var_name, target_index, autodetect_class = FALSE)

		// MARK: remove
		if(href_list[VV_HK_LIST_REMOVE])
			if(target_index < 1 || target_index > length(target))
				return
			var/variable = target[target_index]
			var/prompt = tgui_alert(usr,"Do you want to remove item number [target_index] from list?", "Confirm", list("Yes", "No"))
			if(prompt != "Yes")
				return
			var/list/edited = target.Copy()
			edited.Cut(target_index, target_index + 1)
			vv_edit_list_var(owner, var_name, edited, "REMOVED=[variable]")

	// MARK: add
	if(href_list[VV_HK_LIST_ADD])
		mod_list_add(target, owner, owner_name, var_name)

	// MARK: erase dupes
	if(href_list[VV_HK_LIST_ERASE_DUPES])
		vv_edit_list_var(owner, var_name, unique_list(target), "CLEAR DUPES")

	// MARK: erase nulls
	if(href_list[VV_HK_LIST_ERASE_NULLS])
		var/list/edited = target.Copy()
		list_clear_nulls(edited)
		vv_edit_list_var(owner, var_name, edited, "CLEAR NULLS")

	// MARK: set length
	if(href_list[VV_HK_LIST_SET_LENGTH])
		var/value = vv_get_value(VV_NUM)
		if(value["class"] != VV_NUM || value["value"] > max(50000, length(target))) //safety - would rather someone not put an extra 0 and erase the server's memory lmao.
			return
		var/list/edited = target.Copy()
		edited.len = value["value"]
		vv_edit_list_var(owner, var_name, edited, "LEN=[length(edited)]")

	// MARK: shuffle
	if(href_list[VV_HK_LIST_SHUFFLE])
		vv_edit_list_var(owner, var_name, shuffle(target), "SHUFFLE")

/**
 * Hands an edited copy of a list var to its owner's `vv_edit_var` and logs the edit when the owner takes it.
 * Returns whether it did.
 */
/client/proc/vv_edit_list_var(datum/owner, var_name, list/edited, what)
	if(!owner.vv_edit_var(var_name, edited))
		to_chat(src, "Your edit was rejected by the object.", confidential = TRUE)
		return FALSE
	log_world("### ListVarEdit by [src]: [owner.type] [var_name]: [html_encode(what)]")
	log_admin("[key_name(src)] modified [owner]'s [var_name]: [html_encode(what)]")
	message_admins("[key_name_admin(src)] modified [owner]'s list [var_name]: [html_encode(what)]")
	return TRUE
