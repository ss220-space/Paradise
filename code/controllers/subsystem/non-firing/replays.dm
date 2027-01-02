/// `replay_tick` answer: the recorder still records
#define REPLAY_TICK_RECORDING (1<<0)
/// `replay_tick` answer: the log lost all open windows, each one has to be sent whole again
#define REPLAY_TICK_WINDOWS_LOST (1<<2)
/// `replay_tick` answer: the log lacks the state and the damage of mobs, all have to be told again
#define REPLAY_TICK_VALUES_LOST (1<<3)
/// `replay_tick` answer: the library reads what is in the holders of `changed_chemicals`. Without it nobody takes any off that list
#define REPLAY_TICK_TAKES_CHEMICALS (1<<4)
/// The number of holders that the library has read, from a `replay_tick` answer
#define REPLAY_TICK_HOLDERS(answer) (((answer) >> 8) & 255)
/// The answer of `replay_start` when the recording runs
#define REPLAY_START_OK "ok"
/// The answer of `replay_pause` and `replay_resume` when the recording pauses or goes on
#define REPLAY_SWITCHED 1
/// How often the recorder looks whether players still see things glide from tile to tile
#define REPLAY_GLIDING_INTERVAL (1 MINUTES)
/// What the library's word on gliding begins with when things jump
#define REPLAY_GLIDING_OFF "off"
/// The audience of a chat message that every client gets
#define REPLAY_EVERYONE 1

#define REPLAY_BUTTON_LEFT 1
#define REPLAY_BUTTON_RIGHT 2
#define REPLAY_BUTTON_MIDDLE 3
#define REPLAY_BUTTON_SHIFT (1<<2)
#define REPLAY_BUTTON_CTRL (1<<3)
#define REPLAY_BUTTON_ALT (1<<4)

// Intents, numbered as the log format has them. 0 is none
#define REPLAY_INTENT_HELP 1
#define REPLAY_INTENT_DISARM 2
#define REPLAY_INTENT_GRAB 3
#define REPLAY_INTENT_HARM 4

#define REPLAY_CALL(func, args...) call_ext(file_path, "byond:[#func]")(##args)

/**
 * Feeds the round recorder, a native library that writes the round to a binary log in the round's log folder.
 *
 * The library reads atoms, clients, sounds and animations from the engine by itself. DM starts and stops it, calls it once per tick,
 * and tells it what the engine doesn't show: chat, input, windows, flicks and round events. Windows are in `replay_windows.dm`.
 */
SUBSYSTEM_DEF(replays)
	name = "Replays"
	ss_flags = SS_NO_FIRE
	init_stage = INITSTAGE_LAST
	/// Whether the library takes calls now. Read through `REPLAY_RECORDING`
	var/recording = FALSE
	/// The `world.time` of the last tick that the library took. It takes each tick once
	var/recorded_at
	/// Whether an admin paused the recording. `recording` stays set: the library drops what the log must not have, and still takes what lasts
	var/paused = FALSE
	/// The ckey of the admin who ended the pause, until the log goes on and can take the note about it
	var/resumed_by
	/// Whether the Master said that all of init is over. Nothing can be recorded before
	var/is_init_over = FALSE
	/// Whether the library was already asked to start. It refuses a second start in one process
	var/start_attempted = FALSE
	/// The type of the library that `Initialize()` looks for
	var/library_type = /datum/replay_library
	/// The library found by `Initialize()`, until `start_recording()` takes it
	var/datum/replay_library/found_library
	/// The note about the map control as JSON, made by `Initialize()`: reading the interface file can take tens of milliseconds, which a start in the middle of a round should not add
	var/skin_note
	/// Whether the end of the round is already in the log: the ticker reports it twice
	var/round_end_noted = FALSE
	/// The library that records, from the start, which tells it who hides before it begins, until `Shutdown()`. A start that fails clears it
	var/datum/replay_library/library
	/// Plane masters of the default screens, one group for each number of levels below the viewed one. They live as long as the recording
	var/list/datum/plane_master_group/hudless/default_screen/default_screens = list()
	/// The timer that looks whether things still glide, from a successful start until `Shutdown()`
	var/gliding_timer
	/// Whether the game's log already says that things stopped gliding, which nothing undoes in a round
	var/gliding_end_noted = FALSE
	/// The living mobs whose damage may have changed since the last tick, as keys. Empty while nothing is recorded
	var/list/changed_damage = list()
	/// Reagent holders whose contents may have changed, as keys, in the order of their first change. The library reads some of them with each tick
	var/list/changed_chemicals = list()
	/// Whether `/datum/reagents/proc/update_total()` puts holders on `changed_chemicals`. Only while the library takes them off again
	var/takes_chemicals = FALSE
	/// Whether the server's log already says that the library refuses lines of the game's logs
	var/log_failure_noted = FALSE
	/// Whether the server's log already says that the library refuses how mobs fare
	var/values_failure_noted = FALSE
	/// Open windows that wait to be sent whole again, each as a list of the viewer's ckey and the window's id
	var/list/windows_to_resend
	/// The names of the rows of the MC tab as they were sent last, a JSON text. Null while the log has no such window
	var/recorded_mc_rows
	/// The names of the rows of the status tab that everybody has, kept like `recorded_mc_rows`
	var/recorded_shared_status_rows
	/// The list of ranks as it was sent last, a JSON text. Null while the log has no such window
	var/recorded_ranks
	/// The list of who is behind the false keys, kept like `recorded_ranks`
	var/recorded_hidden
	/// Whether the ranks are to be told with the next tick, as somebody's rights changed
	var/ranks_changed = FALSE
	/// Whether the library ever hid a player or showed one again
	var/can_hide = FALSE
	/// Whether the library ever failed to do so
	var/hiding_failed = FALSE
	/// Whether the log already says that it failed
	var/hiding_failure_noted = FALSE
	/// Those of whom the log says that they are in Big Brother Mode: their keys by their ckeys
	var/list/noted_big_brothers = list()

/datum/controller/subsystem/replays/Initialize()
	if(start_attempted)
		return SS_INIT_NO_NEED
	var/is_enabled = CONFIG_GET(flag/replays_enabled)
	var/datum/replay_library/new_library = new library_type
	if(!new_library.find_file())
		if(is_enabled)
			log_world("Round recorder stays off: its library is not next to the server binary.")
		return SS_INIT_NO_NEED
	found_library = new_library
	skin_note = json_encode(get_skin_note(file2text('interface/skin.dmf')))
	return is_enabled ? SS_INIT_SUCCESS : SS_INIT_NO_NEED

