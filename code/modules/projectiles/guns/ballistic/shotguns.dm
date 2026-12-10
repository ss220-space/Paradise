// MARK: Lethal
/obj/item/gun/projectile/shotgun/lethal
	mag_type = /obj/item/ammo_box/magazine/internal/shot/lethal

// MARK: RS-870
/obj/item/gun/projectile/shotgun/riot
	name = "RS-870 shotgun"
	desc = "Помповый дробовик 12-го калибра, выпускаемый по лицензии \"Aegis Ordinance\". \
			Имеет удлинённый магазин на 6 патронов и несколько креплений под тактические модули. \
			Входит в стандартное оснащение службы безопасности \"Нанотрейзен\"."
	icon_state = "riotshotgun"
	item_state = "riotshotgun"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/riot

	fire_sound = 'sound/weapons/gunshots/1shotgun.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL | GUN_MODULE_CLASS_SHOTGUN_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 1),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 4, ATTACHMENT_OFFSET_Y = 5),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = -6),
	)

/obj/item/gun/projectile/shotgun/riot/get_ru_names()
	return alist(
		NOMINATIVE = "дробовик RS-870",
		GENITIVE = "дробовика RS-870",
		DATIVE = "дробовику RS-870",
		ACCUSATIVE = "дробовик RS-870",
		INSTRUMENTAL = "дробовиком RS-870",
		PREPOSITIONAL = "дробовике RS-870",
	)

/obj/item/gun/projectile/shotgun/riot/add_deep_lore()
	AddElement(/datum/element/examine_lore, \
		lore = "RS-870 — помповый дробовик 12-го калибра среднего ценового сегмента, производимый \
		по лицензии \"Aegis Ordinance\". Платформа проектировалась под нужды корпоративных и муниципальных \
		служб охраны порядка как универсальный инструмент силового контроля.<br>\
		<br>\
		\"Нанотрейзен\" включила RS-870 в стандартное оснащение арсеналов службы безопасности. Дробовик \
		может использовать как резиновые пули для нелетального подавления, так и летальные дробовые патроны \
		широкого ряда разновидностей."\
	)

/obj/item/gun/projectile/shotgun/riot/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins, item_path = /obj/item/gun/projectile/shotgun/riot)

/obj/item/gun/projectile/shotgun/riot/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/circular_saw) || istype(I, /obj/item/gun/energy/plasmacutter))
		add_fingerprint(user)
		if(sawoff(user))
			return ATTACK_CHAIN_PROCEED_SUCCESS
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/melee/energy))
		add_fingerprint(user)
		if(HAS_TRAIT(I, TRAIT_ITEM_ACTIVE) && sawoff(user))
			return ATTACK_CHAIN_PROCEED_SUCCESS
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/pipe))
		add_fingerprint(user)
		if(unsaw(I, user))
			return ATTACK_CHAIN_PROCEED_SUCCESS
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/gun/projectile/shotgun/riot/sawoff(mob/user)
	if(attachments_by_slot[ATTACHMENT_SLOT_MUZZLE])
		balloon_alert(user, "нужно снять дульный модуль!")
		return
	if(sawn_state == SAWN_OFF)
		balloon_alert(user, "уже укорочено!")
		return
	if(isstorage(loc))// to prevent inventory exploits
		balloon_alert(user, "не подходящее место!")
		return

	fast_fire(user, user, BODY_ZONE_HEAD)

	if(chambered) // if the gun is chambering live ammo, shoot self, if chambering empty ammo, 'click'
		if(chambered.BB)
			user.visible_message(
				span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] в руках [user] стреляет!"),
				span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] в ваших руках стреляет!")
			)
			return
		else
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] в руках [user] сухо щёлкает."),
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] в ваших руках сухо щёлкает.")
			)

	if(magazine.ammo_count()) // spill the mag onto the floor
		user.visible_message(
			span_danger("[user] распилива[PLUR_ET_YUT(user)] магазин [declent_ru(GENITIVE)], заставляя содержимое выпасть."),
			span_userdanger("Вы распиливаете магазин [declent_ru(GENITIVE)], заставляя содержимое выпасть.")
		)
		while(get_ammo(FALSE) > 0)
			var/obj/item/ammo_casing/CB
			CB = magazine.get_round(0)
			if(CB)
				CB.loc = get_turf(loc)
				CB.update_icon()

	balloon_alert(user, "укорачивание...")
	if(do_after(user, 3 SECONDS, src))
		user.visible_message(
			span_notice("[user] укорачива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы укорачиваете [declent_ru(ACCUSATIVE)].")
		)
		post_sawoff()
		return 1

/obj/item/gun/projectile/shotgun/riot/proc/post_sawoff()
	desc = initial(desc) + " [sawn_desc]"
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM
	current_skin = icon_state + "-short"
	item_state = item_state + "-short"		//phil235 is it different with different skin?
	item_color = item_color + "-short"
	slot_flags &= ~ITEM_SLOT_BACK    //you can't sling it on your back
	slot_flags |= ITEM_SLOT_BELT     //but you can wear it on your belt (poorly concealed under a trenchcoat, ideally)
	sawn_state = SAWN_OFF
	accuracy = GUN_ACCURACY_MINIMAL
	magazine.max_ammo = 3
	damage_mod = 0.75
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 18, ATTACHMENT_OFFSET_Y = 1),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 4, ATTACHMENT_OFFSET_Y = 5),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = -6),
	)
	update_icon()

