#define HIDING_TEST_KEY "False_Key"
#define HIDING_TEST_CKEY "falsekey"

/// Gives the viewer rights with which they can hide
/datum/unit_test/room_test/replays/windows/hiding
	abstract_type = /datum/unit_test/room_test/replays/windows/hiding
	/// Another player, who doesn't hide
	var/obj/effect/abstract/replay_test_viewer/other

/datum/unit_test/room_test/replays/windows/hiding/New()
	..()
	viewer.holder = allocate(/datum/replay_test_holder)
	viewer.prefs.volume_mixer = list("[CHANNEL_TTS_RADIO]" = 77)
	GLOB.clients += viewer
	GLOB.directory[viewer.ckey] = viewer

/datum/unit_test/room_test/replays/windows/hiding/Destroy()
	GLOB.admin_datums -= viewer.ckey
	if(other)
		GLOB.clients -= other
		GLOB.directory -= other.ckey
		other.client = null
		other.holder = null
		other.mob = null
		other = null
	return ..()

/// Connects another player
/datum/unit_test/room_test/replays/windows/hiding/proc/connect_other(ckey, key)
	other = allocate(/obj/effect/abstract/replay_test_viewer)
	other.client = other
	other.ckey = ckey
	other.key = key
	GLOB.clients += other
	GLOB.directory[ckey] = other

/// Sets the modes of the viewer as the verbs do, and tells the recorder
/datum/unit_test/room_test/replays/windows/hiding/proc/hide_as(key, big_brother = FALSE)
	viewer.holder.fakekey = key
	viewer.holder.big_brother = big_brother
	SSreplays.on_rights_changed(viewer)

/// Returns the calls about who hides since the last time, each as a text, and forgets all calls
/datum/unit_test/room_test/replays/windows/hiding/proc/take_hiding()
	. = list()
	for(var/list/call_data as anything in library.calls)
		switch(call_data[1])
			if("hide_client")
				. += "[call_data["client"] == viewer ? "viewer" : "other"] as [isnull(call_data["key"]) ? "nobody" : call_data["key"]]/[isnull(call_data["ckey"]) ? "nobody" : call_data["ckey"]]"
			if("show_client")
				. += "[call_data["client"] == viewer ? "viewer" : "other"] shown"
			if("hide")
				. += "hide [call_data["target"]:type]"
	library.calls.Cut()

/datum/unit_test/room_test/replays/windows/hiding/proc/check_hiding(list/expected, when)
	TEST_ASSERT_EQUAL(json_encode(take_hiding()), json_encode(expected), "wrong calls [when]")

/// Returns the JSON of the notes with this mark, and takes them out of the calls
/datum/unit_test/room_test/replays/windows/hiding/proc/take_marked(mark)
	. = list()
	for(var/list/call_data as anything in library.calls.Copy())
		if(call_data[1] == "note" && call_data["staff"] == mark)
			. += call_data["json"]
			library.calls -= list(call_data)

/// Returns the last data of a window of nobody, decoded, or null if none came or it was closed
/datum/unit_test/room_test/replays/windows/hiding/proc/last_data(window_id)
	for(var/list/call_data as anything in library.calls)
		if(call_data[1] != "window" || call_data["id"] != window_id)
			continue
		switch(call_data["what"])
			if(REPLAY_WINDOW_DATA)
				. = json_decode(call_data["text"])
			if(REPLAY_WINDOW_CLOSED)
				. = null

/// Each change of the modes and of the rights is told at once, and nothing when nothing changed
/datum/unit_test/room_test/replays/windows/hiding/changes/Run()
	SSreplays.on_rights_changed(viewer)
	check_hiding(list(), "for a player who doesn't hide")
	hide_as(HIDING_TEST_KEY)
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "when Stealth Mode begins")
	SSreplays.on_rights_changed(viewer)
	check_hiding(list(), "when nothing changed in Stealth Mode")
	hide_as("Second")
	check_hiding(list("viewer as Second/second"), "when the false key changes")
	hide_as("Second", TRUE)
	check_hiding(list("viewer as nobody/nobody"), "when Big Brother Mode follows Stealth Mode")
	hide_as("Third", TRUE)
	check_hiding(list(), "when the false key changes in Big Brother Mode")
	hide_as("Third")
	check_hiding(list("viewer as Third/third"), "when Stealth Mode follows Big Brother Mode")
	hide_as(null)
	check_hiding(list("viewer shown"), "when Stealth Mode ends")
	hide_as("Third", TRUE)
	hide_as(null)
	check_hiding(list("viewer as nobody/nobody", "viewer shown"), "when Big Brother Mode begins and ends")
	hide_as("___")
	check_hiding(list("viewer as nobody/nobody"), "for a false key without a ckey")
	hide_as("Third")
	library.calls.Cut()
	hide_as(uppertext(viewer.key))
	check_hiding(list("viewer as nobody/nobody"), "for their own key as the false one")

	var/datum/replay_test_holder/rights = viewer.holder
	hide_as("Third")
	library.calls.Cut()
	viewer.holder = null
	SSreplays.on_rights_changed(viewer)
	check_hiding(list("viewer shown"), "when the rights are taken")
	viewer.holder = rights
	SSreplays.on_rights_changed(viewer)
	check_hiding(list("viewer as Third/third"), "when the rights come back")
	SSreplays.on_rights_changed(null)
	check_hiding(list(), "for somebody who has left")

