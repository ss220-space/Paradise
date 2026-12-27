/obj/item/clothing/head/soft
	name = "cargo cap"
	gender = FEMALE
	desc = "Бейсболка непритязательного жёлтого цвета."
	icon_state = "cargosoft"
	item_state = "helmet"
	item_color = "cargo"
	dying_key = DYE_REGISTRY_SOFTCAP
	var/flipped = FALSE
	dog_fashion = /datum/dog_fashion/head/cargo_tech
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/soft/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft::name)
		return ..()
	return alist(
		NOMINATIVE = "кепка грузчика",
		GENITIVE = "кепки грузчика",
		DATIVE = "кепке грузчика",
		ACCUSATIVE = "кепку грузчика",
		INSTRUMENTAL = "кепкой грузчика",
		PREPOSITIONAL = "кепке грузчика",
	)

/obj/item/clothing/head/soft/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Развернуть кепку")

/obj/item/clothing/head/soft/update_icon_state()
	icon_state = flipped ? "[item_color]soft_flipped" : "[item_color]soft"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/clothing/head/soft/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(flipped)
		flipped = FALSE
		update_icon(UPDATE_ICON_STATE)

/obj/item/clothing/head/soft/attack_self(mob/user)
	flip(user)

/obj/item/clothing/head/soft/proc/flip(mob/user)
	flipped = !flipped
	update_icon(UPDATE_ICON_STATE)
	if(flipped)
		to_chat(user, span_notice("Вы разворачиваете кепку козырьком назад."))
	else
		to_chat(user, span_notice("Вы возвращаете кепку в обычное положение."))

/obj/item/clothing/head/soft/red
	name = "red cap"
	desc = "Бейсболка безвкусного красного цвета."
	icon_state = "redsoft"
	item_color = "red"
	dog_fashion = null

/obj/item/clothing/head/soft/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/red::name)
		return alist()
	return alist(
		NOMINATIVE = "красная кепка",
		GENITIVE = "красной кепки",
		DATIVE = "красной кепке",
		ACCUSATIVE = "красную кепку",
		INSTRUMENTAL = "красной кепкой",
		PREPOSITIONAL = "красной кепке",
	)

/obj/item/clothing/head/soft/blue
	name = "blue cap"
	desc = "Бейсболка безвкусного синего цвета."
	icon_state = "bluesoft"
	item_color = "blue"
	dog_fashion = null

/obj/item/clothing/head/soft/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/blue::name)
		return alist()
	return alist(
		NOMINATIVE = "синяя кепка",
		GENITIVE = "синей кепки",
		DATIVE = "синей кепке",
		ACCUSATIVE = "синюю кепку",
		INSTRUMENTAL = "синей кепкой",
		PREPOSITIONAL = "синей кепке",
	)

/obj/item/clothing/head/soft/green
	name = "green cap"
	desc = "Бейсболка безвкусного зелёного цвета."
	icon_state = "greensoft"
	item_color = "green"
	dog_fashion = null

/obj/item/clothing/head/soft/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/green::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёная кепка",
		GENITIVE = "зелёной кепки",
		DATIVE = "зелёной кепке",
		ACCUSATIVE = "зелёную кепку",
		INSTRUMENTAL = "зелёной кепкой",
		PREPOSITIONAL = "зелёной кепке",
	)

/obj/item/clothing/head/soft/yellow
	name = "yellow cap"
	icon_state = "yellowsoft"
	item_color = "yellow"
	dog_fashion = null

/obj/item/clothing/head/soft/yellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/yellow::name)
		return alist()
	return alist(
		NOMINATIVE = "жёлтая кепка",
		GENITIVE = "жёлтой кепки",
		DATIVE = "жёлтой кепке",
		ACCUSATIVE = "жёлтую кепку",
		INSTRUMENTAL = "жёлтой кепкой",
		PREPOSITIONAL = "жёлтой кепке",
	)

