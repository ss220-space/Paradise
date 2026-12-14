/// Keywords from `config/admin_ranks.txt` grant their rights flags, including the aliases added for the ranks kept in the database.
/datum/unit_test/admin_rank_keywords

/datum/unit_test/admin_rank_keywords/Run()
	var/list/expected = list(
		"BUILDMODE" = R_BUILDMODE,
		"BUILD" = R_BUILDMODE,
		"ADMIN" = R_ADMIN,
		"BAN" = R_BAN,
		"EVENT" = R_EVENT,
		"SERVER" = R_SERVER,
		"DEBUG" = R_DEBUG,
		"PERMISSIONS" = R_PERMISSIONS,
		"RIGHTS" = R_PERMISSIONS,
		"POSSESS" = R_POSSESS,
		"STEALTH" = R_STEALTH,
		"REJUV" = R_REJUVINATE,
		"REJUVINATE" = R_REJUVINATE,
		"VAREDIT" = R_VAREDIT,
		"EVERYTHING" = R_HOST,
		"HOST" = R_HOST,
		"ALL" = R_HOST,
		"SOUND" = R_SOUNDS,
		"SOUNDS" = R_SOUNDS,
		"SPAWN" = R_SPAWN,
		"CREATE" = R_SPAWN,
		"MOD" = R_MOD,
		"MODERATOR" = R_MOD,
		"MENTOR" = R_MENTOR,
		"PROCCALL" = R_PROCCALL,
		"VIEWRUNTIMES" = R_VIEWRUNTIMES,
		"SKINS" = R_SKINS,
	)
	for(var/keyword in expected)
		TEST_ASSERT_EQUAL(admin_keyword_to_rights(ckey(keyword)), expected[keyword], "+[keyword] grants the wrong rights")
	TEST_ASSERT_EQUAL(admin_keyword_to_rights("notakeyword"), R_NONE, "an unknown keyword grants rights")

/// `+@` and `+PREV` add the rights of the rank above; reserved and blank ranks are skipped.
/datum/unit_test/admin_ranks_parse

/datum/unit_test/admin_ranks_parse/Run()
	var/list/ranks = parse_admin_ranks(list(
		"# Comment +ADMIN",
		"Low +@ +MENTOR",
		"",
		"Middle +@ +BAN",
		"High +PREV +SERVER",
		"Removed +ADMIN",
		" +DEBUG",
	))
	TEST_ASSERT_EQUAL(length(ranks), 3, "parsed ranks: [json_encode(ranks)]")
	TEST_ASSERT_EQUAL(ranks["Low"], R_MENTOR, "+@ on the first rank added rights")
	TEST_ASSERT_EQUAL(ranks["Middle"], R_MENTOR | R_BAN, "+@ adds the rights of the rank above")
	TEST_ASSERT_EQUAL(ranks["High"], R_MENTOR | R_BAN | R_SERVER, "+PREV adds the rights of the rank above")

/// Legacy `admins.txt` lines give the rank name without the spaces around the dash, so it matches a rank from `admin_ranks.txt`.
/datum/unit_test/legacy_admins_parse

/datum/unit_test/legacy_admins_parse/Run()
	var/list/admins = parse_legacy_admins(list(
		"# someone - Хост",
		"",
		"First Admin - Хост",
		"second-Game Admin ",
		"third",
		" - Хост",
	))
	TEST_ASSERT_EQUAL(length(admins), 3, "parsed admins: [json_encode(admins)]")
	TEST_ASSERT_EQUAL(admins["firstadmin"], "Хост", "The rank of \"First Admin - Хост\" kept its spaces")
	TEST_ASSERT_EQUAL(admins["second"], "Game Admin", "The rank of \"second-Game Admin \" kept its trailing space")
	TEST_ASSERT_EQUAL(admins["third"], "", "A line without a rank gave a rank")

/// With a database that holds no admins, as on CI, the boot load fell back to `admins.txt`. Without a database (the msk pool) there is nothing to check.
/datum/unit_test/admins_empty_db_fallback

/datum/unit_test/admins_empty_db_fallback/Run()
	if(!SSdbcore.IsConnected())
		return
	var/datum/db_query/query = SSdbcore.NewQuery("SELECT COUNT(*) FROM [format_table_name("admin")] WHERE `rank` != :deleted", list("deleted" = DELETED_RANK))
	if(!query.warn_execute())
		qdel(query)
		TEST_FAIL("Could not count the admins in the database")
		return
	query.NextRow()
	var/db_admins = text2num(query.item[1])
	qdel(query)
	if(db_admins)
		return

	TEST_ASSERT(CONFIG_GET(flag/admin_legacy_system), "The database has no admins, but load_admins() did not fall back to the legacy system")
	for(var/ckey in parse_legacy_admins(world.file2list("[config.directory]/admins.txt")))
		TEST_ASSERT(GLOB.admin_datums[ckey], "[ckey] from admins.txt was not loaded after the fallback from an empty database")

/// Every keyword in the tracked `config/admin_ranks.txt` is one the parser knows, so no rank silently loses a right.
/datum/unit_test/admin_ranks_file_keywords

/datum/unit_test/admin_ranks_file_keywords/Run()
	var/list/lines = world.file2list("[config.directory]/admin_ranks.txt")
	TEST_ASSERT(length(lines), "[config.directory]/admin_ranks.txt is missing or empty")
	for(var/line in lines)
		if(!length(line) || copytext(line, 1, 2) == "#")
			continue
		var/list/parts = splittext(line, "+")
		for(var/i in 2 to length(parts))
			var/keyword = ckey(parts[i])
			if(keyword == "@" || keyword == "prev")
				continue
			TEST_ASSERT(admin_keyword_to_rights(keyword), "[config.directory]/admin_ranks.txt: unknown keyword +[parts[i]] in \"[line]\"")

/// load_admin_ranks() gives each rank of the tracked `config/admin_ranks.txt` its parsed rights, and the deleted rank none.
/datum/unit_test/admin_ranks_loaded

/datum/unit_test/admin_ranks_loaded/Run()
	var/list/expected = parse_admin_ranks(world.file2list("[config.directory]/admin_ranks.txt"))
	TEST_ASSERT(length(expected), "The tracked admin_ranks.txt has no ranks")
	load_admin_ranks()
	TEST_ASSERT_EQUAL(length(GLOB.admin_ranks), length(expected) + 1, "Ranks loaded: [json_encode(GLOB.admin_ranks)]")
	for(var/rank, rights in expected)
		TEST_ASSERT_EQUAL(GLOB.admin_ranks[rank], rights, "Rights of the rank [rank]")
	TEST_ASSERT_EQUAL(GLOB.admin_ranks[DELETED_RANK], R_NONE, "Rights of the deleted rank")
