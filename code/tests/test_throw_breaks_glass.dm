/// A glass thrown at a wall right beside it shatters on the throw's first step, inside throw_at.
/// The icon update after that step must skip the deleted glass: its reagents are gone, and the runtime fails the run even if the assertion below holds.
/datum/unit_test/room_test/throw_breaks_glass

/datum/unit_test/room_test/throw_breaks_glass/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/wall_turf = get_step(start, EAST)
	allocate(/obj/structure/girder, wall_turf)
	var/obj/item/reagent_containers/cup/glass/drinkingglass/shotglass/glass = allocate(/obj/item/reagent_containers/cup/glass/drinkingglass/shotglass, start)
	glass.reagents.add_reagent(/datum/reagent/water, 5)

	glass.throw_at(get_step(wall_turf, EAST), 2, 1)

	TEST_ASSERT(QDELETED(glass), "the glass did not shatter on the girder beside it")