/// The verbs end a mode with these calls, and their lines in the game's log go where the game shows them
/datum/unit_test/room_test/replays/windows/hiding/verbs
	/// The admin datum of the viewer: the verb for Stealth Mode takes no stand-in
	var/datum/admins/rights

/datum/unit_test/room_test/replays/windows/hiding/verbs/Destroy()
	viewer.holder = null
	GLOB.admin_datums -= viewer.ckey
	rights = null
	return ..()

/datum/unit_test/room_test/replays/windows/hiding/verbs/Run()
	rights = new("Recorder Test Rank", R_ADMIN | R_PERMISSIONS, viewer.ckey)
	viewer.holder = rights
	var/datum/admin_verb/stealth_mode/stealth_mode = allocate(/datum/admin_verb/stealth_mode)
	var/datum/admin_verb/big_brother/big_brother = allocate(/datum/admin_verb/big_brother)

	rights.fakekey = HIDING_TEST_KEY
	SSreplays.on_rights_changed(viewer)
	library.calls.Cut()
	library.lines.Cut()
	stealth_mode.__avd_do_verb(viewer, list())
	TEST_ASSERT_EQUAL(length(library.lines), 1, "the end of Stealth Mode is not one line of the log")
	check_hiding(list("viewer shown"), "of the verb that ends Stealth Mode")

	for(var/datum/admin_verb/mode as anything in list(big_brother, stealth_mode))
		rights.fakekey = HIDING_TEST_KEY
		rights.big_brother = TRUE
		SSreplays.on_rights_changed(viewer)
		library.calls.Cut()
		library.lines.Cut()
		var/mob/previous_usr = usr
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.ckey = viewer.ckey
		usr = body
		mode.__avd_do_verb(viewer, list())
		usr = previous_usr
		body.ckey = null
		TEST_ASSERT_EQUAL(length(library.lines), 0, "the end of Big Brother Mode by [mode.type] is a line for all staff")
		var/list/notes = take_marked(REPLAY_NOTE_HEADS)
		TEST_ASSERT_EQUAL(length(notes), 2, "wrong number of notes at the end of Big Brother Mode by [mode.type]")
		TEST_ASSERT_EQUAL(json_decode(notes[1])["kind"], "big_brother_log", "the line of [mode.type] is not the first note")
		TEST_ASSERT_EQUAL(json_decode(notes[2])["event"], "ended", "no note about the end by [mode.type]")
		check_hiding(list("viewer shown"), "of [mode.type] that ends Big Brother Mode")

/// When all rights are loaded anew, nobody hides any more, and the recording has everybody back at once
/datum/unit_test/room_test/replays/windows/hiding/reload
	/// The admins before the test
	var/list/admins_before
	/// Whether the legacy system was on before the test
	var/was_legacy

/datum/unit_test/room_test/replays/windows/hiding/reload/Destroy()
	if(!isnull(was_legacy))
		CONFIG_SET(flag/admin_legacy_system, was_legacy)
	return ..()

/datum/unit_test/room_test/replays/windows/hiding/reload/Run()
	was_legacy = CONFIG_GET(flag/admin_legacy_system)
	CONFIG_SET(flag/admin_legacy_system, TRUE)
	hide_as(HIDING_TEST_KEY)
	SSreplays.record_tick()
	library.calls.Cut()
	viewer.holder = null
	load_admins()
	TEST_ASSERT(SSreplays.ranks_changed, "the ranks don't wait for the next tick after a reload")
	check_hiding(list("viewer shown"), "after all rights are loaded anew")

/// Somebody who connects while their rights say that they hide is told at once, with nothing told again: the log never had them
/datum/unit_test/room_test/replays/windows/hiding/reconnect/Run()
	hide_as(HIDING_TEST_KEY)
	viewer.recorded_key = null // A new client
	SSreplays.windows_to_resend = null
	library.calls.Cut()
	SSreplays.update_hiding(viewer, tells_again = FALSE)
	TEST_ASSERT_EQUAL(length(library.calls), 1, "a login has more than the call that hides")
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "at a login")
	TEST_ASSERT_NOT(viewer.recorded_browsers || SSreplays.windows_to_resend, "a login lists windows to send again")

/// Starts the recorder with the test's library
/datum/unit_test/room_test/replays/windows/hiding/start
	abstract_type = /datum/unit_test/room_test/replays/windows/hiding/start
	/// The `start_attempted` of the game's recorder
	var/was_attempted

/datum/unit_test/room_test/replays/windows/hiding/start/Destroy()
	SSreplays.Shutdown()
	SSreplays.start_attempted = was_attempted
	SSreplays.found_library = null
	return ..()

