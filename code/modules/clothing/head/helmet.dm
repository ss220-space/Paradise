/obj/item/clothing/head/helmet
	name = "helmet"
	desc = "Стандартное снаряжение службы безопасности. Защищает голову от ударов."
	icon_state = "helmet_sec"
	w_class = WEIGHT_CLASS_NORMAL
	item_flags = BANGPROTECT_MINOR
	flags_cover = HEADCOVERSEYES
	item_state = "helmet_sec"
	armor = list(MELEE = 35, BULLET = 30, LASER = 30,ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 50, ACID = 50)
	clothing_flags = parent_type::clothing_flags|STACKABLE_HELMET_EXEMPT
	flags_inv = HIDEHEADSETS|HIDEGLASSES
	cold_protection = HEAD
	min_cold_protection_temperature = HELMET_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = HELMET_MAX_TEMP_PROTECT
	strip_delay = 60
	dog_fashion = /datum/dog_fashion/head/helmet
	pickup_sound = 'sound/items/handling/pickup/helmet_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/helmet_drop.ogg'
	undyeable = TRUE
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)
	visor_toggle_up_sound = SFX_VISOR_UP
	visor_toggle_down_sound = SFX_VISOR_DOWN

/obj/item/clothing/head/helmet/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем",
		GENITIVE = "шлема",
		DATIVE = "шлему",
		ACCUSATIVE = "шлем",
		INSTRUMENTAL = "шлемом",
		PREPOSITIONAL = "шлеме",
	)

/obj/item/clothing/head/helmet/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins)

/obj/item/clothing/head/helmet/adjust_headgear(mob/user)
	. = ..()
	if(.)
		clothing_flags ^= visor_flags
		flags_inv ^= visor_flags_inv
		flags_inv_transparent ^= visor_flags_inv_transparent

/obj/item/clothing/head/helmet/detective
	name = "olive helmet"
	desc = "Стандартный шлем службы безопасности оливкового цвета."
	icon_state = "dechelmet"
	item_state = "dechelmet"
	flags_inv = HIDEHEADSETS
	flags_cover = null
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/detective/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/detective::name)
		return alist()
	return alist(
		NOMINATIVE = "оливковый шлем",
		GENITIVE = "оливкового шлема",
		DATIVE = "оливковому шлему",
		ACCUSATIVE = "оливковый шлем",
		INSTRUMENTAL = "оливковым шлемом",
		PREPOSITIONAL = "оливковом шлеме",
	)

/obj/item/clothing/head/helmet/visor
	name = "visor helmet"
	desc = "Шлем со встроенным визором. Похоже, визор ничего не делает, но выглядит эффектно!"
	icon_state = "helmetgoggles"

/obj/item/clothing/head/helmet/visor/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/visor::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем с визором",
		GENITIVE = "шлема с визором",
		DATIVE = "шлему с визором",
		ACCUSATIVE = "шлем с визором",
		INSTRUMENTAL = "шлемом с визором",
		PREPOSITIONAL = "шлеме с визором",
	)

/obj/item/clothing/head/helmet/thermal
	name = "thermal visor helmet"
	desc = "Шлем со встроенным тепловизором."
	icon_state = "helmetthermals"
	vision_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE

/obj/item/clothing/head/helmet/thermal/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/thermal::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем с тепловизионным визором",
		GENITIVE = "шлема с тепловизионным визором",
		DATIVE = "шлему с тепловизионным визором",
		ACCUSATIVE = "шлем с тепловизионным визором",
		INSTRUMENTAL = "шлемом с тепловизионным визором",
		PREPOSITIONAL = "шлеме с тепловизионным визором",
	)

/obj/item/clothing/head/helmet/meson
	name = "meson visor helmet"
	desc = "Шлем со встроенным мезонным сканером."
	icon_state = "helmetmesons"

/obj/item/clothing/head/helmet/meson/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/meson::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем с мезонным визором",
		GENITIVE = "шлема с мезонным визором",
		DATIVE = "шлему с мезонным визором",
		ACCUSATIVE = "шлем с мезонным визором",
		INSTRUMENTAL = "шлемом с мезонным визором",
		PREPOSITIONAL = "шлеме с мезонным визором",
	)

