GLOBAL_LIST_INIT(increw_call_ringtones, list(
	INCREW_DEFAULT_CALL_RINGTONE = 'sound/misc/guitar_rifs/skeleton_guitar_riff.ogg',
	"Гитарный рифф №2" = 'sound/misc/guitar_rifs/guitar_riff_2.ogg',
	"Гитарный рифф №4" = 'sound/misc/guitar_rifs/guitar_riff_4.ogg',
))

/// Durations in deciseconds for shared uploads, keyed by their unique display names.
GLOBAL_LIST_EMPTY(increw_call_ringtone_durations)

GLOBAL_LIST_INIT(increw_message_sounds, list(
	INCREW_DEFAULT_MESSAGE_SOUND = 'sound/machines/twobeep_high.ogg',
	"Ретро-джингл" = 'sound/effects/achievement/beeps_jingle.ogg',
	"Колокольчики" = 'sound/effects/achievement/glockenspiel_ping.ogg',
	"Фанфара" = 'sound/effects/achievement/tada_fanfare.ogg',
	"Пианино" = 'sound/effects/piano_hit.ogg',
	"Терминал" = 'sound/machines/terminal_processing.ogg',
	"Аркада" = 'sound/items/PDA/mario_1up.ogg',
))

/// Checks whether any operational telecomms core reaches the device's z-level.
/proc/increw_has_coverage(atom/device)
	var/turf/position = get_turf(device)
	if(!position)
		return FALSE
	for(var/obj/machinery/tcomms/core/core in GLOB.tcomms_machines)
		if(core.zlevel_reachable(position.z))
			return TRUE
	return FALSE

/// PDA client for the account-based InCrew messaging service.
/datum/data/pda/app/increw
	name = "InCrew"
	icon = "comments"
	notify_icon = "comments"
	template = "pda_raingor_messenger"

	/// Chat open on this PDA.
	var/datum/weakref/selected_chat_ref
	/// Exclusive ID for the currently selected history page.
	var/history_before
	/// Most recent contact picker result for this PDA.
	var/list/contact_search
	/// Whether the public group catalogue is being viewed.
	var/show_public_groups = FALSE
	/// Call participant currently attached to this PDA.
	var/datum/increw_call_member/call_member
	/// Signed-in profile, retained on the PDA after the ID is removed.
	var/datum/weakref/login_profile
	/// Prevents automatic sign-in after the user explicitly logs out.
	var/login_paused = FALSE
	/// Latest composer request ID and whether the message was sent.
	var/list/message_result
	/// Selected ringtone for incoming calls on this PDA.
	var/call_ringtone = INCREW_DEFAULT_CALL_RINGTONE
	/// Per-device OGG override assigned through VV. Null restores the user's selection.
	var/admin_call_ringtone
	/// Uploaded file duration in deciseconds, measured once when assigned.
	var/admin_call_ringtone_duration
	/// Selected notification sound for incoming messages on this PDA.
	var/message_sound = INCREW_DEFAULT_MESSAGE_SOUND

/// Measures an uploaded OGG in deciseconds, returning null if it cannot be read.
/proc/measure_increw_ringtone(sound_file, datum/owner)
	if(!isfile(sound_file) || !IS_OGG_FILE(sound_file))
		return null
	// Rust needs a filesystem path. Never cache durations by the uploaded filename.
	var/path = "tmp/increw_[owner.UID()].ogg"
	if(!fcopy(sound_file, path))
		return null
	var/duration
	try
		duration = RUSTLIB_CALL(sound_len, path)
	catch
		fdel(path)
		return null
	fdel(path)
	return isnum(duration) && duration > 0 ? duration : null

/datum/data/pda/app/increw/vv_edit_var(var_name, var_value)
	if(var_name != NAMEOF(src, admin_call_ringtone))
		return ..()
	var/duration
	if(!isnull(var_value))
		duration = measure_increw_ringtone(var_value, src)
		if(!duration)
			return FALSE
	. = ..()
	if(.)
		admin_call_ringtone_duration = duration

/datum/data/pda/app/increw/Destroy()
	clear_login()
	return ..()

