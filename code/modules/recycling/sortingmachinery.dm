/obj/structure/bigDelivery
	name = "large parcel"
	gender = FEMALE
	desc = "Большая посылка в упаковочной бумаге."
	icon = 'icons/obj/storage/boxes.dmi'
	icon_state = "deliverycloset"
	density = TRUE
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	var/obj/wrapped
	var/init_welded = FALSE
	var/giftwrapped = FALSE
	var/sortTag = 0
	var/cc_tag

/obj/structure/bigDelivery/get_ru_names()
	return alist(
		NOMINATIVE = "большая посылка",
		GENITIVE = "большой посылки",
		DATIVE = "большой посылке",
		ACCUSATIVE = "большую посылку",
		INSTRUMENTAL = "большой посылкой",
		PREPOSITIONAL = "большой посылке",
	)

/obj/structure/bigDelivery/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOVABLE_DISPOSING, PROC_REF(disposal_handling))

/obj/structure/bigDelivery/Destroy(force)
	var/turf/our_turf = get_turf(src)
	for(var/atom/movable/thing as anything in contents)
		thing.forceMove(our_turf)
		qdel(thing, force)

	wrapped = null
	return ..()

/obj/structure/bigDelivery/proc/disposal_handling(disposal_source, obj/structure/disposalholder/disposal_holder, obj/machinery/disposal/disposal_machine, hasmob)
	SIGNAL_HANDLER

	if(!hasmob && sortTag)
		disposal_holder.destinationTag = sortTag

/obj/structure/bigDelivery/ex_act(severity, target)
	for(var/atom/movable/thing as anything in contents)
		thing.ex_act()
		CHECK_TICK
	return ..()

/obj/structure/bigDelivery/examine(mob/user)
	. = ..()
	if(sortTag)
		. += span_notice("Адрес доставки посылки: [tagger_destination_ru(sortTag)], [station_name()].")
	if(cc_tag)
		. += span_notice("Адрес доставки посылки: [cc_tag], Центральное командование.")

/obj/structure/bigDelivery/attack_hand(mob/user)
	var/turf/our_turf = get_turf(src)
	playsound(our_turf, 'sound/items/poster_ripped.ogg', 50, TRUE)
	if(wrapped)
		wrapped.forceMove(our_turf)
		if(iscloset(wrapped))
			var/obj/structure/closet/closet = wrapped
			closet.add_fingerprint(user)
			closet.welded = init_welded
		wrapped = null
	for(var/atom/movable/thing as anything in src)
		thing.add_fingerprint(user)
		thing.forceMove(our_turf)
	qdel(src)

/obj/structure/bigDelivery/update_icon_state()
	if(!wrapped)
		icon_state = initial(icon_state)
		return
	var/holding_crate = is_crate(wrapped)
	if(giftwrapped)
		icon_state = holding_crate ? "deliverycrate" : "deliverycloset"
		return
	icon_state = "delivery[holding_crate ? "crate" : "closet"][(sortTag || cc_tag) ? "_labeled" : ""]"	// label should be an overlay

