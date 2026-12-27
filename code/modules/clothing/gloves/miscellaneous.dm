/obj/item/clothing/gloves/fingerless
	name = "fingerless gloves"
	desc = "Чёрные рабочие перчатки с открытыми кончиками пальцев."
	icon_state = "fingerless"
	item_state = "fingerless"
	item_color = null	//So they don't wash.
	transfer_prints = TRUE
	clothing_flags = NONE
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	strip_delay = 40
	put_on_delay = 20
	clipped = 1
	undyeable = TRUE

/obj/item/clothing/gloves/fingerless/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/fingerless::name)
		return ..()
	return alist(
		NOMINATIVE = "перчатки без пальцев",
		GENITIVE = "перчаток без пальцев",
		DATIVE = "перчаткам без пальцев",
		ACCUSATIVE = "перчатки без пальцев",
		INSTRUMENTAL = "перчатками без пальцев",
		PREPOSITIONAL = "перчатках без пальцев",
	)

/obj/item/clothing/gloves/cyborg
	desc = "Бип-буп-борп."
	name = "cyborg gloves"
	icon_state = "black"
	item_state = "r_hands"

/obj/item/clothing/gloves/cyborg/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/cyborg::name)
		return ..()
	return alist(
		NOMINATIVE = "перчатки робота",
		GENITIVE = "перчаток робота",
		DATIVE = "перчаткам робота",
		ACCUSATIVE = "перчатки робота",
		INSTRUMENTAL = "перчатками робота",
		PREPOSITIONAL = "перчатках робота",
	)

/obj/item/clothing/gloves/color/black/forensics
	name = "forensics gloves"
	desc = "Высокотехнологичные перчатки, не оставляющие следов прикосновения. Помогают сохранить место происшествия нетронутым."
	icon_state = "forensics"
	can_leave_fibers = FALSE

/obj/item/clothing/gloves/color/black/forensics/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/color/black/forensics::name)
		return ..()
	return alist(
		NOMINATIVE = "криминалистические перчатки",
		GENITIVE = "криминалистических перчаток",
		DATIVE = "криминалистическим перчаткам",
		ACCUSATIVE = "криминалистические перчатки",
		INSTRUMENTAL = "криминалистическими перчатками",
		PREPOSITIONAL = "криминалистических перчатках",
	)

/obj/item/clothing/gloves/botanic_leather
	desc = "Кожаные перчатки защищают руки от шипов, колючек и прочих опасных частей растений."
	name = "botanist's leather gloves"
	icon_state = "leather"
	item_state = "ggloves"
	permeability_coefficient = 0.9
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 70, ACID = 30)

/obj/item/clothing/gloves/botanic_leather/get_ru_names()
	return alist(
		NOMINATIVE = "перчатки ботаника",
		GENITIVE = "перчаток ботаника",
		DATIVE = "перчаткам ботаника",
		ACCUSATIVE = "перчатки ботаника",
		INSTRUMENTAL = "перчатками ботаника",
		PREPOSITIONAL = "перчатках ботаника",
	)

/obj/item/clothing/gloves/cursedclown
	name = "cursed white gloves"
	desc = "Странно пахнут и покрыты буграми. Мерзость."
	icon_state = "latex"
	item_state = "lgloves"

/obj/item/clothing/gloves/cursedclown/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/cursedclown::name)
		return ..()
	return alist(
		NOMINATIVE = "проклятые белые перчатки",
		GENITIVE = "проклятых белых перчаток",
		DATIVE = "проклятым белым перчаткам",
		ACCUSATIVE = "проклятые белые перчатки",
		INSTRUMENTAL = "проклятыми белыми перчатками",
		PREPOSITIONAL = "проклятых белых перчатках",
	)

/obj/item/clothing/gloves/cursedclown/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/gloves/brown_short_gloves
	name = "short leather gloves"
	desc = "Короткие облегающие перчатки из кожи."
	icon_state = "brown_short_gloves"
	item_state = "brown_short_gloves"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/gloves.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/gloves.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/gloves.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/gloves.dmi',
	)

/obj/item/clothing/gloves/brown_short_gloves/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/brown_short_gloves::name)
		return ..()
	return alist(
		NOMINATIVE = "короткие кожаные перчатки",
		GENITIVE = "коротких кожаных перчаток",
		DATIVE = "коротким кожаным перчаткам",
		ACCUSATIVE = "короткие кожаные перчатки",
		INSTRUMENTAL = "короткими кожаными перчатками",
		PREPOSITIONAL = "коротких кожаных перчатках",
	)

/obj/item/clothing/gloves/adaptive_gloves
	name = "adaptive gloves"
	desc = "Перчатки с технологией \"Хамелеон\", позволяющие выбрать на постоянную основу из нескольких видов перчаток, созданных по последнему пику моды."
	icon_state = "transmog"
	item_state = "transmog"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/gloves.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/gloves.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/gloves.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/gloves.dmi',
	)

/obj/item/clothing/gloves/adaptive_gloves/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/item_skins)

/obj/item/clothing/gloves/adaptive_gloves/get_ru_names()
	return alist(
		NOMINATIVE = "адаптивные перчатки",
		GENITIVE = "адаптивных перчаток",
		DATIVE = "адаптивным перчаткам",
		ACCUSATIVE = "адаптивные перчатки",
		INSTRUMENTAL = "адаптивными перчатками",
		PREPOSITIONAL = "адаптивных перчатках",
	)
