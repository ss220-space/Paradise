/datum/computer_file/program/crew_manifest
	filename = "plexagoncrew"
	filedesc = "Экипаж"
	program_open_overlay = "id"
	extended_desc = "Список членов экипажа станции."
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	size = 0
	tgui_id = "NtosCrewManifest"
	program_icon = "clipboard-list"

/datum/computer_file/program/crew_manifest/ui_static_data(mob/user)
	GLOB.data_core.get_manifest_json()
	return list("manifest" = GLOB.PDA_Manifest)
