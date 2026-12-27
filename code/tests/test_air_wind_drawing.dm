/// The wind is drawn by what it does: faint where it only drifts, opaque where it throws people.
/datum/unit_test/air_wind_alpha

/datum/unit_test/air_wind_alpha/Run()
	// Forces on a standing human, whose move resistance is MOVE_RESIST_DEFAULT.
	var/stagger = SSair.air_push_r_stagger * MOVE_RESIST_DEFAULT
	var/slip = SSair.air_push_r_slip * MOVE_RESIST_DEFAULT
	var/throw_force = SSair.air_push_r_throw * MOVE_RESIST_DEFAULT
	TEST_ASSERT_EQUAL(wind_alpha(0), WIND_ALPHA_DRIFT, "the opacity of a wind that pushes nothing")
	TEST_ASSERT_EQUAL(wind_alpha(stagger), WIND_ALPHA_STAGGER, "the opacity of a wind that staggers")
	TEST_ASSERT_EQUAL(wind_alpha(slip), WIND_ALPHA_SLIP, "the opacity of a wind that makes people slip")
	TEST_ASSERT_EQUAL(wind_alpha(throw_force), 255, "the opacity of a wind that throws")
	TEST_ASSERT_EQUAL(wind_alpha(throw_force * 10), 255, "the opacity of a very strong wind")
	var/last = 0
	for(var/force in 0 to throw_force step 250)
		var/drawn = wind_alpha(force)
		if(drawn < last)
			TEST_FAIL("a wind of force [force] is drawn fainter than a weaker one: [drawn] after [last]")
		last = drawn

	// No sleep until the threshold is back: SSair reads them all from the config every cycle.
	var/r_slip = SSair.air_push_r_slip
	SSair.air_push_r_slip = SSair.air_push_r_throw
	var/at_both = wind_alpha(throw_force)
	SSair.air_push_r_slip = r_slip
	TEST_ASSERT_EQUAL(at_both, 255, "the opacity of a wind that throws when people slip and are thrown at the same force")

/// The wind is drawn along the closest of the 8 directions.
/datum/unit_test/air_wind_drawn_direction

/datum/unit_test/air_wind_drawn_direction/Run()
	check_direction(5, 0, EAST)
	check_direction(5, 0.6, EAST)
	check_direction(-5, -1.9, WEST)
	check_direction(5, 2.2, NORTHEAST)
	check_direction(-3, -3, SOUTHWEST)
	check_direction(-1, 5, NORTH)
	check_direction(0, -0.1, SOUTH)

/// Fails unless a flow is drawn towards the expected direction.
/datum/unit_test/air_wind_drawn_direction/proc/check_direction(flow_x, flow_y, expected)
	var/drawn = wind_drawn_direction(flow_x, flow_y)
	if(drawn != expected)
		TEST_FAIL("a flow of [flow_x], [flow_y] is drawn towards [dir2text(drawn)], not [dir2text(expected)]")

/// A wind under a strength of 240 is only drawn: SSair does not look at its tile's contents. AIR_PULL does not move that limit.
/datum/unit_test/room_test/air_wind_weak_push
	/// Holds the config the test runs with; SSair reads it every cycle.
	var/datum/air_config_hold/hold
	/// Coordinates (list(x, y, z)) and type of each tile the test replaced.
	var/list/replaced = list()

/datum/unit_test/room_test/air_wind_weak_push/Destroy()
	QDEL_NULL(hold)
	for(var/list/place in replaced)
		var/turf/simulated/tile = locate(place[1], place[2], place[3])
		SSair.windy_tiles -= tile
		SSair.new_windy_tiles?.Remove(tile)
		for(var/obj/effect/wind/wind in tile)
			qdel(wind)
		tile.ChangeTurf(place[4])
	return ..()

/datum/unit_test/room_test/air_wind_weak_push/Run()
	var/deadline = world.time + 60 SECONDS
	UNTIL(islist(SSair.windy_tiles) || world.time > deadline)
	var/turf/simulated/floor/plating/air_push_record_counter/weak = replace(run_loc_floor_top_right)
	var/turf/simulated/floor/plating/air_push_record_counter/strong = replace(get_step(run_loc_floor_top_right, WEST))
	// Stands in for MILLA reporting a wind just under the limit on one tile and just over it on the other.
	var/list/entries = record(weak, 235) + record(strong, 245)
	SSair.test_interesting_tiles += entries
	for(var/pull in list(0.5, 2))
		set_pull(pull)
		weak.seen_strength = null
		strong.seen_strength = null
		UNTIL((!isnull(strong.seen_strength) && !isnull(weak.wind_effect)) || world.time > deadline)
		if(isnull(strong.seen_strength))
			TEST_FAIL("a wind over the limit pushed nothing at a pull of [pull]")
		if(isnull(weak.wind_effect))
			TEST_FAIL("a wind under the limit was not drawn at a pull of [pull]")
		if(!isnull(weak.seen_strength))
			TEST_FAIL("a wind under the limit pushed at a pull of [pull]")
	SSair.test_interesting_tiles -= entries

/// Sets the pull of breaches, with the default push force, until the next call or the end of the test.
/datum/unit_test/room_test/air_wind_weak_push/proc/set_pull(pull)
	QDEL_NULL(hold)
	hold = new(list(
		/datum/config_entry/number/air_pull = pull,
		/datum/config_entry/number/air_push_force_scale = AIR_PUSH_FORCE_SCALE_DEFAULT,
	))