/obj/item/gun/projectile/shotgun/riot/proc/unsaw(obj/item/A, mob/user)
	if(attachments_by_slot[ATTACHMENT_SLOT_MUZZLE])
		balloon_alert(user, "нужно снять дульный модуль!")
		return
	if(sawn_state == SAWN_INTACT)
		balloon_alert(user, "операция провалилась!")
		return
	if(isstorage(loc))	//To prevent inventory exploits
		balloon_alert(user, "не подходящее место!")
		return

	fast_fire(user, user, BODY_ZONE_HEAD)

	if(chambered)	//if the gun is chambering live ammo, shoot self, if chambering empty ammo, 'click'
		if(chambered.BB)
			user.visible_message(
				span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] в руках [user] стреляет!"),
				span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] в ваших руках стреляет!")
			)
			return
		else
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] в руках [user] сухо щёлкает."),
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] в ваших руках сухо щёлкает.")
			)

	if(magazine.ammo_count())	//Spill the mag onto the floor
		user.visible_message(
			span_danger("[user] распилива[PLUR_ET_YUT(user)] магазин [declent_ru(GENITIVE)], заставляя содержимое выпасть."),
			span_userdanger("Вы распиливаете магазин [declent_ru(GENITIVE)], заставляя содержимое выпасть.")
		)
		while(get_ammo() > 0)
			var/obj/item/ammo_casing/CB
			CB = magazine.get_round(0)
			if(CB)
				CB.loc = get_turf(loc)
				CB.update_icon()

	if(do_after(user, 3 SECONDS, src))
		qdel(A)
		user.visible_message(
			span_notice("[user] удлиня[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы удлиняете [declent_ru(ACCUSATIVE)].")
		)
		post_unsaw(user)
		return 1

/obj/item/gun/projectile/shotgun/riot/proc/post_unsaw()
	desc = initial(desc)
	w_class = initial(w_class)
	weapon_weight = initial(weapon_weight)
	current_skin = "riotshotgun"
	item_state = initial(item_state)
	slot_flags &= ~ITEM_SLOT_BELT
	slot_flags |= ITEM_SLOT_BACK
	sawn_state = SAWN_INTACT
	magazine.max_ammo = 6
	damage_mod = 1
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 1),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 4, ATTACHMENT_OFFSET_Y = 5),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = -6),
	)
	update_icon()

/obj/item/gun/projectile/shotgun/riot/update_icon_state() //Can't use the old proc as it makes it go to riotshotgun-short_sawn
	if(current_skin)
		icon_state = "[current_skin]"
	else
		icon_state = "[initial(icon_state)]"

/obj/item/gun/projectile/shotgun/riot/short
	mag_type = /obj/item/ammo_box/magazine/internal/shot/riot/short
	accuracy = GUN_ACCURACY_MINIMAL
	recoil = GUN_RECOIL_MEGA

/obj/item/gun/projectile/shotgun/riot/short/Initialize(mapload)
	. = ..()
	post_sawoff()

/obj/item/gun/projectile/shotgun/riot/buckshot
	mag_type = /obj/item/ammo_box/magazine/internal/shot/riot/buckshot

// MARK: Frontier level action
/obj/item/gun/projectile/shotgun/winchester
	name = "\"Frontier\" lever-action shotgun"
	desc = "Рычажный дробовик калибра 12x70 мм, собранный по схеме из открытой библиотеки \"Canon de Frontira\". \
			Фурнитура из полимера, имитирующего дерево, классический рычажный механизм перезарядки. \
			Популярен у оружейных энтузиастов и охотников на далёких мирах."
	icon_state = "winchester"
	item_state = "winchester"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/winchester
	pb_knockback = 0 // no knockback for this gun
	fire_sound = 'sound/weapons/gunshots/1shotgun.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 2),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 5, ATTACHMENT_OFFSET_Y = 5),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 9, ATTACHMENT_OFFSET_Y = -4),
	)
	reload_sound = 'sound/weapons/gun_interactions/winchester_reload.ogg'

/obj/item/gun/projectile/shotgun/winchester/get_ru_names()
	return alist(
		NOMINATIVE = "рычажный дробовик \"Фронтир\"",
		GENITIVE = "рычажного дробовика \"Фронтир\"",
		DATIVE = "рычажному дробовику \"Фронтир\"",
		ACCUSATIVE = "рычажный дробовик \"Фронтир\"",
		INSTRUMENTAL = "рычажным дробовиком \"Фронтир\"",
		PREPOSITIONAL = "рычажном дробовике \"Фронтир\"",
	)

/obj/item/gun/projectile/shotgun/winchester/add_deep_lore()
	AddElement(/datum/element/examine_lore, \
		lore = "Схема рычажного дробовика под патрон 12x70 мм была загружена в библиотеку \"Canon de Frontira\" анонимным автором \
		несколько десятилетий назад и с тех пор не обновлялась. Конструкция воспроизводит историческую механику рычажной \
		перезарядки практически без изменений, что придаёт ей немалую экзотичность в контексте 26 века.<br>\
		<br>\
		Приклад и цевьё из дешёвого полимера, минимум металлических деталей, простой рычажный механизм — всё это делает \"Фронтир\" \
		пригодным для производства и обслуживания в условиях ограниченной инфраструктуры. Приятным бонусом является наличие креплений \
		для тактических модулей.<br>\
		<br>\
		Данный экземпляр — один из тысяч, собранных по одной и той же открытой схеме на разных концах освоенного \
		космоса. Производитель, материалы и качество сборки варьируются от экземпляра к экземпляру, однако базовая \
		механика остаётся неизменной."\
	)

/obj/item/gun/projectile/shotgun/winchester/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_emote_observer, emote_key = "twirl")
	AddElement(/datum/element/item_skins)

/obj/item/gun/projectile/shotgun/winchester/do_pointblank_shot(mob/living/user, atom/target)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(pump), user), 1) //auto reload after point blank shot

