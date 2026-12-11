/**
 * An InCrew profile backed by a station money account.
 *
 * Chats, unread counts, blocks, and cooldowns follow the account across PDAs.
 */
/datum/messenger_account
	/// Money account used as the profile's identity and billing account.
	var/datum/money_account/owner
	/// Chats in which this profile is a member.
	var/list/chats = list()
	/// Other profile -> private chat.
	var/list/private_chats
	/// Chat -> unread count.
	var/list/unread_chats
	/// Account UID -> name. Kept for chat history.
	var/list/blocked_accounts
	/// Call in which the profile currently participates, if any.
	var/datum/increw_call/active_call
	/// Registered browser asset for the account portrait.
	var/portrait_asset
	/// Minimum time between outgoing calls.
	COOLDOWN_DECLARE(call_cooldown)
	/// Minimum time between successful message submissions.
	COOLDOWN_DECLARE(message_cooldown)
	/// Minimum time between successful group creations.
	COOLDOWN_DECLARE(group_cooldown)
	/// Retry delay for profiles whose portrait is not in the station records yet.
	COOLDOWN_DECLARE(photo_retry)

/datum/messenger_account/New(datum/money_account/owner)
	src.owner = owner
	return ..()

/datum/messenger_account/Destroy()
	active_call?.remove_member(src)
	for(var/datum/messenger_chat/chat as anything in chats)
		if(!chat.is_group || chat.owner == src)
			qdel(chat)
		else
			chat.remove_member(src)
	private_chats = null
	owner = null
	return ..()

/// Adds the portrait to the assets needed by this UI update and returns its URL.
/datum/messenger_account/proc/get_photo_url(list/photo_assets)
	if(!portrait_asset && COOLDOWN_FINISHED(src, photo_retry))
		COOLDOWN_START(src, photo_retry, INCREW_PHOTO_RETRY)
		var/datum/data/record/record = GLOB.data_core.find_general_record_by_name(owner.owner_name)
		if(record?.fields["photo"])
			var/icon/portrait = icon(record.fields["photo"], dir = SOUTH)
			var/list/resource = generate_and_hash_rsc_file(portrait)
			portrait_asset = "[resource[3]].png"
			if(!SSassets.cache[portrait_asset])
				SSassets.transport.register_asset(portrait_asset, resource[1], resource[2])

	if(!portrait_asset)
		return null
	photo_assets[portrait_asset] = SSassets.cache[portrait_asset]
	return SSassets.transport.get_asset_url(portrait_asset)

/// Builds the compact TGUI row for this profile.
/datum/messenger_account/proc/get_ui_data(list/photo_assets)
	return list(
		"id" = owner.UID(),
		"name" = owner.owner_name,
		"photo" = get_photo_url(photo_assets),
	)

/// Checks this profile's block list for a money account.
/datum/messenger_account/proc/blocks(datum/money_account/account)
	return length(blocked_accounts) && (account?.UID() in blocked_accounts)

/// Checks whether this account currently has an active InCrew Plus membership.
/datum/messenger_account/proc/has_increw_plus()
	var/datum/economy_process/subscription/increw_plus/plan = get_increw_plus_subscription()
	return !QDELETED(plan) && !!plan.subscriber_accounts[owner]

/// Checks whether neither profile has blocked the other.
/datum/messenger_account/proc/can_contact(datum/messenger_account/other)
	return !blocks(other.owner) && !other.blocks(owner)

/// Checks whether the card identifies this profile's money account.
/datum/messenger_account/proc/matches_card(obj/item/card/id/card)
	return card && card.associated_account_number == owner.account_number && card.registered_name == owner.owner_name

/// Records an unread player message, including messages received while offline.
/datum/messenger_account/proc/mark_unread(datum/messenger_chat/chat)
	LAZYSET(unread_chats, chat, (unread_chats?[chat] || 0) + 1)
