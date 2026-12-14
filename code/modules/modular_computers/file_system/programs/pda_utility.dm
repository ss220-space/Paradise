/// Home screen actions run without replacing the foreground program.
/datum/computer_file/program/pda_utility
	filename = null
	tgui_id = "NtosMain"
	can_run_on_flags = PROGRAM_PDA

/// Performs the action for the user and returns whether it succeeded.
/datum/computer_file/program/pda_utility/proc/activate(mob/user)
	return FALSE

/datum/computer_file/program/pda_utility/scanner
	/// Legacy scanner implementation used for adjacent targets.
	var/scanner_type

/datum/computer_file/program/pda_utility/scanner/activate(mob/user)
	var/obj/item/modular_computer/pda/device = computer
	if(!istype(device) || !scanner_type)
		return FALSE
	var/was_active = device.scanner_source == src
	device.clear_scanner()
	if(!was_active)
		device.scanner_source = src
		device.scanmode = new scanner_type
	return TRUE

/datum/computer_file/program/pda_utility/scanner/Destroy()
	var/obj/item/modular_computer/pda/device = computer
	if(istype(device) && device.scanner_source == src)
		device.clear_scanner()
	return ..()
