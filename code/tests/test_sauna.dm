/// Share of the heat or water moved, and joules, by which a balance may be off: the numbers are 32-bit floats
#define SAUNA_TEST_BALANCE_TOLERANCE 0.0001
#define SAUNA_TEST_ROUNDING 20
/// Share by which passes of different lengths may differ after the same game time
#define SAUNA_TEST_RATE_TOLERANCE 0.02

/// An area of the test's own, so that no real area's turfs change
/area/sauna_test
	name = "Sauna Test"
	requires_power = FALSE
	area_flags = NONE

/// Shared setup of the sauna tests: a stove in the test room, and checks that run at one instant between MILLA ticks, so that only the stove changes the air
/datum/unit_test/room_test/sauna
	abstract_type = /datum/unit_test/room_test/sauna
	/// The stove under test
	var/obj/structure/sauna_stove/stove
	/// The pass that runs the checks
	var/datum/milla_safe/sauna_test/milla
	/// Every floor turf of the room, the rows along its walls included
	var/list/turf/room_turfs = list()
	/// The areas make_area() made
	var/list/area/test_areas = list()
	/// Heat the stones lost by themselves since the stove was reset, in joules
	var/lost_heat = 0
	/// Set once checks() has finished
	var/done = FALSE

/datum/unit_test/room_test/sauna/New()
	..()
	var/turf/low = run_loc_floor_bottom_left
	var/turf/high = run_loc_floor_top_right
	for(var/turf/simulated/floor/tile in block(low.x - 1, low.y - 1, low.z, high.x + 1, high.y + 1, high.z))
		room_turfs += tile

/datum/unit_test/room_test/sauna/Destroy()
	stove = null
	room_turfs = null
	milla = null
	. = ..()
	for(var/area/made as anything in test_areas)
		for(var/list/zlevel_turfs as anything in made.get_zlevel_turf_lists())
			set_turfs_to_area(zlevel_turfs.Copy(), GLOB.areas_by_type[world.area])
	QDEL_LIST(test_areas)

/// A new area without turfs, deleted with the test
/datum/unit_test/room_test/sauna/proc/make_area()
	RETURN_TYPE(/area)
	. = new /area/sauna_test(null)
	test_areas += .

/datum/unit_test/room_test/sauna/Run()
	if(QDELETED(stove))
		stove = make_stove()
	var/datum/milla_safe/sauna_test/pass = new()
	pass.invoke_async(src)
	var/deadline = world.time + 30 SECONDS
	UNTIL(done || world.time > deadline)
	TEST_ASSERT(done, "the checks didn't finish")

/// What a test checks between two MILLA ticks. Nothing in it may sleep.
/datum/unit_test/room_test/sauna/proc/checks()
	return

/datum/milla_safe/sauna_test

/datum/milla_safe/sauna_test/on_run(datum/unit_test/room_test/sauna/test)
	if(QDELETED(test))
		return
	test.milla = src
	test.checks()
	test.fill_room(T20C)
	test.milla = null
	test.done = TRUE

/datum/unit_test/room_test/sauna/proc/make_stove(turf/place)
	RETURN_TYPE(/obj/structure/sauna_stove)
	var/obj/structure/sauna_stove/made = allocate(/obj/structure/sauna_stove, place || run_loc_floor_bottom_left)
	made.set_anchored(TRUE)
	return made

/// Gives every turf of the room the same plain air, with some vapor in it
/datum/unit_test/room_test/sauna/proc/fill_room(temperature, vapor = 0)
	for(var/turf/simulated/floor/tile in room_turfs)
		fill_air(milla.get_turf_air(tile), MOLES_CELLSTANDARD, temperature, vapor)

/datum/unit_test/room_test/sauna/proc/fill_air(datum/gas_mixture/air, moles, temperature, vapor = 0)
	for(var/gas_path in subtypesof(/datum/gas))
		air.set_gas(gas_path, 0)
	air.set_gas(/datum/gas/oxygen, moles * 0.21)
	air.set_gas(/datum/gas/nitrogen, moles * 0.79)
	air.set_gas(/datum/gas/water_vapor, vapor)
	air.set_temperature(temperature)

/// Puts the stove out, with stones of `temperature` and `planks` in it
/datum/unit_test/room_test/sauna/proc/reset_stove(temperature = T20C, planks = 0)
	stove.extinguish()
	STOP_PROCESSING(SSobj, stove)
	stove.stones_heat = SAUNA_STONES_CAPACITY * (temperature - T20C)
	stove.wood_heat = planks * SAUNA_PLANK_HEAT
	stove.at_rest = FALSE
	stove.last_pass = null
	lost_heat = 0

/// Runs the stove's own passes over `seconds`
/datum/unit_test/room_test/sauna/proc/run_stove(seconds, step = 2)
	for(var/i in 1 to round(seconds / step, 1))
		stove.last_pass = world.time - step * (1 SECONDS)
		stove.process()
		if(!stove.burning && stove.stones_heat > 0)
			lost_heat += stove.stones_heat * (NUM_E ** (step / SAUNA_STONES_COOLING_TIME) - 1)

/// Heat of the stones with what they lost by themselves, of the wood and of the room's air with what its vapor gives back when it condenses, in joules
/datum/unit_test/room_test/sauna/proc/all_heat()
	. = stove.stones_heat + lost_heat + stove.wood_heat
	for(var/turf/simulated/floor/tile in room_turfs)
		var/datum/gas_mixture/air = milla.get_turf_air(tile)
		// Counted from T20C, so that the sum doesn't round away what a pass moves
		. += air.heat_capacity() * (air.temperature() - T20C)
		. += air.get_gas(/datum/gas/water_vapor) * (POOL_EVAPORATION_HEAT + SPECIFIC_HEAT_WATER_VAPOR * T20C)

/datum/unit_test/room_test/sauna/proc/all_vapor()
	. = 0
	for(var/turf/simulated/floor/tile in room_turfs)
		var/datum/gas_mixture/air = milla.get_turf_air(tile)
		. += air.get_gas(/datum/gas/water_vapor)

/// Temperature of the air above the stove
/datum/unit_test/room_test/sauna/proc/stove_air()
	var/datum/gas_mixture/air = milla.get_turf_air(get_turf(stove))
	return air.temperature()

/// Fails unless two amounts are the same within rounding
/datum/unit_test/room_test/sauna/proc/expect_near(found, expected, label, tolerance = SAUNA_TEST_BALANCE_TOLERANCE, rounding = SAUNA_TEST_ROUNDING)
	if(abs(found - expected) > abs(expected) * tolerance + rounding)
		TEST_FAIL("[label]: [found], expected [expected]")

/// A bucket with `units` of water
/datum/unit_test/room_test/sauna/proc/make_bucket(units, temperature = T20C)
	RETURN_TYPE(/obj/item/reagent_containers/cup/bucket)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	bucket.reagents.clear_reagents()
	if(units)
		bucket.reagents.add_reagent(/datum/reagent/water, units, reagtemp = temperature)
	return bucket

/// Clicks the target with the object in hand
/datum/unit_test/room_test/sauna/proc/click(mob/living/user, obj/item/tool, atom/target)
	user.next_move = 0
	tool.melee_attack_chain(user, target, list())

/// Heating, pouring water and cooling down lose no heat and no water, at any length of the passes
/datum/unit_test/room_test/sauna/heat