// MARK: Cargo defender
/obj/item/gun/projectile/shotgun/winchester/cargo
	name = "\"Cargo Defender\" lever-action shotgun"
	desc = "Рычажный дробовик калибра 12x70 мм с позолоченным покрытием и именной гравировкой. Механика идентична базовой схеме рычажного дробовика \"Фронтир\", \
			однако отделка и исполнение явно указывают на штучную работу. Судя по надписи, оружие было изготовлено или вручено в знак особых \
			заслуг перед отделом Снабжения."
	icon_state = "winchester_cargo"
	item_state = "winchester_cargo"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/winchester/cargo

/obj/item/gun/projectile/shotgun/winchester/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "рычажный дробовик \"Защитник карго\"",
		GENITIVE = "рычажного дробовика \"Защитник карго\"",
		DATIVE = "рычажному дробовику \"Защитник карго\"",
		ACCUSATIVE = "рычажный дробовик \"Защитник карго\"",
		INSTRUMENTAL = "рычажным дробовиком \"Защитник карго\"",
		PREPOSITIONAL = "рычажном дробовике \"Защитник карго\"",
	)

/obj/item/gun/projectile/shotgun/winchester/cargo/add_deep_lore()
	AddElement(/datum/element/examine_lore, \
		lore = "Штучный экземпляр рычажного дробовика с позолоченным \
		покрытием и гравировкой \"Защитник карго\". Механика полностью идентична стандартной схеме рычажного дробовика \
		из библиотеки \"Canon de Frontira\", однако качество отделки и характер надписи однозначно указывают на то, \
		что перед это не рядовое изделие.<br>\
		<br>\
		Позолота нанесена поверх ствола, гравировка выполнена вручную. Полимерная фурнитура заменена деревянной и покрыта лаком \
		— явный контраст с утилитарной грубостью большинства экземпляров, собранных по открытой схеме.<br>\
		<br>\
		Судя по всему, данный дробовик был изготовлен и вручён Квартирмейстеру за особые заслуги на службе. Кто, кому и когда — неизвестно."\
	)

/obj/item/gun/projectile/shotgun/winchester/cargo/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/high_value_item)

// MARK: Rusted shotgun
/obj/item/gun/projectile/shotgun/lethal/rusted

/obj/item/gun/projectile/shotgun/lethal/rusted/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/rusted_weapon, face_shot_max_chance = 20, destroy_max_chance = 8, malf_low_bound = 0, malf_high_bound = 4)
	AddElement(/datum/element/misfire_weapon, misfire_max_chance = 5, misfire_low_bound = 0, misfire_high_bound = 1)

// MARK: Basic Auto Shotgun
/obj/item/gun/projectile/shotgun/automatic

/obj/item/gun/projectile/shotgun/automatic/shoot_live_shot(mob/living/user, atom/target, pointblank = FALSE, message = TRUE)
	..()
	addtimer(CALLBACK(src, PROC_REF(pump), user), 1)

// MARK: SG20 Ferox
/obj/item/gun/projectile/shotgun/automatic/combat
	name = "SG20 \"Ferox\" shotgun"
	desc = "Самозарядный тактический дробовик 12-го калибра производства \"Mars Special\". Имеет трубчатый магазин на 6 патронов. \
			Оснащён креплениями для дополнительных модулей."
	icon_state = "cshotgun"
	item_state = "cshotgun"
	origin_tech = "combat=6"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/com
	fire_sound = 'sound/weapons/gunshots/1shotgun.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL | GUN_MODULE_CLASS_SHOTGUN_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 22, ATTACHMENT_OFFSET_Y = 3),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 6, ATTACHMENT_OFFSET_Y = 7),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 9, ATTACHMENT_OFFSET_Y = -4),
	)
	recoil = GUN_RECOIL_HIGH

/obj/item/gun/projectile/shotgun/automatic/combat/get_ru_names()
	return alist(
		NOMINATIVE = "дробовик SG20 \"Феррокс\"",
		GENITIVE = "дробовика SG20 \"Феррокс\"",
		DATIVE = "дробовику SG20 \"Феррокс\"",
		ACCUSATIVE = "дробовик SG20 \"Феррокс\"",
		INSTRUMENTAL = "дробовиком SG20 \"Феррокс\"",
		PREPOSITIONAL = "дробовике SG20 \"Феррокс\"",
	)

// MARK: Dual Tube
/obj/item/gun/projectile/shotgun/automatic/dual_tube
	name = "cycler shotgun"
	desc = "Автоматический дробовик с двумя разделёнными трубчатыми магазинами."
	icon_state = "cycler"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/tube
	w_class = WEIGHT_CLASS_HUGE
	var/toggled = 0
	var/obj/item/ammo_box/magazine/internal/shot/alternate_magazine
	fire_sound = 'sound/weapons/gunshots/1shotgun_auto.ogg'
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_RAIL
	attachable_offset = list(
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 3, ATTACHMENT_OFFSET_Y = 7),
	)
	recoil = GUN_RECOIL_HIGH

/obj/item/gun/projectile/shotgun/automatic/dual_tube/get_ru_names()
	return alist(
		NOMINATIVE = "двухмагазинный дробовик",
		GENITIVE = "двухмагазинного дробовика",
		DATIVE = "двухмагазинному дробовику",
		ACCUSATIVE = "двухмагазинный дробовик",
		INSTRUMENTAL = "двухмагазинным дробовиком",
		PREPOSITIONAL = "двухмагазинном дробовике",
	)

/obj/item/gun/projectile/shotgun/automatic/dual_tube/Initialize(mapload)
	. = ..()
	if(!alternate_magazine)
		alternate_magazine = new mag_type(src)

/obj/item/gun/projectile/shotgun/automatic/dual_tube/Destroy()
	QDEL_NULL(alternate_magazine)
	return ..()

/obj/item/gun/projectile/shotgun/automatic/dual_tube/unload_act(mob/user)
	if(!chambered && length(magazine.contents))
		pump()
	else
		toggle_tube(user)

