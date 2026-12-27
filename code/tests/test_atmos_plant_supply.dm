/// A pipe net with fewer vents than this does not feed a station
#define ATMOS_PLANT_STATION_VENTS 100
/// How long after the round start the station pipe has to hold ATMOS_PLANT_START_PRESSURE
#define ATMOS_PLANT_START_DELAY (10 SECONDS)
/// Lowest pressure, in kPa, of the station pipe ATMOS_PLANT_START_DELAY into the round
#define ATMOS_PLANT_START_PRESSURE 150
/// Fewest pressure tanks on the station pipe
#define ATMOS_PLANT_START_TANKS 2
/// Room vents held open for the supply test
#define ATMOS_PLANT_OPEN_VENTS 20
/// Pressure, in kPa, the open vents have to pull the station pipe under before the supply is measured, so the feed pump runs at its limit
#define ATMOS_PLANT_DRAINED_PRESSURE 90
/// Longest wait for ATMOS_PLANT_DRAINED_PRESSURE
#define ATMOS_PLANT_DRAIN_TIME (40 SECONDS)
/// Highest pressure, in kPa, left in the pipe to the feed pump before the supply is measured
#define ATMOS_PLANT_FEED_LINE_PRESSURE 250
/// Runs of the atmos machines before the supply is measured, for the pipes to settle: 40 seconds
#define ATMOS_PLANT_SETTLE_RUNS 160
/// Runs of the atmos machines the supply is measured over: 45 seconds
#define ATMOS_PLANT_MEASURED_RUNS 180
/// Fewest moles per second the station pipe has to get with ATMOS_PLANT_OPEN_VENTS open and nobody working on the plant
#define ATMOS_PLANT_MIN_SUPPLY 66
/// The same with the second supply line set up
#define ATMOS_PLANT_MIN_SECOND_SUPPLY 120
/// Pressure, in kPa, the feed pump is raised to when the second supply line is set up
#define ATMOS_PLANT_SECOND_FEED_PRESSURE 500
/// Faults the handover note leaves at the round start
#define ATMOS_PLANT_ROUND_FAULTS 2
/// Smallest and largest share of oxygen in the air sent to the station
#define ATMOS_PLANT_MIN_OXYGEN 0.189
#define ATMOS_PLANT_MAX_OXYGEN 0.211
/// Largest share of gases other than oxygen and nitrogen in that air
#define ATMOS_PLANT_MAX_OTHER 0.001
/// Largest gap between a tank console's numbers and the measured ones, as a share of the tank's flow
#define ATMOS_PLANT_BOARD_ERROR 0.05
/// Kelvins that air may be warmer or colder than the gas the tanks start with
#define ATMOS_PLANT_MAX_TEMPERATURE_CHANGE 5
/// Largest tank room, in tiles, that is followed from its outlet
#define ATMOS_PLANT_MAX_TANK_TILES 60

/// Reads the station pipe's pressure ATMOS_PLANT_START_DELAY into the round, which is before the first test runs
GLOBAL_DATUM_INIT(atmos_plant_start_sample, /datum/atmos_plant_start_sample, new)

/datum/atmos_plant_start_sample
	/// Set once the pressure was read
	var/done = FALSE
	/// kPa in the station pipe, or null on a map without an air plant
	var/pressure

/datum/atmos_plant_start_sample/New()
	INVOKE_ASYNC(src, PROC_REF(sample))

/// Waits for the round to start and a little longer, then stores the pressure of the station pipe and sets `done`.
/datum/atmos_plant_start_sample/proc/sample()
	UNTIL(SSticker?.current_state >= GAME_STATE_PLAYING)
	sleep(ATMOS_PLANT_START_DELAY)
	var/datum/pipeline/station_pipe = atmos_plant_station_pipe()
	pressure = station_pipe?.air.return_pressure()
	done = TRUE

/// The pipe net with the most vents, which feeds the station's rooms, or null when none has ATMOS_PLANT_STATION_VENTS
/proc/atmos_plant_station_pipe()
	var/datum/pipeline/station_pipe
	var/most_vents = ATMOS_PLANT_STATION_VENTS - 1
	for(var/datum/pipeline/net as anything in SSair.pipenets)
		var/vents = 0
		for(var/obj/machinery/atmospherics/unary/vent_pump/vent in net.other_atmosmch)
			vents++
		if(vents > most_vents)
			most_vents = vents
			station_pipe = net
	return station_pipe

/// Whether the station has an air tank, and so an air plant
/proc/atmos_plant_expected()
	for(var/turf/simulated/floor/engine/air/tile in world)
		if(is_station_level(tile.z))
			return TRUE
	return FALSE

/// The station pipe starts the round with enough air, which the pressure tanks on it hold: nothing pumps before the round starts.
/datum/unit_test/atmos_plant_start_pressure

