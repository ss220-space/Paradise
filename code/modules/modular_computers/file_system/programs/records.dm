/datum/computer_file/program/records
	filename = "ntrecords"
	filedesc = "Записи экипажа"
	extended_desc = "Просмотр записей экипажа по профильной ID-карте."
	downloader_category = PROGRAM_CATEGORY_SECURITY
	program_icon = "clipboard"
	program_open_overlay = "crew"
	tgui_id = "NtosRecords"
	size = 4
	can_run_on_flags = PROGRAM_PDA | PROGRAM_LAPTOP
	program_flags = NONE


	/// Local data core collection available to the application.
	var/mode
	/// UID of the selected general record, resolved on every refresh.
	var/selected_uid

/datum/computer_file/program/records/medical
	filedesc = "Медицинские записи"
	filename = "medrecords"
	program_icon = "book-medical"
	download_access = list(ACCESS_MEDICAL)
	run_access = list(ACCESS_MEDICAL)
	program_flags = PROGRAM_ON_NTNET_STORE
	mode = "medical"

/datum/computer_file/program/records/security
	filedesc = "Записи СБ"
	filename = "secrecords"
	download_access = list(ACCESS_SECURITY)
	run_access = list(ACCESS_SECURITY)
	program_flags = PROGRAM_ON_NTNET_STORE
	mode = "security"

/datum/computer_file/program/records/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!can_run(ui.user))
		return FALSE
	switch(action)
		if("Back")
			selected_uid = null
			return TRUE
		if("Records")
			if(!istext(params["target"]))
				return FALSE
			var/datum/data/record/record = locateUID(params["target"])
			if(!istype(record) || !(record in GLOB.data_core.general))
				return FALSE
			selected_uid = record.UID()
			return TRUE
	return FALSE

/datum/computer_file/program/records/ui_data(mob/user)
	var/list/data = list("recordType" = mode, "recordsList" = list())
	if(!can_run(user))
		return data
	var/datum/data/record/general = selected_uid ? locateUID(selected_uid) : null
	if(!general || !(general in GLOB.data_core.general))
		for(var/datum/data/record/record in GLOB.data_core.general)
			data["recordsList"] += list(list("Name" = record.fields["name"], "uid" = record.UID()))
		return data
	var/list/records = list("general" = general.fields)
	var/list/department = mode == "medical" ? GLOB.data_core.medical : GLOB.data_core.security
	for(var/datum/data/record/record in department)
		if(record.fields["id"] && record.fields["id"] == general.fields["id"])
			records[mode] = record.fields
			break
	data["records"] = records
	return data
