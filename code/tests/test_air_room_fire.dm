/// Game time each room fire burns for.
#define ROOM_FIRE_RUN_TIME (5 SECONDS)
/// Largest relative difference from a pinned value, or between the two cycle rates, that still passes.
#define ROOM_FIRE_TOLERANCE 0.02
/// Smallest tolerance, in moles or kelvin, for a quantity pinned at 0.
#define ROOM_FIRE_FLOOR 0.001
/// How many times a fire burns at one rate before a reading that missed ROOM_FIRE_RUN_TIME fails the test.
#define ROOM_FIRE_ATTEMPTS 3

/**
 * Three sealed 3x3 rooms in the test room hold a plasma, a hydrogen and a tritium fire, which burn through SSair and
 * MILLA for 5 game seconds with the air cycle at 0.1 s, then again from the same start at 0.2 s. Each fire's fuel and
 * oxygen used, CO2 and water made and mean temperature must be within 2 % of `pinned_rows()` at both rates and within
 * 2 % between the rates: MILLA scales each reaction to the game time its tick covers. Each fire still has fuel
 * at the end, so the result depends on how fast it burns per game second.
 *
 * The 5 s are counted in MILLA ticks, not on the clock: the air is read right after the first tick whose spawn is 5 s
 * of game time after the spawn of the last tick before the air was set, which is the game time the reactions covered.
 *
 * With `GAS_REACTION_TABLE_PRINT` defined, the test logs the 0.1 s results as `PINNED_ROW\tair_room_fire\t<row>`,
 * in the table's own syntax: the pinned values come from that print, never typed by hand.
 */
/datum/unit_test/room_test/air_room_fire
	/// The turfs of each fire's room, by fire name.
	var/list/rooms = list()
	/// Coordinates (list(x, y, z)) and type of each turf the test turned into a wall.
	var/list/walled = list()

/datum/unit_test/room_test/air_room_fire/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	var/x0 = bottom_left.x - 1
	var/y0 = bottom_left.y - 1
	var/z = bottom_left.z
	TEST_ASSERT(run_loc_floor_top_right.x >= x0 + 11 && run_loc_floor_top_right.y >= y0 + 3, "the test room is too small for three fire rooms")
	TEST_ASSERT(iswallturf(locate(x0 - 1, y0, z)) && iswallturf(locate(x0, y0 - 1, z)) && !iswallturf(locate(x0, y0, z)), "the test room's corner is not one tile below and left of the bottom left landmark")

	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New().
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/list/fires = fires()
	var/list/failures = list()
	var/saved_wait = SSair.self_wait
	build_rooms(x0, y0, z, fires)
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)

	var/list/results = list()
	for(var/wait in list(0.1 SECONDS, 0.2 SECONDS))
		results["[wait]"] = burn(fires, wait, failures)
	SSair.self_wait = saved_wait
	tear_down()
	if(length(failures))
		TEST_FAIL(jointext(failures, "\n"))
		return

	var/list/pinned = pinned_rows()
	var/list/fast = results["[0.1 SECONDS]"]
	var/list/slow = results["[0.2 SECONDS]"]
	for(var/name in fires)
#ifdef GAS_REACTION_TABLE_PRINT
		log_world("PINNED_ROW\tair_room_fire\t[table_row(name, fast[name])]")
		log_world("ROOM_FIRE_AT_0.2_S\tair_room_fire\t[table_row(name, slow[name])]")
#endif
		if(!(name in pinned))
			failures += "[name]: no pinned row"
			continue
		var/list/row = pinned[name]
		if(!(fast[name]["fuel left"] > 0))
			failures += "[name]: burned out within 5 s, so the rate per game second is not checked"
		for(var/quantity in row)
			check("[name] at 0.1 s", quantity, row[quantity], fast[name][quantity], failures)
			check("[name] at 0.2 s", quantity, row[quantity], slow[name][quantity], failures)
			check("[name] at 0.2 s against 0.1 s", quantity, fast[name][quantity], slow[name][quantity], failures)
	for(var/name in pinned)
		if(!(name in fires))
			failures += "[name]: pinned, but no such fire"
	if(length(failures))
		TEST_FAIL("room fires moved:\n[jointext(failures, "\n")]")

/// Walls the three rooms off from each other and from the rest of the test room: x0 .. x0 + 2, x0 + 4 .. x0 + 6 and x0 + 8 .. x0 + 10, y0 .. y0 + 2.
/datum/unit_test/room_test/air_room_fire/proc/build_rooms(x0, y0, z, list/fires)
	var/list/wall_turfs = list()
	var/room_x = x0
	for(var/name in fires)
		rooms[name] = block(locate(room_x, y0, z), locate(room_x + 2, y0 + 2, z))
		for(var/dy in 0 to 3)
			wall_turfs |= locate(room_x + 3, y0 + dy, z)
		for(var/dx in 0 to 2)
			wall_turfs |= locate(room_x + dx, y0 + 3, z)
		room_x += 4
	for(var/turf/wall_turf as anything in wall_turfs)
		walled += list(list(wall_turf.x, wall_turf.y, wall_turf.z, wall_turf.type))
		wall_turf.ChangeTurf(/turf/simulated/wall/indestructible)