/datum/unit_test/room_test/sauna/heat/checks()
	check_rates()
	check_limits()
	check_air_limit()
	check_thin_air()
	check_cooling()
	check_clock()
	check_rest()
	check_turfs()

/datum/unit_test/room_test/sauna/heat/proc/check_rates()
	var/list/expected
	for(var/step in list(0.5, 2))
		var/label = "in passes of [step] s"
		var/list/ends = list()
		fill_room(T20C)
		reset_stove(T20C, 5)
		stove.ignite()
		var/heat = all_heat()

		run_stove(60, step)
		expect_near(all_heat(), heat, "heat after a minute of fire [label]")
		var/burnt = 5 * SAUNA_PLANK_HEAT - stove.wood_heat
		expect_near(burnt, SAUNA_FIRE_POWER * 60, "heat of the wood burnt in a minute [label]")
		ends["wood"] = burnt
		ends["stones"] = stove.stones_heat
		ends["air"] = stove_air() - T20C
		if(ends["air"] < 5)
			TEST_FAIL("a minute of fire [label] warmed the air by [ends["air"]] K")

		run_stove(100, step)
		if(stove.burning || stove.wood_heat)
			TEST_FAIL("the fire goes on with [stove.wood_heat] J of wood after 160 s with 5 planks [label]")
		expect_near(all_heat(), heat, "heat after the wood burnt down [label]")

		var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(10)
		var/stones = stove.stones_heat
		var/boiled = stove.boil(bucket.reagents, 10)
		expect_near(boiled, 10, "units boiled [label]", rounding = 0.001)
		expect_near(all_vapor(), 55.5, "moles of vapor from 10 units [label]", rounding = 0.001)
		heat += boiled * POOL_LITRES_PER_UNIT * POOL_SPECIFIC_HEAT * T20C
		expect_near(all_heat(), heat, "heat after 10 units of water [label]")
		ends["steam"] = stones - stove.stones_heat

		// Air as in a room that was aired, so that the stones have something to warm.
		fill_room(T20C)
		heat = all_heat()
		run_stove(120, step)
		expect_near(all_heat(), heat, "heat after cooling down for two minutes [label]")
		ends["cooled stones"] = stove.stones_heat
		ends["cooled air"] = stove_air() - T20C
		if(!expected)
			expected = ends
			continue
		for(var/name in ends)
			expect_near(ends[name], expected[name], "[name] [label] against passes of 0.5 s", SAUNA_TEST_RATE_TOLERANCE, 0)

/// The stones stop at their limit, and the fire burns no wood for heat they can't take
/datum/unit_test/room_test/sauna/heat/proc/check_limits()
	fill_room(SAUNA_AIR_LIMIT)
	reset_stove(SAUNA_STONES_LIMIT - 1, 10)
	stove.ignite()
	run_stove(60)
	expect_near(stove.stones_temperature(), T0C + 400, "stones after a minute at their limit", 0, 0.01)
	expect_near(10 * SAUNA_PLANK_HEAT - stove.wood_heat, SAUNA_STONES_CAPACITY, "wood burnt to warm the stones by the last kelvin")
	if(!stove.burning)
		TEST_FAIL("the fire went out when the stones were at their limit")

/// The stones warm air under 80 C and no other, and never cool it
/datum/unit_test/room_test/sauna/heat/proc/check_air_limit()
	for(var/list/start as anything in list(list(300, 79.9, TRUE), list(300, 80, FALSE), list(300, 120, FALSE), list(60, 55, TRUE), list(60, 70, FALSE), list(60, 59.5, FALSE)))
		fill_room(T0C + start[2])
		reset_stove(T0C + start[1])
		run_stove(20)
		var/warmed = stove_air() - T0C - start[2]
		var/label = "20 s of stones at [start[1]] C under air at [start[2]] C"
		if(start[3] ? warmed <= 0.01 : abs(warmed) > 0.001)
			TEST_FAIL("[label] changed it by [warmed] K")
		if(start[3] && stove_air() > T0C + min(80, start[1]) + 0.01)
			TEST_FAIL("[label] took it to [stove_air() - T0C] C")

/// Air so thin that a step could take it far past the stones stops at them, and at 80 C
/datum/unit_test/room_test/sauna/heat/proc/check_thin_air()
	for(var/celsius in list(60, 300))
		for(var/turf/simulated/floor/tile in room_turfs)
			fill_air(milla.get_turf_air(tile), 0.5, T20C)
		reset_stove(T0C + celsius)
		var/heat = all_heat()
		run_stove(10)
		if(stove_air() > T0C + min(celsius, 80) + 0.01)
			TEST_FAIL("stones at [celsius] C took thin air to [stove_air() - T0C] C")
		if(stove_air() < T0C + 50)
			TEST_FAIL("stones at [celsius] C took thin air only to [stove_air() - T0C] C")
		expect_near(all_heat(), heat, "heat after warming thin air")

/// Without a fire the stones get cold in 10 minutes, even with no air to take their heat
/datum/unit_test/room_test/sauna/heat/proc/check_cooling()
	for(var/step in list(0.5, 2))
		for(var/turf/simulated/floor/tile in room_turfs)
			fill_air(milla.get_turf_air(tile), 0, T20C)
		reset_stove(SAUNA_STONES_LIMIT)
		run_stove(100, step)
		expect_near(stove.stones_temperature(), T0C + 250.48, "stones 100 s after the fire in passes of [step] s", 0, 0.1)
		run_stove(440, step)
		if(!stove.is_hot())
			TEST_FAIL("9 minutes after the fire, in passes of [step] s, the stones are at [stove.stones_temperature() - T0C] C")
		run_stove(100, step)
		if(!stove.is_cold() || !stove.at_rest)
			TEST_FAIL("11 minutes after the fire, in passes of [step] s, the stones are at [stove.stones_temperature() - T0C] C, at rest: [stove.at_rest]")

/// The time a stove stood cold or waited for its first pass isn't worked off
/datum/unit_test/room_test/sauna/heat/proc/check_clock()
	fill_room(T20C)
	reset_stove(T20C, 5)
	stove.last_pass = world.time - 1 HOURS
	stove.ignite()
	stove.process()
	if(stove.wood_heat != 5 * SAUNA_PLANK_HEAT || stove.stones_heat)
		TEST_FAIL("the first pass of a stove burnt [5 * SAUNA_PLANK_HEAT - stove.wood_heat] J of wood")
	TEST_ASSERT_EQUAL(stove.last_pass, world.time, "the clock after the first pass")
	stove.last_pass = world.time - 10 SECONDS
	stove.process()
	expect_near(5 * SAUNA_PLANK_HEAT - stove.wood_heat, SAUNA_FIRE_POWER * 10, "wood burnt in the second pass, 10 s later")
	stove.process()
	expect_near(5 * SAUNA_PLANK_HEAT - stove.wood_heat, SAUNA_FIRE_POWER * 10, "wood burnt after another pass at the same time")

	// Lit again while the stones still cool, it goes on with the same clock.
	stove.extinguish()
	stove.last_pass = world.time - 2 SECONDS
	stove.ignite()
	TEST_ASSERT_EQUAL(stove.last_pass, world.time - 2 SECONDS, "the clock of a stove lit again while it works")

