GLOBAL_LIST_EMPTY(admin_ranks) //list of all ranks with associated rights
GLOBAL_PROTECT(admin_ranks) // this shit is being protected for obvious reasons

//load our rank - > rights associations
/proc/load_admin_ranks()
	GLOB.admin_ranks.Cut()
	var/list/ranks = parse_admin_ranks(world.file2list(config_file_path("admin_ranks.txt")))
	for(var/rank in ranks)
		GLOB.admin_ranks[rank] = ranks[rank]

	#ifdef TESTING
	var/msg = "Permission Sets Built:\n"
	for(var/rank in GLOB.admin_ranks)
		msg += "\t[rank] - [GLOB.admin_ranks[rank]]\n"
	testing(msg)
	#endif
	GLOB.admin_ranks[DELETED_RANK] = R_NONE

/**
 * Parses the lines of `admin_ranks.txt`.
 *
 * Takes the file's lines; `+@` or `+PREV` on a line adds the rights of the rank on the line above.
 * Returns a list of rank name -> rights flags in file order, without the reserved ranks.
 */
/proc/parse_admin_ranks(list/lines)
	. = list()
	var/previous_rights = R_NONE
	for(var/line in lines)
		if(!length(line))
			continue
		if(copytext(line,1,2) == "#")
			continue

		var/list/List = splittext(line,"+")
		if(!length(List))
			continue

		var/rank = trim(List[1])
		switch(rank)
			if(null,"")
				continue
			if("Removed")
				continue //Reserved
			if(DELETED_RANK)
				continue //Reserved

		var/rights = R_NONE
		for(var/i=2, i<=length(List), i++)
			var/keyword = ckey(List[i])
			if(keyword == "@" || keyword == "prev")
				rights |= previous_rights
			else
				rights |= admin_keyword_to_rights(keyword)

		.[rank] = rights
		previous_rights = rights

/// Returns the rights flag that an `admin_ranks.txt` keyword grants. Takes the keyword after `ckey()`, so `+MODERATOR` arrives as "moderator"; returns `R_NONE` for an unknown keyword.
/proc/admin_keyword_to_rights(keyword)
	switch(keyword)
		if("buildmode","build")
			return R_BUILDMODE
		if("admin")
			return R_ADMIN
		if("ban")
			return R_BAN
		if("event")
			return R_EVENT
		if("server")
			return R_SERVER
		if("debug")
			return R_DEBUG
		if("permissions","rights")
			return R_PERMISSIONS
		if("possess")
			return R_POSSESS
		if("stealth")
			return R_STEALTH
		if("rejuv","rejuvinate")
			return R_REJUVINATE
		if("varedit")
			return R_VAREDIT
		if("everything","host","all")
			return R_HOST
		if("sound","sounds")
			return R_SOUNDS
		if("spawn","create")
			return R_SPAWN
		if("mod","moderator")
			return R_MOD
		if("mentor")
			return R_MENTOR
		if("proccall")
			return R_PROCCALL
		if("viewruntimes")
			return R_VIEWRUNTIMES
		if("skins")
			return R_SKINS
	return R_NONE

/**
 * Parses the lines of the legacy `admins.txt`, one `ckey - rank` per line.
 * Takes the file's lines. Returns a list of ckey -> rank name, trimmed to match the names in `admin_ranks.txt`.
 */
/proc/parse_legacy_admins(list/lines)
	. = list()
	for(var/line in lines)
		if(!length(line) || copytext(line, 1, 2) == "#")
			continue
		var/list/parts = splittext(line, "-")
		var/ckey = ckey(parts[1])
		if(!ckey)
			continue
		.[ckey] = length(parts) >= 2 ? trim(parts[2]) : ""

/proc/load_admins(run_async = FALSE)
	if(IsAdminAdvancedProcCall())
		to_chat(usr, span_boldannounceooc("Admin reload blocked: Advanced ProcCall detected."), confidential = TRUE)
		log_and_message_admins("attempted to reload admins via advanced proc-call")
		return
	//clear the datums references
	GLOB.admin_datums.Cut()
	for(var/client/client in GLOB.admins)
		client.remove_admin_verbs()
		client.holder = null
	GLOB.admins.Cut()

	// Remove all profiler access
	for(var/A in world.GetConfig("admin"))
		world.SetConfig("APP/admin", A, null)
	load_admin_ranks()
	if(CONFIG_GET(flag/admin_legacy_system))

		var/list/legacy_admins = parse_legacy_admins(world.file2list(config_file_path("admins.txt")))
		for(var/ckey in legacy_admins)
			var/rank = legacy_admins[ckey]

			//load permissions associated with this rank
			var/rights = GLOB.admin_ranks[rank]

			//create the admin datum and store it for later use
			var/datum/admins/D = new /datum/admins(rank, rights, ckey)

			if(D.rights & (R_DEBUG|R_VIEWRUNTIMES)) // Grants profiler access to anyone with R_DEBUG or R_VIEWRUNTIMES
				world.SetConfig("APP/admin", ckey, "role=admin")

			//find the client for a ckey if they are connected and associate them with the new admin datum
			D.associate(GLOB.directory[ckey])

	else
		//The current admin system uses SQL
		if(!SSdbcore.IsConnected())
			log_world("Failed to connect to database in load_admins(). Reverting to legacy system.")
			CONFIG_SET(flag/admin_legacy_system, TRUE)
			load_admins()
			return

		var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey, `rank`, level, flags FROM [format_table_name("admin")]")
		if(!query.warn_execute(async=run_async))
			qdel(query)
			log_world("The database query in load_admins() failed. Reverting to legacy system.")
			CONFIG_SET(flag/admin_legacy_system, TRUE)
			load_admins()
			return

		while(query.NextRow())
			var/ckey = query.item[1]
			var/rank = query.item[2]
			if(rank == DELETED_RANK) // This person was de-adminned. They are only in the admin list for archive purposes.
				continue

			var/rights = query.item[4]
			if(istext(rights))	rights = text2num(rights)
			var/datum/admins/D = new /datum/admins(rank, rights, ckey)
			GLOB.de_admins -= ckey
			GLOB.de_mentors -= ckey
			GLOB.de_devs -= ckey

			if(D.rights & (R_DEBUG|R_VIEWRUNTIMES)) // Grants profiler access to anyone with R_DEBUG or R_VIEWRUNTIMES
				world.SetConfig("APP/admin", ckey, "role=admin")

			//find the client for a ckey if they are connected and associate them with the new admin datum
			D.associate(GLOB.directory[ckey])

		qdel(query)

		if(!length(GLOB.admin_datums))
			log_world("The database query in load_admins() resulted in no admins being added to the list. Reverting to legacy system.")
			CONFIG_SET(flag/admin_legacy_system, TRUE)
			load_admins()
			return

	#ifdef TESTING
	var/msg = "Admins Built:\n"
	for(var/ckey in GLOB.admin_datums)
		var/rank
		var/datum/admins/D = GLOB.admin_datums[ckey]
		if(D)	rank = D.rank
		msg += "\t[ckey] - [rank]\n"
	testing(msg)
	#endif
