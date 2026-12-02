// Wind push outcomes past the basic r tiers: loose seats with a rider, flying, pulled mass, the real slip and throw, the tile pass, the config and the per-cycle throw cap.

/// A loose chair, roller bed or wheelchair with a buckled mob keeps the old push: at most a stagger, at most once per AIR_PUSH_COOLDOWN, never a slip or a throw.
/datum/unit_test/room_test/air_push_force/buckled_loose

/datum/unit_test/room_test/air_push_force/buckled_loose/run_cases()
	var/obj/structure/chair/chair = allocate(/obj/structure/chair, run_loc_floor_bottom_left)
	chair.anchored = FALSE
	check_rider(chair, "a loose chair")
	check_rider(allocate(/obj/structure/bed/roller, run_loc_floor_bottom_left), "a roller bed")
	check_rider(allocate(/obj/vehicle/ridden/wheelchair, run_loc_floor_bottom_left), "a wheelchair")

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
	// Without the rider the same wind does more. A cap of 0 turns the throw into a slip, so nothing flies across the test room.
	seat.unbuckle_mob(rider, force = TRUE)
	var/old_cap = SSair.air_push_throw_cap
	SSair.air_push_throw_cap = 0
	seat.last_high_pressure_movement_time = -INFINITY
	expect(seat.experience_pressure_difference(9003, EAST, 1), AIR_PUSH_SLIP, "[name] without a rider at F = 9003")
	SSair.air_push_throw_cap = old_cap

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
	expect(push(puller, 1500), AIR_PUSH_NONE, "a human pulling a closet at F = 1500")
	var/old_resist = closet.move_resist
	closet.move_resist = INFINITY
	expect(push(puller, 1500), AIR_PUSH_STAGGER, "a human pulling an unmovable closet at F = 1500")
	closet.move_resist = old_resist
	puller.stop_pulling()

	// A mob already in a throw is not slipped or thrown again.
	var/mob/living/carbon/human/air_push_probe/airborne = make_probe()
	airborne.throwing = TRUE
	expect(push(airborne, 9003), AIR_PUSH_NONE, "a human already thrown at F = 9003")
	airborne.throwing = null

	// The wind is heard from r = 0.5.
	var/mob/living/carbon/human/air_push_probe/listener = make_probe()
	push(listener, 600)
	expect(listener.sounds, 1, "wind sounds at r = 0.6")
	push(listener, 400)
	expect(listener.sounds, 1, "wind sounds after r = 0.4")

	// A standing human who slips falls, lets go and slides one tile.
	var/mob/living/carbon/human/air_push_probe/slipper = make_probe()
	slipper.acts = TRUE
	var/turf/start = get_turf(slipper)
	var/obj/item/paper/held = allocate(/obj/item/paper, start)
	slipper.start_pulling(held)
	expect(push(slipper, 2500), AIR_PUSH_SLIP, "a standing human at r = 2.5")
	expect(!!slipper.IsKnockdown(), TRUE, "a standing human who slips is knocked down")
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

/// The real throw of a mob: range and speed clamped from r, throw_at called with them, a knock-down and a dropped pull.
/datum/unit_test/room_test/air_push_force/real_throw

/datum/unit_test/room_test/air_push_force/real_throw/run_cases()
	check_throw(9, 7, 2)
	check_throw(5.6, 6, 1)
	check_throw(20, 7, 4)
	// The lower clamps need r under 2, so the thresholds go down for one case.
	SSair.air_push_r_slip = 1
	SSair.air_push_r_throw = 1
	check_throw(1.2, 2, 1)
	SSair.air_push_r_slip = AIR_PUSH_R_SLIP_DEFAULT
	SSair.air_push_r_throw = AIR_PUSH_R_THROW_DEFAULT
	// A human who can't be knocked down still lets go when thrown.
	check_throw(9, 7, 2, can_fall = FALSE)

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

/// The tile pass: one force per tile with a square root, the tile's gravity for objects looked up once and only when an object is there, no push without a direction.
/datum/unit_test/room_test/air_push_force/tile

