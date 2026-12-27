/// Share by which passes of different lengths may differ after the same game time
#define POOL_ICE_TEST_RATE_TOLERANCE 0.02

/// Shared setup of the tests that freeze a pool
/datum/unit_test/room_test/water_pool/heat/ice
	abstract_type = /datum/unit_test/room_test/water_pool/heat/ice

/// Heat of the water and its ice, counted from liquid water of 0 C, in joules
/datum/unit_test/room_test/water_pool/heat/ice/water_heat(datum/water_pool/pool)
	return POOL_SPECIFIC_HEAT * pool.litres * ((pool.temperature - T0C) + pool.temperature_rest) + pool.boiling_heat - pool.frozen_heat

/datum/unit_test/room_test/water_pool/heat/ice/fill_pool(datum/water_pool/pool, litres, temperature)
	pool.frozen_heat = 0
	return ..()

/// Freezes or melts the pool until the ice is this share of its water, and lets the turfs notice
/datum/unit_test/room_test/water_pool/heat/ice/proc/set_ice(datum/water_pool/pool, share)
	pool.add_heat(-water_heat(pool) - share * 8000 * pool.litres)
	pool.update_depth()

/// A person who lies on the turf
/datum/unit_test/room_test/water_pool/heat/ice/proc/make_lying(turf/tile)
	RETURN_TYPE(/mob/living/carbon/human)
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, tile)
	person.set_body_position(LYING_DOWN)
	return person

/datum/unit_test/room_test/water_pool/heat/ice/proc/is_trapped(mob/living/person)
	return !!person.has_status_effect(/datum/status_effect/under_ice)

/// Freezing, cooling the ice and all the way back
/datum/unit_test/room_test/water_pool/heat/ice/balance

/datum/unit_test/room_test/water_pool/heat/ice/balance/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/datum/water_pool/pool = tile.pool
	check_steps(pool)
	check_small_changes(pool)
	check_most_heat(pool)
	check_exchange(pool)
	check_long_pass(pool)
	check_iced_air(pool)

/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/expect_state(datum/water_pool/pool, celsius, ice, label)
	if(abs(pool.temperature - T0C - celsius) > 0.001)
		TEST_FAIL("[label]: [pool.temperature - T0C] C, expected [celsius] C")
	if(abs(pool.ice() - ice) > 0.001)
		TEST_FAIL("[label]: [pool.ice()] l of ice, expected [ice] l")

/// 100 l take 10 kJ a kelvin and 800 kJ to freeze
/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_steps(datum/water_pool/pool)
	fill_pool(pool, 100, T20C)
	pool.add_heat(-200000)
	expect_state(pool, 0, 0, "water cooled to 0 C")
	pool.add_heat(-100000)
	expect_state(pool, 0, 12.5, "water an eighth frozen")
	if(pool.temperature != T0C)
		TEST_FAIL("partly frozen water is at [pool.temperature] K")
	pool.add_heat(-700000)
	expect_state(pool, 0, 100, "water all frozen")
	pool.add_heat(-100000)
	expect_state(pool, -10, 100, "ice")
	pool.add_heat(50000)
	expect_state(pool, -5, 100, "warmed ice")
	pool.add_heat(450000)
	expect_state(pool, 0, 50, "ice half melted")
	pool.add_heat(600000)
	expect_state(pool, 20, 0, "melted ice")
	pool.add_heat(-1100000)
	expect_state(pool, -10, 100, "water frozen at once")
	pool.add_heat(1900000 + 5000)
	expect_state(pool, 100, 0, "ice boiled at once")
	expect_heat(pool.boiling_heat, 5000, "the heat that waits in ice boiled at once")

/// What a change is too small for is kept
/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_small_changes(datum/water_pool/pool)
	for(var/share in list(0.5, 1))
		fill_pool(pool, 1000, T0C + 1)
		set_ice(pool, share)
		if(share == 1)
			pool.add_heat(-1000000)
		var/heat = water_heat(pool)
		for(var/i in 1 to 2000)
			pool.add_heat(-3.3)
		if(abs(heat - water_heat(pool) - 6600) > 66)
			TEST_FAIL("2000 times 3.3 J took [heat - water_heat(pool)] J from a pool frozen by [share]")

/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_most_heat(datum/water_pool/pool)
	fill_pool(pool, 100, T0C + 1)
	var/water = pool.most_heat()
	pool.add_heat(-10000 - 800000 - 100000)
	expect_heat(pool.most_heat() - water, 910000, "the heat a pool of ice takes beyond that of water of 1 C")

