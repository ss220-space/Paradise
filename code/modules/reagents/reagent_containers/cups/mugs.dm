
/obj/item/reagent_containers/cup/glass/mug
	name = "coffee mug"
	gender = FEMALE
	desc = "Кружка для горячих напитков."
	icon = 'icons/obj/mugs.dmi'
	icon_state = "mug"
	var/novelty = FALSE
	var/preset = FALSE

/obj/item/reagent_containers/cup/glass/mug/get_ru_names()
	return alist(
		NOMINATIVE = "кружка для кофе",
		GENITIVE = "кружки для кофе",
		DATIVE = "кружке для кофе",
		ACCUSATIVE = "кружку для кофе",
		INSTRUMENTAL = "кружкой для кофе",
		PREPOSITIONAL = "кружке для кофе",
	)

/obj/item/reagent_containers/cup/glass/mug/novelty
	name = "novelty coffee mug"
	desc = "Забавная кружка для кофе и других горячих напитков."
	novelty = TRUE

/obj/item/reagent_containers/cup/glass/mug/novelty/get_ru_names()
	return alist(
		NOMINATIVE = "сувенирная кружка",
		GENITIVE = "сувенирной кружки",
		DATIVE = "сувенирной кружке",
		ACCUSATIVE = "сувенирную кружку",
		INSTRUMENTAL = "сувенирной кружкой",
		PREPOSITIONAL = "сувенирной кружке",
	)

/datum/novelty_mug
	var/name = "novelty coffee mug"
	var/description = "Забавная кружка для кофе и других горячих напитков."
	/// The localized inscription or design label displayed on an individualized mug.
	var/ru_label = "Сувенир"
	var/state = "mug"

/datum/novelty_mug/peace
	name = "peaceful mug"
	ru_label = "Мир"
	description = "Она такая... умиротворяющая, чувак."
	state = "mug_peace"

/datum/novelty_mug/fire
	name = "fire mug"
	ru_label = "Огонь"
	description = "Осторожно: содержимое и оформление могут быть очень горячими."
	state = "mug_fire"

/datum/novelty_mug/best
	name = "best mug"
	ru_label = "Лучший"
	description = "Согласно надписи на кружке, именно вы — лучший!"
	state = "mug_best"

/// Builds the Russian inscription from the same random choices that determine the English item name.
/datum/novelty_mug/proc/rank_label(locale, what, masculine, feminine)
	var/static/list/locale_names = list(
		"Room's" = "в комнате",
		"Department's" = "в отделе",
		"Station's" = "на станции",
		"World's" = "в мире",
		"Sector's" = "в секторе",
		"System's" = "в системе",
		"Galaxy's" = "в галактике",
		"Universe's" = "во вселенной",
		"Multi-verse's" = "в мультивселенной",
		"Nanotrasen's" = "в \"Нанотрейзен\"",
		"Syndicate's" = "в Синдикате",
	)
	var/static/list/role_names = list(
		"Crewmember" = "член экипажа",
		"Spessman" = "космонавт",
		"Employee" = "работник",
		"Coffee" = "кофе",
		"Coffee-drinker" = "любитель кофе",
		"Survivor" = "выживший",
		"Personality" = "личность",
		"Lifeform" = "форма жизни",
		"Doctor" = "врач",
		"Scientist" = "учёный",
		"Engineer" = "инженер",
		"Officer" = "офицер",
		"Civillian" = "гражданский",
		"Captain" = "капитан",
		"Agent" = "агент",
	)
	var/rank = (what == "Personality" || what == "Lifeform") ? feminine : masculine
	return "[rank] [role_names[what]] [locale_names[locale]]"

/datum/novelty_mug/best/New()
	var/locale = pick("Room's", "Department's", "Station's", "World's", "Sector's", "System's", "Galaxy's", "Universe's", "Multi-verse's", "Nanotrasen's", "Syndicate's")
	var/what = pick("Crewmember", "Spessman", "Employee", "Coffee", "Coffee-drinker", "Survivor", "Personality", "Lifeform", "Doctor", "Scientist", "Engineer", "Officer", "Civillian", "Captain", "Agent")
	name = "\"[locale] Best [what]\" mug"
	ru_label = rank_label(locale, what, "Лучший", "Лучшая")

/datum/novelty_mug/worst
	name = "worst mug"
	ru_label = "Худший"
	description = "Согласно надписи на кружке, именно вы — худший!"
	state = "mug_worst"

/datum/novelty_mug/worst/New()
	var/locale = pick("Room's", "Department's", "Station's", "World's", "Sector's", "System's", "Galaxy's", "Universe's", "Multi-verse's", "Nanotrasen's", "Syndicate's")
	var/what = pick("Crewmember", "Spessman", "Employee", "Coffee", "Coffee-drinker", "Survivor", "Personality", "Lifeform", "Doctor", "Scientist", "Engineer", "Officer", "Civillian", "Captain", "Agent")
	name = "\"[locale] Worst [what]\" mug"
	ru_label = rank_label(locale, what, "Худший", "Худшая")

