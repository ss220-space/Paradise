/// Sends a message to all dead and observing players, if a source is provided a follow link will be attached. `confidential` is TRUE if a staff member wrote it.
/proc/send_to_observers(message, atom/source, message_type = null, confidential = FALSE)
	confidential ||= IsAdminAdvancedProcCall()
	var/list/all_observers = GLOB.dead_player_list + GLOB.current_observers_list
	for(var/mob/observer as anything in all_observers)
		if(isnull(source))
			to_chat(observer, "[message]", type = message_type, confidential = confidential)
			continue
		var/link = ghost_follow_link(observer, source)
		to_chat(observer, "([link]) [message]", type = message_type, confidential = confidential)

/// Sends a message to everyone within the list, as well as all observers. `confidential` is TRUE if a staff member wrote it.
/proc/relay_to_list_and_observers(message, list/mob_list, source, message_type = null, confidential = FALSE)
	confidential ||= IsAdminAdvancedProcCall()
	for(var/mob/creature as anything in mob_list)
		to_chat(
			creature,
			message,
			type = message_type,
			avoid_highlighting = (creature == source),
			confidential = confidential,
		)
	send_to_observers(message, source, confidential = confidential)