/// Water and air freeze and melt each other: the balance holds, and passes of 0.25, 0.5 and 2 s end alike
/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_exchange(datum/water_pool/pool)
	// Litres, their heat from liquid water of 0 C, the air's temperature
	for(var/list/start as anything in list(list(1000, 100000, 213), list(10, 1000, 213), list(10, -85000, 373), list(1000, -9000000, 293)))
		var/list/expected
		for(var/step in list(0.25, 0.5, 2))
			var/label = "[start[1]] l with [start[2]] J under air of [start[3]] K in passes of [step] s"
			fill_pool(pool, start[1], T0C)
			pool.add_heat(start[2])
			var/list/datum/gas_mixture/airs = list(make_air(start[3]), make_air(start[3] + 5))
			var/heat = water_heat(pool)
			var/energy = air_energy(airs)
			for(var/i in 1 to round(60 / step, 1))
				pool.exchange(airs, step)
				if(pool.frozen_heat && pool.ice() < pool.litres * 0.9999 && pool.temperature != T0C)
					TEST_FAIL("[label]: partly frozen at [pool.temperature] K")
					break
			var/list/vapor = list(airs[1].get_gas(/datum/gas/water_vapor), airs[2].get_gas(/datum/gas/water_vapor))
			var/litres_lost = start[1] - pool.litres - pool.litres_rest
			if(abs(litres_lost * 55.5 - vapor[1] - vapor[2]) > 0.0002 + (vapor[1] + vapor[2]) * 0.01)
				TEST_FAIL("[label]: the pool lost [litres_lost * 55.5] mol, the air gained [json_encode(vapor)] mol")
			// Vapor takes its own heat along, counted from 0 K, and so does the water that is gone.
			var/gained = water_heat(pool) - heat - litres_lost * POOL_SPECIFIC_HEAT * T0C
			var/lost = energy - air_energy(airs)
			if(abs(gained - lost) > abs(lost) * 0.005 + 20)
				TEST_FAIL("[label]: the water gained [gained] J, the air lost [lost] J")
			var/list/moved = list(gained, vapor[1], airs[1].temperature() - start[3])
			if(!expected)
				expected = moved
				continue
			for(var/i in 1 to length(moved))
				if(abs(moved[i] - expected[i]) > abs(expected[i]) * POOL_ICE_TEST_RATE_TOLERANCE)
					TEST_FAIL("[label] moved [json_encode(moved)], in passes of 0.25 s [json_encode(expected)]")
					break

/// In a pass of 2 s the air approaches 0 C and nothing else, while the pool stays partly frozen
/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_long_pass(datum/water_pool/pool)
	for(var/air_temperature in list(373, 213))
		fill_pool(pool, 10, T0C)
		set_ice(pool, 0.5)
		var/datum/gas_mixture/air = make_air(air_temperature)
		var/capacity = air.heat_capacity()
		pool.exchange(list(), 2, list(air))
		var/expected = T0C + (air_temperature - T0C) * NUM_E ** (-POOL_HEAT_TRANSFER * 2 / capacity)
		if(abs(air.temperature() - expected) > 0.05)
			TEST_FAIL("2 s over melting ice took air of [air_temperature] K to [air.temperature()] K, expected [expected] K")

/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/air_energy(list/airs)
	. = 0
	for(var/datum/gas_mixture/air as anything in airs)
		. += air.thermal_energy() + air.get_gas(/datum/gas/water_vapor) * POOL_EVAPORATION_HEAT

/// Under a sheet heat passes and vapor doesn't, either way
/datum/unit_test/room_test/water_pool/heat/ice/balance/proc/check_iced_air(datum/water_pool/pool)
	fill_pool(pool, 1000, T0C + 1)
	set_ice(pool, 0.5)
	var/datum/gas_mixture/dry = make_air(T20C)
	var/datum/gas_mixture/damp = make_air(T20C, 10)
	var/litres = pool.litres + pool.litres_rest
	var/heat = water_heat(pool)
	var/energy = air_energy(list(dry, damp))
	for(var/i in 1 to 10)
		pool.exchange(list(), 2, list(dry, damp))
	if(dry.get_gas(/datum/gas/water_vapor) || damp.get_gas(/datum/gas/water_vapor) != 10 || pool.litres + pool.litres_rest != litres)
		TEST_FAIL("vapor passed a sheet of ice: [dry.get_gas(/datum/gas/water_vapor)] of 0 mol and [damp.get_gas(/datum/gas/water_vapor)] of 10 mol")
	if(dry.temperature() > T20C - 5 || damp.temperature() > T20C - 5)
		TEST_FAIL("20 s over ice left the air at [dry.temperature()] and [damp.temperature()] K")
	expect_heat(water_heat(pool) - heat, energy - air_energy(list(dry, damp)), "the heat that passed a sheet of ice")

	// At rest nothing is written, whatever the vapor is.
	dry.set_temperature(T0C)
	damp.set_temperature(T0C)
	if(pool.exchange(list(), 2, list(dry, damp)))
		TEST_FAIL("a frozen pool at rest trades with its air")

/// The exchanger cools a pool through 0 C and warms it again
/datum/unit_test/room_test/water_pool/heat/ice/exchanger

/datum/unit_test/room_test/water_pool/heat/ice/exchanger/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/datum/water_pool/pool = tile.pool
	var/obj/machinery/atmospherics/unary/pool_heat_exchanger/exchanger = allocate(/obj/machinery/atmospherics/unary/pool_heat_exchanger, locate(tile.x, tile.y + 1, tile.z))
	var/pipe_capacity = 20000
	// Litres, their heat from liquid water of 0 C, the pipe's temperature, seconds, whether some of it ends as ice
	for(var/list/start as anything in list(
		list(1000, 100000, 100, 2, TRUE),
		list(50, 25000, 100, 4, TRUE),
		list(50, -450000, 500, 2, FALSE),
		list(1000, -8000000 - 100000, 400, 2, TRUE),
	))
		var/list/expected
		for(var/step in list(0.25, 0.5, 2))
			var/label = "[start[1]] l with [start[2]] J at a pipe of [start[3]] K in passes of [step] s"
			fill_pool(pool, start[1], T0C)
			pool.add_heat(start[2])
			var/pipe = start[3]
			for(var/i in 1 to round(start[4] / step, 1))
				var/heat = exchanger.heat_flow(step, pipe, pipe_capacity, pool)
				pool.add_heat(heat)
				pipe -= heat / pipe_capacity
			expect_heat(water_heat(pool) - start[2], (start[3] - pipe) * pipe_capacity, "[label]: the heat of both sides")
			if(!!pool.frozen_heat != start[5])
				TEST_FAIL("[label] ended with [pool.ice()] l of ice")
			var/list/moved = list(water_heat(pool) - start[2], pipe - start[3])
			if(!expected)
				expected = moved
				continue
			for(var/i in 1 to 2)
				if(abs(moved[i] - expected[i]) > abs(expected[i]) * POOL_ICE_TEST_RATE_TOLERANCE)
					TEST_FAIL("[label] moved [json_encode(moved)], in passes of 0.25 s [json_encode(expected)]")
					break
	// An hour at once ends where pipe and water are as warm.
	for(var/list/start as anything in list(list(50, 25000, 100), list(50, -450000, 500), list(1000, 100000, 200)))
		fill_pool(pool, start[1], T0C)
		pool.add_heat(start[2])
		var/heat = exchanger.heat_flow(3600, start[3], pipe_capacity, pool)
		pool.add_heat(heat)
		var/pipe = start[3] - heat / pipe_capacity
		if(abs(pipe - pool.temperature) > 0.01)
			TEST_FAIL("an hour at once from [start[3]] K left the pipe at [pipe] K and the water at [pool.temperature] K")

