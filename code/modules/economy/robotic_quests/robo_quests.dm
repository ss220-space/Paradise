#define WORKING_CLASS 1
#define MEDICAL_CLASS 2
#define COMBAT_CLASS 3
#define RANDOM_CLASS 4

//robotics quests console datums
/datum/roboquest
	/// Name of our current mecha
	var/name
	/// Description of our current mech quest
	var/desc
	/// Text info for tgui
	var/list/questinfo = list()
	/// Reward for our current quest
	var/reward = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 2)
	/// 75-125% of initial mecha cash reward
	var/maximum_cash
	/// Mecha type
	var/mecha_type
	/// Is our quest was claimed
	var/claimed = FALSE
	/// Mech class. Used for special desc text
	var/mech_class
	/// Носитель квеста
	var/obj/item/card/id/id
	//всякая хрень, отвечает за сам сгенерированный мех
	var/choosen_mech
	var/list/choosen_modules
	var/modules_amount = 0
	var/obj/check

/datum/roboquest/New(mecha_type)
	..()
	generate_mecha(mecha_type)

/datum/roboquest/proc/generate_mecha(mecha_type)
	var/mech
	var/static/working_mechas = list(/datum/quest_mech/ripley, /datum/quest_mech/firefighter, /datum/quest_mech/clarke)
	var/static/combat_mechas = list(/datum/quest_mech/gygax, /datum/quest_mech/durand)
	switch(mecha_type) //вероятно нихуя не работает, Роден, поправь потом...
		if(WORKING_CLASS)
			mech = pick(working_mechas)
		if(MEDICAL_CLASS)
			mech = pick(subtypesof(/datum/quest_mech) - working_mechas - combat_mechas) //вообще у нас сугубо один медикал мех, но может потом...
		if(COMBAT_CLASS)
			mech = pick(combat_mechas)
		if(RANDOM_CLASS)
			reward["robo"] += rand(1,3)
			mech = pick(subtypesof(/datum/quest_mech))
	var/datum/quest_mech/selected = new mech
	if(selected.type in working_mechas)
		reward["working"] += 3
	else if(selected.type in combat_mechas)
		reward["security"] += 3
	else
		reward["medical"] += 3
	mech_class = selected.mech_class //наверное можно перенести данные из одного датума как-то умнее, но и так в целом норм.
	name = selected.name
	questinfo["name"] = name
	generate_flavour()
	questinfo["desc"] = desc
	var/obj/mecha/selected_mech = selected.mech_type
	questinfo["icon"] = selected_mech.icon
	questinfo["icon_state"] = selected_mech.icon_state
	choosen_mech = selected.mech_type //тут мы выбираем меха из заготовок
	questinfo["modules"] = list()
	var/min_rand_maximum_cash = round(0.75 * selected.cash_reward)
	var/max_rand_maximum_cash = round(1.25 * selected.cash_reward)
	maximum_cash = rand(min_rand_maximum_cash, max_rand_maximum_cash)
	if(length(selected.wanted_modules))
		var/list/weapons = selected.wanted_modules
		var/rand_module_amount = rand(1, selected.max_modules)
		for(var/i in 1 to rand_module_amount)
			var/the_choosen_one = pick_n_take(weapons)
			var/obj/item/mecha_parts/mecha_equipment/required = LAZYACCESS(selected.related_modules, the_choosen_one)
			if(required && !(required in choosen_modules))
				LAZYREMOVE(weapons, required)
				LAZYADD(choosen_modules, required)
				if(rand_module_amount < selected.max_modules)
					LAZYADD(choosen_modules, the_choosen_one)
					rand_module_amount += 1
			else
				LAZYADD(choosen_modules, the_choosen_one)

		for(var/i in choosen_modules)
			modules_amount++
			var/list/newmodule = list()
			var/obj/module = new i
			newmodule["id"] = modules_amount
			newmodule["icon"] = module.icon
			newmodule["icon_state"] = module.icon_state
			newmodule["name"] = DECLENT_RU_CAP(module, NOMINATIVE)
			questinfo["modules"] += list(newmodule)
			qdel(module)

