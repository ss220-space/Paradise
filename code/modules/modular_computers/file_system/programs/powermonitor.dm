/datum/computer_file/program/power_monitor
	filename = "ampcheck"
	filedesc = "Монитор питания"
	downloader_category = PROGRAM_CATEGORY_ENGINEERING
	program_open_overlay = "power_monitor"
	extended_desc = "Отображает состояние электросети станции."
	download_access = list(ACCESS_ENGINE)
	can_run_on_flags = PROGRAM_CONSOLE | PROGRAM_PDA
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	size = 8
	tgui_id = "NtosPowerMonitor"
	program_icon = "plug"
	/// Digital monitor from the station PDA, private to this program.
	var/datum/ui_module/power_monitor/digital/monitor

/datum/computer_file/program/power_monitor/on_install(datum/computer_file/source, obj/item/modular_computer/computer_installing, mob/user)
	. = ..()
	monitor = new

/datum/computer_file/program/power_monitor/Destroy()
	QDEL_NULL(monitor)
	return ..()

/datum/computer_file/program/power_monitor/ui_data(mob/user)
	return monitor.ui_data(user)

/datum/computer_file/program/power_monitor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action == "selectmonitor")
		var/selection = params["selectmonitor"]
		var/list/available = GLOB.powermonitor_repository.get_data(ui.user.z)
		if(!istext(selection) || !available?[selection])
			return FALSE
		var/obj/machinery/computer/monitor/target = locateUID(selection)
		if(!istype(target) || QDELETED(target) || target.z != ui.user.z)
			return FALSE
	else if(action != "return")
		return FALSE
	return monitor.ui_act(action, params, ui, state)
