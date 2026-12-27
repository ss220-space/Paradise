/// Checks that the base subsystem `fire()` is the one from subsystem.dm, and that iconforge cache clearing fires through its own `fire()`.
/datum/unit_test/subsystem_base_fire

/datum/unit_test/subsystem_base_fire/Run()
	var/datum/controller/subsystem/base = new()
	var/base_wait = base.wait
	var/base_raised = FALSE
	try
		base.fire()
	catch
		base_raised = TRUE
	var/base_no_fire = base.ss_flags & SS_NO_FIRE
	var/base_wait_after = base.wait
	qdel(base)
	TEST_ASSERT(base_raised, "the base subsystem fire() did not raise its runtime")
	TEST_ASSERT(base_no_fire, "the base subsystem fire() did not set SS_NO_FIRE; something overrides /datum/controller/subsystem/fire")
	TEST_ASSERT_EQUAL(base_wait_after, base_wait, "the base subsystem fire() changed wait")

	var/old_wait = SSiconforge_cache_clearing.wait
	SSiconforge_cache_clearing.wait = 1
	try
		SSiconforge_cache_clearing.fire()
	catch(var/exception/caught)
		TEST_FAIL("iconforge cache clearing fire() raised: [caught]")
	var/next_wait = SSiconforge_cache_clearing.wait
	SSiconforge_cache_clearing.wait = old_wait
	var/expected_wait = SSasset_loading.assets_generating ? 1 MINUTES : 30 MINUTES
	TEST_ASSERT_EQUAL(next_wait, expected_wait, "iconforge cache clearing fire() did not set its next wait")
