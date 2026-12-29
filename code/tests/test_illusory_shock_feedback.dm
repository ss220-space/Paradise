/mob/living/carbon/human/illusory_shock_test_subject
	/// Number of shock announcements sent through the public message path.
	var/public_shock_messages = 0
	/// Number of direct or public-fallback shock messages addressed to this mob.
	var/personal_shock_messages = 0
	/// Whether the last requested shock animation was limited to the affected client.
	var/client_only_shock_animation = FALSE

/mob/living/carbon/human/illusory_shock_test_subject/visible_message(message, self_message, blind_message, list/ignored_mobs, chat_message_type, vision_distance = DEFAULT_MESSAGE_RANGE, visible_message_flags = NONE)
	if(findtext(self_message, "электрический разряд"))
		public_shock_messages++
	return ..()

/mob/living/carbon/human/illusory_shock_test_subject/show_message(msg, type, alt_msg, alt_type, chat_message_type, avoid_highlighting = FALSE, confidential = FALSE)
	if(findtext(msg, "электрический разряд"))
		personal_shock_messages++
	return ..()

/mob/living/carbon/human/illusory_shock_test_subject/electrocution_animation(anim_duration, client_only = FALSE)
	client_only_shock_animation = !!client_only
	return ..()

/datum/unit_test/room_test/illusory_shock_feedback/Run()
	var/mob/living/carbon/human/illusory_shock_test_subject/fake_shock = allocate(/mob/living/carbon/human/illusory_shock_test_subject)
	var/mob/living/carbon/human/illusory_shock_test_subject/real_shock = allocate(/mob/living/carbon/human/illusory_shock_test_subject)
	var/atom/shock_source = run_loc_floor_bottom_left
	var/common_flags = SHOCK_NOSTUN|SHOCK_NOGLOVES
	var/fake_initial_burn = fake_shock.getFireLoss()
	var/real_initial_burn = real_shock.getFireLoss()

	TEST_ASSERT(fake_shock.electrocute_act(3, shock_source, flags = common_flags|SHOCK_ILLUSION, jitter_time = 0, stutter_time = 0), "The illusory shock was blocked")
	TEST_ASSERT_EQUAL(fake_shock.personal_shock_messages, 1, "The illusory shock did not warn its victim")
	TEST_ASSERT_EQUAL(fake_shock.public_shock_messages, 0, "The illusory shock warned nearby players")
	TEST_ASSERT(fake_shock.client_only_shock_animation, "The illusory shock did not request a private animation")
	TEST_ASSERT_NOT(findtext(overlays2text(fake_shock.overlays), "electrocuted_"), "The illusory shock drew a shared skeleton")
	TEST_ASSERT_EQUAL(fake_shock.getFireLoss(), fake_initial_burn, "The illusory shock caused a burn")

	TEST_ASSERT(real_shock.electrocute_act(3, shock_source, flags = common_flags, jitter_time = 0, stutter_time = 0), "The real shock was blocked")
	TEST_ASSERT_EQUAL(real_shock.public_shock_messages, 1, "The real shock did not warn nearby players")
	TEST_ASSERT_NOT(real_shock.client_only_shock_animation, "The real shock requested a private animation")
	TEST_ASSERT(findtext(overlays2text(real_shock.overlays), "electrocuted_"), "The real shock did not draw a shared skeleton")
	TEST_ASSERT(real_shock.getFireLoss() > real_initial_burn, "The real shock did not cause a burn")
