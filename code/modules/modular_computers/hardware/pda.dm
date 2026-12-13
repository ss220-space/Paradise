/obj/item/modular_computer/pda
	name = "модульный КПК"
	icon = 'icons/obj/pda.dmi'
	icon_state = "pda"
	slot_flags = ITEM_SLOT_ID | ITEM_SLOT_PDA | ITEM_SLOT_BELT
	starting_programs = list(/datum/computer_file/program/notepad, /datum/computer_file/program/crew_manifest)
	max_capacity = 64
	hardware_flag = PROGRAM_PDA
	w_class = WEIGHT_CLASS_SMALL
