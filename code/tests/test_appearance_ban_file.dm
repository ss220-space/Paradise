/// Checks that the list of appearance bans gets into its savefile.
/datum/unit_test/appearance_ban_file
	/// The list as it was before the test
	var/list/keys_before
	/// Whether the savefile was there before the test
	var/had_file

/datum/unit_test/appearance_ban_file/Run()
	had_file = fexists("data/appearance_full.ban")
	if(had_file)
		return
	keys_before = GLOB.appearance_keylist
	GLOB.appearance_keylist = list("unittestkey")
	appearance_savebanfile()

	var/list/saved
	var/savefile/file = new("data/appearance_full.ban")
	file["keys[0]"] >> saved
	file = null
	TEST_ASSERT_EQUAL(length(saved), 1, "the list of appearance bans is not in the savefile")
	TEST_ASSERT_EQUAL(saved[1], "unittestkey", "the savefile holds another key than the one that was banned")

/datum/unit_test/appearance_ban_file/Destroy()
	if(!had_file)
		GLOB.appearance_keylist = keys_before
		fdel("data/appearance_full.ban")
	keys_before = null
	return ..()
