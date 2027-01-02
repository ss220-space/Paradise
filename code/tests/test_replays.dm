/// Stands in for the recorder's library, which unit tests can't load: it keeps every call as a list with the proc's name and its arguments.
/datum/replay_library/test
	/// The calls so far, except `tick()`
	var/list/calls = list()
	/// The arguments of each call of `add_values()`, apart from `calls`: other mobs of the test world change too
	var/list/values = list()
	/// The arguments of each call of `add_log()`, apart from `calls`: the rest of the game writes logs too
	var/list/lines = list()
	/// What `add_values()` throws, if set
	var/value_error
	/// What `add_log()` throws, if set
	var/line_error
	/// How many times `tick()` was called
	var/ticks = 0
	/// The `world.time` of the last call of `tick()`
	var/last_tick
	/// How many times `tick()` was called again for the same tick
	var/repeated_ticks = 0
	/// How many times `tick()` was called by SSair before it started MILLA's threads
	var/ticks_before_air = 0
	/// What `tick()` returns: recording by default, as `/world/Tick()` runs while a test sleeps
	var/tick_answer = 1
	/// What `tick()` throws, if set
	var/tick_error
	/// The reagent holders that the last `tick()` was given
	var/list/holders
	/// Whether the last start got an object whose icon is a file of the game
	var/probe_has_icon = FALSE

	/// What `start()` returns
	var/start_answer = "ok"
	/// What `add_note()` throws, if set
	var/note_error
	/// What `hide()` throws, if set
	var/hide_error
	/// What `hide()` returns
	var/hide_answer = 1
	/// What `hide_client()` and `show_client()` return
	var/hide_client_answer = 1
	/// What `hide_client()` and `show_client()` throw, if set
	var/hide_client_error
	/// What `pause()` and `resume()` return
	var/switch_answer = 1
	/// What `pause()` and `resume()` throw, if set
	var/switch_error
	/// What `status()` returns
	var/status_answer = "{}"
	/// What `stop()` returns
	var/stop_answer = "{\"state\":\"ended\"}"
	/// The mob whose name `stop()` reads, as the library does for the last tick
	var/mob/watched
	/// The name that `watched` had then
	var/name_at_stop

/datum/replay_library/test/find_file()
	return TRUE

/datum/replay_library/test/start(log_path, header, max_mb, obj/probe_obj)
	probe_has_icon = isfile(probe_obj.icon) && length("[probe_obj.icon]")
	calls += list(list("start") + args)
	return start_answer

/datum/replay_library/test/tick(time, tick_usage, list/given_holders)
	ticks++
	holders = given_holders.Copy()
	if(time == last_tick)
		repeated_ticks++
	last_tick = time
	if(SSair.state == SS_RUNNING && SSair.milla_idle)
		ticks_before_air++
	if(tick_error)
		throw EXCEPTION(tick_error)
	return tick_answer

/datum/replay_library/test/add_chat(audience, kind, text, is_html, mark)
	if(audience != 1 && !length(audience))
		CRASH("The library refuses a chat message without an audience")
	calls += list(list("chat", "audience" = audience, "kind" = kind, "text" = text, "is_html" = is_html, "mark" = mark))

/datum/replay_library/test/add_input(kind, user, target, place, over, held, buttons, intent, icon_x, icon_y, screen, name, detail)
	calls += list(list("input", "kind" = kind, "user" = user, "target" = target, "place" = place, "over" = over, "held" = held, "buttons" = buttons, "intent" = intent, "icon_x" = icon_x, "icon_y" = icon_y, "screen" = screen, "name" = name, "detail" = detail))

/datum/replay_library/test/add_note(json, mark)
	if(note_error)
		throw EXCEPTION(note_error)
	calls += list(list("note", "json" = json, "staff" = mark))

/datum/replay_library/test/hide(atom/movable/hidden)
	if(hide_error)
		throw EXCEPTION(hide_error)
	calls += list(list("hide", "target" = hidden, "text" = hidden.maptext))
	return hide_answer

/datum/replay_library/test/hide_client(hidden, key, ckey)
	calls += list(list("hide_client", "client" = hidden, "key" = key, "ckey" = ckey))
	if(hide_client_error)
		throw EXCEPTION(hide_client_error)
	return hide_client_answer

/datum/replay_library/test/show_client(shown)
	calls += list(list("show_client", "client" = shown))
	if(hide_client_error)
		throw EXCEPTION(hide_client_error)
	return hide_client_answer

/datum/replay_library/test/add_flick(target, value)
	calls += list(list("flick", "target" = target, "value" = value))

/datum/replay_library/test/add_default_screen(depth, list/atoms)
	calls += list(list("default_screen", "depth" = depth, "atoms" = atoms))

/datum/replay_library/test/add_window(viewer, window_id, what, name, text, extra)
	calls += list(list("window", "viewer" = viewer, "id" = window_id, "what" = what, "name" = name, "text" = text, "extra" = extra))

/datum/replay_library/test/add_map_control(viewer, zoom, mode, icon_size)
	calls += list(list("map_control", "viewer" = viewer, "zoom" = zoom, "mode" = mode, "icon_size" = icon_size))

/datum/replay_library/test/add_values(mob/changed, kind, ...)
	if(value_error)
		throw EXCEPTION(value_error)
	values += list(args.Copy())

/datum/replay_library/test/add_log(kind, text, atom/who, atom/whom, turf/place, ...)
	if(line_error)
		throw EXCEPTION(line_error)
	lines += list(args.Copy())

/datum/replay_library/test/pause()
	calls += list(list("pause"))
	if(switch_error)
		throw EXCEPTION(switch_error)
	return switch_answer

/datum/replay_library/test/resume()
	calls += list(list("resume"))
	if(switch_error)
		throw EXCEPTION(switch_error)
	return switch_answer

/datum/replay_library/test/status()
	calls += list(list("status"))
	return status_answer

/datum/replay_library/test/stop()
	calls += list(list("stop"))
	name_at_stop = watched?.name
	watched = null
	return stop_answer

/// Stands in for a client: unit tests can't make one
/datum/replay_test_client
	/// The mob the client plays
	var/mob/mob
	/// The client's admin datum. Only checked for being there
	var/holder
	/// What the client has on its screen
	var/list/screen = list()

/// Puts the stand-in library into the recorder for one test
/datum/unit_test/room_test/replays
	abstract_type = /datum/unit_test/room_test/replays
	/// The library the recorder calls during the test
	var/datum/replay_library/test/library

/datum/unit_test/room_test/replays/New()
	..()
	if(!SSreplays.is_init_over)
		TEST_FAIL("the Master didn't tell the recorder that init is over")
	library = new
	SSreplays.library = library
	SSreplays.recording = TRUE

/datum/unit_test/room_test/replays/Destroy()
	SSreplays.recording = FALSE
	SSreplays.paused = FALSE
	SSreplays.resumed_by = null
	SSreplays.library = null
	SSreplays.round_end_noted = FALSE
	SSreplays.gliding_end_noted = FALSE
	QDEL_LIST(SSreplays.default_screens)
	SSreplays.default_screens = list()
	SSreplays.changed_damage.Cut()
	SSreplays.takes_chemicals = FALSE
	SSreplays.changed_chemicals.Cut()
	SSreplays.log_failure_noted = FALSE
	SSreplays.values_failure_noted = FALSE
	SSreplays.windows_to_resend = null
	SSreplays.recorded_mc_rows = null
	SSreplays.recorded_shared_status_rows = null
	SSreplays.recorded_ranks = null
	SSreplays.recorded_hidden = null
	SSreplays.ranks_changed = FALSE
	SSreplays.can_hide = FALSE
	SSreplays.hiding_failed = FALSE
	SSreplays.hiding_failure_noted = FALSE
	SSreplays.noted_big_brothers = list()
	QDEL_NULL(library)
	return ..()

/// Ends the tick as if the recorder hadn't taken it yet
/datum/unit_test/room_test/replays/proc/end_tick()
	SSreplays.recorded_at = null
	world.Tick()

/// Returns the notes of this kind that everyone may read, and takes them out of the library's calls.
/datum/unit_test/room_test/replays/proc/take_notes(kind)
	. = list()
	for(var/list/call_data as anything in library.calls.Copy())
		if(call_data[1] != "note" || call_data["staff"] || !call_data["json"])
			continue
		var/list/note = json_decode(call_data["json"])
		if(note["kind"] != kind)
			continue
		. += list(note)
		library.calls -= list(call_data)

/// Returns the arguments of the last `add_chat()` call and forgets all calls.
/datum/unit_test/room_test/replays/proc/take_chat(text)
	for(var/list/call_data in library.calls)
		if(call_data[1] == "chat" && findtext(call_data["text"], text))
			. = call_data
	library.calls.Cut()

/// A message is public only by its type or by an explicit `confidential = FALSE`. A staff channel, a mark and the staff list go before both
/datum/unit_test/room_test/replays/staff_channels/Run()
	var/list/staff_kinds = list(
		MESSAGE_TYPE_ADMINPM,
		MESSAGE_TYPE_MENTORPM,
		MESSAGE_TYPE_ADMINCHAT,
		MESSAGE_TYPE_MENTORCHAT,
		MESSAGE_TYPE_DEVCHAT,
		MESSAGE_TYPE_EVENTCHAT,
		MESSAGE_TYPE_ADMINLOG,
		MESSAGE_TYPE_ATTACKLOG,
		MESSAGE_TYPE_DEBUG,
	)
	var/list/player_kinds = list(
		MESSAGE_TYPE_SYSTEM,
		MESSAGE_TYPE_LOCALCHAT,
		MESSAGE_TYPE_RADIO,
		MESSAGE_TYPE_INFO,
		MESSAGE_TYPE_WARNING,
		MESSAGE_TYPE_DEADCHAT,
		MESSAGE_TYPE_OOC,
		MESSAGE_TYPE_COMBAT,
	)
	for(var/kind in staff_kinds)
		to_chat(world, "recorder test", kind)
		var/list/chat = take_chat("recorder test")
		TEST_ASSERT_EQUAL(chat?["mark"], REPLAY_CHAT_STAFF, "a message of the staff channel [kind] is not staff")
		TEST_ASSERT_EQUAL(chat["kind"], kind, "the channel didn't reach the library")
	for(var/kind in player_kinds)
		to_chat(world, "recorder test", kind)
		var/list/chat = take_chat("recorder test")
		TEST_ASSERT_NOTNULL(chat, "a message of the channel [kind] didn't reach the library")
		TEST_ASSERT_EQUAL(chat["mark"], REPLAY_CHAT_PUBLIC, "a message of the player channel [kind] is not public")
		TEST_ASSERT_EQUAL(chat["audience"], 1, "a message for the world is not for everyone")

	var/mob/target = allocate(/mob/living/carbon/human)
	var/datum/replay_test_client/client = allocate(/datum/replay_test_client)
	to_chat(target, "recorder test")
	TEST_ASSERT_NULL(take_chat("recorder test"), "a message that nobody got reached the library")
	SSreplays.record_chat(target, list(client), list("html" = "recorder test"), FALSE)
	var/list/audience = take_chat("recorder test")?["audience"]
	TEST_ASSERT(length(audience) == 1 && audience[1] == client, "a message for one player lost its audience")
	for(var/kind in staff_kinds + player_kinds + list(null, "unknown"))
		TEST_ASSERT_EQUAL(SSreplays.get_chat_mark(target, kind, TRUE), REPLAY_CHAT_STAFF, "a confidential message of the channel [kind || "none"] is not staff")
		TEST_ASSERT_EQUAL(SSreplays.get_chat_mark(GLOB.admins, kind, FALSE), REPLAY_CHAT_STAFF, "a message of the channel [kind || "none"] for the staff list is not staff")
	for(var/kind in staff_kinds)
		TEST_ASSERT_EQUAL(SSreplays.get_chat_mark(target, kind, FALSE), REPLAY_CHAT_STAFF, "`confidential = FALSE` makes the staff channel [kind] public")
	for(var/kind in list(null, "unknown"))
		TEST_ASSERT_EQUAL(SSreplays.get_chat_mark(target, kind, FALSE), REPLAY_CHAT_PUBLIC, "a message marked as public is not")
		TEST_ASSERT_EQUAL(SSreplays.get_chat_mark(target, kind, null), REPLAY_CHAT_UNMARKED, "a message that nothing marks as public is not unmarked")

/// `confidential` reaches the recorder from `to_chat()` through both of its paths and doesn't change the message
/datum/unit_test/room_test/replays/confidential_chat
	/// Whether SSchat was initialized before the test
	var/chat_was_initialized

/datum/unit_test/room_test/replays/confidential_chat/Destroy()
	if(!isnull(chat_was_initialized))
		SSchat.initialized = chat_was_initialized
	return ..()

/datum/unit_test/room_test/replays/confidential_chat/Run()
	chat_was_initialized = SSchat.initialized
	for(var/path in list("queued", "immediate"))
		SSchat.initialized = path == "queued"
		to_chat(world, "recorder [path]", confidential = TRUE)
		var/list/staff = take_chat("recorder [path]")
		to_chat(world, "recorder [path]", confidential = FALSE)
		var/list/public = take_chat("recorder [path]")
		to_chat(world, "recorder [path]")
		var/list/unmarked = take_chat("recorder [path]")
		SStickets.to_chat_safe(world, "recorder [path]")
		TEST_ASSERT_EQUAL(take_chat("recorder [path]")?["mark"], REPLAY_CHAT_UNMARKED, "a message of the tickets without a mark got one on the [path] path")
		TEST_ASSERT_EQUAL(staff?["mark"], REPLAY_CHAT_STAFF, "a confidential message lost its mark on the [path] path")
		TEST_ASSERT_NOTNULL(public, "a message on the [path] path didn't reach the library")
		TEST_ASSERT_EQUAL(public["mark"], REPLAY_CHAT_PUBLIC, "a public message lost its mark on the [path] path")
		TEST_ASSERT_EQUAL(unmarked?["mark"], REPLAY_CHAT_UNMARKED, "a message without a mark got one on the [path] path")
		TEST_ASSERT_EQUAL(staff["text"], public["text"], "confidential changed the message on the [path] path")

/// A line that shows the key of a staff member reaches the recorder once, for everyone, with its text without the key
/datum/unit_test/room_test/replays/staff_key/Run()
	to_chat_with_staff_key(world, "recorder by TestStaffKey", "recorder\nby staff")
	check_recorded("recorder<br>by staff")
	send_ooc_announcement("recorder announcement", "TestStaffKey", play_sound = FALSE, recorded_title = "Test staff")
	check_recorded("Test staff")
	send_ooc_announcement("recorder announcement", "Test title", play_sound = FALSE)
	check_recorded("Test title")

	// Everything after the reboot message ends early once the reboot is delayed, so no check may come before that.
	INVOKE_ASYNC(SSticker, TYPE_PROC_REF(/datum/controller/subsystem/ticker, reboot_helper), "recorder by TestStaffKey", null, 0.1 SECONDS, "recorder restart")
	var/list/calls = library.calls
	library.calls = list()
	SSticker.delay_end = TRUE
	sleep(0.5 SECONDS)
	SSticker.delay_end = FALSE
	library.calls = calls
	check_recorded("recorder restart")

	var/mob/target = allocate(/mob/living/carbon/human)
	to_chat_with_staff_key(target, "recorder by TestStaffKey", "recorder by staff")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a line that nobody got reached the library")

/// Checks that the library got one line, which is public, for everyone, holds `text` and doesn't show the key
/datum/unit_test/room_test/replays/staff_key/proc/check_recorded(text)
	TEST_ASSERT_EQUAL(length(library.calls), 1, "\"[text]\" was not recorded once")
	var/list/chat = take_chat("recorder")
	TEST_ASSERT(findtext(chat?["text"], text), "another text than \"[text]\" was recorded")
	TEST_ASSERT_NOT(findtext(chat["text"], "TestStaffKey"), "the key of a staff member was recorded with \"[text]\"")
	TEST_ASSERT_EQUAL(chat["mark"], REPLAY_CHAT_PUBLIC, "\"[text]\" is not public")
	TEST_ASSERT_EQUAL(chat["audience"], 1, "\"[text]\" is not for everyone")

/// A message with an address or a computer id stays out of the recording on both paths
/datum/unit_test/room_test/replays/confidential_chat/address/Run()
	chat_was_initialized = SSchat.initialized
	for(var/path in list("queued", "immediate"))
		SSchat.initialized = path == "queued"
		to_chat(world, "recorder [path]", MESSAGE_TYPE_ADMINLOG, confidential = CHAT_NOT_RECORDED)
		TEST_ASSERT_NULL(take_chat("recorder [path]"), "a message with an address was recorded on the [path] path")

/// Links carry admin tokens, so the recorder gets the message without them
/datum/unit_test/room_test/replays/chat_links/Run()
	to_chat(world, "recorder <a class='x' href='byond://?src=1;admin_token=secret1'>one</a> <a href=\"byond://?admin_token=secret2\">two</a> <a HREF = byond://secret3>three</a>")
	var/text = take_chat("recorder")?["text"]
	TEST_ASSERT_EQUAL(text, "recorder <a class='x' >one</a> <a >two</a> <a >three</a>", "links were not cut out of the message")
	to_chat(world, text = "recorder plain")
	var/list/chat = take_chat("recorder plain")
	TEST_ASSERT_NOTNULL(chat, "a plain text message didn't reach the library")
	TEST_ASSERT_NOT(chat["is_html"], "a plain text message is marked as HTML")

