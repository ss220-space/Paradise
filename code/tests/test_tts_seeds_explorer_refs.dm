/// Opening the TTS voice explorer must leave no reference to the user, or their mob is never deleted.
/datum/unit_test/tts_seeds_explorer_refs/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/baseline = refcount(user)
	open_tts_seeds_explorer(user)
	TEST_ASSERT_EQUAL(refcount(user), baseline, "opening the TTS voice explorer kept a reference to the user")
