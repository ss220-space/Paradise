// Wind push outcomes past the basic r tiers: loose seats with a rider, flying, pulled mass, the real slip and throw, the tile pass, the config and the throw budget.

/// A loose chair, roller bed or wheelchair with a buckled mob only staggers: at most once per AIR_PUSH_COOLDOWN, never a slip or a throw.
/datum/unit_test/room_test/air_push_force/buckled_loose

/datum/unit_test/room_test/air_push_force/buckled_loose/run_cases()
	var/obj/structure/chair/chair = allocate(/obj/structure/chair, run_loc_floor_bottom_left)
	chair.anchored = FALSE
	check_rider(chair, "a loose chair")
	check_rider(allocate(/obj/structure/bed/roller, run_loc_floor_bottom_left), "a roller bed")
	check_rider(allocate(/obj/vehicle/ridden/wheelchair, run_loc_floor_bottom_left), "a wheelchair")

/// Checks that wind only staggers a seat with somebody buckled to it, keeps the rider on it, and does more to the empty seat. `name` is used in the messages.
/datum/unit_test/room_test/air_push_force/buckled_loose/proc/check_rider(atom/movable/seat, name)
	var/mob/living/carbon/human/air_push_probe/rider = make_probe()
	TEST_ASSERT(seat.buckle_mob(rider, force = TRUE), "the probe could not be buckled to [name]")
	// The review's case: a full-pressure breach, then a slip-strength gust half a cooldown later.
	seat.last_high_pressure_movement_time = -INFINITY
	expect(seat.experience_pressure_difference(9003, EAST, 1), AIR_PUSH_STAGGER, "[name] with a rider at F = 9003")
	expect(seat.throwing, null, "[name] with a rider is flying")
	expect(rider.buckled, seat, "the rider of [name]")
	seat.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN / 2
	expect(seat.experience_pressure_difference(3000, EAST, 1), AIR_PUSH_NONE, "[name] with a rider at F = 3000 half a cooldown after a push")
	// Without the rider the same wind does more. An empty throw budget turns the throw into a slip, so nothing flies across the test room.
	seat.unbuckle_mob(rider, force = TRUE)
	var/old_budget = SSair.air_push_throw_budget
	SSair.air_push_throw_budget = 0
	seat.last_high_pressure_movement_time = -INFINITY
	expect(seat.experience_pressure_difference(9003, EAST, 1), AIR_PUSH_SLIP, "[name] without a rider at F = 9003")
	SSair.air_push_throw_budget = old_budget

/// Flying, pulled mass, a thrown mob, the wind sound, and the real slip of mobs and objects.
/datum/unit_test/room_test/air_push_force/outcomes

