/*
 *	Everything derived from the common cardboard box.
 *	Basically everything except the original is a kit (starts full).
 *
 *	Contains:
 *		Empty box, starter boxes (survival/engineer),
 *		Latex glove and sterile mask boxes,
 *		Syringe, beaker, dna injector boxes,
 *		Blanks, flashbangs, and EMP grenade boxes,
 *		Tracking and chemical implant boxes,
 *		Prescription glasses and drinking glass boxes,
 *		Condiment bottle and silly cup boxes,
 *		Donkpocket and monkeycube boxes,
 *		ID and security PDA cart boxes,
 *		Handcuff, mousetrap, and pillbottle boxes,
 *		Snap-pops and matchboxes,
 *		Replacement light boxes.
 *
 *		For syndicate call-ins see uplink_kits.dm
 */

#define BAG_PUTTING_DELAY 6 SECONDS

/obj/item/storage/box
	name = "box"
	icon = 'icons/obj/storage/boxes.dmi'
	desc = "Это обычная коробка."
	gender = FEMALE
	icon_state = "box"
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	item_state = "normal"
	resistance_flags = FLAMMABLE
	use_sound = 'sound/items/handling/cardboard_box_rustle.ogg'
	drop_sound = 'sound/items/handling/drop/cardboardbox_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/cardboardbox_pickup.ogg'
	foldable = /obj/item/stack/sheet/cardboard
	foldable_amt = 1

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/storage/box/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Only use generic declensions for types that keep the base name; named variants fall back to their own names.
/obj/item/storage/box/get_ru_names()
	if(initial(name) != /obj/item/storage/box::name)
		return alist()
	return alist(
		NOMINATIVE = "коробка",
		GENITIVE = "коробки",
		DATIVE = "коробке",
		ACCUSATIVE = "коробку",
		INSTRUMENTAL = "коробкой",
		PREPOSITIONAL = "коробке",
	)

/obj/item/storage/box/get_uplink_log_items()
	. = list()
	for(var/obj/item/contained_item in contents)
		. += contained_item.get_uplink_log_items()

/obj/item/storage/box/large
	name = "large box"
	desc = "Это крайне вместительная коробка."
	icon_state = "largebox"
	item_state = "largebox"
	w_class = 4 // Big, bulky.
	foldable_amt = 4
	storage_slots = 21
	max_combined_w_class = 42 // 21*2

/obj/item/storage/box/large/get_ru_names()
	return alist(
		NOMINATIVE = "большая коробка",
		GENITIVE = "большой коробки",
		DATIVE = "большой коробке",
		ACCUSATIVE = "большую коробку",
		INSTRUMENTAL = "большой коробкой",
		PREPOSITIONAL = "большой коробке",
	)

/obj/item/storage/box/gloves
	name = "box of latex gloves"
	desc = "Внутри лежат белые латексные перчатки."
	icon_state = "box_gloves"

/obj/item/storage/box/gloves/get_ru_names()
	return alist(
		NOMINATIVE = "коробка латексных перчаток",
		GENITIVE = "коробки латексных перчаток",
		DATIVE = "коробке латексных перчаток",
		ACCUSATIVE = "коробку латексных перчаток",
		INSTRUMENTAL = "коробкой латексных перчаток",
		PREPOSITIONAL = "коробке латексных перчаток",
	)

/obj/item/storage/box/gloves/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/clothing/gloves/color/latex(src)

/obj/item/storage/box/masks
	name = "sterile masks"
	desc = "Коробка со стерильными хирургическими масками."
	icon_state = "box_mask"

/obj/item/storage/box/masks/get_ru_names()
	return alist(
		NOMINATIVE = "коробка стерильных масок",
		GENITIVE = "коробки стерильных масок",
		DATIVE = "коробке стерильных масок",
		ACCUSATIVE = "коробку стерильных масок",
		INSTRUMENTAL = "коробкой стерильных масок",
		PREPOSITIONAL = "коробке стерильных масок",
	)

/obj/item/storage/box/masks/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/clothing/mask/surgical(src)

/obj/item/storage/box/syringes
	name = "syringes"
	desc = "На коробке со шприцами напечатан знак биологической опасности."
	icon_state = "box_syringe"

/obj/item/storage/box/syringes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка шприцев",
		GENITIVE = "коробки шприцев",
		DATIVE = "коробке шприцев",
		ACCUSATIVE = "коробку шприцев",
		INSTRUMENTAL = "коробкой шприцев",
		PREPOSITIONAL = "коробке шприцев",
	)

/obj/item/storage/box/syringes/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/reagent_containers/syringe(src)

/obj/item/storage/box/beakers
	name = "beaker box"
	icon_state = "box_beaker"

/obj/item/storage/box/beakers/get_ru_names()
	return alist(
		NOMINATIVE = "коробка мерных стаканов",
		GENITIVE = "коробки мерных стаканов",
		DATIVE = "коробке мерных стаканов",
		ACCUSATIVE = "коробку мерных стаканов",
		INSTRUMENTAL = "коробкой мерных стаканов",
		PREPOSITIONAL = "коробке мерных стаканов",
	)

/obj/item/storage/box/beakers/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/reagent_containers/cup/beaker(src)

/obj/item/storage/box/beakers/bluespace
	name = "box of bluespace beakers"

/obj/item/storage/box/beakers/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "коробка мерных блюспейс-стаканов",
		GENITIVE = "коробки мерных блюспейс-стаканов",
		DATIVE = "коробке мерных блюспейс-стаканов",
		ACCUSATIVE = "коробку мерных блюспейс-стаканов",
		INSTRUMENTAL = "коробкой мерных блюспейс-стаканов",
		PREPOSITIONAL = "коробке мерных блюспейс-стаканов",
	)

/obj/item/storage/box/beakers/bluespace/populate_contents()
	..()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/cup/beaker/bluespace(src)

/obj/item/storage/box/iv_bags
	name = "IV Bags"
	desc = "Внутри лежат пустые пакеты для капельниц."
	icon_state = "box_cross1"

/obj/item/storage/box/iv_bags/get_ru_names()
	return alist(
		NOMINATIVE = "коробка пакетов для капельниц",
		GENITIVE = "коробки пакетов для капельниц",
		DATIVE = "коробке пакетов для капельниц",
		ACCUSATIVE = "коробку пакетов для капельниц",
		INSTRUMENTAL = "коробкой пакетов для капельниц",
		PREPOSITIONAL = "коробке пакетов для капельниц",
	)

/obj/item/storage/box/iv_bags/populate_contents()
	for(var/i in 1 to 7)
		new /obj/item/reagent_containers/iv_bag(src)

/obj/item/storage/box/injectors
	name = "DNA injectors"
	desc = "Судя по маркировке, внутри лежат ДНК-инъекторы."
	icon_state = "box_syringe"

/obj/item/storage/box/injectors/get_ru_names()
	return alist(
		NOMINATIVE = "коробка ДНК-инъекторов",
		GENITIVE = "коробки ДНК-инъекторов",
		DATIVE = "коробке ДНК-инъекторов",
		ACCUSATIVE = "коробку ДНК-инъекторов",
		INSTRUMENTAL = "коробкой ДНК-инъекторов",
		PREPOSITIONAL = "коробке ДНК-инъекторов",
	)

/obj/item/storage/box/injectors/populate_contents()
	new /obj/item/dnainjector/h2m(src)
	new /obj/item/dnainjector/h2m(src)
	new /obj/item/dnainjector/h2m(src)
	new /obj/item/dnainjector/m2h(src)
	new /obj/item/dnainjector/m2h(src)
	new /obj/item/dnainjector/m2h(src)

/obj/item/storage/box/flashbangs
	name = "box of flashbangs (WARNING)"
	desc = "<b>ВНИМАНИЕ! При многократном применении эти устройства могут вызвать слепоту или глухоту.</b>"
	icon_state = "box_flashbang"
	item_state = "sec"

/obj/item/storage/box/flashbangs/get_ru_names()
	return alist(
		NOMINATIVE = "коробка светошумовых гранат (опасно!)",
		GENITIVE = "коробки светошумовых гранат (опасно!)",
		DATIVE = "коробке светошумовых гранат (опасно!)",
		ACCUSATIVE = "коробку светошумовых гранат (опасно!)",
		INSTRUMENTAL = "коробкой светошумовых гранат (опасно!)",
		PREPOSITIONAL = "коробке светошумовых гранат (опасно!)",
	)

/obj/item/storage/box/flashbangs/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/grenade/flashbang(src)

/obj/item/storage/box/flashes
	name = "box of flashbulbs"
	desc = "<b>ВНИМАНИЕ! Вспышки могут серьёзно повредить зрение. Используйте защитные очки.</b>"
	icon_state = "box_security"
	item_state = "sec"

/obj/item/storage/box/flashes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка флешеров",
		GENITIVE = "коробки флешеров",
		DATIVE = "коробке флешеров",
		ACCUSATIVE = "коробку флешеров",
		INSTRUMENTAL = "коробкой флешеров",
		PREPOSITIONAL = "коробке флешеров",
	)

/obj/item/storage/box/flashes/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/flash(src)

/obj/item/storage/box/teargas
	name = "box of tear gas grenades (WARNING)"
	desc = "<b>ВНИМАНИЕ! Газ может вызвать слепоту и раздражение кожи.</b>"
	icon_state = "box_flashbang"
	item_state = "sec"

/obj/item/storage/box/teargas/get_ru_names()
	return alist(
		NOMINATIVE = "коробка гранат со слезоточивым газом (опасно!)",
		GENITIVE = "коробки гранат со слезоточивым газом (опасно!)",
		DATIVE = "коробке гранат со слезоточивым газом (опасно!)",
		ACCUSATIVE = "коробку гранат со слезоточивым газом (опасно!)",
		INSTRUMENTAL = "коробкой гранат со слезоточивым газом (опасно!)",
		PREPOSITIONAL = "коробке гранат со слезоточивым газом (опасно!)",
	)

/obj/item/storage/box/teargas/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/grenade/chem_grenade/teargas(src)

/obj/item/storage/box/barrier
	name = "box of barrier grenades"
	desc = "Мгновенное укрытие."
	icon_state = "box_flashbang"
	item_state = "sec"

/obj/item/storage/box/barrier/get_ru_names()
	return alist(
		NOMINATIVE = "коробка барьерных гранат",
		GENITIVE = "коробки барьерных гранат",
		DATIVE = "коробке барьерных гранат",
		ACCUSATIVE = "коробку барьерных гранат",
		INSTRUMENTAL = "коробкой барьерных гранат",
		PREPOSITIONAL = "коробке барьерных гранат",
	)

/obj/item/storage/box/barrier/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/grenade/barrier(src)

/obj/item/storage/box/emps
	name = "emp grenades"
	desc = "Внутри пять электромагнитных гранат."
	icon_state = "box_of_doom"
	item_state = "syndie"

/obj/item/storage/box/emps/get_ru_names()
	return alist(
		NOMINATIVE = "коробка ЭМИ-гранат",
		GENITIVE = "коробки ЭМИ-гранат",
		DATIVE = "коробке ЭМИ-гранат",
		ACCUSATIVE = "коробку ЭМИ-гранат",
		INSTRUMENTAL = "коробкой ЭМИ-гранат",
		PREPOSITIONAL = "коробке ЭМИ-гранат",
	)

/obj/item/storage/box/emps/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/grenade/empgrenade(src)

/obj/item/storage/box/trackimp
	name = "tracking implant kit"
	desc = "Всё необходимое, чтобы не потерять из виду подозрительных личностей."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"