/obj/structure/bigDelivery/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(is_pen(I))
		rename_interactive(user, I)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/destTagger))
		add_fingerprint(user)
		var/obj/item/destTagger/tagger = I
		if(sortTag == tagger.currTag && cc_tag == tagger.currcc_tag)
			to_chat(user, span_warning("У посылки уже указан этот адрес."))
			return ATTACK_CHAIN_PROCEED
		if(tagger.currcc_tag)
			to_chat(user, span_notice("*[uppertext(tagger.currcc_tag)]*"))
			cc_tag = tagger.currcc_tag
		else
			to_chat(user, span_notice("*[uppertext(tagger_destination_ru(tagger.currTag))]*"))
			sortTag = tagger.currTag
		update_icon(UPDATE_ICON_STATE)
		playsound(loc, 'sound/machines/twobeep.ogg', 100, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/shippingPackage))
		add_fingerprint(user)
		var/obj/item/shippingPackage/shipping = I
		if(shipping.sealed)
			to_chat(user, span_warning("Упаковка запечатана."))
			return ATTACK_CHAIN_PROCEED
		if(!user.temporarily_remove_item_from_inventory(shipping))
			return ..()
		sortTag = shipping.sortTag
		update_icon(UPDATE_ICON_STATE)
		to_chat(user, span_notice("Вы снимаете этикетку с почтовой упаковки и прикрепляете её к посылке."))
		playsound(loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
		qdel(shipping)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/stack/wrapping_paper))
		add_fingerprint(user)
		var/obj/item/stack/wrapping_paper/paper = I
		if(giftwrapped)
			to_chat(user, span_warning("Посылка уже обёрнута в подарочную бумагу."))
			return ATTACK_CHAIN_PROCEED
		var/create_tube = paper.get_amount() - 3 == 0
		if(!paper.use(3))
			to_chat(user, span_warning("Нужно не менее трёх единиц упаковочной бумаги."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] оборачива[PLUR_ET_YUT(user)] посылку в праздничную бумагу."),
			span_notice("Вы оборачиваете посылку в праздничную бумагу."),
		)
		giftwrapped = TRUE
		update_icon(UPDATE_ICON_STATE)
		greyscale_config = text2path("/datum/greyscale_config/gift[icon_state]")
		set_greyscale_colors(colors = paper.greyscale_colors)
		if(create_tube)
			var/obj/item/c_tube/tube = new(user.drop_location())
			tube.add_fingerprint(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/smallDelivery
	name = "small parcel"
	gender = FEMALE
	desc = "Небольшая посылка в упаковочной бумаге."
	icon = 'icons/obj/storage/boxes.dmi'
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	icon_state = "deliverycrate1"
	item_state = "delivery_crate5"
	var/obj/item/wrapped
	var/giftwrapped = FALSE
	var/sortTag = 0

/obj/item/smallDelivery/get_ru_names()
	return alist(
		NOMINATIVE = "маленькая посылка",
		GENITIVE = "маленькой посылки",
		DATIVE = "маленькой посылке",
		ACCUSATIVE = "маленькую посылку",
		INSTRUMENTAL = "маленькой посылкой",
		PREPOSITIONAL = "маленькой посылке",
	)

/obj/item/smallDelivery/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOVABLE_DISPOSING, PROC_REF(disposal_handling))

/obj/item/smallDelivery/Destroy()
	QDEL_NULL(wrapped)
	return ..()

/obj/item/smallDelivery/proc/disposal_handling(disposal_source, obj/structure/disposalholder/disposal_holder, obj/machinery/disposal/disposal_machine, hasmob)
	SIGNAL_HANDLER

	if(!hasmob && sortTag)
		disposal_holder.destinationTag = sortTag

/obj/item/smallDelivery/ex_act(severity, target)
	for(var/atom/movable/thing as anything in contents)
		thing.ex_act()
		CHECK_TICK
	return ..()

/obj/item/smallDelivery/emp_act(severity)
	..()
	for(var/atom/movable/thing as anything in contents)
		thing.emp_act(severity)

