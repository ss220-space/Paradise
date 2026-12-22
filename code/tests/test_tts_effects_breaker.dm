#define TTS_BREAKER_TEST_VOICE(name) "data/unit_test_tts_breaker_[name]_radio.ogg"
#define TTS_BREAKER_TEST_URL "http://127.0.0.1:9/unit_test"

/// Stands in for ffmpeg and for play_tts in the TTS effects breaker tests, counting what runs.
/datum/tts_breaker_probe
	/// How many effects fallbacks ran, each of which would have run ffmpeg through the shell
	var/fallbacks = 0
	/// voice file => how many times a line queued for it was played
	var/list/plays = list()

/// Counts one effects fallback instead of running ffmpeg.
/datum/tts_breaker_probe/proc/fallback(effect, filename_input, voice)
	fallbacks++

/// Counts one played line for `voice` instead of playing it to a client.
/datum/tts_breaker_probe/proc/play(voice)
	plays[voice]++

/**
 * Checks that repeated effects service failures stop the ffmpeg fallback, and that every waiting line still plays once.
 * Its subtypes reuse the setup: it saves and restores the SStts and config state the breaker tests change.
 */
/datum/unit_test/tts_effects_breaker
	/// Counts fallbacks and played lines
	var/datum/tts_breaker_probe/probe
	/// Voice files this test queued lines for
	var/list/test_voices = list()
	/// SStts.tts_effects_failures before the test
	var/old_failures
	/// SStts.tts_effects_breaker_until before the test
	var/old_breaker_until
	/// The tts_effects_url config before the test
	var/old_url

/datum/unit_test/tts_effects_breaker/New()
	. = ..()
	probe = new
	old_failures = SStts.tts_effects_failures
	old_breaker_until = SStts.tts_effects_breaker_until
	old_url = CONFIG_GET(string/tts_effects_url)
	SStts.tts_effects_failures = 0
	SStts.tts_effects_breaker_until = 0
	SStts.effect_fallback_stub = CALLBACK(probe, TYPE_PROC_REF(/datum/tts_breaker_probe, fallback))

/datum/unit_test/tts_effects_breaker/Destroy()
	for(var/voice in test_voices)
		SStts.tts_effects_queue -= voice
		SStts.tts_effects_in_flight -= voice
		fdel(voice)
	SStts.tts_effects_failures = old_failures
	SStts.tts_effects_breaker_until = old_breaker_until
	SStts.effect_fallback_stub = null
	CONFIG_SET(string/tts_effects_url, old_url)
	QDEL_NULL(probe)
	return ..()

/// Queues two stand-in lines for `voice`, as play_tts does while it waits for an effect.
/datum/unit_test/tts_effects_breaker/proc/queue_lines(voice)
	test_voices |= voice
	for(var/i in 1 to 2)
		LAZYADD(SStts.tts_effects_queue[voice], CALLBACK(probe, TYPE_PROC_REF(/datum/tts_breaker_probe, play), voice))

/// Waits until every queued line of `voices` has run or a deadline passes; returns TRUE when they all ran.
/datum/unit_test/tts_effects_breaker/proc/wait_for_flush(list/voices)
	var/deadline = world.time + 5 SECONDS
	UNTIL(!length(voices & SStts.tts_effects_queue) || world.time > deadline)
	return !length(voices & SStts.tts_effects_queue)

/// Fails an effects request for a new voice and waits for its lines; returns TRUE when both ran exactly once.
/datum/unit_test/tts_effects_breaker/proc/fail_request(name)
	var/voice = TTS_BREAKER_TEST_VOICE(name)
	queue_lines(voice)
	SStts.sound_effect_failed(SOUND_EFFECT_RADIO, "data/unit_test_tts_breaker_[name].ogg", voice, "unit test")
	return wait_for_flush(list(voice)) && probe.plays[voice] == 2