/obj/item/storage/box/trackimp/get_ru_names()
	return alist(
		NOMINATIVE = "набор отслеживающих имплантов",
		GENITIVE = "набора отслеживающих имплантов",
		DATIVE = "набору отслеживающих имплантов",
		ACCUSATIVE = "набор отслеживающих имплантов",
		INSTRUMENTAL = "набором отслеживающих имплантов",
		PREPOSITIONAL = "наборе отслеживающих имплантов",
	)

/obj/item/storage/box/trackimp/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/implantcase/tracking(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)
	new /obj/item/gps/security(src)

/obj/item/storage/box/minertracker
	name = "boxed tracking implant kit"
	desc = "Чтобы найти тех, кто погиб на проклятой лавовой планете."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"

/obj/item/storage/box/minertracker/get_ru_names()
	return alist(
		NOMINATIVE = "набор шахтёрских маячков",
		GENITIVE = "набора шахтёрских маячков",
		DATIVE = "набору шахтёрских маячков",
		ACCUSATIVE = "набор шахтёрских маячков",
		INSTRUMENTAL = "набором шахтёрских маячков",
		PREPOSITIONAL = "наборе шахтёрских маячков",
	)

/obj/item/storage/box/minertracker/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/implantcase/tracking(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)
	new /obj/item/gps/security(src)

/obj/item/storage/box/chemimp
	name = "chemical implant kit"
	desc = "Всё необходимое для установки имплантов с химическими веществами."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"

/obj/item/storage/box/chemimp/get_ru_names()
	return alist(
		NOMINATIVE = "набор химических имплантов",
		GENITIVE = "набора химических имплантов",
		DATIVE = "набору химических имплантов",
		ACCUSATIVE = "набор химических имплантов",
		INSTRUMENTAL = "набором химических имплантов",
		PREPOSITIONAL = "наборе химических имплантов",
	)

/obj/item/storage/box/chemimp/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/implantcase/chem(src)
	new /obj/item/implanter(src)
	new /obj/item/implantpad(src)

/obj/item/storage/box/exileimp
	name = "boxed exile implant kit"
	desc = "На коробке нарисован клоун, которого пинком отправляют в портал."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"

/obj/item/storage/box/exileimp/get_ru_names()
	return alist(
		NOMINATIVE = "набор имплантов изгнания",
		GENITIVE = "набора имплантов изгнания",
		DATIVE = "набору имплантов изгнания",
		ACCUSATIVE = "набор имплантов изгнания",
		INSTRUMENTAL = "набором имплантов изгнания",
		PREPOSITIONAL = "наборе имплантов изгнания",
	)

/obj/item/storage/box/exileimp/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/implantcase/exile(src)
	new /obj/item/implanter(src)

/obj/item/storage/box/deathimp
	name = "death alarm implant kit"
	desc = "Внутри лежат импланты, следящие за жизненными показателями."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"
	storage_slots = 8

/obj/item/storage/box/deathimp/get_ru_names()
	return alist(
		NOMINATIVE = "набор имплантов оповещения о смерти",
		GENITIVE = "набора имплантов оповещения о смерти",
		DATIVE = "набору имплантов оповещения о смерти",
		ACCUSATIVE = "набор имплантов оповещения о смерти",
		INSTRUMENTAL = "набором имплантов оповещения о смерти",
		PREPOSITIONAL = "наборе имплантов оповещения о смерти",
	)

/obj/item/storage/box/deathimp/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/implantcase/death_alarm(src)
	new /obj/item/implanter(src)

/obj/item/storage/box/tapes
	name = "Tape Box"
	desc = "Запасные кассеты для диктофона."
	icon_state = "box_security"
	item_state = "sec"

/obj/item/storage/box/tapes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кассет",
		GENITIVE = "коробки кассет",
		DATIVE = "коробке кассет",
		ACCUSATIVE = "коробку кассет",
		INSTRUMENTAL = "коробкой кассет",
		PREPOSITIONAL = "коробке кассет",
	)

/obj/item/storage/box/tapes/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/tape(src)

/obj/item/storage/box/rxglasses
	name = "prescription glasses"
	desc = "Очки для тех, кому надоело щуриться."
	icon_state = "box_glasses"

/obj/item/storage/box/rxglasses/get_ru_names()
	return alist(
		NOMINATIVE = "коробка очков для коррекции зрения",
		GENITIVE = "коробки очков для коррекции зрения",
		DATIVE = "коробке очков для коррекции зрения",
		ACCUSATIVE = "коробку очков для коррекции зрения",
		INSTRUMENTAL = "коробкой очков для коррекции зрения",
		PREPOSITIONAL = "коробке очков для коррекции зрения",
	)

/obj/item/storage/box/rxglasses/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/clothing/glasses/regular(src)

/obj/item/storage/box/drinkingglasses
	name = "box of drinking glasses"
	desc = "На коробке нарисованы стаканы."

/obj/item/storage/box/drinkingglasses/get_ru_names()
	return alist(
		NOMINATIVE = "коробка стаканов",
		GENITIVE = "коробки стаканов",
		DATIVE = "коробке стаканов",
		ACCUSATIVE = "коробку стаканов",
		INSTRUMENTAL = "коробкой стаканов",
		PREPOSITIONAL = "коробке стаканов",
	)

/obj/item/storage/box/drinkingglasses/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/reagent_containers/cup/glass/drinkingglass(src)

/obj/item/storage/box/cdeathalarm_kit
	name = "Death Alarm Kit"
	desc = "Всё необходимое для установки имплантов, сообщающих о смерти носителя."
	gender = MALE
	icon_state = "box_biochip"
	item_state = "spec"

/obj/item/storage/box/cdeathalarm_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор имплантов оповещения о смерти",
		GENITIVE = "набора имплантов оповещения о смерти",
		DATIVE = "набору имплантов оповещения о смерти",
		ACCUSATIVE = "набор имплантов оповещения о смерти",
		INSTRUMENTAL = "набором имплантов оповещения о смерти",
		PREPOSITIONAL = "наборе имплантов оповещения о смерти",
	)

/obj/item/storage/box/cdeathalarm_kit/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/implantcase/death_alarm(src)
	new /obj/item/implanter(src)

/obj/item/storage/box/condimentbottles
	name = "box of condiment bottles"
	desc = "На коробке красуется большое пятно кетчупа."

/obj/item/storage/box/condimentbottles/get_ru_names()
	return alist(
		NOMINATIVE = "коробка бутылочек для соусов",
		GENITIVE = "коробки бутылочек для соусов",
		DATIVE = "коробке бутылочек для соусов",
		ACCUSATIVE = "коробку бутылочек для соусов",
		INSTRUMENTAL = "коробкой бутылочек для соусов",
		PREPOSITIONAL = "коробке бутылочек для соусов",
	)

/obj/item/storage/box/condimentbottles/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/reagent_containers/condiment(src)

/obj/item/storage/box/cups
	name = "box of paper cups"
	desc = "На коробке нарисованы бумажные стаканчики."
	icon_state = "box_cups"

/obj/item/storage/box/cups/get_ru_names()
	return alist(
		NOMINATIVE = "коробка бумажных стаканчиков",
		GENITIVE = "коробки бумажных стаканчиков",
		DATIVE = "коробке бумажных стаканчиков",
		ACCUSATIVE = "коробку бумажных стаканчиков",
		INSTRUMENTAL = "коробкой бумажных стаканчиков",
		PREPOSITIONAL = "коробке бумажных стаканчиков",
	)

/obj/item/storage/box/cups/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/reagent_containers/cup/glass/sillycup(src)

/obj/item/storage/box/donkpockets
	name = "box of donk-pockets"
	desc = "<b>Инструкция:</b> <i>Разогрейте в микроволновой печи. Если продукт не употреблять в течение семи минут, он остынет.</i>"
	icon_state = "donkpocket_box"
	item_state = "donks"

/obj/item/storage/box/donkpockets/get_ru_names()
	return alist(
		NOMINATIVE = "коробка с Донк-покетами",
		GENITIVE = "коробки с Донк-покетами",
		DATIVE = "коробке с Донк-покетами",
		ACCUSATIVE = "коробку с Донк-покетами",
		INSTRUMENTAL = "коробкой с Донк-покетами",
		PREPOSITIONAL = "коробке с Донк-покетами",
	)

/obj/item/storage/box/donkpockets/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/reagent_containers/food/snacks/donkpocket(src)

/obj/item/storage/box/warmdonkpockets
	name = "box of warm donk-pockets"
	desc = "Коробка с уже разогретыми Донк-покетами. Ням-ням!"
	icon_state = "donkpocket_box"
	item_state = "donks"

/obj/item/storage/box/warmdonkpockets/get_ru_names()
	return alist(
		NOMINATIVE = "коробка с разогретыми Донк-покетами",
		GENITIVE = "коробки с разогретыми Донк-покетами",
		DATIVE = "коробке с разогретыми Донк-покетами",
		ACCUSATIVE = "коробку с разогретыми Донк-покетами",
		INSTRUMENTAL = "коробкой с разогретыми Донк-покетами",
		PREPOSITIONAL = "коробке с разогретыми Донк-покетами",
	)

/obj/item/storage/box/warmdonkpockets/populate_contents()
	for(var/i in 1 to 6)
		new /obj/item/reagent_containers/food/snacks/warmdonkpocket(src)


/obj/item/storage/box/syndidonkpockets
	name = "box of donk-pockets"
	desc = "Эта коробка кажется немного тёплой на ощупь."
	icon_state = "donkpocket_box"
	item_state = "donks"

/obj/item/storage/box/syndidonkpockets/get_ru_names()
	return alist(
		NOMINATIVE = "коробка с Донк-покетами",
		GENITIVE = "коробки с Донк-покетами",
		DATIVE = "коробке с Донк-покетами",
		ACCUSATIVE = "коробку с Донк-покетами",
		INSTRUMENTAL = "коробкой с Донк-покетами",
		PREPOSITIONAL = "коробке с Донк-покетами",
	)

/obj/item/storage/box/syndidonkpockets/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/reagent_containers/food/snacks/syndidonkpocket(src)

/obj/item/storage/box/coffeepack
	name = "arabica beans"
	desc = "Пакет, содержащий высушенные зёрна кофе арабика. Произведено \"Waffle Corp\"."
	gender = PLURAL
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "arabica_beans"
	storage_slots = 5
	can_hold = list(/obj/item/reagent_containers/food/snacks/grown/coffee)
	var/beantype = /obj/item/reagent_containers/food/snacks/grown/coffee

/obj/item/storage/box/coffeepack/get_ru_names()
	return alist(
		NOMINATIVE = "зёрна кофе арабика",
		GENITIVE = "зёрен кофе арабика",
		DATIVE = "зёрнам кофе арабика",
		ACCUSATIVE = "зёрна кофе арабика",
		INSTRUMENTAL = "зёрнами кофе арабика",
		PREPOSITIONAL = "зёрнах кофе арабика"
	)

/obj/item/storage/box/coffeepack/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/coffeemaker_item_loader)

/obj/item/storage/box/coffeepack/populate_contents()
	for(var/i in 1 to storage_slots)
		var/obj/item/reagent_containers/food/snacks/grown/coffee/bean = new beantype(src)
		bean.dry = TRUE
		bean.add_atom_colour(COLOR_DRIED_TAN, FIXED_COLOUR_PRIORITY)

