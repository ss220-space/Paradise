#define CONFIG_DIRECTORY_TEST_DIR "data/unit_test_config_directory/"

/// The lists that `config.Load()` reads and the MOTD follow the config folder, a `<name>.local.txt` copy beside a file replaces it, and a file missing from it leaves its value as empty as before.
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
	check_local_copies()
	check_ruin_blacklists()

/// Fails unless the lists loaded at boot match the files in the config directory.
/datum/unit_test/config_directory_readers/proc/check_boot_loaded()
	var/boot_away = jointext(generateMapList(filename = config_file_path("away_mission_config.txt")) || list(), "|")
	TEST_ASSERT_EQUAL(jointext(GLOB.potentialRandomZlevels || list(), "|"), boot_away, "The away mission list was not loaded from [config.directory] at boot")
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_blacklist, "|"), jointext(world.file2list(config_file_path("isp_blacklist.txt")), "|"), "The ISP blacklist was not loaded from [config.directory] at boot")
	var/censor_path = config_file_path("twitch_censor.txt")
	if(fexists(censor_path))
		for(var/line in world.file2list(censor_path))
			line = trim(line)
			if(!line || line[1] == "#")
				continue
			var/pattern = copytext(line, 1, findtext(line, "="))
			TEST_ASSERT(findtext(line, "=") > 1 && (pattern in GLOB.twitch_censor_list), "[censor_path] has the line \"[line]\", which is not in the loaded Twitch censor list: it needs the pattern=replacement format")

/// Writes a `full` config folder with every file the readers take, a `local` one where some files have a `.local.txt` copy, and leaves `missing` absent. Returns TRUE if every file was written.
/datum/unit_test/config_directory_readers/proc/write_fixture()
	fdel(CONFIG_DIRECTORY_TEST_DIR)
	var/list/files = list(
		"full/isp_blacklist.txt" = "Blacklisted ISP",
		"full/isp_whitelist.txt" = "Whitelisted ISP",
		"full/away_mission_config.txt" = "# a comment\n_maps/map_files/test/away.dmm",
		"full/motd.txt" = "Test MOTD",
		"full/tos.txt" = "Test TOS",
		"local/motd.txt" = "Tracked MOTD",
		"local/motd.local.txt" = "Local MOTD",
		"local/isp_blacklist.txt" = "Tracked ISP",
		"local/isp_blacklist.local.txt" = "",
		"local/isp_whitelist.txt" = "Tracked whitelisted ISP",
		"local/tos.local.txt" = "Local TOS",
		"full/spaceRuinBlacklist.txt" = "_maps/test/space_ruin.dmm",
		"full/lavaRuinBlacklist.txt" = "# a comment\n_maps/test/lava_ruin.dmm",
		"local/spaceRuinBlacklist.txt" = "_maps/test/tracked_space_ruin.dmm",
		"local/spaceRuinBlacklist.local.txt" = "",
		"local/lavaRuinBlacklist.txt" = "_maps/test/tracked_lava_ruin.dmm",
		"local/lavaRuinBlacklist.local.txt" = "",
	)
	for(var/path in files)
		var/target = "[CONFIG_DIRECTORY_TEST_DIR][path]"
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

/// Loads the readers from the `local` fixture folder and fails unless each `.local.txt` copy, even an empty one, wins over its tracked file, the tracked file is read without one, and removing the copy brings the tracked file back on the next read.
/datum/unit_test/config_directory_readers/proc/check_local_copies()
	var/local_dir = "[CONFIG_DIRECTORY_TEST_DIR]local"
	TEST_ASSERT_EQUAL(config_file_path("motd.txt", local_dir), "[local_dir]/motd.local.txt", "config_file_path() did not pick the .local.txt copy")
	TEST_ASSERT_EQUAL(config_file_path("isp_whitelist.txt", local_dir), "[local_dir]/isp_whitelist.txt", "config_file_path() did not fall back to the tracked file")
	config.directory = local_dir
	TEST_ASSERT_EQUAL(config_file_path("tos.txt"), "[local_dir]/tos.local.txt", "config_file_path() does not default to config.directory")
	load_isp_lists(config.directory)
	world.load_motd()
	TEST_ASSERT_EQUAL(GLOB.join_motd, "Local MOTD", "The MOTD was not read from motd.local.txt")
	TEST_ASSERT_EQUAL(GLOB.join_tos, "Local TOS", "The TOS was not read from tos.local.txt without a tracked tos.txt")
	TEST_ASSERT(islist(GLOB.isp_blacklist) && !length(GLOB.isp_blacklist), "An empty isp_blacklist.local.txt did not replace the tracked list")
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_whitelist, "|"), "Tracked whitelisted ISP", "The ISP whitelist was not read from the tracked file without a .local.txt copy")
	fdel("[local_dir]/motd.local.txt")
	world.load_motd()
	TEST_ASSERT_EQUAL(GLOB.join_motd, "Tracked MOTD", "The tracked MOTD was not read again after motd.local.txt was removed")

/// Fails unless the ruin blacklist joins both files of a folder, and is an empty list when both are missing or both `.local.txt` copies are empty (ruin loading calls Find() on it).
/datum/unit_test/config_directory_readers/proc/check_ruin_blacklists()
	var/list/banned = load_ruin_blacklist("[CONFIG_DIRECTORY_TEST_DIR]full")
	TEST_ASSERT_EQUAL(jointext(banned, "|"), "_maps/test/space_ruin.dmm|_maps/test/lava_ruin.dmm", "The ruin blacklist did not join both files")
	banned = load_ruin_blacklist("[CONFIG_DIRECTORY_TEST_DIR]local")
	TEST_ASSERT(islist(banned) && !length(banned), "Empty .local.txt copies of both ruin blacklists did not give an empty list")
	banned = load_ruin_blacklist("[CONFIG_DIRECTORY_TEST_DIR]missing")
	TEST_ASSERT(islist(banned) && !length(banned), "Missing ruin blacklists did not give an empty list")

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