/obj/item/smallDelivery/attack_self(mob/user)
	if(wrapped) //sometimes items can disappear. For example, bombs. --rastaf0
		wrapped.forceMove(drop_location())
		user.put_in_hands(wrapped)
		wrapped = null
	playsound(loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
	qdel(src)

/obj/item/smallDelivery/update_icon_state()
	if(!wrapped)
		icon_state = initial(icon_state)
		return
	var/weight_number
	if(wrapped.w_class < 1)
		weight_number = 1
	else if(wrapped.w_class > 5)
		weight_number = 5
	else
		weight_number = wrapped.w_class
	if(giftwrapped)
		icon_state = "deliverypackage[weight_number]"
		return
	icon_state = "deliverycrate[weight_number][sortTag ? "_labeled" : ""]"	// label should be an overlay

/obj/item/smallDelivery/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		rename_interactive(user, I)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/destTagger))
		add_fingerprint(user)
		var/obj/item/destTagger/tagger = I
		if(sortTag == tagger.currTag)
			to_chat(user, span_warning("У посылки уже указан этот адрес."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("*[uppertext(tagger_destination_ru(tagger.currTag))]*"))
		sortTag = tagger.currTag
		update_icon(UPDATE_ICON_STATE)
		playsound(loc, 'sound/machines/twobeep.ogg', 100, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/shippingPackage))
		add_fingerprint(user)
		var/obj/item/shippingPackage/shipping = I
		if(shipping.sealed)
			to_chat(user, span_warning("Упаковка запечатана."))
			return ATTACK_CHAIN_PROCEED
		if(!user.temporarily_remove_item_from_inventory(shipping))
			return ..()
		sortTag = shipping.sortTag
		update_icon(UPDATE_ICON_STATE)
		to_chat(user, span_notice("Вы снимаете этикетку с почтовой упаковки и прикрепляете её к посылке."))
		playsound(loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
		qdel(shipping)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/stack/wrapping_paper))
		add_fingerprint(user)
		var/obj/item/stack/wrapping_paper/paper = I
		if(giftwrapped)
			to_chat(user, span_warning("Посылка уже обёрнута в подарочную бумагу."))
			return ATTACK_CHAIN_PROCEED
		var/create_tube = paper.get_amount() - 1 == 0
		if(!paper.use(1))
			to_chat(user, span_warning("Нужна хотя бы одна единица упаковочной бумаги."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] оборачива[PLUR_ET_YUT(user)] посылку в праздничную бумагу."),
			span_notice("Вы оборачиваете посылку в праздничную бумагу."),
		)
		giftwrapped = TRUE
		update_icon(UPDATE_ICON_STATE)
		greyscale_config = text2path("/datum/greyscale_config/gift[icon_state]")
		set_greyscale_colors(colors = paper.greyscale_colors)
		if(create_tube)
			var/obj/item/c_tube/tube = new(user.drop_location())
			tube.add_fingerprint(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/stack/packageWrap
	desc = "Рулон бумаги для упаковки посылок и грузов."
	name = "package wrapper"
	gender = FEMALE
	icon_state = "deliveryPaper"
	singular_name = "package wrapper"
	item_flags = NOBLUDGEON
	amount = 25
	max_amount = 25
	resistance_flags = FLAMMABLE
	var/static/list/no_wrap = typecacheof(list(
		/obj/item/shippingPackage,
		/obj/item/smallDelivery,
		/obj/structure/bigDelivery,
		/obj/item/evidencebag,
		/obj/structure/closet/body_bag,
		/obj/item/twohanded/required,
		/obj/item/storage,
		/obj/item/mecha_parts/chassis
	))

/obj/item/stack/packageWrap/get_ru_names()
	return alist(
		NOMINATIVE = "упаковочная бумага",
		GENITIVE = "упаковочной бумаги",
		DATIVE = "упаковочной бумаге",
		ACCUSATIVE = "упаковочную бумагу",
		INSTRUMENTAL = "упаковочной бумагой",
		PREPOSITIONAL = "упаковочной бумаге",
	)

/obj/item/stack/packageWrap/afterattack(obj/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag)
		return
	if(!istype(target))	//this really shouldn't be necessary (but it is).	-Pete
		return
	if(is_type_in_typecache(target, no_wrap))
		to_chat(user, span_warning("Нельзя упаковать [target.declent_ru(ACCUSATIVE)]."))
		return
	if(target.anchored)
		to_chat(user, span_warning("Сначала нужно открепить [target.declent_ru(ACCUSATIVE)]."))
		return
	if(!isturf(target.loc))	// saves from a lot of checks later
		to_chat(user, span_warning("Для упаковки [target.declent_ru(ACCUSATIVE)] нужно положить на пол."))
		return

	var/create_tube = FALSE
	if(isitem(target))
		var/obj/item/item = target
		create_tube = get_amount() - 1 == 0
		if(!use(1))
			to_chat(user, span_warning("Нужна хотя бы одна единица упаковочной бумаги."))
			return
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] упаковыва[PLUR_ET_YUT(user)] [item.declent_ru(ACCUSATIVE)]."),
			span_notice("Вы упаковываете [item.declent_ru(ACCUSATIVE)]."),
		)
		var/obj/item/smallDelivery/package = new(get_turf(target))	//Aaannd wrap it up!
		package.w_class = item.w_class
		package.wrapped = item
		item.forceMove(package)
		package.add_fingerprint(user)
		item.add_fingerprint(user)
		package.update_icon(UPDATE_ICON_STATE)

	else if(iscloset(target))
		var/obj/structure/closet/container = target
		if(container.opened)
			to_chat(user, span_warning("Сначала нужно закрыть [container.declent_ru(ACCUSATIVE)]."))
			return
		var/current_amount = get_amount()
		create_tube = current_amount - 3 == 0
		if(current_amount < 3)
			to_chat(user, span_warning("Нужно не менее трёх единиц упаковочной бумаги."))
			return
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] упаковывать [container.declent_ru(ACCUSATIVE)]."),
			span_notice("Вы начинаете упаковывать [container.declent_ru(ACCUSATIVE)]..."),
		)
		if(!do_after(user, 3 SECONDS, container, max_interact_count = 1) || container.opened || !isturf(target.loc) || QDELETED(src) || !use(3))
			return
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] упаковыва[PLUR_ET_YUT(user)] [container.declent_ru(ACCUSATIVE)]."),
			span_notice("Вы упаковываете [container.declent_ru(ACCUSATIVE)]."),
		)
		var/obj/structure/bigDelivery/package = new(get_turf(container))
		package.init_welded = container.welded
		package.wrapped = container
		container.forceMove(package)
		package.add_fingerprint(user)
		container.add_fingerprint(user)
		package.update_icon(UPDATE_ICON_STATE)
		if(!is_crate(container))
			container.welded = TRUE

	else
		to_chat(user, span_warning("Этот объект не подходит для сортировочной системы."))
		return

	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] упаковыва[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы упаковываете [target.declent_ru(ACCUSATIVE)]."),
	)
	add_attack_logs(user, target, "used [name]", ATKLOG_ALL)

	if(create_tube) //if we used our last wrapping paper, drop a cardboard tube
		var/obj/item/c_tube/tube = new(user.drop_location())
		tube.add_fingerprint(user)

