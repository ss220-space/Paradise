/obj/item/clothing/under/pants
	desc = "Обычные брюки."
	gender = PLURAL
	body_parts_covered = LOWER_TORSO|LEGS
	displays_id = FALSE

/obj/item/clothing/under/pants/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/pants::name)
		return ..()
	return alist(
		NOMINATIVE = "брюки",
		GENITIVE = "брюк",
		DATIVE = "брюкам",
		ACCUSATIVE = "брюки",
		INSTRUMENTAL = "брюками",
		PREPOSITIONAL = "брюках",
	)

/obj/item/clothing/under/pants/equipped(mob/user, slot, initial)
	. = ..()

	if(ishuman(user) && slot == ITEM_SLOT_CLOTH_INNER)
		var/mob/living/carbon/human/H = user
		if(H.undershirt != "Nude")
			var/additional_body_parts = UPPER_TORSO|ARMS
			body_parts_covered |= additional_body_parts
			return
	body_parts_covered = LOWER_TORSO|LEGS

/obj/item/clothing/under/pants/classicjeans
	name = "classic jeans"
	desc = "В них Вы уже чувствуете себя круче."
	icon_state = "jeansclassic"
	item_color = "jeansclassic"

/obj/item/clothing/under/pants/classicjeans/get_ru_names()
	return alist(
		NOMINATIVE = "классические джинсы",
		GENITIVE = "классических джинсов",
		DATIVE = "классическим джинсам",
		ACCUSATIVE = "классические джинсы",
		INSTRUMENTAL = "классическими джинсами",
		PREPOSITIONAL = "классических джинсах",
	)

/obj/item/clothing/under/pants/mustangjeans
	name = "Must Hang jeans"
	desc = "Изготовлены на лучшей фабрике космических джинсов по эту сторону Альфы Центавра."
	icon_state = "jeansmustang"
	item_color = "jeansmustang"

/obj/item/clothing/under/pants/mustangjeans/get_ru_names()
	return alist(
		NOMINATIVE = "джинсы \"Маст Хэнг\"",
		GENITIVE = "джинсов \"Маст Хэнг\"",
		DATIVE = "джинсам \"Маст Хэнг\"",
		ACCUSATIVE = "джинсы \"Маст Хэнг\"",
		INSTRUMENTAL = "джинсами \"Маст Хэнг\"",
		PREPOSITIONAL = "джинсах \"Маст Хэнг\"",
	)

/obj/item/clothing/under/pants/blackjeans
	name = "black jeans"
	desc = "Только для тех, кому они действительно идут."
	icon_state = "jeansblack"
	item_color = "jeansblack"

/obj/item/clothing/under/pants/blackjeans/get_ru_names()
	return alist(
		NOMINATIVE = "чёрные джинсы",
		GENITIVE = "чёрных джинсов",
		DATIVE = "чёрным джинсам",
		ACCUSATIVE = "чёрные джинсы",
		INSTRUMENTAL = "чёрными джинсами",
		PREPOSITIONAL = "чёрных джинсах",
	)

/obj/item/clothing/under/pants/youngfolksjeans
	name = "Young Folks jeans"
	desc = "Для тех, кто устал от скучных старых джинсов. Верните страсть своей юности!"
	icon_state = "jeansyoungfolks"
	item_color = "jeansyoungfolks"

/obj/item/clothing/under/pants/youngfolksjeans/get_ru_names()
	return alist(
		NOMINATIVE = "джинсы \"Янг Фолкс\"",
		GENITIVE = "джинсов \"Янг Фолкс\"",
		DATIVE = "джинсам \"Янг Фолкс\"",
		ACCUSATIVE = "джинсы \"Янг Фолкс\"",
		INSTRUMENTAL = "джинсами \"Янг Фолкс\"",
		PREPOSITIONAL = "джинсах \"Янг Фолкс\"",
	)