/**
 * Burns every fire with SSair cycling every `wait` and returns what each fire did, by fire name. Only a reading that
 * covers exactly ROOM_FIRE_RUN_TIME counts: after a cycle late by a server tick the reactions covered more game time,
 * or, clamped at `milla_max_tick_time`, less. Such a reading is dropped and the fire burns again from the start.
 */
/datum/unit_test/room_test/air_room_fire/proc/burn(list/fires, wait, list/failures)
	SSair.self_wait = wait
	var/list/missed = list()
	for(var/attempt in 1 to ROOM_FIRE_ATTEMPTS)
		var/datum/milla_safe/air_room_fire_read/reader = burn_once(fires, wait, failures)
		if(!reader)
			return
		if(abs(reader.covered - ROOM_FIRE_RUN_TIME) < 0.01)
			return reader.results
		missed += "[reader.covered / 10] s"
	failures += "at [wait / 10] s: no reading covered exactly [ROOM_FIRE_RUN_TIME / 10] s of ticks in [ROOM_FIRE_ATTEMPTS] tries ([jointext(missed, ", ")]), the air cycle kept running late"

/// Sets every fire's air and burns it until the ticks since cover ROOM_FIRE_RUN_TIME. Returns the reader, or null after adding a failure.
/datum/unit_test/room_test/air_room_fire/proc/burn_once(list/fires, wait, list/failures)
	var/deadline = world.time + 10 SECONDS
	// Two ticks at the new rate before the fire starts.
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	clear_hotspots()

	var/datum/milla_safe/air_room_fire_set/setter = new()
	setter.invoke_async(rooms, fires)
	UNTIL(setter.done || world.time > deadline)
	if(!setter.done)
		failures += "at [wait / 10] s: the fire air was never set"
		return

	var/datum/milla_safe/air_room_fire_read/reader = new()
	reader.start_spawn = setter.start_spawn
	deadline = world.time + ROOM_FIRE_RUN_TIME + 20 SECONDS
	// One read per finished tick at most: the reader runs at once while MILLA is idle and after the tick otherwise.
	while(!reader.done && world.time < deadline)
		reader.ran = FALSE
		reader.invoke_async(rooms, fires)
		UNTIL(reader.ran || world.time > deadline)
		if(!reader.done)
			stoplag()
	if(!reader.done)
		failures += "at [wait / 10] s: MILLA did not cover [ROOM_FIRE_RUN_TIME / 10] s of ticks in time"
		return
	return reader

/// Deletes the hotspots of every test room and takes its tiles off the lists of SSair.
/datum/unit_test/room_test/air_room_fire/proc/clear_hotspots()
	for(var/name in rooms)
		for(var/turf/simulated/room_turf in rooms[name])
			QDEL_NULL(room_turf.active_hotspot)
			SSair.hotspots -= room_turf
			SSair.new_hotspots?.Remove(room_turf)

/// Puts back normal air, the floors and the cycle rate.
/datum/unit_test/room_test/air_room_fire/proc/tear_down()
	clear_hotspots()
	var/list/normal_air = list()
	for(var/name in rooms)
		normal_air[name] = list(/datum/gas/oxygen, T20C, list(/datum/gas/oxygen = MOLES_O2STANDARD, /datum/gas/nitrogen = MOLES_N2STANDARD))
	var/datum/milla_safe/air_room_fire_set/setter = new()
	setter.invoke_async(rooms, normal_air)
	var/deadline = world.time + 10 SECONDS
	UNTIL(setter.done || world.time > deadline)
	// A tick that ran before the reset still reports the fires as hot and burning, so the next test would see hotspots.
	var/settle_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= settle_tick + 2 || world.time > deadline)
	clear_hotspots()
	for(var/list/place in walled)
		var/turf/wall_turf = locate(place[1], place[2], place[3])
		wall_turf.ChangeTurf(place[4])
	walled.Cut()

/// Adds a line to `failures` when `got` is further from `expected` than the tolerance; `what` and `quantity` name the value.
/datum/unit_test/room_test/air_room_fire/proc/check(what, quantity, expected, got, list/failures)
	var/tolerance = max(abs(expected) * ROOM_FIRE_TOLERANCE, ROOM_FIRE_FLOOR)
	if(!(abs(got - expected) <= tolerance))
		failures += "[what]: [quantity] expected [num2text(expected, 9)] got [num2text(got, 9)]"

/// The table row for one fire's results, in the table's syntax.
/datum/unit_test/room_test/air_room_fire/proc/table_row(name, list/result)
	var/list/parts = list()
	for(var/quantity in list("fuel used", "oxygen used", "co2 made", "water made", "temperature"))
		parts += "\"[quantity]\" = [num2text(result[quantity], 9)]"
	return "\"[name]\" = list([jointext(parts, ", ")]),"

/**
 * The fires, as name = list(fuel, temperature, gases on each of the room's 9 tiles). Each still burns after 5 seconds,
 * so its result depends on how much reacts per game second; tritium is oxygen-limited for that, since a tritium fire
 * with oxygen to spare halves its fuel every tick and is out within 3 seconds.
 */
