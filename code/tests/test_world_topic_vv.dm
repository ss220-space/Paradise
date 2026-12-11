/// The only address the vv topic answers.
#define VV_TEST_LOCAL_ADDR "127.0.0.1"
/// An address the vv topic refuses.
#define VV_TEST_REMOTE_ADDR "10.0.0.2"
/// The vv key set while the tests run.
#define VV_TEST_KEY "world_topic_vv_test_key"
/// The comms key set while the tests run.
#define VV_TEST_COMMS_KEY "world_topic_vv_test_comms_key"
/// A topic reply has to fit the 16-bit length field of a BYOND topic reply, with room to spare.
#define VV_TEST_MAX_REPLY_BYTES (60 * 1024)
/// Longest text, in characters, a vv reply carries.
#define VV_TEST_MAX_REPLY_TEXT 2048
/// Longest text, in characters, a vv log line carries.
#define VV_TEST_MAX_LOG_TEXT 256
/// The ckey the identity read test gives a ticket response.
#define VV_TEST_CKEY "vvtestckey"

/// A datum for the vv topic tests to read and set. Its vars carry the names the topic must refuse, so each refusal is checked by name alone.
/datum/world_topic_vv_test_target
	/// A number the tests read and set.
	var/number_var = 5
	/// Text the tests read and set.
	var/text_var = "hello"
	/// Stays null.
	var/null_var
	/// A list the reply shows as its length.
	var/list/list_var = list(1, 2, 3)
	/// A datum the reply shows as its type.
	var/datum/datum_var
	/// A type path.
	var/path_var = /datum/world_topic_vv_test_target
	/// Names refused for read and set on any target.
	var/key = 1
	var/ckey = 1
	var/computer_id = 1
	var/lastKnownIP = 1
	var/address = 1
	var/last_ip = 1
	var/last_id = 1
	var/client = 1
	var/mind = 1
	var/geoip = 1
	var/prefs = 1
	var/holder = 1
	var/ip_intel = 1
	var/tgui_panel = 1
	var/admins = 1
	var/clients = 1
	var/directory = 1
	var/player_list = 1
	var/jobban_keylist = 1
	var/jobban_assoclist = 1
	var/persistent_clients = 1
	var/persistent_clients_by_ckey = 1
	var/de_admins = 1
	var/admin_mutes_assoc = 1
	var/discord_manager = 1
	var/response_user = 1
	var/host = 1
	var/chosen_admin_name = 1
	/// Names refused for set on any target.
	var/loc = 1
	var/x = 1
	var/y = 1
	var/z = 1
	var/stat = 1
	var/opened = 1
	/// A name the VV window locks: refused for set when no admin is calling.
	var/step_x = 1
	/// Names that look like a player's identity or a secret: refused for read and set on any target.
	var/client_ckey = 1
	var/admin_password = 1
	var/api_token = 1
	var/webhook_url = 1
	var/secret_word = 1
	var/contact_email = 1
	var/ip = 1
	var/last_ips = 1
	var/ip_address = 1
	var/api_key = 1
	var/fingerprintslast = 1
	var/fingerprintshidden = 1
	var/key_of_target = 1
	var/lighter = 1
	var/who_started_last_poll = 1
	/// Names close to the refused ones that stay readable.
	var/skip_count = 1
	var/monkey_count = 1
	/// A var this datum's own can_vv_get refuses.
	var/hidden_var = 1

/datum/world_topic_vv_test_target/can_vv_get(var_name)
	if(var_name == NAMEOF(src, hidden_var))
		return FALSE
	return ..()

/datum/world_topic_vv_test_target/New()
	datum_var = new /datum/world_topic_vv_test_target/inner()

/datum/world_topic_vv_test_target/Destroy(force)
	QDEL_NULL(datum_var)
	return ..()

/// A datum of a type the vv topic reads but never sets.
/datum/world_topic_vv_test_unlisted
	/// A number the tests read and try to set.
	var/number_var = 5