/datum/unit_test/room_test/air_push_force/outcomes/run_cases()
	// Flying or floating: the mob counts no gravity, so a wind that makes it slip on the ground throws it.
	var/mob/living/carbon/human/air_push_probe/flier = make_probe()
	var/old_movement = flier.movement_type
	flier.movement_type = old_movement | FLYING
	expect(push(flier, 2221), AIR_PUSH_THROW, "a flying human at F = 2221")
	flier.movement_type = old_movement | FLOATING
	expect(push(flier, 2221), AIR_PUSH_THROW, "a floating human at F = 2221")
	flier.movement_type = old_movement
	expect(push(flier, 2221), AIR_PUSH_SLIP, "the same human on the ground at F = 2221")

	// What a mob pulls holds it back; an unmovable pulled atom adds nothing.
	var/mob/living/carbon/human/air_push_probe/puller = make_probe()
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, run_loc_floor_bottom_left)
	puller.start_pulling(closet)
	TEST_ASSERT_EQUAL(puller.pulling, closet, "the probe could not pull the closet")
	TEST_ASSERT(closet.move_resist >= 500, "the closet is too light for the pulled-mass case: [closet.move_resist]")
	expect(push(puller, 700), AIR_PUSH_NONE, "a human pulling a closet at F = 700")
	var/old_resist = closet.move_resist
	closet.move_resist = INFINITY
	expect(push(puller, 700), AIR_PUSH_STAGGER, "a human pulling an unmovable closet at F = 700")
	closet.move_resist = old_resist
	puller.stop_pulling()

	// A mob already in a throw is not staggered, slipped or thrown again.
	var/mob/living/carbon/human/air_push_probe/airborne = make_probe()
	airborne.throwing = TRUE
	expect(push(airborne, 700), AIR_PUSH_NONE, "a human already thrown at F = 700")
	expect(push(airborne, 9003), AIR_PUSH_NONE, "a human already thrown at F = 9003")
	airborne.throwing = null

	// Blobbernauts and terror spiders hold against any wind, on a tile without ground too, where their gravity grip is gone.
	for(var/mob_type in list(/mob/living/simple_animal/hostile/blob_minion/blobbernaut, /mob/living/simple_animal/hostile/poison/terror_spider/builder))
		var/mob/living/gust_proof = allocate(mob_type, run_loc_floor_bottom_left)
		gust_proof.last_high_pressure_movement_time = -INFINITY
		expect(gust_proof.experience_pressure_difference(1e9, EAST, null), AIR_PUSH_NONE, "[mob_type] at F = 1e9")

	// The wind is heard from r = 0.25; the sound's cooldown is cleared so only the threshold can hold the second one back.
	var/mob/living/carbon/human/air_push_probe/listener = make_probe()
	push(listener, 300)
	expect(listener.sounds, 1, "wind sounds at r = 0.3")
	listener.next_air_push_sound = 0
	push(listener, 200)
	expect(listener.sounds, 1, "wind sounds after r = 0.2")

	// A standing human who slips falls, lets go and slides one tile.
	var/mob/living/carbon/human/air_push_probe/slipper = make_probe()
	slipper.acts = TRUE
	var/turf/start = get_turf(slipper)
	var/obj/item/paper/held = allocate(/obj/item/paper, start)
	slipper.start_pulling(held)
	expect(push(slipper, 2500), AIR_PUSH_SLIP, "a standing human at r = 2.5")
	expect(!!slipper.IsKnockdown(), TRUE, "a standing human who slips is knocked down")
	expect(slipper.last_self_chat, span_userdanger("Поток воздуха сбивает вас с ног!"), "what a standing human who slips is told")
	expect(slipper.pulling, null, "what a standing human who slips pulls")
	expect(get_turf(slipper), get_step(start, EAST), "the tile of a human who slipped")
	// Each human below slides into the next tile too; one left standing there would block the slide.
	qdel(slipper)

	// A human who can't be knocked down stays standing but still lets go, as on a wet floor.
	var/mob/living/carbon/human/air_push_probe/steady = make_probe()
	steady.acts = TRUE
	steady.status_flags &= ~CANKNOCKDOWN
	var/obj/item/paper/steady_held = allocate(/obj/item/paper, get_turf(steady))
	steady.start_pulling(steady_held)
	expect(push(steady, 2500), AIR_PUSH_SLIP, "a human who can't be knocked down at r = 2.5")
	expect(steady.body_position, STANDING_UP, "a human who can't be knocked down after a slip")
	expect(steady.pulling, null, "what a human who can't be knocked down pulls after a slip")
	expect(steady.last_self_chat, span_userdanger("Поток воздуха тащит вас!"), "what a human who can't be knocked down is told after a slip")
	qdel(steady)

	// No-slip shoes of each kind: grip 2, and the slip neither knocks down nor breaks the pull.
	for(var/trait in list(TRAIT_NO_SLIP_WATER, TRAIT_NO_SLIP_ICE, TRAIT_NO_SLIP_ALL))
		var/mob/living/carbon/human/air_push_probe/shod = make_probe()
		shod.acts = TRUE
		ADD_TRAIT(shod, trait, "air_push_test")
		var/obj/item/paper/shod_held = allocate(/obj/item/paper, get_turf(shod))
		shod.start_pulling(shod_held)
		expect(push(shod, 5000), AIR_PUSH_SLIP, "a human with [trait] at F = 5000")
		expect(!!shod.IsKnockdown(), FALSE, "a human with [trait] knocked down by a slip")
		expect(shod.pulling, shod_held, "what a human with [trait] pulls after a slip")
		qdel(shod)

	// A lying human slips at grip 3 and is not knocked down again.
	var/mob/living/carbon/human/air_push_probe/lier = make_probe()
	lier.acts = TRUE
	lier.body_position = LYING_DOWN
	expect(push(lier, 7500), AIR_PUSH_SLIP, "a lying human at F = 7500")
	expect(!!lier.IsKnockdown(), FALSE, "a lying human knocked down by a slip")

	// An object that slips slides one tile.
	var/obj/item/paper/loose = allocate(/obj/item/paper, run_loc_floor_bottom_left)
	loose.last_high_pressure_movement_time = -INFINITY
	expect(loose.experience_pressure_difference(loose.move_resist * 3, EAST, 1), AIR_PUSH_SLIP, "a paper at r = 3")
	expect(get_turf(loose), get_step(run_loc_floor_bottom_left, EAST), "the tile of a paper that slipped")

