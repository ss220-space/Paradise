/// Longest text value, in characters, a [/datum/world_topic_handler/vv] reply carries; a longer one is cut and flagged.
#define TOPIC_VV_MAX_REPLY_TEXT 2048
/// Longest text value, in characters, a [/datum/world_topic_handler/vv] log line or admin message carries.
#define TOPIC_VV_MAX_LOG_TEXT 256
/// Longest `target=` value [/datum/world_topic_handler/vv] looks at.
#define TOPIC_VV_MAX_TARGET 64
/// Longest `var=` value [/datum/world_topic_handler/vv] looks at.
#define TOPIC_VV_MAX_VAR 64
/// The one error every key problem gets, so a missing key and a wrong key look the same.
#define TOPIC_VV_BAD_KEY "Invalid Key"
#ifdef UNIT_TESTS
/// The only types [/datum/world_topic_handler/vv] sets vars on; the unit tests also set their own target type.
#define TOPIC_VV_SET_ALLOWED_TYPES list(/datum/controller/subsystem, /datum/world_topic_vv_test_target)
#else
/// The only types [/datum/world_topic_handler/vv] sets vars on.
#define TOPIC_VV_SET_ALLOWED_TYPES list(/datum/controller/subsystem)
#endif

/**
 * Reads, or with the TOPIC_VV_SET config flag sets, one var of one object, for perf work from the server's own shell.
 *
 * `vv=get&target=<t>&var=<name>&key=<k>` and `vv=set&target=<t>&var=<name>&value=<v>&type=num|text|null&key=<k>`.
 * `<t>` is `GLOB`, `Master`, `SS<id>` (the subsystem's global name: `SS` and the last part of its type path, as SUBSYSTEM_DEF names it),
 * or the UID of a datum that already has one. Only subsystems are set; GLOB, Master and UID targets are read-only. `<k>` is the TOPIC_VV_KEY config value; the comms key never passes.
 * Values are serialized here, never through the VV window's procs, which mint UIDs and show the admin href token.
 */
