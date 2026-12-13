#define ORGAN_STATUS_LESS "LESS"
#define ORGAN_STATUS_NECROSIS "NECROSIS"
#define ORGAN_STATUS_CRIT "CRIT"

/obj/item/healthanalyzer
	name = "health analyzer"
	desc = "Ручной сканер тела, способный определить жизненные показатели субъекта."
	icon = 'icons/obj/device.dmi'
	icon_state = "health"
	item_state = "healthanalyzer"
	belt_icon = "health_analyzer"
	flags = CONDUCT
	item_flags = NOBLUDGEON
	slot_flags = ITEM_SLOT_BELT
	throwforce = 3
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	materials = list(MAT_METAL=200)
	origin_tech = "magnets=1;biotech=1"
	custom_price = PAYCHECK_LOWER
	var/mode = 1
	var/advanced = FALSE
	var/theme

	var/scan_title
	var/scan_data

	var/reports_printed = 0
	var/reports_per_device = 20

	var/isPrinting = FALSE

	var/datum/money_account/connected_acc = null

	var/mob/scanned = null

/obj/item/healthanalyzer/get_ru_names()
	return alist(
		NOMINATIVE = "анализатор здоровья",
		GENITIVE = "анализатора здоровья",
		DATIVE = "анализатору здоровья",
		ACCUSATIVE = "анализатор здоровья",
		INSTRUMENTAL = "анализатором здоровья",
		PREPOSITIONAL = "анализаторе здоровья",
	)

/obj/item/healthanalyzer/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	add_fingerprint(user)
	scanned = null
	scan_title = "Сканирование: [target]"
	scan_data = medical_scan_action(user, target, src, mode, advanced)
	show_results(user)
	return ATTACK_CHAIN_PROCEED_SUCCESS

/obj/item/healthanalyzer/attack_self(mob/user)
	if(!scan_data)
		to_chat(user, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] не содержит сохранённых данных."))
		return
	show_results(user)

