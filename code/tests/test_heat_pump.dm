/// Gas in the test room's tile and in the pump's pipe side at the start of each check, in moles of nitrogen
#define HEAT_PUMP_TEST_ROOM_MOLES 100
#define HEAT_PUMP_TEST_PIPE_MOLES 1000
/// Share of the heat moved by which the energy balance may be off: temperatures are 32-bit floats
#define HEAT_PUMP_TEST_BALANCE_TOLERANCE 0.01
/// Volume of the long line, in liters
#define HEAT_PUMP_TEST_LINE_VOLUME 5000

/// A heat pump moves heat between its tile and its pipe: the energy balance, both directions, the target, the limits, what stops it, its power use, the rate per game second and its UI's input.
/datum/unit_test/room_test/heat_pump
	/// The pump under test
	var/obj/machinery/atmospherics/unary/heat_pump/pump
	/// The pipe it faces
	var/obj/machinery/atmospherics/pipe/simple/pipe
	/// Air of the pump's tile
	var/datum/gas_mixture/room_air
	/// Set once run_checks() has finished
	var/done = FALSE

/datum/unit_test/room_test/heat_pump/Destroy()
	set_area_power(TRUE)
	pump = null
	pipe = null
	room_air = null
	return ..()

/datum/unit_test/room_test/heat_pump/Run()
	pump = allocate(/obj/machinery/atmospherics/unary/heat_pump)
	// Two pipes, since a pipe left with nothing connected deletes itself
	pipe = place_pipe(1)
	place_pipe(2).atmos_init()
	pump.turn_connector(NORTH)
	TEST_ASSERT(pump.parent && pump.parent == pipe.parent, "the pump didn't join the pipe it was turned to")
	check_room_pays()

	var/datum/milla_safe/heat_pump_test/milla = new()
	milla.invoke_async(src)
	var/deadline = world.time + 30 SECONDS
	UNTIL(done || world.time > deadline)
	TEST_ASSERT(done, "the checks didn't finish")

/// Puts a pipe that runs north to south `distance` tiles north of the pump
/datum/unit_test/room_test/heat_pump/proc/place_pipe(distance)
	RETURN_TYPE(/obj/machinery/atmospherics/pipe/simple)
	var/turf/start = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/pipe/simple/placed = allocate(/obj/machinery/atmospherics/pipe/simple/visible, locate(start.x, start.y + distance, start.z))
	placed.dir = NORTH
	placed.initialize_directions = NORTH | SOUTH
	return placed

/// Runs the checks while the tile's air can be changed; a pump's own callbacks run at once in here
/datum/milla_safe/heat_pump_test

/datum/milla_safe/heat_pump_test/on_run(datum/unit_test/room_test/heat_pump/test)
	if(QDELETED(test))
		return
	test.room_air = get_turf_air(get_turf(test.pump))
	var/datum/gas_mixture/air_before = test.room_air.copy()
	test.run_checks()
	test.room_air.copy_from(air_before)
	test.done = TRUE

/// Runs every check that needs no sleep. MILLA is idle meanwhile, so the pump moves its heat at once.
/datum/unit_test/room_test/heat_pump/proc/run_checks()
	check_balance()
	check_little_gas()
	check_target()
	check_same_rate()
	check_long_line()
	check_coefficient()
	check_parts()
	check_stops()
	check_no_gas()
	check_ui_input()
	check_turn_and_delete()

/// Puts the same gas back on both sides, switches the pump on and leaves it `seconds` of game time to work off
/datum/unit_test/room_test/heat_pump/proc/reset(cooling, room_temperature, pipe_temperature, target, seconds = 0.5, room_moles = HEAT_PUMP_TEST_ROOM_MOLES, pipe_moles = HEAT_PUMP_TEST_PIPE_MOLES)
	fill(room_air, room_moles, room_temperature)
	fill(pump.air_contents, pipe_moles, pipe_temperature)
	pump.stat &= ~(BROKEN|NOPOWER)
	pump.panel_open = FALSE
	pump.cooling = cooling
	pump.target_temperature = target
	pump.set_on(TRUE)
	pump.last_pass = world.time - seconds * (1 SECONDS)

/// Replaces all gas of a mixture with nitrogen.
/datum/unit_test/room_test/heat_pump/proc/fill(datum/gas_mixture/air, moles, temperature)
	for(var/gas_path in subtypesof(/datum/gas))
		air.set_gas(gas_path, 0)
	air.set_gas(/datum/gas/nitrogen, moles)
	air.set_temperature(temperature)