/obj/item/clothing/head/helmet/meson/equipped(mob/user, slot, initial)
	. = ..()
	if(slot == ITEM_SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_MESON_VISION, UNIQUE_TRAIT_SOURCE(src))

/obj/item/clothing/head/helmet/meson/dropped(mob/user)
	. = ..()
	if(user)
		REMOVE_TRAIT(user, TRAIT_MESON_VISION, UNIQUE_TRAIT_SOURCE(src))

/obj/item/clothing/head/helmet/material
	name = "material visor helmet"
	desc = "Шлем со встроенным сканером материалов."
	icon_state = "helmetmaterials"
	item_state = "helmetmaterials"
	vision_flags = SEE_OBJS

/obj/item/clothing/head/helmet/material/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/material::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем с визором анализа материалов",
		GENITIVE = "шлема с визором анализа материалов",
		DATIVE = "шлему с визором анализа материалов",
		ACCUSATIVE = "шлем с визором анализа материалов",
		INSTRUMENTAL = "шлемом с визором анализа материалов",
		PREPOSITIONAL = "шлеме с визором анализа материалов",
	)

/obj/item/clothing/head/helmet/night
	name = "night-vision helmet"
	desc = "Шлем со встроенными очками ночного видения."
	icon_state = "helmetNVG"
	see_in_dark = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE //don't render darkness while wearing these

/obj/item/clothing/head/helmet/night/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/night::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем ночного видения",
		GENITIVE = "шлема ночного видения",
		DATIVE = "шлему ночного видения",
		ACCUSATIVE = "шлем ночного видения",
		INSTRUMENTAL = "шлемом ночного видения",
		PREPOSITIONAL = "шлеме ночного видения",
	)

/obj/item/clothing/head/helmet/alt
	name = "bulletproof helmet"
	desc = "Пулестойкий шлем, обеспечивающий повышенную защиту от обычных боеприпасов и частичную защиту от взрывов."
	icon_state = "bullethelmet"
	item_state = "bullethelmet"
	armor = list(MELEE = 15, BULLET = 45, LASER = 10, ENERGY = 10, BOMB = 40, BIO = 0, FIRE = 50, ACID = 50)
	dog_fashion = null
	flags_inv = parent_type::flags_inv|HIDEMASK|HIDEHAIR
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	flash_protect = FLASH_PROTECTION_FLASH
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
	)

/obj/item/clothing/head/helmet/alt/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/alt::name)
		return alist()
	return alist(
		NOMINATIVE = "пулестойкий шлем",
		GENITIVE = "пулестойкого шлема",
		DATIVE = "пулестойкому шлему",
		ACCUSATIVE = "пулестойкий шлем",
		INSTRUMENTAL = "пулестойким шлемом",
		PREPOSITIONAL = "пулестойком шлеме",
	)

/obj/item/clothing/head/helmet/riot
	name = "riot helmet"
	desc = "Шлем, специально разработанный для защиты от атак в ближнем бою."
	icon_state = "riot"
	item_state = "helmet"
	armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 0, FIRE = 80, ACID = 80)
	flags_inv = HIDEHEADSETS
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	strip_delay = 80
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/riot::name)
		return alist()
	return alist(
		NOMINATIVE = "противоударный шлем",
		GENITIVE = "противоударного шлема",
		DATIVE = "противоударному шлему",
		ACCUSATIVE = "противоударный шлем",
		INSTRUMENTAL = "противоударным шлемом",
		PREPOSITIONAL = "противоударном шлеме",
	)

/obj/item/clothing/head/helmet/riot/knight
	name = "medieval helmet"
	desc = "Классический металлический шлем."
	icon_state = "knight_green"
	item_state = "knight_green"
	item_flags = NONE
	flags_inv = parent_type::flags_inv|HIDEMASK|HIDEHAIR|HIDENAME
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/knight/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/riot/knight::name)
		return alist()
	return alist(
		NOMINATIVE = "средневековый шлем",
		GENITIVE = "средневекового шлема",
		DATIVE = "средневековому шлему",
		ACCUSATIVE = "средневековый шлем",
		INSTRUMENTAL = "средневековым шлемом",
		PREPOSITIONAL = "средневековом шлеме",
	)