/datum/data/pda/app/increw/stop()
	open_chat(null)
	return ..()

/// Signs the character into their personal InCrew account on their issued PDA.
/datum/data/pda/app/increw/proc/sign_in_at_spawn(mob/living/carbon/human/user)
	if(pda.loc != user || login_profile || login_paused)
		return
	var/datum/money_account/account = user.mind?.initial_account
	if(QDELETED(account))
		return
	login_profile = WEAKREF(account.get_messenger_profile())

/// Resolves or signs in the profile when the PDA is held by the given character.
/datum/data/pda/app/increw/proc/get_profile(mob/user, manual_login = FALSE)
	if(!isliving(user) || pda.loc != user)
		return null
	return resolve_device_profile(manual_login)

/// Resolves the PDA's account for delivery even when nobody is holding the device.
/datum/data/pda/app/increw/proc/resolve_device_profile(manual_login = FALSE)
	if(login_paused && !manual_login)
		return null

	var/datum/messenger_account/profile = login_profile?.resolve()

	var/obj/item/card/id/card = pda.id
	if(!card || card.loc != pda)
		return profile
	if(!card.associated_account_number || !card.registered_name)
		if(!manual_login)
			clear_login()
		return null
	if(profile?.matches_card(card))
		return profile

	var/datum/money_account/account = attempt_account_access_nosec(card.associated_account_number)
	if(QDELETED(account) || account.owner_name != card.registered_name)
		if(!manual_login)
			clear_login()
		return null

	clear_login()
	profile = account.get_messenger_profile()
	login_profile = WEAKREF(profile)
	return profile

/datum/data/pda/app/increw/proc/clear_login()
	login_profile = null
	login_paused = FALSE
	message_result = null
	if(call_member)
		call_member.call_session.remove_member(call_member.profile)
	open_chat(null)

/// Checks whether an existing call participant can still use this PDA.
/datum/data/pda/app/increw/proc/is_signed_in_as(datum/messenger_account/profile)
	if(login_paused || login_profile?.resolve() != profile)
		return FALSE
	var/obj/item/card/id/card = pda.id
	return card?.loc != pda || profile.matches_card(card)

/datum/data/pda/app/increw/update_ui(mob/user, list/data)
	var/datum/messenger_account/profile = get_profile(user)
	var/can_sync = profile && find_pda_server(require_power = TRUE) && increw_has_coverage(pda)
	if(pda.loc == user)
		refresh_alert(profile, can_sync)
	data["can_login"] = !!profile
	var/obj/item/card/id/card = pda.id
	data["can_sign_in"] = login_paused && pda.loc == user && card?.loc == pda && card.associated_account_number && card.registered_name
	data["active_chat"] = null
	data["public_groups"] = null
	data["call"] = null
	data["contact_search"] = null
	data["can_sync"] = can_sync
	if(!profile)
		data["owner_messenger_account"] = null
		data["chats"] = null
		data["blocked_contacts"] = null
		return

	var/list/photo_assets = list()
	data["owner_messenger_account"] = profile.get_ui_data(photo_assets)
	data["ringtone"] = call_ringtone
	data["ringtone_options"] = assoc_to_keys(GLOB.increw_call_ringtones)
	data["message_sound"] = message_sound
	data["message_sound_options"] = assoc_to_keys(GLOB.increw_message_sounds)
	var/datum/economy_process/subscription/increw_plus/plan = get_increw_plus_subscription()
	var/has_plus = profile.has_increw_plus()
	data["plus"] = list(
		"active" = has_plus,
		"available" = !QDELETED(plan) && !QDELETED(plan.recipient_account) && !plan.recipient_account.suspended && profile.owner != plan.recipient_account,
		"cost" = plan?.cost || INCREW_PLUS_COST,
		"minutes" = (plan?.interval || INCREW_PLUS_INTERVAL) / (1 MINUTES),
		"message_interval" = INCREW_PLUS_MESSAGE_COOLDOWN / (1 SECONDS),
		"base_message_interval" = INCREW_MESSAGE_COOLDOWN / (1 SECONDS),
	)
	data["contact_search"] = contact_search
	data["message_result"] = message_result
	var/list/blocked_contacts = list()
	for(var/account_id, account_name in profile.blocked_accounts)
		blocked_contacts += list(list("id" = account_id, "name" = account_name))
	data["blocked_contacts"] = blocked_contacts
	data["max_group_members"] = INCREW_MAX_GROUP_MEMBERS
	data["call_busy"] = !!profile.active_call
	if(call_member?.profile == profile && call_member.can_control(user))
		data["call"] = call_member.call_session.get_ui_data(call_member)

	var/list/chats = list()
	data["chats"] = chats
	if(can_sync)
		for(var/datum/messenger_chat/chat as anything in profile.chats)
			if(chat.is_visible_to(profile))
				chats += list(chat.get_summary(profile, photo_assets))

		if(show_public_groups && has_plus)
			var/list/public_groups = list()
			for(var/datum/messenger_chat/chat as anything in GLOB.increw_public_groups)
				public_groups += list(chat.get_summary(profile, photo_assets, include_preview = FALSE))
			data["public_groups"] = public_groups

		var/datum/messenger_chat/selected_chat = selected_chat_ref?.resolve()
		if(selected_chat?.is_visible_to(profile))
			if(history_before && history_before <= selected_chat.oldest_message_id())
				history_before = null
			data["active_chat"] = selected_chat.get_details(profile, history_before, photo_assets)

	var/client/client = user.client
	if(client && length(photo_assets) && SSassets.transport.send_assets(client, photo_assets))
		client.browse_queue_flush()

