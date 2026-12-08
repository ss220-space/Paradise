SUBSYSTEM_DEF(tts)
	name = "Text-to-Speech"
	wait = 1 SECONDS
	priority = FIRE_PRIORITY_TTS
	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT

	var/tts_wanted = 0
	var/tts_request_failed = 0
	var/tts_request_succeeded = 0
	var/tts_reused = 0
	var/list/tts_errors = list()
	var/tts_error_raw = ""

	// Simple Moving Average RPS
	var/list/tts_rps_list = list()
	var/tts_sma_rps = 0

	// Requests per Second (RPS), only real API requests
	var/tts_rps = 0
	var/tts_rps_counter = 0

	// Total Requests per Second (TRPS), all TTS request, even reused
	var/tts_trps = 0
	var/tts_trps_counter = 0

	// Reused Requests per Second (RRPS), only reused requests
	var/tts_rrps = 0
	var/tts_rrps_counter = 0

	var/is_enabled = TRUE

	var/list/datum/tts_seed/tts_seeds = list()
	var/list/tts_seeds_names = list()
	var/list/tts_seeds_names_by_donator_levels = list()
	var/list/datum/tts_provider/tts_providers = list()

	var/list/tts_local_channels_by_owner = list()

	var/list/tts_requests_queue = list()
	var/tts_requests_queue_limit = 100
	var/tts_rps_limit = 5

	var/list/tts_queue = list()
	var/list/tts_effects_queue = list()
	/// voice file => watchdog timer id, for effects service requests in flight
	var/list/tts_effects_in_flight = list()
	/// Effects service failures in a row since its last success; TTS_EFFECTS_BREAKER_FAILURES of them trip the breaker
	var/tts_effects_failures = 0
	/// world.time until which no effect requests are sent and voices play without effects
	var/tts_effects_breaker_until = 0
#ifdef UNIT_TESTS
	/// Unit tests only: when set, the effects fallback invokes it with (effect, filename_input, voice) instead of running ffmpeg
	var/datum/callback/effect_fallback_stub