/datum/unit_test/room_test/air_room_fire/proc/fires()
	return list(
		"plasma" = list(/datum/gas/plasma, 500, list(/datum/gas/plasma = 2, /datum/gas/oxygen = 20, /datum/gas/nitrogen = 80)),
		"hydrogen" = list(/datum/gas/hydrogen, 900, list(/datum/gas/hydrogen = 2, /datum/gas/oxygen = 20, /datum/gas/nitrogen = 80)),
		"tritium" = list(/datum/gas/tritium, 500, list(/datum/gas/tritium = 5, /datum/gas/oxygen = 2, /datum/gas/nitrogen = 100)),
	)

/// What the test measured at 0.1 s on 2d9426c800, from its print mode: the room's totals over its 9 tiles and its mean temperature.
/datum/unit_test/room_test/air_room_fire/proc/pinned_rows()
	return list(
		"plasma" = list("fuel used" = 1.04699135, "oxygen used" = 0.418838501, "co2 made" = 0.785245776, "water made" = 0.261748552, "temperature" = 647.433716),
		"hydrogen" = list("fuel used" = 15.9544983, "oxygen used" = 7.97718811, "co2 made" = 0, "water made" = 15.9544983, "temperature" = 3051.43164),
		"tritium" = list("fuel used" = 14.3032379, "oxygen used" = 7.15162468, "co2 made" = 0, "water made" = 14.3032389, "temperature" = 2595.36963),
	)

/// Sets each fire's air on its room's tiles with no hotspot, and records the spawn of the last MILLA tick before it.
/datum/milla_safe/air_room_fire_set
	/// TRUE once on_run() has set every room's air.
	var/done = FALSE
	/// SSair.last_milla_spawn when the air was set: the next tick reacts it for the game time since then.
	var/start_spawn

/datum/milla_safe/air_room_fire_set/on_run(list/rooms, list/fires)
	start_spawn = SSair.last_milla_spawn
	var/list/fire_air = list()
	for(var/name in fires)
		var/list/fire = fires[name]
		var/datum/gas_mixture/air = new()
		for(var/gas_id, amount in fire[3])
			air.moles[gas_id] = amount
		air.private_temperature = fire[2]
		fire_air[name] = air
	for(var/name in rooms)
		for(var/turf/room_turf in rooms[name])
			var/datum/gas_mixture/bound_to_turf/turf_air = get_turf_air(room_turf)
			turf_air.copy_from(fire_air[name])
			// Written now, not with the bound mixtures, so the next tick reacts it whatever stage the cycle is at.
			turf_air.private_unsafe_write()
			turf_air.dirty = FALSE
			set_tile_atmos(room_turf, hotspot_temperature = 0, hotspot_volume = 0)
	done = TRUE

/// Once the ticks since `start_spawn` cover ROOM_FIRE_RUN_TIME, reads what each fire used and made.
/datum/milla_safe/air_room_fire_read
	/// TRUE once on_run() has run; the test clears it before each invoke_async() call.
	var/ran = FALSE
	/// TRUE once a run found ROOM_FIRE_RUN_TIME covered and filled `results`
	var/done = FALSE
	/// The setter's `start_spawn`, copied here by the test before the first run.
	var/start_spawn
	/// The game time the ticks since `start_spawn` covered at the reading, in deciseconds.
	var/covered
	/// Fire name -> quantity -> value.
	var/list/results

/datum/milla_safe/air_room_fire_read/on_run(list/rooms, list/fires)
	ran = TRUE
	if(done)
		return
	covered = SSair.last_milla_spawn - start_spawn
	if(covered < ROOM_FIRE_RUN_TIME)
		return
	results = list()
	for(var/name in rooms)
		var/list/fire = fires[name]
		var/fuel = fire[1]
		var/list/start_gases = fire[3]
		var/list/totals = list()
		var/temperature = 0
		var/list/room_turfs = rooms[name]
		for(var/turf/room_turf in room_turfs)
			var/datum/gas_mixture/air = get_turf_air(room_turf)
			for(var/gas_id, amount in air.moles)
				totals[gas_id] += amount
			temperature += air.private_temperature / length(room_turfs)
		var/tiles = length(room_turfs)
		results[name] = list(
			"fuel used" = start_gases[fuel] * tiles - totals[fuel],
			"fuel left" = totals[fuel],
			"oxygen used" = start_gases[/datum/gas/oxygen] * tiles - totals[/datum/gas/oxygen],
			"co2 made" = totals[/datum/gas/carbon_dioxide] - start_gases[/datum/gas/carbon_dioxide] * tiles,
			"water made" = totals[/datum/gas/water_vapor] - start_gases[/datum/gas/water_vapor] * tiles,
			"temperature" = temperature,
		)
	done = TRUE

#undef ROOM_FIRE_RUN_TIME
#undef ROOM_FIRE_TOLERANCE
#undef ROOM_FIRE_FLOOR
#undef ROOM_FIRE_ATTEMPTS