/// The datum held by [/datum/world_topic_vv_test_target/var/datum_var].
/datum/world_topic_vv_test_target/inner

/datum/world_topic_vv_test_target/inner/New()
	return

/// Checks the address and key rules of the vv world topic. Its subtypes check reads, sets, refusals and logs with the same setup.
/datum/unit_test/world_topic_vv
	/// The datum the topic reads and sets, made for each test.
	var/datum/world_topic_vv_test_target/test_target
	/// The UID of [/datum/unit_test/world_topic_vv/var/test_target].
	var/test_uid
	/// Every raw reply this test got.
	var/list/raw_replies = list()

/datum/unit_test/world_topic_vv/Run()
	var/old_comms_password = CONFIG_GET(string/comms_password)
	var/old_vv_key = CONFIG_GET(string/topic_vv_key)
	var/old_vv_set = CONFIG_GET(flag/topic_vv_set)
	var/list/old_spam_handlers = GLOB.world_topic_spam_prevention_handlers.Copy()
	CONFIG_SET(string/comms_password, VV_TEST_COMMS_KEY)
	CONFIG_SET(string/topic_vv_key, VV_TEST_KEY)
	CONFIG_SET(flag/topic_vv_set, TRUE)
	test_target = new()
	test_uid = test_target.UID()

	run_checks()

	QDEL_NULL(test_target)
	CONFIG_SET(string/comms_password, old_comms_password)
	CONFIG_SET(string/topic_vv_key, old_vv_key)
	CONFIG_SET(flag/topic_vv_set, old_vv_set)
	GLOB.world_topic_spam_prevention_handlers = old_spam_handlers

/// Calls world/Topic as a request from `addr` would, without the spam lockout of earlier calls, and returns the decoded reply.
/datum/unit_test/world_topic_vv/proc/call_vv(query, addr = VV_TEST_LOCAL_ADDR)
	GLOB.world_topic_spam_prevention_handlers -= addr
	var/raw_reply = world.Topic(query, addr)
	raw_replies += raw_reply
	return json_decode(raw_reply)

/// Returns the reply to a get of `var_name` on `target` with the test key.
/datum/unit_test/world_topic_vv/proc/vv_get(target, var_name)
	return call_vv("vv=get&target=[url_encode(target)]&var=[url_encode(var_name)]&key=[VV_TEST_KEY]")

/// Returns the reply to a set of `var_name` on `target` to `value` typed `value_type`, with the test key.
/datum/unit_test/world_topic_vv/proc/vv_set(target, var_name, value, value_type)
	return call_vv("vv=set&target=[url_encode(target)]&var=[url_encode(var_name)]&value=[url_encode(value)]&type=[url_encode(value_type)]&key=[VV_TEST_KEY]")