/// Words a player typed stay in the message although they look like a link, and a link after a `>` in a value of its tag doesn't
/datum/unit_test/room_test/replays/chat_words/Run()
	to_chat(world, "recorder says href=meet_me <b>href='here'</b> action=now")
	TEST_ASSERT_EQUAL(take_chat("recorder")?["text"], "recorder says href=meet_me <b>href='here'</b> action=now", "a player's words were cut")
	to_chat(world, "recorder <a title='a > b' href='byond://?admin_token=secret1'>one</a> <a href=byond://?admin_token=secret2")
	TEST_ASSERT_EQUAL(take_chat("recorder")?["text"], "recorder <a title='a > b' >one</a> <a ", "a link stayed in the message")

/// Admins can't delete the recorder or its library, and a plain qdel() leaves the library alone
/datum/unit_test/room_test/replays/delete_refused/Run()
	TEST_ASSERT_NOT(SSreplays.can_vv_delete(), "admins can delete the recorder")
	TEST_ASSERT_NOT(library.can_vv_delete(), "admins can delete the recorder's library")
	qdel(library)
	TEST_ASSERT(!QDELETED(library), "qdel() deleted the library")
	TEST_ASSERT(SSreplays.recording && SSreplays.library == library, "qdel() of the library ended the recording")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "qdel() of the library closed the log")

/// Clicks, drags, keybindings and verbs reach the library with the user's hand and intent, and leave no reference behind
/datum/unit_test/room_test/replays/input/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/held = allocate(/obj/item/wrench)
	var/obj/item/target = allocate(/obj/item/crowbar)
	var/datum/replay_test_client/client = allocate(/datum/replay_test_client)
	client.mob = user
	user.put_in_active_hand(held)
	user.a_intent = INTENT_GRAB
	var/turf/place = get_turf(target)
	// The mob's count falls by one during the first call, so the baseline comes after it.
	// The second call is another player's: a recorder that keeps its last input would otherwise hold these in the baseline too
	SSreplays.record_pointer(REPLAY_INPUT_CLICK, client, target, place, null, list())
	var/mob/living/carbon/human/other_user = allocate(/mob/living/carbon/human)
	var/datum/replay_test_client/other_client = allocate(/datum/replay_test_client)
	other_client.mob = other_user
	other_user.put_in_active_hand(allocate(/obj/item/screwdriver))
	SSreplays.record_pointer(REPLAY_INPUT_CLICK, other_client, other_user, place, null, list())
	other_client.mob = null
	library.calls.Cut()
	var/client_references = refcount(client)
	var/user_references = refcount(user)
	var/held_references = refcount(held)
	var/target_references = refcount(target)

	SSreplays.record_pointer(REPLAY_INPUT_CLICK, client, target, place, null, params2list("button=middle;shift=1;alt=1;icon-x=0;icon-y=17;screen-loc=8:3,9:17"))
	var/list/click = library.calls[1]
	TEST_ASSERT_EQUAL(click["kind"], 1, "wrong kind of input")
	TEST_ASSERT(click["user"] == client && click["target"] == target && click["place"] == place && click["held"] == held, "the click lost its client, target, turf or held item")
	TEST_ASSERT_EQUAL(click["buttons"], 3 | 4 | 16, "wrong buttons")
	TEST_ASSERT_EQUAL(click["intent"], 3, "wrong intent")
	TEST_ASSERT_EQUAL(click["icon_x"], 0, "a click at the icon's edge lost its x")
	TEST_ASSERT_EQUAL(click["icon_y"], 17, "wrong y in the icon")
	TEST_ASSERT_EQUAL(click["screen"], "8:3,9:17", "wrong place on the screen")

	// A changed client can send this. The library refuses a click with a value of another type
	SSreplays.record_pointer(REPLAY_INPUT_CLICK, client, target, place, null, params2list("icon-x=1;icon-x=2;icon-y=word;screen-loc=a;screen-loc=b"))
	click = library.calls[2]
	TEST_ASSERT(click["icon_x"] == -1 && click["icon_y"] == -1, "a click got a place in the icon that is no pixel: [click["icon_x"]], [click["icon_y"]]")
	TEST_ASSERT_NULL(click["screen"], "a place on the screen that is no text reached the library")
	library.calls.Cut(2, 3)

	var/turf/drop_place = get_step(place, EAST)
	target.forceMove(drop_place)
	SSreplays.record_pointer(REPLAY_INPUT_DRAG, client, held, null, target, list())
	var/list/drag = library.calls[2]
	TEST_ASSERT(drag["target"] == held && drag["over"] == target && drag["place"] == drop_place, "the drag lost what was dragged, where or onto what")
	TEST_ASSERT_EQUAL(drag["icon_x"], -1, "an unknown x is not -1")

	SSreplays.record_keybinding(REPLAY_INPUT_KEY_UP, client, "swap_hands")
	var/list/key = library.calls[3]
	TEST_ASSERT_EQUAL(key["name"], "swap_hands", "the keybinding lost its name")

	SSreplays.record_verb(client, client, "Pray")
	var/list/verb_call = library.calls[4]
	TEST_ASSERT_NULL(verb_call["target"], "a target that is no atom reached the library")

	click = null
	drag = null
	key = null
	verb_call = null
	library.calls.Cut()
	TEST_ASSERT_EQUAL(refcount(client), client_references, "the recorder kept the client")
	TEST_ASSERT_EQUAL(refcount(user), user_references, "the recorder kept the mob")
	TEST_ASSERT_EQUAL(refcount(held), held_references, "the recorder kept the held item")
	TEST_ASSERT_EQUAL(refcount(target), target_references, "the recorder kept the target")
	client.mob = null

/// The round's start and end are written once, and the game mode only at the end
/datum/unit_test/room_test/replays/round_notes/Run()
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_PLAYING)
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	TEST_ASSERT_EQUAL(length(library.calls), 2, "wrong number of round notes")
	var/list/start = json_decode(library.calls[1]["json"])
	var/list/end = json_decode(library.calls[2]["json"])
	TEST_ASSERT_EQUAL(start["kind"], "round_start", "no round start")
	TEST_ASSERT_EQUAL(length(start), 1, "the round start says more than that the round started")
	TEST_ASSERT_NOT(library.calls[1]["staff"] || library.calls[2]["staff"], "the start or the end of the round is only for staff")
	TEST_ASSERT_EQUAL(end["kind"], "round_end", "no round end")

	library.calls.Cut()
	SSreplays.round_end_noted = FALSE
	SSreplays.recording = FALSE
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_PLAYING)
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a round note was written while the recorder is off")

/// When the library ends the log by itself, the recorder closes it at once, lets everything go and never calls it again
/datum/unit_test/room_test/replays/early_end/Run()
	SSreplays.on_plane_offset_increase(SSmapping, -1, 0)
	var/datum/screen = SSreplays.default_screens[1]
	library.calls.Cut()
	library.tick_answer = 0
	SSreplays.record_tick()
	TEST_ASSERT_NOT(SSreplays.recording, "the recorder goes on after its library stopped")
	TEST_ASSERT(length(library.calls) == 1 && library.calls[1][1] == "stop", "the early end didn't close the library once")
	TEST_ASSERT_NULL(SSreplays.library, "the early end kept the library")
	TEST_ASSERT(QDELETED(screen) && !length(SSreplays.default_screens), "the early end kept the default screens")
	to_chat(world, "recorder test")
	SSreplays.Shutdown()
	TEST_ASSERT_EQUAL(length(library.calls), 1, "a stopped library was called")

/// A tick in which MILLA's threads start is taken once, before they do
/datum/unit_test/room_test/replays/tick_before_air/Run()
	library.ticks_before_air = 0
	library.repeated_ticks = 0
	var/first_air_tick = SSair.milla_tick
	var/ticks_before = library.ticks
	var/deadline = world.time + 10 SECONDS
	UNTIL(SSair.milla_tick >= first_air_tick + 3 || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= first_air_tick + 3, "MILLA did not start three ticks")
	TEST_ASSERT_EQUAL(library.ticks_before_air, SSair.milla_tick - first_air_tick, "the recorder did not take each tick before MILLA's threads start")
	TEST_ASSERT_EQUAL(library.repeated_ticks, 0, "a tick was taken twice")
	TEST_ASSERT(library.ticks - ticks_before > library.ticks_before_air, "only the ticks with air work were taken")

/// With the recorder off SSair doesn't call the library
/datum/unit_test/room_test/replays/off_before_air/Run()
	SSreplays.recording = FALSE
	var/first_air_tick = SSair.milla_tick
	var/deadline = world.time + 10 SECONDS
	UNTIL(SSair.milla_tick >= first_air_tick + 2 || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= first_air_tick + 2, "MILLA did not start two ticks")
	TEST_ASSERT_EQUAL(library.ticks_before_air, 0, "SSair called the library while the recorder is off")

/// A library that fails in a tick is called no more, and the admins hear why the log ended
/datum/unit_test/room_test/replays/failed_tick/Run()
	var/lines_before = length(GLOB.admin_log)
	library.tick_error = "recorder test failure"
	SSreplays.record_tick()
	end_tick()
	TEST_ASSERT_EQUAL(library.ticks, 1, "a library that failed got another tick")
	TEST_ASSERT_NULL(SSreplays.library, "the recorder kept a library that failed")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the failure is not in the admin log once")
	TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 1], "recorder test failure"), "the admin log doesn't tell the failure")

/// A host can end the recording while the round goes on, once
/datum/unit_test/room_test/replays/stopped_by_admin/Run()
	var/datum/admin_verb/stop_verb = SSadmin_verbs.admin_verbs_by_type[/datum/admin_verb/stop_round_recording]
	TEST_ASSERT_EQUAL(stop_verb?.permissions, R_HOST, "the verb that stops the recorder needs another right")
	var/lines_before = length(GLOB.admin_log)
	SSreplays.stop_by_admin()
	SSreplays.stop_by_admin()
	TEST_ASSERT_NOT(SSreplays.recording, "the recorder goes on after an admin stopped it")
	TEST_ASSERT_NULL(SSreplays.library, "the recorder kept its library after an admin stopped it")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the stop is not in the admin log once")
	var/stops = 0
	for(var/list/call_data as anything in library.calls)
		stops += call_data[1] == "stop"
	TEST_ASSERT_EQUAL(stops, 1, "the log is not closed once")
	var/list/note = library.calls[1]
	TEST_ASSERT(note[1] == "note" && note["staff"] && json_decode(note["json"])["kind"] == "stopped", "the log doesn't tell staff that an admin stopped it")
	library.calls.Cut()
	end_tick()
	to_chat(world, "recorder test")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a stopped library was called")

/// A library that doesn't close its log when an admin stops the recorder is named in the admin log
/datum/unit_test/room_test/replays/stopped_by_admin_unclosed/Run()
	var/lines_before = length(GLOB.admin_log)
	library.stop_answer = ""
	library.note_error = "recorder test failure"
	SSreplays.stop_by_admin()
	TEST_ASSERT_NOT(SSreplays.recording, "the recorder goes on after an admin stopped it")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 3, "the admin log doesn't say that the log stayed open and has no note")

/// Only who has every right may start, pause or stop a recording
/datum/unit_test/room_test/replays/switched_by_host_only/Run()
	var/datum/recorder_test_admin/admin = new
	TEST_ASSERT_NOT(SSreplays.is_host(admin), "somebody who is no admin counts as a host")
	var/datum/admins/holder = new("Recorder test", R_SERVER, admin.ckey)
	for(var/rights in list(R_SERVER, R_ADMIN, R_HOST & ~R_BAN))
		holder.rights = rights
		TEST_ASSERT_NOT(SSreplays.is_host(admin), "an admin with the rights [rights] counts as a host")
	holder.rights = R_HOST
	TEST_ASSERT(SSreplays.is_host(admin), "a host may not switch the recording")
	GLOB.admin_datums -= admin.ckey
	qdel(holder)

/// Stands for the client of an admin
/datum/recorder_test_admin
	var/ckey = "recordertestadmin"

/// A host can pause the recording and go on with it. The log stays open and tells staff of both, of the second once the library records again
/datum/unit_test/room_test/replays/paused_by_admin/Run()
	for(var/verb_type in list(/datum/admin_verb/pause_round_recording, /datum/admin_verb/resume_round_recording, /datum/admin_verb/start_round_recording))
		var/datum/admin_verb/switch_verb = SSadmin_verbs.admin_verbs_by_type[verb_type]
		TEST_ASSERT_EQUAL(switch_verb?.permissions, R_HOST, "[verb_type] needs another right")
	var/lines_before = length(GLOB.admin_log)
	SSreplays.resume_by_admin()
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a recording that runs was resumed")
	SSreplays.pause_by_admin()
	SSreplays.pause_by_admin()
	TEST_ASSERT(SSreplays.paused && SSreplays.recording && SSreplays.library == library, "a paused recorder let go of its library or isn't paused")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the pause is not in the admin log once")
	TEST_ASSERT_EQUAL(length(library.calls), 2, "wrong number of calls for a pause")
	var/list/note = library.calls[1]
	TEST_ASSERT(note[1] == "note" && note["staff"] && json_decode(note["json"])["kind"] == "paused", "the log doesn't tell staff of the pause before it begins")
	TEST_ASSERT_EQUAL(library.calls[2][1], "pause", "the library was not told to pause")

	library.calls.Cut()
	var/ticks_before = library.ticks
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	TEST_ASSERT_NOT(SSreplays.round_end_noted, "the end of the round counts as told although the log is paused")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(library.ticks, ticks_before + 1, "a paused library doesn't get its tick")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a paused log was told something")

	SSreplays.resume_by_admin()
	SSreplays.resume_by_admin()
	TEST_ASSERT_NOT(SSreplays.paused, "the recorder is still paused")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 2, "the end of the pause is not in the admin log once")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(library.calls), 1, "the log was told something before it went on")
	TEST_ASSERT_EQUAL(library.calls[1][1], "resume", "the library was not told to go on")
	library.calls.Cut()
	library.tick_answer = 5
	SSreplays.record_tick()
	SSreplays.record_tick()
	library.tick_answer = 1
	TEST_ASSERT_EQUAL(length(take_notes("sound_channels")), 2, "the log was not told of the kinds of sound after each gap")
	TEST_ASSERT_EQUAL(length(library.calls), 1, "the log was not told once who ended the pause")
	note = library.calls[1]
	TEST_ASSERT(note[1] == "note" && note["staff"] && json_decode(note["json"])["kind"] == "resumed", "the log doesn't tell staff who ended the pause")

	SSreplays.pause_by_admin()
	SSreplays.resume_by_admin()
	library.calls.Cut()
	var/state_before = SSticker.current_state
	SSticker.current_state = GAME_STATE_FINISHED
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	var/calls_before_picture = length(library.calls)
	library.tick_answer = 5
	library.note_error = "recorder test failure"
	SSreplays.record_tick()
	library.note_error = null
	var/calls_with_error = length(library.calls)
	SSreplays.resumed_by = "recordertestadmin"
	SSreplays.record_tick()
	library.tick_answer = 1
	SSticker.current_state = state_before
	TEST_ASSERT_EQUAL(calls_with_error, 0, "the library took a note that it refused")
	TEST_ASSERT_EQUAL(calls_before_picture, 0, "the log was told of the end of the round before it went on")
	take_notes("sound_channels")
	TEST_ASSERT_EQUAL(length(library.calls), 2, "wrong number of notes after a pause in which the round ended")
	note = library.calls[2]
	TEST_ASSERT(!note["staff"] && json_decode(note["json"])["kind"] == "round_end", "a round that ended in a pause has no end in the log")

	SSreplays.pause_by_admin()
	SSreplays.Shutdown()
	TEST_ASSERT_NOT(SSreplays.paused, "a recorder that is off is still paused")

/// The log gets the state of a mob at once, and the damage of those that changed once a tick, brain damage too
/datum/unit_test/room_test/replays/values

/// Returns the values that the library was told of this kind for this mob as texts, and forgets all.
/datum/unit_test/room_test/replays/values/proc/take_values(mob/whose, kind)
	. = list()
	for(var/list/told as anything in library.values)
		if(told[1] == whose && told[2] == kind)
			. += jointext(told.Copy(3), " ")
	library.values.Cut()

