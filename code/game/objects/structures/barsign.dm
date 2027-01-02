/obj/structure/sign/barsign // All Signs are 64 by 32 pixels, they take two tiles
	name = "Bar Sign"
	desc = "Барная вывеска без надписи."
	gender = FEMALE
	icon = 'icons/obj/barsigns.dmi'
	icon_state = "empty"
	req_access = list(ACCESS_BAR)
	max_integrity = 500
	integrity_failure = 250
	armor = list(MELEE = 20, BULLET = 20, LASER = 20, ENERGY = 100, BOMB = 0, BIO = 0, FIRE = 50, ACID = 50)
	var/list/barsigns=list()
	var/list/hiddensigns
	var/panel_open = FALSE

/obj/structure/sign/barsign/get_ru_names()
	return alist(
		NOMINATIVE = "вывеска бара",
		GENITIVE = "вывески бара",
		DATIVE = "вывеске бара",
		ACCUSATIVE = "вывеску бара",
		INSTRUMENTAL = "вывеской бара",
		PREPOSITIONAL = "вывеске бара",
	)

/obj/structure/sign/barsign/Initialize(mapload)
	. = ..()

	//filling the barsigns list
	for(var/bartype in subtypesof(/datum/barsign))
		var/datum/barsign/signinfo = new bartype
		if(!signinfo.hidden)
			barsigns += signinfo

	//randomly assigning a sign
	set_sign(pick(barsigns))

/obj/structure/sign/barsign/proc/set_sign(datum/barsign/sign)
	if(!istype(sign))
		return
	icon_state = sign.icon
	name = sign.name
	if(sign.ru_name)
		set_ru_names_suffix(" \"[sign.ru_name]\"")
	else
		ru_names = null
	if(sign.desc)
		desc = sign.desc
	else
		desc = "На ней горит надпись \"[sign.ru_name || name]\"."

/obj/structure/sign/barsign/obj_break(damage_flag)
	if(!broken && !(obj_flags & NODECONSTRUCT))
		broken = TRUE

/obj/structure/sign/barsign/deconstruct(disassembled = TRUE)
	new /obj/item/stack/sheet/metal(drop_location(), 2)
	new /obj/item/stack/cable_coil(drop_location(), 2)
	qdel(src)

/obj/structure/sign/barsign/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			playsound(src.loc, 'sound/effects/glasshit.ogg', 75, TRUE)
		if(BURN)
			playsound(src.loc, 'sound/items/welder.ogg', 100, TRUE)

/obj/structure/sign/barsign/attack_ai(mob/user as mob)
	return src.attack_hand(user)

/obj/structure/sign/barsign/attack_hand(mob/user as mob)
	if(!src.allowed(user))
		to_chat(user, span_notice("Доступ запрещён."))
		return
	if(broken || panel_open)
		to_chat(user, span_danger("Панель управления не отвечает."))
		return

	add_fingerprint(user)
	pick_sign(user)

/obj/structure/sign/barsign/screwdriver_act(mob/user, obj/item/I)
	if(!panel_open)
		to_chat(user, span_notice("Вы открываете сервисную панель."))
		set_sign(new /datum/barsign/hiddensigns/signoff)
		panel_open = TRUE

	else
		to_chat(user, span_notice("Вы закрываете сервисную панель."))
		if(!broken && !(obj_flags & EMAGGED))
			set_sign(pick(barsigns))
		else if(obj_flags & EMAGGED)
			set_sign(new /datum/barsign/hiddensigns/syndibarsign)
		else
			set_sign(new /datum/barsign/hiddensigns/empbarsign)

		panel_open = FALSE

	return TRUE

/obj/structure/sign/barsign/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(iscoil(I))
		add_fingerprint(user)
		if(!panel_open)
			to_chat(user, span_warning("Сначала откройте сервисную панель!"))
			return ATTACK_CHAIN_PROCEED
		if(obj_flags & EMAGGED) //Emagged, not broken by EMP
			to_chat(user, span_warning("Вывеска не подлежит ремонту!"))
			return ATTACK_CHAIN_PROCEED
		if(!broken)
			to_chat(user, span_warning("Вывеска исправна!"))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/stack/cable_coil/coil = I
		if(!coil.use(2))
			to_chat(user, span_warning("Нужно не меньше двух отрезков кабеля!"))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы заменяете сгоревшую проводку."))
		broken = FALSE
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/structure/sign/barsign/emp_act(severity)
	. = ..()
	set_sign(new /datum/barsign/hiddensigns/empbarsign)
	broken = TRUE

