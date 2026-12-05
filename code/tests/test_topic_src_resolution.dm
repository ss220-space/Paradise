/// Checks what a Topic link's `src` resolves to: a live UID and a legacy \ref resolve to their datums, and a stale UID never reaches a tag lookup.
/datum/unit_test/topic_src_resolution
	/// Datum whose tag is the stale UID. Its tag is cleared in Destroy(), since a tagged datum is never garbage-collected.
	var/datum/tagged

/datum/unit_test/topic_src_resolution/Destroy()
	if(tagged)
		tagged.tag = null
		tagged = null
	return ..()

/datum/unit_test/topic_src_resolution/Run()
	var/datum/live = new
	TEST_ASSERT(locate_topic_src(live.UID()) == live, "A live UID did not resolve to its datum")
	TEST_ASSERT(locate_topic_src(text_ref(live)) == live, "A legacy ref did not resolve to its datum")

	var/datum/deleted = new
	var/stale_uid = deleted.UID()
	qdel(deleted)
	tagged = new
	tagged.tag = stale_uid
	TEST_ASSERT(locate(stale_uid) == tagged, "locate() did not find the datum by its tag, so the next check proves nothing")
	TEST_ASSERT_NULL(locate_topic_src(stale_uid), "A stale UID resolved to the datum whose tag matches it")
	qdel(live)