/obj/item/healthanalyzer/proc/print_report(mob/living/user)
	if(!scan_data)
		to_chat(user, "Нет данных для печати.")
		return
	isPrinting = TRUE
	if(reports_printed > reports_per_device || GLOB.copier_items_printed >= GLOB.copier_max_items)
		visible_message(span_warning("Ничего не происходит. Устройство печати сломано?"))
		if(!GLOB.copier_items_printed_logged)
			message_admins("Photocopier cap of [GLOB.copier_max_items] papers reached, all photocopiers/printers are now disabled. This may be the cause of any lag.")
			GLOB.copier_items_printed_logged = TRUE
		sleep(3 SECONDS)
		isPrinting = FALSE
		return

	playsound(loc, 'sound/goonstation/machines/printer_dotmatrix.ogg', 50, TRUE)
	flick("health_anim", src)
	sleep(3 SECONDS)
	var/obj/item/paper/P = new(drop_location())

	P.name = scan_title
	P.header += "<center><b>[scan_title]</b></center><br>"
	P.header += "<b>Время сканирования:</b> [station_time_timestamp()]<br><br>"
	P.header += "<hr>"

	if(scan_data["status"] == "MACHINE")
		P.header += "[scan_data["fieldStatus"]]<br>"
		for(var/finding in scan_data["traumaFindings"])
			P.header += "[finding]<br>"
		finish_print(P, user)
		return

	if(scan_data["status"] == 2)
		P.header += "Состояние: [span_color(scan_data["fieldStatus"] || "Смерть", "red")]<br>"
	else if(scan_data["fieldStatus"])
		P.header += "Состояние: [scan_data["fieldStatus"]]<br>"
	else
		P.header += "Состояние: [scan_data["status"] > 1 ? "[span_color("<b>Смерть</b>", "red")]" : scan_data["health"] > 0 ? "[scan_data["health"]]%" : "[span_color("<b>[scan_data["health"]]%</b>", "red")]"]<br>"

	if(!scan_data["fieldStatus"])
		P.header += "Тип повреждений: [span_color("Удушье", "#0080ff")]/[span_color("Отравление", "green")]/[span_color("Терм.", "#FF8000")]/[span_color("Мех.", "red")]<br>"
		P.header += "Уровень повреждений: [span_color("[scan_data["damageLevels"]["oxy"]]", "#0080ff")] - [span_color("[scan_data["damageLevels"]["tox"]]", "green")] - [span_color("[scan_data["damageLevels"]["burn"]]", "#FF8000")] - [span_color("[scan_data["damageLevels"]["brute"]]", "red")]<br>"
	P.header += "Температура тела: [scan_data["bodyTemperatureC"]] &deg;C ([scan_data["bodyTemperatureF"]] &deg;F)<br>"
	P.header += "Внутренняя температура тела: [scan_data["coreTemperatureC"]] &deg;C ([scan_data["coreTemperatureF"]] &deg;F)<br>"
	var/pulse_color = (scan_data["pulse_status"] == PULSE_NORM ? "#0080ff" : "red")
	var/pulse_text = "[scan_data["pulse"]] уд/мин."
	P.header += "Пульс: [span_color(pulse_text, pulse_color)]<br>"

	if(scan_data["genes"])
		if(scan_data["genes"] < 40)
			P.header += "[span_color("<b>Критическая генная нестабильность!</b>", "red")]<br>"
		else if(scan_data["genes"] < 70)
			P.header += "[span_color("<b>Тяжёлая генная нестабильность.</b>", "red")]<br>"
		else if(scan_data["genes"] < 85)
			P.header += "[span_color("Незначительная генная нестабильность.", "red")]<br>"
		else
			P.header += "Гены стабильны.<br>"

	if(scan_data["bloodData"])
		var/blood_percent = scan_data["bloodData"]["blood_percent"]
		var/blood_volume = scan_data["bloodData"]["blood_volume"]
		var/blood_type = scan_data["bloodData"]["blood_type"]
		var/blood_species = scan_data["bloodData"]["blood_species"]
		var/ru_blood_species = list(
			"Diona" = "Диона",
			"Drask" = "Драск",
			"Grey" = "Грей",
			"Human" = "Человек",
			"Tajaran" = "Таяран",
			"Vulpkanin" = "Вульпканин",
			"Skrell" = "Скрелл",
			"Nian" = "Ниан",
			"Unathi" = "Унатх",
			"Kidan" = "Кидан",
			"Vox" = "Вокс",
			"Wryn" = "Врин",
		)

		var/blood_species_text = ""
		if(ru_blood_species[blood_species])
			blood_species_text = ", кровь расы: [ru_blood_species[blood_species]]"

		if(blood_volume <= BLOOD_VOLUME_SAFE && blood_percent > BLOOD_VOLUME_OKAY)
			P.header += "Уровень крови: [span_color("НИЗКИЙ", "red")] - [blood_percent] %, [blood_volume] u, тип: [blood_type][blood_species_text].<br>"
		else if(blood_volume <= BLOOD_VOLUME_OKAY)
			P.header += "Уровень крови: [span_color("КРИТИЧЕСКИЙ", "red")] - [blood_percent] %, [blood_volume] u, тип: [blood_type][blood_species_text].<br>"
		else
			P.header += "Уровень крови: [blood_percent] %, [blood_volume] u, тип: [blood_type][blood_species_text]."

	if(scan_data["timeofdeath"])
		P.header += "Время смерти: [scan_data["timeofdeath"]]<br>"
		if(scan_data["timetodefibText"])
			P.header += span_color("&emsp;Субъект умер [scan_data["timetodefib"]] назад<br>", "red")
			P.header += "&emsp;Дефибриляция возможна!<br>"
		else
			P.header += span_color("&emsp;Субъект умер [scan_data["timetodefib"]] назад<br>", "red")

	if(scan_data["damageLocalization"])
		P.header += "<hr>"
		P.header += "Локализация повреждений, [span_color("Терм.", "#FF8000")]/[span_color("Мех.", "red")]:<br>"
		for(var/damage in scan_data["damageLocalization"])
			P.header += "&emsp;[span_notice(capitalize(damage["name"]))]: [span_color("[damage["burn"]]", "#FF8000")] - [span_color("[damage["brute"]]", "red")]<br>"

	if(!isnull(scan_data["flowPressure"]))
		P.header += "Перфузионное давление: [scan_data["flowPressure"]]% нормы.<br>"
		if(!isnull(scan_data["ventilation"]))
			P.header += "Вентиляция: [scan_data["ventilation"]]% нормы. [scan_data["saturationLabel"] || "Насыщение крови кислородом"]: [isnull(scan_data["saturation"]) ? "нет сигнала" : "[scan_data["saturation"]]%"].<br>"
		if(!isnull(scan_data["respiratoryRate"]))
			P.header += "Самостоятельное дыхание: [scan_data["respiratoryRate"]] в мин.<br>"
		if(scan_data["ecg"])
			P.header += "ЭКГ: [scan_data["ecg"]].<br>"
		if(scan_data["metabolism"])
			P.header += "Газообмен и обмен веществ: [scan_data["metabolism"]].<br>"
		P.header += "[scan_data["deliveryLabel"] || "Доставка кислорода"]: [scan_data["oxygenDelivery"]]% нормы.<br>"
	for(var/finding in scan_data["traumaFindings"])
		P.header += "[finding]<br>"
	if(scan_data["bleedingList"])
		for(var/bleeding in scan_data["bleedingList"])
			P.header += span_color("[bleeding].<br>", "red")

	if(scan_data["fractureList"])
		for(var/fracture in scan_data["fractureList"])
			P.header += span_color("Обнаружен перелом в [fracture].<br>", "red")

	if(scan_data["infectedList"])
		for(var/infection in scan_data["infectedList"])
			P.header += span_color("Заражение в [infection].<br>", "red")

	if(scan_data["extraFacture"] == 1)
		P.header += span_color("Обнаружен перелом. Локализация невозможна.<br>", "red")

	if(scan_data["extraBleeding"] == 1)
		P.header += span_color("Обнаружено внутреннее кровотечение. Локализация невозможна.<br>", "red")

	if(scan_data["reagentList"])
		P.header += "Обнаружены реагенты:<br>"
		for(var/reagent in scan_data["reagentList"])
			P.header += "&emsp;[reagent["volume"]]u [reagent["name"]] [reagent["overdosed"] == "1" ? " - <b>ПЕРЕДОЗИРОВКА</b>" : "."]<br>"
	else
		P.header += "<br>Реагенты не обнаружены.<br>"

	if(scan_data["addictionList"])
		P.header += "<b>Обнаружены зависимости от реагентов:</b><br>"
		for(var/addiction in scan_data["addictionList"])
			P.header += span_color("&emsp;[addiction["name"]] Стадия: [addiction["addiction_stage"]]/5<br>", "red")
	else
		P.header += "Зависимости от реагентов не обнаружены.<br>"

	P.header += "<hr>"

	if(scan_data["diseases"])
		for(var/disease in scan_data["diseases"])
			P.header += "[span_color("<b>Внимание: [disease["form"]]</b>", "red")]<br>"
			P.header += "&emsp;Название: [disease["name"]]<br>"
			P.header += "&emsp;Тип: [disease["additional_info"]]<br>"
			P.header += "&emsp;Стадия: [disease["stage"]]/[disease["max_stages"]]<br>"
			P.header += "&emsp;Лечение: [disease["cure_text"]]<br>"

	if(scan_data["heartCondition"] == ORGAN_STATUS_CRIT)
		P.header += "[span_color("<b>Внимание: Критическое состояние</b>", "#d82020")]<br>"
		P.header += "&emsp;Название: Остановка сердца<br>"
		P.header += "&emsp;Тип: Сердце пациента остановилось<br>"
		P.header += "&emsp;Стадия: 1/1<br>"
		P.header += "&emsp;Лечение: Электрический шок<br>"
	else if(scan_data["heartCondition"] == ORGAN_STATUS_NECROSIS)
		P.header += "[span_color("<b>Обнаружен некроз сердца.</b>", "#d82020")]<br>"
	else if(scan_data["heartCondition"] == ORGAN_STATUS_LESS)
		P.header += "[span_color("<b>Сердце не обнаружено.</b>", "#d82020")]<br>"

	if(scan_data["liverCondition"] == ORGAN_STATUS_NECROSIS)
		P.header += "[span_color("<b>Обнаружена острая печёночная недостаточность.</b>", "#d82020")]<br>"
	else if(scan_data["liverCondition"] == ORGAN_STATUS_LESS)
		P.header += "[span_color("<b>Печень не обнаружена.</b>", "#d82020")]<br>"

	if(scan_data["staminaStatus"] == 1)
		P.header += span_color("Обнаружено истощение.<br>", "blue")

	if(scan_data["cloneStatus"] > 0)
		P.header += "[span_color("Обнаружено [scan_data["cloneStatus"] > 30 ? "серьёзное" : "незначительное"] клеточное повреждение.", "#d82020")]<br>"

	if(scan_data["brainWorms"])
		P.header += "[span_color("Обнаружены отклонения в работе мозга.", "#d82020")]<br>"

	if(scan_data["brainDamage"] == ORGAN_STATUS_LESS)
		P.header += "[span_color("<b>Мозг не обнаружен.</b>", "#d82020")]<br>"
	else if(scan_data["brainDead"])
		P.header += "[span_color("<b>Мозг мёртв.</b>", "#d82020")]<br>"
	else if(scan_data["brainDamage"] >= 60)
		P.header += "[span_color("<b>Обнаружено серьёзное повреждение мозга.</b>", "#d82020")]<br>"
	else if(scan_data["brainDamage"] >= 10)
		P.header += "[span_color("Обнаружено значительное повреждение мозга.", "#d82020")]<br>"

	if(scan_data["implantDetect"])
		P.header += "Обнаружены кибернетические модификации:<br>"
		for(var/implant in scan_data["implantDetect"])
			P.header += "&emsp;[implant]<br>"

	P.header += "<hr>"
	P.header += "Тип страховки — [scan_data["insuranceType"]].<br>"
	P.header += "Требуемое количество очков страховки: [scan_data["reqInsurance"]].<br>"
	if(scan_data["insurance"])
		P.header += "Текущее количество очков страховки: [scan_data["insurance"]].<br>"

	finish_print(P, user)

