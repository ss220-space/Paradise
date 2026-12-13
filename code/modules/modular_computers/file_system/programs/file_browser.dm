/datum/computer_file/program/filemanager
	filename = "filemanager"
	filedesc = "Файловый менеджер"
	extended_desc = "Управление файлами на устройстве и съёмном диске."
	program_open_overlay = "generic"
	size = 8
	program_flags = NONE
	undeletable = TRUE
	tgui_id = "NtosFileManager"
	program_icon = "folder"

	var/open_file
	var/error

/datum/computer_file/program/filemanager/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!istext(params["name"]))
		return FALSE
	switch(action)
		if("PRG_deletefile")
			var/datum/computer_file/file = computer.find_file_by_name(params["name"])
			if(!file || file.undeletable)
				return
			computer.remove_file(file)
			return TRUE
		if("PRG_usbdeletefile")
			if(!computer.inserted_disk)
				return
			var/datum/computer_file/file = computer.find_file_by_name(params["name"], computer.inserted_disk)
			if(!file || file.undeletable)
				return
			computer.inserted_disk.remove_file(file)
			return TRUE
		if("PRG_renamefile")
			var/datum/computer_file/file = computer.find_file_by_name(params["name"])
			if(!file || file.undeletable || !istext(params["new_name"]))
				return
			var/newname = trim(params["new_name"])
			if(!length(newname) || length_char(newname) > MAX_NAME_LEN || sanitize_filename(newname) != newname || computer.find_file_by_name(newname, file.disk_host))
				return
			file.filename = newname
			return TRUE
		if("PRG_usbrenamefile")
			if(!computer.inserted_disk)
				return
			var/datum/computer_file/file = computer.find_file_by_name(params["name"], computer.inserted_disk)
			if(!file || file.undeletable || !istext(params["new_name"]))
				return
			var/newname = trim(params["new_name"])
			if(!length(newname) || length_char(newname) > MAX_NAME_LEN || sanitize_filename(newname) != newname || computer.find_file_by_name(newname, file.disk_host))
				return
			file.filename = newname
			return TRUE
		if("PRG_copytousb")
			if(!computer.inserted_disk)
				return
			var/datum/computer_file/F = computer.find_file_by_name(params["name"])
			if(!F || F.undeletable)
				return
			if(computer.find_file_by_name(params["name"], computer.inserted_disk))
				return
			var/datum/computer_file/C = F.clone(FALSE)
			if(!computer.inserted_disk.add_file(C))
				qdel(C)
				return FALSE
			return TRUE
		if("PRG_copyfromusb")
			if(!computer.inserted_disk)
				return
			var/datum/computer_file/F = computer.find_file_by_name(params["name"], computer.inserted_disk)
			if(!F || !istype(F) || F.undeletable)
				return
			if(!computer.can_store_file(F))
				return FALSE
			var/datum/computer_file/C = F.clone(FALSE)
			if(!computer.store_file(C, ui.user))
				qdel(C)
				return FALSE
			return TRUE
		if("PRG_togglesilence")
			var/datum/computer_file/program/binary = computer.find_file_by_name(params["name"])
			if(!binary || !istype(binary))
				return
			binary.alert_silenced = !binary.alert_silenced
			return TRUE

/datum/computer_file/program/filemanager/ui_data(mob/user)
	var/list/data = list()
	if(error)
		data["error"] = error
	if(!computer)
		data["error"] = "Нет доступа к хранилищу."
	else
		var/list/files = list()
		for(var/datum/computer_file/F as anything in computer.stored_files)
			var/noisy = FALSE
			var/silenced = FALSE
			var/datum/computer_file/program/binary = F
			if(istype(binary))
				noisy = binary.alert_able
				silenced = binary.alert_silenced

			files += list(list(
				"name" = F.filename,
				"type" = F.filetype,
				"size" = F.size,
				"undeletable" = F.undeletable,
				"alert_able" = noisy,
				"alert_silenced" = silenced,
			))
		data["files"] = files
		if(computer.inserted_disk)
			data["usbconnected"] = TRUE
			var/list/usbfiles = list()
			for(var/datum/computer_file/F as anything in computer.inserted_disk.stored_files)

				usbfiles += list(list(
					"name" = F.filename,
					"type" = F.filetype,
					"size" = F.size,
					"undeletable" = F.undeletable,
				))
			data["usbfiles"] = usbfiles

	return data