/datum/unit_test/tts_effects_breaker/Run()
	for(var/i in 1 to TTS_EFFECTS_BREAKER_FAILURES - 1)
		TEST_ASSERT(fail_request("below_[i]"), "Lines waiting for failure [i] did not each play once")
		TEST_ASSERT_EQUAL(probe.fallbacks, i, "Failure [i] of [TTS_EFFECTS_BREAKER_FAILURES] did not run the fallback once")
	TEST_ASSERT(!SStts.tts_effects_breaker_open(), "The breaker tripped before [TTS_EFFECTS_BREAKER_FAILURES] failures")

	TEST_ASSERT(fail_request("trip"), "Lines waiting for the tripping failure did not each play once")
	TEST_ASSERT(SStts.tts_effects_breaker_open(), "[TTS_EFFECTS_BREAKER_FAILURES] failures in a row did not trip the breaker")
	// No game time passes within the test, so a re-trip would write the same value; a later deadline tells them apart.
	var/tripped_until = world.time + 2 * TTS_EFFECTS_BREAKER_COOLDOWN
	SStts.tts_effects_breaker_until = tripped_until
	TEST_ASSERT(fail_request("open"), "Lines waiting for a failure with the breaker open did not each play once")
	TEST_ASSERT_EQUAL(SStts.tts_effects_breaker_until, tripped_until, "A failure with the breaker open tripped it again")
	TEST_ASSERT_EQUAL(probe.fallbacks, TTS_EFFECTS_BREAKER_FAILURES - 1, "A failure ran the fallback with the breaker tripped")

	// Moving the deadline to now stands in for waiting out the cooldown.
	SStts.tts_effects_breaker_until = world.time
	TEST_ASSERT(!SStts.tts_effects_breaker_open(), "The breaker stayed open after its cooldown")
	TEST_ASSERT(fail_request("after_cooldown"), "Lines waiting for the failure after the cooldown did not each play once")
	TEST_ASSERT(SStts.tts_effects_breaker_open(), "A failure after the cooldown did not trip the breaker again")
	TEST_ASSERT_EQUAL(probe.fallbacks, TTS_EFFECTS_BREAKER_FAILURES - 1, "The failure after the cooldown ran the fallback")

	// Both failures are sent before any timer runs, so the second trips the breaker while the first one's fallback is still queued.
	SStts.tts_effects_failures = TTS_EFFECTS_BREAKER_FAILURES - 2
	SStts.tts_effects_breaker_until = 0
	var/pending = TTS_BREAKER_TEST_VOICE("pending")
	var/tripping = TTS_BREAKER_TEST_VOICE("pending_trip")
	queue_lines(pending)
	queue_lines(tripping)
	SStts.sound_effect_failed(SOUND_EFFECT_RADIO, "data/unit_test_tts_breaker_pending.ogg", pending, "unit test")
	SStts.sound_effect_failed(SOUND_EFFECT_RADIO, "data/unit_test_tts_breaker_pending_trip.ogg", tripping, "unit test")
	TEST_ASSERT(wait_for_flush(list(pending, tripping)), "Lines waiting for a fallback queued before the trip never played")
	TEST_ASSERT_EQUAL(probe.fallbacks, TTS_EFFECTS_BREAKER_FAILURES - 1, "A fallback queued before the trip ran after it")
	TEST_ASSERT_EQUAL(probe.plays[pending], 2, "Lines waiting for the pending fallback did not each play once")
	TEST_ASSERT_EQUAL(probe.plays[tripping], 2, "Lines waiting for the tripping failure did not each play once")

/// Checks that a successful effects service reply closes the breaker and clears the failure count.
/datum/unit_test/tts_effects_breaker/resets_on_success

/datum/unit_test/tts_effects_breaker/resets_on_success/Run()
	SStts.tts_effects_failures = TTS_EFFECTS_BREAKER_FAILURES + 1
	SStts.tts_effects_breaker_until = world.time + TTS_EFFECTS_BREAKER_COOLDOWN
	var/voice = TTS_BREAKER_TEST_VOICE("success")
	queue_lines(voice)
	text2file("effect", voice)
	SStts.tts_effects_in_flight[voice] = null
	var/datum/http_response/response = new
	response.status_code = 200
	response.body = json_encode(list("ok" = TRUE))
	SStts.sound_effect_callback(SOUND_EFFECT_RADIO, "data/unit_test_tts_breaker_success.ogg", voice, response)
	qdel(response)
	TEST_ASSERT_EQUAL(SStts.tts_effects_failures, 0, "A success did not clear the failure count")
	TEST_ASSERT(!SStts.tts_effects_breaker_open(), "A success did not close the breaker")
	TEST_ASSERT(wait_for_flush(list(voice)), "Lines waiting for a successful effect never played")
	TEST_ASSERT_EQUAL(probe.plays[voice], 2, "Lines waiting for a successful effect did not each play once")

	TEST_ASSERT(fail_request("after_success"), "Lines waiting for a failure after a success did not each play once")
	TEST_ASSERT_EQUAL(probe.fallbacks, 1, "A failure after a success did not run the fallback")

