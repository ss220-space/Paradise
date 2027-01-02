/// Drill passes after which the test drill stops on its own, so a missing progress check fails instead of hanging.
#define DRILL_TEST_PASS_CAP 3

/// Halves the user's tool action time when added with multiplicative_slowdown = -0.5; other categories keep theirs.
/datum/actionspeed_modifier/do_after_forwarding_test
	category = DA_CAT_TOOL
	variable = TRUE

/// A drill that skips its timers and checks, counts its passes and stops after too many.
/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test
	// No limbs torn off, so a drilled human leaves nothing behind in the test room.
	drill_level = 0
	/// Passes the drill loop has started.
	var/passes = 0

/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test/action_checks(atom/target)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test/do_after_cooldown(atom/target)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test/do_after_mecha(atom/target, delay)
	passes++
	return passes <= DRILL_TEST_PASS_CAP

/// Checks that a tool `do_after` takes the user's tool action time and a default one does not.
/datum/unit_test/room_test/do_after_uses_category

/datum/unit_test/room_test/do_after_uses_category/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	user.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/do_after_forwarding_test, multiplicative_slowdown = -0.5)

	var/start = world.time
	TEST_ASSERT(do_after(user, 1 SECONDS, user, category = DA_CAT_TOOL), "The tool do_after failed")
	var/tool_time = world.time - start
	start = world.time
	TEST_ASSERT(do_after(user, 1 SECONDS, user), "The default do_after failed")
	var/default_time = world.time - start

	TEST_ASSERT(tool_time < 1 SECONDS, "A tool do_after took [tool_time] ds with the tool time halved")
	TEST_ASSERT(default_time >= 1 SECONDS, "A default do_after took [default_time] ds, less than asked")

/// Checks that a repeated `do_after` with `cancel_on_max` cancels the running one.
/datum/unit_test/room_test/do_after_cancel_on_max
	/// What the first, running do_after returned; null while it runs.
	var/first_result
	/// Whether the first do_after has returned.
	var/first_done = FALSE

/// Runs the first do_after and records how it ended.
/datum/unit_test/room_test/do_after_cancel_on_max/proc/run_first(mob/user, atom/target)
	first_result = do_after(user, 2 SECONDS, target, max_interact_count = 1, cancel_on_max = TRUE)
	first_done = TRUE

/datum/unit_test/room_test/do_after_cancel_on_max/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/paper/target = allocate(/obj/item/paper)
	var/start = world.time
	INVOKE_ASYNC(src, PROC_REF(run_first), user, target)
	TEST_ASSERT_NOT(first_done, "The first do_after returned before it waited")
	TEST_ASSERT(DOING_INTERACTION(user, DO_AFTER_CANCEL_KEY(target, 1)), "The running do_after does not count under DO_AFTER_CANCEL_KEY()")

	var/second_result = do_after(user, 2 SECONDS, target, max_interact_count = 1, cancel_on_max = TRUE)
	while(!first_done && world.time < start + 3 SECONDS)
		sleep(world.tick_lag)

	TEST_ASSERT_NOT(second_result, "The repeated do_after succeeded past its interaction limit")
	TEST_ASSERT(first_done, "The first do_after did not return")
	TEST_ASSERT_NOT(first_result, "The running do_after was not cancelled by the repeated one")
	TEST_ASSERT(world.time - start < 2 SECONDS, "The running do_after ran its full time instead of being cancelled")
	TEST_ASSERT_EQUAL(LAZYLEN(user.do_afters), 0, "A cancelled do_after left its interaction count behind")

/// Checks that a repeated `do_after` without `cancel_on_max` fails and leaves the running one alone.
/datum/unit_test/room_test/do_after_repeat_keeps_running
	/// What the first, running do_after returned; null while it runs.
	var/first_result
	/// Whether the first do_after has returned.
	var/first_done = FALSE

/// Runs the first do_after and records how it ended.
/datum/unit_test/room_test/do_after_repeat_keeps_running/proc/run_first(mob/user, atom/target)
	first_result = do_after(user, 1 SECONDS, target, max_interact_count = 1)
	first_done = TRUE

/datum/unit_test/room_test/do_after_repeat_keeps_running/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/paper/target = allocate(/obj/item/paper)
	var/start = world.time
	INVOKE_ASYNC(src, PROC_REF(run_first), user, target)

	var/second_result = do_after(user, 1 SECONDS, target, max_interact_count = 1)
	while(!first_done && world.time < start + 3 SECONDS)
		sleep(world.tick_lag)

	TEST_ASSERT_NOT(second_result, "The repeated do_after succeeded past its interaction limit")
	TEST_ASSERT(first_done, "The first do_after did not return")
	TEST_ASSERT(first_result, "A repeated do_after without cancel_on_max cancelled the running one")
	TEST_ASSERT_EQUAL(LAZYLEN(user.do_afters), 0, "A finished do_after left its interaction count behind")

/// A human that records the messages about itself, so a test can read them without a client.
/mob/living/carbon/human/do_after_forwarding_resister
	/// Every `self_message` passed to this mob's `visible_message()`.
	var/list/self_messages = list()

