/// Places of the values in a sample of /datum/tank_supply_meter
#define BOARD_TIME 1
#define BOARD_IN 2
#define BOARD_OUT 3
/// Seconds the test makes the meter believe have passed
#define BOARD_SECONDS 10
/// Largest share a flow may be off by; the gas mixtures round what they move
#define BOARD_ERROR 0.001

/// Turns the closed test room into a gas tank. Nothing sleeps after set_up_tank(), so SSair does not run during the checks.
/datum/unit_test/room_test/pipenet_split/supply_board
	abstract_type = /datum/unit_test/room_test/pipenet_split/supply_board
	/// Every floor tile of the room; the block between its landmarks leaves out the outer ones
	var/list/turf/room_tiles = list()
	/// The air of the room before the test
	var/datum/milla_safe/atmos_plant_save_air/saved
	/// Fills the tank
	var/obj/machinery/atmospherics/unary/outlet_injector/injector
	/// Takes gas out of the tank
	var/obj/machinery/atmospherics/unary/vent_pump/outlet

/datum/unit_test/room_test/pipenet_split/supply_board/Destroy()
	if(saved?.done)
		var/datum/milla_safe/atmos_plant_restore_air/restore = new()
		restore.invoke_async(saved.turf_air, saved.pipe_air)
	saved = null
	injector = null
	outlet = null
	room_tiles = null
	return ..()

/// Fills the room with gas and puts an injector and an outlet in it, each with gas and a pipe
/datum/unit_test/room_test/pipenet_split/supply_board/proc/set_up_tank()
	injector = place(/obj/machinery/atmospherics/unary/outlet_injector, 1, 0, NORTH)
	place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 1)
	outlet = place(/obj/machinery/atmospherics/unary/vent_pump/second_line, 3, 0, NORTH)
	place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 1)
	link_placed()
	build_placed()
	TEST_ASSERT(injector.parent && outlet.parent, "the tank's devices have no pipes")
	for(var/turf/simulated/tile in get_area(run_loc_floor_bottom_left))
		if(!tile.blocks_air)
			room_tiles += tile
	saved = new()
	saved.invoke_async(room_tiles, list())
	var/deadline = world.time + 30 SECONDS
	UNTIL(saved.done || world.time > deadline)
	TEST_ASSERT(saved.done, "the room's air was not saved")
	var/datum/gas_mixture/gas = new()
	gas.set_gas(/datum/gas/oxygen, 1000)
	gas.set_temperature(T20C)
	for(var/turf/tile as anything in room_tiles)
		tile.blind_set_air(gas)
	for(var/obj/machinery/atmospherics/unary/device as anything in list(injector, outlet))
		device.stat &= ~(NOPOWER|BROKEN)
		device.air_contents.set_temperature(T20C)
		device.on = TRUE
	injector.air_contents.set_gas(/datum/gas/oxygen, 100)

/// Moles in the room, added up without the meter
/datum/unit_test/room_test/pipenet_split/supply_board/proc/room_moles()
	. = 0
	for(var/turf/tile as anything in room_tiles)
		var/datum/gas_mixture/air = tile.get_air()
		. += air.total_moles()

/// Fails unless a measured value is close enough to the expected one
/datum/unit_test/room_test/pipenet_split/supply_board/proc/check_close(value, expected, label)
	if(isnull(value) || abs(value - expected) > BOARD_ERROR * abs(expected))
		TEST_FAIL("[label] is [isnull(value) ? "null" : value], expected [expected]")

/// The flows are the moles the devices moved over the game time that passed, however often the devices ran.
/datum/unit_test/room_test/pipenet_split/supply_board/flows

/datum/unit_test/room_test/pipenet_split/supply_board/flows/Run()
	set_up_tank()
	var/datum/milla_safe/supply_board_flows/check = new()
	check.invoke_async(src)
	var/deadline = world.time + 30 SECONDS
	UNTIL(check.done || world.time > deadline)
	TEST_ASSERT(check.done, "the flows were not checked")

/// Runs the checks between MILLA ticks, where the devices move their gas at once
/datum/milla_safe/supply_board_flows
	/// Set once the checks have run
	var/done = FALSE

/datum/milla_safe/supply_board_flows/on_run(datum/unit_test/room_test/pipenet_split/supply_board/flows/test)
	test.check_flows()
	done = TRUE

