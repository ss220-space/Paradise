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
/// Runs of the atmos machines the supply is measured over: 45 seconds
#define ATMOS_PLANT_MEASURED_RUNS 180
/// Fewest moles per second the station pipe has to get with ATMOS_PLANT_OPEN_VENTS open
#define ATMOS_PLANT_MIN_SUPPLY 120
/// Smallest and largest share of oxygen in the air sent to the station
#define ATMOS_PLANT_MIN_OXYGEN 0.189
#define ATMOS_PLANT_MAX_OXYGEN 0.211
/// Largest share of gases other than oxygen and nitrogen in that air
#define ATMOS_PLANT_MAX_OTHER 0.001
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

/// With many room vents open, the air plant sends the station enough clean air and makes at least as much as it sends.
/datum/unit_test/atmos_plant_supply
	priority = TEST_LONGER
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
	/// Vent -> list of its `on`, `pressure_checks` and `external_pressure_bound` before the test opened it
	var/list/opened_vents = list()
	/// Machines that took air from the plant past the feed pump, turned off for the test
	var/list/stopped_machines = list()
	/// The air of the station before the test, put back in Destroy()
	var/datum/milla_safe/atmos_plant_save_air/saved

/datum/unit_test/atmos_plant_supply/Destroy()
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in opened_vents)
		var/list/settings = opened_vents[vent]
		vent.on = settings[1]
		vent.pressure_checks = settings[2]
		vent.external_pressure_bound = settings[3]
	for(var/obj/machinery/atmospherics/machine as anything in stopped_machines)
		machine.on = TRUE
	if(saved?.done)
		var/datum/milla_safe/atmos_plant_restore_air/restore = new()
		restore.invoke_async(saved.turf_air, saved.pipe_air)
	saved = null
	feed = null
	opened_vents = null
	stopped_machines = null
	plant_pipes = null
	mixed_pipes = null
	air_tank = null
	tank_tiles = null
	return ..()

/datum/unit_test/atmos_plant_supply/Run()
	var/datum/pipeline/station_pipe = atmos_plant_station_pipe()
	if(!station_pipe)
		if(atmos_plant_expected())
			TEST_FAIL("the station has an air tank, but no pipe net with [ATMOS_PLANT_STATION_VENTS] vents or more")
		return
	for(var/obj/machinery/atmospherics/binary/pump/pump in station_pipe.other_atmosmch)
		if(pump.on && pump.parent2 == station_pipe)
			TEST_ASSERT_NULL(feed, "more than one running pump fills the station pipe")
			feed = pump
	TEST_ASSERT_NOTNULL(feed, "no running pump fills the station pipe")
	trace_plant()
	TEST_ASSERT(length(air_tank), "no running tank outlet leads to the station's feed pump")
	TEST_ASSERT(length(tank_tiles) > length(air_tank), "no gas tank leads to the station's air tank")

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

	deadline = world.time + ATMOS_PLANT_DRAIN_TIME
	UNTIL(station_pipe.air.return_pressure() < ATMOS_PLANT_DRAINED_PRESSURE || world.time > deadline)
	TEST_ASSERT(station_pipe.air.return_pressure() < feed.target_pressure, "[ATMOS_PLANT_OPEN_VENTS] open vents did not lower the station pipe's pressure")

	// The machines skip runs when the server lags, so the supply is counted per run and not by the clock.
	var/first_run = SSair.machinery_tick
	var/air_tank_start = turf_moles(air_tank)
	var/plant_start = plant_moles()
	deadline = world.time + 3 * ATMOS_PLANT_MEASURED_RUNS * SSair.machinery_wait
	UNTIL(SSair.machinery_tick >= first_run + ATMOS_PLANT_MEASURED_RUNS || world.time > deadline)
	var/runs = SSair.machinery_tick - first_run
	TEST_ASSERT(runs >= ATMOS_PLANT_MEASURED_RUNS, "the atmos machines ran only [runs] times")

	var/seconds = runs * SSair.machinery_wait / (1 SECONDS)
	var/supply = (plant_start - plant_moles()) / seconds
	if(supply < ATMOS_PLANT_MIN_SUPPLY)
		TEST_FAIL("the station pipe got [supply] mol/s with [ATMOS_PLANT_OPEN_VENTS] vents open, expected at least [ATMOS_PLANT_MIN_SUPPLY]")
	var/air_tank_change = (turf_moles(air_tank) - air_tank_start) / seconds
	// A full air tank takes only what it lost, so its amount swings a little around the injector's limit.
	if(air_tank_change < -0.05 * supply)
		TEST_FAIL("the air tank lost [-air_tank_change] mol/s with [ATMOS_PLANT_OPEN_VENTS] vents open, so it runs empty")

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

/// Follows the pipes from the feed pump back to the gas tanks
/datum/unit_test/atmos_plant_supply/proc/trace_plant()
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
/datum/unit_test/atmos_plant_supply/proc/add_tank(turf/outlet_turf)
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
/datum/unit_test/atmos_plant_supply/proc/stop_other_users()
	for(var/datum/pipeline/net as anything in plant_pipes)
		for(var/obj/machinery/atmospherics/binary/binary in net.other_atmosmch)
			if(binary == feed || !binary.on || istype(binary, /obj/machinery/atmospherics/binary/valve))
				continue
			if(binary.parent1 == net && !(binary.parent2 in plant_pipes))
				binary.on = FALSE
				stopped_machines += binary

/// Moles in the plant's tanks and pipes
/datum/unit_test/atmos_plant_supply/proc/plant_moles()
	. = turf_moles(tank_tiles)
	for(var/datum/pipeline/net as anything in plant_pipes)
		. += net.air.total_moles()
		for(var/datum/gas_mixture/machine_air as anything in net.other_airs)
			. += machine_air.total_moles()

/// Moles in the air of the turfs
/datum/unit_test/atmos_plant_supply/proc/turf_moles(list/turf/tiles)
	. = 0
	for(var/turf/tile as anything in tiles)
		var/datum/gas_mixture/air = tile.get_air()
		. += air.total_moles()

/// Fails unless the pipe holds breathable air and nothing else
/datum/unit_test/atmos_plant_supply/proc/check_mix(datum/pipeline/net, label)
	var/total = net.air.total_moles()
	if(total <= 0)
		TEST_FAIL("[label] is empty")
		return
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
#undef ATMOS_PLANT_MEASURED_RUNS
#undef ATMOS_PLANT_MIN_SUPPLY
#undef ATMOS_PLANT_MIN_OXYGEN
#undef ATMOS_PLANT_MAX_OXYGEN
#undef ATMOS_PLANT_MAX_OTHER
#undef ATMOS_PLANT_MAX_TANK_TILES
