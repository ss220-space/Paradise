/obj/machinery/modular_computer
	name = "модульная консоль"
	anchored = TRUE
	density = TRUE
	icon = 'icons/obj/machines/modular_console.dmi'
	icon_state = "console"
	var/hardware_flag = PROGRAM_CONSOLE
	/// Amount of programs that can be ran at once
	var/max_idle_programs = 4
	var/base_active_power_usage = 500
	///Power usage when the computer is idle and screen is off (currently only applies to laptops)
	var/base_idle_power_usage = 100

	///CPU that handles most logic while this type only handles power and other specific things.
	var/obj/item/modular_computer/processor/cpu

/obj/machinery/modular_computer/Initialize(mapload)
	. = ..()
	cpu = new(src)
	cpu.screen_on = TRUE

/obj/machinery/modular_computer/Destroy()
	QDEL_NULL(cpu)
	return ..()

/obj/machinery/modular_computer/attack_hand(mob/user)
	if(..() || !cpu)
		return
	cpu.attack_self(user)

/obj/machinery/modular_computer/attackby(obj/item/item, mob/user, params)
	if(cpu && (is_id_card(item) || istype(item, /obj/item/disk/computer)))
		return cpu.attackby(item, user, params)
	return ..()

/obj/item/modular_computer/processor
	name = "процессор модульной консоли"
	hardware_flag = PROGRAM_CONSOLE
	internal_cell = null
	starting_programs = list(/datum/computer_file/program/notepad, /datum/computer_file/program/power_monitor)

/obj/item/modular_computer/processor/Initialize(mapload)
	if(!istype(loc, /obj/machinery/modular_computer))
		..()
		return INITIALIZE_HINT_QDEL
	var/obj/machinery/modular_computer/machinery_computer = loc
	physical = machinery_computer
	hardware_flag = machinery_computer.hardware_flag
	max_idle_programs = machinery_computer.max_idle_programs
	base_active_power_usage = machinery_computer.base_active_power_usage
	base_idle_power_usage = machinery_computer.base_idle_power_usage
	return ..()

/obj/item/modular_computer/processor/use_energy(amount = 0, check_programs = TRUE)
	var/obj/machinery/machine_holder = physical
	if(machine_holder?.is_operational() && machine_holder.powered())
		machine_holder.use_power(amount)
		return TRUE
	return FALSE