/obj/item/storage/box/coffeepack/examine(mob/user)
	. = ..()
	if(!in_range(user, src))
		return
	if(LAZYLEN(contents) > 0)
		return
	. += span_notice("Пусто.")

/obj/item/storage/box/coffeepack/robusta
	name = "robusta beans"
	desc = "Пакет, содержащий высушенные зёрна кофе робуста. Произведено \"Waffle Corp\"."
	icon_state = "robusta_beans"
	beantype = /obj/item/reagent_containers/food/snacks/grown/coffee/robusta

/obj/item/storage/box/coffeepack/robusta/get_ru_names()
	return alist(
		NOMINATIVE = "зёрна кофе робуста",
		GENITIVE = "зёрен кофе робуста",
		DATIVE = "зёрнам кофе робуста",
		ACCUSATIVE = "зёрна кофе робуста",
		INSTRUMENTAL = "зёрнами кофе робуста",
		PREPOSITIONAL = "зёрнах кофе робуста"
	)

/obj/item/storage/box/monkeycubes
	name = "monkey cube box"
	desc = "Кубы шимпанзе фирмы \"Драймейт\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды!"
	icon_state = "monkey_box"
	item_state = "mcube"
	can_hold = list(/obj/item/reagent_containers/food/snacks/monkeycube)
	var/monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube

/obj/item/storage/box/monkeycubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кубов шимпанзе",
		GENITIVE = "коробки кубов шимпанзе",
		DATIVE = "коробке кубов шимпанзе",
		ACCUSATIVE = "коробку кубов шимпанзе",
		INSTRUMENTAL = "коробкой кубов шимпанзе",
		PREPOSITIONAL = "коробке кубов шимпанзе"
	)

/obj/item/storage/box/monkeycubes/populate_contents()
	for(var/i in 1 to 7)
		new monkey_cube_type(src)

/obj/item/storage/box/monkeycubes/Initialize(mapload)
	. = ..()
	pixel_x = base_pixel_x + rand(-5,5)
	pixel_y = base_pixel_y + rand(-5,5)

/obj/item/storage/box/monkeycubes/syndicate
	desc = "Кубы шимпанзе фирмы \"Waffle Co.\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды и щепотку обмана!"
	monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube/syndicate

/obj/item/storage/box/monkeycubes/farwacubes
	name = "farwa cube box"
	desc = "Кубы фарв фирмы \"Драймейт\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды!"
	icon_state = "farwa_box"
	monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube/farwacube

/obj/item/storage/box/monkeycubes/farwacubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кубов фарв",
		GENITIVE = "коробки кубов фарв",
		DATIVE = "коробке кубов фарв",
		ACCUSATIVE = "коробку кубов фарв",
		INSTRUMENTAL = "коробкой кубов фарв",
		PREPOSITIONAL = "коробке кубов фарв"
	)

/obj/item/storage/box/monkeycubes/stokcubes
	name = "stok cube box"
	desc = "Кубы стоков фирмы \"Драймейт\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды!"
	icon_state = "stok_box"
	monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube/stokcube

/obj/item/storage/box/monkeycubes/stokcubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кубов стоков",
		GENITIVE = "коробки кубов стоков",
		DATIVE = "коробке кубов стоков",
		ACCUSATIVE = "коробку кубов стоков",
		INSTRUMENTAL = "коробкой кубов стоков",
		PREPOSITIONAL = "коробке кубов стоков"
	)

/obj/item/storage/box/monkeycubes/neaeracubes
	name = "neaera cube box"
	desc = "Кубы неар фирмы \"Драймейт\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды!"
	icon_state = "neaera_box"
	monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube/neaeracube


/obj/item/storage/box/monkeycubes/neaeracubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кубов неар",
		GENITIVE = "коробки кубов неар",
		DATIVE = "коробке кубов неар",
		ACCUSATIVE = "коробку кубов неар",
		INSTRUMENTAL = "коробкой кубов неар",
		PREPOSITIONAL = "коробке кубов неар"
	)

/obj/item/storage/box/monkeycubes/wolpincubes
	name = "wolpin cube box"
	desc = "Кубы вульпинов фирмы \"Драймейт\". Коробка содержит высушенных и сжатых существ, удобных для транспортировки. Просто добавь воды!"
	icon_state = "wolpin_box"
	monkey_cube_type = /obj/item/reagent_containers/food/snacks/monkeycube/wolpincube

/obj/item/storage/box/monkeycubes/wolpincubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кубов вульпинов",
		GENITIVE = "коробки кубов вульпинов",
		DATIVE = "коробке кубов вульпинов",
		ACCUSATIVE = "коробку кубов вульпинов",
		INSTRUMENTAL = "коробкой кубов вульпинов",
		PREPOSITIONAL = "коробке кубов вульпинов"
	)

/obj/item/storage/box/permits
	name = "box of construction permits"
	desc = "Бланки, которыми официально оформляют пристройки к станции."
	icon_state = "box_id"

/obj/item/storage/box/permits/get_ru_names()
	return alist(
		NOMINATIVE = "коробка разрешений на строительство",
		GENITIVE = "коробки разрешений на строительство",
		DATIVE = "коробке разрешений на строительство",
		ACCUSATIVE = "коробку разрешений на строительство",
		INSTRUMENTAL = "коробкой разрешений на строительство",
		PREPOSITIONAL = "коробке разрешений на строительство",
	)

/obj/item/storage/box/permits/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/areaeditor/permit(src)

/obj/item/storage/box/syndicate_permits
	name = "box of syndicate construction permits"
	desc = "Бланки Синдиката, которыми официально оформляют пристройки к станции."
	icon_state = "syndie_id"
	item_state = "syndie"

/obj/item/storage/box/syndicate_permits/get_ru_names()
	return alist(
		NOMINATIVE = "коробка разрешений Синдиката на строительство",
		GENITIVE = "коробки разрешений Синдиката на строительство",
		DATIVE = "коробке разрешений Синдиката на строительство",
		ACCUSATIVE = "коробку разрешений Синдиката на строительство",
		INSTRUMENTAL = "коробкой разрешений Синдиката на строительство",
		PREPOSITIONAL = "коробке разрешений Синдиката на строительство",
	)

/obj/item/storage/box/syndicate_permits/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/areaeditor/permit/syndicate(src)

/obj/item/storage/box/ids
	name = "spare IDs"
	desc = "Внутри множество незаполненных ID-карт."
	icon_state = "box_id"

/obj/item/storage/box/ids/get_ru_names()
	return alist(
		NOMINATIVE = "коробка запасных ID-карт",
		GENITIVE = "коробки запасных ID-карт",
		DATIVE = "коробке запасных ID-карт",
		ACCUSATIVE = "коробку запасных ID-карт",
		INSTRUMENTAL = "коробкой запасных ID-карт",
		PREPOSITIONAL = "коробке запасных ID-карт",
	)

/obj/item/storage/box/ids/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/card/id(src)

/obj/item/storage/box/prisoner
	name = "prisoner IDs"
	desc = "Отнимите у них последнее, что осталось, — имя."
	icon_state = "box_id"

/obj/item/storage/box/prisoner/get_ru_names()
	return alist(
		NOMINATIVE = "коробка ID-карт заключённых",
		GENITIVE = "коробки ID-карт заключённых",
		DATIVE = "коробке ID-карт заключённых",
		ACCUSATIVE = "коробку ID-карт заключённых",
		INSTRUMENTAL = "коробкой ID-карт заключённых",
		PREPOSITIONAL = "коробке ID-карт заключённых",
	)

/obj/item/storage/box/prisoner/populate_contents()
	new /obj/item/card/id/prisoner/one(src)
	new /obj/item/card/id/prisoner/two(src)
	new /obj/item/card/id/prisoner/three(src)
	new /obj/item/card/id/prisoner/four(src)
	new /obj/item/card/id/prisoner/five(src)
	new /obj/item/card/id/prisoner/six(src)
	new /obj/item/card/id/prisoner/seven(src)

/obj/item/storage/box/seccarts
	name = "spare R.O.B.U.S.T. Cartridges"
	desc = "Запасные картриджи R.O.B.U.S.T. для службы безопасности."
	icon_state = "box_security"
	item_state = "sec"

/obj/item/storage/box/seccarts/get_ru_names()
	return alist(
		NOMINATIVE = "коробка картриджей R.O.B.U.S.T.",
		GENITIVE = "коробки картриджей R.O.B.U.S.T.",
		DATIVE = "коробке картриджей R.O.B.U.S.T.",
		ACCUSATIVE = "коробку картриджей R.O.B.U.S.T.",
		INSTRUMENTAL = "коробкой картриджей R.O.B.U.S.T.",
		PREPOSITIONAL = "коробке картриджей R.O.B.U.S.T.",
	)

/obj/item/storage/box/seccarts/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/cartridge/security(src)

/obj/item/storage/box/holobadge
	name = "holobadge box"
	icon_state = "box_badge"
	item_state = "sec"
	desc = "Если верить надписи, внутри голографические жетоны."

/obj/item/storage/box/holobadge/get_ru_names()
	return alist(
		NOMINATIVE = "коробка голографических жетонов",
		GENITIVE = "коробки голографических жетонов",
		DATIVE = "коробке голографических жетонов",
		ACCUSATIVE = "коробку голографических жетонов",
		INSTRUMENTAL = "коробкой голографических жетонов",
		PREPOSITIONAL = "коробке голографических жетонов",
	)

/obj/item/storage/box/holobadge/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/clothing/accessory/holobadge(src)
	new /obj/item/clothing/accessory/holobadge/cord(src)
	new /obj/item/clothing/accessory/holobadge/cord(src)

/obj/item/storage/box/evidence
	name = "evidence bag box"
	desc = "Если верить надписи, внутри пакеты для улик."
	icon_state = "box_evidence"
	item_state = "sec"

/obj/item/storage/box/evidence/get_ru_names()
	return alist(
		NOMINATIVE = "коробка пакетов для улик",
		GENITIVE = "коробки пакетов для улик",
		DATIVE = "коробке пакетов для улик",
		ACCUSATIVE = "коробку пакетов для улик",
		INSTRUMENTAL = "коробкой пакетов для улик",
		PREPOSITIONAL = "коробке пакетов для улик",
	)

/obj/item/storage/box/evidence/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/evidencebag(src)

/obj/item/storage/box/handcuffs
	name = "spare handcuffs"
	desc = "Коробка, полная запасных наручников."
	icon_state = "box_handcuff"
	item_state = "sec"

/obj/item/storage/box/handcuffs/get_ru_names()
	return alist(
		NOMINATIVE = "коробка наручников",
		GENITIVE = "коробки наручников",
		DATIVE = "коробке наручников",
		ACCUSATIVE = "коробку наручников",
		INSTRUMENTAL = "коробкой наручников",
		PREPOSITIONAL = "коробке наручников",
	)

/obj/item/storage/box/handcuffs/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/restraints/handcuffs(src)

/obj/item/storage/box/zipties
	name = "box of spare zipties"
	desc = "Коробка, полная пластиковых стяжек."
	icon_state = "box_handcuff"
	item_state = "sec"

/obj/item/storage/box/zipties/get_ru_names()
	return alist(
		NOMINATIVE = "коробка пластиковых стяжек",
		GENITIVE = "коробки пластиковых стяжек",
		DATIVE = "коробке пластиковых стяжек",
		ACCUSATIVE = "коробку пластиковых стяжек",
		INSTRUMENTAL = "коробкой пластиковых стяжек",
		PREPOSITIONAL = "коробке пластиковых стяжек",
	)

