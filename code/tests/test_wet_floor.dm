/// Moles of vapor a tile of air at 20 C can hold
#define WET_TEST_SATURATION 2.4
/// How far moles and joules may be off, as a share of what moved
#define WET_TEST_TOLERANCE 0.001

/// MILLA tasks of SSwet_floors since the server started
GLOBAL_VAR_INIT(wet_floor_test_tasks, 0)

/datum/milla_safe/wet_floor_pass/New()
	..()
	GLOB.wet_floor_test_tasks++

/// A floor whose air is up to the test
/turf/simulated/floor/plating/wet_floor_test
	/// What get_air() returns, if anything
	var/datum/gas_mixture/test_air

/turf/simulated/floor/plating/wet_floor_test/get_air()
	return test_air || ..()

/// Air that counts how often it is written
/datum/gas_mixture/wet_floor_test
	var/writes = 0

/datum/gas_mixture/wet_floor_test/set_gas(gas_specie, amount)
	writes++
	return ..()

/datum/gas_mixture/wet_floor_test/set_temperature(value)
	writes++
	return ..()

/datum/gas_mixture/wet_floor_test/add_vapor(amount, new_temperature)
	writes++
	return ..()

/// Shared setup of the tests of wet floors
/datum/unit_test/room_test/wet_floor
	abstract_type = /datum/unit_test/room_test/wet_floor
	/// Types of the turfs before the test, by turf
	var/list/old_types = list()

/datum/unit_test/room_test/wet_floor/New()
	. = ..()
	for(var/turf/tile as anything in available_turfs)
		old_types[tile] = tile.type

/datum/unit_test/room_test/wet_floor/Destroy()
	for(var/turf/tile as anything in old_types)
		if(tile.type != old_types[tile])
			tile.ChangeTurf(old_types[tile])
		qdel(tile.GetComponent(/datum/component/wet_floor))
	old_types.Cut()
	return ..()

/// The turf `x` and `y` tiles from the corner of the room, turned into `path`
/datum/unit_test/room_test/wet_floor/proc/place(x = 0, y = 0, path = /turf/simulated/floor/plating/wet_floor_test)
	RETURN_TYPE(/turf/simulated/floor)
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/spot = locate(corner.x + x, corner.y + y, corner.z)
	return spot.ChangeTurf(path)

/// The wet floor of a tile, with exactly this much on it
/datum/unit_test/room_test/wet_floor/proc/make_wet(turf/simulated/tile, water, ice = 0)
	RETURN_TYPE(/datum/component/wet_floor)
	qdel(tile.GetComponent(/datum/component/wet_floor))
	var/datum/component/wet_floor/wet_floor = tile.LoadComponent(/datum/component/wet_floor)
	wet_floor.add_litres(water, ice)
	return wet_floor

/datum/unit_test/room_test/wet_floor/proc/make_air(air_temperature, vapor = 0, nitrogen = MOLES_CELLSTANDARD)
	RETURN_TYPE(/datum/gas_mixture/wet_floor_test)
	var/datum/gas_mixture/wet_floor_test/air = new()
	air.set_gas(/datum/gas/nitrogen, nitrogen)
	air.set_gas(/datum/gas/water_vapor, vapor)
	air.set_temperature(air_temperature)
	air.writes = 0
	return air

/// Fails unless `value` is within `margin` of `wanted`
/datum/unit_test/room_test/wet_floor/proc/expect(value, wanted, margin, label)
	if(!(abs(value - wanted) <= margin))
		TEST_FAIL("[label]: [value], expected [wanted] within [margin]")

/// Fails unless the floor of a tile holds this much water and ice, in litres
/datum/unit_test/room_test/wet_floor/proc/expect_litres(turf/tile, water, ice, label)
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	expect(wet_floor?.water || 0, water, 0.000001 + water * 0.00001, "[label], litres of water")
	expect(wet_floor?.ice || 0, ice, 0.000001 + ice * 0.00001, "[label], litres of ice")

/// Fails unless a tile is wet with `strength`, one of the TURF_WET_ flags, and people slip on it as they do on `slip`
/datum/unit_test/room_test/wet_floor/proc/expect_slippery(turf/tile, strength, label, slip = strength)
	var/static/list/kinds = alist(
		TURF_WET_WATER = list(SLIPPERY_TIME_WATER, SLIPPERY_TURF | NO_SLIP_WHEN_WALKING),
		TURF_WET_LUBE = list(SLIPPERY_TIME_LUBE, SLIPPERY_TURF | SLIDE | SLIP_IGNORE_NO_SLIP_WATER | SLIP_WHEN_LYING),
		TURF_WET_ICE = list(SLIPPERY_TIME_ICE, SLIPPERY_TURF | SLIDE | SLIP_IGNORE_NO_SLIP_WATER | SLIP_WHEN_LYING),
		TURF_WET_PERMAFROST = list(SLIPPERY_TIME_ICE, SLIPPERY_TURF | SLIDE_ICE | SLIP_IGNORE_NO_SLIP_WATER),
	)
	var/datum/component/slippery/slippery = tile.GetComponent(/datum/component/slippery)
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	if(strength == TURF_DRY)
		if(slippery || wet_floor)
			TEST_FAIL("[label]: the floor is still [slippery ? "slippery" : "wet"]")
		return
	if(!slippery || !wet_floor)
		TEST_FAIL("[label]: the floor is not slippery")
		return
	var/list/kind = kinds[slip]
	if(wet_floor.highest_strength != strength || slippery.knockdown_time != kind[1] || slippery.lube_flags != kind[2])
		TEST_FAIL("[label]: slippery as [wet_floor.highest_strength], [slippery.knockdown_time] ds with flags [slippery.lube_flags], expected [strength], [kind[1]] ds with flags [kind[2]]")
	if(!wet_floor.current_overlay)
		TEST_FAIL("[label]: the floor doesn't look wet")

// MARK: Exchange with the air

/// What water and ice on a floor do to the air: water and heat are kept, no step goes past the balance, and it takes as long as it should
/datum/unit_test/room_test/wet_floor/exchange