/obj/item/gun/projectile/shotgun/automatic/dual_tube/proc/toggle_tube(mob/living/user)
	var/current_mag = magazine
	var/alt_mag = alternate_magazine
	magazine = alt_mag
	alternate_magazine = current_mag
	toggled = !toggled
	balloon_alert(user, "выбран [toggled ? "первый" : "второй"] магазин")
	playsound(user, 'sound/weapons/gun_interactions/selector.ogg', 100, TRUE)

/obj/item/gun/projectile/shotgun/automatic/dual_tube/click_alt(mob/living/user)
	pump()
	return CLICK_ACTION_SUCCESS

// MARK: Bulldog
/obj/item/gun/projectile/automatic/shotgun/bulldog
	name = "\"Bulldog\" mag-fed shotgun"
	desc = "Компактный самозарядный дробовик 12-го калибра с магазинным питанием. Полуавтоматический режим огня, высокая отдача, \
			крепления для тактических модулей. Собирается по открытой схеме из библиотеки \"Canon de Frontira\"."
	icon_state = "bulldog"
	item_state = "bulldog"
	origin_tech = "combat=6;materials=4;syndicate=6"
	mag_type = /obj/item/ammo_box/magazine/m12g
	fire_sound = 'sound/weapons/gunshots/bulldog.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	magin_sound = 'sound/weapons/gun_interactions/batrifle_magin.ogg'
	magout_sound = 'sound/weapons/gun_interactions/batrifle_magout.ogg'
	burst_amount = 1
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 2),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = 9),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 10, ATTACHMENT_OFFSET_Y = -6),
	)
	recoil = GUN_RECOIL_HIGH
	gun_firemode_list = list(GUN_FIREMODE_SEMIAUTO)

/obj/item/gun/projectile/automatic/shotgun/bulldog/get_ru_names()
	return alist(
		NOMINATIVE = "магазинный дробовик \"Бульдог\"",
		GENITIVE = "магазинного дробовика \"Бульдог\"",
		DATIVE = "магазинному дробовику \"Бульдог\"",
		ACCUSATIVE = "магазинный дробовик \"Бульдог\"",
		INSTRUMENTAL = "магазинным дробовиком \"Бульдог\"",
		PREPOSITIONAL = "магазинном дробовике \"Бульдог\"",
	)

/obj/item/gun/projectile/automatic/shotgun/bulldog/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/ammo_alarm, 'sound/weapons/smg_empty_alarm.ogg')

/obj/item/gun/projectile/automatic/shotgun/bulldog/update_icon_state()
	icon_state = "bulldog[chambered ? "" : "-e"]"

/obj/item/gun/projectile/automatic/shotgun/bulldog/update_overlays()
	. = ..()
	if(magazine)
		. += "[magazine.icon_state]"

/obj/item/gun/projectile/automatic/shotgun/bulldog/update_weight()
	if(magazine)
		if(istype(magazine, /obj/item/ammo_box/magazine/m12g/XtrLrg))
			w_class = WEIGHT_CLASS_BULKY
		else
			w_class = WEIGHT_CLASS_NORMAL
	else
		w_class = WEIGHT_CLASS_NORMAL

/obj/item/gun/projectile/automatic/shotgun/bulldog/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/ammo_box/magazine/m12g/XtrLrg) && isstorage(loc))	// To prevent inventory exploits
		var/obj/item/storage/storage = loc
		if(storage.max_w_class < WEIGHT_CLASS_BULKY)
			balloon_alert(user, "сначала вытащите магазин!")
			return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/gun/projectile/automatic/shotgun/bulldog/mastiff
	name = "\"Mastiff\" mag-fed shotgun"
	desc = "Компактный самозарядный дробовик 12-го калибра с магазинным питанием, являющийся дешёвой копией дробовика \"Бульдог\".\
			В отличие от оригинала, не совместим с расширенными магазинами."
	mag_type = /obj/item/ammo_box/magazine/cheap_m12g
	color = COLOR_ASSEMBLY_BROWN

/obj/item/gun/projectile/automatic/shotgun/bulldog/mastiff/get_ru_names()
	return alist(
		NOMINATIVE = "магазинный дробовик \"Мастифф\"",
		GENITIVE = "магазинного дробовика \"Мастифф\"",
		DATIVE = "магазинному дробовику \"Мастифф\"",
		ACCUSATIVE = "магазинный дробовик \"Мастифф\"",
		INSTRUMENTAL = "магазинным дробовиком \"Мастифф\"",
		PREPOSITIONAL = "магазинном дробовике \"Мастифф\"",
	)

// MARK: AS-12 Minotaur
/obj/item/gun/projectile/automatic/shotgun/minotaur
	name = "AS-12 \"Minotaur\" shotgun"
	desc = "Автоматический дробовик 12-го калибра с магазинным питанием."
	icon_state = "minotaur"
	item_state = "minotaur"
	origin_tech = "combat=6;materials=4;syndicate=6"
	mag_type = /obj/item/ammo_box/magazine/m12g
	fire_sound = 'sound/weapons/gunshots/minotaur.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	magin_sound = 'sound/weapons/gun_interactions/autoshotgun_mag_in.ogg'
	magout_sound = 'sound/weapons/gun_interactions/autoshotgun_mag_out.ogg'
	fire_delay = 0.15 SECONDS
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL | GUN_MODULE_CLASS_RIFLE_UNDER
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 0),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 1, ATTACHMENT_OFFSET_Y = 4),
		ATTACHMENT_SLOT_UNDER = list(ATTACHMENT_OFFSET_X = 7, ATTACHMENT_OFFSET_Y = -5),
	)
	recoil = GUN_RECOIL_HIGH

