/*
CONTAINS:
BEDSHEETS
LINEN BINS
*/

/obj/item/bedsheet
	name = "bedsheet"
	desc = "Удивительно мягкое льняное одеяло."
	icon_state = "sheet"
	item_state = "sheet"
	item_flags = NO_PIXEL_RANDOM_DROP
	layer = 4.0
	throwforce = 1
	throw_speed = 1
	throw_range = 2
	w_class = WEIGHT_CLASS_TINY
	item_color = "white"
	resistance_flags = FLAMMABLE
	slot_flags = ITEM_SLOT_NECK
	drop_sound = 'sound/items/handling/drop/cloth_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/cloth_pickup.ogg'
	dying_key = DYE_REGISTRY_BEDSHEET
	dog_fashion = /datum/dog_fashion/head/ghost
	var/list/dream_messages = list("white")
	var/list/nightmare_messages = list("black")
	var/comfort = 0.5

	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/neck.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/neck.dmi',
	)

/obj/item/bedsheet/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло",
		GENITIVE = "одеяла",
		DATIVE = "одеялу",
		ACCUSATIVE = "одеяло",
		INSTRUMENTAL = "одеялом",
		PREPOSITIONAL = "одеяле",
	)

/obj/item/bedsheet/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/bed_tuckable, mapload, 0, 0, 0)

/obj/item/bedsheet/attack_self(mob/user)
	user.drop_from_active_hand()
	if(layer == initial(layer))
		layer = 5
	else
		layer = initial(layer)
	add_fingerprint(user)
	return

/obj/item/bedsheet/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		if(loc == user && !user.can_unEquip(src))
			add_fingerprint(user)
			return ATTACK_CHAIN_PROCEED
		var/obj/item/stack/sheet/cloth/cloth = new(drop_location(), 3)
		transfer_fingerprints_to(cloth)
		cloth.add_fingerprint(user)
		to_chat(user, span_notice("Вы рвёте [declent_ru(ACCUSATIVE)] в клочья."))
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/bedsheet/blue
	icon_state = "sheetblue"
	item_color = "blue"
	dream_messages = list("синий")
	nightmare_messages = list("кровь вокса")

/obj/item/bedsheet/green
	icon_state = "sheetgreen"
	item_color = "green"
	dream_messages = list("зелёный")
	nightmare_messages = list("плоть унатха")

/obj/item/bedsheet/orange
	icon_state = "sheetorange"
	item_color = "orange"
	dream_messages = list("оранжевый")
	nightmare_messages = list("взрывающийся фрукт")

/obj/item/bedsheet/purple
	icon_state = "sheetpurple"
	item_color = "purple"
	dream_messages = list("фиолетовый цвет")
	nightmare_messages = list("кровь серого")

/obj/item/bedsheet/patriot
	name = "Zaza ambassador"
	desc = "Вы явно владеете Зазой."
	icon_state = "sheetzaza"
	item_color = "sheetzaza"
	dream_messages = list("Зазе", "качалке", "свободе")
	nightmare_messages = list("тюрьме", "наручниках")

/obj/item/bedsheet/patriot/get_ru_names()
	return alist(
		NOMINATIVE = "амбассадор Заза",
		GENITIVE = "амбассадора Заза",
		DATIVE = "амбассадору Зазе",
		ACCUSATIVE = "амбассадора Зазу",
		INSTRUMENTAL = "амбассадором Зазой",
		PREPOSITIONAL = "амбассадоре Зазе",
	)

/obj/item/bedsheet/rainbow
	name = "rainbow bedsheet"
	desc = "Разноцветное одеяло. На самом деле это несколько разных простыней, разрезанных и сшитых вместе."
	icon_state = "sheetrainbow"
	item_color = "rainbow"
	dream_messages = list("красный", "оранжевый", "жёлтый", "зелёный", "синий", "фиолетовый", "радуга")
	nightmare_messages = list("зелёный", "клувн", "кЛуВн На ПоЛу")

/obj/item/bedsheet/rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "радужное одеяло",
		GENITIVE = "радужного одеяла",
		DATIVE = "радужному одеялу",
		ACCUSATIVE = "радужное одеяло",
		INSTRUMENTAL = "радужным одеялом",
		PREPOSITIONAL = "радужном одеяле",
	)