/datum/unit_test/room_test/wet_floor/exchange/Run()
	var/turf/simulated/floor/tile = place()
	for(var/step in list(1, 5))
		// Water, ice, temperature of the air, its vapor and nitrogen, and what has to happen: moles that dry and litres that freeze, at least
		run_case(tile, step, "a puddle at 20 C", 1, 0, T20C, 0, MOLES_CELLSTANDARD, 0.5, 0)
		run_case(tile, step, "a full tile at 100 C", 10, 0, T100C, 0, MOLES_CELLSTANDARD, 5, 0)
		run_case(tile, step, "a full tile at 700 C", 10, 0, T0C + 700, 0, MOLES_CELLSTANDARD, 20, 0)
		run_case(tile, step, "a full tile at 700 C in thin air", 10, 0, T0C + 700, 0, 5, 0.1, 0)
		run_case(tile, step, "a puddle at -20 C", 0.5, 0, T0C - 20, 0, MOLES_CELLSTANDARD, 0, 0.4)
		run_case(tile, step, "a full tile at -170 C", 10, 0, T0C - 170, 0, MOLES_CELLSTANDARD, 0, 5)
		run_case(tile, step, "a full tile at -170 C in thin air", 10, 0, T0C - 170, 0, 2, 0, 0.0001)
		run_case(tile, step, "ice at 20 C", 0, 0.3, T20C, 0, MOLES_CELLSTANDARD, 0.1, -0.29)
		run_case(tile, step, "a lot of ice at 20 C", 0, 10, T20C, 0, MOLES_CELLSTANDARD, 0, -3)
		run_case(tile, step, "ice and water at 5 C", 1, 1, T0C + 5, 0, MOLES_CELLSTANDARD, 0.05, -0.5)
		run_case(tile, step, "a film at 1 C", 0.005, 0, T0C + 1, 0, MOLES_CELLSTANDARD, 0.1, 0)
	// One very long step stops at the same balance.
	run_case(tile, 1200, "a puddle at 20 C in one step", 1, 0, T20C, 0, MOLES_CELLSTANDARD, 0.4, 0)
	run_case(tile, 1200, "a puddle under 0 C in thin air in one step", 1, 0, T0C - 0.05, 0, 5, 0.05, 0)
	run_case(tile, 1200, "a puddle at -20 C in one step", 5, 0, T0C - 20, 0, MOLES_CELLSTANDARD, 0, 4)
	run_case(tile, 1200, "ice at 20 C in one step", 0, 10, T20C, 0, MOLES_CELLSTANDARD, 0, -4)
	check_aims(tile)
	check_speed(tile)
	check_times(tile)
	check_last_drops(tile)
	check_rest(tile)
	check_no_air(tile)
	check_look(tile)

/// Exchanges for two minutes in steps of `step` seconds and checks water, heat and the balance at each
/datum/unit_test/room_test/wet_floor/exchange/proc/run_case(turf/simulated/floor/tile, step, label, water, ice, temperature, vapor, nitrogen, least_dried, least_frozen)
	label = "[label], steps of [step] s"
	var/datum/component/wet_floor/wet_floor = make_wet(tile, water, ice)
	var/datum/gas_mixture/wet_floor_test/air = make_air(temperature, vapor, nitrogen)
	var/moles_before = vapor + (water + ice) * POOL_MOLES_PER_LITRE
	var/heat_moved = 0
	var/heat_error = 0
	for(var/i in 1 to max(round(120 / step), 1))
		var/old_temperature = air.temperature()
		var/old_capacity = air.heat_capacity()
		var/old_vapor = air.get_gas(/datum/gas/water_vapor)
		var/old_ice = wet_floor.ice
		var/old_litres = wet_floor.water + wet_floor.ice
		wet_floor.exchange(air, step)
		var/new_temperature = air.temperature()
		var/dried = air.get_gas(/datum/gas/water_vapor) - old_vapor
		var/freezing_heat = (wet_floor.ice - old_ice) * POOL_FREEZING_HEAT
		var/between = old_temperature + freezing_heat / old_capacity
		heat_moved += abs(freezing_heat) + dried * POOL_EVAPORATION_HEAT
		heat_error += (new_temperature - between) * air.heat_capacity() + dried * POOL_EVAPORATION_HEAT

		if(wet_floor.water < 0 || wet_floor.ice < 0 || dried < 0)
			return TEST_FAIL("[label]: step [i] left [wet_floor.water] l of water and [wet_floor.ice] l of ice, and dried [dried] mol")
		if(freezing_heat > 0 ? between > T0C + 0.001 : (freezing_heat < 0 && between < T0C - 0.001))
			return TEST_FAIL("[label]: step [i] took the air from [old_temperature] past 0 C to [between] K")
		if(abs(freezing_heat) > POOL_HEAT_TRANSFER * step * abs(old_temperature - T0C) * 1.001 + 0.1)
			return TEST_FAIL("[label]: step [i] moved [freezing_heat] J at [old_temperature] K")
		// The aim of a floor that got damp in this step was the lower one of a puddle.
		var/share = old_litres < WET_FLOOR_DAMP_LITRES ? WET_FLOOR_DAMP_VAPOR_SHARE : POOL_VAPOR_SHARE
		var/most = share * WATER_SATURATION_MOLES(min(new_temperature, T100C))
		if(dried > 0 && old_vapor + dried > most * 1.0001 + 0.0002)
			return TEST_FAIL("[label]: step [i] left [old_vapor + dried] mol of vapor at [new_temperature] K, the aim there is [most]")
		if(new_temperature < T0C - 200 || new_temperature > max(old_temperature, T0C) + 0.001)
			return TEST_FAIL("[label]: step [i] took the air from [old_temperature] to [new_temperature] K")

	var/total_dried = air.get_gas(/datum/gas/water_vapor) - vapor
	var/total_frozen = wet_floor.ice - ice
	var/moles_after = air.get_gas(/datum/gas/water_vapor) + (wet_floor.water + wet_floor.ice) * POOL_MOLES_PER_LITRE
	expect(moles_after, moles_before, moles_before * WET_TEST_TOLERANCE, "[label], moles of water in all")
	expect(heat_error, 0, heat_moved * WET_TEST_TOLERANCE + 1, "[label], heat out of nowhere while [heat_moved] J moved")
	if(total_dried < least_dried)
		TEST_FAIL("[label]: only [total_dried] mol dried")
	if(least_frozen < 0 ? total_frozen > least_frozen : total_frozen < least_frozen)
		TEST_FAIL("[label]: [total_frozen] l froze, expected [least_frozen] or more")