/// The sheet closes and opens at its two lines, on every turf of the pool
/datum/unit_test/room_test/water_pool/heat/ice/sheet

/datum/unit_test/room_test/water_pool/heat/ice/sheet/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/turf/simulated/floor/pool/other = place(1)
	var/datum/water_pool/pool = tile.pool
	check_lines(tile, other, pool)
	check_examine(tile, pool)
	check_amounts(tile, pool)
	check_holes(tile, other, pool)
	check_breaking(tile, pool)

/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/expect_iced(turf/simulated/floor/pool/tile, iced, label)
	if(tile.iced != iced)
		TEST_FAIL("[label]: the sheet is [tile.iced ? "closed" : "open"]")
	if((tile.icon == 'icons/turf/floors/ice_turfs.dmi') != iced)
		TEST_FAIL("[label]: the turf looks like [tile.icon] [tile.icon_state]")
	if(!!tile.GetComponent(/datum/component/slippery) != iced)
		TEST_FAIL("[label]: the turf is [iced ? "not " : ""]slippery")
	if((tile.footstep == FOOTSTEP_WATER || tile.footstep == FOOTSTEP_DEEP_WATER) == iced)
		TEST_FAIL("[label]: steps sound like [tile.footstep]")

/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/check_lines(turf/simulated/floor/pool/tile, turf/simulated/floor/pool/other, datum/water_pool/pool)
	fill_pool(pool, 2000, T20C)
	set_ice(pool, 0.099)
	expect_iced(tile, FALSE, "9.9 % of ice")
	set_ice(pool, 0.101)
	expect_iced(tile, TRUE, "10.1 % of ice")
	expect_iced(other, TRUE, "10.1 % of ice on the other turf")
	var/datum/component/slippery/ice = tile.GetComponent(/datum/component/slippery)
	if(ice && !(ice.lube_flags & SLIDE_ICE))
		TEST_FAIL("the sheet isn't slippery as ice is")
	// Foam dries floors, but not this one. Nothing else changes between the lines.
	tile.MakeDry(TURF_WET_ALL, TRUE)
	expect_iced(tile, TRUE, "a dried sheet")
	tile.icon_state = "unsmooth"
	set_ice(pool, 0.9)
	set_ice(pool, 0.051)
	if(tile.icon_state != "unsmooth")
		TEST_FAIL("the turf changed while the ice went from 10 to 90 and to 5.1 %")
	expect_iced(tile, TRUE, "5.1 % of ice")
	set_ice(pool, 0.049)
	expect_iced(tile, FALSE, "4.9 % of ice")
	TEST_ASSERT_EQUAL(tile.icon_state, "seadeep", "the look of a pool whose sheet is gone")
	set_ice(pool, 0.099)
	expect_iced(tile, FALSE, "9.9 % of ice after the sheet was gone")

	// The pool's own pass closes it too, and wakes a pool at rest.
	pool.add_heat(-0.1 * 8000 * pool.litres)
	pool.rest_until = world.time + 1 MINUTES
	pool.process()
	expect_iced(tile, TRUE, "a pass of a pool with 20 % of ice")
	if(pool.rest_until > world.time)
		TEST_FAIL("a pool whose sheet closed goes on resting")

	fill_pool(pool, 400, T20C)
	set_ice(pool, 0.2)
	expect_iced(tile, TRUE, "a shallow pool")
	fill_pool(pool, 100, T20C)
	set_ice(pool, 0.5)
	if(tile.iced)
		TEST_FAIL("a puddle on the bottom has a sheet over it")
	if(tile.GetComponent(/datum/component/slippery))
		TEST_FAIL("the floor stays slippery after the sheet is gone")

/// The turf and the panel tell how thick the ice is
/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/check_examine(turf/simulated/floor/pool/tile, datum/water_pool/pool)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, locate(tile.x, tile.y + 1, tile.z))
	var/obj/machinery/pool_panel/panel = allocate(/obj/machinery/pool_panel, locate(tile.x, tile.y + 2, tile.z))
	for(var/share in list(0, 0.07, 0.42))
		fill_pool(pool, 2000, T0C)
		set_ice(pool, share)
		for(var/atom/thing as anything in list(tile, panel))
			var/shown = jointext(thing.examine(user), " ")
			if(!!findtext(shown, "Толщина льда") != !!share)
				TEST_FAIL("[thing.type] with [share] of ice shows: [shown]")
			if(share && !findtext(shown, "[share * 100] %"))
				TEST_FAIL("[thing.type] with [share] of ice shows another number: [shown]")
	qdel(panel)