/datum/unit_test/room_test/replays/windows/hiding/start/proc/start()
	was_attempted = SSreplays.start_attempted
	SSreplays.recording = FALSE
	SSreplays.library = null
	SSreplays.found_library = library
	SSreplays.start_attempted = FALSE
	library.calls.Cut()
	SSreplays.start_recording(is_asked = TRUE)

/// Returns the calls until the library started, and takes them out of its calls
/datum/unit_test/room_test/replays/windows/hiding/start/proc/take_before_start()
	. = list()
	while(length(library.calls))
		var/list/call_data = popleft(library.calls)
		if(call_data[1] == "start")
			return
		. += list(call_data)
	TEST_FAIL("the library was not started")

/// Gives the viewer a mob in the lobby that is named as the engine does it
/datum/unit_test/room_test/replays/windows/hiding/start/proc/enter_lobby()
	var/mob/new_player/lobby = allocate(/mob/new_player)
	lobby.name = viewer.key
	viewer.mob = lobby
	return lobby

/// The picture that a start takes has nobody under a name that hides: the library knows of everybody by then, and of each ghost that the mode left invisible
/datum/unit_test/room_test/replays/windows/hiding/start/told/Run()
	connect_other("recorderother", "RecorderOther")
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, allocate(/mob/living/carbon/human))
	ghost.invisibility = INVISIBILITY_BIG_BROTHER
	viewer.holder.fakekey = HIDING_TEST_KEY
	viewer.holder.big_brother = TRUE
	start()
	TEST_ASSERT(SSreplays.recording && SSreplays.library == library, "the recorder didn't start")
	var/list/before = take_before_start()
	var/list/after = library.calls
	library.calls = before
	TEST_ASSERT_EQUAL(length(before), 2, "the library got more than who hides before it had a log")
	check_hiding(list("viewer as nobody/nobody", "hide [/mob/dead/observer]"), "before the start")
	library.calls = after
	var/list/heads = take_marked(REPLAY_NOTE_HEADS)
	TEST_ASSERT_EQUAL(length(heads), 1, "the log doesn't say who is in Big Brother Mode at the start")
	TEST_ASSERT(findtext(heads[1], "\"began\""), "a wrong note about Big Brother Mode at the start: [heads[1]]")
	var/list/notes = take_marked(REPLAY_NOTE_PUBLIC)
	TEST_ASSERT("{\"kind\":\"hiding\",\"told\":true}" in notes, "the log doesn't say that it is told who hides")
	for(var/note in notes)
		TEST_ASSERT_NOT(findtext(note, viewer.ckey), "a note at the start has the real ckey: [note]")
	check_hiding(list(), "after the start")

/// Whom the library could not hide before the start is in the log as such, once it has one
/datum/unit_test/room_test/replays/windows/hiding/start/refused/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	library.hide_client_answer = null
	start()
	for(var/list/call_data as anything in take_before_start())
		TEST_ASSERT_NOTEQUAL(call_data[1], "note", "the library got a note before it had a log")
	TEST_ASSERT("{\"kind\":\"hiding\",\"told\":false}" in take_marked(REPLAY_NOTE_PUBLIC), "the log doesn't say that somebody could not be hidden at the start")

/// After a start that failed nothing is left of it
/datum/unit_test/room_test/replays/windows/hiding/start/failed/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	library.start_answer = "recorder test failure"
	var/mob/new_player/lobby = enter_lobby()
	start()
	var/name_after = lobby.name
	viewer.mob = null
	TEST_ASSERT_EQUAL(name_after, viewer.key, "a failed start keeps the false key as the name of a mob in the lobby")
	TEST_ASSERT_NOT(SSreplays.recording || SSreplays.library, "the recorder kept a library that didn't start")
	TEST_ASSERT_NULL(viewer.recorded_key, "a failed start keeps what the library knew of who hides")

/// A library that has no log yet gets only who hides. The names of mobs in the lobby change with that, and a stop puts them back
/datum/unit_test/room_test/replays/windows/hiding/start/lobby/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	var/mob/new_player/lobby = enter_lobby()
	start()
	var/list/names = list()
	for(var/list/call_data as anything in take_before_start())
		names += call_data[1]
	var/name_during = lobby.name
	library.watched = lobby
	SSreplays.stop_by_admin()
	var/name_after = lobby.name
	viewer.mob = null
	TEST_ASSERT_EQUAL(json_encode(names), json_encode(list("hide_client")), "wrong calls before the library has a log")
	TEST_ASSERT_EQUAL(name_during, HIDING_TEST_KEY, "the mob in the lobby has a wrong name while recording")
	TEST_ASSERT_EQUAL(library.name_at_stop, HIDING_TEST_KEY, "the mob in the lobby has a wrong name in the last tick of the log")
	TEST_ASSERT_EQUAL(name_after, viewer.key, "a stop keeps the false key as the name of a mob in the lobby")

/// Who goes from Stealth Mode to Big Brother Mode in the lobby has their own name after it
/datum/unit_test/room_test/replays/windows/hiding/start/lobby_left/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	var/mob/new_player/lobby = enter_lobby()
	start()
	hide_as(HIDING_TEST_KEY, TRUE)
	SSreplays.stop_by_admin()
	var/name_after = lobby.name
	viewer.mob = null
	TEST_ASSERT_EQUAL(name_after, viewer.key, "the false key stays as the name of a mob in the lobby")

