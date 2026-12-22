/// Checks what a Topic link's `src` resolves to: a live UID and a legacy \ref resolve to their datums, and a stale UID never reaches a tag lookup.
/datum/unit_test/topic_src_resolution

/datum/unit_test/topic_src_resolution/Run()
	var/datum/live = allocate(/datum)
	TEST_ASSERT(locate_topic_src(live.UID()) == live, "A live UID did not resolve to its datum")
	TEST_ASSERT(locate_topic_src(text_ref(live)) == live, "A legacy ref did not resolve to its datum")

	var/datum/deleted = new
	var/stale_uid = deleted.UID()
	qdel(deleted)
	// qdel() of an allocated datum clears its tag, so it can still be garbage-collected.
	var/datum/tagged = allocate(/datum)
	tagged.tag = stale_uid
	TEST_ASSERT(locate(stale_uid) == tagged, "locate() did not find the datum by its tag, so the next check proves nothing")
	TEST_ASSERT_NULL(locate_topic_src(stale_uid), "A stale UID resolved to the datum whose tag matches it")