/// Lets the devices run and compares the flows with the gas they moved
/datum/unit_test/room_test/pipenet_split/supply_board/flows/proc/check_flows()
	for(var/seconds in list(BOARD_SECONDS, 2 * BOARD_SECONDS))
		for(var/passes in list(1, 6))
			var/datum/tank_supply_meter/meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
			TEST_ASSERT_NULL(meter.gas_in, "flow in before any time passed")
			var/room_before = room_moles()
			var/injector_before = injector.air_contents.total_moles()
			var/outlet_before = outlet.air_contents.total_moles()
			for(var/i in 1 to passes)
				injector.process_atmos()
				outlet.process_atmos()
			meter.samples[1][BOARD_TIME] -= seconds SECONDS
			meter.take_sample()
			var/injected = injector_before - injector.air_contents.total_moles()
			var/taken = outlet.air_contents.total_moles() - outlet_before
			TEST_ASSERT(injected > 1 && taken > 1, "the devices moved [injected] and [taken] mol")
			check_close(meter.gas_in, injected / seconds, "flow in over [seconds] s and [passes] runs")
			check_close(meter.gas_out, taken / seconds, "flow out over [seconds] s and [passes] runs")
			TEST_ASSERT(abs(meter.gas_in - meter.gas_out - (room_moles() - room_before) / seconds) < 0.01, "the flows [meter.gas_in] and [meter.gas_out] do not match the room's change of [room_moles() - room_before] mol")
			check_close(meter.get_data()["moles"], room_moles(), "gas in the tank")
			outlet.air_contents.set_gas(/datum/gas/oxygen, 0)
			injector.air_contents.set_gas(/datum/gas/oxygen, 100)

	var/before = injector.released_moles
	injector.on = FALSE
	injector.injecting = FALSE
	injector.inject()
	check_close(injector.released_moles - before, 100 - injector.air_contents.total_moles(), "gas counted for a single injection")

	// The vent wants to move more than the pipe holds.
	outlet.releasing = TRUE
	outlet.pressure_checks = ONLY_CHECK_INT_PRESSURE
	outlet.internal_pressure_bound = 0
	outlet.air_contents.set_gas(/datum/gas/oxygen, 1)
	outlet.process_atmos()
	check_close(outlet.released_moles, 1, "gas counted for a vent that ran empty")

/// Old samples are forgotten, so a flow covers the last ten seconds.
/datum/unit_test/room_test/pipenet_split/supply_board/window

/datum/unit_test/room_test/pipenet_split/supply_board/window/Run()
	set_up_tank()
	var/datum/tank_supply_meter/meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
	var/moles = room_moles()
	meter.samples = list()
	for(var/age in list(30, 20, 12, 8, 4))
		meter.samples += list(list(world.time - age SECONDS, age >= 12 ? 1000 : 6, age >= 12 ? 1000 : 3, moles))
	meter.take_sample()
	TEST_ASSERT_EQUAL(length(meter.samples), 4, "samples kept")
	check_close(meter.gas_in, 1, "flow in over the last 12 s")
	check_close(meter.gas_out, 0.5, "flow out over the last 12 s")

	meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
	meter.samples[1][BOARD_TIME] -= 2 SECONDS
	meter.take_sample()
	TEST_ASSERT_NULL(meter.gas_in, "flow in after two seconds")
	TEST_ASSERT_NULL(meter.get_data()["state"], "state after two seconds")

/// The time the gas lasts is only there while the tank loses gas, and the state does not flicker around its limits.
/datum/unit_test/room_test/pipenet_split/supply_board/states
	/// The meter that gets the samples
	var/datum/tank_supply_meter/meter

/datum/unit_test/room_test/pipenet_split/supply_board/states/Destroy()
	meter = null
	return ..()

/// Gives the meter two samples and checks the state it shows for them. The flow out is the same as the flow in unless given.
/datum/unit_test/room_test/pipenet_split/supply_board/states/proc/check_state(change, flow, moles, expected, flow_out = flow)
	meter.samples = list(
		list(world.time - BOARD_SECONDS SECONDS, 0, 0, moles - change * BOARD_SECONDS),
		list(world.time, flow * BOARD_SECONDS, flow_out * BOARD_SECONDS, moles),
	)
	meter.update_rates()
	var/list/data = meter.get_data()
	if(data["state"] != expected)
		TEST_FAIL("[moles] mol changing by [change] mol/s with [flow] mol/s in and [flow_out] mol/s out shows as [data["state"]], expected [expected]")
	if(expected != "losing")
		TEST_ASSERT(!("lasts" in data), "a tank that is [expected] shows how long it lasts")
	else
		TEST_ASSERT_EQUAL(data["lasts"], round(moles / -change), "seconds the gas lasts")