/// A mob that the library still has in the log keeps the false key as its name
/datum/unit_test/room_test/replays/windows/hiding/start/lobby_refused/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	var/mob/new_player/lobby = enter_lobby()
	start()
	library.hide_answer = 0
	hide_as(HIDING_TEST_KEY, TRUE)
	var/name_during = lobby.name
	viewer.mob = null
	TEST_ASSERT_EQUAL(name_during, HIDING_TEST_KEY, "a mob that could not be hidden got the real key as its name")

/// A library that takes nothing of how the map looks still gets everybody who hides, and a stop forgets them
/datum/unit_test/room_test/replays/windows/hiding/start/broken/Run()
	viewer.holder.fakekey = HIDING_TEST_KEY
	library.note_error = "recorder test failure"
	start()
	library.note_error = null
	TEST_ASSERT(SSreplays.recording, "a refused note kept the recorder from starting")
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "at a start whose first note is refused")
	viewer.recorded_key_refused = TRUE
	SSreplays.stop_by_admin()
	TEST_ASSERT(isnull(viewer.recorded_key) && !viewer.recorded_key_refused, "a stop keeps what the library knew of who hides")

/// A recorder that takes the place of another one knows what the log has of who hides
/datum/unit_test/room_test/replays/windows/hiding/recovered
	/// The recorder of the game
	var/datum/controller/subsystem/replays/present
	/// The one that takes over
	var/datum/controller/subsystem/replays/next

/datum/unit_test/room_test/replays/windows/hiding/recovered/Destroy()
	SSreplays = present
	present = null
	next?.library = null
	QDEL_NULL(next)
	return ..()

/datum/unit_test/room_test/replays/windows/hiding/recovered/Run()
	present = SSreplays
	hide_as(HIDING_TEST_KEY, TRUE)
	library.hide_client_answer = null
	hide_as(HIDING_TEST_KEY)
	SSreplays.record_ranks()
	SSreplays.library = null // With one it would listen to the game
	SSreplays = null // A new one takes over at once otherwise, and deletes the present one
	next = new
	SSreplays = present
	next.Recover()
	SSreplays.library = library
	for(var/name in list("can_hide", "hiding_failed", "hiding_failure_noted", "recorded_hidden"))
		TEST_ASSERT(present.vars[name], "the test has no [name]")
		TEST_ASSERT_EQUAL(next.vars[name], present.vars[name], "the next recorder doesn't know [name]")
	TEST_ASSERT_EQUAL(next.noted_big_brothers, present.noted_big_brothers, "the next recorder doesn't know of whom the log says that they are in Big Brother Mode")

/// In the tick in which Big Brother Mode begins the ghost leaves the log, and a mob in the lobby doesn't tell who it is
/datum/unit_test/room_test/replays/windows/hiding/mobs/Run()
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, allocate(/mob/living/carbon/human))
	viewer.mob = ghost
	hide_as(HIDING_TEST_KEY, TRUE)
	check_hiding(list("viewer as nobody/nobody"), "for a ghost that others still see")
	hide_as(null)
	library.calls.Cut()
	ghost.invisibility = INVISIBILITY_BIG_BROTHER
	hide_as(HIDING_TEST_KEY, TRUE)
	check_hiding(list("viewer as nobody/nobody", "hide [/mob/dead/observer]"), "for a ghost")
	hide_as(null)
	TEST_ASSERT_EQUAL(ghost.invisibility, INVISIBILITY_BIG_BROTHER, "the recorder changed the game's invisibility")
	library.calls.Cut()

	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	viewer.mob = body
	hide_as(HIDING_TEST_KEY, TRUE)
	check_hiding(list("viewer as nobody/nobody"), "for a living body")
	hide_as(null)
	library.calls.Cut()

	var/mob/new_player/lobby = allocate(/mob/new_player)
	lobby.name = viewer.key
	viewer.mob = lobby
	hide_as(HIDING_TEST_KEY)
	TEST_ASSERT_EQUAL(lobby.name, HIDING_TEST_KEY, "a mob in the lobby has the real key as its name in Stealth Mode")
	hide_as("Second")
	TEST_ASSERT_EQUAL(lobby.name, "Second", "a mob in the lobby keeps an old false key")
	hide_as(null)
	TEST_ASSERT_EQUAL(lobby.name, viewer.key, "a mob in the lobby doesn't get its name back")
	lobby.name = "Another name"
	SSreplays.cover_mob(viewer)
	TEST_ASSERT_EQUAL(lobby.name, "Another name", "the recorder changed a name that is not the key")
	library.calls.Cut()
	hide_as(HIDING_TEST_KEY, TRUE)
	check_hiding(list("viewer as nobody/nobody", "hide [/mob/new_player]"), "for a mob in the lobby")
	TEST_ASSERT_EQUAL(lobby.name, "Another name", "Big Brother Mode changed a name that is not a key")
	viewer.mob = null