/obj/structure/sign/barsign/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(broken || (obj_flags & EMAGGED))
		if(user)
			to_chat(user, span_warning("Ничего не происходит!"))
		return FALSE
	addtimer(CALLBACK(src, PROC_REF(post_emag)), 10 SECONDS)
	if(user)
		to_chat(user, span_notice("Вы проводите емагом по считывателю вывески. Идёт перехват управления..."))
	return TRUE

/obj/structure/sign/barsign/proc/post_emag()
	if(broken || (obj_flags & EMAGGED))
		return
	set_sign(new /datum/barsign/hiddensigns/syndibarsign)
	obj_flags |= EMAGGED
	req_access = list(ACCESS_SYNDICATE)

/// Asks `user` which sign to show and sets it. Does nothing when `user` has no client to answer, such as a mob driven by AI.
/obj/structure/sign/barsign/proc/pick_sign(mob/user)
	var/list/choices = list()
	for(var/datum/barsign/sign as anything in barsigns)
		choices[sign.ru_name || sign.name] = sign
	var/choice = tgui_input_list(user, "Выберите надпись.", "Вывеска бара", choices)
	if(!choice)
		return
	set_sign(choices[choice])

/////////////////////////////////////////////////////////////////////////////////
//Code below is to define useless variables for datums. It errors without these//
/////////////////////////////////////////////////////////////////////////////////
/datum/barsign
	var/name = "Name"
	/// Localized lettering used when choosing and examining a design.
	var/ru_name
	var/icon = "Icon"
	var/desc = "desc"
	var/hidden = 0

//////////////////////////////////////////////////////////////////////////////////////////////////////////////
//Anything below this is where all the specific signs are. If people want to add more signs, add them below.//
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
/datum/barsign/maltesefalcon
	name = "Maltese Falcon"
	ru_name = "Мальтийский сокол"
	icon = "maltesefalcon"
	desc = "Космический бар и гриль \"Мальтийский сокол\"."

/datum/barsign/thebark
	name = "The Bark"
	ru_name = "Гав"
	icon = "thebark"
	desc = "Любимый бар Иана."

/datum/barsign/harmbaton
	name = "The Harmbaton"
	ru_name = "Красный дубинатор"
	icon = "theharmbaton"
	desc = "Здесь и офицеры, и ассистенты могут как следует закусить."

/datum/barsign/thesingulo
	name = "The Singulo"
	ru_name = "Сингулярность"
	icon = "thesingulo"
	desc = "Сюда ходят те, кому не хочется, чтобы их узнали."

/datum/barsign/thedrunkcarp
	name = "The Drunk Carp"
	ru_name = "Пьяный карп"
	icon = "thedrunkcarp"
	desc = "Выпили? Не лезьте в воду."

/datum/barsign/scotchservinwill
	name = "Scotch Servin Willy's"
	ru_name = "У Вилли со скотчем"
	icon = "scotchservinwill"
	desc = "Вилли пошёл на повышение: был клоуном, стал барменом."

/datum/barsign/officerbeersky
	name = "Officer Beersky's"
	ru_name = "У офицера Пивски"
	icon = "officerbeersky"
	desc = "Чёрт побери, да здесь отличная выпивка!"

/datum/barsign/thecavern
	name = "The Cavern"
	ru_name = "Пещера"
	icon = "thecavern"
	desc = "Хорошая выпивка под хорошую музыку."

/datum/barsign/theouterspess
	name = "The Outer Spess"
	ru_name = "Открытый космос"
	icon = "theouterspess"
	desc = "Сам бар, к счастью, не в открытом космосе."

/datum/barsign/slipperyshots
	name = "Slippery Shots"
	ru_name = "Скользкие шоты"
	icon = "slipperyshots"
	desc = "С этими шотами прямая дорожка под стол!"

/datum/barsign/thegreytide
	name = "The Grey Tide"
	ru_name = "Серый прилив"
	icon = "thegreytide"
	desc = "Отложите ящик для инструментов и спокойно выпейте пива!"

