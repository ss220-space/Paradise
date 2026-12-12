/// MILLA's open-up and open-down bits, the same values as rust/src/milla/model.rs AirtightDirections.
#define VERTICAL_TEST_OPEN_UP (1<<4)
#define VERTICAL_TEST_OPEN_DOWN (1<<5)

/// MILLA's copy of the level links matches SSmapping for every level, and relinking a level reaches MILLA.
/datum/unit_test/air_vertical_level_links

/datum/unit_test/air_vertical_level_links/Run()
	for(var/z in 1 to world.maxz)
		var/list/links = RUSTLIB_CALL(milla_get_zlevel_links, z)
		var/expected_above = SSmapping.multiz_levels[z][Z_LEVEL_UP] ? z + 1 : 0
		var/expected_below = SSmapping.multiz_levels[z][Z_LEVEL_DOWN] ? z - 1 : 0
		TEST_ASSERT_EQUAL(links[1], expected_above, "level [z]: MILLA's level above")
		TEST_ASSERT_EQUAL(links[2], expected_below, "level [z]: MILLA's level below")

	// A level linked at runtime (manage_z_level relinks through the same proc): give the top level a level below,
	// then take it away again.
	var/top = world.maxz
	var/datum/space_level/top_level = GLOB.space_manager.get_zlev(top)
	var/had_down = (ZTRAIT_DOWN in top_level.flags)
	var/old_down = had_down ? top_level.flags[ZTRAIT_DOWN] : null
	top_level.flags[ZTRAIT_DOWN] = TRUE
	SSmapping.generate_linkages_for_z_level(top)
	var/list/linked = RUSTLIB_CALL(milla_get_zlevel_links, top)
	// check_level_trait counts a trait as set while its key is in the list, whatever its value.
	top_level.flags -= ZTRAIT_DOWN
	SSmapping.generate_linkages_for_z_level(top)
	var/list/unlinked = RUSTLIB_CALL(milla_get_zlevel_links, top)
	if(had_down)
		top_level.flags[ZTRAIT_DOWN] = old_down
	else
		top_level.flags -= ZTRAIT_DOWN
	SSmapping.generate_linkages_for_z_level(top)

	TEST_ASSERT_EQUAL(linked[2], top - 1, "a level linked down at runtime: MILLA's level below")
	TEST_ASSERT_EQUAL(unlinked[2], 0, "a level unlinked at runtime: MILLA's level below")

/// Turf changes on either side of a vertical link update both tiles' open bits in MILLA.
/// Needs a map with linked levels (fast_load_multiz, multiz, nova); elsewhere it only says it was skipped.
/datum/unit_test/air_vertical_tile_links

/datum/unit_test/air_vertical_tile_links/Run()
	var/z_low
	for(var/z in 1 to world.maxz - 1)
		if(SSmapping.multiz_levels[z][Z_LEVEL_UP])
			z_low = z
			break
	if(!z_low)
		log_world("air_vertical_tile_links: no linked levels on this map, skipped")
		return

	// A spot away from the map edge; the three turfs used are put back afterwards.
	var/x = world.maxx - 10
	var/y = world.maxy - 10
	var/turf/lower = locate(x, y, z_low)
	var/turf/upper = locate(x, y, z_low + 1)
	var/turf/source = locate(x + 1, y, z_low + 1)
	var/list/old_types = list(lower.type, upper.type, source.type)

	var/deadline = world.time + 30 SECONDS
	var/datum/milla_safe_must_sleep/air_vertical_probe/probe = new()
	probe.invoke_async(x, y, z_low)
	UNTIL(probe.done || world.time > deadline)

	// Put the three turfs back as they were.
	vertical_test_change_turf(x, y, z_low, old_types[1])
	vertical_test_change_turf(x, y, z_low + 1, old_types[2])
	vertical_test_change_turf(x + 1, y, z_low + 1, old_types[3])

	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")

	var/up = VERTICAL_TEST_OPEN_UP
	var/down = VERTICAL_TEST_OPEN_DOWN
	// Label -> list(expected bits of the lower tile, expected bits of the upper tile)
	var/list/expected = list(
		"open space over a floor" = list(up, down),
		"floor built over open space" = list(0, 0),
		"floor over open space removed" = list(up, down),
		"wall built under open space" = list(0, 0),
		"wall under open space removed" = list(up, down),
		"wall built over a floor" = list(0, 0),
		"open space MILLA wasn't told of, after a region reload" = list(up, down),
		"shuttle turf move brings open space" = list(up, down),
		"shuttle leaves a floor behind" = list(0, 0),
	)
	for(var/label in expected)
		if(!(label in probe.bits))
			TEST_FAIL("[label]: never read")
			continue
		var/list/got = probe.bits[label]
		var/list/want = expected[label]
		if(got[1] != want[1])
			TEST_FAIL("[label]: lower tile's MILLA vertical bits are [got[1]], expected [want[1]]")
		if(got[2] != want[2])
			TEST_FAIL("[label]: upper tile's MILLA vertical bits are [got[2]], expected [want[2]]")

