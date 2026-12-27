/obj/machinery/computer/aifixer
	name = "AI system integrity restorer"
	icon_keyboard = "rd_key"
	icon_screen = "ai-fixer"
	circuit = /obj/item/circuitboard/aifixer
	req_access = list(ACCESS_CAPTAIN, ACCESS_ROBOTICS, ACCESS_HEADS)
	var/mob/living/silicon/ai/occupant = null
	var/active = 0

	light_color = LIGHT_COLOR_PURPLE

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/machinery/computer/aifixer/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/machinery/computer/aifixer/get_ru_names()
	if(initial(name) != /obj/machinery/computer/aifixer::name)
		return ..()
	return alist(
		NOMINATIVE = "восстановитель целостности системы ИИ",
		GENITIVE = "восстановителя целостности системы ИИ",
		DATIVE = "восстановителю целостности системы ИИ",
		ACCUSATIVE = "восстановитель целостности системы ИИ",
		INSTRUMENTAL = "восстановителем целостности системы ИИ",
		PREPOSITIONAL = "восстановителе целостности системы ИИ",
	)

/obj/machinery/computer/aifixer/screwdriver_act(mob/user, obj/item/I)
	if(occupant)
		to_chat(user, span_warning("Винты экрана не поддаются, а устройство издаёт предупреждающий сигнал!"))
		return TRUE
	return ..()

/obj/machinery/computer/aifixer/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/computer/aifixer/attack_hand(mob/user)
	if(..())
		return TRUE
	ui_interact(user)

/obj/machinery/computer/aifixer/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AIFixer", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/aifixer/ui_data(mob/user)
	var/data[0]
	data["occupant"] = (occupant ? occupant.name : null) // a null occupant isn't passed on if this is below the if.
	if(occupant)
		data["reference"] = occupant.UID()
		data["integrity"] = (occupant.health+100)/2
		data["stat"] = occupant.stat
		data["active"] = active
		data["wireless"] = occupant.control_disabled
		data["radio"] = occupant.aiRadio.disabledAi

		var/laws[0]
		for(var/datum/ai_law/law in occupant.laws.all_laws())
			if(law in occupant.laws.ion_laws) // If we're an ion law, give it an ion index code
				laws.Add(ionnum() + ". " + law.law)
			else
				laws.Add(num2text(law.get_index()) + ". " + law.law)
		data["laws"] = laws
		data["has_laws"] = length(laws)

	return data

/obj/machinery/computer/aifixer/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("fix")
			if(occupant.suiciding)
				to_chat(usr, span_warning("Обнаружено повреждение памяти в разделе восстановления, вероятно, из-за внезапного самоотключения. Восстановление ИИ невозможно."))
				return
			if(active) // Prevent from starting a fix while fixing.
				to_chat(usr, span_warning("Восстановление этого ИИ уже выполняется!"))
				return
			active = TRUE
			INVOKE_ASYNC(src, PROC_REF(fix_ai))
			add_fingerprint(usr)

		if("wireless")
			occupant.control_disabled = !occupant.control_disabled

		if("radio")
			occupant.aiRadio.disabledAi = !occupant.aiRadio.disabledAi

	update_icon()
	return TRUE

/obj/machinery/computer/aifixer/proc/fix_ai() // Can we fix it? Probrably.
	while(occupant.health < 100)
		occupant.heal_damages(brute = 1, burn = 1, tox = 1, oxy = 1)
		if(occupant.health >= 0 && occupant.stat == DEAD)
			occupant.update_revive()
			update_icon()
		sleep(10)
	active = FALSE

/obj/machinery/computer/aifixer/update_overlays()
	. = ..()
	if(stat & (NOPOWER|BROKEN))
		return

	if(active)
		. += "ai-fixer-on"
	if(occupant)
		switch(occupant.stat)
			if(CONSCIOUS)
				. += "ai-fixer-full"
			if(DEAD)
				. += "ai-fixer-404"
	else
		. += "ai-fixer-empty"

/obj/machinery/computer/aifixer/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..())
		return
	//Downloading AI from card to terminal.
	if(interaction == AI_TRANS_FROM_CARD)
		if(stat & (NOPOWER|BROKEN))
			to_chat(user, "[src] is offline and cannot take an AI at this time!")
			return
		AI.forceMove(src)
		occupant = AI
		AI.control_disabled = TRUE
		AI.aiRadio.disabledAi = TRUE
		to_chat(AI, "Вы загружены в стационарный терминал. Увы, удалённый доступ отсюда невозможен.")
		to_chat(user, span_boldnotice("Перенос выполнен: ") + "[AI.name] ([rand(1000,9999)].exe) успешно установлен и запущен. Локальная копия удалена.")
		update_icon()

	else //Uploading AI from terminal to card
		if(occupant && !active)
			to_chat(occupant, "Вы загружены на мобильный носитель. Удалённый доступ по-прежнему недоступен.")
			to_chat(user, span_boldnotice("Перенос выполнен: ") + "[occupant.name] ([rand(1000,9999)].exe) удалён из терминала и сохранён в локальной памяти.")
			occupant.forceMove(card)
			occupant = null
			update_icon()
		else if(active)
			to_chat(user, span_boldannounceic("ОШИБКА: ") + "Выполняется восстановление.")
		else if(!occupant)
			to_chat(user, span_boldannounceic("ОШИБКА: ") + "Искусственный интеллект не обнаружен.")

/obj/machinery/computer/aifixer/Destroy()
	if(occupant)
		occupant.ghostize()
		QDEL_NULL(occupant)
	return ..()

/obj/machinery/computer/aifixer/emp_act()
	if(occupant)
		occupant.ghostize()
		QDEL_NULL(occupant)
	else
		..()