/obj/item/bedsheet/red
	icon_state = "sheetred"
	item_color = "red"
	dream_messages = list("красный")
	nightmare_messages = list("мясные ошмётки")

/obj/item/bedsheet/yellow
	icon_state = "sheetyellow"
	item_color = "yellow"
	dream_messages = list("жёлтый")
	nightmare_messages = list("шкафчик, полный банановой кожуры")

/obj/item/bedsheet/black
	icon_state = "sheetblack"
	item_color = "sheetblack"
	dream_messages = list("чёрный")
	nightmare_messages = list("пустота космоса")

/obj/item/bedsheet/mime
	name = "mime's blanket"
	desc = "Очень успокаивающее полосатое одеяло. Весь шум будто стихает, когда вы укрываетесь им с головой."
	icon_state = "sheetmime"
	item_color = "mime"
	dream_messages = list("тишина", "жесты", "бледное лицо", "разверстый рот", "мим")
	nightmare_messages = list("хонк", "смех", "розыгрыш", "шутка", "улыбающееся лицо", "клоун")

/obj/item/bedsheet/mime/get_ru_names()
	return alist(
		NOMINATIVE = "мимский плед",
		GENITIVE = "мимского пледа",
		DATIVE = "мимскому пледу",
		ACCUSATIVE = "мимский плед",
		INSTRUMENTAL = "мимским пледом",
		PREPOSITIONAL = "мимском пледе",
	)

/obj/item/bedsheet/clown
	name = "clown's blanket"
	desc = "Радужное одеяло с вплетённой клоунской маской. Слегка пахнет бананами."
	icon_state = "sheetclown"
	item_color = "clown"
	dream_messages = list("хонк", "смех", "розыгрыш", "шутка", "улыбающееся лицо", "клоун")
	nightmare_messages = list("тишина", "жесты", "бледное лицо", "разверстый рот", "мим")

/obj/item/bedsheet/clown/get_ru_names()
	return alist(
		NOMINATIVE = "клоунское одеяло",
		GENITIVE = "клоунского одеяла",
		DATIVE = "клоунскому одеялу",
		ACCUSATIVE = "клоунское одеяло",
		INSTRUMENTAL = "клоунским одеялом",
		PREPOSITIONAL = "клоунском одеяле",
	)

/obj/item/bedsheet/captain
	name = "captain's bedsheet."
	desc = "На нём символ \"НаноТрейзен\"; оно соткано из революционно нового вида нитей, гарантированно имеющих 0,01% проницаемости для большинства нехимических веществ. Популярно среди большинства современных капитанов."
	icon_state = "sheetcaptain"
	item_color = "captain"
	dream_messages = list("власть", "золотой ID", "солнцезащитные очки", "зелёный диск", "антикварный пистолет", "капитан")
	nightmare_messages = list("комдом", "клоун с полным доступом", "Синдикат")

/obj/item/bedsheet/captain/get_ru_names()
	return alist(
		NOMINATIVE = "капитанский плед",
		GENITIVE = "капитанского пледа",
		DATIVE = "капитанскому пледу",
		ACCUSATIVE = "капитанский плед",
		INSTRUMENTAL = "капитанским пледом",
		PREPOSITIONAL = "капитанском пледе",
	)

/obj/item/bedsheet/rd
	name = "research director's bedsheet"
	desc = "Похоже, на нём эмблема колбы; оно сделано из огнестойкого материала, хотя вряд ли защитит вас от пожаров, с которыми вы сталкиваетесь каждый день."
	icon_state = "sheetrd"
	item_color = "director"
	dream_messages = list("власть", "бомба", "мех", "лицехват", "безумный смех", "директор исследований")
	nightmare_messages = list("токсины, полные плазмы", "УЛУЧШИТЕ СЛИПЕРЫ", "ИИ, гусь, смазка")

/obj/item/bedsheet/rd/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло научного руководителя",
		GENITIVE = "одеяла научного руководителя",
		DATIVE = "одеялу научного руководителя",
		ACCUSATIVE = "одеяло научного руководителя",
		INSTRUMENTAL = "одеялом научного руководителя",
		PREPOSITIONAL = "одеяле научного руководителя",
	)

