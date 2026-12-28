/// Shared setup for the tests that the atmos build spot helper exempts its tile from the pipe connection map tests.
/datum/unit_test/room_test/map_test_build_spot
	abstract_type = /datum/unit_test/room_test/map_test_build_spot

/datum/unit_test/room_test/map_test_build_spot/Destroy()
	run_loc_floor_bottom_left?.turf_flags &= ~ATMOS_BUILD_SPOT
	return ..()

/// Places the atmos build spot helper on `spot`. Returns TRUE when the helper deleted itself and marked the tile.
/datum/unit_test/room_test/map_test_build_spot/proc/mark_build_spot(turf/spot)
	var/obj/effect/mapping_helpers/atmos_build_spot/helper = new(spot)
	return QDELETED(helper) && !!(spot.turf_flags & ATMOS_BUILD_SPOT)

/// The helper deletes itself without a runtime when created with no turf, as in an admin-spawned drop pod.
/datum/unit_test/room_test/map_test_build_spot/nullspace

/datum/unit_test/room_test/map_test_build_spot/nullspace/Run()
	var/obj/effect/mapping_helpers/atmos_build_spot/helper = new(null)
	if(!QDELETED(helper))
		qdel(helper)
		TEST_FAIL("the helper created in nullspace did not delete itself")

/// `missing_pipe_connection` fails a disconnected pipe on an unmarked tile, skips it on an atmos build spot,
/// and still fails one on the next tile.
/datum/unit_test/room_test/map_test_build_spot/missing_pipe_connection

/datum/unit_test/room_test/map_test_build_spot/missing_pipe_connection/Run()
	var/turf/spot = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/pipe/simple/pipe = allocate(/obj/machinery/atmospherics/pipe/simple/visible, spot)
	TEST_ASSERT(!pipe.node1 && !pipe.node2, "the test pipe is connected")

	var/datum/map_per_tile_test/missing_pipe_connection/unmarked = allocate(/datum/map_per_tile_test/missing_pipe_connection)
	unmarked.CheckTile(spot)
	TEST_ASSERT(!unmarked.succeeded, "a disconnected pipe on an unmarked tile passes")

	TEST_ASSERT(mark_build_spot(spot), "the helper did not mark its tile or did not delete itself")
	var/datum/map_per_tile_test/missing_pipe_connection/marked = allocate(/datum/map_per_tile_test/missing_pipe_connection)
	marked.CheckTile(spot)
	TEST_ASSERT(marked.succeeded, "a disconnected pipe on a build spot fails: [jointext(marked.fail_reasons, "; ")]")

	var/turf/neighbour = get_step(spot, EAST)
	allocate(/obj/machinery/atmospherics/pipe/simple/visible, neighbour)
	var/datum/map_per_tile_test/missing_pipe_connection/next_to_spot = allocate(/datum/map_per_tile_test/missing_pipe_connection)
	next_to_spot.CheckTile(neighbour)
	TEST_ASSERT(!next_to_spot.succeeded, "a disconnected pipe next to a build spot passes")

/// `missing_pipe_connection` fails a pipe with one open end on an unmarked tile and skips it on an atmos build spot.
/datum/unit_test/room_test/map_test_build_spot/missing_pipe_connection_open_end

/datum/unit_test/room_test/map_test_build_spot/missing_pipe_connection_open_end/Run()
	var/turf/spot = run_loc_floor_bottom_left
	allocate(/obj/machinery/atmospherics/pipe/simple/visible, get_step(spot, NORTH))
	var/obj/machinery/atmospherics/pipe/simple/pipe = allocate(/obj/machinery/atmospherics/pipe/simple/visible, spot)
	pipe.atmos_init()
	TEST_ASSERT(!!pipe.node1 != !!pipe.node2, "the test pipe is not connected on exactly one end")

	var/datum/map_per_tile_test/missing_pipe_connection/unmarked = allocate(/datum/map_per_tile_test/missing_pipe_connection)
	unmarked.CheckTile(spot)
	TEST_ASSERT(!unmarked.succeeded, "a pipe with an open end on an unmarked tile passes")

	TEST_ASSERT(mark_build_spot(spot), "the helper did not mark its tile or did not delete itself")
	var/datum/map_per_tile_test/missing_pipe_connection/marked = allocate(/datum/map_per_tile_test/missing_pipe_connection)
	marked.CheckTile(spot)
	TEST_ASSERT(marked.succeeded, "a pipe with an open end on a build spot fails: [jointext(marked.fail_reasons, "; ")]")

/// `unary_device_connection` fails an unconnected unary device on an unmarked tile and skips it on an atmos build spot,
/// while another map test still checks the marked tile.
/datum/unit_test/room_test/map_test_build_spot/unary_device_connection

/datum/unit_test/room_test/map_test_build_spot/unary_device_connection/Run()
	var/turf/spot = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, spot)
	TEST_ASSERT_NULL(vent.node, "the test vent is connected")

	var/datum/map_per_tile_test/unary_device_connection/unmarked = allocate(/datum/map_per_tile_test/unary_device_connection)
	unmarked.CheckTile(spot)
	TEST_ASSERT(!unmarked.succeeded, "an unconnected vent on an unmarked tile passes")

	TEST_ASSERT(mark_build_spot(spot), "the helper did not mark its tile or did not delete itself")
	var/datum/map_per_tile_test/unary_device_connection/marked = allocate(/datum/map_per_tile_test/unary_device_connection)
	marked.CheckTile(spot)
	TEST_ASSERT(marked.succeeded, "an unconnected vent on a build spot fails: [jointext(marked.fail_reasons, "; ")]")

	allocate(/obj/machinery/atmospherics/pipe/simple/hidden/scrubbers, spot)
	var/datum/map_per_tile_test/pipe_vent_checker/other_test = allocate(/datum/map_per_tile_test/pipe_vent_checker)
	other_test.CheckTile(spot)
	TEST_ASSERT(!other_test.succeeded, "a pipe under a vent on a build spot passes the pipe and vent test")
