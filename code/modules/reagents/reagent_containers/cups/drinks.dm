// MARK: Base Glass
/obj/item/reagent_containers/cup/glass
	name = "drink"
	icon = 'icons/obj/drinks.dmi'
	icon_state = null
	possible_transfer_amounts = list(5,10,15,20,25,30,50)
	resistance_flags = NONE
	is_glass = TRUE

/obj/item/reagent_containers/cup/glass/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum, do_splash = TRUE)
	. = ..()
	if(!.) //if the bottle wasn't caught
		smash(hit_atom, throwingdatum?.get_thrower(), throwingdatum)

/obj/item/reagent_containers/cup/glass/proc/smash(atom/target, atom/thrower, datum/thrownthing/throwingdatum, break_top = FALSE)
	if(!is_glass)
		return FALSE
	if(QDELING(src) || !target) //Invalid loc
		return FALSE
	var/splash_target = QDELETED(target) ? target.drop_location() : target
	var/splash_thrower = ismob(thrower) ? thrower : null
	splash_reagents(splash_target, splash_thrower, allow_closed_splash = TRUE)
	var/obj/item/broken_bottle/broken = new (loc)
	broken.mimic_broken(src, target, break_top)
	post_smash(target, thrower, throwingdatum, broken)
	qdel(src)
	return TRUE

/obj/item/reagent_containers/cup/glass/proc/post_smash(atom/target, atom/thrower, datum/thrownthing/throwingdatum, obj/item/broken_bottle/broken)
	return

// MARK: Trophy
/obj/item/reagent_containers/cup/glass/trophy
	name = "pewter cup"
	gender = MALE
	desc = "Кубок найдётся для каждого."
	icon_state = "pewter_cup"
	force = 1
	throwforce = 1
	materials = list(MAT_METAL=100)
	has_variable_transfer_amount = FALSE
	volume = 5
	flags = CONDUCT
	resistance_flags = FIRE_PROOF
	is_glass = FALSE

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/cup/glass/trophy/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/item/reagent_containers/cup/glass/trophy/get_ru_names()
	if(initial(name) != /obj/item/reagent_containers/cup/glass/trophy::name)
		return ..()
	return alist(
		NOMINATIVE = "оловянный кубок",
		GENITIVE = "оловянного кубка",
		DATIVE = "оловянному кубку",
		ACCUSATIVE = "оловянный кубок",
		INSTRUMENTAL = "оловянным кубком",
		PREPOSITIONAL = "оловянном кубке",
	)

/obj/item/reagent_containers/cup/glass/trophy/gold_cup
	name = "gold cup"
	desc = "Вы победитель!"
	icon_state = "golden_cup"
	w_class = WEIGHT_CLASS_BULKY
	force = 14
	throwforce = 10
	amount_per_transfer_from_this = 20
	materials = list(MAT_GOLD=1000)
	volume = 150

/obj/item/reagent_containers/cup/glass/trophy/gold_cup/get_ru_names()
	return alist(
		NOMINATIVE = "золотой кубок",
		GENITIVE = "золотого кубка",
		DATIVE = "золотому кубку",
		ACCUSATIVE = "золотой кубок",
		INSTRUMENTAL = "золотым кубком",
		PREPOSITIONAL = "золотом кубке",
	)

/obj/item/reagent_containers/cup/glass/trophy/silver_cup
	name = "silver cup"
	desc = "Лучший из проигравших!"
	icon_state = "silver_cup"
	w_class = WEIGHT_CLASS_NORMAL
	force = 10
	throwforce = 8
	amount_per_transfer_from_this = 15
	materials = list(MAT_SILVER=800)
	volume = 100

/obj/item/reagent_containers/cup/glass/trophy/silver_cup/get_ru_names()
	return alist(
		NOMINATIVE = "серебряный кубок",
		GENITIVE = "серебряного кубка",
		DATIVE = "серебряному кубку",
		ACCUSATIVE = "серебряный кубок",
		INSTRUMENTAL = "серебряным кубком",
		PREPOSITIONAL = "серебряном кубке",
	)

/obj/item/reagent_containers/cup/glass/trophy/bronze_cup
	name = "bronze cup"
	desc = "Хотя бы заняли призовое место!"
	icon_state = "bronze_cup"
	w_class = WEIGHT_CLASS_SMALL
	force = 5
	throwforce = 4
	materials = list(MAT_METAL=400)
	volume = 25