/obj/item/clothing/head/soft/grey
	name = "grey cap"
	desc = "Бейсболка приятного серого цвета."
	icon_state = "greysoft"
	item_color = "grey"
	dog_fashion = null

/obj/item/clothing/head/soft/grey/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/grey::name)
		return alist()
	return alist(
		NOMINATIVE = "серая кепка",
		GENITIVE = "серой кепки",
		DATIVE = "серой кепке",
		ACCUSATIVE = "серую кепку",
		INSTRUMENTAL = "серой кепкой",
		PREPOSITIONAL = "серой кепке",
	)

/obj/item/clothing/head/soft/orange
	name = "orange cap"
	desc = "Бейсболка безвкусного оранжевого цвета."
	icon_state = "orangesoft"
	item_color = "orange"

/obj/item/clothing/head/soft/orange/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/orange::name)
		return alist()
	return alist(
		NOMINATIVE = "оранжевая кепка",
		GENITIVE = "оранжевой кепки",
		DATIVE = "оранжевой кепке",
		ACCUSATIVE = "оранжевую кепку",
		INSTRUMENTAL = "оранжевой кепкой",
		PREPOSITIONAL = "оранжевой кепке",
	)

/obj/item/clothing/head/soft/mime
	name = "white cap"
	desc = "Бейсболка белого цвета."
	icon_state = "mimesoft"
	item_color = "mime"
	dog_fashion = null

/obj/item/clothing/head/soft/mime/get_ru_names()
	return alist(
		NOMINATIVE = "белая кепка",
		GENITIVE = "белой кепки",
		DATIVE = "белой кепке",
		ACCUSATIVE = "белую кепку",
		INSTRUMENTAL = "белой кепкой",
		PREPOSITIONAL = "белой кепке",
	)

/obj/item/clothing/head/soft/purple
	name = "purple cap"
	desc = "Бейсболка фиолетового цвета."
	icon_state = "purplesoft"
	item_color = "purple"
	dog_fashion = null

/obj/item/clothing/head/soft/purple/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовая кепка",
		GENITIVE = "фиолетовой кепки",
		DATIVE = "фиолетовой кепке",
		ACCUSATIVE = "фиолетовую кепку",
		INSTRUMENTAL = "фиолетовой кепкой",
		PREPOSITIONAL = "фиолетовой кепке",
	)

/obj/item/clothing/head/soft/black
	name = "black cap"
	desc = "Бейсболка неброского чёрного цвета."
	icon_state = "blacksoft"
	item_color = "black"
	dog_fashion = null

/obj/item/clothing/head/soft/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная кепка",
		GENITIVE = "чёрной кепки",
		DATIVE = "чёрной кепке",
		ACCUSATIVE = "чёрную кепку",
		INSTRUMENTAL = "чёрной кепкой",
		PREPOSITIONAL = "чёрной кепке",
	)

/obj/item/clothing/head/soft/rainbow
	name = "rainbow cap"
	desc = "Бейсболка с яркими цветами радуги."
	icon_state = "rainbowsoft"
	item_color = "rainbow"
	dog_fashion = null

/obj/item/clothing/head/soft/rainbow/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/rainbow::name)
		return alist()
	return alist(
		NOMINATIVE = "радужная кепка",
		GENITIVE = "радужной кепки",
		DATIVE = "радужной кепке",
		ACCUSATIVE = "радужную кепку",
		INSTRUMENTAL = "радужной кепкой",
		PREPOSITIONAL = "радужной кепке",
	)

/obj/item/clothing/head/soft/paramedic
	name = "paramedic`s cap"
	desc = "Мягкая кепка, которую носят парамедики."
	icon_state = "paramedicsoft"
	item_state = "paramedicsoft"
	item_color = "paramedic"
	dog_fashion = null