/obj/item/healthanalyzer/proc/finish_print(obj/item/paper/P, mob/living/user)
	P.info += "<br><br><b>Заметки:</b><br>"

	if(in_range(user, src))
		user.put_in_hands(P, ignore_anim = FALSE)
		user.visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] дребезжит, после чего из окна печати выпадает лист бумаги."))
	GLOB.copier_items_printed++
	reports_printed++
	isPrinting = FALSE

/obj/item/healthanalyzer/proc/show_results(mob/user)
	SStgui.update_uis(src)
	ui_interact(user)

/obj/item/healthanalyzer/examine(mob/user)
	. = ..()
	if(scan_data)
		if(in_range(user, src) || isobserver(user))
			show_results(user)
		else
			. += span_notice("Нужно подойти ближе, чтобы прочесть содержмое.")

/obj/item/healthanalyzer/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/simple/trauma_doll))

/obj/item/healthanalyzer/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Healthanalyzer")
		ui.open()

/mob/living/carbon/human/proc/show_trauma_report(mob/user, window_only, advanced = TRUE, clinical = TRAUMA_SCAN_FULL)
	if(window_only)
		external_trauma_doll(user, clinical, advanced, TRUE)
	else
		to_chat(user, boxed_message("<b>[html_encode(name)]</b> · [inspection_summary(clinical, advanced)]<br>[external_trauma_doll(user, clinical, advanced)]"))

/obj/item/healthanalyzer/proc/live_subject(mob/user)
	var/mob/living/carbon/human/person = scanned
	if(!scan_data || !istype(person) || QDELETED(person) || !ishuman(user) || user.incapacitated || !user.Adjacent(src) || !user.Adjacent(person) || !person.IsReachableBy(user))
		return
	return person

/obj/item/healthanalyzer/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	switch(action)
		if("output", "window", "treat")
			var/mob/living/carbon/human/person = live_subject(usr)
			if(!person)
				if(action == "output" && scan_data?["traumaDoll"] && ishuman(scanned))
					var/mob/living/carbon/human/previous = scanned
					to_chat(usr, boxed_message("Сохранённый снимок · [html_encode(scan_title)]<br>[previous.render_trauma_card(scan_data["traumaDoll"])]"))
				else
					balloon_alert(usr, "подойдите к пациенту!")
				return TRUE
			if(action == "treat")
				return person.treat_from_doll(usr, params["part"], params["target"], TRAUMA_SCAN_MEDICAL)
			person.show_trauma_report(usr, action == "window", advanced, TRAUMA_SCAN_MEDICAL)
			return TRUE
		if("clear")
			to_chat(usr, "Вы очистили буфер данных [declent_ru(ACCUSATIVE)].")
			scan_data = null
			scan_title = null
			scanned = null
		if("localize")
			to_chat(usr, "Вы переключили локализацию повреждений [declent_ru(ACCUSATIVE)].")
			toggle_mode()
		if("print")
			if(!isPrinting)
				print_report(usr)
		if("insurance")
			do_insurance_collection(usr, scanned, connected_acc)
		else
			return TRUE

	SStgui.update_uis(src)
	playsound(loc, SFX_TERMINAL_TYPE, 25, TRUE)
	return TRUE

/obj/item/healthanalyzer/ui_data(mob/user)
	var/list/data = list()
	data["localize"] = mode
	data["advanced"] = advanced
	data["scan_title"] = scan_title
	data["theme"] = theme
	var/mob/living/carbon/human/person = live_subject(user)
	data["live"] = !!person
	data["scan_data"] = person ? medical_scan_results(person, mode, advanced, user, interactive = TRUE) : scan_data

	return data

/obj/item/healthanalyzer/proc/medical_scan_action(mob/living/user, atom/target, obj/item/healthanalyzer/scanner, mode, advanced)
	if(!user.IsAdvancedToolUser())
		to_chat(user, span_warning("Вам не хватает ловкости, чтобы использовать [declent_ru(ACCUSATIVE)]!"))
		balloon_alert(user, "невозможно!")
		return

	if((HAS_TRAIT(user, TRAIT_CLUMSY) || user.getBrainLoss() >= 60) && prob(50))
		user.visible_message(
			span_warning("[user] анализиру[PLUR_ET_YUT(user)] жизненные показатели пола!"),
			span_notice("Вы по глупости проанализировали жизненные показатели пола!")
		)
		var/list/data = list()
		data["status"] = "FLOOR"
		return data

	if(!ishuman(target))
		var/list/data = list()
		data["status"] = "ERROR"
		return data

	var/mob/living/carbon/human/scan_subject = null
	if(ishuman(target))
		scan_subject = target
	else if(istype(target, /obj/structure/closet/body_bag))
		var/obj/structure/closet/body_bag/B = target
		if(!B.opened)
			var/list/scan_content = list()
			for(var/mob/living/L in B.contents)
				scan_content.Add(L)

			if(length(scan_content) == 1)
				for(var/mob/living/carbon/human/L in scan_content)
					scan_subject = L
			else if(length(scan_content) > 1)
				balloon_alert(user, "внутри слишком много субъектов!")
				return
			else
				balloon_alert(user, "внутри пусто!")
				return

	if(!scan_subject)
		return

	if(user == target)
		user.visible_message(
			span_notice("[user] сканиру[PLUR_ET_YUT(user)] себя с помощью [declent_ru(GENITIVE)]."),
			span_notice("Вы сканируете себя с помощью [declent_ru(GENITIVE)].")
		)
	else
		user.visible_message(
			span_notice("[user] сканиру[PLUR_ET_YUT(user)] [target] с помощью [declent_ru(GENITIVE)]."),
			span_notice("Вы сканируете [target] с помощью [declent_ru(GENITIVE)].")
		)
	var/mob/living/carbon/human/H = target
	var/list/data = medical_scan_results(H, mode, advanced)
	scanner.scanned = scan_subject
	return data

