/// Checks that a ghost's step glides the whole tile within one tick, the pace at which a client may move a ghost.
/datum/unit_test/room_test/ghost_glides_whole_tile

/datum/unit_test/room_test/ghost_glides_whole_tile/Run()
	// A ghost made from a body, as on death; one made on a bare turf looks for a latejoin spawn the test map lacks.
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	var/turf/destination = get_step(ghost, EAST)

	ghost.Move(destination, EAST)
	var/turf/reached = ghost.loc
	var/glide_by_default = ghost.glide_size
	ghost.Move(get_step(ghost, WEST), WEST, DEFAULT_GLIDE_SIZE)
	var/glide_with_override = ghost.glide_size
	qdel(ghost)

	TEST_ASSERT_EQUAL(reached, destination, "The ghost did not step onto the next tile")
	TEST_ASSERT_EQUAL(glide_by_default, ICON_SIZE_ALL, "A ghost's step does not glide the whole tile in one tick")
	TEST_ASSERT_EQUAL(glide_with_override, DEFAULT_GLIDE_SIZE, "A ghost's step ignored the glide size it was given")
