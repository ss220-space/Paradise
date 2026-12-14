/datum/computer_file/program/mule_control
	filename = "mule_control"
	filedesc = "Боты снабжения"
	extended_desc = "Поиск ботов снабжения и управление доставкой."
	program_icon = "truck"
	tgui_id = "NtosMuleControl"
	can_run_on_flags = PROGRAM_PDA
	program_flags = PROGRAM_REQUIRES_NTNET | PROGRAM_ON_NTNET_STORE
	download_access = list(ACCESS_CARGO_BOT)
	size = 3
	/// Radio registered for the lifetime of the running program.
	var/obj/item/integrated_radio/mule/ntos/radio

/datum/computer_file/program/mule_control/on_made_active_program(mob/user)
	. = ..()
	if(QDELETED(radio))
		radio = new(computer)
		radio.send_command("bot_status")

/datum/computer_file/program/mule_control/kill_program(mob/user)
	. = ..()
	if(.)
		QDEL_NULL(radio)

/datum/computer_file/program/mule_control/Destroy()
	QDEL_NULL(radio)
	return ..()

/datum/computer_file/program/mule_control/ui_data(mob/user)
	var/list/data = list()
	if(QDELETED(radio))
		return data
	var/list/bots = list()
	for(var/uid, bot_name in radio.discovered)
		var/mob/living/simple_animal/bot/mulebot/bot = locateUID(uid)
		if(istype(bot) && !QDELETED(bot) && bot.loc)
			bots += list(list("uid" = uid, "name" = bot_name))
		else if(uid == radio.selected_uid)
			radio.selected_uid = null
			radio.botstatus = null
	data["bots"] = bots
	if(radio.selected_uid)
		data["selected"] = radio.selected_uid
		data["status"] = radio.botstatus
	return data

/// Recheck the live session, including after the beacon picker yields.
/datum/computer_file/program/mule_control/proc/can_control(datum/tgui/ui, datum/ui_state/state)
	return !QDELETED(computer) && !QDELETED(radio) && radio.loc == computer && computer.active_program == src && !QDELETED(ui) && ui.src_object == computer && isliving(ui.user) && computer.enabled && computer.screen_on && computer.ui_status(ui.user, state) == UI_INTERACTIVE && computer.get_ntnet_status() && can_run(ui.user)

/datum/computer_file/program/mule_control/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!islist(params) || !can_control(ui, state))
		return FALSE
	if(action == "back")
		if(!radio.selected_uid || params["uid"] != radio.selected_uid)
			return FALSE
		radio.selected_uid = null
		radio.botstatus = null
		return TRUE
	if(action == "scan" && !radio.selected_uid)
		radio.discovered.Cut()
		radio.send_command("bot_status")
		return TRUE

	var/uid = params["uid"]
	if(!istext(uid) || !radio.discovered[uid])
		return FALSE
	var/mob/living/simple_animal/bot/mulebot/bot = locateUID(uid)
	if(!istype(bot) || QDELETED(bot) || !bot.loc)
		return FALSE
	if(action == "select" && !radio.selected_uid)
		radio.selected_uid = uid
		radio.botstatus = null
		radio.send_command("bot_status", bot)
		return TRUE
	if(uid != radio.selected_uid)
		return FALSE
	switch(action)
		if("start", "stop", "home", "unload")
			radio.send_command(action, bot)
		if("autoret", "autopick")
			var/value = params["value"]
			if(value != "0" && value != "1")
				return FALSE
			radio.send_command(action, bot, "value", value)
		if("target")
			if(!length(GLOB.deliverybeacons) || !length(GLOB.deliverybeacontags))
				return FALSE
			var/destination = tgui_input_list(ui.user, "Выберите пункт назначения", "Бот [bot.suffix]", GLOB.deliverybeacontags, bot.destination)
			if(!can_control(ui, state) || uid != radio.selected_uid || QDELETED(bot) || !bot.loc || !istext(destination) || !(destination in GLOB.deliverybeacontags))
				return FALSE
			radio.send_command("target", bot, "destination", destination)
		else
			return FALSE
	if(!QDELETED(bot))
		radio.send_command("bot_status", bot)
	return TRUE

/obj/item/integrated_radio/mule/ntos
	/// Names indexed by UID so the radio never retains deleted bots.
	var/list/discovered = list()
	/// Selected responder, or null on the scan screen.
	var/selected_uid

// Only the program may dispatch commands from this receiver.
/obj/item/integrated_radio/mule/ntos/Topic(href, href_list)
	return FALSE

/// Send a filtered request, allowing only status queries to be broadcast.
/obj/item/integrated_radio/mule/ntos/proc/send_command(command, mob/living/simple_animal/bot/mulebot/bot, key, value)
	if(command != "bot_status" && QDELETED(bot))
		return
	post_signal(control_freq, "command", command, "active", bot, key, value, s_filter = bot_filter)

/obj/item/integrated_radio/mule/ntos/receive_signal(datum/signal/signal)
	var/obj/machinery/bot_core/core = signal.source
	if(!istype(core) || signal.data["type"] != bot_type)
		return
	var/mob/living/simple_animal/bot/mulebot/bot = core.owner
	if(!istype(bot) || QDELETED(bot) || bot.bot_core != core)
		return
	var/uid = bot.UID()
	discovered[uid] = bot.name
	if(uid != selected_uid)
		return
	var/area/location = signal.data["loca"]
	var/atom/cargo = signal.data["load"]
	botstatus = list(
		"location" = location?.name,
		"load" = cargo?.name,
		"mode" = signal.data["mode"],
		"power" = signal.data["powr"],
		"home" = signal.data["home"],
		"dest" = signal.data["dest"],
		"retn" = signal.data["retn"],
		"pick" = signal.data["pick"],
	)