/datum/barsign/honkednloaded
	name = "Honked 'n' Loaded"
	ru_name = "Хонк на взводе"
	icon = "honkednloaded"
	desc = "Хонк."

/datum/barsign/thenest
	name = "The Nest"
	ru_name = "Гнездо"
	icon = "thenest"
	desc = "После долгой ночи борьбы с преступностью здесь приятно пропустить стаканчик."

/datum/barsign/thecoderbus
	name = "The Coderbus"
	ru_name = "Кодобус"
	icon = "thecoderbus"
	desc = "Бар со спорной репутацией: рецепты напитков тут меняются без конца."

/datum/barsign/theadminbus
	name = "The Adminbus"
	ru_name = "Админбус"
	icon = "theadminbus"
	desc = "Заведение космических судей. Взрывают его всё же реже, чем зал суда."

/datum/barsign/oldcockinn
	name = "The Old Cock Inn"
	ru_name = "Старый петух"
	icon = "oldcockinn"
	desc = "От одного вида этой вывески становится тоскливо."

/datum/barsign/thewretchedhive
	name = "The Wretched Hive"
	ru_name = "Гнусный притон"
	icon = "thewretchedhive"
	desc = "По закону мы обязаны напомнить: прежде чем пить, проверьте, нет ли в бокале кислоты."

/datum/barsign/robustacafe
	name = "The Robusta Cafe"
	ru_name = "Кафе Робуста"
	icon = "robustacafe"
	desc = "Пять лет подряд здесь проходят самые смертоносные барные драки."

/datum/barsign/emergencyrumparty
	name = "The Emergency Rum Party"
	ru_name = "Аварийный запас рома"
	icon = "emergencyrumparty"
	desc = "Здесь всё ещё разливают напитки, которые запретили много лет назад."

/datum/barsign/combocafe
	name = "The Combo Cafe"
	ru_name = "Комбо-кафе"
	icon = "combocafe"
	desc = "На всю систему славится на редкость банальными сочетаниями напитков."

/datum/barsign/vladssaladbar
	name = "Vlad's Salad Bar"
	ru_name = "Салат-бар Влада"
	icon = "vladssaladbar"
	desc = "Владелец сменился. Уж больно часто Влад хватался за дробовик."

/datum/barsign/theshaken
	name = "The Shaken"
	ru_name = "Встряска"
	icon = "theshaken"
	desc = "Здесь коктейли взбалтывают, но не перемешивают."

/datum/barsign/thealenath
	name = "The Ale' Nath"
	ru_name = "Эль Нат"
	icon = "thealenath"
	desc = "Всё, приятель, хватит тебе \"Эй Нат\". Пора вызвать такси."

/datum/barsign/thealohasnackbar
	name = "The Aloha Snackbar"
	ru_name = "Алоха, закусочная"
	icon = "alohasnackbar"
	desc = "Безобидная вывеска тики-бара, сделанная со вкусом."

/datum/barsign/thenet
	name = "The Net"
	ru_name = "Сеть"
	icon = "thenet"
	desc = "Целое море информации о выпивке." //you couldn't come up with something better?

/datum/barsign/armok
	name = "Armok's Bar and Grill"
	ru_name = "Бар и гриль Армока"
	icon = "armokbar"
	desc = "Дворфам просьба не беспокоиться."

/datum/barsign/meadbay
	name = "Mead Bay"
	ru_name = "Медовушечный отсек"
	icon = "meadbay"
	desc = "Пожалуй, здесь Вас подлечат лучше, чем в настоящем медотсеке."

/datum/barsign/whiskeyimplant
	name = "Whiskey Implant"
	ru_name = "Виски-имплант"
	icon = "whiskeyimplant"
	desc = "Бар известен необычной подачей напитков. Вашего согласия не спрашивают."

/datum/barsign/redshirt
	name = "The Red Shirt"
	ru_name = "Красная рубашка"
	icon = "theredshirt"
	desc = "Среди знаменитых посетителей бара числятся: ..."

/datum/barsign/lv426
	name = "LV-426"
	ru_name = "LV-426"
	icon = "lv426"
	desc = "Выпить в модной лицевой маске явно важнее, чем сходить в медотсек."