/obj/item/clothing/head/helmet/justice
	name = "helmet of justice"
	desc = "У-И-У! У-И-У! У-И-У!"
	icon_state = "justice"
	toggle_on_message = "You turn off the lights on"
	toggle_off_message = "You turn on the lights on"
	can_toggle = TRUE
	toggle_cooldown = 20
	active_sound = 'sound/items/weeoo1.ogg'
	active_sound_volume = 50
	dog_fashion = null

/obj/item/clothing/head/helmet/justice/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/justice::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем правосудия",
		GENITIVE = "шлема правосудия",
		DATIVE = "шлему правосудия",
		ACCUSATIVE = "шлем правосудия",
		INSTRUMENTAL = "шлемом правосудия",
		PREPOSITIONAL = "шлеме правосудия",
	)

/obj/item/clothing/head/helmet/justice/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить фонарь шлема")

/obj/item/clothing/head/helmet/justice/escape
	name = "alarm helmet"
	desc = "У-И-У! У-И-У! ОСТАНОВИТЕ ЭТУ ОБЕЗЬЯНУ! У-И-У!"
	icon_state = "justice2"
	toggle_on_message = "You turn off the light on"
	toggle_off_message = "You turn on the light on"

/obj/item/clothing/head/helmet/justice/escape/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/justice/escape::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем с сиреной",
		GENITIVE = "шлема с сиреной",
		DATIVE = "шлему с сиреной",
		ACCUSATIVE = "шлем с сиреной",
		INSTRUMENTAL = "шлемом с сиреной",
		PREPOSITIONAL = "шлеме с сиреной",
	)

/obj/item/clothing/head/helmet/swat
	name = "SWAT helmet"
	desc = "Такие шлемы часто используют хорошо обученные бойцы SWAT."
	icon_state = "swat"
	item_state = "swat"
	armor = list(MELEE = 40, BULLET = 30, LASER = 30,ENERGY = 30, BOMB = 50, BIO = 90, FIRE = 50, ACID = 50)
	item_flags = NONE
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
	strip_delay = 80
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/helmet/swat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/swat::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем SWAT",
		GENITIVE = "шлема SWAT",
		DATIVE = "шлему SWAT",
		ACCUSATIVE = "шлем SWAT",
		INSTRUMENTAL = "шлемом SWAT",
		PREPOSITIONAL = "шлеме SWAT",
	)

/obj/item/clothing/head/helmet/swat/syndicate
	name = "blood-red helmet"
	desc = "Прочный шлем, пригодный для работы в космосе. Отсутствие визора позволяет носить под ним очки. Собственность мародёров Горлекса."
	icon_state = "helmetsyndi"
	item_state = "helmet"

/obj/item/clothing/head/helmet/swat/syndicate/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/swat/syndicate::name)
		return alist()
	return alist(
		NOMINATIVE = "кроваво-красный шлем",
		GENITIVE = "кроваво-красного шлема",
		DATIVE = "кроваво-красному шлему",
		ACCUSATIVE = "кроваво-красный шлем",
		INSTRUMENTAL = "кроваво-красным шлемом",
		PREPOSITIONAL = "кроваво-красном шлеме",
	)

/obj/item/clothing/head/helmet/thunderdome
	name = "Thunderdome helmet"
	desc = "<i>Да начнётся битва!</i>"
	icon_state = "thunderdome"
	item_state = "thunderdome"
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 90, ACID = 90)
	item_flags = NONE
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
	strip_delay = 80
	dog_fashion = null

/obj/item/clothing/head/helmet/thunderdome/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/thunderdome::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем Тандердома",
		GENITIVE = "шлема Тандердома",
		DATIVE = "шлему Тандердома",
		ACCUSATIVE = "шлем Тандердома",
		INSTRUMENTAL = "шлемом Тандердома",
		PREPOSITIONAL = "шлеме Тандердома",
	)

