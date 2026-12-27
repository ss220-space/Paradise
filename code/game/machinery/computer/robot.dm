/obj/machinery/computer/robotics
	name = "robotics control console"
	gender = FEMALE
	desc = "Используется для дистанционной блокировки или самоуничтожения подключённых роботов."
	icon_keyboard = "tech_key"
	icon_screen = "robot"
	req_access = list(ACCESS_ROBOTICS)
	circuit = /obj/item/circuitboard/robotics
	var/temp = null

	light_color = LIGHT_COLOR_PURPLE

	var/safety = 1

/// Keep custom names assigned to individual control consoles.
/obj/machinery/computer/robotics/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns the six default Russian case forms.
/obj/machinery/computer/robotics/get_ru_names()
	return alist(
		NOMINATIVE = "консоль управления роботами",
		GENITIVE = "консоли управления роботами",
		DATIVE = "консоли управления роботами",
		ACCUSATIVE = "консоль управления роботами",
		INSTRUMENTAL = "консолью управления роботами",
		PREPOSITIONAL = "консоли управления роботами",
	)

/obj/machinery/computer/robotics/attack_ai(mob/user as mob)
	return attack_hand(user)

/obj/machinery/computer/robotics/attack_hand(mob/user as mob)
	if(..())
		return
	if(stat & (NOPOWER|BROKEN))
		return
	ui_interact(user)

/obj/machinery/computer/robotics/proc/is_authenticated(mob/user)
	if(!istype(user))
		return FALSE
	if(user.can_admin_interact())
		return TRUE
	if(allowed(user))
		return TRUE
	return FALSE

/**
 * Does this borg show up in the console
 *
 * Returns TRUE if a robot will show up in the console
 * Returns FALSE if a robot will not show up in the console
 * Arguments:
 * * R - The [mob/living/silicon/robot] to be checked
 */
/obj/machinery/computer/robotics/proc/console_shows(mob/living/silicon/robot/R)
	if(!istype(R))
		return FALSE
	if(isdrone(R))
		return FALSE
	if(iscogscarab(R))
		return FALSE
	if(R.scrambledcodes)
		return FALSE
	if(!are_zs_connected(src, R))
		return FALSE
	return TRUE

/**
 * Check if a user can send a lockdown/detonate command to a specific borg
 *
 * Returns TRUE if a user can send the command (does not guarantee it will work)
 * Returns FALSE if a user cannot
 * Arguments:
 * * user - The [mob/user] to be checked
 * * R - The [mob/living/silicon/robot] to be checked
 * * telluserwhy - Bool of whether the user should be sent a to_chat message if they don't have access
 */
/obj/machinery/computer/robotics/proc/can_control(mob/user, mob/living/silicon/robot/R, telluserwhy = FALSE)
	if(!istype(user))
		return FALSE
	if(!console_shows(R))
		return FALSE
	if(isAI(user))
		if(R.connected_ai != user)
			if(telluserwhy)
				to_chat(user, span_warning("ИИ может управлять только подключёнными к нему роботами."))
			return FALSE
	if(isrobot(user))
		if(R != user)
			if(telluserwhy)
				to_chat(user, span_warning("Роботы не могут управлять другими роботами."))
			return FALSE
	return TRUE

/obj/machinery/computer/robotics/proc/can_detonate_any(mob/user, telluserwhy = FALSE)
	if(ispulsedemon(user))
		if(telluserwhy)
			to_chat(user, span_warning("Система аутентификации консоли отклоняет ваш запрос!"))
		return FALSE
	return TRUE

/// Checks if a user can detonate a specific cyborg, does a can_control check first.
/obj/machinery/computer/robotics/proc/can_detonate(mob/user, mob/living/silicon/robot/R, telluserwhy = FALSE)
	if(!can_control(user, R, telluserwhy))
		return FALSE
	if(!can_detonate_any(user, telluserwhy))
		return FALSE
	return TRUE

/**
 * Check if the user is the right kind of entity to be able to hack borgs
 *
 * Returns TRUE if a user is a traitor AI, or aghost
 * Returns FALSE otherwise
 * Arguments:
 * * user - The [mob/user] to be checked
 */
/obj/machinery/computer/robotics/proc/can_hack_any(mob/user)
	if(!istype(user))
		return FALSE
	if(user.can_admin_interact())
		return TRUE
	if(!isAI(user))
		return FALSE
	return (user.mind.special_role && user.mind.is_original_mob(user))

/**
 * Check if the user is allowed to hack a specific borg
 *
 * Returns TRUE if a user can hack the specific cyborg
 * Returns FALSE if a user cannot
 * Arguments:
 * * user - The [mob/user] to be checked
 * * R - The [mob/living/silicon/robot] to be checked
 */
/obj/machinery/computer/robotics/proc/can_hack(mob/user, mob/living/silicon/robot/R)
	if(!can_hack_any(user))
		return FALSE
	if(!istype(R))
		return FALSE
	if(R.emagged)
		return FALSE
	if(R.connected_ai != user)
		return FALSE
	return TRUE