/obj/item/storage/box/zipties/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/restraints/handcuffs/cable/zipties(src)

/obj/item/storage/box/alienhandcuffs
	name = "box of spare handcuffs"
	desc = "Коробка, полная наручников."
	icon_state = "box_abductor_handcuffs"
	item_state = "abductor"

/obj/item/storage/box/alienhandcuffs/get_ru_names()
	return alist(
		NOMINATIVE = "коробка запасных наручников",
		GENITIVE = "коробки запасных наручников",
		DATIVE = "коробке запасных наручников",
		ACCUSATIVE = "коробку запасных наручников",
		INSTRUMENTAL = "коробкой запасных наручников",
		PREPOSITIONAL = "коробке запасных наручников",
	)

/obj/item/storage/box/alienhandcuffs/populate_contents()
	for(var/i in 1 to 7)
		new	/obj/item/restraints/handcuffs/alien(src)

/obj/item/storage/box/manacles
	name = "box of spare manacles"
	desc = "Полная коробка кандалов. Старая добрая классика."
	icon_state = "box_manacle"
	item_state = "ninja"

/obj/item/storage/box/manacles/get_ru_names()
	return alist(
		NOMINATIVE = "коробка кандалов",
		GENITIVE = "коробки кандалов",
		DATIVE = "коробке кандалов",
		ACCUSATIVE = "коробку кандалов",
		INSTRUMENTAL = "коробкой кандалов",
		PREPOSITIONAL = "коробке кандалов",
	)

/obj/item/storage/box/manacles/populate_contents()
	for(var/i in 1 to 7)
		new	/obj/item/restraints/handcuffs/manacles(src)

/obj/item/storage/box/fakesyndiesuit
	name = "boxed space suit and helmet"
	desc = "Изящная прочная коробка для хранения копий скафандров."
	icon_state = "box_of_doom"
	item_state = "syndie"

/obj/item/storage/box/fakesyndiesuit/get_ru_names()
	return alist(
		NOMINATIVE = "коробка с копией скафандра и шлема",
		GENITIVE = "коробки с копией скафандра и шлема",
		DATIVE = "коробке с копией скафандра и шлема",
		ACCUSATIVE = "коробку с копией скафандра и шлема",
		INSTRUMENTAL = "коробкой с копией скафандра и шлема",
		PREPOSITIONAL = "коробке с копией скафандра и шлема",
	)

/obj/item/storage/box/fakesyndiesuit/populate_contents()
	new /obj/item/clothing/head/syndicatefake(src)
	new /obj/item/clothing/suit/syndicatefake(src)

/obj/item/storage/box/enforcer_rubber
	name = "enforcer pistol kit (rubber)"
	desc = "На коробке изображены пистолет и два магазина. Надпись гласит: \"НЕЛЕТАЛЬНОЕ ОРУЖИЕ\"."
	gender = MALE
	icon_state = "box_ert"
	item_state = "ert"

/obj/item/storage/box/enforcer_rubber/get_ru_names()
	return alist(
		NOMINATIVE = "набор пистолета \"Блюститель\" с резиновыми пулями",
		GENITIVE = "набора пистолета \"Блюститель\" с резиновыми пулями",
		DATIVE = "набору пистолета \"Блюститель\" с резиновыми пулями",
		ACCUSATIVE = "набор пистолета \"Блюститель\" с резиновыми пулями",
		INSTRUMENTAL = "набором пистолета \"Блюститель\" с резиновыми пулями",
		PREPOSITIONAL = "наборе пистолета \"Блюститель\" с резиновыми пулями",
	)

/obj/item/storage/box/enforcer_rubber/populate_contents()
	new /obj/item/gun/projectile/automatic/pistol/enforcer(src) // loaded with rubber by default
	new /obj/item/ammo_box/magazine/enforcer(src)
	new /obj/item/ammo_box/magazine/enforcer(src)

/obj/item/storage/box/enforcer_lethal
	name = "enforcer pistol kit (lethal)"
	desc = "На коробке изображены пистолет и два магазина. Надпись гласит: \"ЛЕТАЛЬНОЕ ОРУЖИЕ\"."
	gender = MALE
	icon_state = "box_ert"
	item_state = "ert"

/obj/item/storage/box/enforcer_lethal/get_ru_names()
	return alist(
		NOMINATIVE = "набор пистолета \"Блюститель\" с боевыми патронами",
		GENITIVE = "набора пистолета \"Блюститель\" с боевыми патронами",
		DATIVE = "набору пистолета \"Блюститель\" с боевыми патронами",
		ACCUSATIVE = "набор пистолета \"Блюститель\" с боевыми патронами",
		INSTRUMENTAL = "набором пистолета \"Блюститель\" с боевыми патронами",
		PREPOSITIONAL = "наборе пистолета \"Блюститель\" с боевыми патронами",
	)

/obj/item/storage/box/enforcer_lethal/populate_contents()
	new /obj/item/gun/projectile/automatic/pistol/enforcer/lethal(src)
	new /obj/item/ammo_box/magazine/enforcer/lethal(src)
	new /obj/item/ammo_box/magazine/enforcer/lethal(src)

/obj/item/storage/box/enforcer/security
	name = "enforcer pistol kit (rubber)"
	desc = "На коробке изображены пистолет и два магазина. Надпись гласит: \"НЕЛЕТАЛЬНОЕ ОРУЖИЕ\"."
	gender = MALE
	icon_state = "box_ert"
	item_state = "ert"

/obj/item/storage/box/enforcer/security/get_ru_names()
	return alist(
		NOMINATIVE = "набор пистолета \"Блюститель\" с резиновыми пулями",
		GENITIVE = "набора пистолета \"Блюститель\" с резиновыми пулями",
		DATIVE = "набору пистолета \"Блюститель\" с резиновыми пулями",
		ACCUSATIVE = "набор пистолета \"Блюститель\" с резиновыми пулями",
		INSTRUMENTAL = "набором пистолета \"Блюститель\" с резиновыми пулями",
		PREPOSITIONAL = "наборе пистолета \"Блюститель\" с резиновыми пулями",
	)

/obj/item/storage/box/enforcer/security/populate_contents()
	new /obj/item/gun/projectile/automatic/pistol/enforcer(src) // loaded with rubber by default
	new /obj/item/ammo_box/magazine/enforcer(src)
	new /obj/item/ammo_box/magazine/enforcer(src)

/obj/item/storage/box/bartender_rare_ingredients_kit
	name = "bartender rare reagents kit"
	desc = "Набор для опытных барменов."
	gender = MALE

/obj/item/storage/box/bartender_rare_ingredients_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор редких веществ для бармена",
		GENITIVE = "набора редких веществ для бармена",
		DATIVE = "набору редких веществ для бармена",
		ACCUSATIVE = "набор редких веществ для бармена",
		INSTRUMENTAL = "набором редких веществ для бармена",
		PREPOSITIONAL = "наборе редких веществ для бармена",
	)

/obj/item/storage/box/bartender_rare_ingredients_kit/populate_contents()
	var/list/reagent_list = list(/datum/reagent/acid, /datum/reagent/radium, /datum/reagent/medicine/ether, /datum/reagent/methamphetamine, /datum/reagent/plasma, /datum/reagent/gold, /datum/reagent/silver, /datum/reagent/consumable/capsaicin, /datum/reagent/psilocybin)
	for(var/reag in reagent_list)
		var/obj/item/reagent_containers/cup/bottle/B = new(src)
		B.reagents.add_reagent(reag, 30)
		B.name = "[reag] bottle"

/obj/item/storage/box/chef_rare_ingredients_kit
	name = "chef rare reagents kit"
	desc = "Набор для опытных поваров."
	gender = MALE
	icon_state = "box_of_doom"
	item_state = "syndie"

/obj/item/storage/box/chef_rare_ingredients_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор редких ингредиентов для повара",
		GENITIVE = "набора редких ингредиентов для повара",
		DATIVE = "набору редких ингредиентов для повара",
		ACCUSATIVE = "набор редких ингредиентов для повара",
		INSTRUMENTAL = "набором редких ингредиентов для повара",
		PREPOSITIONAL = "наборе редких ингредиентов для повара",
	)

/obj/item/storage/box/chef_rare_ingredients_kit/populate_contents()
	new /obj/item/reagent_containers/condiment/soysauce(src)
	new /obj/item/reagent_containers/condiment/enzyme(src)
	new /obj/item/reagent_containers/condiment/pack/hotsauce(src)
	new /obj/item/kitchen/knife/butcher(src)
	var/list/reagent_list = list(/datum/reagent/questionmark, /datum/reagent/consumable/drink/triple_citrus, /datum/reagent/medicine/salglu_solution, /datum/reagent/consumable/nutriment, /datum/reagent/consumable/gravy, /datum/reagent/consumable/honey, /datum/reagent/consumable/vitfro)
	for(var/reag in reagent_list)
		var/obj/item/reagent_containers/cup/bottle/B = new(src)
		B.reagents.add_reagent(reag, 30)
		B.name = "[reag] bottle"

/obj/item/storage/box/mousetraps
	name = "box of Pest-B-Gon mousetraps"
	desc = "<b><span style='color: red;'>ВНИМАНИЕ!</span></b> <i>Хранить в недоступном для детей месте.</i>"
	icon_state = "box_mousetraps"

/obj/item/storage/box/mousetraps/get_ru_names()
	return alist(
		NOMINATIVE = "коробка мышеловок Pest-B-Gon",
		GENITIVE = "коробки мышеловок Pest-B-Gon",
		DATIVE = "коробке мышеловок Pest-B-Gon",
		ACCUSATIVE = "коробку мышеловок Pest-B-Gon",
		INSTRUMENTAL = "коробкой мышеловок Pest-B-Gon",
		PREPOSITIONAL = "коробке мышеловок Pest-B-Gon",
	)

/obj/item/storage/box/mousetraps/populate_contents()
	for(var/I in 1 to 6)
		new /obj/item/assembly/mousetrap(src)

/obj/item/storage/box/pillbottles
	name = "box of pill bottles"
	desc = "На коробке нарисованы баночки для таблеток."
	icon_state = "box_pillpacks"

/obj/item/storage/box/pillbottles/get_ru_names()
	return alist(
		NOMINATIVE = "коробка баночек для таблеток",
		GENITIVE = "коробки баночек для таблеток",
		DATIVE = "коробке баночек для таблеток",
		ACCUSATIVE = "коробку баночек для таблеток",
		INSTRUMENTAL = "коробкой баночек для таблеток",
		PREPOSITIONAL = "коробке баночек для таблеток",
	)

/obj/item/storage/box/pillbottles/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/storage/pill_bottle(src)

/obj/item/storage/box/patch_packs
	name = "box of patch packs"
	desc = "На коробке нарисованы упаковки для медицинских пластырей."

/obj/item/storage/box/patch_packs/get_ru_names()
	return alist(
		NOMINATIVE = "коробка упаковок для пластырей",
		GENITIVE = "коробки упаковок для пластырей",
		DATIVE = "коробке упаковок для пластырей",
		ACCUSATIVE = "коробку упаковок для пластырей",
		INSTRUMENTAL = "коробкой упаковок для пластырей",
		PREPOSITIONAL = "коробке упаковок для пластырей",
	)

/obj/item/storage/box/patch_packs/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/storage/pill_bottle/patch_pack(src)

/obj/item/storage/box/bodybags
	name = "body bags"
	desc = "Внутри лежат сложенные мешки для тел."
	icon_state = "box_bodybags"

