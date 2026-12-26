/// A freezer or heater stops while its area has no power and goes on by itself when the power is back; its icon follows. A broken one stops too.
/datum/unit_test/room_test/thermomachine_power

/datum/unit_test/room_test/thermomachine_power/Destroy()
	set_area_power(TRUE)
	return ..()

/datum/unit_test/room_test/thermomachine_power/Run()
	check_machine(/obj/machinery/atmospherics/unary/thermomachine/freezer, T0C)
	check_machine(/obj/machinery/atmospherics/unary/thermomachine/heater, T0C + 100)

/// Checks that a machine of this type works and shows it only while it has power, and not when broken. `target` is the temperature it works towards, in kelvin.
/datum/unit_test/room_test/thermomachine_power/proc/check_machine(machine_type, target)
	var/obj/machinery/atmospherics/unary/thermomachine/machine = allocate(machine_type)
	machine.on = TRUE
	machine.update_icon()
	machine.target_temperature = target
	machine.air_contents.set_gas(/datum/gas/nitrogen, 100)

	set_area_power(TRUE)
	if(!works(machine))
		TEST_FAIL("[machine_type] with power left its gas at [T20C] K")
	if(machine.icon_state != "thermo_1")
		TEST_FAIL("[machine_type] with power shows [machine.icon_state]")

	set_area_power(FALSE)
	if(works(machine))
		TEST_FAIL("[machine_type] without power took its gas from [T20C] to [machine.air_contents.temperature()] K")
	if(machine.icon_state != "thermo_base")
		TEST_FAIL("[machine_type] without power shows [machine.icon_state]")

	set_area_power(TRUE)
	if(!works(machine))
		TEST_FAIL("[machine_type] didn't go on when the power came back")
	if(machine.icon_state != "thermo_1")
		TEST_FAIL("[machine_type] with its power back shows [machine.icon_state]")

	machine.stat |= BROKEN
	if(works(machine))
		TEST_FAIL("[machine_type] works while broken")

/// TRUE when one pass changes the temperature of the machine's gas
/datum/unit_test/room_test/thermomachine_power/proc/works(obj/machinery/atmospherics/unary/thermomachine/machine)
	machine.air_contents.set_temperature(T20C)
	machine.process_atmos(1)
	return abs(machine.air_contents.temperature() - T20C) > 1

/// Turns the power of the test room, which needs none by default, off or back on
/datum/unit_test/room_test/thermomachine_power/proc/set_area_power(powered)
	var/area/room = get_area(run_loc_floor_bottom_left)
	room.requires_power = !powered
	room.always_unpowered = !powered
	room.power_change()
