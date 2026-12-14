/datum/computer_file/program/themeify
	filename = "themeify"
	filedesc = "Оформление"
	extended_desc = "Настройка оформления NTOS."
	program_open_overlay = "generic"
	undeletable = TRUE
	size = 0
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_HEADER
	tgui_id = "NtosThemeConfigure"
	program_icon = "paint-roller"
	/// Themes supplied by the local TGUI bundle.
	var/static/list/themes = list("NTOS" = PDA_THEME_NTOS, "Тёмная" = "ntos_darkmode", "Светлая" = "ntos_lightmode", "Синтвейв" = "ntos_synth", "Кошки" = "ntos_cat")

	/// Additional selectable themes from the legacy PDA.
	var/static/list/pda_themes = list(
		"NT Classic" = "nanotrasen",
		"RoboBlue" = "ntos_roboblue",
		"RoboQuest" = "ntos_roboquest",
		"Spooky" = "ntos_spooky",
		"Terminal" = "ntos_terminal",
		"Abductor" = "abductor",
		"Admin" = "admin",
		"Cargo" = "cargo",
		"Changeling" = "changeling",
		"Clockwork" = "clockwork",
		"Hacker" = "hackerman",
		"Honker" = "honker",
		"Infernal" = "infernal",
		"Malfunction" = "malfunction",
		"Safe" = "safe",
		"Spider Clan" = "spider_clan",
	)

/// Returns the selectable themes for the host device.
/datum/computer_file/program/themeify/proc/available_themes()
	if(istype(computer, /obj/item/modular_computer/pda))
		return themes + pda_themes
	return themes

/datum/computer_file/program/themeify/ui_data(mob/user)
	var/list/data = list("themes" = list())
	for(var/theme_key, theme_ref in available_themes())
		data["themes"] += list(list("theme_name" = theme_key, "theme_ref" = theme_ref))
	return data

/datum/computer_file/program/themeify/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("PRG_change_theme")
			var/selected_theme = params["selected_theme"]
			var/list/options = available_themes()
			if(!istext(selected_theme) || !options[selected_theme])
				return FALSE
			computer.device_theme = options[selected_theme]
			return TRUE