/obj/item/destTagger
	name = "destination tagger"
	desc = "Used to set the destination of properly wrapped packages."
	icon = 'icons/obj/device.dmi'
	icon_state = "dest_tagger"
	item_state = "electronic"
	w_class = WEIGHT_CLASS_TINY
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	//The whole system for the sorttype var is determined based on the order of this list,
	//disposals must always be 1, since anything that's untagged will automatically go to disposals, or sorttype = 1 --Superxpdude
	var/currTag = 1

	var/currcc_tag

/obj/item/destTagger/attack_self(mob/user)
	ui_interact(user)

/obj/item/destTagger/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DestinationTagger", "Маркировщик посылок")
		ui.open()

/obj/item/destTagger/ui_data(mob/user)
	var/list/data = list()
	data["selected_destination_id"] = clamp(currTag, 1, length(GLOB.TAGGERLOCATIONS))
	data["selected_centcom_id"] = currcc_tag
	return data

/obj/item/destTagger/ui_static_data(mob/user)
	var/list/static_data = list()
	static_data["destinations"] = list()
	for(var/destination_index in 1 to length(GLOB.TAGGERLOCATIONS))
		var/list/destination_data = list(
			"name" = tagger_destination_ru(destination_index),
			"id"   = destination_index,
		)
		static_data["destinations"] += list(destination_data)
	for(var/dep in SScargo_quests.centcomm_departaments)
		var/datum/quest_customer/customer = dep
		static_data["centcom_destinations"] += list(list(
			"name" = customer.departament_name,
		))
	for(var/dep in SScargo_quests.plasma_departaments) /// Plasma deps is a CC deps too
		var/datum/quest_customer/customer = dep
		static_data["centcom_destinations"] += list(list(
			"name" = customer.departament_name,
		))

	for(var/corp in SScargo_quests.corporations)
		var/datum/quest_customer/customer = corp
		static_data["corporation_destinations"] += list(list(
			"name" = customer.departament_name,
		))
	return static_data