/datum/novelty_mug/insult
	name = "insulting coffee mug"
	ru_label = "Оскорбление"
	description = "Какая грубость!"
	state = "mug_insult"

/datum/novelty_mug/insult/New()
	var/insult = pick("Даже тонны кофе не помогут терпеть тебя.", "Я пью кофе, чтобы делать вид, будто люблю людей.", "Я ещё не пил кофе... А у тебя какое оправдание?", "Этот кофе крепче тебя.", "Кофе без кофеина для таких слабаков, как ты.")
	description = "Надпись: \"[insult]\""

/datum/novelty_mug/pda
	name = "PDA mug"
	ru_label = "КПК"
	description = "Наконец-то нашлось ей применение!"
	state = "mug_pda"

/datum/novelty_mug/rad
	name = "radioactive mug"
	ru_label = "Радиация"
	description = "Кофе вообще должен быть зелёным и... светиться?"
	state = "mug_rad"

/datum/novelty_mug/tide
	name = "greytide mug"
	ru_label = "Серый прилив"
	description = "Этот кофе бодрит почти так же, как ящик с инструментами по лицу!"
	state = "mug_tide"

/datum/novelty_mug/happy
	name = "happy mug"
	ru_label = "Улыбка"
	description = "Поможет улыбаться коллегам, даже если сегодня не до улыбок."
	state = "mug_happy"

/datum/novelty_mug/pills
	name = "prescription mug"
	ru_label = "По рецепту"
	description = "Рецепт: кофеин. Дозировка: сколько потребуется."
	state = "mug_pill"

/datum/novelty_mug/rainbow
	name = "rainbow mug"
	ru_label = "Радуга"
	description = "Завораживает!"
	state = "mug_rainbow"

/obj/item/reagent_containers/cup/glass/mug/Initialize(mapload)
	. = ..()
	if(preset)
		return
	if(novelty)
		var/novelty_type = pick(subtypesof(/datum/novelty_mug))
		var/datum/novelty_mug/selected = new novelty_type
		name = selected.name
		set_ru_names_suffix(" ([selected.ru_label])")
		desc = selected.description
		icon_state = selected.state
	else
		icon_state = pick("mug_black", "mug_white", "mug_red", "mug_blue", "mug_green", "mug_pink")

/obj/item/reagent_containers/cup/glass/mug/eng
	name = "engineer's mug"
	desc = "Кружка, спроектированная для ваших напитков... В КОСМОСЕ!"
	icon_state = "mug_eng"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/eng/get_ru_names()
	return alist(
		NOMINATIVE = "кружка инженера",
		GENITIVE = "кружки инженера",
		DATIVE = "кружке инженера",
		ACCUSATIVE = "кружку инженера",
		INSTRUMENTAL = "кружкой инженера",
		PREPOSITIONAL = "кружке инженера",
	)

/obj/item/reagent_containers/cup/glass/mug/med
	name = "doctor's mug"
	desc = "В эту кружку можно налить лекарство от всех ваших недугов."
	icon_state = "mug_med"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/med/get_ru_names()
	return alist(
		NOMINATIVE = "кружка врача",
		GENITIVE = "кружки врача",
		DATIVE = "кружке врача",
		ACCUSATIVE = "кружку врача",
		INSTRUMENTAL = "кружкой врача",
		PREPOSITIONAL = "кружке врача",
	)

/obj/item/reagent_containers/cup/glass/mug/sci
	name = "scientist's mug"
	desc = "Ничто так не подогревает научный интерес, как кружка кофе... ну или грант."
	icon_state = "mug_sci"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/sci/get_ru_names()
	return alist(
		NOMINATIVE = "кружка учёного",
		GENITIVE = "кружки учёного",
		DATIVE = "кружке учёного",
		ACCUSATIVE = "кружку учёного",
		INSTRUMENTAL = "кружкой учёного",
		PREPOSITIONAL = "кружке учёного",
	)

/obj/item/reagent_containers/cup/glass/mug/sec
	name = "officer's mug"
	desc = "Отлично сочетается с пончиками в глазури и электрошоковой дубинкой."
	icon_state = "mug_sec"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/sec/get_ru_names()
	return alist(
		NOMINATIVE = "кружка офицера СБ",
		GENITIVE = "кружки офицера СБ",
		DATIVE = "кружке офицера СБ",
		ACCUSATIVE = "кружку офицера СБ",
		INSTRUMENTAL = "кружкой офицера СБ",
		PREPOSITIONAL = "кружке офицера СБ",
	)