/// Changes the turfs of a vertical pair and reads both tiles' bits right after, for [/datum/unit_test/air_vertical_tile_links].
/// MILLA stays idle while a sleeping callback runs, so each recalculation reaches MILLA before the read.
/datum/milla_safe_must_sleep/air_vertical_probe
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// The runtime caught in on_run(); null when nothing failed
	var/error
	/// Label -> list(lower tile's vertical bits, upper tile's vertical bits)
	var/list/bits = list()

/datum/milla_safe_must_sleep/air_vertical_probe/on_run(x, y, z_low)
	try
		var/z_high = z_low + 1
		// Each step changes one turf only, so the other tile's bits can only come from the hook.
		vertical_test_change_turf(x, y, z_low, /turf/simulated/floor/plating)
		vertical_test_change_turf(x, y, z_high, /turf/simulated/openspace)
		read("open space over a floor", x, y, z_low)
		vertical_test_change_turf(x, y, z_high, /turf/simulated/floor/plating)
		read("floor built over open space", x, y, z_low)
		vertical_test_change_turf(x, y, z_high, /turf/simulated/openspace)
		read("floor over open space removed", x, y, z_low)
		vertical_test_change_turf(x, y, z_low, /turf/simulated/wall)
		read("wall built under open space", x, y, z_low)
		vertical_test_change_turf(x, y, z_low, /turf/simulated/floor/plating)
		read("wall under open space removed", x, y, z_low)
		vertical_test_change_turf(x, y, z_high, /turf/simulated/wall)
		read("wall built over a floor", x, y, z_low)

		// Open space MILLA isn't told of keeps the upper tile's old closed bits; reloading the pair's air (as SSair's
		// startup does for the whole map) must give both tiles their bits from the load data alone.
		vertical_test_change_turf(x, y, z_high, /turf/simulated/floor/plating)
		var/turf/unannounced = locate(x, y, z_high)
		unannounced.ChangeTurf(/turf/simulated/openspace, after_flags = CHANGETURF_SKIP_ATMOS_CONNECTIVITY)
		SSair.setup_turfs(locate(x, y, z_low), locate(x, y, z_high))
		read("open space MILLA wasn't told of, after a region reload", x, y, z_low)
		vertical_test_change_turf(x, y, z_high, /turf/simulated/wall)

		// A shuttle moves turfs with copyTurf and ChangeTurf, telling them to skip their own connectivity, and
		// recalculates the moved turf itself afterwards; the tile below has only the hook.
		var/turf/source = locate(x + 1, y, z_high)
		source = source.ChangeTurf(/turf/simulated/openspace)
		source.copyTurf(locate(x, y, z_high), CHANGETURF_IGNORE_AIR | CHANGETURF_SKIP_ATMOS_CONNECTIVITY | CHANGETURF_DEFER_STARLIGHT)
		var/turf/upper = locate(x, y, z_high)
		upper.recalculate_atmos_connectivity()
		read("shuttle turf move brings open space", x, y, z_low)
		upper.ChangeTurf(/turf/simulated/floor/plating, keep_icon = FALSE, after_flags = CHANGETURF_SKIP_ATMOS_CONNECTIVITY | CHANGETURF_DEFER_STARLIGHT)
		upper = locate(x, y, z_high)
		upper.recalculate_atmos_connectivity()
		read("shuttle leaves a floor behind", x, y, z_low)
	catch(var/exception/e)
		error = "[e] on [e.file]:[e.line]"
	done = TRUE