/obj/item/clothing/head/helmet/roman
	name = "roman helmet"
	desc = "Древний шлем из бронзы и кожи."
	armor = list(MELEE = 25, BULLET = 0, LASER = 25, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 100, ACID = 50)
	item_flags = NONE
	resistance_flags = FIRE_PROOF
	icon_state = "roman"
	item_state = "roman"
	strip_delay = 100
	dog_fashion = null

/obj/item/clothing/head/helmet/roman/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/head/helmet/roman/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/roman::name)
		return ..()
	return alist(
		NOMINATIVE = "шлем римлянина",
		GENITIVE = "шлема римлянина",
		DATIVE = "шлему римлянина",
		ACCUSATIVE = "шлем римлянина",
		INSTRUMENTAL = "шлемом римлянина",
		PREPOSITIONAL = "шлеме римлянина",
	)

/obj/item/clothing/head/helmet/roman/fake
	desc = "Имитация древнего шлема из пластика и кожи."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 0, fire = 0, acid = 0)

/obj/item/clothing/head/helmet/roman/legionaire
	name = "roman legionaire helmet"
	desc = "Древний шлем из бронзы и кожи с красным гребнем."
	icon_state = "roman_c"
	item_state = "roman_c"

/obj/item/clothing/head/helmet/roman/legionaire/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/roman/legionaire::name)
		return ..()
	return alist(
		NOMINATIVE = "шлем легионера",
		GENITIVE = "шлема легионера",
		DATIVE = "шлему легионера",
		ACCUSATIVE = "шлем легионера",
		INSTRUMENTAL = "шлемом легионера",
		PREPOSITIONAL = "шлеме легионера",
	)

/obj/item/clothing/head/helmet/roman/legionaire/fake
	desc = "Имитация древнего шлема из пластика и кожи с красным гребнем."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 0, fire = 0, acid = 0)

/obj/item/clothing/head/helmet/gladiator
	name = "gladiator helmet"
	desc = "Славься, император, идущие на смерть приветствуют тебя."
	icon_state = "gladiator"
	item_state = "gladiator"
	item_flags = NONE
	flags_inv = parent_type::flags_inv|HIDEMASK|HIDEHAIR
	toggle_on_message = "You attach the face shield to the"
	toggle_off_message = "You remove the face shield from the"
	can_toggle = TRUE
	toggle_cooldown = 20
	toggle_sound = 'sound/items/zippoclose.ogg'
	dog_fashion = null

/obj/item/clothing/head/helmet/gladiator/get_ru_names()
	return alist(
		NOMINATIVE = "шлем гладиатора",
		GENITIVE = "шлема гладиатора",
		DATIVE = "шлему гладиатора",
		ACCUSATIVE = "шлем гладиатора",
		INSTRUMENTAL = "шлемом гладиатора",
		PREPOSITIONAL = "шлеме гладиатора",
	)

/obj/item/clothing/head/helmet/gladiator/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить режим костюма")

/obj/item/clothing/head/helmet/redtaghelm
	name = "red laser tag helmet"
	desc = "Они сами выбрали свою судьбу."
	icon_state = "redtaghelm"
	item_state = "redtaghelm"
	armor = list(MELEE = 15, BULLET = 10, LASER = 20,ENERGY = 10, BOMB = 20, BIO = 0, FIRE = 0, ACID = 50)
	item_flags = NONE
	// Offer about the same protection as a hardhat.
	dog_fashion = null

/obj/item/clothing/head/helmet/redtaghelm/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/redtaghelm::name)
		return alist()
	return alist(
		NOMINATIVE = "красный шлем для лазертага",
		GENITIVE = "красного шлема для лазертага",
		DATIVE = "красному шлему для лазертага",
		ACCUSATIVE = "красный шлем для лазертага",
		INSTRUMENTAL = "красным шлемом для лазертага",
		PREPOSITIONAL = "красном шлеме для лазертага",
	)