/obj/item/gun/projectile/automatic/shotgun/minotaur/get_ru_names()
	return alist(
		NOMINATIVE = "магазинный дробовик AS-12 \"Минотавр\"",
		GENITIVE = "магазинного дробовика AS-12 \"Минотавр\"",
		DATIVE = "магазинному дробовику AS-12 \"Минотавр\"",
		ACCUSATIVE = "магазинный дробовик AS-12 \"Минотавр\"",
		INSTRUMENTAL = "магазинным дробовиком AS-12 \"Минотавр\"",
		PREPOSITIONAL = "магазинном дробовике AS-12 \"Минотавр\"",
	)

/obj/item/gun/projectile/automatic/shotgun/minotaur/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/ammo_alarm, 'sound/weapons/smg_empty_alarm.ogg')

/obj/item/gun/projectile/automatic/shotgun/minotaur/Initialize(mapload)
	. = ..()
	magazine = new/obj/item/ammo_box/magazine/m12g/XtrLrg

// MARK: SG40 Vastus
/obj/item/gun/projectile/automatic/cats
	name = "SG40 \"Vastus\" shotgun"
	desc = "Автоматический дробовик 12-го калибра производства \"Mars Special\", принятый на вооружение пехотных подразделений Транс-солнечной Федерации. \
			Поддерживает одиночный режим огня и очередь по 2 патрона. Высокая отдача и плотность огня делают его разрушительным инструментом \
			ближнего боя. Оснащён двумя слотами под тактические модули."
	icon_state = "tla_cats"
	item_state = "arg"
	mag_type = /obj/item/ammo_box/magazine/cats12g
	fire_sound = 'sound/weapons/gunshots/1shotgun.ogg'
	suppressed_fire_sound = 'sound/weapons/gunshots/shotgunsupp.ogg'
	burst_amount = 2
	accuracy = GUN_ACCURACY_SHOTGUN
	attachable_allowed = GUN_MODULE_CLASS_SHOTGUN_MUZZLE | GUN_MODULE_CLASS_SHOTGUN_RAIL
	attachable_offset = list(
		ATTACHMENT_SLOT_MUZZLE = list(ATTACHMENT_OFFSET_X = 23, ATTACHMENT_OFFSET_Y = 2),
		ATTACHMENT_SLOT_RAIL = list(ATTACHMENT_OFFSET_X = 6, ATTACHMENT_OFFSET_Y = 6),
	)
	recoil = GUN_RECOIL_HIGH

/obj/item/gun/projectile/automatic/cats/get_ru_names()
	return alist(
		NOMINATIVE = "дробовик SG40 \"Вастус\"",
		GENITIVE = "дробовика SG40 \"Вастус\"",
		DATIVE = "дробовику SG40 \"Вастус\"",
		ACCUSATIVE = "дробовик SG40 \"Вастус\"",
		INSTRUMENTAL = "дробовиком SG40 \"Вастус\"",
		PREPOSITIONAL = "дробовике SG40 \"Вастус\"",
	)

/obj/item/gun/projectile/automatic/cats/add_deep_lore()
	AddElement(/datum/element/examine_lore, \
		lore = "SG40 \"Вастус\" — автоматический дробовик 12-го калибра, разработанный \"Mars Special\" по военному заказу \
		Транс-солнечной Федерации. Первостепенная задача при разработке — максимальная огневая мощь на сверхближних дистанциях.<br>\
		<br>\
		Автоматическая схема обеспечивает агрессивный темп стрельбы в режиме очереди по 2 патрона. \
		Высокая отдача — прямое следствие высокой скорострельности при стрельбе патронами 12g. Дульный срез и верхняя планка сохраняют стандартные \
		слоты под тактический обвес.<br>\
		<br>\
		SG40 принят на вооружение штурмовых подразделений ТСФ как специализированный инструмент зачистки в условиях ближнего боя. \
		За пределами вооружённых сил Федерации практически не встречается."\
	)

/obj/item/gun/projectile/automatic/cats/update_icon_state()
	icon_state = "tla_cats[magazine ? "" : "-e"]"

// MARK: Double-barreled
/obj/item/gun/projectile/revolver/doublebarrel
	name = "double-barreled shotgun"
	desc = "Двуствольный дробовик 12-го калибра, собранный по открытой схеме из библиотеки \"Canon de Frontira\". \
			Два патрона, высокая отдача, отсутствие креплений. Встречается повсеместно во множестве вариаций."
	icon_state = "dshotgun-base"
	item_state = "dshotgun-base"
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	force = 10
	slot_flags = ITEM_SLOT_BACK
	mag_type = /obj/item/ammo_box/magazine/internal/shot/dual
	fire_sound = 'sound/weapons/gunshots/1shotgun_old.ogg'
	can_holster = FALSE
	pb_knockback = 3
	accuracy = GUN_ACCURACY_SHOTGUN
	recoil = GUN_RECOIL_HIGH
	attachable_allowed = GUN_MODULE_CLASS_NONE
	can_air_shoot = FALSE
	var/can_reskin = TRUE
	can_sawoff = TRUE

/obj/item/gun/projectile/revolver/doublebarrel/get_ru_names()
	return alist(
		NOMINATIVE = "двуствольный дробовик",
		GENITIVE = "двуствольного дробовика",
		DATIVE = "двуствольному дробовику",
		ACCUSATIVE = "двуствольный дробовик",
		INSTRUMENTAL = "двуствольным дробовиком",
		PREPOSITIONAL = "двуствольном дробовике",
	)

/obj/item/gun/projectile/revolver/doublebarrel/ComponentInitialize()
	. = ..()
	if(!can_reskin)
		return
	AddElement(/datum/element/item_skins)