/proc/vertical_test_change_turf(x, y, z, path)
	var/turf/T = locate(x, y, z)
	return T.ChangeTurf(path)

/// Reads only the two bits of the link under test: the lower tile's open-up and the upper tile's open-down.
/// The other two depend on the levels beyond the pair (e.g. open space above the upper tile on a three-level map).
/datum/milla_safe_must_sleep/air_vertical_probe/proc/read(label, x, y, z_low)
	bits[label] = list(
		read_vertical(locate(x, y, z_low)) & VERTICAL_TEST_OPEN_UP,
		read_vertical(locate(x, y, z_low + 1)) & VERTICAL_TEST_OPEN_DOWN)

/datum/milla_safe_must_sleep/air_vertical_probe/proc/read_vertical(turf/tile)
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	return milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]

/// Air crosses between linked levels through open space and stops when a hatch closes it: two 3x3 rooms one above
/// the other, the lower one full, the upper one empty, joined by open space over the lower room's centre. MILLA's
/// ticks equalise them; then a floor is built over the open space, the lower room refilled, and the lower tile's
/// open-up bit forced back on by hand: one bit alone must carry nothing. Needs linked levels; elsewhere it is skipped.
/datum/unit_test/air_vertical_flow

/datum/unit_test/air_vertical_flow/Run()
	var/z_low
	for(var/z in 1 to world.maxz - 1)
		if(SSmapping.multiz_levels[z][Z_LEVEL_UP])
			z_low = z
			break
	if(!z_low)
		log_world("air_vertical_flow: no linked levels on this map, skipped")
		return

	// Rooms of interior x0..x0+2, y0..y0+2, away from air_vertical_tile_links' spot; every turf is put back after.
	var/x0 = world.maxx - 40
	var/y0 = world.maxy - 40
	var/list/saved = list()
	for(var/z in list(z_low, z_low + 1))
		for(var/turf/T in block(locate(x0 - 1, y0 - 1, z), locate(x0 + 3, y0 + 3, z)))
			saved[T] = T.type
	var/list/lower_room = block(locate(x0, y0, z_low), locate(x0 + 2, y0 + 2, z_low))
	var/list/upper_room = block(locate(x0, y0, z_low + 1), locate(x0 + 2, y0 + 2, z_low + 1))

	var/datum/milla_safe_must_sleep/air_vertical_flow_step/step = new()
	vertical_flow_step(step, "build", x0, y0, z_low)
	if(step.error)
		vertical_flow_restore(saved)
		TEST_FAIL("building the rooms failed: [step.error]")
		return
	// A floor built over space starts as vacuum: fill the lower room once the new turfs are in MILLA.
	vertical_flow_wait_ticks(2)
	vertical_flow_step(step, "fill", x0, y0, z_low)
	var/list/filled = vertical_flow_moles(lower_room, upper_room)

	// Equalise: MILLA ticks until the two rooms' moles are within 10 %, at most 10 s of game time.
	var/deadline = world.time + 10 SECONDS
	var/list/moles
	var/equal_after
	while(world.time < deadline)
		vertical_flow_wait_ticks(1)
		moles = vertical_flow_moles(lower_room, upper_room)
		if(moles[2] > 0 && abs(moles[1] - moles[2]) <= 0.1 * max(moles[1], moles[2]))
			equal_after = world.time
			break
	var/list/start_moles = moles

	// Close it: a floor over the open space, more air below, and the lower tile's open-up bit set again by hand.
	vertical_flow_step(step, "hatch", x0, y0, z_low)
	// The turf change recalculates both tiles' bits in its own callback; force the lower bit once that has run.
	vertical_flow_wait_ticks(2)
	vertical_flow_step(step, "one-sided", x0, y0, z_low)
	var/list/before = vertical_flow_moles(lower_room, upper_room)
	vertical_flow_wait_ticks(10)
	var/list/after = vertical_flow_moles(lower_room, upper_room)
	vertical_flow_restore(saved)

	if(step.error)
		TEST_FAIL("closing the hatch failed: [step.error]")
		return
	TEST_ASSERT(filled[1] > 0, "the lower room was not filled: [json_encode(filled)] mol")
	TEST_ASSERT(!isnull(equal_after), "the two rooms never came within 10 %: [json_encode(start_moles)] mol")
	TEST_ASSERT(before[1] > before[2] * 2, "the lower room was not refilled: [json_encode(before)] mol")
	TEST_ASSERT(abs(after[2] - before[2]) <= 0.001 * before[2], "air crossed a closed hatch: upper room [before[2]] -> [after[2]] mol")