/obj/item/reagent_containers/cup/glass/trophy/bronze_cup/get_ru_names()
	return alist(
		NOMINATIVE = "бронзовый кубок",
		GENITIVE = "бронзового кубка",
		DATIVE = "бронзовому кубку",
		ACCUSATIVE = "бронзовый кубок",
		INSTRUMENTAL = "бронзовым кубком",
		PREPOSITIONAL = "бронзовом кубке",
	)

// MARK: Ice Cup
/obj/item/reagent_containers/cup/glass/ice
	name = "ice cup"
	desc = "Стаканчик льда. Не жуйте, а то горло болеть будет."
	icon_state = "icecup"
	list_reagents = list(/datum/reagent/consumable/drink/cold/ice = 30)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/ice/get_ru_names()
	return alist(
		NOMINATIVE = "стаканчик льда",
		GENITIVE = "стаканчика льда",
		DATIVE = "стаканчику льда",
		ACCUSATIVE = "стаканчик льда",
		INSTRUMENTAL = "стаканчиком льда",
		PREPOSITIONAL = "стаканчике льда",
	)

// MARK: Hot Drinks
/obj/item/reagent_containers/cup/glass/tea
	name = "Duke Purple tea"
	desc = "Оскорбить этот чай — значит оскорбить саму Космическую Королеву. Любой джентльмен за такое вызовет на дуэль."
	gender = MALE
	icon_state = "teacup"
	item_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/drink/tea = 30)

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/cup/glass/tea/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/reagent_containers/cup/glass/tea/get_ru_names()
	return alist(
		NOMINATIVE = "чай \"Пурпурный герцог\"",
		GENITIVE = "чая \"Пурпурный герцог\"",
		DATIVE = "чаю \"Пурпурный герцог\"",
		ACCUSATIVE = "чай \"Пурпурный герцог\"",
		INSTRUMENTAL = "чаем \"Пурпурный герцог\"",
		PREPOSITIONAL = "чае \"Пурпурный герцог\"",
	)

/obj/item/reagent_containers/cup/glass/tea/Initialize(mapload)
	. = ..()
	if(prob(20))
		reagents.add_reagent(/datum/reagent/consumable/mugwort, 3)

/obj/item/reagent_containers/cup/glass/mugwort
	name = "mugwort tea"
	desc = "Горький травяной чай."
	gender = MALE
	icon_state = "manlydorfglass"
	item_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/mugwort = 30)

/obj/item/reagent_containers/cup/glass/mugwort/get_ru_names()
	return alist(
		NOMINATIVE = "чай с полынью",
		GENITIVE = "чая с полынью",
		DATIVE = "чаю с полынью",
		ACCUSATIVE = "чай с полынью",
		INSTRUMENTAL = "чаем с полынью",
		PREPOSITIONAL = "чае с полынью",
	)

/obj/item/reagent_containers/cup/glass/h_chocolate
	name = "Dutch hot coco"
	desc = "Приготовлено в Космической Южной Америке."
	icon_state = "hot_coco"
	item_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/drink/hot_coco = 30, /datum/reagent/consumable/sugar = 5)
	resistance_flags = FREEZE_PROOF

/obj/item/reagent_containers/cup/glass/h_chocolate/get_ru_names()
	return alist(
		NOMINATIVE = "голландское какао",
		GENITIVE = "голландского какао",
		DATIVE = "голландскому какао",
		ACCUSATIVE = "голландское какао",
		INSTRUMENTAL = "голландским какао",
		PREPOSITIONAL = "голландском какао",
	)

/obj/item/reagent_containers/cup/glass/chocolate
	name = "hot chocolate"
	desc = "Сварен в Космической Швейцарии."
	gender = MALE
	icon_state = "hot_coco"
	item_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/drink/hot_coco = 15, /datum/reagent/consumable/chocolate = 6, /datum/reagent/water = 9)
	resistance_flags = FREEZE_PROOF

/obj/item/reagent_containers/cup/glass/chocolate/get_ru_names()
	return alist(
		NOMINATIVE = "горячий шоколад",
		GENITIVE = "горячего шоколада",
		DATIVE = "горячему шоколаду",
		ACCUSATIVE = "горячий шоколад",
		INSTRUMENTAL = "горячим шоколадом",
		PREPOSITIONAL = "горячем шоколаде",
	)

