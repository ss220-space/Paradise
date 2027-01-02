//Regular syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate
	name = "red space helmet"
	icon_state = "syndicate"
	item_state = "syndicate"
	desc = "На бирке: \"Совершенно точно не собственность враждебной корпорации. Честно!\""
	armor = list(MELEE = 40, BULLET = 50, LASER = 30,ENERGY = 25, BOMB = 30, BIO = 30, FIRE = 80, ACID = 85)
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi')

/obj/item/clothing/head/helmet/space/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "красный космический шлем",
		GENITIVE = "красного космического шлема",
		DATIVE = "красному космическому шлему",
		ACCUSATIVE = "красный космический шлем",
		INSTRUMENTAL = "красным космическим шлемом",
		PREPOSITIONAL = "красном космическом шлеме",
	)

/obj/item/clothing/suit/space/syndicate
	name = "red space suit"
	icon_state = "syndicate"
	item_state = "space_suit_syndicate"
	desc = "На бирке: \"Совершенно точно не собственность враждебной корпорации. Честно!\""
	w_class = WEIGHT_CLASS_NORMAL
	allowed = list(/obj/item/gun, /obj/item/ammo_box,/obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/melee/energy/sword/saber, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	armor = list(MELEE = 40, BULLET = 50, LASER = 30,ENERGY = 25, BOMB = 30, BIO = 30, FIRE = 80, ACID = 85)
	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi')

/obj/item/clothing/suit/space/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "красный скафандр",
		GENITIVE = "красного скафандра",
		DATIVE = "красному скафандру",
		ACCUSATIVE = "красный скафандр",
		INSTRUMENTAL = "красным скафандром",
		PREPOSITIONAL = "красном скафандре",
	)

//Green syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/green
	name = "Green Space Helmet"
	icon_state = "syndicate-helm-green"
	item_state = "syndicate-helm-green"

/obj/item/clothing/head/helmet/space/syndicate/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный космический шлем",
		GENITIVE = "зелёного космического шлема",
		DATIVE = "зелёному космическому шлему",
		ACCUSATIVE = "зелёный космический шлем",
		INSTRUMENTAL = "зелёным космическим шлемом",
		PREPOSITIONAL = "зелёном космическом шлеме",
	)

/obj/item/clothing/suit/space/syndicate/green
	name = "Green Space Suit"
	icon_state = "syndicate-green"
	item_state = "syndicate-green"

/obj/item/clothing/suit/space/syndicate/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный скафандр",
		GENITIVE = "зелёного скафандра",
		DATIVE = "зелёному скафандру",
		ACCUSATIVE = "зелёный скафандр",
		INSTRUMENTAL = "зелёным скафандром",
		PREPOSITIONAL = "зелёном скафандре",
	)

//Dark green syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/green/dark
	name = "Dark Green Space Helmet"
	icon_state = "syndicate-helm-green-dark"
	item_state = "syndicate-helm-green-dark"

/obj/item/clothing/head/helmet/space/syndicate/green/dark/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-зелёный космический шлем",
		GENITIVE = "тёмно-зелёного космического шлема",
		DATIVE = "тёмно-зелёному космическому шлему",
		ACCUSATIVE = "тёмно-зелёный космический шлем",
		INSTRUMENTAL = "тёмно-зелёным космическим шлемом",
		PREPOSITIONAL = "тёмно-зелёном космическом шлеме",
	)

/obj/item/clothing/suit/space/syndicate/green/dark
	name = "Dark Green Space Suit"
	icon_state = "syndicate-green-dark"
	item_state = "syndicate-green-dark"

/obj/item/clothing/suit/space/syndicate/green/dark/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-зелёный скафандр",
		GENITIVE = "тёмно-зелёного скафандра",
		DATIVE = "тёмно-зелёному скафандру",
		ACCUSATIVE = "тёмно-зелёный скафандр",
		INSTRUMENTAL = "тёмно-зелёным скафандром",
		PREPOSITIONAL = "тёмно-зелёном скафандре",
	)

//Orange syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/orange
	name = "Orange Space Helmet"
	icon_state = "syndicate-helm-orange"
	item_state = "syndicate-helm-orange"