/obj/item/clothing/head/helmet/bluetaghelm
	name = "blue laser tag helmet"
	desc = "Им понадобится больше бойцов."
	icon_state = "bluetaghelm"
	item_state = "bluetaghelm"
	armor = list(MELEE = 15, BULLET = 10, LASER = 20,ENERGY = 10, BOMB = 20, BIO = 0, FIRE = 0, ACID = 50)
	item_flags = NONE
	// Offer about the same protection as a hardhat.
	dog_fashion = null

/obj/item/clothing/head/helmet/bluetaghelm/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/bluetaghelm::name)
		return alist()
	return alist(
		NOMINATIVE = "синий шлем для лазертага",
		GENITIVE = "синего шлема для лазертага",
		DATIVE = "синему шлему для лазертага",
		ACCUSATIVE = "синий шлем для лазертага",
		INSTRUMENTAL = "синим шлемом для лазертага",
		PREPOSITIONAL = "синем шлеме для лазертага",
	)

/obj/item/clothing/head/blob
	name = "blob hat"
	gender = FEMALE
	desc = "Коллекционная шапка, которую раздавали на последнем семейном слёте блобов."
	icon_state = "blobhat"
	item_state = "blobhat"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/blob/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/blob::name)
		return alist()
	return alist(
		NOMINATIVE = "шапка блоба",
		GENITIVE = "шапки блоба",
		DATIVE = "шапке блоба",
		ACCUSATIVE = "шапку блоба",
		INSTRUMENTAL = "шапкой блоба",
		PREPOSITIONAL = "шапке блоба",
	)

/obj/item/clothing/head/helmet/riot/knight/blue
	icon_state = "knight_blue"
	item_state = "knight_blue"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/knight/yellow
	icon_state = "knight_yellow"
	item_state = "knight_yellow"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/knight/red
	icon_state = "knight_red"
	item_state = "knight_red"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/knight/templar
	name = "crusader helmet"
	desc = "Так хочет Бог."
	icon_state = "knight_templar"
	item_state = "knight_templar"
	armor = list(MELEE = 10, BULLET = 10, LASER = 5, ENERGY = 5, BOMB = 5, BIO = 5, FIRE = 80, ACID = 80)
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/riot/knight/templar/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/riot/knight/templar::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем крестоносца",
		GENITIVE = "шлема крестоносца",
		DATIVE = "шлему крестоносца",
		ACCUSATIVE = "шлем крестоносца",
		INSTRUMENTAL = "шлемом крестоносца",
		PREPOSITIONAL = "шлеме крестоносца",
	)

/obj/item/clothing/head/helmet/skull
	name = "skull helmet"
	desc = "Этот шлем, который выглядит устрашающе и походит на племенной, кажется не очень удобным."
	flags_inv = parent_type::flags_inv|HIDEMASK|HIDENAME
	armor = list(MELEE = 25, BULLET = 15, LASER = 15, ENERGY = 10, BOMB = 20, BIO = 0, FIRE = 25, ACID = 25)
	icon_state = "skull"
	item_state = "skull"
	strip_delay = 100
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/skull/get_ru_names()
	return alist(
		NOMINATIVE = "костяной шлем",
		GENITIVE = "костяного шлема",
		DATIVE = "костяному шлему",
		ACCUSATIVE = "костяной шлем",
		INSTRUMENTAL = "костяным шлемом",
		PREPOSITIONAL = "костяном шлеме",
	)

/obj/item/clothing/head/helmet/skull/Yorick
	name = "Йорик"
	desc = "Бедный Йорик..."
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/skull/Yorick/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/skull/Yorick::name)
		return alist()
	return alist(
		NOMINATIVE = "Йорик",
		GENITIVE = "Йорика",
		DATIVE = "Йорику",
		ACCUSATIVE = "Йорика",
		INSTRUMENTAL = "Йориком",
		PREPOSITIONAL = "Йорике",
	)

/obj/item/clothing/head/helmet/durathread
	name = "durathread helmet"
	desc = "Шлем из дюраткани и кожи."
	icon_state = "durathread"
	item_state = "durathread"
	armor = list(MELEE = 20, BULLET = 10, LASER = 30, ENERGY = 5, BOMB = 15, BIO = 0, FIRE = 40, ACID = 50)

