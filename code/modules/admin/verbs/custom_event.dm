ADMIN_VERB(change_custom_event, R_EVENT, "Change Custom Event", "Set a custom event.", ADMIN_CATEGORY_EVENTS)
	var/input = tgui_input_text(user, "Enter the description of the custom event. Be descriptive. To cancel the event, make this blank or hit cancel.", "Custom Event", GLOB.custom_event_msg, multiline = TRUE, encode = FALSE, max_length = 1e5)
	if(!input || input == "")
		GLOB.custom_event_msg = null
		log_admin("[key_name(user)] has cleared the custom event text.")
		message_admins("[key_name_admin(user)] has cleared the custom event text.")
		return

	log_admin("[key_name(user)] has changed the custom event text.")
	message_admins("[key_name_admin(user)] has changed the custom event text.")

	GLOB.custom_event_msg = input

	to_chat(world, "<h1 class='alert'>Custom Event</h1>", confidential = FALSE)
	to_chat(world, "<h2 class='alert'>A custom event is starting. OOC Info:</h2>", confidential = FALSE)
	to_chat(world, span_alert("[html_encode(GLOB.custom_event_msg)]"), confidential = FALSE)
	to_chat(world, "<br>", confidential = FALSE)

// normal verb for players to view info
GAME_VERB(/client, cmd_view_custom_event, "Информация об ивенте", VERB_CATEGORY_OOC)

	var/list/custom_event_information = list()
	if(!GLOB.custom_event_msg || GLOB.custom_event_msg == "")
		custom_event_information += "There currently is no known custom event taking place."
		custom_event_information += "Keep in mind: it is possible that an admin has not properly set this."
		to_chat(src, boxed_message(custom_event_information.Join("<br>")), confidential = FALSE)
		return

	custom_event_information += "<h1 class='alert'>Custom Event</h1>"
	custom_event_information += "<h2 class='alert'>A custom event is taking place. OOC Info:</h2>"
	custom_event_information += span_alert("[html_encode(GLOB.custom_event_msg)]")
	to_chat(src, boxed_message(custom_event_information.Join("<br>")), confidential = FALSE)
