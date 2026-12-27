/// A turf exposed to the lavaland environment
#define KEEPS_HEAT_EXPOSED_TURF /turf/simulated/floor/plating/asteroid/basalt/lava_land_surface
/// Temperature of the hot walls, in kelvin
#define KEEPS_HEAT_HOT 600

/// An area of the test's own, so that no real area's turfs change
/area/keeps_heat_test
	name = "Keeps Heat Test"
	requires_power = FALSE
	area_flags = NONE

/// Sealed turfs of an area with `keeps_heat` run in MILLA's no-decay mode and stay hot, however they got there: by set_keeps_heat(), a map load, ChangeTurf() or a move into the area. Its space and planet turfs keep their modes.
/datum/unit_test/area_keeps_heat
	/// Reserved block that holds the test turfs
	var/datum/turf_reservation/reservation
	/// Set once run_checks() has finished
	var/done = FALSE
	/// Hot wall in an area that keeps its heat
	var/turf/kept
	/// Hot wall in an area that doesn't
	var/turf/plain
	/// The area that keeps its heat and the one that doesn't
	var/list/area/test_areas = list()

/datum/unit_test/area_keeps_heat/Destroy()
	QDEL_NULL(reservation)
	kept = null
	plain = null
	for(var/area/made as anything in test_areas)
		for(var/list/zlevel_turfs as anything in made.get_zlevel_turf_lists())
			set_turfs_to_area(zlevel_turfs.Copy(), GLOB.areas_by_type[world.area])
	QDEL_LIST(test_areas)
	return ..()

/datum/unit_test/area_keeps_heat/Run()
	reservation = SSmapping.request_turf_block_reservation(5, 1)
	TEST_ASSERT(reservation, "no turf reservation for the test turfs")
	var/datum/milla_safe/area_keeps_heat_test/milla = new()
	milla.invoke_async(src)
	var/deadline = world.time + 30 SECONDS
	UNTIL(done || world.time > deadline)
	TEST_ASSERT(done, "the checks didn't finish")

	// The second tick after the callback has cooled what cools; each is seen from the tick after it.
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 4 || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= start_tick + 4, "MILLA did not tick")
	var/kept_temperature = kept.get_air().temperature()
	var/plain_temperature = plain.get_air().temperature()
	if(abs(kept_temperature - KEEPS_HEAT_HOT) > 0.01)
		TEST_FAIL("the wall in the area that keeps its heat went from [KEEPS_HEAT_HOT] to [kept_temperature] K")
	if(plain_temperature > KEEPS_HEAT_HOT - 0.1)
		TEST_FAIL("the wall in a plain area stayed at [plain_temperature] K")

/// Runs the checks at one instant between MILLA ticks; the modes' own callbacks run at once in here
/datum/milla_safe/area_keeps_heat_test

/datum/milla_safe/area_keeps_heat_test/on_run(datum/unit_test/area_keeps_heat/test)
	if(QDELETED(test))
		return
	test.run_checks()
	for(var/turf/wall as anything in list(test.kept, test.plain))
		var/datum/gas_mixture/air = get_turf_air(wall)
		air.set_gas(/datum/gas/nitrogen, 10)
		air.set_temperature(KEEPS_HEAT_HOT)
	test.done = TRUE

/// Builds walls, an exposed turf and space in two areas and checks each tile's MILLA mode as the areas and turfs change.
/datum/unit_test/area_keeps_heat/proc/run_checks()
	var/turf/corner = reservation.bottom_left_turfs[1]
	var/area/warm = new /area/keeps_heat_test(null)
	var/area/cool = new /area/keeps_heat_test(null)
	test_areas = list(warm, cool)
	kept = corner.ChangeTurf(/turf/simulated/wall)
	var/turf/exposed = locate(corner.x + 1, corner.y, corner.z)
	exposed = exposed.ChangeTurf(KEEPS_HEAT_EXPOSED_TURF)
	var/turf/space = locate(corner.x + 2, corner.y, corner.z)
	space = space.ChangeTurf(/turf/space)
	plain = locate(corner.x + 4, corner.y, corner.z)
	plain = plain.ChangeTurf(/turf/simulated/wall)
	set_turfs_to_area(list(kept, exposed, space), warm)
	set_turfs_to_area(list(plain), cool)

	expect_modes("before the flag is set", exposed, space, ATMOS_MODE_SEALED)
	warm.set_keeps_heat(TRUE)
	expect_modes("with the flag set", exposed, space, ATMOS_MODE_NO_DECAY)
	warm.set_keeps_heat(FALSE)
	expect_modes("with the flag cleared", exposed, space, ATMOS_MODE_SEALED)
	warm.set_keeps_heat(TRUE)

	set_turfs_to_area(list(kept), cool)
	expect_mode(kept, ATMOS_MODE_SEALED, "moved to a plain area")
	set_turfs_to_area(list(kept), warm)
	expect_mode(kept, ATMOS_MODE_NO_DECAY, "moved back")

	kept = kept.ChangeTurf(/turf/simulated/wall/r_wall)
	expect_mode(kept, ATMOS_MODE_NO_DECAY, "after ChangeTurf()")
	space = space.ChangeTurf(/turf/simulated/wall)
	expect_mode(space, ATMOS_MODE_NO_DECAY, "built over space")
	space = space.ChangeTurf(/turf/space)
	expect_mode(space, ATMOS_MODE_SPACE, "back to space")

	// A map load builds the tiles from the turfs, whatever MILLA held before.
	set_tile_atmos(kept, atmos_mode = ATMOS_MODE_SEALED)
	for(var/turf/tile as anything in list(kept, exposed, space, plain))
		SSair.setup_turfs(tile, tile)
	expect_modes("after a map load", exposed, space, ATMOS_MODE_NO_DECAY)

/// Checks the mode of every test turf; only the wall in the area with the flag is expected to follow it
/datum/unit_test/area_keeps_heat/proc/expect_modes(label, turf/exposed, turf/space, kept_mode)
	expect_mode(kept, kept_mode, "the wall [label]")
	expect_mode(plain, ATMOS_MODE_SEALED, "the wall in the other area [label]")
	expect_mode(exposed, ATMOS_MODE_EXPOSED_TO_ENVIRONMENT, "the planet turf [label]")
	expect_mode(space, ATMOS_MODE_SPACE, "the space turf [label]")

/// Fails unless MILLA holds the expected mode for a tile; `label` names the case.
/datum/unit_test/area_keeps_heat/proc/expect_mode(turf/tile, mode, label)
	var/list/raw = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, raw)
	if(raw[MILLA_INDEX_ATMOS_MODE] != mode)
		TEST_FAIL("[label]: [tile.type] is in MILLA mode [raw[MILLA_INDEX_ATMOS_MODE]], expected [mode]")

#undef KEEPS_HEAT_EXPOSED_TURF
#undef KEEPS_HEAT_HOT
