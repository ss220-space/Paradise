#define TTS_SILERO_TEST_DIR "data/unit_test_tts_silero/"

/// A Silero response is saved by rustlibs: the decoded audio lands in the file and the meta fields reach the provider.
/datum/unit_test/tts_silero_saves_response

/datum/unit_test/tts_silero_saves_response/proc/silero_body(audio, tts_time = 4)
	var/list/body = list(
		"results" = list(list("audio" = audio, "sample_rate" = 24000)),
		"original_sha1" = "unused",
		"timings" = list("001_preprocess" = 0.1, "003_tts_time" = tts_time),
		"lastSecondRequestCount" = 5,
		"requestInQueue" = 3
	)
	return json_encode(body)

/datum/unit_test/tts_silero_saves_response/proc/fake_response(body)
	var/datum/http_response/response = new
	response.status_code = 200
	response.body = body
	return response

/datum/unit_test/tts_silero_saves_response/Run()
	fdel(TTS_SILERO_TEST_DIR)
	var/file_path = TTS_SILERO_TEST_DIR + "voice.ogg"
	var/audio = "OggS fake audio payload"
	var/datum/tts_provider/silero/provider = new

	TEST_ASSERT(provider.process_response(fake_response(silero_body(rustlib_encode_base64(audio))), file_path), "A valid Silero response was not saved")
	TEST_ASSERT_EQUAL(rustlib_file_read(file_path), audio, "The saved file does not hold the decoded audio")
	TEST_ASSERT(provider.is_throttled, "003_tts_time above 3 did not throttle the provider")
	TEST_ASSERT_EQUAL(provider.tts_shared_rps, 5, "lastSecondRequestCount did not reach the provider")
	TEST_ASSERT_EQUAL(provider.tts_shared_requests_in_queue, 3, "requestInQueue did not reach the provider")

	var/datum/tts_provider/silero/bad_audio_provider = new
	TEST_ASSERT_NOT(bad_audio_provider.process_response(fake_response(silero_body("not base64!", 1)), file_path), "A response with bad base64 audio counted as saved")
	TEST_ASSERT_EQUAL(rustlib_file_read(file_path), audio, "A response with bad base64 audio changed the saved file")
	TEST_ASSERT_NOT(bad_audio_provider.is_throttled, "003_tts_time of 1 throttled the provider")
	TEST_ASSERT_EQUAL(bad_audio_provider.tts_shared_rps, 5, "The stats of a response with bad audio were dropped")

	provider.is_throttled = FALSE
	TEST_ASSERT_NOT(provider.process_response(fake_response("<html>502 Bad Gateway</html>"), file_path), "A body that is not JSON counted as saved")
	TEST_ASSERT_EQUAL(rustlib_file_read(file_path), audio, "A body that is not JSON changed the saved file")
	TEST_ASSERT_EQUAL(provider.tts_shared_rps, 5, "A body that is not JSON changed lastSecondRequestCount")
	TEST_ASSERT_EQUAL(provider.tts_shared_requests_in_queue, 3, "A body that is not JSON changed requestInQueue")
	TEST_ASSERT_NOT(provider.is_throttled, "A body that is not JSON throttled the provider")

	fdel(TTS_SILERO_TEST_DIR)

/// The transliteration moved from rust_g to rustlibs; its output goes to the TTS server as is.
/datum/unit_test/tts_latin_to_cyrillic

/datum/unit_test/tts_latin_to_cyrillic/Run()
	TEST_ASSERT_EQUAL(rustlib_latin_to_cyrillic("The quick brown fox jumps over the lazy dog!"), "Зэ куик броун фокс джумпс овер зэ лазы дог!", "Latin text was transliterated differently")
	TEST_ASSERT_EQUAL(rustlib_latin_to_cyrillic("Привет мир! №1"), "Привет мир! №1", "Cyrillic text was changed")

#undef TTS_SILERO_TEST_DIR
