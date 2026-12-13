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

/datum/computer_file/program/themeify/ui_data(mob/user)
	var/list/data = list("themes" = list())
	for(var/theme_key, theme_ref in themes)
		data["themes"] += list(list("theme_name" = theme_key, "theme_ref" = theme_ref))
	return data

/datum/computer_file/program/themeify/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("PRG_change_theme")
			var/selected_theme = params["selected_theme"]
			if(!istext(selected_theme) || !themes[selected_theme])
				return FALSE
			computer.device_theme = themes[selected_theme]
			return TRUE