/datum/controller/subsystem/replays/Recover()
	recording = SSreplays.recording
	recorded_at = SSreplays.recorded_at
	paused = SSreplays.paused
	resumed_by = SSreplays.resumed_by
	is_init_over = SSreplays.is_init_over
	start_attempted = SSreplays.start_attempted
	found_library = SSreplays.found_library
	skin_note = SSreplays.skin_note
	round_end_noted = SSreplays.round_end_noted
	library = SSreplays.library
	default_screens = SSreplays.default_screens
	changed_damage = SSreplays.changed_damage
	changed_chemicals = SSreplays.changed_chemicals
	takes_chemicals = SSreplays.takes_chemicals
	log_failure_noted = SSreplays.log_failure_noted
	values_failure_noted = SSreplays.values_failure_noted
	windows_to_resend = SSreplays.windows_to_resend
	recorded_mc_rows = SSreplays.recorded_mc_rows
	recorded_shared_status_rows = SSreplays.recorded_shared_status_rows
	recorded_ranks = SSreplays.recorded_ranks
	recorded_hidden = SSreplays.recorded_hidden
	ranks_changed = SSreplays.ranks_changed
	can_hide = SSreplays.can_hide
	hiding_failed = SSreplays.hiding_failed
	hiding_failure_noted = SSreplays.hiding_failure_noted
	noted_big_brothers = SSreplays.noted_big_brothers
	gliding_end_noted = SSreplays.gliding_end_noted
	if(library)
		watch_gliding()
		RegisterSignal(SSticker, COMSIG_TICKER_GAME_STATE_CHANGED, PROC_REF(on_game_state_changed))
		RegisterSignal(SSmapping, COMSIG_PLANE_OFFSET_INCREASE, PROC_REF(on_plane_offset_increase))

/// Returns what the library said when it closed the log, or null if nothing was recorded.
/datum/controller/subsystem/replays/Shutdown()
	if(!library)
		return
	recording = FALSE
	paused = FALSE
	resumed_by = null
	changed_damage.Cut()
	take_chemicals(NONE)
	deltimer(gliding_timer)
	gliding_timer = null
	UnregisterSignal(SSticker, COMSIG_TICKER_GAME_STATE_CHANGED)
	UnregisterSignal(SSmapping, COMSIG_PLANE_OFFSET_INCREASE)
	var/datum/replay_library/stopped_library = library
	library = null
	var/status
	try
		status = stopped_library.stop()
	catch(var/exception/error)
		status = json_encode(list("reason" = "[error]"))
	forget_windows() // The library writes a last tick while it stops, and mobs in the lobby get their real names back here
	QDEL_LIST(default_screens)
	log_world("Round recorder stopped: [status]")
	return status

/datum/controller/subsystem/replays/stat_entry(msg)
	return ..("[msg][recording ? (paused ? "Paused" : "Recording") : "Off"]")

/datum/controller/subsystem/replays/get_metrics()
	. = ..()
	if(recording)
		.["custom"] = safe_json_decode(library?.status()) || list()

/datum/controller/subsystem/replays/CanProcCall(procname)
	return FALSE

/datum/controller/subsystem/replays/vv_edit_var(var_name, var_value)
	return FALSE

/datum/controller/subsystem/replays/can_vv_delete()
	return FALSE

/datum/controller/subsystem/replays/Destroy()
	if(refuse_admin_proccall_delete(src))
		return QDEL_HINT_LETMELIVE
	return ..()

/**
 * Starts the recording if `Initialize()` found the library. The round can have one start. A failed one is logged and leaves the recorder off.
 *
 * Arguments:
 * * is_asked - whether an admin asked for it. Without it the config decides: the Master calls this when all of init is over
 */
/datum/controller/subsystem/replays/proc/start_recording(is_asked = FALSE)
	if(IsAdminAdvancedProcCall())
		return
	if(!is_asked)
		is_init_over = TRUE
	if(start_attempted || !found_library)
		return
	if(!is_asked && !CONFIG_GET(flag/replays_enabled))
		return
	start_attempted = TRUE
	var/datum/replay_library/new_library = found_library
	found_library = null

	var/obj/effect/abstract/replay_probe/probe_obj
	var/mob/replay_probe/probe_mob
	var/answer
	try
		probe_obj = new(null)
		probe_mob = new(null)
		// The picture that the start takes has everybody as the library knows them by then
		library = new_library
		tell_who_hides()
		answer = new_library.start(
			get_log_path(),
			json_encode(get_header()),
			CONFIG_GET(number/replays_max_mb),
			probe_obj,
			probe_mob,
			image('icons/effects/effects.dmi', "nothing"),
			locate(1, 1, 1),
			get_quiet_sounds(),
		)
	catch(var/exception/error)
		answer = "[error]"
	qdel(probe_obj)
	qdel(probe_mob)

	if(answer != REPLAY_START_OK)
		library = null
		forget_windows()
		log_world("Round recorder stays off: [answer]")
		return

	recording = TRUE
	RegisterSignal(SSticker, COMSIG_TICKER_GAME_STATE_CHANGED, PROC_REF(on_game_state_changed))
	RegisterSignal(SSmapping, COMSIG_PLANE_OFFSET_INCREASE, PROC_REF(on_plane_offset_increase))
	watch_gliding()
	log_world("Round recorder started.")
	INVOKE_ASYNC(src, PROC_REF(record_present_state))

/// Starts the timer that looks once a minute whether things still glide.
/datum/controller/subsystem/replays/proc/watch_gliding()
	PRIVATE_PROC(TRUE)
	gliding_timer = addtimer(CALLBACK(src, PROC_REF(check_gliding)), REPLAY_GLIDING_INTERVAL, TIMER_STOPPABLE | TIMER_LOOP | TIMER_DELETE_ME)

/// Writes to the game's log, once in a round, that things jump from tile to tile instead of gliding. The engine turns gliding off for everyone at the first step or bound that is no whole tile, and tells nobody.
/datum/controller/subsystem/replays/proc/check_gliding()
	if(!recording || gliding_end_noted)
		return
	var/gliding = safe_json_decode(library?.status())?["gliding"]
	if(!istext(gliding) || findtext(gliding, REPLAY_GLIDING_OFF) != 1)
		return
	gliding_end_noted = TRUE
	log_world("Things no longer glide from tile to tile, for all players until the server restarts. The round recorder says: [gliding].")

/**
 * Returns the paths of the sounds that stay out of the log. The log names the clients who hear a sound, so these would tell
 * who is staff, or to whom staff wrote.
 *
 * `tools/ci/check_staff_messages.py` fails when staff code sends one client a sound that is neither here nor on its list of ordinary ones.
 */