/datum/unit_test/atmos_plant_start_pressure/Run()
	var/datum/pipeline/station_pipe = atmos_plant_station_pipe()
	if(!station_pipe)
		if(atmos_plant_expected())
			TEST_FAIL("the station has an air tank, but no pipe net with [ATMOS_PLANT_STATION_VENTS] vents or more")
		return
	var/tanks = 0
	for(var/obj/machinery/atmospherics/unary/tank/air/tank in station_pipe.other_atmosmch)
		tanks++
	if(tanks < ATMOS_PLANT_START_TANKS)
		TEST_FAIL("[tanks] air pressure tanks are connected to the station pipe, expected at least [ATMOS_PLANT_START_TANKS]")

	var/datum/atmos_plant_start_sample/sample = GLOB.atmos_plant_start_sample
	var/deadline = world.time + ATMOS_PLANT_START_DELAY + 5 SECONDS
	UNTIL(sample.done || world.time > deadline)
	TEST_ASSERT(sample.done, "the station pipe's pressure was not read after the round start")
	TEST_ASSERT(sample.pressure >= ATMOS_PLANT_START_PRESSURE, "the station pipe had [sample.pressure] kPa [ATMOS_PLANT_START_DELAY / (1 SECONDS)] seconds into the round, expected at least [ATMOS_PLANT_START_PRESSURE]")

/// Finds the station's air plant by its pipes, sets up its second supply line and mends the faults on it
/datum/unit_test/atmos_plant
	abstract_type = /datum/unit_test/atmos_plant
	/// The pump that fills the station pipe
	var/obj/machinery/atmospherics/binary/pump/feed
	/// Every pipe net between the gas tanks and the feed pump
	var/list/datum/pipeline/plant_pipes = list()
	/// Pipe nets between the gas mixers and the air tank
	var/list/datum/pipeline/mixed_pipes = list()
	/// Tiles of the tank the feed pump draws from
	var/list/turf/air_tank = list()
	/// Tiles of the air tank and of the gas tanks its air is mixed from
	var/list/turf/tank_tiles = list()

/datum/unit_test/atmos_plant/Destroy()
	feed = null
	plant_pipes = null
	mixed_pipes = null
	air_tank = null
	tank_tiles = null
	return ..()

/// Finds the feed pump and the plant behind it. Returns the station pipe, or null on a map without an air plant or when a check failed.
/datum/unit_test/atmos_plant/proc/find_plant()
	var/datum/pipeline/station_pipe = atmos_plant_station_pipe()
	if(!station_pipe)
		if(atmos_plant_expected())
			TEST_FAIL("the station has an air tank, but no pipe net with [ATMOS_PLANT_STATION_VENTS] vents or more")
		return null
	for(var/obj/machinery/atmospherics/binary/pump/pump in station_pipe.other_atmosmch)
		if(!pump.on || pump.parent2 != station_pipe)
			continue
		if(feed)
			TEST_FAIL("more than one running pump fills the station pipe")
			return null
		feed = pump
	if(!feed)
		TEST_FAIL("no running pump fills the station pipe")
		return null
	trace_plant()
	if(!length(air_tank))
		TEST_FAIL("no running tank outlet leads to the station's feed pump")
		return null
	if(length(tank_tiles) <= length(air_tank))
		TEST_FAIL("no gas tank leads to the station's air tank")
		return null
	return station_pipe

/// Consoles of the tanks that have an outlet on the second supply line -> that outlet
/datum/unit_test/atmos_plant/proc/second_outlets()
	. = list()
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in SSmachines.get_by_type(/obj/machinery/computer/general_air_control/large_tank_control))
		var/obj/machinery/atmospherics/unary/vent_pump/outlet = console.second_output_ref?.resolve()
		if(outlet && is_station_level(outlet.z))
			.[console] = outlet

/// Closed valves between an outlet and the pipes of the plant in use
/datum/unit_test/atmos_plant/proc/closed_valves(obj/machinery/atmospherics/unary/vent_pump/outlet)
	. = list()
	var/list/datum/pipeline/nets = list(outlet.parent)
	// The list grows while it is walked.
	for(var/i = 1, i <= length(nets), i++)
		var/datum/pipeline/net = nets[i]
		if(net in plant_pipes)
			continue
		for(var/obj/machinery/atmospherics/binary/machine in net.other_atmosmch)
			var/obj/machinery/atmospherics/binary/valve/valve = machine
			if(istype(valve) && !valve.open)
				. |= valve
			nets |= machine.parent1
			nets |= machine.parent2

/// Whether the machine a fault marks is in the wrong state
/datum/unit_test/atmos_plant/proc/is_faulty(obj/effect/landmark/atmos_fault/fault)
	var/turf/tile = get_turf(fault)
	if(istype(fault, /obj/effect/landmark/atmos_fault/closed_valve))
		var/obj/machinery/atmospherics/binary/valve/valve = locate() in tile
		return !valve.open
	if(istype(fault, /obj/effect/landmark/atmos_fault/wrong_pressure))
		var/obj/machinery/atmospherics/binary/pump/pump = locate() in tile
		return pump.target_pressure != MAX_OUTPUT_PRESSURE
	if(istype(fault, /obj/effect/landmark/atmos_fault/wrong_filter))
		var/obj/machinery/atmospherics/trinary/filter/filter = locate() in tile
		return !filter.filter_type[/datum/gas/carbon_dioxide]
	if(istype(fault, /obj/effect/landmark/atmos_fault/loose_pipe))
		return !!(locate(/obj/item/pipe) in tile)
	if(istype(fault, /obj/effect/landmark/atmos_fault/empty_tank))
		var/obj/machinery/atmospherics/unary/tank/tank = locate() in tile
		// Gas left in the pipes flows back into the tank.
		tank.parent.reconcile_air()
		return tank.air_contents.return_pressure() < ONE_ATMOSPHERE
	if(istype(fault, /obj/effect/landmark/atmos_fault/waste_to_space))
		var/obj/machinery/atmospherics/binary/valve/valve = locate() in tile
		return valve.open
	TEST_FAIL("[fault.type] is not known to the test")