/obj/item/bedsheet/rd/royal_cape
	name = "Royal Cape of the Liberator"
	desc = "Величественный."
	dream_messages = list("шахта", "камень", "голем", "свобода", "делать что угодно")

/obj/item/bedsheet/rd/royal_cape/get_ru_names()
	return alist(
		NOMINATIVE = "королевская мантия Освободителя",
		GENITIVE = "королевской мантии Освободителя",
		DATIVE = "королевской мантии Освободителя",
		ACCUSATIVE = "королевскую мантию Освободителя",
		INSTRUMENTAL = "королевской мантией Освободителя",
		PREPOSITIONAL = "королевской мантии Освободителя",
	)

/obj/item/bedsheet/medical
	name = "medical blanket"
	desc = "Это стерилизованное* одеяло, часто используемое в медбее.<br> <i>*Стерилизация аннулируется, если на станции присутствует вирусолог.</i>"
	icon_state = "sheetmedical"
	item_state = "sheetmedical"
	dream_messages = list("исцеление", "жизнь", "хирургия", "врач")
	nightmare_messages = list("смерть", "клонирование", "криокапсула отключена")

/obj/item/bedsheet/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медицинское одеяло",
		GENITIVE = "медицинского одеяла",
		DATIVE = "медицинскому одеялу",
		ACCUSATIVE = "медицинское одеяло",
		INSTRUMENTAL = "медицинским одеялом",
		PREPOSITIONAL = "медицинском одеяле",
	)

/obj/item/bedsheet/cmo
	name = "chief medical officer's bedsheet"
	desc = "Это стерилизованное одеяло с эмблемой креста. На нём немного кошачьей шерсти — вероятно, от Рантайма."
	icon_state = "sheetcmo"
	item_state = "sheetcmo"
	dream_messages = list("власть", "исцеление", "жизнь", "хирургия", "кот", "главный врач")
	nightmare_messages = list("химики варят мет", "где дефибриллятор", "нет биомассы", "гипоспрей украли")

/obj/item/bedsheet/cmo/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло главного врача",
		GENITIVE = "одеяла главного врача",
		DATIVE = "одеялу главного врача",
		ACCUSATIVE = "одеяло главного врача",
		INSTRUMENTAL = "одеялом главного врача",
		PREPOSITIONAL = "одеяле главного врача",
	)

/obj/item/bedsheet/hos
	name = "head of security's bedsheet"
	desc = "Оно украшено эмблемой щита. Преступность не спит, а вы — спите, но вы всё ещё ЗАКОН!"
	icon_state = "sheethos"
	item_color = "hosred"
	dream_messages = list("власть", "наручники", "дубинка", "светошумовая граната", "солнцезащитные очки", "глава службы безопасности")
	nightmare_messages = list("клоун", "ящик с инструментами", "щИтКуРы", "зачем вы посадили их на 50 минут")

/obj/item/bedsheet/hos/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло ГСБ",
		GENITIVE = "одеяла ГСБ",
		DATIVE = "одеялу ГСБ",
		ACCUSATIVE = "одеяло ГСБ",
		INSTRUMENTAL = "одеялом ГСБ",
		PREPOSITIONAL = "одеяле ГСБ",
	)

/obj/item/bedsheet/hop
	name = "head of personnel's bedsheet"
	desc = "Оно украшено эмблемой ключа. Для тех редких моментов, когда можно отдохнуть и пообниматься с Ианом, пока никто не орёт на вас по рации."
	icon_state = "sheethop"
	item_color = "hop"
	dream_messages = list("власть", "обязанность", "компьютер", "ID", "корги", "глава персонала")
	nightmare_messages = list("неправильные бумаги", "клоун с полным доступом", "50 открытых слотов клоуна", "мёртвый Иан")

/obj/item/bedsheet/hop/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло главы персонала",
		GENITIVE = "одеяла главы персонала",
		DATIVE = "одеялу главы персонала",
		ACCUSATIVE = "одеяло главы персонала",
		INSTRUMENTAL = "одеялом главы персонала",
		PREPOSITIONAL = "одеяле главы персонала",
	)

