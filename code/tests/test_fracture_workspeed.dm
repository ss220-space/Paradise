/datum/unit_test/room_test/fracture_workspeed_by_hand/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/left_tool = allocate(/obj/item/screwdriver)
	var/obj/item/right_tool = allocate(/obj/item/screwdriver)
	var/obj/item/organ/external/left_arm = user.get_organ(BODY_ZONE_L_ARM)
	TEST_ASSERT_NOTNULL(left_arm, "The test human has no left arm")
	TEST_ASSERT(user.put_in_l_hand(left_tool), "Could not equip the left-hand tool")
	TEST_ASSERT(user.put_in_r_hand(right_tool), "Could not equip the right-hand tool")
	user.activate_hand(ACTIVE_HAND_RIGHT)
	TEST_ASSERT(user.get_active_hand() == right_tool, "Could not select the right-hand tool")

	var/list/categories = list(DA_CAT_TOOL, DA_CAT_SURGERY)
	var/list/healthy_speeds = list()
	for(var/category in categories)
		healthy_speeds["[category]"] = user.get_actionspeed_by_category(category)

	var/bones_can_break = CONFIG_GET(flag/bones_can_break)
	CONFIG_SET(flag/bones_can_break, TRUE)
	var/did_fracture = left_arm.fracture(TRUE, FRACTURE_TYPE_CLOSED)
	CONFIG_SET(flag/bones_can_break, bones_can_break)
	TEST_ASSERT(did_fracture, "Could not fracture the left arm")
	user.remove_status_effect(/datum/status_effect/ignore_fracture)
	TEST_ASSERT_NOT(HAS_TRAIT(user, TRAIT_IGNORE_FRACTURE), "Temporary fracture immunity remained")
	var/slowdown = left_arm.fracture.workspeed_mod
	TEST_ASSERT(slowdown > 0, "The test fracture must have an action-speed penalty")

	for(var/category in categories)
		var/healthy_speed = healthy_speeds["[category]"]
		var/fractured_speed = healthy_speed + slowdown
		TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(category), healthy_speed, "The fracture slowed the active healthy hand in category [category]")
		TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(category, right_tool), healthy_speed, "The healthy tool hand was slowed in category [category]")
		TEST_ASSERT(abs(user.get_actionspeed_by_category(category, left_tool) - fractured_speed) < 0.0001, "The injured inactive tool hand did not slow the action in category [category]")

	TEST_ASSERT(user.swap_hand(), "Could not select the injured hand")
	TEST_ASSERT(user.get_inactive_hand() == right_tool, "The healthy hand no longer holds the inactive tool")
	for(var/category in categories)
		var/healthy_speed = healthy_speeds["[category]"]
		var/fractured_speed = healthy_speed + slowdown
		TEST_ASSERT(abs(user.get_actionspeed_by_category(category) - fractured_speed) < 0.0001, "Selecting the injured hand did not apply the penalty in category [category]")
		TEST_ASSERT(abs(user.get_actionspeed_by_category(category, left_tool) - fractured_speed) < 0.0001, "The injured active tool hand did not slow the action in category [category]")
		TEST_ASSERT(abs(user.get_actionspeed_by_category(category, right_tool) - healthy_speed) < 0.0001, "The inactive healthy tool hand inherited the active hand's penalty in category [category]")
