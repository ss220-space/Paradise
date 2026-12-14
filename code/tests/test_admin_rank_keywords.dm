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

/// With SQL on and the admin query failing (no database in the msk pool, a missing table on CI), load_admins() loads admins.txt for now, leaves the legacy system off and retries the database on a timer; a failed retry keeps the admins, and the retries stop at the limit.
/datum/unit_test/admins_sql_failure_retry

/datum/unit_test/admins_sql_failure_retry/Run()
	var/list/saved_config = list(
		/datum/config_entry/flag/sql_enabled = CONFIG_GET(flag/sql_enabled),
		/datum/config_entry/flag/admin_legacy_system = CONFIG_GET(flag/admin_legacy_system),
		/datum/config_entry/string/feedback_tableprefix = CONFIG_GET(string/feedback_tableprefix),
		/datum/config_entry/number/port = CONFIG_GET(number/port),
	)
	var/saved_sql_errors = SSdbcore.total_errors
	CONFIG_SET(flag/sql_enabled, TRUE)
	CONFIG_SET(flag/admin_legacy_system, FALSE)
	CONFIG_SET(string/feedback_tableprefix, "unit_test_missing_")
	if(!SSdbcore.IsConnected())
		CONFIG_SET(number/port, 1)
	check_fallback_and_retries()
	for(var/entry_type, value in saved_config)
		config.Set(entry_type, value)
	deltimer(GLOB.admin_sql_retry_timer)
	GLOB.admin_sql_retry_timer = null
	GLOB.admin_sql_retries = 0
	SSdbcore.failed_connections = 0
	// The failed queries on CI would otherwise fail sql_version, which counts every SQL error since startup
	SSdbcore.total_errors = saved_sql_errors
	load_admins()

/// The checks of Run(), in their own proc so that a failed assert still lets Run() restore the config and the admins
/datum/unit_test/admins_sql_failure_retry/proc/check_fallback_and_retries()
	var/no_connection = !SSdbcore.IsConnected()
	SSdbcore.failed_connections = 0
	load_admins()
	if(no_connection)
		TEST_ASSERT_EQUAL(SSdbcore.failed_connections, 0, "The boot-style load tried to connect again right after the schema check")
	TEST_ASSERT(!CONFIG_GET(flag/admin_legacy_system), "A failed admin query switched the server to the legacy system for the round")
	TEST_ASSERT(GLOB.admin_sql_retry_timer, "A failed admin query scheduled no retry")
	TEST_ASSERT_EQUAL(GLOB.admin_sql_retries, 1, "Retries after the first failure")
	var/list/legacy_admins = parse_legacy_admins(world.file2list("[config.directory]/admins.txt"))
	TEST_ASSERT(length(legacy_admins), "The tracked admins.txt lists no admins, so the fallback can't be checked")
	for(var/ckey in legacy_admins)
		TEST_ASSERT(GLOB.admin_datums[ckey], "[ckey] from admins.txt was not loaded after the admin query failed")

	var/list/before = GLOB.admin_datums.Copy()
	load_admins(sql_retry = TRUE)
	if(no_connection)
		TEST_ASSERT_EQUAL(SSdbcore.failed_connections, 1, "A retry did not try to connect")
	for(var/ckey in before)
		TEST_ASSERT(GLOB.admin_datums[ckey] == before[ckey], "A failed retry reloaded [ckey]")
	TEST_ASSERT_EQUAL(GLOB.admin_sql_retries, 2, "Retries after a failed retry")
	TEST_ASSERT(GLOB.admin_sql_retry_timer, "A failed retry scheduled no further retry")

	while(GLOB.admin_sql_retry_timer && GLOB.admin_sql_retries <= ADMIN_SQL_RETRY_LIMIT)
		fire_retry()
	TEST_ASSERT_NULL(GLOB.admin_sql_retry_timer, "Failed retries did not stop")
	TEST_ASSERT_EQUAL(GLOB.admin_sql_retries, ADMIN_SQL_RETRY_LIMIT, "Retries made before they stopped")

	load_admins()
	TEST_ASSERT_EQUAL(GLOB.admin_sql_retries, 1, "A load that is not a retry did not reset the count")
	TEST_ASSERT(GLOB.admin_sql_retry_timer, "A failed load after the retries ran out scheduled no retry")
	var/pending = GLOB.admin_sql_retry_timer
	GLOB.admin_sql_retries = ADMIN_SQL_RETRY_LIMIT
	schedule_admin_sql_retry()
	TEST_ASSERT_NULL(timeleft(pending), "Retries that ran out left the pending retry, which would try again")

	CONFIG_SET(flag/admin_legacy_system, TRUE)
	before = GLOB.admin_datums.Copy()
	fire_retry()
	for(var/ckey in before)
		TEST_ASSERT(GLOB.admin_datums[ckey] == before[ckey], "A retry after the switch to the legacy system reloaded [ckey]")
	TEST_ASSERT_NULL(GLOB.admin_sql_retry_timer, "A retry after the switch to the legacy system scheduled another one")

/// Runs the pending retry now, as its timer would, without the async query
/datum/unit_test/admins_sql_failure_retry/proc/fire_retry()
	deltimer(GLOB.admin_sql_retry_timer)
	GLOB.admin_sql_retry_timer = null
	load_admins(sql_retry = TRUE)