#endif

	var/sanitized_messages_caching = TRUE
	var/list/sanitized_messages_cache = list()
	var/sanitized_messages_cache_hit = 0
	var/sanitized_messages_cache_miss = 0

	var/debug_mode_enabled = FALSE

	var/static/list/tts_job_replacements = list(
		"nanotrasen navy field officer" = "Полевой офицер флота Нанотрэйзен",
		"nanotrasen navy officer" = "Офицер флота nanotrasen",
		"supreme commander" = "Верховный главнокомандующий",
		"solar federation general" = "Генерал Солнечной Федерации",
		"special operations officer" = "Офицер специальных операций",
		"civilian" = "Гражданский",
		"tourist" = "Турист",
		"businessman" = "Бизнэсмэн",
		"trader" = "Торговец",
		"assistant" = "Ассистент",
		"prisoner" = "Заключённый",
		"arrestee" = "Арестант",
		"chief engineer" = "Главный Инженер",
		"station engineer" = "Станционный инженер",
		"trainee engineer" = "Инженер-стажер",
		"Engineer Assistant" = "Инженерный Ассистент",
		"Technical Assistant" = "Технический Ассистент",
		"Engineer Student" = "Инженер-практикант",
		"Technical Student" = "Техник-практикант",
		"Technical Trainee" = "Техник-стажер",
		"maintenance technician" = "Техник по обслуживанию",
		"engine technician" = "Техник по двигателям",
		"electrician" = "Электрик",
		"life support specialist" = "Специалист по жизнеобеспечению",
		"atmospheric technician" = "Атмосферный техник",
		"mechanic" = "Механик",
		"chief medical officer" = "Главный врач",
		"medical doctor" = "Врач",
		"Intern" = "Интерн",
		"Student Medical Doctor" = "Врач-практикант",
		"Medical Assistant" = "Ассистирующий врач",
		"surgeon" = "Хирург",
		"nurse" = "Медсестра",
		"coroner" = "К+оронэр",
		"chemist" = "Химик",
		"pharmacist" = "Фармацевт",
		"pharmacologist" = "Фармаколог",
		"geneticist" = "Генетик",
		"virologist" = "Вирусолог",
		"pathologist" = "Патологоанатом",
		"microbiologist" = "Микробиолог",
		"psychiatrist" = "Психиатр",
		"psychologist" = "Психолог",
		"therapist" = "Терапевт",
		"paramedic" = "Парамедик",
		"research director" = "Директор исследований",
		"scientist" = "Учёный",
		"student scientist" = "Учёный-практикант",
		"Scientist Assistant" = "Научный Ассистент",
		"Scientist Pregraduate" = "Учёный-бакалавр",
		"Scientist Graduate" = "Научный выпускник",
		"Scientist Postgraduate" = "Учёный-аспирант",
		"anomalist" = "Аномалист",
		"plasma researcher" = "Исследователь плазмы",
		"xenobiologist" = "Ксенобиолог",
		"chemical researcher" = "Химик-исследователь",
		"roboticist" = "Робототехник",
		"student robotist" = "Студент-робототехник",
		"biomechanical engineer" = "Биомеханический инженер",
		"mechatronic engineer" = "Инженер мехатроники",
		"head of security" = "Глава службы безопасности",
		"warden" = "Смотритель",
		"detective" = "Детектив",
		"forensic technician" = "Криминалист",
		"security officer" = "Офицер службы безопасности",
		"security cadet" = "Кадет службы безопасности",
		"duty officer" = "Дежурный офицер",
		"Security Assistant" = "Ассистент службы безопасности",
		"Security Graduate" = "Выпускник кадетской академии",
		"brig physician" = "Врач брига",
		"security pod pilot" = "Пилот пода службы безопасности",
		"ai" = "И И",
		"cyborg" = "Киборг",
		"robot" = "Робот",
		"captain" = "Капитан",
		"head of personnel" = "Глава персонала",
		"nanotrasen representative" = "Представитель Нанотрэйзен",
		"blueshield" = "Блюшилд",
		"magistrate" = "Магистрат",
		"lawyer" = "Адвокат",
		"human resources agent" = "Агент по персоналу",
		"bartender" = "Бармэн",
		"chef" = "Повар",
		"cook" = "Кук",
		"culinary artist" = "Кулинар",
		"butcher" = "Мясник",
		"botanist" = "Ботаник",
		"hydroponicist" = "Гидропонист",
		"botanical researcher" = "Ботаник-исследователь",
		"quartermaster" = "Квартирмейстер",
		"chief supply manager" = "Главный менеджер по снабжению",
		"cargo technician" = "Карго техник",
		"loader" = "Грузчик",
		"supply manager" = "менеджер по снабжению",
		"shaft miner" = "Шахтёр",
		"spelunker" = "Спелеолог",
		"clown" = "Клоун",
		"mime" = "Мим",
		"janitor" = "Уборщик",
		"custodial technician" = "Техник по уходу за помещениями",
		"librarian" = "Библиотекарь",
		"journalist" = "Журналист",
		"barber" = "Парикмахер",
		"hair stylist" = "Стилист",
		"beautician" = "Косметолог",
		"explorer" = "Исследователь",
		"chaplain" = "Священник",
		"syndicate officer" = "Офицер \"Синдиката\"",
		"visitor" = "посетитель",
		"mining medic" = "Шахтёрский врач",
		"lavaland health officer" = "Медицинский работник Лазиса",
	)

	var/list/tts_effect_map

/datum/controller/subsystem/tts/vv_edit_var(var_name, var_value)
	// tts being enabled depends on whether it actually exists
	if(NAMEOF(src, is_enabled) == var_name)
		return FALSE
	return ..()

/datum/controller/subsystem/tts/get_stat_details()
	var/list/msg = list()
	msg += "tRPS:[tts_trps] "
	msg += "rRPS:[tts_rrps] "
	msg += "RPS:[tts_rps] "
	msg += "smaRPS:[tts_sma_rps] | "
	msg += "W:[tts_wanted] "
	msg += "F:[tts_request_failed] "
	msg += "S:[tts_request_succeeded] "
	msg += "R:[tts_reused] "
	msg += "Q:[LAZYLEN(tts_requests_queue)]/[tts_requests_queue_limit] |"

	var/datum/tts_provider/silero/_silero = tts_providers["Silero"]
	msg += "Shared: "
	msg += "RPS:[_silero.tts_shared_rps] "
	msg += "Q:[_silero.tts_shared_requests_in_queue] "

	return msg.Join("")

