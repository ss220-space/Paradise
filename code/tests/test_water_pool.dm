/// Share of the heat or water moved by which a balance may be off: the numbers are 32-bit floats
#define POOL_TEST_BALANCE_TOLERANCE 0.01
/// Moles and joules by which a balance may be off however little moved: the rounding of the sums themselves
#define POOL_TEST_MOLES_ROUNDING 0.0001
#define POOL_TEST_HEAT_ROUNDING 5
/// Share by which passes of different lengths may differ after the same game time
#define POOL_TEST_RATE_TOLERANCE 0.02

/// Pools trade heat and vapor with plain gas mixtures here, so nothing but the exchange changes them.
/datum/unit_test/water_pool_exchange

/datum/unit_test/water_pool_exchange/Run()
	check_condensation_heat()
	for(var/scenario in list("warm pool, cold room", "cold pool, hot humid room"))
		check_balance(scenario)
		check_same_rate(scenario)
	check_long_steps()
	check_last_water()
	check_rest()
	check_haze()

/// A pool of `litres` at `water_temperature`, without turfs
/datum/unit_test/water_pool_exchange/proc/make_pool(litres, water_temperature)
	RETURN_TYPE(/datum/water_pool)
	var/datum/water_pool/pool = allocate(/datum/water_pool)
	pool.temperature = water_temperature
	pool.change_water(litres, POOL_SPECIFIC_HEAT * litres * water_temperature)
	return pool

/// A tile's worth of air
/datum/unit_test/water_pool_exchange/proc/make_air(air_temperature, vapor = 0, nitrogen = MOLES_CELLSTANDARD)
	RETURN_TYPE(/datum/gas_mixture)
	var/datum/gas_mixture/air = new()
	air.set_gas(/datum/gas/nitrogen, nitrogen)
	air.set_gas(/datum/gas/water_vapor, vapor)
	air.set_temperature(air_temperature)
	return air

/// The pool and the airs over it for a named scenario, as list(pool, list(airs)). The tiles of a room differ a little.
/datum/unit_test/water_pool_exchange/proc/make_scenario(scenario)
	if(scenario == "warm pool, cold room")
		return list(make_pool(3000, T0C + 40), list(make_air(T0C), make_air(T0C + 5, 0.2), make_air(T0C - 5, 0, 50)))
	return list(make_pool(3000, T0C + 10), list(make_air(T0C + 50, 8), make_air(T0C + 55, 6), make_air(T0C + 45, 7, 50)))

/datum/unit_test/water_pool_exchange/proc/air_energy(list/airs)
	. = 0
	for(var/datum/gas_mixture/air as anything in airs)
		. += air.thermal_energy() + air.get_gas(/datum/gas/water_vapor) * POOL_EVAPORATION_HEAT

/datum/unit_test/water_pool_exchange/proc/air_vapor(list/airs)
	. = 0
	for(var/datum/gas_mixture/air as anything in airs)
		. += air.get_gas(/datum/gas/water_vapor)

/// Runs passes of `step` seconds and fails if the water and the air together gain or lose water or heat. Returns list(moles evaporated, joules the water lost).
/datum/unit_test/water_pool_exchange/proc/run_passes(datum/water_pool/pool, list/airs, seconds, step, label)
	var/old_litres = pool.litres
	var/old_litres_rest = pool.litres_rest
	var/old_temperature = pool.temperature
	var/old_temperature_rest = pool.temperature_rest
	var/old_energy = air_energy(airs)
	var/old_vapor = air_vapor(airs)
	for(var/i in 1 to round(seconds / step, 1))
		pool.exchange(airs, step)
	var/litres_lost = (old_litres - pool.litres) + (old_litres_rest - pool.litres_rest)
	var/heat_lost = POOL_SPECIFIC_HEAT * (litres_lost * pool.temperature + old_litres * ((old_temperature - pool.temperature) + (old_temperature_rest - pool.temperature_rest)))
	var/vapor_gained = air_vapor(airs) - old_vapor
	var/energy_gained = air_energy(airs) - old_energy
	if(abs(litres_lost * POOL_MOLES_PER_LITRE - vapor_gained) > abs(vapor_gained) * POOL_TEST_BALANCE_TOLERANCE + POOL_TEST_MOLES_ROUNDING)
		TEST_FAIL("[label]: the water lost [litres_lost * POOL_MOLES_PER_LITRE] mol and the air gained [vapor_gained] mol")
	if(abs(heat_lost - energy_gained) > abs(energy_gained) * POOL_TEST_BALANCE_TOLERANCE + POOL_TEST_HEAT_ROUNDING)
		TEST_FAIL("[label]: the water lost [heat_lost] J and the air gained [energy_gained] J")
	return list(vapor_gained, heat_lost)