/datum/data/pda/app/increw/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE

	if(action == "sign_in")
		if(!login_paused)
			return FALSE
		if(!get_profile(ui.user, manual_login = TRUE))
			to_chat(ui.user, span_warning("InCrew: вставьте ID-карту с привязанным личным счётом."))
			return FALSE
		return TRUE

	var/datum/messenger_account/profile = get_profile(ui.user)
	if(!profile)
		return FALSE

	switch(action)
		if("set_increw_ringtone")
			var/ringtone = params["ringtone"]
			if(!pda.can_use(ui.user) || !istext(ringtone) || !(ringtone in GLOB.increw_call_ringtones))
				return FALSE
			call_ringtone = ringtone
			return TRUE
		if("set_increw_message_sound")
			var/sound_name = params["sound"]
			if(!pda.can_use(ui.user) || !istext(sound_name) || !(sound_name in GLOB.increw_message_sounds))
				return FALSE
			message_sound = sound_name
			return TRUE
		if("subscribe_plus")
			if(!pda.can_use(ui.user))
				return FALSE
			var/datum/economy_process/subscription/increw_plus/plan = get_increw_plus_subscription()
			if(QDELETED(plan))
				return FALSE
			return plan.sub(profile.owner)
		if("sign_out")
			clear_login()
			login_paused = TRUE
			refresh_alert(null)
			return TRUE
		if("accept_call", "decline_call", "leave_call", "toggle_call_mic")
			return handle_call_action(action, params["callId"], profile, ui.user)
		if("search_contacts")
			return search_contacts(profile, params)
		if("block_contact")
			var/datum/messenger_account/target = get_target(params["target"])
			if(!target || target == profile || profile.blocks(target.owner))
				return FALSE
			LAZYSET(profile.blocked_accounts, target.owner.UID(), target.owner.owner_name)
			var/datum/messenger_chat/private_chat = profile.private_chats?[target]
			if(private_chat)
				LAZYREMOVE(profile.unread_chats, private_chat)
				LAZYREMOVE(target.unread_chats, private_chat)
				QDEL_NULL(private_chat.active_call)
			return TRUE
		if("unblock_contact")
			var/target_id = params["target"]
			if(!istext(target_id) || !(target_id in profile.blocked_accounts))
				return FALSE
			LAZYREMOVE(profile.blocked_accounts, target_id)
			return TRUE
		if("show_public_groups")
			if(!profile.has_increw_plus())
				return FALSE
			open_chat(null)
			show_public_groups = TRUE
			return TRUE
		if("hide_public_groups")
			show_public_groups = FALSE
			return TRUE
		if("join_public_group")
			return join_public_group(profile, params["chatId"])
		if("create_private_chat")
			var/datum/messenger_account/target = get_target(params["target"])
			if(!target || target == profile || !profile.can_contact(target))
				return FALSE
			var/datum/messenger_chat/existing_chat = profile.private_chats?[target]
			if(existing_chat)
				return open_chat(existing_chat)
			var/datum/messenger_chat/chat = new(null, "Приватный чат с пользователем", null)
			chat.add_member(profile)
			chat.add_member(target)
			LAZYSET(profile.private_chats, target, chat)
			LAZYSET(target.private_chats, profile, chat)
			return open_chat(chat)
		if("create_group_chat")
			if(!profile.has_increw_plus())
				return FALSE
			if(!COOLDOWN_FINISHED(profile, group_cooldown))
				to_chat(ui.user, span_warning("InCrew: подождите перед созданием следующей группы."))
				return FALSE
			var/name = params["name"]
			var/description = params["description"]
			var/public = params["isPublic"]
			var/list/members = params["members"]
			if(!istext(name) || !istext(description) || !islist(members) || length(members) >= INCREW_MAX_GROUP_MEMBERS)
				return FALSE
			if(!isnum(public) || (public != TRUE && public != FALSE))
				return FALSE
			name = trim(name, 81)
			if(!name)
				return FALSE
			var/owned_groups = 0
			for(var/datum/messenger_chat/group as anything in profile.chats)
				if(group.owner == profile)
					owned_groups++
			if(owned_groups >= INCREW_MAX_OWNED_GROUPS)
				to_chat(ui.user, span_warning("InCrew: достигнут лимит созданных групп ([INCREW_MAX_OWNED_GROUPS]). Удалите одну из своих групп, чтобы создать новую."))
				return FALSE
			COOLDOWN_START(profile, group_cooldown, INCREW_GROUP_COOLDOWN)
			var/datum/messenger_chat/chat = new(name, trim(description, 301), profile)
			chat.add_member(profile)
			add_initial_members(chat, profile, members)
			if(public)
				chat.set_public(TRUE)
			return open_chat(chat)
		if("close_chat")
			return open_chat(null)

	var/datum/messenger_chat/chat = resolve_increw_uid(params["chatId"])
	var/can_access_chat = istype(chat) && !QDELETED(chat) && chat.is_visible_to(profile)
	if(action == "send_message")
		var/sent = can_access_chat && send_message(profile, chat, ui.user, params["message"])
		var/request_id = params["requestId"]
		if(istext(request_id) && length(request_id) <= 64)
			message_result = list("id" = request_id, "sent" = sent)
			return TRUE
		return sent
	if(!can_access_chat)
		return FALSE

	switch(action)
		if("start_call")
			return start_call(profile, chat, ui.user)
		if("open_chat")
			return open_chat(chat)
		if("older_messages")
			var/before = params["before"]
			var/current_before = history_before || chat.last_message_id + 1
			if(selected_chat_ref?.resolve() != chat || !isnum(before) || before != round(before) || before <= chat.oldest_message_id() || before >= current_before)
				return FALSE
			history_before = before
			return TRUE
		if("latest_messages")
			if(selected_chat_ref?.resolve() != chat || !history_before)
				return FALSE
			history_before = null
			return TRUE
		if("read_chat")
			if(selected_chat_ref?.resolve() != chat || history_before || !profile.unread_chats?[chat] || params["messageId"] != chat.last_message_id)
				return FALSE
			if(!find_pda_server(require_power = TRUE) || !increw_has_coverage(pda))
				return FALSE
			LAZYREMOVE(profile.unread_chats, chat)
			refresh_alert(profile)
			return TRUE
		if("delete_chat")
			if(!chat.is_group || chat.owner == profile)
				qdel(chat)
				return TRUE
		if("leave_chat")
			if(chat.is_group && chat.owner != profile)
				chat.remove_member(profile)
				chat.add_message("[profile.owner.owner_name] покинул(-а) группу.", event_actor = profile)
				return TRUE
		if("set_group_visibility")
			if(chat.owner == profile)
				return chat.set_public(params["isPublic"])
		if("add_member_to_chat")
			if(chat.owner != profile || length(chat.members) >= INCREW_MAX_GROUP_MEMBERS)
				return FALSE
			var/datum/messenger_account/target = get_target(params["target"])
			if(target && profile.can_contact(target) && chat.add_member(target))
				chat.add_message("[profile.owner.owner_name] добавил(-а) в группу [target.owner.owner_name].", event_actor = profile)
				return TRUE
		if("remove_member_from_chat")
			if(chat.owner != profile)
				return FALSE
			var/datum/money_account/account = get_contact_account(params["target"])
			var/datum/messenger_account/target = account?.messenger_profile
			if(target && target != profile && (target in chat.members))
				chat.remove_member(target)
				chat.add_message("[profile.owner.owner_name] исключил(-а) из группы [target.owner.owner_name].", event_actor = profile)
				return TRUE
	return FALSE

