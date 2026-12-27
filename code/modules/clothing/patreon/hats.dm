/*
		Donator Loadout for Patreon
*/

//mushroom hat
/obj/item/clothing/head/fluff/mushhat
	name = "Mushroom Hat"
	gender = FEMALE
	desc = "Ужасающий пример стремления \"Нанотрейзен\" быть впереди планеты всей в вопросах моды. Или геноцида."
	icon_state = "mushhat"
	item_state = "mushhat"
	flags_inv = HIDEHAIR

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fluff/mushhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/mushhat::name)
		return alist()
	return alist(
		NOMINATIVE = "грибная шляпа",
		GENITIVE = "грибной шляпы",
		DATIVE = "грибной шляпе",
		ACCUSATIVE = "грибную шляпу",
		INSTRUMENTAL = "грибной шляпой",
		PREPOSITIONAL = "грибной шляпе",
	)

//gold top hat and recolours
/obj/item/clothing/head/fluff/goldtophat
	name = "Gold-trimmed Top Hat"
	desc = "Воплощение роскоши."
	icon_state = "goldtophat"
	item_state = "goldtophat"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fluff/goldtophat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/goldtophat::name)
		return alist()
	return alist(
		NOMINATIVE = "цилиндр с золотой отделкой",
		GENITIVE = "цилиндра с золотой отделкой",
		DATIVE = "цилиндру с золотой отделкой",
		ACCUSATIVE = "цилиндр с золотой отделкой",
		INSTRUMENTAL = "цилиндром с золотой отделкой",
		PREPOSITIONAL = "цилиндре с золотой отделкой",
	)

/obj/item/clothing/head/fluff/goldtophat/blue
	name = "Gold-trimmed Blue Top Hat"
	desc = "Воплощение роскоши. В синем цвете."
	icon_state = "goldtophatblue"
	item_state = "goldtophatblue"

/obj/item/clothing/head/fluff/goldtophat/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/goldtophat/blue::name)
		return alist()
	return alist(
		NOMINATIVE = "синий цилиндр с золотой отделкой",
		GENITIVE = "синего цилиндра с золотой отделкой",
		DATIVE = "синему цилиндру с золотой отделкой",
		ACCUSATIVE = "синий цилиндр с золотой отделкой",
		INSTRUMENTAL = "синим цилиндром с золотой отделкой",
		PREPOSITIONAL = "синем цилиндре с золотой отделкой",
	)

/obj/item/clothing/head/fluff/goldtophat/red
	name = "Gold-trimmed Red Top Hat"
	desc = "Воплощение роскоши. В красном цвете."
	icon_state = "goldtophatred"
	item_state = "goldtophatred"

/obj/item/clothing/head/fluff/goldtophat/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/goldtophat/red::name)
		return alist()
	return alist(
		NOMINATIVE = "красный цилиндр с золотой отделкой",
		GENITIVE = "красного цилиндра с золотой отделкой",
		DATIVE = "красному цилиндру с золотой отделкой",
		ACCUSATIVE = "красный цилиндр с золотой отделкой",
		INSTRUMENTAL = "красным цилиндром с золотой отделкой",
		PREPOSITIONAL = "красном цилиндре с золотой отделкой",
	)

//medieval guard helm
/obj/item/clothing/head/fluff/guardhelm
	name = "Plastic Guard helm"
	desc = "Пластиковая копия средневекового головного убора, который носят скучающие новобранцы местной армии. Для детского сада."
	icon_state = "guardhelm"
	item_state = "guardhelm"
	flags_cover = HEADCOVERSEYES|HIDEHAIR
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fluff/guardhelm/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/guardhelm::name)
		return alist()
	return alist(
		NOMINATIVE = "пластиковый шлем стражника",
		GENITIVE = "пластикового шлема стражника",
		DATIVE = "пластиковому шлему стражника",
		ACCUSATIVE = "пластиковый шлем стражника",
		INSTRUMENTAL = "пластиковым шлемом стражника",
		PREPOSITIONAL = "пластиковом шлеме стражника",
	)

//black sombrero
/obj/item/clothing/head/fluff/blacksombrero
	name = "Black sombrero"
	gender = NEUTER
	desc = "Редкий отличительный головной убор печально известной банды \"Эль Локо Покос\"."
	icon_state = "blacksombrero"
	item_state = "blacksombrero"
	flags_cover = HIDEHAIR

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/fluff/blacksombrero/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/fluff/blacksombrero::name)
		return alist()
	return alist(
		NOMINATIVE = "чёрное сомбреро",
		GENITIVE = "чёрного сомбреро",
		DATIVE = "чёрному сомбреро",
		ACCUSATIVE = "чёрное сомбреро",
		INSTRUMENTAL = "чёрным сомбреро",
		PREPOSITIONAL = "чёрном сомбреро",
	)
