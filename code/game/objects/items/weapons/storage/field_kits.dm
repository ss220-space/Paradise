// Blister and tablet overlays by SierraBay contributors (CC BY-SA 3.0).
// https://github.com/SierraBay/SierraBay12/blob/7ca015a2c2e11984b664ea363867a372dc185491/mods/medical/icons/blister.dmi
/obj/item/pill_blister
	name = "блистер с салициловой кислотой"
	desc = "Заводская упаковка одинаковых таблеток. Alt-клик выдавливает одну таблетку."
	icon = 'icons/obj/medicine/field_blister.dmi'
	icon_state = "blister6"
	w_class = WEIGHT_CLASS_TINY
	var/pill_type = /obj/item/reagent_containers/food/pill/salicylic
	var/pills_left = 6

/obj/item/pill_blister/mannitol
	name = "блистер с маннитолом"
	pill_type = /obj/item/reagent_containers/food/pill/mannitol

/obj/item/pill_blister/Initialize(mapload)
	. = ..()
	pills_left = clamp(round(pills_left), 0, 6)
	update_icon(UPDATE_OVERLAYS)

/obj/item/pill_blister/update_overlays()
	. = ..()
	. += "[pills_left]"

/obj/item/pill_blister/examine(mob/user)
	. = ..()
	. += span_notice("Таблеток осталось: [pills_left] из 6.")

/obj/item/pill_blister/click_alt(mob/user)
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !IsReachableBy(user) || !user.Adjacent(src))
		return CLICK_ACTION_BLOCKING
	if(!pills_left)
		balloon_alert(user, "блистер пуст!")
		return CLICK_ACTION_BLOCKING
	if(user.get_active_hand() && user.get_inactive_hand())
		balloon_alert(user, "нужна свободная рука!")
		return CLICK_ACTION_BLOCKING
	pills_left--
	var/obj/item/reagent_containers/food/pill/pill = new pill_type(get_turf(user))
	user.put_in_hands(pill)
	update_icon(UPDATE_OVERLAYS)
	return CLICK_ACTION_SUCCESS

/obj/item/pill_blister/serialize()
	. = ..()
	.["pills_left"] = pills_left

/obj/item/pill_blister/deserialize(list/data)
	. = ..()
	if(isnum(data["pills_left"]))
		pills_left = clamp(round(data["pills_left"]), 0, 6)
		update_icon(UPDATE_OVERLAYS)

/obj/item/storage/box/field_kit
	abstract_type = /obj/item/storage/box/field_kit
	name = "field treatment kit"
	desc = "Коробка для медицинских расходников."
	icon = 'icons/obj/medicine/packs.dmi'
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	storage_slots = 9
	var/factory_sealed = TRUE
	var/unsealed_icon
	/// Each saved stack restores its own remaining uses before it can merge again.
	var/restoring_stock = FALSE

/obj/item/storage/box/field_kit/populate_contents()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/pill_blister(src)

/obj/item/storage/box/field_kit/examine(mob/user)
	. = ..()
	. += factory_sealed ? span_notice("Заводская пломба цела. Нажмите Alt + ЛКМ по набору, чтобы распечатать его.") : span_notice("Заводская пломба сорвана.")

/obj/item/storage/box/field_kit/update_icon_state()
	icon_state = factory_sealed ? initial(icon_state) : unsealed_icon

/obj/item/storage/box/field_kit/attack_self(mob/user)
	if(factory_sealed)
		balloon_alert(user, "распечатайте набор через Alt + ЛКМ")
		return
	return ..()

// Storage normally forwards a right-click to click_alt(). Keep the seal intact.
/obj/item/storage/box/field_kit/attack_hand_secondary(mob/user, list/modifiers)
	if(factory_sealed)
		balloon_alert(user, "распечатайте набор через Alt + ЛКМ")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	return ..()

/obj/item/storage/box/field_kit/click_alt(mob/user)
	if(!factory_sealed)
		return ..()
	if(!isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !IsReachableBy(user) || !user.Adjacent(src))
		return CLICK_ACTION_BLOCKING
	factory_sealed = FALSE
	update_icon(UPDATE_ICON_STATE)
	balloon_alert(user, "пломба сорвана")
	return ..()

/obj/item/storage/box/field_kit/show_to(mob/user, from_inv_observers = FALSE)
	if(factory_sealed)
		balloon_alert(user, "распечатайте набор через Alt + ЛКМ")
		return
	return ..()

/obj/item/storage/box/field_kit/can_be_inserted(obj/item/item, stop_messages = FALSE)
	if(factory_sealed)
		if(!stop_messages && usr)
			balloon_alert(usr, "распечатайте набор через Alt + ЛКМ")
		return FALSE
	return ..()

