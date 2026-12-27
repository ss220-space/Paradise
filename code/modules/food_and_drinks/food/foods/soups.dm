
//////////////////////
//		Soups		//
//////////////////////
// Base object for soups, should never appear ingame.
/obj/item/reagent_containers/food/snacks/soup
	name = "impossible soup"
	gender = MALE
	desc = "Этот суп столь хорош, что его не должно существовать."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "beans" // If you don't have a sprite, you get beans.
	consume_sound = 'sound/items/drink.ogg'
	trash = /obj/item/trash/snack_bowl
	bitesize = 5
	abstract_type = /obj/item/reagent_containers/food/snacks/soup

/obj/item/reagent_containers/food/snacks/soup/get_ru_names()
	return alist(
		NOMINATIVE = "невозможный суп",
		GENITIVE = "невозможного супа",
		DATIVE = "невозможному супу",
		ACCUSATIVE = "невозможный суп",
		INSTRUMENTAL = "невозможным супом",
		PREPOSITIONAL = "невозможном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/meatballsoup
	name = "meatball soup"
	desc = "Щедрая порция мясных шариков в бульоне."
	icon_state = "meatballsoup"
	filling_color = "#785210"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("фрикадельки" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/soup/meatballsoup/get_ru_names()
	return alist(
		NOMINATIVE = "суп с фрикадельками",
		GENITIVE = "супа с фрикадельками",
		DATIVE = "супу с фрикадельками",
		ACCUSATIVE = "суп с фрикадельками",
		INSTRUMENTAL = "супом с фрикадельками",
		PREPOSITIONAL = "супе с фрикадельками",
	)

/obj/item/reagent_containers/food/snacks/soup/slimesoup
	name = "slime soup"
	desc = "Если под рукой нет воды, сгодятся и слёзы."
	icon_state = "slimesoup"
	filling_color = "#C4DBA0"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/slimejelly = 5, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("слизи" = 1)
	foodtype = TOXIC

/obj/item/reagent_containers/food/snacks/soup/slimesoup/get_ru_names()
	return alist(
		NOMINATIVE = "суп из слизи",
		GENITIVE = "супа из слизи",
		DATIVE = "супу из слизи",
		ACCUSATIVE = "суп из слизи",
		INSTRUMENTAL = "супом из слизи",
		PREPOSITIONAL = "супе из слизи",
	)

/obj/item/reagent_containers/food/snacks/soup/bloodsoup
	name = "tomato soup"
	desc = "Почему-то пахнет медью."
	icon_state = "tomatosoup"
	filling_color = "#FF0000"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/blood = 10, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("железа" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/soup/bloodsoup/get_ru_names()
	return alist(
		NOMINATIVE = "томатный суп",
		GENITIVE = "томатного супа",
		DATIVE = "томатному супу",
		ACCUSATIVE = "томатный суп",
		INSTRUMENTAL = "томатным супом",
		PREPOSITIONAL = "томатном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/clownstears
	name = "clown's tears"
	gender = PLURAL
	desc = "В этот раз совсем не смешно."
	icon_state = "clownstears"
	filling_color = "#C4FBFF"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/drink/banana = 5, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("неудачной шутки" = 1)

/obj/item/reagent_containers/food/snacks/soup/clownstears/get_ru_names()
	return alist(
		NOMINATIVE = "слёзы клоуна",
		GENITIVE = "слёз клоуна",
		DATIVE = "слезам клоуна",
		ACCUSATIVE = "слёзы клоуна",
		INSTRUMENTAL = "слезами клоуна",
		PREPOSITIONAL = "слезах клоуна",
	)

/obj/item/reagent_containers/food/snacks/soup/vegetablesoup
	name = "vegetable soup"
	desc = "Настоящий веганский обед."
	icon_state = "vegetablesoup"
	filling_color = "#AFC4B5"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("овощей" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/vegetablesoup/get_ru_names()
	return alist(
		NOMINATIVE = "овощной суп",
		GENITIVE = "овощного супа",
		DATIVE = "овощному супу",
		ACCUSATIVE = "овощной суп",
		INSTRUMENTAL = "овощным супом",
		PREPOSITIONAL = "овощном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/nettlesoup
	name = "nettle soup"
	desc = "А ведь ботаник мог забить вас насмерть этой самой крапивой."
	icon_state = "nettlesoup"
	filling_color = "#AFC4B5"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("крапивы" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/nettlesoup/get_ru_names()
	return alist(
		NOMINATIVE = "крапивный суп",
		GENITIVE = "крапивного супа",
		DATIVE = "крапивному супу",
		ACCUSATIVE = "крапивный суп",
		INSTRUMENTAL = "крапивным супом",
		PREPOSITIONAL = "крапивном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/mysterysoup
	name = "mystery soup"
	desc = "Главная загадка: почему вы его ещё не едите?"
	icon_state = "mysterysoup"
	var/extra_reagent = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("хаоса" = 1)

/obj/item/reagent_containers/food/snacks/soup/mysterysoup/get_ru_names()
	return alist(
		NOMINATIVE = "загадочный суп",
		GENITIVE = "загадочного супа",
		DATIVE = "загадочному супу",
		ACCUSATIVE = "загадочный суп",
		INSTRUMENTAL = "загадочным супом",
		PREPOSITIONAL = "загадочном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/mysterysoup/Initialize(mapload)
	. = ..()
	extra_reagent = pick(/datum/reagent/consumable/capsaicin, /datum/reagent/consumable/frostoil, /datum/reagent/medicine/omnizine, /datum/reagent/consumable/drink/banana, /datum/reagent/blood, /datum/reagent/slimejelly, /datum/reagent/toxin, /datum/reagent/consumable/drink/banana, /datum/reagent/carbon, /datum/reagent/medicine/oculine)
	reagents.add_reagent(extra_reagent, 5)

/obj/item/reagent_containers/food/snacks/soup/wishsoup
	name = "wish soup"
	desc = "Хотелось бы, чтобы это и вправду был суп."
	icon_state = "wishsoup"
	filling_color = "#D1F4FF"
	list_reagents = list(/datum/reagent/water = 10)
	tastes = list("загаданных желаний" = 1)

/obj/item/reagent_containers/food/snacks/soup/wishsoup/get_ru_names()
	return alist(
		NOMINATIVE = "суп желаний",
		GENITIVE = "супа желаний",
		DATIVE = "супу желаний",
		ACCUSATIVE = "суп желаний",
		INSTRUMENTAL = "супом желаний",
		PREPOSITIONAL = "супе желаний",
	)

/obj/item/reagent_containers/food/snacks/soup/wishsoup/Initialize(mapload)
	. = ..()
	if(prob(25))
		desc = "Желание сбылось!" // hue
		reagents.add_reagent(/datum/reagent/consumable/nutriment, 9)
		reagents.add_reagent(/datum/reagent/consumable/nutriment/vitamin, 1)

/obj/item/reagent_containers/food/snacks/soup/sawdustsoup
	name = "sawdust soup"
	desc = "ЧТООО как этот суп попал в мои опилки!?"
	icon_state = "sawdustsoup"
	filling_color = "#D3C28D"
	list_reagents = list(/datum/reagent/consumable/nutriment = 15)
	tastes = list("древесины" = 1)
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/soup/sawdustsoup/get_ru_names()
	return alist(
		NOMINATIVE = "суп из опилок",
		GENITIVE = "супа из опилок",
		DATIVE = "супу из опилок",
		ACCUSATIVE = "суп из опилок",
		INSTRUMENTAL = "супом из опилок",
		PREPOSITIONAL = "супе из опилок",
	)

/obj/item/reagent_containers/food/snacks/soup/tomatosoup
	name = "tomato soup"
	desc = "Пока пьёшь, чувствуешь себя вампиром. Томатным вампиром."
	icon_state = "tomatosoup"
	filling_color = "#D92929"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/drink/tomatojuice = 10, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("помидора" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/tomatosoup/get_ru_names()
	return alist(
		NOMINATIVE = "томатный суп",
		GENITIVE = "томатного супа",
		DATIVE = "томатному супу",
		ACCUSATIVE = "томатный суп",
		INSTRUMENTAL = "томатным супом",
		PREPOSITIONAL = "томатном супе",
	)

/obj/item/reagent_containers/food/snacks/soup/misosoup
	name = "miso soup"
	desc = "Лучший суп во Вселенной!"
	icon_state = "misosoup"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtype = VEGETABLES
	tastes = list("мисо" = 1)

/obj/item/reagent_containers/food/snacks/soup/misosoup/get_ru_names()
	return alist(
		NOMINATIVE = "мисо-суп",
		GENITIVE = "мисо-супа",
		DATIVE = "мисо-супу",
		ACCUSATIVE = "мисо-суп",
		INSTRUMENTAL = "мисо-супом",
		PREPOSITIONAL = "мисо-супе",
	)

/obj/item/reagent_containers/food/snacks/soup/mushroomsoup
	name = "chantrelle soup"
	desc = "Сытный ароматный грибной суп."
	icon_state = "mushroomsoup"
	filling_color = "#E386BF"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("гриба" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/mushroomsoup/get_ru_names()
	return alist(
		NOMINATIVE = "суп из лисичек",
		GENITIVE = "супа из лисичек",
		DATIVE = "супу из лисичек",
		ACCUSATIVE = "суп из лисичек",
		INSTRUMENTAL = "супом из лисичек",
		PREPOSITIONAL = "супе из лисичек",
	)

/obj/item/reagent_containers/food/snacks/soup/beetsoup
	name = "beet soup"
	desc = "Борщ. Или всё-таки борш?"
	icon_state = "beetsoup"
	filling_color = "#FAC9FF"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("свёклы" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/beetsoup/get_ru_names()
	return alist(
		NOMINATIVE = "борщ",
		GENITIVE = "борща",
		DATIVE = "борщу",
		ACCUSATIVE = "борщ",
		INSTRUMENTAL = "борщом",
		PREPOSITIONAL = "борще",
	)

/obj/item/reagent_containers/food/snacks/soup/beetsoup/Initialize(mapload)
	. = ..()
	name = pick("borsch","bortsch","borstch","borsh","borshch","borscht")
	set_ru_names_suffix(" ([name])")

/obj/item/reagent_containers/food/snacks/soup/rassolnik
	name = "pickle soup"
	desc = "Этот суп особенно популярен в СССП."
	icon_state = "rassolnik"
	filling_color = "#F1FC72"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/medicine/kelotane = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("картофеля" = 1, "солёных огурцов" = 1, "риса" = 1, "России" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/rassolnik/get_ru_names()
	return alist(
		NOMINATIVE = "рассольник",
		GENITIVE = "рассольника",
		DATIVE = "рассольнику",
		ACCUSATIVE = "рассольник",
		INSTRUMENTAL = "рассольником",
		PREPOSITIONAL = "рассольнике",
	)

/obj/item/reagent_containers/food/snacks/soup/shavelsoup
	name = "shavel soup"
	desc = "Лёгкий суп со свежим щавелем и овощами."
	icon_state = "shavelsoup"
	filling_color = "#135f13"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/water = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("кислой травы" = 1, "картофеля" = 1)

/obj/item/reagent_containers/food/snacks/soup/shavelsoup/get_ru_names()
	return alist(
		NOMINATIVE = "щавелевый суп",
		GENITIVE = "щавелевого супа",
		DATIVE = "щавелевому супу",
		ACCUSATIVE = "щавелевый суп",
		INSTRUMENTAL = "щавелевым супом",
		PREPOSITIONAL = "щавелевом супе",
	)
//////////////////////
//		Stews		//
//////////////////////

/obj/item/reagent_containers/food/snacks/soup/stew
	name = "stew"
	gender = NEUTER
	desc = "Тёплое и сытное рагу, от которого прибавляется сил."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "stew"
	filling_color = "#9E673A"
	bitesize = 7
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/medicine/oculine = 5, /datum/reagent/consumable/drink/tomatojuice = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("помидора" = 1, "моркови" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/stew/get_ru_names()
	return alist(
		NOMINATIVE = "рагу",
		GENITIVE = "рагу",
		DATIVE = "рагу",
		ACCUSATIVE = "рагу",
		INSTRUMENTAL = "рагу",
		PREPOSITIONAL = "рагу",
	)

/obj/item/reagent_containers/food/snacks/soup/stew/batya
	name = "great soup"
	desc = "Этот великий суп был приготовлен самим Bat'Ya, ценящийся всеми сословиями. Но даже от одного только взгляда на него — у вас уже слезятся глаза. Ты его не сможешь доесть, даже не пытайся."
	antable = FALSE
	bitesize = 0.01
	randomize_position = FALSE

/obj/item/reagent_containers/food/snacks/soup/stew/batya/get_ru_names()
	return alist(
		NOMINATIVE = "великий суп",
		GENITIVE = "великого супа",
		DATIVE = "великому супу",
		ACCUSATIVE = "великий суп",
		INSTRUMENTAL = "великим супом",
		PREPOSITIONAL = "великом супе",
	)

/obj/item/reagent_containers/food/snacks/soup/stewedsoymeat
	name = "stewed soy meat"
	gender = NEUTER
	desc = "Понравится даже убеждённому мясоеду."
	icon_state = "stewedsoymeat"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("сои" = 1, "овощей" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/stewedsoymeat/get_ru_names()
	return alist(
		NOMINATIVE = "тушёное соевое мясо",
		GENITIVE = "тушёного соевого мяса",
		DATIVE = "тушёному соевому мясу",
		ACCUSATIVE = "тушёное соевое мясо",
		INSTRUMENTAL = "тушёным соевым мясом",
		PREPOSITIONAL = "тушёном соевом мясе",
	)


//////////////////////
//		Chili		//
//////////////////////

/obj/item/reagent_containers/food/snacks/soup/hotchili
	name = "hot chili"
	desc = "Техасский чили такой остроты, что хоть пожарных вызывай!"
	icon_state = "hotchili"
	filling_color = "#FF3C00"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/capsaicin = 1, /datum/reagent/consumable/drink/tomatojuice = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("жгучего перца" = 1, "помидора" = 1)
	foodtype = VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/soup/hotchili/get_ru_names()
	return alist(
		NOMINATIVE = "острый чили",
		GENITIVE = "острого чили",
		DATIVE = "острому чили",
		ACCUSATIVE = "острый чили",
		INSTRUMENTAL = "острым чили",
		PREPOSITIONAL = "остром чили",
	)

/obj/item/reagent_containers/food/snacks/soup/coldchili
	name = "cold chili"
	desc = "Ложка почти стоит в густой ледяной кашице."
	icon_state = "coldchili"
	filling_color = "#2B00FF"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/frostoil = 1, /datum/reagent/consumable/drink/tomatojuice = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("помидора" = 1, "мяты" = 1)
	foodtype = VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/soup/coldchili/get_ru_names()
	return alist(
		NOMINATIVE = "ледяной чили",
		GENITIVE = "ледяного чили",
		DATIVE = "ледяному чили",
		ACCUSATIVE = "ледяной чили",
		INSTRUMENTAL = "ледяным чили",
		PREPOSITIONAL = "ледяном чили",
	)