/obj/item/clothing/head/soft/paramedic/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/paramedic::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка парамедика",
		GENITIVE = "кепки парамедика",
		DATIVE = "кепке парамедика",
		ACCUSATIVE = "кепку парамедика",
		INSTRUMENTAL = "кепкой парамедика",
		PREPOSITIONAL = "кепке парамедика",
	)

/obj/item/clothing/head/soft/brigphys
	name = "brigphysic`s cap"
	desc = "Мягкая кепка, которую носят бригмедики."
	icon_state = "brigphyssoft"
	item_state = "brigphyssoft"
	item_color = "brigphys"
	dog_fashion = null

/obj/item/clothing/head/soft/brigphys/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/brigphys::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка бригмедика",
		GENITIVE = "кепки бригмедика",
		DATIVE = "кепке бригмедика",
		ACCUSATIVE = "кепку бригмедика",
		INSTRUMENTAL = "кепкой бригмедика",
		PREPOSITIONAL = "кепке бригмедика",
	)

/obj/item/clothing/head/soft/sec
	name = "security cap"
	desc = "Бейсболка службы безопасности стильного красного цвета."
	icon_state = "secsoft"
	item_color = "sec"
	item_state = "secsoft"
	armor = list(MELEE = 35, BULLET = 30, LASER = 30, ENERGY = 10, BOMB = 0, BIO = 0, FIRE = 20, ACID = 50)
	strip_delay = 60
	dog_fashion = null

/obj/item/clothing/head/soft/sec/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/sec::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка службы безопасности",
		GENITIVE = "кепки службы безопасности",
		DATIVE = "кепке службы безопасности",
		ACCUSATIVE = "кепку службы безопасности",
		INSTRUMENTAL = "кепкой службы безопасности",
		PREPOSITIONAL = "кепке службы безопасности",
	)

/obj/item/clothing/head/soft/sec/corp
	name = "corporate security cap"
	desc = "Бейсболка в корпоративных цветах."
	icon_state = "corpsoft"
	item_color = "corp"
	item_state = "corpsoft"
	dog_fashion = null

/obj/item/clothing/head/soft/sec/corp/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/sec/corp::name)
		return alist()
	return alist(
		NOMINATIVE = "корпоративная кепка службы безопасности",
		GENITIVE = "корпоративной кепки службы безопасности",
		DATIVE = "корпоративной кепке службы безопасности",
		ACCUSATIVE = "корпоративную кепку службы безопасности",
		INSTRUMENTAL = "корпоративной кепкой службы безопасности",
		PREPOSITIONAL = "корпоративной кепке службы безопасности",
	)

/obj/item/clothing/head/soft/solgov
	name = "Trans-Solar Federation marine cap"
	desc = "Мягкая кепка морских пехотинцев Солнечной Федерации."
	icon_state = "solgovsoft"
	item_color = "solgov"
	dog_fashion = null

/obj/item/clothing/head/soft/solgov/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/solgov::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка морпеха Солнечной Федерации",
		GENITIVE = "кепки морпеха Солнечной Федерации",
		DATIVE = "кепке морпеха Солнечной Федерации",
		ACCUSATIVE = "кепку морпеха Солнечной Федерации",
		INSTRUMENTAL = "кепкой морпеха Солнечной Федерации",
		PREPOSITIONAL = "кепке морпеха Солнечной Федерации",
	)

/obj/item/clothing/head/soft/solgov/elite
	name = "Trans-Solar Federation Specops marine cap"
	desc = "Кепка бойцов морского спецназа Солнечной Федерации."
	armor = list(MELEE = 40, BULLET = 30, LASER = 30, ENERGY = 10, BOMB = 25, BIO = 10, FIRE = 50, ACID = 60)
	icon_state = "solgovelitesoft_flipped"
	item_color = "solgovelite"