/// Drying stops at 40 % of what the air can hold, or at 80 % on a damp floor, and starts over neither of them
/datum/unit_test/room_test/wet_floor/exchange/proc/check_aims(turf/simulated/floor/tile)
	for(var/list/aim in list(list(1, 0.4), list(0.099, 0.8), list(0.101, 0.4)))
		var/datum/component/wet_floor/wet_floor = make_wet(tile, aim[1])
		// So much nitrogen that the air keeps its temperature
		var/datum/gas_mixture/air = make_air(T20C, 0, 100000)
		for(var/i in 1 to 400)
			wet_floor.exchange(air, 5)
			// The amount stays, so that only the air decides
			wet_floor.water = aim[1]
		var/share = air.get_gas(/datum/gas/water_vapor) / WET_TEST_SATURATION
		if(share < aim[2] * 0.94 || share > aim[2] * 1.001)
			TEST_FAIL("[aim[1]] l of water dry until the air holds [share] of what it can, expected [aim[2]]")
	// Ice next to little water counts for how damp the floor is.
	var/datum/component/wet_floor/mixed = make_wet(tile, 0.05, 1)
	var/datum/gas_mixture/chilly = make_air(T0C + 0.05, 0, 100000)
	for(var/i in 1 to 400)
		mixed.exchange(chilly, 5)
		mixed.water = 0.05
	var/mixed_aim = POOL_VAPOR_SHARE * WATER_SATURATION_MOLES(T0C + 0.05)
	expect(chilly.get_gas(/datum/gas/water_vapor), mixed_aim * 0.97, mixed_aim * 0.032, "vapor over 0.05 l of water and 1 l of ice")
	// Nothing dries out of ice.
	var/datum/component/wet_floor/icy = make_wet(tile, 0, 1)
	var/datum/gas_mixture/cold = make_air(T0C - 5)
	if(icy.exchange(cold, 60) || cold.get_gas(/datum/gas/water_vapor) || icy.ice != 1)
		TEST_FAIL("ice at -5 C dried")

/// Water covers 1 - 1/e of the way to its aim in 35 s from 0.05 l on, and slower in proportion under that, down to 7 %
/datum/unit_test/room_test/wet_floor/exchange/proc/check_speed(turf/simulated/floor/tile)
	for(var/list/speed in list(list(1, 1, 0.4), list(0.05, 1, 0.8), list(0.025, 0.5, 0.8), list(0.0035, 0.07, 0.8), list(0.001, 0.07, 0.8)))
		for(var/step in list(1, 5))
			var/datum/component/wet_floor/wet_floor = make_wet(tile, speed[1])
			var/datum/gas_mixture/air = make_air(T20C, 0, 100000)
			for(var/i in 1 to 35 / step)
				wet_floor.exchange(air, step)
				wet_floor.water = speed[1]
			var/wanted = speed[3] * WET_TEST_SATURATION * (1 - NUM_E ** -speed[2])
			expect(air.get_gas(/datum/gas/water_vapor), wanted, wanted * 0.02, "vapor over [speed[1]] l after 35 s in steps of [step] s")

/// How long floors take to dry
/datum/unit_test/room_test/wet_floor/exchange/proc/check_times(turf/simulated/floor/tile)
	for(var/step in list(1, 5))
		// The air of the tile alone, and air that a room keeps as it is
		expect(drying_time(tile, 0.005, 0, step, FALSE), 80, 20, "seconds a film takes to dry in dry air, steps of [step] s")
		expect(drying_time(tile, 0.005, 0.4 * WET_TEST_SATURATION, step, TRUE), 140, 15, "seconds a film takes to dry in air at 40 %, steps of [step] s")
		expect(drying_time(tile, 0.0999, 0.4 * WET_TEST_SATURATION, step, TRUE), 490, 30, "seconds 0.1 l takes to dry in air at 40 %, steps of [step] s")

/// No film stops short of dry with a rest too small to make vapor
/datum/unit_test/room_test/wet_floor/exchange/proc/check_last_drops(turf/simulated/floor/tile)
	var/stuck = 0
	for(var/i in 0 to 199)
		if(drying_time(tile, 0.003 + i * 0.00002, 0.7 * WET_TEST_SATURATION, 6, TRUE) >= 2000)
			stuck++
	if(stuck)
		TEST_FAIL("[stuck] of 200 films never dry in air at 70 %")

/datum/unit_test/room_test/wet_floor/exchange/proc/drying_time(turf/simulated/floor/tile, litres, vapor, step, kept)
	var/datum/component/wet_floor/wet_floor = make_wet(tile, litres)
	var/datum/gas_mixture/air = make_air(T20C, vapor)
	. = 0
	while(wet_floor.water && . < 2000)
		wet_floor.exchange(air, step)
		. += step
		if(kept)
			air = make_air(T20C, vapor)

/// A floor at rest writes nothing, and looks at its air again after 6 s; one that freezes or melts does so at once
/datum/unit_test/room_test/wet_floor/exchange/proc/check_rest(turf/simulated/floor/tile)
	for(var/list/rest in list(
		list("a puddle under its aim", 1, 0, T20C, 0.39 * WET_TEST_SATURATION, TRUE),
		list("a puddle in steam", 1, 0, T20C, 2 * WET_TEST_SATURATION, TRUE),
		list("ice in the cold", 0, 1, T0C - 20, 0, TRUE),
		list("ice in thin air", 0, 1, T20C, 0, TRUE, 0.5),
		list("a puddle in dry air", 1, 0, T20C, 0, FALSE),
		list("a puddle in the cold", 1, 0, T0C - 20, 0, FALSE),
		list("ice in the warmth", 0, 1, T20C, WET_TEST_SATURATION, FALSE),
	))
		var/datum/component/wet_floor/wet_floor = make_wet(tile, rest[2], rest[3])
		var/datum/gas_mixture/wet_floor_test/air = make_air(rest[4], rest[5], length(rest) > 6 ? rest[7] : MOLES_CELLSTANDARD)
		wet_floor.last_exchange = world.time - 1 SECONDS
		wet_floor.next_look = world.time
		wet_floor.exchange_until_now(air)
		if(!air.writes != rest[6])
			TEST_FAIL("[rest[1]] wrote its air [air.writes] times")
		var/busy = rest[1] == "a puddle in the cold" || rest[1] == "ice in the warmth"
		if(busy ? !isnull(wet_floor.next_look) : wet_floor.next_look != world.time + 6 SECONDS)
			TEST_FAIL("[rest[1]] looks at its air again in [wet_floor.next_look - world.time] ds")
	// Floors that got wet together spread over the seconds.
	var/list/looks = list()
	for(var/x in 0 to 5)
		var/datum/component/wet_floor/wet_floor = make_wet(place(x, 1), 1)
		var/datum/gas_mixture/wet_floor_test/air = make_air(T20C)
		wet_floor.exchange_until_now(air)
		if(air.writes)
			TEST_FAIL("a floor that got wet just now has dried already")
		looks["[wet_floor.next_look - world.time]"] = TRUE
	if(length(looks) != 6)
		TEST_FAIL("six floors that got wet together look again at [json_encode(looks)] ds")

