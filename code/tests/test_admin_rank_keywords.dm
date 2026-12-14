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
	TEST_ASSERT_EQUAL(admin_keyword_to_rights("notakeyword"), 0, "an unknown keyword grants rights")

/// `+@` and `+PREV` add the rights of the rank above; reserved and blank ranks are skipped.
/datum/unit_test/admin_ranks_parse

/datum/unit_test/admin_ranks_parse/Run()
	var/list/ranks = parse_admin_ranks(list(
		"# Comment +ADMIN",
		"Low +MENTOR",
		"",
		"Middle +@ +BAN",
		"High +PREV +SERVER",
		"Removed +ADMIN",
		" +DEBUG",
	))
	TEST_ASSERT_EQUAL(length(ranks), 3, "parsed ranks: [json_encode(ranks)]")
	TEST_ASSERT_EQUAL(ranks["Low"], R_MENTOR, "Low rank rights")
	TEST_ASSERT_EQUAL(ranks["Middle"], R_MENTOR | R_BAN, "+@ adds the rights of the rank above")
	TEST_ASSERT_EQUAL(ranks["High"], R_MENTOR | R_BAN | R_SERVER, "+PREV adds the rights of the rank above")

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
