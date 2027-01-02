/// The window id and the interface name of the list of who is behind the false keys
#define REPLAY_HIDDEN_WINDOW "hidden"
/// The name of the keybinding that opens one of the two modes
#define REPLAY_HIDING_KEYBINDING "stealth_mode"

/// Returns the key that the recording has a player under instead of their own: the false one in Stealth Mode, `REPLAY_LEFT_OUT` in Big Brother Mode, `REPLAY_UNNAMED` if the false one is no other name, null if they don't hide.
/datum/controller/subsystem/replays/proc/get_recorded_key(client/player)
	var/datum/admins/holder = player.holder
	if(holder?.big_brother)
		return REPLAY_LEFT_OUT
	if(holder?.fakekey)
		var/false_ckey = ckey(holder.fakekey)
		// A false key can be made of signs that no ckey has, or be the player's own
		return false_ckey && false_ckey != player.ckey ? holder.fakekey : REPLAY_UNNAMED

/// Returns the ckey that a list or a note has a player under. Null if it must not have them: the recording leaves them out, or their false key belongs to another player.
/datum/controller/subsystem/replays/proc/get_recorded_ckey(client/player)
	var/key = get_recorded_key(player)
	if(isnull(key))
		return player.ckey
	var/false_ckey = ckey(key)
	if(!false_ckey)
		return
	var/client/owner = GLOB.directory[false_ckey]
	if(owner && owner != player && isnull(get_recorded_key(owner)))
		return
	return false_ckey

/// Returns whether somebody is in Big Brother Mode, or was until just now and the recording doesn't have them back yet.
/datum/controller/subsystem/replays/proc/is_big_brother(ckey)
	if(!ckey)
		return FALSE
	// Who has left is still in the mode, but no longer a client
	var/datum/admins/holder = GLOB.admin_datums[ckey]
	if(holder?.big_brother)
		return TRUE
	var/client/player = GLOB.directory[ckey]
	return player?.recorded_key == REPLAY_LEFT_OUT

/// Tells the library at once how a player hides now, and the ranks with the next tick. To be called whenever somebody's rights, rank or false key changed.
/datum/controller/subsystem/replays/proc/on_rights_changed(client/player)
	if(player)
		update_hiding(player)
	ranks_changed = TRUE

/// Does what `on_rights_changed()` does for all players.
/datum/controller/subsystem/replays/proc/on_all_rights_changed()
	for(var/client/player as anything in GLOB.clients)
		on_rights_changed(player)

/**
 * Compares the key that a player's rights give them with the one that the library knows, and tells it what is missing.
 *
 * Arguments:
 * * client/player - the player
 * * tells_again - whether the log can already have windows and settings of this player. It has none of them under a new name
 */
/datum/controller/subsystem/replays/proc/update_hiding(client/player, tells_again = TRUE)
	var/key = get_recorded_key(player)
	if(key == player.recorded_key && !player.recorded_key_refused)
		return
	var/old_key = player.recorded_key
	player.recorded_key = key
	var/is_told
	if(isnull(key))
		is_told = call_to_hide(TYPE_PROC_REF(/datum/replay_library, show_client), player)
	else if(REPLAY_HAS_NO_NAME(key))
		is_told = call_to_hide(TYPE_PROC_REF(/datum/replay_library, hide_client), player, null, null)
	else
		is_told = call_to_hide(TYPE_PROC_REF(/datum/replay_library, hide_client), player, key, ckey(key))
	player.recorded_key_refused = !is_told
	if(is_told)
		can_hide = TRUE
	cover_mob(player, old_key)
	note_big_brothers()
	player.recorded_status_rows = null
	if(!tells_again || !is_told || REPLAY_HAS_NO_NAME(key))
		return
	try
		record_map_control(player, player.view_size?.zoom)
	catch(var/exception/error)
		log_world("The round recorder's library didn't take a map control: [error]")
	record_volume_mixer(player)
	queue_renamed_client(player)

/// Tells a library that is about to start who hides, and which ghosts still have the invisibility of Big Brother Mode: that one stays when the mode ends.
/datum/controller/subsystem/replays/proc/tell_who_hides()
	PRIVATE_PROC(TRUE)
	for(var/ckey, player in GLOB.directory)
		if(player)
			update_hiding(player, tells_again = FALSE)
	for(var/mob/dead/observer/ghost in GLOB.mob_list)
		if(ghost.invisibility == INVISIBILITY_BIG_BROTHER)
			call_to_hide(TYPE_PROC_REF(/datum/replay_library, hide), ghost)

/// Writes to a log that just started that it is told who hides, and what `tell_who_hides()` could not write without a log.
/datum/controller/subsystem/replays/proc/note_hiding_at_start()
	PRIVATE_PROC(TRUE)
	note_hiding(TRUE)
	note_failed_hiding()
	note_big_brothers()

/**
 * Keeps the mob of a player who hides from telling who it is. A ghost that got the invisibility of Big Brother Mode leaves the log.
 * The engine names a mob in the lobby after the player's real key, so that one leaves it too, or gets the false key as its name.
 *
 * Arguments:
 * * client/player - the player
 * * old_key - the `recorded_key` before the present one
 */
/datum/controller/subsystem/replays/proc/cover_mob(client/player, old_key)
	var/mob/body = player.mob
	var/key = player.recorded_key
	if(REPLAY_HAS_NO_NAME(key))
		if(isnewplayer(body) || (isobserver(body) && body.invisibility == INVISIBILITY_BIG_BROTHER))
			if(call_to_hide(TYPE_PROC_REF(/datum/replay_library, hide), body) && isnewplayer(body) && body.name == old_key)
				body.name = player.key
	else if(isnewplayer(body) && body.name == (old_key || player.key))
		body.name = key || player.key