/// The public list of ranks has the false ckey without a rank and never the real one, and comes in the tick of the change
/datum/unit_test/room_test/replays/windows/hiding/ranks/Run()
	SSreplays.record_ranks()
	var/list/ranks = last_data("ranks")
	TEST_ASSERT_EQUAL(ranks[viewer.ckey][4], viewer.holder.rank, "somebody who doesn't hide has no rank")
	TEST_ASSERT_NULL(last_data("hidden"), "there is a list of who hides although nobody does")
	library.calls.Cut()

	var/rank = viewer.holder.rank
	viewer.holder.rank = "New rank"
	SSreplays.on_rights_changed(viewer)
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(last_data("ranks")?[viewer.ckey][4], "New rank", "a changed rank is not told in its tick")
	viewer.holder.rank = rank
	library.calls.Cut()

	hide_as(HIDING_TEST_KEY)
	TEST_ASSERT_NULL(last_data("ranks"), "the ranks are told before the tick ends")
	SSreplays.record_tick()
	ranks = last_data("ranks")
	TEST_ASSERT_NULL(ranks[viewer.ckey], "the list of ranks has the real ckey in Stealth Mode")
	TEST_ASSERT_EQUAL(ranks[HIDING_TEST_CKEY]?[4], "", "the false ckey is not in the list of ranks, or has a rank")
	TEST_ASSERT_EQUAL(json_encode(last_data("hidden")), json_encode(list(HIDING_TEST_CKEY = list(viewer.ckey, viewer.key, rank))), "wrong list of who is behind the false keys")
	library.calls.Cut()
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the ranks are told again with the next tick")

	hide_as("Second")
	SSreplays.record_tick()
	TEST_ASSERT_EQUAL(json_encode(last_data("hidden")), json_encode(list("second" = list(viewer.ckey, viewer.key, rank))), "an old false key is still in the list")
	var/opened = 0
	for(var/list/call_data as anything in library.calls)
		if(call_data["id"] == "hidden" && call_data["what"] == REPLAY_WINDOW_OPEN)
			opened++
			TEST_ASSERT(isnum(call_data["viewer"]), "the list of who hides belongs to somebody")
	TEST_ASSERT_EQUAL(opened, 1, "a changed list doesn't take the place of the one before")
	library.calls.Cut()
	hide_as(null)
	SSreplays.record_tick()
	var/closed = 0
	for(var/list/call_data as anything in library.calls)
		if(call_data["id"] == "hidden" && call_data["what"] == REPLAY_WINDOW_CLOSED)
			closed++
	TEST_ASSERT_EQUAL(closed, 1, "the list of who hides stays when nobody does")
	library.calls.Cut()

	hide_as(HIDING_TEST_KEY, TRUE)
	SSreplays.record_tick()
	ranks = last_data("ranks")
	TEST_ASSERT_NOTNULL(ranks, "the ranks are not told when Big Brother Mode begins")
	TEST_ASSERT_NULL(ranks[viewer.ckey] || ranks[HIDING_TEST_CKEY] || ranks[""], "the list of ranks has somebody in Big Brother Mode")
	TEST_ASSERT_NULL(SSreplays.recorded_hidden, "the list of who hides has somebody in Big Brother Mode")

	library.calls.Cut()
	SSreplays.paused = TRUE
	hide_as(null)
	SSreplays.record_tick()
	TEST_ASSERT_NULL(last_data("ranks"), "the ranks are told in a pause")
	check_hiding(list("viewer shown"), "in a pause")

/// A false key that another player has changes nothing of what is told of that player
/datum/unit_test/room_test/replays/windows/hiding/taken_key/Run()
	connect_other(HIDING_TEST_CKEY, HIDING_TEST_KEY)
	other.holder = allocate(/datum/replay_test_holder)
	other.holder.rank = "Other rank"
	hide_as(HIDING_TEST_KEY)
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "for a false key that another player has")
	GLOB.clients -= viewer
	GLOB.clients += viewer // Comes after the other player now
	SSreplays.record_ranks()
	TEST_ASSERT_EQUAL(last_data("ranks")[HIDING_TEST_CKEY][4], "Other rank", "a false key changed the rank of its real owner")
	TEST_ASSERT_NULL(last_data("ranks")[viewer.ckey], "the real ckey is in the list of ranks")
	TEST_ASSERT_NULL(last_data("hidden"), "the owner of a key is taken for somebody who hides")
	library.calls.Cut()
	SSreplays.record_volume_mixer(viewer)
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the owner of a key got the volumes of somebody who hides")