/obj/item/destTagger/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	switch(action)
		if("select_destination")
			var/destination_id = clamp(text2num(params["destination"]), 1, length(GLOB.TAGGERLOCATIONS))
			if(currTag != destination_id)
				currTag = destination_id
				playsound(src, SFX_TERMINAL_TYPE, 25, TRUE)
			currcc_tag = null

		if("select_cc_destination")
			if(currcc_tag != params["destination"])
				currcc_tag = params["destination"]
				playsound(src, SFX_TERMINAL_TYPE, 25, TRUE)

	add_fingerprint(usr)

/obj/item/shippingPackage
	name = "Shipping package"
	gender = FEMALE
	desc = "Упаковка с этикеткой для отправки предметов коллегам."
	icon = 'icons/obj/storage/boxes.dmi'
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	icon_state = "shippack"
	item_state = "shippack"
	var/obj/item/wrapped = null
	var/sortTag = 0
	var/sealed = FALSE

/obj/item/shippingPackage/get_ru_names()
	return alist(
		NOMINATIVE = "почтовая упаковка",
		GENITIVE = "почтовой упаковки",
		DATIVE = "почтовой упаковке",
		ACCUSATIVE = "почтовую упаковку",
		INSTRUMENTAL = "почтовой упаковкой",
		PREPOSITIONAL = "почтовой упаковке",
	)

/obj/item/shippingPackage/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOVABLE_DISPOSING, PROC_REF(disposal_handling))

/obj/item/shippingPackage/Destroy()
	QDEL_NULL(wrapped)
	return ..()

/obj/item/shippingPackage/proc/disposal_handling(disposal_source, obj/structure/disposalholder/disposal_holder, obj/machinery/disposal/disposal_machine, hasmob)
	SIGNAL_HANDLER

	if(!hasmob && sortTag && sealed)
		disposal_holder.destinationTag = sortTag

/obj/item/shippingPackage/attackby(obj/item/I, mob/user, params)
	add_fingerprint(user)
	if(is_pen(I))
		if(sealed)
			to_chat(user, span_warning("Упаковка запечатана."))
			return ATTACK_CHAIN_PROCEED
		var/str = tgui_input_text(user, "Кому адресована посылка?", "Адрес доставки", max_length = MAX_NAME_LEN)
		if(!str || !length(str))
			to_chat(user, span_warning("Некорректное имя."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] указыва[PLUR_ET_YUT(user)] получателя посылки: [str]."),
			span_notice("Вы указываете получателя посылки: [str]."),
		)
		name = "Shipping package (RE: [str])"
		set_ru_names_suffix(" (получатель: [str])")
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(wrapped)
		to_chat(user, span_warning("В упаковке уже что-то есть."))
		return ATTACK_CHAIN_PROCEED

	if(isstorage(I) || istype(I, /obj/item/shippingPackage) || I.w_class > WEIGHT_CLASS_NORMAL)
		to_chat(user, span_warning("[DECLENT_RU_CAP(I, NOMINATIVE)] не помеща[PLUR_ET_YUT(I)]ся."))
		return ATTACK_CHAIN_PROCEED

	if(!user.drop_transfer_item_to_loc(I, src))
		return ATTACK_CHAIN_PROCEED

	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] клад[PLUR_YOT_UT(user)] [I.declent_ru(ACCUSATIVE)] в почтовую упаковку."),
		span_notice("Вы кладёте [I.declent_ru(ACCUSATIVE)] в почтовую упаковку."),
	)
	wrapped = I
	return ATTACK_CHAIN_BLOCKED_ALL