/// The checks of this test. Subtypes replace it.
/datum/unit_test/world_topic_vv/proc/run_checks()
	var/datum/world_topic_handler/vv/handler_type = /datum/world_topic_handler/vv
	TEST_ASSERT(initial(handler_type.requires_localhost), "vv does not require the local address")
	TEST_ASSERT(!initial(handler_type.requires_commskey), "vv takes the comms key")

	var/list/reply = vv_get(test_uid, "number_var")
	TEST_ASSERT_EQUAL(reply["value"], 5, "get with the vv key: [json_encode(reply)]")

	reply = call_vv("vv=get&target=[test_uid]&var=number_var&key=[VV_TEST_KEY]", VV_TEST_REMOTE_ADDR)
	TEST_ASSERT_EQUAL(reply["error"], "Address not allowed", "get from [VV_TEST_REMOTE_ADDR]")

	var/list/bad_keys = list(
		"no key" = "",
		"a wrong key" = "&key=wrong_[VV_TEST_KEY]",
		"an empty key" = "&key=",
		"the comms key" = "&key=[VV_TEST_COMMS_KEY]",
		"the key twice" = "&key=[VV_TEST_KEY]&key=[VV_TEST_KEY]",
	)
	for(var/case_name, key_part in bad_keys)
		reply = call_vv("vv=get&target=[test_uid]&var=number_var[key_part]")
		TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "get with [case_name]")

	CONFIG_SET(string/topic_vv_key, "")
	reply = vv_get(test_uid, "number_var")
	var/list/empty_key_reply = call_vv("vv=get&target=[test_uid]&var=number_var&key=")
	CONFIG_SET(string/topic_vv_key, VV_TEST_KEY)
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "get with no vv key in the config")
	TEST_ASSERT_EQUAL(empty_key_reply["error"], "Invalid Key", "get with an empty key and no vv key in the config")

	CONFIG_SET(string/comms_password, VV_TEST_KEY)
	reply = vv_get(test_uid, "number_var")
	CONFIG_SET(string/comms_password, VV_TEST_COMMS_KEY)
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "get with the vv key equal to the comms key")

	reply = call_vv("vv=look&target=[test_uid]&var=number_var&key=[VV_TEST_KEY]")
	TEST_ASSERT(reply["error"], "vv=look was accepted: [json_encode(reply)]")

/// Checks what a get returns for each kind of value and target, and that a missing target or var is refused.
/datum/unit_test/world_topic_vv/read