/// Under a new name everything that the log has by client is told again, in Big Brother Mode nothing is
/datum/unit_test/room_test/replays/windows/hiding/told_again/Run()
	var/datum/tgui/ui = open_tgui()
	ui.window.send_message("update", ui.get_payload(with_data = TRUE, with_static_data = TRUE))
	viewer.recorded_browsers = list("Paper1" = list("Title", "html", "null"))
	viewer.recorded_status_rows = "{\"rows\":\[\]}"
	library.calls.Cut()
	hide_as(HIDING_TEST_KEY)
	check_told(HIDING_TEST_CKEY, GLOB.default_volume_mixer, "in Stealth Mode")
	SSreplays.on_volume_mixer_changed(viewer)
	TEST_ASSERT_EQUAL(length(take_notes("volume_mixer")), 0, "the log has when somebody in Stealth Mode changed their volumes")
	viewer.recorded_status_rows = "{\"rows\":\[\]}"
	hide_as(HIDING_TEST_KEY, TRUE)
	TEST_ASSERT_NULL(viewer.recorded_status_rows, "the rows of the status tab are taken for known in Big Brother Mode")
	SSreplays.record_volume_mixer(viewer)
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	SSreplays.record_tick()
	for(var/list/call_data as anything in library.calls)
		TEST_ASSERT_NOT(call_data["viewer"] == viewer, "a [call_data[1]] is told of somebody in Big Brother Mode")
	TEST_ASSERT_EQUAL(length(take_notes("volume_mixer")), 0, "the volumes are told of somebody in Big Brother Mode")
	library.calls.Cut()
	hide_as(null)
	check_told(viewer.ckey, viewer.prefs.volume_mixer, "after Big Brother Mode")
	close_tgui(ui)

/// Checks that the map control, the volumes and both windows are told
/datum/unit_test/room_test/replays/windows/hiding/told_again/proc/check_told(ckey, list/volumes, when)
	TEST_ASSERT_NULL(viewer.recorded_status_rows, "the rows of the status tab are taken for known [when]")
	viewer.recorded_status_rows = "{\"rows\":\[\]}"
	SSreplays.record_tick()
	TEST_ASSERT_NULL(viewer.recorded_status_rows, "rows of the status tab from the tick of the change are taken for known [when]")
	var/list/notes = take_notes("volume_mixer")
	TEST_ASSERT_EQUAL(length(notes), 1, "the volumes are not told once [when]")
	TEST_ASSERT_EQUAL(notes[1]["ckey"], ckey, "the volumes have a wrong ckey [when]")
	TEST_ASSERT_EQUAL(json_encode(notes[1]["volumes"]), json_encode(volumes), "wrong volumes [when]")
	var/list/told = list()
	for(var/list/call_data as anything in library.calls)
		if(call_data["viewer"] == viewer)
			told["[call_data["id"] || call_data[1]] [call_data["what"]]"] = TRUE
	for(var/expected in list("map_control ", "Paper1 [REPLAY_WINDOW_HTML]", "recorder-test [REPLAY_WINDOW_OPEN]", "recorder-test [REPLAY_WINDOW_DATA]"))
		TEST_ASSERT(told[expected], "\"[expected]\" is not told again [when]")
	library.calls.Cut()

/// Lines and notes that name somebody in Big Brother Mode are for those with permission rights, those of others stay as they are
/datum/unit_test/room_test/replays/windows/hiding/big_brother_log/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/somebody = allocate(/mob/living/carbon/human)
	body.ckey = viewer.ckey
	viewer.holder.fakekey = HIDING_TEST_KEY
	viewer.holder.big_brother = TRUE
	library.hide_client_error = "recorder test failure"
	SSreplays.on_rights_changed(viewer)
	library.hide_client_error = null
	library.calls.Cut()
	library.lines.Cut()
	SSreplays.record_log("SAY", "recorder unable", body)
	TEST_ASSERT_EQUAL(length(library.lines) + length(take_marked(REPLAY_NOTE_HEADS)), 0, "a library that never hid anybody got a line of Big Brother Mode")

	SSreplays.update_hiding(viewer)
	var/list/notes = take_marked(REPLAY_NOTE_HEADS)
	TEST_ASSERT_EQUAL(json_encode(notes), json_encode(list(json_encode(list("kind" = "big_brother", "ckey" = viewer.ckey, "key" = viewer.key, "event" = "began")))), "wrong note about the begin of the mode")
	SSreplays.record_log("SAY", "recorder said", body, somebody)
	TEST_ASSERT_EQUAL(length(library.lines), 0, "a line of somebody in Big Brother Mode is for all staff")
	notes = take_marked(REPLAY_NOTE_HEADS)
	TEST_ASSERT_EQUAL(json_encode(notes), json_encode(list(json_encode(list("kind" = "big_brother_log", "ckey" = viewer.ckey, "log" = "SAY", "text" = "recorder said")))), "wrong note with a line")
	var/mob/previous_usr = usr
	usr = body
	SSreplays.record_log("ATTACK", "recorder hit", somebody)
	usr = previous_usr
	TEST_ASSERT(!length(library.lines) && length(take_marked(REPLAY_NOTE_HEADS)) == 1, "a line that somebody in Big Brother Mode caused is for all staff")
	SSreplays.record_log("SAY", "recorder names [viewer.key]", somebody, body)
	TEST_ASSERT(length(library.lines) == 1 && !length(take_marked(REPLAY_NOTE_HEADS)), "a line of another player is not one of the log")
	library.lines.Cut()

	SSreplays.paused = TRUE
	library.calls.Cut()
	hide_as(null)
	TEST_ASSERT_EQUAL(length(take_marked(REPLAY_NOTE_HEADS)), 0, "the end of the mode is told in a pause, when notes are lost")
	SSreplays.paused = FALSE
	SSreplays.resumed_by = ""
	SSreplays.record_ranks()
	TEST_ASSERT_EQUAL(length(take_marked(REPLAY_NOTE_HEADS)), 0, "the end of the mode is told before the log goes on")
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	notes = take_marked(REPLAY_NOTE_HEADS)
	TEST_ASSERT(length(notes) == 1 && json_decode(notes[1])["event"] == "ended", "the end of the mode in a pause is never told")
	SSreplays.record_log("SAY", "recorder said", body)
	TEST_ASSERT_EQUAL(length(library.lines), 1, "a line after the mode is not one of the log")
	body.ckey = null

