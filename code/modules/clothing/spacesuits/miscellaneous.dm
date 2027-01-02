	//Captain's space suit, not hardsuits because no flashlight!
/obj/item/clothing/head/helmet/space/capspace
	name = "captain's space helmet"
	icon_state = "capspace"
	item_state = "capspacehelmet"
	desc = "Шлем, созданный для самых стильных военных руководителей."
	flags_inv = HIDENAME
	resistance_flags = ACID_PROOF
	armor = list(MELEE = 40, BULLET = 50, LASER = 50, ENERGY = 40, BOMB = 50, BIO = 100, FIRE = 100, ACID = 100)
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/capspace/get_ru_names()
	return alist(
		NOMINATIVE = "космический шлем капитана",
		GENITIVE = "космического шлема капитана",
		DATIVE = "космическому шлему капитана",
		ACCUSATIVE = "космический шлем капитана",
		INSTRUMENTAL = "космическим шлемом капитана",
		PREPOSITIONAL = "космическом шлеме капитана",
	)

/obj/item/clothing/head/helmet/space/capspace/equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()

	if(ishuman(user) && slot == ITEM_SLOT_HEAD)
		if(isvox(user))
			if(flags_inv & HIDEHAIR)
				flags_inv &= ~HIDEHAIR
		else
			if((initial(flags_inv) & HIDEHAIR) && !(flags_inv & HIDEHAIR))
				flags |= HIDEHAIR

/obj/item/clothing/suit/space/captain
	name = "captain's space suit"
	desc = "Громоздкая, прочная и эксклюзивная броня \"Нанотрейзен\". Вы здесь главный!"
	icon_state = "caparmor"
	item_state = "capspacesuit"
	resistance_flags = ACID_PROOF
	allowed = list(/obj/item/tank/internals, /obj/item/flashlight,/obj/item/gun/energy, /obj/item/gun/projectile, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton,/obj/item/restraints/handcuffs)
	armor = list(MELEE = 40, BULLET = 50, LASER = 50, ENERGY = 40, BOMB = 50, BIO = 100, FIRE = 100, ACID = 100)
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

	//Deathsquad space suit, not hardsuits because no flashlight!

/obj/item/clothing/suit/space/captain/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр капитана",
		GENITIVE = "скафандра капитана",
		DATIVE = "скафандру капитана",
		ACCUSATIVE = "скафандр капитана",
		INSTRUMENTAL = "скафандром капитана",
		PREPOSITIONAL = "скафандре капитана",
	)
/obj/item/clothing/head/helmet/space/deathsquad
	name = "deathsquad helmet"
	desc = "Это не красная краска. Это настоящая кровь."
	icon_state = "deathsquad"
	item_state = "deathsquad"
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	vision_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE //don't render darkness while wearing these
	see_in_dark = 8
	HUDType = MEDHUD
	strip_delay = 130
	species_restricted = null

/obj/item/clothing/head/helmet/space/deathsquad/get_ru_names()
	return alist(
		NOMINATIVE = "шлем отряда смерти",
		GENITIVE = "шлема отряда смерти",
		DATIVE = "шлему отряда смерти",
		ACCUSATIVE = "шлем отряда смерти",
		INSTRUMENTAL = "шлемом отряда смерти",
		PREPOSITIONAL = "шлеме отряда смерти",
	)

/obj/item/clothing/suit/space/deathsquad
	name = "deathsquad suit"
	desc = "Современный тяжёлый бронированный скафандр, защищающий от большинства видов повреждений."
	icon_state = "deathsquad"
	item_state = "swat_suit"
	allowed = list(/obj/item/gun,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/tank/internals,/obj/item/kitchen/knife/combat)
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	strip_delay = 130
	dog_fashion = /datum/dog_fashion/back/deathsquad
	species_restricted = null
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

	//NEW SWAT suit

/obj/item/clothing/suit/space/deathsquad/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр отряда смерти",
		GENITIVE = "скафандра отряда смерти",
		DATIVE = "скафандру отряда смерти",
		ACCUSATIVE = "скафандр отряда смерти",
		INSTRUMENTAL = "скафандром отряда смерти",
		PREPOSITIONAL = "скафандре отряда смерти",
	)