/obj/item/reagent_containers/cup/glass/mug/serv
	name = "crewmember's mug"
	desc = "Утолите жажду лучше, чем удовлетворяете запросы экипажа."
	icon_state = "mug_serv"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/serv/get_ru_names()
	return alist(
		NOMINATIVE = "кружка члена экипажа",
		GENITIVE = "кружки члена экипажа",
		DATIVE = "кружке члена экипажа",
		ACCUSATIVE = "кружку члена экипажа",
		INSTRUMENTAL = "кружкой члена экипажа",
		PREPOSITIONAL = "кружке члена экипажа",
	)

/obj/item/reagent_containers/cup/glass/mug/ce
	name = "chief engineer's mug"
	desc = "Её не раз разбивали и сваривали заново, прямо как станцию! Вероятно, пригодна для микроволновки."
	icon_state = "mug_ce"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/ce/get_ru_names()
	return alist(
		NOMINATIVE = "кружка главного инженера",
		GENITIVE = "кружки главного инженера",
		DATIVE = "кружке главного инженера",
		ACCUSATIVE = "кружку главного инженера",
		INSTRUMENTAL = "кружкой главного инженера",
		PREPOSITIONAL = "кружке главного инженера",
	)

/obj/item/reagent_containers/cup/glass/mug/hos
	name = "head of security's mug"
	desc = "Вот бы ваши офицеры были такими же крепкими, как кофе из этой кружки."
	icon_state = "mug_hos"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/hos/get_ru_names()
	return alist(
		NOMINATIVE = "кружка главы службы безопасности",
		GENITIVE = "кружки главы службы безопасности",
		DATIVE = "кружке главы службы безопасности",
		ACCUSATIVE = "кружку главы службы безопасности",
		INSTRUMENTAL = "кружкой главы службы безопасности",
		PREPOSITIONAL = "кружке главы службы безопасности",
	)

/obj/item/reagent_containers/cup/glass/mug/rd
	name = "research director's mug"
	desc = "Уровень энергетических технологий: 99."
	icon_state = "mug_rd"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/rd/get_ru_names()
	return alist(
		NOMINATIVE = "кружка научного руководителя",
		GENITIVE = "кружки научного руководителя",
		DATIVE = "кружке научного руководителя",
		ACCUSATIVE = "кружку научного руководителя",
		INSTRUMENTAL = "кружкой научного руководителя",
		PREPOSITIONAL = "кружке научного руководителя",
	)

/obj/item/reagent_containers/cup/glass/mug/cmo
	name = "chief medical officer's mug"
	desc = "Наполните её чем-нибудь бодрящим. Нужно же как-то поддерживать жизнь экипажа."
	icon_state = "mug_cmo"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/cmo/get_ru_names()
	return alist(
		NOMINATIVE = "кружка главного врача",
		GENITIVE = "кружки главного врача",
		DATIVE = "кружке главного врача",
		ACCUSATIVE = "кружку главного врача",
		INSTRUMENTAL = "кружкой главного врача",
		PREPOSITIONAL = "кружке главного врача",
	)

/obj/item/reagent_containers/cup/glass/mug/hop
	name = "head of personnel's mug"
	desc = "Пятна на дне от кофе или от чернил?"
	icon_state = "mug_hop"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/hop/get_ru_names()
	return alist(
		NOMINATIVE = "кружка главы персонала",
		GENITIVE = "кружки главы персонала",
		DATIVE = "кружке главы персонала",
		ACCUSATIVE = "кружку главы персонала",
		INSTRUMENTAL = "кружкой главы персонала",
		PREPOSITIONAL = "кружке главы персонала",
	)

/obj/item/reagent_containers/cup/glass/mug/cap
	name = "captain's mug"
	desc = "На боку надпись: \"Лучший капитан 2559 года\". Тогда станция в последний раз видела достойного капитана."
	icon_state = "mug_cap"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/cap/get_ru_names()
	return alist(
		NOMINATIVE = "кружка капитана",
		GENITIVE = "кружки капитана",
		DATIVE = "кружке капитана",
		ACCUSATIVE = "кружку капитана",
		INSTRUMENTAL = "кружкой капитана",
		PREPOSITIONAL = "кружке капитана",
	)

/obj/item/reagent_containers/cup/glass/mug/comms
	name = "Comms Officer's mug"
	desc = "К чёрту НТ. Но со стилем!"
	icon_state = "mug_offcomm"
	preset = TRUE

/obj/item/reagent_containers/cup/glass/mug/comms/get_ru_names()
	return alist(
		NOMINATIVE = "кружка офицера связи",
		GENITIVE = "кружки офицера связи",
		DATIVE = "кружке офицера связи",
		ACCUSATIVE = "кружку офицера связи",
		INSTRUMENTAL = "кружкой офицера связи",
		PREPOSITIONAL = "кружке офицера связи",
	)