/// Preserves mapped cosmonaut names for this and the other renamed suit and helmet variants below.
/obj/item/clothing/head/helmet/space/syndicate/orange/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/helmet/space/syndicate/orange/get_ru_names()
	return alist(
		NOMINATIVE = "оранжевый космический шлем",
		GENITIVE = "оранжевого космического шлема",
		DATIVE = "оранжевому космическому шлему",
		ACCUSATIVE = "оранжевый космический шлем",
		INSTRUMENTAL = "оранжевым космическим шлемом",
		PREPOSITIONAL = "оранжевом космическом шлеме",
	)

/obj/item/clothing/suit/space/syndicate/orange
	name = "Orange Space Suit"
	icon_state = "syndicate-orange"
	item_state = "syndicate-orange"

/obj/item/clothing/suit/space/syndicate/orange/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/space/syndicate/orange/get_ru_names()
	return alist(
		NOMINATIVE = "оранжевый скафандр",
		GENITIVE = "оранжевого скафандра",
		DATIVE = "оранжевому скафандру",
		ACCUSATIVE = "оранжевый скафандр",
		INSTRUMENTAL = "оранжевым скафандром",
		PREPOSITIONAL = "оранжевом скафандре",
	)

//Blue syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/blue
	name = "Blue Space Helmet"
	icon_state = "syndicate-helm-blue"
	item_state = "syndicate-helm-blue"

/obj/item/clothing/head/helmet/space/syndicate/blue/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/helmet/space/syndicate/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий космический шлем",
		GENITIVE = "синего космического шлема",
		DATIVE = "синему космическому шлему",
		ACCUSATIVE = "синий космический шлем",
		INSTRUMENTAL = "синим космическим шлемом",
		PREPOSITIONAL = "синем космическом шлеме",
	)

/obj/item/clothing/suit/space/syndicate/blue
	name = "Blue Space Suit"
	icon_state = "syndicate-blue"
	item_state = "syndicate-blue"

/obj/item/clothing/suit/space/syndicate/blue/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/space/syndicate/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий скафандр",
		GENITIVE = "синего скафандра",
		DATIVE = "синему скафандру",
		ACCUSATIVE = "синий скафандр",
		INSTRUMENTAL = "синим скафандром",
		PREPOSITIONAL = "синем скафандре",
	)

//Black syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black
	name = "Black Space Helmet"
	icon_state = "syndicate-helm-black"
	item_state = "syndicate-helm-black"

/obj/item/clothing/head/helmet/space/syndicate/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный космический шлем",
		GENITIVE = "чёрного космического шлема",
		DATIVE = "чёрному космическому шлему",
		ACCUSATIVE = "чёрный космический шлем",
		INSTRUMENTAL = "чёрным космическим шлемом",
		PREPOSITIONAL = "чёрном космическом шлеме",
	)

/obj/item/clothing/head/helmet/space/syndicate/black/strike
	name = "Syndicate Strike Team commando helmet"
	desc = "Тяжёлое бронированное снаряжение чёрного цвета, выдаваемое только высокопоставленным оперативникам Синдиката."
	armor = list(melee = 80, bullet = 80, laser = 50, energy = 50, bomb = 100, bio = 100, fire = 100, acid = 100) //Matches DS gear.
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF

/obj/item/clothing/head/helmet/space/syndicate/black/strike/get_ru_names()
	return alist(
		NOMINATIVE = "космический шлем бойца ударного отряда Синдиката",
		GENITIVE = "космического шлема бойца ударного отряда Синдиката",
		DATIVE = "космическому шлему бойца ударного отряда Синдиката",
		ACCUSATIVE = "космический шлем бойца ударного отряда Синдиката",
		INSTRUMENTAL = "космическим шлемом бойца ударного отряда Синдиката",
		PREPOSITIONAL = "космическом шлеме бойца ударного отряда Синдиката",
	)

/obj/item/clothing/suit/space/syndicate/black
	name = "Black Space Suit"
	icon_state = "syndicate-black"
	item_state = "syndicate-black"

/obj/item/clothing/suit/space/syndicate/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный скафандр",
		GENITIVE = "чёрного скафандра",
		DATIVE = "чёрному скафандру",
		ACCUSATIVE = "чёрный скафандр",
		INSTRUMENTAL = "чёрным скафандром",
		PREPOSITIONAL = "чёрном скафандре",
	)

/obj/item/clothing/suit/space/syndicate/black/strike
	name = "Syndicate Strike Team commando space suit"
	desc = "Тяжёлое бронированное снаряжение чёрного цвета, выдаваемое только высокопоставленным оперативникам Синдиката."
	armor = list(melee = 80, bullet = 80, laser = 50, energy = 50, bomb = 100, bio = 100, fire = 100, acid = 100) //Matches DS gear.
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF

