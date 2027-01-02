/// Sends a message to all dead and observing players, if a source is provided a follow link will be attached.
/proc/send_to_observers(message, atom/source, message_type = null)
	var/list/all_observers = GLOB.dead_player_list + GLOB.current_observers_list
	for(var/mob/observer as anything in all_observers)
		if(isnull(source))
			to_chat(observer, "[message]", type = message_type, confidential = FALSE)
			continue
		var/link = ghost_follow_link(observer, source)
		to_chat(observer, "([link]) [message]", type = message_type, confidential = FALSE)

/// Sends a message to everyone within the list, as well as all observers.
/proc/relay_to_list_and_observers(message, list/mob_list, source, message_type = null)
	for(var/mob/creature as anything in mob_list)
		to_chat(
			creature,
			message,
			type = message_type,
			avoid_highlighting = (creature == source),
			confidential = FALSE,
		)
	send_to_observers(message, source)

/**
 * Sends a line that shows the key of the staff member who sent it. Everyone sees it in the game, but the recording of the round gets a text without the key.
 *
 * Arguments:
 * * target - `world` or a mob
 * * html - The line for the chat
 * * recorded_html - The line for the recording
 */
/proc/to_chat_with_staff_key(target, html, recorded_html)
	to_chat(target, html, confidential = CHAT_NOT_RECORDED)
	if(!REPLAY_RECORDING)
		return
	var/client/viewer = target == world ? null : CLIENT_FROM_VAR(target)
	SSreplays.record_chat(target == world ? GLOB.clients : target, viewer ? list(viewer) : null, list("html" = replacetext(recorded_html, "\n", "<br>")), FALSE)