/// Without air, water turns to ice and nothing else happens; inside a closed turf nothing does
/datum/unit_test/room_test/wet_floor/exchange/proc/check_no_air(turf/simulated/floor/tile)
	for(var/nitrogen in list(0, 0.9, 1.1))
		var/datum/component/wet_floor/wet_floor = make_wet(tile, 1, 0.5)
		var/datum/gas_mixture/wet_floor_test/air = make_air(T20C, 0, nitrogen)
		wet_floor.exchange(air, 1)
		var/thin = nitrogen < WET_FLOOR_LEAST_MOLES
		if(thin != (wet_floor.ice == 1.5 && !wet_floor.water && !air.writes))
			TEST_FAIL("in [nitrogen] mol of air, 1 l of water and 0.5 l of ice became [wet_floor.water] and [wet_floor.ice] l, and the air was written [air.writes] times")
	var/datum/component/wet_floor/closed = make_wet(tile, 1, 0.5)
	closed.last_exchange = world.time - 1 MINUTES
	closed.exchange_until_now(null)
	expect_litres(tile, 1, 0.5, "a closed turf")

/// The floor is icy while at least half of what is on it is ice
/datum/unit_test/room_test/wet_floor/exchange/proc/check_look(turf/simulated/floor/tile)
	for(var/list/mix in list(list(0.9, 0, TURF_WET_WATER), list(0.51, 0.49, TURF_WET_WATER), list(0.5, 0.5, TURF_WET_ICE), list(0, 0.001, TURF_WET_ICE)))
		var/datum/component/wet_floor/wet_floor = make_wet(tile, mix[1], mix[2])
		expect_slippery(tile, mix[3], "[mix[1]] l of water and [mix[2]] l of ice")
		if(tile.is_wet() != ((mix[1] ? TURF_WET_WATER : 0) | (mix[2] ? TURF_WET_ICE : 0)))
			TEST_FAIL("[mix[1]] l of water and [mix[2]] l of ice are wet as [tile.is_wet()]")
		if(wet_floor.current_overlay != (mix[3] == TURF_WET_ICE ? wet_floor.ice_overlay : wet_floor.water_overlay))
			TEST_FAIL("[mix[1]] l of water and [mix[2]] l of ice have the wrong look")
	// Freezing and drying up show in the next pass.
	var/datum/component/wet_floor/freezing = make_wet(tile, 0.005)
	freezing.exchange(make_air(T0C - 20), 5)
	freezing.process()
	expect_slippery(tile, TURF_WET_ICE, "a frozen film")
	freezing.exchange(make_air(T20C), 5)
	freezing.process()
	expect_slippery(tile, TURF_WET_WATER, "a molten film")
	for(var/i in 1 to 40)
		freezing.exchange(make_air(T20C), 5)
	freezing.process()
	expect_slippery(tile, TURF_DRY, "a dried film")
	// At 0 C nothing melts, so ice gets the upper hand only by the water that dries.
	var/datum/component/wet_floor/drying = make_wet(tile, 1.001, 1)
	expect_slippery(tile, TURF_WET_WATER, "a little more water than ice")
	drying.exchange(make_air(T0C + 0.05), 60)
	drying.process()
	expect_slippery(tile, TURF_WET_ICE, "ice whose water dried a little")

// MARK: Callers

/// What the times of MakeSlippery() and MakeDry() do, and lube, permafrost and floors that stay wet
/datum/unit_test/room_test/wet_floor/callers

/datum/unit_test/room_test/wet_floor/callers/Run()
	var/turf/simulated/floor/plating/wet_floor_test/tile = place()
	tile.test_air = make_air(T20C)
	check_times_given(tile)
	check_drying(tile)
	check_limits(tile)
	check_timers(tile)
	check_permanent(tile)
	check_callers(tile)

/datum/unit_test/room_test/wet_floor/callers/proc/check_times_given(turf/simulated/floor/tile)
	for(var/kind in list(TURF_WET_WATER, TURF_WET_ICE))
		var/icy = kind == TURF_WET_ICE
		make_dry(tile)
		tile.MakeSlippery(kind, 80 SECONDS)
		expect_litres(tile, icy ? 0 : 0.005, icy ? 0.005 : 0, "80 s of [kind]")
		expect_slippery(tile, kind, "80 s of [kind]")
		tile.MakeSlippery(kind, 40 SECONDS)
		expect_litres(tile, icy ? 0 : 0.005, icy ? 0.005 : 0, "40 s of [kind] after 80")
		tile.MakeSlippery(kind, 5 SECONDS, 16 SECONDS)
		expect_litres(tile, icy ? 0 : 0.006, icy ? 0.006 : 0, "16 s added to [kind]")
		tile.MakeSlippery(kind, 5 SECONDS, 10 MINUTES)
		expect_litres(tile, icy ? 0 : 0.01875, icy ? 0.01875 : 0, "10 min added to [kind], 5 at most")
		tile.MakeSlippery(kind, 5 SECONDS, 80 SECONDS, 160 SECONDS)
		expect_litres(tile, icy ? 0 : 0.01875, icy ? 0.01875 : 0, "a lower maximum of [kind]")
		make_dry(tile)
		tile.MakeSlippery(kind, 80 SECONDS, 0, 40 SECONDS)
		expect_litres(tile, icy ? 0 : 0.0025, icy ? 0.0025 : 0, "a minimum over the maximum of [kind]")
		make_wet(tile, icy ? 0 : 3, icy ? 3 : 0)
		tile.MakeSlippery(kind, 80 SECONDS, 80 SECONDS)
		expect_litres(tile, icy ? 0 : 3, icy ? 3 : 0, "80 s of [kind] on a deep puddle")

/datum/unit_test/room_test/wet_floor/callers/proc/make_dry(turf/simulated/floor/tile)
	qdel(tile.GetComponent(/datum/component/wet_floor))

/datum/unit_test/room_test/wet_floor/callers/proc/check_drying(turf/simulated/floor/tile)
	make_wet(tile, 1, 0.4)
	tile.MakeDry()
	expect_litres(tile, 0, 0.4, "MakeDry() by default")
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	wet_floor.process()
	expect_slippery(tile, TURF_WET_ICE, "ice after MakeDry()")
	tile.MakeDry(TURF_WET_ICE, TRUE)
	expect_slippery(tile, TURF_DRY, "ice after MakeDry() of ice")
	make_wet(tile, 0.005, 0.005)
	tile.MakeDry(TURF_WET_WATER, TRUE, 40 SECONDS)
	expect_litres(tile, 0.0025, 0.005, "40 s of water dried")
	tile.MakeDry(TURF_WET_ALL, TRUE, 40 SECONDS)
	expect_litres(tile, 0, 0.0025, "40 s of everything dried")
	tile.MakeDry(TURF_WET_ALL, TRUE)
	expect_slippery(tile, TURF_DRY, "everything dried")

