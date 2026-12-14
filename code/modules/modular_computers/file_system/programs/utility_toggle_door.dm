#define SYNDICATE_SHUTTLE_DOOR_ID "smindicate"

/datum/computer_file/program/pda_utility/toggle_door
	filename = "toggle_door"
	filedesc = "Переключатель дверей"
	program_icon = "external-link-alt"
	program_flags = PROGRAM_UNIQUE_COPY
	alert_able = TRUE

/datum/computer_file/program/pda_utility/toggle_door/can_store_file(obj/item/modular_computer/potential_host)
	return istype(potential_host, /obj/item/modular_computer/pda/crew/heads/admin_test) || istype(potential_host, /obj/item/modular_computer/pda/syndicate)

/// Toggles the shuttle doors for user and returns TRUE if at least one door responded.
/datum/computer_file/program/pda_utility/toggle_door/activate(mob/user)
	if(!can_store_file(computer))
		return FALSE

	var/toggled = FALSE
	for(var/obj/machinery/door/poddoor/door in GLOB.airlocks)
		if(door.id_tag != SYNDICATE_SHUTTLE_DOOR_ID)
			continue
		if(door.density ? door.open() : door.close())
			toggled = TRUE

	if(!alert_silenced && !QDELETED(computer))
		playsound(computer, 'sound/machines/terminal_select.ogg', 15, TRUE)
	return toggled

#undef SYNDICATE_SHUTTLE_DOOR_ID