/datum/unit_test/room_test/replays/values/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_DAMAGE)), 1, "the damage of a new mob was not told once")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_DAMAGE)), 0, "a mob that didn't change was told again")

	body.adjustBruteLoss(12)
	body.adjustToxLoss(3)
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_DAMAGE)), 0, "damage was told before the tick")
	SSreplays.record_tick()
	var/list/told = take_values(body, REPLAY_VALUE_DAMAGE)
	TEST_ASSERT_EQUAL(told.Join(","), "[body.getBruteLoss()] 0 [body.getToxLoss()] 0 0 0 0", "wrong damage after two changes in a tick")
	TEST_ASSERT(body.getBruteLoss() > 0 && body.getToxLoss() > 0, "the mob was not hurt")

	body.adjustFireLoss(9)
	body.adjustOxyLoss(4)
	body.adjustCloneLoss(2)
	body.adjustStaminaLoss(6)
	var/list/harms = list(body.getBruteLoss(), body.getFireLoss(), body.getToxLoss(), body.getOxyLoss(), body.getCloneLoss(), body.getStaminaLoss(), body.getBrainLoss())
	TEST_ASSERT_EQUAL(length(unique_list(harms)), length(harms), "two kinds of damage are equal: [harms.Join(" ")]")
	SSreplays.record_tick()
	told = take_values(body, REPLAY_VALUE_DAMAGE)
	TEST_ASSERT_EQUAL(told.Join(","), harms.Join(" "), "a kind of damage is at the place of another")

	SSreplays.changed_damage.Cut()
	body.adjustBrainLoss(5, updating_health = FALSE)
	SSreplays.record_tick()
	told = take_values(body, REPLAY_VALUE_DAMAGE)
	TEST_ASSERT(length(told) == 1 && findtext(told[1], " [body.getBrainLoss()]", -3), "brain damage was not told: [told.Join(",")]")
	body.setBrainLoss(0, updating_health = FALSE)
	TEST_ASSERT(SSreplays.changed_damage[body], "a brain that was healed waits for no tick")
	library.values.Cut()

	body.set_stat(UNCONSCIOUS)
	body.set_stat(UNCONSCIOUS)
	TEST_ASSERT_EQUAL(json_encode(take_values(body, REPLAY_VALUE_STATE)), "\[\"[UNCONSCIOUS]\"]", "the state was not told once")

	library.tick_answer = 9
	SSreplays.record_tick()
	library.tick_answer = 1
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_STATE)), 1, "the state was not told again when the log lost it")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_DAMAGE)), 1, "the damage was not told again when the log lost it")

	body.adjustBruteLoss(1)
	SSreplays.pause_by_admin()
	TEST_ASSERT_EQUAL(length(SSreplays.changed_damage), 0, "a pause keeps mobs")
	body.adjustBruteLoss(1)
	TEST_ASSERT_EQUAL(length(SSreplays.changed_damage), 0, "a mob is put on the list in a pause")
	library.values.Cut()
	body.set_stat(body.stat == CONSCIOUS ? UNCONSCIOUS : CONSCIOUS)
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_STATE)), 0, "a state is told in a pause")
	SSreplays.resume_by_admin()

	library.value_error = "recorder test failure"
	body.adjustBruteLoss(1)
	body.set_stat(body.stat == CONSCIOUS ? UNCONSCIOUS : CONSCIOUS)
	var/ticks_before = library.ticks
	SSreplays.record_tick()
	TEST_ASSERT(SSreplays.recording && library.ticks == ticks_before + 1, "a library that refuses values got no tick")
	TEST_ASSERT(SSreplays.values_failure_noted, "nothing says that the library refuses values")
	library.value_error = null

	body.adjustBruteLoss(1)
	qdel(body)
	library.values.Cut()
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(take_values(body, REPLAY_VALUE_DAMAGE)), 0, "a deleted mob was told")

	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	TEST_ASSERT(SSreplays.changed_damage[other], "a new mob waits for no tick")
	SSreplays.Shutdown()
	other.adjustBruteLoss(1)
	TEST_ASSERT_EQUAL(length(SSreplays.changed_damage), 0, "a recorder that is off keeps mobs")

/// Changed reagent holders wait on a list only while the library reads them, and leave it once they are read
/datum/unit_test/room_test/replays/chemicals
	/// The answer of a library that takes chemicals and has read no holder
	var/const/TAKES = 17
	/// What to add to it for each holder that was read
	var/const/HOLDER = 256

/datum/unit_test/room_test/replays/chemicals/Run()
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	var/obj/item/reagent_containers/cup/beaker/other = allocate(/obj/item/reagent_containers/cup/beaker)
	beaker.reagents.add_reagent(/datum/reagent/water, 10)
	TEST_ASSERT_EQUAL(length(SSreplays.changed_chemicals), 0, "holders wait for a library that doesn't take them")
	SSreplays.record_tick()
	beaker.reagents.add_reagent(/datum/reagent/water, 10)
	TEST_ASSERT_EQUAL(length(SSreplays.changed_chemicals), 0, "holders wait for an old library")

	library.tick_answer = TAKES
	SSreplays.record_tick()
	SSreplays.changed_chemicals.Cut()
	beaker.reagents.add_reagent(/datum/reagent/water, 10)
	other.reagents.add_reagent(/datum/reagent/water, 5)
	beaker.reagents.remove_reagent(/datum/reagent/water, 1)
	check_waiting(list(beaker.reagents, other.reagents), "after changes")
	SSreplays.record_tick()
	check_holders(library.holders, list(beaker.reagents, other.reagents), "go to the library")
	check_waiting(list(beaker.reagents, other.reagents), "after a tick that read none")
	library.tick_answer = TAKES + HOLDER
	SSreplays.record_tick()
	check_waiting(list(other.reagents), "after a tick that read one")
	library.tick_answer = TAKES + 2 * HOLDER
	beaker.reagents.clear_reagents()
	SSreplays.record_tick()
	check_waiting(list(), "after a tick that read both")
	TEST_ASSERT(SSreplays.takes_chemicals, "the recorder takes no holders any more")

	// Its atom stays, so the log has to hear of it
	library.tick_answer = TAKES
	var/datum/reagents/deleted = beaker.reagents
	qdel(deleted)
	check_waiting(list(deleted), "after the holder of an atom was deleted")
	SSreplays.changed_chemicals.Cut()
	beaker.create_reagents(50)
	deleted = beaker.reagents
	qdel(beaker)
	TEST_ASSERT(!SSreplays.changed_chemicals[deleted], "a holder that went with its atom waits")

	// The library lost the log, or has too many of them
	other.reagents.add_reagent(/datum/reagent/water, 5)
	library.tick_answer = 1
	SSreplays.record_tick()
	check_waiting(list(), "after an answer without the bit")
	other.reagents.add_reagent(/datum/reagent/water, 5)
	check_waiting(list(), "while the library takes none")

	library.tick_answer = TAKES
	SSreplays.record_tick()
	other.reagents.add_reagent(/datum/reagent/water, 5)
	check_waiting(list(other.reagents), "once it takes them again")
	SSreplays.pause_by_admin()
	other.reagents.add_reagent(/datum/reagent/water, 5)
	check_waiting(list(), "in a pause")
	SSreplays.resume_by_admin()
	SSreplays.record_tick()
	other.reagents.remove_reagent(/datum/reagent/water, 5)
	check_waiting(list(other.reagents), "after a pause")
	SSreplays.Shutdown()
	other.reagents.add_reagent(/datum/reagent/water, 5)
	check_waiting(list(), "when the recorder is off")
	TEST_ASSERT_EQUAL(other.reagents.get_reagent_amount(/datum/reagent/water), 25, "the recorder changed what is in a beaker")

/datum/unit_test/room_test/replays/chemicals/proc/check_waiting(list/expected, when)
	check_holders(SSreplays.changed_chemicals, expected, "wait [when]")

/// Fails unless these holders are in the list, in this order. Those of other things of the test world don't count.
/datum/unit_test/room_test/replays/chemicals/proc/check_holders(list/holders, list/expected, what)
	var/list/found = list()
	for(var/datum/reagents/holder as anything in holders)
		if((holder in expected) || istype(holder.my_atom, /obj/item/reagent_containers/cup/beaker))
			found += holder
	TEST_ASSERT(found ~= expected, "[length(found)] holders instead of these [length(expected)] [what]")

/// What the game writes into its logs is told with who and whom, whatever the switches of the text logs say
/datum/unit_test/room_test/replays/game_log
	/// The values of the switches before the test, by their type
	var/list/old_switches = list()

/datum/unit_test/room_test/replays/game_log/Destroy()
	usr = null
	GLOB.geoip_ckey_updated -= "recordertestadmin"
	for(var/switch_type in old_switches)
		var/datum/config_entry/entry = global.config.entries_by_type[switch_type]
		entry.config_entry_value = old_switches[switch_type]
	return ..()

/// Turns all switches of the text logs on or off.
/datum/unit_test/room_test/replays/game_log/proc/switch_logs(value)
	for(var/switch_type in list(
		/datum/config_entry/flag/log_admin,
		/datum/config_entry/flag/log_adminchat,
		/datum/config_entry/flag/log_attack,
		/datum/config_entry/flag/log_conversion,
		/datum/config_entry/flag/log_emote,
		/datum/config_entry/flag/log_game,
		/datum/config_entry/flag/log_ooc,
		/datum/config_entry/flag/log_pda,
		/datum/config_entry/flag/log_say,
		/datum/config_entry/flag/log_vote,
		/datum/config_entry/flag/log_whisper,
		/datum/config_entry/flag/log_world_output,
	))
		var/datum/config_entry/entry = global.config.entries_by_type[switch_type]
		if(!(switch_type in old_switches))
			old_switches[switch_type] = entry.config_entry_value
		entry.config_entry_value = value

/// Returns the lines with this text and forgets all.
/datum/unit_test/room_test/replays/game_log/proc/take_lines(text)
	. = list()
	for(var/list/line as anything in library.lines)
		if(findtext(line[2], text))
			. += list(line)
	library.lines.Cut()

/// Fails unless there is one line with this text, and it has these arguments.
/datum/unit_test/room_test/replays/game_log/proc/check_line(text, list/expected, what)
	var/list/lines = take_lines(text)
	TEST_ASSERT_EQUAL(length(lines), 1, "[what] was not told once")
	var/list/line = lines[1]
	TEST_ASSERT_EQUAL(length(line), length(expected), "[what] has another number of arguments")
	for(var/i in 1 to length(expected))
		TEST_ASSERT_EQUAL(line[i], expected[i], "argument [i] of [what] is wrong")

/datum/unit_test/room_test/replays/game_log/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/turf/place = get_turf(body)
	var/obj/item/thing = allocate(/obj/item/wrench)

	// By what the procs that write the logs put before a line.
	var/list/spoken = list(
		"SAY" = GLOBAL_PROC_REF(log_say),
		"WHISPER" = GLOBAL_PROC_REF(log_whisper),
		"OOC" = GLOBAL_PROC_REF(log_ooc),
		"AOOC" = GLOBAL_PROC_REF(log_aooc),
		"LOOC" = GLOBAL_PROC_REF(log_looc),
		"EMOTE" = GLOBAL_PROC_REF(log_emote),
		"CONVERSION" = GLOBAL_PROC_REF(log_conversion),
		"ADMINSAY" = GLOBAL_PROC_REF(log_adminsay),
		"ALL ADMIN PING" = GLOBAL_PROC_REF(log_ping_all_admins),
		"MENTORSAY" = GLOBAL_PROC_REF(log_mentorsay),
		"DEADCHAT" = GLOBAL_PROC_REF(log_ghostsay),
		"DEVSAY" = GLOBAL_PROC_REF(log_devsay),
		"DEADEMOTE" = GLOBAL_PROC_REF(log_ghostemote),
		"PDA" = GLOBAL_PROC_REF(log_pda),
		"CHAT" = GLOBAL_PROC_REF(log_chat),
	)
	for(var/is_written in list(FALSE, TRUE))
		switch_logs(is_written)
		for(var/kind in spoken)
			call(spoken[kind])("recorder &lt;test&gt;", body)
			check_line("recorder", list(kind, "recorder <test>", body, null, place), "a line of [kind]")

		add_attack_logs(body, victim, "recorder test hit")
		check_line("recorder", list("ATTACK", "recorder test hit", body, victim, place, victim.health, 0, 0, 0, 0, 0, 0, 0), "an attack")
		usr = body
		log_admin("recorder test admin", skip_glob = TRUE)
		check_line("recorder", list("ADMIN", "recorder test admin", body, null, place), "what an admin did")
		log_vote("recorder test vote")
		check_line("recorder", list("VOTE", "recorder test vote", null, null, null), "a vote")
		log_circuit("recorder test circuit")
		check_line("recorder", list("CIRCUIT", "recorder test circuit", body, null, place), "a circuit")
		usr = null
		add_game_logs("recorder test game", body)
		check_line("recorder", list("GAME", "recorder test game", body, null, place), "a line of the game about somebody")
		add_game_logs("recorder test game")
		check_line("recorder", list("GAME", "recorder test game", null, null, null), "a line of the game about nobody")
		add_game_logs("recorder test game", thing)
		check_line("recorder", list("GAME", "recorder test game", thing, null, get_turf(thing)), "a line of the game about what is no mob")

	// Each kind of damage in its own place.
	victim.adjustBruteLoss(12)
	victim.adjustFireLoss(9)
	victim.adjustToxLoss(3)
	victim.adjustOxyLoss(4)
	victim.adjustCloneLoss(2)
	victim.adjustStaminaLoss(6)
	victim.adjustBrainLoss(5)
	var/list/fares = list(victim.health, victim.getBruteLoss(), victim.getFireLoss(), victim.getToxLoss(), victim.getOxyLoss(), victim.getCloneLoss(), victim.getStaminaLoss(), victim.getBrainLoss())
	TEST_ASSERT_EQUAL(length(unique_list(fares)), length(fares), "two of the numbers are equal: [fares.Join(" ")]")
	add_attack_logs(body, list(victim), "recorder test hit")
	check_line("recorder", list("ATTACK", "recorder test hit", body, victim, place) + fares, "an attack on somebody who is hurt")
	add_attack_logs(body, thing, "recorder test hit")
	check_line("recorder", list("ATTACK", "recorder test hit", body, thing, place), "an attack on a thing")
	add_attack_logs(body, "a crowd", "recorder test hit")
	check_line("recorder", list("ATTACK", "a crowd: recorder test hit", body, null, place), "an attack on a text")
	add_attack_logs(body, null, "recorder test hit")
	check_line("recorder", list("ATTACK", "recorder test hit", body, null, place), "an attack on nobody")
	add_attack_logs(null, victim, "recorder test hit")
	check_line("recorder", list("ATTACK", "recorder test hit", null, victim, get_turf(victim)) + fares, "an attack of nobody")
	log_attack(body, victim, "recorder test hit")
	check_line("recorder", list("ATTACK", "recorder test hit", body, victim, place) + fares, "an attack that is logged directly")

	add_say_logs(body, "recorder test words", victim, "Gutter")
	check_line("recorder", list("SAY", "(Gutter) recorder test words to [victim]", body, victim, place), "words for somebody")
	add_misc_logs(body, "recorder test misc", thing)
	check_line("recorder", list("MISC", "recorder test misc against [thing]", body, thing, place), "another line")
	thing.investigate_log("recorder test wires", INVESTIGATE_WIRES)
	check_line("recorder", list(INVESTIGATE_WIRES, "recorder test wires", thing, null, get_turf(thing)), "an investigation")

	var/datum/mind/mind = new("recorder test key")
	mind.current = body
	mind.name = "Recorder Name"
	var/datum/objective/survive/objective = new
	mind.objectives += objective
	library.lines.Cut()
	log_antag_objectives(mind)
	check_line("Objective #", list("GAME", "Objective #1 of recorder test key/Recorder Name: [objective.explanation_text]", body, null, place), "a goal")

	var/datum/scoreboard/board = new
	board.laws_change_info = list("recorder test law")
	board.log_silicon_laws()
	check_line("recorder", list("LAWS", "recorder test law", null, null, null), "a law")

	// These can hold addresses, or are not about the round.
	library.lines.Cut()
	log_admin("recorder test address", skip_glob = TRUE, is_recorded = FALSE)
	log_admin_private("recorder test link", body)
	var/datum/http_response/response = allocate(/datum/http_response)
	response.status_code = 200
	response.body = json_encode(list("status" = "success", "country" = "recorder test country", "query" = "192.0.2.1"))
	var/datum/geoip_data/geoip = allocate(/datum/geoip_data)
	geoip.on_geoip_response(WEAKREF(allocate(/datum/recorder_test_admin)), response)
	TEST_ASSERT(findtext(GLOB.admin_log[length(GLOB.admin_log)], "recorder test country"), "where a player connects from is not in the admin log")
	log_misc("recorder test misc")
	log_debug("recorder test debug")
	log_world("recorder test world")
	log_adminwarn("recorder test adminwarn")
	log_runtime_txt("recorder test runtime")
	log_href("recorder test href")
	log_sql("recorder test sql")
	log_config("recorder test config")
	body.investigate_log("recorder test hallucination", INVESTIGATE_HALLUCINATIONS)
	TEST_ASSERT_EQUAL(length(take_lines("recorder")), 0, "a log was told that the recording must not have")

	switch_logs(FALSE) // Its text needs a mob
	log_say("recorder test words", new /datum/replay_test_client)
	check_line("recorder", list("SAY", "recorder test words", null, null, null), "a line about something that is no atom")

	SSreplays.pause_by_admin()
	library.lines.Cut()
	for(var/kind in spoken)
		call(spoken[kind])("recorder test words", body)
	add_attack_logs(body, victim, "recorder test hit")
	log_admin("recorder test admin", skip_glob = TRUE)
	log_vote("recorder test vote")
	log_circuit("recorder test circuit")
	add_game_logs("recorder test game", body)
	add_misc_logs(body, "recorder test misc")
	thing.investigate_log("recorder test wires", INVESTIGATE_WIRES)
	log_antag_objectives(mind)
	board.log_silicon_laws()
	TEST_ASSERT_EQUAL(length(library.lines), 0, "a line was told in a pause")
	mind.current = null
	qdel(mind)
	qdel(board)
	SSreplays.resume_by_admin()

	// A library that doesn't know the call stops nobody, and the server's log doesn't fill up with it.
	switch_logs(TRUE)
	library.line_error = "recorder test line failure"
	log_say("recorder test words", body)
	log_say("recorder test words", body)
	TEST_ASSERT_EQUAL(length(splittext(file2text(GLOB.world_game_log), library.line_error)), 2, "the server's log doesn't say once that lines are missing")
	library.line_error = null
	library.lines.Cut()
	SSreplays.recording = FALSE
	log_say("recorder test words", body)
	TEST_ASSERT_EQUAL(length(library.lines), 0, "a line was told while nothing is recorded")
	SSreplays.library = null
	SSreplays.recording = TRUE
	log_say("recorder test words", body)