/// A cold stove stops working and writes nothing to the air
/datum/unit_test/room_test/sauna/heat/proc/check_rest()
	var/obj/structure/sauna_stove/fresh = make_stove(run_loc_floor_top_right)
	if(fresh.datum_flags & DF_ISPROCESSING)
		TEST_FAIL("a new stove works")
	fresh.wood_heat = SAUNA_PLANK_HEAT
	fresh.ignite()
	if(!(fresh.datum_flags & DF_ISPROCESSING))
		TEST_FAIL("a burning stove doesn't work")
	qdel(fresh)

	// Stones, whether there is a fire, and whether the stove goes on working
	for(var/list/start as anything in list(list(T20C, FALSE, FALSE), list(T20C + 0.5, FALSE, FALSE), list(T20C, TRUE, TRUE), list(T20C + 10, FALSE, TRUE)))
		var/label = "a stove at [start[1]] K [start[2] ? "with" : "without"] fire"
		fill_room(T20C)
		reset_stove(start[1], start[2] ? 5 : 0)
		stove.ignite()
		var/datum/gas_mixture/bound_to_turf/air = milla.get_turf_air(get_turf(stove))
		air.dirty = FALSE
		stove.last_pass = world.time - 2 SECONDS
		stove.process()
		var/written = air.dirty
		air.dirty = TRUE
		if(written && !start[3])
			TEST_FAIL("[label] wrote to the air")
		if(!written && start[1] > T20C + 1)
			TEST_FAIL("[label] didn't write to the air")
		if((stove.process() == PROCESS_KILL) == start[3])
			TEST_FAIL("[label] [start[3] ? "stopped" : "goes on"] working")

	// Lit again after a rest, it burns wood again.
	fill_room(T20C)
	reset_stove()
	run_stove(4)
	TEST_ASSERT(stove.at_rest, "a cold stove doesn't rest")
	stove.wood_heat = 5 * SAUNA_PLANK_HEAT
	stove.ignite()
	run_stove(2)
	expect_near(5 * SAUNA_PLANK_HEAT - stove.wood_heat, SAUNA_FIRE_POWER * 2, "wood burnt in 2 s after a rest")

	// Stones colder than a room don't warm up by themselves, so in the cold a stove rests as well.
	reset_stove()
	for(var/i in 1 to 120)
		fill_room(T0C - 50)
		run_stove(10, 2)
	if(!stove.at_rest || stove.stones_temperature() > T0C - 45)
		TEST_FAIL("a cold stove in air at -50 C: at rest [stove.at_rest], its stones at [stove.stones_temperature() - T0C] C")

	// Hot stones under air they can't warm: the room still has to be watched.
	fill_room(T0C + 90)
	reset_stove(T0C + 60)
	run_stove(4)
	if(stove.at_rest)
		TEST_FAIL("a stove with hot stones rests")

/// The stove warms its own turf and the open turfs of its area next to it
/datum/unit_test/room_test/sauna/heat/proc/check_turfs()
	var/turf/center = get_turf(stove)
	var/list/warmed = stove.warmed_turfs()
	if(length(warmed) != 5 || !(center in warmed))
		TEST_FAIL("a stove amid the room warms [length(warmed)] turfs")
	var/turf/east = get_step(center, EAST)
	var/area/room = center.loc
	var/area/other = make_area()
	set_turfs_to_area(list(east), other)
	warmed = stove.warmed_turfs()
	if(length(warmed) != 4 || (east in warmed))
		TEST_FAIL("a stove next to another area warms [length(warmed)] turfs")
	set_turfs_to_area(list(east), room)
	// In the corner two sides are walls.
	stove.forceMove(locate(center.x - 1, center.y - 1, center.z))
	warmed = stove.warmed_turfs()
	if(length(warmed) != 3)
		TEST_FAIL("a stove in the corner warms [length(warmed)] turfs")
	stove.forceMove(center)

/// Water boils on stones over 100 C only, and what doesn't boil stays in the container
/datum/unit_test/room_test/sauna/steam

/datum/unit_test/room_test/sauna/steam/Run()
	stove = make_stove()
	check_clicks()
	..()

/datum/unit_test/room_test/sauna/steam/checks()
	check_boiling_point()
	check_too_much()
	check_no_air()
	check_warm_water()
	check_last_drops()
	check_hot_steam()

/datum/unit_test/room_test/sauna/steam/proc/check_boiling_point()
	for(var/celsius in list(20, 99.9, 100, 200))
		fill_room(T20C)
		reset_stove(T0C + celsius)
		var/stones = stove.stones_heat
		var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(5)
		var/boiled = stove.boil(bucket.reagents, 5)
		if(celsius > 100)
			if(abs(boiled - 5) > 0.001 || bucket.reagents.total_volume || all_vapor() < 27)
				TEST_FAIL("stones at [celsius] C boiled [boiled] units of 5 to [all_vapor()] mol")
			continue
		if(boiled || bucket.reagents.total_volume != 5 || all_vapor() || stove.stones_heat != stones)
			TEST_FAIL("stones at [celsius] C boiled [boiled] units and made [all_vapor()] mol")

/// More water than the stones can boil leaves them at 100 C
/datum/unit_test/room_test/sauna/steam/proc/check_too_much()
	fill_room(T20C)
	reset_stove(T0C + 150)
	var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(60)
	var/heat = all_heat()
	var/boiled = stove.boil(bucket.reagents, 60)
	expect_near(stove.stones_temperature(), T100C, "stones after too much water", 0, 0.01)
	if(boiled < 1 || boiled > 59)
		TEST_FAIL("50 K over the boiling point boiled [boiled] units")
	expect_near(boiled + bucket.reagents.total_volume, 60, "units boiled and left", rounding = 0.001)
	expect_near(all_vapor(), boiled * 5.55, "moles of vapor from [boiled] units", rounding = 0.001)
	expect_near(all_heat(), heat + boiled * POOL_LITRES_PER_UNIT * POOL_SPECIFIC_HEAT * T20C, "heat after too much water")

/// A stove with no air around it to steam into boils nothing
/datum/unit_test/room_test/sauna/steam/proc/check_no_air()
	fill_room(T20C)
	reset_stove(T0C + 200)
	var/stones = stove.stones_heat
	var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(5)
	var/turf/place = stove.loc
	place.blocks_air = TRUE
	var/in_wall = stove.boil(bucket.reagents, 5)
	place.blocks_air = FALSE
	stove.forceMove(allocate(/obj/structure/closet, place))
	var/in_closet = stove.boil(bucket.reagents, 5)
	stove.forceMove(place)
	if(in_wall || in_closet || bucket.reagents.total_volume != 5 || stove.stones_heat != stones)
		TEST_FAIL("without air the stones boiled [in_wall] units in a wall and [in_closet] in a closet")

/// Warm water takes less heat from the stones than cold water
/datum/unit_test/room_test/sauna/steam/proc/check_warm_water()
	var/list/taken = list()
	for(var/celsius in list(20, 90))
		reset_stove(T0C + 300)
		var/stones = stove.stones_heat
		var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(10, T0C + celsius)
		stove.boil(bucket.reagents, 10)
		taken += stones - stove.stones_heat
	expect_near(taken[1] - taken[2], 70 * POOL_SPECIFIC_HEAT, "heat saved by a litre that is 70 K warmer", 0.01)