/datum/unit_test/room_test/pipenet_split/supply_board/states/Run()
	set_up_tank()
	meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
	// With 100 mol/s through the tank, a state starts at 5 mol/s and stops at 2.5.
	for(var/list/step as anything in list(
		list(0, "steady"), list(-4, "steady"), list(-6, "losing"), list(-4, "losing"), list(-2, "steady"), list(-4, "steady"),
		list(4, "steady"), list(6, "filling"), list(4, "filling"), list(2, "steady"), list(6, "filling"), list(-6, "losing"), list(4, "steady"),
	))
		check_state(step[1], 100, 10000, step[2])
	// The larger of the two flows sets where a state starts.
	check_state(0, 0, 10000, "steady")
	check_state(-4, 0, 10000, "steady", 100)
	check_state(4, 100, 10000, "steady", 0)
	check_state(0, 0, 0, "steady")
	check_state(-0.05, 0, 100, "steady")
	check_state(-0.5, 0, 100, "losing")
	check_state(0, 0, 100, "steady")
	// It would last for more than a day.
	check_state(-5, 0, 1000000, "steady")
	check_state(-20, 0, 1000000, "losing")
	check_state(0, 0, 1000000, "steady")

	var/turf/injector_turf = get_turf(injector)
	var/datum/gas_mixture/air = injector_turf.get_air()
	var/pressure = air.return_pressure()
	injector.external_pressure_bound = pressure / 0.98
	check_state(0, 100, 10000, "steady")
	injector.external_pressure_bound = pressure
	check_state(0, 100, 10000, "full")
	injector.external_pressure_bound = pressure / 0.98
	check_state(0, 100, 10000, "full")
	injector.external_pressure_bound = pressure / 0.96
	check_state(0, 100, 10000, "steady")
	injector.external_pressure_bound = pressure
	for(var/change in list(6, -6, 6, -6))
		check_state(change, 100, 10000, "full")
	injector.on = FALSE
	check_state(-6, 100, 10000, "losing")
	injector.on = TRUE
	check_state(-6, 100, 10000, "full")
	injector.stat |= NOPOWER
	check_state(-6, 100, 10000, "losing")

/// A device's count is shortened before it loses small amounts, and two consoles that watch the same device both see all the gas.
/datum/unit_test/room_test/pipenet_split/supply_board/counters

/datum/unit_test/room_test/pipenet_split/supply_board/counters/Run()
	set_up_tank()
	outlet.siphoned_moles = 20000
	outlet.released_moles = 20000
	injector.released_moles = 20000
	var/datum/tank_supply_meter/first = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
	for(var/count in list(outlet.siphoned_moles, outlet.released_moles, injector.released_moles))
		TEST_ASSERT_EQUAL(count, 20000 - 16384, "a count of 20000 mol after it was read")
	TEST_ASSERT_EQUAL(first.samples[1][BOARD_IN] + first.samples[1][BOARD_OUT], 0, "gas moved before the window was opened")
	outlet.siphoned_moles = 16380
	injector.released_moles = 16380
	first.take_sample()
	var/datum/tank_supply_meter/second = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left)
	outlet.siphoned_moles += 7
	injector.released_moles += 5
	first.take_sample()
	second.take_sample()
	for(var/datum/tank_supply_meter/meter as anything in list(first, second))
		var/list/sample = meter.samples[length(meter.samples)]
		TEST_ASSERT_EQUAL(sample[BOARD_IN], 5, "gas in while the count started again")
		TEST_ASSERT_EQUAL(sample[BOARD_OUT], 7, "gas out while the count started again")

/// A tank console opens with any part missing and leaves out what it can't measure; it measures only while its window is open.
/datum/unit_test/room_test/pipenet_split/supply_board/missing_parts

/// Opens the console and returns the names of the values it shows
/datum/unit_test/room_test/pipenet_split/supply_board/missing_parts/proc/shown_parts(obj/machinery/computer/general_air_control/large_tank_control/console)
	QDEL_NULL(console.supply_meter)
	console.ui_interact(allocate(/mob/living/carbon/human))
	TEST_ASSERT_NOTNULL(console.supply_meter, "the open console measures nothing")
	. = list()
	for(var/part in console.ui_data()["supply"])
		. += part
	. = jointext(sortTim(., GLOBAL_PROC_REF(cmp_text_asc)), " ")