/datum/controller/subsystem/tts/PreInit()
	. = ..()
	for(var/path in subtypesof(/datum/tts_provider))
		var/datum/tts_provider/provider = new path
		tts_providers[provider.name] += provider
	for(var/path in subtypesof(/datum/tts_seed))
		var/datum/tts_seed/seed = new path
		if(seed.value == "STUB")
			continue
		seed.provider = tts_providers[initial(seed.provider.name)]
		tts_seeds[seed.name] = seed
		tts_seeds_names += seed.name
		tts_seeds_names_by_donator_levels["[seed.donator_level]"] += list(seed.name)
	sortTim(tts_seeds_names, GLOBAL_PROC_REF(cmp_text_asc))

	tts_effect_map = list(
		"[SOUND_EFFECT_ROBOT]" = list(
			"[SOUND_EFFECT_NONE]" = SOUND_EFFECT_ROBOT,
			"[SOUND_EFFECT_RADIO]" = SOUND_EFFECT_RADIO_ROBOT,
			"[SOUND_EFFECT_MEGAPHONE]" = SOUND_EFFECT_MEGAPHONE_ROBOT
		),
		"[SOUND_EFFECT_MASKFILTER]" = list(
			"[SOUND_EFFECT_NONE]" = SOUND_EFFECT_MASKFILTER,
			"[SOUND_EFFECT_RADIO]" = SOUND_EFFECT_RADIO_MASKFILTER,
			"[SOUND_EFFECT_MEGAPHONE]" = SOUND_EFFECT_MEGAPHONE
		),
		"[SOUND_EFFECT_OLD_VOCODER]" = list(
			"[SOUND_EFFECT_NONE]" = SOUND_EFFECT_OLD_VOCODER,
			"[SOUND_EFFECT_RADIO]" = SOUND_EFFECT_OLD_VOCODER,
			"[SOUND_EFFECT_MEGAPHONE]" = SOUND_EFFECT_MEGAPHONE
		),
	)

/datum/controller/subsystem/tts/Initialize()
	is_enabled = CONFIG_GET(flag/tts_enabled)
	if(!is_enabled)
		ss_flags |= SS_NO_FIRE
	return SS_INIT_SUCCESS

/datum/controller/subsystem/tts/fire()
	tts_rps = tts_rps_counter
	tts_rps_counter = 0
	tts_trps = tts_trps_counter
	tts_trps_counter = 0
	tts_rrps = tts_rrps_counter
	tts_rrps_counter = 0

	tts_rps_list += tts_rps
	if(length(tts_rps_list) > 15)
		tts_rps_list.Cut(1,2)

	var/rps_sum = 0
	for(var/rps in tts_rps_list)
		rps_sum += rps
	tts_sma_rps = round(rps_sum / length(tts_rps_list), 0.1)

	var/free_rps = clamp(tts_rps_limit - tts_rps, 0, tts_rps_limit)
	var/requests = tts_requests_queue.Copy(1, clamp(LAZYLEN(tts_requests_queue), 0, free_rps) + 1)
	for(var/request in requests)
		var/text = request[1]
		var/datum/tts_seed/seed = request[2]
		var/datum/callback/proc_callback = request[3]
		var/datum/tts_provider/provider = seed.provider
		provider.request(text, seed, proc_callback)
		tts_rps_counter++
	tts_requests_queue.Cut(1, clamp(LAZYLEN(tts_requests_queue), 0, free_rps) + 1)

	if(sanitized_messages_caching)
		sanitized_messages_cache.Cut()
		if(debug_mode_enabled)
			world.log << "sanitized_messages_cache: HIT=[sanitized_messages_cache_hit] / MISS=[sanitized_messages_cache_miss]"
		sanitized_messages_cache_hit = 0
		sanitized_messages_cache_miss = 0

/datum/controller/subsystem/tts/Recover()
	is_enabled = SStts.is_enabled
	tts_wanted = SStts.tts_wanted
	tts_request_failed = SStts.tts_request_failed
	tts_request_succeeded = SStts.tts_request_succeeded
	tts_reused = SStts.tts_reused

/datum/controller/subsystem/tts/proc/queue_request(text, datum/tts_seed/seed, datum/callback/proc_callback)
	if(LAZYLEN(tts_requests_queue) > tts_requests_queue_limit)
		is_enabled = FALSE
		to_chat(world, span_announce("SERVER: очередь запросов превысила лимит, подсистема SStts принудительно отключена!"))
		return FALSE

	if(tts_rps_counter < tts_rps_limit)
		var/datum/tts_provider/provider = seed.provider
		provider.request(text, seed, proc_callback)
		tts_rps_counter++
		return TRUE

	tts_requests_queue += list(list(text, seed, proc_callback))
	return TRUE