/// The real throw of a mob: range from how far r is over the throw line, speed from r, throw_at called with them, a knock-down and a dropped pull.
/datum/unit_test/room_test/air_push_force/real_throw

/datum/unit_test/room_test/air_push_force/real_throw/run_cases()
	// Just over the throw line (12) a throw is short; it reaches the full 7 tiles at 3 times the line.
	check_throw(12.5, 2, 3)
	check_throw(20, 4, 4)
	check_throw(30, 6, 4)
	check_throw(40, 7, 4)
	// A human who can't be knocked down still lets go when thrown.
	check_throw(12.5, 2, 3, can_fall = FALSE)
	// The range follows the configured line, and the speed below the default line needs lower thresholds.
	SSair.air_push_r_slip = 1
	SSair.air_push_r_throw = 1
	check_throw(1.3, 3, 1)
	check_throw(2.1, 5, 1)
	check_throw(9, 7, 2)
	// A configured line of 0 must not divide by zero; the range stays within 2 to 7 tiles.
	SSair.air_push_r_stagger = 0
	SSair.air_push_r_slip = 0
	SSair.air_push_r_throw = 0
	check_throw(0.0004, 4, 1)
	check_throw(1, 7, 1)
	// With every line at 0, no force still pushes nothing.
	var/mob/living/carbon/human/air_push_probe/calm = make_probe()
	var/turf/calm_start = get_turf(calm)
	expect(push(calm, 0), AIR_PUSH_NONE, "a human at F = 0 with every line at 0")
	expect(get_turf(calm), calm_start, "the tile of a human pushed at F = 0")
	var/obj/item/paper/loose = allocate(/obj/item/paper, run_loc_floor_bottom_left)
	expect(loose.apply_air_push(0, EAST), AIR_PUSH_NONE, "a paper at r = 0 with every line at 0")
	expect(get_turf(loose), run_loc_floor_bottom_left, "the tile of a paper pushed at r = 0")
	SSair.air_push_r_stagger = AIR_PUSH_R_STAGGER_DEFAULT
	SSair.air_push_r_slip = AIR_PUSH_R_SLIP_DEFAULT
	SSair.air_push_r_throw = AIR_PUSH_R_THROW_DEFAULT

/// Pushes a human who pulls a paper at `r` times their mass and compares the throw with the expected range and speed. With `can_fall` FALSE the human can not be knocked down.
/datum/unit_test/room_test/air_push_force/real_throw/proc/check_throw(r, range, speed, can_fall = TRUE)
	var/name = "r = [r][can_fall ? "" : " that can't be knocked down"]"
	var/mob/living/carbon/human/air_push_probe/thrown = make_probe()
	thrown.acts = TRUE
	if(!can_fall)
		thrown.status_flags &= ~CANKNOCKDOWN
	var/obj/item/paper/held = allocate(/obj/item/paper, get_turf(thrown))
	thrown.start_pulling(held)
	// The pulled paper adds its mass to the human's.
	expect(push(thrown, r * (thrown.move_resist + held.move_resist)), AIR_PUSH_THROW, "a human at [name]")
	TEST_ASSERT(islist(thrown.thrown), "a human at [name] was not thrown with throw_at")
	expect(thrown.thrown[2], range, "the throw range at [name]")
	expect(thrown.thrown[3], speed, "the throw speed at [name]")
	expect(get_dir(thrown, thrown.thrown[1]), EAST, "the throw direction at [name]")
	expect(!!thrown.IsKnockdown(), can_fall, "a human thrown at [name] is knocked down")
	expect(thrown.pulling, null, "what a human thrown at [name] pulls")