/obj/item/storage/box/bodybags/get_ru_names()
	return alist(
		NOMINATIVE = "коробка мешков для тел",
		GENITIVE = "коробки мешков для тел",
		DATIVE = "коробке мешков для тел",
		ACCUSATIVE = "коробку мешков для тел",
		INSTRUMENTAL = "коробкой мешков для тел",
		PREPOSITIONAL = "коробке мешков для тел",
	)

/obj/item/storage/box/bodybags/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/bodybag(src)

/obj/item/storage/box/bodybags/biohazard
	name = "biohazard body bags"
	desc = "Внутри лежат мешки для биологически опасных останков."
	icon_state = "biohazard_bodybags"
	item_state = "biohazard_bodybags"

/obj/item/storage/box/bodybags/biohazard/get_ru_names()
	return alist(
		NOMINATIVE = "коробка мешков для заражённых тел",
		GENITIVE = "коробки мешков для заражённых тел",
		DATIVE = "коробке мешков для заражённых тел",
		ACCUSATIVE = "коробку мешков для заражённых тел",
		INSTRUMENTAL = "коробкой мешков для заражённых тел",
		PREPOSITIONAL = "коробке мешков для заражённых тел",
	)

/obj/item/storage/box/bodybags/biohazard/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/bodybag/biohazard(src)

/obj/item/storage/box/snappops
	name = "snap pop box"
	desc = "Восемь хлопушек в обёртках! Для детей от восьми лет. Детям не давать."
	icon = 'icons/obj/toy.dmi'
	icon_state = "spbox"
	storage_slots = 8
	can_hold = list(/obj/item/toy/snappop)

/obj/item/storage/box/snappops/get_ru_names()
	return alist(
		NOMINATIVE = "коробка хлопушек",
		GENITIVE = "коробки хлопушек",
		DATIVE = "коробке хлопушек",
		ACCUSATIVE = "коробку хлопушек",
		INSTRUMENTAL = "коробкой хлопушек",
		PREPOSITIONAL = "коробке хлопушек",
	)

/obj/item/storage/box/snappops/populate_contents()
	for(var/I in 1 to storage_slots)
		new /obj/item/toy/snappop(src)

/obj/item/storage/box/matches
	name = "matchbox"
	desc = "Маленький коробок плазменных спичек почти премиум-класса."
	gender = MALE
	icon = 'icons/obj/cigarettes.dmi'
	icon_state = "matchbox"
	item_state = "matchbox"
	base_icon_state = "matchbox"
	storage_slots = 10
	w_class = WEIGHT_CLASS_TINY
	max_w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_BELT
	drop_sound = 'sound/items/handling/drop/matchbox_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/matchbox_pickup.ogg'
	can_hold = list(/obj/item/match)
	use_sound = SFX_PATCHPACK
	custom_price = PAYCHECK_MIN * 0.5

/obj/item/storage/box/matches/get_ru_names()
	return alist(
		NOMINATIVE = "коробок спичек",
		GENITIVE = "коробка спичек",
		DATIVE = "коробку спичек",
		ACCUSATIVE = "коробок спичек",
		INSTRUMENTAL = "коробком спичек",
		PREPOSITIONAL = "коробке спичек",
	)

/obj/item/storage/box/matches/populate_contents()
	for(var/i in 1 to storage_slots)
		new /obj/item/match(src)