/// The panel and containers leave the ice, and containers need an open turf
/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/check_amounts(turf/simulated/floor/pool/tile, datum/water_pool/pool)
	fill_pool(pool, 1500, T0C)
	set_ice(pool, 0.3)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	var/datum/reagents/holder = bucket.reagents
	var/bucket_litres = holder.maximum_volume * POOL_LITRES_PER_UNIT
	holder.clear_reagents()
	if(tile.scoop(bucket) || holder.total_volume)
		TEST_FAIL("a bucket scooped water through the ice")
	holder.clear_reagents()
	holder.add_reagent(/datum/reagent/water, 10)
	if(tile.pour(bucket) || holder.total_volume != 10)
		TEST_FAIL("a bucket was poured out through the ice")
	holder.clear_reagents()
	fill_pool(pool, 2000, T0C)
	set_ice(pool, 0.3)

	var/obj/machinery/pool_panel/panel = allocate(/obj/machinery/pool_panel, locate(tile.x, tile.y + 2, tile.z))
	panel.find_pool()
	panel.stat &= ~NOPOWER
	panel.set_flow(POOL_FLOW_DRAIN)
	panel.last_flow = world.time - 1000 SECONDS
	panel.process()
	if(abs(pool.litres - 600) > 0.1 || abs(pool.ice() - 600) > 0.1)
		TEST_FAIL("the panel drained 2000 l with 600 l of ice to [pool.litres] l with [pool.ice()] l of ice")
	TEST_ASSERT_EQUAL(panel.flow, POOL_FLOW_OFF, "the drain of a pool with nothing but ice")
	var/heat = water_heat(pool)
	panel.set_flow(POOL_FLOW_FILL)
	panel.last_flow = world.time - 10 SECONDS
	panel.process()
	expect_heat(water_heat(pool) - heat, 500 * POOL_SPECIFIC_HEAT * 20, "the heat that 500 l of 20 C bring under the ice")
	if(abs(pool.litres - 1100) > 0.1)
		TEST_FAIL("500 l on 600 l of ice make [pool.litres] l")
	qdel(panel)

	// Through a hole a bucket gets what isn't frozen.
	tile.break_ice()
	if(abs(tile.scoop(bucket) - bucket_litres) > 0.001)
		TEST_FAIL("a bucket through a hole in the ice got [holder.total_volume] units")
	holder.clear_reagents()
	holder.add_reagent(/datum/reagent/water, 10, reagtemp = T20C)
	if(tile.pour(bucket) <= 0)
		TEST_FAIL("a bucket can't be poured into a hole in the ice")
	holder.clear_reagents()
	pool.take_water(pool.litres - pool.ice() - bucket_litres / 2)
	var/ice = pool.ice()
	tile.scoop(bucket)
	if(abs(holder.total_volume - holder.maximum_volume / 2) > 0.05 || abs(pool.ice() - ice) > 0.01)
		TEST_FAIL("the last half bucket under the ice: [holder.total_volume] units, the ice went from [ice] to [pool.ice()] l")
	tile.open_until = 0

/// A hole opens one turf for a minute and costs no heat
/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/check_holes(turf/simulated/floor/pool/tile, turf/simulated/floor/pool/other, datum/water_pool/pool)
	fill_pool(pool, 2000, T0C)
	set_ice(pool, 0.3)
	var/heat = water_heat(pool)
	pool.rest_until = world.time + 1 MINUTES
	tile.break_ice()
	if(pool.rest_until > world.time)
		TEST_FAIL("a pool with a new hole goes on resting")
	expect_iced(tile, FALSE, "a hole")
	expect_iced(other, TRUE, "the turf next to a hole")
	TEST_ASSERT_EQUAL(tile.icon_state, "seadeep", "the look of a hole in deep ice")
	TEST_ASSERT_EQUAL(tile.open_until, world.time + 1 MINUTES, "the time a hole closes")
	pool.close_holes()
	expect_iced(tile, FALSE, "a hole before its minute is over")
	set_ice(pool, 0.4)
	pool.take_water(1000)
	expect_iced(tile, FALSE, "a hole in a pool that got shallow")
	pool.add_heat(heat - water_heat(pool))
	tile.open_until = world.time
	pool.rest_until = world.time + 1 MINUTES
	pool.process()
	expect_iced(tile, TRUE, "a hole after its minute")
	if(water_heat(pool) != heat && abs(water_heat(pool) - heat) > 10)
		TEST_FAIL("a hole took the heat of the pool from [heat] to [water_heat(pool)] J")

/// An object of force 10 breaks the ice in three seconds, if it still can at the end
/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/check_breaking(turf/simulated/floor/pool/tile, datum/water_pool/pool)
	fill_pool(pool, 2000, T0C)
	set_ice(pool, 0.3)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, locate(tile.x, tile.y + 1, tile.z))
	// The floor has its own use for a crowbar.
	for(var/tool_type in list(/obj/item/crowbar, /obj/item/storage/toolbox))
		tile.open_until = 0
		pool.close_holes()
		var/obj/item/tool = allocate(tool_type)
		user.put_in_active_hand(tool)
		tool.force = 9
		hit(user, tool, tile)
		expect_iced(tile, TRUE, "a hit with [tool_type] of force 9")
		tool.force = 10
		INVOKE_ASYNC(src, PROC_REF(hit), user, tool, tile)
		tool.force = 0
		var/deadline = world.time + 4 SECONDS
		UNTIL(world.time >= deadline)
		expect_iced(tile, TRUE, "[tool_type] that lost its force on the way")
		tool.force = 10
		var/start = world.time
		hit(user, tool, tile)
		expect_iced(tile, FALSE, "a hit with [tool_type] of force 10")
		if(world.time - start < 2.5 SECONDS || world.time - start > 5 SECONDS)
			TEST_FAIL("breaking the ice with [tool_type] took [(world.time - start) / 10] s")
		user.drop_all_held_items()

/// Clicks the turf with the object in hand
/datum/unit_test/room_test/water_pool/heat/ice/sheet/proc/hit(mob/living/user, obj/item/tool, turf/target)
	user.next_move = 0
	tool.melee_attack_chain(user, target, list())