/datum/controller/subsystem/tts/proc/get_tts(atom/speaker, mob/listener, message, seed_name, is_local = TRUE, effect = SOUND_EFFECT_NONE, traits = TTS_TRAIT_RATE_FASTER, preSFX = null, postSFX = null)
	if(!is_enabled)
		return
	if(!message)
		return
	if(isnull(listener) || !listener.client)
		return
	if(isnull(seed_name) || !(seed_name in tts_seeds))
		return
	var/datum/tts_seed/seed = tts_seeds[seed_name]

	tts_wanted++
	tts_trps_counter++

	var/datum/tts_provider/provider = seed.provider
	if(!provider.is_enabled)
		return
	if(provider.throttle_check())
		return

	var/dirty_text = message
	var/text = sanitize_tts_input(dirty_text)
	var/whisper = FALSE

	if(!text || length_char(text) > MAX_MESSAGE_LEN)
		return

	if(traits & TTS_TRAIT_RATE_FASTER)
		text = provider.rate_faster(text)

	if(traits & TTS_TRAIT_RATE_MEDIUM)
		text = provider.rate_medium(text)

	if(traits & TTS_TRAIT_PITCH_WHISPER)
		text = provider.pitch_whisper(text)
		whisper = TRUE

	var/hash = rustg_hash_string(RUSTG_HASH_MD5, lowertext(text))
	var/filename = "sound/tts_cache/[seed.name]/[hash]"

	if(fexists("[filename].ogg"))
		tts_reused++
		tts_rrps_counter++
		play_tts(speaker, listener, filename, is_local, effect, preSFX, postSFX, whisper)
		return

	var/datum/callback/play_tts_cb = CALLBACK(src, PROC_REF(play_tts), speaker, listener, filename, is_local, effect, preSFX, postSFX, whisper)

	if(LAZYLEN(tts_queue[filename]))
		tts_reused++
		tts_rrps_counter++
		LAZYADD(tts_queue[filename], play_tts_cb)
		return

	var/datum/callback/cb = CALLBACK(src, PROC_REF(get_tts_callback), speaker, listener, filename, seed, is_local, effect, preSFX, postSFX)
	queue_request(text, seed, cb)
	LAZYADD(tts_queue[filename], play_tts_cb)

/datum/controller/subsystem/tts/proc/get_tts_callback(atom/speaker, mob/listener, filename, datum/tts_seed/seed, is_local, effect, preSFX, postSFX, datum/http_response/response)
	var/datum/tts_provider/provider = seed.provider

	// Bail if it errored
	if(response.errored)
		provider.failed_requests++
		// if(provider.failed_requests >= provider.failed_requests_limit)
		//	provider.is_enabled = FALSE
		log_debug(span_warning("Error connecting to [provider.name] TTS API. Please inform a maintainer or server host."))
		return

	if(response.status_code != 200)
		provider.failed_requests++
		// if(provider.failed_requests >= provider.failed_requests_limit)
		//	provider.is_enabled = FALSE
		log_debug(span_warning("Error performing [provider.name] TTS API request (Code: [response.status_code])"))
		tts_request_failed++
		if(response.status_code)
			if(tts_errors["[response.status_code]"])
				tts_errors["[response.status_code]"]++
			else
				tts_errors += "[response.status_code]"
				tts_errors["[response.status_code]"] = 1
		tts_error_raw = response.error
		return

	tts_request_succeeded++

	if(!provider.process_response(response, "[filename].ogg"))
		// Without a file the queued players can never run; a later request for the phrase starts over
		tts_queue -= filename
		return

	if(!CONFIG_GET(flag/tts_cache))
		addtimer(CALLBACK(src, PROC_REF(cleanup_tts_file), "[filename].ogg"), 30 SECONDS)

	for(var/datum/callback/cb in tts_queue[filename])
		cb.InvokeAsync()
		tts_queue[filename] -= cb

	tts_queue -= filename

