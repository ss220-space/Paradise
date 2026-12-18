/// A mob in air it can't breathe takes `unsuitable_atmos_damage` per second, so a default basic mob loses 5 per SSmobs cycle,
/// as it did before #10154 made the damage scale with the cycle's seconds.
/// Guards the damage scale in `/datum/element/atmos_requirements/proc/on_non_stasis_life()`.
/datum/unit_test/room_test/atmos_requirements_damage

/datum/unit_test/room_test/atmos_requirements_damage/Run()
	// Made on a floor, as a basic mob made in nullspace stack-traces, then moved to nullspace: no air there,
	// and the default requirements need oxygen.
	var/mob/living/basic/breather = allocate(/mob/living/basic)
	breather.moveToNullspace()
	TEST_ASSERT(breather.unsuitable_atmos_damage > 0, "the basic mob takes no damage from unsuitable air")
	TEST_ASSERT(isnull(breather.loc), "the test mob should be in nullspace, with no air")
	var/brute_before = breather.getBruteLoss()
	SEND_SIGNAL(breather, COMSIG_LIVING_HANDLE_BREATHING, SSMOBS_DT)
	TEST_ASSERT_EQUAL(breather.getBruteLoss() - brute_before, breather.unsuitable_atmos_damage * SSMOBS_DT, "one SSmobs cycle without air should deal unsuitable_atmos_damage per second")
	TEST_ASSERT_EQUAL(breather.getBruteLoss() - brute_before, 5, "a default basic mob should lose 5 per SSmobs cycle without air, as before #10154")