/// The heat of evaporation is the heat MILLA's condensation gives the air
/datum/unit_test/water_pool_exchange/proc/check_condensation_heat()
	var/constants = file2text('rust/src/milla/constants.rs')
	var/heat = read_constant(constants, "WATER_CONDENSATION_HEAT")
	var/share = read_constant(constants, "CONDENSATION_HEAT_SHARE")
	if(!heat || !share || abs(heat * share - POOL_EVAPORATION_HEAT) > 0.01)
		TEST_FAIL("MILLA gives [heat] x [share] J per mole of condensed vapor, a pool takes [POOL_EVAPORATION_HEAT] J")

/// The value of a number constant in Rust code
/datum/unit_test/water_pool_exchange/proc/read_constant(code, name)
	var/regex/finder = regex("const [name]: f32 = (\[0-9_.]+);")
	if(!finder.Find(code))
		return null
	return text2num(replacetext(finder.group[1], "_", ""))

/datum/unit_test/water_pool_exchange/proc/check_balance(scenario)
	var/list/setup = make_scenario(scenario)
	var/datum/water_pool/pool = setup[1]
	var/old_temperature = pool.temperature
	var/list/moved = run_passes(pool, setup[2], 60, 0.5, scenario)
	var/warm = scenario == "warm pool, cold room"
	if(warm ? moved[1] <= 0.5 : moved[1] >= -0.5)
		TEST_FAIL("[scenario]: the air gained [moved[1]] mol of vapor in a minute")
	if(warm ? pool.temperature >= old_temperature : pool.temperature <= old_temperature)
		TEST_FAIL("[scenario]: the water went from [old_temperature] to [pool.temperature] K")

	// So much water that the vapor of one pass is less than its amount can show
	pool = make_pool(14000, T0C + 21)
	run_passes(pool, list(make_air(T0C + 21, 0.8), make_air(T0C + 21, 0.8)), 60, 0.5, "a large pool")

/// A minute in passes of 0.25, 0.5 and 2 seconds ends alike
/datum/unit_test/water_pool_exchange/proc/check_same_rate(scenario)
	var/list/expected
	for(var/step in list(0.25, 0.5, 2))
		var/list/setup = make_scenario(scenario)
		var/list/airs = setup[2]
		var/list/temperatures = list()
		for(var/datum/gas_mixture/air as anything in airs)
			temperatures += air.temperature()
		var/list/moved = run_passes(setup[1], airs, 60, step, "[scenario] in passes of [step] s")
		for(var/i in 1 to length(airs))
			var/datum/gas_mixture/air = airs[i]
			moved += air.temperature() - temperatures[i]
		if(!expected)
			expected = moved
			continue
		for(var/i in 1 to length(moved))
			if(abs(moved[i] - expected[i]) > abs(expected[i]) * POOL_TEST_RATE_TOLERANCE)
				TEST_FAIL("[scenario]: a minute in passes of [step] s moved [json_encode(moved)], in passes of 0.25 s [json_encode(expected)]")
				break

/// One step of an hour stops at the balance point, with much water and with little
/datum/unit_test/water_pool_exchange/proc/check_long_steps()
	for(var/litres in list(1000, 5))
		for(var/warm in list(TRUE, FALSE))
			var/label = "an hour at once over [litres] l of [warm ? "warm" : "cold"] water"
			var/datum/water_pool/pool = make_pool(litres, warm ? T0C + 60 : T0C + 5)
			var/air_start = warm ? T0C : T0C + 60
			var/datum/gas_mixture/air = make_air(air_start, warm ? 0 : 10)
			run_passes(pool, list(air), 3600, 3600, label)
			// Negative once the air has gone past the water. Condensing can warm a little water past the air, so the air may come from either side.
			var/gap_left = (air.temperature() - pool.temperature) / (air_start - pool.temperature)
			if(gap_left < -POOL_TEST_BALANCE_TOLERANCE || gap_left > 0.15)
				TEST_FAIL("[label] took the air from [air_start] to [air.temperature()] K and the water to [pool.temperature] K")
			var/aim = pool.vapor_aim(pool.temperature)
			var/vapor = air.get_gas(/datum/gas/water_vapor)
			if(abs(vapor - aim) > aim * POOL_TEST_BALANCE_TOLERANCE)
				TEST_FAIL("[label] left [vapor] mol of vapor, the balance point is [aim] mol")

/// The last water under hot dry air stays water, no hotter than the air
/datum/unit_test/water_pool_exchange/proc/check_last_water()
	var/datum/water_pool/pool = make_pool(0.05, T20C)
	var/list/airs = list(make_air(T0C + 90), make_air(T0C + 90), make_air(T0C + 90))
	for(var/i in 1 to 100)
		run_passes(pool, airs, 2, 2, "the last water")
		if(pool.litres <= 0 || pool.temperature > T0C + 90)
			TEST_FAIL("the last water is [pool.litres] l at [pool.temperature] K after [i] passes")
			return
	if(pool.litres > 0.02)
		TEST_FAIL("hot dry air left [pool.litres] l of 0.05 l")