/// The tile pass: one force per tile, linear in the dynamic pressure, the tile's gravity for objects looked up once and only when an object is there, no push without a direction.
/datum/unit_test/room_test/air_push_force/tile

/datum/unit_test/room_test/air_push_force/tile/run_cases()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_push_gravity_counter/tile = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_push_gravity_counter)
	TEST_ASSERT(istype(tile), "the test tile did not become a gravity counter")
	var/obj/item/paper/air_push_counter/first = allocate(/obj/item/paper/air_push_counter, tile)
	var/obj/item/paper/air_push_counter/second = allocate(/obj/item/paper/air_push_counter, tile)
	first.last_high_pressure_movement_time = -INFINITY
	second.last_high_pressure_movement_time = -INFINITY
	// r = 1.5 in gravity: dynamic pressure q = 1.5 * move_resist / scale.
	var/strength = 1.5 * first.move_resist / AIR_PUSH_FORCE_SCALE_DEFAULT
	tile.gravity_calls = 0
	tile.high_pressure_movements(1, 0, strength)
	expect(first.last_outcome, AIR_PUSH_STAGGER, "the first paper in gravity at r = 1.5")
	expect(second.last_outcome, AIR_PUSH_STAGGER, "the second paper in gravity at r = 1.5")
	if(abs(first.last_r - 1.5) > 0.001)
		TEST_FAIL("a paper got r = [first.last_r] from wind strength [strength], expected 1.5")
	expect(tile.gravity_calls, 1, "gravity lookups for a tile with two papers")

	// No gravity: the same wind throws a paper.
	var/old_gravity = GLOB.gravity_is_on
	GLOB.gravity_is_on = FALSE
	first.last_high_pressure_movement_time = -INFINITY
	tile.high_pressure_movements(1, 0, strength)
	GLOB.gravity_is_on = old_gravity
	expect(first.last_outcome, AIR_PUSH_THROW, "a paper in no gravity at the same wind")

	// No direction, no push.
	first.last_outcome = null
	first.last_high_pressure_movement_time = -INFINITY
	tile.high_pressure_movements(0, 0, 100000)
	expect(first.last_outcome, null, "a paper on a tile with no wind direction")

	// A tile with only a mob on it does not look up its gravity.
	qdel(first)
	qdel(second)
	allocate(/mob/living/carbon/human/air_push_probe, tile)
	tile.gravity_calls = 0
	tile.high_pressure_movements(1, 0, strength)
	expect(tile.gravity_calls, 0, "gravity lookups for a tile with only a mob")
	tile.ChangeTurf(original_type)

/// Counts lookups of this tile's gravity.
/turf/simulated/floor/plating/air_push_gravity_counter
	/// has_gravity() calls on this tile; the test resets it before each check.
	var/gravity_calls = 0

/turf/simulated/floor/plating/air_push_gravity_counter/has_gravity(turf/gravity_turf)
	gravity_calls++
	return ..()

/// The wind push settings reach SSair from the config at the start of an air cycle, without a rebuild.
/datum/unit_test/air_push_config

