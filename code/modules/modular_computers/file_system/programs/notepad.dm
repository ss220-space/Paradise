/datum/computer_file/program/notepad
	filename = "notepad"
	filedesc = "Блокнот"
	program_open_overlay = "generic"
	extended_desc = "Создание и редактирование текстовых файлов."
	size = 2
	tgui_id = "NtosNotepad"
	program_icon = "book"

	/// Identity of the currently edited file, independent of renames.
	var/opened_file_uid
	/// Whether to resolve the file on removable storage.
	var/opened_file_on_disk = FALSE
	/// Name used when saving the current document.
	var/opened_file_name = "Без названия"
	/// Saved document contents, encoded before storage.
	var/written_note = ""

/datum/computer_file/program/notepad/proc/get_target_disk(opened_on_disk)
	if(opened_on_disk && computer?.inserted_disk)
		return computer.inserted_disk
	return null

/datum/computer_file/program/notepad/proc/find_text_file(uid, opened_on_disk, name)
	var/obj/item/disk/computer/target_disk = get_target_disk(opened_on_disk)
	var/datum/computer_file/data/text/file
	if(!isnull(uid))
		file = computer.find_file_by_uid(uid, target_disk)
	if(isnull(uid) && !file && istext(name) && length(name))
		file = computer.find_file_by_full_name("[name].TXT", target_disk)
	return istype(file) ? file : null

/datum/computer_file/program/notepad/proc/load_text_file(datum/computer_file/data/text/file)
	written_note = file.stored_text
	opened_file_uid = file.uid
	opened_file_on_disk = !!file.disk_host
	opened_file_name = file.filename

/datum/computer_file/program/notepad/proc/save_text_file(mob/user, name, extension, note, uid, opened_on_disk)
	var/obj/item/disk/computer/target_disk = get_target_disk(opened_on_disk)
	if(opened_on_disk && !target_disk)
		return
	var/datum/computer_file/data/text/file = find_text_file(uid, opened_on_disk, name)
	if(!isnull(uid) && !file)
		return
	if(file)
		var/datum/computer_file/data/text/candidate = new
		candidate.stored_text = note
		candidate.calculate_size()
		var/delta = candidate.size - file.size
		qdel(candidate)
		if(target_disk)
			if(target_disk.used_capacity + delta > target_disk.max_capacity)
				return
			target_disk.used_capacity += delta
		else
			if(computer.used_capacity + delta > computer.max_capacity)
				return
			computer.used_capacity += delta
		file.stored_text = note
		file.calculate_size()
		load_text_file(file)
		return

	var/datum/computer_file/data/text/new_file = create_text_file(extension)
	new_file.filename = name
	new_file.stored_text = note
	new_file.calculate_size()
	var/file_stored = target_disk ? target_disk.add_file(new_file) : computer.store_file(new_file, user)
	if(!file_stored)
		to_chat(user, span_warning("Не удалось сохранить файл!"))
		qdel(new_file)
		return

	load_text_file(new_file)

/datum/computer_file/program/notepad/proc/create_text_file(extension)
	if(extension == "LOG")
		return new /datum/computer_file/data/text/logfile()
	return new /datum/computer_file/data/text()

/datum/computer_file/program/notepad/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	for(var/key in list("note", "name"))
		if(!isnull(params[key]) && (!istext(params[key]) || length_char(params[key]) > MAX_MESSAGE_LEN))
			return FALSE
	var/mob/user = ui.user
	switch(action)
		if("NewNote")
			opened_file_uid = null
			opened_file_on_disk = FALSE
			opened_file_name = initial(opened_file_name)
			written_note = ""
			return TRUE
		if("Save")
			if(!istext(params["note"]))
				return FALSE
			save_text_file(user, opened_file_name, null, html_encode(params["note"]), opened_file_uid, opened_file_on_disk)
			return TRUE
		if("SaveAs")
			if(!istext(params["name"]))
				return FALSE
			var/new_name = trim(params["name"])
			var/extension = params["extension"]
			if(extension != "TXT" || !length(new_name) || length_char(new_name) > MAX_NAME_LEN || sanitize_filename(new_name) != new_name)
				return
			if(!istext(params["note"]))
				return FALSE
			save_text_file(user, new_name, extension, html_encode(params["note"]), null, opened_file_on_disk)
			return TRUE
		if("Open")
			if(!istext(params["name"]) || !isnum(params["uid"]) || (params["onDisk"] && !computer.inserted_disk))
				return FALSE
			var/datum/computer_file/data/text/file = find_text_file(params["uid"], params["onDisk"], params["name"])
			if(!file)
				return
			load_text_file(file)
			return TRUE

/datum/computer_file/program/notepad/ui_data(mob/user)
	var/list/data = list()

	data["note"] = html_decode(written_note)
	data["documentName"] = opened_file_name
	data["files"] = list()
	if(computer)
		for(var/datum/computer_file/file in computer.get_files(TRUE))
			if(!istype(file, /datum/computer_file/data/text))
				continue
			data["files"] += list(list(
				"uid" = file.uid,
				"name" = file.filename,
				"filetype" = file.filetype,
				"onDisk" = !!file.disk_host,
				"displayName" = "[file.filename].[file.filetype]",
			))

	return data
