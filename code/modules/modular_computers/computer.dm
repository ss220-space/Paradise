// Adapted from tgstation 76d15a300c1, code/modules/modular_computers (AGPL-3.0).
/obj/item/modular_computer
	name = "модульный компьютер"
	desc = "Переносной компьютер под управлением NTOS."
	icon = 'icons/obj/devices/modular_laptop.dmi'
	icon_state = "laptop"
	/// Host for interaction and power, either this device or a console.
	var/obj/physical
	/// Whether the installed software may use the alternative repository.
	var/emagged = FALSE
	///The ID currently stored in the computer.
	var/obj/item/card/id/stored_id
	/// Changes even when the same ID is removed and reinserted between UI updates.
	var/id_slot_revision = 0
	///The disk in this PDA. If set, this will be inserted on Initialize.
	var/obj/item/disk/computer/inserted_disk
	///The power cell the computer uses to run on.
	var/obj/item/stock_parts/cell/internal_cell = /obj/item/stock_parts/cell
	///The amount of storage space the computer starts with.
	var/max_capacity = 128
	///The amount of storage space we've got filled
	var/used_capacity = 0
	///List of stored files on this drive. Use `store_file` and `remove_file` instead of modifying directly!
	var/list/datum/computer_file/stored_files = list()

	///Non-static list of programs the computer should receive on Initialize.
	var/list/datum/computer_file/starting_programs = list(/datum/computer_file/program/notepad)
	///Static list of default programs that come with ALL computers, here so computers don't have to repeat this.
	var/static/list/datum/computer_file/default_programs = list(
		/datum/computer_file/program/themeify,
		/datum/computer_file/program/ntnetdownload,
		/datum/computer_file/program/filemanager,
	)

	///The program currently active on the tablet.
	var/datum/computer_file/program/active_program
	///Idle programs on background. They still receive process calls but can't be interacted with.
	var/list/datum/computer_file/program/idle_threads = list()
	/// Amount of programs that can be ran at once
	var/max_idle_programs = 2

	///Flag of the type of device the modular computer is, deciding what types of apps it can run.
	var/hardware_flag = PROGRAM_LAPTOP
//	Options: PROGRAM_ALL | PROGRAM_CONSOLE | PROGRAM_LAPTOP | PROGRAM_PDA

	///The theme, used for the main menu and file browser apps.
	var/device_theme = PDA_THEME_NTOS

	///Bool on whether the computer is currently active or not.
	var/enabled = FALSE
	///If the screen is open, only used by laptops.
	var/screen_on = TRUE

	///Power usage when the computer is open (screen is active) and can be interacted with.
	var/base_active_power_usage = 2 WATTS
	///Power usage when the computer is idle and screen is off.
	var/base_idle_power_usage = 1 WATTS
	/// Additional draw while lit. Zero for devices without a flashlight.
	var/flashlight_power_usage = 0
	///The full name of the stored ID card's identity. These vars should probably be on the PDA.
	var/saved_identification
	///The job title of the stored ID card
	var/saved_job
	///Whether the PDA can still use NTNet while out of NTNet's reach.
	var/long_ranged = FALSE

/obj/item/modular_computer/Initialize(mapload)
	. = ..()
	if(!physical)
		physical = src
	if(internal_cell)
		internal_cell = new internal_cell(src)
	install_default_programs()

/obj/item/modular_computer/proc/install_default_programs()
	SHOULD_CALL_PARENT(FALSE)
	for(var/programs in default_programs + starting_programs)
		var/datum/computer_file/program_type = new programs
		if(!store_file(program_type))
			qdel(program_type)

/obj/item/modular_computer/Destroy()
	shutdown_computer(FALSE)
	var/turf/destination = get_turf(src)
	if(destination)
		if(stored_id)
			stored_id.forceMove(destination)
		if(inserted_disk)
			inserted_disk.forceMove(destination)
	stored_id = null
	inserted_disk = null
	QDEL_LIST(stored_files)
	QDEL_NULL(internal_cell)
	physical = null
	return ..()

/obj/item/modular_computer/get_cell()
	return internal_cell

/obj/item/modular_computer/GetID()
	return stored_id

/obj/item/modular_computer/GetAccess()
	return stored_id?.GetAccess() || list()