/datum/unit_test/room_test/air_push_force/tile/run_cases()
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_push_gravity_counter/tile = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_push_gravity_counter)
	TEST_ASSERT(istype(tile), "the test tile did not become a gravity counter")
	var/obj/item/paper/air_push_counter/first = allocate(/obj/item/paper/air_push_counter, tile)
	var/obj/item/paper/air_push_counter/second = allocate(/obj/item/paper/air_push_counter, tile)
	first.last_high_pressure_movement_time = -INFINITY
	second.last_high_pressure_movement_time = -INFINITY
	// r = 1.5 in gravity: wind strength x = (1.5 * move_resist / scale) ** 2.
	var/strength = (1.5 * first.move_resist / AIR_PUSH_FORCE_SCALE_DEFAULT) ** 2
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
	var/gravity_calls = 0

/turf/simulated/floor/plating/air_push_gravity_counter/has_gravity(turf/gravity_turf)
	gravity_calls++
	return ..()

/// The wind push settings reach SSair from the config at the start of an air cycle, without a rebuild.
/datum/unit_test/air_push_config

/datum/unit_test/air_push_config/Run()
	var/list/new_values = list()
	new_values[/datum/config_entry/number/air_push_force_scale] = 500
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
	UNTIL(SSair.air_push_force_scale == 500 || world.time > deadline)
	var/list/seen = list(SSair.air_push_force_scale, SSair.air_push_r_sound, SSair.air_push_r_stagger, SSair.air_push_r_slip, SSair.air_push_r_throw, SSair.air_push_throw_cap)
	for(var/entry in old_values)
		global.config.Set(entry, old_values[entry])
	SSair.load_air_push_config()
	var/index = 0
	for(var/entry in new_values)
		index++
		if(abs(seen[index] - new_values[entry]) > 0.0001)
			TEST_FAIL("[entry] is [new_values[entry]] in the config but [seen[index]] in SSair")

/// The throw cap counts per air cycle: it is reset when a cycle's interesting-tiles stage starts, not when the stage resumes in a later fire.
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
	var/old_throws = SSair.air_push_throws_this_cycle
	SSair.test_interesting_tiles = old_entries + flat
	UNTIL(counter.cycles >= 3 || world.time > deadline)
	SSair.test_interesting_tiles = old_entries
	SSair.air_push_throws_this_cycle = old_throws
	var/cycles = counter.cycles
	var/resumed_calls = counter.resumed_calls
	var/reset_mid_cycle = counter.reset_mid_cycle
	var/kept_at_start = counter.kept_at_start
	SSair.windy_tiles -= counter
	SSair.new_windy_tiles?.Remove(counter)
	QDEL_NULL(counter.wind_effect)
	counter.ChangeTurf(original_type)

	TEST_ASSERT(cycles >= 3, "SSair ran [cycles] cycles with the test entries in 60 s, expected 3")
	TEST_ASSERT(resumed_calls > 0, "the interesting-tiles stage never resumed in a later fire, so nothing was checked")
	TEST_ASSERT_EQUAL(reset_mid_cycle, 0, "times the throw count was reset while a cycle's interesting-tiles stage resumed")
	TEST_ASSERT_EQUAL(kept_at_start, 0, "times the throw count was not reset when a new cycle started")

/// Fills the throw count when a cycle reaches it, checks the count on every later visit, and takes 5 % of a tick per visit.
/turf/simulated/floor/plating/air_push_cycle_counter
	var/cycle = null
	/// The game time of the cycle's first visit; a resumed fire runs in a later server tick.
	var/first_visit_time = 0
	var/cycles = 0
	var/resumed_calls = 0
	var/reset_mid_cycle = 0
	var/kept_at_start = 0

/turf/simulated/floor/plating/air_push_cycle_counter/high_pressure_movements(flow_x, flow_y, wind_strength)
	if(SSair.milla_tick != cycle)
		if(!isnull(cycle) && SSair.air_push_throws_this_cycle != 0)
			kept_at_start++
		cycle = SSair.milla_tick
		cycles++
		first_visit_time = world.time
		// As if the wind had thrown up to the cap early in this cycle.
		SSair.air_push_throws_this_cycle = SSair.air_push_throw_cap
	else
		if(world.time != first_visit_time)
			resumed_calls++
		if(SSair.air_push_throws_this_cycle != SSair.air_push_throw_cap)
			reset_mid_cycle++
	var/end = TICK_USAGE + 5
	var/spins = 0
	while(TICK_USAGE < end)
		spins++