/obj/item/clothing/under/pants/lowjeans
	name = "low-rise jeans"
	desc = "Джинсы с низкой посадкой. Для бунтарей и желающих показать своё исподнее окружающим."
	icon_state = "lowjeans"
	item_color = "lowjeans"
	species_restricted = list(SPECIES_HUMAN)
	over_shoes = TRUE

/obj/item/clothing/under/pants/lowjeans/get_ru_names()
	return alist(
		NOMINATIVE = "заниженные джинсы",
		GENITIVE = "заниженных джинсов",
		DATIVE = "заниженным джинсам",
		ACCUSATIVE = "заниженные джинсы",
		INSTRUMENTAL = "заниженными джинсами",
		PREPOSITIONAL = "заниженных джинсах",
	)

/obj/item/clothing/under/pants/white
	name = "white pants"
	desc = "Обычные белые брюки. Скукота."
	icon_state = "whitepants"
	item_color = "whitepants"

/obj/item/clothing/under/pants/white/get_ru_names()
	return alist(
		NOMINATIVE = "белые брюки",
		GENITIVE = "белых брюк",
		DATIVE = "белым брюкам",
		ACCUSATIVE = "белые брюки",
		INSTRUMENTAL = "белыми брюками",
		PREPOSITIONAL = "белых брюках",
	)

/obj/item/clothing/under/pants/red
	name = "red pants"
	desc = "Ярко-красные брюки. Так и пышут индивидуальностью."
	icon_state = "redpants"
	item_color = "redpants"

/obj/item/clothing/under/pants/red/get_ru_names()
	return alist(
		NOMINATIVE = "красные брюки",
		GENITIVE = "красных брюк",
		DATIVE = "красным брюкам",
		ACCUSATIVE = "красные брюки",
		INSTRUMENTAL = "красными брюками",
		PREPOSITIONAL = "красных брюках",
	)

/obj/item/clothing/under/pants/black
	name = "black pants"
	desc = "Тёмные, как Ваша душа."
	icon_state = "blackpants"
	item_color = "blackpants"

/obj/item/clothing/under/pants/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрные брюки",
		GENITIVE = "чёрных брюк",
		DATIVE = "чёрным брюкам",
		ACCUSATIVE = "чёрные брюки",
		INSTRUMENTAL = "чёрными брюками",
		PREPOSITIONAL = "чёрных брюках",
	)

/obj/item/clothing/under/pants/tan
	name = "tan pants"
	desc = "Бежевые брюки, в которых Вы похожи на офисного работника."
	icon_state = "tanpants"
	item_color = "tanpants"

/obj/item/clothing/under/pants/tan/get_ru_names()
	return alist(
		NOMINATIVE = "бежевые брюки",
		GENITIVE = "бежевых брюк",
		DATIVE = "бежевым брюкам",
		ACCUSATIVE = "бежевые брюки",
		INSTRUMENTAL = "бежевыми брюками",
		PREPOSITIONAL = "бежевых брюках",
	)

/obj/item/clothing/under/pants/blue
	name = "blue pants"
	desc = "Стильные синие брюки. Отлично сочетаются со многими вещами."
	icon_state = "bluepants"
	item_color = "bluepants"

/obj/item/clothing/under/pants/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синие брюки",
		GENITIVE = "синих брюк",
		DATIVE = "синим брюкам",
		ACCUSATIVE = "синие брюки",
		INSTRUMENTAL = "синими брюками",
		PREPOSITIONAL = "синих брюках",
	)

/obj/item/clothing/under/pants/track
	name = "track pants"
	desc = "Спортивные брюки для любителей активного отдыха."
	icon_state = "trackpants"
	item_color = "trackpants"

/obj/item/clothing/under/pants/track/get_ru_names()
	return alist(
		NOMINATIVE = "спортивные брюки",
		GENITIVE = "спортивных брюк",
		DATIVE = "спортивным брюкам",
		ACCUSATIVE = "спортивные брюки",
		INSTRUMENTAL = "спортивными брюками",
		PREPOSITIONAL = "спортивных брюках",
	)

