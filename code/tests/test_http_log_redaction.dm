#define HTTP_LOG_TEST_HOOK "https://discord.com/api/webhooks/1/unit-test-hook-token"
#define HTTP_LOG_TEST_HOOK_TWO "https://discord.com/api/webhooks/2/unit-test-second-hook"
// rust-g quotes a URL in its errors with the scheme and host lowercased.
#define HTTP_LOG_TEST_HOOK_UPPER "https://Discord.com/api/webhooks/3/unit-test-third-hook"
#define HTTP_LOG_TEST_HOOK_LOWER "https://discord.com/api/webhooks/3/unit-test-third-hook"
#define HTTP_LOG_TEST_MENTOR_HOOK "https://discord.com/api/webhooks/4/unit-test-mentor-hook"
#define HTTP_LOG_TEST_REQUESTS_HOOK "https://discord.com/api/webhooks/5/unit-test-requests-hook"
// Part of HTTP_LOG_TEST_HOOK: masked first, it would leave the rest of that URL visible.
#define HTTP_LOG_TEST_TOKEN "unit-test-hook"
// Part of the key DISCORD_ADMIN_WEBHOOK_URLS: searched again after that key is inserted, it would mangle it.
#define HTTP_LOG_TEST_IN_KEY "WEBHOOK"
// A secret that requests never carry: masking it would let anyone who writes to a request and reads the log check guesses.
#define HTTP_LOG_TEST_PASSWORD "unit-test-comms"

/// The HTTP log masks the secrets requests carry in the URL, body, headers and error, leaves other secrets alone,
/// and logs only failed requests when told to. VV doesn't show a pending request's URL, body or headers.
/datum/unit_test/http_log_redaction
	/// Secret entries the test sets, by type, with their values before the test; put back in `Destroy()` because a failed assert returns early.
	var/list/saved_values = list()
	/// SShttp's logging switches before the test.
	var/saved_logging
	var/saved_errors_only

/datum/unit_test/http_log_redaction/Destroy()
	for(var/entry_type, saved_value in saved_values)
		var/datum/config_entry/entry = config.entries_by_type[entry_type]
		entry.config_entry_value = saved_value
	saved_values.Cut()
	if(!isnull(saved_logging))
		SShttp.logging_enabled = saved_logging
		SShttp.logging_errors_only = saved_errors_only
	return ..()