/// A container drops less than 0.1 units, so such a rest is never left in it
/datum/unit_test/room_test/sauna/steam/proc/check_last_drops()
	fill_room(T20C)
	reset_stove(T0C + 300)
	var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(10)
	var/boiled = stove.boil(bucket.reagents, 9.95)
	if(bucket.reagents.total_volume < 0.1)
		TEST_FAIL("9.95 units of 10 left [bucket.reagents.total_volume] units")
	expect_near(all_vapor(), boiled * 5.55, "moles of vapor from [boiled] units", rounding = 0.001)

/// Steam comes in at 100 C, so it can take the air past the limit of the stones
/datum/unit_test/room_test/sauna/steam/proc/check_hot_steam()
	fill_room(T0C + 80)
	reset_stove(T0C + 400)
	var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(20)
	stove.boil(bucket.reagents, 20)
	if(stove_air() < T0C + 82 || stove_air() > T0C + 100)
		TEST_FAIL("steam took air of 80 C to [stove_air() - T0C] C")

/// A player pours one portion with a click, of plain water only
/datum/unit_test/room_test/sauna/steam/proc/check_clicks()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(stove, EAST))
	var/obj/item/reagent_containers/cup/bucket/bucket = make_bucket(30)
	bucket.amount_per_transfer_from_this = 10
	user.put_in_active_hand(bucket)
	var/datum/reagents/holder = bucket.reagents

	reset_stove(T0C + 90)
	click(user, bucket, stove)
	TEST_ASSERT_EQUAL(holder.total_volume, 30, "units in a bucket poured on stones at 90 C")
	reset_stove(T0C + 300)
	click(user, bucket, stove)
	TEST_ASSERT_EQUAL(holder.total_volume, 20, "units in a bucket after a portion of 10")
	if(stove.stones_temperature() > T0C + 299)
		TEST_FAIL("a portion of water didn't cool the stones")
	bucket.amount_per_transfer_from_this = 50
	click(user, bucket, stove)
	TEST_ASSERT_EQUAL(holder.total_volume, 0, "units in a bucket after a portion larger than the rest")

	holder.add_reagent(/datum/reagent/water, 20)
	bucket.container_type = NONE
	click(user, bucket, stove)
	if(holder.total_volume != 20)
		TEST_FAIL("a closed bucket poured [20 - holder.total_volume] units on the stones")
	bucket.container_type = initial(bucket.container_type)

	for(var/other in list(/datum/reagent/consumable/ethanol, /datum/reagent/fuel))
		reset_stove(T0C + 300)
		holder.clear_reagents()
		holder.add_reagent(/datum/reagent/water, 20)
		holder.add_reagent(other, 1)
		var/stones = stove.stones_heat
		click(user, bucket, stove)
		if(holder.total_volume != 21 || stove.stones_heat != stones)
			TEST_FAIL("water with [other] was poured on the stones, [holder.total_volume] units are left")

/// A small area keeps its heat while a stove in it has hot stones
/datum/unit_test/room_test/sauna/area_heat
	/// Reserved block that holds the areas
	var/datum/turf_reservation/reservation

/datum/unit_test/room_test/sauna/area_heat/Destroy()
	QDEL_NULL(reservation)
	return ..()

/datum/unit_test/room_test/sauna/area_heat/Run()
	reservation = SSmapping.request_turf_block_reservation(11, 6)
	TEST_ASSERT(reservation, "no turf reservation for the test areas")
	return ..()

/// Turfs `first` to `last` of the reserved block, counted along its rows
/datum/unit_test/room_test/sauna/area_heat/proc/tiles(first, last)
	. = list()
	var/turf/corner = reservation.bottom_left_turfs[1]
	for(var/i in first to last)
		var/turf/tile = locate(corner.x + (i - 1) % 11, corner.y + round((i - 1) / 11), corner.z)
		if(!isfloorturf(tile))
			tile = tile.ChangeTurf(/turf/simulated/floor/plasteel)
		. += tile

/datum/unit_test/room_test/sauna/area_heat/proc/expect_kept(area/place, kept, label)
	if(place.keeps_heat != kept)
		TEST_FAIL("[label]: the area [place.keeps_heat ? "keeps" : "loses"] its heat")

/datum/unit_test/room_test/sauna/area_heat/checks()
	var/area/small = make_area()
	var/area/other = make_area()
	var/list/small_tiles = tiles(1, 10)
	var/list/other_tiles = tiles(12, 21)
	set_turfs_to_area(small_tiles, small)
	set_turfs_to_area(other_tiles, other)
	check_one(small, small_tiles)
	check_several(small, small_tiles)
	check_kept_before(small)
	check_leaving(small, other, small_tiles, other_tiles)
	check_size()
	check_untouched(small, small_tiles)

/// Lets the stove look at its area with stones of `celsius`
/datum/unit_test/room_test/sauna/area_heat/proc/set_stones(celsius, obj/structure/sauna_stove/which = stove)
	which.stones_heat = SAUNA_STONES_CAPACITY * (T0C + celsius - T20C)
	which.process()

/datum/unit_test/room_test/sauna/area_heat/proc/check_one(area/small, list/small_tiles)
	stove.forceMove(small_tiles[1])
	set_stones(20)
	expect_kept(small, FALSE, "a cold stove")
	set_stones(39.9)
	expect_kept(small, FALSE, "stones at 39.9 C")
	set_stones(40.1)
	expect_kept(small, TRUE, "stones at 40.1 C")
	var/turf/tile = small_tiles[5]
	TEST_ASSERT_EQUAL(tile.milla_atmos_mode(), ATMOS_MODE_NO_DECAY, "the mode of the area's turfs")
	stove.wood_heat = SAUNA_PLANK_HEAT
	stove.ignite()
	set_stones(39.9)
	expect_kept(small, FALSE, "a fire under stones at 39.9 C")
	stove.extinguish()

/datum/unit_test/room_test/sauna/area_heat/proc/check_several(area/small, list/small_tiles)
	var/obj/structure/sauna_stove/second = make_stove(small_tiles[4])
	for(var/last in list("first", "second"))
		set_stones(200)
		set_stones(200, second)
		if(last == "first")
			set_stones(20, second)
		else
			set_stones(20)
		expect_kept(small, TRUE, "two stoves of which the [last] is hot")
		set_stones(20)
		set_stones(20, second)
		expect_kept(small, FALSE, "two stoves that got cold")
	qdel(second)

/datum/unit_test/room_test/sauna/area_heat/proc/check_kept_before(area/small)
	small.set_keeps_heat(TRUE)
	set_stones(200)
	expect_kept(small, TRUE, "a hot stove in an area that kept its heat before")
	set_stones(20)
	expect_kept(small, TRUE, "a stove that got cold in an area that kept its heat before")
	small.set_keeps_heat(FALSE)
	set_stones(200)
	set_stones(20)
	expect_kept(small, FALSE, "a stove that got cold in an area that kept its heat before the last time")