/obj/item/clothing/under/pants/jeans
	name = "jeans"
	desc = "Обычные прочные синие джинсы."
	icon_state = "jeans"
	item_color = "jeans"

/obj/item/clothing/under/pants/jeans/get_ru_names()
	return alist(
		NOMINATIVE = "джинсы",
		GENITIVE = "джинсов",
		DATIVE = "джинсам",
		ACCUSATIVE = "джинсы",
		INSTRUMENTAL = "джинсами",
		PREPOSITIONAL = "джинсах",
	)

/obj/item/clothing/under/pants/khaki
	name = "khaki pants"
	desc = "Пара брюк пыльно-бежевого цвета."
	icon_state = "khaki"
	item_color = "khaki"

/obj/item/clothing/under/pants/khaki/get_ru_names()
	return alist(
		NOMINATIVE = "брюки цвета хаки",
		GENITIVE = "брюк цвета хаки",
		DATIVE = "брюкам цвета хаки",
		ACCUSATIVE = "брюки цвета хаки",
		INSTRUMENTAL = "брюками цвета хаки",
		PREPOSITIONAL = "брюках цвета хаки",
	)

/obj/item/clothing/under/pants/camo
	name = "camo pants"
	desc = "Брюки с лесным камуфляжем. Не самый удачный выбор для космической станции."
	icon_state = "camopants"
	item_color = "camopants"

/obj/item/clothing/under/pants/camo/get_ru_names()
	return alist(
		NOMINATIVE = "камуфляжные брюки",
		GENITIVE = "камуфляжных брюк",
		DATIVE = "камуфляжным брюкам",
		ACCUSATIVE = "камуфляжные брюки",
		INSTRUMENTAL = "камуфляжными брюками",
		PREPOSITIONAL = "камуфляжных брюках",
	)

/obj/item/clothing/under/pants/camo/commando
	armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 50)

/obj/item/clothing/under/pants/galifepants
	name = "check breeches"
	desc = "Штаны широкого фасона в бёдрах."
	icon_state = "galifepants"
	item_state = "galifepants"
	item_color = "galifepants"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/pants/galifepants/get_ru_names()
	return alist(
		NOMINATIVE = "галифе",
		GENITIVE = "галифе",
		DATIVE = "галифе",
		ACCUSATIVE = "галифе",
		INSTRUMENTAL = "галифе",
		PREPOSITIONAL = "галифе",
	)

/obj/item/clothing/under/pants/sandpants
	name = "long sand pants"
	desc = "Брюки песочного цвета, расклешённые от колена."
	icon_state = "sandpants"
	item_state = "sandpants"
	item_color = "sandpants"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/pants/sandpants/get_ru_names()
	return alist(
		NOMINATIVE = "расклешённые брюки песочного цвета",
		GENITIVE = "расклешённых брюк песочного цвета",
		DATIVE = "расклешённым брюкам песочного цвета",
		ACCUSATIVE = "расклешённые брюки песочного цвета",
		INSTRUMENTAL = "расклешёнными брюками песочного цвета",
		PREPOSITIONAL = "расклешённых брюках песочного цвета",
	)

/obj/item/clothing/under/pants/combat
	name = "combat pants"
	desc = "Тактические штаны для бойцов, следящих за модой."
	icon_state = "combat_pants"
	item_color = "combat_pants"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/uniform.dmi',
	)

/obj/item/clothing/under/pants/combat/get_ru_names()
	return alist(
		NOMINATIVE = "тактические брюки",
		GENITIVE = "тактических брюк",
		DATIVE = "тактическим брюкам",
		ACCUSATIVE = "тактические брюки",
		INSTRUMENTAL = "тактическими брюками",
		PREPOSITIONAL = "тактических брюках",
	)
