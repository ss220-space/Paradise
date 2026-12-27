/obj/item/eftpos
	name = "EFTPOS"
	gender = MALE
	desc = "Проведите ID-картой по терминалу, чтобы оплатить покупку."
	icon = 'icons/obj/device.dmi'
	icon_state = "eftpos"
	w_class = WEIGHT_CLASS_SMALL
	var/machine_name = ""
	var/transaction_locked = 0
	var/transaction_paid = 0
	var/transaction_amount = 0
	var/transaction_purpose = "Оплата"
	var/access_code = 0
	var/obj/machinery/computer/account_database/linked_db
	var/datum/money_account/linked_account
	var/num_check = 0
	var/last_change = 0
	var/change_delay = 100
	var/duty_mode = FALSE
	var/during_paid = FALSE

/obj/item/eftpos/get_ru_names()
	return alist(
		NOMINATIVE = "платёжный терминал",
		GENITIVE = "платёжного терминала",
		DATIVE = "платёжному терминалу",
		ACCUSATIVE = "платёжный терминал",
		INSTRUMENTAL = "платёжным терминалом",
		PREPOSITIONAL = "платёжном терминале",
	)

/obj/item/eftpos/sec
	name = "Security EFTPOS"
	desc = "Проведите ID-картой по терминалу, чтобы оплатить штраф."
	icon_state = "eftpos_sec"
	transaction_purpose = "Оплата штрафа (сбора)"
	transaction_amount = 500
	duty_mode = TRUE

/obj/item/eftpos/sec/get_ru_names()
	return alist(
		NOMINATIVE = "платёжный терминал службы безопасности",
		GENITIVE = "платёжного терминала службы безопасности",
		DATIVE = "платёжному терминалу службы безопасности",
		ACCUSATIVE = "платёжный терминал службы безопасности",
		INSTRUMENTAL = "платёжным терминалом службы безопасности",
		PREPOSITIONAL = "платёжном терминале службы безопасности",
	)

/obj/item/eftpos/cyborg
	name = "Service EFTPOS"
	desc = "Используется для приёма платежей с ID-карт членов экипажа."
	transaction_purpose = "Платёж во славу \"Нанотрейзен\"!"

/obj/item/eftpos/cyborg/get_ru_names()
	return alist(
		NOMINATIVE = "платёжный терминал робота",
		GENITIVE = "платёжного терминала робота",
		DATIVE = "платёжному терминалу робота",
		ACCUSATIVE = "платёжный терминал робота",
		INSTRUMENTAL = "платёжным терминалом робота",
		PREPOSITIONAL = "платёжном терминале робота",
	)

/obj/item/paper/check
	desc = "Документ, напечатанный платёжным терминалом."
	icon_state = "paper_eftpos"

/obj/item/paper/check/update_icon_state()
	return

/obj/item/paper/check/click_alt(mob/living/carbon/human/user)
	if(ishuman(user) && user.is_in_hands(src))
		to_chat(user, span_warning("Листок слишком маленький! Из него не получится сложить самолётик."))
		return CLICK_ACTION_BLOCKING

/obj/item/eftpos/Initialize(mapload)
	machine_name = "[station_name()]"
	if(duty_mode)
		machine_name += " Security"
	machine_name += " EFTPOS #[GLOB.num_financial_terminals++]"
	reconnect_database()
	//by default, connect to the station account
	//the user of the EFTPOS device can change the target account though, and no-one will be the wiser (except whoever's being charged)
	linked_account = GLOB.station_account
	return ..()