/obj/item/modular_computer/attackby(obj/item/item, mob/user, params)
	if(istype(item, /obj/item/disk/computer) && !inserted_disk)
		if(user.drop_transfer_item_to_loc(item, src))
			inserted_disk = item
		return ATTACK_CHAIN_BLOCKED_ALL
	if(is_id_card(item) && !stored_id)
		if(user.drop_transfer_item_to_loc(item, src))
			stored_id = item
			SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_INSERTED_ID, item, user)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/modular_computer/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == stored_id)
		stored_id = null
		id_slot_revision++
		SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_REMOVED_ID)
		if(active_program && !active_program.can_run())
			active_program.kill_program()
	if(gone == inserted_disk)
		inserted_disk = null
	if(gone == internal_cell)
		internal_cell = null
		power_failure()

/obj/item/modular_computer/attack_self(mob/user)
	if(enabled)
		ui_interact(user)
	else
		turn_on(user)

/// Starts the processor if the host can supply power and opens the launcher.
/obj/item/modular_computer/proc/turn_on(mob/user, open_ui = TRUE)
	if(enabled)
		return TRUE
	if(use_energy(base_active_power_usage)) // checks if the PC is powered
		enabled = TRUE
		START_PROCESSING(SSobj, src)
		update_icon()
		if(user && open_ui)
			update_tablet_open_uis(user)
		SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_TURNED_ON, user)
		return TRUE
	if(user)
		balloon_alert(user, "нет питания")
	return FALSE

/obj/item/modular_computer/process(seconds_per_tick)
	if(!enabled)
		return PROCESS_KILL

	var/network_status = get_ntnet_status()
	for(var/datum/computer_file/program/idle_program as anything in idle_threads)
		idle_program.ntnet_status = network_status
		if(!idle_program.can_run())
			idle_program.kill_program()
		else if((idle_program.program_flags & PROGRAM_REQUIRES_NTNET) && !network_status)
			idle_program.event_networkfailure(TRUE)
		else
			idle_program.process_tick(seconds_per_tick)

	if(active_program)
		active_program.ntnet_status = network_status
		if(!active_program.can_run())
			active_program.kill_program()
		else if((active_program.program_flags & PROGRAM_REQUIRES_NTNET) && !network_status)
			active_program.event_networkfailure(FALSE)
		else
			active_program.process_tick(seconds_per_tick)
	handle_power(seconds_per_tick)

/obj/item/modular_computer/proc/get_header_data()
	var/list/data = list()

	data["PC_device_theme"] = device_theme

	if(internal_cell)
		data["PC_lowpower_mode"] = !internal_cell.charge
		switch(internal_cell.percent())
			if(80 to INFINITY)
				data["PC_batteryicon"] = "batt_100.gif"
			if(60 to 80)
				data["PC_batteryicon"] = "batt_80.gif"
			if(40 to 60)
				data["PC_batteryicon"] = "batt_60.gif"
			if(20 to 40)
				data["PC_batteryicon"] = "batt_40.gif"
			if(5 to 20)
				data["PC_batteryicon"] = "batt_20.gif"
			else
				data["PC_batteryicon"] = "batt_5.gif"
		data["PC_batterypercent"] = "[round(internal_cell.percent())]%"
	else
		data["PC_lowpower_mode"] = FALSE
		data["PC_batteryicon"] = null
		data["PC_batterypercent"] = null

	switch(get_ntnet_status())
		if(NTNET_NO_SIGNAL)
			data["PC_ntneticon"] = "sig_none.gif"
		if(NTNET_LOW_SIGNAL)
			data["PC_ntneticon"] = "sig_low.gif"
		if(NTNET_GOOD_SIGNAL)
			data["PC_ntneticon"] = "sig_high.gif"
		if(NTNET_ETHERNET_SIGNAL)
			data["PC_ntneticon"] = "sig_lan.gif"

	var/list/program_headers = list()
	if(length(idle_threads))
		for(var/datum/computer_file/program/idle_programs as anything in idle_threads)
			if(!idle_programs.ui_header)
				continue
			program_headers.Add(list(list("icon" = idle_programs.ui_header)))

	data["PC_programheaders"] = program_headers

	data["PC_stationtime"] = round_timestamp()
	data["PC_stationdate"] = "[time2text(world.realtime, "DDD, Month DD", NO_TIMEZONE)], [CURRENT_STATION_YEAR]"
	data["PC_showexitprogram"] = !!active_program // Hides "Exit Program" button on mainscreen

	return data

