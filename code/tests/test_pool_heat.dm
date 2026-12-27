/// Moles of nitrogen in the exchanger's side of the pipe at the start of a check
#define POOL_HEAT_TEST_PIPE_MOLES 1000
/// Share of the heat moved, and joules, by which a balance may be off: the numbers are 32-bit floats
#define POOL_HEAT_TEST_BALANCE_TOLERANCE 0.001
#define POOL_HEAT_TEST_ROUNDING 10
/// Share by which passes of different lengths may differ after the same game time
#define POOL_HEAT_TEST_RATE_TOLERANCE 0.02

/// Shared setup of the tests that heat a pool: heat sums of the water and of plain gas mixtures over it
/datum/unit_test/room_test/water_pool/heat
	abstract_type = /datum/unit_test/room_test/water_pool/heat

/// Leaves the pool with `litres` at `temperature` and nothing carried over
/datum/unit_test/room_test/water_pool/heat/proc/fill_pool(datum/water_pool/pool, litres, temperature)
	pool.take_water(pool.capacity())
	pool.litres_rest = 0
	pool.temperature = temperature
	pool.add_water(litres, temperature)

/// Heat of the water counted from boiling, in joules: near it the sum doesn't round away what a pass moves
/datum/unit_test/room_test/water_pool/heat/proc/water_heat(datum/water_pool/pool)
	return POOL_SPECIFIC_HEAT * pool.litres * ((pool.temperature - T100C) + pool.temperature_rest) + pool.boiling_heat

/// Fails unless two amounts of heat are the same within rounding
/datum/unit_test/room_test/water_pool/heat/proc/expect_heat(found, expected, label)
	if(abs(found - expected) > abs(expected) * POOL_HEAT_TEST_BALANCE_TOLERANCE + POOL_HEAT_TEST_ROUNDING)
		TEST_FAIL("[label]: [found] J, expected [expected] J")

/// A tile's worth of nitrogen and vapor, in no turf
/datum/unit_test/room_test/water_pool/heat/proc/make_air(temperature = T20C, vapor = 0)
	RETURN_TYPE(/datum/gas_mixture)
	var/datum/gas_mixture/air = new()
	fill_air(air, MOLES_CELLSTANDARD, temperature)
	air.set_gas(/datum/gas/water_vapor, vapor)
	return air

/datum/unit_test/room_test/water_pool/heat/proc/fill_air(datum/gas_mixture/air, moles, temperature)
	for(var/gas_path in subtypesof(/datum/gas))
		air.set_gas(gas_path, 0)
	air.set_gas(/datum/gas/nitrogen, moles)
	air.set_temperature(temperature)

/// A pool heat exchanger trades heat between its pipe and the pool next to it
/datum/unit_test/room_test/water_pool/heat/exchanger
	/// The machine under test
	var/obj/machinery/atmospherics/unary/pool_heat_exchanger/exchanger
	/// The pool turf next to it
	var/turf/simulated/floor/pool/tile

/datum/unit_test/room_test/water_pool/heat/exchanger/Destroy()
	exchanger = null
	tile = null
	return ..()

/datum/unit_test/room_test/water_pool/heat/exchanger/Run()
	exchanger = allocate(/obj/machinery/atmospherics/unary/pool_heat_exchanger)
	exchanger.setDir(NORTH)
	exchanger.initialize_directions = NORTH
	// Two pipes, since a pipe left with nothing connected deletes itself
	for(var/distance in 1 to 2)
		var/turf/start = run_loc_floor_bottom_left
		var/obj/machinery/atmospherics/pipe/simple/pipe = allocate(/obj/machinery/atmospherics/pipe/simple/visible, locate(start.x, start.y + distance, start.z))
		pipe.dir = NORTH
		pipe.initialize_directions = NORTH | SOUTH
		pipe.atmos_init()
	exchanger.initialize_atmos_network()
	TEST_ASSERT(exchanger.parent, "the exchanger didn't join the pipe it faces")
	tile = place(1)

	check_balance()
	check_line()
	check_same_rate()
	check_boiling_on_the_way()
	check_long_step()
	check_start()
	check_rest()
	check_no_catching_up()
	check_film()
	check_parts()
	check_examine()
	check_wrench()
	check_process()
	check_nearest()
	check_pool_changes()
	check_delete()

/// Puts gas and water of the given temperatures on both sides, and empties the rest of the line
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/reset(pipe_temperature, water_temperature, litres = 1000, pipe_moles = POOL_HEAT_TEST_PIPE_MOLES)
	fill_air(exchanger.air_contents, pipe_moles, pipe_temperature)
	fill_air(exchanger.parent.air, 0, pipe_temperature)
	fill_pool(tile.pool, litres, water_temperature)
	exchanger.stat = NONE
	exchanger.panel_open = FALSE
	exchanger.parent.update = FALSE

/// Heat of all the gas in the line, counted from boiling, in joules
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/pipe_heat()
	. = 0
	for(var/datum/gas_mixture/air as anything in list(exchanger.parent.air) + exchanger.parent.other_airs)
		. += air.heat_capacity() * (air.temperature() - T100C)