/obj/item/clothing/suit/space/syndicate/black/strike/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр бойца ударного отряда Синдиката",
		GENITIVE = "скафандра бойца ударного отряда Синдиката",
		DATIVE = "скафандру бойца ударного отряда Синдиката",
		ACCUSATIVE = "скафандр бойца ударного отряда Синдиката",
		INSTRUMENTAL = "скафандром бойца ударного отряда Синдиката",
		PREPOSITIONAL = "скафандре бойца ударного отряда Синдиката",
	)

//Black-green syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/green
	icon_state = "syndicate-helm-black-green"
	item_state = "syndicate-helm-black-green"

/obj/item/clothing/suit/space/syndicate/black/green
	name = "Black and Green Space Suit"
	icon_state = "syndicate-black-green"
	item_state = "syndicate-black-green"

/obj/item/clothing/suit/space/syndicate/black/green/get_ru_names()
	return alist(
		NOMINATIVE = "чёрно-зелёный скафандр",
		GENITIVE = "чёрно-зелёного скафандра",
		DATIVE = "чёрно-зелёному скафандру",
		ACCUSATIVE = "чёрно-зелёный скафандр",
		INSTRUMENTAL = "чёрно-зелёным скафандром",
		PREPOSITIONAL = "чёрно-зелёном скафандре",
	)

//Black-blue syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/blue
	icon_state = "syndicate-helm-black-blue"
	item_state = "syndicate-helm-black-blue"

/obj/item/clothing/suit/space/syndicate/black/blue
	name = "Black and Blue Space Suit"
	icon_state = "syndicate-black-blue"
	item_state = "syndicate-black-blue"

/obj/item/clothing/suit/space/syndicate/black/blue/get_ru_names()
	return alist(
		NOMINATIVE = "чёрно-синий скафандр",
		GENITIVE = "чёрно-синего скафандра",
		DATIVE = "чёрно-синему скафандру",
		ACCUSATIVE = "чёрно-синий скафандр",
		INSTRUMENTAL = "чёрно-синим скафандром",
		PREPOSITIONAL = "чёрно-синем скафандре",
	)

//Black medical syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/med
	icon_state = "syndicate-helm-black-med"

/obj/item/clothing/suit/space/syndicate/black/med
	name = "Green Space Suit"
	icon_state = "syndicate-black-med"

/obj/item/clothing/suit/space/syndicate/black/med/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный скафандр",
		GENITIVE = "зелёного скафандра",
		DATIVE = "зелёному скафандру",
		ACCUSATIVE = "зелёный скафандр",
		INSTRUMENTAL = "зелёным скафандром",
		PREPOSITIONAL = "зелёном скафандре",
	)

//Black-orange syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/orange
	icon_state = "syndicate-helm-black-orange"

/obj/item/clothing/suit/space/syndicate/black/orange
	name = "Black and Orange Space Suit"
	icon_state = "syndicate-black-orange"

/obj/item/clothing/suit/space/syndicate/black/orange/get_ru_names()
	return alist(
		NOMINATIVE = "чёрно-оранжевый скафандр",
		GENITIVE = "чёрно-оранжевого скафандра",
		DATIVE = "чёрно-оранжевому скафандру",
		ACCUSATIVE = "чёрно-оранжевый скафандр",
		INSTRUMENTAL = "чёрно-оранжевым скафандром",
		PREPOSITIONAL = "чёрно-оранжевом скафандре",
	)

//Black-red syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/red
	icon_state = "syndicate-helm-black-red"
	item_state = "syndicate-helm-black-red"

/obj/item/clothing/head/helmet/space/syndicate/black/red/strike
	name = "Syndicate Strike Team leader helmet"
	desc = "Тяжёлое бронированное чёрно-красное снаряжение, выдаваемое элитным оперативникам Синдиката. Выглядит особенно устрашающе."
	armor = list(melee = 80, bullet = 80, laser = 50, energy = 50, bomb = 100, bio = 100, fire = 100, acid = 100) //Matches DS gear.
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF

