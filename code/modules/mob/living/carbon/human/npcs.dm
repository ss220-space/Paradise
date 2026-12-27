/obj/item/clothing/under/punpun
	name = "fancy uniform"
	desc = "It looks like it was tailored for a monkey."
	icon_state = "punpun"
	item_color = "punpun"
	species_restricted = list(SPECIES_MONKEY)

/mob/living/carbon/human/lesser/monkey/punpun
	name = "Pun Pun"
	flavor_text = "Мохнатый помощник бармена."

/mob/living/carbon/human/lesser/monkey/punpun/get_ru_names()
	return alist(
		NOMINATIVE = "Пун Пун",
		GENITIVE = "Пун Пуна",
		DATIVE = "Пун Пуну",
		ACCUSATIVE = "Пун Пуна",
		INSTRUMENTAL = "Пун Пуном",
		PREPOSITIONAL = "Пун Пуне",
	)

/// Use Pun Pun declensions only while both his display name and real name still match.
/mob/living/carbon/human/lesser/monkey/punpun/get_ru_names_cached()
	var/alist/names = ..()
	if(name == names[NOMINATIVE] && real_name == name)
		return names

/mob/living/carbon/human/lesser/monkey/punpun/Initialize(mapload)
	. = ..()
	var/alist/names = get_ru_names()
	name = names[NOMINATIVE]
	real_name = name

	var/obj/item/clothing/under/punpun/prom = new(src)
	var/obj/item/clothing/accessory/petcollar/prom_collar = new(src)
	var/obj/item/card/id/punpun/punpun_id = new(prom_collar)
	prom_collar.access_id = punpun_id
	prom_collar.on_attached(prom, src)
	equip_to_slot_if_possible(prom, ITEM_SLOT_CLOTH_INNER)

	tts_seed = "Chen"

/mob/living/carbon/human/lesser/monkey/punpun/can_use_machinery(obj/machinery/mas)
	. = ..()
	var/static/list/typecache_whitelist = typecacheof(list(
		/obj/machinery/vending,
		/obj/machinery/chem_dispenser/soda,
		/obj/machinery/chem_dispenser/beer,
	))
	if(is_type_in_typecache(mas, typecache_whitelist))
		return TRUE

/mob/living/carbon/human/lesser/monkey/punpun/get_npc_respawn_message()
	return "Вы подчиняетесь Повару, Бармену и ГП. Вам нельзя покидать бар без их разрешения. Ваша задача  развлекать посетителей, обслуживать их и слушаться ваших хозяев."