/// Ice, water and heat stay when pools join, grow and split
/datum/unit_test/room_test/water_pool/heat/ice/turfs

/datum/unit_test/room_test/water_pool/heat/ice/turfs/Run()
	var/turf/simulated/floor/pool/left = place(0)
	var/turf/simulated/floor/pool/right = place(2)
	fill_pool(left.pool, 900, T0C + 10)
	fill_pool(right.pool, 900, T0C)
	set_ice(right.pool, 0.8)
	var/heat = water_heat(left.pool) + water_heat(right.pool)
	var/turf/simulated/floor/pool/middle = place(1)
	expect_water(left.pool, 1800, 3, "water joined with ice")
	expect_heat(water_heat(left.pool), heat, "the heat of water joined with ice")
	if(abs(left.pool.ice() - 607.5) > 0.1)
		TEST_FAIL("900 l of 10 C and 720 l of ice in 180 l of water make [left.pool.ice()] l of ice")
	for(var/turf/simulated/floor/pool/tile as anything in left.pool.tiles)
		if(!tile.iced)
			TEST_FAIL("a joined pool with a third of ice has an open turf")

	// The turf that goes takes its share of both along.
	for(var/below in list(FALSE, TRUE))
		if(below)
			middle = place(1)
			left.pool.add_heat(-left.pool.litres * (8000 + 500))
		heat = water_heat(left.pool)
		var/litres = left.pool.litres
		var/share = left.pool.ice_share()
		var/temperature = left.pool.temperature
		middle.ChangeTurf(/turf/simulated/floor/plasteel)
		var/turf/changed = locate(left.x + 1, left.y, left.z)
		if(changed.GetComponent(/datum/component/slippery))
			TEST_FAIL("the floor in place of an iced turf is slippery")
		for(var/turf/simulated/floor/pool/tile as anything in list(left, right))
			expect_water(tile.pool, litres / 3, 1, "a part of a split pool")
			expect_heat(water_heat(tile.pool), heat / 3, "the heat of a part of a split pool")
			if(abs(tile.pool.ice_share() - share) > 0.0001 || abs(tile.pool.temperature - temperature) > 0.001)
				TEST_FAIL("a part of a pool of [temperature] K with [share] of ice has [tile.pool.temperature] K and [tile.pool.ice_share()]")
			if(!tile.iced || !tile.pool.sheet)
				TEST_FAIL("a part of a frozen pool is open")

	// Between the lines a sheet stays through a split, and through joining only if both have one.
	for(var/both in list(TRUE, FALSE))
		for(var/turf/simulated/floor/pool/tile as anything in list(left, right))
			fill_pool(tile.pool, 900, T0C)
			set_ice(tile.pool, (both || tile == left) ? 0.2 : 0)
			set_ice(tile.pool, 0.07)
		middle = place(1)
		if(left.iced != both || right.iced != both || middle.iced != both)
			TEST_FAIL("[both ? "two closed sheets" : "a closed sheet and open water"] of 7 % of ice joined: [left.iced], [middle.iced], [right.iced]")
		middle.ChangeTurf(/turf/simulated/floor/plasteel)
		if(left.iced != both || right.iced != both)
			TEST_FAIL("a pool with 7 % of ice split: [left.iced], [right.iced]")

	// An empty pool has no say, whichever of the two takes in the other.
	for(var/turf/simulated/floor/pool/empty as anything in list(left, right))
		var/turf/simulated/floor/pool/frozen = empty == left ? right : left
		fill_pool(empty.pool, 0, T0C)
		fill_pool(frozen.pool, 1000, T0C)
		set_ice(frozen.pool, 0.2)
		set_ice(frozen.pool, 0.07)
		middle = place(1)
		if(!frozen.iced || !empty.iced || !middle.iced)
			TEST_FAIL("an empty pool opened the sheet of the one it joined")
		middle.ChangeTurf(/turf/simulated/floor/plasteel)

/// Who ends on the sheet and who under it, and what gets them out
/datum/unit_test/room_test/water_pool/heat/ice/people
	/// The pool turf the checks use, freshly made for each of them
	var/turf/simulated/floor/pool/tile
	/// What the last knock_down() came to
	var/knocked_down

/datum/unit_test/room_test/water_pool/heat/ice/people/Destroy()
	tile = null
	return ..()

/datum/unit_test/room_test/water_pool/heat/ice/people/Run()
	tile = place(0)
	check_closing()
	check_trapped()
	check_carriers()
	check_ways_out()
	check_resisting()
	check_grab()

/// Fills the pool with a full tile of water of 0 C with nobody in it
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/reset(litres = 1000)
	for(var/mob/living/person in tile)
		qdel(person)
	reset_water(litres)