/// Runs one pass over `seconds` and returns the joules the water gained. Fails unless the pipe lost as much.
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/pass(seconds, label)
	var/water_before = water_heat(tile.pool)
	var/pipe_before = pipe_heat()
	exchanger.last_pass = world.time - seconds * (1 SECONDS)
	exchanger.trade_heat()
	. = water_heat(tile.pool) - water_before
	expect_heat(., pipe_before - pipe_heat(), "[label]: heat the water gained against what the pipe lost")

/// Both directions, at 2 kW per kelvin
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_balance()
	for(var/gap in list(30, -30))
		var/label = "a pipe [gap] K warmer than the water"
		reset(T20C + gap, T20C, pipe_moles = 100000)
		var/gained = pass(0.5, label)
		if(abs(gained - 1000 * gap) > 1000 * abs(gap) * 0.01)
			TEST_FAIL("[label] gave it [gained] J in 0.5 s, expected about [1000 * gap] J")
		if(abs(exchanger.heat_rate - gained * 2) > abs(gained) * 0.01)
			TEST_FAIL("[label]: the exchanger shows [exchanger.heat_rate] W, the water gained [gained] J in 0.5 s")
		if(!exchanger.parent.update)
			TEST_FAIL("[label]: the pipenet wasn't told that its air changed")

/// All the gas of the line counts, also when the machine's own is much warmer or colder than the rest
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_line()
	for(var/own_temperature in list(T20C + 60, T20C + 400, TCMB))
		reset(own_temperature, T20C, pipe_moles = 10)
		var/datum/gas_mixture/line = exchanger.parent.air
		fill_air(line, POOL_HEAT_TEST_PIPE_MOLES, T20C + 60)
		var/label = "a long line with [own_temperature] K in the machine"
		pass(3600, label)
		var/line_capacity = line.heat_capacity()
		var/own_capacity = exchanger.air_contents.heat_capacity()
		var/water_capacity = POOL_SPECIFIC_HEAT * 1000
		var/balance = (line_capacity * (T20C + 60) + own_capacity * own_temperature + water_capacity * T20C) / (line_capacity + own_capacity + water_capacity)
		if(abs(tile.pool.temperature - balance) > 0.05 || abs(line.temperature() - balance) > 0.05)
			TEST_FAIL("[label] ended with the water at [tile.pool.temperature] K and the line at [line.temperature()] K, the balance point is [balance] K")

/// A minute in passes of 0.25, 0.5 and 2 seconds moves the same heat, also when the water starts to boil on the way
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_same_rate()
	for(var/list/start as anything in list(list(T20C + 80, T20C), list(T20C - 80, T20C), list(1000, T100C - 2)))
		var/expected
		for(var/step in list(0.25, 0.5, 2, 60))
			var/label = "a minute from [start[1]] K in the pipe and [start[2]] K in the water in passes of [step] s"
			reset(start[1], start[2])
			var/gained = 0
			for(var/i in 1 to round(60 / step, 1))
				gained += pass(step, label)
			if(isnull(expected))
				expected = gained
			else if(abs(gained - expected) > abs(expected) * POOL_HEAT_TEST_RATE_TOLERANCE)
				TEST_FAIL("[label] gave the water [gained] J, in passes of 0.25 s [expected] J")
			if(tile.pool.temperature > T100C)
				TEST_FAIL("[label] left the water at [tile.pool.temperature] K")

/// A pass in which the water reaches boiling about halfway cools the pipe as much as short passes do
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_boiling_on_the_way()
	var/list/pipe_ends = list()
	for(var/step in list(0.25, 2))
		reset(1000, T100C - 12)
		for(var/i in 1 to 2 / step)
			pass(step, "2 s across the boiling point in passes of [step] s")
		if(!tile.pool.boiling_heat)
			TEST_FAIL("2 s across the boiling point in passes of [step] s left the water at [tile.pool.temperature] K")
		pipe_ends += exchanger.air_contents.temperature()
	if(abs(pipe_ends[1] - pipe_ends[2]) > (1000 - pipe_ends[1]) * POOL_HEAT_TEST_RATE_TOLERANCE)
		TEST_FAIL("2 s across the boiling point left the pipe at [pipe_ends[1]] K in short passes and at [pipe_ends[2]] K in one")

/// The first pass only starts the clock, so an exchanger on the map doesn't make up for the time before the round
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_start()
	var/obj/machinery/atmospherics/unary/pool_heat_exchanger/fresh = allocate(/obj/machinery/atmospherics/unary/pool_heat_exchanger)
	if(!isnull(fresh.last_pass))
		TEST_FAIL("a new exchanger counts the time from [fresh.last_pass], before its first pass")
	qdel(fresh)
	reset(T20C + 80, T20C)
	exchanger.last_pass = null
	exchanger.trade_heat()
	if(exchanger.air_contents.temperature() != T20C + 80)
		TEST_FAIL("the first pass of an exchanger took the pipe to [exchanger.air_contents.temperature()] K")
	if(exchanger.last_pass != world.time)
		TEST_FAIL("the first pass of an exchanger didn't start the clock")

