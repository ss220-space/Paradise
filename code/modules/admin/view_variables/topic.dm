/**
 * Finds what a VV link points at: a datum by its UID, a non-datum such as a client by its `\ref`,
 * or a list by its VV list address (see [/proc/vv_locate_list]).
 * A list is never found by its `\ref`: lists have no VV checks of their own, so only their owner can let VV in.
 */
/proc/locate_vv_href(value)
	var/first_char = copytext(value, 1, 2)
	if(first_char == VV_LIST_ADDRESS_PREFIX)
		return vv_locate_list(value)
	if(first_char == "\[")
		var/found = locate(value)
		return islist(found) ? null : found
	return locateUID(value)

/**
 * Returns the list at a VV list address, or null when the owner is gone, its `can_vv_get` hides the var,
 * or the path no longer leads to a list.
 *
 * An address is `~<owner>~<var name>`, then one `~<step>` per nested list. A step is a position in the list:
 * `3` is the 3rd item (the key, in an associative list), `a3` is the value associated with the 3rd key.
 */
/proc/vv_locate_list(address)
	var/list/parts = splittext(copytext(address, length(VV_LIST_ADDRESS_PREFIX) + 1), VV_LIST_ADDRESS_SEP)
	if(length(parts) < 2)
		return
	var/datum/owner = locate_vv_href(parts[1])
	var/var_name = parts[2]
	// `vars` holds every other var's value, so it would show what `can_vv_get` hides for each of them.
	if(var_name == "vars")
		return
	// Exact matches only: the address goes back into the VV window's links, so it must hold nothing but what it names.
	if(isnull(owner) || UID_of(owner) != parts[1] || !hascall(owner, "can_vv_get") || !(var_name in owner.vars) || !owner.can_vv_get(var_name))
		return
	var/list/current = owner.vars[var_name]
	for(var/step_index in 3 to length(parts))
		if(!vv_is_list(current))
			return
		var/step = parts[step_index]
		var/assoc = findtext(step, VV_LIST_STEP_ASSOC) == 1
		var/position_text = assoc ? copytext(step, length(VV_LIST_STEP_ASSOC) + 1) : step
		var/position = text2num(position_text)
		if(!isnum(position) || num2text(position) != position_text || position < 1 || position > length(current))
			return
		var/key
		var/value
		if(isalist(current))
			var/alist/alist_current = current
			var/seen = 0
			for(var/alist_key, alist_value in alist_current)
				if(++seen == position)
					key = alist_key
					value = alist_value
					break
		else
			key = current[position]
			if(assoc && IS_NORMAL_LIST(current) && IS_VALID_ASSOC_KEY(key))
				value = current[key]
		current = assoc ? value : key
	if(vv_is_list(current))
		return current

/// Whether a VV list address points at a var itself, not into a list nested in it.
/proc/vv_list_address_is_var(address)
	return length(splittext(address, VV_LIST_ADDRESS_SEP)) == 3 // An empty part before the leading separator, the owner, the var.

/// Returns `list(owner, var name)` for a VV list address that points at a var itself, or null.
/proc/vv_list_address_var(address)
	if(!vv_list_address_is_var(address))
		return
	var/list/parts = splittext(address, VV_LIST_ADDRESS_SEP)
	var/owner = locate_vv_href(parts[2])
	if(isnull(owner))
		return
	return list(owner, parts[3])

/// Whether VV shows `thing` as a list. Some special lists aren't `islist()`, but have list procs.
/proc/vv_is_list(thing)
	return islist(thing) || (!isnull(thing) && !isdatum(thing) && hascall(thing, "Cut"))

/**
 * DO NOT add new branches to view_var_Topic() — this is a legacy dispatcher, kept only for existing handlers.
 *
 * * For new VV actions on a datum, override /datum/proc/vv_do_topic() in the appropriate type.
 * * For actions on lists, use /client/proc/vv_do_list().
 * * For basic operations, use /client/proc/vv_do_basic().
 */