/obj/item/eftpos/proc/print_check(mob/user)
	playsound(src, 'sound/goonstation/machines/printer_thermal.ogg', 50, TRUE)
	num_check++
	var/obj/item/paper/check/ch = new(drop_location())
	ch.name = "Чек: [machine_name]"
	ch.gender = MALE
	ch.ru_names = alist(
		NOMINATIVE = "чек: [machine_name]",
		GENITIVE = "чека: [machine_name]",
		DATIVE = "чеку: [machine_name]",
		ACCUSATIVE = "чек: [machine_name]",
		INSTRUMENTAL = "чеком: [machine_name]",
		PREPOSITIONAL = "чеке: [machine_name]",
	)
	ch.info = {"<tt><b><big>Чек №[num_check]</big></b> <br>
		-------------------------------------- <br>
		<b>Назначение платежа:</b> [transaction_purpose] <br>
		<b>Сумма платежа:</b> [transaction_amount] <br>
		<b>Счёт получателя:</b> [linked_account.owner_name] <br>
		<b>Станционное время:</b> [station_time_timestamp()] <br>
		-------------------------------------- <br>
		Подпись не требуется.</tt>"}
	ch.stamp(/obj/item/stamp, TRUE, "<i>Документ заверен терминалом [machine_name].</i>")
	user.put_in_hands(ch, ignore_anim = FALSE)

/obj/item/eftpos/proc/print_reference(mob/user)
	playsound(src, 'sound/goonstation/machines/printer_thermal.ogg', 50, TRUE)
	var/obj/item/paper/check/ref = new(drop_location())
	ref.name = "Памятка: [machine_name]"
	ref.ru_names = alist(
		NOMINATIVE = "памятка: [machine_name]",
		GENITIVE = "памятки: [machine_name]",
		DATIVE = "памятке: [machine_name]",
		ACCUSATIVE = "памятку: [machine_name]",
		INSTRUMENTAL = "памяткой: [machine_name]",
		PREPOSITIONAL = "памятке: [machine_name]",
	)
	ref.info = {"<tt><b><big>Памятка по платёжному терминалу</big></b> <br>
		-------------------------------------- <br>
		<b>Код доступа:</b> [access_code] <br>
		Не теряйте эту памятку.</tt>"}
	ref.stamp(/obj/item/stamp, TRUE, "<i>Документ заверен терминалом [machine_name].</i>")
	user.put_in_hands(ref, ignore_anim = FALSE)

/obj/item/eftpos/proc/reconnect_database()
	var/turf/location = get_turf(src)
	if(!location)
		return

	for(var/obj/machinery/computer/account_database/DB in SSmachines.get_by_type(/obj/machinery/computer/account_database))
		if(DB.z == location.z)
			linked_db = DB
			break

/obj/item/eftpos/attack_self(mob/user)
	ui_interact(user)

/obj/item/eftpos/attackby(obj/item/I, mob/user, params)
	var/obj/item/card/id/id_card = I.GetID()
	if(id_card)
		add_fingerprint(user)
		scan_card(id_card, user)
		SStgui.update_uis(src)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/card/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	var/obj/item/active_hand = user.get_active_hand()
	var/obj/item/card/id/id_card = active_hand?.GetID()
	if(!istype(id_card))
		return .
	if(!target.is_type_in_hands(/obj/item/eftpos))
		return .
	. |= ATTACK_CHAIN_SUCCESS
	var/obj/item/eftpos/device = target.is_type_in_hands(/obj/item/eftpos)
	device?.scan_card(id_card, user)

/obj/item/eftpos/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	visible_message(span_warning("[user] провод[PLUR_IT_YAT(user)] картой по [declent_ru(DATIVE)], и из терминала летят искры!"))
	do_sparks(1, TRUE, src)
	get_sfx(SFX_SPARKS)
	access_code = rand(1111,9999)
	transaction_purpose = pick(list(
		"Активация подписки WetSkrell.nt","Возведение мавзолея Джорджа Трейзена-младшего",
		"Покупка интимного протеза от Xion MFG","Финансовая поддержка лапши мистера Чанга",
		"На космооо@@оонаркотики","Взнос в профсоюз работников Синдиката",
		"На новенький спидбайк"))
	transaction_amount = pick(list(
		"[rand(0,99999)]",". = ..() RETURN FUCK_NT","IT'S OVER 9000!","three hundred bucks",
		"Nineteen Eighty-Four","alla money frum ur bank acc"))
	if(linked_account && linked_account.security_level == 0)
		//if the security level of the linked account is zero, then globally rewrites the owner's name
		linked_account.owner_name = pick(list(
			"Taargüs Taargüs","n4n07r453n 7074lly 5ux","Maya Normousbutt","Al Coholic","Stu Piddiddiot",
			"Yuri Nator","HAI GUYZ! LEARN HA TO CHANGE SECURITY SETTINGS! LOL!!"))
	return TRUE

/obj/item/eftpos/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/eftpos/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "EFTPOS", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/item/eftpos/ui_data(mob/user)
	var/list/data = list()
	data["machine_name"] = machine_name
	data["transaction_locked"] = transaction_locked
	data["transaction_paid"] = transaction_paid
	data["transaction_purpose"] = transaction_purpose
	data["transaction_amount"] = transaction_amount
	data["linked_account"] = linked_account ? linked_account.owner_name : null
	return data

/obj/item/eftpos/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	. = TRUE

	var/mob/user = ui.user

	switch(action)
		if("change_code")
			if(world.timeofday < last_change + change_delay)
				to_chat(user, "[get_examine_icon(usr)][span_notice(" Немного подождите перед следующей сменой кода доступа.")]")
				playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, TRUE)
				return
			last_change = world.timeofday
			if(access_code)
				var/attempt_code = tgui_input_number(user, "Введите текущий код доступа к терминалу:", "Подтверждение текущего кода", max_value = 999999, min_value = 1000)
				if(!Adjacent(user))
					return
				if(attempt_code != access_code)
					to_chat(user, "[get_examine_icon(usr)][span_notice(" Введён неверный код.")]")
					playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, FALSE)
					return
			var/trycode = tgui_input_number(user, "Введите новый код доступа к терминалу:", "Новый код доступа", max_value = 9999, min_value = 1000)
			if(!Adjacent(user) || isnull(trycode))
				return
			access_code = trycode
			print_reference(user)
		if("link_account")
			if(duty_mode)
				//prevents editing of this field on the service device
				to_chat(user, "[get_examine_icon(usr)][span_notice(" Функция недоступна на этом терминале.")]")
				playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, TRUE)
				return
			if(!linked_db)
				reconnect_database()
			if(linked_db)
				var/attempt_account_num = tgui_input_number(user, "Введите номер счёта, на который будут поступать платежи:", "Новый номер счёта", max_value = 999999, min_value = 100000)
				if(!attempt_account_num)
					return
				var/attempt_pin = tgui_input_number(user, "Введите ПИН-код", "ПИН-код счёта", max_value = 999999, min_value = 100000)
				if(!Adjacent(user) || !attempt_pin)
					return
				linked_account = attempt_account_access(attempt_account_num, attempt_pin, 2)
				playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', 30, FALSE)
			else
				to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка сервера №523: база данных счетов недоступна. Повторите попытку, а если проблема останется — обратитесь в техподдержку \"Нанотрейзен\".")]")
				playsound(src, 'sound/machines/terminal_alert.ogg', 30, FALSE)
		if("trans_purpose")
			if(duty_mode)
				to_chat(user, "[get_examine_icon(usr)][span_notice(" Функция недоступна на этом терминале.")]")
				playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, TRUE)
				return
			var/purpose = tgui_input_text(user, "Введите назначение платежа", "Назначение платежа", transaction_purpose)
			if(!Adjacent(user) || isnull(purpose))
				return
			transaction_purpose = purpose
			playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', 30, FALSE)
		if("trans_value")
			var/try_num = tgui_input_number(user, "Введите сумму платежа", "Сумма платежа", transaction_amount)
			if(!Adjacent(user) || isnull(try_num))
				return
			transaction_amount = try_num
		if("toggle_lock")
			if(transaction_locked && !transaction_paid)
				//exit from card payment mode or if code 0 (priority exit)
				var/list/access = user.get_access()
				if((ACCESS_CENT_COMMANDER in access) || (ACCESS_CAPTAIN in access) || (ACCESS_HOP in access) || !access_code)
					transaction_locked = 0
					transaction_paid = 0
					playsound(src, 'sound/machines/terminal_prompt.ogg', 30, FALSE)
					return
				//exit with access code verification
				var/attempt_code = tgui_input_number(user, "Введите код доступа к терминалу", "Сброс операции", max_value = 9999, min_value = 1000)
				if(!Adjacent(user))
					return
				if(attempt_code != access_code)
					to_chat(user, "[get_examine_icon(usr)][span_notice(" Неверный код!")]")
					playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, FALSE)
					return
				transaction_locked = 0
				transaction_paid = 0
				playsound(src, 'sound/machines/terminal_prompt.ogg', 30, FALSE)
				return
			if(transaction_locked && transaction_paid)
				//completion of payment with receipt printing
				transaction_locked = 0
				transaction_paid = 0
				print_check(user)
				return
			if(linked_account && !transaction_locked)
				//switches EFTPOS to payment mode if the recipient account is entered
				transaction_locked = 1
				playsound(src, 'sound/machines/terminal_prompt.ogg', 30, FALSE)
			else
				to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка клиента №401: к терминалу не привязан счёт.")]")
				playsound(src, 'sound/machines/terminal_alert.ogg', 30, FALSE)
		if("scan_card")
			var/obj/item/active_hand = user.get_active_hand()
			var/obj/item/card/id/id_card = active_hand?.GetID()
			if(!istype(id_card))
				return
			scan_card(id_card, user)
		if("reset")
			//reset the access code - requires HoP/captain access
			var/list/access = user.get_access()
			if((ACCESS_CENT_COMMANDER in access)  || (ACCESS_CAPTAIN in access) || (ACCESS_HOP in access))
				access_code = 0
				to_chat(user, "[get_examine_icon(usr)][span_notice(" Код доступа сброшен до 0.")]")
				playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', 30, FALSE)
			else
				to_chat(user, "[get_examine_icon(usr)][span_warning(" У Вашей ID-карты нет необходимого доступа.")]")
				playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, TRUE)