/// Runs one pass over `seconds` and returns list(heat the room gained, heat the pipe gained, electricity used), in joules
/datum/unit_test/room_test/heat_pump/proc/pass(seconds = 0.5)
	pump.last_pass = world.time - seconds * (1 SECONDS)
	var/room_before = room_air.temperature()
	var/pipe_before = pump.air_contents.temperature()
	pump.process_atmos(0.1)
	return list(
		(room_air.temperature() - room_before) * room_air.heat_capacity(),
		(pump.air_contents.temperature() - pipe_before) * pump.air_contents.heat_capacity(),
		(pump.active_power_usage - pump.idle_power_usage) * seconds,
	)

/// Fails unless what both sides gained is the electricity used
/datum/unit_test/room_test/heat_pump/proc/check_energy(list/moved, label)
	var/largest = max(abs(moved[1]), abs(moved[2]))
	if(!largest)
		TEST_FAIL("[label]: no heat moved")
		return
	if(moved[3] <= 0)
		TEST_FAIL("[label]: heat moved on [moved[3]] J of electricity")
	if(abs(moved[1] + moved[2] - moved[3]) > largest * HEAT_PUMP_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("[label]: the room gained [moved[1]] J and the pipe [moved[2]] J on [moved[3]] J of electricity")

/// Both directions, with the rated heat taken from the cold side
/datum/unit_test/room_test/heat_pump/proc/check_balance()
	reset(TRUE, T20C + 40, T20C, T20C)
	pump.parent.update = FALSE
	var/list/moved = pass()
	check_energy(moved, "cooling")
	if(abs(-moved[1] - pump.rated_heat * 0.5) > pump.rated_heat * 0.5 * HEAT_PUMP_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("cooling took [-moved[1]] J from the room in 0.5 s at [pump.rated_heat] W")
	if(!pump.parent.update)
		TEST_FAIL("the pipenet wasn't told that its air changed")

	reset(FALSE, T20C - 40, T20C, T20C)
	moved = pass()
	check_energy(moved, "heating")
	if(moved[1] <= 0)
		TEST_FAIL("heating gave the room [moved[1]] J")
	if(abs(-moved[2] - pump.rated_heat * 0.5) > pump.rated_heat * 0.5 * HEAT_PUMP_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("heating took [-moved[2]] J from the pipe in 0.5 s at [pump.rated_heat] W")

/// Long steps on a side that holds little gas: the balance holds, nothing goes under TCMB and the pipe stops at its ceiling
/datum/unit_test/room_test/heat_pump/proc/check_little_gas()
	reset(FALSE, T20C - 40, T20C, T20C, pipe_moles = 1)
	check_energy(pass(60), "heating from 1 mol in the pipe")
	if(pump.air_contents.temperature() < TCMB)
		TEST_FAIL("heating took the pipe to [pump.air_contents.temperature()] K")

	reset(TRUE, T20C + 40, T20C, T20C, pipe_moles = 1)
	check_energy(pass(60), "cooling into 1 mol in the pipe")
	if(pump.air_contents.temperature() > 1000.01)
		TEST_FAIL("cooling took the pipe to [pump.air_contents.temperature()] K")

	for(var/pipe_temperature in list(1000, 1200))
		reset(TRUE, T20C + 40, pipe_temperature, T20C)
		expect_rest("cooling into a pipe at [pipe_temperature] K")

/// A step far longer than needed ends on the target, and the pump rests there and past it
/datum/unit_test/room_test/heat_pump/proc/check_target()
	for(var/cooling in list(TRUE, FALSE))
		var/mode = cooling ? "cooling" : "heating"
		var/start = cooling ? T20C + 40 : T20C - 40
		reset(cooling, start, T20C, T20C)
		check_energy(pass(60), "[mode] over a long step")
		if(abs(room_air.temperature() - T20C) > 0.01)
			TEST_FAIL("[mode] over a long step left the room at [room_air.temperature()] K, the target is [T20C] K")
		expect_rest("[mode] at the target")
		reset(cooling, T20C + (cooling ? 0.03 : -0.03), T20C, T20C)
		expect_rest("[mode] within rounding of the target")
		reset(cooling, cooling ? T20C - 10 : T20C + 10, T20C, T20C)
		expect_rest("[mode] past the target")

/// Fails if a pass moves heat or uses more than the idle power
/datum/unit_test/room_test/heat_pump/proc/expect_rest(label)
	var/list/moved = pass()
	if(moved[1] || moved[2])
		TEST_FAIL("[label]: the room gained [moved[1]] J and the pipe [moved[2]] J")
	if(moved[3])
		TEST_FAIL("[label]: it used [moved[3]] J over the idle power")

/// 2 seconds in one pass and in 8 passes end alike on both sides, and a second pass at the same moment does nothing
/datum/unit_test/room_test/heat_pump/proc/check_same_rate()
	reset(TRUE, T20C + 80, T20C + 100, T20C, pipe_moles = HEAT_PUMP_TEST_ROOM_MOLES)
	pass(2)
	var/room_once = room_air.temperature()
	var/pipe_once = pump.air_contents.temperature()
	var/rate_once = pump.heat_rate
	pump.process_atmos(0.1)
	if(room_air.temperature() != room_once)
		TEST_FAIL("a second pass at the same moment took the room from [room_once] to [room_air.temperature()] K")
	if(pump.heat_rate != rate_once)
		TEST_FAIL("a second pass at the same moment took the shown heat from [rate_once] to [pump.heat_rate] W")

	reset(TRUE, T20C + 80, T20C + 100, T20C, pipe_moles = HEAT_PUMP_TEST_ROOM_MOLES)
	for(var/i in 1 to 8)
		pass(0.25)
	if(abs(room_air.temperature() - room_once) > 0.05)
		TEST_FAIL("2 s in one pass left the room at [room_once] K, in 8 passes at [room_air.temperature()] K")
	if(abs(pump.air_contents.temperature() - pipe_once) > 0.05)
		TEST_FAIL("2 s in one pass left the pipe at [pipe_once] K, in 8 passes at [pump.air_contents.temperature()] K")

	// The time it was off isn't worked off once it is on again.
	reset(TRUE, T20C + 40, T20C, T20C)
	pump.on = FALSE
	pass(60)
	pump.on = TRUE
	pump.process_atmos(0.1)
	if(room_air.temperature() != room_air_expected(T20C + 40))
		TEST_FAIL("switched on after a minute off it took the room to [room_air.temperature()] K at once")

/// At full power on a long line, whose gas the pump's own little volume only shares once the pipenet evens out, 2 seconds move the same heat for the same electricity in passes of any length
/datum/unit_test/room_test/heat_pump/proc/check_long_line()
	var/datum/pipeline/line = pump.parent
	var/old_volume = line.air.volume
	var/old_rated_heat = pump.rated_heat
	line.air.volume = HEAT_PUMP_TEST_LINE_VOLUME
	pump.rated_heat = 60000
	for(var/cooling in list(TRUE, FALSE))
		var/list/short_passes
		for(var/seconds in list(0.25, 2))
			var/label = "[cooling ? "cooling" : "heating"] on a long line in passes of [seconds] s"
			reset(cooling, cooling ? T20C + 40 : T20C - 40, T20C, T20C, room_moles = 10000, pipe_moles = ONE_ATMOSPHERE * pump.air_contents.volume / (R_IDEAL_GAS_EQUATION * T20C))
			fill(line.air, ONE_ATMOSPHERE * HEAT_PUMP_TEST_LINE_VOLUME / (R_IDEAL_GAS_EQUATION * T20C), T20C)
			var/list/moved = list(0, 0, 0)
			for(var/i in 1 to 2 / seconds)
				var/line_before = line.air.thermal_energy()
				var/list/step = pass(seconds)
				moved[1] += step[1]
				moved[2] += step[2] + line.air.thermal_energy() - line_before
				moved[3] += step[3]
				line.reconcile_air()
			check_energy(moved, label)
			if(!short_passes)
				short_passes = moved
				continue
			for(var/i in 1 to 3)
				if(abs(moved[i] - short_passes[i]) > abs(short_passes[i]) * 0.03)
					TEST_FAIL("[label] the room gained, the pipes gained and the pump used [json_encode(moved)] J, in short passes [json_encode(short_passes)] J")
					break

	// Gas that is far colder or hotter than the rest of its line sets how much the line can give or take.
	for(var/cooling in list(TRUE, FALSE))
		reset(cooling, cooling ? T20C + 40 : T20C - 40, cooling ? 900 : 10, T20C, room_moles = 10000, pipe_moles = 10)
		fill(line.air, 10, T20C)
		var/line_before = line.air.thermal_energy()
		var/list/moved = pass(60)
		moved[2] += line.air.thermal_energy() - line_before
		check_energy(moved, "[cooling ? "cooling into" : "heating from"] an uneven line")
	line.air.volume = old_volume
	line.air.set_gas(/datum/gas/nitrogen, 0)
	pump.rated_heat = old_rated_heat

/// `temperature` as a gas mixture stores it
/datum/unit_test/room_test/heat_pump/proc/room_air_expected(temperature)
	var/datum/gas_mixture/sample = new()
	sample.set_temperature(temperature)
	return sample.temperature()

/// Joules moved per joule of electricity: 4 with no gap, falling to 1 at a gap of 100 K and staying there
/datum/unit_test/room_test/heat_pump/proc/check_coefficient()
	var/list/expected = list("-50" = 4, "0" = 4, "50" = 2.5, "100" = 1, "500" = 1)
	for(var/gap in expected)
		// Enough gas on both sides that the step itself hardly changes the gap
		reset(TRUE, T20C + 60, T20C + 60 + text2num(gap), T20C, room_moles = 100000, pipe_moles = 100000)
		pass()
		var/coefficient = pump.heat_rate / max(pump.electric_rate, 1)
		if(abs(coefficient - expected[gap]) > 0.02)
			TEST_FAIL("with the pipe [gap] K warmer than the room the coefficient is [coefficient], expected [expected[gap]]")

/// The rated heat follows the stock parts, from 10 kW to 60 kW
/datum/unit_test/room_test/heat_pump/proc/check_parts()
	if(abs(pump.rated_heat - 10000) > 1)
		TEST_FAIL("basic parts give [pump.rated_heat] W")
	var/list/old_parts = pump.component_parts
	var/list/best_parts = list()
	for(var/part_type in list(/obj/item/stock_parts/matter_bin/bluespace, /obj/item/stock_parts/manipulator/femto))
		best_parts += allocate(part_type)
		best_parts += allocate(part_type)
	pump.component_parts = best_parts
	pump.RefreshParts()
	if(abs(pump.rated_heat - 60000) > 1)
		TEST_FAIL("the best parts give [pump.rated_heat] W")
	pump.component_parts = old_parts
	pump.RefreshParts()

/// Switched off, broken, open or unpowered it does nothing, and goes on when the power is back
/datum/unit_test/room_test/heat_pump/proc/check_stops()
	reset(TRUE, T20C + 40, T20C, T20C)
	if(pump.icon_state != "thermo_1")
		TEST_FAIL("working it shows [pump.icon_state]")
	if(pump.use_power != ACTIVE_POWER_USE)
		TEST_FAIL("working it doesn't use active power")
	pump.set_on(FALSE)
	expect_rest("switched off")
	if(pump.use_power != IDLE_POWER_USE)
		TEST_FAIL("switched off it still uses active power")
	if(pump.icon_state != "thermo_base")
		TEST_FAIL("switched off it shows [pump.icon_state]")

	reset(TRUE, T20C + 40, T20C, T20C)
	pump.stat |= BROKEN
	expect_rest("broken")

	reset(TRUE, T20C + 40, T20C, T20C)
	pump.panel_open = TRUE
	expect_rest("with its panel open")

	reset(TRUE, T20C + 40, T20C, T20C)
	set_area_power(FALSE)
	expect_rest("without power")
	if(pump.icon_state != "thermo_base")
		TEST_FAIL("without power it shows [pump.icon_state]")
	set_area_power(TRUE)
	check_energy(pass(), "with its power back")

/// The subsystems charge the room for a pump they run: its idle power while it is off, and more while it moves heat
/datum/unit_test/room_test/heat_pump/proc/check_room_pays()
	var/area/room = get_area(run_loc_floor_bottom_left)
	pump.set_on(FALSE)
	var/idle_charge = charge_over(room, 3)
	if(idle_charge < pump.idle_power_usage)
		TEST_FAIL("switched off it cost the room [idle_charge] W over 3 machine passes, expected at least [pump.idle_power_usage]")
	fill(pump.air_contents, HEAT_PUMP_TEST_PIPE_MOLES, T20C)
	pump.cooling = TRUE
	pump.target_temperature = T0C - 40
	pump.set_on(TRUE)
	var/working_charge = charge_over(room, 3)
	if(working_charge < 1000)
		TEST_FAIL("cooling the room it cost the room [working_charge] W over 3 machine passes, expected at least 1000")
	// The pipenet shared the gas out while it ran, and the other checks count only what is in the pump.
	fill(pump.parent.air, 0, T20C)

/// Power added to the use of `room` while SSmachines runs `passes` times. The room has no APC to clear its use.
/datum/unit_test/room_test/heat_pump/proc/charge_over(area/room, passes)
	var/before = room.usage(TOTAL)
	var/last_pass = SSmachines.times_fired + passes
	var/deadline = world.time + 30 SECONDS
	UNTIL(SSmachines.times_fired >= last_pass || world.time > deadline)
	return room.usage(TOTAL) - before

/// Turns the power of the test room, which needs none by default, off or back on
/datum/unit_test/room_test/heat_pump/proc/set_area_power(powered)
	var/area/room = get_area(run_loc_floor_bottom_left)
	room.requires_power = !powered
	room.always_unpowered = !powered
	room.power_change()

/// Nothing or next to nothing to take heat from or to give it to: idle, also when the floor itself holds heat
/datum/unit_test/room_test/heat_pump/proc/check_no_gas()
	var/old_innate_heat_capacity = room_air.innate_heat_capacity
	room_air.innate_heat_capacity = 10000
	for(var/cooling in list(TRUE, FALSE))
		var/start = cooling ? T20C + 40 : T20C - 40
		for(var/moles in list(0, 0.005))
			reset(cooling, start, T20C, T20C, pipe_moles = moles)
			expect_rest("[cooling ? "cooling" : "heating"] with [moles] mol in the pipe")
			reset(cooling, start, T20C, T20C, room_moles = moles)
			expect_rest("[cooling ? "cooling" : "heating"] with [moles] mol in the room")
	room_air.innate_heat_capacity = old_innate_heat_capacity

/// The temperature a client sends is clamped, and text that is no number changes nothing
/datum/unit_test/room_test/heat_pump/proc/check_ui_input()
	pump.target_temperature = T20C
	var/infinite = 1#INF
	for(var/bad in list("nan", "", "abc", null, infinite - infinite))
		if(pump.set_target(bad) || pump.target_temperature != initial(pump.target_temperature))
			TEST_FAIL("'[bad]' set the target to [pump.target_temperature] K")
	var/list/good = list("5" = T0C + 5, "-1000" = T0C - 40, "1000" = T0C + 90)
	for(var/text in good)
		pump.set_target(text)
		if(abs(pump.target_temperature - good[text]) > 0.01)
			TEST_FAIL("[text] C set the target to [pump.target_temperature] K, expected [good[text]] K")
	pump.set_target(-infinite)
	if(abs(pump.target_temperature - T0C + 40) > 0.01)
		TEST_FAIL("minus infinity set the target to [pump.target_temperature] K")
	pump.set_target(7)
	if(abs(pump.target_temperature - T0C - 7) > 0.01)
		TEST_FAIL("the number 7 set the target to [pump.target_temperature] K")
	// No open window to act through
	pump.set_on(TRUE)
	pump.ui_act("power", list(), null, null)
	if(!pump.on)
		TEST_FAIL("an action without an open window switched the pump off")

/// Turned away right after a pass it keeps its gas and heat, and with no pipe it does nothing; deleted it leaves them to its pipenet
/datum/unit_test/room_test/heat_pump/proc/check_turn_and_delete()
	reset(TRUE, T20C + 40, T20C, T20C)
	pass()
	var/energy = pump.air_contents.thermal_energy()
	pump.turn_connector(SOUTH)
	if(pump.parent)
		TEST_FAIL("turned away it is still on a pipenet")
	if(abs(pump.air_contents.thermal_energy() - energy) > energy * HEAT_PUMP_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("turning took its air from [energy] to [pump.air_contents.thermal_energy()] J")
	expect_rest("with no pipe connected")

	pump.turn_connector(NORTH)
	var/datum/pipeline/line = pump.parent
	if(!line || line != pipe.parent)
		TEST_FAIL("turned back it isn't on its pipe's pipenet")
		return
	fill(line.air, 10, T20C)
	fill(pump.air_contents, HEAT_PUMP_TEST_PIPE_MOLES, T20C + 100)
	energy = line.air.thermal_energy() + pump.air_contents.thermal_energy()
	qdel(pump)
	if(abs(line.air.thermal_energy() - energy) > energy * HEAT_PUMP_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("deleting the pump took its line from [energy] to [line.air.thermal_energy()] J")

#undef HEAT_PUMP_TEST_ROOM_MOLES
#undef HEAT_PUMP_TEST_PIPE_MOLES
#undef HEAT_PUMP_TEST_BALANCE_TOLERANCE
#undef HEAT_PUMP_TEST_LINE_VOLUME
