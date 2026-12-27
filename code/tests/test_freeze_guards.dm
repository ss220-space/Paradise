/// Passes after which a test target ends a loop that its progress check failed to end.
#define FREEZE_GUARD_TEST_PASS_CAP 3

/// Cancels the base action speed multiplier in every category when added with multiplicative_slowdown = -1.
/datum/actionspeed_modifier/freeze_guard_test
	variable = TRUE

/// A surgery step that never advances its surgery, so a test can time one step alone.
/datum/surgery_step/freeze_guard_test

/datum/surgery_step/freeze_guard_test/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return SURGERY_STEP_INCOMPLETE

/// A CPR patient that counts the passes done on it and leaves crit after too many, so a regression fails instead of hanging.
/mob/living/carbon/human/freeze_guard_test
	/// CPR passes done on this patient.
	var/cpr_passes = 0

/mob/living/carbon/human/freeze_guard_test/try_cpr_status_cure(heal_skill_level)
	. = ..()
	cpr_passes++
	if(cpr_passes >= FREEZE_GUARD_TEST_PASS_CAP)
		adjustBruteLoss(-getBruteLoss())

/// A spacepod that counts repair passes and reaches full integrity after too many, so a regression fails instead of hanging.
/obj/spacepod/template/one_engine/civilian/freeze_guard_test
	/// Repair passes done on this pod.
	var/repair_passes = 0

/obj/spacepod/template/one_engine/civilian/freeze_guard_test/repair_damage(repair_amount)
	repair_passes++
	if(repair_passes >= FREEZE_GUARD_TEST_PASS_CAP)
		obj_integrity = max_integrity

/// Checks that the cached actionspeed modifier shared by every mob refuses a var edit.
/datum/unit_test/actionspeed_cached_modifier_refuses_varedit

/datum/unit_test/actionspeed_cached_modifier_refuses_varedit/Run()
	var/datum/actionspeed_modifier/base/cached = get_cached_actionspeed_modifier(/datum/actionspeed_modifier/base)
	var/initial_value = cached.multiplicative_slowdown
	var/edited = cached.vv_edit_var(NAMEOF(cached, multiplicative_slowdown), 0)
	var/value_after = cached.multiplicative_slowdown
	cached.multiplicative_slowdown = initial_value
	TEST_ASSERT_NOT(edited, "A var edit of the shared base actionspeed modifier was accepted")
	TEST_ASSERT_EQUAL(value_after, initial_value, "A var edit changed the shared base actionspeed modifier")

/// Checks that `do_after` waits at least one tick when the user's action speed multiplier is 0.
/datum/unit_test/room_test/do_after_zero_multiplier_yields

/datum/unit_test/room_test/do_after_zero_multiplier_yields/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	user.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/freeze_guard_test, multiplicative_slowdown = -1)
	TEST_ASSERT_EQUAL(user.get_actionspeed_by_category(DA_CAT_ALL), 0, "The test modifier did not bring the multiplier to 0")
	var/start = world.time
	TEST_ASSERT(do_after(user, 1 SECONDS, user), "The do_after failed")
	TEST_ASSERT(world.time > start, "The do_after returned in the tick it started")

/// Checks that `use_tool` waits at least one tick for a tool with a speed of 0.
/datum/unit_test/room_test/use_tool_zero_toolspeed_yields

/datum/unit_test/room_test/use_tool_zero_toolspeed_yields/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/screwdriver/tool = allocate(/obj/item/screwdriver)
	var/obj/item/paper/target = allocate(/obj/item/paper)
	tool.toolspeed = 0
	var/start = world.time
	TEST_ASSERT(tool.use_tool(target, user, 1 SECONDS), "The use_tool failed")
	TEST_ASSERT(world.time > start, "The use_tool returned in the tick it started")

/// Checks that `use_tool` asked for no delay still finishes in the tick it started.
/datum/unit_test/room_test/use_tool_zero_delay_stays_instant

/datum/unit_test/room_test/use_tool_zero_delay_stays_instant/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/screwdriver/tool = allocate(/obj/item/screwdriver)
	var/obj/item/paper/target = allocate(/obj/item/paper)
	var/start = world.time
	TEST_ASSERT(tool.use_tool(target, user, 0), "The use_tool failed")
	TEST_ASSERT_EQUAL(world.time, start, "A use_tool with no delay waited")