/// A stove gives its area back at once, not in its next pass
/datum/unit_test/room_test/sauna/area_heat/proc/check_leaving(area/small, area/other, list/small_tiles, list/other_tiles)
	set_stones(200)
	expect_kept(small, TRUE, "a hot stove before it moves")
	stove.forceMove(other_tiles[1])
	expect_kept(small, FALSE, "the area a hot stove was moved from")
	expect_kept(other, TRUE, "the area a hot stove was moved to")

	set_turfs_to_area(list(other_tiles[1]), small)
	expect_kept(other, FALSE, "the area that the turf of a hot stove left")
	expect_kept(small, TRUE, "the area that the turf of a hot stove joined")
	set_turfs_to_area(list(other_tiles[1]), other)

	stove.moveToNullspace()
	expect_kept(other, FALSE, "the area of a hot stove that is nowhere")
	stove.forceMove(small_tiles[1])

	for(var/way in list("deleted", "taken apart", "exploded"))
		var/obj/structure/sauna_stove/doomed = make_stove(other_tiles[2])
		set_stones(200, doomed)
		expect_kept(other, TRUE, "a hot stove before it is [way]")
		switch(way)
			if("deleted")
				qdel(doomed)
			if("taken apart")
				doomed.deconstruct(TRUE)
			if("exploded")
				doomed.ex_act(EXPLODE_DEVASTATE)
		if(!QDELETED(doomed))
			TEST_FAIL("a [way] stove is still there")
		expect_kept(other, FALSE, "a hot stove that was [way]")
		if(length(other.heat_keepers) || doomed.heated_area)
			TEST_FAIL("a [way] stove and its area still know each other")

/// 50 turfs are the most, each counted once
/datum/unit_test/room_test/sauna/area_heat/proc/check_size()
	var/area/big = make_area()
	var/list/big_tiles = tiles(1, 51)
	var/turf/last = big_tiles[51]
	var/turf/first = big_tiles[1]
	var/area/old_area = first.loc
	set_turfs_to_area(big_tiles - last, big)
	stove.forceMove(first)
	set_stones(200)
	expect_kept(big, TRUE, "a hot stove in an area of 50 turfs")
	var/list/listed = big.get_turfs_by_zlevel(last.z)
	listed += list(first, big_tiles[2], big_tiles[3])
	set_stones(200)
	expect_kept(big, TRUE, "a hot stove in an area of 50 turfs that lists 3 of them twice")
	listed.Cut(length(listed) - 2)
	set_turfs_to_area(list(last), big)
	set_stones(200)
	expect_kept(big, FALSE, "a hot stove in an area that grew to 51 turfs")
	set_turfs_to_area(big_tiles, old_area)

/// While nothing changes, a pass leaves the area's turfs alone
/datum/unit_test/room_test/sauna/area_heat/proc/check_untouched(area/small, list/small_tiles)
	set_turfs_to_area(tiles(12, 51), make_area())
	set_stones(20)
	expect_kept(small, FALSE, "a cold stove in the small area")
	var/turf/tile = small_tiles[8]
	for(var/changes in list(TRUE, FALSE))
		set_tile_atmos(tile, atmos_mode = ATMOS_MODE_SEALED)
		set_stones(200)
		var/list/raw = new /list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, raw)
		TEST_ASSERT_EQUAL(raw[MILLA_INDEX_ATMOS_MODE], changes ? ATMOS_MODE_NO_DECAY : ATMOS_MODE_SEALED, "the mode of a turf after a pass in which the area [changes ? "starts to keep" : "goes on keeping"] its heat")
	set_stones(20)

/// Who is in the sauna, and what it does to them
/datum/unit_test/room_test/sauna/people

/datum/unit_test/room_test/sauna/people/Run()
	// The room itself is too large for a sauna.
	var/list/turf/sauna_turfs = room_turfs & range(2, run_loc_floor_bottom_left)
	var/area/old_area = run_loc_floor_bottom_left.loc
	set_turfs_to_area(sauna_turfs, make_area())
	..()
	check_tick()
	set_turfs_to_area(sauna_turfs, old_area)

/datum/unit_test/room_test/sauna/people/checks()
	stove.stones_heat = SAUNA_STONES_CAPACITY * 200
	check_who()
	check_air()
	check_area()
	for(var/step in list(0.5, 2))
		check_stay(step)
	check_leaving()
	check_two_stoves()
	check_strain()
	check_mild()
	check_body_heat()
	check_large_area()

/// An area that is too large to keep its heat is no sauna
/datum/unit_test/room_test/sauna/people/proc/check_large_area()
	fill_room(T0C + 70, 5)
	stove.stones_heat = SAUNA_STONES_CAPACITY * 200
	var/mob/living/carbon/human/person = make_person()
	var/area/small_area = stove.loc.loc
	var/turf/far = room_turfs[length(room_turfs)]
	var/area/old_area = far.loc
	var/list/turf/rest = list()
	for(var/turf/tile as anything in room_turfs)
		if(tile.loc == old_area)
			rest += tile
	set_turfs_to_area(rest, small_area)
	TEST_ASSERT_NOT(small_area.has_at_most_turfs(SAUNA_MAX_TURFS), "the test area is still small")
	stove.process()
	if(get_effect(person))
		TEST_FAIL("a person in a large area is in a sauna")
	set_turfs_to_area(rest, old_area)
	stove.process()
	if(!get_effect(person))
		TEST_FAIL("a person isn't in the sauna once the area is small again")
	qdel(person)

/datum/unit_test/room_test/sauna/people/proc/make_person()
	RETURN_TYPE(/mob/living/carbon/human)
	return allocate(/mob/living/carbon/human, get_step(stove, EAST))

/datum/unit_test/room_test/sauna/people/proc/get_effect(mob/living/person)
	RETURN_TYPE(/datum/status_effect/sauna)
	return person.has_status_effect(/datum/status_effect/sauna)

/// Everyone who doesn't feel the sauna, each next to a person who does
/datum/unit_test/room_test/sauna/people/proc/check_who()
	fill_room(T0C + 70, 2)
	for(var/who in list("person", "corpse", "heat resistant person", "person in a fire suit", "person in a locker", "cyborg", "dog"))
		var/mob/living/carbon/human/control = make_person()
		var/mob/living/tested
		var/obj/structure/closet/locker
		switch(who)
			if("cyborg")
				tested = allocate(/mob/living/silicon/robot, get_step(stove, NORTH))
			if("dog")
				tested = allocate(/mob/living/simple_animal/pet/dog/corgi, get_step(stove, NORTH))
			else
				tested = make_person()
		switch(who)
			if("corpse")
				tested.set_stat(DEAD)
			if("heat resistant person")
				ADD_TRAIT(tested, TRAIT_RESIST_HEAT, "sauna_test")
			if("person in a fire suit")
				tested.equip_to_slot_or_del(new /obj/item/clothing/suit/fire/firefighter(tested), ITEM_SLOT_CLOTH_OUTER)
			if("person in a locker")
				locker = allocate(/obj/structure/closet, get_step(stove, NORTH))
				tested.forceMove(locker)
		stove.process()
		if(!get_effect(control))
			TEST_FAIL("a person next to a [who] isn't in the sauna")
		if(!!get_effect(tested) != (who == "person"))
			TEST_FAIL("a [who] is [get_effect(tested) ? "" : "not "]in the sauna")
		if(who == "person in a fire suit")
			var/mob/living/carbon/human/dressed = tested
			qdel(dressed.wear_suit)
			stove.process()
			if(!get_effect(tested))
				TEST_FAIL("a person who took a fire suit off isn't in the sauna")
		qdel(tested)
		qdel(locker)
		qdel(control)

	var/mob/living/carbon/human/plain = make_person()
	plain.equip_to_slot_or_del(new /obj/item/clothing/under/color/grey(plain), ITEM_SLOT_CLOTH_INNER)
	stove.process()
	if(!get_effect(plain))
		TEST_FAIL("a person in a jumpsuit isn't in the sauna")
	qdel(plain)