/mob/living/carbon/human/do_after_forwarding_resister/visible_message(message, self_message, blind_message, list/ignored_mobs, chat_message_type, vision_distance = DEFAULT_MESSAGE_RANGE, visible_message_flags = NONE)
	self_messages += self_message
	return ..()

/// Checks that a second attempt to unbuckle while restrained tells the mob it stopped trying.
/datum/unit_test/room_test/resist_buckle_repeat_says_stopped
	/// Whether the first attempt has returned.
	var/first_done = FALSE

/// Runs the first attempt to unbuckle and records that it returned.
/datum/unit_test/room_test/resist_buckle_repeat_says_stopped/proc/run_first(mob/living/carbon/resister)
	resister.resist_buckle()
	first_done = TRUE

/datum/unit_test/room_test/resist_buckle_repeat_says_stopped/Run()
	var/mob/living/carbon/human/do_after_forwarding_resister/resister = allocate(/mob/living/carbon/human/do_after_forwarding_resister)
	var/obj/structure/chair/chair = allocate(/obj/structure/chair)
	TEST_ASSERT(chair.buckle_mob(resister, force = TRUE), "The chair did not buckle the resister")
	ADD_TRAIT(resister, TRAIT_RESTRAINED, INNATE_TRAIT)
	var/start = world.time
	INVOKE_ASYNC(src, PROC_REF(run_first), resister)
	TEST_ASSERT(DOING_INTERACTION(resister, DO_AFTER_CANCEL_KEY(resister, 1)), "The first attempt to unbuckle is not running")
	resister.resist_buckle()
	while(!first_done && world.time < start + 1 SECONDS)
		sleep(world.tick_lag)

	TEST_ASSERT(first_done, "The repeated attempt did not cancel the first one")
	TEST_ASSERT_EQUAL(length(resister.self_messages), 2, "Expected one message per attempt, got [length(resister.self_messages)]")
	TEST_ASSERT(findtext(resister.self_messages[1], "Вы пытаетесь себя отстегнуть"), "The first attempt said: [resister.self_messages[1]]")
	TEST_ASSERT(findtext(resister.self_messages[2], "Вы перестали пытаться отстегнуться"), "The repeated attempt said: [resister.self_messages[2]]")

/// Checks that a second attempt to break restraints tells the mob it stopped trying.
/datum/unit_test/room_test/cuff_resist_repeat_says_stopped
	/// Whether the first attempt has returned.
	var/first_done = FALSE

/// Runs the first attempt to break `cuffs` and records that it returned.
/datum/unit_test/room_test/cuff_resist_repeat_says_stopped/proc/run_first(mob/living/carbon/resister, obj/item/cuffs)
	resister.cuff_resist(cuffs, cuff_break = TRUE)
	first_done = TRUE

/datum/unit_test/room_test/cuff_resist_repeat_says_stopped/Run()
	var/mob/living/carbon/human/do_after_forwarding_resister/resister = allocate(/mob/living/carbon/human/do_after_forwarding_resister)
	var/obj/item/restraints/handcuffs/cuffs = allocate(/obj/item/restraints/handcuffs)
	var/start = world.time
	INVOKE_ASYNC(src, PROC_REF(run_first), resister, cuffs)
	TEST_ASSERT(DOING_INTERACTION(resister, DO_AFTER_CANCEL_KEY(resister, 1)), "The first attempt to break the cuffs is not running")
	resister.cuff_resist(cuffs, cuff_break = TRUE)
	while(!first_done && world.time < start + 1 SECONDS)
		sleep(world.tick_lag)

	TEST_ASSERT(first_done, "The repeated attempt did not cancel the first one")
	TEST_ASSERT_EQUAL(length(resister.self_messages), 2, "Expected one message per attempt, got [length(resister.self_messages)]")
	TEST_ASSERT(findtext(resister.self_messages[1], "Вы пытаетесь сломать"), "The first attempt said: [resister.self_messages[1]]")
	TEST_ASSERT(findtext(resister.self_messages[2], "Вы перестали пытаться сломать"), "The repeated attempt said: [resister.self_messages[2]]")

/// Sets up a mech with the test drill and a pilot, runs one drill action on `target` and returns how many passes its loop started.
/datum/unit_test/room_test/proc/drill_target_once(atom/target)
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill/do_after_forwarding_test)
	mech.occupant = pilot
	drill.attach(mech, MECH_HAND_LEFT)
	drill.action(target)
	mech.occupant = null
	return drill.passes

/// Checks that the exosuit drill stops on an object its passes can't damage.
/datum/unit_test/room_test/drill_without_progress_ends

/datum/unit_test/room_test/drill_without_progress_ends/Run()
	var/obj/item/paper/target = allocate(/obj/item/paper)
	target.resistance_flags |= INDESTRUCTIBLE
	TEST_ASSERT_EQUAL(drill_target_once(target), 1, "The drill kept drilling an object it could not damage")

/// Checks that the exosuit drill stops once a pass destroys its target.
/datum/unit_test/room_test/drill_destroyed_target_ends