/// A pool comes to rest close to the balance point and then leaves the air as it is
/datum/unit_test/water_pool_exchange/proc/check_rest()
	var/datum/water_pool/pool = make_pool(2000, T0C + 30)
	var/list/airs = list(make_air(T0C + 10), make_air(T0C + 40, 5))
	var/passes = 0
	while(pool.exchange(airs, 2))
		if(++passes > 600)
			TEST_FAIL("the pool doesn't come to rest in 20 minutes")
			return
	for(var/datum/gas_mixture/air as anything in airs)
		var/aim = pool.vapor_aim(pool.temperature)
		if(abs(air.temperature() - pool.temperature) > 0.51 || abs(air.get_gas(/datum/gas/water_vapor) - aim) > aim * 0.051)
			TEST_FAIL("at rest the air has [air.temperature()] K and [air.get_gas(/datum/gas/water_vapor)] mol of vapor over water of [pool.temperature] K that aims at [aim] mol")
	var/energy = air_energy(airs)
	for(var/i in 1 to 10)
		pool.exchange(airs, 2)
	if(air_energy(airs) != energy)
		TEST_FAIL("a pool at rest took the energy of its air from [energy] to [air_energy(airs)] J")

/// Water of 20 C leaves the air clear, water of 40 C makes haze
/datum/unit_test/water_pool_exchange/proc/check_haze()
	for(var/celsius in list(20, 40))
		var/datum/gas_mixture/air = make_air(T0C + celsius)
		var/datum/water_pool/pool = make_pool(1000, T0C + celsius)
		for(var/i in 1 to 300)
			pool.exchange(list(air), 2)
		var/vapor = air.get_gas(/datum/gas/water_vapor)
		var/visible = /datum/gas/water_vapor::moles_visible
		if(celsius == 20 ? (vapor >= visible || vapor < 0.5) : vapor <= visible)
			TEST_FAIL("water of [celsius] C makes [vapor] mol of vapor over it, [visible] mol shows as haze")

/// Shared setup of the tests that put pool turfs into the test room
/datum/unit_test/room_test/water_pool
	abstract_type = /datum/unit_test/room_test/water_pool

/datum/unit_test/room_test/water_pool/Destroy()
	for(var/turf/simulated/floor/pool/tile in available_turfs)
		tile.ChangeTurf(/turf/simulated/floor/plasteel)
	return ..()

/// Turns the turf `x` and `y` tiles from the corner of the room into a pool turf
/datum/unit_test/room_test/water_pool/proc/place(x, y = 0)
	RETURN_TYPE(/turf/simulated/floor/pool)
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/spot = locate(corner.x + x, corner.y + y, corner.z)
	return spot.ChangeTurf(/turf/simulated/floor/pool)

/datum/unit_test/room_test/water_pool/proc/expect_water(datum/water_pool/pool, litres, tiles, label)
	if(!pool || abs(pool.litres + pool.litres_rest - litres) > 0.001 || length(pool.tiles) != tiles)
		TEST_FAIL("[label]: [pool?.litres] l in [length(pool?.tiles)] tiles, expected [litres] l in [tiles]")

/// The panel and a bucket move exact amounts, at the right temperature
/datum/unit_test/room_test/water_pool/transfer

/datum/unit_test/room_test/water_pool/transfer/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	place(1)
	var/datum/water_pool/pool = tile.pool
	var/obj/machinery/pool_panel/panel = allocate(/obj/machinery/pool_panel, locate(tile.x, tile.y + 2, tile.z))
	TEST_ASSERT(panel.find_pool() == pool, "the panel didn't find the pool two tiles away")
	panel.stat &= ~NOPOWER

	flow(panel, POOL_FLOW_FILL, 3)
	expect_water(pool, 3 * POOL_FLOW_RATE, 2, "3 s of filling")
	flow(panel, POOL_FLOW_DRAIN, 1)
	expect_water(pool, 2 * POOL_FLOW_RATE, 2, "1 s of draining")
	panel.stat |= NOPOWER
	flow(panel, POOL_FLOW_FILL, 3)
	expect_water(pool, 2 * POOL_FLOW_RATE, 2, "filling without power")
	panel.stat &= ~NOPOWER
	flow(panel, POOL_FLOW_FILL, 1000)
	expect_water(pool, 2 * POOL_TILE_LITRES, 2, "filling for too long")
	TEST_ASSERT_EQUAL(panel.flow, POOL_FLOW_OFF, "the supply of a full pool")
	flow(panel, POOL_FLOW_DRAIN, 1000)
	expect_water(pool, 0, 2, "draining for too long")
	TEST_ASSERT_EQUAL(panel.flow, POOL_FLOW_OFF, "the drain of an empty pool")

	// Water of two temperatures mixes by litres.
	pool.add_water(100, T0C + 10)
	pool.add_water(300, T0C + 50)
	if(abs(pool.temperature - T0C - 40) > 0.01)
		TEST_FAIL("100 l of 10 C and 300 l of 50 C make [pool.temperature - T0C] C")

	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	var/datum/reagents/holder = bucket.reagents
	holder.clear_reagents()
	var/bucket_litres = holder.maximum_volume * POOL_LITRES_PER_UNIT
	tile.scoop(bucket)
	TEST_ASSERT_EQUAL(holder.get_reagent_amount(/datum/reagent/water), holder.maximum_volume, "water in a scooped bucket")
	expect_water(pool, 400 - bucket_litres, 2, "a scooped bucket")
	if(abs(holder.chem_temp - T0C - 40) > 0.01)
		TEST_FAIL("a bucket of 40 C water is at [holder.chem_temp - T0C] C")
	tile.scoop(bucket)
	expect_water(pool, 400 - bucket_litres, 2, "scooping with a full bucket")
	tile.pour(bucket)
	TEST_ASSERT_EQUAL(holder.total_volume, 0, "water left in a poured bucket")
	expect_water(pool, 400, 2, "a poured bucket")

	// Only what fits leaves the bucket, and only what is there gets into it.
	pool.add_water(pool.capacity(), T20C)
	pool.take_water(bucket_litres / 2)
	holder.add_reagent(/datum/reagent/water, holder.maximum_volume)
	tile.pour(bucket)
	expect_water(pool, pool.capacity(), 2, "half a bucket into an almost full pool")
	if(abs(holder.total_volume - holder.maximum_volume / 2) > 0.01)
		TEST_FAIL("half a bucket poured left [holder.total_volume] units")
	holder.clear_reagents()
	pool.take_water(pool.capacity())
	pool.add_water(bucket_litres / 4, T20C)
	tile.scoop(bucket)
	expect_water(pool, 0, 2, "scooping the last water")
	if(abs(holder.total_volume - holder.maximum_volume / 4) > 0.01)
		TEST_FAIL("scooping the last water got [holder.total_volume] units")