/proc/add_metabolic_finding(list/findings, list/chart, zone, symbol, description)
	findings += description
	if(chart)
		trauma_mark(chart, zone, symbol, description)

/mob/living/carbon/human/proc/field_scan_vitals(advanced, list/chart)
	var/masked = HAS_TRAIT(src, TRAIT_FAKEDEATH)
	var/flow = masked ? 0 : effective_blood_flow()
	var/pressure = masked ? 0 : round(100 * field_perfusion_pressure(flow))
	var/list/vitals = list(
		"flowPressure" = pressure,
		"oxygenDelivery" = masked ? 0 : round(100 * oxygen_delivery(flow)),
		"deliveryLabel" = "Снабжение тканей",
	)
	var/obj/item/organ/internal/lungs/native_lungs = dna.species.has_organ[INTERNAL_ORGAN_LUNGS]
	if(native_lungs)
		var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
		vitals["ventilation"] = masked ? 0 : round(100 * field_ventilation())
		vitals["respiratoryRate"] = masked ? 0 : field_respiratory_rate()
		vitals["saturation"] = pressure ? round(100 * field_saturation()) : null
		if(lungs ? lungs.safe_plasma_min : initial(native_lungs.safe_plasma_min))
			vitals["saturationLabel"] = "Насыщение плазмой"
			vitals["deliveryLabel"] = "Доставка плазмы"
		else if(lungs ? lungs.safe_nitro_min : initial(native_lungs.safe_nitro_min))
			vitals["saturationLabel"] = "Насыщение азотом"
			vitals["deliveryLabel"] = "Доставка азота"
		else
			vitals["saturationLabel"] = "Насыщение кислородом"
			vitals["deliveryLabel"] = "Доставка кислорода"
	if(advanced)
		var/rate = field_electrical_rate(reading = TRUE)
		vitals["cardiacAdvice"] = field_cardiac_guidance()
		vitals["ecg"] = "[field_rhythm_description()][rate ? ", [rate] комплексов/мин" : ""]"
		if(chart && (rate < 60 || rate > 100 || undergoing_cardiac_arrest()))
			trauma_mark(chart, BODY_ZONE_CHEST, "rhythm", vitals["cardiacAdvice"] ? "[vitals["ecg"]] · [vitals["cardiacAdvice"]]" : vitals["ecg"])
		if(pressure)
			var/list/findings = list()
			var/metabolites = reagents.get_reagent_amount(/datum/reagent/toxic_metabolites)
			if(metabolites >= 5)
				add_metabolic_finding(findings, chart, "general", "toxin", "токсичные метаболиты ([round(metabolites, 0.1)] ед.)")
			if(retained_co2 < -0.15)
				add_metabolic_finding(findings, chart, BODY_ZONE_CHEST, "hypocapnia", "CO₂ снижен")
			else if(retained_co2 > 0.35)
				add_metabolic_finding(findings, chart, BODY_ZONE_CHEST, "hypercapnia", "CO₂ повышен")
			if(metabolic_acid_load > 0.25)
				add_metabolic_finding(findings, chart, "general", "acidosis", metabolic_acid_load > 0.65 ? "выраженный метаболический ацидоз" : "метаболический ацидоз")
			if(dna.species.has_organ[INTERNAL_ORGAN_KIDNEYS] && field_organ_function(INTERNAL_ORGAN_KIDNEYS) < 0.35)
				add_metabolic_finding(findings, chart, BODY_ZONE_PRECISE_GROIN, "kidneys", "почечная недостаточность")
			if(field_clotting_capacity() < 0.35)
				add_metabolic_finding(findings, chart, BODY_ZONE_PRECISE_GROIN, "liver", "печёночная недостаточность")
			vitals["metabolism"] = length(findings) ? findings.Join(", ") : "в пределах нормы"
	return vitals