/// Air on the person's own turf over 45 C with 1 mol of vapor
/datum/unit_test/room_test/sauna/people/proc/check_air()
	for(var/list/air as anything in list(list(46, 1.01, TRUE), list(44.9, 5, FALSE), list(70, 0.99, FALSE)))
		var/mob/living/carbon/human/person = make_person()
		fill_room(T0C + 70, 5)
		fill_air(milla.get_turf_air(person.loc), MOLES_CELLSTANDARD, T0C + air[1], air[2])
		stove.process()
		if(!!get_effect(person) != air[3])
			TEST_FAIL("air of [air[1]] C with [air[2]] mol of vapor makes [get_effect(person) ? "a" : "no"] sauna")
		qdel(person)

/datum/unit_test/room_test/sauna/people/proc/check_area()
	fill_room(T0C + 70, 5)
	var/mob/living/carbon/human/person = make_person()
	var/turf/place = person.loc
	var/area/room = place.loc
	var/area/other = make_area()
	set_turfs_to_area(list(place), other)
	stove.process()
	if(get_effect(person))
		TEST_FAIL("a person in another area is in the sauna")
	set_turfs_to_area(list(place), room)
	stove.process()
	if(!get_effect(person))
		TEST_FAIL("a person back in the area isn't in the sauna")
	qdel(person)

/// Lets `seconds` pass for a person in the sauna
/datum/unit_test/room_test/sauna/people/proc/sit(mob/living/person, seconds, step = 2)
	for(var/i in 1 to round(seconds / step, 1))
		var/datum/status_effect/sauna/effect = get_effect(person)
		if(effect)
			effect.counted_until = world.time - step * (1 SECONDS)
		stove.process()

/datum/unit_test/room_test/sauna/people/proc/check_stay(step)
	var/label = "in passes of [step] s"
	fill_room(SAUNA_STRAIN_TEMPERATURE, SAUNA_STRAIN_VAPOR)
	var/mob/living/carbon/human/person = make_person()
	stove.process()
	var/datum/status_effect/sauna/effect = get_effect(person)
	TEST_ASSERT(effect, "a person isn't in the sauna")
	person.setStaminaLoss(60)
	sit(person, 10, step)
	expect_near(effect.heat_time, 10, "seconds counted in 10 s [label]", rounding = 0.01)
	expect_near(person.getStaminaLoss(), 40, "stamina loss of 60 after 10 s [label]", rounding = 0.2)

	sit(person, 250, step)
	if(effect.told_time)
		TEST_FAIL("260 s [label]: the person was already warned")
	sit(person, 30, step)
	TEST_ASSERT_EQUAL(effect.told_time, SAUNA_WARNING_TIME, "what a person was told after 290 s [label]")
	sit(person, 8, step)
	if(person.getStaminaLoss() || person.get_dizziness() || person.health < person.maxHealth)
		TEST_FAIL("298 s [label]: stamina loss [person.getStaminaLoss()], dizziness [person.get_dizziness()], health [person.health]")

	sit(person, 12, step)
	if(!person.get_dizziness())
		TEST_FAIL("310 s [label] don't make dizzy")
	expect_near(person.getStaminaLoss(), 10, "stamina loss after 310 s [label]", rounding = 2.1)
	sit(person, 168, step)
	expect_near(person.getStaminaLoss(), SAUNA_TIRING_LIMIT, "stamina loss after 478 s [label]", rounding = 0.1)
	if(person.health < person.maxHealth)
		TEST_FAIL("478 s [label] hurt: health [person.health]")

	// It doesn't help someone who is more tired than that already.
	person.setStaminaLoss(80)
	sit(person, 2, step)
	expect_near(person.getStaminaLoss(), 80, "stamina loss of 80 after 480 s [label]", rounding = 0.1)

	sit(person, 20, step)
	expect_near(person.getFireLoss(), 10, "burns after 500 s [label]", rounding = 1.1)
	sit(person, 98, step)
	expect_near(person.getFireLoss(), 59, "burns after 598 s [label]", rounding = 1.6)
	if(person.IsSleeping())
		TEST_FAIL("598 s [label]: the person fainted too early")
	sit(person, 4, step)
	if(!person.IsSleeping())
		TEST_FAIL("602 s [label]: the person didn't faint")
	qdel(person)

/// Outside, the time runs back twice as fast, does nothing and ends the effect at zero
/datum/unit_test/room_test/sauna/people/proc/check_leaving()
	fill_room(SAUNA_STRAIN_TEMPERATURE, SAUNA_STRAIN_VAPOR)
	var/mob/living/carbon/human/person = make_person()
	stove.process()
	sit(person, 200)
	var/datum/status_effect/sauna/effect = get_effect(person)
	leave(effect, 4)
	TEST_ASSERT_EQUAL(effect.heat_time, 200, "seconds counted 4 s after the last pass")
	if(!effect.get_examine_text())
		TEST_FAIL("a person in the sauna doesn't sweat")
	leave(effect, 10)
	if(effect.get_examine_text())
		TEST_FAIL("a person still sweats 10 s after leaving")
	TEST_ASSERT_EQUAL(effect.heat_time, 180, "seconds counted after 10 s outside")
	leave(effect, 89)
	TEST_ASSERT_EQUAL(effect.heat_time, 2, "seconds counted after 99 s outside")
	leave(effect, 6)
	if(get_effect(person) || !QDELETED(effect))
		TEST_FAIL("the effect doesn't end")
	if(person.has_alert("sauna"))
		TEST_FAIL("the alert stays after the effect")

	// Someone who leaves after 7 minutes gets no worse outside, and is warned again if they come back.
	stove.process()
	sit(person, 420)
	effect = get_effect(person)
	person.setStaminaLoss(0)
	leave(effect, 40)
	TEST_ASSERT_EQUAL(effect.told_time, SAUNA_TIRING_TIME, "what a person who cooled down to 340 s was told")
	leave(effect, 30)
	TEST_ASSERT_EQUAL(effect.told_time, 280, "what a person who cooled down to 280 s was told")
	leave(effect, 30)
	if(person.getStaminaLoss() || person.health < person.maxHealth)
		TEST_FAIL("100 s outside: stamina loss [person.getStaminaLoss()], health [person.health]")
	if(effect.told_time >= SAUNA_WARNING_TIME)
		TEST_FAIL("a person who cooled down to [effect.heat_time] s isn't warned again")
	qdel(person)

/// Lets `seconds` pass for a person no stove has reached meanwhile
/datum/unit_test/room_test/sauna/people/proc/leave(datum/status_effect/sauna/effect, seconds)
	effect.counted_until = world.time - seconds * (1 SECONDS)
	effect.last_stay = world.time - seconds * (1 SECONDS)
	effect.tick(1)

/datum/unit_test/room_test/sauna/people/proc/check_two_stoves()
	fill_room(SAUNA_STRAIN_TEMPERATURE, SAUNA_STRAIN_VAPOR)
	var/mob/living/carbon/human/person = make_person()
	var/obj/structure/sauna_stove/second = make_stove(get_step(stove, NORTH))
	second.stones_heat = stove.stones_heat
	second.process()
	TEST_ASSERT(get_effect(person), "the second stove doesn't warm a person")
	stove.process()
	var/datum/status_effect/sauna/effect = get_effect(person)
	for(var/i in 1 to 10)
		effect.counted_until = world.time - 2 SECONDS
		stove.process()
		second.process()
	TEST_ASSERT_EQUAL(effect.heat_time, 20, "seconds counted in 20 s with two stoves")
	qdel(second)
	qdel(person)