/datum/world_topic_handler/vv
	topic_key = "vv"
	requires_localhost = TRUE
	/// Types no var of which is read or set.
	var/static/list/read_denied_types = typecacheof(list(
		/datum/admins,
		/datum/preferences,
		/datum/geoip_data,
		/datum/ipintel,
		/datum/http_request,
		/datum/db_query,
		/datum/config_entry,
		/datum/controller/configuration,
		/datum/controller/subsystem/donations,
		/datum/controller/subsystem/blackbox,
		/datum/tgui_panel,
		/datum/tgs_api,
	))
	/// The only types whose vars are set. Every other target is read-only.
	var/static/list/set_allowed_types = typecacheof(TOPIC_VV_SET_ALLOWED_TYPES)
	/// Types whose vars are read but never set.
	var/static/list/set_denied_types = typecacheof(list(
		/atom,
		/datum/controller/master,
		/datum/controller/subsystem/admin_verbs,
		/datum/admin_verb,
		/datum/tgs_api,
		/datum/controller/subsystem/ticker,
		/datum/controller/global_vars,
	))
	/// GLOB vars never read: every name GLOBAL_PROTECT protects, which hold log paths, shell commands, admin data, admin proc-call state and the round ID. Values are TRUE.
	var/static/list/glob_denied_vars = list(
		"gvars_datum_protected_varlist" = TRUE,
		"tgs" = TRUE,
		"AdminProcCallCount" = TRUE,
		"AdminProcCaller" = TRUE,
		"AdminProcCallHandler" = TRUE,
		"AdminProcCallSpamPrevention" = TRUE,
		"LastAdminCalledProc" = TRUE,
		"LastAdminCalledTarget" = TRUE,
		"LastAdminCalledTargetUID" = TRUE,
		"admin_sql_retries" = TRUE,
		"admin_sql_retry_timer" = TRUE,
		"admin_states" = TRUE,
		"banlist_savefile" = TRUE,
		"geoip_ckey_updated" = TRUE,
		"isp_blacklist" = TRUE,
		"isp_whitelist" = TRUE,
		"log_end" = TRUE,
		"preferences_datums" = TRUE,
		"syndicat_bantype_meta" = TRUE,
		"href_token" = TRUE,
		"shutdown_shell_command" = TRUE,
		"python_path" = TRUE,
		"ffmpeg_cpuaffinity" = TRUE,
		"filename_forbidden_chars" = TRUE,
		"revision_info" = TRUE,
		"polls" = TRUE,
		"active_polls" = TRUE,
		"poll_options" = TRUE,
		"permissions_name_to_flag" = TRUE,
		"log_directory" = TRUE,
		"world_game_log" = TRUE,
		"config_error_log" = TRUE,
		"world_runtime_log" = TRUE,
		"world_qdel_log" = TRUE,
		"world_href_log" = TRUE,
		"world_asset_log" = TRUE,
		"runtime_summary_log" = TRUE,
		"tgui_log" = TRUE,
		"demo_log" = TRUE,
		"http_log" = TRUE,
		"sql_log" = TRUE,
		"mapmanip_log" = TRUE,
		"round_id" = TRUE,
		"signal_log" = TRUE,
		"circuit_log" = TRUE,
		"gc_log" = TRUE,
		"jobMax" = TRUE,
		"admin_log" = TRUE,
		"lastsignalers" = TRUE,
		"lawchanges" = TRUE,
		"combatlog" = TRUE,
		"IClog" = TRUE,
		"OOClog" = TRUE,
		"admin_ranks" = TRUE,
		"admin_datums" = TRUE,
		"VVlocked" = TRUE,
		"VVicon_edit_lock" = TRUE,
		"VVckey_edit" = TRUE,
		"VVpixelmovement" = TRUE,
	)
	/// Var names never read or set on any target. Values are TRUE.
	var/static/list/read_denied_vars = list(
		"key" = TRUE,
		"ckey" = TRUE,
		"computer_id" = TRUE,
		"lastKnownIP" = TRUE,
		"address" = TRUE,
		"last_ip" = TRUE,
		"last_id" = TRUE,
		"vars" = TRUE,
		"type" = TRUE,
		"parent_type" = TRUE,
		"client" = TRUE,
		"mind" = TRUE,
		"datum_protecting_flags" = TRUE,
		"unique_datum_id" = TRUE,
		"geoip" = TRUE,
		"prefs" = TRUE,
		"holder" = TRUE,
		"ip_intel" = TRUE,
		"tgui_panel" = TRUE,
		"admins" = TRUE,
		"clients" = TRUE,
		"directory" = TRUE,
		"player_list" = TRUE,
		"jobban_keylist" = TRUE,
		"jobban_assoclist" = TRUE,
		"persistent_clients" = TRUE,
		"persistent_clients_by_ckey" = TRUE,
		"de_admins" = TRUE,
		"admin_mutes_assoc" = TRUE,
		"discord_manager" = TRUE,
		// Hold a player's ckey under names the secret-name pattern can't match.
		"assemblyattacher" = TRUE,
		"lighter" = TRUE,
		"lastuser" = TRUE,
		"who_started_last_poll" = TRUE,
		"response_user" = TRUE,
		"host" = TRUE,
		"chosen_admin_name" = TRUE,
	)
	/// Var names never set on any target. Values are TRUE.
	var/static/list/set_denied_vars = list(
		"loc" = TRUE,
		"x" = TRUE,
		"y" = TRUE,
		"z" = TRUE,
		"stat" = TRUE,
		"opened" = TRUE,
	)
	/// Var names never set on a subsystem: they freeze or confuse the MC. Values are TRUE.
	var/static/list/set_denied_subsystem_vars = list(
		"state" = TRUE,
		"next_fire" = TRUE,
		"paused_ticks" = TRUE,
		"queued_time" = TRUE,
		"queue_next" = TRUE,
		"queue_prev" = TRUE,
		"ss_flags" = TRUE,
		"wait" = TRUE,
		"runlevels" = TRUE,
	)

/datum/world_topic_handler/vv/CanProcCall(procname)
	return FALSE

/datum/world_topic_handler/vv/execute(list/input, key_valid)
	if(IsAdminAdvancedProcCall())
		return json_encode(list("error" = TOPIC_VV_BAD_KEY))
	var/vv_key = CONFIG_GET(string/topic_vv_key)
	var/sent_key = input["key"]
	// With both keys equal the comms key alone would pass.
	if(!vv_key || !istext(sent_key) || vv_key == CONFIG_GET(string/comms_password) || sent_key != vv_key)
		return refuse("bad key", TOPIC_VV_BAD_KEY)

	var/action = input[topic_key]
	if(action != "get" && action != "set")
		return refuse("bad action", "vv takes get or set")
	if(action == "set" && !CONFIG_GET(flag/topic_vv_set))
		return refuse("set is off", "set is off in the config")

	var/target_name = input["target"]
	var/var_name = input["var"]
	if(!istext(target_name) || !length(target_name) || length(target_name) > TOPIC_VV_MAX_TARGET)
		return refuse("bad target", "bad target")
	if(!istext(var_name) || !length(var_name) || length(var_name) > TOPIC_VV_MAX_VAR)
		return refuse("bad var", "bad var")

	var/datum/target = resolve_target(target_name)
	// Clients are refused here, not by read_denied_types: typecacheof() gave no /client key in a unit-test run.
	if(!istype(target) || isclient(target))
		return refuse("no target", "no such target")
	var/target_label = target_label(target)
	if(is_type_in_typecache(target, read_denied_types) || read_denied_vars[var_name] || is_secret_name(var_name))
		return refuse("[target_label] denied", "denied")
	// The handler's own list holds even if GLOBAL_PROTECT stops filling the protected list.
	if(target == GLOB && (glob_denied_vars[var_name] || GLOB.gvars_datum_protected_varlist[var_name]))
		return refuse("GLOB denied", "denied")
	if(!(var_name in target.vars))
		return refuse("[target_label] has no such var", "no such var")
	if(!target.can_vv_get(var_name))
		return refuse("[target_label].[var_name] refused by the target", "denied")

	var/list/old_shown = serialize_value(target.vars[var_name])
	if(action == "get")
		log_admin("World topic vv from [source_addr] read [target_label].[var_name] = [log_text(old_shown)]")
		return json_encode(list(
			"target" = target_label,
			"var" = var_name,
			"value" = old_shown["value"],
			"kind" = old_shown["kind"],
			"truncated" = old_shown["truncated"],
		))
	return set_var(target, target_label, var_name, old_shown, input)