/datum/unit_test/air_push_config/Run()
	var/list/new_values = list()
	new_values[/datum/config_entry/number/air_push_force_scale] = 500
	new_values[/datum/config_entry/number/air_pull] = 0.5
	new_values[/datum/config_entry/number/air_push_r_sound] = 0.7
	new_values[/datum/config_entry/number/air_push_r_stagger] = 1.3
	new_values[/datum/config_entry/number/air_push_r_slip] = 2.6
	new_values[/datum/config_entry/number/air_push_r_throw] = 6.1
	new_values[/datum/config_entry/number/air_push_throw_cap] = 9
	var/list/old_values = list()
	for(var/entry in new_values)
		old_values[entry] = global.config.Get(entry)
		global.config.Set(entry, new_values[entry])
	var/deadline = world.time + 60 SECONDS
	UNTIL(SSair.air_push_force_scale == 250 || world.time > deadline)
	// The pull halves the force and leaves the thresholds and the throw cap alone.
	var/list/seen = list(SSair.air_push_force_scale / SSair.air_pull, SSair.air_pull, SSair.air_push_r_sound, SSair.air_push_r_stagger, SSair.air_push_r_slip, SSair.air_push_r_throw, SSair.air_push_throw_cap)
	for(var/entry in old_values)
		global.config.Set(entry, old_values[entry])
	SSair.load_air_push_config()
	var/index = 0
	for(var/entry in new_values)
		index++
		if(abs(seen[index] - new_values[entry]) > 0.0001)
			TEST_FAIL("[entry] is [new_values[entry]] in the config but [seen[index]] in SSair")

/// The throw budget is refilled when a cycle's interesting-tiles stage starts, not when the stage resumes in a later fire.
/datum/unit_test/room_test/air_push_cycle_cap

/datum/unit_test/room_test/air_push_cycle_cap/Run()
	var/deadline = world.time + 60 SECONDS
	UNTIL(islist(SSair.windy_tiles) || world.time > deadline)
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_push_cycle_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_push_cycle_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a cycle counter")

	// Many wind entries for the slow counter tile, so the stage outruns its tick and resumes in a later fire.
	var/list/flat = list()
	for(var/i in 1 to 40)
		var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
		entry[MILLA_INDEX_TURF] = counter
		entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_WIND
		entry[MILLA_INDEX_AIRFLOW_X] = 0.3
		entry[MILLA_INDEX_AIRFLOW_Y] = 0
		flat += entry
	var/list/old_entries = SSair.test_interesting_tiles
	var/old_budget = SSair.air_push_throw_budget
	SSair.test_interesting_tiles = old_entries + flat
	UNTIL(counter.cycles >= 3 || world.time > deadline)
	SSair.test_interesting_tiles = old_entries
	SSair.air_push_throw_budget = old_budget
	var/cycles = counter.cycles
	var/resumed_calls = counter.resumed_calls
	var/refilled_mid_cycle = counter.refilled_mid_cycle
	var/empty_at_start = counter.empty_at_start
	// A paused stage still holds copies of the test entries; they run out by the cycle's spawn, its last part.
	var/restore_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick > restore_tick || world.time > deadline + 10 SECONDS)
	SSair.windy_tiles -= counter
	SSair.new_windy_tiles?.Remove(counter)
	for(var/obj/effect/wind/wind in counter)
		qdel(wind)
	counter.ChangeTurf(original_type)
	// Stray wind lasts one cycle, so it is checked on every server tick until the next spawn, not only after it.
	var/cleanup_tick = SSair.milla_tick
	var/left_windy = FALSE
	var/left_wind = FALSE
	while(TRUE)
		if(run_loc_floor_top_right in SSair.windy_tiles)
			left_windy = TRUE
		if(locate(/obj/effect/wind) in run_loc_floor_top_right)
			left_wind = TRUE
		if(SSair.milla_tick > cleanup_tick || world.time > deadline + 20 SECONDS)
			break
		sleep(world.tick_lag)

	TEST_ASSERT(cycles >= 3, "SSair ran [cycles] cycles with the test entries in 60 s, expected 3")
	TEST_ASSERT(resumed_calls > 0, "the interesting-tiles stage never resumed in a later fire, so nothing was checked")
	TEST_ASSERT_EQUAL(refilled_mid_cycle, 0, "times the throw budget was refilled while a cycle's interesting-tiles stage resumed")
	TEST_ASSERT_EQUAL(empty_at_start, 0, "times the throw budget was not refilled when a new cycle started")
	TEST_ASSERT(!left_windy, "the restored test tile was still windy one MILLA spawn after the test cleaned it up")
	TEST_ASSERT(!left_wind, "a wind effect was left on the restored test tile")