/// Hotter and more humid air strains more, and the harm comes faster and burns more
/datum/unit_test/room_test/sauna/people/proc/check_strain()
	var/mob/living/carbon/human/person = make_person()
	for(var/list/air as anything in list(list(80, 2, 1), list(62.5, 2, 0.5), list(80, 12, 2), list(62.5, 12, 1), list(80, 1, 0.9)))
		fill_room(T0C + air[1], air[2])
		expect_near(stove.get_strain(person), air[3], "strain of air at [air[1]] C with [air[2]] mol of vapor", rounding = 0.001)

	fill_room(T0C + 80, 12)
	stove.process()
	sit(person, 232)
	if(person.health < person.maxHealth)
		TEST_FAIL("232 s in thick steam burn")
	sit(person, 28)
	var/datum/status_effect/sauna/effect = get_effect(person)
	expect_near(effect.heat_time, 520, "seconds counted after 260 s in thick steam", rounding = 0.1)
	expect_near(person.getFireLoss(), 20, "burns after 260 s in thick steam", rounding = 2.1)
	qdel(person)

/// A mild sauna never harms, and someone overheated recovers in it
/datum/unit_test/room_test/sauna/people/proc/check_mild()
	fill_room(T0C + 55, 2)
	var/mob/living/carbon/human/person = make_person()
	stove.process()
	var/datum/status_effect/sauna/effect = get_effect(person)
	sit(person, 100)
	expect_near(effect.heat_time, 28.6, "seconds counted in 100 s of a mild sauna", rounding = 0.1)
	person.setStaminaLoss(30)
	sit(person, 1200)
	TEST_ASSERT_EQUAL(effect.heat_time, SAUNA_MILD_TIME, "seconds counted in 20 minutes of a mild sauna")
	if(effect.told_time || person.getStaminaLoss() || person.get_dizziness() || person.health < person.maxHealth)
		TEST_FAIL("20 minutes in a mild sauna: told [effect.told_time], stamina loss [person.getStaminaLoss()], dizziness [person.get_dizziness()], health [person.health]")

	effect.heat_time = 620
	effect.told_time = SAUNA_FAINTING_TIME
	sit(person, 170)
	TEST_ASSERT_EQUAL(effect.heat_time, 280, "seconds left of 620 after 170 s in a mild sauna")
	if(person.IsSleeping() || person.getStaminaLoss() || person.health < person.maxHealth)
		TEST_FAIL("recovering in a mild sauna: asleep [!!person.IsSleeping()], stamina loss [person.getStaminaLoss()], health [person.health]")
	sit(person, 60)
	TEST_ASSERT_EQUAL(effect.heat_time, SAUNA_MILD_TIME, "seconds left after 230 s in a mild sauna")
	TEST_ASSERT_EQUAL(effect.told_time, 0, "the last warning after 230 s in a mild sauna")

	// The line between a mild sauna and one that harms in the end lies at half the strain, 62.5 C.
	fill_room(T0C + 62, 2)
	sit(person, 100)
	TEST_ASSERT_EQUAL(effect.heat_time, SAUNA_MILD_TIME, "seconds counted just under the line")
	fill_room(T0C + 63, 2)
	sit(person, 100)
	expect_near(effect.heat_time, SAUNA_MILD_TIME + 51.4, "seconds counted just over the line", rounding = 0.1)
	TEST_ASSERT_EQUAL(effect.told_time, SAUNA_WARNING_TIME, "the last warning just over the line")

	// Where the strain drops for a moment the warning doesn't come again.
	fill_room(T0C + 55, 2)
	sit(person, 10)
	TEST_ASSERT_EQUAL(effect.told_time, SAUNA_WARNING_TIME, "the last warning after 10 s of a mild sauna")
	sit(person, 6)
	expect_near(effect.heat_time, 259.4, "seconds left after 16 s of a mild sauna", rounding = 0.1)
	TEST_ASSERT_EQUAL(effect.told_time, SAUNA_WARNING_TIME, "the last warning below its own time")
	qdel(person)

/// The body's own heat stays under its damage line in the hottest air a stove makes
/datum/unit_test/room_test/sauna/people/proc/check_body_heat()
	fill_room(SAUNA_AIR_LIMIT, 5)
	var/mob/living/carbon/human/person = make_person()
	for(var/i in 1 to 300)
		person.dna.species.handle_body_temperature(person, 2)
	if(person.coretemperature <= BODYTEMP_NORMAL + 1)
		TEST_FAIL("10 minutes at 80 C left the body at [person.coretemperature] K")
	if(person.coretemperature >= person.dna.species.heat_level_1 || person.getFireLoss())
		TEST_FAIL("10 minutes at 80 C took the body to [person.coretemperature] K with [person.getFireLoss()] of burns")
	qdel(person)

/// The effect works by itself once it is on someone, and goes away without a stove
/datum/unit_test/room_test/sauna/people/proc/check_tick()
	var/mob/living/carbon/human/person = make_person()
	var/datum/status_effect/sauna/effect = person.apply_status_effect(/datum/status_effect/sauna)
	effect.heat_time = 10
	var/deadline = world.time + 14 SECONDS
	UNTIL(QDELETED(effect) || world.time > deadline)
	if(!QDELETED(effect))
		TEST_FAIL("10 s in the sauna last more than 14 s outside: [effect.heat_time] s left")

/// Wood, fire, wrench and crowbar, by clicks
/datum/unit_test/room_test/sauna/handling
	/// Who clicks
	var/mob/living/carbon/human/user

/datum/unit_test/room_test/sauna/handling/Destroy()
	user = null
	return ..()

/datum/unit_test/room_test/sauna/handling/Run()
	stove = make_stove()
	user = allocate(/mob/living/carbon/human, get_step(stove, EAST))
	check_wood()
	check_lighting()
	check_extinguishing()
	check_wrench()
	check_examine()
	check_recipe()
	check_crowbar()
	// Leaves the room with plain air
	..()

/// Puts a new object in the user's empty hand
/datum/unit_test/room_test/sauna/handling/proc/take(tool_type, amount)
	user.drop_all_held_items()
	. = amount ? allocate(tool_type, get_turf(user), amount) : allocate(tool_type, get_turf(user))
	user.put_in_active_hand(.)

/datum/unit_test/room_test/sauna/handling/proc/check_wood()
	var/obj/item/stack/sheet/wood/wood = take(/obj/item/stack/sheet/wood, 25)
	click(user, wood, stove)
	TEST_ASSERT_EQUAL(wood.amount, 5, "planks left of 25")
	TEST_ASSERT_EQUAL(stove.wood_heat, 20 * SAUNA_PLANK_HEAT, "heat of the wood in a full stove")
	click(user, wood, stove)
	TEST_ASSERT_EQUAL(wood.amount, 5, "planks left after a click on a full stove")

	// A cyborg's stack is as large as its store, whatever its amount says.
	reset_stove()
	var/obj/item/stack/sheet/wood/cyborg/endless = allocate(/obj/item/stack/sheet/wood/cyborg)
	endless.source = new /datum/robot_energy_storage/wood
	stove.add_wood(user, endless)
	endless.source = null
	qdel(endless)
	TEST_ASSERT_EQUAL(stove.wood_heat, 20 * SAUNA_PLANK_HEAT, "heat of the wood a cyborg put in")