/// Runs one step of [/datum/unit_test/air_vertical_flow] and waits for it.
/proc/vertical_flow_step(datum/milla_safe_must_sleep/air_vertical_flow_step/step, what, x0, y0, z_low)
	step.done = FALSE
	var/deadline = world.time + 30 SECONDS
	step.invoke_async(what, x0, y0, z_low)
	UNTIL(step.done || world.time > deadline)
	if(!step.done)
		step.error = "[what] never ran"

/// Waits until MILLA has run `count` more ticks.
/proc/vertical_flow_wait_ticks(count)
	var/target = SSair.milla_tick + count
	var/deadline = world.time + 30 SECONDS
	UNTIL(SSair.milla_tick >= target || world.time > deadline)

/// The total moles of each room: list(lower, upper).
/proc/vertical_flow_moles(list/lower_room, list/upper_room)
	var/datum/milla_safe_must_sleep/air_vertical_flow_read/read = new()
	var/deadline = world.time + 30 SECONDS
	read.invoke_async(lower_room, upper_room)
	UNTIL(read.moles || world.time > deadline)
	return read.moles || list(0, 0)

/proc/vertical_flow_restore(list/saved)
	for(var/turf/T as anything in saved)
		if(T.type != saved[T])
			T.ChangeTurf(saved[T])

/datum/milla_safe_must_sleep/air_vertical_flow_step
	/// TRUE once on_run() has finished the step, failed or not; vertical_flow_step() clears it before each step.
	var/done = FALSE
	/// The runtime caught in a step, or the step that never ran; null when nothing failed
	var/error