/// One step of an hour stops at the balance point; a pipe that boils the water stops at the boiling temperature
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_long_step()
	var/pipe_capacity = POOL_HEAT_TEST_PIPE_MOLES * 20
	var/water_capacity = POOL_SPECIFIC_HEAT * 1000
	for(var/pipe_temperature in list(T20C + 80, T20C - 80, 1000))
		var/water_temperature = pipe_temperature == 1000 ? T100C - 2 : T20C
		var/balance = min((pipe_capacity * pipe_temperature + water_capacity * water_temperature) / (pipe_capacity + water_capacity), T100C)
		reset(pipe_temperature, water_temperature)
		pass(3600, "an hour at once")
		var/pipe_end = exchanger.air_contents.temperature()
		if(abs(pipe_end - balance) > 0.01 || abs(tile.pool.temperature - balance) > 0.01)
			TEST_FAIL("an hour at once from [pipe_temperature] K in the pipe left it at [pipe_end] K and the water at [tile.pool.temperature] K, the balance point is [balance] K")

/// Fails if a pass changes the pipe or the water
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/expect_rest(label, seconds = 60)
	var/pipe_before = exchanger.air_contents.temperature()
	var/water_before = water_heat(tile.pool)
	exchanger.last_pass = world.time - seconds * (1 SECONDS)
	exchanger.trade_heat()
	if(exchanger.air_contents.temperature() != pipe_before || water_heat(tile.pool) != water_before)
		TEST_FAIL("[label]: the pipe went from [pipe_before] to [exchanger.air_contents.temperature()] K and the water gained [water_heat(tile.pool) - water_before] J")
	if(exchanger.heat_rate)
		TEST_FAIL("[label]: the exchanger shows [exchanger.heat_rate] W")

/// At the same temperature nothing is written and nothing is woken up
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_rest()
	for(var/gap in list(0, 0.005))
		reset(T20C + gap, T20C)
		tile.pool.rest_until = world.time + 1 MINUTES
		expect_rest("a pipe [gap] K warmer than the water")
		if(exchanger.parent.update)
			TEST_FAIL("a pipe [gap] K warmer than the water: the pipenet has to even out")
		if(tile.pool.rest_until <= world.time)
			TEST_FAIL("a pipe [gap] K warmer than the water: the pool doesn't rest")

/// What stops the exchanger, and that it doesn't make up for the time it was stopped
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_no_catching_up()
	for(var/reason in list("open", "broken", "without a pipe", "without water", "without a pool", "without gas"))
		reset(T20C + 80, T20C)
		var/datum/pipeline/line = exchanger.parent
		var/turf/place = get_turf(exchanger)
		switch(reason)
			if("open")
				exchanger.panel_open = TRUE
			if("broken")
				exchanger.stat |= BROKEN
			if("without a pipe")
				exchanger.parent = null
			if("without water")
				tile.pool.take_water(tile.pool.capacity())
			if("without a pool")
				exchanger.loc = locate(place.x + 4, place.y, place.z)
			if("without gas")
				fill_air(exchanger.air_contents, 0.005, T20C + 80)
		expect_rest("an exchanger [reason]")
		exchanger.last_pass = world.time - 1 MINUTES
		exchanger.process_atmos(0.5)
		if((reason in list("open", "broken")) && exchanger.last_pass != world.time)
			TEST_FAIL("an exchanger [reason] doesn't count the time as done")
		exchanger.last_pass = world.time - 1 MINUTES
		exchanger.trade_heat()
		exchanger.loc = place
		exchanger.parent = line
		exchanger.panel_open = FALSE
		exchanger.stat = NONE
		if(reason == "without water")
			tile.pool.add_water(1000, T20C)
		if(reason == "without gas")
			fill_air(exchanger.air_contents, POOL_HEAT_TEST_PIPE_MOLES, T20C + 80)
		var/pipe_before = exchanger.air_contents.temperature()
		exchanger.trade_heat()
		if(exchanger.air_contents.temperature() != pipe_before)
			TEST_FAIL("an exchanger that was [reason] for a minute worked it off at once")

	reset(T20C + 80, T20C)
	exchanger.stat |= NOPOWER
	if(pass(0.5, "an exchanger without power") <= 0)
		TEST_FAIL("an exchanger without power gives the water no heat")
	exchanger.stat = NONE

/// A pool boiled down to the film takes no more heat, and a wet bottom never does
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_film()
	reset(1000, T20C, litres = POOL_FILM_LITRES)
	expect_rest("a wet bottom under a hot pipe")
	reset(100, T20C, litres = POOL_FILM_LITRES)
	expect_rest("a wet bottom under a cold pipe")

	reset(1000, T20C, litres = 1)
	pass(3600, "a hot pipe at the last litre")
	var/datum/water_pool/pool = tile.pool
	pool.boil(list(make_air()))
	if(abs(pool.litres - POOL_FILM_LITRES) > 0.0001)
		TEST_FAIL("a hot pipe left [pool.litres] l of the last litre")
	if(exchanger.air_contents.temperature() < 800)
		TEST_FAIL("boiling the last litre took the pipe from 1000 to [exchanger.air_contents.temperature()] K")
	pool.boiling_heat = 0
	pool.litres = POOL_FILM_LITRES
	expect_rest("a pool boiled down to the film")

/// 2 kW per kelvin with the parts it is built with, 6 kW with the best
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_parts()
	if(abs(exchanger.conductance - 2000) > 1)
		TEST_FAIL("basic parts give [exchanger.conductance] W/K")
	var/list/old_parts = exchanger.component_parts
	var/list/best_parts = list()
	for(var/part_type in list(/obj/item/stock_parts/matter_bin/bluespace, /obj/item/stock_parts/manipulator/femto))
		best_parts += allocate(part_type)
		best_parts += allocate(part_type)
	exchanger.component_parts = best_parts
	exchanger.RefreshParts()
	if(abs(exchanger.conductance - 6000) > 1)
		TEST_FAIL("the best parts give [exchanger.conductance] W/K")
	exchanger.component_parts = old_parts
	exchanger.RefreshParts()