/datum/data/pda/app/increw/proc/send_message(datum/messenger_account/profile, datum/messenger_chat/chat, mob/user, message)
	if(!istext(message))
		return FALSE
	message = trim(message, MAX_MESSAGE_LEN + 1)
	if(!message)
		return FALSE
	if(!COOLDOWN_FINISHED(profile, message_cooldown))
		to_chat(user, span_warning("InCrew: подождите перед отправкой следующего сообщения."))
		return FALSE

	var/obj/machinery/message_server/server = find_pda_server(require_power = TRUE)
	if(!server || !increw_has_coverage(pda))
		to_chat(user, span_warning("InCrew: нет связи с сервером сообщений."))
		return FALSE
	if(!chat.add_message(message, profile))
		return FALSE

	COOLDOWN_START(profile, message_cooldown, profile.has_increw_plus() ? INCREW_PLUS_MESSAGE_COOLDOWN : INCREW_MESSAGE_COOLDOWN)
	var/datum/messenger_account/partner = chat.is_group ? null : chat.get_private_partner(profile)
	var/recipient_name = chat.is_group ? "Группа InCrew: [chat.name]" : partner?.owner.owner_name
	var/encoded_message = html_encode(message)
	server.send_pda_message(html_encode(recipient_name), html_encode(profile.owner.owner_name), encoded_message)
	log_pda("(InCrew) [profile.owner.owner_name] sent \"[encoded_message]\" in [html_encode(chat.get_display_name(profile))]", user)
	notify_message_recipients(profile, chat, encoded_message)
	return TRUE

