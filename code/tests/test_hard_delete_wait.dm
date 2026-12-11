/// A hard delete wait, in seconds, that no config sets.
#define HARD_DELETE_WAIT_TEST_SECONDS 123

/// Checks that SSgarbage takes the hard delete queue wait from the hard_delete_wait config entry, GC_DEL_QUEUE by default.
/datum/unit_test/hard_delete_wait

/datum/unit_test/hard_delete_wait/Run()
	var/old_wait_config = CONFIG_GET(number/hard_delete_wait)
	var/old_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]

	CONFIG_SET(number/hard_delete_wait, HARD_DELETE_WAIT_TEST_SECONDS)
	SSgarbage.OnConfigLoad()
	var/set_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]

	CONFIG_SET(number/hard_delete_wait, old_wait_config)
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = old_wait

	TEST_ASSERT_EQUAL(old_wait, old_wait_config SECONDS, "hard delete wait set from the config at start")
	TEST_ASSERT_EQUAL(set_wait, HARD_DELETE_WAIT_TEST_SECONDS SECONDS, "hard delete wait after OnConfigLoad()")
	var/datum/config_entry/number/hard_delete_wait/entry = /datum/config_entry/number/hard_delete_wait
	TEST_ASSERT_EQUAL(initial(entry.default) SECONDS, GC_DEL_QUEUE, "default hard_delete_wait")

#undef HARD_DELETE_WAIT_TEST_SECONDS
