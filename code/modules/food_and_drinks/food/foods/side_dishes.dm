
//////////////////////
//		Raw			//
//////////////////////

/obj/item/reagent_containers/food/snacks/rawsticks
	name = "raw potato sticks"
	gender = FEMALE
	desc = "Сырой картофель, нарезанный для жарки."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "rawsticks"
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 3)
	tastes = list("сырого картофеля" = 1)
	foodtype = VEGETABLES | RAW | GROSS

/obj/item/reagent_containers/food/snacks/rawsticks/get_ru_names()
	return alist(
		NOMINATIVE = "картофельная соломка",
		GENITIVE = "картофельной соломки",
		DATIVE = "картофельной соломке",
		ACCUSATIVE = "картофельную соломку",
		INSTRUMENTAL = "картофельной соломкой",
		PREPOSITIONAL = "картофельной соломке",
	)

//////////////////////
//		Fried		//
//////////////////////

/obj/item/reagent_containers/food/snacks/fries
	name = "space fries"
	gender = MALE
	desc = "Золотистые ломтики картофеля фри."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "fries"
	trash = /obj/item/trash/plate
	filling_color = "#EDDD00"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("картофеля фри" = 3, "соли" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/fries/get_ru_names()
	return alist(
		NOMINATIVE = "картофель фри",
		GENITIVE = "картофеля фри",
		DATIVE = "картофелю фри",
		ACCUSATIVE = "картофель фри",
		INSTRUMENTAL = "картофелем фри",
		PREPOSITIONAL = "картофеле фри",
	)

/obj/item/reagent_containers/food/snacks/cheesyfries
	name = "cheesy fries"
	gender = MALE
	desc = "Картофель фри под слоем расплавленного сыра."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheesyfries"
	trash = /obj/item/trash/plate
	filling_color = "#EDDD00"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("картофеля фри" = 3, "сыра" = 1)
	foodtype = VEGETABLES | FRIED | DAIRY

/obj/item/reagent_containers/food/snacks/cheesyfries/get_ru_names()
	return alist(
		NOMINATIVE = "картофель фри с сыром",
		GENITIVE = "картофеля фри с сыром",
		DATIVE = "картофелю фри с сыром",
		ACCUSATIVE = "картофель фри с сыром",
		INSTRUMENTAL = "картофелем фри с сыром",
		PREPOSITIONAL = "картофеле фри с сыром",
	)

/obj/item/reagent_containers/food/snacks/tatortot
	name = "tator tot"
	gender = MALE
	desc = "Большой румяный крокет. Уж не ищет ли он повод к вам придраться?"
	icon_state = "tatortot"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	filling_color = "FFD700"
	tastes = list("жареного картофеля" = 3, "законных целей" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/tatortot/get_ru_names()
	return alist(
		NOMINATIVE = "картофельный крокет",
		GENITIVE = "картофельного крокета",
		DATIVE = "картофельному крокету",
		ACCUSATIVE = "картофельный крокет",
		INSTRUMENTAL = "картофельным крокетом",
		PREPOSITIONAL = "картофельном крокете",
	)

/obj/item/reagent_containers/food/snacks/onionrings
	name = "onion rings"
	desc = "Луковые кольца в хрустящем кляре."
	icon_state = "onionrings"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	filling_color = "#C0C9A0"
	gender = PLURAL
	tastes = list("лука" = 3, "кляра" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/onionrings/get_ru_names()
	return alist(
		NOMINATIVE = "кольца лука в кляре",
		GENITIVE = "колец лука в кляре",
		DATIVE = "кольцам лука в кляре",
		ACCUSATIVE = "кольца лука в кляре",
		INSTRUMENTAL = "кольцами лука в кляре",
		PREPOSITIONAL = "кольцах лука в кляре",
	)

/obj/item/reagent_containers/food/snacks/carrotfries
	name = "carrot fries"
	gender = FEMALE
	desc = "Хрустящая соломка из свежей моркови."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "carrotfries"
	trash = /obj/item/trash/plate
	filling_color = "#FAA005"
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 3, /datum/reagent/medicine/oculine = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("моркови" = 3, "соли" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/carrotfries/get_ru_names()
	return alist(
		NOMINATIVE = "морковь фри",
		GENITIVE = "моркови фри",
		DATIVE = "моркови фри",
		ACCUSATIVE = "морковь фри",
		INSTRUMENTAL = "морковью фри",
		PREPOSITIONAL = "моркови фри",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/beans
	name = "tin of beans"
	gender = FEMALE
	desc = "После такой закуски можно и самому стать духовым инструментом."
	icon_state = "beans"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/beans = 10, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("фасоли" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/beans/get_ru_names()
	return alist(
		NOMINATIVE = "банка фасоли",
		GENITIVE = "банки фасоли",
		DATIVE = "банке фасоли",
		ACCUSATIVE = "банку фасоли",
		INSTRUMENTAL = "банкой фасоли",
		PREPOSITIONAL = "банке фасоли",
	)

/obj/item/reagent_containers/food/snacks/mashed_potatoes //mashed taters
	name = "mashed potatoes"
	desc = "Нежное пюре со сливочным вкусом."
	icon_state = "mashedtaters"
	trash = /obj/item/trash/plate
	filling_color = "#D6D9C1"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/gravy = 5, /datum/reagent/consumable/mashedpotatoes = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("картофельного пюре" = 3, "подливы" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/mashed_potatoes/get_ru_names()
	return alist(
		NOMINATIVE = "картофельное пюре",
		GENITIVE = "картофельного пюре",
		DATIVE = "картофельному пюре",
		ACCUSATIVE = "картофельное пюре",
		INSTRUMENTAL = "картофельным пюре",
		PREPOSITIONAL = "картофельном пюре",
	)

/obj/item/reagent_containers/food/snacks/stuffing
	name = "stuffing"
	gender = FEMALE
	desc = "Влажные хлебные крошки с перцем для фарширования птицы."
	icon_state = "stuffing"
	filling_color = "#C9AC83"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	tastes = list("панировочных сухарей" = 1, "пряных трав" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/stuffing/get_ru_names()
	return alist(
		NOMINATIVE = "начинка для птицы",
		GENITIVE = "начинки для птицы",
		DATIVE = "начинке для птицы",
		ACCUSATIVE = "начинку для птицы",
		INSTRUMENTAL = "начинкой для птицы",
		PREPOSITIONAL = "начинке для птицы",
	)

/obj/item/reagent_containers/food/snacks/loadedbakedpotato
	name = "loaded baked potato"
	gender = MALE
	desc = "Картофель пропёкся насквозь."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "loadedbakedpotato"
	filling_color = "#9C7A68"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("картофеля" = 1, "сыра" = 1, "пряных трав" = 1)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/loadedbakedpotato/get_ru_names()
	return alist(
		NOMINATIVE = "печёный картофель с начинкой",
		GENITIVE = "печёного картофеля с начинкой",
		DATIVE = "печёному картофелю с начинкой",
		ACCUSATIVE = "печёный картофель с начинкой",
		INSTRUMENTAL = "печёным картофелем с начинкой",
		PREPOSITIONAL = "печёном картофеле с начинкой",
	)

/obj/item/reagent_containers/food/snacks/boiledrice
	name = "boiled rice"
	gender = MALE
	desc = "Просто рис. Просто сварен."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "boiledrice"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#FFFBDB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("риса" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/boiledrice/get_ru_names()
	return alist(
		NOMINATIVE = "варёный рис",
		GENITIVE = "варёного риса",
		DATIVE = "варёному рису",
		ACCUSATIVE = "варёный рис",
		INSTRUMENTAL = "варёным рисом",
		PREPOSITIONAL = "варёном рисе",
	)

/obj/item/reagent_containers/food/snacks/roastparsnip
	name = "roast parsnip"
	gender = MALE
	desc = "Сладкий, с хрустящей корочкой."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "roastparsnip"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#FF5500"
	tastes = list("пастернака" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/roastparsnip/get_ru_names()
	return alist(
		NOMINATIVE = "запечённый пастернак",
		GENITIVE = "запечённого пастернака",
		DATIVE = "запечённому пастернаку",
		ACCUSATIVE = "запечённый пастернак",
		INSTRUMENTAL = "запечённым пастернаком",
		PREPOSITIONAL = "запечённом пастернаке",
	)

/obj/item/reagent_containers/food/snacks/plov
	name = "Plov"
	gender = MALE
	desc = "Рис с овощами и пряностями."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "plov"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/plantmatter = 6)
	tastes = list("варёного риса"= 1, "сырой отбивной" = 1, "лука" = 1)
	foodtype = VEGETABLES | MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/plov/get_ru_names()
	return alist(
		NOMINATIVE = "плов",
		GENITIVE = "плова",
		DATIVE = "плову",
		ACCUSATIVE = "плов",
		INSTRUMENTAL = "пловом",
		PREPOSITIONAL = "плове",
	)
