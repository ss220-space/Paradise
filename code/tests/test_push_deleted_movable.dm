/// A mob strong enough to crush must not push or crush an object that is already deleted.
/// Crushing the deleted chair runtimes in take_damage, which fails the run even if the assertion below holds.
/datum/unit_test/room_test/push_deleted_movable

/datum/unit_test/room_test/push_deleted_movable/Run()
	var/mob/living/simple_animal/hostile/asteroid/hivelordbrood/legion/pusher = allocate(/mob/living/simple_animal/hostile/asteroid/hivelordbrood/legion, run_loc_floor_bottom_left)
	pusher.mob_size = MOB_SIZE_LARGE
	pusher.move_force = MOVE_FORCE_OVERPOWERING
	var/obj/structure/chair/chair = allocate(/obj/structure/chair, get_step(run_loc_floor_bottom_left, EAST))
	qdel(chair)
	TEST_ASSERT(QDELETED(chair), "the chair was not deleted")

	pusher.PushAM(chair, pusher.move_force)

	TEST_ASSERT_NULL(pusher.now_pushing, "the pusher still holds the deleted chair in now_pushing")