/obj/item/clothing/suit/space/swat
	name = "SWAT armor"
	gender = FEMALE
	desc = "Тактическая броня спецназа, защищающая от космического вакуума."
	icon_state = "heavy"
	item_state = "swat_suit"
	allowed = list(/obj/item/gun,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/tank/internals,/obj/item/kitchen/knife/combat)
	armor = list(MELEE = 40, BULLET = 30, LASER = 30,ENERGY = 30, BOMB = 50, BIO = 90, FIRE = 100, ACID = 100)
	strip_delay = 120
	resistance_flags = FIRE_PROOF | ACID_PROOF
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
	)

/obj/item/clothing/suit/space/swat/get_ru_names()
	return alist(
		NOMINATIVE = "броня спецназа",
		GENITIVE = "брони спецназа",
		DATIVE = "броне спецназа",
		ACCUSATIVE = "броню спецназа",
		INSTRUMENTAL = "бронёй спецназа",
		PREPOSITIONAL = "броне спецназа",
	)

/obj/item/clothing/head/helmet/space/deathsquad/beret
	name = "officer's beret"
	desc = "Бронированный берет, обычно используемый офицерами подразделений специального назначения \"Нанотрейзен\"."
	icon_state = "beret_officer"
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 100, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	flags_inv = NONE
	flags_cover = NONE
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/head/helmet/space/deathsquad/beret/get_ru_names()
	return alist(
		NOMINATIVE = "берет офицера СО \"Нанотрейзен\"",
		GENITIVE = "берета офицера СО \"Нанотрейзен\"",
		DATIVE = "берету офицера СО \"Нанотрейзен\"",
		ACCUSATIVE = "берет офицера СО \"Нанотрейзен\"",
		INSTRUMENTAL = "беретом офицера СО \"Нанотрейзен\"",
		PREPOSITIONAL = "берете офицера СО \"Нанотрейзен\"",
)

/obj/item/clothing/head/helmet/space/deathsquad/beret/captain
	name = "Nanotrasen Fleet Captain's Cap"
	desc = "Парадная фуражка, спроектированная и изготовленная под индивидуальную мерку действующего капитана флота \"Нанотрейзен\" в секторе Эпсилон Лукусты. Если вы когда-нибудь увидите её носителя, вам стоит надеяться, что он прибыл для награждения вас за ваши заслуги, а не разрешения вызванного вами кризиса."
	icon_state = "ntsc_cap"
	item_state = "ntsc_cap"
	armor = list(MELEE = 80, BULLET = 80, LASER = 80, ENERGY = 100, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)

/obj/item/clothing/head/helmet/space/deathsquad/beret/captain/get_ru_names()
	return alist(
		NOMINATIVE = "фуражка капитана флота \"Нанотрейзен\"",
		GENITIVE = "фуражки капитана флота \"Нанотрейзен\"",
		DATIVE = "фуражке капитана флота \"Нанотрейзен\"",
		ACCUSATIVE = "фуражку капитана флота \"Нанотрейзен\"",
		INSTRUMENTAL = "фуражкой капитана флота \"Нанотрейзен\"",
		PREPOSITIONAL = "фуражке капитана флота \"Нанотрейзен\"",
)

/obj/item/clothing/head/helmet/space/deathsquad/beret/solgov
	name = "Trans-Solar Federation commander's beret"
	desc = "Камуфляжный берет со звездой Транс-Солнечной Федерации, который носят её генералы."
	icon_state = "solgov_elite_beret"

/obj/item/clothing/head/helmet/space/deathsquad/beret/solgov/get_ru_names()
	return alist(
		NOMINATIVE = "берет командира Транс-Солнечной Федерации",
		GENITIVE = "берета командира Транс-Солнечной Федерации",
		DATIVE = "берету командира Транс-Солнечной Федерации",
		ACCUSATIVE = "берет командира Транс-Солнечной Федерации",
		INSTRUMENTAL = "беретом командира Транс-Солнечной Федерации",
		PREPOSITIONAL = "берете командира Транс-Солнечной Федерации",
	)

