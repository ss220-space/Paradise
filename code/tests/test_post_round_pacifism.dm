// Inert fuzes let the real hand-arming code run safely even when a regression allows an arm.
/obj/item/grenade/frag/post_round_pacifism_test/prime()
	return TRUE

/obj/item/grenade/frag/contact/post_round_pacifism_test/prime()
	return TRUE

/obj/item/grenade/syndieminibomb/post_round_pacifism_test/prime()
	return TRUE

/obj/item/grenade/confetti/post_round_pacifism_test/prime()
	return TRUE

/obj/item/grenade/chem_grenade/post_round_pacifism_test
	stage = GRENADE_READY

/obj/item/grenade/chem_grenade/post_round_pacifism_test/prime()
	return TRUE

/obj/item/grenade/iedcasing/post_round_pacifism_test/prime()
	return TRUE

/datum/unit_test/room_test/post_round_grenade_arming/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/list/grenade_types = list(
		/obj/item/grenade/frag/post_round_pacifism_test,
		/obj/item/grenade/frag/contact/post_round_pacifism_test,
		/obj/item/grenade/syndieminibomb/post_round_pacifism_test,
		/obj/item/grenade/confetti/post_round_pacifism_test,
		/obj/item/grenade/chem_grenade/post_round_pacifism_test,
		/obj/item/grenade/iedcasing/post_round_pacifism_test,
	)
	for(var/grenade_type in grenade_types)
		var/obj/item/grenade/ordinary_round = allocate(grenade_type)
		var/obj/item/grenade/pacifist_round = allocate(grenade_type)
		TEST_ASSERT(arm_during(ordinary_round, user, FALSE), "[grenade_type] did not arm in an ordinary round")
		TEST_ASSERT_NOT(arm_during(pacifist_round, user, TRUE), "[grenade_type] armed during post-round pacifism")

	var/obj/item/grenade/confetti/confetti = allocate(/obj/item/grenade/confetti/post_round_pacifism_test)
	TEST_ASSERT(arm_during(confetti, user, FALSE), "Confetti did not arm in an ordinary round")
	TEST_ASSERT_EQUAL(length(confetti._active_timers), 1, "Expected one fuse on the armed grenade")
	var/datum/timedevent/fuse = confetti._active_timers[1]

	TEST_ASSERT(arm_during(confetti, user, TRUE), "Post-round pacifism disarmed a grenade")
	TEST_ASSERT_EQUAL(length(confetti._active_timers), 1, "Using an armed grenade changed its number of fuses")
	TEST_ASSERT(confetti._active_timers[1] == fuse, "Using an armed grenade replaced its fuse")

/// Calls the hand-arming path and returns its active state after restoring the round flag.
/datum/unit_test/room_test/post_round_grenade_arming/proc/arm_during(obj/item/grenade/grenade, mob/living/user, post_round)
	var/previous_pacifism = GLOB.pacifism_after_gt
	GLOB.pacifism_after_gt = post_round
	grenade.attack_self(user)
	GLOB.pacifism_after_gt = previous_pacifism
	return grenade.active

/datum/unit_test/room_test/post_round_maul_effects/Run()
	var/obj/item/melee/changeling/fleshy_maul/maul = allocate(/obj/item/melee/changeling/fleshy_maul)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/unprotected_target = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/protected_target = allocate(/mob/living/carbon/human)
	user.zone_selected = BODY_ZONE_L_ARM
	var/obj/item/organ/external/unprotected_arm = unprotected_target.get_organ(BODY_ZONE_L_ARM)
	var/obj/item/organ/external/protected_arm = protected_target.get_organ(BODY_ZONE_L_ARM)
	TEST_ASSERT_NOTNULL(unprotected_arm, "The control human has no left arm")
	TEST_ASSERT_NOTNULL(protected_arm, "The protected human has no left arm")

	var/previous_pacifism = GLOB.pacifism_after_gt
	var/bones_can_break = CONFIG_GET(flag/bones_can_break)
	CONFIG_SET(flag/bones_can_break, TRUE)
	GLOB.pacifism_after_gt = TRUE
	maul.afterattack(protected_target, user, TRUE, null, ATTACK_CHAIN_PROCEED)
	GLOB.pacifism_after_gt = FALSE
	maul.afterattack(unprotected_target, user, TRUE, null, ATTACK_CHAIN_PROCEED)
	GLOB.pacifism_after_gt = previous_pacifism
	CONFIG_SET(flag/bones_can_break, bones_can_break)

	TEST_ASSERT_NOT(protected_arm.has_fracture(), "The maul fractured a human's arm during post-round pacifism")
	TEST_ASSERT_NOT(protected_target.IsKnockdown(), "The maul knocked a human down during post-round pacifism")
	TEST_ASSERT(unprotected_arm.has_fracture(), "The maul no longer fractures arms in an ordinary round")
	TEST_ASSERT(unprotected_target.IsKnockdown(), "The maul no longer knocks humans down in an ordinary round")