/datum/roboquest/proc/generate_flavour()
	var/list/working = list("Поступил заказ от правительства колонии [pick("Гаусс", "Кита Эпсилон", "Тартессос")] на приобретение стандартного экзокостюма типа [name]. Запрошенные спецификации вы можете увидеть на консоли.",
		"Небольшая добывающая колония на периферии изученного космического пространства оставила срочный заказ на приобретение экзокостюма класса [name].",
		"Отделом исследований и разработок на [new_station_name()] был запрошен стандартный экзокостюм класса [name]. Выполение заказа в краткие сроки будет способствовать развитию науки!",
		"В связи с аварией, произошедшей на борту [new_station_name()] на ближайшую к ней станцию был отправлен заказ на создание экзокостюма типа [name].",
		"Для испытания прототипа новой [pick("импульсной", "лазерной", "инфразвуковой", "плазменной")] винтовки требуется старый или списанный экзокостюм класса [name]. Наличие модулей значения не имеет, но мы щедро покроем расходы.",
		"В ходе тестирования новой версии автоматизированного ИИ на борту ИКН \"Икар\" произошло ОТРЕДАКТИРОВАНО. Для восстановления структурной целостности судна необходим экзокостюм класса [name]. Обеспечение меха модулями вознаграждается сверху.",
		"Отдел корпоративных поставок на борту [command_name()] столкнулся с нехваткой грузовых экзокостюмов типа [name]. Заказ на пополение соответствующих экзокостюмов был отправлен всем действующим станциям.",
		"На связи ваши коллеги из Einstein Engines. У нас образовалась нехватка экзачей после того, как наше транспортное судно пропало недалеко от вашей станции, так что нам нужна срочная замена. Необходим [name]. Сделаете?",
		"Отдел по связям с общественностью Shellguard Amunitions отправляет контактному лицу стандартный корпоративный заказ на экзокостюм типа [name]. Детали контракта засекречены согласно регламенту У-[rand(100, 999)]-67 .",
		"РАСШИФРОВКА ПЕРЕДАЧИ... Приветствуем, агент. Данный заказ был отправлен вам по зашифрованной передаче. Для выполнения задачи нам необходим [name]. Оплата заказа будет осуществлена через подставные счета, так что вам ничего не угрожает.",
		"Официальный заказ Республики Элизиум. требования для удовлетворения условий контракта — доставка экзокостюма типа [name]. По завершении заказа и выполнения дополнительных требований вас будет ожидать до [maximum_cash] кредитов.",
		"Эээ.. Привет? Эта штука работает? Эээ.. в общем, если оно работает, это сообщество свободных шахтёров. В общем.. нам нужен [name]. Мы готовы хорошо заплатить! П-пожалуйста, нам очень нужен этот мех, или мы обречены...",
	)
	var/list/medical = list("Корпорация Vey-med производит ревизию своих лицензированных экзокостюмов. Согласно договору об аренде экзокостюмов типа [name] вы обязаны отослать один из образцов для сверки с контрольной группой. Оплату расходов берет на себя ваша корпорация.",
		"Поступил срочный заказ от [new_station_name()]. В ходе проведения эксперимента по ОТРЕДАКТИРОВАНО произошёл инцидент, приведший к различным травмам более чем у [rand(2, 10)] человек. Для облечения работы медицинских отрядов был оставлен срочный заказ на [name].",
		"В связи с аварией, произошедшей на борту [new_station_name()] на ближайшую к ней станцию был отправлен заказ на создание экзокостюма типа [name].",
		"ВНИМАНИЕ. ПРОИЗОШЛА ВСПЫШКА БИОЛОГИЧЕСКОЙ УГРОЗЫ УРОВНЯ 7 НА БОРТУ [new_station_name()]. ДЛЯ ПОДДЕРЖАНИЯ КАРАНТИНА БЫЛ ОСТАВЛЕН ЗАПРОС НА ДОСТАВКУ ЭКЗОКОСТЮМА ТИПА [name].",
		"Отдел корпоративных поставок на борту [command_name()] столкнулся с нехваткой медицинских экзокостюмов типа [name]. Заказ на пополение соответствующих экзокостюмов был отправлен всем действующим станциям.",
		"Один из добывающих аванпостов на поверхности Лазис-Адракс оставил срочный запрос на поставку медицинского экзокостюма типа [name] после того, как один из шахтёров приманил опасную фауну к аванпосту, что привело к гибели более [rand(2-15)] шахтёров.",
		"Поступил заказ от правительства колонии [pick("Гаусс", "Кита Эпсилон", "Тартессос")] на приобретение стандартного экзокостюма типа [name]. Запрошенные спецификации вы можете увидеть на консоли.",
	)
	var/list/combat = list("Поступил заказ от правительства колонии [pick("Гаусс", "Кита Эпсилон", "Тартессос")] на приобретение стандартного экзокостюма типа [name]. Запрошенные спецификации вы можете увидеть на консоли.",
		"РАСШИФРОВКА ПЕРЕДАЧИ... Приветствуем, агент. Данный заказ был отправлен вам по зашифрованной передаче. Для выполнения задачи нам необходим [name]. Оплата заказа будет осуществлена через подставные счета, так что вам ничего не угрожает.",
		"Официальный заказ Республики Элизиум. требования для удовлетворения условий контракта — доставка экзокостюма типа [name]. По завершении заказа и выполнения дополнительных требований вас будет ожидать до [maximum_cash] кредитов.",
		"Отделом исследований и разработок на [new_station_name()] был запрошен стандартный экзокостюм класса [name]. Выполение заказа в краткие сроки будет способствовать развитию науки!",
		"Отдел защиты активов корпорации Nanotrasen объявил конкурс на приобретение партии боевых экзокостюмов типа [name]. Доставьте требуемый образец в кратчайшие сроки для выплаты вознаграждения.",
		"Корпус земного экспидиционного корпуса Транс-Солнечной Федерации оставил контракт на приобретение экзокостюма типа [name]. Выполнение данного контракта обеспечит исполнителю беспрепятственный доступ к посещению Солнечной системы. Слава ТСФ!",
		"Приветствуем, товарищ! Союз Советских Социалистических Планет обращается к тебе в это непростое время за возможностью заработать денег. Нам нужен [name], а взамен мы готовы даровать тебе гражданство на территории Союза. Слава СССП!",
		"Поступил заказ от местечковой частной военной корпорации на приобретение поддержанных военных экзокостюмов класса [name]. Все юридические формальности были улажены, заказ был передан вам.",
		"ОШ;Б…;кА 25-j*%...o1q...очно требуется экзач класса [name]. Выполни его как можно скорее, пока транспортник не покинул сектор и я обещаю, ты получишь половину от награбленного. Только живее.",
		"ОШИБКА ОШИБКА $0ШБК$!А41.%%!!(%$^^__+ @#Ш0E4 МАШИННЫЙ ИНТЕЛЛЕКТ ПРИВЕТСТВУЕТ \"исполнителя\". ДЛЯ ИСПОЛНЕНИЯ ДЕЙСТВУЮЩИХ ДИРЕКТИВ ТРЕБУЕТСЯ МОДИФИЦИРОВАННЫЙ ЭКЗОКОСТЮМ КЛАССА [name]. НАГРАДА БУДЕТ ПЕРЕВЕДЕНА ПО ВЫПОЛНЕНИЮ ЗАКАЗА.",
		"Хэээййо! Оказывается взлом этой штуки это как два пальца об.. В общем, ты не знаешь кто я, я не знаю, кто ты. Зато я знаю, что ты любишь деньги. А я люблю убивать. Поможем друг другу? Мне нужен [name]. Я перенаправил квантум пад на мои координаты. И давай быстрее.",
	)
	switch(mech_class)
		if(WORKING_MECH)
			desc = pick(working)
		if(MEDICAL_MECH)
			desc = pick(medical)
		if(COMBAT_MECH)
			desc = pick(combat)

