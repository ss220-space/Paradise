/datum/computer_file/program/raingor_bank
	filename = "raingorbank"
	filedesc = "Raingor Interstellar Bank"
	extended_desc = "Баланс, история операций, переводы и подписки."
	downloader_category = PROGRAM_CATEGORY_SERVICE
	program_icon = "university"
	tgui_id = "NtosBank"
	can_run_on_flags = PROGRAM_PDA
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	size = 3
	/// The last ID authorizes viewing even after ejection, as on the original PDA.
	var/last_login_name
	/// Current bank screen.
	var/page = "main"
	/// Single-use action sequence for this installation.
	var/revision = 0
	/// Slot and imprint associated with the most recent view.
	var/view_identity

/datum/computer_file/program/raingor_bank/on_made_active_program(mob/user)
	. = ..()
	page = "main"
	revision++

/// Bind actions to the current slot, remembered login and PDA owner.
/datum/computer_file/program/raingor_bank/proc/refresh_session()
	var/obj/item/card/id/card = computer.stored_id
	if(card && card.loc == computer)
		last_login_name = card.registered_name
	var/datum/money_account/viewed = get_account_with_name(last_login_name)
	var/identity = "[computer.UID()]-[computer.id_slot_revision]-[card?.UID()]-[viewed?.UID()]-[computer.saved_identification]"
	if(view_identity != identity)
		view_identity = identity
		page = "main"
		revision++
	return viewed

/datum/computer_file/program/raingor_bank/ui_data(mob/user)
	var/datum/money_account/viewed = refresh_session()
	var/list/bank = list("loginState" = list("logged_in" = !!viewed), "page" = page, "token" = "[UID()]-[revision]")
	if(viewed)
		rib_fill_data(bank, viewed)
	return list("bank" = bank, "PC_bank_back" = page != "main" ? bank["token"] : null)

/datum/computer_file/program/raingor_bank/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(computer.active_program != src || ui.src_object != computer || !islist(params) || !isliving(ui.user))
		return FALSE
	var/datum/money_account/viewed = refresh_session()
	if(!viewed || params["token"] != "[UID()]-[revision]")
		return FALSE
	revision++
	switch(action)
		if("login_logout")
			last_login_name = null
			page = "main"
			return TRUE
		if("bank_page")
			var/section = params["page"]
			if(section in list("main", "transfer", "subscriptions", "about"))
				page = section
			return TRUE

	// Debits and contracts deliberately follow the imprint, independently of the displayed ID.
	var/datum/money_account/owner = get_account_with_name(computer.saved_identification)
	if(!owner || owner.suspended)
		to_chat(ui.user, span_warning("Счёт владельца КПК недоступен."))
		return TRUE
	if(action == "transfer" && page == "transfer")
		var/target = params["target"]
		var/amount = params["amount"]
		var/purpose = params["purpose"]
		if(!istext(target) || !IS_FINITE(amount) || amount <= 0 || !istext(purpose) || length_char(purpose) > MAX_MESSAGE_LEN)
			return TRUE
		var/datum/money_account/recipient = get_account_with_name(target)
		if(!recipient || recipient.suspended || recipient == viewed || recipient == owner)
			return TRUE
		purpose = html_encode(purpose)
		if(owner.charge(amount, recipient, purpose, "Терминал Raingor Interstellar Banking №[rand(111, 333)]", target, purpose, owner.owner_name))
			page = "main"
		else
			to_chat(ui.user, span_warning("Не удалось выполнить перевод."))
		return TRUE

	var/sub_uid = action == "add_subscription" ? params["available_subscription_uid"] : params["uid"]
	if(page != "subscriptions" || !istext(sub_uid))
		return TRUE
	for(var/key, value in GLOB.all_subscriptions)
		var/datum/economy_process/subscription/service = value
		if(service.UID() != sub_uid || service.recipient_account == owner)
			continue
		var/datum/weakref/link = WEAKREF(service)
		var/active = (link in owner.subscriptions)
		var/paused = (link in owner.possible_resubscriptions)
		switch(action)
			if("add_subscription")
				if(!active && !paused && !service.secure)
					service.sub(owner)
			if("cancel_subscription")
				if(active)
					service.unsub(owner)
			if("resume_subscription")
				if(paused && !active)
					service.sub(owner)
		break
	return TRUE
