// Allows you to monitor messages that passes the server.
/obj/machinery/computer/message_monitor
	name = "message monitoring console"
	gender = FEMALE
	desc = "Консоль для отслеживания сообщений экипажа, отправляемых через КПК и консоли запросов."
	icon_screen = "comm_logs"
	light_color = LIGHT_COLOR_GREEN
	var/hack_icon = "tcboss"
	var/normal_icon = "comm_logs"
	circuit = /obj/item/circuitboard/message_monitor
	//Server linked to.
	var/obj/machinery/message_server/linkedServer = null
	//Messages - Saves me time if I want to change something.
	var/noserver = span_alert_alt("ВНИМАНИЕ: сервер не обнаружен.")
	var/incorrectkey = span_warning_alt("ОШИБКА: неверный ключ шифрования!")
	var/defaultmsg = span_notice_alt("Добро пожаловать! Выберите действие.")
	var/rebootmsg = span_warning_alt("%$&(�: КриТиЧеСкая %$$@ ОшиБКа // !ПеРеЗаПуСк! &lt;зАгРуЗкА резервного ввода-вывода&gt; — ?ПоДоЖдИтЕ!")
	//Computer properties
	var/screen = 0		// 0 = Main menu, 1 = Message Logs, 2 = Hacked screen, 3 = Custom Message
	var/hacking = 0		// Is it being hacked into by the AI/Cyborg
	var/message = span_notice_alt("Система запущена. Выберите действие.")	// The message that shows on the main menu.
	var/auth = 0 // Are they authenticated?
	var/optioncount = 8
	// Custom Message Properties
	var/customsender = "System Administrator"
	var/obj/item/pda/customrecepient = null
	var/customjob		= "Admin"
	var/custommessage	= "This is a test, please ignore."

/// Returns the six default Russian case forms.
/obj/machinery/computer/message_monitor/get_ru_names()
	return alist(
		NOMINATIVE = "консоль мониторинга сообщений",
		GENITIVE = "консоли мониторинга сообщений",
		DATIVE = "консоли мониторинга сообщений",
		ACCUSATIVE = "консоль мониторинга сообщений",
		INSTRUMENTAL = "консолью мониторинга сообщений",
		PREPOSITIONAL = "консоли мониторинга сообщений",
	)

/obj/machinery/computer/message_monitor/laptop
	name = "message monitor laptop"
	gender = MALE
	icon_state = "laptop"
	icon_keyboard = "seclaptop_key"
	icon_screen = "seclaptop"
	normal_icon = "seclaptop"
	density = FALSE

/obj/machinery/computer/message_monitor/Initialize(mapload)
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/message_monitor/LateInitialize()
	//If the monitor isn't linked to a server, and there's a server available, default it to the first one in the list.
	if(!linkedServer && length(GLOB.message_servers))
		linkedServer = GLOB.message_servers[1]
		RegisterSignal(linkedServer, COMSIG_QDELETING, PROC_REF(unlink_server))

/obj/machinery/computer/message_monitor/proc/unlink_server()
	SIGNAL_HANDLER
	linkedServer = null

/obj/machinery/computer/message_monitor/Destroy(force)
	customrecepient = null
	linkedServer = null
	return ..()

/// Returns the six default Russian case forms.
/obj/machinery/computer/message_monitor/laptop/get_ru_names()
	return alist(
		NOMINATIVE = "ноутбук мониторинга сообщений",
		GENITIVE = "ноутбука мониторинга сообщений",
		DATIVE = "ноутбуку мониторинга сообщений",
		ACCUSATIVE = "ноутбук мониторинга сообщений",
		INSTRUMENTAL = "ноутбуком мониторинга сообщений",
		PREPOSITIONAL = "ноутбуке мониторинга сообщений",
	)

/obj/machinery/computer/message_monitor/screwdriver_act(mob/user, obj/item/I)
	if(obj_flags & EMAGGED) //Stops people from just unscrewing the monitor and putting it back to get the console working again.
		to_chat(user, span_warning("Слишком горячо, чтобы что-либо с этим делать!"))
		return
	return ..()