// MARK: Weight-loss Shake
/obj/item/reagent_containers/cup/glass/weightloss
	name = "weight-loss shake"
	desc = "На упаковке с гордостью сообщают: \"Не содержит ленточных червей!\""
	gender = MALE
	icon_state = "weightshake"
	list_reagents = list(/datum/reagent/lipolicide = 30, /datum/reagent/consumable/chocolate = 5)
	drink_type = GROSS
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/weightloss/get_ru_names()
	return alist(
		NOMINATIVE = "коктейль для похудения",
		GENITIVE = "коктейля для похудения",
		DATIVE = "коктейлю для похудения",
		ACCUSATIVE = "коктейль для похудения",
		INSTRUMENTAL = "коктейлем для похудения",
		PREPOSITIONAL = "коктейле для похудения",
	)

// MARK: Liguid Food
/obj/item/reagent_containers/cup/glass/dry_ramen
	name = "cup ramen"
	gender = MALE
	desc = "Просто добавьте 10 ед. воды — лапша сама разогреется! Вкус, напоминающий школьные годы."
	icon_state = "ramen"
	item_state = "ramen"
	list_reagents = list(/datum/reagent/consumable/dry_ramen = 30)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/dry_ramen/get_ru_names()
	return alist(
		NOMINATIVE = "стаканчик рамена",
		GENITIVE = "стаканчика рамена",
		DATIVE = "стаканчику рамена",
		ACCUSATIVE = "стаканчик рамена",
		INSTRUMENTAL = "стаканчиком рамена",
		PREPOSITIONAL = "стаканчике рамена",
	)

/obj/item/reagent_containers/cup/glass/dry_ramen/Initialize(mapload)
	. = ..()
	if(prob(20))
		reagents.add_reagent(/datum/reagent/consumable/enzyme, 3)

/obj/item/reagent_containers/cup/glass/chicken_soup
	name = "canned chicken soup"
	gender = FEMALE
	desc = "Вкусный куриный суп с лапшой. Как когда-то разогревала космомама."
	icon_state = "soupcan"
	item_state = "soupcan"
	list_reagents = list(/datum/reagent/consumable/chicken_soup = 30)
	drink_type = JUNKFOOD
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/chicken_soup/get_ru_names()
	return alist(
		NOMINATIVE = "банка куриного супа",
		GENITIVE = "банки куриного супа",
		DATIVE = "банке куриного супа",
		ACCUSATIVE = "банку куриного супа",
		INSTRUMENTAL = "банкой куриного супа",
		PREPOSITIONAL = "банке куриного супа",
	)

/obj/item/reagent_containers/cup/glass/sillycup
	name = "paper cup"
	desc = "Одноразовый бумажный стаканчик для воды."
	gender = MALE
	icon_state = "water_cup_e"
	item_state = "coffee"
	has_variable_transfer_amount = FALSE
	volume = 10
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/sillycup/get_ru_names()
	return alist(
		NOMINATIVE = "бумажный стаканчик",
		GENITIVE = "бумажного стаканчика",
		DATIVE = "бумажному стаканчику",
		ACCUSATIVE = "бумажный стаканчик",
		INSTRUMENTAL = "бумажным стаканчиком",
		PREPOSITIONAL = "бумажном стаканчике",
	)

/obj/item/reagent_containers/cup/glass/sillycup/update_icon_state()
	icon_state = "water_cup[reagents.total_volume ? "" : "_e"]"

// MARK: Shaker
/obj/item/reagent_containers/cup/glass/shaker
	name = "shaker"
	desc = "A metal shaker to mix drinks in."
	icon_state = "shaker"
	materials = list(MAT_METAL=1500)
	volume = 100
	is_glass = FALSE

// MARK: Flasks
/obj/item/reagent_containers/cup/glass/flask
	name = "flask"
	desc = "Пара глотков виски в дороге ещё ни одному космонавту не помешала."
	gender = FEMALE
	icon_state = "flask"
	materials = list(MAT_METAL=250)
	volume = 60
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/flask/get_ru_names()
	return alist(
		NOMINATIVE = "фляжка",
		GENITIVE = "фляжки",
		DATIVE = "фляжке",
		ACCUSATIVE = "фляжку",
		INSTRUMENTAL = "фляжкой",
		PREPOSITIONAL = "фляжке",
	)

