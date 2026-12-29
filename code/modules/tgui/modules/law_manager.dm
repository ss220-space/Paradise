/datum/ui_module/law_manager
	name = "Law manager"
	var/ion_law	= "IonLaw"
	var/devil_law = "DevilLaw"
	var/zeroth_law = "ZerothLaw"
	var/inherent_law = "InherentLaw"
	var/supplied_law = "SuppliedLaw"
	var/supplied_law_position = MIN_SUPPLIED_LAW_NUMBER

	var/current_view = 0

	var/global/list/datum/ai_laws/admin_laws
	var/global/list/datum/ai_laws/player_laws
	var/mob/living/silicon/owner = null

/datum/ui_module/law_manager/New(mob/living/silicon/S)
	..()
	owner = S

	if(!admin_laws)
		admin_laws = new()
		player_laws = new()

		init_subtypes(/datum/ai_laws, admin_laws)
		admin_laws = dd_sortedObjectList(admin_laws)

		for(var/datum/ai_laws/laws in admin_laws)
			if(laws.selectable)
				player_laws += laws

/datum/ui_module/law_manager/ui_act(action, list/params, datum/tgui/ui)
	if(..())
		return

	if(ui.user != owner && !check_rights(R_ADMIN))
		message_admins("Warning: possible href exploit by [key_name_admin(ui.user)] - failed permissions check in law manager!")
		log_debug("Warning: possible href exploit by [key_name(ui.user)] - failed permissions check in law manager!")
		return

	. = TRUE

	switch(action)
		if("set_view")
			current_view = text2num(params["set_view"])

		if("law_channel")
			if(params["law_channel"] in owner.law_channels())
				owner.lawchannel = params["law_channel"]

		if("state_law")
			var/datum/ai_law/AL = locateUID(params["ref"])
			if(AL)
				var/state_law = text2num(params["state_law"])
				owner.laws.set_state_law(AL, state_law)

		if("add_zeroth_law")
			if(zeroth_law && is_admin(ui.user) && !owner.laws.zeroth_law)
				owner.set_zeroth_law(zeroth_law)
				notify_owner_shell()
				SSticker?.score?.save_silicon_laws(owner, usr, "admin used law manager, new zero law was added '[zeroth_law]'")
				SSticker?.score?.save_silicon_laws(owner, ui.user, "admin used law manager, new zero law was added '[zeroth_law]'")

		if("add_devil_law")
			if(devil_law && is_malf(ui.user))
				owner.add_devil_law(devil_law)
				notify_owner_shell()
				SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, new devil law was added '[devil_law]'")
				SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, new devil law was added '[devil_law]'")

		if("add_ion_law")
			if(ion_law && is_malf(ui.user))
				owner.add_ion_law(ion_law)
				notify_owner_shell()
				SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, new ion law was added '[ion_law]'")
				SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, new ion law was added '[ion_law]'")

		if("add_inherent_law")
			if(inherent_law && is_malf(ui.user))
				owner.add_inherent_law(inherent_law)
				notify_owner_shell()
				SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, new inherent law was added '[inherent_law]'")
				SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, new inherent law was added '[inherent_law]'")

		if("add_supplied_law")
			if(supplied_law && supplied_law_position >= 1 && MIN_SUPPLIED_LAW_NUMBER <= MAX_SUPPLIED_LAW_NUMBER && is_malf(ui.user))
				owner.add_supplied_law(supplied_law_position, supplied_law)
				notify_owner_shell()
				SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, new supplied law was added '[supplied_law]'")
				SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, new supplied law was added '[supplied_law]'")

		if("change_zeroth_law")
			var/new_law = tgui_input_text(ui.user, "Enter new law Zero. Leaving the field blank will cancel the edit.", "Edit Law", zeroth_law, encode = FALSE)
			new_law = STRIP_HTML_FULL(new_law, INFINITY)
			if(new_law && new_law != zeroth_law && (!..()))
				zeroth_law = new_law
				notify_owner_shell()

		if("change_ion_law")
			var/new_law = tgui_input_text(ui.user, "Enter new ion law. Leaving the field blank will cancel the edit.", "Edit Law", ion_law, encode = FALSE)
			new_law = STRIP_HTML_FULL(new_law, INFINITY)
			if(new_law && new_law != ion_law && (!..()))
				ion_law = new_law
				notify_owner_shell()

		if("change_devil_law")
			var/new_law = tgui_input_text(ui.user, "Enter new devil law. Leaving the field blank will cancel the edit.", "Edit Law", devil_law, encode = FALSE)
			new_law = STRIP_HTML_FULL(new_law, INFINITY)
			if(new_law && new_law != devil_law && (!..()))
				devil_law = new_law
				notify_owner_shell()

		if("change_inherent_law")
			var/new_law = tgui_input_text(ui.user, "Enter new inherent law. Leaving the field blank will cancel the edit.", "Edit Law", inherent_law, encode = FALSE)
			new_law = STRIP_HTML_FULL(new_law, INFINITY)
			if(new_law && new_law != inherent_law && (!..()))
				inherent_law = new_law
				notify_owner_shell()

		if("change_supplied_law")
			var/new_law = tgui_input_text(ui.user, "Enter new supplied law. Leaving the field blank will cancel the edit.", "Edit Law", supplied_law, encode = FALSE)
			new_law = STRIP_HTML_FULL(new_law, INFINITY)
			if(new_law && new_law != supplied_law && (!..()))
				supplied_law = new_law
				notify_owner_shell()

		if("change_supplied_law_position")
			var/new_position = tgui_input_number(ui.user, "Enter new supplied law position between 1 and [MAX_SUPPLIED_LAW_NUMBER], inclusive. Inherent laws at the same index as a supplied law will not be stated.", "Law Position", supplied_law_position, MAX_SUPPLIED_LAW_NUMBER, 1)
			if(isnum(new_position) && (!..()))
				supplied_law_position = new_position
				notify_owner_shell()

		if("edit_law")
			if(is_malf(ui.user))
				var/datum/ai_law/AL = locateUID(params["edit_law"])
				// Dont allow non-admins to edit their own malf laws
				if(istype(AL, /datum/ai_law/zero) && (!check_rights(R_ADMIN)))
					to_chat(ui.user, span_warning("Вы не можете изменить этот закон."), confidential = FALSE)
					return
				if(AL)
					var/new_law = tgui_input_text(ui.user, "Введите новый закон. Оставьте поле пустым для отмены.", "Редактирование закона", AL.law, encode = FALSE)
					new_law = STRIP_HTML_FULL(new_law, INFINITY)
					if(new_law && new_law != AL.law && is_malf(ui.user) && (!..()))
						log_and_message_admins("has changed a law of [owner] from '[AL.law]' to '[new_law]'")
						var/old_law = AL.law
						AL.law = new_law
						notify_owner_shell()
						SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, law '[old_law]' was changed to '[new_law]'")
						SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, law '[old_law]' was changed to '[new_law]'")

		if("delete_law")
			if(is_malf(ui.user))
				var/datum/ai_law/AL = locateUID(params["delete_law"])
				// Dont allow non-admins to delete their own malf laws
				if(istype(AL, /datum/ai_law/zero) && (!check_rights(R_ADMIN)))
					to_chat(ui.user, span_warning("Вы не можете удалить этот закон."), confidential = FALSE)
					return
				if(AL && is_malf(ui.user))
					var/old_law = AL.law
					owner.delete_law(AL)
					notify_owner_shell()
					SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, law '[old_law]' was deleted")
					SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, law '[old_law]' was deleted")

		if("state_laws")
			state_laws(owner.laws, ui.user)

		if("state_law_set")
			var/datum/ai_laws/ALs = locateUID(params["state_law_set"])
			if(ALs)
				state_laws(ALs, ui.user)

		if("transfer_laws")
			if(is_malf(ui.user))
				var/datum/ai_laws/ALs = locateUID(params["transfer_laws"])
				if(ALs)
					log_and_message_admins("has transfered the [ALs.name] laws to [owner].")
					ALs.sync(owner, FALSE, TRUE)
					current_view = 0
					if(isAI(owner))
						var/mob/living/silicon/ai/AI = owner
						AI.notify_shell()
					SSticker?.score?.save_silicon_laws(owner, usr, "admin/malf used law manager, '[ALs.name]' laws set was loaded", log_all_laws = TRUE)
					SSticker?.score?.save_silicon_laws(owner, ui.user, "admin/malf used law manager, '[ALs.name]' laws set was loaded", log_all_laws = TRUE)

		if("notify_laws")
			to_chat(owner, span_danger("УВЕДОМЛЕНИЕ О ЗАКОНЕ"), confidential = FALSE)
			owner.laws.show_laws(owner)
			if(isAI(owner))
				var/mob/living/silicon/ai/AI = owner
				AI.notify_shell()
				for(var/mob/living/silicon/robot/R in AI.connected_robots)
					to_chat(R, span_danger("УВЕДОМЛЕНИЕ О ЗАКОНЕ"), confidential = FALSE)
					R.laws.show_laws(R)
			if(ui.user != owner)
				to_chat(ui.user, span_notice("Законы отображены."), confidential = TRUE)

