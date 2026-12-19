/datum/unit_test/pushups
	abstract_type = /datum/unit_test/pushups

/// Fails the test if two numbers differ by more than a small tolerance.
/datum/unit_test/pushups/proc/assert_close(actual, expected, context)
	TEST_ASSERT(abs(actual - expected) <= 0.001, "[context]: expected [expected], got [actual]")

/// Returns the human's muscles component after asserting it exists.
/datum/unit_test/pushups/proc/get_muscles(mob/living/carbon/human/human)
	var/datum/component/muscles/muscles = human.GetComponent(/datum/component/muscles)
	TEST_ASSERT_NOTNULL(muscles, "Human has no muscles component")
	return muscles

/// Sets the human's real and usable strength level and checks the resulting number.
/datum/unit_test/pushups/proc/set_strength_level(mob/living/carbon/human/human, datum/strength_level/level, expected_level)
	var/datum/component/muscles/muscles = get_muscles(human)
	muscles.real_strength_level = level
	muscles.usable_strength_level = level
	TEST_ASSERT_EQUAL(human.get_strength_level_number(), expected_level, "Strength level is not [expected_level] after setup")

/// Allocates a human and puts them on the floor for pushups.
/datum/unit_test/pushups/proc/allocate_lying_human()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.set_body_position(LYING_DOWN)
	return human

/// A human whose pushup sets take one decisecond, so the pushup cycle can run in a unit test.
/mob/living/carbon/human/pushups_test

/// Overrides the pushup duration to one decisecond so tests run quickly.
/mob/living/carbon/human/pushups_test/get_pushup_duration(pushup_type, strength_level = null)
	return 1

/// Checks the pushup duration, stamina, strength and nutrition tables for strength levels 1 to 5.
/datum/unit_test/pushups/formulas/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/list/levels = list(STRENGTH_LEVEL_WEAK, STRENGTH_LEVEL_NORMAL, STRENGTH_LEVEL_STRONG, STRENGTH_LEVEL_IDEAL, STRENGTH_LEVEL_SUPERHUMAN)
	var/list/hands_durations = list(38, 35, 33, 30, 28)
	var/list/knees_durations = list(39, 38, 37, 36, 35)
	var/list/hands_stamina = list(14, 12.5, 11, 9.5, 8)
	var/list/knees_stamina = list(8.5, 7, 5.5, 4, 2.5)
	var/list/hands_gain = list(0.67, 0.34, 0.01, 0, 0)
	var/list/knees_gain = list(0.25, 0, 0, 0, 0)
	var/list/hands_nutrition = list(16.75, 10, 10, 10, 10)
	var/list/knees_nutrition = list(10, 10, 10, 10, 10)

	set_strength_level(human, STRENGTH_LEVEL_WEAK, 1)
	TEST_ASSERT_EQUAL(human.get_pushup_duration(PUSHUP_TYPE_HANDS), hands_durations[1], "Default strength level duration is wrong")
	assert_close(human.get_pushup_stamina_cost(PUSHUP_TYPE_HANDS), hands_stamina[1], "Default strength level stamina cost is wrong")
	assert_close(human.get_pushup_strength_gain(PUSHUP_TYPE_HANDS), hands_gain[1], "Default strength level strength gain is wrong")
	assert_close(human.get_pushup_nutrition_cost(PUSHUP_TYPE_HANDS), hands_nutrition[1], "Default strength level nutrition cost is wrong")

	for(var/index in 1 to length(levels))
		set_strength_level(human, levels[index], index)
		TEST_ASSERT_EQUAL(human.get_pushup_duration(PUSHUP_TYPE_HANDS, index), hands_durations[index], "Wrong hands pushup duration at strength [index]")
		TEST_ASSERT_EQUAL(human.get_pushup_duration(PUSHUP_TYPE_KNEES, index), knees_durations[index], "Wrong knee pushup duration at strength [index]")
		assert_close(human.get_pushup_stamina_cost(PUSHUP_TYPE_HANDS, index), hands_stamina[index], "Hands pushup stamina cost at strength [index]")
		assert_close(human.get_pushup_stamina_cost(PUSHUP_TYPE_KNEES, index), knees_stamina[index], "Knee pushup stamina cost at strength [index]")
		assert_close(human.get_pushup_strength_gain(PUSHUP_TYPE_HANDS, index), hands_gain[index], "Hands pushup strength gain at strength [index]")
		assert_close(human.get_pushup_strength_gain(PUSHUP_TYPE_KNEES, index), knees_gain[index], "Knee pushup strength gain at strength [index]")
		assert_close(human.get_pushup_nutrition_cost(PUSHUP_TYPE_HANDS, index), hands_nutrition[index], "Hands pushup nutrition cost at strength [index]")
		assert_close(human.get_pushup_nutrition_cost(PUSHUP_TYPE_KNEES, index), knees_nutrition[index], "Knee pushup nutrition cost at strength [index]")