/obj/item/gun/projectile/revolver/doublebarrel/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/circular_saw) || istype(I, /obj/item/gun/energy/plasmacutter))
		add_fingerprint(user)
		if(sawoff(user))
			return ATTACK_CHAIN_PROCEED_SUCCESS
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/melee/energy))
		add_fingerprint(user)
		if(HAS_TRAIT(I, TRAIT_ITEM_ACTIVE) && sawoff(user))
			return ATTACK_CHAIN_PROCEED_SUCCESS
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/gun/projectile/revolver/doublebarrel/sawoff(mob/user)
	. = ..()
	if(.)
		weapon_weight = WEAPON_MEDIUM
		can_holster = TRUE
		accuracy = GUN_ACCURACY_MINIMAL

/obj/item/gun/projectile/revolver/doublebarrel/unload_act(mob/user)
	var/num_unloaded = 0
	var/atom/drop_loc = drop_location()
	while(get_ammo() > 0)
		var/obj/item/ammo_casing/CB
		CB = magazine.get_round(0)
		chambered = null
		CB.forceMove(drop_loc)
		CB.pixel_x = rand(-10, 10)
		CB.pixel_y = rand(-10, 10)
		CB.setDir(pick(GLOB.alldirs))
		CB.update_appearance()
		CB.SpinAnimation(10, 1)
		playsound(drop_loc, CB.casing_drop_sound, 70, TRUE)
		num_unloaded++
	if(num_unloaded)
		balloon_alert(user, "[declension_ru(num_unloaded, "разряжен [num_unloaded] патрон",  "разряжено [num_unloaded] патрона",  "разряжено [num_unloaded] патронов")]")
	else
		balloon_alert(user, "уже разряжено!")

// MARK: Improvised
/obj/item/gun/projectile/revolver/doublebarrel/improvised
	name = "improvised shotgun"
	desc = "Собранный из подручных материалов дробовик 12 калибра, конструкционно представляющий собой модифицированный кусок трубы.\
			Экстремальная отдача, минимальная точность и нулевое удобство использования."
	icon_state = "ishotgun"
	slot_flags = null
	mag_type = /obj/item/ammo_box/magazine/internal/shot/improvised
	fire_sound = 'sound/weapons/gunshots/1shotgunpipe.ogg'
	unique_rename = FALSE
	pb_knockback = 0
	var/slung = FALSE
	accuracy = GUN_ACCURACY_MINIMAL
	recoil = GUN_RECOIL_MEGA

/obj/item/gun/projectile/revolver/doublebarrel/improvised/get_ru_names()
	return alist(
		NOMINATIVE = "кустарный дробовик",
		GENITIVE = "кустарного дробовика",
		DATIVE = "кустарному дробовику",
		ACCUSATIVE = "кустарный дробовик",
		INSTRUMENTAL = "кустарным дробовиком",
		PREPOSITIONAL = "кустарном дробовике",
	)

/obj/item/gun/projectile/revolver/doublebarrel/improvised/attackby(obj/item/I, mob/user, params)
	if(iscoil(I))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = I
		if(sawn_state == SAWN_OFF)
			balloon_alert(user, "не совместимо!")
			return ATTACK_CHAIN_PROCEED
		if(!coil.use(10))
			balloon_alert(user, "нужно больше кабеля!")
			return ATTACK_CHAIN_PROCEED
		slot_flags |= ITEM_SLOT_BACK
		balloon_alert(user, "присоединён самодельный ремень!")
		slung = TRUE
		update_icon()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/gun/projectile/revolver/doublebarrel/improvised/update_icon_state()
	icon_state = "ishotgun[slung ? "sling" : sawn_state == SAWN_OFF ? "-sawn" : ""]"

/obj/item/gun/projectile/revolver/doublebarrel/improvised/sawoff(mob/user)
	. = ..()
	if(. && slung) //sawing off the gun removes the sling
		new /obj/item/stack/cable_coil(drop_location(), 10)
		slung = FALSE
		update_icon()

// MARK: Cane shotgun
/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane
	name = "cane"
	desc = "Трость — верный спутник настоящего джентльмена. Или клоуна."
	gender = FEMALE
	icon = 'icons/obj/items.dmi'
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	icon_state = "cane"
	item_state = "stick"
	sawn_state = SAWN_OFF
	w_class = WEIGHT_CLASS_SMALL
	weapon_weight = WEAPON_LIGHT
	can_unsuppress = FALSE
	slot_flags = null
	origin_tech = "" // NO GIVAWAYS
	mag_type = /obj/item/ammo_box/magazine/internal/shot/improvised/cane
	attack_verb = list("огрел", "проучил")
	suppressed = TRUE
	needs_permit = FALSE //its just a cane beepsky.....
	accuracy = GUN_ACCURACY_SHOTGUN
	recoil = GUN_RECOIL_MEDIUM

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/get_ru_names()
	return alist(
		NOMINATIVE = "трость",
		GENITIVE = "трости",
		DATIVE = "трости",
		ACCUSATIVE = "трость",
		INSTRUMENTAL = "тростью",
		PREPOSITIONAL = "трости",
	)

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/is_crutch()
	return 2

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/update_icon_state()
	return

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/update_overlays()
	return list()

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/attackby(obj/item/I, mob/user, params)
	if(iscoil(I))
		return ATTACK_CHAIN_PROCEED
	return ..()

/obj/item/gun/projectile/revolver/doublebarrel/improvised/cane/examine(mob/user) // HAD TO REPEAT EXAMINE CODE BECAUSE GUN CODE DOESNT STEALTH
	var/f_name = "\a [src]."
	if(blood_DNA && !istype(src, /obj/effect/decal))
		if(gender == PLURAL)
			f_name = "some "
		else
			f_name = "a "
		f_name += span_danger("blood-stained [name]!")

	. = list("[icon2html(src, user)] That's [f_name]")

	if(desc)
		. += desc

