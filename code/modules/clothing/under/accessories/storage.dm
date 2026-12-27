/obj/item/clothing/accessory/storage
	name = "load bearing equipment"
	gender = FEMALE
	desc = "Помогает носить предметы, когда рук на всё не хватает."
	icon_state = "webbing"
	slot = ACCESSORY_SLOT_UTILITY
	pickup_sound = 'sound/items/handling/pickup/toolbelt_pickup.ogg'
	equip_sound = 'sound/items/handling/equip/toolbelt_equip.ogg'
	drop_sound = 'sound/items/handling/drop/toolbelt_drop.ogg'
	var/slots = 3
	var/obj/item/storage/internal/hold
	actions_types = list(/datum/action/item_action/accessory/storage)
	w_class = WEIGHT_CLASS_NORMAL // so it doesn't fit in pockets

/obj/item/clothing/accessory/storage/get_ru_names()
	if(initial(name) != /obj/item/clothing/accessory/storage::name)
		return ..()
	return alist(
		NOMINATIVE = "разгрузка",
		GENITIVE = "разгрузки",
		DATIVE = "разгрузке",
		ACCUSATIVE = "разгрузку",
		INSTRUMENTAL = "разгрузкой",
		PREPOSITIONAL = "разгрузке",
	)

/obj/item/clothing/accessory/storage/Initialize(mapload)
	. = ..()
	hold = new/obj/item/storage/internal(src)
	hold.storage_slots = slots

/obj/item/clothing/accessory/storage/Destroy()
	QDEL_NULL(hold)
	return ..()

/obj/item/clothing/accessory/storage/attack_hand(mob/user)
	if(has_suit)	//if we are part of a suit
		hold?.open(user)
		return

	if(!hold || !hold.handle_attack_hand(user))	//otherwise interact as a regular storage item
		return ..()

/obj/item/clothing/accessory/storage/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(has_suit)
		return has_suit.mouse_drop_dragged(over_object, user, src_location, over_location, params)

	if(hold)
		return hold.handle_mousedrop(user, over_object)

/obj/item/clothing/accessory/storage/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !hold)
		return .
	return hold.attackby(I, user, params)

/obj/item/clothing/accessory/storage/emp_act(severity)
	..()
	hold.emp_act(severity)

/obj/item/clothing/accessory/storage/hear_talk(mob/M, list/message_pieces, verb)
	hold.hear_talk(M, message_pieces, verb)
	..()

/obj/item/clothing/accessory/storage/hear_message(mob/M, msg, verb, datum/language/speaking)
	hold.hear_message(M, msg)
	..()

/obj/item/clothing/accessory/storage/proc/return_inv()

	var/list/L = list()

	L += src.contents

	for(var/obj/item/storage/S in src)
		L += S.return_inv()
	for(var/obj/item/gift/G in src)
		L += G.gift
		if(isstorage(G.gift))
			L += G.gift:return_inv()
	return L

/obj/item/clothing/accessory/storage/attack_self(mob/user)
	if(has_suit)	//if we are part of a suit
		hold.open(user)
	else
		to_chat(user, span_notice("Вы опустошаете [declent_ru(ACCUSATIVE)]."))
		var/turf/T = get_turf(src)
		hold.hide_from(user)
		for(var/obj/item/I in hold.contents)
			hold.remove_from_storage(I, T)
		src.add_fingerprint(user)

/obj/item/clothing/accessory/storage/webbing
	name = "webbing"
	desc = "Прочная система синтетических хлопковых ремней и пряжек. Готова разделить вашу ношу."

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/accessory/storage/webbing/get_ru_names()
	return alist(
		NOMINATIVE = "разгрузочная система",
		GENITIVE = "разгрузочной системы",
		DATIVE = "разгрузочной системе",
		ACCUSATIVE = "разгрузочную систему",
		INSTRUMENTAL = "разгрузочной системой",
		PREPOSITIONAL = "разгрузочной системе",
	)

/obj/item/clothing/accessory/storage/black_vest
	name = "black webbing vest"
	gender = MALE
	desc = "Прочный чёрный жилет из синтетического хлопка с множеством карманов на случай, когда не хватает рук."
	icon_state = "vest_black"
	slots = 5

/obj/item/clothing/accessory/storage/black_vest/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный разгрузочный жилет",
		GENITIVE = "чёрного разгрузочного жилета",
		DATIVE = "чёрному разгрузочному жилету",
		ACCUSATIVE = "чёрный разгрузочный жилет",
		INSTRUMENTAL = "чёрным разгрузочным жилетом",
		PREPOSITIONAL = "чёрном разгрузочном жилете",
	)

/obj/item/clothing/accessory/storage/brown_vest
	name = "brown webbing vest"
	gender = MALE
	desc = "Потёртый коричневый жилет из синтетического хлопка с множеством карманов."
	icon_state = "vest_brown"
	slots = 5

/obj/item/clothing/accessory/storage/brown_vest/get_ru_names()
	return alist(
		NOMINATIVE = "коричневый разгрузочный жилет",
		GENITIVE = "коричневого разгрузочного жилета",
		DATIVE = "коричневому разгрузочному жилету",
		ACCUSATIVE = "коричневый разгрузочный жилет",
		INSTRUMENTAL = "коричневым разгрузочным жилетом",
		PREPOSITIONAL = "коричневом разгрузочном жилете",
	)

/obj/item/clothing/accessory/storage/knifeharness
	name = "decorated harness"
	desc = "Богато украшенная перевязь из жил и кожи с двумя петлями для ножей."
	icon_state = "unathiharness2"
	slots = 2

/obj/item/clothing/accessory/storage/knifeharness/get_ru_names()
	return alist(
		NOMINATIVE = "перевязь для ножей",
		GENITIVE = "перевязи для ножей",
		DATIVE = "перевязи для ножей",
		ACCUSATIVE = "перевязь для ножей",
		INSTRUMENTAL = "перевязью для ножей",
		PREPOSITIONAL = "перевязи для ножей",
	)

/obj/item/clothing/accessory/storage/knifeharness/Initialize(mapload)
	. = ..()
	hold.max_combined_w_class = 4
	hold.can_hold = list(/obj/item/hatchet/unathiknife, /obj/item/kitchen/knife)

	new /obj/item/hatchet/unathiknife(hold)
	new /obj/item/hatchet/unathiknife(hold)