/datum/unit_test/room_test/pipenet_split/supply_board/missing_parts/Run()
	var/obj/machinery/computer/general_air_control/large_tank_control/console = allocate(/obj/machinery/computer/general_air_control/large_tank_control)
	console.sensors = list("supply_board_test" = "Tank")
	console.initial_linkage()
	TEST_ASSERT_EQUAL(shown_parts(console), "", "values without any part")
	TEST_ASSERT_NULL(console.ui_data()["supply"], "supply without any part")
	var/datum/tank_supply_meter/meter = console.supply_meter
	TEST_ASSERT_EQUAL(console.process(), PROCESS_KILL, "result of process() without a window")
	TEST_ASSERT_EQUAL(length(meter.samples), 2, "samples after process()")
	TEST_ASSERT_NULL(console.supply_meter, "the closed console still measures")

	var/obj/machinery/atmospherics/air_sensor/sensor = allocate(/obj/machinery/atmospherics/air_sensor)
	console.sensors_objects["supply_board_test"] = WEAKREF(sensor)
	TEST_ASSERT_EQUAL(shown_parts(console), "moles state", "values with a sensor only")

	set_up_tank()
	TEST_ASSERT_EQUAL(shown_parts(console), "gas_in gas_out moles state", "values with every device")
	qdel(injector)
	TEST_ASSERT_EQUAL(shown_parts(console), "gas_out moles state", "values without an inlet")
	outlet.releasing = TRUE
	TEST_ASSERT_EQUAL(shown_parts(console), "gas_in moles state", "values with a vent that blows into the tank")
	outlet.releasing = FALSE

	console.output_ref = WEAKREF(outlet)
	TEST_ASSERT(console.tank_start() == get_turf(sensor), "the console looks for its tank at an outlet before its sensor")
	qdel(sensor)
	TEST_ASSERT_EQUAL(shown_parts(console), "gas_out moles state", "values without a sensor")
	qdel(outlet)
	TEST_ASSERT_EQUAL(shown_parts(console), "", "values after the last device is gone")

/// The room around a tank console's device is only a tank when it is closed; the linked devices are measured anyway.
/datum/unit_test/room_test/pipenet_split/supply_board/open_tank

/datum/unit_test/room_test/pipenet_split/supply_board/open_tank/Run()
	set_up_tank()
	var/turf/hole = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	hole.ChangeTurf(/turf/space)
	var/datum/tank_supply_meter/meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left, list(WEAKREF(outlet), null))
	outlet.siphoned_moles += 20
	meter.samples[1][BOARD_TIME] -= BOARD_SECONDS SECONDS
	meter.take_sample()
	var/list/data = meter.get_data()
	TEST_ASSERT_EQUAL(data["gas_out"], 2, "flow out of an open tank")
	for(var/part in list("gas_in", "moles", "state", "lasts"))
		TEST_ASSERT(!(part in data), "an open tank shows [part]")

/// An open console notices that the tank was closed again and that a device was built in it.
/datum/unit_test/room_test/pipenet_split/supply_board/repairs

/datum/unit_test/room_test/pipenet_split/supply_board/repairs/Run()
	set_up_tank()
	var/turf/hole = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	hole.ChangeTurf(/turf/space)
	var/obj/machinery/atmospherics/unary/vent_pump/outside = allocate(/obj/machinery/atmospherics/unary/vent_pump)
	outside.moveToNullspace()
	var/datum/tank_supply_meter/meter = allocate(/datum/tank_supply_meter, run_loc_floor_bottom_left, list(WEAKREF(outlet), WEAKREF(outside), null))
	TEST_ASSERT(!("moles" in meter.get_data()), "an open tank shows its gas")
	outside.siphoned_moles += 500
	meter.samples[1][BOARD_TIME] -= BOARD_SECONDS SECONDS
	meter.take_sample()
	TEST_ASSERT_EQUAL(meter.get_data()["gas_out"], 50, "flow out through the linked outlets of an open tank")
	hole.ChangeTurf(/turf/simulated/floor/plasteel)
	injector.released_moles = 300
	meter.take_sample()
	var/list/data = meter.get_data()
	check_close(data["moles"], room_moles(), "gas in a repaired tank")
	for(var/part in list("gas_in", "gas_out"))
		TEST_ASSERT_NULL(data[part], "[part] of a repaired tank before it was measured")

	var/obj/machinery/atmospherics/unary/vent_pump/new_outlet = allocate(/obj/machinery/atmospherics/unary/vent_pump, hole)
	new_outlet.siphoned_moles = 500
	meter.take_sample()
	injector.released_moles += 30
	outlet.siphoned_moles += 20
	new_outlet.siphoned_moles += 40
	outside.siphoned_moles += 50
	meter.samples[1][BOARD_TIME] -= BOARD_SECONDS SECONDS
	meter.take_sample()
	data = meter.get_data()
	TEST_ASSERT_EQUAL(data["gas_in"], 3, "flow in from the injector of a repaired tank")
	TEST_ASSERT_EQUAL(data["gas_out"], 6, "flow out through the old and the new outlet")
	TEST_ASSERT_EQUAL(data["state"], "steady", "state of a repaired tank whose gas does not change")