/// Somebody in Stealth Mode whose false key is no other name is not in the log, but all staff may know of them
/datum/unit_test/room_test/replays/windows/hiding/unnamed/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.ckey = viewer.ckey
	for(var/key in list("___", viewer.key))
		hide_as(key)
		check_hiding(list("viewer as nobody/nobody"), "for the false key [key]")
		SSreplays.record_log("SAY", "recorder said", body)
		TEST_ASSERT_EQUAL(length(library.lines), 1, "a line of somebody with the false key [key] is not for all staff")
		SSreplays.record_ranks()
		TEST_ASSERT_EQUAL(length(take_marked(REPLAY_NOTE_HEADS)), 0, "the false key [key] is taken for Big Brother Mode")
		TEST_ASSERT_NULL(last_data("ranks")?[viewer.ckey], "the list of ranks has somebody with the false key [key]")
		TEST_ASSERT_NULL(SSreplays.recorded_hidden, "the false key [key] is in the list of who hides")
		hide_as(null)
		library.calls.Cut()
		library.lines.Cut()
	body.ckey = null

/// Who has left is no client any more, but their rights still say that they are in Big Brother Mode
/datum/unit_test/room_test/replays/windows/hiding/big_brother_left/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.ckey = viewer.ckey
	var/datum/admins/rights = new("Recorder Test Rank", R_PERMISSIONS, viewer.ckey)
	rights.big_brother = TRUE
	GLOB.directory -= viewer.ckey
	SSreplays.record_log("GAME", "recorder left", body)
	TEST_ASSERT_EQUAL(length(library.lines), 0, "the logout of somebody in Big Brother Mode is for all staff")
	SSreplays.pause_by_admin(viewer)
	TEST_ASSERT_NOT(findtext(json_encode(take_marked(REPLAY_NOTE_STAFF)), viewer.ckey), "a note for all staff names somebody in Big Brother Mode")
	body.ckey = null

/// A call that doesn't work is told once to everybody, again after the log lost it, is tried again, and stops nothing
/datum/unit_test/room_test/replays/windows/hiding/refused/Run()
	var/failed = "{\"kind\":\"hiding\",\"told\":false}"
	library.hide_client_answer = null
	hide_as(HIDING_TEST_KEY)
	TEST_ASSERT_EQUAL(json_encode(take_marked(REPLAY_NOTE_PUBLIC)), json_encode(list(failed)), "a refused call is not told once, or more is told of somebody the log may have as they are")
	library.calls.Cut()
	SSreplays.record_ranks()
	TEST_ASSERT_EQUAL(length(take_marked(REPLAY_NOTE_PUBLIC)), 0, "a second refused call is told again")
	TEST_ASSERT_NULL(last_data("ranks")[viewer.ckey], "the real ckey is in the list of ranks after a refused call")
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "at the next look after a refused one")
	library.tick_answer = 1 | 4
	SSreplays.record_tick()
	library.tick_answer = 1
	TEST_ASSERT(failed in take_marked(REPLAY_NOTE_PUBLIC), "a log that lost data doesn't say that a call was refused")
	library.hide_client_answer = 1
	library.calls.Cut()
	SSreplays.record_ranks()
	check_hiding(list("viewer as [HIDING_TEST_KEY]/[HIDING_TEST_CKEY]"), "when the library works again")
	SSreplays.record_ranks()
	check_hiding(list(), "after the library worked again")

	SSreplays.hiding_failed = FALSE
	SSreplays.hiding_failure_noted = FALSE
	library.hide_client_error = "recorder test failure"
	hide_as(null)
	TEST_ASSERT(failed in take_marked(REPLAY_NOTE_PUBLIC), "a call that throws is not told")
	library.hide_client_error = null
	hide_as(null)
	library.calls.Cut()

	SSreplays.hiding_failed = FALSE
	SSreplays.hiding_failure_noted = FALSE
	library.hide_answer = 0
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, allocate(/mob/living/carbon/human))
	ghost.invisibility = INVISIBILITY_BIG_BROTHER
	viewer.mob = ghost
	SSreplays.paused = TRUE
	hide_as(HIDING_TEST_KEY, TRUE)
	viewer.mob = null
	TEST_ASSERT_EQUAL(length(take_marked(REPLAY_NOTE_PUBLIC)), 0, "a ghost that could not be hidden is told in a pause, when notes are lost")
	SSreplays.paused = FALSE
	library.note_error = "recorder test failure"
	SSreplays.record_ranks()
	library.note_error = null
	SSreplays.record_ranks()
	TEST_ASSERT_EQUAL(json_encode(take_marked(REPLAY_NOTE_PUBLIC)), json_encode(list(failed)), "a ghost that could not be hidden is not told after the pause")
	TEST_ASSERT(SSreplays.recording, "a refused call stopped the recording")

