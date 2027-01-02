GLOBAL_LIST_EMPTY(admin_ranks) //list of all ranks with associated rights
GLOBAL_PROTECT(admin_ranks) // this shit is being protected for obvious reasons

//load our rank - > rights associations
/proc/load_admin_ranks()
	GLOB.admin_ranks.Cut()
	var/list/ranks = parse_admin_ranks(world.file2list(config_file_path("admin_ranks.txt")))
	for(var/rank, rights in ranks)
		GLOB.admin_ranks[rank] = rights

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

/// Scheduled retries of the database admin load since the last load that was not a retry
GLOBAL_VAR_INIT(admin_sql_retries, 0)
GLOBAL_PROTECT(admin_sql_retries)
/// The pending retry of the database admin load, if any
GLOBAL_VAR(admin_sql_retry_timer)
GLOBAL_PROTECT(admin_sql_retry_timer)

/**
 * Loads the admins from the database, or from `admins.txt` when the legacy system is on.
 *
 * If SQL is off in the config, switches to the legacy system for the rest of the round. If the database can't be
 * reached or the query fails, loads `admins.txt` for now and retries the database on a timer; an empty admin table
 * switches to the legacy system.
 * * run_async - TRUE to run the query without blocking the server. Only the boot load runs it blocking, right after
 *   `SSdbcore.CheckSchemaVersion()` tried to connect, so it doesn't try to connect again; other loads do.
 * * sql_retry - TRUE when called by the retry timer: on another failure the current admins stay loaded
 */
/proc/load_admins(run_async = FALSE, sql_retry = FALSE)
	if(IsAdminAdvancedProcCall())
		to_chat(usr, span_boldannounceooc("Admin reload blocked: Advanced ProcCall detected."), confidential = TRUE)
		log_and_message_admins("attempted to reload admins via advanced proc-call")
		return
	if(!sql_retry)
		GLOB.admin_sql_retries = 0
	var/use_sql = !CONFIG_GET(flag/admin_legacy_system)
	if(use_sql && !CONFIG_GET(flag/sql_enabled))
		log_world("SQL is disabled. load_admins() reverts to the legacy system.")
		CONFIG_SET(flag/admin_legacy_system, TRUE)
		use_sql = FALSE
	if(sql_retry && !use_sql)
		return
	var/list/sql_admins = use_sql ? query_sql_admins(run_async, reconnect = run_async || sql_retry) : null
	if(sql_retry && isnull(sql_admins))
		schedule_admin_sql_retry()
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

	if(!use_sql)
		load_legacy_admins()
	else if(isnull(sql_admins))
		log_world("load_admins() could not read the admins from the database. Loading admins.txt until a retry succeeds.")
		if(run_async && GLOB.admin_sql_retries < ADMIN_SQL_RETRY_LIMIT)
			message_admins(span_danger("Не удалось загрузить список админов из базы данных: пока действует admins.txt, база будет опрошена снова."))
		load_legacy_admins()
		schedule_admin_sql_retry()
	else if(!length(sql_admins))
		log_world("The database query in load_admins() resulted in no admins being added to the list. Reverting to legacy system.")
		CONFIG_SET(flag/admin_legacy_system, TRUE)
		load_legacy_admins()
	else
		deltimer(GLOB.admin_sql_retry_timer)
		GLOB.admin_sql_retry_timer = null
		for(var/list/row as anything in sql_admins)
			var/ckey = row[1]
			var/datum/admins/D = new /datum/admins(row[2], row[3], ckey)
			GLOB.de_admins -= ckey
			GLOB.de_mentors -= ckey
			GLOB.de_devs -= ckey

			if(D.rights & (R_DEBUG|R_VIEWRUNTIMES)) // Grants profiler access to anyone with R_DEBUG or R_VIEWRUNTIMES
				world.SetConfig("APP/admin", ckey, "role=admin")

			//find the client for a ckey if they are connected and associate them with the new admin datum
			D.associate(GLOB.directory[ckey])
		if(sql_retry)
			log_admin("The admins were loaded from the database on retry [GLOB.admin_sql_retries].")
			message_admins("Список админов загружен из базы данных после сбоя.")
	if(REPLAY_RECORDING)
		SSreplays.on_all_rights_changed()

	#ifdef TESTING
	var/msg = "Admins Built:\n"
	for(var/ckey in GLOB.admin_datums)
		var/rank
		var/datum/admins/D = GLOB.admin_datums[ckey]
		if(D)	rank = D.rank
		msg += "\t[ckey] - [rank]\n"
	testing(msg)
	#endif