/datum/unit_test/room_test/water_pool/heat/exchanger/proc/expect_examine(mob/user, text, label)
	var/shown = jointext(exchanger.examine(user), " ")
	if(!findtext(shown, text))
		TEST_FAIL("[label], a look at the exchanger doesn't say '[text]': [shown]")

/// The heat flow and its direction, the pool and the pipe
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_examine()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	reset(T20C + 30, T20C, pipe_moles = 100000)
	pass(0.5, "a warm pipe")
	expect_examine(user, "Патрубок подключён к трубе", "with a pipe")
	expect_examine(user, "Вода в бассейне рядом", "with a pool")
	expect_examine(user, "Вода получает от трубы", "with a warm pipe")
	expect_examine(user, "[round(exchanger.heat_rate / 1000, 0.1)] кВт", "with a warm pipe")
	reset(T20C - 30, T20C)
	pass(0.5, "a cold pipe")
	expect_examine(user, "Вода отдаёт трубе", "with a cold pipe")
	reset(T20C, T20C, litres = 0)
	expect_rest("no water")
	expect_examine(user, "нет воды", "without water")
	expect_examine(user, "Тепло сейчас не передаётся", "without water")
	var/datum/pipeline/line = exchanger.parent
	var/turf/place = get_turf(exchanger)
	exchanger.parent = null
	exchanger.loc = locate(place.x + 4, place.y, place.z)
	expect_examine(user, "Патрубок ни к чему не подключён", "without a pipe")
	expect_examine(user, "Рядом нет бассейна", "without a pool")
	exchanger.parent = line
	exchanger.loc = place

/// A wrench turns the open machine off its pipe and, after a full turn, back onto it
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_wrench()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/wrench/wrench = allocate(/obj/item/wrench)
	reset(T20C + 80, T20C)
	var/datum/pipeline/line = exchanger.parent
	exchanger.wrench_act(user, wrench)
	if(exchanger.dir != NORTH || !exchanger.parent)
		TEST_FAIL("a wrench turned a closed exchanger")
	exchanger.panel_open = TRUE
	exchanger.wrench_act(user, wrench)
	if(exchanger.dir == NORTH || exchanger.parent)
		TEST_FAIL("a wrench didn't turn an open exchanger off its pipe")
	for(var/i in 1 to 3)
		exchanger.wrench_act(user, wrench)
	exchanger.panel_open = FALSE
	TEST_ASSERT(exchanger.dir == NORTH && exchanger.parent && exchanger.parent == line, "a full turn didn't bring the exchanger back onto its pipe")

/// The machine's own pass works without anyone calling trade_heat()
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_process()
	reset(T20C + 80, T20C, pipe_moles = 100000)
	var/water_before = water_heat(tile.pool)
	var/deadline = world.time + 20 SECONDS
	UNTIL(water_heat(tile.pool) > water_before + 10000 || world.time > deadline)
	if(water_heat(tile.pool) <= water_before + 10000)
		TEST_FAIL("a working exchanger gave the water [water_heat(tile.pool) - water_before] J in 20 s")

/// The nearest pool within a tile, diagonals included
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_nearest()
	var/turf/place = get_turf(exchanger)
	// A pool under the machine and one at its corner don't touch.
	var/turf/simulated/floor/pool/far = place(3)
	var/turf/simulated/floor/pool/near = place(4, 1)
	TEST_ASSERT(far.pool != near.pool, "pool turfs that only touch at a corner are one pool")
	exchanger.loc = near
	if(exchanger.find_pool() != near.pool)
		TEST_FAIL("an exchanger in a pool takes another one")
	exchanger.loc = far
	if(exchanger.find_pool() != far.pool)
		TEST_FAIL("an exchanger in a pool takes another one")
	near.ChangeTurf(/turf/simulated/floor/plasteel)
	exchanger.loc = locate(place.x + 4, place.y + 1, place.z)
	if(exchanger.find_pool() != far.pool)
		TEST_FAIL("an exchanger doesn't find the pool at its corner")
	exchanger.loc = locate(place.x + 5, place.y, place.z)
	if(exchanger.find_pool())
		TEST_FAIL("an exchanger finds a pool two tiles away")
	far.ChangeTurf(/turf/simulated/floor/plasteel)
	exchanger.loc = place

/// The exchanger works on the pool that is there now, and holds no pool that is gone
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_pool_changes()
	reset(T20C + 80, T20C)
	pass(0.5, "a single pool")
	var/turf/simulated/floor/pool/far = place(3)
	far.pool.add_water(1000, T20C)
	var/turf/simulated/floor/pool/middle = place(2)
	expect_pool("joined pools", 3)
	middle.ChangeTurf(/turf/simulated/floor/plasteel)
	expect_pool("a split pool", 1)
	far.ChangeTurf(/turf/simulated/floor/plasteel)

	var/datum/water_pool/unused = new()
	qdel(unused)
	var/expected_references = refcount(unused)
	var/datum/water_pool/pool = tile.pool
	qdel(pool)
	var/pipe_before = exchanger.air_contents.temperature()
	exchanger.last_pass = world.time - 1 MINUTES
	exchanger.trade_heat()
	if(exchanger.find_pool() || exchanger.air_contents.temperature() != pipe_before)
		TEST_FAIL("the exchanger still works on a deleted pool")
	var/references = refcount(pool)
	if(references != expected_references)
		TEST_FAIL("[references] references to a deleted pool, [expected_references] to one that was never used")

	tile.ChangeTurf(/turf/simulated/floor/plasteel)
	tile = place(1)
	tile.pool.add_water(1000, T20C)
	expect_pool("a new pool in place of a deleted one", 1)