/obj/item/clothing/head/helmet/durathread/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/durathread::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем из дюраткани",
		GENITIVE = "шлема из дюраткани",
		DATIVE = "шлему из дюраткани",
		ACCUSATIVE = "шлем из дюраткани",
		INSTRUMENTAL = "шлемом из дюраткани",
		PREPOSITIONAL = "шлеме из дюраткани",
	)

/obj/item/clothing/head/helmet/ert
	item_flags = NONE
	flags_inv = parent_type::flags_inv|HIDEHAIR

//Commander
/obj/item/clothing/head/helmet/ert/command
	name = "emergency response team commander helmet"
	desc = "Шлем командира ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с синими элементами."
	icon_state = "erthelmet_cmd"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/helmet/ert/command/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/command::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем командира ОБР",
		GENITIVE = "шлема командира ОБР",
		DATIVE = "шлему командира ОБР",
		ACCUSATIVE = "шлем командира ОБР",
		INSTRUMENTAL = "шлемом командира ОБР",
		PREPOSITIONAL = "шлеме командира ОБР",
	)

//Security
/obj/item/clothing/head/helmet/ert/security
	name = "emergency response team security helmet"
	desc = "Шлем бойца ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с красными элементами."
	icon_state = "erthelmet_sec"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/helmet/ert/security/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/security::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем бойца ОБР",
		GENITIVE = "шлема бойца ОБР",
		DATIVE = "шлему бойца ОБР",
		ACCUSATIVE = "шлем бойца ОБР",
		INSTRUMENTAL = "шлемом бойца ОБР",
		PREPOSITIONAL = "шлеме бойца ОБР",
	)

/obj/item/clothing/head/helmet/ert/security/paranormal
	name = "paranormal emergency response team helmet"
	desc = "Шлем бойца паранормального ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с символикой крестоносцев."
	icon_state = "knight_templar"
	item_state = "knight_templar"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/ert/security/paranormal/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/security/paranormal::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем бойца паранормального ОБР",
		GENITIVE = "шлема бойца паранормального ОБР",
		DATIVE = "шлему бойца паранормального ОБР",
		ACCUSATIVE = "шлем бойца паранормального ОБР",
		INSTRUMENTAL = "шлемом бойца паранормального ОБР",
		PREPOSITIONAL = "шлеме бойца паранормального ОБР",
	)

//Engineer
/obj/item/clothing/head/helmet/ert/engineer
	name = "emergency response team engineer helmet"
	desc = "Шлем инженера ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с оранжевыми элементами."
	icon_state = "erthelmet_eng"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/helmet/ert/engineer/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/engineer::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем инженера ОБР",
		GENITIVE = "шлема инженера ОБР",
		DATIVE = "шлему инженера ОБР",
		ACCUSATIVE = "шлем инженера ОБР",
		INSTRUMENTAL = "шлемом инженера ОБР",
		PREPOSITIONAL = "шлеме инженера ОБР",
	)

//Medical
/obj/item/clothing/head/helmet/ert/medical
	name = "emergency response team medical helmet"
	desc = "Шлем медика ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с красными и белыми элементами."
	icon_state = "erthelmet_med"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/helmet/ert/medical/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/medical::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем медика ОБР",
		GENITIVE = "шлема медика ОБР",
		DATIVE = "шлему медика ОБР",
		ACCUSATIVE = "шлем медика ОБР",
		INSTRUMENTAL = "шлемом медика ОБР",
		PREPOSITIONAL = "шлеме медика ОБР",
	)

//Janitorial
/obj/item/clothing/head/helmet/ert/janitor
	name = "emergency response team janitor helmet"
	desc = "Шлем уборщика ОБР корпорации \"Нанотрейзен\" для работы в атмосфере станции, с красными и белыми элементами."
	icon_state = "erthelmet_jan"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/head/helmet/ert/janitor/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/ert/janitor::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем уборщика ОБР",
		GENITIVE = "шлема уборщика ОБР",
		DATIVE = "шлему уборщика ОБР",
		ACCUSATIVE = "шлем уборщика ОБР",
		INSTRUMENTAL = "шлемом уборщика ОБР",
		PREPOSITIONAL = "шлеме уборщика ОБР",
	)

