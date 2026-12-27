/obj/item/clothing/accessory/holster
	name = "shoulder holster"
	gender = FEMALE
	desc = "Кобура для пистолета, крепится под плечом."
	icon_state = "holster"
	slot = ACCESSORY_SLOT_UTILITY
	pickup_sound = 'sound/items/handling/pickup/toolbelt_pickup.ogg'
	equip_sound = 'sound/items/handling/equip/toolbelt_equip.ogg'
	drop_sound = 'sound/items/handling/drop/toolbelt_drop.ogg'
	w_class = WEIGHT_CLASS_NORMAL
	actions_types = list(/datum/action/item_action/accessory/holster)
	var/holster_allow = /obj/item/gun
	var/list/holstered = list()
	var/max_content = 1
	var/sound_holster = 'sound/weapons/gun_interactions/1holster.ogg'
	var/sound_unholster = 'sound/weapons/gun_interactions/1unholster.ogg'

/// Keeps map-specific holster names instead of substituting type-cached case forms.
/obj/item/clothing/accessory/holster/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/accessory/holster/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/holster::name)
		return ..()
	return alist(
		NOMINATIVE = "наплечная кобура",
		GENITIVE = "наплечной кобуры",
		DATIVE = "наплечной кобуре",
		ACCUSATIVE = "наплечную кобуру",
		INSTRUMENTAL = "наплечной кобурой",
		PREPOSITIONAL = "наплечной кобуре",
	)

/obj/item/clothing/accessory/holster/Destroy()
	for(var/obj/item/I in holstered)
		if(I.loc == src)
			holstered -= I
			QDEL_NULL(I)
	return ..()

/obj/item/clothing/accessory/holster/proc/can_holster(obj/item/I)
	if(!istype(I, holster_allow))
		return FALSE
	var/obj/item/gun/G = I
	if(istype(G) && (!G.can_holster || G.w_class > WEIGHT_CLASS_NORMAL))
		return FALSE
	return TRUE

/obj/item/clothing/accessory/holster/attack_self(mob/user = usr)
	. = ..()
	if(.)
		return .
	var/holsteritem = user.get_active_hand()
	if(istype(holsteritem, /obj/item/clothing/accessory/holster))
		unholster(user)
	else if(holsteritem)
		holster(holsteritem, user)
	else
		unholster(user)

/obj/item/clothing/accessory/holster/proc/holster(obj/item/I, mob/user)
	if(istype(I, /obj/item/clothing/accessory/holster))
		to_chat(user, span_warning("Кобуру нельзя положить в другую кобуру!"))
		return FALSE

	if(length(holstered) >= max_content)
		to_chat(user, span_warning("Кобура уже заполнена!"))
		return FALSE

	if(!can_holster(I))
		to_chat(user, span_warning("[DECLENT_RU_CAP(I, NOMINATIVE)] не помеща[PLUR_ET_YUT(I)]ся в кобуру!"))
		return FALSE

	if(I.loc == user && !user.can_unEquip(I))
		to_chat(user, span_warning("Вы не можете выпустить [I.declent_ru(ACCUSATIVE)] из рук!"))
		return FALSE

	. = TRUE
	holstered += I
	if(I.loc == user)
		user.temporarily_remove_item_from_inventory(I)
	I.forceMove(src)
	I.add_fingerprint(user)
	user.visible_message(span_notice("[user] убира[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] в кобуру."), span_notice("Вы убираете [I.declent_ru(ACCUSATIVE)] в кобуру."))
	playsound(user.loc, sound_holster, 50, TRUE)

/obj/item/clothing/accessory/holster/proc/unholster(mob/user)
	if(!length(holstered))
		to_chat(user, span_warning("Кобура пуста!"))
		return

	var/obj/item/next_item = holstered[length(holstered)]

	if(user.stat || HAS_TRAIT(user, TRAIT_INCAPACITATED))
		to_chat(user, span_warning("Сейчас вы не можете достать [next_item.declent_ru(ACCUSATIVE)]!"))
		return

	if(isobj(user.get_active_hand()) && isobj(user.get_inactive_hand()))
		to_chat(user, span_warning("Нужна свободная рука, чтобы достать [next_item.declent_ru(ACCUSATIVE)]!"))
	else
		user.put_in_hands(next_item)
		next_item.add_fingerprint(user)
		holstered -= next_item
		unholster_message(user, next_item)
		playsound(user.loc, sound_unholster, 50, TRUE)

/obj/item/clothing/accessory/holster/proc/unholster_message(mob/user, obj/item/I)
	if(user.a_intent == INTENT_HARM)
		usr.visible_message(
			span_warning("[user] выхватыва[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)], намереваясь стрелять!"),
			span_warning("Вы выхватываете [I.declent_ru(ACCUSATIVE)], готовясь стрелять!")
		)
	else
		user.visible_message(
			span_notice("[user] вынима[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)], направляя оружие в пол."),
			span_notice("Вы вынимаете [I.declent_ru(ACCUSATIVE)], направляя оружие в пол.")
		)

/obj/item/clothing/accessory/holster/attack_hand(mob/user)
	if(has_suit)	//if we are part of a suit
		if(holstered)
			unholster(user)
		return

	..(user)

/obj/item/clothing/accessory/holster/attackby(obj/item/I, mob/user, params)
	if(holster(I, user))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/clothing/accessory/holster/emp_act(severity)
	for(var/obj/item/I in holstered)
		I.emp_act(severity)
	..()