/datum/controller/subsystem/tts/proc/play_tts(atom/speaker, mob/listener, filename, is_local = TRUE, effect = SOUND_EFFECT_NONE, preSFX = null, postSFX = null, whisper = FALSE, effect_attempted = FALSE)
	if(isnull(listener) || !listener.client)
		return

	var/voice
	switch(effect)
		if(SOUND_EFFECT_NONE)
			voice = "[filename].ogg"
		if(SOUND_EFFECT_RADIO)
			voice = "[filename]_radio.ogg"
		if(SOUND_EFFECT_ROBOT)
			voice = "[filename]_robot.ogg"
		if(SOUND_EFFECT_RADIO_ROBOT)
			voice = "[filename]_radio_robot.ogg"
		if(SOUND_EFFECT_MEGAPHONE)
			voice = "[filename]_megaphone.ogg"
		if(SOUND_EFFECT_MEGAPHONE_ROBOT)
			voice = "[filename]_megaphone_robot.ogg"
		if(SOUND_EFFECT_MASKFILTER)
			voice = "[filename]_maskfilter.ogg"
		if(SOUND_EFFECT_RADIO_MASKFILTER)
			voice = "[filename]_radio_maskfilter.ogg"
		if(SOUND_EFFECT_OLD_VOCODER)
			voice = "[filename]_old_vocoder.ogg"
		else
			CRASH("Invalid sound effect chosen.")
	if(effect != SOUND_EFFECT_NONE && !fexists(voice))
		voice = missing_effect_voice(speaker, listener, filename, is_local, effect, preSFX, postSFX, whisper, effect_attempted, voice)
		if(!voice)
			return

	var/turf/turf_source = get_turf(speaker)

	var/volume = 100
	var/channel = CHANNEL_TTS_RADIO
	if(is_local)
		volume = 100 * listener.client.prefs.get_channel_volume(CHANNEL_TTS_LOCAL) / (whisper ? 3 : 1)
		channel = get_local_channel_by_owner(speaker)

	var/sound/output = sound(voice)
	output.status = SOUND_STREAM

	if(isnull(speaker))
		output.wait = TRUE
		output.channel = channel
		output.volume = volume * listener.client.prefs.get_channel_volume(CHANNEL_GENERAL) * listener.client.prefs.get_channel_volume(channel) / (whisper ? 3 : 1)
		output.environment = -1

		if(output.volume <= 0)
			return

		if(preSFX)
			play_sfx(listener, preSFX, output.channel, output.volume, output.environment)

		SEND_SOUND(listener, output)
		return

	if(preSFX)
		play_sfx(listener, preSFX, output.channel, output.volume, output.environment)

	output = listener.playsound_local(turf_source, output, volume, sound_to_use = output, wait = TRUE, channel = channel)

	if(!output || output.volume <= 0)
		return

	if(postSFX)
		play_sfx(listener, postSFX, output.channel, output.volume, output.environment)

/**
 * Decides what play_tts plays when the effect file `voice` doesn't exist yet. The arguments are play_tts's.
 *
 * Returns the plain voice file while the effects service breaker is open, and `voice` after applying the effect
 * with ffmpeg when no effects service is configured. Returns null when play_tts should stop: the line waits in
 * tts_effects_queue for the effect, or its effect already failed.
 */
/datum/controller/subsystem/tts/proc/missing_effect_voice(atom/speaker, mob/listener, filename, is_local, effect, preSFX, postSFX, whisper, effect_attempted, voice)
	var/use_effects_service = !!CONFIG_GET(string/tts_effects_url)
	if(use_effects_service && tts_effects_breaker_open())
		return "[filename].ogg"
	// The effects service and its fallback already ran for this file and failed; both logged it.
	if(effect_attempted)
		return null
	var/datum/callback/play_tts_cb = CALLBACK(src, PROC_REF(play_tts), speaker, listener, filename, is_local, effect, preSFX, postSFX, whisper, use_effects_service)
	if(LAZYLEN(tts_effects_queue[voice]))
		LAZYADD(tts_effects_queue[voice], play_tts_cb)
		return null
	LAZYADD(tts_effects_queue[voice], play_tts_cb)
	if(use_effects_service)
		request_sound_effect(effect, "[filename].ogg", voice)
		return null
	apply_sound_effect(effect, "[filename].ogg", voice)
	for(var/datum/callback/cb in tts_effects_queue[voice])
		tts_effects_queue[voice] -= cb
		if(cb == play_tts_cb)
			continue
		cb.InvokeAsync()
	tts_effects_queue -= voice
	return voice

/// Whether the effects service breaker is open: effect requests are skipped and voices play without effects.
/datum/controller/subsystem/tts/proc/tts_effects_breaker_open()
	return world.time < tts_effects_breaker_until

/**
 * Applies a sound effect through the local effects service (config TTS_EFFECTS_URL), so DreamDaemon does not fork.
 * The callbacks queued in tts_effects_queue for `voice` are invoked once the file is ready or the fallback has run.
 */