/obj/item/reagent_containers/cup/glass/flask/barflask
	desc = "Для тех, кому некогда засиживаться в баре."
	icon_state = "barflask"

/obj/item/reagent_containers/cup/glass/flask/gold
	name = "captain's flask"
	desc = "Золотая фляжка капитана."
	icon_state = "flask_gold"
	materials = list(MAT_GOLD=500)

/obj/item/reagent_containers/cup/glass/flask/gold/get_ru_names()
	return alist(
		NOMINATIVE = "фляжка капитана",
		GENITIVE = "фляжки капитана",
		DATIVE = "фляжке капитана",
		ACCUSATIVE = "фляжку капитана",
		INSTRUMENTAL = "фляжкой капитана",
		PREPOSITIONAL = "фляжке капитана",
	)

/obj/item/reagent_containers/cup/glass/flask/detflask
	name = "detective's flask"
	desc = "Единственный верный друг детектива."
	icon_state = "detflask"
	list_reagents = list(/datum/reagent/consumable/ethanol/whiskey = 30)

/obj/item/reagent_containers/cup/glass/flask/detflask/get_ru_names()
	return alist(
		NOMINATIVE = "фляжка детектива",
		GENITIVE = "фляжки детектива",
		DATIVE = "фляжке детектива",
		ACCUSATIVE = "фляжку детектива",
		INSTRUMENTAL = "фляжкой детектива",
		PREPOSITIONAL = "фляжке детектива",
	)

/obj/item/reagent_containers/cup/glass/flask/hand_made
	name = "handmade flask"
	desc = "Деревянная фляжка с серебряными крышкой и донышком. На матовом тёмно-синем боку выведены чёрные инициалы \"W.H.\"."
	icon = 'icons/obj/custom_items.dmi'
	icon_state = "williamhackett"
	materials = list()

/obj/item/reagent_containers/cup/glass/flask/hand_made/get_ru_names()
	return alist(
		NOMINATIVE = "фляжка ручной работы",
		GENITIVE = "фляжки ручной работы",
		DATIVE = "фляжке ручной работы",
		ACCUSATIVE = "фляжку ручной работы",
		INSTRUMENTAL = "фляжкой ручной работы",
		PREPOSITIONAL = "фляжке ручной работы",
	)

/obj/item/reagent_containers/cup/glass/flask/thermos
	name = "vintage thermos"
	desc = "Старый термос с потускневшими боками."
	gender = MALE
	icon_state = "thermos"
	volume = 50

/obj/item/reagent_containers/cup/glass/flask/thermos/get_ru_names()
	return alist(
		NOMINATIVE = "винтажный термос",
		GENITIVE = "винтажного термоса",
		DATIVE = "винтажному термосу",
		ACCUSATIVE = "винтажный термос",
		INSTRUMENTAL = "винтажным термосом",
		PREPOSITIONAL = "винтажном термосе",
	)

/obj/item/reagent_containers/cup/glass/flask/shiny
	name = "shiny flask"
	desc = "Блестящая металлическая фляжка. На боку выгравировано что-то похожее на греческую букву."
	icon_state = "shinyflask"
	volume = 50

/obj/item/reagent_containers/cup/glass/flask/shiny/get_ru_names()
	return alist(
		NOMINATIVE = "блестящая фляжка",
		GENITIVE = "блестящей фляжки",
		DATIVE = "блестящей фляжке",
		ACCUSATIVE = "блестящую фляжку",
		INSTRUMENTAL = "блестящей фляжкой",
		PREPOSITIONAL = "блестящей фляжке",
	)

/obj/item/reagent_containers/cup/glass/flask/lithium
	name = "lithium flask"
	desc = "На боку изображён атом лития."
	icon = 'icons/obj/custom_items.dmi'
	icon_state = "lithiumflask"
	volume = 50

/obj/item/reagent_containers/cup/glass/flask/lithium/get_ru_names()
	return alist(
		NOMINATIVE = "фляжка с символом лития",
		GENITIVE = "фляжки с символом лития",
		DATIVE = "фляжке с символом лития",
		ACCUSATIVE = "фляжку с символом лития",
		INSTRUMENTAL = "фляжкой с символом лития",
		PREPOSITIONAL = "фляжке с символом лития",
	)