/datum/unit_test/world_topic_vv/read/run_checks()
	var/list/reply = vv_get(test_uid, "number_var")
	TEST_ASSERT_EQUAL(reply["value"], 5, "number_var: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["kind"], "num", "number_var kind")
	TEST_ASSERT_EQUAL(reply["target"], "[/datum/world_topic_vv_test_target]", "the target is named by its type")
	reply = vv_get(test_uid, "text_var")
	TEST_ASSERT_EQUAL(reply["value"], "hello", "text_var: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["kind"], "text", "text_var kind")
	TEST_ASSERT(!reply["truncated"], "short text_var is flagged as cut")
	reply = vv_get(test_uid, "null_var")
	TEST_ASSERT(("value" in reply) && isnull(reply["value"]), "null_var: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["kind"], "null", "null_var kind")
	reply = vv_get(test_uid, "list_var")
	TEST_ASSERT_EQUAL(reply["value"], 3, "list_var is not shown as its length: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["kind"], "list", "list_var kind")
	reply = vv_get(test_uid, "datum_var")
	TEST_ASSERT_EQUAL(reply["value"], "[/datum/world_topic_vv_test_target/inner]", "datum_var is not shown as its type: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["kind"], "datum", "datum_var kind")
	var/datum/inner = test_target.datum_var
	TEST_ASSERT(!inner.unique_datum_id, "a get of datum_var gave it a UID")
	reply = vv_get(test_uid, "path_var")
	TEST_ASSERT_EQUAL(reply["value"], "[/datum/world_topic_vv_test_target]", "path_var: [json_encode(reply)]")

	reply = vv_get("GLOB", "world_topic_spam_prevention_handlers")
	TEST_ASSERT_EQUAL(reply["kind"], "list", "GLOB list kind: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["target"], "GLOB", "GLOB target name")
	reply = vv_get("Master", "iteration")
	TEST_ASSERT_EQUAL(reply["value"], Master.iteration, "Master.iteration: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["target"], "Master", "Master target name")
	reply = vv_get("SSgarbage", "totaldels")
	TEST_ASSERT_EQUAL(reply["value"], SSgarbage.totaldels, "SSgarbage.totaldels: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["target"], "SSgarbage", "subsystem target name")

	for(var/missing_target in list("SSno_such_subsystem", "no_such_target", "AAAAAAAAAAA", "[ref(test_target)]", "/client", "world", "GLOB ", "", "[test_uid][test_uid]"))
		reply = vv_get(missing_target, "number_var")
		TEST_ASSERT(reply["error"], "target [missing_target] was accepted: [json_encode(reply)]")
	reply = vv_get(test_uid, "no_such_var")
	TEST_ASSERT_EQUAL(reply["error"], "no such var", "a missing var")
	reply = call_vv("vv=get&target=[test_uid]&target=[test_uid]&var=number_var&key=[VV_TEST_KEY]")
	TEST_ASSERT(reply["error"], "the target given twice was accepted: [json_encode(reply)]")

	// Cyrillic and quotes grow the most in JSON.
	test_target.text_var = ""
	for(var/i in 1 to VV_TEST_MAX_REPLY_TEXT)
		test_target.text_var += "ж\"ы"
	var/raw_reply = world.Topic("vv=get&target=[test_uid]&var=text_var&key=[VV_TEST_KEY]", VV_TEST_LOCAL_ADDR)
	TEST_ASSERT(length(raw_reply) < VV_TEST_MAX_REPLY_BYTES, "a long text reply is [length(raw_reply)] bytes")
	reply = json_decode(raw_reply)
	TEST_ASSERT_EQUAL(length_char(reply["value"]), VV_TEST_MAX_REPLY_TEXT, "a long text was not cut")
	TEST_ASSERT(reply["truncated"], "a cut text is not flagged as cut")
	TEST_ASSERT(!findtext(raw_reply, test_uid), "a reply carries the target's UID")

/// Checks that a set writes a number, text or null over the same kind of value through the VV setter, and refuses anything else.
/datum/unit_test/world_topic_vv/set_value

/datum/unit_test/world_topic_vv/set_value/run_checks()
	var/list/reply = vv_set(test_uid, "number_var", "7.5", "num")
	TEST_ASSERT_EQUAL(test_target.number_var, 7.5, "number_var after a set: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["old_value"], 5, "old_value of the number set")
	TEST_ASSERT_EQUAL(reply["new_value"], 7.5, "new_value of the number set")
	TEST_ASSERT(test_target.datum_flags & DF_VAR_EDITED, "a set did not mark the target as var-edited")
	reply = vv_set(test_uid, "number_var", "-3", "num")
	TEST_ASSERT_EQUAL(test_target.number_var, -3, "number_var after a negative set: [json_encode(reply)]")
	reply = vv_set(test_uid, "text_var", "world", "text")
	TEST_ASSERT_EQUAL(test_target.text_var, "world", "text_var after a set: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(reply["old_value"], "hello", "old_value of the text set")
	reply = vv_set(test_uid, "null_var", "", "null")
	TEST_ASSERT(!reply["error"], "null over null was refused: [json_encode(reply)]")

	var/list/refused = list(
		list("text_var", "1", "num"),
		list("number_var", "abc", "text"),
		list("number_var", "", "null"),
		list("null_var", "1", "num"),
		list("null_var", "abc", "text"),
		list("null_var", "abc", "null"),
		list("list_var", "1", "num"),
		list("list_var", "", "null"),
		list("datum_var", "abc", "text"),
		list("path_var", "abc", "text"),
		list("number_var", "1", ""),
		list("number_var", "1", "NUM"),
		list("number_var", "1", "list"),
		list("number_var", "1", "path"),
		list("text_var", "abc", "Text"),
	)
	for(var/bad_number in list("5abc", " 5", "5 ", "1e999", "1e5", "nan", "inf", "-inf", "", "--1", "1.", ".5", "+5", "0x10", "1234567890123456"))
		refused += list(list("number_var", bad_number, "num"))
	var/long_text = ""
	for(var/i in 1 to VV_TEST_MAX_REPLY_TEXT + 1)
		long_text += "a"
	refused += list(list("text_var", long_text, "text"))
	for(var/list/case as anything in refused)
		reply = vv_set(test_uid, case[1], case[2], case[3])
		TEST_ASSERT(reply["error"], "set of [case[1]] to `[copytext(case[2], 1, 20)]` typed [case[3]] was accepted: [json_encode(reply)]")
	reply = call_vv("vv=set&target=[test_uid]&var=number_var&value=1&key=[VV_TEST_KEY]")
	TEST_ASSERT(reply["error"], "a set with no type was accepted: [json_encode(reply)]")
	reply = call_vv("vv=set&target=[test_uid]&var=number_var&value=1&value=2&type=num&key=[VV_TEST_KEY]")
	TEST_ASSERT(reply["error"], "a set with the value twice was accepted: [json_encode(reply)]")
	TEST_ASSERT_EQUAL(test_target.number_var, -3, "number_var after refused sets")
	TEST_ASSERT_EQUAL(test_target.text_var, "world", "text_var after refused sets")
	TEST_ASSERT_NULL(test_target.null_var, "null_var after refused sets")
	TEST_ASSERT_EQUAL(length(test_target.list_var), 3, "list_var after refused sets")
	TEST_ASSERT(istype(test_target.datum_var, /datum/world_topic_vv_test_target/inner), "datum_var after refused sets")

	CONFIG_SET(flag/topic_vv_set, FALSE)
	reply = vv_set(test_uid, "number_var", "9", "num")
	CONFIG_SET(flag/topic_vv_set, TRUE)
	TEST_ASSERT_EQUAL(reply["error"], "set is off in the config", "a set with the set flag off")
	TEST_ASSERT_EQUAL(test_target.number_var, -3, "number_var after a set with the set flag off")

/// Checks that the denied vars and types are refused, for read and set or for set only, and that the VV window's locked names are refused for set.
/datum/unit_test/world_topic_vv/deny

/datum/unit_test/world_topic_vv/deny/run_checks()
	var/list/reply
	for(var/var_name in list("client_ckey", "admin_password", "api_token", "webhook_url", "secret_word", "contact_email", "ip", "last_ips", "ip_address", "api_key", "fingerprintslast", "fingerprintshidden", "key_of_target", "lighter", "who_started_last_poll", "hidden_var", "key", "ckey", "computer_id", "lastKnownIP", "address", "last_ip", "last_id", "client", "mind", "geoip", "prefs", "holder", "ip_intel", "tgui_panel", "admins", "clients", "directory", "player_list", "jobban_keylist", "jobban_assoclist", "persistent_clients", "persistent_clients_by_ckey", "de_admins", "admin_mutes_assoc", "discord_manager", "vars", "type", "parent_type", "datum_protecting_flags", "unique_datum_id"))
		reply = vv_get(test_uid, var_name)
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a get of [var_name]: [json_encode(reply)]")
		reply = vv_set(test_uid, var_name, "1", "num")
		TEST_ASSERT(reply["error"], "a set of [var_name] was accepted: [json_encode(reply)]")

	for(var/var_name in list("skip_count", "monkey_count"))
		reply = vv_get(test_uid, var_name)
		TEST_ASSERT_EQUAL(reply["value"], 1, "a get of [var_name]: [json_encode(reply)]")

	for(var/var_name in list("href_token", "shutdown_shell_command", "log_directory", "admin_log", "round_id", "AdminProcCaller", "AdminProcCallCount", "LastAdminCalledTargetUID"))
		reply = vv_get("GLOB", var_name)
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a get of GLOB.[var_name]: [json_encode(reply)]")
		reply = vv_set("GLOB", var_name, "1", "num")
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of GLOB.[var_name]: [json_encode(reply)]")
	// Each set writes the value the var already holds, so a set let through by mistake changes nothing.
	reply = vv_set("GLOB", "master_mode", GLOB.master_mode, "text")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a text set of GLOB.master_mode: [json_encode(reply)]")
	reply = vv_set("GLOB", "panic_bunker_enabled", "[GLOB.panic_bunker_enabled ? 1 : 0]", "num")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a number set of GLOB.panic_bunker_enabled: [json_encode(reply)]")
	reply = vv_get("GLOB", "panic_bunker_enabled")
	TEST_ASSERT(!reply["error"], "a get of an unprotected GLOB var was refused: [json_encode(reply)]")
	reply = vv_get("SSblackbox", "sealed")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a get on SSblackbox: [json_encode(reply)]")
	reply = vv_set("SSticker", "ticker_going", "[SSticker.ticker_going]", "num")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of SSticker.ticker_going: [json_encode(reply)]")

	// Each refused set writes the value the var already holds, so a set let through by mistake changes nothing.
	for(var/var_name in list("loc", "x", "y", "z", "stat", "opened", "step_x", "datum_flags"))
		reply = vv_get(test_uid, var_name)
		TEST_ASSERT(!reply["error"], "a get of [var_name] was refused: [json_encode(reply)]")
		reply = vv_set(test_uid, var_name, "[test_target.vars[var_name]]", "num")
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of [var_name]: [json_encode(reply)]")

	for(var/var_name in list("state", "next_fire", "paused_ticks", "queued_time"))
		reply = vv_set("SSgarbage", var_name, "[SSgarbage.vars[var_name]]", "num")
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of SSgarbage.[var_name]: [json_encode(reply)]")
	for(var/var_name in list("current_state", "force_ending", "delay_end"))
		reply = vv_set("SSticker", var_name, "[SSticker.vars[var_name]]", "num")
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of SSticker.[var_name]: [json_encode(reply)]")
	reply = vv_set("Master", "sleep_delta", "[Master.sleep_delta]", "num")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of Master.sleep_delta: [json_encode(reply)]")

	var/obj/item/pen/pen = allocate(/obj/item/pen)
	var/pen_uid = pen.UID()
	reply = vv_get(pen_uid, "name")
	TEST_ASSERT_EQUAL(reply["value"], pen.name, "a get of an atom's name: [json_encode(reply)]")
	reply = vv_set(pen_uid, "name", pen.name, "text")
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a set on an atom: [json_encode(reply)]")

	var/datum/config_entry/comms_entry = config.entries_by_type[/datum/config_entry/string/comms_password]
	var/datum/config_entry/vv_key_entry = config.entries_by_type[/datum/config_entry/string/topic_vv_key]
	var/datum/ipintel/intel = new()
	var/datum/http_request/request = new()
	var/list/denied_reads = list()
	denied_reads[comms_entry.UID()] = "config_entry_value"
	denied_reads[vv_key_entry.UID()] = "config_entry_value"
	denied_reads[config.UID()] = "hiding_entries_by_type"
	denied_reads[intel.UID()] = "ip"
	denied_reads[request.UID()] = "url"
	for(var/uid, var_name in denied_reads)
		reply = vv_get(uid, var_name)
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a get of [var_name] on a denied type: [json_encode(reply)]")
	qdel(intel)
	qdel(request)

	var/datum/world_topic_handler/vv/handler = new()
	var/list/read_denied_types = handler.read_denied_types
	var/list/set_denied_types = handler.set_denied_types
	var/list/glob_denied_vars = handler.glob_denied_vars
	qdel(handler)
	// The protected list is filled only where GLOBAL_PROTECT takes effect; there it must match the handler's own list.
	for(var/protected_name in GLOB.gvars_datum_protected_varlist)
		TEST_ASSERT(glob_denied_vars[protected_name], "GLOB.[protected_name] is protected but not in the handler's GLOB deny list")
	// A misspelt name would deny nothing.
	for(var/denied_name in glob_denied_vars)
		TEST_ASSERT(denied_name in GLOB.vars, "The handler's GLOB deny list names [denied_name], which GLOB doesn't have")
	for(var/denied_type in list(/datum/admins, /datum/preferences, /datum/geoip_data, /datum/ipintel, /datum/http_request, /datum/db_query, /datum/config_entry, /datum/controller/configuration, /datum/controller/subsystem/donations, /datum/controller/subsystem/blackbox))
		TEST_ASSERT(read_denied_types[denied_type], "[denied_type] is not denied for read")
	for(var/denied_type in list(/atom, /datum/controller/master, /datum/controller/subsystem/admin_verbs, /datum/admin_verb, /datum/tgs_api, /datum/controller/subsystem/ticker, /datum/controller/global_vars))
		TEST_ASSERT(set_denied_types[denied_type], "[denied_type] is not denied for set")

/// Checks that the subsystem vars the MC schedules by are refused for set, and that another subsystem var is set.
/datum/unit_test/world_topic_vv/subsystem_set

/datum/unit_test/world_topic_vv/subsystem_set/run_checks()
	var/old_datum_flags = SSgarbage.datum_flags
	var/old_highest_del_ms = SSgarbage.highest_del_ms
	var/list/old_values = list()
	var/list/replies = list()
	// Each set writes the value the var already holds, so a set let through by mistake changes nothing.
	for(var/var_name in list("ss_flags", "wait", "runlevels"))
		old_values[var_name] = SSgarbage.vars[var_name]
		replies[var_name] = vv_set("SSgarbage", var_name, "[SSgarbage.vars[var_name]]", "num")
	var/list/inert_reply = vv_set("SSgarbage", "highest_del_ms", "[SSgarbage.highest_del_ms]", "num")
	SSgarbage.datum_flags = old_datum_flags
	// The set went through text, which keeps 6 significant digits.
	SSgarbage.highest_del_ms = old_highest_del_ms

	for(var/var_name in replies)
		var/list/reply = replies[var_name]
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a set of SSgarbage.[var_name]: [json_encode(reply)]")
		TEST_ASSERT_EQUAL(SSgarbage.vars[var_name], old_values[var_name], "SSgarbage.[var_name] after a refused set")
	TEST_ASSERT(!inert_reply["error"], "a set of SSgarbage.highest_del_ms was refused: [json_encode(inert_reply)]")

/// Checks that vars holding a player's ckey under names the secret-name pattern can't match are refused for read, and their value reaches no reply or log.
/datum/unit_test/world_topic_vv/identity_read

/datum/unit_test/world_topic_vv/identity_read/run_checks()
	var/list/reply
	for(var/var_name in list("response_user", "host", "chosen_admin_name"))
		reply = vv_get(test_uid, var_name)
		TEST_ASSERT_EQUAL(reply["error"], "denied", "a get of [var_name]: [json_encode(reply)]")

	var/datum/ticket_response/response = new("vv test", VV_TEST_CKEY)
	reply = vv_get(response.UID(), "response_user")
	qdel(response)
	TEST_ASSERT_EQUAL(reply["error"], "denied", "a get of a ticket response's response_user: [json_encode(reply)]")
	for(var/raw_reply in raw_replies)
		TEST_ASSERT(!findtext(raw_reply, VV_TEST_CKEY), "a reply has the ticket response's ckey: [raw_reply]")
	for(var/line in GLOB.admin_log)
		TEST_ASSERT(!findtext(line, VV_TEST_CKEY), "admin log line has the ticket response's ckey: [line]")

/// Checks that a set is refused on any target other than a subsystem, and that such a target is still read.
/datum/unit_test/world_topic_vv/set_scope

/datum/unit_test/world_topic_vv/set_scope/run_checks()
	var/datum/world_topic_vv_test_unlisted/unlisted = new()
	var/unlisted_uid = unlisted.UID()
	var/list/get_reply = vv_get(unlisted_uid, "number_var")
	var/list/set_reply = vv_set(unlisted_uid, "number_var", "6", "num")
	var/number_after = unlisted.number_var
	qdel(unlisted)

	TEST_ASSERT_EQUAL(get_reply["value"], 5, "a get on a type the topic never sets: [json_encode(get_reply)]")
	TEST_ASSERT_EQUAL(set_reply["error"], "denied", "a set on a type the topic never sets: [json_encode(set_reply)]")
	TEST_ASSERT_EQUAL(number_after, 5, "number_var after a refused set on a type the topic never sets")

/// Checks that gets and sets are written to the admin log with their values, text encoded and cut, and that no reply or log line has a key.
/datum/unit_test/world_topic_vv/log

/datum/unit_test/world_topic_vv/log/run_checks()
	vv_get(test_uid, "number_var")
	vv_set(test_uid, "number_var", "8", "num")
	vv_set(test_uid, "text_var", "<b>bold</b>", "text")
	var/long_text = ""
	for(var/i in 1 to VV_TEST_MAX_LOG_TEXT + 1)
		long_text += "a"
	vv_set(test_uid, "text_var", long_text, "text")
	vv_set(test_uid, "text_var", "line1\nline2[ascii2text(13)]line3", "text")
	call_vv("vv=get&target=[test_uid]&var=number_var&key=wrong_[VV_TEST_KEY]")
	call_vv("vv=get&target=[test_uid]&var=number_var&key=[VV_TEST_COMMS_KEY]")
	call_vv("vv=get&target=[test_uid]&var=number_var&key=[VV_TEST_KEY]", VV_TEST_REMOTE_ADDR)

	var/target_name = "[/datum/world_topic_vv_test_target]"
	var/list/expected_lines = list(
		"World topic vv from [VV_TEST_LOCAL_ADDR] read [target_name].number_var = 5",
		"World topic vv from [VV_TEST_LOCAL_ADDR] set [target_name].number_var from 5 to 8.",
		"World topic vv from [VV_TEST_LOCAL_ADDR] set [target_name].text_var from \"hello\" to \"&lt;b&gt;bold&lt;/b&gt;\".",
		"World topic vv from [VV_TEST_LOCAL_ADDR] set [target_name].text_var from \"&lt;b&gt;bold&lt;/b&gt;\" to \"[copytext(long_text, 1, VV_TEST_MAX_LOG_TEXT + 1)]\" (cut).",
		"World topic vv from [VV_TEST_LOCAL_ADDR] refused: bad key",
		"World topic vv called from [VV_TEST_REMOTE_ADDR]",
	)
	for(var/line in expected_lines)
		TEST_ASSERT(line in GLOB.admin_log, "admin log has no `[line]`")
	var/escaped_found = FALSE
	for(var/line in GLOB.admin_log)
		if(findtext(line, "to \"line1\\nline2\\rline3\"."))
			escaped_found = TRUE
		if(findtext(line, "World topic vv"))
			TEST_ASSERT(!findtext(line, "\n") && !findtext(line, ascii2text(13)), "vv admin log line has a line break: [line]")
		TEST_ASSERT(!findtext(line, VV_TEST_KEY), "admin log line has the vv key: [line]")
		TEST_ASSERT(!findtext(line, VV_TEST_COMMS_KEY), "admin log line has the comms key: [line]")
		TEST_ASSERT(!findtext(line, test_uid), "admin log line has the target's UID: [line]")
	TEST_ASSERT(escaped_found, "admin log has no set of text_var with its line breaks escaped")
	TEST_ASSERT(!findtext(file2text(GLOB.world_game_log), VV_TEST_KEY), "the game log has the vv key")
	for(var/raw_reply in raw_replies)
		TEST_ASSERT(!findtext(raw_reply, VV_TEST_KEY), "a reply has the vv key: [raw_reply]")
		TEST_ASSERT(!findtext(raw_reply, VV_TEST_COMMS_KEY), "a reply has the comms key: [raw_reply]")

#undef VV_TEST_LOCAL_ADDR
#undef VV_TEST_REMOTE_ADDR
#undef VV_TEST_KEY
#undef VV_TEST_COMMS_KEY
#undef VV_TEST_MAX_REPLY_BYTES
#undef VV_TEST_MAX_REPLY_TEXT
#undef VV_TEST_MAX_LOG_TEXT
#undef VV_TEST_CKEY