/datum/unit_test/room_test/wet_floor/callers/proc/check_limits(turf/simulated/floor/tile)
	make_dry(tile)
	expect(tile.add_floor_water(4), 4, 0.00001, "litres that fit on a dry floor")
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	expect(wet_floor.add_litres(1, 2), 3, 0.00001, "litres of water and ice that fit")
	expect(tile.add_floor_water(5), 3, 0.00001, "litres that fit on 7 l")
	expect(tile.add_floor_water(5), 0, 0.00001, "litres that fit on a full floor")
	expect_litres(tile, 8, 2, "a full floor")
	tile.MakeSlippery(TURF_WET_ICE, INFINITY, 0, INFINITY)
	expect_litres(tile, 8, 2, "ice without end on a full floor")
	expect(tile.take_floor_water(3), 3, 0.00001, "litres taken")
	expect(tile.take_floor_water(30), 5, 0.00001, "all the water taken")
	expect_litres(tile, 0, 2, "what is left of a full floor")
	expect(tile.take_floor_water(1), 0, 0.00001, "water taken out of ice")
	make_dry(tile)
	expect(tile.take_floor_water(1), 0, 0, "litres taken from a dry floor")
	make_wet(tile, 1)
	tile.take_floor_water(1)
	expect_slippery(tile, TURF_DRY, "a floor whose water was taken")
	tile.add_floor_water(WET_FLOOR_TRACE_LITRES)
	expect_slippery(tile, TURF_DRY, "a dry floor with a trace of water")
	make_wet(tile, 0.001)
	expect(tile.add_floor_water(WET_FLOOR_TRACE_LITRES), WET_FLOOR_TRACE_LITRES, 0.0000001, "a trace of water on a wet floor")
	// The check of new wet floors comes after that, and has nothing to complain about.
	make_dry(tile)
	tile.MakeSlippery(TURF_WET_WATER, 80 SECONDS)
	tile.MakeDry()
	wet_floor = tile.GetComponent(/datum/component/wet_floor)
	wet_floor.gc(TRUE)
	expect_slippery(tile, TURF_DRY, "a floor dried as soon as it got wet")

/// Lube and permafrost dry by time: at 20 C, 2 s go in 3. A floor that was slippery already stays as slippery as it was
/datum/unit_test/room_test/wet_floor/callers/proc/check_timers(turf/simulated/floor/plating/wet_floor_test/tile)
	for(var/list/kind in list(list(TURF_WET_LUBE, TURF_WET_LUBE), list(TURF_WET_PERMAFROST, TURF_WET_ICE)))
		for(var/water in list(0, 2))
			for(var/ice in list(0, 3))
				var/label = "[kind[1]] with [water] l of water and [ice] l of ice"
				tile.test_air = make_air(T20C)
				make_dry(tile)
				if(water || ice)
					make_wet(tile, water, ice)
				tile.MakeSlippery(kind[1], 120 SECONDS)
				var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
				var/warm_strength = ice > water ? max(TURF_WET_ICE, kind[1]) : kind[1]
				var/slip = ice > water ? TURF_WET_ICE : (water ? TURF_WET_WATER : kind[1])
				expect_slippery(tile, warm_strength, label, slip)
				wet_floor.last_process = world.time - 3 SECONDS
				wet_floor.process()
				expect(wet_floor.time_left_list["[kind[1]]"], 1200 - 20, 0.1, "[label], time left after 3 s at 20 C")
				expect_litres(tile, water, ice, "[label] after 3 s")
				expect_slippery(tile, warm_strength, "[label] after 3 s", slip)

				// In the cold the time stands still, and permafrost turns into ice.
				tile.test_air = make_air(T0C - 10)
				wet_floor.last_process = world.time - 3 SECONDS
				wet_floor.process()
				expect(wet_floor.time_left_list["[kind[1]]"], 1180, 0.1, "[label], time left after 3 s at -10 C")
				expect_slippery(tile, kind[2], "[label] in the cold", slip)
				expect_litres(tile, water, ice, "[label] in the cold")

				// Permafrost melts into the water its time stands for.
				tile.test_air = make_air(T20C)
				wet_floor.last_process = world.time
				wet_floor.process()
				var/melted = kind[1] == TURF_WET_PERMAFROST ? max(water, 1180 * WET_FLOOR_LITRES_PER_TIME) : water
				expect_litres(tile, melted, ice, "[label] back at 20 C")
				if(kind[1] == TURF_WET_LUBE)
					expect(wet_floor.time_left_list["[kind[1]]"], 1180, 0.1, "[label], time left back at 20 C")
				else if(length(wet_floor.time_left_list))
					TEST_FAIL("[label]: the permafrost stayed")

	// Over 100 C lube is gone at once, and the water under it isn't.
	make_wet(tile, 2)
	tile.MakeSlippery(TURF_WET_LUBE, 120 SECONDS)
	tile.test_air = make_air(T100C + 10)
	var/datum/component/wet_floor/hot = tile.GetComponent(/datum/component/wet_floor)
	hot.last_process = world.time - 1 SECONDS
	hot.process()
	expect_litres(tile, 2, 0, "water under lube at 110 C")
	expect_slippery(tile, TURF_WET_WATER, "water under lube at 110 C")
	tile.test_air = make_air(T20C)

/datum/unit_test/room_test/wet_floor/callers/proc/check_permanent(turf/simulated/floor/tile)
	for(var/kind in list(TURF_WET_LUBE, TURF_WET_PERMAFROST))
		make_dry(tile)
		tile.MakeSlippery(kind, INFINITY, 0, INFINITY, TRUE)
		tile.add_floor_water(1)
		tile.MakeDry()
		var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
		if(!wet_floor || (wet_floor in SSwet_floors.processing))
			TEST_FAIL("a floor that stays wet with [kind] is processed, or gone")
			continue
		expect_slippery(tile, kind, "a floor that stays wet with [kind]")
	tile.MakeDry(TURF_WET_ALL, TRUE)
	expect_slippery(tile, TURF_DRY, "a floor that stayed wet, dried by force")