/obj/item/storage/box/matches/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/match))
		var/obj/item/match/match = I
		if(match.lit)
			return ..()
		add_fingerprint(user)
		match.matchignite()
		playsound(user.loc, 'sound/goonstation/misc/matchstick_light.ogg', 50, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/item/storage/box/matches/update_icon_state()
	switch(length(contents))
		if(10 to INFINITY)
			icon_state = base_icon_state
		if(5 to 9)
			icon_state = "[base_icon_state]_almostfull"
		if(1 to 4)
			icon_state = "[base_icon_state]_almostempty"
		else
			icon_state = "[base_icon_state]_e"

/obj/item/storage/box/autoinjectors
	name = "box of injectors"
	desc = "Внутри лежат автоинъекторы."
	icon_state = "box_syringe"

/obj/item/storage/box/autoinjectors/get_ru_names()
	return alist(
		NOMINATIVE = "коробка автоинъекторов",
		GENITIVE = "коробки автоинъекторов",
		DATIVE = "коробке автоинъекторов",
		ACCUSATIVE = "коробку автоинъекторов",
		INSTRUMENTAL = "коробкой автоинъекторов",
		PREPOSITIONAL = "коробке автоинъекторов",
	)

/obj/item/storage/box/autoinjectors/populate_contents()
	for(var/I in 1 to storage_slots)
		new /obj/item/reagent_containers/hypospray/autoinjector(src)

/obj/item/storage/box/autoinjector/utility
	name = "autoinjector kit"
	desc = "Несколько полезных автоинъекторов для бережливого шахтёра."
	gender = MALE
	icon_state = "box_syringe"

/obj/item/storage/box/autoinjector/utility/get_ru_names()
	return alist(
		NOMINATIVE = "набор шахтёрских автоинъекторов",
		GENITIVE = "набора шахтёрских автоинъекторов",
		DATIVE = "набору шахтёрских автоинъекторов",
		ACCUSATIVE = "набор шахтёрских автоинъекторов",
		INSTRUMENTAL = "набором шахтёрских автоинъекторов",
		PREPOSITIONAL = "наборе шахтёрских автоинъекторов",
	)

/obj/item/storage/box/autoinjector/utility/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector/teporone(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/teporone(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/stimpack(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/stimpack(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/stimpack(src)

/obj/item/storage/box/lights
	name = "replacement bulbs"
	icon_state = "box_lamps"
	item_state = "eng"
	desc = "Ячейки внутри рассчитаны только на лампочки и лампы-трубки."
	storage_slots=21
	can_hold = list(/obj/item/light/tube, /obj/item/light/bulb)
	max_combined_w_class = 21
	use_to_pickup = 1 // for picking up broken bulbs, not that most people will try

/obj/item/storage/box/lights/get_ru_names()
	return alist(
		NOMINATIVE = "коробка запасных лампочек",
		GENITIVE = "коробки запасных лампочек",
		DATIVE = "коробке запасных лампочек",
		ACCUSATIVE = "коробку запасных лампочек",
		INSTRUMENTAL = "коробкой запасных лампочек",
		PREPOSITIONAL = "коробке запасных лампочек",
	)

/obj/item/storage/box/lights/bulbs/populate_contents()
	for(var/I in 1 to 21)
		new /obj/item/light/bulb(src)

/obj/item/storage/box/lights/tubes
	name = "replacement tubes"
	icon_state = "box_tubes"

/obj/item/storage/box/lights/tubes/get_ru_names()
	return alist(
		NOMINATIVE = "коробка запасных ламп-трубок",
		GENITIVE = "коробки запасных ламп-трубок",
		DATIVE = "коробке запасных ламп-трубок",
		ACCUSATIVE = "коробку запасных ламп-трубок",
		INSTRUMENTAL = "коробкой запасных ламп-трубок",
		PREPOSITIONAL = "коробке запасных ламп-трубок",
	)

/obj/item/storage/box/lights/tubes/populate_contents()
	for(var/I in 1 to 21)
		new /obj/item/light/tube(src)

/obj/item/storage/box/lights/mixed
	name = "replacement lights"
	icon_state = "box_mixed"

/obj/item/storage/box/lights/mixed/get_ru_names()
	return alist(
		NOMINATIVE = "коробка запасных ламп",
		GENITIVE = "коробки запасных ламп",
		DATIVE = "коробке запасных ламп",
		ACCUSATIVE = "коробку запасных ламп",
		INSTRUMENTAL = "коробкой запасных ламп",
		PREPOSITIONAL = "коробке запасных ламп",
	)

/obj/item/storage/box/lights/mixed/populate_contents()
	for(var/I in 1 to 14)
		new /obj/item/light/tube(src)
	for(var/I in 1 to 7)
		new /obj/item/light/bulb(src)

/obj/item/storage/box/barber
	name = "Barber Starter Kit"
	desc = "Всё необходимое для новой причёски."
	gender = MALE

/obj/item/storage/box/barber/get_ru_names()
	return alist(
		NOMINATIVE = "набор начинающего парикмахера",
		GENITIVE = "набора начинающего парикмахера",
		DATIVE = "набору начинающего парикмахера",
		ACCUSATIVE = "набор начинающего парикмахера",
		INSTRUMENTAL = "набором начинающего парикмахера",
		PREPOSITIONAL = "наборе начинающего парикмахера",
	)

/obj/item/storage/box/barber/populate_contents()
	new /obj/item/scissors/barber(src)
	new /obj/item/hair_dye_bottle(src)
	new /obj/item/reagent_containers/cup/bottle/reagent/hairgrownium(src)
	new /obj/item/reagent_containers/cup/bottle/reagent/hair_dye(src)
	new /obj/item/reagent_containers/cup/bottle/reagent(src)
	new /obj/item/reagent_containers/dropper(src)
	new /obj/item/clothing/mask/fakemoustache(src) //totally necessary for successful barbering -Fox

/obj/item/storage/box/lip_stick
	name = "Lipstick Kit"
	desc = "Целая палитра оттенков для губ."
	gender = MALE

/obj/item/storage/box/lip_stick/get_ru_names()
	return alist(
		NOMINATIVE = "набор губной помады",
		GENITIVE = "набора губной помады",
		DATIVE = "набору губной помады",
		ACCUSATIVE = "набор губной помады",
		INSTRUMENTAL = "набором губной помады",
		PREPOSITIONAL = "наборе губной помады",
	)

/obj/item/storage/box/lip_stick/populate_contents()
	new /obj/item/lipstick(src)
	new /obj/item/lipstick/purple(src)
	new /obj/item/lipstick/jade(src)
	new /obj/item/lipstick/black(src)
	new /obj/item/lipstick/green(src)
	new /obj/item/lipstick/blue(src)
	new /obj/item/lipstick/white(src)

#define NODESIGN "None"
#define NANOTRASEN "NanotrasenStandard"
#define SYNDI "SyndiSnacks"
#define HEART "Heart"
#define SMILE "SmileyFace"

/obj/item/storage/box/papersack
	name = "paper sack"
	gender = MALE
	desc = "Пакет, сложенный из бумаги. Идеально подходит, чтобы надеть на голову недруга."
	icon = 'icons/obj/storage.dmi'
	icon_state = "paperbag_None"
	item_state = "paperbag_None"
	foldable = null
	var/design = NODESIGN
	var/apply_paper_bag_delay = BAG_PUTTING_DELAY

/obj/item/storage/box/papersack/get_ru_names()
	return alist(
		NOMINATIVE = "бумажный пакет",
		GENITIVE = "бумажного пакета",
		DATIVE = "бумажному пакету",
		ACCUSATIVE = "бумажный пакет",
		INSTRUMENTAL = "бумажным пакетом",
		PREPOSITIONAL = "бумажном пакете",
	)

/obj/item/storage/box/papersack/update_desc(updates = ALL)
	. = ..()
	switch(design)
		if(NODESIGN)
			desc = "Пакет, сложенный из бумаги. Идеально подходит, чтобы надеть на голову недруга."
		if(NANOTRASEN)
			desc = "Стандартный пакет НТ для завтраков для самых верных работников"
		if(SYNDI)
			desc = "Дизайн этого бумажного пакета — секретнейшая разработка Синдиката"
		if(HEART)
			desc = "Бумажный пакет с нарисованным сердечком. Как мило!"
		if(SMILE)
			desc = "Бумажный пакет с улыбкой. Чутка жуткий."

/obj/item/storage/box/papersack/update_icon_state()
	item_state = "paperbag_[design]"
	icon_state = length(contents) ? "[item_state]_closed" : "[item_state]"

/obj/item/storage/box/papersack/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		add_fingerprint(user)
		//if a pen is used on the sack, dialogue to change its design appears
		if(length(contents))
			to_chat(user, span_warning("Сначала опустошите [declent_ru(ACCUSATIVE)]!"))
			return ATTACK_CHAIN_PROCEED
		var/static/list/designs = list("Без рисунка" = NODESIGN, "Логотип НТ" = NANOTRASEN, "Синдикат" = SYNDI, "Сердце" = HEART, "Улыбка" = SMILE)
		var/switchDesign = tgui_input_list(user, "Выберите рисунок:", "Рисунок на пакете", designs)
		if(!switchDesign || !Adjacent(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
			return ATTACK_CHAIN_BLOCKED_ALL
		if(design == designs[switchDesign])
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы меняете рисунок на [declent_ru(PREPOSITIONAL)] с помощью ручки."))
		design = designs[switchDesign]
		update_appearance(UPDATE_DESC|UPDATE_ICON_STATE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(I.sharp)
		add_fingerprint(user)
		if(length(contents))
			to_chat(user, span_warning("Сначала опустошите [declent_ru(ACCUSATIVE)]!"))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/clothing/head/papersack/papersack
		if(design == SMILE)
			papersack = new /obj/item/clothing/head/papersack/smiley(drop_location())
		else
			papersack = new /obj/item/clothing/head/papersack(drop_location())
		papersack.add_fingerprint(user)
		to_chat(user, span_notice("Вы прорезаете отверстия для глаз и меняете рисунок на [declent_ru(PREPOSITIONAL)]."))
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src)
		user.put_in_hands(papersack, ignore_anim = FALSE)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/storage/box/papersack/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED

	if(!ishuman(target))
		return .

	if(length(contents))
		to_chat(user, span_notice("Пакет должен быть пуст!"))
		return .

	user.visible_message(
		span_warning("[user] надевает [src.declent_ru(ACCUSATIVE)] на голову [target]!"),
		span_notice("Вы надеваете [target == user ? "[src.declent_ru(ACCUSATIVE)] на свою голову" : "[src.declent_ru(ACCUSATIVE)] на голову [target]"]!"),
		span_italics("Вы слышите шелест плотной бумаги."),
	)

	if(!do_after(user, apply_paper_bag_delay, target))
		return .

	if(!user || !target || QDELETED(src))
		return .

	if(target.head)
		var/obj/item/head_item_to_drop = target.head
		target.drop_item_ground(head_item_to_drop)
		if(!target.drop_item_ground(target.head))
			to_chat(user, span_notice("На [target == user ? "вашу голову" : "голову [target]"] нельзя надеть пакет!"))
			return .

	. |= ATTACK_CHAIN_SUCCESS
	user.visible_message(
		span_warning("[user] надел [src.declent_ru(ACCUSATIVE)] на голову [target]!"),
		span_notice("Вы надели [target == user ? "[src.declent_ru(ACCUSATIVE)] себе на голову" : "[src.declent_ru(ACCUSATIVE)] на голову [target]"]!"),
	)

	var/obj/item/clothing/head/paper_bag/on_head = new /obj/item/clothing/head/paper_bag
	on_head.add_fingerprint(user)
	target.equip_to_slot_if_possible(on_head, ITEM_SLOT_HEAD, qdel_on_fail = TRUE)
	playsound(loc, 'sound/items/handling/pickup/paper_pickup.ogg', 50, TRUE, -5)
	qdel(src)

/obj/item/storage/box/clown
	name = "clown box"
	desc = "Пёстрая картонная коробка для клоуна."
	icon_state = "box_clown"
	item_state = "clown"

/obj/item/storage/box/clown/get_ru_names()
	return alist(
		NOMINATIVE = "коробка клоуна",
		GENITIVE = "коробки клоуна",
		DATIVE = "коробке клоуна",
		ACCUSATIVE = "коробку клоуна",
		INSTRUMENTAL = "коробкой клоуна",
		PREPOSITIONAL = "коробке клоуна",
	)

/obj/item/storage/box/emptysandbags
	name = "box of empty sandbags"

/obj/item/storage/box/emptysandbags/get_ru_names()
	return alist(
		NOMINATIVE = "коробка пустых мешков для песка",
		GENITIVE = "коробки пустых мешков для песка",
		DATIVE = "коробке пустых мешков для песка",
		ACCUSATIVE = "коробку пустых мешков для песка",
		INSTRUMENTAL = "коробкой пустых мешков для песка",
		PREPOSITIONAL = "коробке пустых мешков для песка",
	)

/obj/item/storage/box/emptysandbags/populate_contents()
	for(var/i in 1 to 7)
		new /obj/item/emptysandbag(src)

/obj/item/storage/box/rndboards
	name = "the Liberator's legacy"
	desc = "Внутри подарок для достойных големов."
	gender = NEUTER

/obj/item/storage/box/rndboards/get_ru_names()
	return alist(
		NOMINATIVE = "наследие Освободителя",
		GENITIVE = "наследия Освободителя",
		DATIVE = "наследию Освободителя",
		ACCUSATIVE = "наследие Освободителя",
		INSTRUMENTAL = "наследием Освободителя",
		PREPOSITIONAL = "наследии Освободителя",
	)

/obj/item/storage/box/rndboards/populate_contents()
	new /obj/item/circuitboard/protolathe(src)
	new /obj/item/circuitboard/destructive_analyzer(src)
	new /obj/item/circuitboard/circuit_imprinter(src)
	new /obj/item/circuitboard/rdconsole/public(src)

/obj/item/storage/box/stockparts/basic //for ruins where it's a bad idea to give access to an autolathe/protolathe, but still want to make stock parts accessible
	name = "box of stock parts"
	desc = "Набор базовых компонентов для станционного оборудования."

/obj/item/storage/box/stockparts/basic/get_ru_names()
	return alist(
		NOMINATIVE = "коробка базовых компонентов",
		GENITIVE = "коробки базовых компонентов",
		DATIVE = "коробке базовых компонентов",
		ACCUSATIVE = "коробку базовых компонентов",
		INSTRUMENTAL = "коробкой базовых компонентов",
		PREPOSITIONAL = "коробке базовых компонентов",
	)

/obj/item/storage/box/stockparts/basic/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/stock_parts/capacitor(src)
		new /obj/item/stock_parts/scanning_module(src)
		new /obj/item/stock_parts/manipulator(src)
		new /obj/item/stock_parts/micro_laser(src)
		new /obj/item/stock_parts/matter_bin(src)

/obj/item/storage/box/stockparts/deluxe
	name = "box of deluxe stock parts"
	desc = "Набор улучшенных компонентов для станционного оборудования."
	icon_state = "t4_parts"
	item_state = "tier4"

/obj/item/storage/box/stockparts/deluxe/get_ru_names()
	return alist(
		NOMINATIVE = "коробка улучшенных компонентов",
		GENITIVE = "коробки улучшенных компонентов",
		DATIVE = "коробке улучшенных компонентов",
		ACCUSATIVE = "коробку улучшенных компонентов",
		INSTRUMENTAL = "коробкой улучшенных компонентов",
		PREPOSITIONAL = "коробке улучшенных компонентов",
	)

/obj/item/storage/box/stockparts/deluxe/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/stock_parts/capacitor/quadratic(src)
		new /obj/item/stock_parts/scanning_module/triphasic(src)
		new /obj/item/stock_parts/manipulator/femto(src)
		new /obj/item/stock_parts/micro_laser/quadultra(src)
		new /obj/item/stock_parts/matter_bin/bluespace(src)

/obj/item/storage/box/stockparts/experimental_parts
	name = "box of experimental stock parts"
	desc = "Внутри странные детали. Кажется, среди них есть блюспейс-материя и что-то красное."
	icon_state = "t5_parts"
	item_state = "tier5"

/obj/item/storage/box/stockparts/experimental_parts/get_ru_names()
	return alist(
		NOMINATIVE = "коробка экспериментальных компонентов",
		GENITIVE = "коробки экспериментальных компонентов",
		DATIVE = "коробке экспериментальных компонентов",
		ACCUSATIVE = "коробку экспериментальных компонентов",
		INSTRUMENTAL = "коробкой экспериментальных компонентов",
		PREPOSITIONAL = "коробке экспериментальных компонентов",
	)

/obj/item/storage/box/stockparts/experimental_parts/populate_contents()
	new /obj/item/stock_parts/capacitor/purple(src)
	new /obj/item/stock_parts/scanning_module/purple(src)
	new /obj/item/stock_parts/manipulator/purple(src)
	new /obj/item/stock_parts/micro_laser/purple(src)
	new /obj/item/stock_parts/matter_bin/purple(src)

/obj/item/storage/box/flare
	name = "Flare box"
	desc = "Для экстренных случаев."

/obj/item/storage/box/flare/get_ru_names()
	return alist(
		NOMINATIVE = "коробка сигнальных факелов",
		GENITIVE = "коробки сигнальных факелов",
		DATIVE = "коробке сигнальных факелов",
		ACCUSATIVE = "коробку сигнальных факелов",
		INSTRUMENTAL = "коробкой сигнальных факелов",
		PREPOSITIONAL = "коробке сигнальных факелов",
	)

/obj/item/storage/box/flare/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/flashlight/flare(src)

/obj/item/storage/box/bola
	name = "Energy bola box"
	desc = "Бола для самых быстрых из быстрых"
	icon_state = "box_security"
	item_state = "sec"

/obj/item/storage/box/bola/get_ru_names()
	return alist(
		NOMINATIVE = "коробка энергетических боласов",
		GENITIVE = "коробки энергетических боласов",
		DATIVE = "коробке энергетических боласов",
		ACCUSATIVE = "коробку энергетических боласов",
		INSTRUMENTAL = "коробкой энергетических боласов",
		PREPOSITIONAL = "коробке энергетических боласов",
	)

/obj/item/storage/box/bola/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/restraints/legcuffs/bola/energy(src)

/obj/item/storage/box/hug
	name = "box of hugs"
	desc = "Особая коробка для чувствительных натур."
	icon_state = "hugbox"
	item_state = "hugbox"
	foldable = null

/obj/item/storage/box/hug/get_ru_names()
	return alist(
		NOMINATIVE = "коробка объятий",
		GENITIVE = "коробки объятий",
		DATIVE = "коробке объятий",
		ACCUSATIVE = "коробку объятий",
		INSTRUMENTAL = "коробкой объятий",
		PREPOSITIONAL = "коробке объятий",
	)

/obj/item/storage/box/hug/suicide_act(mob/user)
	user.visible_message(span_suicide("[DECLENT_RU_CAP(user, NOMINATIVE)] сжима[PLUR_ET_YUT(user)] коробку объятий у себя на шее! Вот уж не самые дружеские объятия..."))
	return (BRUTELOSS)

/obj/item/storage/box/hug/attack_self(mob/user)
	..()
	user.changeNext_move(CLICK_CD_MELEE)
	playsound(loc, SFX_RUSTLE, 50, TRUE, -5)
	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] обнима[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."),span_notice("Вы обнимаете [declent_ru(ACCUSATIVE)]."))

/obj/item/storage/box/wizard
	name = "magical box"
	desc = "Самая обыкновенная волшебная коробка."
	icon_state = "box_wiz"
	item_state = "wizard"

/obj/item/storage/box/wizard/get_ru_names()
	return alist(
		NOMINATIVE = "волшебная коробка",
		GENITIVE = "волшебной коробки",
		DATIVE = "волшебной коробке",
		ACCUSATIVE = "волшебную коробку",
		INSTRUMENTAL = "волшебной коробкой",
		PREPOSITIONAL = "волшебной коробке",
	)

/obj/item/storage/box/wizard/hardsuit
	name = "Battlemage Armour Bundle"
	desc = "В коробку упакованы доспехи боевого мага."
	gender = MALE

/obj/item/storage/box/wizard/hardsuit/get_ru_names()
	return alist(
		NOMINATIVE = "комплект доспехов боевого мага",
		GENITIVE = "комплекта доспехов боевого мага",
		DATIVE = "комплекту доспехов боевого мага",
		ACCUSATIVE = "комплект доспехов боевого мага",
		INSTRUMENTAL = "комплектом доспехов боевого мага",
		PREPOSITIONAL = "комплекте доспехов боевого мага",
	)

/obj/item/storage/box/wizard/hardsuit/populate_contents()
	new /obj/item/clothing/suit/space/hardsuit/wizard/shielded(src)
	new /obj/item/clothing/shoes/magboots/wizard(src)

/obj/item/storage/box/wizard/recharge
	name = "Armour Recharge Bundle"
	desc = "Внутри лежат запасные заряды для доспехов боевого мага."
	gender = MALE

/obj/item/storage/box/wizard/recharge/get_ru_names()
	return alist(
		NOMINATIVE = "комплект зарядов для доспехов",
		GENITIVE = "комплекта зарядов для доспехов",
		DATIVE = "комплекту зарядов для доспехов",
		ACCUSATIVE = "комплект зарядов для доспехов",
		INSTRUMENTAL = "комплектом зарядов для доспехов",
		PREPOSITIONAL = "комплекте зарядов для доспехов",
	)

/obj/item/storage/box/wizard/recharge/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/wizard_armour_charge(src)

/obj/item/storage/box/wizard/kit_spell_book
	name = "набор волшебных книг"
	desc = "Набор волшебных книг, купленных в волшебной книге, для волшебников, чтобы делать волшебство! ЗВУЧИТ ПРОСТО ВОЛШЕБНО!"
	gender = MALE

/obj/item/storage/box/wizard/kit_spell_book/get_ru_names()
	return alist(
		NOMINATIVE = "набор волшебных книг",
		GENITIVE = "набора волшебных книг",
		DATIVE = "набору волшебных книг",
		ACCUSATIVE = "набор волшебных книг",
		INSTRUMENTAL = "набором волшебных книг",
		PREPOSITIONAL = "наборе волшебных книг",
	)

/obj/item/storage/box/wizard/kit_spell_book/populate_contents()
	for(var/i in 1 to 4)
		new /obj/item/spellbook/oneuse/random(src)

/obj/item/storage/box/hardsuit
	icon_state = "box_ert"
	item_state = "ert"
	storage_slots = 3

/obj/item/storage/box/hardsuit/engineering/response_team
	name = "Boxed engineer response team hardsuit kit"

/obj/item/storage/box/hardsuit/engineering/response_team/get_ru_names()
	return alist(
		NOMINATIVE = "комплект скафандра инженера ОБР",
		GENITIVE = "комплекта скафандра инженера ОБР",
		DATIVE = "комплекту скафандра инженера ОБР",
		ACCUSATIVE = "комплект скафандра инженера ОБР",
		INSTRUMENTAL = "комплектом скафандра инженера ОБР",
		PREPOSITIONAL = "комплекте скафандра инженера ОБР",
	)

/obj/item/storage/box/hardsuit/engineering/response_team/populate_contents()
	new /obj/item/clothing/mask/breath (src)
	new /obj/item/clothing/suit/space/hardsuit/ert/engineer (src)
	new /obj/item/tank/internals/emergency_oxygen (src)

/obj/item/storage/box/hardsuit/engineering
	name = "Boxed engineering hardsuit kit"
	gender = MALE

/obj/item/storage/box/hardsuit/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "комплект инженерного скафандра",
		GENITIVE = "комплекта инженерного скафандра",
		DATIVE = "комплекту инженерного скафандра",
		ACCUSATIVE = "комплект инженерного скафандра",
		INSTRUMENTAL = "комплектом инженерного скафандра",
		PREPOSITIONAL = "комплекте инженерного скафандра",
	)

/obj/item/storage/box/hardsuit/engineering/populate_contents()
	new /obj/item/clothing/mask/breath (src)
	new /obj/item/clothing/suit/space/hardsuit/engine (src)
	new /obj/item/tank/internals/emergency_oxygen (src)

/obj/item/storage/box/hardsuit/medical/responseteam
	name = "Boxed medical response team hardsuit kit"

/obj/item/storage/box/hardsuit/medical/responseteam/get_ru_names()
	return alist(
		NOMINATIVE = "комплект скафандра медика ОБР",
		GENITIVE = "комплекта скафандра медика ОБР",
		DATIVE = "комплекту скафандра медика ОБР",
		ACCUSATIVE = "комплект скафандра медика ОБР",
		INSTRUMENTAL = "комплектом скафандра медика ОБР",
		PREPOSITIONAL = "комплекте скафандра медика ОБР",
	)

/obj/item/storage/box/hardsuit/medical/populate_contents()
	new /obj/item/clothing/mask/breath (src)
	new /obj/item/clothing/suit/space/hardsuit/ert/medical (src)
	new /obj/item/tank/internals/emergency_oxygen (src)

/obj/item/storage/box/hardsuit/medical
	name = "Boxed medical hardsuit kit"
	gender = MALE

/obj/item/storage/box/hardsuit/medical/get_ru_names()
	return alist(
		NOMINATIVE = "комплект медицинского скафандра",
		GENITIVE = "комплекта медицинского скафандра",
		DATIVE = "комплекту медицинского скафандра",
		ACCUSATIVE = "комплект медицинского скафандра",
		INSTRUMENTAL = "комплектом медицинского скафандра",
		PREPOSITIONAL = "комплекте медицинского скафандра",
	)

/obj/item/storage/box/medical/populate_contents()
	new /obj/item/clothing/mask/breath (src)
	new /obj/item/clothing/suit/space/hardsuit/medical (src)
	new /obj/item/tank/internals/emergency_oxygen (src)

/obj/item/storage/box/hardsuit/janitor/response_team
	name = "Boxed janitor response team hardsuit kit"
	gender = MALE

/obj/item/storage/box/hardsuit/janitor/response_team/get_ru_names()
	return alist(
		NOMINATIVE = "комплект скафандра уборщика ОБР",
		GENITIVE = "комплекта скафандра уборщика ОБР",
		DATIVE = "комплекту скафандра уборщика ОБР",
		ACCUSATIVE = "комплект скафандра уборщика ОБР",
		INSTRUMENTAL = "комплектом скафандра уборщика ОБР",
		PREPOSITIONAL = "комплекте скафандра уборщика ОБР",
	)

/obj/item/storage/box/hardsuit/janitor/response_team/populate_contents()
	new /obj/item/clothing/mask/breath (src)
	new /obj/item/clothing/suit/space/hardsuit/ert/janitor (src)
	new /obj/item/tank/internals/emergency_oxygen (src)

/obj/item/storage/box/candythief
	name = "набор радужных конфет"
	desc = "Набор для самых маленьких и не уверенных в себе работников, обожающих простые пути, смешивая всевозможные в один. Поставляется с сосательной конфетой. Удобный набор если нужно где-то засесть и не выходить. Производитель не отвечает за возникающие акне и галлюцинации от вашего времяпровождения."
	gender = MALE
	icon_state = "box_clown"
	item_state = "clown"

/obj/item/storage/box/candythief/get_ru_names()
	return alist(
		NOMINATIVE = "набор радужных конфет",
		GENITIVE = "набора радужных конфет",
		DATIVE = "набору радужных конфет",
		ACCUSATIVE = "набор радужных конфет",
		INSTRUMENTAL = "набором радужных конфет",
		PREPOSITIONAL = "наборе радужных конфет",
	)

/obj/item/storage/box/candythief/populate_contents()
	for(var/i in 0 to 5)
		new /obj/item/reagent_containers/food/snacks/candy/gummybear/wtf(src)
		new /obj/item/reagent_containers/food/snacks/candy/gummyworm/wtf(src)
		new /obj/item/reagent_containers/food/snacks/candy/jellybean/wtf(src)
	new /obj/item/reagent_containers/food/snacks/candy/sucker(src)

/obj/item/storage/box/sec
	name = "officer starter kit"
	desc = "Коробка, что вмещает в себе все нужное дабы стать офицером! Мелким шрифтом вы можете разобрать: Не включает действительно все."
	gender = MALE
	icon_state = "box_security"
	item_state = "sec"

/obj/item/storage/box/sec/get_ru_names()
	return alist(
		NOMINATIVE = "стартовый набор офицера СБ",
		GENITIVE = "стартового набора офицера СБ",
		DATIVE = "стартовому набору офицера СБ",
		ACCUSATIVE = "стартовый набор офицера СБ",
		INSTRUMENTAL = "стартовым набором офицера СБ",
		PREPOSITIONAL = "стартовом наборе офицера СБ",
	)

/obj/item/storage/box/sec/populate_contents()
	new /obj/item/clothing/head/helmet(src)
	new /obj/item/clothing/under/rank/security(src)
	new /obj/item/clothing/shoes/jackboots(src)
	new /obj/item/clothing/gloves/combat(src)
	new /obj/item/storage/backpack/security(src)
	new /obj/item/clothing/suit/armor/vest/security(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/security_voucher(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/flash(src)
	new /obj/item/implanter/fake_mindshield(src)

/obj/item/storage/box/dominator_kit
	name = "Набор энергитического пистолета \"Доминатор\""
	gender = MALE
	icon_state = "box_dominator"
	item_state = "sec"

/obj/item/storage/box/dominator_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор энергетического пистолета \"Доминатор\"",
		GENITIVE = "набора энергетического пистолета \"Доминатор\"",
		DATIVE = "набору энергетического пистолета \"Доминатор\"",
		ACCUSATIVE = "набор энергетического пистолета \"Доминатор\"",
		INSTRUMENTAL = "набором энергетического пистолета \"Доминатор\"",
		PREPOSITIONAL = "наборе энергетического пистолета \"Доминатор\"",
	)

/obj/item/storage/box/dominator_kit/populate_contents()
	new /obj/item/gun/energy/dominator/sibyl(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/item/storage/box/enforcer_kit
	name = "Набор пистолета \"Блюститель\""
	gender = MALE
	icon_state = "box_enforcer"
	item_state = "sec"

/obj/item/storage/box/enforcer_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор пистолета \"Блюститель\"",
		GENITIVE = "набора пистолета \"Блюститель\"",
		DATIVE = "набору пистолета \"Блюститель\"",
		ACCUSATIVE = "набор пистолета \"Блюститель\"",
		INSTRUMENTAL = "набором пистолета \"Блюститель\"",
		PREPOSITIONAL = "наборе пистолета \"Блюститель\"",
	)

/obj/item/storage/box/enforcer_kit/populate_contents()
	new /obj/item/gun/projectile/automatic/pistol/enforcer(src)
	new /obj/item/ammo_box/magazine/enforcer(src)
	new /obj/item/ammo_box/magazine/enforcer(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/item/storage/box/specter_kit
	name = "Набор энергитического пистолета \"Спектр\""
	gender = MALE
	desc = "Коробка, содержащая пистолет \"Спектр\", кобуру и 2 аккумулятора."
	icon_state = "box_specter"
	item_state = "sec"

/obj/item/storage/box/specter_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор Спектр",
		GENITIVE = "набора Спектр",
		DATIVE = "набору Спектр",
		ACCUSATIVE = "набор Спектр",
		INSTRUMENTAL = "набором Спектр",
		PREPOSITIONAL = "наборе Спектр",
	)

/obj/item/storage/box/specter_kit/populate_contents()
	new /obj/item/gun/energy/specter/sibyl(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/weapon_cell/specter(src)
	new /obj/item/weapon_cell/specter(src)

/obj/item/storage/box/taurus_kit
	name = "Набор револьвера \"Таурус\""
	gender = MALE
	desc = "Коробка с изображением револьвера \"Таурус\", двух патронных обойм и надписью \"Нелетальное оружие\"."
	icon_state = "box_colt"
	item_state = "sec"

/obj/item/storage/box/taurus_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор \"Таурус\"",
		GENITIVE = "набора \"Таурус\"",
		DATIVE = "набору \"Таурус\"",
		ACCUSATIVE = "набор \"Таурус\"",
		INSTRUMENTAL = "набором \"Таурус\"",
		PREPOSITIONAL = "наборе \"Таурус\"",
	)

/obj/item/storage/box/taurus_kit/populate_contents()
	new /obj/item/gun/projectile/revolver/taurus(src)
	new /obj/item/clothing/accessory/holster(src)
	new /obj/item/ammo_box/speedloader/rubber45colt(src)
	new /obj/item/ammo_box/speedloader/rubber45colt(src)

/obj/item/storage/box/revolver_kit
	name = "Набор револьвера \".38 Mars Special\""
	gender = MALE
	icon_state = "box_revolver"
	item_state = "sec"

/obj/item/storage/box/revolver_kit/get_ru_names()
	return alist(
		NOMINATIVE = "набор револьвера \".38 Mars Special\"",
		GENITIVE = "набора револьвера \".38 Mars Special\"",
		DATIVE = "набору револьвера \".38 Mars Special\"",
		ACCUSATIVE = "набор револьвера \".38 Mars Special\"",
		INSTRUMENTAL = "набором револьвера \".38 Mars Special\"",
		PREPOSITIONAL = "наборе револьвера \".38 Mars Special\"",
	)

/obj/item/storage/box/revolver_kit/populate_contents()
	new /obj/item/ammo_box/speedloader/c38(src)
	new /obj/item/ammo_box/speedloader/c38(src)
	new /obj/item/gun/projectile/revolver/detective(src)
	new /obj/item/clothing/accessory/holster/armpit(src)

/obj/item/storage/box/hardmode_box
	name = "box of HRD-MDE project box"
	desc = "Всё необходимое, чтобы погибнуть в погоне за медалью."
	gender = MALE

/obj/item/storage/box/hardmode_box/get_ru_names()
	return alist(
		NOMINATIVE = "набор проекта HRD-MDE",
		GENITIVE = "набора проекта HRD-MDE",
		DATIVE = "набору проекта HRD-MDE",
		ACCUSATIVE = "набор проекта HRD-MDE",
		INSTRUMENTAL = "набором проекта HRD-MDE",
		PREPOSITIONAL = "наборе проекта HRD-MDE",
	)

/obj/item/storage/box/hardmode_box/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/grenade/megafauna_hardmode(src)
	new /obj/item/storage/lockbox/medal/hardmode_box(src)
	new /obj/item/paper/hardmode(src)

/obj/item/storage/box/random_syndi
	icon_state = "box_of_doom"
	item_state = "syndie"
	var/static/list/allowed_uplink_items

/obj/item/storage/box/random_syndi/populate_contents()
	if(!allowed_uplink_items)
		allowed_uplink_items = list()
		for(var/datum/uplink_item/uplink_item as anything in GLOB.uplink_items)
			if(istype(uplink_item, /datum/uplink_item/racial) || uplink_item.hijack_only || uplink_item.cost > 20)
				continue
			allowed_uplink_items += uplink_item.item

	if(!length(allowed_uplink_items))
		return

	for(var/item_path in pick_multiple_unique(allowed_uplink_items, 3))
		new item_path(src)

/obj/item/storage/box/crayfish_bucket
	name = "Mr. Chang's Spicy Lobsters"
	desc = "Раки вместо омаров! Невероятная скидка! Отличные отзывы!"
	gender = NEUTER
	icon = 'icons/obj/food/food.dmi'
	icon_state = "crayfish_bucket"
	item_state = "chinese2"
	storage_slots = 3
	display_contents_with_number = TRUE
	can_hold = list(
		/obj/item/reagent_containers/food/snacks/crayfish_cooked/mr_chang,
		/obj/item/reagent_containers/food/snacks/crayfish_cooked_small/mr_chang,
		/obj/item/reagent_containers/cup/soda_cans/beer,
	)

/obj/item/storage/box/crayfish_bucket/get_ru_names()
	return alist(
		NOMINATIVE = "ведёрко острых омаров мистера Чанга",
		GENITIVE = "ведёрка острых омаров мистера Чанга",
		DATIVE = "ведёрку острых омаров мистера Чанга",
		ACCUSATIVE = "ведёрко острых омаров мистера Чанга",
		INSTRUMENTAL = "ведёрком острых омаров мистера Чанга",
		PREPOSITIONAL = "ведёрке острых омаров мистера Чанга",
	)

/obj/item/storage/box/crayfish_bucket/populate_contents()
	var/big_ones = rand(2, 4)
	var/small_ones = 5 - big_ones
	for(var/i in 1 to big_ones)
		new /obj/item/reagent_containers/food/snacks/crayfish_cooked/mr_chang(src)
	for(var/i in 1 to small_ones)
		new /obj/item/reagent_containers/food/snacks/crayfish_cooked_small/mr_chang(src)
	new /obj/item/reagent_containers/cup/soda_cans/beer(src)

/obj/item/storage/box/mr_cheng
	name = "Mr. Cheng ad agent kit"
	desc = "Всё необходимое представителю мистера Ченга."
	gender = MALE
	icon_state = "box_chang"
	item_state = "chang"

/obj/item/storage/box/mr_cheng/get_ru_names()
	return alist(
		NOMINATIVE = "набор рекламного агента мистера Ченга",
		GENITIVE = "набора рекламного агента мистера Ченга",
		DATIVE = "набору рекламного агента мистера Ченга",
		ACCUSATIVE = "набор рекламного агента мистера Ченга",
		INSTRUMENTAL = "набором рекламного агента мистера Ченга",
		PREPOSITIONAL = "наборе рекламного агента мистера Ченга",
	)

/obj/item/storage/box/mr_cheng/populate_contents()
	new /obj/item/clothing/suit/mr_chang_coat(src)
	new /obj/item/clothing/shoes/mr_chang_sandals(src)
	new /obj/item/clothing/head/mr_chang_band(src)

/obj/item/storage/box/bombsecurity
	name = "Security Bombsuit"
	desc = "В коробке упакован взрывозащитный костюм."
	gender = MALE

/obj/item/storage/box/bombsecurity/get_ru_names()
	return alist(
		NOMINATIVE = "комплект сапёра СБ",
		GENITIVE = "комплекта сапёра СБ",
		DATIVE = "комплекту сапёра СБ",
		ACCUSATIVE = "комплект сапёра СБ",
		INSTRUMENTAL = "комплектом сапёра СБ",
		PREPOSITIONAL = "комплекте сапёра СБ",
	)

/obj/item/storage/box/bombsecurity/populate_contents()
	new /obj/item/clothing/suit/bomb_suit/security(src)
	new /obj/item/clothing/under/rank/security(src)
	new /obj/item/clothing/shoes/color/brown(src)
	new /obj/item/clothing/head/bomb_hood/security(src)

/*
 *  Plant DNA Disks Box
 */
/obj/item/storage/box/disks_plantgene
	name = "plant data disks box"
	desc = "Внутри лежат дискеты для записи генов растений."
	icon_state = "box_disc"

/obj/item/storage/box/disks_plantgene/get_ru_names()
	return alist(
		NOMINATIVE = "коробка дискет с генами растений",
		GENITIVE = "коробки дискет с генами растений",
		DATIVE = "коробке дискет с генами растений",
		ACCUSATIVE = "коробку дискет с генами растений",
		INSTRUMENTAL = "коробкой дискет с генами растений",
		PREPOSITIONAL = "коробке дискет с генами растений",
	)

/obj/item/storage/box/disks_plantgene/Initialize(mapload)
	. = ..()
	for(var/i in 1 to 7)
		new /obj/item/disk/plantgene(src)

/*
 *  Tech Disks Box
 */
/obj/item/storage/box/disks_tech
	name = "tech data disks box"
	desc = "Внутри лежат дискеты для записи исследованных технологий."
	icon_state = "box_disc"

/obj/item/storage/box/disks_tech/get_ru_names()
	return alist(
		NOMINATIVE = "коробка дискет технологий",
		GENITIVE = "коробки дискет технологий",
		DATIVE = "коробке дискет технологий",
		ACCUSATIVE = "коробку дискет технологий",
		INSTRUMENTAL = "коробкой дискет технологий",
		PREPOSITIONAL = "коробке дискет технологий",
	)

/obj/item/storage/box/disks_tech/populate_contents()
	..()
	for(var/i in 1 to 11)
		new /obj/item/disk/tech_disk(src)
/*
 * Unica kit box
 */
/obj/item/storage/box/unica_kit
	icon_state = "box_hos"

/obj/item/storage/box/unica_kit/populate_contents()
	new /obj/item/gun/projectile/revolver/mateba(src)
	new /obj/item/ammo_box/speedloader/a357(src)
	new /obj/item/ammo_box/speedloader/a357(src)
	new /obj/item/clothing/accessory/holster(src)

/obj/item/storage/box/pen_case
	name = "box of pens"
	gender = MALE
	icon_state = "pen_case"
	item_state = "pen_case"
	custom_price = PAYCHECK_MIN * 2

	/**
	 * Weighted list of possible loot items.
	 * random_pen = ((probability in list * weight) / 100)
	 */
	var/static/list/random_pen = list(
		/obj/item/pen = 50,
		/obj/item/pen/blue = 10,
		/obj/item/pen/red = 10,
		/obj/item/pen/gray = 10,
		/obj/item/pen/invisible = 5,
		/obj/item/pen/fountain = 5,
		/obj/item/pen/multi = 3,
		/obj/item/pen/survival = 3,
	)

/obj/item/storage/box/pen_case/get_ru_names()
	return alist(
		NOMINATIVE = "набор ручек",
		GENITIVE = "набора ручек",
		DATIVE = "набору ручек",
		ACCUSATIVE = "набор ручек",
		INSTRUMENTAL = "набором ручек",
		PREPOSITIONAL = "наборе ручек",
	)

/obj/item/storage/box/pen_case/populate_contents()
	for(var/i in 1 to 7)
		var/rand_pen = pickweight(random_pen)
		new rand_pen(src)


#undef BAG_PUTTING_DELAY
#undef NODESIGN
#undef NANOTRASEN
#undef SYNDI
#undef HEART
#undef SMILE