/// Lets the panel work for `seconds` in `mode`
/datum/unit_test/room_test/water_pool/transfer/proc/flow(obj/machinery/pool_panel/panel, mode, seconds)
	panel.set_flow(mode)
	panel.last_flow = world.time - seconds * (1 SECONDS)
	panel.process()

/// The depth steps change the look and what happens to people in the water
/datum/unit_test/room_test/water_pool/depth

/datum/unit_test/room_test/water_pool/depth/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/datum/water_pool/pool = tile.pool
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
	TEST_ASSERT(swimmer in pool.swimmers, "someone who appears in the pool isn't among its swimmers")
	expect_step(tile, swimmer, POOL_DEPTH_DRY, "freezerfloor", "an empty pool")
	var/dry_footstep = tile.footstep

	pool.add_water(POOL_SHALLOW_LITRES - 1, T20C)
	expect_step(tile, swimmer, POOL_DEPTH_DRY, "freezerfloor", "99 l")
	pool.add_water(1, T20C)
	expect_step(tile, swimmer, POOL_DEPTH_SHALLOW, "seashallow", "100 l")
	TEST_ASSERT_EQUAL(tile.footstep, FOOTSTEP_WATER, "steps in shallow water")
	pool.add_water(POOL_DEEP_LITRES - POOL_SHALLOW_LITRES, T20C)
	expect_step(tile, swimmer, POOL_DEPTH_DEEP, "seadeep", "600 l")

	check_swimmer(pool, swimmer)

	pool.take_water(1)
	expect_step(tile, swimmer, POOL_DEPTH_SHALLOW, "seashallow", "599 l")
	pool.take_water(POOL_DEEP_LITRES)
	expect_step(tile, swimmer, POOL_DEPTH_DRY, "freezerfloor", "a drained pool")
	TEST_ASSERT_EQUAL(tile.footstep, dry_footstep, "steps in a drained pool")

	swimmer.forceMove(locate(tile.x + 2, tile.y, tile.z))
	TEST_ASSERT_NOT(swimmer in pool.swimmers, "someone who left the pool is still among its swimmers")