/datum/data/pda/app/increw/proc/notify_message_recipients(datum/messenger_account/sender, datum/messenger_chat/chat, encoded_message)
	var/list/recipients_by_number = list()
	for(var/datum/messenger_account/recipient as anything in chat.members)
		if(recipient == sender || recipient.blocks(sender.owner) || (chat.is_group && !recipient.has_increw_plus()))
			continue
		recipients_by_number["[recipient.owner.account_number]"] = recipient
		recipient.mark_unread(chat)
	if(!length(recipients_by_number))
		return

	var/title = "InCrew · [html_encode(sender.owner.owner_name)]"
	if(chat.is_group)
		title = "InCrew · [html_encode(chat.name)] · [html_encode(sender.owner.owner_name)]"
	var/notice = "<span class='increw-notification'><strong>НОВОЕ СООБЩЕНИЕ · [title]</strong><br>[encoded_message]</span>"
	for(var/obj/item/pda/target_pda as anything in GLOB.PDAs)
		if(!isliving(target_pda.loc))
			continue
		var/obj/item/card/id/card = target_pda.id
		if(card?.loc == target_pda && !recipients_by_number["[card.associated_account_number]"])
			continue
		var/datum/data/pda/app/increw/device = target_pda.find_program(/datum/data/pda/app/increw)
		var/datum/messenger_account/recipient = device?.get_profile(target_pda.loc)
		if(recipient && recipients_by_number["[recipient.owner.account_number]"] == recipient && increw_has_coverage(target_pda))
			var/sound_name = device.message_sound
			device.notify(notice, sound_file = GLOB.increw_message_sounds[sound_name], ringtone_name = lowertext(sound_name))