/// Fills the pool with water of 0 C and leaves the people in it
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/reset_water(litres)
	tile.open_until = 0
	fill_pool(tile.pool, litres, T0C)

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/expect_on_top(mob/living/person, label)
	if(is_trapped(person))
		TEST_FAIL("[label] is under the ice")
	if(HAS_TRAIT(person, TRAIT_IMMERSED) || person.has_status_effect(/datum/status_effect/swimming) || person.has_status_effect(/datum/status_effect/watery_tile_wetness))
		TEST_FAIL("[label] is still in the water")

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_closing()
	reset()
	var/mob/living/carbon/human/stander = allocate(/mob/living/carbon/human, tile)
	TEST_ASSERT(stander.has_status_effect(/datum/status_effect/swimming), "a person in deep water of 0 C doesn't swim")
	var/mob/living/carbon/human/lying = make_lying(tile)
	var/mob/living/carbon/human/flier = make_lying(tile)
	ADD_TRAIT(flier, TRAIT_MOVE_FLYING, "pool_ice_test")
	var/mob/living/carbon/human/corpse = make_lying(tile)
	corpse.death()
	var/mob/living/carbon/human/seated = make_lying(tile)
	seated.buckled = allocate(/obj/structure/chair, tile)
	var/mob/living/carbon/human/elevated = make_lying(tile)
	ADD_TRAIT(elevated, TRAIT_MOB_ELEVATED, "pool_ice_test")
	set_ice(tile.pool, 0.2)
	seated.buckled = null
	TEST_ASSERT(is_trapped(lying), "a person who lay in deep water isn't under the ice")
	expect_on_top(stander, "a person who swam")
	expect_on_top(flier, "a person who flew")
	expect_on_top(corpse, "a dead body")
	expect_on_top(seated, "a person on a chair")
	expect_on_top(elevated, "a person who lay on something in the water")

	// Nobody gets under it later, lying or not.
	var/mob/living/carbon/human/late = make_lying(tile)
	set_ice(tile.pool, 0.4)
	tile.pool.process()
	expect_on_top(late, "a person who lay down on the ice")
	stander.set_body_position(LYING_DOWN)
	set_ice(tile.pool, 0.5)
	expect_on_top(stander, "a swimmer who lay down on the ice")

	// The water does nothing to people on the ice.
	var/stamina = stander.getStaminaLoss()
	stander.on_fire = TRUE
	stander.bodytemperature = T0C + 37
	stander.SetLoseBreath(0)
	var/burn = stander.getFireLoss()
	tile.pool.temperature = T100C
	tile.pool.affect_swimmers(2)
	tile.pool.temperature = T0C
	if(!stander.on_fire || stander.bodytemperature != T0C + 37)
		TEST_FAIL("the water under the ice washed a person on it")
	if(stander.AmountLoseBreath())
		TEST_FAIL("a person who lies on the ice drowns")
	if(stander.getFireLoss() != burn)
		TEST_FAIL("the water under the ice burned a person on it")
	if(stander.getStaminaLoss() > stamina)
		TEST_FAIL("a person on the ice lost stamina")
	stander.on_fire = FALSE
	var/obj/effect/decal/cleanable/blood/stain = allocate(/obj/effect/decal/cleanable/blood, tile)
	var/deadline = world.time + 3 SECONDS
	UNTIL(world.time >= deadline)
	if(QDELETED(stain))
		TEST_FAIL("blood on the ice was washed away")

	// A floor that becomes part of a frozen pool
	var/turf/beside = locate(tile.x + 1, tile.y, tile.z)
	reset()
	tile.pool.take_water(100)
	lying = make_lying(beside)
	set_ice(tile.pool, 0.2)
	var/turf/simulated/floor/pool/joined = beside.ChangeTurf(/turf/simulated/floor/pool)
	tile.pool.add_water(1000, T0C)
	lying.set_body_position(LYING_DOWN)
	expect_on_top(lying, "a person on a floor that joined a frozen pool")
	joined.ChangeTurf(/turf/simulated/floor/plasteel)
	qdel(lying)

	// Too shallow to be trapped in
	reset(400)
	lying = make_lying(tile)
	set_ice(tile.pool, 0.2)
	expect_on_top(lying, "a person who lay in shallow water")

/// Closes the ice over a new person who lies in the water
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/trap()
	RETURN_TYPE(/mob/living/carbon/human)
	reset()
	var/mob/living/carbon/human/person = make_lying(tile)
	set_ice(tile.pool, 0.2)
	if(!is_trapped(person))
		TEST_FAIL("a person who lay in deep water isn't under the ice")
	return person

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_trapped()
	var/mob/living/carbon/human/person = trap()
	if(!HAS_TRAIT(person, TRAIT_IMMOBILIZED))
		TEST_FAIL("a person under the ice can move")
	person.set_resting(FALSE, instant = TRUE)
	person.get_up(instant = TRUE)
	if(person.body_position != LYING_DOWN)
		TEST_FAIL("a person under the ice stood up")
	var/obj/item/crowbar/tool = allocate(/obj/item/crowbar)
	tool.force = 10
	person.put_in_hands(tool)
	tile.item_interaction(person, tool, list())
	if(!is_trapped(person))
		TEST_FAIL("a person under the ice broke it with an object, as from above")
	person.SetLoseBreath(0)
	tile.pool.affect_swimmers(2)
	if(!person.AmountLoseBreath())
		TEST_FAIL("a person under the ice doesn't drown")
	var/obj/structure/lattice/catwalk/bridge = allocate(/obj/structure/lattice/catwalk, tile)
	person.SetLoseBreath(0)
	tile.pool.affect_swimmers(2)
	if(!person.AmountLoseBreath())
		TEST_FAIL("a person under the ice doesn't drown once there is a bridge over it")
	qdel(bridge)
	var/mob/living/carbon/human/helper = allocate(/mob/living/carbon/human, locate(tile.x, tile.y + 1, tile.z))
	helper.start_pulling(person)
	if(helper.pulling)
		TEST_FAIL("a person under the ice can be pulled")
	tile.break_ice()
	helper.start_pulling(person)
	if(helper.pulling != person)
		TEST_FAIL("a person in a hole in the ice can't be pulled out")

	// Pulled when the ice closes, they stay behind.
	tile.open_until = 0
	tile.pool.close_holes()
	if(!is_trapped(person) || helper.pulling)
		TEST_FAIL("the ice closed over a person who is pulled: trapped [is_trapped(person)], pulled [!!helper.pulling]")