/obj/item/bedsheet/ce
	name = "chief engineer's bedsheet"
	desc = "Оно украшено эмблемой гаечного ключа. Оно сильно отражает свет и устойчиво к пятнам, так что можно не бояться испачкать его маслом."
	icon_state = "sheetce"
	item_color = "chief"
	dream_messages = list("власть", "двигатель", "электроинструменты", "ЛКП", "попугай", "Поли", "главный инженер")
	nightmare_messages = list("взломанный шлюз", "бомба Синдиката", "ОХ, БЛЯТЬ, ОНА СБЕЖАЛА!", "Instability")

/obj/item/bedsheet/ce/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло главного инженера",
		GENITIVE = "одеяла главного инженера",
		DATIVE = "одеялу главного инженера",
		ACCUSATIVE = "одеяло главного инженера",
		INSTRUMENTAL = "одеялом главного инженера",
		PREPOSITIONAL = "одеяле главного инженера",
	)

/obj/item/bedsheet/qm
	name = "quartermaster's bedsheet"
	desc = "Оно украшено эмблемой ящика с серебряной окантовкой.  Довольно прочное — как раз то, на чём можно поваляться после тяжёлого дня бумажной работы."
	icon_state = "sheetqm"
	item_color = "qm"
	dream_messages = list("шаттл", "ящик", "ленивец", "квартирмейстер", "деньги")
	nightmare_messages = list("лысый человек в маске", "нет очков", "нет руда", "пеплоходцы", "заминированный аванпост")

/obj/item/bedsheet/qm/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло квартирмейстера",
		GENITIVE = "одеяла квартирмейстера",
		DATIVE = "одеялу квартирмейстера",
		ACCUSATIVE = "одеяло квартирмейстера",
		INSTRUMENTAL = "одеялом квартирмейстера",
		PREPOSITIONAL = "одеяле квартирмейстера",
	)

/obj/item/bedsheet/brown
	icon_state = "sheetbrown"
	item_color = "cargo"
	dream_messages = list("коричневый")
	nightmare_messages = list("мертвая мартышка")

/obj/item/bedsheet/centcom
	name = "centcom bedsheet"
	desc = "Соткано из передовых нанонитей для тепла и богато украшено."
	icon_state = "sheetcentcom"
	item_color = "centcom"
	dream_messages = list("власть", "артиллерия", "конец")
	nightmare_messages = list("факс с жопой")

/obj/item/bedsheet/centcom/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло ЦК",
		GENITIVE = "одеяла ЦК",
		DATIVE = "одеялу ЦК",
		ACCUSATIVE = "одеяло ЦК",
		INSTRUMENTAL = "одеялом ЦК",
		PREPOSITIONAL = "одеяле ЦК",
	)

/obj/item/bedsheet/syndie
	name = "syndicate bedsheet"
	desc = "На нём эмблема Синдиката, и от него веет злом."
	icon_state = "sheetsyndie"
	item_color = "syndie"
	dream_messages = list("зелёный диск", "красный кристалл", "светящийся клинок")
	nightmare_messages = list("электрошоковая дубинка", "тазер", "лазеры", "ящик с инструментами")

/obj/item/bedsheet/syndie/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло синдиката",
		GENITIVE = "одеяла синдиката",
		DATIVE = "одеялу синдиката",
		ACCUSATIVE = "одеяло синдиката",
		INSTRUMENTAL = "одеялом синдиката",
		PREPOSITIONAL = "одеяле синдиката",
	)

/obj/item/bedsheet/cult
	name = "cultist's bedsheet"
	desc = "Если уснуть под ним, вам может присниться Нар'Си. Оно довольно потрёпанное и светится потусторонним присутствием."
	icon_state = "sheetcult"
	item_color = "cult"
	dream_messages = list("парящий красный кристалл", "светящийся меч", "кровавый символ", "огромная человекоподобная фигура")
	nightmare_messages = list("парящий красный кристалл", "светящийся меч", "кровавый символ", "огромная человекоподобная фигура")

/obj/item/bedsheet/cult/get_ru_names()
	return alist(
		NOMINATIVE = "культиское одеяло",
		GENITIVE = "культиского одеяла",
		DATIVE = "культискому одеялу",
		ACCUSATIVE = "культиское одеяло",
		INSTRUMENTAL = "культиским одеялом",
		PREPOSITIONAL = "культиском одеяле",
	)