/// Remembers a turf and changes it into one that counts wind pushes. Returns the new turf.
/datum/unit_test/room_test/air_wind_weak_push/proc/replace(turf/tile)
	replaced += list(list(tile.x, tile.y, tile.z, tile.type))
	return tile.ChangeTurf(/turf/simulated/floor/plating/air_push_record_counter)

/// A MILLA record of a wind of `strength` towards east on `tile`, which holds 100 moles.
/datum/unit_test/room_test/air_wind_weak_push/proc/record(turf/tile, strength)
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = tile
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_WIND
	for(var/index in MILLA_INDEX_OXYGEN to MILLA_INDEX_HYPER_NOBLIUM)
		entry[index] = 0
	entry[MILLA_INDEX_OXYGEN] = 100
	entry[MILLA_INDEX_AIRFLOW_X] = sqrt(strength * 100 / MOLES_CELLSTANDARD)
	entry[MILLA_INDEX_AIRFLOW_Y] = 0
	return entry

/// A tile keeps one drawing while its wind lasts, and the drawing follows the pull.
/datum/unit_test/room_test/air_wind_one_drawing

/datum/unit_test/room_test/air_wind_one_drawing/Run()
	var/turf/simulated/tile = run_loc_floor_bottom_left
	tile.wind_x = 10
	tile.wind_y = 0
	tile.wind_strength = 100
	// No sleep until the scale is back: SSair reads it from the config every cycle.
	var/scale = SSair.air_push_force_scale
	tile.wind_tick = SSair.milla_tick
	SSair.air_push_force_scale = AIR_PUSH_FORCE_SCALE_DEFAULT
	tile.update_wind()
	var/alpha_default = tile.wind_effect.alpha
	SSair.air_push_force_scale = 2 * AIR_PUSH_FORCE_SCALE_DEFAULT
	tile.update_wind()
	var/alpha_double = tile.wind_effect.alpha
	SSair.air_push_force_scale = scale
	var/drawings = 0
	for(var/obj/effect/wind/drawing in tile)
		drawings++
	QDEL_NULL(tile.wind_effect)
	tile.wind_tick = null

	TEST_ASSERT_EQUAL(drawings, 1, "the drawings on a tile after two updates of its wind")
	TEST_ASSERT_EQUAL(alpha_default, wind_alpha(100 * AIR_PUSH_FORCE_SCALE_DEFAULT), "the opacity at the default pull")
	TEST_ASSERT_EQUAL(alpha_double, wind_alpha(200 * AIR_PUSH_FORCE_SCALE_DEFAULT), "the opacity of the same wind at twice the pull")
	TEST_ASSERT_NOTEQUAL(alpha_default, alpha_double, "the opacities at the two pulls")

/// A drawing ignores changes of its wind too small to see, so a steady wind sends clients nothing.
/datum/unit_test/room_test/air_wind_alpha_step

/datum/unit_test/room_test/air_wind_alpha_step/Run()
	var/obj/effect/wind/wind = new(run_loc_floor_bottom_left)
	var/stagger = SSair.air_push_r_stagger * MOVE_RESIST_DEFAULT
	wind.show_wind(10, 0, stagger)
	var/alpha_stagger = wind.alpha
	// Fainter by less than WIND_ALPHA_STEP, then by more.
	wind.show_wind(10, 0, stagger * 0.95)
	var/alpha_near = wind.alpha
	wind.show_wind(10, 0, stagger * 0.8)
	var/alpha_far = wind.alpha
	qdel(wind)

	TEST_ASSERT_EQUAL(alpha_near, alpha_stagger, "the opacity after a small change of the wind")
	TEST_ASSERT_EQUAL(alpha_far, wind_alpha(stagger * 0.8), "the opacity after a large change of the wind")

/// When the wind stops, its drawing fades out and is deleted, and the tile lets go of it at once.
/datum/unit_test/room_test/air_wind_fade

/datum/unit_test/room_test/air_wind_fade/Run()
	var/turf/simulated/tile = run_loc_floor_bottom_left
	tile.wind_x = 10
	tile.wind_y = 0
	tile.wind_strength = 100
	tile.wind_tick = SSair.milla_tick
	var/still_windy = tile.update_wind()
	var/obj/effect/wind/wind = tile.wind_effect
	tile.wind_tick = SSair.milla_tick - 1
	var/stays_windy = tile.update_wind()
	TEST_ASSERT(still_windy, "a tile with wind left the windy tiles")
	TEST_ASSERT_NOTNULL(wind, "a tile with wind has no drawing")
	TEST_ASSERT_EQUAL(wind.dir, EAST, "the direction of the drawing")
	TEST_ASSERT(!stays_windy, "a tile without wind stayed in the windy tiles")
	TEST_ASSERT_NULL(tile.wind_effect, "the drawing a tile without wind holds")
	TEST_ASSERT(!QDELETED(wind), "the drawing vanished at once")
	TEST_ASSERT_EQUAL(wind.alpha, 0, "the opacity the drawing fades to")
	sleep(WIND_FADE_TIME + 2 * world.tick_lag)
	TEST_ASSERT(QDELETED(wind), "the drawing is still there after its fade")