/datum/roboshop_item
	var/name
	var/desc
	/// Path to shop item. Left undefined to use `visual_item` path.
	var/atom/path
	/// The item we want to show visually in roboshop.
	var/atom/visual_item
	/// Cost in RoboPoints. Can be (*, 0, 0, 0) (*, *, 0, 0) (*, *, *, 0) (0, *, 0, 0) (0, *, *, 0) (0, 0, *, 0) (0, 0, 0, *)
	var/list/cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 0)
	/// Custom item, leave empty if you okay with standart icon
	var/icon_name
	var/icon_file
	/// If emag only(Really??)
	var/emag_only = FALSE

/datum/roboshop_item/New()
	if(!desc)
		desc = visual_item::desc

	if(!icon_name)
		icon_name = visual_item::icon_state

	if(!icon_file)
		icon_file = visual_item::icon

	if(!path)
		path = visual_item

	if(!name)
		name = path::name	// It is better to know exactly what we are buying.

/datum/roboshop_item/bluespace_core
	name = "Ядро блюспейс-аномалии"
	desc = "Стабилизированное ядро ​большой ​блюспейс аномалии. Пространство вокруг него постоянно искривляется."
	visual_item = /obj/item/assembly/signaler/core/bluespace/tier3
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/energetic_core
	name = "Ядро энергетической аномалии"
	desc = "Стабилизированное ядро большой ​​энергетической аномалии. Вокруг ядра периодически возникают электрические разряды. Окружающая электроника напряженно гудит."
	visual_item = /obj/item/assembly/signaler/core/energetic/tier3
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/vortex_core
	name = "Ядро вихревой аномалии"
	desc = "Стабилизированное ядро большой ​​вихревой аномалии. Предметы вокруг ядра опасно подрагивают."
	visual_item = /obj/item/assembly/signaler/core/vortex/tier3
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/gravitational_core
	name = "Ядро гравитационной аномалии"
	desc = "Нейтрализованное ядро большой ​​гравитационной аномалии. Вы чувствуете сильное несоответствие веса многих окружающих предметов с их внешним видом."
	visual_item = /obj/item/assembly/signaler/core/gravitational/tier3
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/atmospheric_core
	name = "Ядро атмосферной аномалии"
	desc = "Стабилизированное ядро большой атмосферной аномалии. От одного его вида вас бросает то в жар, то в холод, причём буквально."
	visual_item = /obj/item/assembly/signaler/core/atmospheric/tier3
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/advanced_roboquest_pad
	name = "Усовершенствованная квантовая площадка робототехники"
	desc = "Эта квантовая площадка позволяет мгновенно телепортировать экзоскелет без отправки в отдел снабжения."
	visual_item = /obj/item/circuitboard/advanced_roboquest_pad
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 12)