/obj/machinery/computer/message_monitor/emag_act(mob/user, obj/item/card/emag/emag_card)
	// Will create sparks and print out the console's password. You will then have to wait a while for the console to be back online.
	// It'll take more time if there's more characters in the password..
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	if(!isnull(linkedServer))
		icon_screen = hack_icon // An error screen I made in the computers.dmi
		screen = 2
		do_sparks(5, FALSE, src)
		var/obj/item/paper/monitorkey/monitor_key = new(get_turf(src))
		playsound(loc, 'sound/goonstation/machines/printer_dotmatrix.ogg', 50, TRUE)
		// Will help make emagging the console not so easy to get away with.
		monitor_key.info += "<br><br><span style='color: red;'>�%@%(*$%&(�&?*(%&�/{}</span>"
		update_icon()
		addtimer(CALLBACK(src, PROC_REF(timed_unemag_console)), (length(linkedServer.decryptkey) SECONDS))
		message = rebootmsg
	else if(user)
		to_chat(user, span_notice("На экране появляется сообщение об отсутствии сервера."))
	return TRUE

/obj/machinery/computer/message_monitor/update_icon_state()
	if((obj_flags & EMAGGED) || hacking)
		icon_screen = hack_icon
	else
		icon_screen = normal_icon
	..()