/// Puts the machine of a fault back in order
/datum/unit_test/atmos_plant/proc/mend(obj/effect/landmark/atmos_fault/fault)
	if(!is_faulty(fault))
		return
	var/turf/tile = get_turf(fault)
	if(istype(fault, /obj/effect/landmark/atmos_fault/closed_valve))
		var/obj/machinery/atmospherics/binary/valve/valve = locate() in tile
		valve.open()
	else if(istype(fault, /obj/effect/landmark/atmos_fault/wrong_pressure))
		var/obj/machinery/atmospherics/binary/pump/pump = locate() in tile
		pump.target_pressure = MAX_OUTPUT_PRESSURE
	else if(istype(fault, /obj/effect/landmark/atmos_fault/wrong_filter))
		var/obj/machinery/atmospherics/trinary/filter/filter = locate() in tile
		filter.filter_type = list(/datum/gas/carbon_dioxide = TRUE)
	else if(istype(fault, /obj/effect/landmark/atmos_fault/loose_pipe))
		var/obj/item/pipe/pipe = locate() in tile
		pipe.wrench_act(allocate(/mob/living/carbon/human), allocate(/obj/item/wrench))
	else if(istype(fault, /obj/effect/landmark/atmos_fault/empty_tank))
		var/obj/machinery/atmospherics/unary/tank/tank = locate() in tile
		// Pipes without gas are as cold as space, and the tank's amount of gas depends on its temperature.
		tank.air_contents.set_temperature(T20C)
		tank.fill_tank(tank.gas_type)
	else if(istype(fault, /obj/effect/landmark/atmos_fault/waste_to_space))
		var/obj/machinery/atmospherics/binary/valve/valve = locate() in tile
		valve.close()
	TEST_ASSERT(!is_faulty(fault), "[fault.type] at [AREACOORD(tile)] could not be mended")

/// The handover note lists the faults it left and no others, and no fault or pair of them changes the first supply line.
/datum/unit_test/atmos_plant/faults

/datum/unit_test/atmos_plant/faults/Run()
	if(!find_plant())
		return
	var/obj/item/paper/atmos_handover/note
	for(var/obj/item/paper/atmos_handover/paper in world)
		if(is_station_level(paper.z))
			TEST_ASSERT_NULL(note, "the station has more than one handover note")
			note = paper
	TEST_ASSERT_NOTNULL(note, "the station has no handover note")
	TEST_ASSERT(istype(get_area(note), /area/station/engineering/atmos) || istype(get_area(note), /area/planetoid/lazarus/engineering/atmos), "the handover note is at [AREACOORD(note)], outside of the atmospherics department")

	var/list/obj/effect/landmark/atmos_fault/faults = GLOB.atmos_faults.Copy()
	TEST_ASSERT(length(faults) > ATMOS_PLANT_ROUND_FAULTS, "the station has only [length(faults)] possible faults")
	var/round_faults = 0
	for(var/obj/effect/landmark/atmos_fault/fault as anything in faults)
		var/faulty = is_faulty(fault)
		round_faults += faulty
		if(faulty != !!findtext(note.info, fault.note))
			TEST_FAIL("[fault.type] is [faulty ? "on the station, but not on" : "not on the station, but on"] the handover note")
	TEST_ASSERT_EQUAL(round_faults, ATMOS_PLANT_ROUND_FAULTS, "faults at the round start")
	for(var/obj/effect/landmark/atmos_fault/fault as anything in faults)
		mend(fault)

	// A note made during the round, by an admin or a copier, leaves the plant alone.
	TEST_ASSERT(SSticker.HasRoundStarted(), "the round has not started")
	var/obj/item/paper/atmos_handover/late_note = allocate(/obj/item/paper/atmos_handover, get_turf(note))
	for(var/obj/effect/landmark/atmos_fault/fault as anything in faults)
		if(is_faulty(fault))
			TEST_FAIL("a note made during the round left [fault.type]")
		if(findtext(late_note.info, fault.note))
			TEST_FAIL("a note made during the round lists [fault.type]")

	var/healthy = first_line_state()
	for(var/i in 1 to length(faults))
		for(var/j in i to length(faults))
			var/obj/effect/landmark/atmos_fault/first = faults[i]
			var/obj/effect/landmark/atmos_fault/second = faults[j]
			var/gas_before = first_line_moles()
			if(!first.apply() || !is_faulty(first))
				TEST_FAIL("[first.type] could not be applied")
			if(first != second && (!second.apply() || !is_faulty(second)))
				TEST_FAIL("[second.type] could not be applied together with [first.type]")
			if(first.apply())
				TEST_FAIL("[first.type] was applied twice")
			var/gas_after = first_line_moles()
			if(!gas_before || abs(gas_after - gas_before) > gas_before * 0.0001)
				TEST_FAIL("[first.type] and [second.type] take the first supply line from [gas_before] to [gas_after] mol")
			if(first_line_state() != healthy)
				TEST_FAIL("[first.type] and [second.type] change the first supply line")
			mend(first)
			mend(second)
	if(first_line_state() != healthy)
		TEST_FAIL("mending the faults changed the first supply line")