/obj/item/clothing/head/helmet/space/syndicate/black/red/strike/get_ru_names()
	return alist(
		NOMINATIVE = "космический шлем командира ударного отряда Синдиката",
		GENITIVE = "космического шлема командира ударного отряда Синдиката",
		DATIVE = "космическому шлему командира ударного отряда Синдиката",
		ACCUSATIVE = "космический шлем командира ударного отряда Синдиката",
		INSTRUMENTAL = "космическим шлемом командира ударного отряда Синдиката",
		PREPOSITIONAL = "космическом шлеме командира ударного отряда Синдиката",
	)

/obj/item/clothing/suit/space/syndicate/black/red
	name = "Black and Red Space Suit"
	icon_state = "syndicate-black-red"
	item_state = "syndicate-black-red"

/obj/item/clothing/suit/space/syndicate/black/red/get_ru_names()
	return alist(
		NOMINATIVE = "чёрно-красный скафандр",
		GENITIVE = "чёрно-красного скафандра",
		DATIVE = "чёрно-красному скафандру",
		ACCUSATIVE = "чёрно-красный скафандр",
		INSTRUMENTAL = "чёрно-красным скафандром",
		PREPOSITIONAL = "чёрно-красном скафандре",
	)

/obj/item/clothing/suit/space/syndicate/black/red/strike
	name = "Syndicate Strike Team leader space suit"
	desc = "Тяжёлое бронированное чёрно-красное снаряжение, выдаваемое элитным оперативникам Синдиката. Выглядит особенно устрашающе."
	armor = list(melee = 80, bullet = 80, laser = 50, energy = 50, bomb = 100, bio = 100, fire = 100, acid = 100) //Matches DS gear.
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = ACID_PROOF

/obj/item/clothing/suit/space/syndicate/black/red/strike/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр командира ударного отряда Синдиката",
		GENITIVE = "скафандра командира ударного отряда Синдиката",
		DATIVE = "скафандру командира ударного отряда Синдиката",
		ACCUSATIVE = "скафандр командира ударного отряда Синдиката",
		INSTRUMENTAL = "скафандром командира ударного отряда Синдиката",
		PREPOSITIONAL = "скафандре командира ударного отряда Синдиката",
	)

//Black with yellow/red engineering syndicate space suit
/obj/item/clothing/head/helmet/space/syndicate/black/engie
	icon_state = "syndicate-helm-black-engie"

/obj/item/clothing/head/helmet/space/syndicate/black/engie/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/space/syndicate/black/engie
	name = "Black Engineering Space Suit"
	icon_state = "syndicate-black-engie"

/obj/item/clothing/suit/space/syndicate/black/engie/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/space/syndicate/black/engie/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный инженерный скафандр",
		GENITIVE = "чёрного инженерного скафандра",
		DATIVE = "чёрному инженерному скафандру",
		ACCUSATIVE = "чёрный инженерный скафандр",
		INSTRUMENTAL = "чёрным инженерным скафандром",
		PREPOSITIONAL = "чёрном инженерном скафандре",
	)

/obj/item/clothing/head/helmet/space/syndicate/contractor
	name = "contractor helmet"
	desc = "Специализированное чёрно-золотое снаряжение, более компактное, чем стандартное снаряжение Синдиката. Сжимается до очень малых размеров."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "syndicate-helm-contractor"
	item_state = "syndicate-helm-contractor"
	has_visor = TRUE

/obj/item/clothing/head/helmet/space/syndicate/contractor/get_ru_names()
	return alist(
		NOMINATIVE = "космический шлем контрактника",
		GENITIVE = "космического шлема контрактника",
		DATIVE = "космическому шлему контрактника",
		ACCUSATIVE = "космический шлем контрактника",
		INSTRUMENTAL = "космическим шлемом контрактника",
		PREPOSITIONAL = "космическом шлеме контрактника",
	)

/obj/item/clothing/suit/space/syndicate/contractor
	name = "contractor space suit"
	desc = "Специализированное чёрно-золотое снаряжение, более компактное, чем стандартное снаряжение Синдиката. Обладает повышенной подвижностью."
	slowdown = 0
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "syndicate-contractor"
	item_state = "syndicate-contractor"

/obj/item/clothing/suit/space/syndicate/contractor/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр контрактника",
		GENITIVE = "скафандра контрактника",
		DATIVE = "скафандру контрактника",
		ACCUSATIVE = "скафандр контрактника",
		INSTRUMENTAL = "скафандром контрактника",
		PREPOSITIONAL = "скафандре контрактника",
	)