/datum/controller/subsystem/replays/proc/get_quiet_sounds()
	PRIVATE_PROC(TRUE)
	var/static/list/quiet_sounds = list(
		'sound/effects/adminhelp.ogg',
		'sound/effects/adminticketopen.ogg',
		'sound/effects/headset_message.ogg',
		'sound/effects/internet_request.ogg',
		'sound/items/new_fax_message.ogg',
		'sound/items/PDA/ambicha4-short.ogg',
		'sound/machines/notif1.ogg',
		'sound/misc/ping.ogg',
		'sound/voice/manup1.ogg',
	)
	. = list()
	for(var/quiet_sound in quiet_sounds)
		. += "[quiet_sound]"

/// Records what the library can't read from the engine and what was there before the start.
/datum/controller/subsystem/replays/proc/record_present_state()
	try
		library?.add_note(skin_note, FALSE)
		on_plane_offset_increase(SSmapping, -1, SSmapping.max_plane_offset)
	catch(var/exception/error)
		log_world("The round recorder's library didn't take how the map looks: [error]")
	note_hiding_at_start()
	for(var/client/viewer as anything in GLOB.clients)
		record_map_control(viewer, viewer.view_size?.zoom)
	record_sound_channels()
	record_volume_mixers()
	for(var/datum/tgui/ui as anything in SStgui.all_uis.Copy())
		if(recording && ui.window?.client)
			record_open_tgui(ui)

/**
 * Returns the note about the map control: its style and font, and the files of all fonts that map text may name.
 *
 * Arguments:
 * * skin - the text of the interface file
 */
/datum/controller/subsystem/replays/proc/get_skin_note(skin)
	var/static/regex/map_control = regex(@{"\n\telem "map"\r?\n((?:\t\t[^\n]*\n)+)"})
	var/static/regex/parameter = regex(@{"(?:^|\n)\t\t(style|font-family|font-size|text-color) = ([^\r\n]*)"}, "g")
	. = list("kind" = "skin")
	if(!map_control.Find(skin))
		return
	var/parameters = map_control.group[1]
	parameter.next = 1
	while(parameter.Find(parameters))
		var/value = parameter.group[2]
		if(findtext(value, "\"") == 1)
			value = copytext(value, 2, -1)
		.[parameter.group[1]] = replacetext(replacetext(value, "\\t", "\t"), "\\\"", "\"")
	var/list/fonts = list()
	for(var/datum/font/font as anything in subtypesof(/datum/font))
		if(type2parent(font) == /datum/font) // The types below are sizes of the same font
			fonts += list(list("name" = initial(font.name), "file" = "[initial(font.font_family)]"))
	.["fonts"] = fonts

/// Returns a path in the round's log folder that no file has yet: without a round id, all rounds of a day share one folder.
/datum/controller/subsystem/replays/proc/get_log_path()
	PRIVATE_PROC(TRUE)
	var/number = 1
	do
		. = "[GLOB.log_directory]/replays[number > 1 ? "-[number]" : ""].bin"
		number++
	while(fexists(.))

/// Returns what the header of the log says about the round and the code it ran.
/datum/controller/subsystem/replays/proc/get_header()
	PRIVATE_PROC(TRUE)
	return list(
		"repo" = GLOB.revision_info.repo,
		"commit" = GLOB.revision_info.commit_hash,
		"originmastercommit" = GLOB.revision_info.originmastercommit,
		"round_id" = GLOB.round_id,
		"server" = CONFIG_GET(string/servername),
		"map" = SSmapping.map_datum?.name,
		"utc" = time2text(world.realtime, "YYYY-MM-DDThh:mm:ssZ", 0),
		"planes" = list(
			"lowest" = LOWEST_EVER_PLANE,
			"range" = PLANE_RANGE,
			"light" = list(LIGHTING_PLANE, O_LIGHTING_VISUAL_PLANE, EMISSIVE_PLANE),
		),
	)

/// Lets the library take one tick, and closes the log when the library ended it or fails. What changes after the call is in the log's next tick.
/// Only for `/world/Tick()`, and for SSair in a tick in which it starts MILLA's threads.
/datum/controller/subsystem/replays/proc/record_tick()
	recorded_at = world.time
	if(length(changed_damage))
		record_damage()
	if(ranks_changed)
		record_changed_ranks()
	var/answer = NONE
	var/failure
	try
		answer = library?.tick(world.time, world.tick_usage, changed_chemicals)
	catch(var/exception/error)
		failure = json_encode(list("reason" = "[error]"))
	if(!(answer & REPLAY_TICK_RECORDING))
		recording = FALSE
		var/status = Shutdown()
		report_early_end(failure || status)
		return
	take_chemicals(answer)
	if(answer & REPLAY_TICK_VALUES_LOST)
		record_all_mobs()
	if(answer & REPLAY_TICK_WINDOWS_LOST)
		queue_open_windows()
		record_sound_channels()
		record_volume_mixers()
		if(!isnull(resumed_by))
			add_admin_note("resumed", resumed_by)
			resumed_by = null
			note_past_end()
			note_big_brothers()
		hiding_failure_noted = FALSE // The log may have lost it
		note_failed_hiding()
	if(windows_to_resend)
		resend_windows()

/**
 * Tells the admins and the logs that the recording ended while the round goes on.
 *
 * Arguments:
 * * status - what the library says about the recording, as JSON text
 */
/datum/controller/subsystem/replays/proc/report_early_end(status)
	PRIVATE_PROC(TRUE)
	log_world("Round recorder ended its log early: [status]")
	log_admin("Round recorder ended its log early: [status]")
	var/reason = safe_json_decode(status)?["reason"]
	message_admins("Запись раунда прервалась и до конца раунда не возобновится.[reason ? " Причина: [html_encode(reason)]" : ""]")

/// Closes the log and turns the recorder off when the library that records is deleted. Called while the library still takes calls.
/datum/controller/subsystem/replays/proc/on_library_deleted(datum/replay_library/deleted)
	if(library != deleted)
		return
	var/was_recording = recording
	Shutdown()
	if(was_recording)
		report_early_end(json_encode(list("reason" = "library datum deleted")))

/// Returns whether somebody has every right, and tells them if not. The check of the verbs alone is content with any one right of R_HOST.
/datum/controller/subsystem/replays/proc/is_host(client/user)
	return check_rights_client(R_HOST, TRUE, user, all = TRUE)