/// A closed room counts as a tank up to 100 tiles, so a tank open to the station's rooms does not make the console read all of them.
/datum/unit_test/room_test/pipenet_split/supply_board/tank_size
	/// Each changed turf -> its type before the test
	var/list/turf/old_types = list()

/datum/unit_test/room_test/pipenet_split/supply_board/tank_size/Destroy()
	for(var/turf/changed as anything in old_types)
		changed.ChangeTurf(old_types[changed])
	old_types = null
	return ..()

/datum/unit_test/room_test/pipenet_split/supply_board/tank_size/Run()
	// Ten by ten floor tiles in walls, and one wall tile that can be opened without a way out into space.
	var/turf/corner = locate(run_loc_floor_bottom_left.x + 30, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	for(var/turf/spot as anything in block(corner, locate(corner.x + 11, corner.y + 12, corner.z)))
		TEST_ASSERT(isspaceturf(spot), "the place for the room holds [spot.type]")
		old_types[spot] = spot.type
	for(var/turf/spot as anything in old_types)
		var/dx = spot.x - corner.x
		var/dy = spot.y - corner.y
		spot.ChangeTurf((dx in 1 to 10) && (dy in 1 to 10) ? /turf/simulated/floor/plating/airless : /turf/simulated/wall)
	var/turf/start = locate(corner.x + 5, corner.y + 5, corner.z)
	var/datum/tank_supply_meter/meter = allocate(/datum/tank_supply_meter, start)
	TEST_ASSERT_EQUAL(length(meter.tiles), 100, "tiles of the largest tank")
	var/turf/niche = locate(corner.x + 1, corner.y + 11, corner.z)
	niche.ChangeTurf(/turf/simulated/floor/plating/airless)
	meter = allocate(/datum/tank_supply_meter, start)
	TEST_ASSERT_NULL(meter.tiles, "tiles of a room larger than a tank")
	TEST_ASSERT(!("moles" in meter.get_data()), "a room larger than a tank shows its gas")

/obj/machinery/atmospherics/binary/pump/supply_board_test
	id_tag = "supply_board_test_feed"

/// The console shows the pressure of the pipe behind the feed pump, and leaves it out when the pump is gone.
/datum/unit_test/room_test/pipenet_split/supply_board/feed_pressure

/datum/unit_test/room_test/pipenet_split/supply_board/feed_pressure/Run()
	place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	var/obj/machinery/atmospherics/binary/pump/pump = place(/obj/machinery/atmospherics/binary/pump/supply_board_test, 2, 2, NORTH)
	place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 3)
	link_placed()
	build_placed()
	var/obj/machinery/computer/general_air_control/large_tank_control/console = allocate(/obj/machinery/computer/general_air_control/large_tank_control)
	console.feed_pump_tag = pump.id_tag
	console.initial_linkage()
	pump.parent1.air.set_gas(/datum/gas/oxygen, 1)
	pump.parent2.air.set_gas(/datum/gas/oxygen, 3)
	for(var/datum/pipeline/net as anything in list(pump.parent1, pump.parent2))
		net.air.set_temperature(T20C)
	TEST_ASSERT(pump.parent1.air.return_pressure() != pump.parent2.air.return_pressure(), "both sides of the pump have the same pressure")
	TEST_ASSERT_EQUAL(console.ui_data()["supply"]["feed_pressure"], round(pump.parent2.air.return_pressure(), 0.1), "pressure behind the feed pump")
	qdel(pump)
	TEST_ASSERT_NULL(console.ui_data()["supply"], "supply without the feed pump")
	TEST_ASSERT(!("supply_board_test_feed" in GLOB.pumps_by_tag), "the deleted pump is still listed")

	var/obj/machinery/atmospherics/binary/pump/older = allocate(/obj/machinery/atmospherics/binary/pump/supply_board_test)
	var/obj/machinery/atmospherics/binary/pump/newer = allocate(/obj/machinery/atmospherics/binary/pump/supply_board_test)
	qdel(older)
	TEST_ASSERT(GLOB.pumps_by_tag[newer.id_tag] == WEAKREF(newer), "deleting a pump took another pump with its tag off the list")
	// Vents are on the same list, so a wrong tag on the map can name one.
	console.feed_pump_ref = WEAKREF(allocate(/obj/machinery/atmospherics/unary/vent_pump))
	TEST_ASSERT_NULL(console.ui_data()["supply"], "supply with a vent in place of the feed pump")

#undef BOARD_TIME
#undef BOARD_IN
#undef BOARD_OUT
#undef BOARD_SECONDS
#undef BOARD_ERROR