/proc/medical_scan_results(mob/living/M, mode = 1, advanced = FALSE, mob/user, interactive = FALSE)
	var/mob/living/carbon/human/H = M
	var/list/data = list()
	var/list/chart = H.clinical_trauma_chart(TRAUMA_SCAN_MEDICAL)
	if(ismachineperson(H))
		data["status"] = "MACHINE"
		data["fieldStatus"] = H.inspection_summary(TRAUMA_SCAN_MEDICAL, advanced)
		data["traumaFindings"] = H.field_trauma_report(chart)
		data["traumaDoll"] = H.trauma_doll_data(chart, interactive ? user : null, TRAUMA_SCAN_MEDICAL)
		return data
	var/DNR = !H.ghost_can_reenter()
	if(HAS_TRAIT(H, TRAIT_FAKEDEATH))
		data["status"] = 2
	else
		data["status"] = H.stat
	data["pulse_status"] = H.pulse
	data["pulse"] = H.get_pulse(GETPULSE_TOOL)
	if(H.uses_field_trauma())
		data["fieldStatus"] = H.field_condition_text()
		data["pulse_status"] = H.handle_pulse(0)
		var/list/vitals = H.field_scan_vitals(advanced, chart)
		for(var/key in vitals)
			data[key] = vitals[key]
	data["traumaFindings"] = H.field_trauma_report(chart)
	data["traumaDoll"] = H.trauma_doll_data(chart, interactive ? user : null, TRAUMA_SCAN_MEDICAL)

	if(H.timeofdeath)
		data["timeofdeath"] = "[station_time_timestamp("hh:mm:ss", H.timeofdeath)]"
		var/tdelta = round(world.time - H.timeofdeath)
		if(tdelta < DEFIB_TIME_LIMIT && !DNR && !H.uses_field_trauma())
			data["timetodefib"] = "[DisplayTimeText(tdelta)]"
			data["timetodefibText"] = "Дефибриляция возможна!"
		else
			data["timetodefib"] = "[DisplayTimeText(tdelta)]"

	if(!data["fieldStatus"])
		data["health"] = H.health
		var/oxyDamage = "[H.getOxyLoss()]"
		if(HAS_TRAIT(H, TRAIT_FAKEDEATH))
			oxyDamage = "[max(rand(1,40), H.getOxyLoss(), (300 - (H.getToxLoss() + H.getFireLoss() + H.getBruteLoss())))]"
		data["damageLevels"] = list(
			oxy =  oxyDamage,
			tox = "[H.getToxLoss()]",
			burn = "[H.getFireLoss()]",
			brute = "[H.getBruteLoss()]",
		)

	data["bodyTemperatureC"] = "[H.bodytemperature-T0C]"
	data["bodyTemperatureF"] = "[H.bodytemperature*1.8-459.67]"
	data["coreTemperatureC"] = "[H.coretemperature - T0C]"
	data["coreTemperatureF"] = "[H.coretemperature * 1.8 - 459.67]"
	data["genes"] = H.gene_stability
	data["DRN"] = DNR
	data["hasIrradiated"] = HAS_TRAIT(H, TRAIT_IRRADIATED)

	var/current_blood_type = H.get_blood_type()
	if(current_blood_type)
		if(H.bleed_rate)
			data["bleed"] = TRUE

		var/blood_percent =  round((H.blood_volume / BLOOD_VOLUME_NORMAL)*100)
		var/blood_type = H.dna.blood_type
		var/blood_species = H.dna.species.blood_species

		if(current_blood_type != /datum/reagent/blood)
			var/datum/reagent/R = GLOB.chemical_reagents_list[current_blood_type]
			if(R)
				blood_type = R.name
			else
				blood_type = current_blood_type

		data["bloodData"] = list(
			blood_percent = blood_percent,
			blood_volume = H.blood_volume,
			blood_type = "[blood_type]",
			blood_species = "[blood_species]"
		)

	if(!data["fieldStatus"])
		var/list/damaged = H.get_damaged_organs(1,1)
		var/list/damageLocalization = list()
		if(length(damaged) > 0)
			for(var/obj/item/organ/external/org as anything in damaged)
				if(org.is_robotic())
					continue
				damageLocalization += list(list(
					name = "[org.name]",
					burn = "[org.burn_dam]",
					brute = "[org.brute_dam]"
				))
			data["damageLocalization"] = damageLocalization

	if(advanced)
		if(H.reagents)
			if(length(H.reagents.reagent_list))
				var/list/reagentList = list()
				for(var/datum/reagent/R in H.reagents.reagent_list)
					reagentList += list(list(
						volume = "[R.volume]",
						name = "[R.name]",
						overdosed = R.overdosed
					))
				data["reagentList"] = reagentList
			else
				data["reagentList"] = FALSE

			if(length(H.reagents.addiction_list))
				var/list/addictionList = list()
				for(var/datum/reagent/R in H.reagents.addiction_list)
					addictionList += list(list(
						name = "[R.name]",
						addiction_stage = "[R.addiction_stage]"
					))
				data["addictionList"] = addictionList
			else
				data["addictionList"] = FALSE

	var/list/diseases = list()
	for(var/thing in H.diseases)
		var/datum/disease/D = thing
		if(!(D.visibility_flags & HIDDEN_SCANNER))
			diseases += list(list(
				form = "[D.form]",
				name = "[D.name]",
				additional_info = "[D.additional_info]",
				stage = "[D.stage]",
				max_stages = "[D.max_stages]",
				cure_text = "[D.cure_text]"
				)
			)
	data["diseases"] = diseases

	if(H.undergoing_cardiac_arrest())
		var/obj/item/organ/internal/heart/heart = H.get_int_organ(/obj/item/organ/internal/heart)
		if(heart && !heart.is_dead())
			data["heartCondition"] = "CRIT"
		else if(heart && heart.is_dead())
			data["heartCondition"] = ORGAN_STATUS_NECROSIS
		else if(!heart)
			data["heartCondition"] = ORGAN_STATUS_LESS

	/// Dead or missing liver
	var/obj/item/organ/internal/liver/liver = H.get_int_organ(/obj/item/organ/internal/liver)
	if(!liver)
		if(!(HAS_TRAIT(H, TRAIT_LIVERLESS_METABOLISM) || HAS_TRAIT(H, TRAIT_NO_DNA)))
			data["liverCondition"] = ORGAN_STATUS_LESS
	else if(H.undergoing_liver_failure())
		data["liverCondition"] = ORGAN_STATUS_NECROSIS

	if(H.getStaminaLoss())
		data["staminaStatus"] = TRUE

	if(H.getCloneLoss())
		data["cloneStatus"] = H.getCloneLoss()

	if(H.borer?.controlling)
		data["brainWorms"] = TRUE

	if(H.get_int_organ(/obj/item/organ/internal/brain))
		data["brainDamage"] = H.getBrainLoss()
		data["brainDead"] = H.uses_field_trauma() ? H.field_brain_dead() : H.getBrainLoss() >= 100
	else
		data["brainDamage"] = ORGAN_STATUS_LESS

	var/list/fractureList = list()
	var/list/infectedList = list()
	var/list/bleedingList = list()
	for(var/name in H.bodyparts_by_name)
		var/obj/item/organ/external/bodypart = H.bodyparts_by_name[name]
		if(!bodypart || bodypart.is_robotic())
			continue
		var/limb = bodypart.declent_ru_base(PREPOSITIONAL)
		if(bodypart.has_fracture())
			var/list/check_list = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			if((bodypart.limb_zone in check_list) && !bodypart.is_splinted())
				fractureList += "[limb]"
		if(bodypart.has_infected_wound())
			infectedList += "[limb]"
		if(bodypart.surface_bleeding() > 0)
			var/bleeding = ""
			if(bodypart.has_arterial_bleeding())
				bleeding += "Артериальное кровотечение"
			else if(bodypart.has_heavy_bleeding())
				bleeding += "Обильное кровотечение"
			else
				bleeding += "Кровотечение"
			bleeding += "  в [limb]"
			if(bodypart.surface_bleeding() <= bodypart.bleedsuppress)
				bleeding += " – остановлено"

			bleedingList += bleeding

	data["fractureList"] = fractureList
	data["infectedList"] = infectedList
	data["bleedingList"] = bleedingList

	for(var/name in H.bodyparts_by_name)
		var/obj/item/organ/external/bodypart = H.bodyparts_by_name[name]
		if(!bodypart || bodypart.is_robotic())
			continue
		if(bodypart.has_fracture())
			data["extraFacture"] = TRUE
			break
	for(var/obj/item/organ/external/bodypart as anything in H.bodyparts)
		if(!bodypart.is_robotic() && bodypart.has_internal_bleeding())
			data["extraBleeding"] = TRUE
			break

	var/datum/money_account/acc = get_insurance_account(H)
	if(acc)
		data["insuranceType"] = "[acc.insurance_type]"
	else
		data["insuranceType"] = "Аккаунт не обнаружен."
	data["reqInsurance"] = "[get_req_insurance(H)]"
	if(acc)
		data["insurance"] = "[acc.insurance]"

	var/list/implant_detect = list()
	for(var/obj/item/organ/internal/cyberimp/cybernetics in H.internal_organs)
		if(cybernetics.is_robotic())
			implant_detect += "[cybernetics.name]"
	if(length(implant_detect))
		data["implantDetect"] = implant_detect

	return data