/obj/item/clothing/suit/space/deathsquad/officer
	name = "officer jacket"
	desc = "Высокотехнологичная куртка с высокими защитными свойствами, используются в основном офицерами специальных операций \"Нанотрейзен\"."
	icon_state = "bladerunner_coat"
	item_state = "bladerunner_coat"
	blood_overlay_type = "coat"
	flags_inv = NONE
	slowdown = 0
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 100, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	w_class = WEIGHT_CLASS_NORMAL
	species_restricted = null

/obj/item/clothing/suit/space/deathsquad/officer/get_ru_names()
	return alist(
		NOMINATIVE = "куртка офицера СО \"Нанотрейзен\"",
		GENITIVE = "куртки офицера СО \"Нанотрейзен\"",
		DATIVE = "куртке офицера СО \"Нанотрейзен\"",
		ACCUSATIVE = "куртку офицера СО \"Нанотрейзен\"",
		INSTRUMENTAL = "курткой офицера СО \"Нанотрейзен\"",
		PREPOSITIONAL = "куртке офицера СО \"Нанотрейзен\"",
	)

/obj/item/clothing/suit/space/deathsquad/officer/centcom
	name = "CCO Jacket"
	desc = "Куртка из дорогостоящих материалов с золотой отделкой."
	icon_state = "dress_capjacket_black_open"
	item_state = "dress_capjacket_black_open"
	armor = list(MELEE = 30, BULLET = 50, LASER = 30,ENERGY = 15, BOMB = 30, BIO = 30, FIRE = 60, ACID = 75)

/obj/item/clothing/suit/space/deathsquad/officer/centcom/get_ru_names()
	return alist(
		NOMINATIVE = "куртка офицера ЦК \"Нанотрейзен\"",
		GENITIVE = "куртки офицера ЦК \"Нанотрейзен\"",
		DATIVE = "куртке офицера ЦК \"Нанотрейзен\"",
		ACCUSATIVE = "куртку офицера ЦК \"Нанотрейзен\"",
		INSTRUMENTAL = "курткой офицера ЦК \"Нанотрейзен\"",
		PREPOSITIONAL = "куртке офицера ЦК \"Нанотрейзен\"",
)

/obj/item/clothing/suit/space/deathsquad/officer/captain
	name = "Nanotreisen Fleet Captain's Cloak"
	desc = "Парадный плащ, спроектированный и сшитый под индивидуальную мерку действующего капитана флота \"Нанотрейзен\" в секторе Эпсилон Лукусты. Внутренний слой формы представляет из себя защитную оболочку, состоящую из миллионов нанитов; кластеры этих миниатюрных роботов способны эффективно рассеивать кинетическую и термальную энергию, обеспечивая превосходный уровень защиты для носителя."
	icon_state = "ntsc_uniform"
	item_state = "ntsc_uniform"
	armor = list(MELEE = 80, BULLET = 80, LASER = 80, ENERGY = 100, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)

/obj/item/clothing/suit/space/deathsquad/officer/captain/get_ru_names()
	return alist(
		NOMINATIVE = "плащ капитана флота \"Нанотрейзен\"",
		GENITIVE = "плаща капитана флота \"Нанотрейзен\"",
		DATIVE = "плащу капитана флота \"Нанотрейзен\"",
		ACCUSATIVE = "плащ капитана флота \"Нанотрейзен\"",
		INSTRUMENTAL = "плащом капитана флота \"Нанотрейзен\"",
		PREPOSITIONAL = "плаще капитана флота \"Нанотрейзен\"",
)

/obj/item/clothing/suit/space/deathsquad/officer/field
	name = "Nanotrasen Fleet Officer's Field Cloak"
	desc = "Парадный плащ, разработанный в качестве массового варианта формы Верховного Главнокомандующего. У этой униформы нет тех же защитных свойств, что и у оригинала, но она все ещё является довольно удобным и стильным предметом гардероба."
	icon_state = "ntsc_uniform"
	item_state = "ntsc_uniform"
	armor = list(MELEE = 30, BULLET = 50, LASER = 30,ENERGY = 15, BOMB = 30, BIO = 30, FIRE = 60, ACID = 75)