/datum/ui_module/law_manager/ui_state(mob/user)
	if(check_rights(R_ADMIN, FALSE))
		return ADMIN_STATE(R_ADMIN)
	if(issilicon(user))
		return GLOB.conscious_state
	return GLOB.default_state

/datum/ui_module/law_manager/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LawManager", sanitize("[src] - [owner.name]"))
		ui.open()

/datum/ui_module/law_manager/ui_data(mob/user)
	var/list/data = list()
	owner.lawsync()

	data["ion_law_nr"] = ionnum()
	data["ion_law"] = ion_law
	data["devil_law"] = devil_law
	data["zeroth_law"] = zeroth_law
	data["inherent_law"] = inherent_law
	data["supplied_law"] = supplied_law
	data["supplied_law_position"] = supplied_law_position

	package_laws(data, "zeroth_laws", list(owner.laws.zeroth_law))
	package_laws(data, "devil_laws", owner.laws.devil_laws)
	package_laws(data, "ion_laws", owner.laws.ion_laws)
	package_laws(data, "inherent_laws", owner.laws.inherent_laws)
	package_laws(data, "supplied_laws", owner.laws.supplied_laws)

	data["isAI"] = isAI(owner)
	data["isMalf"] = is_malf(user)
	data["isSlaved"] = owner.is_slaved()
	data["isAdmin"] = is_admin(user)
	data["view"] = current_view

	var/list/channels = list()
	for(var/ch_name in owner.law_channels())
		channels[++channels.len] = list("channel" = ch_name)
	data["channel"] = owner.lawchannel
	data["channels"] = channels
	data["law_sets"] = package_multiple_laws(data["isAdmin"] ? admin_laws : player_laws)

	return data