/datum/unit_test/room_test/sauna/handling/proc/check_lighting()
	var/obj/item/lighter/lighter = take(/obj/item/lighter)
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	for(var/obj/item/tool as anything in list(lighter, welder))
		user.drop_all_held_items()
		user.put_in_active_hand(tool)
		reset_stove(T20C, 5)
		click(user, tool, stove)
		if(stove.burning)
			TEST_FAIL("a cold [tool.type] lit the stove")
		if(tool == lighter)
			lighter.turn_on_lighter(user)
		else
			welder.tool_enabled = TRUE
		if(!tool.get_temperature())
			TEST_FAIL("[tool.type] isn't hot in the test")
		stove.wood_heat = 0
		click(user, tool, stove)
		if(stove.burning)
			TEST_FAIL("[tool.type] lit a stove without wood")
		stove.wood_heat = SAUNA_PLANK_HEAT
		stove.set_anchored(FALSE)
		click(user, tool, stove)
		if(stove.burning)
			TEST_FAIL("[tool.type] lit a stove that stands loose")
		stove.set_anchored(TRUE)
		click(user, tool, stove)
		if(!stove.burning)
			TEST_FAIL("[tool.type] didn't light the stove")
		TEST_ASSERT_EQUAL(stove.icon_state, "brazier_on_fire", "the look of a burning stove")

/datum/unit_test/room_test/sauna/handling/proc/check_extinguishing()
	reset_stove(T0C + 200, 5)
	stove.ignite()
	stove.water_act(10, T20C, user)
	if(stove.burning || stove.light_on)
		TEST_FAIL("water didn't put the fire out")
	TEST_ASSERT_EQUAL(stove.icon_state, "brazier", "the look of a stove that was put out")
	TEST_ASSERT_EQUAL(stove.wood_heat, 5 * SAUNA_PLANK_HEAT, "heat of the wood after the fire was put out")
	if(!(stove.datum_flags & DF_ISPROCESSING))
		TEST_FAIL("a stove that was put out doesn't cool down")

/// A click that is refused before the object is put to work
/datum/unit_test/room_test/sauna/handling/proc/expect_refused(obj/item/tool, label)
	var/anchored = stove.anchored
	var/start = world.time
	click(user, tool, stove)
	if(QDELETED(stove) || stove.anchored != anchored)
		TEST_FAIL("[tool.type] worked on [label]")
	if(world.time != start)
		TEST_FAIL("[tool.type] was put to work on [label] for [(world.time - start) / 10] s")

/// A click whose object takes its time, with something happening to the stove meanwhile
/datum/unit_test/room_test/sauna/handling/proc/click_and(obj/item/tool, datum/callback/meanwhile)
	INVOKE_ASYNC(src, PROC_REF(click), user, tool, stove)
	meanwhile.Invoke()
	var/deadline = world.time + 6 SECONDS
	UNTIL(world.time >= deadline)

/datum/unit_test/room_test/sauna/handling/proc/check_wrench()
	var/obj/item/wrench/wrench = take(/obj/item/wrench)
	reset_stove(T0C + 41)
	expect_refused(wrench, "a stove with stones at 41 C")
	reset_stove(T20C, 5)
	stove.ignite()
	expect_refused(wrench, "a burning stove")
	reset_stove(T20C, 5)
	click_and(wrench, CALLBACK(stove, TYPE_PROC_REF(/obj/structure/sauna_stove, ignite)))
	if(!stove.anchored)
		TEST_FAIL("a stove that was lit meanwhile was freed")
	reset_stove(T0C + 39)
	click(user, wrench, stove)
	if(stove.anchored)
		TEST_FAIL("a cold stove wasn't freed")
	var/turf/place = stove.loc
	stove.forceMove(allocate(/obj/structure/closet, place))
	if(stove.can_wrench(user))
		TEST_FAIL("a stove that doesn't stand on a floor can be fixed")
	stove.forceMove(place)
	click(user, wrench, stove)
	if(!stove.anchored)
		TEST_FAIL("a loose stove wasn't fixed")

/datum/unit_test/room_test/sauna/handling/proc/check_examine()
	reset_stove(T0C + 200, 3)
	stove.ignite()
	var/shown = jointext(stove.examine(user), " ")
	if(!findtext(shown, "горит огонь") || !findtext(shown, "<b>3</b> из 20") || !findtext(shown, "200 °C"))
		TEST_FAIL("a burning stove with 3 planks and stones at 200 C shows: [shown]")
	reset_stove(T20C)
	shown = jointext(stove.examine(user), " ")
	if(!findtext(shown, "Огонь не горит") || !findtext(shown, "нет дров") || !findtext(shown, "не горячее <b>20 °C"))
		TEST_FAIL("a cold empty stove shows: [shown]")

/datum/unit_test/room_test/sauna/handling/proc/check_recipe()
	var/datum/crafting_recipe/sauna_stove/recipe = locate() in GLOB.crafting_recipes
	TEST_ASSERT(recipe, "there is no recipe for the stove")
	TEST_ASSERT_EQUAL(recipe.result, /obj/structure/sauna_stove, "what the recipe makes")
	// Taking it apart gives back what it was built from.
	for(var/part in list(/obj/item/stack/sheet/metal, /obj/item/stack/sheet/mineral/sandstone))
		var/obj/structure/sauna_stove/doomed = make_stove(run_loc_floor_top_right)
		doomed.deconstruct(TRUE)
		var/obj/item/stack/given = locate(part) in run_loc_floor_top_right
		TEST_ASSERT_EQUAL(given?.amount, recipe.reqs[part], "[part] from a stove taken apart")
		for(var/obj/item/stack/left in run_loc_floor_top_right)
			qdel(left)

/datum/unit_test/room_test/sauna/handling/proc/check_crowbar()
	var/obj/item/crowbar/crowbar = take(/obj/item/crowbar)
	reset_stove(T20C, 3)
	expect_refused(crowbar, "a fixed stove")
	TEST_ASSERT(!QDELETED(stove), "a fixed stove was taken apart")
	stove.set_anchored(FALSE)
	reset_stove(T0C + 41, 3)
	expect_refused(crowbar, "a loose stove with stones at 41 C")
	TEST_ASSERT(!QDELETED(stove), "a stove with stones at 41 C was taken apart")
	reset_stove(T20C, 3)
	click_and(crowbar, CALLBACK(stove, TYPE_PROC_REF(/atom/movable, set_anchored), TRUE))
	TEST_ASSERT(!QDELETED(stove), "a stove that was fixed meanwhile was taken apart")
	stove.set_anchored(FALSE)
	var/turf/place = get_turf(stove)
	click(user, crowbar, stove)
	TEST_ASSERT(QDELETED(stove), "a loose cold stove wasn't taken apart")
	var/obj/item/stack/sheet/wood/wood = locate() in place
	TEST_ASSERT_EQUAL(wood?.amount, 3, "planks from a stove taken apart")
	for(var/obj/item/stack/left in place)
		qdel(left)

#undef SAUNA_TEST_BALANCE_TOLERANCE
#undef SAUNA_TEST_ROUNDING
#undef SAUNA_TEST_RATE_TOLERANCE