/obj/item/clothing/head/soft/solgov/elite/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/solgov/elite::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка морского спецназа Солнечной Федерации",
		GENITIVE = "кепки морского спецназа Солнечной Федерации",
		DATIVE = "кепке морского спецназа Солнечной Федерации",
		ACCUSATIVE = "кепку морского спецназа Солнечной Федерации",
		INSTRUMENTAL = "кепкой морского спецназа Солнечной Федерации",
		PREPOSITIONAL = "кепке морского спецназа Солнечной Федерации",
	)

/obj/item/clothing/head/soft/solgov/command
	name = "Trans-Solar Federation Lieutenant's cap"
	desc = "Кепка морского пехотинца Солнечной Федерации. Знаки различия указывают на звание лейтенанта."
	armor= list(MELEE = 40, BULLET = 30, LASER = 30, ENERGY = 10, BOMB = 25, BIO = 10, FIRE = 50, ACID = 60)
	icon_state = "solgovcsoft"
	item_color = "solgovc"
	dog_fashion = null

/obj/item/clothing/head/soft/solgov/command/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/solgov/command::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка лейтенанта Солнечной Федерации",
		GENITIVE = "кепки лейтенанта Солнечной Федерации",
		DATIVE = "кепке лейтенанта Солнечной Федерации",
		ACCUSATIVE = "кепку лейтенанта Солнечной Федерации",
		INSTRUMENTAL = "кепкой лейтенанта Солнечной Федерации",
		PREPOSITIONAL = "кепке лейтенанта Солнечной Федерации",
	)

/obj/item/clothing/head/soft/solgov/command/elite
	name = "Trans-Solar Federation Specops Lieutenant's cap"
	desc = "Кепка бойцов морского спецназа Солнечной Федерации. Знаки различия указывают на звание лейтенанта."
	icon_state = "solgovcelitesoft"
	item_color = "solgovcelite"

/obj/item/clothing/head/soft/solgov/command/elite/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soft/solgov/command/elite::name)
		return alist()
	return alist(
		NOMINATIVE = "кепка лейтенанта спецназа Солнечной Федерации",
		GENITIVE = "кепки лейтенанта спецназа Солнечной Федерации",
		DATIVE = "кепке лейтенанта спецназа Солнечной Федерации",
		ACCUSATIVE = "кепку лейтенанта спецназа Солнечной Федерации",
		INSTRUMENTAL = "кепкой лейтенанта спецназа Солнечной Федерации",
		PREPOSITIONAL = "кепке лейтенанта спецназа Солнечной Федерации",
	)

/obj/item/clothing/head/tchaikowsky
	species_restricted = list(SPECIES_HUMAN)
	dog_fashion = null
	var/flipped = TRUE

/obj/item/clothing/head/tchaikowsky/baseballcap
	name = "baseball cap (blue)"
	desc = "Бейсболка синего цвета. Мерч команды \"Нанотрейзен Лейкерс\"."
	icon_state = "baseball_blue"
	item_state = "baseball_blue"

/obj/item/clothing/head/tchaikowsky/baseballcap/get_ru_names()
	return alist(
		NOMINATIVE = "синяя бейсболка",
		GENITIVE = "синей бейсболки",
		DATIVE = "синей бейсболке",
		ACCUSATIVE = "синюю бейсболку",
		INSTRUMENTAL = "синей бейсболкой",
		PREPOSITIONAL = "синей бейсболке",
	)
/obj/item/clothing/head/tchaikowsky/baseballcap/brown
	name = "baseball cap (brown)"
	desc = "Бейсболка коричневого цвета. Мерч команды \"Киберсан Индастриз\"."
	icon_state = "baseball_brown"
	item_state = "baseball_brown"

/obj/item/clothing/head/tchaikowsky/baseballcap/brown/get_ru_names()
	return alist(
		NOMINATIVE = "коричневая бейсболка",
		GENITIVE = "коричневой бейсболки",
		DATIVE = "коричневой бейсболке",
		ACCUSATIVE = "коричневую бейсболку",
		INSTRUMENTAL = "коричневой бейсболкой",
		PREPOSITIONAL = "коричневой бейсболке",
	)