/datum/unit_test/room_test/water_pool/depth/proc/expect_step(turf/simulated/floor/pool/tile, mob/living/swimmer, depth, state, label)
	if(tile.depth != depth || tile.icon_state != state)
		TEST_FAIL("[label]: depth step [tile.depth] with the look [tile.icon_state], expected [depth] with [state]")
	if(!!HAS_TRAIT(swimmer, TRAIT_IMMERSED) != !!depth)
		TEST_FAIL("[label]: a person there is [depth ? "not " : ""]immersed")
	if(!!swimmer.has_status_effect(/datum/status_effect/watery_tile_wetness) != !!depth)
		TEST_FAIL("[label]: a person there [depth ? "doesn't get" : "gets"] wet")
	if(!!swimmer.has_status_effect(/datum/status_effect/swimming) != (depth == POOL_DEPTH_DEEP))
		TEST_FAIL("[label]: a person there [depth == POOL_DEPTH_DEEP ? "doesn't have" : "has"] to swim")

/// Water of the pool's temperature, fire, and who drowns
/datum/unit_test/room_test/water_pool/depth/proc/check_swimmer(datum/water_pool/pool, mob/living/carbon/human/swimmer)
	swimmer.on_fire = TRUE
	swimmer.bodytemperature = T0C + 37
	swimmer.SetLoseBreath(0)
	pool.affect_swimmers()
	if(swimmer.on_fire)
		TEST_FAIL("a swimmer goes on burning")
	if(swimmer.bodytemperature >= T0C + 37)
		TEST_FAIL("water of 20 C left a swimmer at [swimmer.bodytemperature] K")
	if(swimmer.AmountLoseBreath())
		TEST_FAIL("a standing swimmer drowns")

	swimmer.set_body_position(LYING_DOWN)
	for(var/trait in list(TRAIT_WATERBREATH, TRAIT_NO_BREATH))
		ADD_TRAIT(swimmer, trait, "water_pool_test")
		if(drowns(pool, swimmer))
			TEST_FAIL("a swimmer with [trait] drowns")
		REMOVE_TRAIT(swimmer, trait, "water_pool_test")
	swimmer.internal = allocate(/obj/item/tank/internals/oxygen)
	if(drowns(pool, swimmer))
		TEST_FAIL("a swimmer who breathes from a tank drowns")
	swimmer.internal = null
	swimmer.external = allocate(/obj/item/tank/internals/oxygen)
	if(drowns(pool, swimmer))
		TEST_FAIL("a swimmer who breathes from an external tank drowns")
	swimmer.external = null
	check_above(pool, swimmer)
	swimmer.player_logged = 0
	if(drowns(pool, swimmer))
		TEST_FAIL("a swimmer whose player is disconnected drowns")
	swimmer.player_logged = null
	if(!drowns(pool, swimmer))
		TEST_FAIL("a swimmer who lies in the water doesn't drown")
	swimmer.set_body_position(STANDING_UP)

	// The dead are put out too, but feel no water.
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, swimmer.loc)
	corpse.death()
	corpse.on_fire = TRUE
	corpse.bodytemperature = T0C + 37
	pool.affect_swimmers()
	if(corpse.on_fire)
		TEST_FAIL("a dead body in the pool goes on burning")
	if(corpse.bodytemperature != T0C + 37)
		TEST_FAIL("the water took a dead body to [corpse.bodytemperature] K")

	// Water takes 20 fire stacks off whoever it wets, but does nothing to robots.
	var/mob/living/silicon/robot/robot = allocate(/mob/living/silicon/robot, swimmer.loc)
	robot.fire_stacks = 5
	pool.affect_swimmers()
	if(robot.fire_stacks != 5)
		TEST_FAIL("the water took a robot from 5 to [robot.fire_stacks] fire stacks")

	// Deep water tires people, but pets stay unharmed.
	var/mob/living/simple_animal/pet/dog/corgi/dog = allocate(/mob/living/simple_animal/pet/dog/corgi, swimmer.loc)
	var/datum/status_effect/swimming/swimming = dog.has_status_effect(/datum/status_effect/swimming)
	TEST_ASSERT_NOTNULL(swimming, "a dog in deep water doesn't swim")
	for(var/i in 1 to 10)
		swimming.tick(5)
	if(dog.health != dog.maxHealth)
		TEST_FAIL("deep water took a dog from [dog.maxHealth] to [dog.health] health")

/// The water doesn't reach someone who lies on a bridge or a table over it
/datum/unit_test/room_test/water_pool/depth/proc/check_above(datum/water_pool/pool, mob/living/carbon/human/swimmer)
	var/water_temperature = pool.temperature
	pool.temperature = T100C
	for(var/path in list(/obj/structure/lattice/catwalk, /obj/structure/table))
		var/obj/structure/bridge = allocate(path, swimmer.loc)
		var/burn = swimmer.getFireLoss()
		swimmer.on_fire = TRUE
		if(drowns(pool, swimmer))
			TEST_FAIL("a person on a [path] over the water drowns")
		if(!swimmer.on_fire)
			TEST_FAIL("the water put out a person on a [path] over it")
		pool.affect_swimmers(2)
		if(swimmer.getFireLoss() != burn)
			TEST_FAIL("the water burned a person on a [path] over it")
		qdel(bridge)
	swimmer.on_fire = FALSE
	ADD_TRAIT(swimmer, TRAIT_MOB_ELEVATED, "water_pool_test")
	if(drowns(pool, swimmer))
		TEST_FAIL("a person who lies on something in the water drowns")
	REMOVE_TRAIT(swimmer, TRAIT_MOB_ELEVATED, "water_pool_test")
	pool.temperature = water_temperature

/// Whether one pass of the water takes the swimmer's breath
/datum/unit_test/room_test/water_pool/depth/proc/drowns(datum/water_pool/pool, mob/living/carbon/human/swimmer)
	swimmer.SetLoseBreath(0)
	pool.affect_swimmers()
	return swimmer.AmountLoseBreath() > 0

/// What water does to the turf under it, and that it treats swimmers by its own rules
/datum/unit_test/room_test/water_pool/water

/datum/unit_test/room_test/water_pool/water/Destroy()
	for(var/turf/simulated/floor/water/tile in available_turfs)
		tile.ChangeTurf(/turf/simulated/floor/plasteel)
	return ..()

/datum/unit_test/room_test/water_pool/water/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	var/obj/effect/decal/cleanable/dirt/old_stain = allocate(/obj/effect/decal/cleanable/dirt, tile)
	tile.pool.add_water(POOL_TILE_LITRES, T20C)
	var/obj/effect/decal/cleanable/blood/new_stain = allocate(/obj/effect/decal/cleanable/blood, tile)

	tile.MakeSlippery()
	if(tile.GetComponent(/datum/component/wet_floor))
		TEST_FAIL("the floor of a full pool gets slippery")
	tile.pry_tile(null, null, silent = TRUE)
	TEST_ASSERT(istype(locate(tile.x, tile.y, tile.z), /turf/simulated/floor/pool), "a pool tile was pried up under water")

	// The pool takes nothing but water, and a full pool turf starts empty when it is built during the round.
	tile.pool.take_water(100)
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, tile)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	bucket.reagents.clear_reagents()
	bucket.reagents.add_reagent(/datum/reagent/water, 10)
	bucket.reagents.add_reagent(/datum/reagent/consumable/sugar, 10)
	tile.item_interaction_secondary(swimmer, bucket, list())
	if(bucket.reagents.total_volume != 20 || tile.pool.litres != POOL_TILE_LITRES - 100)
		TEST_FAIL("a bucket of sugar water poured into the pool: [bucket.reagents.total_volume] units left, the pool has [tile.pool.litres] l")
	var/turf/spot = locate(tile.x, tile.y + 2, tile.z)
	var/turf/simulated/floor/pool/built = spot.ChangeTurf(/turf/simulated/floor/pool/filled)
	if(built.pool.litres)
		TEST_FAIL("a pool turf built during the round came with [built.pool.litres] l")

	// Other deep water with costs of its own doesn't change those of the pool.
	spot = locate(tile.x + 2, tile.y, tile.z)
	var/turf/simulated/floor/water/no_planet_atmos/deep/lethal/other_water = spot.ChangeTurf(/turf/simulated/floor/water/no_planet_atmos/deep/lethal)
	// That water only gets its costs once someone enters it.
	swimmer.forceMove(other_water)
	swimmer.forceMove(locate(tile.x, tile.y + 1, tile.z))
	swimmer.forceMove(tile)
	var/datum/status_effect/swimming/in_pool = swimmer.has_status_effect(/datum/status_effect/swimming)
	TEST_ASSERT_NOTNULL(in_pool, "a person in a full pool doesn't swim")
	if(in_pool.stamina_per_interval >= other_water.ticking_stamina_cost)
		TEST_FAIL("swimming in the pool costs [in_pool.stamina_per_interval] stamina, as in the other water")

	for(var/path in list(/mob/living/simple_animal/walrus, /mob/living/simple_animal/hostile/carp))
		var/mob/living/animal = allocate(path, tile)
		if(!HAS_TRAIT(animal, TRAIT_SWIMMER))
			TEST_FAIL("[path] can't swim")
		qdel(animal)

	var/deadline = world.time + 5 SECONDS
	UNTIL((QDELETED(old_stain) && QDELETED(new_stain)) || world.time > deadline)
	if(!QDELETED(old_stain))
		TEST_FAIL("water let into the pool left dirt on its bottom")
	if(!QDELETED(new_stain))
		TEST_FAIL("blood spilled into a full pool stays")

	check_dry_time(tile.pool)

