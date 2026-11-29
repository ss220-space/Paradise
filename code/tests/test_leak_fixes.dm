/// Checks that a slime forgets a mob that is deleted while it is the slime's target, leader or friend.
/datum/unit_test/room_test/slime_forgets_deleted_mobs

/datum/unit_test/room_test/slime_forgets_deleted_mobs/Run()
	var/mob/living/simple_animal/slime/slime = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/target = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/leader = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/friend = allocate(/mob/living/simple_animal/slime)

	slime.set_target(target)
	slime.set_leader(leader)
	slime.add_friend(friend)
	TEST_ASSERT_EQUAL(slime.Target, target, "The slime did not take the target")
	TEST_ASSERT_EQUAL(slime.Leader, leader, "The slime did not take the leader")
	TEST_ASSERT(friend in slime.Friends, "The slime did not take the friend")

	qdel(target)
	qdel(leader)
	qdel(friend)

	if(slime.Target)
		TEST_FAIL("The slime kept its deleted target in Target")
	if(slime.Leader)
		TEST_FAIL("The slime kept its deleted leader in Leader")
	if(friend in slime.Friends)
		TEST_FAIL("The slime kept its deleted friend in Friends")

/// Checks that the vent clog event lets go of its vents once it is killed.
/datum/unit_test/room_test/vent_clog_kill_clears_vents

/datum/unit_test/room_test/vent_clog_kill_clears_vents/Run()
	var/obj/machinery/atmospherics/unary/vent_scrubber/vent = allocate(/obj/machinery/atmospherics/unary/vent_scrubber)
	var/datum/event/vent_clog/event = allocate(/datum/event/vent_clog, null, TRUE)
	event.vents += vent

	event.kill()

	TEST_ASSERT_EQUAL(length(event.vents), 0, "The vent clog event kept its vents after kill()")

/// Checks that a deleted stationary machinegun lets go of its gun, and a deleted folded one lets go of its structure.
/datum/unit_test/room_test/stationary_machinegun_clears_refs

/datum/unit_test/room_test/stationary_machinegun_clears_refs/Run()
	var/obj/structure/stationary_machinegun/planted = allocate(/obj/structure/stationary_machinegun)
	TEST_ASSERT_NOTNULL(planted.internal_gun, "The machinegun has no internal gun")
	// A buckled gunner is unbuckled during the delete, which still needs the gun.
	TEST_ASSERT(planted.buckle_mob(allocate(/mob/living/carbon/human), force = TRUE), "The machinegun did not buckle the gunner")
	qdel(planted)
	TEST_ASSERT_NULL(planted.internal_gun, "The deleted machinegun kept its internal gun")
	TEST_ASSERT_NULL(planted.item, "The deleted machinegun kept its item")

	// Folded: the structure sits inside its item, as after dragging it onto a user.
	var/obj/structure/stationary_machinegun/folded = allocate(/obj/structure/stationary_machinegun)
	var/obj/item/stationary_machinegun/item = folded.item
	item.forceMove(run_loc_floor_bottom_left)
	folded.forceMove(item)
	TEST_ASSERT_EQUAL(item.origin, folded, "The folded item does not point to its structure")
	qdel(item)
	TEST_ASSERT(QDELETED(folded), "Deleting the folded item did not delete the structure inside it")
	TEST_ASSERT_NULL(item.origin, "The deleted folded item kept its structure in origin")
