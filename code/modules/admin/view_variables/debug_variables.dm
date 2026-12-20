#define VV_HTML_ENCODE(thing) (sanitize ? html_encode(thing) : thing)

/**
 * Get displayed variable in VV variable list. If `owner` is a list, name will be index, and value will be assoc value.
 *
 * VV reaches a list only through its VV list address (see [/proc/vv_locate_list]); a list without one is shown without links.
 * * owner_address - the address of `owner`, when it's a list; the row has edit links only when it points at a var itself
 * * value_address - the address of `value`, when it's a list; worked out here when `owner` is a datum or a list
 * * key_address - the address of `name`, when it's a list key; worked out here when `owner` is a list
 */
/proc/debug_variable(name, value, level, datum/owner, sanitize = TRUE, display_flags = NONE, owner_address, value_address, key_address)
	if(owner)
		if(isalist(owner))
			. = "<li style='backgroundColor:white'>(READ ONLY) "
		else if(islist(owner))
			var/list/list_owner = owner
			var/index = name
			if(isnull(value))
				value = list_owner[name]
				value_address = VV_LIST_ADDRESS_STEP(owner_address, "[index]")
			else
				name = list_owner[name] //name is really the index until this line
				key_address = VV_LIST_ADDRESS_STEP(owner_address, "[index]")
				value_address = VV_LIST_ADDRESS_STEP(owner_address, "[VV_LIST_STEP_ASSOC][index]")
			if(vv_list_address_is_var(owner_address))
				. = "<li style='backgroundColor:white'>([VV_HREF_TARGETREF_1V(owner_address, VV_HK_LIST_EDIT, "E", index)]) ([VV_HREF_TARGETREF_1V(owner_address, VV_HK_LIST_CHANGE, "C", index)]) ([VV_HREF_TARGETREF_1V(owner_address, VV_HK_LIST_REMOVE, "-", index)]) "
			else
				. = "<li style='backgroundColor:white'>(READ ONLY) "
		else
			if(isnull(value_address) && name != "vars" && (vv_is_list(value) || (name in GLOB.vv_special_lists)))
				value_address = VV_LIST_ADDRESS(owner, name)
			. = "<li style='backgroundColor:white'>([VV_HREF_TARGET_1V(owner, VV_HK_BASIC_EDIT, "E", name)]) ([VV_HREF_TARGET_1V(owner, VV_HK_BASIC_CHANGE, "C", name)]) ([VV_HREF_TARGET_1V(owner, VV_HK_BASIC_MASSEDIT, "M", name)]) "
	else
		. = "<li>"

	var/name_part = VV_HTML_ENCODE(name)
	if(level > 0 || islist(owner)) //handling keys in assoc lists
		if(isdatum(name))
			name_part = "<a href='byond://?_src_=vars;[HrefToken()];Vars=[UID_of(name)]'>[VV_HTML_ENCODE(name)] [UID_of(name)]</a>"
		else if(islist(name))
			var/list/list_value = name
			name_part = key_address ? "<a href='byond://?_src_=vars;[HrefToken()];Vars=[key_address]'> /list ([length(list_value)])</a>" : " /list ([length(list_value)])"

	. = "[.][name_part] = "

	var/item = _debug_variable_value(name, value, level, owner, sanitize, display_flags, value_address)

	return "[.][item]</li>"