// This is the output to the chat
/proc/healthscan(mob/user, mob/living/target, mode = 1, advanced = FALSE, tochat = TRUE)
	var/list/scan_data = list()
	if(!ishuman(target))
		scan_data += "Состояние: [span_danger("ОШИБКА")]"
		scan_data += "Тип повреждений: [span_color("Удушье", "#0080ff")]/[span_color("Отравление", "green")]/[span_color("Терм.", "#FF8000")]/[span_color("Мех.", "red")]"
		scan_data += "Уровень повреждений: [span_color("?", "#0080ff")] - [span_color("?", "green")] - [span_color("?", "#FF8000")] - [span_color("?", "red")]"
		scan_data += "Температура тела: [target.bodytemperature-T0C] &deg;C ([target.bodytemperature*1.8-459.67] &deg;F)"
		scan_data += "Уровень крови: --- %, --- u, тип: ---"
		scan_data += "Пульс: [span_color("--- bpm.", "#0080ff")]"
		scan_data += "Гены не обнаружены."
		to_chat(user, custom_boxed_message("blue_box", "[jointext(scan_data, "<br>")]"))
		return

	var/mob/living/carbon/human/H = target
	if(ismachineperson(H))
		H.show_trauma_report(user, FALSE, advanced, TRAUMA_SCAN_MEDICAL)
		return
	var/fake_oxy = max(rand(1,40), H.getOxyLoss(), (300 - (H.getToxLoss() + H.getFireLoss() + H.getBruteLoss())))
	var/OX = H.getOxyLoss() > 50	?	"<b>[H.getOxyLoss()]</b>"		: H.getOxyLoss()
	var/TX = H.getToxLoss() > 50	?	"<b>[H.getToxLoss()]</b>"		: H.getToxLoss()
	var/BU = H.getFireLoss() > 50	?	"<b>[H.getFireLoss()]</b>"		: H.getFireLoss()
	var/BR = H.getBruteLoss() > 50	?	"<b>[H.getBruteLoss()]</b>"	: H.getBruteLoss()
	var/DNR = !H.ghost_can_reenter()
	if(H.stat == DEAD)
		if(H.uses_field_trauma())
			scan_data += "Состояние: [span_danger(H.field_condition_text())]"
		else if(DNR)
			scan_data += "Состояние: [span_danger("Смерть<b>\[НР\]</b>")]"
		else
			scan_data += "Состояние: [span_danger("Смерть")]"
	else //Если живой или отключка
		if(HAS_TRAIT(H, TRAIT_FAKEDEATH))
			OX = fake_oxy > 50			?	"<b>[fake_oxy]</b>"			: fake_oxy
			scan_data += "Состояние: [span_danger("Смерть")]"
		else if(H.uses_field_trauma())
			scan_data += "Состояние: [H.field_condition_text()]"
		else
			scan_data += "Состояние: [H.stat > 1 ? span_danger("Смерть") : (H.health > 0 ? "[H.health]%" : span_danger("[H.health]%"))]"

	if(!H.uses_field_trauma())
		scan_data += "Тип повреждений: [span_color("Удушье", "#0080ff")]/[span_color("Отравление", "green")]/[span_color("Терм.", "#FF8000")]/[span_color("Мех.", "red")]"
		scan_data += "Уровень повреждений: [span_color("[OX]", "#0080ff")] - [span_color("[TX]", "green")] - [span_color("[BU]", "#FF8000")] - [span_color("[BR]", "red")]"
	scan_data += "Температура тела: [H.bodytemperature-T0C] &deg;C ([H.bodytemperature*1.8-459.67] &deg;F)"
	scan_data += "Внутренняя температура тела: [H.coretemperature - T0C] &deg;C ([H.coretemperature * 1.8 - 459.67] &deg;F)"
	if(H.timeofdeath && (H.stat == DEAD || HAS_TRAIT(H, TRAIT_FAKEDEATH)))
		scan_data += "Время смерти: [station_time_timestamp("hh:mm:ss", H.timeofdeath)]"
		var/tdelta = round(world.time - H.timeofdeath)
		if(tdelta < DEFIB_TIME_LIMIT && !DNR && !H.uses_field_trauma())
			scan_data += span_danger("&emsp;Субъект умер [DisplayTimeText(tdelta)] назад")
			scan_data += span_danger("&emsp;Дефибриляция возможна!")
		else
			scan_data += span_danger("&emsp;Субъект умер [DisplayTimeText(tdelta)] назад")
	if(mode == 1 && !H.uses_field_trauma())
		var/list/damaged = H.get_damaged_organs(1,1)
		scan_data += "Локализация повреждений, [span_color("Терм.", "#FF8000")]/[span_color("Мех.", "red")]:"
		if(length(damaged) > 0)
			for(var/obj/item/organ/external/org as anything in damaged)
				if(org.is_robotic())
					continue
				scan_data += "&emsp;[span_notice(capitalize(org.name))]: [(org.burn_dam > 0) ? "[span_color("[org.burn_dam]", "#FF8000")]" : "[span_color("0", "#FF8000")]"] - [(org.brute_dam > 0) ? "[span_color("[org.brute_dam]", "red")]" : "[span_color("0", "red")]"]"
	if(advanced)
		if(H.reagents)
			if(length(H.reagents.reagent_list))
				scan_data += "Обнаружены реагенты:"
				for(var/datum/reagent/R in H.reagents.reagent_list)
					scan_data += "&emsp;[R.volume]u [R.name][R.overdosed ? " - [span_boldannounceic("ПЕРЕДОЗИРОВКА")]" : "."]"
			else
				scan_data += "Реагенты не обнаружены."
			if(length(H.reagents.addiction_list))
				scan_data += span_danger("Обнаружены зависимости от реагентов:")
				for(var/datum/reagent/R in H.reagents.addiction_list)
					scan_data += span_danger("&emsp;[R.name] Стадия: [R.addiction_stage]/5")
			else
				scan_data += "Зависимости от реагентов не обнаружены."
	for(var/thing in H.diseases)
		var/datum/disease/D = thing
		if(!(D.visibility_flags & HIDDEN_SCANNER))
			scan_data += span_warning("<b>Внимание: обнаружен [D.form]</b>")
			scan_data += "&emsp;Название: [D.name]"
			scan_data += "&emsp;Тип: [D.additional_info]"
			scan_data += "&emsp;Стадия: [D.stage]/[D.max_stages]"
			scan_data += "&emsp;Лечение: [D.cure_text]"
	if(H.undergoing_cardiac_arrest())
		var/obj/item/organ/internal/heart/heart = H.get_int_organ(/obj/item/organ/internal/heart)
		if(heart && !heart.is_dead())
			scan_data += span_warning("<b>Внимание: Критическое состояние</b>")
			scan_data += "&emsp;Название: Остановка сердца"
			scan_data += "&emsp;Тип: Сердце пациента остановилось"
			scan_data += "&emsp;Стадия: 1/1"
			scan_data += "&emsp;Лечение: Электрический шок"
		else if(heart && heart.is_dead())
			scan_data += span_alert("<b>Обнаружен некроз сердца.</b>")
		else if(!heart)
			scan_data += span_alert("<b>Сердце не обнаружено.</b>")

	var/obj/item/organ/internal/liver/liver = H.get_int_organ(/obj/item/organ/internal/liver)

	if(!liver)
		if(!(HAS_TRAIT(H, TRAIT_LIVERLESS_METABOLISM) || HAS_TRAIT(H, TRAIT_NO_DNA)))
			scan_data += span_alert("<b>Печень не обнаружена.</b>")
	else if(H.undergoing_liver_failure())
		scan_data += span_alert("<b>Обнаружена острая печёночная недостаточность.</b>")

	if(H.getStaminaLoss())
		scan_data += span_notice("Обнаружено истощение.")
	if(H.getCloneLoss())
		scan_data += span_warning("Обнаружено [H.getCloneLoss() > 30 ? "серьёзное" : "незначительное"] клеточное повреждение.")
	if(H.borer?.controlling)
		scan_data += span_warning("Обнаружены отклонения в работе мозга.")

	if(H.get_int_organ(/obj/item/organ/internal/brain))
		if(H.uses_field_trauma() ? H.field_brain_dead() : H.getBrainLoss() >= 100)
			scan_data += span_warning("Мозг мёртв.")
		else if(H.getBrainLoss() >= 60)
			scan_data += span_warning("Обнаружено серьёзное повреждение мозга.")
		else if(H.getBrainLoss() >= 10)
			scan_data += span_warning("Обнаружено значительное повреждение мозга.")
	else
		scan_data += span_warning("Мозг не обнаружен.")

	SEND_SIGNAL(target, COMSIG_LIVING_HEALTHSCAN, scan_data, advanced, user, mode, tochat)

	for(var/name in H.bodyparts_by_name)
		var/obj/item/organ/external/bodypart = H.bodyparts_by_name[name]
		if(!bodypart || bodypart.is_robotic())
			continue
		if(bodypart.has_fracture())
			var/list/check_list = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			if((bodypart.limb_zone in check_list) && !bodypart.is_splinted())
				scan_data += span_warning("Обнаружен перелом в [GLOB.body_zone[bodypart.limb_zone][PREPOSITIONAL]].")
		if(bodypart.has_infected_wound())
			scan_data += span_warning("Заражение в [GLOB.body_zone[bodypart.limb_zone][PREPOSITIONAL]].")

	for(var/name in H.bodyparts_by_name)
		var/obj/item/organ/external/bodypart = H.bodyparts_by_name[name]
		if(!bodypart || bodypart.is_robotic())
			continue
		if(bodypart.surface_bleeding() > 0)
			var/bleed_stat = ""
			if(bodypart.has_arterial_bleeding())
				bleed_stat += "артериальное "
			else if(bodypart.has_heavy_bleeding())
				bleed_stat += "обильное "

			if(bodypart.surface_bleeding() <= bodypart.bleedsuppress)
				bleed_stat += "остановленное "

			scan_data += span_warning("Обнаружено [bleed_stat]кровотечение в [bodypart.declent_ru(PREPOSITIONAL)].")
	for(var/name in H.bodyparts_by_name)
		var/obj/item/organ/external/bodypart = H.bodyparts_by_name[name]
		if(!bodypart || bodypart.is_robotic())
			continue
		if(bodypart.has_fracture())
			scan_data += span_warning("Обнаружены переломы. Локализация невозможна.")
			break
	for(var/obj/item/organ/external/bodypart as anything in H.bodyparts)
		if(!bodypart.is_robotic() && bodypart.has_internal_bleeding())
			scan_data += span_warning("Обнаружено внутреннее кровотечение. Локализация невозможна.")
			break
	var/current_blood_type = H.get_blood_type()
	if(current_blood_type)
		if(H.bleed_rate)
			scan_data += span_danger("Обнаружено кровотечение.")
		var/blood_percent =  round((H.blood_volume / BLOOD_VOLUME_NORMAL)*100)
		var/blood_type = H.dna.blood_type
		var/blood_species = H.dna.species.blood_species
		var/ru_blood_species = list(
			"Diona" = "Диона",
			"Drask" = "Драск",
			"Grey" = "Грей",
			"Human" = "Человек",
			"Tajaran" = "Таяран",
			"Vulpkanin" = "Вульпканин",
			"Skrell" = "Скрелл",
			"Nian" = "Ниан",
			"Unathi" = "Унатх",
			"Kidan" = "Кидан",
			"Vox" = "Вокс",
			"Wryn" = "Врин",
		)
		var/blood_species_text = ""
		if(ru_blood_species[blood_species])
			blood_species_text = ", кровь расы: [ru_blood_species[blood_species]]"

		if(current_blood_type != /datum/reagent/blood)//special blood substance
			var/datum/reagent/R = GLOB.chemical_reagents_list[current_blood_type]
			if(R)
				blood_type = R.name
			else
				blood_type = current_blood_type

		if(H.blood_volume <= BLOOD_VOLUME_SAFE && H.blood_volume > BLOOD_VOLUME_OKAY)
			scan_data += "Уровень крови: [span_danger("НИЗКИЙ")] - [blood_percent] %, [H.blood_volume] u, тип: [blood_type][blood_species_text]."
		else if(H.blood_volume <= BLOOD_VOLUME_OKAY)
			scan_data += "Уровень крови: [span_danger("<b>КРИТИЧЕСКИЙ</b>")] - [blood_percent] %, [H.blood_volume] u, тип: [blood_type][blood_species_text]."
		else
			scan_data += "Уровень крови: [blood_percent] %, [H.blood_volume] u, тип: [blood_type][blood_species_text]."

	if(H.uses_field_trauma())
		var/list/vitals = H.field_scan_vitals(advanced)
		if(!isnull(vitals["ventilation"]))
			var/saturation = isnull(vitals["saturation"]) ? "нет сигнала" : "[vitals["saturation"]]%"
			scan_data += "Самостоятельное дыхание: [vitals["respiratoryRate"]] в мин. Вентиляция: [vitals["ventilation"]]% нормы. [vitals["saturationLabel"]]: [saturation]."
		scan_data += "Перфузионное давление: [vitals["flowPressure"]]% нормы. [vitals["deliveryLabel"]]: [vitals["oxygenDelivery"]]% нормы."
		if(vitals["ecg"])
			scan_data += "ЭКГ: [vitals["ecg"]]."
		if(vitals["cardiacAdvice"])
			scan_data += vitals["cardiacAdvice"]
		if(vitals["metabolism"])
			scan_data += "Газообмен и обмен веществ: [vitals["metabolism"]]."
		scan_data += H.field_trauma_report(H.clinical_trauma_chart(isobserver(user) ? TRUE : TRAUMA_SCAN_MEDICAL))
	var/pulse_color = (H.pulse == PULSE_NORM ? "#0080ff" : "red")
	var/pulse_text = "[H.get_pulse(GETPULSE_TOOL)] уд/мин."
	scan_data += "Пульс: [span_color(pulse_text, pulse_color)]"
	var/list/implant_detect = list()
	for(var/obj/item/organ/internal/cyberimp/cybernetics in H.internal_organs)
		if(cybernetics.is_robotic())
			implant_detect += "&emsp;[cybernetics.name]"
	if(length(implant_detect))
		scan_data += "Обнаружены кибернетические модификации:"
		scan_data += implant_detect
	if(H.gene_stability < 40)
		scan_data += span_userdanger("Критическая генная нестабильность.")
	else if(H.gene_stability < 70)
		scan_data += span_danger("Тяжёлая генная нестабильность.")
	else if(H.gene_stability < 85)
		scan_data += span_warning("Незначительная генная нестабильность.")
	else
		scan_data += "Гены стабильны."

	var/datum/money_account/acc = get_insurance_account(H)
	if(acc)
		scan_data += "Тип страховки — [acc.insurance_type]."
	else
		scan_data += "Аккаунт не обнаружен."
	scan_data += "Требуемое количество очков страховки: [get_req_insurance(H)]."
	if(acc)
		scan_data += "Текущее количество очков страховки: [acc.insurance]."
	to_chat(user, custom_boxed_message("blue_box", "[jointext(scan_data, "<br>")]"))

