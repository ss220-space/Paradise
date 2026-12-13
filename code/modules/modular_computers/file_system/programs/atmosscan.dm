/datum/computer_file/program/atmosscan
	filename = "atmosscan"
	filedesc = "Газоанализатор"
	downloader_category = PROGRAM_CATEGORY_ENGINEERING
	program_open_overlay = "air"
	extended_desc = "Показывает состав воздуха вокруг устройства."
	size = 4
	tgui_id = "NtosGasAnalyzer"
	program_icon = "thermometer-half"
	/// Whether the analyzer follows the device or holds its last reading.
	var/auto_updating = TRUE
	/// Last sample for the frozen view.
	var/list/last_gasmix_data

/datum/computer_file/program/atmosscan/ui_static_data(mob/user)
	return return_atmos_handbooks()

/datum/computer_file/program/atmosscan/ui_data(mob/user)
	var/list/data = list()
	var/turf/turf = get_turf(computer)
	if(auto_updating || !last_gasmix_data)
		var/datum/gas_mixture/air = turf?.get_air()
		last_gasmix_data = air ? list(gas_mixture_parser(air, "Окружение")) : list()
	data["gasmixes"] = last_gasmix_data
	data["autoUpdating"] = auto_updating
	return data

/datum/computer_file/program/atmosscan/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action == "autoscantoggle")
		auto_updating = !auto_updating
		return TRUE
	return FALSE