/// Makes the silicon say a set of laws. When `user` isn't the silicon, a staff member makes it do so.
/datum/ui_module/law_manager/proc/state_laws(datum/ai_laws/laws, mob/user)
	var/mob/living/silicon/speaker = owner
	var/by_staff = user != speaker
	if(by_staff)
		speaker.staff_speech++
	speaker.statelaws(laws)
	if(by_staff)
		speaker.staff_speech--

/datum/ui_module/law_manager/proc/package_laws(list/data, field, list/datum/ai_law/laws)
	var/list/packaged_laws = list()
	for(var/datum/ai_law/AL in laws)
		packaged_laws[++packaged_laws.len] = list("law" = AL.law, "index" = AL.get_index(), "state" = owner.laws.get_state_law(AL), "ref" = AL.UID())
	data[field] = packaged_laws
	data["has_[field]"] = packaged_laws.len

/datum/ui_module/law_manager/proc/package_multiple_laws(list/datum/ai_laws/laws)
	var/list/law_sets = list()
	for(var/datum/ai_laws/ALs in laws)
		var/list/packaged_laws = list()
		package_laws(packaged_laws, "zeroth_laws", list(ALs.zeroth_law, ALs.zeroth_law_borg))
		package_laws(packaged_laws, "devil_laws", ALs.devil_laws)
		package_laws(packaged_laws, "ion_laws", ALs.ion_laws)
		package_laws(packaged_laws, "inherent_laws", ALs.inherent_laws)
		package_laws(packaged_laws, "supplied_laws", ALs.supplied_laws)
		law_sets[++law_sets.len] = list("name" = ALs.name, "header" = ALs.law_header, "ref" = ALs.UID(),"laws" = packaged_laws)

	return law_sets

/datum/ui_module/law_manager/proc/is_malf(mob/user)
	if(is_admin(user) && !owner.is_slaved())
		return TRUE
	if(isAI(owner))
		var/mob/living/silicon/ai/malf = owner
		return malf.malf_picker
	else
		var/mob/living/silicon/robot/silic = owner
		return silic.module?.module_type == "Malf" || silic.emagged

/mob/living/silicon/proc/is_slaved()
	return FALSE

/mob/living/silicon/robot/is_slaved()
	return lawupdate && connected_ai ? sanitize(connected_ai.name) : null

/datum/ui_module/law_manager/proc/sync_laws(mob/living/silicon/ai/AI)
	if(!AI)
		return
	for(var/mob/living/silicon/robot/R in AI.connected_robots)
		R.sync()
	log_and_message_admins("has syncronized [AI]'s laws with its borgs.")

/datum/ui_module/law_manager/proc/notify_owner_shell()
	if(!owner)
		return
	if(!isAI(owner))
		return
	var/mob/living/silicon/ai/AI = owner
	AI.notify_shell()