/// A library that doesn't pause or doesn't go on leaves the recorder as it was, and the admin log has the reason
/datum/unit_test/room_test/replays/switch_refused/Run()
	for(var/error in list(null, "recorder test failure"))
		library.switch_error = error
		library.switch_answer = 0
		SSreplays.paused = FALSE
		var/lines_before = length(GLOB.admin_log)
		SSreplays.pause_by_admin()
		TEST_ASSERT_NOT(SSreplays.paused, "the recorder says it is paused and its library goes on")
		var/list/note = library.calls[length(library.calls)]
		TEST_ASSERT(note[1] == "note" && note["staff"] && json_decode(note["json"])["kind"] == "pause_failed", "the log says it is paused and goes on")
		TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the refused pause is not in the admin log once")
		SSreplays.paused = TRUE
		SSreplays.resume_by_admin()
		TEST_ASSERT(SSreplays.paused, "the recorder says it goes on and its library is paused")
		TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 2, "the refused end of a pause is not in the admin log once")
		TEST_ASSERT(!error || findtext(GLOB.admin_log[lines_before + 2], error), "the admin log doesn't tell why the pause goes on")

/// A text on the screen that staff sent is hidden from the recorder before it says anything, and other ones are not
/datum/unit_test/room_test/replays/staff_blurb/Run()
	var/mob/target = allocate(/mob/living/carbon/human)
	show_blurb(target, 0, "recorder test")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a text that is not from staff was hidden")
	show_blurb(target, 0, "recorder test", is_from_staff = TRUE)
	TEST_ASSERT_EQUAL(length(library.calls), 1, "a text from staff was not hidden once")
	var/list/hide = library.calls[1]
	TEST_ASSERT(hide[1] == "hide" && istype(hide["target"], /atom/movable/screen/text) && !hide["text"], "a text from staff was shown before it was hidden")

/// An object counts as hidden only when the library says so. The admin log has the reason once when it doesn't
/datum/unit_test/room_test/replays/unhidden_object/Run()
	var/atom/movable/screen/text/hidden = allocate(/atom/movable/screen/text)
	var/lines_before = length(GLOB.admin_log)
	TEST_ASSERT(SSreplays.hide_object(hidden), "an object that the library hid counts as recorded")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before, "the admin log tells of an object that is hidden")
	library.hide_answer = 0
	TEST_ASSERT_NOT(SSreplays.hide_object(hidden), "an object that the library didn't hide counts as hidden")
	library.hide_answer = null
	TEST_ASSERT_NOT(SSreplays.hide_object(hidden), "an object counts as hidden when the library answers nothing")
	library.hide_answer = "error"
	TEST_ASSERT_NOT(SSreplays.hide_object(hidden), "an object counts as hidden when the library answers something else than 1")
	library.hide_error = "recorder test failure"
	TEST_ASSERT_NOT(SSreplays.hide_object(hidden), "an object counts as hidden when the library failed")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 4, "the admin log doesn't have each object that was not hidden once")
	TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 4], "recorder test failure"), "the admin log doesn't tell the failure")
	TEST_ASSERT(SSreplays.recording, "the recorder stopped because of one object")

/// A base for tests of texts on the screen of a stand-in player
/datum/unit_test/room_test/replays/screen_text
	abstract_type = /datum/unit_test/room_test/replays/screen_text
	/// The stand-in player's client
	var/datum/replay_test_client/client
	/// The stand-in player
	var/datum/replay_test_user/target

/datum/unit_test/room_test/replays/screen_text/New()
	..()
	client = allocate(/datum/replay_test_client)
	target = allocate(/datum/replay_test_user)
	target.client = client

/datum/unit_test/room_test/replays/screen_text/Destroy()
	client.screen.Cut()
	target.client = null
	client = null
	target = null
	return ..()

/// While a recording runs, a text from staff that is not hidden is on nobody's screen and is deleted. Any other text is shown
/datum/unit_test/room_test/replays/screen_text/unhidden_blurb/Run()
	TEST_ASSERT(show_blurb(target, 0, "a", is_from_staff = TRUE), "a hidden text counts as not shown")
	TEST_ASSERT_EQUAL(length(client.screen), 1, "a hidden text is not on the screen")
	client.screen.Cut()
	library.calls.Cut()

	library.hide_answer = 0
	TEST_ASSERT_NOT(show_blurb(target, 0, "a", is_from_staff = TRUE), "a text that was not hidden counts as shown")
	TEST_ASSERT_EQUAL(length(client.screen), 0, "a text that was not hidden is on the screen")
	var/datum/unhidden = library.calls[1]["target"]
	TEST_ASSERT(QDELETED(unhidden), "a text that was not hidden is not deleted")
	unhidden = null
	library.hide_error = "recorder test failure"
	TEST_ASSERT_NOT(show_blurb(target, 0, "a", is_from_staff = TRUE), "a text counts as shown when the library failed")
	TEST_ASSERT_EQUAL(length(client.screen), 0, "a text is on the screen when the library failed")

	TEST_ASSERT(show_blurb(target, 0, "a"), "a text that is not from staff counts as not shown")
	TEST_ASSERT_EQUAL(length(client.screen), 1, "a text that is not from staff is not on the screen")
	client.screen.Cut()
	library.calls.Cut()
	SSreplays.recording = FALSE
	TEST_ASSERT(show_blurb(target, 0, "a", is_from_staff = TRUE), "a text from staff counts as not shown without a recording")
	TEST_ASSERT_EQUAL(length(client.screen), 1, "a text from staff is not on the screen without a recording")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the library was called without a recording")

/// The admin log says that an alert was sent only when it was shown
/datum/unit_test/room_test/replays/admin_alert/Run()
	var/mob/user = allocate(/mob/living/carbon/human)
	var/mob/target = allocate(/mob/living/carbon/human)
	for(var/is_default in list(TRUE, FALSE))
		library.hide_answer = 1
		var/lines_before = length(GLOB.admin_log)
		TEST_ASSERT(send_admin_alert(user, target, "recorder test", is_default = is_default), "an alert that was shown counts as not shown")
		TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "an alert is not in the admin log once")
		TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 1], " sent "), "the admin log doesn't say that an alert was sent")
		TEST_ASSERT_EQUAL(!!findtext(GLOB.admin_log[lines_before + 1], "recorder test"), !is_default, "the admin log doesn't have the text of an alert, or repeats the standard one")

		library.hide_answer = 0
		lines_before = length(GLOB.admin_log)
		TEST_ASSERT_NOT(send_admin_alert(user, target, "recorder test", is_default = is_default), "an alert that was not shown counts as shown")
		TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 2, "the admin log doesn't have the reason and the alert")
		var/line = GLOB.admin_log[lines_before + 2]
		TEST_ASSERT(findtext(line, "not shown") && !findtext(line, " sent "), "the admin log says that an alert was sent that nobody saw")

/// The speed that an admin types for an alert stays between 0.1 and 5, and what is no number is refused
/datum/unit_test/alert_speed/Run()
	var/list/speeds = list("1" = 1, " 0.5 " = 0.5, ".5" = 0.5, "2." = 2, "0.1" = 0.1, "5" = 5, "0" = 0.1, "0.09" = 0.1, "-3" = 0.1, "5.1" = 5, "9999999999" = 5)
	for(var/typed_text in speeds)
		TEST_ASSERT_EQUAL(get_alert_speed(typed_text), speeds[typed_text], "wrong speed for '[typed_text]'")
	var/huge_speed = get_alert_speed(repeat_string(60, "9"))
	TEST_ASSERT(huge_speed >= 0.1 && huge_speed <= 5, "a number too large for the engine leaves the limits: [huge_speed]")
	for(var/typed_text in list(null, "", " ", ".", "-", "fast", "2x", "0,5", "1 2", "1e9", "nan", "inf", "1.#INF"))
		TEST_ASSERT_NULL(get_alert_speed(typed_text), "'[typed_text]' passes for a number")

/// The game's log has once that things stopped gliding, and nothing when the library doesn't say so
/datum/unit_test/room_test/replays/gliding
	/// The game's log flag before the test
	var/was_logged

/datum/unit_test/room_test/replays/gliding/Destroy()
	CONFIG_SET(flag/log_world_output, was_logged)
	return ..()

/// Lets the recorder look, and returns how many lines the game's log has with the library's word on gliding.
/datum/unit_test/room_test/replays/gliding/proc/count_lines(word)
	library.status_answer = isnull(word) ? "{}" : json_encode(list("gliding" = word))
	SSreplays.check_gliding()
	return length(splittext(file2text(GLOB.world_game_log), "off since 98765.4")) - 1

/datum/unit_test/room_test/replays/gliding/Run()
	was_logged = CONFIG_GET(flag/log_world_output)
	CONFIG_SET(flag/log_world_output, TRUE)
	var/lines_before = length(GLOB.admin_log)
	for(var/word in list(null, "", "on", 5))
		count_lines(word)
		TEST_ASSERT_NOT(SSreplays.gliding_end_noted, "'[word]' passes for the end of gliding")
	SSreplays.recording = FALSE
	TEST_ASSERT_EQUAL(count_lines("off since 98765.4"), 0, "a recorder that is off looks whether things glide")
	SSreplays.recording = TRUE
	TEST_ASSERT_EQUAL(count_lines("off since 98765.4"), 1, "the log doesn't say that things stopped gliding")
	TEST_ASSERT_EQUAL(count_lines("off since 98765.4"), 1, "the log says twice that things stopped gliding")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before, "the end of gliding is reported to the admins")

/// The admins hear once that the log ended early, with the library's reason
/datum/unit_test/room_test/replays/early_end_report/Run()
	var/lines_before = length(GLOB.admin_log)
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before, "a tick that records is reported to the admins")
	library.tick_answer = 0
	library.stop_answer = json_encode(list("state" = "ended", "reason" = "recorder test reason"))
	SSreplays.record_tick()
	end_tick()
	SSreplays.Shutdown()
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the early end is not in the admin log once")
	TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 1], "recorder test reason"), "the admin log doesn't tell why the log ended")

/// With the recorder off nothing calls the library, and a start with no library changes nothing
/datum/unit_test/room_test/replays/off
	/// The recorder's config flag before the test
	var/was_enabled
	/// Whether the recorder tried to start before the test
	var/was_attempted

/datum/unit_test/room_test/replays/off/Destroy()
	if(!isnull(was_attempted))
		CONFIG_SET(flag/replays_enabled, was_enabled)
		SSreplays.start_attempted = was_attempted
	return ..()

/datum/unit_test/room_test/replays/off/Run()
	SSreplays.recording = FALSE
	var/ticks_before = library.ticks
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/datum/replay_test_client/client = allocate(/datum/replay_test_client)
	client.mob = user
	var/datum/keybinding/keybinding = GLOB.keybindings_by_name[GLOB.keybindings_by_name[1]]
	keybinding.up(client)
	client.mob = null
	to_chat(world, "recorder test")
	flick("nothing", user)
	end_tick()
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the library was called while the recorder is off")
	TEST_ASSERT_EQUAL(library.ticks, ticks_before, "the library got a tick while the recorder is off")

	was_enabled = CONFIG_GET(flag/replays_enabled)
	was_attempted = SSreplays.start_attempted
	SSreplays.library = null
	var/mob_count = length(GLOB.mob_list)
	for(var/enabled in list(FALSE, TRUE))
		CONFIG_SET(flag/replays_enabled, enabled)
		SSreplays.start_attempted = FALSE
		TEST_ASSERT_EQUAL(SSreplays.Initialize(), SS_INIT_NO_NEED, "the recorder reports an init without a library")
		SSreplays.start_recording()
		TEST_ASSERT_NOT(SSreplays.recording, "the recorder started without a library")
		TEST_ASSERT_NULL(SSreplays.library, "the recorder kept a library that didn't start")
		TEST_ASSERT_NOT(SSreplays.start_attempted, "a start without a library counts as one")
		TEST_ASSERT_EQUAL(length(GLOB.mob_list), mob_count, "a probe mob was left behind")

/// The window of the test below: it takes every action
/datum/replay_test_window

/datum/replay_test_window/ui_status(mob/user, datum/ui_state/state)
	return UI_INTERACTIVE

/// Stands in for the user of a window: unit tests can't make a mob with a client
/datum/replay_test_user
	/// The user's client
	var/client

/// Pressing a keybinding and acting in a TGUI window reach the library from the game's own code
/datum/unit_test/room_test/replays/input_hooks/Run()
	var/datum/replay_test_client/client = allocate(/datum/replay_test_client)
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human)
	client.mob = player
	var/datum/keybinding/movement/north/keybinding = allocate(/datum/keybinding/movement/north)
	keybinding.down(client)
	keybinding.up(client)
	client.mob = null
	TEST_ASSERT_EQUAL(length(library.calls), 2, "wrong number of inputs for a key that went down and up")
	TEST_ASSERT_EQUAL(library.calls[1]["kind"], REPLAY_INPUT_KEY_DOWN, "the press of a key is not recorded as one")
	TEST_ASSERT_EQUAL(library.calls[2]["kind"], REPLAY_INPUT_KEY_UP, "the release of a key is not recorded as one")
	TEST_ASSERT_EQUAL(library.calls[1]["name"], keybinding.name, "the press of a key lost the keybinding's name")
	library.calls.Cut()

	var/datum/replay_test_user/user = allocate(/datum/replay_test_user)
	user.client = client
	var/datum/tgui/window = allocate(/datum/tgui, user, allocate(/datum/replay_test_window), "RecorderTest")
	var/mob/previous_usr = usr
	usr = player
	window.on_message("act/press", list("_secret_code" = "wrong"), list())
	usr = previous_usr
	TEST_ASSERT_EQUAL(length(library.calls), 0, "an action without the window's secret was recorded")
	window.on_message("act/press", list("_secret_code" = window.secret, "typed" = "hidden"), list())
	TEST_ASSERT_EQUAL(length(library.calls), 1, "an action in a window was not recorded once")
	var/list/action = library.calls[1]
	TEST_ASSERT_EQUAL(action["kind"], REPLAY_INPUT_UI_ACTION, "wrong kind of input for an action in a window")
	TEST_ASSERT_EQUAL(action["name"], "press", "the action lost its name")
	TEST_ASSERT_EQUAL(action["detail"], "RecorderTest", "the action lost its window")

/// A start gives the library a log path that no file has and a header with the planes. Shutdown() lets go of the ticker
/datum/unit_test/room_test/replays/start
	/// Whether the recorder tried to start before the test
	var/was_attempted
	/// The recorder's config flag before the test
	var/was_enabled
	/// The file made in the place of an earlier recording
	var/earlier_log

/datum/unit_test/room_test/replays/start/Destroy()
	if(!isnull(was_attempted))
		SSreplays.start_attempted = was_attempted
		SSreplays.found_library = null
		CONFIG_SET(flag/replays_enabled, was_enabled)
	if(earlier_log)
		fdel(earlier_log)
	return ..()

/// Starts the recorder with the test's library as the Master does, stops it and returns the arguments of the start.
/datum/unit_test/room_test/replays/start/proc/start_and_stop()
	CONFIG_SET(flag/replays_enabled, TRUE)
	SSreplays.recording = FALSE
	SSreplays.library = null
	SSreplays.found_library = library
	SSreplays.start_attempted = FALSE
	QDEL_LIST(SSreplays.default_screens)
	SSreplays.default_screens = list()
	library.calls.Cut()
	SSreplays.start_recording()
	TEST_ASSERT(SSreplays.recording, "the recorder didn't start")
	TEST_ASSERT(library.probe_has_icon, "the library refuses a probe without an icon from a file")
	TEST_ASSERT(SSreplays._signal_procs?[SSticker], "a started recorder doesn't listen to the ticker")
	var/gliding_timer = SSreplays.gliding_timer
	var/datum/timedevent/gliding_event = SStimer.timer_id_dict[gliding_timer]
	TEST_ASSERT(gliding_event && (gliding_event.flags & TIMER_LOOP) && gliding_event.wait == 1 MINUTES, "a started recorder doesn't look once a minute whether things glide")
	gliding_event = null
	. = library.calls[1]
	TEST_ASSERT_EQUAL(library.calls[2]?[1], "note", "a start isn't followed by the note about the map control")
	TEST_ASSERT_EQUAL(library.calls[3]?[1], "default_screen", "a start doesn't name the default screen")
	SSreplays.Shutdown()
	TEST_ASSERT_NOT(SSreplays._signal_procs?[SSticker], "a stopped recorder still listens to the ticker")
	TEST_ASSERT_NULL(SStimer.timer_id_dict[gliding_timer], "a stopped recorder still looks whether things glide")