/obj/machinery/computer/message_monitor/attack_hand(mob/user as mob)
	if(..())
		return
	if(stat & (NOPOWER|BROKEN))
		return
	//If the computer is being hacked or is emagged, display the reboot message.
	if(hacking || (obj_flags & EMAGGED))
		message = rebootmsg
	var/dat = "<title>Консоль мониторинга сообщений</title>"
	dat += "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\" />"
	dat += "<body>"
	dat += "<center><h2>Консоль мониторинга сообщений</h2></center><hr>"
	dat += "<center><h4><span style='color: blue;'>[message]</span></h4></center>"

	if(auth)
		dat += "<h4><a href='byond://?src=[UID()];auth=1'><span style='color: green;'>\[Вход выполнен\]</span></a>/"
		dat += " Питание сервера: <a href='byond://?src=[UID()];active=1'>[src.linkedServer && src.linkedServer.active ? "<span style='color: green;'>\[Вкл.\]</span>":"<span style='color: red;'>\[Выкл.\]</span>"]</a></h4>"
	else
		dat += "<h4><a href='byond://?src=[UID()];auth=1'><span style='color: red;'>\[Вход не выполнен\]</span></a>/"
		dat += " Питание сервера: <u>[src.linkedServer && src.linkedServer.active ? "<span style='color: green;'>\[Вкл.\]</span>":"<span style='color: green;'>\[Выкл.\]</span>"]</u></h4>"

	if(hacking || (obj_flags & EMAGGED))
		screen = 2
	else if(!auth || !linkedServer || (linkedServer.stat & (NOPOWER|BROKEN)))
		if(!linkedServer || (linkedServer.stat & (NOPOWER|BROKEN))) message = noserver
		screen = 0

	switch(screen)
		//Main menu
		if(0)
			// = TAB
			var/i = 0
			dat += "<dd><a href='byond://?src=[UID()];find=1'>[++i]. Подключиться к серверу</a></dd>"
			if(auth)
				if(!linkedServer || (linkedServer.stat & (NOPOWER|BROKEN)))
					dat += "<dd><a>ERROR: Server not found!</a><br></dd>"
				else
					dat += "<dd><a href='byond://?src=[UID()];view=1'>[++i]. Журнал сообщений КПК </a><br></dd>"
					dat += "<dd><a href='byond://?src=[UID()];viewr=1'>[++i]. Журнал консолей запросов </a></br></dd>"
					dat += "<dd><a href='byond://?src=[UID()];clear=1'>[++i]. Очистить журнал сообщений КПК</a><br></dd>"
					dat += "<dd><a href='byond://?src=[UID()];clearr=1'>[++i]. Очистить журнал консолей запросов</a><br></dd>"
					dat += "<dd><a href='byond://?src=[UID()];pass=1'>[++i]. Изменить ключ шифрования</a><br></dd>"
					dat += "<dd><a href='byond://?src=[UID()];msg=1'>[++i]. Отправить административное сообщение</a><br></dd>"
			else
				for(var/n = ++i; n <= optioncount; n++)
					dat += "<dd><span style='color: blue;'>[n]. ---------------</span><br></dd>"
			if((isAI(user) || isrobot(user)) && (user.mind.special_role && user.mind.is_original_mob(user)))
				//Malf/Traitor AIs can bruteforce into the system to gain the Key.
				dat += "<dd><a href='byond://?src=[UID()];hack=1'><i><span style='color: red;'>*&@#. Подобрать ключ</span></i></a><br></dd>"
			else
				dat += "<br>"

			//Bottom message
			if(!auth)
				dat += "<br><hr><dd>[span_notice("Авторизуйтесь на сервере для доступа к дополнительным функциям.")]</dd>"
			else
				dat += "<br><hr><dd>[span_warning("Правило № 514 запрещает отправлять сообщения эротического содержания.")]</dd>"

		//Message Logs
		if(1)
			var/index = 0
			//var/recipient = "Unspecified" //name of the person
			//var/sender = "Unspecified" //name of the sender
			//var/message = "Blank" //transferred message
			dat += "<center><a href='byond://?src=[UID()];back=1'>Назад</a> - <a href='byond://?src=[UID()];refresh=1'>Обновить</a></center><hr>"
			dat += "<table border='1' width='100%'><tr><th width = '5%'>X</th><th width='15%'>Отправитель</th><th width='15%'>Получатель</th><th width='300px' style='word-wrap: break-word;'>Сообщение</th></tr>"
			for(var/datum/data_pda_msg/pda in src.linkedServer.pda_msgs)
				index++
				if(index > 3000)
					break
				// Del - Sender   - Recepient - Message
				// X   - Al Green - Your Mom  - WHAT UP!?
				dat += "<tr><td width = '5%'><center><a href='byond://?src=[UID()];delete=[pda.UID()]' style='color: rgb(255,0,0)'>X</a></center></td><td width='15%'>[pda.sender]</td><td width='15%'>[pda.recipient]</td><td width='300px'>[pda.message]</td></tr>"
			dat += "</table>"
		//Hacking screen.
		if(2)
			if(isAI(user) || isrobot(user))
				dat += "Выполняется подбор ключа сервера.<br> На каждый символ пароля потребуется 20 секунд."
				dat += "Если кто-нибудь получит доступ к консоли, он может раскрыть ваши намерения. Не допускайте людей в помещение до завершения подбора."
			else
				//It's the same message as the one above but in binary. Because robots understand binary and humans don't... well I thought it was clever.
				dat += {"01000010011100100111010101110100011001010010110<br>
				10110011001101111011100100110001101101001011011100110011<br>
				10010000001100110011011110111001000100000011100110110010<br>
				10111001001110110011001010111001000100000011010110110010<br>
				10111100100101110001000000100100101110100001000000111011<br>
				10110100101101100011011000010000001110100011000010110101<br>
				10110010100100000001100100011000000100000011100110110010<br>
				10110001101101111011011100110010001110011001000000110011<br>
				00110111101110010001000000110010101110110011001010111001<br>
				00111100100100000011000110110100001100001011100100110000<br>
				10110001101110100011001010111001000100000011101000110100<br>
				00110000101110100001000000111010001101000011001010010000<br>
				00111000001100001011100110111001101110111011011110111001<br>
				00110010000100000011010000110000101110011001011100010000<br>
				00100100101101110001000000111010001101000011001010010000<br>
				00110110101100101011000010110111001110100011010010110110<br>
				10110010100101100001000000111010001101000011010010111001<br>
				10010000001100011011011110110111001110011011011110110110<br>
				00110010100100000011000110110000101101110001000000111001<br>
				00110010101110110011001010110000101101100001000000111100<br>
				10110111101110101011100100010000001110100011100100111010<br>
				10110010100100000011010010110111001110100011001010110111<br>
				00111010001101001011011110110111001110011001000000110100<br>
				10110011000100000011110010110111101110101001000000110110<br>
				00110010101110100001000000111001101101111011011010110010<br>
				10110111101101110011001010010000001100001011000110110001<br>
				10110010101110011011100110010000001101001011101000010111<br>
				00010000001001101011000010110101101100101001000000111001<br>
				10111010101110010011001010010000001101110011011110010000<br>
				00110100001110101011011010110000101101110011100110010000<br>
				00110010101101110011101000110010101110010001000000111010<br>
				00110100001100101001000000111001001101111011011110110110<br>
				10010000001100100011101010111001001101001011011100110011<br>
				10010000001110100011010000110000101110100001000000111010<br>
				001101001011011010110010100101110"}

		//Fake messages
		if(3)
			dat += "<center><a href='byond://?src=[UID()];back=1'>Назад</a> - <a href='byond://?src=[UID()];Reset=1'>Сбросить</a></center><hr>"

			dat += {"<table border='1' width='100%'>
					<tr><td width='20%'><a href='byond://?src=[UID()];select=Sender'>Отправитель</a></td>
					<td width='20%'><a href='byond://?src=[UID()];select=RecJob'>Должность отправителя</a></td>
					<td width='20%'><a href='byond://?src=[UID()];select=Recepient'>Получатель</a></td>
					<td width='300px' word-wrap: break-word><a href='byond://?src=[UID()];select=Message'>Сообщение</a></td></tr>"}
				//Sender  - Sender's Job  - Recepient - Message
				//Al Green- Your Dad	  - Your Mom  - WHAT UP!?

			dat += {"<tr><td width='20%'>[customsender]</td>
			<td width='20%'>[customjob]</td>
			<td width='20%'>[customrecepient ? customrecepient.owner : "Не выбран"]</td>
			<td width='300px'>[custommessage]</td></tr>"}
			dat += "</table><br><center><a href='byond://?src=[UID()];select=Send'>Отправить</a>"

		//Request Console Logs
		if(4)

			var/index = 0
			/*	data_rc_msg
				X												 - 5%
				var/rec_dpt = "Unspecified" //name of the person - 15%
				var/send_dpt = "Unspecified" //name of the sender- 15%
				var/message = "Blank" //transferred message		 - 300px
				var/stamp = "Unstamped"							 - 15%
				var/id_auth = "Unauthenticated"					 - 15%
				var/priority = "Normal"							 - 10%
			*/
			dat += "<center><a href='byond://?src=[UID()];back=1'>Назад</a> - <a href='byond://?src=[UID()];refresh=1'>Обновить</a></center><hr>"
			dat += {"<table border='1' width='100%'><tr><th width = '5%'>X</th><th width='15%'>Отдел отправителя</th><th width='15%'>Отдел получателя</th>
			<th width='300px' style='word-wrap: break-word;'>Сообщение</th><th width='15%'>Печать</th><th width='15%'>Подпись ID</th><th width='15%'>Приоритет</th></tr>"}
			for(var/datum/data_rc_msg/rc in src.linkedServer.rc_msgs)
				index++
				if(index > 3000)
					break
				// Del - Sender   - Recepient - Message
				// X   - Al Green - Your Mom  - WHAT UP!?
				dat += {"<tr><td width = '5%'><center><a href='byond://?src=[UID()];deleter=[rc.UID()]' style='color: rgb(255,0,0)'>X</a></center></td><td width='15%'>[rc.send_dpt]</td>
				<td width='15%'>[rc.rec_dpt]</td><td width='300px'>[rc.message]</td><td width='15%'>[rc.stamp]</td><td width='15%'>[rc.id_auth]</td><td width='15%'>[rc.priority]</td></tr>"}
			dat += "</table>"
	message = defaultmsg
	var/datum/browser/popup = new(user, "message", "Консоль мониторинга сообщений", 700, 700)
	popup.set_content(dat)
	popup.open(TRUE)
	onclose(user, "message")
	return

/obj/machinery/computer/message_monitor/attack_ai(mob/user as mob)
	return src.attack_hand(user)

/obj/machinery/computer/message_monitor/proc/BruteForce(mob/user as mob)
	if(isnull(linkedServer))
		to_chat(user, span_warning("Не удалось завершить подбор ключа: сервер отключён!"))
	else
		var/currentKey = src.linkedServer.decryptkey
		to_chat(user, span_warning("Подбор ключа завершён! Ключ: '[currentKey]'."))
	src.hacking = 0
	src.icon_screen = normal_icon
	src.screen = 0 // Return the screen back to normal

/obj/machinery/computer/message_monitor/proc/timed_unemag_console()
	icon_screen = normal_icon
	obj_flags &= ~EMAGGED
	update_icon()

/obj/machinery/computer/message_monitor/proc/ResetMessage()
	customsender	= "System Administrator"
	customrecepient = null
	custommessage	= "This is a test, please ignore."
	customjob		= "Admin"

/obj/machinery/computer/message_monitor/Topic(href, href_list)
	if(..(href, href_list))
		return 1
	if((usr.contents.Find(src) || (in_range(src, usr) && isturf(src.loc))) || (issilicon(usr)))
		//Authenticate
		if(href_list["auth"])
			if(auth)
				auth = 0
				screen = 0
			else
				var/dkey = tgui_input_text(usr, "Введите ключ шифрования.")
				if(dkey && dkey != "")
					if(src.linkedServer.decryptkey == dkey)
						auth = 1
					else
						message = incorrectkey

		//Turn the server on/off.
		if(href_list["active"])
			if(auth) linkedServer.active = !linkedServer.active
		//Find a server
		if(href_list["find"])
			if(GLOB.message_servers && length(GLOB.message_servers) > 1)
				src.linkedServer = tgui_input_list(usr, "Выберите сервер.", "Выбор сервера", GLOB.message_servers, null)
				message = span_alert("Сервер выбран.")
			else if(GLOB.message_servers && length(GLOB.message_servers) > 0)
				linkedServer = GLOB.message_servers[1]
				message = span_notice("Обнаружен единственный сервер. Он выбран автоматически.")
			else
				message = noserver

		//View the logs - KEY REQUIRED
		if(href_list["view"])
			if(src.linkedServer == null || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					src.screen = 1

		//Clears the logs - KEY REQUIRED
		if(href_list["clear"])
			if(!linkedServer || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					src.linkedServer.pda_msgs = list()
					message = span_notice("Журнал очищен.")
		//Clears the request console logs - KEY REQUIRED
		if(href_list["clearr"])
			if(!linkedServer || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					src.linkedServer.rc_msgs = list()
					message = span_notice("Журнал очищен.")
		//Change the password - KEY REQUIRED
		if(href_list["pass"])
			if(!linkedServer || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					var/dkey = tgui_input_text(usr, "Введите ключ шифрования.")
					if(dkey && dkey != "")
						if(src.linkedServer.decryptkey == dkey)
							var/newkey = tgui_input_text(usr, "Введите новый ключ (от 3 до 16 символов):", max_length = 16)
							if(length(newkey) <= 3)
								message = span_notice("Ключ шифрования слишком короткий!")
							else if(length(newkey) > 16)
								message = span_notice("Ключ шифрования слишком длинный!")
							else if(newkey && newkey != "")
								src.linkedServer.decryptkey = newkey
							message = span_notice("Ключ шифрования установлен.")
						else
							message = incorrectkey

		//Hack the Console to get the password
		if(href_list["hack"])
			if((isAI(usr) || isrobot(usr)) && (usr.mind.special_role && usr.mind.is_original_mob(usr)))
				src.hacking = 1
				src.screen = 2
				src.icon_screen = hack_icon
				//Time it takes to bruteforce is dependant on the password length.
				spawn(100*length(src.linkedServer.decryptkey))
					if(src?.linkedServer && usr)
						BruteForce(usr)
		//Delete the log.
		if(href_list["delete"])
			//Are they on the view logs screen?
			if(screen == 1)
				if(!linkedServer || (src.linkedServer.stat & (NOPOWER|BROKEN)))
					message = noserver
				else //if(istype(href_list["delete"], /datum/data_pda_msg))
					src.linkedServer.pda_msgs -= locateUID(href_list["delete"])
					message = span_notice("Запись удалена.")
		//Delete the request console log.
		if(href_list["deleter"])
			//Are they on the view logs screen?
			if(screen == 4)
				if(!linkedServer || (src.linkedServer.stat & (NOPOWER|BROKEN)))
					message = noserver
				else //if(istype(href_list["delete"], /datum/data_pda_msg))
					src.linkedServer.rc_msgs -= locateUID(href_list["deleter"])
					message = span_notice("Запись удалена.")
		//Create a custom message
		if(href_list["msg"])
			if(src.linkedServer == null || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					src.screen = 3
		//Fake messaging selection - KEY REQUIRED
		if(href_list["select"])
			if(src.linkedServer == null || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
				screen = 0
			else
				switch(href_list["select"])

					//Reset
					if("Reset")
						ResetMessage()

					//Select Your Name
					if("Sender")
						customsender	= tgui_input_text(usr, "Введите имя отправителя.")

					//Select Receiver
					if("Recepient")
						//Get out list of viable PDAs
						var/list/obj/item/pda/sendPDAs = list()
						for(var/obj/item/pda/P in GLOB.PDAs)
							var/datum/data/pda/app/messenger/PM = P.find_program(/datum/data/pda/app/messenger)

							if(!PM || !PM.can_receive())
								continue
							sendPDAs += P
						if(GLOB.PDAs && length(GLOB.PDAs) > 0)
							customrecepient = tgui_input_list(usr, "Выберите КПК из списка.", items = sortAtom(sendPDAs))
						else
							customrecepient = null

					//Enter custom job
					if("RecJob")
						customjob		= tgui_input_text(usr, "Введите должность отправителя.")

					//Enter message
					if("Message")
						custommessage	= tgui_input_text(usr, "Введите сообщение.")
						custommessage	= sanitize(copytext_char(custommessage, 1, MAX_MESSAGE_LEN))

					//Send message
					if("Send")
						if(isnull(customsender) || customsender == "")
							customsender = "UNKNOWN"

						if(isnull(customrecepient))
							message = span_notice("Получатель не выбран!")
							return src.attack_hand(usr)

						if(isnull(custommessage) || custommessage == "")
							message = span_notice("Сообщение не введено!")
							return src.attack_hand(usr)

						var/datum/data/pda/app/messenger/recipient_messenger = customrecepient.find_program(/datum/data/pda/app/messenger)

						if(!recipient_messenger)
							message = span_warning("ОШИБКА: сообщение не удалось отправить!")
							return src.attack_hand(usr)

						var/obj/item/pda/PDARec = null
						for(var/obj/item/pda/P in GLOB.PDAs)
							var/datum/data/pda/app/messenger/PM = P.find_program(/datum/data/pda/app/messenger)

							if(!PM || !PM.can_receive())
								continue
							if(P.owner == customsender)
								PDARec = P
								break
						//Sender isn't faking as someone who exists
						if(isnull(PDARec))
							src.linkedServer.send_pda_message("[customrecepient.owner]", "[customsender]","[custommessage]")
							recipient_messenger.notify("<b>Сообщение от [customsender] ([customjob]), </b>\"[custommessage]\" (<a href='byond://?src=[UID()];choice=Message;target=[UID()]'>Ответить</a>)")
							log_pda("(PDA: [customsender]) sent \"[custommessage]\" to [customrecepient.owner]", usr)
						//Sender is faking as someone who exists
						else
							var/uid = PDARec.UID()
							src.linkedServer.send_pda_message("[customrecepient.owner]", "[PDARec.owner]","[custommessage]")
							recipient_messenger.tnote.Add(list(list("sent" = 0, "owner" = "[PDARec.owner]", "job" = "[customjob]", "message" = "[custommessage]", "target" = uid)))

							if(!recipient_messenger.conversations.Find(uid))
								recipient_messenger.conversations.Add(uid)

							recipient_messenger.notify("<b>Сообщение от [PDARec.owner] ([customjob]), </b>\"[custommessage]\" (<a href='byond://?src=[recipient_messenger.UID()];choice=Message;target=[uid]'>Ответить</a>)")
							log_pda("(PDA: [PDARec.owner]) sent \"[custommessage]\" to [customrecepient.owner]", usr)
						var/log_message = "sent PDA message \"[custommessage]\" using [src] as [customsender] ([customjob])"
						var/receiver
						if(ishuman(customrecepient.loc))
							receiver = customrecepient.loc
							log_message = "[log_message] to [customrecepient]"
						else
							receiver = customrecepient
							log_message = "[log_message] (no holder)"
						add_misc_logs(usr, "[log_message], [receiver]")
						//Finally..
						ResetMessage()

		//Request Console Logs - KEY REQUIRED
		if(href_list["viewr"])
			if(src.linkedServer == null || (src.linkedServer.stat & (NOPOWER|BROKEN)))
				message = noserver
			else
				if(auth)
					src.screen = 4

//			to_chat(usr, href_list["select"])

		if(href_list["back"])
			src.screen = 0

	return src.attack_hand(usr)

/obj/item/paper/monitorkey
	name = "Monitor Decryption Key"

/obj/item/paper/monitorkey/Initialize(mapload)
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/item/paper/monitorkey/LateInitialize()
	for(var/obj/machinery/message_server/server as anything in GLOB.message_servers)
		if(!isnull(server.decryptkey))
			info = "<center><h2>Daily Key Reset</h2></center>\n\t<br>The new message monitor key is '[server.decryptkey]'.<br>Please keep this a secret and away from the clown.<br>If necessary, change the password to a more secure one."
			info_links = info
			update_icon()
			break

/obj/item/paper/rnd_logs_key
	name = "RnD logs Decryption Key"

/obj/item/paper/rnd_logs_key/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/item/paper/rnd_logs_key/LateInitialize()
	var/obj/machinery/r_n_d/server/located_server = locate() in SSmachines.get_by_type(/obj/machinery/r_n_d/server)
	if(!located_server)
		return
	var/decryption_key = located_server.logs_decryption_key
	info = "<center><h2>RnD logs Access key</h2></center>\n\t<br>The new RnD logs access key is \"[decryption_key]\"."
	info_links = info
	update_icon()

/// Returns the six default Russian case forms.
/obj/item/paper/monitorkey/get_ru_names()
	return alist(
		NOMINATIVE = "бумага с ключом шифрования консоли мониторинга сообщений",
		GENITIVE = "бумаги с ключом шифрования консоли мониторинга сообщений",
		DATIVE = "бумаге с ключом шифрования консоли мониторинга сообщений",
		ACCUSATIVE = "бумагу с ключом шифрования консоли мониторинга сообщений",
		INSTRUMENTAL = "бумагой с ключом шифрования консоли мониторинга сообщений",
		PREPOSITIONAL = "бумаге с ключом шифрования консоли мониторинга сообщений",
	)

/// Returns the six default Russian case forms.
/obj/item/paper/rnd_logs_key/get_ru_names()
	return alist(
		NOMINATIVE = "бумага с ключом доступа к журналам НИО",
		GENITIVE = "бумаги с ключом доступа к журналам НИО",
		DATIVE = "бумаге с ключом доступа к журналам НИО",
		ACCUSATIVE = "бумагу с ключом доступа к журналам НИО",
		INSTRUMENTAL = "бумагой с ключом доступа к журналам НИО",
		PREPOSITIONAL = "бумаге с ключом доступа к журналам НИО",
	)