/datum/controller/subsystem/tts/proc/request_sound_effect(effect, filename_input, voice)
	var/static/list/effect_names = list(
		"[SOUND_EFFECT_RADIO]" = "radio",
		"[SOUND_EFFECT_ROBOT]" = "robot",
		"[SOUND_EFFECT_RADIO_ROBOT]" = "radio_robot",
		"[SOUND_EFFECT_MEGAPHONE]" = "megaphone",
		"[SOUND_EFFECT_MEGAPHONE_ROBOT]" = "megaphone_robot",
		"[SOUND_EFFECT_MASKFILTER]" = "maskfilter",
		"[SOUND_EFFECT_RADIO_MASKFILTER]" = "radio_maskfilter",
		"[SOUND_EFFECT_OLD_VOCODER]" = "old_vocoder",
	)
	var/effect_name = effect_names["[effect]"]
	if(!effect_name)
		flush_tts_effects_queue(voice)
		CRASH("Invalid sound effect chosen.")

	filename_input = filename_sanitize(filename_input)
	var/filename_output = filename_sanitize(voice)
	var/list/body = list("effect" = effect_name, "input" = filename_input, "output" = filename_output)
	var/datum/callback/cb = CALLBACK(src, PROC_REF(sound_effect_callback), effect, filename_input, voice)
	tts_effects_in_flight[voice] = addtimer(CALLBACK(src, PROC_REF(sound_effect_timeout), effect, filename_input, voice), TTS_EFFECTS_REQUEST_TIMEOUT, TIMER_STOPPABLE)
	try
		SShttp.create_async_request(RUSTG_HTTP_METHOD_POST, CONFIG_GET(string/tts_effects_url), json_encode(body), list("content-type" = "application/json"), cb, TTS_EFFECTS_REQUEST_TIMEOUT / (1 SECONDS))
	catch(var/exception/request_exception)
		if(end_sound_effect_request(voice))
			sound_effect_failed(effect, filename_input, voice, "request not started: [request_exception.name]")

/// Stops the watchdog of a request in flight. Returns FALSE if the request already ended (answered or timed out).
/datum/controller/subsystem/tts/proc/end_sound_effect_request(voice)
	if(!(voice in tts_effects_in_flight))
		return FALSE
	deltimer(tts_effects_in_flight[voice])
	tts_effects_in_flight -= voice
	return TRUE

/datum/controller/subsystem/tts/proc/sound_effect_timeout(effect, filename_input, voice)
	tts_effects_in_flight -= voice
	sound_effect_failed(effect, filename_input, voice, "no reply in [TTS_EFFECTS_REQUEST_TIMEOUT / 10] seconds")

/datum/controller/subsystem/tts/proc/sound_effect_callback(effect, filename_input, voice, datum/http_response/response)
	// A late reply after the watchdog already ran the fallback.
	if(!end_sound_effect_request(voice))
		return
	var/error = effects_response_error(response, voice)
	if(error)
		sound_effect_failed(effect, filename_input, voice, error)
		return

	tts_effects_failures = 0
	tts_effects_breaker_until = 0
	flush_tts_effects_queue(voice)

/// Returns why an effects service reply for `voice` failed, or null when the effect file is ready.
/datum/controller/subsystem/tts/proc/effects_response_error(datum/http_response/response, voice)
	if(response.errored)
		. = "request error: [response.error]"
		if(findtextEx(response.error, TTS_RUST_G_STATUS_ERROR))
			. += "; rust_g drops the reply body of an error status, the effects service log has the reason"
		return
	var/list/result = safe_json_decode(response.body)
	if(response.status_code != 200 || !islist(result) || !result["ok"])
		return "status [response.status_code]: [islist(result) ? result["error"] : "invalid response"]"
	if(!fexists(voice))
		return "output file missing"
	return null

/**
 * Logs a failed effects service request and applies the effect with the synchronous ffmpeg call instead.
 * Once TTS_EFFECTS_BREAKER_FAILURES requests in a row have failed, trips the breaker and plays the waiting lines
 * without the effect: ffmpeg through the shell costs the main thread tens of milliseconds per file.
 */
/datum/controller/subsystem/tts/proc/sound_effect_failed(effect, filename_input, voice, error)
	error = format_effects_error(error)
	tts_effects_failures++
	if(tts_effects_failures >= TTS_EFFECTS_BREAKER_FAILURES)
		if(!tts_effects_breaker_open())
			tts_effects_breaker_until = world.time + TTS_EFFECTS_BREAKER_COOLDOWN
			log_debug("TTS effects service failed [tts_effects_failures] times in a row; voices play without effects for [TTS_EFFECTS_BREAKER_COOLDOWN / (1 MINUTES)] minutes.")
		log_debug("TTS effects service failed for [voice] ([error]), playing it without the effect.")
		flush_tts_effects_queue(voice)
		return
	log_debug("TTS effects service failed for [voice] ([error]), falling back to ffmpeg via shell.")
	// The fallback blocks on ffmpeg, so it runs from a timer rather than inside the SShttp callback.
	addtimer(CALLBACK(src, PROC_REF(apply_sound_effect_fallback), effect, filename_input, voice))

/// Returns the effects service or rust_g error text cut to TTS_EFFECTS_ERROR_LOG_LENGTH characters and HTML-encoded, since log_debug also reaches admins' chat.
/datum/controller/subsystem/tts/proc/format_effects_error(error)
	return html_encode(copytext_char("[error]", 1, TTS_EFFECTS_ERROR_LOG_LENGTH + 1))