/// A pool doesn't make up for the time it stood dry
/datum/unit_test/room_test/water_pool/water/proc/check_dry_time(datum/water_pool/pool)
	var/datum/gas_mixture/air = new()
	air.set_gas(/datum/gas/nitrogen, MOLES_CELLSTANDARD)
	air.set_temperature(T20C)
	pool.take_water(pool.capacity())
	TEST_ASSERT_EQUAL(pool.process(), PROCESS_KILL, "an empty pool goes on processing")
	STOP_PROCESSING(SSobj, pool)
	pool.last_exchange = world.time - 1 HOURS
	pool.add_water(500, T20C)
	pool.exchange_until_now(list(air))
	TEST_ASSERT_EQUAL(air.get_gas(/datum/gas/water_vapor), 0, "moles of vapor from a pool filled this moment")
	pool.last_exchange = world.time - 2 SECONDS
	pool.exchange_until_now(list(air))
	TEST_ASSERT(air.get_gas(/datum/gas/water_vapor) > 0, "a refilled pool doesn't trade with the air")
	pool.rest_until = world.time + 1 MINUTES
	pool.add_water(1, T20C)
	TEST_ASSERT(pool.rest_until <= world.time, "a pool goes on resting after water came in")

/// Pools join, split and let their turfs, panels and swimmers go
/datum/unit_test/room_test/water_pool/turfs