#define SHIPPING_REMOVE_ITEM "Извлечь предмет"
#define SHIPPING_SEAL_PACKAGE "Запечатать упаковку"
#define SHIPPING_CONFIRM "Да"

/obj/item/shippingPackage/attack_self(mob/user)
	if(sealed)
		wrapped.forceMove(drop_location())
		to_chat(user, span_notice("Вы разрываете упаковку, роняя её содержимое на пол."))
		playsound(loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
		user.temporarily_remove_item_from_inventory(src, force = TRUE)
		wrapped = null
		qdel(src)
		return

	if(wrapped)
		switch(tgui_alert(user, "Выберите действие:", "Отправка", list(SHIPPING_REMOVE_ITEM, SHIPPING_SEAL_PACKAGE, "Отмена")))
			if(SHIPPING_REMOVE_ITEM)
				to_chat(user, span_notice("Вы вытряхиваете содержимое упаковки на пол."))
				wrapped.forceMove(drop_location())
				wrapped = null
			if(SHIPPING_SEAL_PACKAGE)
				to_chat(user, span_notice("Вы запечатываете упаковку для отправки."))
				sealed = TRUE
				update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)
		return

	if(tgui_alert(user, "Разорвать упаковку?", "Отправка", list(SHIPPING_CONFIRM, "Нет")) == SHIPPING_CONFIRM)
		to_chat(user, span_notice("Вы разрываете упаковку."))
		playsound(loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
		user.temporarily_remove_item_from_inventory(src, force = TRUE)
		qdel(src)

#undef SHIPPING_REMOVE_ITEM
#undef SHIPPING_SEAL_PACKAGE
#undef SHIPPING_CONFIRM

/obj/item/shippingPackage/update_icon_state()
	icon_state = "shippack[sealed ? "_sealed" : ""]"

/obj/item/shippingPackage/update_desc(updates = ALL)
	. = ..()
	desc = initial(desc)
	if(sortTag)
		desc += " На этикетке указан адрес: [tagger_destination_ru(sortTag)]."
	if(!sealed)
		desc += " Упаковка не запечатана."


/// Returns the display name for an unchanged disposal routing index.
/proc/tagger_destination_ru(destination_id)
	var/destination = GLOB.TAGGERLOCATIONS[destination_id]
	var/static/list/localized_destinations = list(
		"Disposals" = "Утилизация",
		"Cargo Bay" = "Отдел снабжения",
		"QM Office" = "Кабинет квартирмейстера",
		"Engineering" = "Инженерный отдел",
		"CE Office" = "Кабинет старшего инженера",
		"Atmospherics" = "Атмосферный отсек",
		"HoS Office" = "Кабинет главы службы безопасности",
		"Security" = "Служба безопасности",
		"Medbay" = "Медицинский отдел",
		"CMO Office" = "Кабинет главного врача",
		"Chemistry" = "Химическая лаборатория",
		"Research" = "Научно-исследовательский отдел",
		"RD Office" = "Кабинет научного руководителя",
		"Robotics" = "Робототехника",
		"HoP Office" = "Кабинет главы персонала",
		"Library" = "Библиотека",
		"Chapel" = "Часовня",
		"Captain's Office" = "Кабинет капитана",
		"Bar" = "Бар",
		"Kitchen" = "Кухня",
		"Hydroponics" = "Гидропоника",
		"Janitor Closet" = "Каморка уборщика",
		"Genetics" = "Генетика",
		"Brig Physician" = "Врач брига",
		"Morgue" = "Морг",
		"NTRep Office" = "Кабинет представителя \"Нанотрейзен\"",
		"Detective" = "Детектив",
		"Magistrate's Office" = "Кабинет магистрата",
		"IAA Office" = "Кабинет агента внутренних дел",
		"Mechanic" = "Механик",
	)
	return localized_destinations[destination] || destination