ADMIN_VERB_VISIBILITY(stop_round_recording, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(stop_round_recording, R_HOST, "Stop Round Recording", "Ends the recording of this round. It can't be started again in this round.", ADMIN_CATEGORY_SERVER)
	if(!SSreplays.is_host(user))
		return
	if(!REPLAY_RECORDING)
		to_chat(user, span_warning("Запись раунда не идёт."), confidential = TRUE)
		return
	if(alert(user, "Остановить запись раунда? Возобновить её в этом раунде будет нельзя, для этого есть пауза.", "Запись раунда", "Остановить", "Отмена") != "Остановить")
		return
	if(!SSreplays.is_host(user))
		return
	SSreplays.stop_by_admin(user)
	BLACKBOX_LOG_ADMIN_VERB("Stop Round Recording")

ADMIN_VERB_VISIBILITY(start_round_recording, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(start_round_recording, R_HOST, "Start Round Recording", "Starts the recording of this round, if it was not recorded before.", ADMIN_CATEGORY_SERVER)
	if(!SSreplays.is_host(user))
		return
	var/refusal = SSreplays.get_start_refusal()
	if(refusal)
		to_chat(user, span_warning(refusal), confidential = TRUE)
		return
	if(alert(user, "Начать запись раунда? Игра может замереть примерно на секунду.", "Запись раунда", "Начать", "Отмена") != "Начать")
		return
	if(!SSreplays.is_host(user))
		return
	SSreplays.start_by_admin(user)
	BLACKBOX_LOG_ADMIN_VERB("Start Round Recording")

ADMIN_VERB_VISIBILITY(pause_round_recording, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(pause_round_recording, R_HOST, "Pause Round Recording", "Pauses the recording of this round. What happens in the pause is not recorded.", ADMIN_CATEGORY_SERVER)
	if(!SSreplays.is_host(user))
		return
	if(!REPLAY_RECORDING || SSreplays.paused)
		to_chat(user, span_warning(REPLAY_RECORDING ? "Запись раунда уже на паузе." : "Запись раунда не идёт."), confidential = TRUE)
		return
	if(alert(user, "Приостановить запись раунда? То, что произойдёт во время паузы, в запись не попадёт.", "Запись раунда", "Приостановить", "Отмена") != "Приостановить")
		return
	if(!SSreplays.is_host(user))
		return
	SSreplays.pause_by_admin(user)
	BLACKBOX_LOG_ADMIN_VERB("Pause Round Recording")

ADMIN_VERB_VISIBILITY(resume_round_recording, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(resume_round_recording, R_HOST, "Resume Round Recording", "Goes on with the paused recording of this round.", ADMIN_CATEGORY_SERVER)
	if(!SSreplays.is_host(user))
		return
	if(!REPLAY_RECORDING || !SSreplays.paused)
		to_chat(user, span_warning(REPLAY_RECORDING ? "Запись раунда не на паузе." : "Запись раунда не идёт."), confidential = TRUE)
		return
	if(alert(user, "Продолжить запись раунда? Игра может замереть примерно на секунду.", "Запись раунда", "Продолжить", "Отмена") != "Продолжить")
		return
	if(!SSreplays.is_host(user))
		return
	SSreplays.resume_by_admin(user)
	BLACKBOX_LOG_ADMIN_VERB("Resume Round Recording")

/// Returns a text for the admin that tells why the recording can't start now, or null if it can.
/datum/controller/subsystem/replays/proc/get_start_refusal()
	if(recording)
		return "Запись раунда уже идёт."
	if(start_attempted)
		return "Запись в этом раунде уже запускали, начать её заново нельзя."
	if(!is_init_over)
		return "Сервер ещё загружается."
	if(!found_library)
		return "Рядом с сервером нет библиотеки записи."
	if(length(GLOB.staff_texts))
		return "У игрока на экране текст от администрации, который не должен попасть в запись. Попробуйте позже."

/// Starts the recording in a round that has none, for an admin who asked for it.
/datum/controller/subsystem/replays/proc/start_by_admin(client/user)
	var/refusal = get_start_refusal() // It can have changed while the admin was asked
	if(refusal)
		to_chat(user, span_warning(refusal), confidential = TRUE)
		return
	start_recording(is_asked = TRUE)
	log_admin("[key_name(user)] [recording ? "started the round recorder" : "tried to start the round recorder, the server's log has the reason why it stays off"].")
	if(recording)
		add_admin_note("started", user?.ckey)
		note_past_end()
	message_admins("[key_name_admin(user)] [recording ? "начал(а) запись раунда." : "хотел(а) начать запись раунда, но она не началась. Причина в логе сервера."]")

/// Pauses the recording for an admin who asked for it. The log stays open.
/datum/controller/subsystem/replays/proc/pause_by_admin(client/user)
	if(!recording || paused)
		return
	add_admin_note("paused", user?.ckey)
	if(!call_switch(TRUE))
		add_admin_note("pause_failed", user?.ckey)
		message_admins("[key_name_admin(user)] хотел(а) приостановить запись раунда, но она продолжается.")
		return
	paused = TRUE
	resumed_by = null
	changed_damage.Cut()
	take_chemicals(NONE)
	log_admin("[key_name(user)] paused the round recorder.")
	message_admins("[key_name_admin(user)] приостановил(а) запись раунда.")

/// Goes on with a paused recording for an admin who asked for it.
/datum/controller/subsystem/replays/proc/resume_by_admin(client/user)
	if(!recording || !paused)
		return
	if(!call_switch(FALSE))
		message_admins("[key_name_admin(user)] хотел(а) продолжить запись раунда, но она остаётся на паузе.")
		return
	paused = FALSE
	resumed_by = "[user?.ckey]"
	log_admin("[key_name(user)] resumed the round recorder.")
	message_admins("[key_name_admin(user)] продолжил(а) запись раунда.")

/// Tells the library to pause (`TRUE`) or to go on (`FALSE`). Returns whether it did. If not, the admin log has the reason.
/datum/controller/subsystem/replays/proc/call_switch(is_pause)
	PRIVATE_PROC(TRUE)
	var/reason = "there is no recording"
	try
		. = (is_pause ? library?.pause() : library?.resume()) == REPLAY_SWITCHED
	catch(var/exception/error)
		reason = "[error]"
	if(!.)
		log_admin("The round recorder's library didn't [is_pause ? "pause" : "resume"]: [reason]")

/// Writes to the staff track of the log what an admin did to the recording. If the library refuses the note, the admin log says so.
/datum/controller/subsystem/replays/proc/add_admin_note(kind, ckey)
	PRIVATE_PROC(TRUE)
	try
		library?.add_note(json_encode(list("kind" = kind, "by" = is_big_brother(ckey) ? null : ckey)), REPLAY_NOTE_STAFF)
	catch(var/exception/error)
		log_admin("The round recorder's library didn't take the note \"[kind]\": [error]")

/// Closes the log and turns the recorder off for the rest of the round, for an admin who asked for it. The round goes on.
/datum/controller/subsystem/replays/proc/stop_by_admin(client/user)
	if(!recording)
		return
	log_admin("[key_name(user)] stopped the round recorder.")
	add_admin_note("stopped", user?.ckey)
	var/status = Shutdown()
	var/is_closed = safe_json_decode(status)?["state"] == "ended"
	if(!is_closed)
		log_admin("The round recorder's library didn't close the log: [status]")
	message_admins("[key_name_admin(user)] остановил(а) запись раунда.[is_closed ? "" : " Библиотека записи не закрыла лог, он может быть неполным."]")

/**
 * Records a chat message without its links, which can carry an admin's token. A message that reached no client is not recorded, nor is one marked with `CHAT_NOT_RECORDED`.
 *
 * Arguments:
 * * target - what `to_chat()` was given: a client, a mob, a mind or a list of them
 * * list/client/audience - the clients found in `target`
 * * list/message_data - the message, as `to_chat()` builds it
 * * confidential - the sender's mark, or null if there is none
 */
/datum/controller/subsystem/replays/proc/record_chat(target, list/client/audience, list/message_data, confidential)
	if(confidential == CHAT_NOT_RECORDED)
		return
	var/everyone = target == GLOB.clients
	if(!everyone && !length(audience))
		return
	var/text = message_data["html"]
	var/is_html = !!text
	if(!is_html)
		text = message_data["text"]
	if(findtext(text, "href"))
		text = cut_tag_links(text)
	var/kind = message_data["type"]
	library?.add_chat(everyone ? REPLAY_EVERYONE : audience, kind, text, is_html, get_chat_mark(target, kind, confidential))

/**
 * Returns whom a chat message is for, one of `REPLAY_CHAT_*`. It is public only if its call says so, by the mark or by a type that players' messages have.
 *
 * Arguments:
 * * target - what `to_chat()` was given
 * * kind - the chat tab, one of `MESSAGE_TYPE_*`, or null
 * * confidential - the sender's mark, or null if there is none
 */
/datum/controller/subsystem/replays/proc/get_chat_mark(target, kind, confidential)
	if(confidential || target == GLOB.admins)
		return REPLAY_CHAT_STAFF
	switch(kind)
		if(MESSAGE_TYPE_ADMINPM, MESSAGE_TYPE_MENTORPM, MESSAGE_TYPE_ADMINCHAT, MESSAGE_TYPE_MENTORCHAT, MESSAGE_TYPE_DEVCHAT, MESSAGE_TYPE_EVENTCHAT, MESSAGE_TYPE_ADMINLOG, MESSAGE_TYPE_ATTACKLOG, MESSAGE_TYPE_DEBUG)
			return REPLAY_CHAT_STAFF
		if(MESSAGE_TYPE_SYSTEM, MESSAGE_TYPE_LOCALCHAT, MESSAGE_TYPE_RADIO, MESSAGE_TYPE_INFO, MESSAGE_TYPE_WARNING, MESSAGE_TYPE_DEADCHAT, MESSAGE_TYPE_OOC, MESSAGE_TYPE_COMBAT)
			return REPLAY_CHAT_PUBLIC
	return isnull(confidential) ? REPLAY_CHAT_UNMARKED : REPLAY_CHAT_PUBLIC

/**
 * Records a click, a double click or a drag.
 *
 * Arguments:
 * * kind - one of `REPLAY_INPUT_*`
 * * client/user - who did it
 * * atom/target - what was clicked or dragged
 * * atom/location - the location of the click, or of the drop
 * * atom/over - what it was dropped on, for a drag
 * * list/modifiers - the click's params as a list
 */
/datum/controller/subsystem/replays/proc/record_pointer(kind, client/user, atom/target, atom/location, atom/over, list/modifiers)
	var/buttons = NONE
	switch(modifiers[BUTTON])
		if(LEFT_CLICK)
			buttons = REPLAY_BUTTON_LEFT
		if(RIGHT_CLICK)
			buttons = REPLAY_BUTTON_RIGHT
		if(MIDDLE_CLICK)
			buttons = REPLAY_BUTTON_MIDDLE
	if(modifiers[SHIFT_CLICK])
		buttons |= REPLAY_BUTTON_SHIFT
	if(modifiers[CTRL_CLICK])
		buttons |= REPLAY_BUTTON_CTRL
	if(modifiers[ALT_CLICK])
		buttons |= REPLAY_BUTTON_ALT

	var/atom/ends_at = over || target
	send_input(
		kind,
		user,
		target,
		isturf(location) ? location : (isatom(ends_at) ? get_turf(ends_at) : null),
		over,
		buttons,
		get_icon_place(modifiers[ICON_X]),
		get_icon_place(modifiers[ICON_Y]),
		istext(modifiers[SCREEN_LOC]) ? modifiers[SCREEN_LOC] : null,
	)

/// Returns the pixel in an icon that a click's parameter names, or -1. A changed client can send any text, and a parameter sent twice is a list. The library refuses a click with a value that is no number.
/datum/controller/subsystem/replays/proc/get_icon_place(value)
	PRIVATE_PROC(TRUE)
	var/place = istext(value) ? text2num(value) : null
	return isnull(place) ? -1 : place

/// Records that `client/user` pressed (`REPLAY_INPUT_KEY_DOWN`) or released (`REPLAY_INPUT_KEY_UP`) the keys of a keybinding. `name` is the keybinding's name, never the keys.
/datum/controller/subsystem/replays/proc/record_keybinding(kind, client/user, name)
	if(!is_hiding_keybinding(user, name))
		send_input(kind, user, name = name)

/// Records an action of a TGUI window by its name. The action's parameters stay out: they hold what the player typed.
/datum/controller/subsystem/replays/proc/record_ui_action(mob/user, datum/tgui/ui, action)
	if(is_telltale_button(user.client, ui.interface))
		return
	var/atom/host = ui.src_object.ui_host(user)
	send_input(REPLAY_INPUT_UI_ACTION, user.client, host, isatom(host) ? get_turf(host) : null, name = action, detail = ui.interface)

/// Records a game verb by its name. `target` is the object the verb belongs to. The verb's arguments stay out.
/datum/controller/subsystem/replays/proc/record_verb(client/user, atom/target, name)
	send_input(REPLAY_INPUT_VERB, user, target, isatom(target) ? get_turf(target) : null, name = name)

/**
 * Keeps a screen object out of the recording, for one that shows a player what only staff may know of.
 * To be called while a recording runs, in the tick that makes the object and before anybody sees it.
 * Returns whether the recording will not have the object. If it returns `FALSE`, the admin log has the reason and the caller must not show the object.
 */
/datum/controller/subsystem/replays/proc/hide_object(atom/movable/screen/hidden)
	var/is_hidden = FALSE
	var/reason = "the library didn't hide it"
	try
		is_hidden = library?.hide(hidden) == REPLAY_HIDDEN
	catch(var/exception/error)
		reason = "[error]"
	if(!is_hidden)
		log_admin("The round recorder could not leave a text from staff out of the recording: [reason]")
	return is_hidden

/// Adds what the user's mob holds and its intent, and passes the input to the library. Inputs are only for staff, as they can tell who is staff or asked it for help.
/datum/controller/subsystem/replays/proc/send_input(kind, client/user, atom/target, turf/place, atom/over, buttons = NONE, icon_x = -1, icon_y = -1, screen, name, detail)
	PRIVATE_PROC(TRUE)
	if(!user)
		return
	var/obj/item/held
	var/intent = 0
	var/mob/user_mob = user.mob
	if(user_mob)
		held = user_mob.get_active_hand()
		switch(user_mob.a_intent)
			if(INTENT_HELP)
				intent = REPLAY_INTENT_HELP
			if(INTENT_DISARM)
				intent = REPLAY_INTENT_DISARM
			if(INTENT_GRAB)
				intent = REPLAY_INTENT_GRAB
			if(INTENT_HARM)
				intent = REPLAY_INTENT_HARM
	library?.add_input(
		kind,
		user,
		isatom(target) ? target : null,
		place,
		isatom(over) ? over : null,
		held,
		buttons,
		intent,
		icon_x,
		icon_y,
		screen,
		name,
		detail,
	)

/// Records whether a mob is conscious, unconscious or dead now. The library reads the first state of each mob by itself. Staff data.
/datum/controller/subsystem/replays/proc/record_state(mob/changed)
	if(!paused)
		record_values(changed, REPLAY_VALUE_STATE, changed.stat)

/// Passes values of a mob on to the library, with the arguments of its `add_values()`. A library without this call must not stop a mob from dying.
/datum/controller/subsystem/replays/proc/record_values(mob/changed, kind, ...)
	PRIVATE_PROC(TRUE)
	try
		library?.add_values(arglist(args))
	catch(var/exception/error)
		if(!values_failure_noted)
			values_failure_noted = TRUE
			log_world("The round recorder's library doesn't take how mobs fare: [error]")

/// Has the damage of a mob told with the next tick, however often it changes until then
/datum/controller/subsystem/replays/proc/queue_damage(mob/living/changed)
	if(!paused)
		changed_damage[changed] = TRUE

/// Tells the library the damage of the mobs in `changed_damage`. It writes what differs. Staff data.
/datum/controller/subsystem/replays/proc/record_damage()
	PRIVATE_PROC(TRUE)
	var/list/told = changed_damage
	changed_damage = list()
	for(var/mob/living/hurt as anything in told)
		if(QDELETED(hurt))
			continue
		record_values(
			hurt,
			REPLAY_VALUE_DAMAGE,
			hurt.getBruteLoss(),
			hurt.getFireLoss(),
			hurt.getToxLoss(),
			hurt.getOxyLoss(),
			hurt.getCloneLoss(),
			hurt.getStaminaLoss(),
			hurt.getBrainLoss(),
		)

/**
 * Takes the holders that the library has read off `changed_chemicals`, or all when it reads none. Then it finds the contents of all holders by itself later.
 *
 * Arguments:
 * * answer - what `replay_tick` returned
 */
/datum/controller/subsystem/replays/proc/take_chemicals(answer)
	PRIVATE_PROC(TRUE)
	takes_chemicals = !!(answer & REPLAY_TICK_TAKES_CHEMICALS)
	if(takes_chemicals)
		changed_chemicals.Cut(1, REPLAY_TICK_HOLDERS(answer) + 1)
	else
		changed_chemicals.Cut()

/// Tells the library the state of all living mobs, and their damage with the next tick
/datum/controller/subsystem/replays/proc/record_all_mobs()
	PRIVATE_PROC(TRUE)
	for(var/mob/living/body as anything in GLOB.mob_living_list)
		if(QDELETED(body))
			continue
		record_state(body)
		queue_damage(body)

/**
 * Records what the game writes into one of its own logs. Staff data. Whether the config has that text log switched on makes no difference.
 * The library cuts addresses and computer ids out of the text, but a log that is meant to hold them must not come here.
 *
 * A line that somebody in Big Brother Mode caused is only for those with permission rights, as in the game.
 *
 * The procs that write the logs are called from everywhere, so a library without this call must not stop who called them. They check `REPLAY_TAKES_LOGS` first.
 *
 * Arguments:
 * * kind - the prefix of the line in the game's log, or the subject of an investigation
 * * text - the line without the names and places of `who` and `whom`
 * * who - who did it, or what an investigation is about. A client stands for its mob. Anything else than these and atoms is left out
 * * whom - whom it was done to, the same
 * * tells_health - whether the log gets the health of `whom`, if that is a living mob
 */
/datum/controller/subsystem/replays/proc/record_log(kind, text, who, whom, tells_health = FALSE)
	if(!length("[text]"))
		return
	var/speaker_ckey = (ismob(who) || isclient(who)) ? who:ckey : null
	for(var/ckey in list(speaker_ckey, usr?.ckey))
		if(is_big_brother(ckey))
			record_big_brother_log(ckey, kind, text)
			return
	who = get_logged_atom(who)
	whom = get_logged_atom(whom)
	var/list/told = list(kind, "[text]", who, whom, get_turf(who || whom))
	if(tells_health && isliving(whom))
		var/mob/living/victim = whom
		told += list(
			victim.health,
			victim.getBruteLoss(),
			victim.getFireLoss(),
			victim.getToxLoss(),
			victim.getOxyLoss(),
			victim.getCloneLoss(),
			victim.getStaminaLoss(),
			victim.getBrainLoss(),
		)
	try
		library?.add_log(arglist(told))
	catch(var/exception/error)
		if(!log_failure_noted)
			log_failure_noted = TRUE
			log_world("The round recorder's library doesn't take the lines of the game's logs: [error]")

/// Returns the atom that a line of the game's logs is about, or null if it has none.
/datum/controller/subsystem/replays/proc/get_logged_atom(involved)
	PRIVATE_PROC(TRUE)
	if(isclient(involved))
		var/client/player = involved
		return player.mob
	return isatom(involved) ? involved : null

/// Writes the start and the end of the round to the log. The game mode is a secret of the round, so only the end names it.
/datum/controller/subsystem/replays/proc/on_game_state_changed(datum/source, new_state)
	SIGNAL_HANDLER
	if(!recording || paused || !isnull(resumed_by))
		return
	switch(new_state)
		if(GAME_STATE_PLAYING)
			library?.add_note(json_encode(list("kind" = "round_start")), FALSE)
		if(GAME_STATE_FINISHED)
			if(round_end_noted)
				return
			library?.add_note(json_encode(list("kind" = "round_end", "mode" = SSticker.mode?.name)), FALSE)
			round_end_noted = TRUE

/// Writes the end of the round to a log that could not take it when the round ended.
/datum/controller/subsystem/replays/proc/note_past_end()
	PRIVATE_PROC(TRUE)
	if(SSticker.current_state != GAME_STATE_FINISHED)
		return
	try
		on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	catch(var/exception/error)
		log_admin("The round recorder's library didn't take the note about the end of the round: [error]")

/**
 * Records a shuttle event. Everyone hears of the emergency shuttle, but the id of another one can give away an antagonist, so those are for staff.
 *
 * Arguments:
 * * event - `call`, `recall` or `dock`
 * * obj/docking_port/mobile/shuttle - the shuttle
 * * obj/docking_port/stationary/dock - where it docked
 */
/datum/controller/subsystem/replays/proc/record_shuttle(event, obj/docking_port/mobile/shuttle, obj/docking_port/stationary/dock)
	library?.add_note(json_encode(list("kind" = "shuttle", "event" = event, "id" = shuttle.id, "dock" = dock?.id)), shuttle != SSshuttle.emergency)

/// Records a flick. `value` is an icon state or an icon.
/datum/controller/subsystem/replays/proc/record_flick(target, value)
	if(target && value)
		library?.add_flick(target, value)

/// Records how the client's map control scales the map. The game never sets its icon size, so that is 0: not fixed.
/// The zoom comes from the caller, as a client that logs in has no `view_size` yet when its view sets the first one.
/datum/controller/subsystem/replays/proc/record_map_control(client/viewer, zoom)
	if(!viewer)
		return
	// The client names its mode by itself
	var/mode = viewer.prefs?.zoom_mode
	library?.add_map_control(viewer, zoom || 0, (mode in GLOB.zoom_modes) ? mode : "", 0)

/// Writes to the log which kind of sound each channel with a fixed number has, so that a viewer can give each kind a volume of its own.
/datum/controller/subsystem/replays/proc/record_sound_channels()
	PRIVATE_PROC(TRUE)
	var/static/list/tracks = list(
		"[CHANNEL_LOBBYMUSIC]" = REPLAY_TRACK_MUSIC,
		"[CHANNEL_ADMIN]" = REPLAY_TRACK_MUSIC,
		"[CHANNEL_JUKEBOX]" = REPLAY_TRACK_MUSIC,
		"[CHANNEL_JUSTICAR_ARK]" = REPLAY_TRACK_MUSIC,
		"[CHANNEL_BOSS_MUSIC]" = REPLAY_TRACK_MUSIC,
		"[CHANNEL_VOX]" = REPLAY_TRACK_ANNOUNCEMENTS,
		"[CHANNEL_ANNOUNCER]" = REPLAY_TRACK_ANNOUNCEMENTS,
		"[CHANNEL_HEARTBEAT]" = REPLAY_TRACK_HEARTBEAT,
		"[CHANNEL_BUZZ]" = REPLAY_TRACK_AMBIENCE,
		"[CHANNEL_AMBIENCE]" = REPLAY_TRACK_AMBIENCE,
		"[CHANNEL_WEATHER]" = REPLAY_TRACK_AMBIENCE,
		"[CHANNEL_TTS_LOCAL]" = REPLAY_TRACK_VOICES,
		"[CHANNEL_TTS_RADIO]" = REPLAY_TRACK_RADIO,
		"[CHANNEL_RADIO_NOISE]" = REPLAY_TRACK_RADIO,
		"[CHANNEL_INTERACTION_SOUNDS]" = REPLAY_TRACK_ITEMS,
	)
	add_open_note(list("kind" = "sound_channels", "tracks" = tracks))

/// Writes the volume mixers of all players to the log.
/datum/controller/subsystem/replays/proc/record_volume_mixers()
	PRIVATE_PROC(TRUE)
	for(var/client/player as anything in GLOB.clients)
		record_volume_mixer(player)

/// Writes a player's volume mixer to the log. The volume of a recorded sound has it in it, and with this a viewer can take it out again.
/// Who hides has the volumes of a new player there: their own, in another recording too, would tell who they are.
/datum/controller/subsystem/replays/proc/record_volume_mixer(client/player)
	var/list/volumes = player?.prefs?.volume_mixer
	var/ckey = length(volumes) ? get_recorded_ckey(player) : null
	if(!ckey)
		return
	if(!isnull(get_recorded_key(player)))
		volumes = GLOB.default_volume_mixer
	add_open_note(list("kind" = "volume_mixer", "ckey" = ckey, "volumes" = volumes))

/// Writes a changed volume mixer to the log. Who hides has none of their changes in it.
/datum/controller/subsystem/replays/proc/on_volume_mixer_changed(client/player)
	if(player && isnull(get_recorded_key(player)))
		record_volume_mixer(player)

/// Writes a note that everyone may read to the log. A login or a tick must not fail because of one.
/datum/controller/subsystem/replays/proc/add_open_note(list/note)
	PRIVATE_PROC(TRUE)
	try
		library?.add_note(json_encode(note), FALSE)
	catch(var/exception/error)
		log_world("The round recorder's library didn't take the note [note["kind"]]: [error]")

/// Makes the default screens for stacks deeper than the ones before and names their objects to the library.
/datum/controller/subsystem/replays/proc/on_plane_offset_increase(datum/source, old_offset, new_offset)
	SIGNAL_HANDLER
	if(!recording)
		return
	for(var/depth in length(default_screens) to new_offset)
		var/datum/plane_master_group/hudless/default_screen/screen = new("default_screen_[depth]", "", depth)
		default_screens += screen
		library?.add_default_screen(depth, screen.get_objects())

/// The calls of the recorder's library, one proc each. They only pass their arguments on.
/datum/replay_library
	/// Path of the library, set by `find_file()`
	var/file_path

/datum/replay_library/CanProcCall(procname)
	return FALSE

/datum/replay_library/vv_edit_var(var_name, var_value)
	return FALSE

/datum/replay_library/can_vv_delete()
	return FALSE

/datum/replay_library/Destroy(force)
	if(!force)
		return QDEL_HINT_LETMELIVE
	SSreplays?.on_library_deleted(src)
	return ..()

// del() doesn't call Destroy()
/datum/replay_library/Del()
	SSreplays?.on_library_deleted(src)
	return ..()

/// Looks for the library next to the server binary. Returns whether it is there.
/datum/replay_library/proc/find_file()
	var/expected_path = world.system_type == UNIX ? "./libroundtape.so" : "./roundtape.dll"
	if(!fexists(expected_path))
		return FALSE
	file_path = expected_path
	return TRUE

/// Starts a recording. The probes are atoms the library tests itself on, `quiet_sounds` the paths of sounds it leaves out. Returns `REPLAY_START_OK`, or the reason it stays off.
/datum/replay_library/proc/start(log_path, header, max_mb, obj/probe_obj, mob/probe_mob, image/probe_image, turf/probe_turf, list/quiet_sounds)
	return REPLAY_CALL(replay_start, log_path, header, max_mb, probe_obj, probe_mob, probe_image, probe_turf, quiet_sounds)

/// Takes one tick, and reads the contents of the first of these reagent holders. Returns `REPLAY_TICK_*` bits. The log format keeps the contents on the staff track.
/datum/replay_library/proc/tick(time, tick_usage, list/holders)
	return REPLAY_CALL(replay_tick, time, tick_usage, holders)

/// Records a chat message for a list of clients, or for everyone when `audience` is `REPLAY_EVERYONE`. `mark` is one of `REPLAY_CHAT_*`.
/datum/replay_library/proc/add_chat(audience, kind, text, is_html, mark)
	REPLAY_CALL(replay_chat, audience, kind, text, is_html, mark)

/// Records an input. `kind` is one of `REPLAY_INPUT_*`. The log format keeps every input on the staff track.
/datum/replay_library/proc/add_input(kind, client/user, atom/target, turf/place, atom/over, obj/item/held, buttons, intent, icon_x, icon_y, screen, name, detail)
	REPLAY_CALL(replay_input, kind, user, target, place, over, held, buttons, intent, icon_x, icon_y, screen, name, detail)

/// Records a round event, a JSON object with a text `kind`. `mark` is one of `REPLAY_NOTE_*`.
/datum/replay_library/proc/add_note(json, mark)
	REPLAY_CALL(replay_note, json, mark)

/// Keeps an object or a mob out of the log until it is deleted: its look, its animations and its place on screens. Returns `REPLAY_HIDDEN` if the log will not have it.
/datum/replay_library/proc/hide(atom/movable/hidden)
	return REPLAY_CALL(replay_hide, hidden)

/// From now on the log has a client as another one with this key and ckey, or not at all if both are null. Returns `REPLAY_HIDDEN` if that holds for the whole tick.
/datum/replay_library/proc/hide_client(client/hidden, key, ckey)
	return REPLAY_CALL(replay_hide_client, hidden, key, ckey)

/// From now on the log has a client as it is. Returns what `hide_client()` does.
/datum/replay_library/proc/show_client(client/shown)
	return REPLAY_CALL(replay_show_client, shown)

/// Records a flick of an icon state or an icon.
/datum/replay_library/proc/add_flick(target, value)
	REPLAY_CALL(replay_flick, target, value)

/// Records that from now on a mob has these values of a kind, one of `REPLAY_VALUE_*`. The log format keeps them on the staff track.
/datum/replay_library/proc/add_values(mob/changed, kind, ...)
	call_ext(file_path, "byond:replay_value")(arglist(args))

/// Records a line of the game's own logs, and behind `place` the health and the damage of `whom`, if they are told. The log format keeps it on the staff track.
/datum/replay_library/proc/add_log(kind, text, atom/who, atom/whom, turf/place, ...)
	call_ext(file_path, "byond:replay_log")(arglist(args))

/// Names the screen objects a viewer without a client uses for a map with `depth` levels below the viewed one.
/datum/replay_library/proc/add_default_screen(depth, list/atoms)
	REPLAY_CALL(replay_default_screen, depth, atoms)

/// Records a change of a window. `what` is one of `REPLAY_WINDOW_*` and decides what the last three arguments are.
/// The number 0 as the viewer makes a window of nobody. A library that doesn't know such windows only counts a bad call.
/// The log format keeps every window on the staff track.
/datum/replay_library/proc/add_window(client/viewer, window_id, what, name, text, extra)
	REPLAY_CALL(replay_window, viewer, window_id, what, name, text, extra)

/// Records the zoom, the zoom mode and the icon size of a client's map control.
/datum/replay_library/proc/add_map_control(client/viewer, zoom, mode, icon_size)
	REPLAY_CALL(replay_map_control, viewer, zoom, mode, icon_size)

/// Stops recording until `resume()`. The log stays open. Returns `REPLAY_SWITCHED` if it did.
/datum/replay_library/proc/pause()
	return REPLAY_CALL(replay_pause)

/// Goes on after `pause()`, from one of the next ticks. Returns `REPLAY_SWITCHED` if it will.
/datum/replay_library/proc/resume()
	return REPLAY_CALL(replay_resume)

/// Returns the state and the counters of the recording as JSON text.
/datum/replay_library/proc/status()
	return REPLAY_CALL(replay_status)

/// Ends the recording. Returns what `status()` does.
/datum/replay_library/proc/stop()
	return REPLAY_CALL(replay_stop)

/// A throwaway object the recorder's library tests itself on when it starts
/obj/effect/abstract/replay_probe
	name = "recorder probe"
	// The library finds out where the engine keeps an icon by looking for this one.
	icon = 'icons/effects/effects.dmi'

/// A throwaway mob the recorder's library tests itself on when it starts
/mob/replay_probe
	name = "recorder probe"

#undef REPLAY_TICK_RECORDING
#undef REPLAY_TICK_WINDOWS_LOST
#undef REPLAY_TICK_VALUES_LOST
#undef REPLAY_TICK_TAKES_CHEMICALS
#undef REPLAY_TICK_HOLDERS
#undef REPLAY_START_OK
#undef REPLAY_SWITCHED
#undef REPLAY_GLIDING_INTERVAL
#undef REPLAY_GLIDING_OFF
#undef REPLAY_EVERYONE
#undef REPLAY_BUTTON_LEFT
#undef REPLAY_BUTTON_RIGHT
#undef REPLAY_BUTTON_MIDDLE
#undef REPLAY_BUTTON_SHIFT
#undef REPLAY_BUTTON_CTRL
#undef REPLAY_BUTTON_ALT
#undef REPLAY_INTENT_HELP
#undef REPLAY_INTENT_DISARM
#undef REPLAY_INTENT_GRAB
#undef REPLAY_INTENT_HARM
#undef REPLAY_CALL