/datum/barsign/zocalo
	name = "Zocalo"
	ru_name = "Сокало"
	icon = "zocalo"
	desc = "Раньше находился в Космоамерике."

/datum/barsign/fourtheemprah
	name = "4 The Emprah"
	ru_name = "За Импиратера"
	icon = "4theemprah"
	desc = "Здесь одинаково рады фанатикам, еретикам и посетителям с черепно-мозговыми травмами."

/datum/barsign/ishimura
	name = "Ishimura"
	ru_name = "Ишимура"
	icon = "ishimura"
	desc = "Славится отменным \"Браун Старом\" и вкусными крекерами."

/datum/barsign/tardis
	name = "Tardis"
	ru_name = "ТАРДИС"
	icon = "tardis"
	desc = "У этого заведения было как минимум 5343 воплощения."

/datum/barsign/quarks
	name = "Quark's"
	ru_name = "У Кварка"
	icon = "quarks"
	desc = "Завсегдатаи почему-то носят мезонные сканеры. Как старомодно."

/datum/barsign/tenforward
	name = "Ten Forward"
	ru_name = "Десятая палуба"
	icon = "tenforward"
	desc = "Вовсе не копия одного известного бара. И вообще, что за намёки?"

/datum/barsign/thepranicngpony
	name = "The Prancing Pony"
	ru_name = "Гарцующий пони"
	icon = "thepranicngpony"
	desc = "Слышь, коротышка, не любят тут тех, кто вынюхивает что-то про следопытов."

/datum/barsign/vault13
	name = "Vault 13"
	ru_name = "Убежище 13"
	icon = "vault13"
	desc = "Любые совпадения намеренны."

/datum/barsign/solaris
	name = "Solaris"
	ru_name = "Солярис"
	icon = "solaris"
	desc = "Когда плазменный гигант — не плазменный гигант? Когда это бар, где разливают плазму с плазменного гиганта."

/datum/barsign/thehive
	name = "The Hive"
	ru_name = "Улей"
	icon = "thehive"
	desc = "Заведение открыто в память о погибших на исследовательских станциях \"Нанотрейзен\" класса 4407."

/datum/barsign/cantina
	name = "Chalmun's Cantina"
	ru_name = "Кантина Чалмуна"
	icon = "cantina"
	desc = "Бар задумывался как нечто оригинальное. Одну и ту же мелодию здесь играют круглые сутки."

/datum/barsign/milliways42
	name = "Milliways 42"
	ru_name = "Миллиуэйз 42"
	icon = "milliways42"
	desc = "Это ещё не конец. Это начало, смысл и ответ на главный вопрос о том, что бы выпить."

/datum/barsign/timeofeve
	name = "The Time of Eve"
	ru_name = "Время Евы"
	icon = "thetimeofeve"
	desc = "Винтажные напитки 2453 года!"

/datum/barsign/spaceasshole
	name = "Space Asshole"
	ru_name = "Космический засранец"
	icon = "spaceasshole"
	desc = "С 2125 года ничего особо не изменилось: инженеры всё так же выпускают сингулярность, а от шахтёров скорее получишь по физиономии, чем дождёшься руды."

/datum/barsign/shitcur
	name = "SS1984 Shitcur"
	ru_name = "Щиткур SS1984"
	icon = "shitcur"
	desc = "Невиновность ничего не доказывает."

/datum/barsign/vacation
	name = "Digital Vacation"
	ru_name = "Цифровой отпуск"
	icon = "vacation"
	desc = "Отдохните от мира информации, преисполнившись свободой не выбирать!"

/datum/barsign/hiddensigns
	hidden = 1

//////////////////////////////////////
//Hidden signs list below this point//
//////////////////////////////////////
/datum/barsign/hiddensigns/empbarsign
	name = "Haywire Barsign"
	icon = "empbarsign"
	desc = "Что-то пошло совсем не так."

/datum/barsign/hiddensigns/syndibarsign
	name = "Syndi Cat Takeover"
	ru_name = "Кот Синдиката"
	icon = "syndibarsign"
	desc = "Синдикат или смерть."

/datum/barsign/hiddensigns/signoff
	name = "Bar Sign"
	icon = "empty"
	desc = "Похоже, вывеска выключена."