/datum/unit_test/room_test/wet_floor/callers/proc/check_callers(turf/simulated/floor/tile)
	var/static/list/reagents = list(
		/datum/reagent/lube = TURF_WET_LUBE,
		/datum/reagent/consumable/cornoil = TURF_WET_WATER,
		/datum/reagent/cryostylane = TURF_WET_ICE,
		/datum/reagent/water = TURF_WET_WATER,
	)
	for(var/path in reagents)
		make_dry(tile)
		var/datum/reagent/reagent = new path()
		reagent.reaction_turf(tile, 10)
		expect_slippery(tile, reagents[path], "[path]")
		if(reagents[path] == TURF_WET_LUBE)
			reagent = new /datum/reagent/medicine/degreaser()
		else
			reagent = new /datum/reagent/drying_agent()
		tile.MakeSlippery(TURF_WET_WATER, 80 SECONDS)
		reagent.reaction_turf(tile, 10)
		var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
		wet_floor.process()
		expect_slippery(tile, reagents[path] == TURF_WET_ICE ? TURF_WET_ICE : TURF_DRY, "[path] after [reagent.type]")
	make_dry(tile)
	tile.water_act(5, T20C, null)
	expect_litres(tile, 0.005, 0, "water_act()")
	if(!tile.is_wet())
		TEST_FAIL("water_act() left the floor dry")
	SEND_SIGNAL(tile, COMSIG_TURF_MAKE_DRY, TURF_WET_WATER, TRUE, INFINITY)
	if(tile.is_wet())
		TEST_FAIL("the signal of drying boots left the floor wet")
	for(var/path in list(/turf/simulated/floor/noslip, /turf/simulated/floor/plating/asteroid, /turf/simulated/floor/chasm))
		var/turf/simulated/floor/dry_kind = place(3, 3, path)
		if(dry_kind.add_floor_water(1) || dry_kind.GetComponent(/datum/component/wet_floor))
			TEST_FAIL("[path] got wet")

// MARK: Turfs and pools

/// Water goes with copied turfs and moved components, condenses into pools, and leaves nothing behind
/datum/unit_test/room_test/wet_floor/moved

/datum/unit_test/room_test/wet_floor/moved/Run()
	check_copies()
	check_transfer()
	check_landing()
	check_pools()
	check_removal()

/datum/unit_test/room_test/wet_floor/moved/proc/check_copies()
	for(var/already in list(0, 2))
		var/turf/simulated/floor/source = place(0, 0)
		var/turf/simulated/floor/copy = place(1, 0)
		make_wet(source, 1, 3)
		source.MakeSlippery(TURF_WET_LUBE, 60 SECONDS)
		if(already)
			make_wet(copy, already)
		source.copyTurf(copy)
		expect_litres(copy, 1 + already, 3, "a copy of a turf that had [already] l")
		expect_litres(source, 0, 0, "a copied turf")
		expect_slippery(copy, TURF_WET_LUBE, "a copy of a turf that had [already] l", already ? TURF_WET_WATER : TURF_WET_LUBE)
		qdel(source.GetComponent(/datum/component/wet_floor))
		qdel(copy.GetComponent(/datum/component/wet_floor))
	// Another type of turf becomes a copy with the water, and a puddle alone leaves the source dry.
	var/turf/simulated/floor/puddle = place(0, 0)
	make_wet(puddle, 1)
	var/turf/simulated/floor/changed = place(1, 0, /turf/simulated/floor/plasteel)
	puddle.copyTurf(changed)
	expect_litres(locate(changed.x, changed.y, changed.z), 1, 0, "a turf that became a copy")
	expect_slippery(puddle, TURF_DRY, "a copied turf")
	// A floor that dried since its last pass has nothing to give.
	var/turf/simulated/floor/dried = place(0, 0)
	var/turf/simulated/floor/dry_copy = place(1, 0)
	qdel(dry_copy.GetComponent(/datum/component/wet_floor))
	make_wet(dried, 1)
	dried.MakeDry()
	dried.copyTurf(dry_copy)
	expect_slippery(dried, TURF_DRY, "a turf copied just after it dried")
	expect_slippery(dry_copy, TURF_DRY, "a copy of a turf that just dried")
	make_wet(dried, 1)
	dried.MakeDry()
	make_wet(dry_copy, 1)
	dry_copy.TakeComponent(dried.GetComponent(/datum/component/wet_floor))
	expect_litres(dry_copy, 1, 0, "a wet turf that took the components of one that just dried")
	// Permafrost that the cold turned into ice melts on the copy too.
	var/turf/simulated/floor/plating/wet_floor_test/frozen = place(0, 0)
	var/turf/simulated/floor/plating/wet_floor_test/thawed = place(1, 0)
	qdel(thawed.GetComponent(/datum/component/wet_floor))
	frozen.test_air = make_air(T0C - 10)
	frozen.MakeSlippery(TURF_WET_PERMAFROST, 60 SECONDS)
	var/datum/component/wet_floor/iced = frozen.GetComponent(/datum/component/wet_floor)
	iced.process()
	frozen.copyTurf(thawed)
	thawed.test_air = make_air(T20C)
	var/datum/component/wet_floor/melting = thawed.GetComponent(/datum/component/wet_floor)
	melting.last_process = world.time
	melting.process()
	expect_litres(thawed, 60 SECONDS * WET_FLOOR_LITRES_PER_TIME, 0, "a copy of iced permafrost at 20 C")
	expect_slippery(thawed, TURF_WET_WATER, "a copy of iced permafrost at 20 C")
	qdel(melting)
	qdel(frozen.GetComponent(/datum/component/wet_floor))

/datum/unit_test/room_test/wet_floor/moved/proc/check_transfer()
	for(var/already in list(0, 2))
		var/turf/simulated/floor/source = place(0, 1)
		var/turf/simulated/floor/target = place(1, 1)
		make_wet(source, 1)
		if(already)
			make_wet(target, already)
		else
			qdel(target.GetComponent(/datum/component/wet_floor))
		var/overlays_before = length(target.overlays)
		target.TakeComponent(source.GetComponent(/datum/component/wet_floor))
		expect_litres(target, 1 + already, 0, "a turf with [already] l that took the components of another")
		expect_slippery(target, TURF_WET_WATER, "a turf with [already] l that took the components of another")
		expect_slippery(source, TURF_DRY, "a turf whose components were taken")
		if(length(target.overlays) != overlays_before + !already)
			TEST_FAIL("a turf with [already] l got [length(target.overlays) - overlays_before] overlays with the components of another")
		var/datum/component/slippery/slippery = target.GetComponent(/datum/component/slippery)
		if(slippery?.on_slip_callback?.object != target.GetComponent(/datum/component/wet_floor))
			TEST_FAIL("a turf with [already] l is slippery by a wet floor that is gone")

