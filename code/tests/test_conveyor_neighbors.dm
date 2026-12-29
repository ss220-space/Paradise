/// A conveyor whose neighbor has not run Initialize() yet skips it, and the neighbor links both belts later.
/datum/unit_test/room_test/conveyor_neighbors/Run()
	var/obj/machinery/conveyor/first = allocate(/obj/machinery/conveyor)
	var/obj/machinery/conveyor/second = allocate(/obj/machinery/conveyor, get_step(first, EAST))

	first.neighbors = list()
	second.neighbors = null
	first.build_neighbors()
	TEST_ASSERT_EQUAL(length(first.neighbors), 0, "The conveyor linked a neighbor that is not initialized")

	second.neighbors = list()
	second.build_neighbors()
	TEST_ASSERT(first.neighbors["[EAST]"], "The first conveyor has no link to the second one")
	TEST_ASSERT(second.neighbors["[WEST]"], "The second conveyor has no link to the first one")