/// Fails unless a pass warms the pool that `tile` belongs to now
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/expect_pool(label, tiles)
	fill_air(exchanger.air_contents, POOL_HEAT_TEST_PIPE_MOLES, T20C + 80)
	if(length(tile.pool.tiles) != tiles)
		TEST_FAIL("[label]: [length(tile.pool.tiles)] tiles, expected [tiles]")
	if(pass(0.5, label) <= 0)
		TEST_FAIL("[label]: the exchanger gave the water no heat")

/// Deleted, the machine leaves its gas and heat to the pipenet and nothing else
/datum/unit_test/room_test/water_pool/heat/exchanger/proc/check_delete()
	reset(T20C + 80, T20C)
	var/datum/pipeline/line = exchanger.parent
	fill_air(line.air, 10, T20C)
	var/energy = line.air.thermal_energy() + exchanger.air_contents.thermal_energy()
	var/datum/gas_mixture/own_air = exchanger.air_contents
	qdel(exchanger)
	if(abs(line.air.thermal_energy() - energy) > energy * POOL_HEAT_TEST_BALANCE_TOLERANCE)
		TEST_FAIL("deleting the exchanger took its line from [energy] to [line.air.thermal_energy()] J")
	if((own_air in line.other_airs) || (exchanger in line.other_atmosmch))
		TEST_FAIL("a deleted exchanger is still on its line")

/// Heat past 100 C turns water into vapor in the air over the tiles
/datum/unit_test/room_test/water_pool/heat/boiling

/datum/unit_test/room_test/water_pool/heat/boiling/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	place(1)
	var/datum/water_pool/pool = tile.pool
	check_boiling(pool)
	check_same_rate(pool)
	check_last_litre(pool)
	check_no_air(pool)
	check_pass(pool)
	check_joining()

/// Joules of the air and of the water its vapor was
/datum/unit_test/room_test/water_pool/heat/boiling/proc/air_energy(list/airs)
	. = 0
	for(var/datum/gas_mixture/air as anything in airs)
		. += air.thermal_energy() + air.get_gas(/datum/gas/water_vapor) * POOL_EVAPORATION_HEAT

/// Joules of the water, counted from 0 K, as the vapor it turns into takes its heat along
/datum/unit_test/room_test/water_pool/heat/boiling/proc/water_energy(datum/water_pool/pool)
	return POOL_SPECIFIC_HEAT * pool.litres * (pool.temperature + pool.temperature_rest) + pool.boiling_heat

/// Known heat makes known vapor: 22642 J per mole, from the evaporation and the heat vapor holds more than water
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_boiling(datum/water_pool/pool)
	fill_pool(pool, 100, T100C - 1)
	var/list/datum/gas_mixture/airs = list(make_air(T20C), make_air(T20C + 50, 3))
	var/energy = water_energy(pool) + air_energy(airs)
	var/heat = 10000 + 20 * 22641.6
	var/taken = pool.add_heat(heat)
	expect_heat(taken, heat, "heat a pool below boiling took")
	if(pool.temperature != T100C)
		TEST_FAIL("water heated past boiling is at [pool.temperature] K")
	if(pool.litres != 100)
		TEST_FAIL("water heated past boiling lost [100 - pool.litres] l before its pass")
	if(!pool.boil(airs))
		TEST_FAIL("water heated past boiling doesn't boil")
	var/list/gained = list(airs[1].get_gas(/datum/gas/water_vapor), airs[2].get_gas(/datum/gas/water_vapor) - 3)
	for(var/moles in gained)
		if(abs(moles - 10) > 0.01)
			TEST_FAIL("heat for 20 mol of vapor gave the tiles [json_encode(gained)] mol")
			break
	var/litres_lost = 100 - pool.litres - pool.litres_rest
	if(abs(litres_lost * 55.5 - gained[1] - gained[2]) > 0.01)
		TEST_FAIL("[litres_lost] l boiled away and the air gained [json_encode(gained)] mol")
	expect_heat(water_energy(pool) + air_energy(airs), energy + heat, "the heat of water and air after boiling")
	// The vapor is as warm as the water that made it.
	var/expected_temperature = (MOLES_CELLSTANDARD * 20 * T20C + 10 * SPECIFIC_HEAT_WATER_VAPOR * T100C) / (MOLES_CELLSTANDARD * 20 + 10 * SPECIFIC_HEAT_WATER_VAPOR)
	if(abs(airs[1].temperature() - expected_temperature) > 0.05)
		TEST_FAIL("10 mol of vapor took the air to [airs[1].temperature()] K, expected [expected_temperature] K")

	// Heat too small to show in the air waits, and cooling takes the waiting heat first.
	var/vapor = airs[1].get_gas(/datum/gas/water_vapor)
	pool.boiling_heat = 0
	pool.add_heat(20)
	if(pool.boil(airs) || airs[1].get_gas(/datum/gas/water_vapor) != vapor)
		TEST_FAIL("20 J made vapor")
	expect_heat(pool.boiling_heat, 20, "the heat that waits")
	pool.add_heat(100000)
	pool.add_heat(-60000)
	if(pool.temperature != T100C)
		TEST_FAIL("cooling boiling water by less than the heat that waits took it to [pool.temperature] K")
	expect_heat(pool.boiling_heat, 40020, "the heat that waits after some cooling")
	pool.add_heat(-140020)
	expect_heat(pool.boiling_heat, 0, "the heat that waits after much cooling")
	if(pool.temperature > T100C - 9.9)
		TEST_FAIL("cooling boiling water left it at [pool.temperature] K")

	// Water poured in hotter than boiling
	fill_pool(pool, 10, 500)
	if(pool.temperature != T100C)
		TEST_FAIL("water of 500 K makes a pool of [pool.temperature] K")
	expect_heat(pool.boiling_heat, 10 * POOL_SPECIFIC_HEAT * (500 - T100C), "the heat that waits in water of 500 K")