// MARK: Colossus shotgun
/obj/item/gun/projectile/shotgun/automatic/colossus
	name = "\"Colossus\" reconstructed shotgun"
	desc = "Автоматический дробовик, собранный Вазеком вокруг осколка павшего Колосса. Грубая, но рабочая сборка. \
			В обычном режиме принимает картечь 12-го калибра; в режиме Колосса питается металлом и пласталью. \
			Режим переключается альт-кликом по оружию."
	icon_state = "colossus_shotgun"
	item_state = "colossus_shotgun"
	/// FALSE = Mode 1 (conventional 12g from the internal shot tube), TRUE = Mode 2 (metal / plasteel charges).
	var/metal_mode = FALSE
	/// Mode 2 charge pool. Per instance, fully separate from the tube's stored_ammo.
	var/charges = 0
	/// Hard cap of the Mode 2 charge pool.
	var/max_charges = 12
	/// Charges generated per consumed metal sheet.
	var/charges_per_metal = 1
	/// Charges generated per consumed plasteel sheet.
	var/charges_per_plasteel = 2
	/// Set while Mode 2 is between shots. Mode 2 shots do not update last_fired, so the base cooldown in gun_on_cooldown() cannot see them and the gun keeps its own flag.
	var/bolt_on_cooldown = FALSE
	fire_sound = 'sound/weapons/gunshots/1shotgun_auto.ogg'
	recoil = GUN_RECOIL_HIGH
	accuracy = GUN_ACCURACY_SHOTGUN
	fire_delay = 0.4 SECONDS

/obj/item/gun/projectile/shotgun/automatic/colossus/get_ru_names()
	return alist(
		NOMINATIVE = "реконструированный дробовик \"Колосс\"",
		GENITIVE = "реконструированного дробовика \"Колосс\"",
		DATIVE = "реконструированному дробовику \"Колосс\"",
		ACCUSATIVE = "реконструированный дробовик \"Колосс\"",
		INSTRUMENTAL = "реконструированным дробовиком \"Колосс\"",
		PREPOSITIONAL = "реконструированном дробовике \"Колосс\"",
	)

/obj/item/gun/projectile/shotgun/automatic/colossus/add_deep_lore()
	AddElement(/datum/element/examine_lore, \
		lore = "Дробовик \"Колосс\" не сходил ни с одного конвейера. Оружие собрано Вазеком из обломка павшего Колосса \
		и того, что нашлось под рукой, самодельных креплений и чужого терпения. \
		Единственное аккуратное в этой сборке — вырезанная птичка и надпись... не забывай своих друзей. <br>\
		<br>\
		В обычном режиме это всё тот же дробовик: картечь 12-го калибра, тяжёлая отдача. \
		Корпус при этом выцветает и бледнеет, словно металл ждёт совсем другой пищи.<br>\
		<br>\
		В режиме Колосса оружию не нужны кованые гильзы. Оно пожирает сырой сплав, металл и пласталь, \
		и переплетает его в призрачные снаряды — те самые, какими некогда стрелял сам Колосс. \
		Больше двенадцати зарядов осколок не удерживает. Чем платит за это сборка, Вазек не рассказывает."\
	)

/obj/item/gun/projectile/shotgun/automatic/colossus/examine(mob/user)
	. = ..()
	if(metal_mode)
		. += span_notice("Режим Колосса: металл и пласталь. Заряды: [charges]/[max_charges].")
	else
		. += span_notice("Режим картечи 12-го калибра. Заряды Колосса: [charges]/[max_charges].")

/obj/item/gun/projectile/shotgun/automatic/colossus/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(isnull(held_item) || held_item == src)
		context[SCREENTIP_CONTEXT_ALT_LMB] = "Сменить режим"
		. = CONTEXTUAL_SCREENTIP_SET

// MARK: Colossus mode switch
// click_alt, not attack_self: attack_self is already used by the base weapon.
/obj/item/gun/projectile/shotgun/automatic/colossus/click_alt(mob/living/user)
	var/static/shell_mode_name = "Режим Картечь"
	var/static/colossus_mode_name = "Режим Колосса"
	var/static/list/options
	if(!options)
		options = list()
		options[shell_mode_name] = image(icon = 'icons/obj/weapons/projectile.dmi', icon_state = "pale_colossus_shotgun")
		options[colossus_mode_name] = image(icon = 'icons/obj/weapons/projectile.dmi', icon_state = "colossus_shotgun")
	var/choice = show_radial_menu(user, src, options, require_near = TRUE)
	if(!choice)
		return CLICK_ACTION_SUCCESS
	metal_mode = (choice == colossus_mode_name)
	playsound(src, 'sound/weapons/gun_interactions/selector.ogg', 100, TRUE)
	balloon_alert(user, metal_mode ? "режим: металл и пласталь" : "режим: патроны 12 калибра")
	update_icon()
	if(ismob(loc))
		var/mob/holder = loc
		holder.update_held_items() // item_state depends on the mode
	return CLICK_ACTION_SUCCESS

// MARK: Colossus icon
// No parent call: its skin, sawn-off and open-bolt suffixes do not exist for this gun.
/obj/item/gun/projectile/shotgun/automatic/colossus/update_icon_state()
	icon_state = metal_mode ? "colossus_shotgun" : "pale_colossus_shotgun"
	item_state = icon_state

