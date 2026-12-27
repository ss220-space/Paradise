//Ponchos!

/obj/item/clothing/neck/poncho
	name = "classic poncho"
	desc = "Защищает от палящего солнца и помогает беречь силы в пустыне. Пригоршня кредитов — и оно Ваше."
	icon_state = "classicponcho"
	dying_key = DYE_REGISTRY_PONCHO
	var/flipped = FALSE
	item_color = "classic"
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/neck.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/neck.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/neck.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/neck.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/neck.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/neck.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/neck.dmi',
		SPECIES_DRACONOID =  'icons/mob/clothing/species/unathi/neck.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/neck.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/neck.dmi',
	)

/obj/item/clothing/neck/poncho/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho::name)
		return ..()
	return alist(
		NOMINATIVE = "классическое пончо",
		GENITIVE = "классического пончо",
		DATIVE = "классическому пончо",
		ACCUSATIVE = "классическое пончо",
		INSTRUMENTAL = "классическим пончо",
		PREPOSITIONAL = "классическом пончо",
	)

/obj/item/clothing/neck/poncho/update_icon_state()
	icon_state = "[item_color]poncho[flipped ? "_flip" : ""]"

/obj/item/clothing/neck/poncho/click_alt(mob/living/carbon/human/user)
	if(!(src in user))
		return NONE
	flip(user)
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/neck/poncho/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(flipped)
		flipped = FALSE
		update_icon(UPDATE_ICON_STATE)

/obj/item/clothing/neck/poncho/equipped(mob/user, slot, initial)
	. = ..()
	if(ishuman(user))
		var/mob/living/carbon/human/human = user
		if((slot != human.neck) && flipped)
			flipped = FALSE
			update_icon(UPDATE_ICON_STATE)

/obj/item/clothing/neck/poncho/proc/flip(mob/living/carbon/human/user)
	if(!ishuman(user))
		return
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		to_chat(user, span_warning("Невозможно сделать это сейчас!"))
		return
	if(user.neck != src)
		to_chat(user, span_warning("Чтобы перекинуть пончо, сначала наденьте его!"))
		return
	flipped = !flipped
	update_icon(UPDATE_ICON_STATE)
	if(flipped)
		to_chat(user, "You flip [src] behind your back.")
	else
		to_chat(user, "You flip [src] to its normal position.")
	user.update_worn_neck()

/obj/item/clothing/neck/poncho/red
	name = "red poncho"
	desc = "Пончо цвета закатного солнца. Так и чувствуешь себя разбойником."
	icon_state = "redponcho"
	item_color = "red"

/obj/item/clothing/neck/poncho/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красное пончо",
		GENITIVE = "красного пончо",
		DATIVE = "красному пончо",
		ACCUSATIVE = "красное пончо",
		INSTRUMENTAL = "красным пончо",
		PREPOSITIONAL = "красном пончо",
	)

/obj/item/clothing/neck/poncho/orange
	name = "orange poncho"
	desc = "В таком пончо особенно приятно подурачиться."
	icon_state = "orangeponcho"
	item_color = "orange"

/obj/item/clothing/neck/poncho/orange/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/orange::name)
		return ..()
	return alist(
		NOMINATIVE = "оранжевое пончо",
		GENITIVE = "оранжевого пончо",
		DATIVE = "оранжевому пончо",
		ACCUSATIVE = "оранжевое пончо",
		INSTRUMENTAL = "оранжевым пончо",
		PREPOSITIONAL = "оранжевом пончо",
	)

/obj/item/clothing/neck/poncho/yellow
	name = "yellow poncho"
	desc = "Сувенир прямиком из Нового Нового Мехико. Привет, амиго!"
	icon_state = "yellowponcho"
	item_color = "yellow"

/obj/item/clothing/neck/poncho/yellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/yellow::name)
		return ..()
	return alist(
		NOMINATIVE = "жёлтое пончо",
		GENITIVE = "жёлтого пончо",
		DATIVE = "жёлтому пончо",
		ACCUSATIVE = "жёлтое пончо",
		INSTRUMENTAL = "жёлтым пончо",
		PREPOSITIONAL = "жёлтом пончо",
	)

/obj/item/clothing/neck/poncho/green
	name = "green poncho"
	desc = "Узор на ткани очень удачно продолжает линию усов."
	icon_state = "greenponcho"
	item_color = "green"

/obj/item/clothing/neck/poncho/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/green::name)
		return ..()
	return alist(
		NOMINATIVE = "зелёное пончо",
		GENITIVE = "зелёного пончо",
		DATIVE = "зелёному пончо",
		ACCUSATIVE = "зелёное пончо",
		INSTRUMENTAL = "зелёным пончо",
		PREPOSITIONAL = "зелёном пончо",
	)

/obj/item/clothing/neck/poncho/blue
	name = "blue poncho"
	desc = "Современный наряд охотника за головами, скрывающий его снаряжение."
	icon_state = "blueponcho"
	item_color = "blue"

/obj/item/clothing/neck/poncho/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синее пончо",
		GENITIVE = "синего пончо",
		DATIVE = "синему пончо",
		ACCUSATIVE = "синее пончо",
		INSTRUMENTAL = "синим пончо",
		PREPOSITIONAL = "синем пончо",
	)