/datum/unit_test/http_log_redaction/Run()
	set_secret(/datum/config_entry/str_list/discord_admin_webhook_urls, list(HTTP_LOG_TEST_HOOK, HTTP_LOG_TEST_HOOK_TWO))
	set_secret(/datum/config_entry/str_list/discord_main_webhook_urls, list(HTTP_LOG_TEST_HOOK_UPPER))
	set_secret(/datum/config_entry/str_list/discord_mentor_webhook_urls, list(HTTP_LOG_TEST_MENTOR_HOOK, HTTP_LOG_TEST_IN_KEY))
	set_secret(/datum/config_entry/str_list/discord_requests_webhook_urls, list(HTTP_LOG_TEST_REQUESTS_HOOK))
	set_secret(/datum/config_entry/string/tts_token_silero, HTTP_LOG_TEST_TOKEN)
	set_secret(/datum/config_entry/string/comms_password, HTTP_LOG_TEST_PASSWORD)

	var/datum/http_request/req = new()
	req.prepare(RUSTG_HTTP_METHOD_POST, HTTP_LOG_TEST_HOOK, "{\"token\":\"[HTTP_LOG_TEST_TOKEN]\",\"next\":\"[HTTP_LOG_TEST_HOOK_TWO]\",\"again\":\"[HTTP_LOG_TEST_HOOK_TWO]\",\"mentor\":\"[HTTP_LOG_TEST_MENTOR_HOOK]\",\"requests\":\"[HTTP_LOG_TEST_REQUESTS_HOOK]\",\"guess\":\"[HTTP_LOG_TEST_PASSWORD]\"}", list("Authorization" = "Bearer [HTTP_LOG_TEST_TOKEN]"))
	var/datum/http_response/res = new()
	res.errored = TRUE
	res.error = "connection refused: [HTTP_LOG_TEST_HOOK_LOWER]"
	var/log_text = SShttp.format_log(req, res)
	var/list/vv_visible = list()
	for(var/var_name in list(NAMEOF(req, url), NAMEOF(req, body), NAMEOF(req, headers)))
		if(req.can_vv_get(var_name))
			vv_visible += var_name
	qdel(req)
	qdel(res)

	// The token parts, not whole URLs: a partly masked URL (its "webhooks" replaced by the HTTP_LOG_TEST_IN_KEY key) still shows its token.
	for(var/secret in list("unit-test-hook", "unit-test-second-hook", "unit-test-third-hook", "unit-test-mentor-hook", "unit-test-requests-hook"))
		TEST_ASSERT(!findtext(log_text, secret), "The HTTP log shows the secret part [secret]")
	TEST_ASSERT(findtext(log_text, "POST \[DISCORD_ADMIN_WEBHOOK_URLS\]"), "The webhook URL was not replaced by its key as a whole")
	TEST_ASSERT(findtext(log_text, "Bearer \[TTS_TOKEN_SILERO\]"), "The token in the headers was not replaced by its key")
	TEST_ASSERT(findtext(log_text, "connection refused: \[DISCORD_MAIN_WEBHOOK_URLS\]"), "A webhook URL quoted in other case in the error was not masked")
	TEST_ASSERT(findtext(log_text, "\"mentor\":\"\[DISCORD_MENTOR_WEBHOOK_URLS\]\""), "The mentor webhook URL was not replaced by its key")
	TEST_ASSERT(findtext(log_text, "\"requests\":\"\[DISCORD_REQUESTS_WEBHOOK_URLS\]\""), "The requests webhook URL was not replaced by its key")
	TEST_ASSERT(findtext(log_text, "\"guess\":\"[HTTP_LOG_TEST_PASSWORD]\""), "A secret that requests never carry was masked, which lets a guess be checked")
	TEST_ASSERT(!length(vv_visible), "VV shows a request's [jointext(vv_visible, ", ")], which can hold a webhook token")

	// An empty value matches everywhere (findtext returns 1); unskipped, it would loop forever on an unset TTS token, its default.
	set_secret(/datum/config_entry/string/tts_token_silero, "")
	TEST_ASSERT_EQUAL(config.redact_secrets("abc", list(/datum/config_entry/string/tts_token_silero)), "abc", "An empty secret changed the text")

	saved_logging = SShttp.logging_enabled
	saved_errors_only = SShttp.logging_errors_only
	SShttp.logging_enabled = TRUE
	SShttp.logging_errors_only = TRUE
	check_should_log(200, FALSE, FALSE)
	check_should_log(204, FALSE, FALSE)
	check_should_log(101, FALSE, TRUE)
	check_should_log(302, FALSE, TRUE)
	check_should_log(404, FALSE, TRUE)
	check_should_log(500, FALSE, TRUE)
	check_should_log(null, FALSE, TRUE)
	check_should_log(null, TRUE, TRUE)
	SShttp.logging_errors_only = FALSE
	check_should_log(200, FALSE, TRUE)
	SShttp.logging_enabled = FALSE
	check_should_log(500, FALSE, FALSE)

/// Sets the secret entry `entry_type` to `value` for the test, saving its value first.
/datum/unit_test/http_log_redaction/proc/set_secret(entry_type, value)
	var/datum/config_entry/entry = config.entries_by_type[entry_type]
	if(!(entry_type in saved_values))
		saved_values[entry_type] = entry.config_entry_value
	entry.config_entry_value = value

/// Fails unless a response with `status_code` and `errored` goes to the HTTP log exactly when `expected` is TRUE, under SShttp's current switches.
/datum/unit_test/http_log_redaction/proc/check_should_log(status_code, errored, expected)
	var/datum/http_response/res = new()
	res.status_code = status_code
	res.errored = errored
	var/logged = SShttp.should_log(res)
	qdel(res)
	TEST_ASSERT_EQUAL(!!logged, expected, "A response with status [status_code || "none"] and errored [errored] is logged: [!!logged] (logging [SShttp.logging_enabled], errors only [SShttp.logging_errors_only])")

#undef HTTP_LOG_TEST_HOOK
#undef HTTP_LOG_TEST_HOOK_TWO
#undef HTTP_LOG_TEST_HOOK_UPPER
#undef HTTP_LOG_TEST_HOOK_LOWER
#undef HTTP_LOG_TEST_MENTOR_HOOK
#undef HTTP_LOG_TEST_REQUESTS_HOOK
#undef HTTP_LOG_TEST_TOKEN
#undef HTTP_LOG_TEST_IN_KEY
#undef HTTP_LOG_TEST_PASSWORD