// MARK: Misc
/obj/item/reagent_containers/cup/glass/britcup
	name = "cup"
	gender = FEMALE
	desc = "Чашка с изображением британского флага."
	icon_state = "britcup"
	volume = 30

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/cup/glass/britcup/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/reagent_containers/cup/glass/britcup/get_ru_names()
	return alist(
		NOMINATIVE = "чашка с британским флагом",
		GENITIVE = "чашки с британским флагом",
		DATIVE = "чашке с британским флагом",
		ACCUSATIVE = "чашку с британским флагом",
		INSTRUMENTAL = "чашкой с британским флагом",
		PREPOSITIONAL = "чашке с британским флагом",
	)

/obj/item/reagent_containers/cup/glass/oilcan
	name = "oil can"
	gender = FEMALE
	desc = "Содержит масло для роботов и других синтетических существ."
	icon = 'icons/goonstation/objects/oil.dmi'
	icon_state = "oilcan"
	volume = 100

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/reagent_containers/cup/glass/oilcan/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Delegate differently named variants to inherited declensions instead of forcing this fixed name.
/obj/item/reagent_containers/cup/glass/oilcan/get_ru_names()
	if(initial(name) != /obj/item/reagent_containers/cup/glass/oilcan::name)
		return ..()
	return alist(
		NOMINATIVE = "маслёнка",
		GENITIVE = "маслёнки",
		DATIVE = "маслёнке",
		ACCUSATIVE = "маслёнку",
		INSTRUMENTAL = "маслёнкой",
		PREPOSITIONAL = "маслёнке",
	)

/obj/item/reagent_containers/cup/glass/oilcan/full
	list_reagents = list(/datum/reagent/oil = 100)

/obj/item/reagent_containers/cup/glass/zaza
	name = "Cherry Zaza"
	gender = FEMALE
	desc = "У меня есть Заза!"
	icon_state = "zaza_can"
	item_state = "zaza_can"
	volume = 80
	drink_type = SUGAR
	container_type = NONE
	list_reagents = list(/datum/reagent/consumable/drink/cold/zaza = 80)
	can_lid = TRUE
	fill_icon_thresholds = list(50, 60, 65, 70, 75, 80)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/zaza/get_ru_names()
	return alist(
		NOMINATIVE = "банка вишнёвой \"Зазы\"",
		GENITIVE = "банки вишнёвой \"Зазы\"",
		DATIVE = "банке вишнёвой \"Зазы\"",
		ACCUSATIVE = "банку вишнёвой \"Зазы\"",
		INSTRUMENTAL = "банкой вишнёвой \"Зазы\"",
		PREPOSITIONAL = "банке вишнёвой \"Зазы\"",
	)

// MARK: Sport Food
/obj/item/reagent_containers/cup/glass/protein
	name = "банка протеина"
	desc = "Банка наполненная протеиновым порошком. Этот вид протеина был снят с производства. \
			Если вы встретили его, обратитесь к техподдержке."
	icon_state = "protein_zaza"
	item_state = "protein_zaza"
	volume = 80
	drink_type = GROSS
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 80)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/protein/get_ru_names()
	return alist(
		NOMINATIVE = "банка протеина",
		GENITIVE = "банки протеина",
		DATIVE = "банке протеина",
		ACCUSATIVE = "банку протеина",
		INSTRUMENTAL = "банкой протеина",
		PREPOSITIONAL = "банке протеина",
	)

/obj/item/reagent_containers/cup/glass/protein/zaza
	name = "банка протеина (Заза)"
	desc = "Банка наполненная протеиновым порошком. \
			На самом деле не отличается от банки протеина со вкусом вишни ничем кроме изображения на этикетке."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 70, /datum/reagent/consumable/drink/cold/zaza = 10)

/obj/item/reagent_containers/cup/glass/protein/zaza/get_ru_names()
	return alist(
		NOMINATIVE = "банка протеина (Заза)",
		GENITIVE = "банки протеина (Заза)",
		DATIVE = "банке протеина (Заза)",
		ACCUSATIVE = "банку протеина (Заза)",
		INSTRUMENTAL = "банкой протеина (Заза)",
		PREPOSITIONAL = "банке протеина (Заза)",
	)

/obj/item/reagent_containers/cup/glass/protein/cherry
	name = "банка протеина (Вишня)"
	desc = "Банка наполненная протеиновым порошком со вкусом вишни. \
			На самом деле не отличается от банки протеина со вкусом Зазы ничем кроме изображения на этикетке."
	icon_state = "protein_cherry"
	item_state = "protein_cherry"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 70, /datum/reagent/consumable/drink/cherryshake = 10)