/// Shoves, closets, chairs, drags and carries take nobody out through the ice
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_carriers()
	var/turf/above = locate(tile.x, tile.y + 1, tile.z)
	var/mob/living/carbon/human/helper = allocate(/mob/living/carbon/human, above)
	var/mob/living/carbon/human/person = trap()
	for(var/i in 1 to 3)
		helper.dna.species.disarm(helper, person)
	if(person.loc != tile || !is_trapped(person))
		TEST_FAIL("a shove took a person out from under the ice")

	person = trap()
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, tile)
	closet.opened = TRUE
	closet.close()
	if(person.loc != tile || !is_trapped(person))
		TEST_FAIL("a closet took a person out from under the ice")
	qdel(closet)

	person = trap()
	var/obj/structure/chair/office/chair = allocate(/obj/structure/chair/office, tile)
	chair.user_buckle_mob(person, helper)
	if(person.buckled || !is_trapped(person))
		TEST_FAIL("a person under the ice was buckled to a chair")
	// Some things buckle by force. Letting go of a mob makes it loose.
	chair.buckle_mob(person, TRUE)
	TEST_ASSERT_EQUAL(person.buckled, chair, "a person wasn't buckled by force")
	chair.unbuckle_mob(person, TRUE)
	helper.start_pulling(person)
	if(helper.pulling || !is_trapped(person))
		TEST_FAIL("a person under the ice can be pulled once a chair lets go of them")
	helper.stop_pulling()
	if(!(SEND_SIGNAL(person, COMSIG_MOUSEDROP_ONTO, chair, helper) & COMPONENT_CANCEL_MOUSEDROP_ONTO))
		TEST_FAIL("a person under the ice can be dragged onto things")
	tile.break_ice()
	if(SEND_SIGNAL(person, COMSIG_MOUSEDROP_ONTO, chair, helper) & COMPONENT_CANCEL_MOUSEDROP_ONTO)
		TEST_FAIL("a person in a hole in the ice can't be dragged onto things")
	chair.user_buckle_mob(person, helper)
	if(person.buckled != chair)
		TEST_FAIL("a person in a hole in the ice can't be buckled to a chair")
	chair.unbuckle_mob(person, TRUE)
	qdel(chair)

	// Carrying someone takes seconds, in which the ice can close.
	for(var/closes in list(FALSE, TRUE))
		for(var/mob/living/bystander in above)
			if(bystander != helper)
				qdel(bystander)
		reset()
		person = make_lying(tile)
		INVOKE_ASYNC(helper, TYPE_PROC_REF(/mob/living/carbon/human, fireman_carry), person)
		if(closes)
			set_ice(tile.pool, 0.2)
			TEST_ASSERT(is_trapped(person), "a person who is about to be carried isn't under the ice")
		var/deadline = world.time + 8 SECONDS
		UNTIL(person.buckled || world.time >= deadline)
		if(!closes)
			TEST_ASSERT_EQUAL(person.buckled, helper, "a person in open water can't be carried out")
			helper.unbuckle_mob(person, TRUE)
		else if(person.buckled || person.loc != tile || !is_trapped(person))
			TEST_FAIL("a person was carried out from under the ice")

	reset()
	person = make_lying(tile)
	person.set_anchored(TRUE)
	set_ice(tile.pool, 0.2)
	tile.break_ice()
	if(is_trapped(person) || !person.anchored)
		TEST_FAIL("a person who was anchored before the ice closed: trapped [is_trapped(person)], anchored [person.anchored]")

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/expect_free(mob/living/person, label)
	if(is_trapped(person) || HAS_TRAIT_FROM(person, TRAIT_IMMOBILIZED, TRAIT_STATUS_EFFECT("under_ice")) || HAS_TRAIT_FROM(person, TRAIT_FLOORED, TRAIT_STATUS_EFFECT("under_ice")))
		TEST_FAIL("[label]: the person is still held under the ice")
	if(person.anchored || person.get_filter("under_ice"))
		TEST_FAIL("[label]: the person is still anchored ([person.anchored]) or blurred ([!!person.get_filter("under_ice")])")
	if(!person.can_be_pulled(run_loc_floor_bottom_left, GRAB_PASSIVE, INFINITY))
		TEST_FAIL("[label]: the person still can't be pulled")

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_ways_out()
	var/mob/living/carbon/human/person = trap()
	set_ice(tile.pool, 0.04)
	expect_free(person, "melted ice")
	person = trap()
	tile.break_ice()
	expect_free(person, "broken ice")
	person = trap()
	tile.pool.take_water(1000)
	TEST_ASSERT(tile.iced, "a drained pool with 200 l of ice has no sheet")
	expect_free(person, "drained water")
	person = trap()
	person.forceMove(locate(tile.x, tile.y + 1, tile.z))
	expect_free(person, "someone moved away")
	person.forceMove(tile)
	expect_on_top(person, "a person who came back onto the ice")
	person = trap()
	var/datum/status_effect/under_ice/effect = person.has_status_effect(/datum/status_effect/under_ice)
	qdel(person)
	TEST_ASSERT(QDELETED(effect) && !effect.owner, "a deleted person is still held under the ice")
	person = trap()
	qdel(tile.pool)
	expect_free(person, "a deleted pool")
	tile.ChangeTurf(/turf/simulated/floor/plasteel)
	tile = place(0)
	person = trap()
	tile.ChangeTurf(/turf/simulated/floor/plasteel)
	expect_free(person, "a changed turf")
	tile = place(0)