/obj/item/storage/box/field_kit/on_mouse_drop_dragged(atom/source, atom/over_object, mob/user)
	if(factory_sealed)
		return COMPONENT_CANCEL_MOUSEDROP_ONTO
	return ..()

/obj/item/storage/box/field_kit/dump_storage(mob/user, obj/item/storage/target)
	if(!factory_sealed)
		return ..()

/obj/item/storage/box/field_kit/serialize()
	. = ..()
	.["factory_sealed"] = factory_sealed

/obj/item/storage/box/field_kit/deserialize(list/data)
	// An intact seal represents the factory loadout, including when loading an older kit.
	var/restore_factory_stock = data["factory_sealed"] || (isnull(data["factory_sealed"]) && !length(data["content"]))
	if(restore_factory_stock)
		data = data.Copy()
		data["content"] = null
	restoring_stock = TRUE
	. = ..(data)
	restoring_stock = FALSE
	if(!isnull(data["factory_sealed"]))
		factory_sealed = data["factory_sealed"]
	if(restore_factory_stock)
		factory_sealed = TRUE
		storage_slots = initial(storage_slots)
		max_combined_w_class = initial(max_combined_w_class)
		populate_contents()
	update_icon(UPDATE_ICON_STATE)

/obj/item/storage/box/field_kit/trauma
	name = "advanced trauma kit"
	icon_state = "traumakit_4"
	item_state = "traumakit"
	belt_icon = "advanced_trauma_kit"
	custom_price = PAYCHECK_MIN * 1.5
	unsealed_icon = "traumakit_3"

/obj/item/storage/box/field_kit/trauma/populate_contents()
	..()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/bruise_pack/membrane(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)
	new /obj/item/tourniquet(src)
	new /obj/item/reagent_containers/needle_ampoule/tranexamic(src)
	new /obj/item/reagent_containers/needle_ampoule/morphine(src)

/obj/item/storage/box/field_kit/trauma/get_ru_names()
	return alist(
		NOMINATIVE = "набор для лечения травм",
		GENITIVE = "набора для лечения травм",
		DATIVE = "набору для лечения травм",
		ACCUSATIVE = "набор для лечения травм",
		INSTRUMENTAL = "набором для лечения травм",
		PREPOSITIONAL = "наборе для лечения травм"
	)

/obj/item/storage/box/field_kit/trauma/large
	name = "extended trauma kit"
	icon_state = "extended_trauma_kit_5"
	item_state = "extended_trauma_kit"
	custom_premium_price = PAYCHECK_LOWER
	unsealed_icon = "extended_trauma_kit_4"
	storage_slots = 15
	max_combined_w_class = 22

/obj/item/storage/box/field_kit/trauma/large/populate_contents()
	..()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/splint(src)
	new /obj/item/field_medical/decompression_needle(src)
	new /obj/item/field_medical/chest_drain(src)
	new /obj/item/field_medical/cardiac_pump(src)
	new /obj/item/reagent_containers/iv_bag/field(src)
	new /obj/item/pill_blister/mannitol(src)

/obj/item/storage/box/field_kit/trauma/large/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутый набор для лечения травм",
		GENITIVE = "продвинутого набора для лечения травм",
		DATIVE = "продвинутому набору для лечения травм",
		ACCUSATIVE = "продвинутый набор для лечения травм",
		INSTRUMENTAL = "продвинутым набором для лечения травм",
		PREPOSITIONAL = "продвинутом наборе для лечения травм"
	)

/obj/item/storage/box/field_kit/burn
	name = "advanced burn kit"
	icon_state = "burnkit_4"
	item_state = "burnkit"
	belt_icon = "advanced_burn_kit"
	custom_price = PAYCHECK_MIN * 1.5
	unsealed_icon = "burnkit_3"

/obj/item/storage/box/field_kit/burn/populate_contents()
	..()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment(src)
	new /obj/item/stack/medical/ointment/burn_dressing(src)
	new /obj/item/reagent_containers/needle_ampoule/morphine(src)
	for(var/i in 1 to 2)
		new /obj/item/reagent_containers/food/pill/patch/silver_sulf(src)

/obj/item/storage/box/field_kit/burn/get_ru_names()
	return alist(
		NOMINATIVE = "набор для лечения ожогов",
		GENITIVE = "набора для лечения ожогов",
		DATIVE = "набору для лечения ожогов",
		ACCUSATIVE = "набор для лечения ожогов",
		INSTRUMENTAL = "набором для лечения ожогов",
		PREPOSITIONAL = "наборе для лечения ожогов"
	)

/obj/item/storage/box/field_kit/burn/large
	name = "extended burn kit"
	icon_state = "extended_burn_kit_5"
	item_state = "extended_burn_kit"
	custom_premium_price = PAYCHECK_LOWER
	unsealed_icon = "extended_burn_kit_4"
	storage_slots = 14
	max_combined_w_class = 18