/datum/milla_safe_must_sleep/air_vertical_flow_step/on_run(what, x0, y0, z_low)
	try
		var/z_high = z_low + 1
		switch(what)
			if("build")
				// Walls around both rooms, a full room below, an empty one above with open space over the centre.
				for(var/z in list(z_low, z_high))
					for(var/turf/T in block(locate(x0 - 1, y0 - 1, z), locate(x0 + 3, y0 + 3, z)))
						var/inside = T.x >= x0 && T.x <= x0 + 2 && T.y >= y0 && T.y <= y0 + 2
						if(!inside)
							T.ChangeTurf(/turf/simulated/wall)
						else if(z == z_low)
							T.ChangeTurf(/turf/simulated/floor/plating)
						else if(T.x == x0 + 1 && T.y == y0 + 1)
							T.ChangeTurf(/turf/simulated/openspace/airless)
						else
							T.ChangeTurf(/turf/simulated/floor/plating/airless)
			if("fill")
				for(var/turf/T in block(locate(x0, y0, z_low), locate(x0 + 2, y0 + 2, z_low)))
					var/datum/gas_mixture/air = get_turf_air(T)
					air.set_gas(/datum/gas/nitrogen, 100)
					air.set_temperature(T20C)
			if("hatch")
				var/turf/hatch = locate(x0 + 1, y0 + 1, z_high)
				hatch.ChangeTurf(/turf/simulated/floor/plating/airless)
				for(var/turf/T in block(locate(x0, y0, z_low), locate(x0 + 2, y0 + 2, z_low)))
					get_turf_air(T).adjust_gas(/datum/gas/nitrogen, 500)
			if("one-sided")
				// The lower tile open up, its other sides as the room has them: the upper tile is not open down.
				var/turf/under = locate(x0 + 1, y0 + 1, z_low)
				RUSTLIB_CALL(milla_set_tile_airtight, under, FALSE, FALSE, FALSE, FALSE, TRUE, FALSE)
	catch(var/exception/e)
		error = "[e] on [e.file]:[e.line]"
	done = TRUE

/datum/milla_safe_must_sleep/air_vertical_flow_read
	/// list(total moles of the lower room, total moles of the upper room); null until on_run() has run
	var/list/moles

/datum/milla_safe_must_sleep/air_vertical_flow_read/on_run(list/lower_room, list/upper_room)
	var/list/result = list(0, 0)
	for(var/turf/T as anything in lower_room)
		result[1] += get_turf_air(T).total_moles()
	for(var/turf/T as anything in upper_room)
		result[2] += get_turf_air(T).total_moles()
	moles = result

/// No floor of the station that is mapped with air is open up to space: a missing ceiling vents the room below it into space.
/// Needs a station level with a level above it; elsewhere it is skipped.
/datum/unit_test/air_station_floors_have_a_roof

/datum/unit_test/air_station_floors_have_a_roof/Run()
	var/list/candidates = list()
	for(var/z in 1 to world.maxz)
		if(!is_station_level(z) || !SSmapping.multiz_levels[z][Z_LEVEL_UP])
			continue
		for(var/turf/simulated/T in block(locate(1, 1, z), locate(world.maxx, world.maxy, z)))
			// Airless floors (solar arrays, test chambers) are open to space by design.
			if(T.blocks_air || T.initial_gas_mix == AIRLESS_ATMOS || isspacearea(get_area(T)))
				continue
			if(isspaceturf(GET_TURF_ABOVE(T)))
				candidates += T
	if(!length(candidates))
		log_world("air_station_floors_have_a_roof: no station floor under space, or no linked station level")
		return

	var/datum/milla_safe_must_sleep/air_roof_probe/probe = new()
	var/deadline = world.time + 30 SECONDS
	probe.invoke_async(candidates)
	UNTIL(probe.open || world.time > deadline)
	TEST_ASSERT(probe.open, "the probe never ran")
	for(var/turf/T as anything in probe.open)
		TEST_FAIL("[T.type] at [T.x],[T.y],[T.z] in [get_area(T)] is open up to [GET_TURF_ABOVE(T)]: it vents into space")

/datum/milla_safe_must_sleep/air_roof_probe
	/// The candidates whose MILLA tile is open up.
	var/list/open

/datum/milla_safe_must_sleep/air_roof_probe/on_run(list/candidates)
	var/list/found = list()
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	for(var/turf/T as anything in candidates)
		get_tile_atmos(T, milla_tile)
		if(milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS] & VERTICAL_TEST_OPEN_UP)
			found += T
	open = found

/// A reservation two levels deep keeps both on one z: the turf above one of its tiles lies elsewhere on that level, not
/// at the same x and y one level up, so MILLA would never join the two and the tile is not open up, even when that turf
/// lets air through. The reservation's own space blocks air, so the test clears that for the read; open space can't be
/// built there (it looks for its turf below before the reservation flag reaches it).
/datum/unit_test/air_vertical_reservation_not_open