/// Moles in the pipes and machines of the first supply line, as first_line_state() last found them
/datum/unit_test/atmos_plant/faults/proc/first_line_moles()
	. = 0
	for(var/datum/pipeline/net as anything in plant_pipes | feed.parent2)
		. += net.air.total_moles()
		for(var/datum/gas_mixture/air as anything in net.other_airs)
			. += air.total_moles()

/// Every pipe net and machine setting the air of the first supply line depends on, and which filters take plasma out of the waste
/datum/unit_test/atmos_plant/faults/proc/first_line_state()
	plant_pipes = list()
	mixed_pipes = list()
	air_tank = list()
	tank_tiles = list()
	trace_plant()
	var/list/state = list()
	for(var/datum/pipeline/net as anything in plant_pipes + feed.parent2)
		state += "net [net.UID()] of [length(net.members)]"
		for(var/obj/machinery/atmospherics/machine as anything in net.other_atmosmch)
			var/list/settings = list(machine.UID(), machine.on)
			for(var/setting in list("open", "target_pressure", "releasing", "max_transfer_joules", "internal_pressure_bound", "external_pressure_bound", "node1_concentration", "transfer_rate"))
				if(setting in machine.vars)
					settings += machine.vars[setting]
			state += settings.Join(" ")
	for(var/obj/machinery/atmospherics/trinary/filter/filter in SSair.atmos_machinery)
		if(is_station_level(filter.z) && filter.filter_type[/datum/gas/plasma])
			state += "plasma filter [filter.UID()] [filter.on]"
	return state.Join("\n")

/**
 * With many room vents open, the air plant sends the station enough clean air and makes at least as much as it sends:
 * with every fault on it and nobody working there, and twice as much with the second supply line set up.
 */
/datum/unit_test/atmos_plant/supply
	priority = TEST_LONGER
	/// Vent -> list of its `on`, `pressure_checks` and `external_pressure_bound` before the test opened it
	var/list/opened_vents = list()
	/// Machines that took air from the plant past the feed pump, turned off for the test
	var/list/stopped_machines = list()
	/// The air of the station before the test, put back in Destroy()
	var/datum/milla_safe/atmos_plant_save_air/saved

	/// Outlets of the second supply line the test turned on
	var/list/obj/machinery/atmospherics/unary/vent_pump/started_outlets = list()
	/// Valves of the second supply line the test opened
	var/list/obj/machinery/atmospherics/binary/valve/opened_valves = list()
	/// The feed pump's pressure before the test raised it
	var/feed_pressure
	/// Console of the air tank
	var/obj/machinery/computer/general_air_control/large_tank_control/air_console
	/// Consoles whose supply meter the test started
	var/list/obj/machinery/computer/general_air_control/large_tank_control/measured_consoles = list()

/datum/unit_test/atmos_plant/supply/Destroy()
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in measured_consoles)
		QDEL_NULL(console.supply_meter)
	measured_consoles = null
	air_console = null
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in opened_vents)
		var/list/settings = opened_vents[vent]
		vent.on = settings[1]
		vent.pressure_checks = settings[2]
		vent.external_pressure_bound = settings[3]
	for(var/obj/machinery/atmospherics/machine as anything in stopped_machines)
		machine.on = TRUE
	for(var/obj/machinery/atmospherics/unary/vent_pump/outlet as anything in started_outlets)
		outlet.on = FALSE
	for(var/obj/machinery/atmospherics/binary/valve/valve as anything in opened_valves)
		valve.close()
	if(feed_pressure)
		feed.target_pressure = feed_pressure
	if(saved?.done)
		var/datum/milla_safe/atmos_plant_restore_air/restore = new()
		restore.invoke_async(saved.turf_air, saved.pipe_air)
	saved = null
	opened_vents = null
	stopped_machines = null
	started_outlets = null
	opened_valves = null
	return ..()

