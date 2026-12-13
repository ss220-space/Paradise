/datum/computer_file/program/status
	filename = "statusdisplay"
	filedesc = "Станционные табло"
	program_icon = "signal"
	program_open_overlay = "generic"
	extended_desc = "Управление станционными табло через NTNet."
	tgui_id = "NtosStatus"
	program_flags = PROGRAM_REQUIRES_NTNET
	/// Lines prepared for the next broadcast.
	var/upper_text = ""
	var/lower_text = ""

/datum/computer_file/program/status/can_store_file(obj/item/modular_computer/potential_host)
	return istype(potential_host, /obj/item/modular_computer/pda/crew/heads)

/datum/computer_file/program/status/ui_data(mob/user)
	return list("records" = list("message1" = upper_text, "message2" = lower_text))

/datum/computer_file/program/status/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action != "Status")
		return FALSE
	switch(params["statdisp"])
		if("blank")
			post_status(STATUS_DISPLAY_BLANK)
		if("shuttle")
			post_status(STATUS_DISPLAY_TRANSFER_SHUTTLE_TIME)
		if("message")
			post_status(STATUS_DISPLAY_MESSAGE, upper_text, lower_text)
		if("alert")
			if(!(params["alert"] in list("redalert", "default", "lockdown", "biohazard")))
				return FALSE
			post_status(STATUS_DISPLAY_ALERT, params["alert"])
		if("setmsg1", "setmsg2")
			var/first_line = params["statdisp"] == "setmsg1"
			var/message = tgui_input_text(ui.user, first_line ? "Первая строка" : "Вторая строка", "Табло", first_line ? upper_text : lower_text)
			if(isnull(message) || QDELETED(src) || QDELETED(computer) || QDELETED(ui) || computer.active_program != src)
				return FALSE
			if(!computer.enabled || !computer.screen_on || !computer.get_ntnet_status() || computer.ui_status(ui.user, state) != UI_INTERACTIVE || !can_run(ui.user))
				return FALSE
			if(first_line)
				upper_text = message
			else
				lower_text = message
		else
			return FALSE
	return TRUE
