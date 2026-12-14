/datum/computer_file/program/secbot_control
	filename = "secbot_control"
	filedesc = "Боты СБ"
	extended_desc = "Поиск, вызов и управление патрулированием ботов СБ."
	downloader_category = PROGRAM_CATEGORY_SECURITY
	program_icon = "rss"
	tgui_id = "NtosSecbotControl"
	can_run_on_flags = PROGRAM_PDA
	program_flags = PROGRAM_REQUIRES_NTNET | PROGRAM_ON_NTNET_STORE
	download_access = list(ACCESS_SECURITY)
	size = 3
	/// Radio endpoint owned by this running program.
	var/obj/item/integrated_radio/beepsky/ntos/radio

/datum/computer_file/program/secbot_control/on_made_active_program(mob/user)
	. = ..()
	if(QDELETED(radio))
		radio = new(computer)
	radio.selected_uid = null
	radio.botstatus = null
	radio.scan()

/datum/computer_file/program/secbot_control/kill_program(mob/user)
	QDEL_NULL(radio)
	return ..()

/datum/computer_file/program/secbot_control/Destroy()
	QDEL_NULL(radio)
	return ..()

/// Check the host and program permissions before exposing radio data or sending commands.
/datum/computer_file/program/secbot_control/proc/can_control(mob/user)
	return !QDELETED(computer) && computer.active_program == src && computer.enabled && computer.screen_on && computer.get_ntnet_status() && !QDELETED(radio) && radio.loc == computer && can_run(user)

/datum/computer_file/program/secbot_control/ui_data(mob/user)
	var/list/bots = list()
	var/list/data = list("bots" = bots)
	if(!can_control(user))
		return data

	var/mob/living/simple_animal/bot/secbot/selected = radio.find_bot(radio.selected_uid)
	if(selected)
		data["active"] = list("uid" = radio.selected_uid, "name" = selected.name)
		if(radio.botstatus)
			data["location"] = radio.botstatus["location"]
			data["mode"] = radio.botstatus["mode"]
		return data

	radio.selected_uid = null
	for(var/bot_uid in radio.botlist)
		var/mob/living/simple_animal/bot/secbot/bot = radio.find_bot(bot_uid)
		if(bot)
			bots += list(list("uid" = bot_uid, "name" = bot.name))
	return data

/datum/computer_file/program/secbot_control/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!islist(params) || ui.src_object != computer || !isliving(ui.user) || !can_control(ui.user) || computer.ui_status(ui.user, state) != UI_INTERACTIVE)
		return FALSE
	if(action == "Rescan" && !radio.selected_uid)
		radio.scan()
		return TRUE

	var/bot_uid = params["uid"]
	var/mob/living/simple_animal/bot/secbot/bot = radio.find_bot(bot_uid)
	if(!bot)
		return FALSE
	if(action == "AccessBot" && !radio.selected_uid)
		radio.selected_uid = bot_uid
	else if(bot_uid != radio.selected_uid)
		return FALSE
	else
		switch(action)
			if("Back")
				radio.selected_uid = null
				radio.botstatus = null
				return TRUE
			if("Go", "Stop")
				radio.post_signal(radio.control_freq, "command", lowertext(action), "active", bot, s_filter = radio.bot_filter)
			if("Summon")
				var/turf/destination = get_turf(computer)
				if(!destination)
					return FALSE
				radio.post_signal(radio.control_freq, "command", "summon", "active", bot, "target", destination, "useraccess", computer.GetAccess(), "user", ui.user, s_filter = radio.bot_filter)
			else
				return FALSE
	radio.botstatus = null
	radio.post_signal(radio.control_freq, "command", "bot_status", "active", bot, s_filter = radio.bot_filter)
	return TRUE

/obj/item/integrated_radio/beepsky/ntos
	/// UID of the selected responder in the current scan.
	var/selected_uid

// Only the program may dispatch commands. The cartridge Topic assumes a legacy PDA.
/obj/item/integrated_radio/beepsky/ntos/Topic(href, href_list)
	return

/obj/item/integrated_radio/beepsky/ntos/Destroy()
	botlist = null
	botstatus = null
	return ..()

/// Start a fresh discovery round on the security bot channel.
/obj/item/integrated_radio/beepsky/ntos/proc/scan()
	botlist = list()
	post_signal(control_freq, "command", "bot_status", s_filter = bot_filter)

/// Resolve only security bots that answered this radio.
/obj/item/integrated_radio/beepsky/ntos/proc/find_bot(bot_uid)
	if(!istext(bot_uid))
		return null
	var/datum/weakref/bot_ref = botlist[bot_uid]
	var/mob/living/simple_animal/bot/secbot/bot = bot_ref?.resolve()
	if(istype(bot) && bot.loc && bot.bot_type == bot_type)
		return bot

/obj/item/integrated_radio/beepsky/ntos/receive_signal(datum/signal/signal)
	var/obj/machinery/bot_core/core = signal.source
	if(!istype(core) || signal.data["type"] != bot_type || !botlist)
		return
	var/mob/living/simple_animal/bot/secbot/bot = core.owner
	if(!istype(bot) || QDELETED(bot) || bot.bot_type != bot_type)
		return
	var/bot_uid = bot.UID()
	botlist[bot_uid] = WEAKREF(bot)
	if(selected_uid == bot_uid)
		var/area/location = signal.data["loca"]
		botstatus = list("location" = location?.name, "mode" = signal.data["mode"])