/obj/item/clothing/accessory/holster/examine(mob/user)
	. = ..(user)
	if(length(holstered))
		for(var/obj/item/I in holstered)
			. += span_notice("В кобуре находится [I.declent_ru(NOMINATIVE)].")
	else
		. += span_notice("Кобура пуста.")

/obj/item/clothing/accessory/holster/armpit
	desc = "Потёртая кобура для пистолета. Отлично подходит для скрытого ношения."
	holster_allow = /obj/item/gun/projectile

/obj/item/clothing/accessory/holster/waist
	desc = "Кобура для пистолета, изготовленная из дорогой кожи."

/obj/item/clothing/accessory/holster/waist/get_ru_names()
	return alist(
		NOMINATIVE = "поясная кобура",
		GENITIVE = "поясной кобуры",
		DATIVE = "поясной кобуре",
		ACCUSATIVE = "поясную кобуру",
		INSTRUMENTAL = "поясной кобурой",
		PREPOSITIONAL = "поясной кобуре",
	)

/obj/item/clothing/accessory/holster/leg
	name = "leg holster"
	desc = "Пистолетная кобура для шпионов."
	icon_state = "leg_holster"

/obj/item/clothing/accessory/holster/leg/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/holster/leg::name)
		return ..()
	return alist(
		NOMINATIVE = "набедренная кобура",
		GENITIVE = "набедренной кобуры",
		DATIVE = "набедренной кобуре",
		ACCUSATIVE = "набедренную кобуру",
		INSTRUMENTAL = "набедренной кобурой",
		PREPOSITIONAL = "набедренной кобуре",
	)

/obj/item/clothing/accessory/holster/leg/black
	name = "black leg holster"
	desc = "Пистолетная кобура для шпионов в незаметном чёрном цвете."
	icon_state = "leg_holster_black"

/obj/item/clothing/accessory/holster/leg/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная набедренная кобура",
		GENITIVE = "чёрной набедренной кобуры",
		DATIVE = "чёрной набедренной кобуре",
		ACCUSATIVE = "чёрную набедренную кобуру",
		INSTRUMENTAL = "чёрной набедренной кобурой",
		PREPOSITIONAL = "чёрной набедренной кобуре",
	)

/obj/item/clothing/accessory/holster/belt
	name = "belt holster"
	desc = "Пистолетная кобура для сотрудников службы безопасности, напоминающая о старых добрых временах."
	icon_state = "belt_holster"

/obj/item/clothing/accessory/holster/belt/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/holster/belt::name)
		return ..()
	return alist(
		NOMINATIVE = "поясная кобура",
		GENITIVE = "поясной кобуры",
		DATIVE = "поясной кобуре",
		ACCUSATIVE = "поясную кобуру",
		INSTRUMENTAL = "поясной кобурой",
		PREPOSITIONAL = "поясной кобуре",
	)

/obj/item/clothing/accessory/holster/belt/black
	name = "black belt holster"
	desc = "Чёрная кобура для сотрудников службы безопасности в стиле старой Америки."
	icon_state = "belt_holster_black"

/obj/item/clothing/accessory/holster/belt/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная поясная кобура",
		GENITIVE = "чёрной поясной кобуры",
		DATIVE = "чёрной поясной кобуре",
		ACCUSATIVE = "чёрную поясную кобуру",
		INSTRUMENTAL = "чёрной поясной кобурой",
		PREPOSITIONAL = "чёрной поясной кобуре",
	)

/obj/item/clothing/accessory/holster/knives
	name = "knife holster"
	desc = "Несколько ремней, образующих кобуру с семью отдельными петлями для ножей."
	icon_state = "holsterknife"
	holster_allow = list(
		/obj/item/kitchen/knife,
		/obj/item/kitchen/knife/combat,
		/obj/item/kitchen/knife/combat/survival,
		/obj/item/kitchen/knife/combat/survival/bone,
		/obj/item/kitchen/knife/combat/throwing,
		/obj/item/kitchen/knife/carrotshiv,
		/obj/item/kitchen/knife/glassshiv,
		/obj/item/kitchen/knife/glassshiv/plasma,
	)
	max_content = 7
	sound_holster = 'sound/weapons/knife_holster/knife_holster.ogg'
	sound_unholster = 'sound/weapons/knife_holster/knife_unholster.ogg'

/obj/item/clothing/accessory/holster/knives/get_ru_names()
	return alist(
		NOMINATIVE = "кобура для ножей",
		GENITIVE = "кобуры для ножей",
		DATIVE = "кобуре для ножей",
		ACCUSATIVE = "кобуру для ножей",
		INSTRUMENTAL = "кобурой для ножей",
		PREPOSITIONAL = "кобуре для ножей",
	)

/obj/item/clothing/accessory/holster/knives/unholster_message(mob/user, obj/item/I)
	if(user.a_intent == INTENT_HARM)
		user.visible_message(
			span_warning("[user] вынима[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)], намереваясь бросить!"),
			span_warning("Вы достаёте [I.declent_ru(ACCUSATIVE)]! Осталось ножей: [length(holstered)].")
		)
	else
		user.visible_message(
			span_notice("[user] доста[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)]."),
			span_notice("Вы достаёте [I.declent_ru(ACCUSATIVE)]. Осталось ножей: [length(holstered)].")
		)

/obj/item/clothing/accessory/holster/knives/can_holster(obj/item/I)
	return is_type_in_list(I, holster_allow, FALSE)

/obj/item/clothing/accessory/holster/knives/attached_examine(mob/user)
	return span_notice("В [declent_ru(PREPOSITIONAL)] ножей: [length(holstered)].")
