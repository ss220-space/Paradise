/// Checks that an edit of a ban gets into the ban file, and that it doesn't bring back a ban that was lifted.
/datum/unit_test/ban_file_edit
	/// The ban file as it was before the test
	var/savefile/file_before

/datum/unit_test/ban_file_edit/Run()
	file_before = GLOB.banlist_savefile
	GLOB.banlist_savefile = new("data/unit_test_banlist.bdb")
	GLOB.banlist_savefile.dir.Add("base")
	GLOB.banlist_savefile.cd = "/base"
	GLOB.banlist_savefile.dir.Add("unittestkey1")
	GLOB.banlist_savefile.cd = "/base/unittestkey1"
	GLOB.banlist_savefile["key"] << "unittestkey"
	GLOB.banlist_savefile["reason"] << "old reason"
	GLOB.banlist_savefile["temp"] << TRUE

	TEST_ASSERT(EditBan("unittestkey1", "new reason", FALSE, 5, "unittestadmin"), "a ban that is there was not changed")
	GLOB.banlist_savefile.cd = "/base/unittestkey1"
	TEST_ASSERT_EQUAL(GLOB.banlist_savefile["key"], "unittestkey", "the edit changed who is banned")
	TEST_ASSERT_EQUAL(GLOB.banlist_savefile["reason"], "new reason", "the new reason is not in the file")
	TEST_ASSERT_EQUAL(GLOB.banlist_savefile["temp"], FALSE, "the ban is still a temporary one")
	TEST_ASSERT_EQUAL(GLOB.banlist_savefile["minutes"], 5, "the new end of the ban is not in the file")
	TEST_ASSERT_EQUAL(GLOB.banlist_savefile["bannedby"], "unittestadmin", "the file doesn't say who changed the ban")

	GLOB.banlist_savefile.cd = "/base"
	GLOB.banlist_savefile.dir.Remove("unittestkey1")
	TEST_ASSERT(!EditBan("unittestkey1", "new reason", FALSE, 5, "unittestadmin"), "a lifted ban counts as changed")
	GLOB.banlist_savefile.cd = "/base"
	TEST_ASSERT(!GLOB.banlist_savefile.dir.Find("unittestkey1"), "the edit brought a lifted ban back")

	TEST_ASSERT(!enter_ban_folder("unittestkey1"), "a lifted ban can be opened")
	TEST_ASSERT_NULL(GLOB.banlist_savefile["reason"], "what is read after that is not from above the bans")
	GLOB.banlist_savefile.cd = "/base"
	TEST_ASSERT(!GLOB.banlist_savefile.dir.Find("unittestkey1"), "looking at a lifted ban brought it back")

/datum/unit_test/ban_file_edit/Destroy()
	GLOB.banlist_savefile = file_before
	file_before = null
	fdel("data/unit_test_banlist.bdb")
	return ..()
