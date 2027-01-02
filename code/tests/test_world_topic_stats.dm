/// The only address the stats topics answer.
#define TOPIC_TEST_LOCAL_ADDR "127.0.0.1"
/// An address the stats topics refuse.
#define TOPIC_TEST_REMOTE_ADDR "10.0.0.2"
/// The comms key set while the test runs.
#define TOPIC_TEST_KEY "world_topic_stats_test_key"
/// A topic reply has to fit the 16-bit length field of a BYOND topic reply, with room to spare.
#define TOPIC_TEST_MAX_REPLY_BYTES (60 * 1024)
/// Most failing types a gcstats reply lists.
#define TOPIC_TEST_TOP_TYPES 50
/// Lowest value gchunt accepts.
#define TOPIC_TEST_HUNT_LOWEST 0
/// Highest value gchunt accepts.
#define TOPIC_TEST_HUNT_HIGHEST 10
/// Lowest value gchunt's clientchecks parameter accepts.
#define TOPIC_TEST_CLIENT_CHECKS_LOWEST 0
/// Highest value gchunt's clientchecks parameter accepts.
#define TOPIC_TEST_CLIENT_CHECKS_HIGHEST 10
/// Reply fields of tracy=status.
#define TOPIC_TEST_TRACY_STATUS_FIELDS list("running", "used", "running_seconds", "stops_in_seconds")

/// Checks the mcstats, gcstats, gchunt, tracy and windstats world topics: their replies, the address and key checks, and the values gchunt and tracy accept.
/datum/unit_test/world_topic_stats
	/// Handlers that answer only the local address.
	var/static/list/localhost_handlers = list(
		/datum/world_topic_handler/mcstats,
		/datum/world_topic_handler/gcstats,
		/datum/world_topic_handler/tracy,
		/datum/world_topic_handler/windstats,
		#ifdef LIVE_REFERENCE_HUNT
		/datum/world_topic_handler/gchunt,
		#endif
	)

/datum/unit_test/world_topic_stats/Run()
	var/old_comms_password = CONFIG_GET(string/comms_password)
	var/list/old_spam_handlers = GLOB.world_topic_spam_prevention_handlers.Copy()
	#ifdef LIVE_REFERENCE_HUNT
	var/old_max_hunted_types = SSgarbage.max_hunted_types
	var/old_max_client_checks = SSgarbage.max_client_checks
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	CONFIG_SET(flag/live_reference_hunt, FALSE)
	#endif
	CONFIG_SET(string/comms_password, TOPIC_TEST_KEY)

	check_localhost_flags()
	check_mcstats()
	check_gcstats()
	check_tracy()
	check_windstats()
	#ifdef LIVE_REFERENCE_HUNT
	check_gchunt()
	#endif
	check_admin_log()

	CONFIG_SET(string/comms_password, old_comms_password)
	GLOB.world_topic_spam_prevention_handlers = old_spam_handlers
	#ifdef LIVE_REFERENCE_HUNT
	SSgarbage.max_hunted_types = old_max_hunted_types
	SSgarbage.max_client_checks = old_max_client_checks
	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	#endif

/// Calls world/Topic as a request from `addr` would, without the spam lockout of earlier calls in this test.
/datum/unit_test/world_topic_stats/proc/call_topic(query, addr)
	GLOB.world_topic_spam_prevention_handlers -= addr
	return world.Topic(query, addr)

