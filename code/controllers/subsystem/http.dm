SUBSYSTEM_DEF(http)
	name = "HTTP"
	ss_flags = SS_TICKER | SS_BACKGROUND | SS_NO_INIT // Measure in ticks, but also only run if we have the spare CPU. We also dont init.
	wait = 1
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY // All the time

	/// List of all async HTTP requests in the processing chain
	var/list/datum/http_request/active_async_requests = list()
	/// Variable to define if logging is enabled or not. Disabled by default since we know the requests the server is making. Enable with VV if you need to debug requests
	var/logging_enabled = TRUE
	var/logging_errors_only = TRUE
	/// Total requests the SS has processed in a round
	var/total_requests
	var/list/current_run
	var/current_index

/datum/controller/subsystem/http/get_stat_details()
	return "P: [length(active_async_requests)] | T: [total_requests]"

/datum/controller/subsystem/http/fire(resumed)
	if(!resumed)
		current_run = active_async_requests.Copy()
		current_index = 1

	var/list/cached_current_run = current_run
	var/length = length(cached_current_run)
	var/index = current_index
	while(index <= length)
		var/datum/http_request/req = cached_current_run[index]
		// Check if we are complete
		if(req.is_complete())
			// If so, take it out the processing list
			active_async_requests -= req
			// Here too: the callback holds its arguments, and a paused or finished run is kept until the next pass.
			cached_current_run[index] = null
			var/datum/http_response/res = req.into_response()

			// If the request has a callback, invoke it.Async of course to avoid choking the SS
			if(req.cb)
				req.cb.InvokeAsync(res)

			if(should_log(res))
				WRITE_LOG(GLOB.http_log, format_log(req, res))
		index++
		if(MC_TICK_CHECK)
			current_index = index
			return

/// Returns TRUE if the request that got `res` goes to the HTTP log: logging is on, and either every request is logged or this one failed (rust-g reported an error, or the status is not 2xx).
/datum/controller/subsystem/http/proc/should_log(datum/http_response/res)
	if(!logging_enabled)
		return FALSE
	if(!logging_errors_only)
		return TRUE
	return res.errored || !isnum(res.status_code) || res.status_code < 200 || res.status_code > 299

/// Returns the HTTP log entry for `req` and its response `res`, with the secrets requests carry masked: webhook URLs and the TTS token travel in the URL, body and headers, and rust-g quotes the URL in its errors.
/datum/controller/subsystem/http/proc/format_log(datum/http_request/req, datum/http_response/res)
	// Secret config entries whose values requests carry (webhook URLs, the TTS token), masked in the HTTP log. Other secrets never travel here, and masking them would let anyone who can put text in a request and read the log check guesses at them. Proc-local, so VV can't add one.
	var/static/list/logged_secret_types = list(
		/datum/config_entry/str_list/discord_main_webhook_urls,
		/datum/config_entry/str_list/discord_mentor_webhook_urls,
		/datum/config_entry/str_list/discord_admin_webhook_urls,
		/datum/config_entry/str_list/discord_requests_webhook_urls,
		/datum/config_entry/string/tts_token_silero,
	)
	var/list/log_data = list()
	log_data += "BEGIN ASYNC REQUEST (ID: [req.id])"
	log_data += "\t[uppertext(req.method)] [req.url]"
	log_data += "\tRequest body: [req.body]"
	log_data += "\tRequest headers: [req.headers]"
	log_data += "END ASYNC REQUEST (ID: [req.id])"

	log_data += "BEGIN ASYNC RESPONSE (ID: [req.id])"
	if(res.errored)
		log_data += "\t ----- RESPONSE ERRROR -----"
		log_data += "\t [res.error]"
	else
		log_data += "\tResponse status code: [res.status_code]"
		log_data += "\tResponse body: [res.body]"
		log_data += "\tResponse headers: [json_encode(res.headers)]"
	log_data += "END ASYNC RESPONSE (ID: [req.id])"
	return config.redact_secrets(log_data.Join("\n[GLOB.log_end]"), logged_secret_types)

/**
 * Async request creator
 *
 * Generates an async request, and adds it to the subsystem's processing list
 * These should be used as they do not lock the entire DD process up as they execute inside their own thread pool inside RUSTG
 */
/datum/controller/subsystem/http/proc/create_async_request(method, url, body = "", list/headers, datum/callback/proc_callback, timeout_seconds = HTTP_REQUEST_TIMEOUT_SECONDS)
	var/datum/http_request/req = new()
	req.prepare(method, url, body, headers, _timeout_seconds = timeout_seconds)
	if(proc_callback)
		req.cb = proc_callback

	// Begin it and add it to the SS active list
	req.begin_async()
	active_async_requests += req
	total_requests++

/**
 * Blocking request creator
 *
 * Generates a blocking request, executes it, logs the info then cleanly returns the response
 * Exists as a proof of concept, and should never be used
 */
/datum/controller/subsystem/http/proc/make_blocking_request(method, url, body = "", list/headers)
	CRASH("Attempted use of a blocking HTTP request")