/// Checks which file play_tts plays for a missing effect file: the plain voice only while the breaker is open and the effects service is configured.
/datum/unit_test/tts_effects_breaker/plain_voice

/datum/unit_test/tts_effects_breaker/plain_voice/Run()
	var/filename = "data/unit_test_tts_breaker_plain"
	var/voice = TTS_BREAKER_TEST_VOICE("plain")
	test_voices |= voice
	CONFIG_SET(string/tts_effects_url, TTS_BREAKER_TEST_URL)
	SStts.tts_effects_breaker_until = world.time + TTS_EFFECTS_BREAKER_COOLDOWN
	for(var/effect_attempted in list(FALSE, TRUE))
		var/played = SStts.missing_effect_voice(null, null, filename, TRUE, SOUND_EFFECT_RADIO, null, null, FALSE, effect_attempted, voice)
		TEST_ASSERT_EQUAL(played, "[filename].ogg", "With the breaker open, a line (effect attempted: [effect_attempted]) did not play the plain voice")
	TEST_ASSERT(!(voice in SStts.tts_effects_queue), "With the breaker open, a line was queued for the effect")
	TEST_ASSERT(!(voice in SStts.tts_effects_in_flight), "With the breaker open, an effect request was sent")

	SStts.tts_effects_breaker_until = 0
	TEST_ASSERT_NULL(SStts.missing_effect_voice(null, null, filename, TRUE, SOUND_EFFECT_RADIO, null, null, FALSE, TRUE, voice), "With the breaker closed, a line whose effect failed was played")

	CONFIG_SET(string/tts_effects_url, "")
	SStts.tts_effects_breaker_until = world.time + TTS_EFFECTS_BREAKER_COOLDOWN
	TEST_ASSERT_NULL(SStts.missing_effect_voice(null, null, filename, TRUE, SOUND_EFFECT_RADIO, null, null, FALSE, TRUE, voice), "Without the effects service, the breaker changed what a line plays")
	TEST_ASSERT_EQUAL(probe.fallbacks, 0, "Choosing the voice file ran the fallback")

/// Checks that effects service error text reaches the debug log, which admins see in chat, cut to length and HTML-encoded.
/datum/unit_test/tts_effects_error_text

/datum/unit_test/tts_effects_error_text/Run()
	var/list/parts = list("<b>")
	for(var/i in 1 to TTS_EFFECTS_ERROR_LOG_LENGTH + 100)
		parts += "x"
	var/formatted = SStts.format_effects_error(jointext(parts, ""))
	TEST_ASSERT(!findtext(formatted, "<"), "Effects error text was logged without HTML encoding")
	TEST_ASSERT_EQUAL(length_char(html_decode(formatted)), TTS_EFFECTS_ERROR_LOG_LENGTH, "Effects error text was not cut to TTS_EFFECTS_ERROR_LOG_LENGTH characters")

	var/datum/http_response/response = new
	response.errored = TRUE
	response.error = "http://127.0.0.1:9/unit_test: status code 400"
	var/status_error = SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg")
	TEST_ASSERT(findtext(status_error, "effects service log"), "An error status from rust_g did not point to the effects service log: [status_error]")
	response.error = "Connection refused"
	var/other_error = SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg")
	TEST_ASSERT(!findtext(other_error, "effects service log"), "A connection error pointed to the effects service log: [other_error]")
	response.error = "Status code was wrong length"
	other_error = SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg")
	TEST_ASSERT(!findtext(other_error, "effects service log"), "A transport error that mentions a status code pointed to the effects service log: [other_error]")

	response.errored = FALSE
	response.status_code = 500
	response.body = json_encode(list("ok" = FALSE, "error" = "path outside cache"))
	TEST_ASSERT_EQUAL(SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg"), "status 500: path outside cache", "Error text of a failed reply")
	response.status_code = 200
	response.body = "not json"
	TEST_ASSERT_EQUAL(SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg"), "status 200: invalid response", "Error text of a reply that isn't JSON")
	response.body = json_encode(list("ok" = TRUE))
	TEST_ASSERT_EQUAL(SStts.effects_response_error(response, "data/unit_test_tts_error_text.ogg"), "output file missing", "Error text of a reply whose output file is missing")
	qdel(response)

#undef TTS_BREAKER_TEST_VOICE
#undef TTS_BREAKER_TEST_URL
