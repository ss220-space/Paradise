/// Longest a guarded loop may run in these tests before it counts as a freeze.
#define FREEZE_GUARD_TEST_CAP (3 SECONDS)

/// Brings a mob's action speed multiplier to 0 in every category, as a shared base edited to 0 once did.
/datum/actionspeed_modifier/freeze_guard_test
	variable = TRUE

/// A surgery step that never advances its surgery, so a test can time one step alone.
/datum/surgery_step/freeze_guard_test

/datum/surgery_step/freeze_guard_test/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return SURGERY_STEP_INCOMPLETE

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
	/// Set when `do_cpr` returns.
	var/cpr_done = FALSE

/datum/unit_test/room_test/cpr_without_progress_ends/Run()
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	medic.add_or_update_variable_actionspeed_modifier(/datum/actionspeed_modifier/freeze_guard_test, multiplicative_slowdown = -1)
	patient.adjustBruteLoss(150)
	TEST_ASSERT(patient.health <= HEALTH_THRESHOLD_CRIT && patient.stat != DEAD, "The patient is not in critical condition")

	INVOKE_ASYNC(src, PROC_REF(run_cpr), medic, patient)
	var/deadline = world.time + FREEZE_GUARD_TEST_CAP
	while(!cpr_done && world.time < deadline)
		sleep(world.tick_lag)

	if(!cpr_done)
		// Lifts the patient out of crit, which ends the runaway loop.
		patient.adjustBruteLoss(-150)
	TEST_ASSERT(cpr_done, "CPR on a patient whose health did not rise was still running after [FREEZE_GUARD_TEST_CAP / 10] seconds")

/// Runs CPR and marks it done when it returns, so `Run()` can time it out.
/datum/unit_test/room_test/cpr_without_progress_ends/proc/run_cpr(mob/living/carbon/human/medic, mob/living/carbon/human/patient)
	medic.do_cpr(patient)
	cpr_done = TRUE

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

/// Checks that the spacepod repair loop ends after a pass that does not raise health.
/datum/unit_test/room_test/spacepod_repair_without_progress_ends
	/// Set when `welder_act` returns.
	var/repair_done = FALSE

/datum/unit_test/room_test/spacepod_repair_without_progress_ends/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/spacepod/civilian/pod = allocate(/obj/spacepod/civilian)
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	welder.toolspeed = 0
	welder.requires_fuel = FALSE
	welder.toggle_welder()
	pod.health = 0

	INVOKE_ASYNC(src, PROC_REF(run_repair), user, pod, welder)
	var/deadline = world.time + FREEZE_GUARD_TEST_CAP
	while(!repair_done && world.time < deadline)
		sleep(world.tick_lag)

	// Ends the loop if it is still running.
	welder.toggle_welder(TRUE)
	TEST_ASSERT(repair_done, "The spacepod repair loop did not end within [FREEZE_GUARD_TEST_CAP / 10] seconds")

/// Runs the repair and marks it done when it returns, so `Run()` can time it out.
/datum/unit_test/room_test/spacepod_repair_without_progress_ends/proc/run_repair(mob/living/carbon/human/user, obj/spacepod/pod, obj/item/weldingtool/welder)
	pod.welder_act(user, welder)
	repair_done = TRUE

/// Checks that the spacepod repair loop keeps going while each pass still raises health.
/datum/unit_test/room_test/spacepod_repair_with_progress_continues

/datum/unit_test/room_test/spacepod_repair_with_progress_continues/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/spacepod/civilian/pod = allocate(/obj/spacepod/civilian)
	var/obj/item/weldingtool/welder = allocate(/obj/item/weldingtool)
	welder.toolspeed = 0
	welder.requires_fuel = FALSE
	welder.toggle_welder()
	var/full_health = pod.health
	pod.health = full_health - 30

	pod.welder_act(user, welder)
	welder.toggle_welder(TRUE)
	TEST_ASSERT_EQUAL(pod.health, full_health, "The spacepod repair stopped before full health")

#undef FREEZE_GUARD_TEST_CAP
