/**
 * update_tablet_open_uis
 *
 * Will search the user to see if they have the tablet open.
 * If they don't, we'll open a new UI depending on the tab the tablet is meant to be on.
 * If they do, we'll update the interface and title, then update all static data and re-send assets.
 *
 * This is best called when you're actually changing the app, as we don't check
 * if we're swapping to the current UI repeatedly.
 * Args:
 * user - The person whose UI we're updating. Only necessary if we're opening the UI for the first time.
 */
/obj/item/modular_computer/proc/update_tablet_open_uis(mob/user)
	if(!enabled)
		return
	if(user)
		var/datum/tgui/active_ui = SStgui.get_open_ui(user, src)
		if(!active_ui)
			if(active_program)
				active_ui = new(user, src, active_program.tgui_id, active_program.filedesc)
				active_program.ui_interact(user, active_ui)
			else
				active_ui = new(user, src, "NtosMain")
			return active_ui.open()

	for(var/datum/tgui/window as anything in open_uis)
		if(active_program)
			window.interface = active_program.tgui_id
			window.title = active_program.filedesc
			active_program.ui_interact(window.user, window)
		else
			window.interface = "NtosMain"
			window.title = name
		window.send_assets()
	update_static_data_for_all_viewers()

/obj/item/modular_computer/ui_state(mob/user)
	if(physical == src)
		return GLOB.inventory_state
	return GLOB.default_state

/obj/item/modular_computer/ui_interact(mob/user, datum/tgui/ui)
	if(active_program && !active_program.can_run(user))
		active_program.kill_program(user)
		return
	if(!enabled || !screen_on)
		ui?.close()
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		update_tablet_open_uis(user)
	else if(active_program?.always_update_ui)
		active_program.ui_interact(user, ui)

/obj/item/modular_computer/ui_assets(mob/user)
	var/list/data = list()
	data += get_asset_datum(/datum/asset/simple/ntos_headers)
	if(active_program)
		data += active_program.ui_assets(user)
	return data

/obj/item/modular_computer/ui_static_data(mob/user)
	var/list/data = list()
	if(active_program)
		data += active_program.ui_static_data(user)
		return data

	data["show_imprint"] = istype(src, /obj/item/modular_computer/pda)
	return data

/obj/item/modular_computer/ui_data(mob/user)
	var/list/data = get_header_data()
	if(active_program)
		data += active_program.ui_data(user)
		return data

	data["login"] = list(
		IDName = saved_identification || "Неизвестно",
		IDJob = saved_job || "Неизвестно",
	)

	data["proposed_login"] = list(
		IDInserted = stored_id ? TRUE : FALSE,
		IDName = stored_id?.registered_name,
		IDJob = stored_id?.assignment,
	)

	data["removable_media"] = list()
	if(inserted_disk)
		data["removable_media"] += "Eject Disk"

	data["programs"] = list()
	for(var/datum/computer_file/program/program in stored_files)
		data["programs"] += list(list(
			"name" = program.filename,
			"desc" = program.filedesc,
			"header_program" = !!(program.program_flags & PROGRAM_HEADER),
			"running" = !!(program in idle_threads),
			"icon" = program.program_icon,
			"alert" = program.alert_pending,
		))

	data["alert_style"] = SSsecurity_level.get_current_level_as_number()
	data["alert_color"] = SSsecurity_level.current_security_level.color
	data["alert_name"] = SSsecurity_level.get_current_level_as_text()

	return data

// Handles user's GUI input
/obj/item/modular_computer/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!enabled || !screen_on || !ui.user || ui_status(ui.user, state) != UI_INTERACTIVE || !islist(params))
		return FALSE
	switch(action)
		if("PC_exit")
			active_program?.kill_program(ui.user)
			return TRUE
		if("PC_shutdown")
			shutdown_computer()
			return TRUE
		if("PC_minimize")
			if(!active_program || (!isnull(internal_cell) && !internal_cell.charge))
				return
			active_program.background_program(ui.user)
			return TRUE

		if("PC_killprogram")
			var/prog = params["name"]
			var/datum/computer_file/program/killed_program = find_file_by_name(prog)

			if(!istype(killed_program))
				return

			killed_program.kill_program(ui.user)
			return TRUE

		if("PC_runprogram")
			open_program(ui.user, find_file_by_name(params["name"]))
			return TRUE

		if("PC_Eject_Disk")
			var/obj/item/media
			switch(params["name"])
				if("ID")
					media = stored_id
				if("Eject Disk")
					media = inserted_disk
			if(!media || media.loc != src)
				return FALSE
			var/turf/destination = get_turf(physical)
			if(!destination)
				return FALSE
			media.forceMove(destination)
			if(physical.Adjacent(ui.user))
				ui.user.put_in_hands(media)
			return TRUE
		if("PC_Imprint_ID")
			if(!stored_id)
				return FALSE
			imprint_id()
			return TRUE

	if(!active_program || !active_program.can_run(ui.user))
		return FALSE
	if((active_program.program_flags & PROGRAM_REQUIRES_NTNET) && !get_ntnet_status())
		return FALSE
	return active_program.ui_act(action, params, ui, state)

/obj/item/modular_computer/ui_host(mob/user)
	if(physical)
		return physical
	return src

/obj/item/modular_computer/ui_close(mob/user)
	. = ..()
	if(active_program)
		active_program.ui_close(user)
