/// Turns a 3x3 corner of the test room into space and changes two of its space turfs into another space type
/// (a change into the same type is a no-op outside the map loader):
/// the inner one, with only space around, stays dark, and an edge one next to the room's floor stays lit.
/datum/unit_test/room_test/space_to_space_starlight
	/// The part of the room turned into space for the test
	var/list/pocket_turfs
	/// The type of every pocket turf before the test, in the order of pocket_turfs
	var/list/original_types

/datum/unit_test/room_test/space_to_space_starlight/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	TEST_ASSERT(run_loc_floor_top_right.x >= bottom_left.x + 2 && run_loc_floor_top_right.y >= bottom_left.y + 2, "the test room is too small for a 3x3 pocket")

	pocket_turfs = block(bottom_left.x, bottom_left.y, bottom_left.z, bottom_left.x + 2, bottom_left.y + 2, bottom_left.z)
	original_types = list()
	for(var/turf/pocket_turf as anything in pocket_turfs)
		original_types += pocket_turf.type
	for(var/turf/pocket_turf as anything in pocket_turfs)
		pocket_turf.ChangeTurf(/turf/space)

	var/turf/space/inner = locate(bottom_left.x + 1, bottom_left.y + 1, bottom_left.z)
	var/turf/space/edge = locate(bottom_left.x + 1, bottom_left.y, bottom_left.z)
	var/inner_before = inner.light_on
	var/edge_before = edge.light_on

	inner.ChangeTurf(/turf/space/black)
	edge.ChangeTurf(/turf/space/black)
	inner = locate(bottom_left.x + 1, bottom_left.y + 1, bottom_left.z)
	edge = locate(bottom_left.x + 1, bottom_left.y, bottom_left.z)
	var/inner_after = inner.light_on
	var/inner_listed = (inner in GLOB.starlight)
	var/edge_after = edge.light_on
	var/edge_listed = (edge in GLOB.starlight)

	for(var/i in 1 to length(pocket_turfs))
		var/turf/pocket_turf = pocket_turfs[i]
		pocket_turf.ChangeTurf(original_types[i])

	TEST_ASSERT(!inner_before, "the inner space turf is lit before the change, with only space around it")
	TEST_ASSERT(edge_before, "the edge space turf is dark before the change, next to the room's floor")
	TEST_ASSERT(!inner_after, "space changed into space lit up the dark inner turf")
	TEST_ASSERT(!inner_listed, "the dark inner turf is in GLOB.starlight after the change")
	TEST_ASSERT(edge_after, "space changed into space lost the starlight of the edge turf")
	TEST_ASSERT(edge_listed, "the lit edge turf is not in GLOB.starlight after the change")

/datum/unit_test/room_test/space_to_space_starlight/Destroy()
	pocket_turfs = null
	original_types = null
	return ..()
