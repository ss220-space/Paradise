GLOBAL_LIST_EMPTY(increw_public_groups)

/**
 * An InCrew conversation with a bounded, round-local message history.
 *
 * IDs increase for the lifetime of the chat and remain valid across history trimming.
 */
/datum/messenger_chat
	/// Display name of a group chat.
	var/name
	/// Optional text shown in the group catalogue.
	var/description
	/// Group owner.
	var/datum/messenger_account/owner
	/// Whether this conversation is a group rather than a private chat.
	var/is_group = FALSE
	/// Whether the group is listed in the public catalogue.
	var/is_public = FALSE
	/// Round time used to sort chats with no messages.
	var/created_at
	/// Current call associated with this conversation.
	var/datum/increw_call/active_call
	/// Profiles with access to the conversation.
	var/list/members = list()
	/// Retained message rows in ascending ID order.
	var/list/messages = list()
	/// ID of the most recent row, including system events.
	var/last_message_id = 0

/datum/messenger_chat/New(name, description, datum/messenger_account/owner)
	src.name = name
	src.description = description
	src.owner = owner
	is_group = !!owner
	created_at = world.time
	return ..()

/datum/messenger_chat/Destroy()
	QDEL_NULL(active_call)
	if(is_public)
		GLOB.increw_public_groups -= src

	if(!is_group && length(members) == 2)
		var/datum/messenger_account/first = members[1]
		var/datum/messenger_account/second = members[2]
		LAZYREMOVE(first.private_chats, second)
		LAZYREMOVE(second.private_chats, first)

	for(var/datum/messenger_account/member as anything in members)
		remove_member(member)
	messages = null
	owner = null
	return ..()

/// Lists or unlists this group in the public catalogue.
/datum/messenger_chat/proc/set_public(public)
	if(!is_group || !isnum(public) || (public != TRUE && public != FALSE) || is_public == public)
		return FALSE

	is_public = public
	if(is_public)
		GLOB.increw_public_groups += src
	else
		GLOB.increw_public_groups -= src
	return TRUE

/// Adds a profile to this chat and updates its chat list.
/datum/messenger_chat/proc/add_member(datum/messenger_account/member)
	if(member in members)
		return FALSE
	members += member
	member.chats += src
	return TRUE

/// Removes a profile from this chat, its unread list, and its active call.
/datum/messenger_chat/proc/remove_member(datum/messenger_account/member)
	active_call?.remove_member(member)
	members -= member
	member.chats -= src
	LAZYREMOVE(member.unread_chats, src)

/// Appends a player message or system event and discards the oldest row at the limit.
/datum/messenger_chat/proc/add_message(message, datum/messenger_account/sender, datum/messenger_account/event_actor)
	if(sender && !is_group)
		var/datum/messenger_account/recipient = get_private_partner(sender)
		if(!recipient || !sender.can_contact(recipient))
			return FALSE

	messages += list(list(
		"id" = ++last_message_id,
		"text_message" = message,
		"timestamp" = station_time_timestamp(),
		"activity" = world.time,
		"sender_id" = sender?.owner.UID(),
		"sender_name" = sender ? sender.owner.owner_name : "InCrew",
		"actor_id" = event_actor?.owner.UID(),
	))
	if(length(messages) > INCREW_HISTORY_LIMIT)
		messages.Cut(1, 2)
	return TRUE

/// Returns the smallest message ID that can still be fetched in this chat.
/datum/messenger_chat/proc/oldest_message_id()
	return last_message_id - length(messages) + 1

/// Returns the other participant of a private chat.
/datum/messenger_chat/proc/get_private_partner(datum/messenger_account/viewer)
	for(var/datum/messenger_account/member as anything in members)
		if(member != viewer)
			return member
	return null

/// Checks current chat membership, subscription, and contact restrictions.
/datum/messenger_chat/proc/is_visible_to(datum/messenger_account/viewer)
	if(!(viewer in members))
		return FALSE
	if(is_group)
		return viewer.has_increw_plus()
	var/datum/messenger_account/partner = get_private_partner(viewer)
	return partner && viewer.can_contact(partner)

/// Formats the conversation title from the viewer's perspective.
/datum/messenger_chat/proc/get_display_name(datum/messenger_account/viewer)
	if(is_group)
		return name

	var/datum/messenger_account/partner = get_private_partner(viewer)
	if(partner)
		return "Личная переписка с [partner.owner.owner_name]"
	return "Личная переписка"

/// Filters out messages and system events attributed to blocked profiles.
/datum/messenger_chat/proc/can_read_message(datum/messenger_account/viewer, list/message)
	if(!length(viewer.blocked_accounts))
		return TRUE
	return !((message["sender_id"] in viewer.blocked_accounts) || (message["actor_id"] in viewer.blocked_accounts))

/// Builds a chat list or catalogue row and collects its portrait asset.
/datum/messenger_chat/proc/get_summary(datum/messenger_account/viewer, list/photo_assets, include_preview = TRUE)
	var/datum/messenger_account/partner = is_group ? null : get_private_partner(viewer)
	var/list/preview
	var/activity = 0
	if(include_preview && length(messages))
		var/limit = max(1, length(messages) - INCREW_HISTORY_SIZE + 1)
		for(var/index = length(messages); index >= limit; index--)
			var/list/message = messages[index]
			if(can_read_message(viewer, message))
				preview = message
				activity = message["activity"]
				break
	else if(include_preview)
		activity = created_at
	return list(
		"chat_id" = UID(),
		"name_chat" = partner ? partner.owner.owner_name : name,
		"description_chat" = description,
		"is_group" = is_group,
		"is_public" = is_public,
		"owner_id" = owner?.owner.UID(),
		"photo" = partner?.get_photo_url(photo_assets),
		"preview" = preview ? copytext_char(preview["text_message"], 1, INCREW_PREVIEW_LENGTH + 1) : null,
		"preview_time" = preview?["timestamp"],
		"activity" = activity,
		"member_count" = length(members),
		"unread_count" = viewer.unread_chats?[src] || 0,
	)

/// Builds one page of visible history using an exclusive message ID cursor.
/datum/messenger_chat/proc/get_details(datum/messenger_account/viewer, before, list/photo_assets)
	var/list/member_rows = list()
	for(var/datum/messenger_account/member as anything in members)
		if(viewer.blocks(member.owner))
			continue
		member_rows += list(member.get_ui_data(photo_assets))

	var/oldest_id = oldest_message_id()
	var/last_index = before ? clamp(before - oldest_id, 0, length(messages)) : length(messages)
	var/list/history = list()
	var/older_before
	if(is_group && length(viewer.blocked_accounts))
		for(var/index = last_index; index >= 1; index--)
			var/list/message = messages[index]
			if(!can_read_message(viewer, message))
				continue
			if(length(history) == INCREW_HISTORY_SIZE)
				var/list/oldest = history[length(history)]
				older_before = oldest["id"]
				break
			history += list(message)
		reverse_range(history)
	else if(last_index)
		var/start_index = max(1, last_index - INCREW_HISTORY_SIZE + 1)
		history = messages.Copy(start_index, last_index + 1)
		if(start_index > 1)
			older_before = oldest_id + start_index - 1

	return list(
		"chat_id" = UID(),
		"chat_members" = member_rows,
		"messages" = history,
		"older_before" = older_before,
		"showing_latest" = !before,
		"read_through" = !before ? last_message_id : null,
	)