/datum/unit_test/room_test/water_pool/turfs/Run()
	// Two pools of 2 and 1 tiles with a gap between them
	var/turf/simulated/floor/pool/left = place(0)
	place(1)
	var/turf/simulated/floor/pool/right = place(3)
	TEST_ASSERT(left.pool != right.pool, "pools that don't touch are one")
	left.pool.add_water(600, T0C + 10)
	right.pool.add_water(300, T0C + 40)
	var/obj/machinery/pool_panel/panel = allocate(/obj/machinery/pool_panel, locate(right.x, right.y + 1, right.z))
	panel.find_pool()
	var/obj/machinery/pool_panel/left_panel = allocate(/obj/machinery/pool_panel, locate(left.x, left.y + 1, left.z))
	left_panel.find_pool()
	var/mob/living/carbon/human/swimmer = allocate(/mob/living/carbon/human, right)
	var/mob/living/carbon/human/other_swimmer = allocate(/mob/living/carbon/human, left)

	var/turf/simulated/floor/pool/middle = place(2)
	TEST_ASSERT(left.pool == right.pool && left.pool == middle.pool, "a turf between two pools doesn't join them")
	expect_water(left.pool, 900, 4, "joined pools")
	TEST_ASSERT(panel.pool == left.pool, "the panel didn't follow its pool into the joined one")
	TEST_ASSERT((swimmer in left.pool.swimmers) && (other_swimmer in left.pool.swimmers), "someone isn't among the swimmers of the joined pool")
	qdel(other_swimmer)
	if(abs(left.pool.temperature - T0C - 20) > 0.01)
		TEST_FAIL("600 l of 10 C and 300 l of 40 C make [left.pool.temperature - T0C] C")

	// The exploded turf takes its share along, the rest keeps its level.
	left.pool.add_water(4000, T0C + 20)
	middle.ex_act(EXPLODE_DEVASTATE)
	var/turf/changed = locate(left.x + 2, left.y, left.z)
	TEST_ASSERT_NOT(istype(changed, /turf/simulated/floor/pool), "an explosion left the pool turf whole")
	TEST_ASSERT(left.pool != right.pool, "a pool with a gap in it is still one")
	expect_water(left.pool, 2000, 2, "the larger part of a split pool")
	expect_water(right.pool, 1000, 1, "the smaller part of a split pool")
	if(abs(right.pool.temperature - T0C - 20) > 0.01)
		TEST_FAIL("the smaller part of a split pool is at [right.pool.temperature - T0C] C")
	TEST_ASSERT_EQUAL(right.depth, POOL_DEPTH_DEEP, "depth of a full split pool")
	TEST_ASSERT(panel.pool == right.pool && left_panel.pool == left.pool, "a panel controls the part of a split pool that is farther away")
	TEST_ASSERT(length(right.pool.panels) == 1 && length(left.pool.panels) == 1, "the parts of a split pool have [length(right.pool.panels)] and [length(left.pool.panels)] panels, expected 1 each")
	TEST_ASSERT(swimmer in right.pool.swimmers, "a swimmer isn't in the part of the pool they swim in")
	TEST_ASSERT_NOT(swimmer in left.pool.swimmers, "a swimmer is still in the part of the pool they don't swim in")

	// A pool that stays whole keeps its panels, even one that has another pool next to it.
	left_panel.pool.panels -= left_panel
	left_panel.pool = right.pool
	right.pool.panels += left_panel
	right.pool.split()
	TEST_ASSERT(left_panel.pool == right.pool, "a pool that stayed whole lost its panel to a nearer pool")

	// A deleted pool is held by nothing that an unused one isn't.
	var/datum/water_pool/unused = new()
	qdel(unused)
	var/expected_references = refcount(unused)
	var/datum/water_pool/pool = right.pool
	panel.pool?.panels -= panel
	panel.pool = null
	right.pool.panels += panel
	panel.pool = pool
	qdel(pool)
	TEST_ASSERT_NULL(right.pool, "the turf of a deleted pool still has it")
	TEST_ASSERT_NULL(panel.pool, "the panel of a deleted pool still has it")
	TEST_ASSERT_EQUAL(right.depth, POOL_DEPTH_DRY, "depth of a turf without a pool")
	var/references = refcount(pool)
	if(references != expected_references)
		TEST_FAIL("[references] references to a deleted pool, [expected_references] to one that was never used")

	// A deleted panel and a deleted swimmer leave the pool, and the last turf takes the pool with it.
	pool = left.pool
	panel.pool = null
	panel.search_range = 7
	TEST_ASSERT(panel.find_pool() == pool, "the panel didn't find another pool")
	qdel(panel)
	TEST_ASSERT_EQUAL(length(pool.panels), 0, "panels of a pool whose panel is deleted")
	swimmer.forceMove(left)
	TEST_ASSERT_EQUAL(length(pool.swimmers), 1, "swimmers after someone moved into the pool")
	qdel(swimmer)
	TEST_ASSERT_EQUAL(length(pool.swimmers), 0, "swimmers after the only one is deleted")
	for(var/turf/simulated/floor/pool/tile in available_turfs)
		if(tile.pool == pool)
			tile.ChangeTurf(/turf/simulated/floor/plating)
	TEST_ASSERT(QDELETED(pool), "a pool without turfs isn't deleted")