/datum/unit_test/room_test/drill_destroyed_target_ends/Run()
	var/obj/item/paper/target = allocate(/obj/item/paper)
	target.obj_integrity = 1
	var/passes = drill_target_once(target)
	TEST_ASSERT(QDELETED(target), "The drill pass did not destroy the object")
	TEST_ASSERT_EQUAL(passes, 1, "The drill kept drilling an object it had destroyed")

/// Checks that the exosuit drill stops on a dead mob whose damage is already at its cap.
/datum/unit_test/room_test/drill_dead_mob_without_progress_ends

/datum/unit_test/room_test/drill_dead_mob_without_progress_ends/Run()
	var/mob/living/simple_animal/cow/target = allocate(/mob/living/simple_animal/cow)
	target.adjustBruteLoss(target.maxHealth)
	TEST_ASSERT_EQUAL(target.stat, DEAD, "The test cow did not die")
	TEST_ASSERT_EQUAL(drill_target_once(target), 1, "The drill kept drilling a dead mob it could not damage further")

/// Checks that the exosuit drill keeps drilling an object it damages.
/datum/unit_test/room_test/drill_with_progress_continues

/datum/unit_test/room_test/drill_with_progress_continues/Run()
	var/obj/item/paper/target = allocate(/obj/item/paper)
	target.max_integrity = 500
	target.obj_integrity = 500
	TEST_ASSERT_EQUAL(drill_target_once(target), DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling an object it damaged")

/// Checks that the exosuit drill keeps drilling a live mob it damages.
/datum/unit_test/room_test/drill_living_with_progress_continues

/datum/unit_test/room_test/drill_living_with_progress_continues/Run()
	var/mob/living/simple_animal/cow/target = allocate(/mob/living/simple_animal/cow)
	TEST_ASSERT_EQUAL(drill_target_once(target), DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling a live mob it damaged")

/// Checks that the exosuit drill keeps drilling a live mob whose health it can't change: only a dead mob ends the drill early.
/datum/unit_test/room_test/drill_live_mob_without_health_change_continues

/datum/unit_test/room_test/drill_live_mob_without_health_change_continues/Run()
	var/mob/living/simple_animal/cow/target = allocate(/mob/living/simple_animal/cow)
	ADD_TRAIT(target, TRAIT_GODMODE, INNATE_TRAIT)
	TEST_ASSERT_EQUAL(drill_target_once(target), DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling a live mob whose health did not change")

/// A human whose armour blocks every hit, so the drill can't change its health.
/mob/living/carbon/human/do_after_forwarding_armoured

/mob/living/carbon/human/do_after_forwarding_armoured/run_armor_check(def_zone, attack_flag = MELEE, absorb_text, soften_text, armour_penetration, penetrated_text)
	return 100

/// Checks that the exosuit drill keeps drilling a dead human whose health it can't change, since a pass can still take a limb off.
/datum/unit_test/room_test/drill_dead_human_without_health_change_continues

/datum/unit_test/room_test/drill_dead_human_without_health_change_continues/Run()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human/do_after_forwarding_armoured)
	target.death()
	var/health_before = target.health
	var/passes = drill_target_once(target)
	TEST_ASSERT_EQUAL(target.stat, DEAD, "The drilled human is no longer dead")
	TEST_ASSERT_EQUAL(target.health, health_before, "The drill changed the health of a fully armoured human")
	TEST_ASSERT_EQUAL(passes, DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling a dead human whose health did not change")

/// A human the drill reads as dead and mangled, whose gib only counts and leaves the body in place, as a delayed deletion does.
/mob/living/carbon/human/do_after_forwarding_slow_gib
	/// Times gib() was called.
	var/gibs = 0

/mob/living/carbon/human/do_after_forwarding_slow_gib/getBruteLoss()
	return 200

/mob/living/carbon/human/do_after_forwarding_slow_gib/gib()
	gibs++
	return TRUE

/// Checks that the exosuit drill stops once a pass gibs its target, even while the body is still there.
/datum/unit_test/room_test/drill_gibbed_target_ends

/datum/unit_test/room_test/drill_gibbed_target_ends/Run()
	var/mob/living/carbon/human/do_after_forwarding_slow_gib/target = allocate(/mob/living/carbon/human/do_after_forwarding_slow_gib)
	target.death()
	var/passes = drill_target_once(target)
	TEST_ASSERT_EQUAL(target.gibs, 1, "The drill gibbed the same body [target.gibs] times")
	TEST_ASSERT_EQUAL(passes, 1, "The drill kept drilling a body it had gibbed")

/// Checks that the exosuit drill keeps drilling a raised turret, which takes damage to its own health rather than its integrity.
/datum/unit_test/room_test/drill_turret_continues

/datum/unit_test/room_test/drill_turret_continues/Run()
	var/obj/machinery/porta_turret/target = allocate(/obj/machinery/porta_turret)
	target.raised = TRUE
	var/health_before = target.health
	TEST_ASSERT_EQUAL(drill_target_once(target), DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling a turret it damaged")
	TEST_ASSERT(target.health < health_before, "The drill did not damage the turret")

#undef DRILL_TEST_PASS_CAP