/// Writes `input`'s value into `target`'s `var_name` through the target's own VV setter, if every set rule allows it. Returns the JSON reply.
/datum/world_topic_handler/vv/proc/set_var(datum/target, target_label, var_name, list/old_shown, list/input)
	if(!is_type_in_typecache(target, set_allowed_types) || is_type_in_typecache(target, set_denied_types) || set_denied_vars[var_name])
		return refuse("set of [target_label].[var_name] denied", "denied")
	if(istype(target, /datum/controller/subsystem) && set_denied_subsystem_vars[var_name])
		return refuse("set of [target_label].[var_name] denied", "denied")
	if(!vv_varname_lockcheck(var_name))
		return refuse("set of [target_label].[var_name] denied by the VV lock", "denied")

	var/value_type = input["type"]
	var/raw_value = input["value"]
	var/new_value
	var/old_value = target.vars[var_name]
	switch(value_type)
		if("num")
			new_value = parse_number(raw_value)
			if(isnull(new_value))
				return refuse("bad number", "num takes a finite decimal number")
			if(!isnum(old_value))
				return refuse("[target_label].[var_name] is not a number", "the var does not hold a number")
		if("text")
			if(!istext(raw_value) || length_char(raw_value) > TOPIC_VV_MAX_REPLY_TEXT)
				return refuse("bad text", "text takes one value of at most [TOPIC_VV_MAX_REPLY_TEXT] characters")
			if(!istext(old_value))
				return refuse("[target_label].[var_name] is not text", "the var does not hold text")
			new_value = raw_value
		if("null")
			if(!isnull(raw_value) && raw_value != "")
				return refuse("bad null", "null takes no value")
			if(!isnull(old_value))
				return refuse("[target_label].[var_name] is not null", "the var is not null")
		else
			return refuse("bad type", "type takes num, text or null")

	var/list/attempted_shown = serialize_value(new_value)
	if(!target.vv_edit_var(var_name, new_value))
		return refuse("set of [target_label].[var_name] to [log_text(attempted_shown)] refused by the target", "refused by the target")
	var/list/new_shown = serialize_value(target.vars[var_name])
	var/message = "World topic vv from [source_addr] set [target_label].[var_name] from [log_text(old_shown)] to [log_text(new_shown)]."
	log_admin(message)
	message_admins(message)
	return json_encode(list(
		"target" = target_label,
		"var" = var_name,
		"old_value" = old_shown["value"],
		"old_kind" = old_shown["kind"],
		"old_truncated" = old_shown["truncated"],
		"new_value" = new_shown["value"],
		"new_kind" = new_shown["kind"],
		"new_truncated" = new_shown["truncated"],
	))

/// Returns the datum `target_name` names: GLOB, Master, a subsystem in Master.subsystems by its global name, or a datum by an existing UID. Never creates anything.
/datum/world_topic_handler/vv/proc/resolve_target(target_name)
	var/static/regex/uid_format = regex(@"^[A-Za-z0-9_-]{11}$")
	if(target_name == "GLOB")
		return GLOB
	if(target_name == "Master")
		return Master
	// A UID can start with SS too, so a name no subsystem has falls through to the UID lookup.
	if(copytext(target_name, 1, 3) == "SS")
		for(var/datum/controller/subsystem/subsystem as anything in Master.subsystems)
			if(subsystem_name(subsystem) == target_name)
				return subsystem
	if(uid_format.Find(target_name))
		return locateUID(target_name)
	return null

