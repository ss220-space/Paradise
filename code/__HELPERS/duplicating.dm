// MARK: TODO: REF
/proc/DuplicateObject(atom/original, perfectcopy = FALSE , sameloc = FALSE, atom/newloc = null)
	RETURN_TYPE(original.type)
	if(!original)
		return null

	var/atom/O = null

	if(sameloc)
		O = new original.type(original.loc)
	else
		O = new original.type(newloc)

	if(perfectcopy)
		if(O)
			// The nested source lists of `_status_traits` hold only strings, so a shallow copy would still share them.
			var/static/list/forbidden_vars = list("type","loc","locs","vars", "parent","parent_type", "verbs","ckey","key","power_supply","contents","reagents","stat","x","y","z","group", "_listen_lookup", "_datum_components", "unique_datum_id", "_status_traits")

			for(var/V in original.vars - forbidden_vars)
				var/copy_value = O.vars[V]
				if(islist(copy_value) && list_holds_datum(copy_value))
					continue // the copy's own datums from Initialize would be lost and never deleted, even when the original's list is empty or null.
				var/original_value = original.vars[V]
				if(islist(original_value))
					if(list_holds_datum(original_value))
						continue // the copy keeps its own list from Initialize: a shared datum would be deleted or unregistered through the copy.
					var/list/L = original_value
					O.vars[V] = L.Copy()
				else if(isdatum(original_value))
					continue // this would reference the original's object, that will break when it is used or deleted.
				else
					O.vars[V] = original_value
	if(istype(O))
		O.update_icon()
	return O

/**
 * Checks whether a list holds a datum as a key or a value, at any depth of nested lists.
 *
 * Arguments:
 * * checked_list - the list to walk
 * * visited - lists already walked, so a list that holds itself or a cycle of lists is walked once
 *
 * Returns TRUE when a datum is found.
 */
/proc/list_holds_datum(list/checked_list, list/visited = list())
	if(visited[checked_list])
		return FALSE
	visited[checked_list] = TRUE
	var/is_alist = isalist(checked_list)
	// Indexing a special list (overlays, vis_contents, filters) by an element can runtime, so only its elements are walked.
	var/has_values = is_alist || IS_NORMAL_LIST(checked_list)
	for(var/key in checked_list)
		if(isdatum(key))
			return TRUE
		if(islist(key) && list_holds_datum(key, visited))
			return TRUE
		if(!has_values || (isnum(key) && !is_alist))
			continue
		var/value = checked_list[key]
		if(isdatum(value))
			return TRUE
		if(islist(value) && list_holds_datum(value, visited))
			return TRUE
	return FALSE