/// A record as MILLA makes it for a tile that condensed
/datum/unit_test/room_test/wet_floor/moved/proc/make_record(turf/tile, moles, temperature = T20C)
	var/list/record = new /list(MILLA_INTERESTING_TILE_SIZE)
	record[MILLA_INDEX_TURF] = tile
	record[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_CONDENSATION
	record[MILLA_INDEX_TEMPERATURE] = temperature
	record[MILLA_INDEX_AIRFLOW_X] = 0
	record[MILLA_INDEX_AIRFLOW_Y] = 0
	record[MILLA_INDEX_CONDENSED_MOLES] = moles
	return record

/// Condensed moles land once, also those of a pass that was cut short
/datum/unit_test/room_test/wet_floor/moved/proc/check_landing()
	var/turf/simulated/floor/first = place(0, 2)
	var/turf/simulated/floor/second = place(2, 2)
	var/list/records = make_record(first, 55.5) + make_record(null, 55.5) + make_record(second, 111, T0C - 30) + make_record(first, 27.75, T100C + 100)
	SSair.land_condensation(records)
	SSair.land_condensation(records)
	SSair.land_condensation(list())
	expect_litres(first, 1.5, 0, "two reports of a tile")
	expect_litres(second, 2, 0, "a report at -30 C")

	var/turf/simulated/floor/cut = place(3, 2)
	// A sealed closed tile of its own, so that nothing else reaches the floor
	var/deadline = world.time + 10 SECONDS
	UNTIL(!length(SSair.interesting_run) || world.time > deadline)
	SSair.interesting_run += make_record(cut, 55.5)
	var/start = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start + 3 || world.time > deadline)
	var/datum/component/wet_floor/wet_floor = cut.GetComponent(/datum/component/wet_floor)
	// It may have dried a little since.
	expect(wet_floor ? wet_floor.water + wet_floor.ice : 0, 1, 0.01, "litres of a pass that was cut short")

/datum/unit_test/room_test/wet_floor/moved/proc/check_pools()
	var/turf/simulated/floor/pool/tile = place(5, 0, /turf/simulated/floor/pool)
	SSair.land_condensation(make_record(tile, 111))
	expect_litres(tile, 2, 0, "vapor over the bottom of an empty pool")
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	wet_floor.add_litres(0, 1)
	tile.pool.add_water(500, T20C)
	expect(tile.pool.litres + tile.pool.litres_rest, 503, 0.001, "litres of a pool that rose over a puddle")
	expect(tile.pool.ice() + (T20C - tile.pool.temperature) * tile.pool.litres * POOL_SPECIFIC_HEAT / POOL_FREEZING_HEAT, 1, 0.3, "ice of the puddle in the pool, or the cold it left")
	expect_slippery(tile, TURF_DRY, "the bottom of a full pool")
	var/temperature = tile.pool.temperature
	SSair.land_condensation(make_record(tile, 111, T0C + 90))
	expect(tile.pool.litres + tile.pool.litres_rest, 505, 0.001, "litres of a pool with vapor condensed over it")
	expect(tile.pool.temperature, (temperature * 503 + (T0C + 90) * 2) / 505, 0.01, "temperature of a pool with vapor of 90 C condensed over it")
	expect_slippery(tile, TURF_DRY, "a pool with vapor condensed over it")

/datum/unit_test/room_test/wet_floor/moved/proc/check_removal()
	var/turf/simulated/floor/tile = place(0, 4)
	var/overlays_before = length(tile.overlays)
	for(var/way in list("dried", "deleted", "rebuilt"))
		var/datum/component/wet_floor/wet_floor = make_wet(tile, 1)
		if(length(tile.overlays) <= overlays_before)
			TEST_FAIL("a puddle adds no overlay")
		wet_floor.process()
		if(!(wet_floor in SSwet_floors.due) || !(wet_floor in SSwet_floors.processing))
			TEST_FAIL("a new puddle doesn't wait for its exchange")
		switch(way)
			if("dried")
				tile.MakeDry(TURF_WET_ALL, TRUE)
			if("deleted")
				qdel(wet_floor)
			if("rebuilt")
				tile = tile.ChangeTurf(/turf/simulated/floor/plasteel)
				overlays_before = length(tile.overlays)
		if(!QDELETED(wet_floor) || (wet_floor in SSwet_floors.due) || (wet_floor in SSwet_floors.processing))
			TEST_FAIL("SSwet_floors keeps a [way] puddle")
		if(length(tile._listen_lookup) && (tile._listen_lookup[COMSIG_TURF_MAKE_DRY] || tile._listen_lookup[COMSIG_TURF_IS_WET]))
			TEST_FAIL("a [way] puddle still listens to its turf")
		expect_slippery(tile, TURF_DRY, "a [way] puddle")
		if(length(tile.overlays) != overlays_before)
			TEST_FAIL("a [way] puddle leaves [length(tile.overlays) - overlays_before] overlays")

// MARK: In the running game

/// Steam on a closed tile condenses, lands and dries with the real MILLA and SSwet_floors, and its haze thickens
/datum/unit_test/room_test/wet_floor/steam
	/// What the last look found, as list(moles of vapor, kelvins), null while one is under way
	var/list/found

/datum/unit_test/room_test/wet_floor/steam/Run()
	var/turf/simulated/floor/tile = place(2, 2, /turf/simulated/floor/plasteel)
	// Two tiles open to each other: steam from the first gathers over the second.
	var/turf/simulated/floor/hot = place(4, 2, /turf/simulated/floor/plasteel)
	var/turf/simulated/floor/hazy = place(5, 2, /turf/simulated/floor/plasteel)
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs, which would open the sealed tiles again.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	// A changed turf takes in the air around it a little later.
	var/settled = world.time + 1 SECONDS
	UNTIL(world.time >= settled)
	write(hot, 50, 380, open = EAST)
	write(hazy, 0, 380, open = WEST)
	write(tile, 10, T20C)
	var/tasks_before = GLOB.wet_floor_test_tasks
	var/start = world.time
	for(var/turf/simulated/floor/other in available_turfs)
		if(!(other in list(tile, hot, hazy)))
			other.MakeSlippery(TURF_WET_WATER, 80 SECONDS)
	var/turf/simulated/closed = place(0, 5, /turf/simulated/wall)
	make_wet(closed, 1)
	var/list/hazes = list()
	while(world.time < start + 14 SECONDS)
		if(length(hazy.atmos_overlay_types))
			hazes |= hazy.atmos_overlay_types
		stoplag()
	var/tasks = GLOB.wet_floor_test_tasks - tasks_before
	var/seconds = (world.time - start) / (1 SECONDS)
	write(tile, null, null)
	var/vapor = found[1]
	var/temperature = found[2]
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	var/litres = wet_floor ? wet_floor.water + wet_floor.ice : 0
	for(var/turf/simulated/sealed in list(tile, hot, hazy))
		write(sealed, 0, T20C, open = ALL)
		sealed.recalculate_atmos_connectivity()

	if(wet_floor && world.time - wet_floor.last_exchange > 8 SECONDS)
		TEST_FAIL("a wet floor last traded with its air [world.time - wet_floor.last_exchange] ds ago")
	expect_litres(closed, 1, 0, "a wet wall")
	if(litres < 2 / POOL_MOLES_PER_LITRE)
		TEST_FAIL("10 mol of steam left [litres] l of water on the floor")
	expect(vapor + litres * POOL_MOLES_PER_LITRE, 10, 0.01, "moles of steam in the air and on the floor")
	// The heat of the vapor that is on the floor now
	var/capacity = MOLES_N2STANDARD * 20 + MOLES_O2STANDARD * 20 + vapor * SPECIFIC_HEAT_WATER_VAPOR
	expect(temperature, T20C + litres * POOL_MOLES_PER_LITRE * POOL_EVAPORATION_HEAT / capacity, 0.3, "temperature of the tile that condensed")
	if(!tasks || tasks > seconds + 2)
		TEST_FAIL("SSwet_floors ran [tasks] MILLA tasks in [seconds] s")
	if(length(hazes) < 2)
		TEST_FAIL("steam that gathers over a tile had [length(hazes)] looks")