/// Calls a proc of the library that hides somebody or ends that, with the arguments behind its name. Returns whether it did. If not, the log says for everyone that this recording can show who hid.
/datum/controller/subsystem/replays/proc/call_to_hide(library_proc, ...)
	PRIVATE_PROC(TRUE)
	var/reason = "the library refused"
	try
		if(call(library, library_proc)(arglist(args.Copy(2))) == REPLAY_HIDDEN)
			return TRUE
	catch(var/exception/error)
		reason = "[error]"
	if(!hiding_failed)
		hiding_failed = TRUE
		log_world("The round recorder could not hide somebody of the staff or show them again, so this recording stays for staff: [reason]")
	note_failed_hiding()
	return FALSE

/// Writes to the log that somebody could not be hidden, unless it says so already. Before the start there is no log, and in a pause the library drops notes, so the note waits for its end.
/datum/controller/subsystem/replays/proc/note_failed_hiding()
	PRIVATE_PROC(TRUE)
	if(recording && hiding_failed && !hiding_failure_noted && !paused && isnull(resumed_by))
		hiding_failure_noted = note_hiding(FALSE)

/// Writes to the log whether it is told of everybody who hides. Returns whether the library took the note.
/datum/controller/subsystem/replays/proc/note_hiding(is_told)
	PRIVATE_PROC(TRUE)
	// json_encode() has no true and false
	return add_hiding_note("{\"kind\":\"hiding\",\"told\":[is_told ? "true" : "false"]}", REPLAY_NOTE_PUBLIC)

/// Writes to the log, for those with permission rights, who began or ended Big Brother Mode since the last call.
/datum/controller/subsystem/replays/proc/note_big_brothers()
	PRIVATE_PROC(TRUE)
	if(!recording || !can_hide || paused || !isnull(resumed_by))
		return
	var/list/present = list()
	for(var/ckey, value in GLOB.directory)
		var/client/player = value
		if(player?.recorded_key == REPLAY_LEFT_OUT)
			present[ckey] = player.key
	for(var/ckey, key in noted_big_brothers - present)
		add_hiding_note(json_encode(list("kind" = "big_brother", "ckey" = ckey, "key" = key, "event" = "ended")), REPLAY_NOTE_HEADS)
	for(var/ckey, key in present - noted_big_brothers)
		add_hiding_note(json_encode(list("kind" = "big_brother", "ckey" = ckey, "key" = key, "event" = "began")), REPLAY_NOTE_HEADS)
	noted_big_brothers = present

/**
 * Writes a line of the game's log that somebody in Big Brother Mode caused, for those with permission rights.
 * A library that never hid anybody may not know this kind of note and would show it to all staff, so it doesn't get any.
 */
/datum/controller/subsystem/replays/proc/record_big_brother_log(ckey, kind, text)
	PRIVATE_PROC(TRUE)
	if(can_hide)
		add_hiding_note(json_encode(list("kind" = "big_brother_log", "ckey" = ckey, "log" = kind, "text" = "[text]")), REPLAY_NOTE_HEADS)

/// Passes a note about hiding to the library, `mark` is one of `REPLAY_NOTE_*`. Returns whether the library took it.
/datum/controller/subsystem/replays/proc/add_hiding_note(json, mark)
	PRIVATE_PROC(TRUE)
	try
		library?.add_note(json, mark)
		return TRUE
	catch(var/exception/error)
		if(!log_failure_noted)
			log_failure_noted = TRUE
			log_world("The round recorder's library didn't take a note about hiding: [error]")
	return FALSE

/// Records who is behind each false key. Only staff can read it in a replay. The window is opened anew with each change, as what it had of a false key would stay otherwise.
/datum/controller/subsystem/replays/proc/record_hidden()
	PRIVATE_PROC(TRUE)
	var/list/hidden = list()
	for(var/client/player as anything in GLOB.clients)
		if(isnull(get_recorded_key(player)))
			continue
		var/false_ckey = get_recorded_ckey(player)
		if(false_ckey)
			hidden[false_ckey] = list(player.ckey, player.key, "[player.holder.rank]")
	var/text = length(hidden) ? json_encode(hidden) : null
	if(text == recorded_hidden)
		return
	recorded_hidden = text
	if(!text)
		library?.add_window(REPLAY_NOBODY, REPLAY_HIDDEN_WINDOW, REPLAY_WINDOW_CLOSED, null, null, null)
		return
	library?.add_window(REPLAY_NOBODY, REPLAY_HIDDEN_WINDOW, REPLAY_WINDOW_OPEN, REPLAY_HIDDEN_WINDOW, null, null)
	library?.add_window(REPLAY_NOBODY, REPLAY_HIDDEN_WINDOW, REPLAY_WINDOW_DATA, "data", text, null)

/// Returns whether an input would tell that somebody hides. What it opens is the mode itself, and the recording then loses them.
/datum/controller/subsystem/replays/proc/is_hiding_keybinding(client/user, name)
	return name == REPLAY_HIDING_KEYBINDING && check_rights_client(R_PERMISSIONS, FALSE, user)

/**
 * Returns whether a button tells that its user is staff although they have a false key. The recording has windows such as the box for a number
 * from players only, so a button of one without its window could only be pressed by staff.
 */
/datum/controller/subsystem/replays/proc/is_telltale_button(client/user, interface)
	return user?.holder && !isnull(get_recorded_key(user)) && !is_recorded_window(interface, FALSE, TRUE) && is_recorded_window(interface, FALSE, FALSE)

#undef REPLAY_HIDDEN_WINDOW
#undef REPLAY_HIDING_KEYBINDING