/client/proc/view_var_Topic(href, href_list, hsrc)
	if(!check_rights(R_ADMIN|R_VIEWRUNTIMES) || !holder.CheckAdminHref(href, href_list))
		return

	var/target = locate_vv_href(href_list[VV_HK_TARGET])
	vv_do_basic(target, href_list, href)
	if(isdatum(target))
		var/datum/datum = target
		datum.vv_do_topic(href_list)
	else if(islist(target))
		vv_do_list(target, href_list, href_list[VV_HK_TARGET])

	if(href_list["Vars"])
		var/vars_target = locate_vv_href(href_list["Vars"])
		debug_variables(vars_target, vv_is_list(vars_target) ? href_list["Vars"] : null)

	// MARK: rename
	if(href_list["rename"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/target_mob = locateUID(href_list["rename"])
		if(!istype(target_mob))
			to_chat(usr, "This can only be used on instances of type /mob", confidential = TRUE)
			return

		var/new_name = reject_bad_name(sanitize(tgui_input_text(usr, "What would you like to name this mob?", "Input a name", target_mob.real_name, encode = FALSE, max_length = MAX_NAME_LEN)), allow_numbers = TRUE)
		if(!new_name || !target_mob)
			return

		message_admins("Admin [key_name_admin(usr)] renamed [key_name_admin(target_mob)] to [new_name].")
		target_mob.rename_character(target_mob.real_name, new_name)
		vv_update_display(target_mob, "name", new_name)
		vv_update_display(target_mob, "real_name", target_mob.real_name || "No real name")

	// MARK: rotatedatum
	else if(href_list["rotatedatum"])
		if(!check_rights(R_DEBUG|R_ADMIN))
			return

		var/atom/target_atom = locateUID(href_list["rotatedatum"])
		if(!istype(target_atom))
			to_chat(usr, "This can only be done to instances of type /atom", confidential = TRUE)
			return

		switch(href_list["rotatedir"])
			if("right")
				target_atom.dir = turn(target_atom.dir, -45)
			if("left")
				target_atom.dir = turn(target_atom.dir, 45)

		log_and_message_admins("has rotated [target_atom]")
		vv_update_display(target_atom, "dir", dir2text(target_atom.dir))

	// MARK: adjustDamage
	else if(href_list["adjustDamage"] && href_list["mobToDamage"])
		if(!check_rights(R_DEBUG|R_ADMIN|R_EVENT))
			return

		var/mob/living/target_living = locateUID(href_list["mobToDamage"])
		if(!istype(target_living))
			return

		var/loss_proc_text = href_list["adjustDamage"]

		var/amount = tgui_input_number(usr, "Deal how much damage to mob? (Negative values here heal)", "Adjust [loss_proc_text]loss", 0, 1000, -1000)
		if(isnull(amount))
			return

		if(!target_living)
			to_chat(usr, "Mob doesn't exist anymore.", confidential = TRUE)
			return

		var/new_amount
		switch(loss_proc_text)
			if("brute")
				if(ishuman(target_living))
					var/mob/living/carbon/human/target_human = target_living
					target_human.adjustBruteLoss(amount, forced = TRUE, affect_robotic = TRUE)
				else
					target_living.adjustBruteLoss(amount, forced = TRUE)
				new_amount = target_living.getBruteLoss()
			if("fire")
				if(ishuman(target_living))
					var/mob/living/carbon/human/target_human = target_living
					target_human.adjustFireLoss(amount, forced = TRUE, affect_robotic = TRUE)
				else
					target_living.adjustFireLoss(amount, forced = TRUE)
				new_amount = target_living.getFireLoss()
			if("toxin")
				target_living.adjustToxLoss(amount, forced = TRUE)
				new_amount = target_living.getToxLoss()
			if("oxygen")
				target_living.adjustOxyLoss(amount, forced = TRUE)
				new_amount = target_living.getOxyLoss()
			if("brain")
				target_living.adjustBrainLoss(amount, forced = TRUE)
				new_amount = target_living.getBrainLoss()
			if("clone")
				target_living.adjustCloneLoss(amount, forced = TRUE)
				new_amount = target_living.getCloneLoss()
			if("stamina")
				target_living.adjustStaminaLoss(amount, forced = TRUE)
				new_amount = target_living.getStaminaLoss()
			else
				to_chat(usr, "You caused an error. DEBUG: Text:[loss_proc_text] Mob:[target_living]", confidential = TRUE)
				return

		if(amount != 0)
			var/log_msg = "[key_name(usr)] dealt [amount] amount of [loss_proc_text] damage to [key_name(target_living)]"
			message_admins(span_adminnotice("[key_name(usr)] dealt [amount] amount of [loss_proc_text] damage to [ADMIN_LOOKUPFLW(target_living)]"))
			log_admin(log_msg)
			vv_update_display(target_living, loss_proc_text, "[new_amount]")

	// MARK: item var tweak
	else if(href_list["item_to_tweak"] && href_list["var_tweak"])
		if(!check_rights(R_DEBUG|R_ADMIN|R_EVENT))
			return
		var/obj/item/editing = locateUID(href_list["item_to_tweak"])
		if(!istype(editing) || QDELING(editing))
			return

		var/existing_val = -1
		switch(href_list["var_tweak"])
			if("damtype")
				existing_val = editing.damtype
			if("force")
				existing_val = editing.force
			else
				CRASH("Invalid var_tweak passed to item vv set var: [href_list["var_tweak"]]")

		var/new_val
		if(href_list["var_tweak"] == "damtype")
			new_val = tgui_input_list(usr, "Enter the new damage type for [editing]", "Set Damtype", list(BRUTE, BURN, TOX, OXY, CLONE, STAMINA, BRAIN), existing_val)
		else
			new_val = tgui_input_number(usr, "Enter the new value for [editing]'s [href_list["var_tweak"]]", "Set [href_list["var_tweak"]]", existing_val, max_value = 10000, min_value = -10000)
		if(isnull(new_val) || new_val == existing_val || QDELETED(editing) || !check_rights(R_VAREDIT))
			return

		switch(href_list["var_tweak"])
			if("damtype")
				editing.damtype = new_val
			if("force")
				editing.force = new_val

		message_admins(span_adminnotice("[key_name(usr)] set [editing]'s [href_list["var_tweak"]] to [new_val] (was [existing_val])"))
		log_admin("[key_name(usr)] set [editing]'s [href_list["var_tweak"]] to [new_val] (was [existing_val])")
		vv_update_display(editing, href_list["var_tweak"], istext(new_val) ? uppertext(new_val) : new_val)

	// MARK: datumrefresh
	if(href_list["datumrefresh"])
		var/datum = locate_vv_href(href_list["datumrefresh"])
		if(!isdatum(datum) && !isclient(datum) && !vv_is_list(datum))
			return
		debug_variables(datum, vv_is_list(datum) ? href_list["datumrefresh"] : null)