/datum/unit_test/room_test/replays/start/Run()
	was_attempted = SSreplays.start_attempted
	was_enabled = CONFIG_GET(flag/replays_enabled)
	var/list/first_start = start_and_stop()
	var/list/planes = json_decode(first_start[3])["planes"]
	TEST_ASSERT(planes["range"] > 0 && planes["lowest"] < 0, "the header doesn't tell how planes are stacked")
	TEST_ASSERT_EQUAL(json_encode(planes["light"]), json_encode(list(LIGHTING_PLANE, O_LIGHTING_VISUAL_PLANE, EMISSIVE_PLANE)), "the header doesn't name the planes of light")

	var/list/quiet_sounds = first_start[9]
	TEST_ASSERT(length(quiet_sounds) <= 64, "the library takes no more than 64 quiet sounds")
	for(var/staff_sound in list('sound/effects/adminhelp.ogg', 'sound/effects/adminticketopen.ogg'))
		TEST_ASSERT("[staff_sound]" in quiet_sounds, "the start doesn't name [staff_sound], which only staff contact plays")
	for(var/quiet_sound in quiet_sounds)
		TEST_ASSERT(istext(quiet_sound) && findtext(quiet_sound, "sound/") == 1, "[quiet_sound] is not the path of a sound")

	var/list/header = json_decode(first_start[3])
	for(var/key in list("fps", "icon_size", "map_format", "engine"))
		TEST_ASSERT_NOT(key in header, "the header has [key], which the library adds itself")

	var/first_path = first_start[2]
	TEST_ASSERT_NOT(fexists(first_path), "the path of the log is taken")
	text2file("recorder test", first_path)
	earlier_log = first_path
	var/list/second_start = start_and_stop()
	TEST_ASSERT_NOTEQUAL(second_start[2], first_path, "a second recording got the path of the first one")
	TEST_ASSERT_NOT(fexists(second_start[2]), "the path of the second log is taken")

/// With the config off nothing is recorded until an admin asks for it, which works once in a round
/datum/unit_test/room_test/replays/start/by_admin/Run()
	was_attempted = SSreplays.start_attempted
	was_enabled = CONFIG_GET(flag/replays_enabled)
	CONFIG_SET(flag/replays_enabled, FALSE)
	SSreplays.recording = FALSE
	SSreplays.library = null
	SSreplays.found_library = library
	SSreplays.start_attempted = FALSE
	SSreplays.library_type = /datum/replay_library/test
	SSreplays.found_library = null
	SSreplays.skin_note = null
	var/init_answer = SSreplays.Initialize()
	SSreplays.library_type = /datum/replay_library
	TEST_ASSERT_EQUAL(init_answer, SS_INIT_NO_NEED, "the recorder reports an init with the config off")
	TEST_ASSERT(istype(SSreplays.found_library, /datum/replay_library/test), "with the config off the recorder doesn't keep the library it found")
	SSreplays.found_library = library
	GLOB.staff_texts.Cut() // Texts of other tests can still be there
	SSreplays.start_recording()
	TEST_ASSERT_NOT(SSreplays.recording, "a recording started with the config off")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the library was called with the config off")
	TEST_ASSERT_NULL(SSreplays.get_start_refusal(), "an admin can't start a recording in a round without one")

	show_blurb(allocate(/mob/living/carbon/human), 0, "a")
	TEST_ASSERT_NULL(SSreplays.get_start_refusal(), "a recording can't start while a player sees a text of the game")
	show_blurb(allocate(/mob/living/carbon/human), 0, "a", is_from_staff = TRUE)
	SSreplays.start_by_admin()
	TEST_ASSERT(SSreplays.get_start_refusal() && !SSreplays.start_attempted, "a recording can start while a player sees a text from staff")
	sleep(2 SECONDS)
	TEST_ASSERT_NULL(SSreplays.get_start_refusal(), "a text from staff that is gone still keeps a recording from starting")

	SSreplays.found_library = null
	TEST_ASSERT(SSreplays.get_start_refusal(), "an admin can start a recording without a library")
	SSreplays.found_library = library
	SSreplays.is_init_over = FALSE
	var/refusal = SSreplays.get_start_refusal()
	SSreplays.is_init_over = TRUE
	TEST_ASSERT(refusal, "an admin can start a recording before init is over")
	var/mob/living/carbon/human/admin = allocate(/mob/living/carbon/human)
	admin.key = "recordertestadmin"
	var/lines_before = length(GLOB.admin_log)
	library.start_answer = "recorder test failure"
	SSreplays.start_by_admin(admin)
	TEST_ASSERT_NOT(SSreplays.recording, "the recorder records although its library didn't start")
	TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 1], "tried to start the round recorder"), "the admin log doesn't tell that the start failed")
	library.start_answer = "ok"
	library.calls.Cut()
	SSreplays.found_library = library
	SSreplays.start_attempted = FALSE
	lines_before = length(GLOB.admin_log)
	var/state_before = SSticker.current_state
	SSticker.current_state = GAME_STATE_FINISHED
	SSreplays.start_by_admin(admin)
	SSticker.current_state = state_before
	admin.key = null // A mob with a key leaves a ghost when it is deleted
	TEST_ASSERT(SSreplays.recording && SSreplays.library == library, "the recorder didn't start for an admin")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "the start is not in the admin log once")
	TEST_ASSERT(findtext(GLOB.admin_log[lines_before + 1], "started the round recorder"), "the admin log doesn't tell of the start")
	TEST_ASSERT_EQUAL(library.calls[1][1], "start", "the library's first call is not the start")
	var/is_noted = FALSE
	var/is_end_noted = FALSE
	var/is_skin_noted = FALSE
	for(var/list/call_data as anything in library.calls)
		if(call_data[1] == "note" && call_data["staff"])
			var/list/note = json_decode(call_data["json"])
			is_noted ||= note["kind"] == "started" && note["by"] == "recordertestadmin"
		else if(call_data[1] == "note")
			var/kind = json_decode(call_data["json"])["kind"]
			is_end_noted ||= kind == "round_end"
			is_skin_noted ||= kind == "skin"
	TEST_ASSERT(is_noted, "the log doesn't tell staff who started it")
	TEST_ASSERT(is_skin_noted, "the log has no note about the map control")
	TEST_ASSERT(is_end_noted, "a recording that starts after the end of the round doesn't say so")
	TEST_ASSERT(SSreplays.get_start_refusal(), "an admin can start a recording that runs")
	SSreplays.stop_by_admin()
	library.calls.Cut()
	SSreplays.found_library = library
	SSreplays.start_by_admin()
	TEST_ASSERT(!SSreplays.recording && !length(library.calls), "a round got a second recording")

/// A shuttle that docks is written to the log
/datum/unit_test/room_test/shuttle_dock_light/recorded
	/// The library the recorder calls during the test
	var/datum/replay_library/test/library

/datum/unit_test/room_test/shuttle_dock_light/recorded/Destroy()
	SSreplays.recording = FALSE
	SSreplays.library = null
	QDEL_NULL(library)
	return ..()

/datum/unit_test/room_test/shuttle_dock_light/recorded/Run()
	library = new
	SSreplays.library = library
	SSreplays.recording = TRUE
	..()
	SSreplays.recording = FALSE
	var/docks = 0
	for(var/list/call_data as anything in library.calls)
		if(call_data[1] != "note")
			continue
		var/list/note = json_decode(call_data["json"])
		if(note["kind"] == "shuttle" && note["event"] == "dock")
			docks++
			TEST_ASSERT(call_data["staff"], "the dock of a shuttle nobody hears of is not only for staff")
	TEST_ASSERT_EQUAL(docks, 1, "wrong number of dock notes for one dock")
	library.calls.Cut()
	SSreplays.record_shuttle("call", SSshuttle.emergency)
	TEST_ASSERT_NOT(library.calls[1]["staff"], "the call of the emergency shuttle is only for staff")

/// Stands in for a client with windows: unit tests can't make one. An object, because the game sends output to it
/obj/effect/abstract/replay_test_viewer
	/// Itself, as the game looks for a client in a user
	var/client
	/// A ckey no player has
	var/ckey = "recordertestckey"
	/// The key of that ckey
	var/key = "Recorder_Test_Ckey"
	/// An address to look for in what is recorded
	var/address = "203.0.113.77"
	/// A computer id to look for in what is recorded
	var/computer_id = "4085551234"
	/// The client's admin datum
	var/datum/replay_test_holder/holder
	/// The settings of the player: how windows open and which zoom mode is set
	var/datum/replay_test_settings/prefs
	/// The view, which has the zoom. The tests use one datum for both
	var/datum/replay_test_settings/view_size
	/// The scale of the screen the client told
	var/window_scaling = 0
	/// The TGUI windows by their id
	var/list/tgui_windows = list()
	/// The open UIs, as a mob has them
	var/list/tgui_open_uis = list()
	/// The last recorded page of each browser window by its id
	var/list/recorded_browsers
	/// The mob the client plays
	var/mob/mob
	/// The window of the stat panel
	var/datum/tgui_window/stat_panel
	/// The open tab of the stat panel
	var/stat_tab
	/// The tabs the stat panel has
	var/list/panel_tabs = list()
	/// The names of the last recorded rows of the status tab
	var/recorded_status_rows
	/// The false key that the recorder was told
	var/recorded_key
	/// Whether the library refused it
	var/recorded_key_refused = FALSE

/// Stands in for an admin datum
/datum/replay_test_holder
	/// A token to look for in what is recorded
	var/href_token = "recordertestadmintoken"
	/// The rank to look for in the list of ranks
	var/rank = "Recorder Test Rank"
	/// The key of Stealth Mode or Big Brother Mode
	var/fakekey
	/// Whether the mode is Big Brother Mode
	var/big_brother = FALSE

/// Stands in for a client's preferences and its view data
/datum/replay_test_settings
	/// As in the preferences: the volume by the number of a channel
	var/list/volume_mixer
	/// The zoom of the map
	var/zoom = 2
	/// How the map is scaled
	var/zoom_mode = "blur"
	/// Preferences the opening of a window reads
	var/toggles2 = NONE
	/// More preferences the opening of a window reads
	var/toggles3 = NONE

/// The object behind the TGUI window of the tests below
/datum/replay_test_window/recorded
	/// What the window shows
	var/list/shown = list("text" = "кириллица \"quoted\"", "number" = 1.5, "empty" = list(), "nested" = list(list("a" = null)))

/datum/replay_test_window/recorded/ui_data(mob/user)
	return shown.Copy()

/datum/replay_test_window/recorded/ui_static_data(mob/user)
	return list("static_text" = "static")

/// Gives the test a viewer whom the recorder finds among the clients
/datum/unit_test/room_test/replays/windows
	abstract_type = /datum/unit_test/room_test/replays/windows
	/// The viewer
	var/obj/effect/abstract/replay_test_viewer/viewer

/datum/unit_test/room_test/replays/windows/New()
	..()
	viewer = allocate(/obj/effect/abstract/replay_test_viewer)
	viewer.client = viewer
	viewer.prefs = allocate(/datum/replay_test_settings)
	viewer.view_size = viewer.prefs

/datum/unit_test/room_test/replays/windows/Destroy()
	GLOB.clients -= viewer
	GLOB.directory -= viewer.ckey
	for(var/window_id, window in viewer.tgui_windows)
		if(window)
			qdel(window)
	viewer.client = null
	viewer.mob = null
	viewer.stat_panel = null
	viewer.prefs = null
	viewer.view_size = null
	viewer.holder = null
	viewer = null
	return ..()

/// Opens a recorded TGUI window for the viewer. Its messages wait in the window's queue, so the test can read them.
/datum/unit_test/room_test/replays/windows/proc/open_tgui(interface = "RecorderTest", id = "recorder-test")
	RETURN_TYPE(/datum/tgui)
	var/datum/tgui/ui = allocate(/datum/tgui, viewer, allocate(/datum/replay_test_window/recorded), interface)
	ui.window = new /datum/tgui_window(viewer, id)
	ui.window.status = TGUI_WINDOW_LOADING
	ui.window.acquire_lock(ui)
	SSreplays.record_tgui_open(ui)
	return ui

/// Closes a window of `open_tgui()` without output to the viewer.
/datum/unit_test/room_test/replays/windows/proc/close_tgui(datum/tgui/ui)
	ui.window.fatally_errored = TRUE
	ui.window.close(can_be_suspended = FALSE)
	ui.window = null
	ui.user = null

/// Returns the recorded calls about windows and forgets all calls.
/datum/unit_test/room_test/replays/windows/proc/take_windows()
	. = list()
	for(var/list/call_data as anything in library.calls)
		if(call_data[1] == "window")
			. += list(call_data)
	library.calls.Cut()

/// When the library is deleted all the same, its log is closed, the recorder is off at once and nothing that records throws
/datum/unit_test/room_test/replays/windows/library_deleted/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/datum/browser/popup = allocate(/datum/browser, viewer, "book", "Title")
	var/datum/tgui/ui = open_tgui()
	for(var/way in list("qdel", "del"))
		var/lines_before = length(GLOB.admin_log)
		var/datum/replay_library/test/doomed = new
		var/list/calls = doomed.calls
		SSreplays.library = doomed
		SSreplays.recording = TRUE
		if(way == "qdel")
			qdel(doomed, force = TRUE)
		else
			del(doomed)
		TEST_ASSERT_NOT(SSreplays.recording, "the recorder goes on after [way] of its library")
		TEST_ASSERT_NULL(SSreplays.library, "the recorder kept its library after [way]")
		TEST_ASSERT(length(calls) == 1 && calls[1][1] == "stop", "the log is not closed once after [way]")
		TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before + 1, "[way] of the library is not in the admin log once")

	var/lines_before = length(GLOB.admin_log)
	var/datum/replay_library/test/idle = new
	SSreplays.library = idle
	qdel(idle, force = TRUE)
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before, "a library that recorded nothing is reported")
	SSreplays.library = library
	SSreplays.recording = TRUE
	del(idle)
	TEST_ASSERT(SSreplays.recording && SSreplays.library == library, "the second delete of an old library stops the recorder")
	TEST_ASSERT_EQUAL(length(GLOB.admin_log), lines_before, "the second delete of an old library is reported")
	SSreplays.library = null
	SSreplays.recording = FALSE

	SSreplays.record_chat(GLOB.clients, list(), list("html" = "recorder test"), FALSE)
	SSreplays.record_pointer(REPLAY_INPUT_CLICK, allocate(/datum/replay_test_client), user, null, null, list())
	SSreplays.record_shuttle("call", SSshuttle.emergency)
	SSreplays.record_flick(user, "state")
	SSreplays.record_map_control(viewer, 1)
	SSreplays.record_browser(popup, viewer, "page")
	SSreplays.record_window_closed(viewer, "book")
	SSreplays.record_mc()
	SSreplays.record_shared_status(list(list("name", "text")))
	SSreplays.record_status(viewer, list(list("name", "text")))
	SSreplays.record_status_hidden(viewer)
	SSreplays.record_tgui_open(ui)
	ui.window.recorded_parts = list()
	SSreplays.record_tgui_update(ui.window, ui.get_payload(with_data = TRUE))
	SSreplays.record_tgui_asset(ui.window, get_asset_datum(/datum/asset/simple/namespaced/tgfont))
	SSreplays.recording = TRUE
	SSreplays.on_game_state_changed(SSticker, GAME_STATE_PLAYING)
	SSreplays.record_tick()
	TEST_ASSERT_NOT(SSreplays.recording, "a tick without a library leaves the recorder on")
	close_tgui(ui)

/// Texts that never close a tag, a quote or a line cost no more than their length: a pattern that searches them again takes seconds
/datum/unit_test/room_test/replays/windows/pattern_cost/Run()
	var/list/parts = list(
		"type=hidden " = "<input ",
		"<input " = "",
		"<input type=hidden" = "",
		"<a href=\"" = "",
		"<a =" = "",
		"<a \"=\"" = "",
		"href=\"'" = "<a ",
		"href " = "<a ",
		"<script " = "",
		"byond://" = "<script>",
		"<" = "",
	)
	for(var/part, beginning in parts)
		var/page = beginning + repeat_text(part, 120000)
		var/usage = TICK_USAGE_REAL
		SSreplays.cut_html_secrets(page, viewer)
		var/cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - usage)
		log_world("recorder pattern: [length(page)] bytes of [part] took [cost] ms")
		TEST_ASSERT(cost < 200, "a page of [length(page)] bytes with [part] took [cost] ms")
	var/skin = "\n\telem \"map\"\n" + repeat_text("\t\tstyle = ", 120000) + ascii2text(13) + "x\n"
	var/skin_usage = TICK_USAGE_REAL
	SSreplays.get_skin_note(skin)
	var/skin_cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - skin_usage)
	log_world("recorder pattern: a line of [length(skin)] bytes in the skin took [skin_cost] ms")
	TEST_ASSERT(skin_cost < 200, "a line of [length(skin)] bytes in the skin took [skin_cost] ms")

/// Returns `part` again and again, up to a length in bytes.
/datum/unit_test/room_test/replays/windows/pattern_cost/proc/repeat_text(part, wanted_length)
	var/list/copies = list()
	for(var/i in 1 to wanted_length / length(part))
		copies += part
	return copies.Join()