/// A minute of 60 kW boils the same water in passes of 0.25, 0.5 and 2 seconds, about a twentieth of a litre a second
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_same_rate(datum/water_pool/pool)
	var/list/expected
	for(var/step in list(0.25, 0.5, 2))
		fill_pool(pool, 1000, T100C)
		var/aim = pool.vapor_aim(T100C)
		var/list/datum/gas_mixture/airs = list(make_air(T100C, aim), make_air(T100C, aim))
		var/energy = water_energy(pool) + air_energy(airs)
		for(var/i in 1 to round(60 / step, 1))
			pool.add_heat(60000 * step)
			pool.boil(airs)
		var/list/moved = list(1000 - pool.litres - pool.litres_rest, airs[1].get_gas(/datum/gas/water_vapor) - aim)
		if(abs(moved[1] - 60 * 60000 / 22641.6 / 55.5) > 0.03)
			TEST_FAIL("a minute of 60 kW in passes of [step] s boiled [moved[1]] l")
		// The full pool holds 37 MJ, which rounds to a few joules in each of the passes.
		if(abs(water_energy(pool) + air_energy(airs) - energy - 60 * 60000) > 60 * 60000 * 0.01)
			TEST_FAIL("a minute of 60 kW in passes of [step] s: water and air gained [water_energy(pool) + air_energy(airs) - energy] J")
		if(!expected)
			expected = moved
			continue
		for(var/i in 1 to 2)
			if(abs(moved[i] - expected[i]) > expected[i] * POOL_HEAT_TEST_RATE_TOLERANCE)
				TEST_FAIL("a minute of 60 kW in passes of [step] s moved [json_encode(moved)], in passes of 0.25 s [json_encode(expected)]")

/// The pool takes the heat that boils it down to the film and no more; heat that finds no water goes into the air
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_last_litre(datum/water_pool/pool)
	fill_pool(pool, 1, T100C)
	var/taken = pool.add_heat(1e8)
	expect_heat(taken, 0.99 * 55.5 * 22641.6, "the heat a litre took")
	expect_heat(pool.add_heat(1e8), 0, "the heat a litre took that is boiling away already")
	var/list/datum/gas_mixture/airs = list(make_air(), make_air())
	pool.boil(airs)
	if(abs(pool.litres - POOL_FILM_LITRES) > 0.0001)
		TEST_FAIL("a litre boiled down to [pool.litres] l")

	for(var/joules in list(1000, -1000))
		fill_pool(pool, POOL_FILM_LITRES, T20C)
		if(pool.add_heat(joules) || pool.temperature != T20C || pool.boiling_heat)
			TEST_FAIL("the film took [joules] J and is at [pool.temperature] K")

	// Hot air can give more heat than the last water can use.
	fill_pool(pool, 1, T100C)
	pool.change_water(0, 3000000)
	airs = list(make_air(), make_air())
	var/energy = water_energy(pool) + air_energy(airs)
	pool.boil(airs)
	if(pool.boiling_heat > 100)
		TEST_FAIL("[pool.boiling_heat] J still wait in a pool boiled down to [pool.litres] l")
	expect_heat(water_energy(pool) + air_energy(airs), energy, "the heat of the last litre and its air")

	// A tile without any gas can't be warmed, so the heat stays in the film.
	fill_pool(pool, POOL_FILM_LITRES, T100C)
	pool.change_water(0, 100000)
	pool.boil(list(new /datum/gas_mixture()))
	expect_heat(pool.boiling_heat, 100000, "the heat that waits in the film under a vacuum")