/obj/item/eftpos/proc/scan_card(obj/item/card/id/id_card, mob/user)
	visible_message(span_notice("[user] провод[PLUR_IT_YAT(user)] картой по [declent_ru(DATIVE)]."))

	if(obj_flags & EMAGGED)
		to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка клиента №423: терминал заблокирован. Обратитесь в техподдержку \"Нанотрейзен\".")]")
		playsound(src, 'sound/machines/terminal_alert.ogg', 50, TRUE)
		return

	if(!linked_db)
		reconnect_database()
	if(linked_db)
		if(during_paid)
			//This check is necessary to prevent multiple payment transactions when clicking
			to_chat(user, "[get_examine_icon(usr)][span_notice(" Сначала завершите текущую операцию.")]")
			playsound(src, 'sound/machines/terminal_prompt_deny.ogg', 30, TRUE)
			return

		if(!transaction_locked || transaction_paid)
			//aborts the procedure if EFTPOS has not been switched to payment mode or the transaction has already been paid
			return

		during_paid = TRUE
		if(tgui_alert(user, "Вы хотите перевести [transaction_amount] кредит[DECL_0_A_OV(transaction_amount)] на счёт: [linked_account.owner_name]?", "Подтверждение платежа", list("Да", "Нет")) != "Да")
			return during_paid = FALSE

		var/datum/money_account/card_account
		if(isrobot(user))
			card_account = attempt_account_access(id_card.associated_account_number, pin_needed = FALSE)
		else
			var/attempt_pin = tgui_input_number(user, "Введите ПИН-код", "Оплата через терминал", max_value = 999999, min_value = 100000)
			if(!attempt_pin || !Adjacent(user))
				return during_paid = FALSE
			card_account = attempt_account_access(id_card.associated_account_number, attempt_pin, 2)
		if(!card_account || card_account.suspended)
			to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка сервера №403: нет доступа к счёту. Проверьте настройки безопасности и повторите попытку.")]")
			playsound(src, 'sound/machines/terminal_alert.ogg', 50, FALSE)
			return during_paid = FALSE

		if(transaction_amount > card_account.money)
			to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка клиента №402: платёж отклонён. На счёте недостаточно средств.")]")
			playsound(src, 'sound/machines/terminal_alert.ogg', 50, FALSE)
			return during_paid = FALSE

		var/transSuccess = card_account.charge(transaction_amount, linked_account, transaction_purpose, machine_name, card_account.owner_name)
		if(transSuccess == TRUE)
			transaction_paid = 1
			during_paid = FALSE
			visible_message("[get_examine_icon(viewers(loc))] [DECLENT_RU_CAP(src, NOMINATIVE)] издаёт звуковой сигнал.")
			playsound(src, 'sound/machines/chime.ogg', 50, FALSE)
	else
		to_chat(user, "[get_examine_icon(usr)][span_warning(" Ошибка сервера №523: база данных счетов недоступна. Повторите попытку, а если проблема останется — обратитесь в техподдержку \"Нанотрейзен\".")]")
		playsound(src, 'sound/machines/terminal_alert.ogg', 50, FALSE)