/// Inputs and windows that only staff can have under a false key stay out, and nobody else loses any
/datum/unit_test/room_test/replays/windows/hiding/telltales/Run()
	new /datum/admins("Recorder Test Rank", R_ADMIN | R_PERMISSIONS, viewer.ckey)
	SSreplays.record_keybinding(REPLAY_INPUT_KEY_DOWN, viewer, "stealth_mode")
	TEST_ASSERT_EQUAL(length(library.calls), 0, "the key that opens Big Brother Mode is recorded")
	SSreplays.record_keybinding(REPLAY_INPUT_KEY_DOWN, viewer, "north")
	GLOB.admin_datums -= viewer.ckey
	SSreplays.record_keybinding(REPLAY_INPUT_KEY_DOWN, viewer, "stealth_mode")
	TEST_ASSERT_EQUAL(length(library.calls), 2, "another key is not recorded")
	library.calls.Cut()

	for(var/interface in list("NumberInputModal", "RecorderTest"))
		var/datum/tgui/ui = allocate(/datum/tgui, viewer, allocate(/datum/replay_test_window), interface)
		viewer.holder.fakekey = null
		SSreplays.record_ui_action(viewer, ui, "submit")
		TEST_ASSERT_EQUAL(length(library.calls), 1, "a button of [interface] is lost for staff who don't hide")
		viewer.holder.fakekey = HIDING_TEST_KEY
		SSreplays.record_ui_action(viewer, ui, "submit")
		TEST_ASSERT_EQUAL(length(library.calls), interface == "RecorderTest" ? 2 : 1, "wrong number of buttons of [interface] in Stealth Mode")
		library.calls.Cut()

	for(var/name in list(viewer.key, HIDING_TEST_KEY, "John Doe"))
		var/list/config = SSreplays.cut_config_secrets(list("user" = list("name" = name)), viewer)
		TEST_ASSERT_EQUAL(config["user"]["name"], name == "John Doe" ? name : "", "wrong name of the user [name]")

/// The box for requests to Central Command and the Syndicate has an interface of its own, and the log gets the text that was sent with it and with no other box
/datum/unit_test/room_test/replays/windows/hiding/request/Run()
	var/datum/admins/rights = viewer.holder
	viewer.holder = null
	for(var/box_type, interface in list(/datum/tgui_input_text = "TextInputModal", /datum/tgui_input_text/request = "RequestInputModal"))
		var/datum/tgui_input_text/box = allocate(box_type, viewer, "message", "RequestInputModal", "", null, FALSE, TRUE, 0, GLOB.always_state)
		TEST_ASSERT_EQUAL(box.interface, interface, "wrong interface of [box_type]")
		var/datum/tgui/ui = open_tgui(box.interface, "recorder-[interface]")
		box.open_uis = list(ui)
		library.calls.Cut()
		box.set_entry("Помогите <b>\"нам\"</b>")
		box.open_uis = null
		TEST_ASSERT_EQUAL(box.entry, html_encode("Помогите <b>\"нам\"</b>"), "the game got another text")
		if(interface == "TextInputModal")
			TEST_ASSERT_EQUAL(length(library.calls), 0, "the text of an ordinary box is recorded")
		else
			TEST_ASSERT_EQUAL(length(library.calls), 1, "the text of a request is not recorded once")
			TEST_ASSERT_EQUAL(json_decode(library.calls[1]["text"])["entry"], "Помогите <b>\"нам\"</b>", "the recorded text of a request is another one")
			TEST_ASSERT(library.calls[1]["id"] == ui.window.id && library.calls[1]["name"] == "data", "the text of a request is not data of its box")
			viewer.holder = rights
			box.open_uis = list(ui)
			box.set_entry("recorder staff")
			box.open_uis = null
			viewer.holder = null
			TEST_ASSERT(length(library.calls) == 2 && library.calls[2]["what"] == REPLAY_WINDOW_CLOSED, "the text of somebody who joined the staff with the box open is recorded")
			library.calls.Cut(2)
			ui.window.recorded_parts = null // As of a box of staff, which the log doesn't have
			box.open_uis = list(ui)
			box.set_entry("recorder staff")
			box.open_uis = null
			TEST_ASSERT_EQUAL(length(library.calls), 1, "the text of a box that the log doesn't have is recorded")
		close_tgui(ui)
	TEST_ASSERT_NOT(SSreplays.is_recorded_window("RequestInputModal", FALSE, TRUE), "a request of staff is recorded")

#undef HIDING_TEST_KEY
#undef HIDING_TEST_CKEY