/datum/unit_test/atmos_plant/supply/Run()
	var/datum/pipeline/station_pipe = find_plant()
	if(!station_pipe)
		return

	check_consoles()
	var/list/obj/machinery/atmospherics/unary/vent_pump/usable = list()
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent in station_pipe.other_atmosmch)
		if(vent.max_transfer_joules != /obj/machinery/atmospherics/unary/vent_pump::max_transfer_joules)
			TEST_FAIL("the room vent at [AREACOORD(vent)] moves up to [vent.max_transfer_joules] J per run, expected the default")
		if(length(usable) < ATMOS_PLANT_OPEN_VENTS && vent.on && vent.releasing && !vent.welded && !(vent.stat & (NOPOWER|BROKEN)))
			usable += vent
	TEST_ASSERT_EQUAL(length(usable), ATMOS_PLANT_OPEN_VENTS, "working vents on the station pipe")

	var/list/turf/changed_turfs = tank_tiles.Copy()
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in usable)
		var/area/room = get_area(vent)
		for(var/turf/simulated/tile in room)
			if(!tile.blocks_air)
				changed_turfs |= tile
	saved = new()
	saved.invoke_async(changed_turfs, plant_pipes + station_pipe)
	var/deadline = world.time + 30 SECONDS
	UNTIL(saved.done || world.time > deadline)
	TEST_ASSERT(saved.done, "the station's air was not saved")

	stop_other_users()
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in usable)
		opened_vents[vent] = list(vent.on, vent.pressure_checks, vent.external_pressure_bound)
		vent.pressure_checks = ONLY_CHECK_EXT_PRESSURE
		vent.external_pressure_bound = 50 * ONE_ATMOSPHERE

	for(var/obj/effect/landmark/atmos_fault/fault as anything in GLOB.atmos_faults)
		if(!is_faulty(fault) && !fault.apply())
			TEST_FAIL("[fault.type] could not be applied")
	var/list/second_outlets = second_outlets()
	TEST_ASSERT_EQUAL(length(second_outlets), 2, "tank consoles with an outlet on the second supply line")
	for(var/console, outlet in second_outlets)
		var/obj/machinery/atmospherics/unary/vent_pump/second_outlet = outlet
		if(second_outlet.on)
			TEST_FAIL("[second_outlet] is on before anybody turned it on")
	measure(station_pipe, ATMOS_PLANT_MIN_SUPPLY, "with every fault")
	for(var/obj/effect/landmark/atmos_fault/fault as anything in GLOB.atmos_faults)
		if(!is_faulty(fault))
			TEST_FAIL("[fault.type] went away without any work")

	set_up_second_line(second_outlets)
	check_alarms(second_outlets)
	measure(station_pipe, ATMOS_PLANT_MIN_SECOND_SUPPLY, "with the second line")

/// Every tank console of the world shows its tank, and only the one of the air tank shows the station pipe
/datum/unit_test/atmos_plant/supply/proc/check_consoles()
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in SSmachines.get_by_type(/obj/machinery/computer/general_air_control/large_tank_control))
		measured_consoles += console
		console.supply_meter = new(console.tank_start(), list(console.input_ref, console.output_ref, console.second_output_ref))
		var/list/data = console.ui_data()["supply"]
		if(!is_station_level(console.z))
			continue
		for(var/part in list("gas_in", "gas_out", "moles"))
			if(!(part in data))
				TEST_FAIL("[console] at [AREACOORD(console)] does not show [part]")
		if("feed_pressure" in data)
			TEST_ASSERT_NULL(air_console, "more than one tank console shows the station pipe")
			air_console = console
	TEST_ASSERT_NOTNULL(air_console, "no tank console shows the station pipe")
	TEST_ASSERT(air_console.feed_pump_ref.resolve() == feed, "[air_console] shows the pressure behind another pump")
	TEST_ASSERT_EQUAL(length(air_console.supply_meter.tiles & air_tank), length(air_tank), "tiles of the air tank [air_console] measures")
	TEST_ASSERT_EQUAL(length(air_console.supply_meter.tiles), length(air_tank), "tiles [air_console] measures")

/// No air alarm controls an outlet the station's air comes through
/datum/unit_test/atmos_plant/supply/proc/check_alarms(list/second_outlets)
	var/list/obj/machinery/atmospherics/unary/vent_pump/outlets = list()
	for(var/console, outlet in second_outlets)
		outlets |= outlet
	for(var/datum/pipeline/net as anything in plant_pipes)
		for(var/obj/machinery/atmospherics/unary/vent_pump/outlet in net.other_atmosmch)
			outlets |= outlet
	if(length(outlets) <= length(second_outlets))
		TEST_FAIL("the station's air plant has no outlet on the first supply line")
	for(var/obj/machinery/atmospherics/unary/vent_pump/outlet as anything in outlets)
		var/area/room = get_area(outlet)
		if(outlet in room.air_vents)
			TEST_FAIL("the air alarms of [room] control the tank outlet at [AREACOORD(outlet)]")

/// Does the work the handover note asks for
/datum/unit_test/atmos_plant/supply/proc/set_up_second_line(list/second_outlets)
	for(var/obj/effect/landmark/atmos_fault/fault as anything in GLOB.atmos_faults)
		// The gas of a full reserve tank would count as supply.
		if(!istype(fault, /obj/effect/landmark/atmos_fault/empty_tank))
			mend(fault)
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in second_outlets)
		var/obj/machinery/atmospherics/unary/vent_pump/outlet = second_outlets[console]
		var/listed = FALSE
		var/list/names = list()
		for(var/list/outlet_data as anything in console.ui_data()["outlets"])
			listed ||= outlet_data["uid"] == outlet.UID()
			names |= outlet_data["name"]
		if(!listed)
			TEST_FAIL("[console] does not list [outlet]")
		else if(length(names) != 2)
			TEST_FAIL("[console] shows its outlets under [length(names)] different names, expected 2")
		if(!(outlet.get_data()["name"] == DECLENT_RU_CAP(outlet, NOMINATIVE)))
			TEST_FAIL("[console] shows [outlet] as [outlet.get_data()["name"]]")
		TEST_ASSERT(get_turf(outlet) in tank_tiles, "[outlet] is not in a tank the station's air is made from")
		for(var/obj/machinery/atmospherics/binary/valve/valve as anything in closed_valves(outlet))
			if(!istype(valve, /obj/machinery/atmospherics/binary/valve/digital/second_line))
				TEST_FAIL("[valve.type] at [AREACOORD(valve)] closes the second supply line, and the handover note does not name it")
				continue
			opened_valves += valve
			valve.open()
		started_outlets += outlet
		outlet.update_params(list("power" = TRUE))
	feed_pressure = feed.target_pressure
	feed.target_pressure = ATMOS_PLANT_SECOND_FEED_PRESSURE
	plant_pipes = list()
	mixed_pipes = list()
	air_tank = list()
	tank_tiles = list()
	trace_plant()