/// Applies the effect with ffmpeg through the shell after a failed service request, then plays the lines waiting for `voice`; skips ffmpeg when the breaker tripped after the failure.
/datum/controller/subsystem/tts/proc/apply_sound_effect_fallback(effect, filename_input, voice)
	// The breaker may have tripped between the failure and this timer.
	if(tts_effects_breaker_open())
		log_debug("TTS effects breaker tripped before the ffmpeg fallback for [voice] ran, playing it without the effect.")
		flush_tts_effects_queue(voice)
		return
#ifdef UNIT_TESTS
	if(effect_fallback_stub)
		effect_fallback_stub.Invoke(effect, filename_input, voice)
		flush_tts_effects_queue(voice)
		return
#endif
	apply_sound_effect(effect, filename_input, voice)
	flush_tts_effects_queue(voice)

/// Invokes every callback waiting for `voice` exactly once and drops its queue entry.
/datum/controller/subsystem/tts/proc/flush_tts_effects_queue(voice)
	var/list/callbacks = tts_effects_queue[voice]
	tts_effects_queue -= voice
	for(var/datum/callback/cb as anything in callbacks)
		cb.InvokeAsync()

/datum/controller/subsystem/tts/proc/play_sfx(mob/listener, sfx, channel, volume, environment)
	var/sound/output = sound(sfx)
	output.status = SOUND_STREAM
	output.wait = TRUE
	output.channel = channel
	output.volume = volume
	output.environment = environment
	SEND_SOUND(listener, output)

/// Returns the sound channel reserved for `owner`'s local speech, reserving one on first use. The channel is freed when `owner` is deleted.
/datum/controller/subsystem/tts/proc/get_local_channel_by_owner(datum/owner)
	var/channel = tts_local_channels_by_owner[owner]
	if(!isnull(channel))
		return channel
	// A deleted speaker would never send the signal that frees its channel.
	if(QDELETED(owner))
		return SSsounds.random_available_channel()
	channel = SSsounds.reserve_sound_channel()
	if(!channel)
		return channel
	tts_local_channels_by_owner[owner] = channel
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(on_local_channel_owner_deleted))
	return channel

/// Forgets a deleted speaker and gives its local speech channel back to SSsounds.
/datum/controller/subsystem/tts/proc/on_local_channel_owner_deleted(datum/owner)
	SIGNAL_HANDLER
	var/channel = tts_local_channels_by_owner[owner]
	tts_local_channels_by_owner -= owner
	if(channel)
		SSsounds.free_sound_channel(channel)

/datum/controller/subsystem/tts/proc/cleanup_tts_file(filename)
	fdel(filename)

/datum/controller/subsystem/tts/proc/get_available_seeds(owner)
	var/list/_tts_seeds_names = list()
	_tts_seeds_names |= tts_seeds_names

	if(!ismob(owner))
		return _tts_seeds_names

	var/mob/M = owner

	if(!M.client)
		return _tts_seeds_names

	for(var/donator_level in 0 to DONATOR_LEVEL_MAX)
		if(M.client.donator_level < donator_level)
			_tts_seeds_names -= tts_seeds_names_by_donator_levels["[donator_level]"]
	return _tts_seeds_names

/datum/controller/subsystem/tts/proc/get_random_seed(owner)
	return pick(get_available_seeds(owner))

/datum/controller/subsystem/tts/proc/sanitize_tts_input(message)
	var/hash
	if(sanitized_messages_caching)
		hash = rustg_hash_string(RUSTG_HASH_MD5, message)
		if(sanitized_messages_cache[hash])
			sanitized_messages_cache_hit++
			return sanitized_messages_cache[hash]
		sanitized_messages_cache_miss++
	. = message
	. = trim(.)
	. = regex(@"<[^>]*>", "g").Replace(., "")
	. = html_decode(.)
	. = regex(@"[^a-zA-Z0-9а-яА-ЯёЁѣѢІіäÄöÖØøÆæÅåÄäꝎꝏꜼꜽŒœ#,!?+./ \r\n\t:—()-]", "g").Replace(., "")
	. = replacetext(., regex(@"(?<![a-zA-Zа-яёА-ЯЁ])[a-zA-Zа-яёА-ЯЁ]+?(?![a-zA-Zа-яёА-ЯЁ])", "igm"), /proc/tts_word_replacer)
	for(var/job in tts_job_replacements)
		. = replacetext(., regex(job, "igm"), tts_job_replacements[job])
	. = rustlib_latin_to_cyrillic(.)
	. = replacetext(., regex(@"-?\d+\.\d+", "g"), /proc/dec_in_words)
	. = replacetext(., regex(@"-?\d+", "g"), /proc/num_in_words)
	if(sanitized_messages_caching)
		sanitized_messages_cache[hash] = .