/// Which windows get into the recording: rules first, then whether an admin's tool opened it
/datum/unit_test/room_test/replays/windows/rules/Run()
	for(var/name in list("PermissionsEdit", "PlayerPanel", "AdminGeoIP", "VotePanel", "roundstats", "ban_panel", "preferences", "edit_memory\[0x1]", "SDQL-result-4", "[ADMINHELP_SYSTEM_NAME]detail"))
		TEST_ASSERT_NOT(SSreplays.is_recorded_window(name, FALSE, FALSE), "[name] is recorded")
	TEST_ASSERT_NOT(SSreplays.is_recorded_window("library", TRUE, TRUE), "the library, which names the authors' accounts to staff, is recorded for staff")
	for(var/name in list("LawManager", "SpawnPanel", "PaperBundle_1", "book"))
		TEST_ASSERT(SSreplays.is_recorded_window(name, TRUE, TRUE), "[name] is not recorded")
	TEST_ASSERT(SSreplays.is_recorded_window("ListInputWindow", FALSE, FALSE), "a list a player picks from is not recorded")
	TEST_ASSERT_NOT(SSreplays.is_recorded_window("ListInputWindow", FALSE, TRUE), "a list staff picks from is recorded")
	TEST_ASSERT(SSreplays.is_recorded_window("NoRuleForThis", FALSE, TRUE), "a game window without a rule is not recorded")
	TEST_ASSERT_NOT(SSreplays.is_recorded_window("NoRuleForThis", TRUE, TRUE), "an admin's window without a rule is recorded")

	var/datum/tgui/ui = open_tgui("PermissionsEdit")
	ui.window.send_message("update", ui.get_payload(with_data = TRUE, with_static_data = TRUE))
	close_tgui(ui)
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "a window that must stay out reached the library")

/// An update reaches the library in parts without account data, and the client gets the same bytes as without the recorder
/datum/unit_test/room_test/replays/windows/tgui_update/Run()
	var/datum/tgui/ui = open_tgui()
	var/datum/tgui_window/window = ui.window
	var/datum/replay_test_window/recorded/host = ui.src_object
	host.tgui_shared_states = list("tab" = "1")
	var/list/open = take_windows()
	TEST_ASSERT_EQUAL(length(open), 1, "wrong number of calls for a window that opened")
	TEST_ASSERT(open[1]["what"] == 0 && open[1]["name"] == "RecorderTest" && open[1]["id"] == "recorder-test", "the opened window lost its name or id")

	var/list/payload = ui.get_payload(with_data = TRUE, with_static_data = TRUE)
	window.message_queue = list()
	window.send_message("update", payload)
	TEST_ASSERT_EQUAL(window.message_queue[1], TGUI_CREATE_MESSAGE("update", payload), "the recorder changed what the client gets")
	var/list/parts = list()
	for(var/list/call_data as anything in take_windows())
		TEST_ASSERT_EQUAL(call_data["what"], 1, "an update is not recorded as data")
		parts[call_data["name"]] = call_data["text"]
	TEST_ASSERT_EQUAL(json_encode(assoc_to_keys(parts)), json_encode(list("config", "data", "static", "shared")), "wrong parts")
	TEST_ASSERT_EQUAL(parts["data"], json_encode(host.shown), "wrong data")
	TEST_ASSERT_EQUAL(parts["static"], json_encode(host.ui_static_data()), "wrong static data")
	TEST_ASSERT_EQUAL(parts["shared"], json_encode(host.tgui_shared_states), "wrong shared states")
	for(var/secret in list(viewer.ckey, viewer.address, viewer.computer_id, ui.secret, "client", "secret"))
		TEST_ASSERT_NOT(findtext(parts["config"], secret), "the config holds [secret]")
	TEST_ASSERT(findtext(parts["config"], "RecorderTest"), "the config lost the interface")
	TEST_ASSERT(payload["config"]["client"] && payload["config"]["secret"], "the recorder changed the payload itself")

	window.send_message("update", ui.get_payload(with_data = TRUE))
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "an update that changed nothing reached the library")
	host.shown["number"] = 2
	window.send_message("update", ui.get_payload(with_data = TRUE))
	var/list/changed = take_windows()
	TEST_ASSERT(length(changed) == 1 && changed[1]["name"] == "data", "a change of the data is not recorded as one part")

	viewer.name = "Recorder Test Ckey"
	window.send_message("update", ui.get_payload())
	TEST_ASSERT_EQUAL(json_decode(take_windows()[1]["text"])["user"]["name"], "", "the name of a lobby mob, which is the account's, is recorded")

	close_tgui(ui)
	var/list/closed = take_windows()
	TEST_ASSERT(length(closed) == 1 && closed[1]["what"] == 4, "a closed window is not recorded as closed")
	TEST_ASSERT_NULL(window.recorded_parts, "a closed window keeps its data")

	var/datum/tgui/suspended = open_tgui()
	take_windows()
	suspended.window.pooled = TRUE
	suspended.window.pool_index = 1
	suspended.window.status = TGUI_WINDOW_READY
	suspended.window.close()
	var/list/hidden = take_windows()
	TEST_ASSERT(length(hidden) == 1 && hidden[1]["what"] == 5, "a suspended window is not recorded as hidden")
	close_tgui(suspended)

/// What a player types into a search field the window's viewers share stays out, and the client still gets it
/datum/unit_test/room_test/replays/windows/typed_text/Run()
	var/datum/tgui/ui = open_tgui()
	ui.src_object.tgui_shared_states = list("category" = "\"Tools\"", "search_text" = "\"typed by a player\"")
	library.calls.Cut()
	var/list/payload = ui.get_payload()
	ui.window.message_queue = list()
	ui.window.send_message("update", payload)
	TEST_ASSERT_EQUAL(ui.window.message_queue[1], TGUI_CREATE_MESSAGE("update", payload), "the recorder changed what the client gets")
	TEST_ASSERT(findtext(ui.window.message_queue[1], "search_text"), "the client lost the search text")
	var/shared
	for(var/list/call_data as anything in take_windows())
		TEST_ASSERT_NOT(findtext(call_data["text"], "typed by a player"), "a text a player typed is recorded")
		if(call_data["name"] == "shared")
			shared = call_data["text"]
	TEST_ASSERT_EQUAL(shared, json_encode(list("category" = "\"Tools\"")), "the other shared states are not recorded")

	// Windows of the game that show the text of their search field again name it in their data
	var/datum/replay_test_window/recorded/host = ui.src_object
	host.shown = list("search_string" = "typed by a player", "research" = "kept", "search_count" = 3)
	payload = ui.get_payload(with_data = TRUE)
	ui.window.message_queue = list()
	ui.window.send_message("update", payload)
	TEST_ASSERT_EQUAL(ui.window.message_queue[1], TGUI_CREATE_MESSAGE("update", payload), "the recorder changed what the client gets")
	var/list/data = take_windows()
	TEST_ASSERT_EQUAL(length(data), 1, "the data is not recorded once")
	TEST_ASSERT_EQUAL(data[1]["text"], json_encode(list("research" = "kept", "search_count" = 3)), "wrong data without the typed text")
	close_tgui(ui)

/// An asset with addresses that a test can change, which sends no files
/datum/asset/replay_test

/// A client can ask for the assets of its window again and again: only the first time and a change get into the log
/datum/unit_test/room_test/replays/windows/assets_again/Run()
	var/datum/asset/asset = get_asset_datum(/datum/asset/replay_test)
	var/datum/tgui/ui = open_tgui()
	take_windows()
	for(var/i in 1 to 3)
		ui.window.send_asset(asset)
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "the same addresses are not recorded once")
	TEST_ASSERT_EQUAL(length(ui.window.message_queue), 3, "the client doesn't get its assets each time")
	asset.cached_serialized_url_mappings = "other addresses"
	ui.window.send_asset(asset)
	asset.cached_serialized_url_mappings = null
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "changed addresses are not recorded")

	ui.window.send_asset(asset)
	SSreplays.record_tgui_open(ui)
	take_windows()
	ui.window.send_asset(asset)
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "the addresses are not recorded for a window that opens again")
	close_tgui(ui)
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "the window is not closed in the log")

/// A window that staff must not have in the recording is closed there when its viewer becomes staff, and the client still gets its data
/datum/unit_test/room_test/replays/windows/became_staff/Run()
	var/datum/tgui/ui = open_tgui("Newscaster")
	var/datum/tgui/other = open_tgui("RecorderTest", "recorder-test-2")
	take_windows()
	viewer.holder = allocate(/datum/replay_test_holder)
	ui.window.message_queue = list()
	var/list/payload = ui.get_payload(with_data = TRUE)
	ui.window.send_message("update", payload)
	TEST_ASSERT_EQUAL(ui.window.message_queue[1], TGUI_CREATE_MESSAGE("update", payload), "the client didn't get the update")
	ui.window.send_message("update", payload)
	var/list/calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 4, "a window that is not for staff goes on in the recording")
	other.window.send_message("update", other.get_payload(with_data = TRUE))
	TEST_ASSERT_EQUAL(length(take_windows()), 2, "a window for everyone is no longer recorded")
	close_tgui(ui)
	close_tgui(other)

/// A window that sends no files
/datum/tgui/replay_test/send_assets()
	return

/// The game's own ways to open and close windows reach the library, and so does a window that is open before the start
/datum/unit_test/room_test/replays/windows/open_and_start
	/// Whether the recorder tried to start before the test
	var/was_attempted

/datum/unit_test/room_test/replays/windows/open_and_start/Destroy()
	if(!isnull(was_attempted))
		SSreplays.start_attempted = was_attempted
	return ..()

/// Opens a window as the game does.
/datum/unit_test/room_test/replays/windows/open_and_start/proc/open_as_game(id)
	RETURN_TYPE(/datum/tgui)
	var/datum/tgui/replay_test/ui = allocate(/datum/tgui/replay_test, viewer, allocate(/datum/replay_test_window/recorded), "RecorderTest")
	var/datum/tgui_window/window = new(viewer, id)
	window.status = TGUI_WINDOW_READY
	TEST_ASSERT(ui.open(window), "the window didn't open")
	return ui

/datum/unit_test/room_test/replays/windows/open_and_start/Run()
	var/datum/tgui/ui = open_as_game("recorder-test")
	var/datum/tgui_window/window = ui.window
	var/list/calls = take_windows()
	TEST_ASSERT_EQUAL(length(calls), 4, "a window the game opened is not recorded whole")
	TEST_ASSERT(calls[1]["what"] == 0 && calls[1]["name"] == "RecorderTest", "the window's data came before the window")
	SStgui.force_close_all_windows(viewer)
	calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 4 && calls[1]["id"] == "recorder-test", "a window closed by force is not recorded as closed")
	SStgui.on_close(ui)
	ui.window = window
	close_tgui(ui)

	was_attempted = SSreplays.start_attempted
	SSreplays.recording = FALSE
	ui = open_as_game("recorder-test-2")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "a window was recorded before the start")
	SSreplays.library = null
	SSreplays.found_library = library
	SSreplays.start_attempted = FALSE
	SSreplays.start_recording(is_asked = TRUE)
	var/list/parts = list()
	for(var/list/call_data as anything in take_windows())
		if(call_data["id"] == "recorder-test-2")
			parts += "[call_data["what"]] [call_data["name"]]"
	SSreplays.Shutdown()
	SStgui.on_close(ui)
	close_tgui(ui)
	TEST_ASSERT_EQUAL(json_encode(parts), json_encode(list("0 RecorderTest", "1 config", "1 data", "1 static")), "a window open before the start is not recorded whole")

/// An HTML window is recorded without links, tokens and addresses, and closes when the game or the viewer closes it
/datum/unit_test/room_test/replays/windows/browser
	/// The windows' owner
	var/obj/item/owner

/datum/unit_test/room_test/replays/windows/browser/Destroy()
	owner = null
	return ..()

/// Opens an HTML window for the viewer.
/datum/unit_test/room_test/replays/windows/browser/proc/open_browser(id, content, atom/reference)
	RETURN_TYPE(/datum/browser)
	var/datum/browser/popup = allocate(/datum/browser, viewer, id, "Title", 0, 0, reference)
	popup.include_default_stylesheet = FALSE
	popup.set_content(content)
	popup.open(use_onclose = FALSE)
	return popup

/datum/unit_test/room_test/replays/windows/browser/Run()
	owner = allocate(/obj/item/wrench)
	viewer.holder = allocate(/datum/replay_test_holder)
	var/content = {"<link rel='stylesheet' href='common.css'><a class='x' href='byond://?src=1;admin_token=linktoken'>text</a>
		<script>window.location = "byond://?src=2;admin_token=scripttoken"</script><a ["href"]='?src=3;x=.css'>old</a>
		<form action='?src=4' method='get'><input type='hidden' name='src' value='formsource'><input type='text' value='shown'></form>
		[viewer.holder.href_token] [GLOB.href_token] [viewer.address] [viewer.computer_id]"}
	open_browser("book", content)
	var/list/calls = take_windows()
	TEST_ASSERT_EQUAL(length(calls), 1, "an HTML window is not recorded once")
	TEST_ASSERT(calls[1]["what"] == 2 && calls[1]["name"] == "Title" && calls[1]["id"] == "book", "the HTML window lost its title or id")
	var/html = calls[1]["text"]
	for(var/secret in list("linktoken", "scripttoken", "src=", "formsource", viewer.holder.href_token, GLOB.href_token, viewer.address, viewer.computer_id))
		TEST_ASSERT_NOT(findtext(html, secret), "the HTML window holds [secret]")
	TEST_ASSERT(findtext(html, "href='common.css'"), "the HTML window lost its stylesheet")
	TEST_ASSERT(findtext(html, ">text</a>") && findtext(html, "value='shown'"), "the HTML window lost its text")

	// Players can write tags that never close. Each one must not cost a search through the rest of the page
	var/list/open_tags = list()
	for(var/i in 1 to 7000)
		open_tags += "<input "
	var/page = open_tags.Join()
	var/usage = TICK_USAGE_REAL
	SSreplays.cut_html_secrets(page, viewer)
	var/cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - usage)
	TEST_ASSERT(cost < 200, "a page of tags that never close took [cost] ms")

	open_browser("no_rule_for_this", content)
	open_browser("ban_panel", content)
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "a window of staff that must stay out reached the library")

	close_window(viewer, "ban_panel")
	close_window(viewer, "book")
	calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 4 && calls[1]["id"] == "book", "a window the game closed is not recorded as closed once")
	TEST_ASSERT_NULL(viewer.recorded_browsers, "the recorder keeps a closed window")

	open_browser("paper_help", "one")
	open_browser("idcard", "two", owner)
	take_windows()
	SSreplays.record_browser_closed_by_viewer(viewer, owner.UID())
	calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["id"] == "idcard", "the window the viewer closed is not recorded as closed")
	open_browser("book", "three")
	take_windows()
	SSreplays.record_browser_closed_by_viewer(viewer, "null")
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "one of two windows that both fit was taken for closed")

	viewer.holder = null
	open_browser("library", "for players")
	take_windows()
	viewer.holder = allocate(/datum/replay_test_holder)
	open_browser("library", "for staff")
	calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 4 && calls[1]["id"] == "library", "a window that is not recorded any more doesn't end in the log")
	TEST_ASSERT_NULL(viewer.recorded_browsers?["library"], "the recorder keeps the page the viewer had before joining the staff")

	for(var/i in 1 to 40)
		open_browser("Paper[i]", "many")
	TEST_ASSERT_EQUAL(length(viewer.recorded_browsers), 32, "the recorder keeps too many HTML windows")

