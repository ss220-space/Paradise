/// An unsplinted arm or hand fracture slows only the active side.
/datum/unit_test/room_test/fracture_workspeed_active_hand

/datum/unit_test/room_test/fracture_workspeed_active_hand/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/organ/external/arm/left_arm = user.get_organ(BODY_ZONE_L_ARM)
	var/obj/item/organ/external/hand/right_hand = user.get_organ(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_NOTNULL(left_arm, "The test human has no left arm")
	TEST_ASSERT_NOTNULL(right_hand, "The test human has no right hand")
	user.activate_hand(ACTIVE_HAND_RIGHT)
	var/base_speed = user.get_actionspeed_by_category(DA_CAT_TOOL)

	TEST_ASSERT(left_arm.fracture(TRUE, FRACTURE_TYPE_CLOSED), "Could not fracture the left arm")
	TEST_ASSERT(user.remove_status_effect(/datum/status_effect/ignore_fracture), "Could not end the temporary fracture immunity")
	var/left_speed = base_speed + left_arm.fracture.workspeed_mod
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), base_speed, "A left arm fracture slowed the right hand")
	TEST_ASSERT(user.swap_hand(), "Could not select the left hand")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), left_speed, "The left arm fracture did not slow the left hand")
	TEST_ASSERT(user.swap_hand(), "Could not select the right hand again")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), base_speed, "Switching back retained the left fracture penalty")

	TEST_ASSERT(right_hand.fracture(TRUE, FRACTURE_TYPE_CRACK), "Could not fracture the right hand")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), base_speed, "The temporary fracture immunity was ignored")
	TEST_ASSERT(user.remove_status_effect(/datum/status_effect/ignore_fracture), "Could not end the temporary fracture immunity")
	var/right_speed = base_speed + right_hand.fracture.workspeed_mod
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), right_speed, "The left arm fracture changed the right hand's own penalty")
	user.activate_hand(ACTIVE_HAND_LEFT)
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), left_speed, "The right hand fracture changed the left arm's own penalty")
	user.activate_hand(ACTIVE_HAND_RIGHT)
	TEST_ASSERT(right_hand.apply_splint(), "Could not splint the right hand")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), base_speed, "A splinted fracture still slowed the right hand")
	TEST_ASSERT(right_hand.remove_splint(), "Could not remove the splint")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), right_speed, "Removing the splint did not restore the penalty")
	TEST_ASSERT(right_hand.mend_fracture(), "Could not mend the right hand fracture")
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_TOOL), base_speed, "A mended fracture still slowed the right hand")