/datum/roboshop_item/universal_paintkit
	name = "Универсальный набор окраски экзоскелетов"
	desc = "Устройство позволяет перекрашивать экзоскелет неограниченное число раз."
	visual_item = /obj/item/universal_paintkit
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 5)

/datum/roboshop_item/mecha_drop
	name = "Устройство доставки экзоскелетов"
	visual_item = /obj/item/mecha_drop
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 20)
	emag_only = TRUE

/datum/roboshop_item/alien_prototype
	name = "Неизвестный инопланетный прототип"
	visual_item = /obj/item/machineprototype/alien
	cost = list("working" = 0, "medical" = 0, "security" = 0, "robo" = 10)

/datum/roboshop_item/bbag
	name = "Чертёж блюспейс-мешка для тел"
	path = /obj/item/disk/design_disk/roboquest/bluespace_bag_disk
	visual_item = /obj/item/bodybag/bluespace
	cost = list("working" = 0, "medical" = 6, "security" = 0, "robo" = 0)

/datum/roboshop_item/holotool
	name = "Чертёж голоинструмента"
	path = /obj/item/disk/design_disk/roboquest/holotool
	visual_item = /obj/item/holotool
	cost = list("working" = 6, "medical" = 0, "security" = 0, "robo" = 0)

/datum/roboshop_item/shield_breacker
	name = "Чертёж плазменного пистолета"
	path = /obj/item/disk/design_disk/roboquest/shield_breaker
	visual_item = /obj/item/gun/energy/plasma_pistol
	cost = list("working" = 0, "medical" = 0, "security" = 6, "robo" = 0)