/// About ten seconds of resisting break the ice from below, which someone who drowns meanwhile lives through, unless the person is out by then
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_resisting()
	var/mob/living/carbon/human/person = trap()
	var/start = world.time
	person.execute_resist()
	UNTIL(!is_trapped(person) || world.time > start + 15 SECONDS)
	var/seconds = (world.time - start) / 10
	if(is_trapped(person) || seconds < 9 || seconds > 12)
		TEST_FAIL("a person who resisted for [seconds] s is [is_trapped(person) ? "still" : "no longer"] under the ice")
	if(tile.iced)
		TEST_FAIL("a person got through the ice without a hole")
	if(person.stat != CONSCIOUS || !person.getOxyLoss())
		TEST_FAIL("a person who got out from under the ice has [person.getOxyLoss()] oxygen damage and state [person.stat]")

	person = trap()
	person.execute_resist()
	person.remove_status_effect(/datum/status_effect/under_ice)
	var/deadline = world.time + 11 SECONDS
	UNTIL(world.time >= deadline)
	if(!tile.iced)
		TEST_FAIL("a person who was free already broke the ice")

/// Nobody is drowned by hand through the ice
/datum/unit_test/room_test/water_pool/heat/ice/people/proc/check_grab()
	reset(400)
	var/mob/living/carbon/human/victim = make_lying(tile)
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, locate(tile.x, tile.y + 1, tile.z))
	grabber.start_pulling(victim)
	grabber.setGrabState(GRAB_NECK)
	var/datum/element/watery_tile/water = SSdcs.GetElement(list(/datum/element/watery_tile))
	TEST_ASSERT(water.knockdown_drowning_victim(tile, victim, grabber), "a grabbed person who lies in shallow water can't be drowned")
	set_ice(tile.pool, 0.2)
	if(water.knockdown_drowning_victim(tile, victim, grabber))
		TEST_FAIL("a grabbed person on the ice can be drowned")

	// The water freezes while the grabber still brings them down.
	victim.set_resting(FALSE, instant = TRUE)
	reset_water(400)
	victim.set_body_position(STANDING_UP)
	knocked_down = null
	INVOKE_ASYNC(src, PROC_REF(knock_down), victim, grabber)
	TEST_ASSERT_NULL(knocked_down, "a grabbed person who stands went down at once")
	set_ice(tile.pool, 0.2)
	var/deadline = world.time + 3 SECONDS
	UNTIL(!isnull(knocked_down) || world.time > deadline)
	TEST_ASSERT_EQUAL(knocked_down, FALSE, "a person whose water froze during the grab can be drowned")
	grabber.stop_pulling()

/datum/unit_test/room_test/water_pool/heat/ice/people/proc/knock_down(mob/living/victim, mob/living/grabber)
	var/datum/element/watery_tile/water = SSdcs.GetElement(list(/datum/element/watery_tile))
	knocked_down = water.knockdown_drowning_victim(tile, victim, grabber, 1 SECONDS, 1 SECONDS)

/// The pool's pass over the real air of its turfs: only the open one trades vapor, and at rest nothing is written
/datum/unit_test/room_test/water_pool/heat/ice/air
	/// What the pass did, by check
	var/list/report

/datum/unit_test/room_test/water_pool/heat/ice/air/Run()
	var/turf/simulated/floor/pool/iced = place(0)
	var/turf/simulated/floor/pool/hole = place(1)
	fill_pool(iced.pool, 2000, T0C)
	set_ice(iced.pool, 0.5)
	hole.break_ice()
	var/datum/milla_safe/pool_ice_test/milla = new()
	milla.invoke_async(src, iced, hole)
	var/deadline = world.time + 10 SECONDS
	UNTIL(report || world.time > deadline)
	TEST_ASSERT_NOTNULL(report, "the pass over a frozen pool didn't run")
	if(report["iced"] != 0)
		TEST_FAIL("[report["iced"]] mol of vapor came through the ice")
	if(report["hole"] <= 0)
		TEST_FAIL("no vapor came through a hole in the ice")
	if(report["iced temperature"] >= T20C)
		TEST_FAIL("the ice didn't cool the air over it")
	if(report["dirty"])
		TEST_FAIL("a frozen pool at rest wrote its air")
	if(!report["waits"])
		TEST_FAIL("a frozen pool at rest looks at its air again at once")

/datum/milla_safe/pool_ice_test

/datum/milla_safe/pool_ice_test/on_run(datum/unit_test/room_test/water_pool/heat/ice/air/test, turf/simulated/floor/pool/iced, turf/simulated/floor/pool/hole)
	if(QDELETED(test))
		return
	var/datum/water_pool/pool = iced.pool
	var/list/report = list()
	var/datum/gas_mixture/bound_to_turf/iced_air = get_turf_air(iced)
	var/datum/gas_mixture/bound_to_turf/hole_air = get_turf_air(hole)
	for(var/datum/gas_mixture/air as anything in list(iced_air, hole_air))
		test.fill_air(air, MOLES_CELLSTANDARD, T20C)
	var/datum/milla_safe/water_pool_pass/pass = new()
	pool.last_exchange = world.time - 2 SECONDS
	pass.on_run(pool)
	report["iced"] = iced_air.get_gas(/datum/gas/water_vapor)
	report["hole"] = hole_air.get_gas(/datum/gas/water_vapor)
	report["iced temperature"] = iced_air.temperature()

	iced_air.set_gas(/datum/gas/water_vapor, 5)
	hole_air.set_gas(/datum/gas/water_vapor, pool.vapor_aim(pool.temperature))
	iced_air.set_temperature(pool.temperature)
	hole_air.set_temperature(pool.temperature)
	iced_air.dirty = FALSE
	hole_air.dirty = FALSE
	pool.last_exchange = world.time - 2 SECONDS
	pool.rest_until = 0
	pass.on_run(pool)
	report["dirty"] = iced_air.dirty || hole_air.dirty
	report["waits"] = pool.rest_until > world.time
	iced_air.set_gas(/datum/gas/water_vapor, 0)
	iced_air.dirty = TRUE
	hole_air.dirty = TRUE
	test.report = report

#undef POOL_ICE_TEST_RATE_TOLERANCE