/// In a page only links in tags and scripts are cut: the words of a player stay
/datum/unit_test/room_test/replays/windows/page_words/Run()
	var/page = "say href=words action=now byond://station <b it's>bold</b>"
	TEST_ASSERT_EQUAL(SSreplays.cut_html_secrets(page, viewer), page, "a player's words were cut")
	page = {"<b it's>1</b><form action='?src=4'><input value='>' type=hidden name="a"><input type='text' value='shown'></form>
<a title="a > b" href="byond://?token">2</a><i onclick='location="byond://?token"'>3</i><script>if(1 > 0) location.["href"] = "?token"; open('byond://?token')</script>
<input type=hidden value=token"}
	TEST_ASSERT_EQUAL(SSreplays.cut_html_secrets(page, viewer), {"<b it's>1</b><form ><input type='text' value='shown'></form>
<a title="a > b" >2</a><i onclick='location=""'>3</i><script>if(1 > 0) location.; open('')</script>
"}, "a link or a hidden field stayed, or more than that was cut")
	page = {"<script>
location.["href"] = '?token';
</script>say href=words <script>
open("byond://?token")"}
	TEST_ASSERT_EQUAL(SSreplays.cut_html_secrets(page, viewer), {"<script>
location.;
</script>say href=words <script>
open("")"}, "a script of several lines kept a link, or more than that was cut")
	TEST_ASSERT_EQUAL(SSreplays.cut_html_secrets("<b title=a<3 < action='?token'>1 < 2 href=words</b>", viewer), "<b title=a<3 < >1 < 2 href=words</b>", "a tag with a < in it kept a link, or more than that was cut")

/// A page that opens again unchanged is not sent again, but one with a new title or text is, and so is every page after the log lost them
/datum/unit_test/room_test/replays/windows/browser/same_page/Run()
	GLOB.clients += viewer
	GLOB.directory[viewer.ckey] = viewer
	for(var/i in 1 to 5)
		open_browser("book", "one")
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "a page that didn't change is not sent once")
	open_browser("book", "two")
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "a page that changed is not sent")
	var/datum/browser/popup = allocate(/datum/browser, viewer, "book", "Other title")
	popup.include_default_stylesheet = FALSE
	popup.set_content("two")
	SSreplays.record_browser(popup, viewer, viewer.recorded_browsers["book"][2])
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "a page with another title is not sent")

	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	SSreplays.record_browser(popup, viewer, viewer.recorded_browsers["book"][2])
	var/list/calls = take_windows()
	// The first one hides the status tab
	TEST_ASSERT(length(calls) == 2 && calls[2]["what"] == 2 && calls[2]["name"] == "Other title", "a page the log lost is not sent once")

	close_window(viewer, "book")
	take_windows()
	open_browser("book", "two")
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "a page that was closed is not sent when it opens again")

/// The library gets a zoom mode only when the game knows it: the client can answer with any text
/datum/unit_test/room_test/replays/windows/zoom_mode/Run()
	var/list/expected = list("blur" = "blur", "distort" = "distort", "normal" = "normal", "made up by a client" = "")
	for(var/mode, recorded in expected)
		viewer.prefs.zoom_mode = mode
		library.calls.Cut()
		SSreplays.record_map_control(viewer, 1)
		TEST_ASSERT_EQUAL(library.calls[1]["mode"], recorded, "wrong mode for [mode]")

/// After the log lost its windows each open one is sent whole again, a few in each tick
/datum/unit_test/room_test/replays/windows/resend/Run()
	GLOB.clients += viewer
	GLOB.directory[viewer.ckey] = viewer
	var/datum/tgui/ui = open_tgui()
	var/datum/asset/asset = get_asset_datum(/datum/asset/simple/namespaced/tgfont)
	ui.window.sent_assets = list(asset)
	SSreplays.record_tgui_asset(ui.window, asset)
	ui.window.send_message("update", ui.get_payload(with_data = TRUE, with_static_data = TRUE))
	ui.window.send_message("update", ui.get_payload())
	for(var/i in 1 to 10)
		viewer.recorded_browsers = (viewer.recorded_browsers || list()) + list("Paper[i]" = list("Title", "html [i]", "null"))
	library.calls.Cut()

	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	var/map_controls = 0
	for(var/list/call_data as anything in library.calls)
		if(call_data[1] == "map_control" && call_data["viewer"] == viewer)
			map_controls++
			TEST_ASSERT(call_data["zoom"] == 2 && call_data["mode"] == "blur" && call_data["icon_size"] == 0, "wrong map control")
	TEST_ASSERT_EQUAL(map_controls, 1, "the map control is not sent again")
	var/list/first_tick = take_windows()
	var/list/names = list()
	var/list/ids = list()
	for(var/list/call_data as anything in first_tick)
		ids[call_data["id"]] = TRUE
		if(call_data["id"] == "recorder-test")
			names += "[call_data["what"]] [call_data["name"]]"
	// The status tab is only hidden, and its rows come with their next update
	ids -= "status"
	TEST_ASSERT_EQUAL(length(ids), 8, "wrong number of windows sent in one tick")
	TEST_ASSERT_EQUAL(json_encode(names), json_encode(list("0 RecorderTest", "3 asset/mappings", "1 config", "1 data", "1 static")), "the TGUI window is not sent whole")
	SSreplays.record_tick()
	for(var/list/call_data as anything in take_windows())
		ids[call_data["id"]] = TRUE
	TEST_ASSERT_EQUAL(length(ids), 11, "not every window was sent again")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "windows are sent more than once")

	ui.window.sent_assets = list()
	library.tick_answer = 0
	SSreplays.record_tick()
	library.tick_answer = 1
	TEST_ASSERT_NULL(viewer.recorded_browsers, "HTML is kept after the recording ended")
	TEST_ASSERT_NULL(ui.window.recorded_parts, "data of a window is kept after the recording ended")
	TEST_ASSERT_NULL(ui.window.recorded_assets, "the assets of a window are kept after the recording ended")
	close_tgui(ui)

/// Each data is laid over the data before it, so whole and partial data are sent again after a loss, in their order
/datum/unit_test/room_test/replays/windows/partial_update/Run()
	GLOB.clients += viewer
	GLOB.directory[viewer.ckey] = viewer
	var/datum/tgui/ui = open_tgui()
	var/datum/replay_test_window/recorded/host = ui.src_object
	ui.initialized = TRUE
	ui.window.send_message("update", ui.get_payload(with_data = TRUE))
	var/whole = json_encode(host.shown)
	for(var/number in list(2, 3))
		ui.send_update(list("number" = number))
	ui.send_update(list("text" = "partial"))
	library.calls.Cut()

	TEST_ASSERT_EQUAL(json_encode(resent_data()), json_encode(list(whole, "{\"number\":3}", "{\"text\":\"partial\"}")), "the data before or in a partial update is lost")
	ui.window.send_message("update", ui.get_payload(with_data = TRUE))
	TEST_ASSERT_EQUAL(length(take_windows()), 1, "whole data after a partial update is not recorded")
	TEST_ASSERT_EQUAL(json_encode(resent_data()), json_encode(list("{\"number\":3}", "{\"text\":\"partial\"}", whole)), "whole data drops partial data or is not laid over it")
	ui.window.send_message("update", ui.get_payload(with_data = TRUE))
	TEST_ASSERT_EQUAL(length(take_windows()), 0, "whole data that changes nothing is recorded again")

	ui.send_update(list("number" = 4, "text" = "both"))
	ui.send_update(list("number" = 5))
	var/list/texts = resent_data()
	TEST_ASSERT_EQUAL(texts[length(texts)], "{\"number\":5}", "the newest partial data is not laid over the others")
	close_tgui(ui)

/// Lets the log lose its windows and returns the texts of the data that is sent again.
/datum/unit_test/room_test/replays/windows/partial_update/proc/resent_data()
	. = list()
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	for(var/list/call_data as anything in take_windows())
		if(call_data["name"] == "data")
			. += call_data["text"]

/// The map control is recorded at login, before the client has its view data, and at each change of the zoom or its mode
/datum/unit_test/room_test/replays/windows/map_control/Run()
	viewer.view_size = null
	var/datum/view_data/view = allocate(/datum/view_data/replay_test)
	view.chief = viewer
	var/list/expected = list("resetFormat" = 2, "setZoomMode" = 2, "assertFormat" = 0)
	for(var/change, zoom in expected)
		library.calls.Cut()
		// The stand-in isn't a client, so the change of the control itself fails
		try
			call(view, change)()
		catch
		TEST_ASSERT_EQUAL(length(library.calls), 1, "[change] is not recorded once")
		TEST_ASSERT(library.calls[1]["viewer"] == viewer && library.calls[1]["mode"] == "blur", "[change] lost its viewer or mode")
		TEST_ASSERT_EQUAL(library.calls[1]["zoom"], zoom, "[change] has a wrong zoom")
	view.chief = null

/// The log names the kind of sound of each channel that the volume mixer has, but for the general one, at the start and again after lost data
/datum/unit_test/room_test/replays/windows/sound_channels/Run()
	SSreplays.record_present_state()
	var/list/notes = take_notes("sound_channels")
	TEST_ASSERT_EQUAL(length(notes), 1, "wrong number of notes about the channels")
	var/list/tracks = notes[1]["tracks"]
	var/list/known = list(REPLAY_TRACK_VOICES, REPLAY_TRACK_RADIO, REPLAY_TRACK_ANNOUNCEMENTS, REPLAY_TRACK_MUSIC, REPLAY_TRACK_AMBIENCE, REPLAY_TRACK_ITEMS, REPLAY_TRACK_HEARTBEAT)
	for(var/channel in CHANNEL_HIGHEST_AVAILABLE + 1 to CHANNEL_LOBBYMUSIC)
		if(channel != CHANNEL_GENERAL && get_channel_name(channel))
			TEST_ASSERT(tracks["[channel]"] in known, "channel [channel] has no kind of sound")
	TEST_ASSERT_NULL(tracks["[CHANNEL_GENERAL]"], "the general channel has a kind")
	TEST_ASSERT_EQUAL(tracks["[CHANNEL_TTS_LOCAL]"], REPLAY_TRACK_VOICES, "wrong kind of speech")
	TEST_ASSERT_EQUAL(tracks["[CHANNEL_TTS_RADIO]"], REPLAY_TRACK_RADIO, "wrong kind of speech on the radio")
	TEST_ASSERT_EQUAL(tracks["[CHANNEL_VOX]"], REPLAY_TRACK_ANNOUNCEMENTS, "wrong kind of the AI's announcements")
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	TEST_ASSERT_EQUAL(length(take_notes("sound_channels")), 1, "wrong number of notes about the channels after lost data")

/// The log has a player's volume mixer from the start or the login on, again after a change and after lost data, and a library that refuses it stops nothing
/datum/unit_test/room_test/replays/windows/volume_mixer/Run()
	GLOB.clients += viewer
	viewer.prefs.volume_mixer = list("[CHANNEL_TTS_RADIO]" = 20)
	SSreplays.record_present_state()
	check_mixer("at the start", 20)
	viewer.prefs.volume_mixer["[CHANNEL_TTS_RADIO]"] = 70
	SSreplays.record_volume_mixer(viewer)
	check_mixer("after a change", 70)
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	check_mixer("after lost data", 70)
	library.note_error = "recorder test failure"
	SSreplays.record_volume_mixer(viewer)
	library.note_error = null
	viewer.prefs.volume_mixer = null
	SSreplays.record_volume_mixer(viewer)
	SSreplays.record_volume_mixer(null)
	TEST_ASSERT_EQUAL(length(take_notes("volume_mixer")), 0, "a player without a mixer has one in the log")

/// The log has a changed volume mixer also when it is saved together with all other preferences, which some callers do with the player's mob
/datum/unit_test/room_test/replays/windows/volume_mixer/saved/Run()
	var/datum/preferences/saved = allocate(/datum/preferences)
	saved.parent = viewer
	viewer.prefs.volume_mixer = list("[CHANNEL_TTS_RADIO]" = 35)
	saved.save_volume_mixer()
	check_mixer("after its own save", 35)
	saved.volume_mixer_saving = "no timer"
	saved.save_preferences(allocate(/mob/living/carbon/human))
	check_mixer("after a save of everything", 35)
	saved.save_preferences(viewer)
	TEST_ASSERT_EQUAL(length(take_notes("volume_mixer")), 0, "a save without a change of the mixer is in the log")
	saved.parent = null

/// Each player has a list of volumes of their own, and a new one the default ones
/datum/unit_test/volume_mixer_of_each_player/Run()
	var/datum/preferences/changed = allocate(/datum/preferences)
	var/datum/preferences/other = allocate(/datum/preferences)
	var/before = json_encode(GLOB.default_volume_mixer)
	changed.volume_mixer["[CHANNEL_GENERAL]"] = 1
	TEST_ASSERT_EQUAL(json_encode(other.volume_mixer), before, "a player changed the volumes of another one")
	TEST_ASSERT_EQUAL(json_encode(GLOB.default_volume_mixer), before, "a player changed the default volumes")
	TEST_ASSERT_EQUAL(json_encode(other.deserialize_volume_mixer(null)), before, "a player without saved volumes doesn't have the default ones")

/// Fails unless the log was told once, for everyone, that the viewer has the radio at this volume.
/datum/unit_test/room_test/replays/windows/volume_mixer/proc/check_mixer(when, volume)
	var/list/notes = take_notes("volume_mixer")
	TEST_ASSERT_EQUAL(length(notes), 1, "wrong number of volume mixers [when]")
	TEST_ASSERT_EQUAL(notes[1]["ckey"], viewer.ckey, "the volume mixer [when] is not the viewer's")
	TEST_ASSERT_EQUAL(notes[1]["volumes"]["[CHANNEL_TTS_RADIO]"], volume, "wrong volume [when]")

/// View data that waits for its owner
/datum/view_data/replay_test/New()
	return

/// Gives the viewer a stat panel. Its messages wait in the panel's queue until a test makes it ready
/datum/unit_test/room_test/replays/windows/tabs
	abstract_type = /datum/unit_test/room_test/replays/windows/tabs
	/// Rows that `add_rows()` puts into the status tab of a mob
	var/list/extra_rows = list()
	/// How many times the game asked a mob for its rows
	var/times_asked = 0
	/// How many times the stat panels fired before the test
	var/fires_before
	/// The rows of the status tab that everybody had before the test
	var/list/shared_before

/datum/unit_test/room_test/replays/windows/tabs/New()
	..()
	fires_before = SSstatpanels.num_fires
	shared_before = SSstatpanels.global_data
	viewer.stat_tab = STATPANEL_STATUS
	viewer.stat_panel = new /datum/tgui_window(viewer, "recorder-stat")
	viewer.stat_panel.status = TGUI_WINDOW_LOADING

/datum/unit_test/room_test/replays/windows/tabs/Destroy()
	SSstatpanels.num_fires = fires_before
	SSstatpanels.global_data = shared_before
	SSstatpanels.mc_data = null
	SSstatpanels.currentrun = list()
	return ..()

/// Gives the viewer another mob, whose status tab gets the rows of `extra_rows`.
/datum/unit_test/room_test/replays/windows/tabs/proc/play_as(mob_type)
	RETURN_TYPE(/mob)
	var/mob/character = allocate(mob_type)
	RegisterSignal(character, COMSIG_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(add_rows))
	viewer.mob = character
	return character

/// Adds `extra_rows` to the rows of a mob.
/datum/unit_test/room_test/replays/windows/tabs/proc/add_rows(mob/source, list/items)
	SIGNAL_HANDLER
	times_asked++
	items += extra_rows

/// Lets the stat panels fire as the given one of their firings.
/datum/unit_test/room_test/replays/windows/tabs/proc/fire_panels(number)
	SSstatpanels.num_fires = number - 1
	SSstatpanels.fire()

/// Returns whether a call names nobody as the owner of the window. The library takes null for a client that has left.
/datum/unit_test/room_test/replays/windows/tabs/proc/is_of_nobody(list/call_data)
	return isnum(call_data["viewer"]) && call_data["viewer"] == 0

/// Returns the recorded calls about windows, each as "client window what name", and forgets all calls.
/datum/unit_test/room_test/replays/windows/tabs/proc/take_steps()
	. = list()
	for(var/list/call_data as anything in take_windows())
		var/owner = is_of_nobody(call_data) ? "nobody" : (call_data["viewer"] == viewer ? "viewer" : "another")
		. += "[owner] [call_data["id"]] [call_data["what"]] [call_data["name"]]"

/// Checks that the last calls were exactly these, as `take_steps()` names them
/datum/unit_test/room_test/replays/windows/tabs/proc/check_steps(list/expected, reason)
	TEST_ASSERT_EQUAL(json_encode(take_steps()), json_encode(expected), reason)

/// Checks that no call has one of the texts, anywhere
/datum/unit_test/room_test/replays/windows/tabs/proc/check_secrets(list/calls, list/secrets)
	TEST_ASSERT(length(calls), "there are no calls to look at")
	for(var/list/call_data as anything in calls)
		for(var/secret in secrets)
			for(var/field in list("id", "name", "text", "extra"))
				TEST_ASSERT_NOT(findtext(call_data[field], secret), "\"[secret]\" is in the [field] of the window [call_data["id"]]")

/// The recorded MC tab has the rows of the real one in their order, with the state letters apart, and nothing gets an id for it
/datum/unit_test/room_test/replays/windows/tabs/mc
	/// The name of the subsystem that gets another one for the test
	var/name_before

/datum/unit_test/room_test/replays/windows/tabs/mc/Destroy()
	if(name_before)
		SSstatpanels.name = name_before
	return ..()

/datum/unit_test/room_test/replays/windows/tabs/mc/Run()
	name_before = SSstatpanels.name
	SSstatpanels.name = SSreplays.name
	// Other code may have asked some of them for an id already, so they are taken away for the call
	var/list/ids_before = list()
	for(var/datum/thing as anything in Master.subsystems + list(GLOB, Master, Failsafe, config, GLOB.cameranet))
		ids_before[thing] = thing.unique_datum_id
		thing.unique_datum_id = null
	SSreplays.record_mc()
	var/ids_made = 0
	for(var/datum/thing as anything in ids_before)
		ids_made += !isnull(thing.unique_datum_id)
		thing.unique_datum_id = ids_before[thing]
	if(ids_made)
		TEST_FAIL("the recorder asked [ids_made] objects of the MC tab for an id")
	SSstatpanels.generate_mc_data()

	var/list/calls = take_windows()
	TEST_ASSERT_EQUAL(length(calls), 3, "the first MC tab is not a window, its rows and its data")
	TEST_ASSERT(calls[1]["what"] == 0 && calls[1]["name"] == "mc" && isnull(calls[1]["text"]) && isnull(calls[1]["extra"]), "the window is not opened first, by its name alone")
	TEST_ASSERT(calls[2]["what"] == 1 && calls[2]["name"] == "static", "the names of the rows don't come before the data")
	TEST_ASSERT(calls[3]["what"] == 1 && calls[3]["name"] == "data", "the data doesn't come last")
	for(var/list/call_data as anything in calls)
		TEST_ASSERT(is_of_nobody(call_data) && call_data["id"] == "mc", "the MC tab belongs to somebody or has another id")

	var/list/names = json_decode(calls[2]["text"])["rows"]
	var/list/rows = json_decode(calls[3]["text"])
	var/list/expected_names = list()
	var/list/ids = list()
	for(var/list/shown as anything in SSstatpanels.mc_data)
		var/name = shown[1]
		if(!name)
			continue
		var/expected = "[shown[2]]"
		if(findtext(name, "\[") == 1)
			expected = json_encode(list(copytext(name, 2, 3), expected))
			name = copytext(name, 4)
		if(name in expected_names)
			name += " "
		expected_names += name
		var/value = rows[name]
		if(name != "Server Time:") // The second can end between the two lists
			TEST_ASSERT_EQUAL(islist(value) ? json_encode(value) : value, expected, "the row \"[name]\" has another text than the MC tab")
		if(length(shown) > 2)
			ids += shown[3]
	TEST_ASSERT_EQUAL(json_encode(names), json_encode(expected_names), "the rows are not those of the MC tab in their order")
	TEST_ASSERT_EQUAL(length(rows), length(names), "the data has other rows than the list of names")
	TEST_ASSERT("[SSreplays.name] " in names, "a second row with the same name got none of its own")
	check_secrets(calls, ids)

	SSreplays.record_mc()
	check_steps(list("nobody mc 1 data"), "the names of the rows are sent again although they are the same")
	SSstatpanels.name = name_before
	SSreplays.record_mc()
	check_steps(list("nobody mc 1 static", "nobody mc 1 data"), "new names of rows are not sent before their data")

/// The status tab reaches the library as the player sees it, but for empty rows, and the player gets what they always got
/datum/unit_test/room_test/replays/windows/tabs/status/Run()
	viewer.holder = allocate(/datum/replay_test_holder)
	var/obj/item/wrench/wrench = allocate(/obj/item/wrench)
	extra_rows = list(
		list("Number", 1234567),
		list("Fraction", 1.5),
		list("Nothing", null),
		list("Only a name"),
		null,
		list("", ""),
		list("Thing", wrench),
		list("Twice", "first"),
		list("Twice", "second"),
		list("Twice", "third"),
		list("Heading", ""),
	)
	var/mob/living/carbon/human/character = play_as(/mob/living/carbon/human)
	allocate(/obj/item/gps, character)
	SSstatpanels.global_data = list(list("Shared", "text"), null, list("Shared too", "text"))
	SSstatpanels.set_status_tab(viewer)
	TEST_ASSERT_EQUAL(times_asked, 1, "the mob was not asked for its rows once")
	var/list/items = character.get_status_tab_items()
	var/message = TGUI_CREATE_MESSAGE("update_stat", list("global_data" = SSstatpanels.global_data, "mob_specific_data" = items))
	TEST_ASSERT(length(viewer.stat_panel.message_queue) == 1 && viewer.stat_panel.message_queue[1] == message, "the player got another status tab because of the recorder")

	var/list/calls = take_windows()
	TEST_ASSERT_EQUAL(length(calls), 3, "the first status tab is not a window, its rows and its data")
	TEST_ASSERT(calls[1]["what"] == 0 && calls[1]["name"] == "status" && isnull(calls[1]["text"]) && isnull(calls[1]["extra"]), "the window is not opened first, by its name alone")
	for(var/list/call_data as anything in calls)
		TEST_ASSERT(call_data["viewer"] == viewer && call_data["id"] == "status", "the player's rows belong to somebody else or have another id")
	var/list/names = json_decode(calls[2]["text"])["rows"]
	var/list/rows = json_decode(calls[3]["text"])
	TEST_ASSERT_EQUAL(json_encode(names), json_encode(list("Number", "Fraction", "Nothing", "Only a name", "Thing", "Twice", "Twice ", "Twice  ", "Heading", "Намерение:", "Режим передвижения:", "GPS:")), "wrong rows")
	TEST_ASSERT_EQUAL(length(rows), length(names), "the data has other rows than the list of names")
	var/turf/place = get_turf(character)
	var/list/expected = list("Number" = "1234567", "Fraction" = "1.5", "Nothing" = "", "Only a name" = "", "Thing" = "[wrench]", "Twice" = "first", "Twice " = "second", "Twice  " = "third", "Heading" = "", "Намерение:" = "[character.a_intent]", "GPS:" = "[COORD(place)]")
	for(var/name, text in expected)
		TEST_ASSERT_EQUAL(rows[name], text, "wrong value of the row \"[name]\"")
	check_secrets(calls, list(viewer.holder.href_token, viewer.address, viewer.computer_id))

	SSstatpanels.set_status_tab(viewer)
	check_steps(list("viewer status 1 data"), "the names of the rows are sent again although they are the same")
	extra_rows.Cut(1, 2)
	SSstatpanels.set_status_tab(viewer)
	check_steps(list("viewer status 1 static", "viewer status 1 data"), "the names are not sent before the data after a row went")

	SSreplays.record_status(viewer, list())
	calls = take_windows()
	TEST_ASSERT_EQUAL(calls[length(calls)]["text"], "{}", "a tab without rows is not an empty object")
	SSreplays.record_status(viewer, null)
	calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["text"] == "{}", "a mob that returns no list is not recorded as one without rows")