/datum/data/pda/app/increw/proc/join_public_group(datum/messenger_account/profile, chat_id)
	if(!profile.has_increw_plus())
		return FALSE
	var/datum/messenger_chat/chat = resolve_increw_uid(chat_id)
	if(!istype(chat) || QDELETED(chat) || !chat.is_public)
		return FALSE
	if(!(profile in chat.members))
		if(length(chat.members) >= INCREW_MAX_GROUP_MEMBERS || !chat.add_member(profile))
			return FALSE
		chat.add_message("[profile.owner.owner_name] вступил(-а) в группу.", event_actor = profile)
	return open_chat(chat)

/datum/data/pda/app/increw/proc/open_chat(datum/messenger_chat/chat)
	selected_chat_ref = WEAKREF(chat)
	history_before = null
	contact_search = null
	show_public_groups = FALSE
	return TRUE

/datum/data/pda/app/increw/proc/search_contacts(datum/messenger_account/profile, list/params)
	var/query = params["query"]
	var/picker = params["picker"]
	var/list/excluded = params["excluded"]
	if(!istext(query) || !istext(picker) || length(picker) > 40 || !islist(excluded) || length(excluded) > INCREW_MAX_GROUP_MEMBERS)
		return FALSE
	query = trim(query, 81)
	if(!query)
		return FALSE

	var/list/matches = list()
	for(var/datum/money_account/account as anything in GLOB.all_money_accounts)
		if(account == profile.owner || QDELETED(account) || !account.owner_name || !findtext(account.owner_name, query))
			continue
		var/datum/messenger_account/target = account.messenger_profile
		if(profile.blocks(account) || target?.blocks(profile.owner))
			continue
		if(params["privateOnly"] && target && profile.private_chats?[target])
			continue
		var/account_id = account.UID()
		if(account_id in excluded)
			continue
		matches += list(list("label" = account.owner_name, "value" = account_id))
		if(length(matches) >= INCREW_MAX_CONTACT_RESULTS)
			break

	contact_search = list("query" = query, "picker" = picker, "matches" = matches)
	return TRUE

/datum/data/pda/app/increw/proc/add_initial_members(datum/messenger_chat/chat, datum/messenger_account/profile, list/members)
	for(var/target_id in members)
		var/datum/messenger_account/target = get_target(target_id)
		if(target && target != profile && profile.can_contact(target))
			chat.add_member(target)

/datum/data/pda/app/increw/proc/get_target(target_id)
	var/datum/money_account/account = get_contact_account(target_id)
	return account?.get_messenger_profile()

/datum/data/pda/app/increw/proc/get_contact_account(target_id)
	var/datum/money_account/account = resolve_increw_uid(target_id)
	if(!istype(account) || QDELETED(account) || !(account in GLOB.all_money_accounts))
		return null
	return account

/datum/data/pda/app/increw/proc/resolve_increw_uid(uid)
	// The Rust lookup expects an unpadded base64url UID for eight bytes.
	var/static/regex/uid_format = regex(@"^[A-Za-z0-9_-]{10}[AEIMQUYcgkosw048]$")
	if(!istext(uid) || length(uid) != 11 || !uid_format.Find(uid))
		return null
	return locateUID(uid)

/// Updates the PDA notification overlay for unread messages and incoming calls.
/datum/data/pda/app/increw/proc/refresh_alert(datum/messenger_account/profile, can_sync = null)
	if(QDELETED(pda))
		return
	var/has_unread = length(profile?.unread_chats)
	if(has_unread && isnull(can_sync))
		can_sync = find_pda_server(require_power = TRUE) && increw_has_coverage(pda)
	if((has_unread && can_sync) || (call_member && call_member.profile == profile && call_member.is_available() && !call_member.accepted && !call_member.quiet))
		if(!(src in pda.notifying_programs))
			pda.notifying_programs += src
			pda.update_icon(UPDATE_OVERLAYS)
	else
		unnotify()

