
//////////////////////
//	Raw Pasta		//
//////////////////////

/obj/item/reagent_containers/food/snacks/spaghetti
	name = "spaghetti"
	gender = PLURAL
	desc = "Пучок сухих спагетти."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spaghetti"
	filling_color = "#EDDD00"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("сырых макарон" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/spaghetti/get_ru_names()
	return alist(
		NOMINATIVE = "сырые спагетти",
		GENITIVE = "сырых спагетти",
		DATIVE = "сырым спагетти",
		ACCUSATIVE = "сырые спагетти",
		INSTRUMENTAL = "сырыми спагетти",
		PREPOSITIONAL = "сырых спагетти",
	)

/obj/item/reagent_containers/food/snacks/macaroni
	name = "macaroni twists"
	gender = PLURAL
	desc = "Маленькие сухие макароны, закрученные спиралью."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "macaroni"
	filling_color = "#EDDD00"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("сырых макарон" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/macaroni/get_ru_names()
	return alist(
		NOMINATIVE = "макароны-спиральки",
		GENITIVE = "макарон-спиралек",
		DATIVE = "макаронам-спиралькам",
		ACCUSATIVE = "макароны-спиральки",
		INSTRUMENTAL = "макаронами-спиральками",
		PREPOSITIONAL = "макаронах-спиральках",
	)

//////////////////////
//	Pasta Dishes	//
//////////////////////

/obj/item/reagent_containers/food/snacks/boiledspaghetti
	name = "boiled spaghetti"
	gender = PLURAL
	desc = "Тарелка спагетти без соуса. Скучновато."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spaghettiboiled"
	trash = /obj/item/trash/plate
	filling_color = "#FCEE81"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("макарон" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/boiledspaghetti/get_ru_names()
	return alist(
		NOMINATIVE = "варёные спагетти",
		GENITIVE = "варёных спагетти",
		DATIVE = "варёным спагетти",
		ACCUSATIVE = "варёные спагетти",
		INSTRUMENTAL = "варёными спагетти",
		PREPOSITIONAL = "варёных спагетти",
	)

/obj/item/reagent_containers/food/snacks/pastatomato
	name = "spaghetti"
	gender = PLURAL
	desc = "Спагетти с протёртыми томатами. Отцовский рецепт."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "pastatomato"
	trash = /obj/item/trash/plate
	filling_color = "#DE4545"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/drink/tomatojuice = 10, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("макарон" = 1, "помидора" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/pastatomato/get_ru_names()
	return alist(
		NOMINATIVE = "спагетти с томатами",
		GENITIVE = "спагетти с томатами",
		DATIVE = "спагетти с томатами",
		ACCUSATIVE = "спагетти с томатами",
		INSTRUMENTAL = "спагетти с томатами",
		PREPOSITIONAL = "спагетти с томатами",
	)

/obj/item/reagent_containers/food/snacks/meatballspaghetti
	name = "spaghetti & meatballs"
	gender = PLURAL
	desc = "Вот это фрикадельки!"
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "meatballspaghetti"
	trash = /obj/item/trash/plate
	filling_color = "#DE4545"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/medicine/synaptizine = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("макарон" = 1, "помидора" = 1, "мяса" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/meatballspaghetti/get_ru_names()
	return alist(
		NOMINATIVE = "спагетти с фрикадельками",
		GENITIVE = "спагетти с фрикадельками",
		DATIVE = "спагетти с фрикадельками",
		ACCUSATIVE = "спагетти с фрикадельками",
		INSTRUMENTAL = "спагетти с фрикадельками",
		PREPOSITIONAL = "спагетти с фрикадельками",
	)

/obj/item/reagent_containers/food/snacks/spesslaw
	name = "spesslaw"
	gender = PLURAL
	desc = "Любимое блюдо юристов."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spesslaw"
	filling_color = "#DE4545"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/medicine/synaptizine = 10, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("макарон" = 1, "помидора" = 1, "мяса" = 2)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/spesslaw/get_ru_names()
	return alist(
		NOMINATIVE = "спагетти по космическому закону",
		GENITIVE = "спагетти по космическому закону",
		DATIVE = "спагетти по космическому закону",
		ACCUSATIVE = "спагетти по космическому закону",
		INSTRUMENTAL = "спагетти по космическому закону",
		PREPOSITIONAL = "спагетти по космическому закону",
	)

/obj/item/reagent_containers/food/snacks/macncheese
	name = "mac 'n' cheese"
	gender = PLURAL
	desc = "Говорят, это одно из самых уютных блюд на свете."
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/snack_bowl
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "macncheese"
	filling_color = "#ffe45d"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/cheese = 4)
	tastes = list("макарон" = 1, "сыра" = 1, "домашнего уюта" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/macncheese/get_ru_names()
	return alist(
		NOMINATIVE = "макароны с сыром",
		GENITIVE = "макарон с сыром",
		DATIVE = "макаронам с сыром",
		ACCUSATIVE = "макароны с сыром",
		INSTRUMENTAL = "макаронами с сыром",
		PREPOSITIONAL = "макаронах с сыром",
	)

/obj/item/reagent_containers/food/snacks/lasagna
	name = "Lasagna"
	gender = FEMALE
	desc = "Таярам положено любить лазанью, но с помидорами у них не ладится."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "lasagna"
	filling_color = "#E18712"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/msg = 3, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/drink/tomatojuice = 10)
	tastes = list("макарон" = 1, "сыра" = 1, "помидора" = 1, "мяса" = 1)
	foodtype = GRAIN | DAIRY | VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/lasagna/get_ru_names()
	return alist(
		NOMINATIVE = "лазанья",
		GENITIVE = "лазаньи",
		DATIVE = "лазанье",
		ACCUSATIVE = "лазанью",
		INSTRUMENTAL = "лазаньей",
		PREPOSITIONAL = "лазанье",
	)

/obj/item/reagent_containers/food/snacks/chowmein
	name = "Chowmein"
	gender = FEMALE
	desc = "Нихао!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chowmein"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("макарон" = 1, "моркови" = 1, "капусты" = 1, "мяса" = 1)
	bitesize = 3
	foodtype = GRAIN | VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/chowmein/get_ru_names()
	return alist(
		NOMINATIVE = "лапша чоу-мейн",
		GENITIVE = "лапши чоу-мейн",
		DATIVE = "лапше чоу-мейн",
		ACCUSATIVE = "лапшу чоу-мейн",
		INSTRUMENTAL = "лапшей чоу-мейн",
		PREPOSITIONAL = "лапше чоу-мейн",
	)

/obj/item/reagent_containers/food/snacks/beefnoodles
	name = "Beef noodles"
	gender = FEMALE
	desc = "Так просто и так вкусно."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "beefnoodles"
	trash = /obj/item/trash/snack_bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/plantmatter = 3)
	tastes = list("макарон" = 1, "капусты" = 1, "мяса" = 2)
	foodtype = GRAIN | VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/beefnoodles/get_ru_names()
	return alist(
		NOMINATIVE = "лапша с говядиной",
		GENITIVE = "лапши с говядиной",
		DATIVE = "лапше с говядиной",
		ACCUSATIVE = "лапшу с говядиной",
		INSTRUMENTAL = "лапшей с говядиной",
		PREPOSITIONAL = "лапше с говядиной",
	)
