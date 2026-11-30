/datum/tts_provider/silero
	name = "Silero"

	// Requests in last second and in queue (shared stats)
	var/tts_shared_rps = "?"
	var/tts_shared_requests_in_queue = "?"

/datum/tts_provider/silero/request(text, datum/tts_seed/silero/seed, datum/callback/proc_callback)
	if(throttle_check())
		return FALSE

	var/api_url = CONFIG_GET(string/tts_url_silero)
	var/ssml_text = {"<speak>[text]</speak>"}

	var/list/req_body = list()
	req_body["api_token"] = CONFIG_GET(string/tts_token_silero)
	req_body["text"] = ssml_text
	req_body["sample_rate"] = 24000
	req_body["ssml"] = TRUE
	req_body["speaker"] = seed.value
	req_body["lang"] = "ru"
	req_body["remote_id"] = "[world.port]"
	req_body["put_accent"] = TRUE
	req_body["put_yo"] = FALSE
	req_body["symbol_durs"] = list()
	req_body["format"] = "ogg"
	req_body["word_ts"] = FALSE
	if(usr)
		req_body["atom_type"] = usr.type
		req_body["ckey"] = usr.ckey || ""
	// var/json_body = json_encode(req_body)
	// log_debug(json_body)

	SShttp.create_async_request(RUSTG_HTTP_METHOD_POST, api_url, json_encode(req_body), list("content-type" = "application/json"), proc_callback, TTS_REQUEST_TIMEOUT_SECONDS)

	return TRUE

/datum/tts_provider/silero/process_response(datum/http_response/response, file_path)
	// The audio is decoded and written in Rust; only the small meta list comes back
	var/list/meta = json_decode(rustlib_tts_save_silero(response.body, file_path))

	// The meta fields are absent when the body did not parse as a Silero response
	if("requestInQueue" in meta)
		if(meta["003_tts_time"] > 3)
			is_throttled = TRUE
			throttled_until = world.time + 15 SECONDS

		tts_shared_rps = meta["lastSecondRequestCount"] || "?"
		tts_shared_requests_in_queue = meta["requestInQueue"] || "?"

	if(meta["error"])
		log_debug("[name] TTS response not saved: [meta["error"]]")
		return FALSE
	return TRUE

/datum/tts_provider/silero/pitch_whisper(text)
	return {"<prosody pitch="x-low">[text]</prosody>"}

/datum/tts_provider/silero/rate_faster(text)
	return {"<prosody rate="fast">[text]</prosody>"}

/datum/tts_provider/silero/rate_medium(text)
	return {"<prosody rate="medium">[text]</prosody>"}
