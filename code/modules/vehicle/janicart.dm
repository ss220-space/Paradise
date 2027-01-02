/**
 * # Janicart
 */
/obj/vehicle/ridden/janicart
	name = "janicart (pimpin' ride)"
	gender = FEMALE
	desc = "Отважный робот-уборщик отдал жизнь за эту удивительно быструю и полезную машину."
	icon_state = "pussywagon"
	key_type = /obj/item/key/janitor
	movedelay = 1
	/// The attached garbage bag, if present
	var/obj/item/storage/bag/trash/trash_bag
	/// The installed upgrade, if present
	var/obj/item/janiupgrade/installed_upgrade

/obj/vehicle/ridden/janicart/get_ru_names()
	return alist(
		NOMINATIVE = "уборочная машина",
		GENITIVE = "уборочной машины",
		DATIVE = "уборочной машине",
		ACCUSATIVE = "уборочную машину",
		INSTRUMENTAL = "уборочной машиной",
		PREPOSITIONAL = "уборочной машине",
	)

/obj/vehicle/ridden/janicart/Initialize(mapload)
	. = ..()
	update_appearance()
	GLOB.janitorial_equipment += src
	AddElement(/datum/element/ridable, /datum/component/riding/vehicle/janicart)
	register_context()

/obj/vehicle/ridden/janicart/Destroy()
	if(trash_bag)
		QDEL_NULL(trash_bag)
	if(installed_upgrade)
		QDEL_NULL(installed_upgrade)
	GLOB.janitorial_equipment -= src
	return ..()

/obj/vehicle/ridden/janicart/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()

	if(istype(held_item, /obj/item/storage/bag/trash) && !trash_bag)
		context[SCREENTIP_CONTEXT_LMB] = "Прикрепить [held_item.declent_ru(ACCUSATIVE)]"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/janiupgrade) && !installed_upgrade)
		context[SCREENTIP_CONTEXT_LMB] = "Установить модуль"
		return CONTEXTUAL_SCREENTIP_SET

	if(!held_item && trash_bag)
		context[SCREENTIP_CONTEXT_LMB] = "Снять мешок"
		return CONTEXTUAL_SCREENTIP_SET

	if(held_item?.tool_behaviour == TOOL_SCREWDRIVER && installed_upgrade)
		context[SCREENTIP_CONTEXT_LMB] = "Снять модуль"
		return CONTEXTUAL_SCREENTIP_SET


	if(trash_bag && (!is_key(held_item) || is_key(inserted_key)))
		context[SCREENTIP_CONTEXT_LMB] = "Выбросить мусор"
		return CONTEXTUAL_SCREENTIP_SET


	return .

/obj/vehicle/ridden/janicart/examine(mob/user)
	. = ..()
	if(installed_upgrade)
		. += "На машине установлен [installed_upgrade.declent_ru(NOMINATIVE)]. Его можно снять отвёрткой."

/obj/vehicle/ridden/janicart/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(tool, /obj/item/storage/bag/trash))
		add_fingerprint(user)
		if(trash_bag)
			balloon_alert(user, "уже прицеплено!")
			return ITEM_INTERACT_FAILURE
		if(!user.transfer_item_to_loc(tool, src))
			return ..()
		balloon_alert(user, "прицеплено к машине")
		trash_bag = tool
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/janiupgrade))
		if(installed_upgrade)
			balloon_alert(user, "уже установлено!")
			return ITEM_INTERACT_FAILURE
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ..()
		var/obj/item/janiupgrade/new_upgrade = tool
		new_upgrade.forceMove(src)
		installed_upgrade = new_upgrade
		AddElement(/datum/element/cleaning)
		balloon_alert(user, "установлено")
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(trash_bag && (!is_key(tool) || is_key(inserted_key))) // don't put a key in the trash when we need it
		trash_bag.attackby(tool, user, modifiers)

		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/vehicle/ridden/janicart/update_overlays()
	. = ..()
	if(trash_bag)
		if(istype(trash_bag, /obj/item/storage/bag/trash/bluespace))
			. += "cart_bluespace_garbage"
		else
			. += "cart_garbage"
	if(installed_upgrade)
		. += "cart_buffer"

/obj/vehicle/ridden/janicart/screwdriver_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!installed_upgrade)
		return
	installed_upgrade.forceMove(get_turf(user))
	user.put_in_hands(installed_upgrade)
	balloon_alert(user, "удалено")
	installed_upgrade = null
	RemoveElement(/datum/element/cleaning)
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/vehicle/ridden/janicart/attack_hand(mob/user)
	if(..())
		return TRUE
	else if(trash_bag)
		trash_bag.forceMove_turf()
		user.put_in_hands(trash_bag, ignore_anim = FALSE)
		trash_bag = null
		update_icon(UPDATE_OVERLAYS)

/obj/item/janiupgrade
	name = "floor buffer upgrade"
	gender = MALE
	desc = "Насадка для полировки пола. Устанавливается на уборочную машину."
	icon = 'icons/obj/vehicles/vehicles.dmi'
	icon_state = "upgrade"
	origin_tech = "materials=3;engineering=4"

/obj/item/janiupgrade/get_ru_names()
	return alist(
		NOMINATIVE = "полировальный модуль",
		GENITIVE = "полировального модуля",
		DATIVE = "полировальному модулю",
		ACCUSATIVE = "полировальный модуль",
		INSTRUMENTAL = "полировальным модулем",
		PREPOSITIONAL = "полировальном модуле",
	)