/obj/item/clothing/suit/space/deathsquad/officer/field/get_ru_names()
	return alist(
		NOMINATIVE = "полевая форма офицера флота \"Нанотрейзен\"",
		GENITIVE = "полевой формы офицера флота \"Нанотрейзен\"",
		DATIVE = "полевой форме офицера флота \"Нанотрейзен\"",
		ACCUSATIVE = "полевую форму офицера флота \"Нанотрейзен\"",
		INSTRUMENTAL = "полевой формой офицера флота \"Нанотрейзен\"",
		PREPOSITIONAL = "полевой форме офицера флота \"Нанотрейзен\"",
	)

/obj/item/clothing/suit/space/deathsquad/officer/solgov
	name = "Trans-Solar Federation commander's jacket"
	gender = FEMALE
	icon_state = "solgovcommander"
	item_state = "solgovcommander"

/obj/item/clothing/suit/space/deathsquad/officer/solgov/get_ru_names()
	return alist(
		NOMINATIVE = "куртка командира Транс-Солнечной Федерации",
		GENITIVE = "куртки командира Транс-Солнечной Федерации",
		DATIVE = "куртке командира Транс-Солнечной Федерации",
		ACCUSATIVE = "куртку командира Транс-Солнечной Федерации",
		INSTRUMENTAL = "курткой командира Транс-Солнечной Федерации",
		PREPOSITIONAL = "куртке командира Транс-Солнечной Федерации",
	)

/obj/item/clothing/suit/space/deathsquad/officer/syndie
	icon_state = "jacket_syndie"
	item_state = "jacket_syndie"

/obj/item/clothing/suit/space/deathsquad/officer/syndie/runner
	name = "Leather Syndicate Coat"
	desc = "Длинное кожаное пальто с натуральным мехом для элитных оперативников, агентов и офицеров Синдиката. Вы чувствуете себя одиноко, когда носите его..."
	icon_state = "bladerunner_coat"
	item_state = "bladerunner_coat"

/obj/item/clothing/suit/space/deathsquad/officer/syndie/runner/get_ru_names()
	return alist(
		NOMINATIVE = "кожаный плащ Синдиката",
		GENITIVE = "кожаного плаща Синдиката",
		DATIVE = "кожаному плащу Синдиката",
		ACCUSATIVE = "кожаный плащ Синдиката",
		INSTRUMENTAL = "кожаным плащом Синдиката",
		PREPOSITIONAL = "кожаном плаще Синдиката",
	)

//Space santa outfit suit
/obj/item/clothing/head/helmet/space/santahat
	name = "Santa's hat"
	desc = "Хо-хо-хо! С праздником!"
	icon_state = "santahat"

	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/Grey/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/Drask/helmet.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	clothing_flags = STOPSPRESSUREDAMAGE
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEHEADSETS|HIDEGLASSES
	dog_fashion = /datum/dog_fashion/head/santa
	species_restricted = null

/obj/item/clothing/head/helmet/space/santahat/get_ru_names()
	return alist(
		NOMINATIVE = "колпак Деда Мороза",
		GENITIVE = "колпака Деда Мороза",
		DATIVE = "колпаку Деда Мороза",
		ACCUSATIVE = "колпак Деда Мороза",
		INSTRUMENTAL = "колпаком Деда Мороза",
		PREPOSITIONAL = "колпаке Деда Мороза",
	)

/obj/item/clothing/head/helmet/space/santahat/attack_self(mob/user as mob)
	if(src.icon_state == "santahat")
		src.icon_state = "santahat_beard"
		src.item_state = "santahat_beard"
		to_chat(user, "Santa's beard expands out from the hat!")
	else
		src.icon_state = "santahat"
		src.item_state = "santahat"
		to_chat(user, "The beard slinks back into the hat...")

/obj/item/clothing/suit/space/santa
	name = "Santa's suit"
	desc = "Праздничный наряд!"
	icon_state = "santa"
	item_state = "santa"
	slowdown = 0
	clothing_flags = STOPSPRESSUREDAMAGE
	allowed = list(/obj/item) //for stuffing extra special presents

	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

	species_restricted = null