/obj/item/clothing/head/helmet/buckhelm
	name = "buckhelm"
	desc = "Самодельный шлем из ведра. Теперь Вы можете назвать себя рыцарем швабры и мыла."
	icon_state = "buckhelm"
	item_state = "buckhelm"
	flags_inv = HIDEHEADSETS
	resistance_flags = FIRE_PROOF
	armor = list(MELEE = 8, BULLET = 5, LASER = 5, ENERGY = 30, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	strip_delay = 7 SECONDS
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/head.dmi',
		SPECIES_MOTH = 'icons/mob/clothing/species/nian/helmet.dmi',
		SPECIES_MACHINEPERSON = 'icons/mob/clothing/species/machine/helmet.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/helmet/buckhelm/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/buckhelm::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем из ведра",
		GENITIVE = "шлема из ведра",
		DATIVE = "шлему из ведра",
		ACCUSATIVE = "шлем из ведра",
		INSTRUMENTAL = "шлемом из ведра",
		PREPOSITIONAL = "шлеме из ведра",
	)

//Dredd
/obj/item/clothing/head/helmet/street_judge
	name = "Judge's helmet"
	desc = "Головной убор службы безопасности для любителей театральных эффектов. В ситуации с заложниками его ношение только ухудшит положение."
	icon_state = "streetjudge_helmet"
	see_in_dark = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/helmet/street_judge/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/street_judge::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем судьи",
		GENITIVE = "шлема судьи",
		DATIVE = "шлему судьи",
		ACCUSATIVE = "шлем судьи",
		INSTRUMENTAL = "шлемом судьи",
		PREPOSITIONAL = "шлеме судьи",
	)

/obj/item/clothing/head/helmet/lightweighthelmet
	name = "lightweight helmet"
	icon_state = "lightweighthelmet"
	item_state = "lightweighthelmet"
	flags_inv = HIDEHEADSETS|HIDEHAIR
	item_flags = NONE
	flags_cover = NONE
	dog_fashion = null
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/helmet/lightweighthelmet/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/lightweighthelmet::name)
		return alist()
	return alist(
		NOMINATIVE = "облегчённый шлем",
		GENITIVE = "облегчённого шлема",
		DATIVE = "облегчённому шлему",
		ACCUSATIVE = "облегчённый шлем",
		INSTRUMENTAL = "облегчённым шлемом",
		PREPOSITIONAL = "облегчённом шлеме",
	)

/obj/item/clothing/head/helmet/biker
	name = "Motorcycle helmet"
	desc = "Самый обычный мотоциклетный шлем."
	armor = list(MELEE = 35, BULLET = 10, LASER = 10, ENERGY = 30, BOMB = 10, BIO = 0, FIRE = 30, ACID = 0)
	icon_state = "biker"
	item_state = "biker"
	flash_protect = FLASH_PROTECTION_FLASH
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDEHAIR
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	color = "#161515"
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	species_restricted = list(SPECIES_HUMAN, SPECIES_SLIMEPERSON, SPECIES_SKELETON, SPECIES_NUCLEATION, SPECIES_MACHINEPERSON, SPECIES_DIONA, SPECIES_SHADOW_BASIC, SPECIES_MONKEY)

/obj/item/clothing/head/helmet/biker/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/head/helmet/biker/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/head/helmet/biker/update_overlays()
	. = ..()
	var/mutable_appearance/biker_overlay = mutable_appearance(icon='icons/obj/clothing/hats.dmi', icon_state = "biker_overlay")
	. += biker_overlay

/obj/item/clothing/head/helmet/biker/get_ru_names()
	return alist(
		NOMINATIVE = "мотоциклетный шлем",
		GENITIVE = "мотоциклетного шлема",
		DATIVE = "мотоциклетному шлему",
		ACCUSATIVE = "мотоциклетный шлем",
		INSTRUMENTAL = "мотоциклетным шлемом",
		PREPOSITIONAL = "мотоциклетном шлеме",
	)