/// Checks the conditions that allow starting and continuing pushups.
/datum/unit_test/pushups/requirements/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A standing human can do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A standing human can do knee pushups")

	human.set_body_position(LYING_DOWN)
	TEST_ASSERT(human.can_do_pushups(PUSHUP_TYPE_HANDS), "A lying human cannot do hand pushups")
	TEST_ASSERT(human.can_do_pushups(PUSHUP_TYPE_KNEES), "A lying human cannot do knee pushups")

	human.set_body_position(STANDING_UP)
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human who stood up can still do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A human who stood up can still do knee pushups")

	human = allocate_lying_human()
	var/obj/item/organ/external/left_arm = human.bodyparts_by_name[BODY_ZONE_L_ARM]
	left_arm.status |= ORGAN_BROKEN
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human with a broken arm can do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A human with a broken arm can do knee pushups")

	human = allocate_lying_human()
	human.bodyparts_by_name[BODY_ZONE_L_ARM] = null
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human without an arm can do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A human without an arm can do knee pushups")

	human = allocate_lying_human()
	var/obj/item/organ/external/left_leg = human.bodyparts_by_name[BODY_ZONE_L_LEG]
	left_leg.status |= ORGAN_BROKEN
	TEST_ASSERT(human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human with a broken leg cannot do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A human with a broken leg can do knee pushups")

	human = allocate_lying_human()
	human.bodyparts_by_name[BODY_ZONE_L_LEG] = null
	TEST_ASSERT(human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human without a leg cannot do hand pushups")
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_KNEES), "A human without a leg can do knee pushups")

	human = allocate_lying_human()
	ADD_TRAIT(human, TRAIT_HANDS_BLOCKED, INNATE_TRAIT)
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human with blocked hands can do pushups")
	TEST_ASSERT_EQUAL(human.get_pushup_block_reason(PUSHUP_TYPE_HANDS), "Вы не можете использовать руки!", "Wrong hands blocked message")

	human = allocate_lying_human()
	ADD_TRAIT(human, TRAIT_INCAPACITATED, INNATE_TRAIT)
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "An incapacitated human can do pushups")
	TEST_ASSERT_EQUAL(human.get_pushup_block_reason(PUSHUP_TYPE_HANDS), "Вы не можете отжиматься в таком состоянии!", "Wrong incapacitated message")

	human = allocate_lying_human()
	var/datum/component/muscles/muscles = get_muscles(human)
	muscles.can_become_stronger = FALSE
	TEST_ASSERT(!human.can_do_pushups(PUSHUP_TYPE_HANDS), "A human who cannot become stronger can do pushups")
	TEST_ASSERT(!human.can_continue_pushups(PUSHUP_TYPE_HANDS), "A human who cannot become stronger can continue pushups")
	TEST_ASSERT_EQUAL(human.get_pushup_block_reason(PUSHUP_TYPE_HANDS), "Вы не можете стать сильнее!", "Wrong cannot become stronger message")