/// With no air over any tile the water stops at boiling and takes no heat for it; one tile with air is enough to boil
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_no_air(datum/water_pool/pool)
	var/list/turf/simulated/floor/pool/tiles = pool.tiles.Copy()
	var/list/old_blocks = list()
	for(var/turf/simulated/floor/pool/tile as anything in tiles)
		old_blocks += tile.blocks_air
		tile.blocks_air = TRUE
	fill_pool(pool, 10, T100C - 5)
	expect_heat(pool.add_heat(1e8), 5000, "the heat a pool without air took")
	if(pool.temperature != T100C || pool.boiling_heat > 1)
		TEST_FAIL("a pool without air is at [pool.temperature] K with [pool.boiling_heat] J waiting")
	pool.boiling_heat = 50000
	if(pool.boil(list()) || pool.boiling_heat != 50000 || pool.litres != 10)
		TEST_FAIL("a pool without air boiled")
	pool.boiling_heat = 0
	tiles[2].blocks_air = FALSE
	if(pool.add_heat(50000) < 50000)
		TEST_FAIL("a pool with one tile of air doesn't take heat to boil")
	for(var/i in 1 to length(tiles))
		tiles[i].blocks_air = old_blocks[i]

/// The pool's own pass boils it, and a pool that boils doesn't rest
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_pass(datum/water_pool/pool)
	fill_pool(pool, 1000, T100C)
	var/aim = pool.vapor_aim(T100C)
	var/list/datum/gas_mixture/airs = list(make_air(T100C, aim), make_air(T100C, aim))
	pool.add_heat(100000)
	pool.last_exchange = world.time - 2 SECONDS
	pool.exchange_until_now(airs)
	if(airs[1].get_gas(/datum/gas/water_vapor) <= aim)
		TEST_FAIL("the pass of a pool doesn't boil it")
	if(pool.rest_until > world.time)
		TEST_FAIL("a boiling pool rests")

	// Far hotter air can't take the water past boiling either.
	fill_pool(pool, 5, T100C - 1)
	airs = list(make_air(2000), make_air(2000))
	var/energy = water_energy(pool) + air_energy(airs)
	for(var/i in 1 to 10)
		pool.last_exchange = world.time - 2 SECONDS
		pool.exchange_until_now(airs)
		if(pool.temperature > T100C)
			TEST_FAIL("air of 2000 K took the water to [pool.temperature] K")
			break
	var/energy_after = water_energy(pool) + air_energy(airs)
	if(abs(energy_after - energy) > energy * 0.002)
		TEST_FAIL("water under air of 2000 K: the heat of both went from [energy] to [energy_after] J")

/// Heat that waits stays when pools join and split
/datum/unit_test/room_test/water_pool/heat/boiling/proc/check_joining()
	var/turf/simulated/floor/pool/left = place(0, 2)
	var/turf/simulated/floor/pool/right = place(2, 2)
	fill_pool(left.pool, 100, T100C)
	fill_pool(right.pool, 100, T100C)
	left.pool.add_heat(30000)
	right.pool.add_heat(50000)
	var/turf/simulated/floor/pool/middle = place(1, 2)
	expect_heat(left.pool.boiling_heat, 80000, "the heat that waits in joined pools")
	middle.ChangeTurf(/turf/simulated/floor/plasteel)
	expect_heat(left.pool.boiling_heat + right.pool.boiling_heat, 80000, "the heat that waits in split pools")

/// Counts the warnings instead of sending them
/datum/water_pool/warning_counter
	/// How often someone was told that the water hurts
	var/warnings = 0

/datum/water_pool/warning_counter/warn_scalded(mob/living/swimmer)
	warnings++

/// Hot water burns the living who are in it
/datum/unit_test/room_test/water_pool/scald

/datum/unit_test/room_test/water_pool/scald/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/datum/water_pool/warning_counter/pool = new()
	pool.absorb(tile.pool)
	pool.add_water(POOL_SHALLOW_LITRES * 2, T20C)
	var/turf/beside = locate(tile.x + 1, tile.y, tile.z)

	var/list/burns = list("20" = 0, "44" = 0, "45" = 0, "46" = 0.1, "60" = 1.5, "100" = 5.5)
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
	for(var/celsius in burns)
		pool.temperature = T0C + text2num(celsius)
		expect_burn(pool, swimmer, burns[celsius], "a person in water of [celsius] C")

	check_same_rate(pool, tile)

	// Who isn't burned, or less
	pool.temperature = T100C
	expect_burn(pool, allocate(/mob/living/silicon/robot, tile), 0, "a robot in boiling water")
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, tile)
	corpse.death()
	expect_burn(pool, corpse, 0, "a dead body in boiling water")
	expect_burn(pool, allocate(/mob/living/carbon/human, beside), 0, "a person beside boiling water")
	expect_burn(pool, allocate(/mob/living/simple_animal/pet/dog/corgi, tile), 5.5, "a dog in boiling water")

	for(var/path in list(/mob/living/carbon/human, /mob/living/simple_animal/pet/dog/corgi))
		var/mob/living/resistant = allocate(path, tile)
		ADD_TRAIT(resistant, TRAIT_RESIST_HEAT, "pool_heat_test")
		expect_burn(pool, resistant, 0, "a heat-resistant [path] in boiling water")

	var/mob/living/carbon/human/flier = allocate(/mob/living/carbon/human, tile)
	ADD_TRAIT(flier, TRAIT_MOVE_FLYING, "pool_heat_test")
	expect_burn(pool, flier, 0, "a person who flies over boiling water")
	REMOVE_TRAIT(flier, TRAIT_MOVE_FLYING, "pool_heat_test")
	expect_burn(pool, flier, 5.5, "a person who landed in boiling water")
	var/obj/structure/chair/mount = allocate(/obj/structure/chair, tile)
	mount.AddElement(/datum/element/movetype_handler)
	ADD_TRAIT(mount, TRAIT_MOVE_FLYING, "pool_heat_test")
	flier.buckled = mount
	expect_burn(pool, flier, 0, "a person on something that flies over boiling water")
	flier.buckled = null

	var/mob/living/carbon/human/clothed = allocate(/mob/living/carbon/human, tile)
	clothed.equip_to_slot_or_del(new /obj/item/clothing/suit/fire(clothed), ITEM_SLOT_CLOTH_OUTER)
	var/protection = clothed.get_heat_protection(T100C)
	TEST_ASSERT(protection > 0.3 && protection < 1, "a fire suit keeps out [protection] of the heat")
	expect_burn(pool, clothed, 5.5 * (1 - protection), "a person in a fire suit in boiling water")

	check_warning(pool, tile, beside)
	check_clock(pool, tile)