// MARK: Colossus metal feed
/obj/item/gun/projectile/shotgun/automatic/colossus/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	var/is_plasteel = istype(tool, /obj/item/stack/sheet/plasteel)
	var/is_sheet = istype(tool, /obj/item/stack/sheet/metal) || is_plasteel
	if(!metal_mode)
		if(is_sheet)
			balloon_alert(user, "сначала переключите режим")
			return ITEM_INTERACT_BLOCKING
		return ..() // Mode 1: everything else behaves exactly like the base weapon.
	if(isammobox(tool) || isammocasing(tool)) // magazines, boxes, loose shells
		balloon_alert(user, "режим колосса не принимает патроны")
		return ITEM_INTERACT_BLOCKING
	if(!is_sheet)
		return ..()
	var/obj/item/stack/sheet/material = tool
	// Cyborg stacks are backed by the borg's energy store, not by real material.
	if(material.is_cyborg)
		balloon_alert(user, "киборгский материал не подходит")
		return ITEM_INTERACT_BLOCKING
	// Metal = 1 charge per sheet, plasteel = 2. Only whole sheets are consumed, and never more than the free space allows,
	// so no material is lost past the cap.
	var/per_sheet = is_plasteel ? charges_per_plasteel : charges_per_metal
	var/free_charges = max_charges - charges
	var/sheets_to_use = min(material.get_amount(), floor(free_charges / per_sheet))
	if(sheets_to_use < 1)
		balloon_alert(user, free_charges > 0 ? "нет места для целого листа" : "максимум: [max_charges] зарядов")
		return ITEM_INTERACT_BLOCKING
	if(!material.use(sheets_to_use))
		return ITEM_INTERACT_BLOCKING
	var/added_charges = sheets_to_use * per_sheet
	charges += added_charges
	playsound(src, 'sound/items/deconstruct.ogg', 50, TRUE)
	balloon_alert(user, "добавлено: [declension_ru(added_charges, "[added_charges] заряд", "[added_charges] заряда", "[added_charges] зарядов")] ([charges]/[max_charges])")
	return ITEM_INTERACT_SUCCESS

// MARK: Colossus fire
// The gun fires through start_fire (mouse-down), not afterattack/process_fire.
// Mode 2 repeats the base start_fire early exits and fires a vazz_bolt, because the base firing path only knows chambered ammo.
/obj/item/gun/projectile/shotgun/automatic/colossus/start_fire(datum/source, atom/object, turf/location, control, params, bypass_checks = FALSE)
	if(!metal_mode)
		return ..() // Mode 1: untouched base firing.
	var/mob/living/user = gun_user
	if(!user || !object || QDELETED(object) || object == src)
		return
	if(!static_gun && !user.is_in_active_hand(src))
		return
	if(is_screen_atom(object))
		return
	var/list/modifiers = params2list(params)
	if(modifiers[SHIFT_CLICK] || modifiers[MIDDLE_CLICK] || modifiers[RIGHT_CLICK] || modifiers[ALT_CLICK] || modifiers[CTRL_CLICK])
		return
	if(user.in_throw_mode)
		return
	if(!user.loc?.allow_click())
		return
	if(HAS_TRAIT(src, TRAIT_GIVE_READY))
		return
	if(object.IsReachableBy(user, reach) && start_attack_chain_check(user, object)) // Dealt with by attack code
		return
	if(!HAS_TRAIT(user, TRAIT_BADASS) && weapon_weight == WEAPON_HEAVY && (user.get_inactive_hand() || !user.has_inactive_hand() || (user.pulling && user.pull_hand != PULL_WITHOUT_HANDS)))
		balloon_alert(user, "нужны обе руки!")
		return
	if(gun_on_cooldown(user) || bolt_on_cooldown)
		return TRUE
	if(!can_trigger_gun(user))
		return TRUE
	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		balloon_alert(user, "вы не хотите причинять вред")
		return TRUE
	// A signal handler must not sleep. INVOKE_ASYNC runs the shot immediately, so everything checked above is still true when it starts.
	INVOKE_ASYNC(src, PROC_REF(fire_colossus_bolt), object, user, modifiers)
	return TRUE

// In Mode 2 the chambered shell is irrelevant: the gun can shoot while it has charges.
// Modules that veto shooting (COMSIG_GUN_CHECK_CAN_SHOOT) are still respected, as in the base can_shoot().
/obj/item/gun/projectile/shotgun/automatic/colossus/can_shoot(mob/user)
	if(!metal_mode)
		return ..()
	return charges > 0 && !(SEND_SIGNAL(src, COMSIG_GUN_CHECK_CAN_SHOOT, user) & GUN_CHECK_CANCEL_ATTACK)

/obj/item/gun/projectile/shotgun/automatic/colossus/shoot_with_empty_chamber(mob/living/user)
	if(!metal_mode || charges > 0) // With charges left, can_shoot() was vetoed by a module, which gets the base click.
		return ..()
	balloon_alert(user, "нет зарядов")
	playsound(src, 'sound/weapons/gun_interactions/selector.ogg', 50, TRUE)

/// Spends a charge and launches the bolt. start_fire has already checked everything that can refuse the shot.
/obj/item/gun/projectile/shotgun/automatic/colossus/proc/fire_colossus_bolt(atom/target, mob/living/user, list/modifiers)
	add_fingerprint(user)
	charges--
	var/obj/projectile/vazz_bolt/bolt = new(get_turf(src))
	bolt.firer = user
	bolt.fired_from = src
	bolt.def_zone = user.zone_selected
	bolt.preparePixelProjectile(target, user, modifiers)
	bolt.fire()
	SEND_SIGNAL(user, COMSIG_MOB_GUN_FIRE, src) // anti_juggling holds back other guns for fire_delay after this
	playsound(src, fire_sound, 50, TRUE)
	user.visible_message(
		span_danger("[user] стреля[PLUR_ET_YUT(user)] из [declent_ru(GENITIVE)]!"),
		span_danger("Вы стреляете из [declent_ru(GENITIVE)]!")
	)
	bolt_on_cooldown = TRUE
	addtimer(CALLBACK(src, PROC_REF(end_bolt_cooldown)), fire_delay)

/obj/item/gun/projectile/shotgun/automatic/colossus/proc/end_bolt_cooldown()
	bolt_on_cooldown = FALSE