/// Seals a tile against air and heat but for its `open` sides and fills it, unless `vapor` is null, then reads it
/datum/unit_test/room_test/wet_floor/steam/proc/write(turf/tile, vapor, temperature, open = NONE)
	found = null
	var/datum/milla_safe/wet_floor_test/milla = new()
	milla.invoke_async(src, tile, vapor, temperature, open)
	var/deadline = world.time + 10 SECONDS
	UNTIL(!isnull(found) || world.time > deadline)

/datum/milla_safe/wet_floor_test

/datum/milla_safe/wet_floor_test/on_run(datum/unit_test/room_test/wet_floor/steam/test, turf/tile, vapor, temperature, open)
	if(!isnull(vapor))
		// Other modes lose heat to space.
		set_tile_atmos(tile, atmos_mode = open == ALL ? tile.milla_atmos_mode() : ATMOS_MODE_NO_DECAY, airtight_north = !(open & NORTH), airtight_east = !(open & EAST), airtight_south = !(open & SOUTH), airtight_west = !(open & WEST), o2 = MOLES_O2STANDARD, n2 = MOLES_N2STANDARD, water_vapor = vapor, temperature = temperature)
		reset_superconductivity(tile)
		reduce_superconductivity(tile, list(!!(open & NORTH), !!(open & EAST), !!(open & SOUTH), !!(open & WEST)))
	var/list/milla_tile = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	test.found = list(milla_tile[MILLA_INDEX_WATER_VAPOR], milla_tile[MILLA_INDEX_TEMPERATURE])

/// Water that dries into haze makes it thicker at once
/datum/unit_test/room_test/wet_floor/haze
	var/done = FALSE

/datum/unit_test/room_test/wet_floor/haze/Run()
	var/turf/simulated/floor/tile = place(2, 2, /turf/simulated/floor/plasteel)
	// A changed turf takes in the air around it a little later.
	var/settled = world.time + 1 SECONDS
	UNTIL(world.time >= settled)
	make_wet(tile, 5)
	var/datum/milla_safe/wet_floor_test_haze/milla = new()
	milla.invoke_async(src, tile)
	var/deadline = world.time + 10 SECONDS
	UNTIL(done || world.time > deadline)
	if(!done)
		TEST_FAIL("the haze was never looked at")

/datum/milla_safe/wet_floor_test_haze

/datum/milla_safe/wet_floor_test_haze/on_run(datum/unit_test/room_test/wet_floor/haze/test, turf/simulated/tile)
	var/datum/gas_mixture/air = get_turf_air(tile)
	air.set_temperature(T0C + 90)
	air.set_gas(/datum/gas/water_vapor, 4)
	var/list/thin = tile.atmos_overlay_types?.Copy()
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	wet_floor.exchange(air, 60)
	var/list/thick = tile.atmos_overlay_types?.Copy()
	var/vapor = air.get_gas(/datum/gas/water_vapor)
	air.set_gas(/datum/gas/water_vapor, 0)
	air.set_temperature(T20C)
	if(!length(thin) || !length(thick) || length(thin & thick))
		test.fail_haze(vapor, length(thin), length(thick))
	test.done = TRUE

/datum/unit_test/room_test/wet_floor/haze/proc/fail_haze(vapor, thin, thick)
	TEST_FAIL("4 mol of vapor with [thin] overlays became [vapor] mol with [thick], and the haze looks the same")

/// A mopped room at 20 C gets damp air, but no haze
/datum/unit_test/room_test/wet_floor/mopped
	/// The most vapor a tile had
	var/most_vapor = 0

/datum/unit_test/room_test/wet_floor/mopped/Run()
	var/list/floors = list()
	for(var/turf/simulated/floor/tile in available_turfs)
		floors += tile
		tile.MakeSlippery(TURF_WET_WATER, 80 SECONDS)
	look(floors)
	for(var/i in 1 to 8)
		var/next = world.time + 5 SECONDS
		UNTIL(world.time >= next)
		look(floors)
	var/most = most_vapor
	for(var/turf/simulated/floor/tile as anything in floors)
		qdel(tile.GetComponent(/datum/component/wet_floor))
	look(floors, TRUE)
	if(most < 0.05 || most >= /datum/gas/water_vapor::moles_visible)
		TEST_FAIL("a mopped room of [length(floors)] tiles has up to [most] mol of vapor on a tile")

/datum/unit_test/room_test/wet_floor/mopped/proc/look(list/floors, dry_air = FALSE)
	var/datum/milla_safe/wet_floor_test_room/milla = new()
	milla.invoke_async(src, floors, dry_air)
	var/deadline = world.time + 10 SECONDS
	UNTIL(milla.done || world.time > deadline)

/datum/milla_safe/wet_floor_test_room
	var/done = FALSE

/datum/milla_safe/wet_floor_test_room/on_run(datum/unit_test/room_test/wet_floor/mopped/test, list/floors, dry_air)
	for(var/turf/simulated/floor/tile as anything in floors)
		var/datum/gas_mixture/air = get_turf_air(tile)
		test.most_vapor = max(test.most_vapor, air.get_gas(/datum/gas/water_vapor))
		if(dry_air)
			air.set_gas(/datum/gas/water_vapor, 0)
	done = TRUE

#undef WET_TEST_SATURATION
#undef WET_TEST_TOLERANCE