/// Returns the global name of `subsystem`: SS and the last part of its type path.
/datum/world_topic_handler/vv/proc/subsystem_name(datum/controller/subsystem/subsystem)
	var/type_text = "[subsystem.type]"
	return "SS[copytext(type_text, findlasttext(type_text, "/") + 1)]"

/// Returns how replies and logs name `target`: GLOB, Master, its subsystem name, or its type, never its UID.
/datum/world_topic_handler/vv/proc/target_label(datum/target)
	if(target == GLOB)
		return "GLOB"
	if(target == Master)
		return "Master"
	if(istype(target, /datum/controller/subsystem))
		return subsystem_name(target)
	return "[target.type]"

/// Returns TRUE if `var_name` looks like it holds a player's identity or a secret: a ckey, a key, an IP, fingerprints, a password, a token, a webhook or an email.
/datum/world_topic_handler/vv/proc/is_secret_name(var_name)
	var/static/regex/secret_name = regex(@"ckey|password|token|webhook|secret|email|fingerprint|(^|_)ips?($|_)|(^|_)key(s?)($|_)", "i")
	return secret_name.Find(var_name) != 0

/// Returns `raw_value` as a number if it is a plain decimal (no exponent, no spaces, at most 15 digits on each side of the point) that is finite, else null.
/datum/world_topic_handler/vv/proc/parse_number(raw_value)
	var/static/regex/decimal = regex(@"^-?[0-9]{1,15}(\.[0-9]{1,15})?$")
	if(!istext(raw_value) || !decimal.Find(raw_value))
		return null
	var/value = text2num(raw_value)
	if(!isnum(value) || isnan(value) || isinf(value))
		return null
	return value

/**
 * Returns `value` as a list of `value`, `kind` and `truncated`, safe for a reply.
 *
 * Numbers, text and null are kept; text past [TOPIC_VV_MAX_REPLY_TEXT] characters is cut and flagged.
 * A datum or atom becomes its type path, a list its length; anything else a fixed word. Never a UID or a ref.
 */
/datum/world_topic_handler/vv/proc/serialize_value(value)
	if(isnull(value))
		return list("value" = null, "kind" = "null", "truncated" = FALSE)
	if(isnum(value))
		if(isnan(value) || isinf(value))
			return list("value" = "[value]", "kind" = "num", "truncated" = FALSE)
		return list("value" = value, "kind" = "num", "truncated" = FALSE)
	if(istext(value))
		if(length_char(value) > TOPIC_VV_MAX_REPLY_TEXT)
			return list("value" = copytext_char(value, 1, TOPIC_VV_MAX_REPLY_TEXT + 1), "kind" = "text", "truncated" = TRUE)
		return list("value" = value, "kind" = "text", "truncated" = FALSE)
	if(islist(value))
		var/list/value_list = value
		return list("value" = length(value_list), "kind" = "list", "truncated" = FALSE)
	if(isclient(value))
		return list("value" = "/client", "kind" = "datum", "truncated" = FALSE)
	if(isdatum(value) || isatom(value))
		var/datum/value_datum = value
		return list("value" = "[value_datum.type]", "kind" = "datum", "truncated" = FALSE)
	if(ispath(value))
		return list("value" = "[value]", "kind" = "path", "truncated" = FALSE)
	return list("value" = null, "kind" = "other", "truncated" = FALSE)

/// Returns a serialized value as log text: text html-encoded, line breaks escaped, quoted and cut to [TOPIC_VV_MAX_LOG_TEXT] characters; a list as its length; the rest as is.
/datum/world_topic_handler/vv/proc/log_text(list/shown)
	var/value = shown["value"]
	switch(shown["kind"])
		if("text")
			var/cut = length_char(value) > TOPIC_VV_MAX_LOG_TEXT || shown["truncated"]
			var/encoded = html_encode(copytext_char(value, 1, TOPIC_VV_MAX_LOG_TEXT + 1))
			encoded = replacetext(replacetext(encoded, "\n", "\\n"), ascii2text(13), "\\r")
			return "\"[encoded]\"[cut ? " (cut)" : ""]"
		if("list")
			return "a list of [value]"
		if("null", "other")
			return shown["kind"]
	return "[value]"

/// Writes a refused call to the admin log with `reason`, which holds no text from the query but a checked var name, and returns the JSON error `error`.
/datum/world_topic_handler/vv/proc/refuse(reason, error)
	log_admin("World topic vv from [source_addr] refused: [reason]")
	return json_encode(list("error" = error))

#undef TOPIC_VV_MAX_REPLY_TEXT
#undef TOPIC_VV_MAX_LOG_TEXT
#undef TOPIC_VV_MAX_TARGET
#undef TOPIC_VV_MAX_VAR
#undef TOPIC_VV_BAD_KEY
#undef TOPIC_VV_SET_ALLOWED_TYPES