/// Drains the station pipe through the open vents and checks how much air it gets then
/datum/unit_test/atmos_plant/supply/proc/measure(datum/pipeline/station_pipe, min_supply, state)
	var/deadline = world.time + ATMOS_PLANT_DRAIN_TIME
	UNTIL(station_pipe.air.return_pressure() < ATMOS_PLANT_DRAINED_PRESSURE || world.time > deadline)
	TEST_ASSERT(station_pipe.air.return_pressure() < feed.target_pressure, "[ATMOS_PLANT_OPEN_VENTS] open vents did not lower the station pipe's pressure")

	drain_feed_line()
	wait_for_runs(ATMOS_PLANT_SETTLE_RUNS)

	// The machines skip runs when the server lags, so the supply is counted per run and not by the clock.
	var/air_tank_start = turf_moles(air_tank)
	var/plant_start = plant_moles()
	var/feed_line_start = feed.parent1.air.return_pressure()
	var/list/moved = start_boards()
	var/runs = wait_for_runs(ATMOS_PLANT_MEASURED_RUNS, moved)

	var/seconds = runs * SSair.machinery_wait / (1 SECONDS)
	var/supply = (plant_start - plant_moles()) / seconds
	if(supply < min_supply)
		TEST_FAIL("[state]: the station pipe got [supply] mol/s with [ATMOS_PLANT_OPEN_VENTS] vents open, expected at least [min_supply]")
	var/air_tank_change = (turf_moles(air_tank) - air_tank_start) / seconds
	check_boards(moved, supply * seconds, station_pipe, state)
	log_world("[state]: [supply] mol/s to the station pipe, [air_tank_change] mol/s to the air tank, [feed_line_start] to [feed.parent1.air.return_pressure()] kPa before the feed pump, [station_pipe.air.return_pressure()] kPa after it")
	// A full air tank takes only what it lost, so its amount swings a little around the injector's limit.
	if(air_tank_change < -0.05 * supply)
		TEST_FAIL("[state]: the air tank lost [-air_tank_change] mol/s with [ATMOS_PLANT_OPEN_VENTS] vents open, so it runs empty")

	// The air tank is so large that a wrong mix would take hours to show in the air it gives.
	TEST_ASSERT(length(mixed_pipes), "no running injector fills the air tank")
	for(var/datum/pipeline/net as anything in mixed_pipes)
		check_mix(net, "the pipe into the air tank")
	check_mix(feed.parent1, "the pipe to the feed pump")
	check_mix(station_pipe, "the station pipe")
	for(var/datum/pipeline/net as anything in plant_pipes + station_pipe)
		var/pressure = net.air.return_pressure()
		if(pressure >= /obj/machinery/atmospherics/pipe/simple::fatigue_pressure)
			TEST_FAIL("a pipe net of the air plant with [length(net.members)] sections holds [pressure] kPa, and a pipe can burst from [/obj/machinery/atmospherics/pipe/simple::fatigue_pressure]")

/// Starts the supply meters of the station's tank consoles again. Returns console -> list of the moles in its tank, moved in, moved out and the states it showed.
/datum/unit_test/atmos_plant/supply/proc/start_boards()
	. = list()
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in measured_consoles)
		if(!is_station_level(console.z))
			continue
		QDEL_NULL(console.supply_meter)
		console.supply_meter = new(console.tank_start(), list(console.input_ref, console.output_ref, console.second_output_ref))
		.[console] = list(turf_moles(console.supply_meter.tiles), 0, 0, list())

/// Takes a sample for every console in `moved` and adds it up there
/datum/unit_test/atmos_plant/supply/proc/sample_boards(list/moved)
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in moved)
		var/datum/tank_supply_meter/meter = console.supply_meter
		meter.take_sample()
		var/list/sample = meter.samples[length(meter.samples)]
		moved[console][2] += sample[2]
		moved[console][3] += sample[3]
		var/list/states = moved[console][4]
		if(!length(states) || states[length(states)] != meter.state)
			states += meter.state