/// A pool trades with the real air of the room through MILLA, keeps the water in it and rests when there is nothing to trade
/datum/unit_test/room_test/water_pool/air
	/// Moles of vapor in the room as last counted, null while the count is due
	var/vapor
	/// Litres in the pool at the same moment
	var/litres
	/// What each check found out about the air of a pool at rest
	var/list/rest_report

/datum/unit_test/room_test/water_pool/air/Run()
	var/turf/simulated/floor/pool/tile = place(0)
	place(1)
	var/datum/water_pool/pool = tile.pool
	// Other tests leave vapor in the room, and a changed turf takes in the air around it a little later.
	var/settled = world.time + 1 SECONDS
	UNTIL(world.time >= settled)
	// So do puddles, which dry into it.
	for(var/turf/simulated/floor/wet_tile in available_turfs)
		wet_tile.MakeDry(TURF_WET_ALL, TRUE)
	count(pool, dry_room = TRUE)
	// Its vapor aim is under what the cooler air of the room can hold, so nothing condenses on the way.
	pool.add_water(POOL_TILE_LITRES * 2, T0C + 25)
	var/deadline = world.time + 8 SECONDS
	UNTIL(world.time >= deadline)
	count(pool)
	var/evaporated = (POOL_TILE_LITRES * 2 - litres) * POOL_MOLES_PER_LITRE
	if(evaporated < 0.3)
		TEST_FAIL("a pool of 25 C evaporated [evaporated] mol in 8 s")
	if(abs(evaporated - vapor) > evaporated * 0.05)
		TEST_FAIL("the pool lost [evaporated] mol and the dry room gained [vapor] mol")

	count(pool, at_rest = TRUE)
	TEST_ASSERT_EQUAL(rest_report["dirty"], FALSE, "a pool at rest wrote its air")
	TEST_ASSERT(rest_report["waits"], "a pool at rest looks at its air again at once")
	TEST_ASSERT(rest_report["wakes"], "a heated pool goes on resting")

/// Counts the vapor of the room between two MILLA ticks; takes it all out first with `dry_room`, or checks the pool brought to rest with `at_rest`
/datum/unit_test/room_test/water_pool/air/proc/count(datum/water_pool/pool, dry_room = FALSE, at_rest = FALSE)
	vapor = null
	var/datum/milla_safe/water_pool_test/milla = new()
	milla.invoke_async(src, pool, dry_room, at_rest)
	var/deadline = world.time + 10 SECONDS
	UNTIL(!isnull(vapor) || world.time > deadline)

/datum/milla_safe/water_pool_test

/datum/milla_safe/water_pool_test/on_run(datum/unit_test/room_test/water_pool/air/test, datum/water_pool/pool, dry_room, at_rest)
	if(QDELETED(test))
		return
	if(at_rest)
		var/aim = pool.vapor_aim(pool.temperature)
		var/list/airs = list()
		for(var/turf/tile as anything in pool.tiles)
			var/datum/gas_mixture/bound_to_turf/air = get_turf_air(tile)
			air.set_gas(/datum/gas/water_vapor, aim)
			air.set_temperature(pool.temperature)
			air.dirty = FALSE
			airs += air
		pool.last_exchange = world.time - 2 SECONDS
		pool.rest_until = 0
		pool.exchange_until_now(airs)
		var/dirty = FALSE
		for(var/datum/gas_mixture/bound_to_turf/air as anything in airs)
			dirty ||= air.dirty
			air.dirty = TRUE
		test.rest_report = list("dirty" = dirty, "waits" = pool.rest_until > world.time)
		pool.add_heat(1000)
		test.rest_report["wakes"] = pool.rest_until <= world.time
	var/vapor = 0
	// The area can list a turf several times after other tests moved turfs between areas.
	var/list/counted = list()
	for(var/turf/simulated/floor/tile in get_area_turfs(/area/misc/testroom))
		if(counted[tile])
			continue
		counted[tile] = TRUE
		var/datum/gas_mixture/air = get_turf_air(tile)
		if(dry_room)
			air.set_gas(/datum/gas/water_vapor, 0)
		vapor += air.get_gas(/datum/gas/water_vapor)
	test.litres = pool.litres + pool.litres_rest
	test.vapor = vapor

#undef POOL_TEST_BALANCE_TOLERANCE
#undef POOL_TEST_MOLES_ROUNDING
#undef POOL_TEST_HEAT_ROUNDING
#undef POOL_TEST_RATE_TOLERANCE