/// Empties the throw budget when a cycle reaches it, checks it on every later visit, and takes 5 % of a tick per visit.
/turf/simulated/floor/plating/air_push_cycle_counter
	/// The SSair.milla_tick of the cycle that last visited this tile; null before the first visit.
	var/cycle = null
	/// The game time of the cycle's first visit; a resumed fire runs in a later server tick.
	var/first_visit_time = 0
	/// Air cycles that visited this tile
	var/cycles = 0
	/// Visits in a cycle's later server tick than its first visit, after the stage paused and resumed
	var/resumed_calls = 0
	/// Later visits within a cycle that found the throw budget no longer 0
	var/refilled_mid_cycle = 0
	/// Cycles after the first that found the throw budget still empty at their first visit
	var/empty_at_start = 0

/turf/simulated/floor/plating/air_push_cycle_counter/high_pressure_movements(flow_x, flow_y, wind_strength)
	if(SSair.milla_tick != cycle)
		if(!isnull(cycle) && SSair.air_push_throw_budget <= 0)
			empty_at_start++
		cycle = SSair.milla_tick
		cycles++
		first_visit_time = world.time
		// As if the wind had thrown all it may early in this cycle.
		SSair.air_push_throw_budget = 0
	else
		if(world.time != first_visit_time)
			resumed_calls++
		if(SSair.air_push_throw_budget != 0)
			refilled_mid_cycle++
	var/end = TICK_USAGE + 5
	while(TICK_USAGE < end)
		continue

/// The throw budget follows game time, not air cycles: the same game time gives the same throws at any cycle length, a long pause gives at most AIR_PUSH_THROW_CARRY worth, and a cap under 4 per second still throws.
/datum/unit_test/air_push_throw_rate

/datum/unit_test/air_push_throw_rate/Run()
	var/old_cap = SSair.air_push_throw_cap
	var/old_budget = SSair.air_push_throw_budget
	var/old_refill = SSair.air_push_throw_refill_time
	SSair.air_push_throw_cap = 100
	var/list/granted_by_cycle = list()
	// 0.1, 0.15 and 0.25 s cycles over the same 3 game seconds; each cycle throws all it may.
	for(var/cycle_ds in list(1, 1.5, 2.5))
		SSair.air_push_throw_budget = 0
		SSair.air_push_throw_refill_time = 0
		var/granted = 0
		for(var/cycle_index in 1 to round(30 / cycle_ds))
			SSair.refill_air_push_throws(cycle_index * cycle_ds)
			while(SSair.air_push_throw_budget >= 1)
				SSair.air_push_throw_budget--
				granted++
		granted_by_cycle += granted
	// After a 10 s pause one cycle gets 0.25 s worth, not 10 s worth.
	SSair.air_push_throw_budget = 0
	SSair.air_push_throw_refill_time = 0
	SSair.refill_air_push_throws(10 SECONDS)
	var/after_pause = SSair.air_push_throw_budget
	// At 2 per second the carry is 0.5 throws, so without a floor of one throw the budget never reaches a whole throw.
	SSair.air_push_throw_cap = 2
	SSair.air_push_throw_budget = 0
	SSair.air_push_throw_refill_time = 0
	var/granted_small_cap = 0
	for(var/cycle_index in 1 to 30)
		SSair.refill_air_push_throws(cycle_index)
		while(SSair.air_push_throw_budget >= 1)
			SSair.air_push_throw_budget--
			granted_small_cap++
	SSair.air_push_throw_cap = old_cap
	SSair.air_push_throw_budget = old_budget
	SSair.air_push_throw_refill_time = old_refill

	var/index = 0
	for(var/cycle_ds in list(1, 1.5, 2.5))
		index++
		if(abs(granted_by_cycle[index] - 300) > 1)
			TEST_FAIL("[cycle_ds] ds cycles threw [granted_by_cycle[index]] times in 3 game seconds at 100 per second, expected 300")
	if(abs(granted_small_cap - 6) > 1)
		TEST_FAIL("0.1 s cycles threw [granted_small_cap] times in 3 game seconds at 2 per second, expected 6")
	if(abs(after_pause - 25) > 0.001)
		TEST_FAIL("the throw budget after a 10 s pause is [after_pause], expected 25 (0.25 s at 100 per second)")
