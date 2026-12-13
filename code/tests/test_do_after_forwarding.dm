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

/// Sets up a mech with the test drill and a pilot, then drills `target` once.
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

/// Checks that the exosuit drill keeps drilling a live mob whose health it can't change, since a pass can still take a limb off an armoured one.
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

/// Checks that the exosuit drill keeps drilling a raised turret, which takes damage to its own health rather than its integrity.
/datum/unit_test/room_test/drill_turret_continues

/datum/unit_test/room_test/drill_turret_continues/Run()
	var/obj/machinery/porta_turret/target = allocate(/obj/machinery/porta_turret)
	target.raised = TRUE
	var/health_before = target.health
	TEST_ASSERT_EQUAL(drill_target_once(target), DRILL_TEST_PASS_CAP + 1, "The drill stopped drilling a turret it damaged")
	TEST_ASSERT(target.health < health_before, "The drill did not damage the turret")

#undef DRILL_TEST_PASS_CAP