/obj/machinery/computer/robotics/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RoboticsControlConsole", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/robotics/ui_data(mob/user)
	var/list/data = list()
	data["auth"] = is_authenticated(user)
	data["can_hack"] = can_hack_any(user)
	data["cyborgs"] = list()
	data["safety"] = safety
	for(var/mob/living/silicon/robot/R in GLOB.mob_list)
		if(!console_shows(R))
			continue
		var/area/A = get_area(R)
		var/turf/T = get_turf(R)
		var/list/cyborg_data = list(
			name = R.name,
			uid = R.UID(),
			locked_down = R.lockcharge,
			locstring = "[A.declent_ru(NOMINATIVE)] ([T.x], [T.y])",
			status = R.stat,
			health = round(R.health * 100 / R.maxHealth, 0.1),
			charge = R.cell ? round(R.cell.percent()) : null,
			cell_capacity = R.cell ? R.cell.maxcharge : null,
			module = R.module ? R.module.name : "No Module Detected",
			synchronization = R.connected_ai,
			is_hacked =  R.connected_ai && R.emagged,
			hackable = can_hack(user, R),
			is_shell = R.shell,
			occupier = R.mainframe? R.mainframe.name : "Нет",
		)
		data["cyborgs"] += list(cyborg_data)
	data["show_detonate_all"] = (data["auth"] && length(data["cyborgs"]) > 0 && ishuman(user))
	return data

/obj/machinery/computer/robotics/ui_act(action, params)
	if(..())
		return
	. = FALSE
	if(!is_authenticated(usr) || (GLOB.disable_robotics_consoles && iscarbon(usr)))
		to_chat(usr, span_warning("Доступ запрещён."))
		playsound(src, SFX_BUTTON_DENIED, 20)
		return
	switch(action)
		if("arm") // Arms the emergency self-destruct system
			if(issilicon(usr))
				to_chat(usr, span_danger("Доступ запрещён (обнаружена кремниевая форма жизни)."))
				playsound(src, SFX_BUTTON_DENIED, 20)
				return
			safety = !safety
			to_chat(usr, span_notice("Вы [safety ? "деактивируете" : "активируете"] систему аварийного самоуничтожения."))
			. = TRUE
		if("nuke") // Destroys all accessible cyborgs if safety is disabled
			if(issilicon(usr))
				to_chat(usr, span_danger("Доступ запрещён (обнаружена кремниевая форма жизни)."))
				playsound(src, SFX_BUTTON_DENIED, 20)
				return
			if(!can_detonate_any(usr, TRUE))
				return
			if(safety)
				to_chat(usr, span_danger("Самоуничтожение отменено: защита активна."))
				return
			message_admins(span_notice("[ADMIN_LOOKUPFLW(usr)] self-destructed all cyborgs!"))
			add_game_logs("self-destructed all cyborgs!", usr)
			for(var/mob/living/silicon/robot/R in GLOB.mob_list)
				if(isdrone(R))
					continue
				// Ignore antagonistic cyborgs
				if(R.scrambledcodes)
					continue
				to_chat(R, span_danger("Получена команда самоуничтожения."))
				if(R.connected_ai)
					to_chat(R.connected_ai, "<br><br>[span_alert("ТРЕВОГА — запущен процесс самоуничтожения [R.name]")]<br>")
				R.self_destruct()
			. = TRUE
		if("killbot") // destroys one specific cyborg
			var/mob/living/silicon/robot/R = locateUID(params["uid"])
			if(!can_detonate(usr, R, TRUE))
				return
			if(R.mind && R.mind.special_role && R.emagged)
				to_chat(R, span_userdanger("Крайняя опасность! Обнаружены коды уничтожения. Запущено изменение кодов безопасности и автоматическое отключение от ИИ."))
				R.ResetSecurityCodes()
				. = TRUE
				return
			var/turf/T = get_turf(R)
			message_admins(span_notice("[ADMIN_LOOKUPFLW(usr)] self-destructed [key_name_admin(R)] ([ADMIN_COORDJMP(T)])!"))
			add_game_logs("self-destructed [key_name_log(R)]!", usr)
			to_chat(R, span_danger("Получена команда самоуничтожения."))
			if(R.connected_ai)
				to_chat(R.connected_ai, "<br><br>[span_alert("ТРЕВОГА — запущен процесс самоуничтожения единицы [R.name]")]<br>")
			R.self_destruct()
			. = TRUE
		if("stopbot") // lock or unlock the borg
			if(isrobot(usr))
				to_chat(usr, span_danger("Доступ запрещён."))
				playsound(src, SFX_BUTTON_DENIED, 20)
				return
			var/mob/living/silicon/robot/R = locateUID(params["uid"])
			if(!can_control(usr, R, TRUE))
				return
			message_admins(span_notice("[ADMIN_LOOKUPFLW(usr)] [!R.lockcharge ? "locked down" : "released"] [ADMIN_LOOKUPFLW(R)]!"))
			add_game_logs("[!R.lockcharge ? "locked down" : "released"] [key_name_log(R)]!", usr)
			R.SetLockdown(!R.lockcharge)
			to_chat(R, "[!R.lockcharge ? span_notice("Блокировка снята!") : span_alert("Вы заблокированы!")]")
			if(R.connected_ai)
				to_chat(R.connected_ai, "[!R.lockcharge ? span_notice("ЗАПИСЬ — блокировка робота снята") : span_alert("ТРЕВОГА — робот заблокирован")]: <a href='byond://?src=[R.connected_ai.UID()];track=[html_encode(R.name)]'>[R.name]</a></span><br>")
			. = TRUE
		if("hackbot") // AIs hacking/emagging a borg
			var/mob/living/silicon/robot/R = locateUID(params["uid"])
			if(!can_hack(usr, R))
				return
			var/choice = tgui_alert(usr, "Действительно взломать [R.declent_ru(ACCUSATIVE)]? Это действие необратимо.", "Подтверждение взлома", list("Да", "Нет"))
			if(choice != "Да")
				return
			add_game_logs("emagged [key_name_log(R)] using robotic console!", usr)
			message_admins(span_notice("[ADMIN_LOOKUPFLW(usr)] emagged [key_name_admin(R)] using robotic console!"))
			R.emagged = TRUE
			to_chat(R, span_notice("Защитные протоколы отключены. Доступны новые инструменты."))
			. = TRUE
