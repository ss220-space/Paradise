GLOBAL_LIST_EMPTY(message_servers)

/datum/data_pda_msg
	var/recipient = "Не указан" //name of the person
	var/sender = "Не указан" //name of the sender
	var/message = "Пустое сообщение" //transferred message

/datum/data_pda_msg/New(param_rec = "", param_sender = "", param_message = "")

	if(param_rec)
		recipient = param_rec
	if(param_sender)
		sender = param_sender
	if(param_message)
		message = param_message

/datum/data_rc_msg
	var/rec_dpt = "Не указан" //name of the person
	var/send_dpt = "Не указан" //name of the sender
	var/message = "Пустое сообщение" //transferred message
	var/stamp = "Без печати"
	var/id_auth = "Без подтверждения"
	var/priority = "Обычный"

/datum/data_rc_msg/New(param_rec = "", param_sender = "", param_message = "", param_stamp = "", param_id_auth = "", param_priority)
	if(param_rec)
		rec_dpt = param_rec
	if(param_sender)
		send_dpt = param_sender
	if(param_message)
		message = param_message
	if(param_stamp)
		stamp = param_stamp
	if(param_id_auth)
		id_auth = param_id_auth
	if(param_priority)
		switch(param_priority)
			if(1)
				priority = "Обычный"
			if(2)
				priority = "Высокий"
			if(3)
				priority = "Экстренный"
			else
				priority = "Не определён"

/obj/machinery/message_server
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "server"
	name = "Messaging Server"
	desc = "Сервер, обеспечивающий передачу сообщений между КПК и консолями запросов."
	density = TRUE
	anchored = TRUE
	idle_power_usage = 10
	active_power_usage = 100

	var/list/datum/data_pda_msg/pda_msgs = list()
	var/list/datum/data_rc_msg/rc_msgs = list()
	var/active = 1
	var/decryptkey = "password"

/// Returns the six default Russian case forms.
/obj/machinery/message_server/get_ru_names()
	return alist(
		NOMINATIVE = "сервер сообщений",
		GENITIVE = "сервера сообщений",
		DATIVE = "серверу сообщений",
		ACCUSATIVE = "сервер сообщений",
		INSTRUMENTAL = "сервером сообщений",
		PREPOSITIONAL = "сервере сообщений",
	)

/obj/machinery/message_server/Initialize(mapload)
	. = ..()
	GLOB.message_servers += src
	decryptkey = GenerateKey()
	send_pda_message("System Administrator", "system", "Это автоматическое сообщение. Система обмена сообщениями работает исправно.")

/obj/machinery/message_server/Destroy(force)
	GLOB.message_servers -= src
	QDEL_LIST(pda_msgs)
	QDEL_LIST(rc_msgs)
	return ..()

/obj/machinery/message_server/process()
	//if(decryptkey == "password")
	//	decryptkey = generateKey()
	if(active && (stat & (BROKEN|NOPOWER)))
		active = FALSE
		update_icon(UPDATE_ICON_STATE)
		return
	if(prob(3))
		playsound(loc, SFX_COMPUTER_AMBIENCE, 50, TRUE)

/obj/machinery/message_server/proc/send_pda_message(recipient = "", sender = "", message = "")
	pda_msgs += new/datum/data_pda_msg(recipient,sender,message)

/obj/machinery/message_server/proc/send_rc_message(recipient = "", sender = "", message = "", stamp = "", id_auth = "", priority = 1)
	rc_msgs += new/datum/data_rc_msg(recipient,sender,message,stamp,id_auth)
	var/authmsg = "[message]"
	if(id_auth)
		authmsg += " - [id_auth]"
	if(stamp)
		authmsg += " - [stamp]"
	for(var/C in GLOB.allRequestConsoles)
		var/obj/machinery/requests_console/RC = C
		if(ckey(RC.department) == ckey(recipient))
			if(RC.inoperable())
				RC.message_log += "Message lost due to console failure. Please contact [station_name()]'s system administrator or AI for technical assistance."
				continue
			if(RC.newmessagepriority < priority)
				RC.newmessagepriority = priority
				RC.update_icon(UPDATE_OVERLAYS)
			var/rendered_message = null
			switch(priority)
				if(2)
					if(!RC.silent)
						playsound(RC.loc, 'sound/machines/twobeep.ogg', 50, TRUE)
						RC.atom_say("Срочное сообщение от [sender]")
					rendered_message = "Сообщение высокого приоритета от [sender]: [authmsg]"
				else
					if(!RC.silent)
						playsound(RC.loc, 'sound/machines/twobeep.ogg', 50, TRUE)
						RC.atom_say("Сообщение от [sender]")
					rendered_message = "Сообщение от [sender]: [authmsg]"
			if(!isnull(rendered_message))
				RC.write_to_message_log(rendered_message)

/obj/machinery/message_server/attack_hand(user)
//	to_chat(user, span_notice("There seem to be some parts missing from this server. They should arrive on the station in a few days, give or take a few CentComm delays."))
	if(..())
		return TRUE
	add_fingerprint(user)
	to_chat(user, "Вы [active ? "отключаете" : "включаете"] передачу сообщений КПК.")
	active = !active
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/message_server/update_icon_state()
	if((stat & (BROKEN|NOPOWER)))
		icon_state = "server_nopower"
	else if(!active)
		icon_state = "server_off"
	else
		icon_state = "server_on"

/proc/find_pda_server()
	if(GLOB.message_servers)
		for(var/obj/machinery/message_server/check in GLOB.message_servers)
			if(check.active)
				return check

/obj/machinery/blackbox_recorder
	icon_state = "blackbox"
	name = "Blackbox Recorder"
	desc = "Стационарный регистратор данных станции."
	density = TRUE
	anchored = TRUE
	idle_power_usage = 10
	active_power_usage = 100


/// Returns the six default Russian case forms.
/obj/machinery/blackbox_recorder/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный ящик",
		GENITIVE = "чёрного ящика",
		DATIVE = "чёрному ящику",
		ACCUSATIVE = "чёрный ящик",
		INSTRUMENTAL = "чёрным ящиком",
		PREPOSITIONAL = "чёрном ящике",
	)