/obj/item/clothing/suit/space/santa/get_ru_names()
	return alist(
		NOMINATIVE = "костюм Деда Мороза",
		GENITIVE = "костюма Деда Мороза",
		DATIVE = "костюму Деда Мороза",
		ACCUSATIVE = "костюм Деда Мороза",
		INSTRUMENTAL = "костюмом Деда Мороза",
		PREPOSITIONAL = "костюме Деда Мороза",
	)

//Space pirate outfit
/obj/item/clothing/head/helmet/space/pirate
	name = "pirate hat"
	gender = FEMALE
	desc = "Йо-хо-хо!"
	icon_state = "pirate"
	item_state = "pirate"
	armor = list(MELEE = 30, BULLET = 50, LASER = 30,ENERGY = 15, BOMB = 30, BIO = 30, FIRE = 60, ACID = 75)
	clothing_flags = STOPSPRESSUREDAMAGE
	flags_cover = HEADCOVERSEYES
	strip_delay = 40
	put_on_delay = 20
	species_restricted = null

	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	has_visor = TRUE

/obj/item/clothing/head/helmet/space/pirate/get_ru_names()
	return alist(
		NOMINATIVE = "пиратская шляпа",
		GENITIVE = "пиратской шляпы",
		DATIVE = "пиратской шляпе",
		ACCUSATIVE = "пиратскую шляпу",
		INSTRUMENTAL = "пиратской шляпой",
		PREPOSITIONAL = "пиратской шляпе",
	)

/obj/item/clothing/suit/space/pirate
	name = "pirate coat"
	desc = "Йо-хо-хо!"
	icon_state = "pirate"
	item_state = "pirate"
	w_class = WEIGHT_CLASS_NORMAL
	allowed = list(/obj/item/gun,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/tank/internals)
	slowdown = 0
	armor = list(MELEE = 30, BULLET = 50, LASER = 30,ENERGY = 15, BOMB = 30, BIO = 30, FIRE = 60, ACID = 75)
	strip_delay = 40
	put_on_delay = 20

	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

	species_restricted = null

/obj/item/clothing/suit/space/pirate/get_ru_names()
	return alist(
		NOMINATIVE = "пиратский плащ",
		GENITIVE = "пиратского плаща",
		DATIVE = "пиратскому плащу",
		ACCUSATIVE = "пиратский плащ",
		INSTRUMENTAL = "пиратским плащом",
		PREPOSITIONAL = "пиратском плаще",
	)

//Paramedic EVA suit
/obj/item/clothing/head/helmet/space/eva/paramedic
	name = "Paramedic EVA helmet"
	desc = "Новый шлем, словно подстраивающийся под форму головы. Предназначен для эвакуации пострадавших из космоса."
	icon_state = "paramedic-eva-helmet"
	item_state = "paramedic-eva-helmet"
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 65)
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/eva/paramedic/get_ru_names()
	return alist(
		NOMINATIVE = "шлем для ВКД парамедика",
		GENITIVE = "шлема для ВКД парамедика",
		DATIVE = "шлему для ВКД парамедика",
		ACCUSATIVE = "шлем для ВКД парамедика",
		INSTRUMENTAL = "шлемом для ВКД парамедика",
		PREPOSITIONAL = "шлеме для ВКД парамедика",
	)

/obj/item/clothing/suit/space/eva/paramedic
	name = "Paramedic EVA suit"
	icon_state = "paramedic-eva"
	item_state = "paramedic-eva"
	desc = "Новый костюм для ВКД парамедика. Нитрил кажется слишком тонким для защиты от вакуума. Предназначен для эвакуации пострадавших из космоса."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 65)
	slowdown = 0.5
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/space/eva/paramedic/get_ru_names()
	return alist(
		NOMINATIVE = "костюм для ВКД парамедика",
		GENITIVE = "костюма для ВКД парамедика",
		DATIVE = "костюму для ВКД парамедика",
		ACCUSATIVE = "костюм для ВКД парамедика",
		INSTRUMENTAL = "костюмом для ВКД парамедика",
		PREPOSITIONAL = "костюме для ВКД парамедика",
	)