/// The consoles' flows match what happened to their tanks, and the air tank's console shows the supply and the station pipe
/datum/unit_test/atmos_plant/supply/proc/check_boards(list/moved, supplied, datum/pipeline/station_pipe, state)
	for(var/obj/machinery/computer/general_air_control/large_tank_control/console as anything in moved)
		var/list/board = moved[console]
		var/change = turf_moles(console.supply_meter.tiles) - board[1]
		var/flow = max(board[2], board[3])
		log_world("[state]: [console] counted [board[2]] mol in and [board[3]] mol out, its tank changed by [change] mol, shows [json_encode(console.supply_data())], went through [json_encode(board[4])]")
		if(abs(board[2] - board[3] - change) > max(1, ATMOS_PLANT_BOARD_ERROR * flow))
			TEST_FAIL("[state]: [console] counted [board[2]] mol in and [board[3]] mol out, but its tank changed by [change] mol")
		if(length(board[4]) > 3)
			TEST_FAIL("[state]: [console] keeps changing its mind: [json_encode(board[4])]")
	var/air_out = moved[air_console][3]
	if(abs(air_out - supplied) > ATMOS_PLANT_BOARD_ERROR * supplied)
		TEST_FAIL("[state]: [air_console] counted [air_out] mol out of the air tank, the station pipe got [supplied]")
	var/shown = air_console.supply_data()["feed_pressure"]
	if(abs(shown - station_pipe.air.return_pressure()) > 0.1)
		TEST_FAIL("[state]: [air_console] shows [shown] kPa in the station pipe, which holds [station_pipe.air.return_pressure()]")

/// Takes out the gas stored in the pipes to the feed pump, which would hide how much the tank outlets give
/datum/unit_test/atmos_plant/supply/proc/drain_feed_line()
	var/list/datum/pipeline/feed_line = list(feed.parent1)
	// The list grows while it is walked.
	for(var/i = 1, i <= length(feed_line), i++)
		var/datum/pipeline/net = feed_line[i]
		for(var/obj/machinery/atmospherics/binary/valve/valve in net.other_atmosmch)
			if(valve.open)
				feed_line |= valve.parent1
				feed_line |= valve.parent2
	for(var/datum/pipeline/net as anything in feed_line)
		var/stored_pressure = net.air.return_pressure()
		if(stored_pressure <= ATMOS_PLANT_FEED_LINE_PRESSURE)
			continue
		for(var/datum/gas_mixture/pipe_air as anything in net.other_airs + net.air)
			pipe_air.remove_ratio(1 - ATMOS_PLANT_FEED_LINE_PRESSURE / stored_pressure)

/// Waits until the atmos machines ran `wanted` times, with samples for the consoles in `moved` meanwhile. Returns how often they ran.
/datum/unit_test/atmos_plant/supply/proc/wait_for_runs(wanted, list/moved)
	var/first_run = SSair.machinery_tick
	var/deadline = world.time + 3 * wanted * SSair.machinery_wait
	while(SSair.machinery_tick < first_run + wanted && world.time <= deadline)
		sleep(moved ? SSmachines.wait : world.tick_lag)
		sample_boards(moved)
	. = SSair.machinery_tick - first_run
	TEST_ASSERT(. >= wanted, "the atmos machines ran only [.] times")

/// Follows the pipes from the feed pump back to the gas tanks
/datum/unit_test/atmos_plant/proc/trace_plant()
	plant_pipes += feed.parent1
	// The list grows while it is walked.
	for(var/i = 1, i <= length(plant_pipes), i++)
		var/datum/pipeline/net = plant_pipes[i]
		for(var/obj/machinery/atmospherics/machine as anything in net.other_atmosmch)
			if(istype(machine, /obj/machinery/atmospherics/binary/valve))
				var/obj/machinery/atmospherics/binary/valve/valve = machine
				if(valve.open)
					plant_pipes |= valve.parent1
					plant_pipes |= valve.parent2
			else if(istype(machine, /obj/machinery/atmospherics/binary))
				var/obj/machinery/atmospherics/binary/binary = machine
				if(binary.on && binary.parent2 == net)
					plant_pipes |= binary.parent1
			else if(istype(machine, /obj/machinery/atmospherics/trinary/mixer))
				var/obj/machinery/atmospherics/trinary/mixer/mixer = machine
				if(mixer.on && mixer.parent3 == net)
					plant_pipes |= mixer.parent1
					plant_pipes |= mixer.parent2
			else if(istype(machine, /obj/machinery/atmospherics/unary/vent_pump))
				var/obj/machinery/atmospherics/unary/vent_pump/outlet = machine
				if(outlet.on && !outlet.releasing)
					add_tank(get_turf(outlet))

/// Adds the tank room around an outlet; the first one is the air tank, and the pipes that fill it are followed too
/datum/unit_test/atmos_plant/proc/add_tank(turf/outlet_turf)
	if(outlet_turf in tank_tiles)
		return
	var/list/turf/tank = list(outlet_turf)
	for(var/i = 1, i <= length(tank) && length(tank) < ATMOS_PLANT_MAX_TANK_TILES, i++)
		var/turf/tile = tank[i]
		for(var/direction in GLOB.cardinal)
			var/turf/simulated/next = get_step(tile, direction)
			if(istype(next) && tile.CanAtmosPass(direction) && next.CanAtmosPass(REVERSE_DIR(direction)))
				tank |= next
	tank_tiles |= tank
	if(length(air_tank))
		return
	air_tank = tank
	for(var/turf/tile as anything in tank)
		for(var/obj/machinery/atmospherics/unary/outlet_injector/injector in tile)
			if(injector.on && injector.parent)
				plant_pipes |= injector.parent
				mixed_pipes |= injector.parent
				if(!injector.external_pressure_bound)
					TEST_FAIL("the injector at [AREACOORD(injector)] never stops filling the air tank, which empties the gas tanks without any demand")