/obj/item/bedsheet/wiz
	name = "wizard's bedsheet"
	desc = "Особая ткань, зачарованная магией, чтобы ночь была волшебной. Оно даже светится!"
	icon_state = "sheetwiz"
	item_color = "wiz"
	dream_messages = list("книга", "взрыв", "молния", "посох", "скелет", "мантия", "магия", "борода")
	nightmare_messages = list("ящик с инструментами", "солнечные панели")

/obj/item/bedsheet/wiz/get_ru_names()
	return alist(
		NOMINATIVE = "одеяло волшебника",
		GENITIVE = "одеяла волшебника",
		DATIVE = "одеялу волшебника",
		ACCUSATIVE = "одеяло волшебника",
		INSTRUMENTAL = "одеялом волшебника",
		PREPOSITIONAL = "одеяле волшебника",
	)

/obj/structure/bedsheetbin
	name = "linen bin"
	desc = "Корзина для белья. Выглядит довольно уютно."
	icon_state = "linenbin_full"
	anchored = TRUE
	resistance_flags = FLAMMABLE
	max_integrity = 70
	var/amount = 20
	var/list/sheets = list()
	var/obj/item/hidden = null

/obj/structure/bedsheetbin/get_ru_names()
	return alist(
		NOMINATIVE = "корзина для белья",
		GENITIVE = "корзины для белья",
		DATIVE = "корзине для белья",
		ACCUSATIVE = "корзину для белья",
		INSTRUMENTAL = "корзиной для белья",
		PREPOSITIONAL = "корзине для белья",
	)

/obj/structure/bedsheetbin/examine(mob/user)
	. = ..()
	if(amount < 1)
		. += span_notice("В корзине нет простыней.")
	else if(amount == 1)
		. += span_notice("В корзине одна простыня.")
	else
		. += span_notice("В корзине [amount] простын[DECL_YA_I_EY(amount)].")

/obj/structure/bedsheetbin/update_icon_state()
	switch(amount)
		if(0)
			icon_state = "linenbin_empty"
		if(1 to 10)
			icon_state = "linenbin_half"
		else
			icon_state = "linenbin_full"

/obj/structure/bedsheetbin/fire_act(exposed_temperature, exposed_volume)
	if(amount)
		amount = 0
		update_icon(UPDATE_ICON_STATE)
	..()

/obj/structure/bedsheetbin/burn()
	amount = 0
	extinguish()
	update_icon(UPDATE_ICON_STATE)

/obj/structure/bedsheetbin/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/bedsheet))
		add_fingerprint(user)
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		sheets += I
		amount++
		to_chat(user, span_notice("Вы кладёте [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."))
		return ATTACK_CHAIN_BLOCKED_ALL

	//make sure there's sheets to hide it among, make sure nothing else is hidden in there.
	if(user.a_intent != INTENT_HARM && amount && !hidden && I.w_class < WEIGHT_CLASS_BULKY)
		add_fingerprint(user)
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		hidden = I
		to_chat(user, span_notice("Вы прячете [I.declent_ru(ACCUSATIVE)] среди простыней."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/bedsheetbin/attack_hand(mob/user)
	if(amount >= 1)
		amount--

		var/obj/item/bedsheet/B
		if(length(sheets) > 0)
			B = sheets[length(sheets)]
			sheets.Remove(B)

		else
			B = new /obj/item/bedsheet(loc)

		B.forceMove_turf()
		user.put_in_hands(B, ignore_anim = FALSE)
		to_chat(user, span_notice("Вы достаёте [B.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."))

		if(hidden)
			hidden.forceMove_turf()
			to_chat(user, span_notice("[DECLENT_RU_CAP(hidden, NOMINATIVE)] выпадает из [B.declent_ru(GENITIVE)]!"))
			hidden = null

	add_fingerprint(user)

/obj/structure/bedsheetbin/attack_tk(mob/user as mob)
	if(amount >= 1)
		amount--

		var/obj/item/bedsheet/B
		if(length(sheets) > 0)
			B = sheets[length(sheets)]
			sheets.Remove(B)

		else
			B = new /obj/item/bedsheet(loc)

		B.loc = loc
		to_chat(user, span_notice("Вы телекинетически извлекаете [B.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."))
		update_icon(UPDATE_ICON_STATE)

		if(hidden)
			hidden.loc = loc
			hidden = null