/// Starts or resumes an installed program after validating ownership, access and connectivity.
/obj/item/modular_computer/proc/open_program(mob/user, datum/computer_file/program/program, open_ui = TRUE)
	if(!enabled || !istype(program) || QDELETED(program) || program.computer != src || !(program in stored_files))
		return FALSE
	if(!program.can_run(user, TRUE))
		return FALSE
	if((program.program_flags & PROGRAM_REQUIRES_NTNET) && !get_ntnet_status())
		if(user)
			balloon_alert(user, "нет соединения с NTNet")
		return FALSE
	if(active_program == program)
		return FALSE

	// The program is already running. Resume it.
	if(program in idle_threads)
		active_program?.background_program()
		active_program = program
		program.alert_pending = FALSE
		idle_threads.Remove(program)
		program.on_made_active_program(user)
		if(open_ui)
			INVOKE_ASYNC(src, PROC_REF(update_tablet_open_uis), user)
		update_icon()
		return TRUE

	if(!program.is_supported_by_hardware(hardware_flag, loud = TRUE, user = user))
		return FALSE
	if(istype(program, /datum/computer_file/program/pda_utility))
		var/datum/computer_file/program/pda_utility/utility = program
		return utility.activate(user)
	program.ntnet_status = get_ntnet_status()
	if(!program.on_start(user))
		return FALSE

	active_program?.background_program()

	active_program = program
	program.alert_pending = FALSE
	program.on_made_active_program(user)
	if(open_ui)
		INVOKE_ASYNC(src, PROC_REF(update_tablet_open_uis), user)
	update_icon()
	return TRUE

// Returns 0 for No Signal, 1 for Low Signal and 2 for Good Signal. 3 is for wired connection (always-on)
/obj/item/modular_computer/proc/get_ntnet_status()
	// computers are connected through ethernet
	if(hardware_flag & PROGRAM_CONSOLE)
		return NTNET_ETHERNET_SIGNAL

	// NTNet is down and we are not connected via wired connection. No signal.
	if(!find_functional_ntnet_relay())
		return NTNET_NO_SIGNAL

	var/turf/current_turf = get_turf(src)
	if(!current_turf || !istype(current_turf))
		return NTNET_NO_SIGNAL
	if(is_station_level(current_turf.z))
		if(hardware_flag & PROGRAM_LAPTOP) //laptops can connect to ethernet but they have to be on station for that
			return NTNET_ETHERNET_SIGNAL
		return NTNET_GOOD_SIGNAL
	else if(is_mining_level(current_turf.z))
		return NTNET_LOW_SIGNAL
	else if(long_ranged)
		return NTNET_LOW_SIGNAL
	return NTNET_NO_SIGNAL

/obj/item/modular_computer/proc/add_log(text)
	if(!get_ntnet_status())
		return FALSE

	return SSmodular_computers.add_log("[src]: [text]")

/obj/item/modular_computer/proc/close_all_programs()
	active_program?.kill_program()
	for(var/datum/computer_file/program/idle as anything in idle_threads)
		idle.kill_program()

/// Ends foreground and background programs before closing viewer windows.
/obj/item/modular_computer/proc/shutdown_computer(loud = TRUE)
	enabled = FALSE
	STOP_PROCESSING(SSobj, src)
	close_all_programs()
	SStgui.close_uis(src)
	if(!QDELETED(src))
		update_icon()
	SEND_SIGNAL(src, COMSIG_MODULAR_COMPUTER_SHUT_DOWN, loud)

///Imprints name and job into the modular computer, and calls back to necessary functions.
///Acts as a replacement to directly setting the imprints fields. All fields are optional, the proc will try to fill in missing gaps.
/obj/item/modular_computer/proc/imprint_id(name = null, job_name = null)
	saved_identification = name || stored_id?.registered_name || saved_identification
	saved_job = job_name || stored_id?.assignment || saved_job
	SEND_SIGNAL(src, COMSIG_MODULAR_PDA_IMPRINT_UPDATED, saved_identification, saved_job)

/// Returns the internal files, optionally followed by removable files.
/obj/item/modular_computer/proc/get_files(include_disk_files = FALSE)
	if(!include_disk_files || !inserted_disk)
		return stored_files
	return stored_files + inserted_disk.stored_files