/obj/item/storage/box/field_kit/burn/large/populate_contents()
	..()
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment/burn_dressing(src)
	new /obj/item/field_medical/bag_mask(src)
	new /obj/item/reagent_containers/inhaler/pneumalin(src)
	new /obj/item/reagent_containers/iv_bag/field(src)

/obj/item/storage/box/field_kit/burn/large/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутый набор для лечения ожогов",
		GENITIVE = "продвинутого набора для лечения ожогов",
		DATIVE = "продвинутому набору для лечения ожогов",
		ACCUSATIVE = "продвинутый набор для лечения ожогов",
		INSTRUMENTAL = "продвинутым набором для лечения ожогов",
		PREPOSITIONAL = "продвинутом наборе для лечения ожогов"
	)

/obj/item/storage/box/field_kit/synthflesh
	name = "synthflesh trauma kit"
	icon_state = "synthkit_4"
	item_state = "traumakit"
	belt_icon = "advanced_trauma_kit"
	custom_price = PAYCHECK_LOWER
	unsealed_icon = "synthkit_3"

/obj/item/storage/box/field_kit/synthflesh/populate_contents()
	..()
	new /obj/item/stack/medical/bruise_pack/membrane(src)
	new /obj/item/stack/medical/ointment/burn_dressing(src)
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/food/pill/patch/synthflesh(src)

/obj/item/storage/box/field_kit/synthflesh/get_ru_names()
	return alist(
		NOMINATIVE = "набор для лечения из синтплоти",
		GENITIVE = "набора для лечения из синтплоти",
		DATIVE = "набору для лечения из синтплоти",
		ACCUSATIVE = "набор для лечения из синтплоти",
		INSTRUMENTAL = "набором для лечения из синтплоти",
		PREPOSITIONAL = "наборе для лечения из синтплоти"
	)

/obj/item/storage/box/field_kit/suture
	name = "suture kit"
	icon_state = "suture_3"
	item_state = "suture"
	origin_tech = "biotech=3"
	custom_price = PAYCHECK_MIN
	unsealed_icon = "suture_2"

/obj/item/storage/box/field_kit/suture/populate_contents()
	..()
	new /obj/item/stack/medical/suture_thread(src)
	new /obj/item/stack/medical/bruise_pack/membrane(src)
	new /obj/item/reagent_containers/food/pill/patch/styptic(src)

/obj/item/storage/box/field_kit/suture/get_ru_names()
	return alist(
		NOMINATIVE = "набор для зашивания ран",
		GENITIVE = "набора для зашивания ран",
		DATIVE = "набору для зашивания ран",
		ACCUSATIVE = "набор для зашивания ран",
		INSTRUMENTAL = "набором для зашивания ран",
		PREPOSITIONAL = "наборе для зашивания ран",
	)

/obj/item/storage/box/field_kit/suture/large
	name = "advanced suture kit"
	icon_state = "advanced_suture"
	item_state = "advanced_suture"
	origin_tech = "biotech=5"
	custom_premium_price = PAYCHECK_LOWER
	unsealed_icon = "advanced_suture_open"
	storage_slots = 11
	max_combined_w_class = 18

/obj/item/storage/box/field_kit/suture/large/populate_contents()
	..()
	new /obj/item/stack/medical/suture_thread/advanced(src)
	new /obj/item/reagent_containers/food/pill/patch/synthflesh(src)
	new /obj/item/reagent_containers/needle_ampoule/tranexamic(src)

/obj/item/storage/box/field_kit/suture/large/get_ru_names()
	return alist(
		NOMINATIVE = "хирургический набор для зашивания ран",
		GENITIVE = "хирургического набора для зашивания ран",
		DATIVE = "хирургическому набору для зашивания ран",
		ACCUSATIVE = "хирургический набор для зашивания ран",
		INSTRUMENTAL = "хирургическим набором для зашивания ран",
		PREPOSITIONAL = "хирургическому наборе для зашивания ран",
	)

// Map and saved-item paths from the stack-based kits.

/obj/item/stack/medical/bruise_pack/advanced
	parent_type = /obj/item/storage/box/field_kit/trauma

/obj/item/stack/medical/bruise_pack/extended
	parent_type = /obj/item/storage/box/field_kit/trauma/large

/obj/item/stack/medical/ointment/advanced
	parent_type = /obj/item/storage/box/field_kit/burn

/obj/item/stack/medical/ointment/extended
	parent_type = /obj/item/storage/box/field_kit/burn/large

/obj/item/stack/medical/bruise_pack/synthflesh_kit
	parent_type = /obj/item/storage/box/field_kit/synthflesh

/obj/item/stack/medical/suture
	parent_type = /obj/item/storage/box/field_kit/suture

/obj/item/stack/medical/suture/advanced
	parent_type = /obj/item/storage/box/field_kit/suture/large