/obj/item/clothing/suit/space/eva
	name = "EVA suit"
	icon_state = "spacenew"
	desc = "Лёгкий костюм для ВКД с базовой защитой от вакуума для чрезвычайных ситуаций."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 65)
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")

	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/space/eva/get_ru_names()
	return alist(
		NOMINATIVE = "костюм для ВКД",
		GENITIVE = "костюма для ВКД",
		DATIVE = "костюму для ВКД",
		ACCUSATIVE = "костюм для ВКД",
		INSTRUMENTAL = "костюмом для ВКД",
		PREPOSITIONAL = "костюме для ВКД",
	)

/obj/item/clothing/head/helmet/space/eva
	name = "EVA helmet"
	icon_state = "spacenew"
	desc = "Лёгкий космический шлем с базовой защитой от вакуума для чрезвычайных ситуаций."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 65)
	flash_protect = FLASH_PROTECTION_NONE
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)
	has_visor = TRUE

/obj/item/clothing/head/helmet/space/eva/get_ru_names()
	return alist(
		NOMINATIVE = "шлем для ВКД",
		GENITIVE = "шлема для ВКД",
		DATIVE = "шлему для ВКД",
		ACCUSATIVE = "шлем для ВКД",
		INSTRUMENTAL = "шлемом для ВКД",
		PREPOSITIONAL = "шлеме для ВКД",
	)

//Mime's Hardsuit
/obj/item/clothing/head/helmet/space/eva/mime
	name = "mime eva helmet"
//	icon = 'spaceciv.dmi'
	desc = "Шлем для выхода мима в открытый космос. Без лишних слов."
	icon_state = "spacemimehelmet"
	item_state = "spacemimehelmet"
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi')

/obj/item/clothing/head/helmet/space/eva/mime/get_ru_names()
	return alist(
		NOMINATIVE = "шлем для ВКД мима",
		GENITIVE = "шлема для ВКД мима",
		DATIVE = "шлему для ВКД мима",
		ACCUSATIVE = "шлем для ВКД мима",
		INSTRUMENTAL = "шлемом для ВКД мима",
		PREPOSITIONAL = "шлеме для ВКД мима",
	)

/obj/item/clothing/suit/space/eva/mime
	name = "mime eva suit"
//	icon = 'spaceciv.dmi'
	desc = "Костюм для ВКД, разработанный для мима. Без лишних слов."
	icon_state = "spacemime_suit"
	item_state = "spacemime_items"
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi')

/obj/item/clothing/suit/space/eva/mime/get_ru_names()
	return alist(
		NOMINATIVE = "костюм для ВКД мима",
		GENITIVE = "костюма для ВКД мима",
		DATIVE = "костюму для ВКД мима",
		ACCUSATIVE = "костюм для ВКД мима",
		INSTRUMENTAL = "костюмом для ВКД мима",
		PREPOSITIONAL = "костюме для ВКД мима",
	)

/obj/item/clothing/head/helmet/space/eva/clown
	name = "clown eva helmet"
//	icon = 'spaceciv.dmi'
	desc = "Шлем для выхода клоуна в открытый космос. КОСМОХОНК!"
	icon_state = "clownhelmet"
	item_state = "clownhelmet"
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi')

/obj/item/clothing/head/helmet/space/eva/clown/get_ru_names()
	return alist(
		NOMINATIVE = "шлем для ВКД клоуна",
		GENITIVE = "шлема для ВКД клоуна",
		DATIVE = "шлему для ВКД клоуна",
		ACCUSATIVE = "шлем для ВКД клоуна",
		INSTRUMENTAL = "шлемом для ВКД клоуна",
		PREPOSITIONAL = "шлеме для ВКД клоуна",
	)

/obj/item/clothing/suit/space/eva/clown
	name = "clown eva suit"
//	icon = 'spaceciv.dmi'
	desc = "Костюм для ВКД, разработанный для клоуна. КОСМОХОНК!"
	icon_state = "spaceclown_suit"
	item_state = "spaceclown_items"
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi')

