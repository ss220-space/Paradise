/obj/machinery/computer/mecha
	name = "exosuit control console"
	gender = FEMALE
	icon_keyboard = "rd_key"
	icon_screen = "mecha"
	light_color = LIGHT_COLOR_LAVENDER
	req_access = list(ACCESS_ROBOTICS)
	circuit = /obj/item/circuitboard/mecha_control
	var/list/located = list()
	var/screen = 0

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/machinery/computer/mecha/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/machinery/computer/mecha/get_ru_names()
	if(initial(name) != /obj/machinery/computer/mecha::name)
		return ..()
	return alist(
		NOMINATIVE = "консоль управления экзоскелетами",
		GENITIVE = "консоли управления экзоскелетами",
		DATIVE = "консоли управления экзоскелетами",
		ACCUSATIVE = "консоль управления экзоскелетами",
		INSTRUMENTAL = "консолью управления экзоскелетами",
		PREPOSITIONAL = "консоли управления экзоскелетами",
	)

/obj/machinery/computer/mecha/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/computer/mecha/attack_hand(mob/user)
	if(..())
		return TRUE

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/computer/mecha/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MechaControlConsole", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/mecha/ui_data(mob/user)
	var/list/data = list()
	data["beacons"] = list()
	var/list/trackerlist = list()
	for(var/stompy in GLOB.mechas_list)
		var/obj/mecha/MC = stompy
		trackerlist += MC.trackers
	for(var/thing in trackerlist)
		var/obj/item/mecha_parts/mecha_tracking/TR = thing
		var/list/tr_data = TR.retrieve_data()
		if(tr_data)
			data["beacons"] += list(tr_data)

	return data

/obj/machinery/computer/mecha/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("send_message")
			var/obj/item/mecha_parts/mecha_tracking/MT = locateUID(params["mt"])
			if(istype(MT))
				var/message = strip_html_simple(tgui_input_text(usr, "Введите сообщение", "Передать сообщение"))
				if(!message || !trim(message) || ..())
					return FALSE
				var/obj/mecha/M = MT.in_mecha()
				if(M)
					M.occupant_message(message)
				return TRUE
		if("shock")
			var/obj/item/mecha_parts/mecha_tracking/MT = locateUID(params["mt"])
			if(istype(MT))
				MT.shock()
				return TRUE

/obj/item/mecha_parts/mecha_tracking
	name = "Exosuit tracking beacon"
	gender = MALE
	desc = "Устройство для передачи данных экзоскелета."
	icon = 'icons/obj/device.dmi'
	icon_state = "motion2"
	w_class = WEIGHT_CLASS_SMALL
	origin_tech = "programming=2;magnets=2"
	var/ai_beacon = FALSE //If this beacon allows for AI control. Exists to avoid using istype() on checking.

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_tracking/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_tracking/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_tracking::name)
		return ..()
	return alist(
		NOMINATIVE = "маяк отслеживания экзоскелетов",
		GENITIVE = "маяка отслеживания экзоскелетов",
		DATIVE = "маяку отслеживания экзоскелетов",
		ACCUSATIVE = "маяк отслеживания экзоскелетов",
		INSTRUMENTAL = "маяком отслеживания экзоскелетов",
		PREPOSITIONAL = "маяке отслеживания экзоскелетов",
	)