/// Fails unless `query` without the key, with a wrong key, or from another address returns an error.
/datum/unit_test/world_topic_stats/proc/check_refused(query)
	var/list/reply = json_decode(call_topic("[query]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_REMOTE_ADDR))
	TEST_ASSERT_EQUAL(reply["error"], "Address not allowed", "[query] from [TOPIC_TEST_REMOTE_ADDR]")
	reply = json_decode(call_topic(query, TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "[query] without the key")
	reply = json_decode(call_topic("[query]&key=wrong_[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "[query] with a wrong key")

/// Fails if a handler other than the stats topics requires the local address.
/datum/unit_test/world_topic_stats/proc/check_localhost_flags()
	for(var/datum/world_topic_handler/handler_type as anything in subtypesof(/datum/world_topic_handler))
		// vv has its own key instead of the comms key; test_world_topic_vv.dm checks it.
		if(handler_type == /datum/world_topic_handler/vv)
			continue
		// test_world_topic_listcensus.dm checks listcensus, whose start runs a census in the background.
		if(handler_type == /datum/world_topic_handler/listcensus)
			continue
		var/expected = (handler_type in localhost_handlers)
		TEST_ASSERT_EQUAL(!!initial(handler_type.requires_localhost), expected, "requires_localhost of [handler_type]")
		if(expected)
			TEST_ASSERT(initial(handler_type.requires_commskey), "[handler_type] does not require the comms key")

/// Checks the mcstats reply fields and logs its size.
/datum/unit_test/world_topic_stats/proc/check_mcstats()
	var/raw_reply = call_topic("mcstats&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR)
	TEST_ASSERT(istext(raw_reply), "mcstats returned [raw_reply]")
	log_world("world_topic_stats: mcstats reply is [length(raw_reply)] bytes")
	TEST_ASSERT(length(raw_reply) < TOPIC_TEST_MAX_REPLY_BYTES, "mcstats reply is [length(raw_reply)] bytes")
	var/list/stats = json_decode(raw_reply)
	for(var/field in list("time_dilation_current", "time_dilation_avg_fast", "time_dilation_avg", "time_dilation_avg_slow", "cpu", "map_cpu", "tick_usage", "time", "tickdrift", "iteration", "subsystems", "last_subsystem", "input_current", "input_slow"))
		TEST_ASSERT(field in stats, "mcstats reply has no [field]: [raw_reply]")
	var/list/subsystems = stats["subsystems"]
	TEST_ASSERT_EQUAL(length(subsystems), length(Master.subsystems), "mcstats subsystem count")
	for(var/list/entry as anything in subsystems)
		for(var/field in list("name", "wait", "can_fire", "ss_flags", "state", "metrics"))
			TEST_ASSERT(field in entry, "mcstats subsystem entry has no [field]: [json_encode(entry)]")
		var/list/metrics = entry["metrics"]
		TEST_ASSERT(islist(metrics) && !isnull(metrics["cost"]) && islist(metrics["custom"]), "mcstats metrics of [entry["name"]]: [json_encode(metrics)]")
	check_refused("mcstats")

/// Checks the gcstats reply fields, with more failing types added for the call than the reply lists, and logs its size.
/datum/unit_test/world_topic_stats/proc/check_gcstats()
	var/most_failures = 0
	for(var/path in SSgarbage.items)
		var/datum/qdel_item/item = SSgarbage.items[path]
		most_failures = max(most_failures, item.failures)
	var/list/fake_types = typesof(/obj/item).Copy(1, TOPIC_TEST_TOP_TYPES + 2)
	var/list/old_items = list()
	var/fake_failures = most_failures + length(fake_types)
	for(var/fake_type in fake_types)
		old_items[fake_type] = SSgarbage.items[fake_type]
		var/datum/qdel_item/fake_item = new(fake_type)
		fake_item.failures = fake_failures
		fake_item.qdels = fake_failures
		SSgarbage.items[fake_type] = fake_item
		fake_failures--
	var/raw_reply = call_topic("gcstats&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR)
	for(var/fake_type in fake_types)
		if(old_items[fake_type])
			SSgarbage.items[fake_type] = old_items[fake_type]
		else
			SSgarbage.items -= fake_type

	TEST_ASSERT(istext(raw_reply), "gcstats returned [raw_reply]")
	log_world("world_topic_stats: gcstats reply is [length(raw_reply)] bytes")
	TEST_ASSERT(length(raw_reply) < TOPIC_TEST_MAX_REPLY_BYTES, "gcstats reply is [length(raw_reply)] bytes")
	var/list/stats = json_decode(raw_reply)
	for(var/field in list("queues", "totaldels", "totalgcs", "delslasttick", "gcedlasttick", "failing_types"))
		TEST_ASSERT(field in stats, "gcstats reply has no [field]: [raw_reply]")
	var/list/queues = stats["queues"]
	TEST_ASSERT_EQUAL(length(queues), GC_QUEUE_COUNT, "gcstats queue count")
	var/list/failing_types = stats["failing_types"]
	TEST_ASSERT_EQUAL(length(failing_types), TOPIC_TEST_TOP_TYPES, "gcstats failing type count")
	var/list/top_entry = failing_types[1]
	TEST_ASSERT_EQUAL(top_entry["type"], "[fake_types[1]]", "gcstats top failing type")
	TEST_ASSERT_EQUAL(top_entry["failures"], most_failures + length(fake_types), "gcstats top failing type failures")
	for(var/entry_index in 2 to length(failing_types))
		var/list/previous_entry = failing_types[entry_index - 1]
		var/list/entry = failing_types[entry_index]
		TEST_ASSERT(previous_entry["failures"] >= entry["failures"], "gcstats failing types are not sorted by failures: [json_encode(failing_types)]")
	for(var/field in list("qdels", "hard_deletes", "hard_delete_time"))
		TEST_ASSERT(field in top_entry, "gcstats failing type entry has no [field]: [json_encode(top_entry)]")
	#ifdef LIVE_REFERENCE_HUNT
	var/list/hunt = stats["hunt"]
	TEST_ASSERT(islist(hunt), "gcstats reply has no hunt: [raw_reply]")
	for(var/field in list("enabled", "max_hunted_types", "hunted_types", "searching", "searched_type", "pending_hunts", "last_hunt_end"))
		TEST_ASSERT(field in hunt, "gcstats hunt has no [field]: [json_encode(hunt)]")
	TEST_ASSERT_EQUAL(hunt["enabled"], FALSE, "gcstats enabled with the hunt off in the config")
	TEST_ASSERT_EQUAL(hunt["max_hunted_types"], SSgarbage.max_hunted_types, "gcstats max_hunted_types")
	#endif
	check_refused("gcstats")

/// Checks the tracy status reply, that tracy refuses bad actions and minutes without starting a capture, and that a failed stop is tried again. It never starts a capture.
/datum/unit_test/world_topic_stats/proc/check_tracy()
	TEST_ASSERT(!GLOB.profiler_enabled, "a byond-tracy capture is running before the test")
	var/raw_reply = call_topic("tracy=status&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR)
	var/list/status = json_decode(raw_reply)
	for(var/field in TOPIC_TEST_TRACY_STATUS_FIELDS)
		TEST_ASSERT(field in status, "tracy=status reply has no [field]: [raw_reply]")
	TEST_ASSERT_EQUAL(status["running"], FALSE, "tracy=status running")
	TEST_ASSERT_NULL(status["stops_in_seconds"], "tracy=status stops_in_seconds")

	var/list/reply = json_decode(call_topic("tracy=stop&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT_EQUAL(reply["error"], "no capture is running", "tracy=stop with no capture")

	for(var/refused in list("tracy=go", "tracy=START", "tracy=start&tracy=stop", "tracy=start&minutes=0", "tracy=start&minutes=11", "tracy=start&minutes=abc", "tracy=start&minutes=1.5", "tracy=start&minutes=-1", "tracy=start&minutes=100", "tracy=start&minutes=5&minutes=6"))
		reply = json_decode(call_topic("[refused]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
		TEST_ASSERT(reply["error"], "[refused] was accepted: [json_encode(reply)]")
	TEST_ASSERT(!GLOB.profiler_enabled, "a refused tracy call started a capture")
	TEST_ASSERT(!GLOB.tracy_capture_used, "a refused tracy call marked the capture as used")

	// Both guards answer before the library is called, so these starts never reach it.
	GLOB.profiler_enabled = TRUE
	reply = json_decode(call_topic("tracy=start&minutes=1&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	GLOB.profiler_enabled = FALSE
	TEST_ASSERT_EQUAL(reply["error"], "a capture is already running", "tracy=start while a capture runs")
	GLOB.tracy_capture_used = TRUE
	reply = json_decode(call_topic("tracy=start&minutes=1&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	GLOB.tracy_capture_used = FALSE
	TEST_ASSERT_EQUAL(reply["error"], "a capture already ran in this process; the next one can start after the server restarts", "tracy=start after a capture ran")

	check_refused("tracy=status")

	// The test runs without the profiler library, so the stop fails: the capture keeps its start and gets a new stop timer.
	GLOB.profiler_enabled = TRUE
	var/started_at = REALTIMEOFDAY
	GLOB.tracy_topic_started_at = started_at
	var/before_stop = REALTIMEOFDAY
	var/failure = tracy_topic_stop("world_topic_stats test")
	var/retry_timer = GLOB.tracy_topic_stop_timer
	var/datum/timedevent/retry_event = SStimer.timer_id_dict[retry_timer]
	var/retry_wait = retry_event?.wait
	var/retry_real_time = retry_event && (retry_event.flags & TIMER_CLIENT_TIME)
	var/retry_at = GLOB.tracy_topic_stop_at
	var/kept_started_at = GLOB.tracy_topic_started_at
	deltimer(retry_timer)
	GLOB.tracy_topic_stop_timer = null
	GLOB.tracy_topic_stop_at = null
	GLOB.tracy_topic_started_at = null
	GLOB.profiler_enabled = FALSE
	TEST_ASSERT(failure, "tracy_topic_stop reported success without the profiler library")
	TEST_ASSERT(retry_timer, "a failed tracy stop set no retry timer")
	TEST_ASSERT(retry_at >= before_stop + 1 MINUTES, "a failed tracy stop set its retry time [retry_at - before_stop] ds ahead")
	TEST_ASSERT_EQUAL(retry_wait, 1 MINUTES, "a failed tracy stop retries after the wrong wait")
	TEST_ASSERT(retry_real_time, "a failed tracy stop retries on game time, which stalls while the server lags")
	TEST_ASSERT_EQUAL(kept_started_at, started_at, "a failed tracy stop lost the capture start")
	check_tracy_verb_bookkeeping()

/// Checks the bookkeeping prof_init() and prof_stop() do once the library call succeeds: after prof_mark_started() and prof_mark_stopped(), tracy=start is refused and the topic's stop timer is gone. The library calls themselves need the library, so the test never makes them.
/datum/unit_test/world_topic_stats/proc/check_tracy_verb_bookkeeping()
	for(var/answer in list("0", "./data/profiler/1798326146423.utracy"))
		TEST_ASSERT(prof_init_succeeded(answer), "init answer '[answer]' does not count as started")
	for(var/answer in list(null, "", "already initialized", "byond_tracy: ./data/profiler/1.utracy: denied"))
		TEST_ASSERT(!prof_init_succeeded(answer), "init answer '[answer]' counts as started")
	for(var/answer in list("0", "no capture is running"))
		TEST_ASSERT(prof_destroy_succeeded(answer), "destroy answer '[answer]' does not count as stopped")
	for(var/answer in list(null, "", "writer thread panicked"))
		TEST_ASSERT(!prof_destroy_succeeded(answer), "destroy answer '[answer]' counts as stopped")

	prof_mark_started("./data/profiler/1798326146423.utracy")
	var/running_after_path = GLOB.profiler_enabled
	var/used_after_path = GLOB.tracy_capture_used
	prof_mark_stopped()
	GLOB.tracy_capture_used = FALSE

	prof_mark_started("0")
	var/used_after_start = GLOB.tracy_capture_used
	var/running_after_start = GLOB.profiler_enabled
	GLOB.tracy_topic_started_at = REALTIMEOFDAY
	GLOB.tracy_topic_stop_at = GLOB.tracy_topic_started_at + 5 MINUTES
	var/stop_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(tracy_topic_auto_stop)), 5 MINUTES, TIMER_CLIENT_TIME | TIMER_STOPPABLE)
	GLOB.tracy_topic_stop_timer = stop_timer
	prof_mark_stopped()
	var/timer_ref_left = GLOB.tracy_topic_stop_timer
	var/started_at_left = GLOB.tracy_topic_started_at
	var/list/status = tracy_topic_status()
	var/timer_left = !!SStimer.timer_id_dict[stop_timer]
	var/list/reply
	// Without the mark, tracy=start would call the library.
	if(GLOB.tracy_capture_used)
		reply = json_decode(call_topic("tracy=start&minutes=1&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	deltimer(stop_timer)
	GLOB.tracy_topic_stop_timer = null
	GLOB.tracy_topic_stop_at = null
	GLOB.tracy_topic_started_at = null
	GLOB.tracy_capture_used = FALSE
	GLOB.profiler_enabled = FALSE

	TEST_ASSERT(running_after_path, "prof_mark_started() did not mark a capture with a file path as running")
	TEST_ASSERT(!used_after_path, "prof_mark_started() blocks a second capture of a library that can start one")
	TEST_ASSERT(running_after_start, "prof_mark_started() did not mark the capture as running")
	TEST_ASSERT(used_after_start, "prof_mark_started() did not mark the capture as used, so tracy=start would call the library again")
	TEST_ASSERT_EQUAL(status["running"], FALSE, "tracy=status running after prof_mark_stopped()")
	TEST_ASSERT_NULL(status["stops_in_seconds"], "tracy=status stops_in_seconds after prof_mark_stopped()")
	TEST_ASSERT_NULL(status["running_seconds"], "tracy=status running_seconds after prof_mark_stopped()")
	TEST_ASSERT(!timer_left, "prof_mark_stopped() left the topic's stop timer")
	TEST_ASSERT_NULL(timer_ref_left, "prof_mark_stopped() kept tracy_topic_stop_timer")
	TEST_ASSERT_NULL(started_at_left, "prof_mark_stopped() kept tracy_topic_started_at")
	TEST_ASSERT_EQUAL(reply?["error"], "a capture already ran in this process; the next one can start after the server restarts", "tracy=start after the verbs started and stopped a capture")

/// Checks that windstats returns the subsystem's histogram so far, and logs its size.
/datum/unit_test/world_topic_stats/proc/check_windstats()
	var/raw_reply = call_topic("windstats&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR)
	TEST_ASSERT(istext(raw_reply), "windstats returned [raw_reply]")
	log_world("world_topic_stats: windstats reply is [length(raw_reply)] bytes")
	TEST_ASSERT(length(raw_reply) < TOPIC_TEST_MAX_REPLY_BYTES, "windstats reply is [length(raw_reply)] bytes")
	var/list/stats = json_decode(raw_reply)
	for(var/field in list("reason", "samples", "samples_skipped", "samples_cut", "cost_budget_ms", "windy_total", "windy_max", "windy_counts_since_last", "tiles_read", "tiles_stale_air", "tiles_by_dir", "cost_ms_avg", "cost_ms_max", "bin_edges", "flow", "flow_x_air"))
		TEST_ASSERT(field in stats, "windstats reply has no [field]: [raw_reply]")
	TEST_ASSERT_EQUAL(stats["reason"], "topic", "windstats reason")
	TEST_ASSERT_EQUAL(stats["samples"], SSwind_histogram.histogram.samples, "windstats samples")
	TEST_ASSERT_EQUAL(length(stats["flow"]), length(GLOB.windhist_dir_labels), "windstats |flow| histograms")
	check_refused("windstats")

#ifdef LIVE_REFERENCE_HUNT
/// Checks that gchunt changes nothing with the hunt off in the config; with it on, that it sets SSgarbage.max_hunted_types to an integer in range and refuses anything else.
/datum/unit_test/world_topic_stats/proc/check_gchunt()
	var/max_before = SSgarbage.max_hunted_types
	var/list/off_reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_HIGHEST]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT_EQUAL(off_reply["error"], "hunt off", "gchunt with the hunt off in the config")
	TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, max_before, "max_hunted_types after gchunt with the hunt off in the config")

	CONFIG_SET(flag/live_reference_hunt, TRUE)
	var/list/stats = json_decode(call_topic("gcstats&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	var/list/hunt = stats["hunt"]
	TEST_ASSERT_EQUAL(hunt["enabled"], TRUE, "gcstats enabled with the hunt on in the config")
	for(var/accepted in list(TOPIC_TEST_HUNT_HIGHEST, TOPIC_TEST_HUNT_LOWEST, TOPIC_TEST_HUNT_HIGHEST))
		var/list/reply = json_decode(call_topic("gchunt=[accepted]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
		TEST_ASSERT(reply["success"], "gchunt=[accepted] was refused: [json_encode(reply)]")
		TEST_ASSERT_EQUAL(reply["new_value"], accepted, "gchunt=[accepted] new_value")
		TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, accepted, "max_hunted_types after gchunt=[accepted]")

	for(var/refused in list("[TOPIC_TEST_HUNT_HIGHEST + 1]", "[TOPIC_TEST_HUNT_LOWEST - 1]", "abc", "", "1.5", "5abc", "1e1", "+5", " 5", "100"))
		var/list/reply = json_decode(call_topic("gchunt=[url_encode(refused)]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
		TEST_ASSERT(reply["error"], "gchunt=[refused] was accepted: [json_encode(reply)]")
		TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, TOPIC_TEST_HUNT_HIGHEST, "max_hunted_types after gchunt=[refused]")

	var/list/reply = json_decode(call_topic("gchunt=1&gchunt=2&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT(reply["error"], "gchunt given twice was accepted: [json_encode(reply)]")
	check_refused("gchunt=1")
	TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, TOPIC_TEST_HUNT_HIGHEST, "max_hunted_types after refused gchunt calls")
	check_gchunt_client_checks()

/// Checks the optional clientchecks parameter of gchunt: it sets SSgarbage.max_client_checks to an integer in range, and a refused value changes neither limit.
/datum/unit_test/world_topic_stats/proc/check_gchunt_client_checks()
	var/client_checks_before = SSgarbage.max_client_checks
	var/list/plain_reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_HIGHEST]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT(plain_reply["success"], "gchunt without clientchecks was refused: [json_encode(plain_reply)]")
	TEST_ASSERT(!("new_client_checks" in plain_reply), "gchunt without clientchecks replied new_client_checks")
	TEST_ASSERT_EQUAL(SSgarbage.max_client_checks, client_checks_before, "max_client_checks after gchunt without clientchecks")

	for(var/accepted in list(TOPIC_TEST_CLIENT_CHECKS_HIGHEST, TOPIC_TEST_CLIENT_CHECKS_LOWEST, TOPIC_TEST_CLIENT_CHECKS_HIGHEST))
		var/list/reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_LOWEST]&clientchecks=[accepted]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
		TEST_ASSERT(reply["success"], "clientchecks=[accepted] was refused: [json_encode(reply)]")
		TEST_ASSERT_EQUAL(reply["new_client_checks"], accepted, "clientchecks=[accepted] new_client_checks")
		TEST_ASSERT_EQUAL(SSgarbage.max_client_checks, accepted, "max_client_checks after clientchecks=[accepted]")
	var/list/stats = json_decode(call_topic("gcstats&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	var/list/hunt = stats["hunt"]
	TEST_ASSERT_EQUAL(hunt["max_client_checks"], TOPIC_TEST_CLIENT_CHECKS_HIGHEST, "gcstats max_client_checks")

	for(var/refused in list("[TOPIC_TEST_CLIENT_CHECKS_HIGHEST + 1]", "[TOPIC_TEST_CLIENT_CHECKS_LOWEST - 1]", "abc", "", "1.5", "+5", " 5", "100"))
		var/list/reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_HIGHEST]&clientchecks=[url_encode(refused)]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
		TEST_ASSERT(reply["error"], "clientchecks=[refused] was accepted: [json_encode(reply)]")
		TEST_ASSERT_EQUAL(SSgarbage.max_client_checks, TOPIC_TEST_CLIENT_CHECKS_HIGHEST, "max_client_checks after clientchecks=[refused]")
		TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, TOPIC_TEST_HUNT_LOWEST, "max_hunted_types after clientchecks=[refused]")
	var/list/twice_reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_HIGHEST]&clientchecks=1&clientchecks=2&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT(twice_reply["error"], "clientchecks given twice was accepted: [json_encode(twice_reply)]")
	TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, TOPIC_TEST_HUNT_LOWEST, "max_hunted_types after clientchecks given twice")
	TEST_ASSERT_EQUAL(SSgarbage.max_client_checks, TOPIC_TEST_CLIENT_CHECKS_HIGHEST, "max_client_checks after clientchecks given twice")

	var/list/bad_types_reply = json_decode(call_topic("gchunt=[TOPIC_TEST_HUNT_HIGHEST + 1]&clientchecks=[TOPIC_TEST_CLIENT_CHECKS_LOWEST]&key=[TOPIC_TEST_KEY]", TOPIC_TEST_LOCAL_ADDR))
	TEST_ASSERT(bad_types_reply["error"], "a refused gchunt with a valid clientchecks was accepted: [json_encode(bad_types_reply)]")
	TEST_ASSERT_EQUAL(SSgarbage.max_hunted_types, TOPIC_TEST_HUNT_LOWEST, "max_hunted_types after a refused gchunt with a valid clientchecks")
	TEST_ASSERT_EQUAL(SSgarbage.max_client_checks, TOPIC_TEST_CLIENT_CHECKS_HIGHEST, "max_client_checks after a refused gchunt with a valid clientchecks")
#endif

/// Fails unless every stats topic call was written to the admin log file, only calls from another address reached the admin log window, and no admin log line has the key.
/datum/unit_test/world_topic_stats/proc/check_admin_log()
	var/game_log = CONFIG_GET(flag/log_admin) ? file2text(GLOB.world_game_log) : null
	for(var/datum/world_topic_handler/handler_type as anything in localhost_handlers)
		var/local_line = "World topic [initial(handler_type.topic_key)] called from [TOPIC_TEST_LOCAL_ADDR]"
		TEST_ASSERT(!(local_line in GLOB.admin_log), "the admin log window has `[local_line]`")
		if(game_log)
			TEST_ASSERT(findtext(game_log, local_line), "the game log has no `[local_line]`")
		TEST_ASSERT("World topic [initial(handler_type.topic_key)] called from [TOPIC_TEST_REMOTE_ADDR]" in GLOB.admin_log, "admin log has no call of [handler_type] from [TOPIC_TEST_REMOTE_ADDR]")
	#ifdef LIVE_REFERENCE_HUNT
	var/expected_change = "World topic gchunt from [TOPIC_TEST_LOCAL_ADDR] changed SSgarbage.max_hunted_types from [TOPIC_TEST_HUNT_LOWEST] to [TOPIC_TEST_HUNT_HIGHEST]."
	TEST_ASSERT(expected_change in GLOB.admin_log, "admin log has no `[expected_change]`")
	var/expected_client_change = "World topic gchunt from [TOPIC_TEST_LOCAL_ADDR] changed SSgarbage.max_client_checks from [TOPIC_TEST_CLIENT_CHECKS_LOWEST] to [TOPIC_TEST_CLIENT_CHECKS_HIGHEST]."
	TEST_ASSERT(expected_client_change in GLOB.admin_log, "admin log has no `[expected_client_change]`")
	#endif
	for(var/line in GLOB.admin_log)
		TEST_ASSERT(!findtext(line, TOPIC_TEST_KEY), "admin log line has the comms key: [line]")

#undef TOPIC_TEST_LOCAL_ADDR
#undef TOPIC_TEST_REMOTE_ADDR
#undef TOPIC_TEST_KEY
#undef TOPIC_TEST_MAX_REPLY_BYTES
#undef TOPIC_TEST_TOP_TYPES
#undef TOPIC_TEST_HUNT_LOWEST
#undef TOPIC_TEST_HUNT_HIGHEST
#undef TOPIC_TEST_CLIENT_CHECKS_LOWEST
#undef TOPIC_TEST_CLIENT_CHECKS_HIGHEST
#undef TOPIC_TEST_TRACY_STATUS_FIELDS