/obj/item/clothing/suit/space/eva/clown/get_ru_names()
	return alist(
		NOMINATIVE = "костюм для ВКД клоуна",
		GENITIVE = "костюма для ВКД клоуна",
		DATIVE = "костюму для ВКД клоуна",
		ACCUSATIVE = "костюм для ВКД клоуна",
		INSTRUMENTAL = "костюмом для ВКД клоуна",
		PREPOSITIONAL = "костюме для ВКД клоуна",
	)

//pirate-themed stuff
/obj/item/clothing/suit/space/eva/pirate
	name = "pirate EVA suit"
	icon_state = "pirate_armor"
	desc = "Лёгкий пиратский костюм для ВКД для защиты от вакуума и лазеров жертв пиратских набегов."
	armor = list(melee = 10, bullet = 5, laser = 30, energy = 25, bomb = 0, bio = 100, fire = 50, acid = 65)
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

/obj/item/clothing/suit/space/eva/pirate/get_ru_names()
	return alist(
		NOMINATIVE = "пиратский костюм для ВКД",
		GENITIVE = "пиратского костюма для ВКД",
		DATIVE = "пиратскому костюму для ВКД",
		ACCUSATIVE = "пиратский костюм для ВКД",
		INSTRUMENTAL = "пиратским костюмом для ВКД",
		PREPOSITIONAL = "пиратском костюме для ВКД",
	)

/obj/item/clothing/head/helmet/space/eva/pirate
	name = "pirate EVA helmet"
	icon_state = "pirate_armor"
	desc = "Лёгкий космический шлем с белым черепом для защиты от вакуума и лазеров жертв пиратских набегов."
	armor = list(melee = 10, bullet = 5, laser = 30, energy = 25, bomb = 0, bio = 100, fire = 50, acid = 65)
	flash_protect = FLASH_PROTECTION_WELDER
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/eva/pirate/get_ru_names()
	return alist(
		NOMINATIVE = "пиратский шлем для ВКД",
		GENITIVE = "пиратского шлема для ВКД",
		DATIVE = "пиратскому шлему для ВКД",
		ACCUSATIVE = "пиратский шлем для ВКД",
		INSTRUMENTAL = "пиратским шлемом для ВКД",
		PREPOSITIONAL = "пиратском шлеме для ВКД",
	)

/obj/item/clothing/suit/space/eva/pirate/leader
	name = "pirate leader EVA suit"
	icon_state = "leader_armor"
	desc = "Лёгкий пиратский костюм для ВКД с красными отметинами. Защищает от вакуума и лазеров жертв набегов."
	armor = list(melee = 15, bullet = 10, laser = 35, energy = 30, bomb = 0, bio = 100, fire = 50, acid = 65)

/obj/item/clothing/suit/space/eva/pirate/leader/get_ru_names()
	return alist(
		NOMINATIVE = "костюм для ВКД главаря пиратов",
		GENITIVE = "костюма для ВКД главаря пиратов",
		DATIVE = "костюму для ВКД главаря пиратов",
		ACCUSATIVE = "костюм для ВКД главаря пиратов",
		INSTRUMENTAL = "костюмом для ВКД главаря пиратов",
		PREPOSITIONAL = "костюме для ВКД главаря пиратов",
	)

/obj/item/clothing/head/helmet/space/eva/pirate/leader
	name = "pirate leader EVA helmet"
	icon_state = "leader_armor"
	desc = "Лёгкий космический шлем с красным черепом для защиты от вакуума и лазеров жертв пиратских набегов."
	armor = list(melee = 15, bullet = 10, laser = 35, energy = 30, bomb = 0, bio = 100, fire = 50, acid = 65)

/obj/item/clothing/head/helmet/space/eva/pirate/leader/get_ru_names()
	return alist(
		NOMINATIVE = "шлем для ВКД главаря пиратов",
		GENITIVE = "шлема для ВКД главаря пиратов",
		DATIVE = "шлему для ВКД главаря пиратов",
		ACCUSATIVE = "шлем для ВКД главаря пиратов",
		INSTRUMENTAL = "шлемом для ВКД главаря пиратов",
		PREPOSITIONAL = "шлеме для ВКД главаря пиратов",
	)