/datum/roboshop_item/experimental_parts
	name = "Экспериментальные компоненты"
	path = /obj/item/storage/part_replacer/bluespace/experimental
	visual_item = /obj/item/storage/box/stockparts/experimental_parts
	cost = list("working" = 2, "medical" = 2, "security" = 2, "robo" = 0)

//design disks

/obj/item/disk/design_disk/roboquest
	name = "roboquests design disk"
	desc = "Вы этого не должны видеть. Напишите в баг-репорты."
	icon_state = "holodisk"
	///used in examine hints
	var/hint_name = "предметов"
	var/design_type

/obj/item/disk/design_disk/roboquest/Initialize(mapload)
	. = ..()
	if(isnull(design_type))
		return INITIALIZE_HINT_QDEL

	blueprint = new design_type()

/obj/item/disk/design_disk/roboquest/examine(mob/user)
	. = ..()
	. += span_notice("Вставьте диск в консоль НИО и загрузите шаблон для серийного производства [hint_name].")

/obj/item/disk/design_disk/roboquest/bluespace_bag_disk
	name = "bluespace bag design"
	gender = MALE
	desc = "Этот диск содержит чертежи для производства блюспейс-мешков для тел."
	design_type = /datum/design/bbag
	hint_name = "блюспейс-мешков для тел"

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/disk/design_disk/roboquest/bluespace_bag_disk/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/disk/design_disk/roboquest/bluespace_bag_disk/get_ru_names()
	if(initial(name) != /obj/item/disk/design_disk/roboquest/bluespace_bag_disk::name)
		return ..()
	return alist(
		NOMINATIVE = "диск с чертежом блюспейс-мешка для тел",
		GENITIVE = "диска с чертежом блюспейс-мешка для тел",
		DATIVE = "диску с чертежом блюспейс-мешка для тел",
		ACCUSATIVE = "диск с чертежом блюспейс-мешка для тел",
		INSTRUMENTAL = "диском с чертежом блюспейс-мешка для тел",
		PREPOSITIONAL = "диске с чертежом блюспейс-мешка для тел",
	)

/obj/item/disk/design_disk/roboquest/holotool
	name = "holotool design"
	gender = MALE
	desc = "Этот диск содержит чертежи для производства голоинструментов."
	design_type = /datum/design/holotool
	hint_name = "голоинструментов"

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/disk/design_disk/roboquest/holotool/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/disk/design_disk/roboquest/holotool/get_ru_names()
	if(initial(name) != /obj/item/disk/design_disk/roboquest/holotool::name)
		return ..()
	return alist(
		NOMINATIVE = "диск с чертежом голоинструмента",
		GENITIVE = "диска с чертежом голоинструмента",
		DATIVE = "диску с чертежом голоинструмента",
		ACCUSATIVE = "диск с чертежом голоинструмента",
		INSTRUMENTAL = "диском с чертежом голоинструмента",
		PREPOSITIONAL = "диске с чертежом голоинструмента",
	)

/obj/item/disk/design_disk/roboquest/shield_breaker
	name = "plasma pistol design"
	gender = MALE
	desc = "Этот диск содержит чертежи для производства плазменных пистолетов."
	design_type = /datum/design/real_plasma_pistol
	hint_name = "плазменных пистолетов"

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/disk/design_disk/roboquest/shield_breaker/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/disk/design_disk/roboquest/shield_breaker/get_ru_names()
	if(initial(name) != /obj/item/disk/design_disk/roboquest/shield_breaker::name)
		return ..()
	return alist(
		NOMINATIVE = "диск с чертежом плазменного пистолета",
		GENITIVE = "диска с чертежом плазменного пистолета",
		DATIVE = "диску с чертежом плазменного пистолета",
		ACCUSATIVE = "диск с чертежом плазменного пистолета",
		INSTRUMENTAL = "диском с чертежом плазменного пистолета",
		PREPOSITIONAL = "диске с чертежом плазменного пистолета",
	)

#undef WORKING_CLASS
#undef MEDICAL_CLASS
#undef COMBAT_CLASS
#undef RANDOM_CLASS