/obj/item/healthanalyzer/proc/toggle_mode()
	mode = !mode
	switch(mode)
		if(1)
			to_chat(usr, "Локализация повреждений включена.")
		if(0)
			to_chat(usr, "Локализация повреждений выключена.")

/obj/item/healthanalyzer/update_overlays()
	. = ..()
	if(advanced)
		. += "advanced"

/obj/item/healthanalyzer/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/healthupgrade))
		add_fingerprint(user)
		if(advanced)
			balloon_alert(user, "уже установлено!")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		balloon_alert(user, "модуль установлен")
		if(I.usesound)
			playsound(loc, I.usesound, 50, TRUE)
		advanced = TRUE
		update_icon(UPDATE_OVERLAYS)
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(is_id_card(I))
		add_fingerprint(user)
		if(!advanced)
			to_chat(user, span_warning("Для привязки счёта требуется наличие продвинутого модуля сканирования."))
			return ATTACK_CHAIN_PROCEED

		var/obj/item/card/id/id = I

		if(!id.associated_account_number)
			to_chat(user, span_warning("Привязанный аккаунт не обнаружен."))
			return ATTACK_CHAIN_PROCEED

		connected_acc = id.associated_account_number
		to_chat(user, span_notice("Аккаунт привязан."))
		if(I.usesound)
			playsound(loc, I.usesound, 50, TRUE)
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/healthanalyzer/advanced
	advanced = TRUE