/// Fails unless 2 seconds in the water burn the mob by `expected`
/datum/unit_test/room_test/water_pool/scald/proc/expect_burn(datum/water_pool/pool, mob/living/swimmer, expected, label)
	// Simple animals keep no burns apart from their health.
	var/before = isanimal(swimmer) ? -swimmer.health : swimmer.getFireLoss()
	pool.scalded = list()
	pool.affect_swimmers(2)
	var/burn = (isanimal(swimmer) ? -swimmer.health : swimmer.getFireLoss()) - before
	if(abs(burn - expected) > 0.051)
		TEST_FAIL("[label] took [burn] burn damage in 2 s, expected [expected]")

/// Half a minute burns alike in passes of 0.25, 0.5 and 2 seconds
/datum/unit_test/room_test/water_pool/scald/proc/check_same_rate(datum/water_pool/pool, turf/tile)
	pool.temperature = T0C + 60
	for(var/step in list(0.25, 0.5, 2))
		var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
		for(var/i in 1 to round(30 / step, 1))
			pool.affect_swimmers(step)
		var/burn = swimmer.getFireLoss()
		if(abs(burn - 22.5) > 22.5 * 0.02)
			TEST_FAIL("half a minute in water of 60 C in passes of [step] s took [burn] burn damage, expected 22.5")
		qdel(swimmer)

/// One warning when the water starts to hurt, and another only after it had stopped
/datum/unit_test/room_test/water_pool/scald/proc/check_warning(datum/water_pool/warning_counter/pool, turf/tile, turf/beside)
	for(var/mob/living/other as anything in pool.swimmers.Copy())
		other.forceMove(locate(tile.x, tile.y + 2, tile.z))
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
	pool.warnings = 0
	pool.temperature = T0C + 50
	for(var/i in 1 to 5)
		pool.affect_swimmers(2)
	TEST_ASSERT_EQUAL(pool.warnings, 1, "warnings in five passes in hot water")
	swimmer.forceMove(beside)
	pool.last_process = world.time
	pool.rest_until = world.time + 1 MINUTES
	pool.process()
	TEST_ASSERT_EQUAL(length(pool.scalded), 0, "people the water still counts as burned after they left it")
	swimmer.forceMove(tile)
	pool.affect_swimmers(2)
	TEST_ASSERT_EQUAL(pool.warnings, 2, "warnings after coming back into hot water")
	qdel(swimmer)

/// The pool's pass burns by the game time since the last one, not counting the time before it had water or swimmers
/datum/unit_test/room_test/water_pool/scald/proc/check_clock(datum/water_pool/pool, turf/tile)
	pool.temperature = T0C + 60
	pool.rest_until = world.time + 1 MINUTES
	pool.last_process = world.time - 1 HOURS
	pool.process()
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
	pool.process()
	if(swimmer.getFireLoss())
		TEST_FAIL("someone who just got into hot water took [swimmer.getFireLoss()] burn damage")
	pool.last_process = world.time - 4 SECONDS
	pool.process()
	if(abs(swimmer.getFireLoss() - 3) > 0.051)
		TEST_FAIL("a pass after 4 s in water of 60 C took [swimmer.getFireLoss()] burn damage, expected 3")

	pool.take_water(pool.capacity())
	STOP_PROCESSING(SSobj, pool)
	pool.last_process = world.time - 1 HOURS
	pool.add_water(POOL_SHALLOW_LITRES * 2, T0C + 60)
	pool.rest_until = world.time + 1 MINUTES
	pool.process()
	if(abs(swimmer.getFireLoss() - 3) > 0.051)
		TEST_FAIL("a refilled pool burned for the time it stood dry: [swimmer.getFireLoss()] burn damage, expected 3")

/// What the pool needs from other parts of the game
/datum/unit_test/water_pool_neighbors

/datum/unit_test/water_pool_neighbors/Run()
	for(var/path in typesof(/turf/simulated/floor/pool))
		TEST_ASSERT(/obj/structure/glowshroom::blacklisted_glowshroom_turfs[path], "glowshrooms spread into [path]")
	for(var/datum/design/design as anything in subtypesof(/datum/design))
		if(design::build_path == /obj/item/circuitboard/pool_heat_exchanger)
			return
	TEST_FAIL("no design builds the board of the pool heat exchanger")

#undef POOL_HEAT_TEST_PIPE_MOLES
#undef POOL_HEAT_TEST_BALANCE_TOLERANCE
#undef POOL_HEAT_TEST_ROUNDING
#undef POOL_HEAT_TEST_RATE_TOLERANCE