/obj/item/clothing/neck/poncho/purple
	name = "purple poncho"
	desc = "Когда современные дизайнеры решают испортить классику."
	icon_state = "purpleponcho"
	item_color = "purple"

/obj/item/clothing/neck/poncho/purple/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/purple::name)
		return ..()
	return alist(
		NOMINATIVE = "фиолетовое пончо",
		GENITIVE = "фиолетового пончо",
		DATIVE = "фиолетовому пончо",
		ACCUSATIVE = "фиолетовое пончо",
		INSTRUMENTAL = "фиолетовым пончо",
		PREPOSITIONAL = "фиолетовом пончо",
	)

/obj/item/clothing/neck/poncho/white
	name = "white poncho"
	desc = "Точная копия пончо знаменитого стрелка Нового Фронтира. Того самого, что погиб в перестрелке."
	icon_state = "whiteponcho"
	item_color = "white"

/obj/item/clothing/neck/poncho/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/white::name)
		return ..()
	return alist(
		NOMINATIVE = "белое пончо",
		GENITIVE = "белого пончо",
		DATIVE = "белому пончо",
		ACCUSATIVE = "белое пончо",
		INSTRUMENTAL = "белым пончо",
		PREPOSITIONAL = "белом пончо",
	)

/obj/item/clothing/neck/poncho/black
	name = "black poncho"
	desc = "На этикетке написано: \"Не разгоняйте лошадь быстрее 88 миль в час, иначе нарушите петлю времени\"."
	icon_state = "blackponcho"
	item_color = "black"

/obj/item/clothing/neck/poncho/black/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/black::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрное пончо",
		GENITIVE = "чёрного пончо",
		DATIVE = "чёрному пончо",
		ACCUSATIVE = "чёрное пончо",
		INSTRUMENTAL = "чёрным пончо",
		PREPOSITIONAL = "чёрном пончо",
	)

/obj/item/clothing/neck/poncho/ponchoshame
	name = "poncho of shame"
	desc = "Вы так долго притворялись мексиканцем, что стали с этим пончо неразлучны. Буквально."
	icon_state = "ponchoshame"
	item_color = "shame"
	undyeable = TRUE

/obj/item/clothing/neck/poncho/ponchoshame/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/ponchoshame::name)
		return ..()
	return alist(
		NOMINATIVE = "пончо позора",
		GENITIVE = "пончо позора",
		DATIVE = "пончо позора",
		ACCUSATIVE = "пончо позора",
		INSTRUMENTAL = "пончо позора",
		PREPOSITIONAL = "пончо позора",
	)

/obj/item/clothing/neck/poncho/ponchoshame/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/neck/poncho/security
	name = "corporate poncho"
	desc = "Пончо в корпоративных цветах, при его виде пропадает желание нелегально пересекать сектор"
	icon_state = "secponcho"
	item_color = "sec"

/obj/item/clothing/neck/poncho/security/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/security::name)
		return ..()
	return alist(
		NOMINATIVE = "корпоративное пончо",
		GENITIVE = "корпоративного пончо",
		DATIVE = "корпоративному пончо",
		ACCUSATIVE = "корпоративное пончо",
		INSTRUMENTAL = "корпоративным пончо",
		PREPOSITIONAL = "корпоративном пончо",
	)

/obj/item/clothing/neck/poncho/mime
	name = "black and white poncho"
	desc = "Пёстрый узор образует очертания черепа на спине."
	icon_state = "mimeponcho"
	item_color = "mime"

/obj/item/clothing/neck/poncho/mime/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/mime::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрно-белое пончо",
		GENITIVE = "чёрно-белого пончо",
		DATIVE = "чёрно-белому пончо",
		ACCUSATIVE = "чёрно-белое пончо",
		INSTRUMENTAL = "чёрно-белым пончо",
		PREPOSITIONAL = "чёрно-белом пончо",
	)

/obj/item/clothing/neck/poncho/rainbow
	name = "multicolored poncho"
	desc = "Пользуется популярностью у пацифистов и прочих любителей расслабиться."
	icon_state = "rainbowponcho"
	item_color = "rainbow"

/obj/item/clothing/neck/poncho/rainbow/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/rainbow::name)
		return ..()
	return alist(
		NOMINATIVE = "разноцветное пончо",
		GENITIVE = "разноцветного пончо",
		DATIVE = "разноцветному пончо",
		ACCUSATIVE = "разноцветное пончо",
		INSTRUMENTAL = "разноцветным пончо",
		PREPOSITIONAL = "разноцветном пончо",
	)

/obj/item/clothing/neck/poncho/tactical
	name = "tactical poncho"
	desc = "Короткое чёрное пончо для работы в жарких уголках космоса."
	icon_state = "tacticalponcho"
	item_color = "tactical"
	sprite_sheets = list()
	undyeable = TRUE

/obj/item/clothing/neck/poncho/tactical/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/poncho/tactical::name)
		return ..()
	return alist(
		NOMINATIVE = "тактическое пончо",
		GENITIVE = "тактического пончо",
		DATIVE = "тактическому пончо",
		ACCUSATIVE = "тактическое пончо",
		INSTRUMENTAL = "тактическим пончо",
		PREPOSITIONAL = "тактическом пончо",
	)