/obj/item/reagent_containers/cup/glass/protein/cherry/get_ru_names()
	return alist(
		NOMINATIVE = "банка протеина (Вишня)",
		GENITIVE = "банки протеина (Вишня)",
		DATIVE = "банке протеина (Вишня)",
		ACCUSATIVE = "банку протеина (Вишня)",
		INSTRUMENTAL = "банкой протеина (Вишня)",
		PREPOSITIONAL = "банке протеина (Вишня)",
	)

/obj/item/reagent_containers/cup/glass/protein/chocolate
	name = "банка протеина (Шоколад)"
	desc = "Банка наполненная протеиновым порошком со вкусом шоколада. \
			Единственный вкус протеинового порошка не вызывающий отвращения при потреблении в неразбавленном виде."
	icon_state = "protein_chocolate"
	item_state = "protein_chocolate"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 70, /datum/reagent/consumable/chocolate = 10)
	drink_type = SUGAR

/obj/item/reagent_containers/cup/glass/protein/chocolate/get_ru_names()
	return alist(
		NOMINATIVE = "банка протеина (Шоколад)",
		GENITIVE = "банки протеина (Шоколад)",
		DATIVE = "банке протеина (Шоколад)",
		ACCUSATIVE = "банку протеина (Шоколад)",
		INSTRUMENTAL = "банкой протеина (Шоколад)",
		PREPOSITIONAL = "банке протеина (Шоколад)",
	)

/obj/item/reagent_containers/cup/glass/protein/bananastrawberry
	name = "банка протеина (Банан и клубника)"
	desc = "Банка наполненная протеиновым порошком со вкусом банана и клубники. \
			До ребрендинга вместо банана и клубники была просто клубника."
	icon_state = "protein_bananastrawberry"
	item_state = "protein_bananastrawberry"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 70, /datum/reagent/consumable/drink/banana = 5, /datum/reagent/consumable/drink/strawwberry = 5)

/obj/item/reagent_containers/cup/glass/protein/bananastrawberry/get_ru_names()
	return alist(
		NOMINATIVE = "банка протеина (Банан и клубника)",
		GENITIVE = "банки протеина (Банан и клубника)",
		DATIVE = "банке протеина (Банан и клубника)",
		ACCUSATIVE = "банку протеина (Банан и клубника)",
		INSTRUMENTAL = "банкой протеина (Банан и клубника)",
		PREPOSITIONAL = "банке протеина (Банан и клубника)",
	)

/obj/item/reagent_containers/cup/glass/guarana
	name = "ампула экстракта гуараны"
	desc = "Ампула содержащая экстракт гуараны — вещество стимулирующее мышечную активность. \
			На этикетке нарисована малина, не смотря на то, что в составе нет ничего связанного с ней."
	icon_state = "guarana_raspberry"
	item_state = "guarana_raspberry"
	list_reagents = list(/datum/reagent/status_effect/guarana = 10)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/guarana/get_ru_names()
	return alist(
		NOMINATIVE = "ампула экстракта гуараны",
		GENITIVE = "ампулы экстракта гуараны",
		DATIVE = "ампуле экстракта гуараны",
		ACCUSATIVE = "ампулу экстракта гуараны",
		INSTRUMENTAL = "ампулой экстракта гуараны",
		PREPOSITIONAL = "ампуле экстракта гуараны",
	)

/obj/item/reagent_containers/cup/glass/creatine
	name = "бутылочка креатина"
	desc = "Бутылочка содержащая креатин — вещество повышающее скорость развития мышц. \
			На этикетке нарисована малина, не смотря на то, что в составе нет ничего связанного с ней."
	icon_state = "creatine"
	item_state = "creatine"
	list_reagents = list(/datum/reagent/status_effect/creatine = 10)
	is_glass = FALSE

/obj/item/reagent_containers/cup/glass/creatine/get_ru_names()
	return alist(
		NOMINATIVE = "бутылочка креатина",
		GENITIVE = "бутылочкы креатина",
		DATIVE = "бутылочке креатина",
		ACCUSATIVE = "бутылочку креатина",
		INSTRUMENTAL = "бутылочкой креатина",
		PREPOSITIONAL = "бутылочке креатина",
	)