/obj/item/mecha_parts/mecha_tracking/proc/get_mecha_info_text()
	if(!in_mecha())
		return FALSE
	var/obj/mecha/M = loc
	var/cell_charge = M.get_charge()
	var/area/A = get_area(M)
	var/area_name = (A && A.name == initial(A.name)) ? A.declent_ru(NOMINATIVE) : A?.name
	var/obj/item/mecha_parts/mecha_equipment/left_equipment = M.selected_equipment_in_hands[MECH_HAND_LEFT]
	var/obj/item/mecha_parts/mecha_equipment/right_equipment = M.selected_equipment_in_hands[MECH_HAND_RIGHT]
	var/answer = {"<b>Название:</b> [M.name]
						<b>Целостность:</b> [M.obj_integrity / M.max_integrity * 100]%
						<b>Заряд батареи:</b> [isnull(cell_charge)?"Не обнаружена":"[M.cell.percent()]%"]
						<b>Давление в баллоне:</b> [M.internal_tank.return_pressure()] кПа
						<b>Пилот:</b> [M.occupant||"Нет"]
						<b>Местоположение:</b> [sanitize(area_name)||UNKNOWN_STATUS_RUS]
						<b>Левая рука:</b> [left_equipment?.declent_ru(NOMINATIVE) || "Нет"]<br>
						<b>Правая рука:</b> [right_equipment?.declent_ru(NOMINATIVE) || "Нет"]<br>
						"}
	if(istype(M, /obj/mecha/working))
		var/obj/mecha/working/RM = M
		answer += "<b>Занято грузового пространства:</b> [length(RM.cargo) / RM.cargo_capacity * 100]%<br>"

	return answer

/obj/item/mecha_parts/mecha_tracking/proc/retrieve_data()
	var/list/data = list()
	if(!in_mecha())
		return FALSE
	var/obj/mecha/M = loc
	data["uid"] = UID()
	data["charge"] = M.get_charge()
	data["name"] = M.name
	data["health"] = M.obj_integrity
	data["maxHealth"] = M.max_integrity
	data["cell"] = M.cell
	if(M.cell)
		data["cellCharge"] = M.cell.charge
		data["cellMaxCharge"] = M.cell.charge
	data["airtank"] = M.internal_tank.return_pressure()
	data["pilot"] = M.occupant
	var/area/mecha_area = get_area(M)
	data["location"] = (mecha_area && mecha_area.name == initial(mecha_area.name)) ? mecha_area.declent_ru(NOMINATIVE) : mecha_area?.name
	var/obj/item/mecha_parts/mecha_equipment/left_equipment = M.selected_equipment_in_hands[MECH_HAND_LEFT]
	var/obj/item/mecha_parts/mecha_equipment/right_equipment = M.selected_equipment_in_hands[MECH_HAND_RIGHT]
	data["active_left"] = left_equipment?.declent_ru(NOMINATIVE)
	data["active_right"] = right_equipment?.declent_ru(NOMINATIVE)
	if(istype(M, /obj/mecha/working/ripley))
		var/obj/mecha/working/ripley/RM = M
		data["cargoUsed"] = length(RM.cargo)
		data["cargoMax"] = RM.cargo_capacity
	return data

/obj/item/mecha_parts/mecha_tracking/emp_act()
	. = ..()
	qdel(src)

/obj/item/mecha_parts/mecha_tracking/proc/in_mecha()
	if(ismecha(loc))
		return loc
	return FALSE

/obj/item/mecha_parts/mecha_tracking/proc/shock()
	var/obj/mecha/M = in_mecha()
	if(M)
		M.emp_act(EMP_LIGHT)
	qdel(src)

/obj/item/mecha_parts/mecha_tracking/ai_control
	name = "exosuit AI control beacon"
	desc = "Устройство для передачи данных экзоскелета. Также позволяет активному ИИ управлять экзоскелетом."
	origin_tech = "programming=3;magnets=2;engineering=2"
	ai_beacon = TRUE

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_tracking/ai_control/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_tracking/ai_control/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_tracking/ai_control::name)
		return ..()
	return alist(
		NOMINATIVE = "маяк управления экзоскелетом через ИИ",
		GENITIVE = "маяка управления экзоскелетом через ИИ",
		DATIVE = "маяку управления экзоскелетом через ИИ",
		ACCUSATIVE = "маяк управления экзоскелетом через ИИ",
		INSTRUMENTAL = "маяком управления экзоскелетом через ИИ",
		PREPOSITIONAL = "маяке управления экзоскелетом через ИИ",
	)

/obj/item/storage/box/mechabeacons
	name = "Exosuit Tracking Beacons"
	gender = FEMALE

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/storage/box/mechabeacons/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/storage/box/mechabeacons/get_ru_names()
	if(initial(name) != /obj/item/storage/box/mechabeacons::name)
		return ..()
	return alist(
		NOMINATIVE = "коробка маяков отслеживания экзоскелетов",
		GENITIVE = "коробки маяков отслеживания экзоскелетов",
		DATIVE = "коробке маяков отслеживания экзоскелетов",
		ACCUSATIVE = "коробку маяков отслеживания экзоскелетов",
		INSTRUMENTAL = "коробкой маяков отслеживания экзоскелетов",
		PREPOSITIONAL = "коробке маяков отслеживания экзоскелетов",
	)

/obj/item/storage/box/mechabeacons/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/mecha_parts/mecha_tracking(src)

