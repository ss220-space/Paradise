/obj/item/modular_computer/laptop
	name = "ноутбук"
	desc = "Складной переносной компьютер."

	icon_state = "laptop-closed"
	max_idle_programs = 3

/obj/item/modular_computer/laptop/update_icon_state()
	icon_state = enabled ? "laptop" : "laptop-closed"
	return ..()