/// Checks that a surgery step done with a tool of speed 0 waits at least one tick.
/datum/unit_test/room_test/surgery_step_zero_toolspeed_yields

/datum/unit_test/room_test/surgery_step_zero_toolspeed_yields/Run()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/scalpel/tool = allocate(/obj/item/scalpel)
	var/datum/surgery/surgery = allocate(/datum/surgery, patient, BODY_ZONE_CHEST)
	var/datum/surgery_step/freeze_guard_test/surgery_step = new
	tool.toolspeed = 0
	var/start = world.time
	surgery_step.initiate(surgeon, patient, BODY_ZONE_CHEST, tool, surgery)
	qdel(surgery_step)
	TEST_ASSERT(world.time > start, "The surgery step finished in the tick it started")

/// Checks that CPR by a mob with an action speed multiplier of 0 ends once a pass stops raising the target's health.
/datum/unit_test/room_test/cpr_without_progress_ends

/datum/unit_test/room_test/cpr_without_progress_ends/Run()
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/freeze_guard_test/patient = allocate(/mob/living/carbon/human/freeze_guard_test)
	medic.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/freeze_guard_test, multiplicative_slowdown = -1)
	// A critical patient takes oxygen damage on its Life ticks, which a CPR pass would then heal as progress.
	ADD_TRAIT(patient, TRAIT_NO_BREATH, INNATE_TRAIT)
	patient.adjustBruteLoss(150)
	TEST_ASSERT(patient.health <= HEALTH_THRESHOLD_CRIT && patient.stat != DEAD, "The patient is not in critical condition")

	medic.do_cpr(patient)
	TEST_ASSERT_EQUAL(patient.cpr_passes, 1, "CPR on a patient whose health did not rise did not stop after one pass")

/// Checks that CPR keeps going while each pass still raises the target's health.
/datum/unit_test/room_test/cpr_with_progress_continues

/datum/unit_test/room_test/cpr_with_progress_continues/Run()
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	medic.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/freeze_guard_test, multiplicative_slowdown = -1)
	patient.adjustBruteLoss(90)
	patient.adjustOxyLoss(40)
	TEST_ASSERT(patient.health <= HEALTH_THRESHOLD_CRIT && patient.stat != DEAD, "The patient is not in critical condition")

	medic.do_cpr(patient)
	// One pass heals 15 oxygen damage, so anything above 25 left means CPR stopped after the first pass.
	TEST_ASSERT(patient.getOxyLoss() < 25, "CPR stopped while it was still healing, with [patient.getOxyLoss()] oxygen damage left")

/// Checks that the spacepod repair loop ends after a pass that does not raise integrity.
/datum/unit_test/room_test/spacepod_repair_without_progress_ends

/datum/unit_test/room_test/spacepod_repair_without_progress_ends/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/spacepod/template/one_engine/civilian/freeze_guard_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/freeze_guard_test)
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	welder.toolspeed = 0
	welder.requires_fuel = FALSE
	welder.toggle_welder()
	pod.obj_integrity = 0
	pod.hatch_opened = TRUE

	pod.welder_act(user, welder)
	welder.toggle_welder(TRUE)
	TEST_ASSERT_EQUAL(pod.repair_passes, 1, "The spacepod repair loop did not stop after a pass that did not raise integrity")

/// Checks that the spacepod repair loop keeps going while each pass still raises integrity.
/datum/unit_test/room_test/spacepod_repair_with_progress_continues

/datum/unit_test/room_test/spacepod_repair_with_progress_continues/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/spacepod/template/one_engine/civilian/pod = allocate(/obj/spacepod/template/one_engine/civilian)
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	welder.toolspeed = 0
	welder.requires_fuel = FALSE
	welder.toggle_welder()
	var/full_integrity = pod.obj_integrity
	pod.obj_integrity = full_integrity - 30
	pod.hatch_opened = TRUE

	pod.welder_act(user, welder)
	welder.toggle_welder(TRUE)
	TEST_ASSERT_EQUAL(pod.obj_integrity, full_integrity, "The spacepod repair stopped before full integrity")

#undef FREEZE_GUARD_TEST_PASS_CAP
