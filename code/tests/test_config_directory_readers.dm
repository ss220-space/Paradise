#define CONFIG_DIRECTORY_TEST_DIR "data/unit_test_config_directory/"

/// The lists that `config.Load()` reads and the MOTD follow the config folder, and a file missing from it leaves its value as empty as before.
/datum/unit_test/config_directory_readers
	/// `config.directory` before the test, restored in Destroy()
	var/original_directory
	/// The globals the test overwrites, by name, restored in Destroy()
	var/list/original_globals

/datum/unit_test/config_directory_readers/Run()
	original_directory = config.directory
	original_globals = list(
		"isp_blacklist" = GLOB.isp_blacklist,
		"isp_whitelist" = GLOB.isp_whitelist,
		"potentialRandomZlevels" = GLOB.potentialRandomZlevels,
		"join_motd" = GLOB.join_motd,
		"join_tos" = GLOB.join_tos,
	)
	check_boot_loaded()
	if(!write_fixture())
		return
	check_readers()

/// Fails unless the lists loaded at boot match the files in the config directory.
/datum/unit_test/config_directory_readers/proc/check_boot_loaded()
	var/boot_away = jointext(generateMapList(filename = "[config.directory]/away_mission_config.txt") || list(), "|")
	TEST_ASSERT_EQUAL(jointext(GLOB.potentialRandomZlevels || list(), "|"), boot_away, "The away mission list was not loaded from [config.directory] at boot")
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_blacklist, "|"), jointext(world.file2list("[config.directory]/isp/isp_blacklist.txt"), "|"), "The ISP blacklist was not loaded from [config.directory] at boot")
	var/censor_path = "[config.directory]/twitch_censor.txt"
	if(fexists(censor_path))
		for(var/line in world.file2list(censor_path))
			line = trim(line)
			if(!line || line[1] == "#")
				continue
			var/pattern = copytext(line, 1, findtext(line, "="))
			TEST_ASSERT(findtext(line, "=") > 1 && (pattern in GLOB.twitch_censor_list), "[censor_path] has the line \"[line]\", which is not in the loaded Twitch censor list: it needs the pattern=replacement format")

/// Writes a `full` config folder with every file the readers take and leaves `missing` absent. Returns TRUE if every file was written.
/datum/unit_test/config_directory_readers/proc/write_fixture()
	fdel(CONFIG_DIRECTORY_TEST_DIR)
	var/list/files = list(
		"isp/isp_blacklist.txt" = "Blacklisted ISP",
		"isp/isp_whitelist.txt" = "Whitelisted ISP",
		"away_mission_config.txt" = "# a comment\n_maps/map_files/test/away.dmm",
		"motd.txt" = "Test MOTD",
		"tos.txt" = "Test TOS",
	)
	for(var/path in files)
		var/target = "[CONFIG_DIRECTORY_TEST_DIR]full/[path]"
		rustlib_file_write(files[path], target)
		if(!fexists(target))
			TEST_FAIL("The fixture [target] was not written")
			return FALSE
	return TRUE

/// Loads the readers from the `full` fixture folder, then from the `missing` one, and fails on any value that does not follow `config.directory`.
/datum/unit_test/config_directory_readers/proc/check_readers()
	var/full = "[CONFIG_DIRECTORY_TEST_DIR]full"
	config.directory = full
	load_isp_lists(config.directory)
	load_away_mission_list(config.directory)
	world.load_motd()
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_blacklist, "|"), "Blacklisted ISP", "The ISP blacklist was not read from [full]")
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_whitelist, "|"), "Whitelisted ISP", "The ISP whitelist was not read from [full]")
	TEST_ASSERT_EQUAL(jointext(GLOB.potentialRandomZlevels || list(), "|"), "_maps/map_files/test/away.dmm", "The away mission list was not read from [full]")
	TEST_ASSERT_EQUAL(GLOB.join_motd, "Test MOTD", "The MOTD was not read from [full]")
	TEST_ASSERT_EQUAL(GLOB.join_tos, "Test TOS", "The TOS was not read from [full]")

	config.directory = "[CONFIG_DIRECTORY_TEST_DIR]missing"
	load_isp_lists(config.directory)
	load_away_mission_list(config.directory)
	world.load_motd()
	TEST_ASSERT(islist(GLOB.isp_blacklist) && !length(GLOB.isp_blacklist), "The ISP blacklist is not an empty list without its file")
	TEST_ASSERT(islist(GLOB.isp_whitelist) && !length(GLOB.isp_whitelist), "The ISP whitelist is not an empty list without its file")
	TEST_ASSERT(!length(GLOB.potentialRandomZlevels), "The away mission list is not empty without its file")
	TEST_ASSERT(!GLOB.join_motd, "The MOTD is not empty without its file")
	TEST_ASSERT(!GLOB.join_tos, "The TOS is not empty without its file")

/// Puts back `config.directory` and every global the test overwrote.
/datum/unit_test/config_directory_readers/proc/restore()
	if(original_directory)
		config.directory = original_directory
	if(original_globals)
		GLOB.isp_blacklist = original_globals["isp_blacklist"]
		GLOB.isp_whitelist = original_globals["isp_whitelist"]
		GLOB.potentialRandomZlevels = original_globals["potentialRandomZlevels"]
		GLOB.join_motd = original_globals["join_motd"]
		GLOB.join_tos = original_globals["join_tos"]

/datum/unit_test/config_directory_readers/Destroy()
	restore()
	original_globals = null
	fdel(CONFIG_DIRECTORY_TEST_DIR)
	return ..()

#undef CONFIG_DIRECTORY_TEST_DIR
