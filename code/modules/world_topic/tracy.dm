/// Fewest minutes a capture started by [/datum/world_topic_handler/tracy] runs before it stops by itself.
#define TRACY_TOPIC_MIN_MINUTES 1
/// Most minutes a capture started by [/datum/world_topic_handler/tracy] runs before it stops by itself.
#define TRACY_TOPIC_MAX_MINUTES 10
/// Minutes a capture runs when the start call names none.
#define TRACY_TOPIC_DEFAULT_MINUTES 5
/// How long after a failed stop the stop is tried again.
#define TRACY_TOPIC_STOP_RETRY (1 MINUTES)

/// The timer that stops a capture started through the tracy world topic.
GLOBAL_VAR(tracy_topic_stop_timer)
/// REALTIMEOFDAY when the tracy world topic started the running capture.
GLOBAL_VAR(tracy_topic_started_at)
/// REALTIMEOFDAY when the running capture stops by itself.
GLOBAL_VAR(tracy_topic_stop_at)
/// TRUE once the tracy world topic started a capture in this process. The library cannot start a second one until the process restarts.
GLOBAL_VAR_INIT(tracy_capture_used, FALSE)

/**
 * Starts, stops or reports a byond-tracy capture.
 *
 * * `tracy=start&minutes=N` starts a capture that stops by itself after N minutes of real time.
 * * `tracy=stop` stops the running capture.
 * * `tracy=status` reports the capture state.
 */
/datum/world_topic_handler/tracy
	topic_key = "tracy"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/tracy/execute(list/input, key_valid)
	var/action = input[topic_key]
	if(!istext(action))
		return json_encode(list("error" = "tracy takes start, stop or status"))
	switch(action)
		if("start")
			return start_capture(input["minutes"])
		if("stop")
			return stop_capture()
		if("status")
			return json_encode(tracy_topic_status())
	return json_encode(list("error" = "tracy takes start, stop or status"))

/// Starts a capture that [/proc/tracy_topic_auto_stop] stops after `raw_minutes` minutes, or returns why it can't.
/datum/world_topic_handler/tracy/proc/start_capture(raw_minutes)
	var/static/regex/digits_only = regex(@"^[0-9]{1,2}$")
	var/minutes = TRACY_TOPIC_DEFAULT_MINUTES
	if(!isnull(raw_minutes))
		minutes = (istext(raw_minutes) && digits_only.Find(raw_minutes)) ? text2num(raw_minutes) : null
		if(isnull(minutes) || minutes < TRACY_TOPIC_MIN_MINUTES || minutes > TRACY_TOPIC_MAX_MINUTES)
			return json_encode(list("error" = "minutes takes an integer from [TRACY_TOPIC_MIN_MINUTES] to [TRACY_TOPIC_MAX_MINUTES]"))
	if(GLOB.profiler_enabled)
		return json_encode(list("error" = "a capture is already running"))
	if(GLOB.tracy_capture_used)
		return json_encode(list("error" = "a capture already ran in this process; the next one can start after the server restarts"))

	var/result
	try
		result = PROF_CALL(PROF, "init")()
	catch(var/exception/init_exception)
		result = "[init_exception]"
	if(result != "0")
		var/failure = "World topic tracy from [source_addr] could not start a byond-tracy capture: [result]"
		message_admins(failure)
		log_admin(failure)
		return json_encode(list("error" = "[PROF] init: [result]"))

	GLOB.profiler_enabled = TRUE
	GLOB.tracy_capture_used = TRUE
	GLOB.tracy_topic_started_at = REALTIMEOFDAY
	GLOB.tracy_topic_stop_at = GLOB.tracy_topic_started_at + minutes MINUTES
	// Real time, so the capture stops on time while the server lags.
	GLOB.tracy_topic_stop_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(tracy_topic_auto_stop)), minutes MINUTES, TIMER_CLIENT_TIME | TIMER_STOPPABLE)
	var/message = "World topic tracy from [source_addr] started a byond-tracy capture for [minutes] min."
	message_admins(message)
	log_admin(message)
	return json_encode(list("success" = TRUE, "minutes" = minutes) + tracy_topic_status())

/// Stops the running capture, or returns why it can't.
/datum/world_topic_handler/tracy/proc/stop_capture()
	if(!GLOB.profiler_enabled)
		return json_encode(list("error" = "no capture is running"))
	var/failure = tracy_topic_stop("World topic tracy from [source_addr]")
	if(failure)
		return json_encode(list("error" = failure))
	return json_encode(list("success" = TRUE) + tracy_topic_status())

/// Called by the timer [/datum/world_topic_handler/tracy] sets when it starts a capture.
/proc/tracy_topic_auto_stop()
	GLOB.tracy_topic_stop_timer = null
	tracy_topic_stop("The tracy world topic timer")

/**
 * Stops the running capture and drops the stop timer.
 *
 * Arguments:
 * * stopped_by - who stops it, for the admin message
 *
 * Returns the error text if the library could not stop, otherwise null.
 */
/proc/tracy_topic_stop(stopped_by)
	deltimer(GLOB.tracy_topic_stop_timer)
	GLOB.tracy_topic_stop_timer = null
	GLOB.tracy_topic_stop_at = null
	var/started_at = GLOB.tracy_topic_started_at
	var/seconds = started_at ? round((REALTIMEOFDAY - started_at) / (1 SECONDS)) : null
	GLOB.tracy_topic_started_at = null
	if(!GLOB.profiler_enabled)
		return null
	try
		prof_stop()
	catch(var/exception/stop_exception)
		// The capture still runs: try again later, so a timed capture never runs until the disk fills.
		GLOB.tracy_topic_started_at = started_at
		GLOB.tracy_topic_stop_at = REALTIMEOFDAY + TRACY_TOPIC_STOP_RETRY
		GLOB.tracy_topic_stop_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(tracy_topic_auto_stop)), TRACY_TOPIC_STOP_RETRY, TIMER_CLIENT_TIME | TIMER_STOPPABLE)
		var/failure = "[stopped_by] could not stop the byond-tracy capture: [stop_exception]; retrying in [DisplayTimeText(TRACY_TOPIC_STOP_RETRY)]"
		message_admins(failure)
		log_admin(failure)
		return "[stop_exception]"
	var/message = "[stopped_by] stopped the byond-tracy capture[isnull(seconds) ? "" : " after [seconds] s"]."
	message_admins(message)
	log_admin(message)
	return null

/// The capture state the tracy world topic reports.
/proc/tracy_topic_status()
	var/now = REALTIMEOFDAY
	var/running = !!GLOB.profiler_enabled
	return list(
		"running" = running,
		"used" = (GLOB.tracy_capture_used || running),
		"running_seconds" = ((running && GLOB.tracy_topic_started_at) ? round((now - GLOB.tracy_topic_started_at) / (1 SECONDS)) : null),
		"stops_in_seconds" = (GLOB.tracy_topic_stop_at ? max(0, round((GLOB.tracy_topic_stop_at - now) / (1 SECONDS))) : null),
	)

#undef TRACY_TOPIC_MIN_MINUTES
#undef TRACY_TOPIC_MAX_MINUTES
#undef TRACY_TOPIC_DEFAULT_MINUTES
#undef TRACY_TOPIC_STOP_RETRY