/datum/unit_test/air_vertical_reservation_not_open/Run()
	var/datum/turf_reservation/reservation = SSmapping.request_turf_block_reservation(3, 3, 2)
	TEST_ASSERT(reservation, "no reservation of 3x3x2")
	var/turf/bottom_left = reservation.bottom_left_turfs[2]
	var/turf/lower = locate(bottom_left.x + 1, bottom_left.y + 1, bottom_left.z)

	var/datum/milla_safe_must_sleep/air_reservation_probe/probe = new()
	var/deadline = world.time + 30 SECONDS
	probe.invoke_async(lower)
	UNTIL(probe.done || world.time > deadline)
	var/turf/above = probe.above
	// The same guard read from the upper layer, while the reservation still answers for its turfs: the turf below lies
	// elsewhere on the level, so MILLA can't join it. The probe only builds a floor, which never opens down, so it
	// can't show this half of the guard.
	var/turf/top_left = reservation.bottom_left_turfs[1]
	var/turf/upper = locate(top_left.x + 1, top_left.y + 1, top_left.z)
	var/turf/upper_below = GET_TURF_BELOW(upper)
	var/turf/joined_below = upper.milla_vertical_turf(DOWN)
	var/turf/joined_above = probe.floor?.milla_vertical_turf(UP)
	qdel(reservation)
	TEST_ASSERT(upper_below, "the reservation's upper tile has no turf below")
	TEST_ASSERT(upper_below != get_step(upper, DOWN), "the reservation's turf below is right below it")
	TEST_ASSERT_NULL(joined_below, "the reservation's upper tile can be joined with the turf below it")
	TEST_ASSERT_NULL(joined_above, "the reservation's lower tile can be joined with the turf above it")

	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")
		return
	// The case the guard is for: a turf above that is not the one right above, and that would let air through.
	TEST_ASSERT(above, "the reservation's lower tile has no turf above")
	TEST_ASSERT(above != get_step(probe.floor, UP), "the reservation's turf above is right above it")
	TEST_ASSERT(probe.passes, "[above.type] above the reservation's floor does not let air through")
	TEST_ASSERT(!(probe.bits & VERTICAL_TEST_OPEN_UP), "the reservation's floor is open up in MILLA: [probe.bits]")

/// Opens the turf above a reservation tile, builds a floor on the tile and reads the floor's MILLA bits, for [/datum/unit_test/air_vertical_reservation_not_open].
/datum/milla_safe_must_sleep/air_reservation_probe
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// The runtime caught in on_run(); null when nothing failed
	var/error
	/// The floor on_run() built on the reservation's lower tile
	var/turf/floor
	/// GET_TURF_ABOVE() of the lower tile; null when there is none
	var/turf/above
	/// MILLA's airtight direction bits for `floor`, read right after it was built
	var/bits
	/// Whether air could cross from the floor into the turf above, as the open bits read it, at the time of the read.
	var/passes = FALSE

/datum/milla_safe_must_sleep/air_reservation_probe/on_run(turf/lower)
	try
		above = GET_TURF_ABOVE(lower)
		var/above_blocked = above?.blocks_air
		if(above)
			above.blocks_air = FALSE
		floor = lower.ChangeTurf(/turf/simulated/floor/plating)
		var/list/milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(floor, milla_tile)
		bits = milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]
		if(above)
			passes = !above.blocks_air && floor.zAirOut(UP, above) && above.zAirIn(UP, floor)
			above.blocks_air = above_blocked
	catch(var/exception/e)
		error = "[e] on [e.file]:[e.line]"
	done = TRUE

#undef VERTICAL_TEST_OPEN_UP
#undef VERTICAL_TEST_OPEN_DOWN
