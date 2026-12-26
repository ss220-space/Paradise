/// Number of delayed retry attempts when OOC bans fail to load at startup.
#define OOC_BAN_LOAD_RETRY_ATTEMPTS 3
/// Delay between OOC ban load retry attempts.
#define OOC_BAN_LOAD_RETRY_DELAY (30 SECONDS)

/// Associative list of ckeys banned from OOC and LOOC (ckey -> TRUE).
GLOBAL_LIST_EMPTY(ooc_banned_ckeys)

/// Returns whether the given ckey is banned from OOC and LOOC.
/// Arguments: target_ckey - the ckey to check; normalized with ckey()
/proc/is_ooc_banned(target_ckey)
	if(!target_ckey)
		return FALSE
	target_ckey = ckey(target_ckey)
	if(!length(target_ckey) || length(target_ckey) > OOC_BAN_CKEY_MAX_LENGTH)
		return FALSE
	return !!(GLOB.ooc_banned_ckeys[target_ckey])

/// Loads permanent OOC bans from the database.
/// Startup load is synchronous; retries run asynchronously after a failure.
/// Arguments:
/// * retries_left - how many delayed retry attempts remain after this one
/// * is_retry - whether this call was scheduled by a failed attempt
/proc/load_ooc_bans(retries_left = OOC_BAN_LOAD_RETRY_ATTEMPTS, is_retry = FALSE)
	if(!CONFIG_GET(flag/sql_enabled))
		return FALSE
	if(!SSdbcore.IsConnected())
		queue_ooc_ban_load_retry(retries_left, "no database connection")
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey FROM [CONFIG_GET(string/utility_database)].[format_table_name("ooc_bans")]")
	if(!query.warn_execute(async = is_retry)) // Startup load must not run async in world/New; retry callbacks may run async
		qdel(query)
		queue_ooc_ban_load_retry(retries_left, "database query failed")
		return FALSE
	var/list/new_ooc_banned_ckeys = list()
	while(query.NextRow())
		var/target_ckey = query.item[1]
		if(!target_ckey)
			continue
		target_ckey = ckey(target_ckey)
		if(!length(target_ckey) || length(target_ckey) > OOC_BAN_CKEY_MAX_LENGTH)
			continue
		new_ooc_banned_ckeys[target_ckey] = TRUE
	qdel(query)
	GLOB.ooc_banned_ckeys = new_ooc_banned_ckeys
	return TRUE

/// Logs an OOC ban load failure and schedules another attempt while retries remain.
/// Arguments:
/// * retries_left - remaining delayed retry attempts
/// * failure_reason - short description of the failure for logs and admin messages
/proc/queue_ooc_ban_load_retry(retries_left, failure_reason)
	log_world("OOC bans could not be loaded: [failure_reason]. Retries left: [retries_left].")
	if(retries_left > 0)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(load_ooc_bans), retries_left - 1, TRUE), OOC_BAN_LOAD_RETRY_DELAY)
		return
	message_admins("OOC ban cache could not be loaded after [OOC_BAN_LOAD_RETRY_ATTEMPTS] retries: [failure_reason].")

/// Adds or updates a permanent OOC ban in the database.
/// Arguments:
/// * target_ckey - the ckey to ban; normalized with ckey()
/// * adminckey - the ckey of the admin applying the ban
/// * reason - the ban reason
/// Returns TRUE on success, FALSE otherwise.
/proc/add_ooc_ban(target_ckey, adminckey, reason = "")
	if(!target_ckey)
		return FALSE
	target_ckey = ckey(target_ckey)
	if(!length(target_ckey) || length(target_ckey) > OOC_BAN_CKEY_MAX_LENGTH)
		return FALSE
	if(!SSdbcore.IsConnected())
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery({"
		INSERT INTO [CONFIG_GET(string/utility_database)].[format_table_name("ooc_bans")] (ckey, adminckey, reason, bantime)
		VALUES (:ckey, :adminckey, :reason, Now())
		ON DUPLICATE KEY UPDATE adminckey = VALUES(adminckey), reason = VALUES(reason), bantime = Now()"},
		list(
			"ckey" = target_ckey,
			"adminckey" = adminckey,
			"reason" = reason
		)
	)
	if(!query.warn_execute())
		qdel(query)
		return FALSE
	qdel(query)
	GLOB.ooc_banned_ckeys[target_ckey] = TRUE
	return TRUE

/// Removes a permanent OOC ban from the database.
/// Arguments:
/// * target_ckey - the ckey to unban; normalized with ckey()
/// Returns TRUE on success, FALSE otherwise.
/proc/remove_ooc_ban(target_ckey)
	if(!target_ckey)
		return FALSE
	target_ckey = ckey(target_ckey)
	if(!length(target_ckey) || length(target_ckey) > OOC_BAN_CKEY_MAX_LENGTH)
		return FALSE
	if(!SSdbcore.IsConnected())
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery("DELETE FROM [CONFIG_GET(string/utility_database)].[format_table_name("ooc_bans")] WHERE ckey = :ckey", list(
		"ckey" = target_ckey
	))
	if(!query.warn_execute())
		qdel(query)
		return FALSE
	qdel(query)
	GLOB.ooc_banned_ckeys.Remove(target_ckey)
	return TRUE

/// Toggles a permanent OOC ban for the given ckey.
/// Arguments:
/// * target_ckey - the ckey to toggle; normalized with ckey()
/// * adminckey - the ckey of the admin performing the action
/// * reason - the ban reason used when adding a ban
/// Returns the new ban state (TRUE if banned, FALSE if unbanned), or null on database error.
/proc/toggle_ooc_ban(target_ckey, adminckey, reason = "")
	if(!target_ckey)
		return null
	target_ckey = ckey(target_ckey)
	if(!length(target_ckey) || length(target_ckey) > OOC_BAN_CKEY_MAX_LENGTH)
		return null
	if(is_ooc_banned(target_ckey))
		if(remove_ooc_ban(target_ckey))
			return FALSE
		return null
	if(add_ooc_ban(target_ckey, adminckey, reason))
		return TRUE
	return null

#undef OOC_BAN_LOAD_RETRY_ATTEMPTS
#undef OOC_BAN_LOAD_RETRY_DELAY