/// This is split into a separate proc mostly to make errors that happen not break things too much. `value_address` is the VV list address of `value`, if any.
/proc/_debug_variable_value(name, value, level, datum/owner, sanitize, display_flags, value_address)
	if(isappearance(value))
		value = get_vv_appearance(value)

	// Make sure this line can never runtime
	. = "<font color='red'>DISPLAY_ERROR:</font> ([value] [text_ref(value)])"

	if(isnull(value))
		return "[span_value("null")]"

	if(istext(value))
		return "[span_value("\"[VV_HTML_ENCODE(value)]\"")]"

	if(isicon(value))
		#ifdef VARSICON
		var/icon/icon_value = icon(value)
		var/rnd = rand(1, 10000)
		var/rname = "tmp[UID_of(icon_value)][rnd].png"
		usr << browse_rsc(icon_value, rname)
		return "([span_value("[value]")]) <img class=icon src=\"[rname]\">"
		#else
		return "/icon ([span_value("[value]")])"
		#endif

	if(isfilter(value))
		var/datum/filter_value = value
		return "/filter ([span_value("[filter_value.type] [UID_of(filter_value)]")])"

	if(isfile(value))
		return "[span_value("'[value]'")]"

	if(isdatum(value))
		var/datum/datum_value = value
		return datum_value.debug_variable_value(name, level, owner, sanitize, display_flags)

	if(isalist(value))
		var/alist/alist_value = value
		var/list/items = list()
		var/alist_title = "/alist ([length(alist_value)])"
		if(value_address)
			alist_title = "<a href='byond://?_src_=vars;[HrefToken()];Vars=[value_address]'>[alist_title]</a>"

		if(!(display_flags & VV_ALWAYS_CONTRACT_LIST) && length(alist_value) > 0 && length(alist_value) <= VV_NORMAL_LIST_NO_EXPAND_THRESHOLD)
			var/position = 0
			for(var/key, val in alist_value)
				position++
				items += debug_variable(key, val, level + 1, sanitize = sanitize, value_address = VV_LIST_ADDRESS_STEP(value_address, "[VV_LIST_STEP_ASSOC][position]"), key_address = VV_LIST_ADDRESS_STEP(value_address, "[position]"))
			return "[alist_title]<ul>[items.Join()]</ul>"
		return alist_title

	if(islist(value) || (name in GLOB.vv_special_lists)) // Some special lists aren't detectable as a list through istype
		var/list/list_value = value
		var/list/items = list()
		var/list_title = "/list ([length(list_value)])"
		if(value_address)
			list_title = "<a href='byond://?_src_=vars;[HrefToken()];Vars=[value_address]'>[list_title]</a>"

		if(!(display_flags & VV_ALWAYS_CONTRACT_LIST) && length(list_value) > 0 && length(list_value) <= (IS_NORMAL_LIST(list_value) ? VV_NORMAL_LIST_NO_EXPAND_THRESHOLD : VV_SPECIAL_LIST_NO_EXPAND_THRESHOLD))
			for(var/i in 1 to length(list_value))
				var/key = list_value[i]
				var/val
				if(IS_NORMAL_LIST(list_value) && !isnum(key))
					val = list_value[key]
				if(isnull(val)) // we still want to display non-null false values, such as 0 or ""
					items += debug_variable(i, key, level + 1, sanitize = sanitize, value_address = VV_LIST_ADDRESS_STEP(value_address, "[i]"))
				else
					items += debug_variable(key, val, level + 1, sanitize = sanitize, value_address = VV_LIST_ADDRESS_STEP(value_address, "[VV_LIST_STEP_ASSOC][i]"), key_address = VV_LIST_ADDRESS_STEP(value_address, "[i]"))

			return "[list_title]<ul>[items.Join()]</ul>"
		return list_title

	// if it's a number, is it a bitflag?
	var/list/matching_bitflags = get_matching_bitflags(name, value)

	if(!isnull(matching_bitflags))
		if(length(matching_bitflags))
			return "[VV_HTML_ENCODE(matching_bitflags.Join(", "))]"
		return "NONE"

	return span_value("[VV_HTML_ENCODE(value)]")

/datum/proc/debug_variable_value(name, level, datum/owner, sanitize, display_flags)
	if("[src]" != "[type]") // If we have a name var, let's use it.
		return "<a href='byond://?_src_=vars;[HrefToken()];Vars=[UID_of(src)]'>[src] [type] [UID_of(src)]</a>"
	else
		return "<a href='byond://?_src_=vars;[HrefToken()];Vars=[UID_of(src)]'>[type] [UID_of(src)]</a>"

/datum/weakref/debug_variable_value(name, level, datum/owner, sanitize, display_flags)
	. = ..()
	return "[.] <a href='byond://?_src_=vars;[HrefToken()];Vars=[reference]'>(Resolve)</a>"

/matrix/debug_variable_value(name, level, datum/owner, sanitize, display_flags)
	return {"<span class='value'>
			<table class='matrixbrak'><tbody><tr><td class='lbrak'>&nbsp;</td><td>
			<table class='matrix'>
			<tbody>
				<tr><td>[a]</td><td>[d]</td><td>0</td></tr>
				<tr><td>[b]</td><td>[e]</td><td>0</td></tr>
				<tr><td>[c]</td><td>[f]</td><td>1</td></tr>
			</tbody>
			</table></td><td class='rbrak'>&nbsp;</td></tr></tbody></table></span>"} // TODO link to modify_transform wrapper for all matrices

#undef VV_HTML_ENCODE
