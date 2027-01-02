/*!
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/**
 * Circumvents the message queue and sends the message to the recipient (target) as soon as possible.
 * trailing_newline and handle_whitespace currently have no effect, please fix this in the future or remove the arguments to lower cache!
 * confidential: says whom the message is for. TRUE if only staff may read it, if staff wrote it to one player or a few, or if it tells about a staff member, a ban, a mute, a ticket, a note or a connection of a player. FALSE if it is a text of the game for players, or if everyone present gets it, also when staff wrote it. A message without it is only for staff in the recording, unless it has a type that players' messages have. It doesn't change how the message is sent or shown, only which track of the round recorder it goes to. With `CHAT_NOT_RECORDED` it goes to none.
 * A staff tool always gives it or the type of a staff channel, `tools/ci/check_chat_marks.py` checks this.
 */
/proc/to_chat_immediate(target, html, type, text, avoid_highlighting = FALSE, handle_whitespace = TRUE, trailing_newline = TRUE, confidential, ticket_id = -1)
	// Useful where the integer 0 is the entire message. Use case is enabling to_chat(target, some_boolean) while preventing to_chat(target, "")
	html = "[html]"
	text = "[text]"

	if(!target)
		return
	if(!html && !text)
		CRASH("Empty or null string in to_chat proc call.")
	if(target == world)
		target = GLOB.clients

	// Build a message
	var/message = list()
	if(type)
		message["type"] = type
	if(text)
		message["text"] = text
	if(html)
		message["html"] = html
	if(avoid_highlighting)
		message["avoidHighlighting"] = avoid_highlighting
	if(ticket_id != -1)
		message["ticket_id"] = ticket_id

	// send it immediately
	SSchat.send_immediate(target, message, confidential)

/**
 * Sends the message to the recipient (target).
 *
 * Recommended way to write to_chat calls:
 * ```
 * to_chat(client, "You have found <strong>[object]</strong>", MESSAGE_TYPE_INFO,
 * ```
 * Always remember to close spans!
 * TARGET: Refers to the target of the to_chat message. Valid targets include clients, mobs, and the static world controller
 * HTML: The Message to be sent to the TARGET. Converted to a string if not already one in this function
 * TYPE: The chat tab that this message will be sent to, a list of all valid types can be found in chat.dm
 * TEXT: Unused
 * AVOID_HIGHLIGHTING: Unused
 * trailing_newline and handle_whitespace currently have no effect, please fix this in the future or remove the arguments to lower cache!
 * confidential: says whom the message is for. TRUE if only staff may read it, if staff wrote it to one player or a few, or if it tells about a staff member, a ban, a mute, a ticket, a note or a connection of a player. FALSE if it is a text of the game for players, or if everyone present gets it, also when staff wrote it. A message without it is only for staff in the recording, unless it has a type that players' messages have. It doesn't change how the message is sent or shown, only which track of the round recorder it goes to. With `CHAT_NOT_RECORDED` it goes to none.
 * A staff tool always gives it or the type of a staff channel, `tools/ci/check_chat_marks.py` checks this.
 */
/proc/to_chat(target, html, type, text, avoid_highlighting, handle_whitespace = TRUE, trailing_newline = TRUE, confidential, ticket_id = -1)
	html = replacetext(html, "\n", "<br>")
	if(isnull(Master) || !SSchat?.initialized || !MC_RUNNING(SSchat.init_stage))
		to_chat_immediate(target, html, type, text, confidential = confidential)
		return

	// Useful where the integer 0 is the entire message. Use case is enabling to_chat(target, some_boolean) while preventing to_chat(target, "")
	html = "[html]"
	text = "[text]"

	if(!target)
		return
	if(!html && !text)
		CRASH("Empty or null string in to_chat proc call.")
	if(target == world)
		target = GLOB.clients

	// Build a message
	var/message = list()
	if(type)
		message["type"] = type
	if(text)
		message["text"] = text
	if(html)
		message["html"] = html
	if(avoid_highlighting)
		message["avoidHighlighting"] = avoid_highlighting
	if(ticket_id != -1)
		message["ticket_id"] = ticket_id
	SSchat.queue(target, message, confidential)