/proc/tts_cast(atom/speaker, mob/listener, message, seed_name, is_local = TRUE, effect = SOUND_EFFECT_NONE, traits = TTS_TRAIT_RATE_FASTER, preSFX = null, postSFX = null, atom/effect_owner = null)
	var/override = SOUND_EFFECT_NONE
	var/mob/living/speaker_mob = isliving(effect_owner) ? effect_owner : (isliving(speaker) ? speaker : null)

	if(speaker_mob)
		override = speaker_mob.tts_effect_override

	if(override != SOUND_EFFECT_NONE)
		var/list/sub_map = SStts.tts_effect_map["[override]"]

		if(sub_map)
			var/new_effect = sub_map["[effect]"]

			if(!isnull(new_effect))
				effect = new_effect
			else
				effect = override

	SStts.get_tts(speaker, listener, message, seed_name, is_local, effect, traits, preSFX, postSFX)

/proc/tts_word_replacer(word)
	var/static/list/tts_replacement_list
	if(!tts_replacement_list)
		tts_replacement_list = list(\
			"нт" = "Эн Тэ",
			"смо" = "Эс Мэ О",
			"гп" = "Гэ Пэ",
			"рд" = "Эр Дэ",
			"гсб" = "Гэ Эс Бэ",
			"срп" = "Эс Эр Пэ",
			"цк" = "Цэ Каа",
			"рнд" = "Эр Эн Дэ",
			"сб" = "Эс Бэ",
			"рцд" = "Эр Цэ Дэ",
			"брпд" = "Бэ Эр Пэ Дэ",
			"рпд" = "Эр Пэ Дэ",
			"рпед" = "Эр Пед",
			"тсф" = "Тэ Эс Эф",
			"срт" = "Эс Эр Тэ",
			"обр" = "О Бэ Эр",
			"кпк" = "Кэ Пэ Каа",
			"пда" = "Пэ Дэ А",
			"id" = "Ай Ди",
			"мщ" = "Эм Ще",
			"вт" = "Вэ Тэ",
			"ерп" = "Йе Эр Пэ",
			"се" = "Эс Йе",
			"апц" = "А Пэ Цэ",
			"лкп" = "Эл Ка Пэ",
			"см" = "Эс Эм",
			"ека" = "Йе Ка",
			"ка" = "Кэ А",
			"бса" = "Бэ Эс Аа",
			"тк" = "Тэ Ка",
			"бфл" = "Бэ Эф Эл",
			"бщ" = "Бэ Щэ",
			"кк" = "Кэ Ка",
			"ск" = "Эс Ка",
			"зк" = "Зэ Ка",
			"ерт" = "Йе Эр Тэ",
			"вкд" = "Вэ Ка Дэ",
			"нтр" = "Эн Тэ Эр",
			"пнт" = "Пэ Эн Тэ",
			"авд" = "А Вэ Дэ",
			"пнв" = "Пэ Эн Вэ",
			"ссд" = "Эс Эс Дэ",
			"кпб" = "Кэ Пэ Бэ",
			"сссп" = "Эс Эс Эс Пэ",
			"крб" = "Ка Эр Бэ",
			"бд" = "Бэ Дэ",
			"сст" = "Эс Эс Тэ",
			"скс" = "Эс Ка Эс",
			"икн" = "И Ка Эн",
			"нсс" = "Эн Эс Эс",
			"емп" = "Йе Эм Пэ",
			"бс" = "Бэ Эс",
			"цкс" = "Цэ Ка Эс",
			"срд" = "Эс Эр Дэ",
			"жпс" = "Джи Пи Эс",
			"gps" = "Джи Пи Эс",
			"ннксс" = "Эн Эн Ка Эс Эс",
			"ss" = "Эс Эс",
			"сс" = "Эс Эс",
			"тесла" = "тэсла",
			"трейзен" = "трэйзэн",
			UNLINT("нанотрейзен") = "нанотрэйзэн",
			"мед" = "м ед",
			"кз" = "Кэ Зэ",
			"днк" = "дэ эн ка",
			"бсх" = "бэ эс ха",
			"исн" = "И Эс Эн",
			"акн" = "А Кэ Эн",
		)
	var/match = tts_replacement_list[lowertext(word)]
	if(match)
		return match
	return word