/// The recorder says once that the rows of a player are old: when the player looks at another tab and in the lobby, whose tab is never recorded
/datum/unit_test/room_test/replays/windows/tabs/hidden/Run()
	var/list/whole = list("viewer status 0 status", "viewer status 1 static", "viewer status 1 data")
	SSstatpanels.global_data = list(list("Shared", "text"))
	viewer.stat_panel.status = TGUI_WINDOW_READY
	viewer.stat_tab = "MC"
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(list(), "a status tab that nobody saw is hidden")
	viewer.stat_tab = STATPANEL_STATUS
	play_as(/mob/living/carbon/human)
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(whole, "the tab is not recorded when the player opens it")
	viewer.stat_tab = "MC"
	SSstatpanels.immediate_send_stat_data(viewer)
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(list("viewer status 5 "), "the tab is not hidden once when the player leaves it")
	viewer.stat_tab = STATPANEL_STATUS
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(whole, "a tab the player came back to is not whole, so the library can leave it hidden")

	var/key = "RecorderLobbyKey"
	extra_rows = list(list(key, "(Готов)"))
	play_as(/mob/new_player)
	SSstatpanels.immediate_send_stat_data(viewer)
	SSstatpanels.immediate_send_stat_data(viewer)
	var/list/calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 5, "the rows of the character before are not hidden once in the lobby")
	check_secrets(calls, list(key))
	extra_rows = list()
	play_as(/mob/living/carbon/human)
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(whole, "the tab of a new character is not whole")

/// The list of ranks has the job, its department, the role and the staff rank of who is connected, belongs to nobody, and is sent only when it changes
/datum/unit_test/room_test/replays/windows/tabs/ranks/Run()
	var/list/before = GLOB.clients.Copy()
	GLOB.clients.Cut()
	SSreplays.record_ranks()
	var/list/calls = take_windows()
	GLOB.clients += before
	TEST_ASSERT(length(calls) == 2 && calls[2]["text"] == "{}", "a list without players is not an empty object")

	GLOB.clients += viewer
	viewer.mob = null
	SSreplays.record_ranks()
	check_ranks(list("", "", "", ""), "a player without a mob")
	var/mob/living/carbon/human/character = play_as(/mob/living/carbon/human)
	SSreplays.record_ranks()
	check_steps(list(), "the list is sent again although nothing changed")
	character.mind = allocate(/datum/mind, viewer.ckey)
	character.mind.assigned_role = JOB_TITLE_CHEMIST
	SSreplays.record_ranks()
	check_ranks(list(JOB_TITLE_CHEMIST, "medical", "", ""), "a job")
	character.mind.special_role = SPECIAL_ROLE_TRAITOR
	SSreplays.record_ranks()
	check_ranks(list(JOB_TITLE_CHEMIST, "medical", SPECIAL_ROLE_TRAITOR, ""), "an antagonist")
	viewer.holder = allocate(/datum/replay_test_holder)
	SSreplays.record_ranks()
	check_ranks(list(JOB_TITLE_CHEMIST, "medical", SPECIAL_ROLE_TRAITOR, viewer.holder.rank), "a player of the staff")
	var/list/departments = list(
		JOB_TITLE_CAPTAIN = "command",
		JOB_TITLE_HOP = "command",
		JOB_TITLE_REPRESENTATIVE = "command",
		JOB_TITLE_BLUESHIELD = "command",
		JOB_TITLE_HOS = "security",
		JOB_TITLE_CMO = "medical",
		JOB_TITLE_RD = "science",
		JOB_TITLE_CHIEF_ENGINEER = "engineering",
		JOB_TITLE_QUARTERMASTER = "supply",
		JOB_TITLE_CLOWN = "service",
		JOB_TITLE_CIVILIAN = "civilian",
		JOB_TITLE_AI = "silicon",
		JOB_TITLE_GENETICIST = "medical",
		JOB_TITLE_MINING_MEDIC = "medical",
		JOB_TITLE_MAGISTRATE = "security",
		"No such job" = "",
	)
	for(var/job, department in departments)
		character.mind.assigned_role = job
		SSreplays.record_ranks()
		check_ranks(list(job, department, SPECIAL_ROLE_TRAITOR, viewer.holder.rank), "the job [job]")
	character.mind.assigned_role = 999
	SSreplays.record_ranks()
	check_ranks(list("999", "", SPECIAL_ROLE_TRAITOR, viewer.holder.rank), "a job that is a number")

/datum/unit_test/room_test/replays/windows/tabs/ranks/Destroy()
	viewer.mob?.mind = null
	GLOB.clients -= viewer
	return ..()

/// Checks that the last call was the whole list, for nobody, with these ranks of the viewer
/datum/unit_test/room_test/replays/windows/tabs/ranks/proc/check_ranks(list/expected, who)
	var/list/calls = take_windows()
	TEST_ASSERT(length(calls) == 1 && calls[1]["what"] == 1 && calls[1]["name"] == "data", "[who] is not one new list")
	TEST_ASSERT(is_of_nobody(calls[1]) && calls[1]["id"] == "ranks", "the list with [who] belongs to somebody or has another id")
	var/list/ranks = json_decode(calls[1]["text"])
	TEST_ASSERT_EQUAL(json_encode(ranks[viewer.ckey]), json_encode(expected), "[who] has wrong ranks")

/// Each window comes at its own firings, whoever looks, is sent whole again after the log lost it, and nothing is kept after the end
/datum/unit_test/room_test/replays/windows/tabs/firing/Run()
	GLOB.clients += viewer
	GLOB.directory[viewer.ckey] = viewer
	play_as(/mob/living/carbon/human)
	viewer.stat_panel.status = TGUI_WINDOW_READY
	viewer.stat_tab = "other"
	var/both = SSstatpanels.recorded_mc_wait * SSstatpanels.status_wait
	var/list/whole = list(
		"nobody mc 0 mc",
		"nobody mc 1 static",
		"nobody mc 1 data",
		"nobody status 0 status",
		"nobody status 1 static",
		"nobody status 1 data",
		"nobody ranks 0 ranks",
		"nobody ranks 1 data",
	)
	var/list/own = list("viewer status 0 status", "viewer status 1 static", "viewer status 1 data")

	SSreplays.recording = FALSE
	fire_panels(both)
	SSstatpanels.set_status_tab(viewer)
	SSstatpanels.immediate_send_stat_data(viewer)
	check_steps(list(), "a tab reached the library while nothing is recorded")
	check_forgotten("before the start")
	SSreplays.recording = TRUE
	SSreplays.paused = TRUE
	fire_panels(both)
	SSstatpanels.set_status_tab(viewer)
	SSreplays.paused = FALSE
	check_steps(list(), "the tabs are built in a pause")

	fire_panels(both + 1)
	check_steps(list(), "a tab is recorded at each firing")
	fire_panels(both)
	check_steps(whole, "the shared tabs are not recorded when nobody looks")
	viewer.stat_tab = STATPANEL_STATUS
	fire_panels(both)
	check_steps(list("nobody mc 1 data", "nobody status 1 data") + own, "the player's own rows are not recorded beside the shared ones")
	fire_panels(SSstatpanels.recorded_mc_wait)
	check_steps(list("nobody mc 1 data"), "the MC tab doesn't have its own firings")
	fire_panels(SSstatpanels.mc_wait)
	check_steps(list(), "the MC tab is recorded as often as it is shown")
	fire_panels(SSstatpanels.status_wait)
	check_steps(list("nobody status 1 data", "viewer status 1 data"), "the status tabs don't have their own firings")

	fire_panels(both)
	for(var/list/call_data as anything in take_windows())
		if(call_data["id"] == "status" && is_of_nobody(call_data))
			var/list/rows = json_decode(call_data["text"])
			for(var/list/item as anything in SSstatpanels.global_data)
				if(item)
					TEST_ASSERT_EQUAL(rows[item[1]], item[2], "the shared row \"[item[1]]\" has another text than the tab")

	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	check_steps(list("viewer status 5 "), "the old rows of the player can stay in a log that had no room for another message")
	fire_panels(both)
	check_steps(whole + own, "the tabs are not whole after the log lost them")

	library.tick_answer = 0
	SSreplays.record_tick()
	library.tick_answer = 1
	check_forgotten("after the end")

/// Checks that the recorder keeps nothing of any tab
/datum/unit_test/room_test/replays/windows/tabs/firing/proc/check_forgotten(when)
	TEST_ASSERT_NULL(SSreplays.recorded_mc_rows, "the names of the rows of the MC tab are kept [when]")
	TEST_ASSERT_NULL(SSreplays.recorded_shared_status_rows, "the names of the shared rows are kept [when]")
	TEST_ASSERT_NULL(SSreplays.recorded_ranks, "the list of ranks is kept [when]")
	TEST_ASSERT_NULL(viewer.recorded_status_rows, "the names of the player's rows are kept [when]")

/// flick() reaches the library with its target and what it shows
/datum/unit_test/room_test/replays/flicks/Run()
	var/obj/item/target = allocate(/obj/item/wrench)
	var/icon/shown = icon('icons/effects/effects.dmi', "nothing")
	flick("state", target)
	flick(shown, target)
	flick(null, target)
	TEST_ASSERT_EQUAL(length(library.calls), 2, "wrong number of flicks")
	TEST_ASSERT(library.calls[1]["target"] == target && library.calls[1]["value"] == "state", "the flick of a state lost its target or state")
	TEST_ASSERT(library.calls[2]["value"] == shown, "the flick of an icon lost the icon")

/// The default screen is what a player without special sight has: planes, relays and the light's backdrops, and no mob stays behind
/datum/unit_test/room_test/replays/default_screen/Run()
	var/mob_count = length(GLOB.mob_list)
	SSreplays.on_plane_offset_increase(SSmapping, -1, 0)
	TEST_ASSERT_EQUAL(length(GLOB.mob_list), mob_count, "a mob was left behind")
	TEST_ASSERT_EQUAL(length(library.calls), 1, "wrong number of default screens")
	TEST_ASSERT_EQUAL(library.calls[1]["depth"], 0, "wrong depth")
	var/list/objects = library.calls[1]["atoms"]
	var/list/planes = list()
	var/backdrops = 0
	var/relays = 0
	for(var/atom/movable/object as anything in objects)
		TEST_ASSERT(!QDELETED(object), "[object?.type] is deleted")
		if(istype(object, /atom/movable/screen/plane_master))
			planes[object.type] = TRUE
		else if(istype(object, /atom/movable/screen/fullscreen/lighting_backdrop))
			backdrops++
		else if(istype(object, /atom/movable/render_plane_relay))
			relays++
	TEST_ASSERT_EQUAL(backdrops, 2, "wrong number of backdrops of the light")
	TEST_ASSERT(relays > length(planes) / 2, "the relays are missing")
	for(var/shown in list(/atom/movable/screen/plane_master/rendering_plate/master, /atom/movable/screen/plane_master/rendering_plate/lighting, /atom/movable/screen/plane_master/game, /atom/movable/screen/plane_master/weather, /atom/movable/screen/plane_master/displacement))
		TEST_ASSERT(planes[shown], "[shown] is missing")
	for(var/hidden in list(/atom/movable/screen/plane_master/rendering_plate/masked_game_plate, /atom/movable/screen/plane_master/pipecrawl))
		TEST_ASSERT_NOT(planes[hidden], "[hidden] is shown")
	SSreplays.on_plane_offset_increase(SSmapping, -1, 0)
	TEST_ASSERT_EQUAL(length(library.calls), 1, "a depth is named twice")

/// The note about the map control has its style and each font of the game once
/datum/unit_test/room_test/replays/skin_note/Run()
	var/list/note = SSreplays.get_skin_note(file2text('interface/skin.dmf'))
	TEST_ASSERT_EQUAL(note["kind"], "skin", "wrong kind")
	TEST_ASSERT(findtext(note["style"], ".maptext {") && findtext(note["style"], ".command_headset { font-weight: bold;}"), "the style is not whole")
	TEST_ASSERT_EQUAL(note["font-family"], "Grand9K Pixel", "wrong font")
	TEST_ASSERT_EQUAL(note["font-size"], "6", "wrong font size")
	var/list/names = list()
	for(var/list/font as anything in note["fonts"])
		names += font["name"]
		TEST_ASSERT(findtext(font["file"], ".ttf"), "[font["name"]] has no file")
	TEST_ASSERT_EQUAL(json_encode(sort_list(names)), json_encode(list("Grand9K Pixel", "Pixellari", "Spess Font", "TinyUnicode", "VCR OSD Mono")), "wrong fonts")

	note = SSreplays.get_skin_note({"
	elem "other"
		style = "other"
	elem "map"
		type = MAP
		font-family = "Pixellari"
		style = ".a { content: \\"x\\";\\tcolor: red }"
	elem "last"
		font-size = 9
"})
	TEST_ASSERT_EQUAL(note["style"], ".a { content: \"x\";\tcolor: red }", "the style isn't the map control's, unescaped")
	TEST_ASSERT_NULL(note["font-size"], "the note has a value of another control")