/**
 * Reads the admins from the database.
 *
 * Returns a list of `list(ckey, rank, rights)`, without de-adminned entries, or null if the database can't be reached
 * or the query fails. A failed connect slower than `ADMIN_SQL_SLOW_CONNECT` uses up the retries.
 * * run_async - TRUE to run the query without blocking the server
 * * reconnect - TRUE to try to connect when not connected
 */
/proc/query_sql_admins(run_async, reconnect)
	if(!SSdbcore.IsConnected())
		if(!reconnect)
			return null
		var/connect_started = REALTIMEOFDAY
		if(!SSdbcore.Connect())
			if(REALTIMEOFDAY - connect_started > ADMIN_SQL_SLOW_CONNECT)
				log_world("Connecting to the database for the admin list took [DisplayTimeText(REALTIMEOFDAY - connect_started)] and failed; no more retries.")
				GLOB.admin_sql_retries = ADMIN_SQL_RETRY_LIMIT
			return null
	var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey, `rank`, level, flags FROM [format_table_name("admin")]")
	if(!query.warn_execute(async = run_async))
		qdel(query)
		return null
	. = list()
	while(query.NextRow())
		var/rank = query.item[2]
		if(rank == DELETED_RANK) // This person was de-adminned. They are only in the admin list for archive purposes.
			continue
		var/rights = query.item[4]
		if(istext(rights))
			rights = text2num(rights)
		. += list(list(query.item[1], rank, rights))
	qdel(query)

/// Loads the admins listed in `admins.txt` with the rights of their ranks
/proc/load_legacy_admins()
	var/list/legacy_admins = parse_legacy_admins(world.file2list(config_file_path("admins.txt")))
	for(var/ckey, rank in legacy_admins)
		//create the admin datum and store it for later use
		var/datum/admins/D = new /datum/admins(rank, GLOB.admin_ranks[rank], ckey)

		if(D.rights & (R_DEBUG|R_VIEWRUNTIMES)) // Grants profiler access to anyone with R_DEBUG or R_VIEWRUNTIMES
			world.SetConfig("APP/admin", ckey, "role=admin")

		//find the client for a ckey if they are connected and associate them with the new admin datum
		D.associate(GLOB.directory[ckey])

/// Schedules another try of the database admin load, or tells admins to reload by hand once the retries run out
/proc/schedule_admin_sql_retry()
	if(GLOB.admin_sql_retries >= ADMIN_SQL_RETRY_LIMIT)
		deltimer(GLOB.admin_sql_retry_timer)
		GLOB.admin_sql_retry_timer = null
		log_admin("No more retries of the database admin load; the admins from admins.txt stay loaded.")
		message_admins(span_danger("База данных недоступна: список админов взят из admins.txt. Когда база вернётся, используйте Reload Admins."))
		return
	GLOB.admin_sql_retries++
	GLOB.admin_sql_retry_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(retry_sql_admins)), ADMIN_SQL_RETRY_DELAY, TIMER_UNIQUE | TIMER_STOPPABLE)

/// Timer callback: tries the database admin load again
/proc/retry_sql_admins()
	GLOB.admin_sql_retry_timer = null
	load_admins(run_async = TRUE, sql_retry = TRUE)