/// Checks the extended exercise signal costs, its rejection rules and the legacy call.
/datum/unit_test/pushups/exercise_signal/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/component/muscles/muscles = get_muscles(human)
	human.set_nutrition(NUTRITION_LEVEL_FED)
	var/result = SEND_SIGNAL(human, COMSIG_MOB_EXERCISED, 0.5, 10, 10)
	TEST_ASSERT(result, "The extended exercise signal was rejected")
	assert_close(human.getStaminaLoss(), 10, "Stamina loss after the extended exercise signal")
	assert_close(human.nutrition, NUTRITION_LEVEL_FED - 10, "Nutrition after the extended exercise signal")
	assert_close(muscles.strength_points, 0.5, "Strength points after the extended exercise signal")

	human = allocate(/mob/living/carbon/human)
	muscles = get_muscles(human)
	human.set_nutrition(NUTRITION_LEVEL_FED)
	result = SEND_SIGNAL(human, COMSIG_MOB_EXERCISED, 0, 10, 10)
	TEST_ASSERT(result, "The zero-gain exercise signal was rejected")
	assert_close(human.getStaminaLoss(), 10, "Stamina loss after a zero-gain exercise")
	assert_close(human.nutrition, NUTRITION_LEVEL_FED - 10, "Nutrition after a zero-gain exercise")
	assert_close(muscles.strength_points, 0, "Strength points after a zero-gain exercise")

	human = allocate(/mob/living/carbon/human)
	muscles = get_muscles(human)
	human.set_nutrition(NUTRITION_LEVEL_FED)
	human.setStaminaLoss(MAX_STAMINA_LOSS - 1)
	result = SEND_SIGNAL(human, COMSIG_MOB_EXERCISED, 0, 10, 10)
	TEST_ASSERT(!result, "The exercise signal was accepted when the human was too tired")
	assert_close(human.getStaminaLoss(), MAX_STAMINA_LOSS - 1, "Stamina changed after a rejected exercise")
	assert_close(human.nutrition, NUTRITION_LEVEL_FED, "Nutrition changed after a rejected exercise")
	assert_close(muscles.strength_points, 0, "Strength points changed after a rejected exercise")

	human = allocate(/mob/living/carbon/human)
	muscles = get_muscles(human)
	human.set_nutrition(NUTRITION_LEVEL_STARVING - 1)
	result = SEND_SIGNAL(human, COMSIG_MOB_EXERCISED, 0, 10, 10)
	TEST_ASSERT(!result, "The exercise signal was accepted when the human was starving")
	assert_close(human.getStaminaLoss(), 0, "Stamina changed after a starving exercise")
	assert_close(human.nutrition, NUTRITION_LEVEL_STARVING - 1, "Nutrition changed after a starving exercise")
	assert_close(muscles.strength_points, 0, "Strength points changed after a starving exercise")

	human = allocate(/mob/living/carbon/human)
	muscles = get_muscles(human)
	human.set_nutrition(NUTRITION_LEVEL_FED)
	result = SEND_SIGNAL(human, COMSIG_MOB_EXERCISED, 0.1)
	TEST_ASSERT(result, "The legacy exercise signal was rejected")
	assert_close(human.getStaminaLoss(), 2.5, "Stamina loss after the legacy exercise signal")
	assert_close(human.nutrition, NUTRITION_LEVEL_FED - 2.5, "Nutrition after the legacy exercise signal")
	assert_close(muscles.strength_points, 0.1, "Strength points after the legacy exercise signal")

/// Checks that the pushup animation only starts for grounded mobs and restores pixel_z when stopped.
/datum/unit_test/pushups/animation/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/expected_pixel_z = human.base_pixel_z + human.has_offset(pixel = PIXEL_Z_OFFSET)
	human.play_pushup_animation(30)
	TEST_ASSERT(human.pushup_animation_active, "The pushup animation did not start")
	human.stop_pushup_animation()
	TEST_ASSERT(!human.pushup_animation_active, "The pushup animation did not stop")
	assert_close(human.pixel_z, expected_pixel_z, "pixel_z after stopping the pushup animation")

	for(var/movement_flag in list(FLOATING, FLYING))
		human = allocate(/mob/living/carbon/human)
		human.movement_type |= movement_flag
		human.pixel_z = 5
		human.play_pushup_animation(30)
		TEST_ASSERT(!human.pushup_animation_active, "The pushup animation started with movement flag [movement_flag]")
		human.stop_pushup_animation()
		TEST_ASSERT(!human.pushup_animation_active, "The pushup animation became active after stop with movement flag [movement_flag]")
		assert_close(human.pixel_z, 5, "Stopping without a started animation changed pixel_z with movement flag [movement_flag]")