/// Resolves the selected call ringtone using the PDA's sound settings.
/datum/data/pda/app/increw/proc/get_call_ringtone_sound()
	var/sound_file = admin_call_ringtone || GLOB.increw_call_ringtones[call_ringtone] || GLOB.increw_call_ringtones[INCREW_DEFAULT_CALL_RINGTONE]
	return get_sfx(pda.get_ringtone_sound(sound_file))

/datum/data/pda/app/increw/proc/start_call(datum/messenger_account/profile, datum/messenger_chat/chat, mob/user)
	if(!isliving(user) || user.stat == DEAD || !pda.can_use(user) || !user.client)
		return FALSE
	if(!increw_has_coverage(pda))
		to_chat(user, span_warning("InCrew: нет связи."))
		return FALSE
	if(!profile.has_increw_plus())
		return FALSE
	if(call_member && !call_member.is_available())
		call_member.call_session.remove_member(call_member.profile)
	if(call_member || profile.active_call || chat.active_call)
		to_chat(user, span_warning("InCrew: линия занята."))
		return FALSE
	if(!COOLDOWN_FINISHED(profile, call_cooldown))
		to_chat(user, span_warning("InCrew: подождите перед повторным вызовом."))
		return FALSE

	var/list/available_profiles = list()
	for(var/datum/messenger_account/member as anything in chat.members)
		if(member != profile && !member.active_call && profile.can_contact(member))
			available_profiles["[member.owner.account_number]"] = member
	var/list/recipients = list()
	if(length(available_profiles))
		for(var/obj/item/pda/target_pda as anything in GLOB.PDAs)
			if(QDELETED(target_pda))
				continue
			var/obj/item/card/id/card = target_pda.id
			if(card?.loc == target_pda && !available_profiles["[card.associated_account_number]"])
				continue
			var/datum/data/pda/app/increw/target_device = target_pda.find_program(/datum/data/pda/app/increw)
			if(!target_device || target_device.call_member)
				continue
			var/datum/messenger_account/target = target_device.resolve_device_profile()
			if(!target)
				continue
			var/account_number = "[target.owner.account_number]"
			if(available_profiles[account_number] != target || !increw_has_coverage(target_pda))
				continue
			// Prefer a directly held PDA over an unattended copy of the same account.
			var/mob/living/holder = target_pda.loc
			if(!istype(holder) || !holder.client || holder.stat == DEAD)
				if(!recipients[target])
					recipients[target] = target_device
				continue
			recipients[target] = target_device
			available_profiles -= account_number
			if(!length(available_profiles))
				break

	if(!length(recipients))
		to_chat(user, span_warning("InCrew: никто из собеседников сейчас не на связи."))
		return FALSE
	var/frequency = get_increw_call_frequency()
	if(!frequency)
		to_chat(user, span_warning("InCrew: все частоты заняты."))
		return FALSE

	COOLDOWN_START(profile, call_cooldown, INCREW_CALL_COOLDOWN)
	var/datum/increw_call/call_session = new(chat, profile, frequency)
	chat.add_message("[profile.owner.owner_name] начал(-а) звонок.", event_actor = profile)
	call_session.add_member(profile, src, accepted = TRUE)
	for(var/datum/messenger_account/target, target_device in recipients)
		call_session.add_member(target, target_device)
	call_session.ring()
	return TRUE

/datum/data/pda/app/increw/proc/handle_call_action(action, call_id, datum/messenger_account/profile, mob/user)
	if(!call_member || call_member.profile != profile || !call_member.can_control(user))
		return FALSE
	var/datum/increw_call/call_session = call_member.call_session
	if(call_id != call_session.UID())
		return FALSE
	switch(action)
		if("accept_call")
			if(pda.can_use(user))
				return call_session.accept(call_member, user)
		if("decline_call")
			return call_session.decline(call_member)
		if("leave_call")
			if(!call_member.accepted)
				return FALSE
			return call_session.remove_member(profile)
		if("toggle_call_mic")
			var/obj/item/radio/increw/radio = call_member.radio
			if(radio)
				return radio.set_broadcasting(!radio.get_broadcasting())
	return FALSE