/// Turns off the pumps that send the plant's air anywhere but to the station pipe, so that air is not counted as supply
/datum/unit_test/atmos_plant/supply/proc/stop_other_users()
	for(var/datum/pipeline/net as anything in plant_pipes)
		for(var/obj/machinery/atmospherics/binary/binary in net.other_atmosmch)
			if(binary == feed || !binary.on || istype(binary, /obj/machinery/atmospherics/binary/valve))
				continue
			if(binary.parent1 == net && !(binary.parent2 in plant_pipes))
				binary.on = FALSE
				stopped_machines += binary

/// Moles in the plant's tanks and pipes
/datum/unit_test/atmos_plant/supply/proc/plant_moles()
	. = turf_moles(tank_tiles)
	for(var/datum/pipeline/net as anything in plant_pipes)
		. += net.air.total_moles()
		for(var/datum/gas_mixture/machine_air as anything in net.other_airs)
			. += machine_air.total_moles()

/// Moles in the air of the turfs
/datum/unit_test/atmos_plant/supply/proc/turf_moles(list/turf/tiles)
	. = 0
	for(var/turf/tile as anything in tiles)
		var/datum/gas_mixture/air = tile.get_air()
		. += air.total_moles()

/// Fails unless the pipe holds breathable air and nothing else
/datum/unit_test/atmos_plant/supply/proc/check_mix(datum/pipeline/net, label)
	var/total = net.air.total_moles()
	if(total <= 0)
		TEST_FAIL("[label] is empty")
		return
	if(abs(net.air.temperature() - T20C) > ATMOS_PLANT_MAX_TEMPERATURE_CHANGE)
		TEST_FAIL("[label] holds air at [net.air.temperature()] K")
	var/oxygen = net.air.moles[/datum/gas/oxygen] / total
	if(oxygen < ATMOS_PLANT_MIN_OXYGEN || oxygen > ATMOS_PLANT_MAX_OXYGEN)
		TEST_FAIL("[label] holds [oxygen * 100]% of oxygen")
	var/other = 1 - oxygen - net.air.moles[/datum/gas/nitrogen] / total
	if(other > ATMOS_PLANT_MAX_OTHER)
		TEST_FAIL("[label] holds [other * 100]% of gases other than oxygen and nitrogen")

/// Copies the air of turfs and pipe nets at one instant, between MILLA ticks
/datum/milla_safe/atmos_plant_save_air
	/// Set once on_run() has copied everything
	var/done = FALSE
	/// Turf -> copy of its air
	var/list/turf_air = list()
	/// Gas mixture of a pipe net or of a machine on it -> copy of it
	var/list/pipe_air = list()

/datum/milla_safe/atmos_plant_save_air/on_run(list/turfs, list/nets)
	for(var/turf/tile as anything in turfs)
		var/datum/gas_mixture/copy = new()
		copy.copy_from(get_turf_air(tile))
		turf_air[tile] = copy
	for(var/datum/pipeline/net as anything in nets)
		for(var/datum/gas_mixture/mix as anything in net.other_airs + net.air)
			var/datum/gas_mixture/copy = new()
			copy.copy_from(mix)
			pipe_air[mix] = copy
	done = TRUE

/// Puts back what `/datum/milla_safe/atmos_plant_save_air` copied
/datum/milla_safe/atmos_plant_restore_air

/datum/milla_safe/atmos_plant_restore_air/on_run(list/turf_air, list/pipe_air)
	for(var/turf/tile as anything in turf_air)
		set_turf_air(tile, turf_air[tile])
	for(var/datum/gas_mixture/mix as anything in pipe_air)
		mix.copy_from(pipe_air[mix])

#undef ATMOS_PLANT_STATION_VENTS
#undef ATMOS_PLANT_START_DELAY
#undef ATMOS_PLANT_START_PRESSURE
#undef ATMOS_PLANT_START_TANKS
#undef ATMOS_PLANT_OPEN_VENTS
#undef ATMOS_PLANT_DRAINED_PRESSURE
#undef ATMOS_PLANT_DRAIN_TIME
#undef ATMOS_PLANT_FEED_LINE_PRESSURE
#undef ATMOS_PLANT_SETTLE_RUNS
#undef ATMOS_PLANT_MEASURED_RUNS
#undef ATMOS_PLANT_MIN_SUPPLY
#undef ATMOS_PLANT_MIN_SECOND_SUPPLY
#undef ATMOS_PLANT_SECOND_FEED_PRESSURE
#undef ATMOS_PLANT_ROUND_FAULTS
#undef ATMOS_PLANT_MIN_OXYGEN
#undef ATMOS_PLANT_MAX_OXYGEN
#undef ATMOS_PLANT_MAX_OTHER
#undef ATMOS_PLANT_BOARD_ERROR
#undef ATMOS_PLANT_MAX_TEMPERATURE_CHANGE
#undef ATMOS_PLANT_MAX_TANK_TILES