/// Checks that the pushup loop spends resources, stops when tired, and does not start when strength is capped.
/datum/unit_test/pushups/cycle/Run()
	var/mob/living/carbon/human/pushups_test/fast_human = allocate(/mob/living/carbon/human/pushups_test)
	fast_human.set_body_position(LYING_DOWN)
	var/datum/component/muscles/muscles = get_muscles(fast_human)
	fast_human.set_nutrition(NUTRITION_LEVEL_FED)
	fast_human.setStaminaLoss(100)
	INVOKE_ASYNC(fast_human, TYPE_PROC_REF(/mob/living/carbon/human, start_pushups), PUSHUP_TYPE_HANDS)
	var/start_time = world.time
	while((DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS) || fast_human.pushup_animation_active) && world.time < start_time + 5 SECONDS)
		sleep(world.tick_lag)
	TEST_ASSERT(!DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS), "The pushup loop did not finish after running out of stamina")
	TEST_ASSERT(!fast_human.pushup_animation_active, "The pushup animation is still active after the loop finished")
	assert_close(fast_human.getStaminaLoss(), 112.5, "The pushup loop spent unexpected stamina")
	assert_close(fast_human.nutrition, NUTRITION_LEVEL_FED - 10, "The pushup loop spent unexpected nutrition")
	assert_close(muscles.strength_points, 0.34, "The pushup loop added unexpected strength points")
	TEST_ASSERT(fast_human.has_status_effect(STATUS_EFFECT_EXERCISED), "The pushup loop did not apply the exercised status effect")

	fast_human = allocate(/mob/living/carbon/human/pushups_test)
	fast_human.set_body_position(LYING_DOWN)
	muscles = get_muscles(fast_human)
	muscles.can_become_stronger = FALSE
	fast_human.set_nutrition(NUTRITION_LEVEL_FED)
	INVOKE_ASYNC(fast_human, TYPE_PROC_REF(/mob/living/carbon/human, start_pushups), PUSHUP_TYPE_HANDS)
	sleep(world.tick_lag)
	TEST_ASSERT(!DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS), "A human who cannot become stronger started pushups")
	TEST_ASSERT(!fast_human.pushup_animation_active, "A human who cannot become stronger started the pushup animation")
	assert_close(fast_human.getStaminaLoss(), 0, "A human who cannot become stronger spent stamina")
	assert_close(fast_human.nutrition, NUTRITION_LEVEL_FED, "A human who cannot become stronger spent nutrition")
	assert_close(muscles.strength_points, 0, "A human who cannot become stronger gained strength points")

	fast_human = allocate(/mob/living/carbon/human/pushups_test)
	fast_human.set_body_position(LYING_DOWN)
	fast_human.set_nutrition(NUTRITION_LEVEL_FED)
	INVOKE_ASYNC(fast_human, TYPE_PROC_REF(/mob/living/carbon/human, start_pushups), PUSHUP_TYPE_HANDS)
	sleep(world.tick_lag)
	TEST_ASSERT(DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS), "The pushup loop did not start a set")
	fast_human.set_body_position(STANDING_UP)
	start_time = world.time
	while((DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS) || fast_human.pushup_animation_active) && world.time < start_time + 1 SECONDS)
		sleep(world.tick_lag)
	TEST_ASSERT(!DOING_INTERACTION(fast_human, DOAFTER_SOURCE_PUSHUPS), "Standing up did not cancel the pushup set")
	TEST_ASSERT(!fast_human.pushup_animation_active, "Standing up did not stop the pushup animation")

/// Checks that both pushup emotes are registered with their expected names.
/datum/unit_test/pushups/emotes/Run()
	TEST_ASSERT(GLOB.emote_list["pushups"], "GLOB.emote_list has no pushups emote")
	TEST_ASSERT(GLOB.emote_list["knee_pushups"], "GLOB.emote_list has no knee_pushups emote")

	var/datum/emote/living/carbon/human/pushups/pushups_emote = GLOB.emote_list["pushups"][1]
	var/datum/emote/living/carbon/human/pushups/knees/knee_emote = GLOB.emote_list["knee_pushups"][1]
	TEST_ASSERT(istype(pushups_emote, /datum/emote/living/carbon/human/pushups), "The pushups emote has the wrong type")
	TEST_ASSERT(istype(knee_emote, /datum/emote/living/carbon/human/pushups/knees), "The knee_pushups emote has the wrong type")
	TEST_ASSERT_EQUAL(pushups_emote.name, "Отжиматься на руках", "Wrong pushups emote name")
	TEST_ASSERT_EQUAL(knee_emote.name, "Отжиматься с опорой на колени", "Wrong knee_pushups emote name")
	TEST_ASSERT_EQUAL(pushups_emote.pushup_type, PUSHUP_TYPE_HANDS, "Wrong pushups emote type")
	TEST_ASSERT_EQUAL(knee_emote.pushup_type, PUSHUP_TYPE_KNEES, "Wrong knee_pushups emote type")
