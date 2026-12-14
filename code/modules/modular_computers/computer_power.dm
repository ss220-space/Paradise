/// Draws power from the internal cell or the console power grid.
/obj/item/modular_computer/proc/use_energy(amount = 0, check_programs = TRUE)
	if(check_power_override(amount))
		return TRUE
	if(!internal_cell)
		return FALSE
	if(!amount || (internal_cell.use(amount) && internal_cell.charge > 0))
		return TRUE
	if(!check_programs)
		return FALSE

	power_failure()
	return FALSE

/obj/item/modular_computer/proc/give_power(amount)
	if(internal_cell)
		return internal_cell.give(amount)
	return 0

///Shuts down the computer from powerloss.
/obj/item/modular_computer/proc/power_failure()
	if(!enabled)
		return
	if(active_program)
		active_program.event_powerfailure()
	for(var/datum/computer_file/program/programs as anything in idle_threads)
		programs.event_powerfailure()
	shutdown_computer()

///Takes the charge necessary from the Computer, shutting it off if it's unable to provide it.
///Charge depends on whether the PC is on, and what programs are running/idle on it.
/obj/item/modular_computer/proc/handle_power(seconds_per_tick)
	var/power_usage = screen_on ? base_active_power_usage : base_idle_power_usage
	if(light_on)
		power_usage += flashlight_power_usage
	if(active_program)
		power_usage += active_program.power_cell_use
	for(var/datum/computer_file/program/open_programs as anything in idle_threads)
		if(!open_programs.power_cell_use)
			continue
		power_usage += (open_programs.power_cell_use / 2)

	if(use_energy(power_usage * seconds_per_tick))
		return TRUE
	power_failure()
	return FALSE

///Returns TRUE if the PC should not be using any power, FALSE otherwise.
/obj/item/modular_computer/proc/check_power_override(amount)
	return FALSE
