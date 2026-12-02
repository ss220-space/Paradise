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
	var/done = FALSE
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

#undef VERTICAL_TEST_OPEN_UP
#undef VERTICAL_TEST_OPEN_DOWN