/obj/item/healthanalyzer/advanced/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/healthupgrade
	name = "health analyzer upgrade"
	desc = "Модуль, устанавливаемый на анализатор здоровья для расширения его функционала."
	icon = 'icons/obj/device.dmi'
	icon_state = "healthupgrade"
	w_class = WEIGHT_CLASS_TINY
	origin_tech = "magnets=2;biotech=2"
	usesound = 'sound/items/deconstruct.ogg'
	custom_price = PAYCHECK_LOWER / 1.5

/obj/item/healthupgrade/get_ru_names()
	return alist(
		NOMINATIVE = "модуль улучшения анализатора здоровья",
		GENITIVE = "модуля улучшения анализатора здоровья",
		DATIVE = "модулю улучшения анализатора здоровья",
		ACCUSATIVE = "модуль улучшения анализатора здоровья",
		INSTRUMENTAL = "модулем улучшения анализатора здоровья",
		PREPOSITIONAL = "модуле улучшения анализатора здоровья",
	)

/obj/item/healthanalyzer/gem_analyzer
	name = "eye of health"
	desc = "Необычный самоцвет в форме сердца. Позволяет пользователю ощущать раны и болезни других существ на метафизическом уровне. Магия, не иначе."
	icon_state = "gem_analyzer"
	item_state = "gem_analyzer"
	origin_tech = null

/obj/item/healthanalyzer/gem_analyzer/get_ru_names()
	return alist(
		NOMINATIVE = "глаз здоровья",
		GENITIVE = "глаза здоровья",
		DATIVE = "глазу здоровья",
		ACCUSATIVE = "глаз здоровья",
		INSTRUMENTAL = "глазом здоровья",
		PREPOSITIONAL = "глазе здоровья",
	)

/obj/item/healthanalyzer/gem_analyzer/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

#undef ORGAN_STATUS_LESS
#undef ORGAN_STATUS_NECROSIS
#undef ORGAN_STATUS_CRIT
