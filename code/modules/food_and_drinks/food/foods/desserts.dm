
//////////////////////
//	Ice Cream		//
//////////////////////

/obj/item/reagent_containers/food/snacks/icecream
	name = "ice cream"
	desc = "Вкусное мороженое."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "icecream_cone"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("мороженого" = 1)
	foodtype = SUGAR | DAIRY

/obj/item/reagent_containers/food/snacks/icecream/get_ru_names()
	return alist(
		NOMINATIVE = "мороженое",
		GENITIVE = "мороженого",
		DATIVE = "мороженому",
		ACCUSATIVE = "мороженое",
		INSTRUMENTAL = "мороженым",
		PREPOSITIONAL = "мороженом"
	)

/obj/item/reagent_containers/food/snacks/icecream/update_overlays()
	. = ..()
	var/mutable_appearance/icecream_overlay = mutable_appearance('icons/obj/kitchen.dmi', "icecream_color")
	icecream_overlay.color = get_color_matrix_from_reagents(reagents.reagent_list)
	. += icecream_overlay

/obj/item/reagent_containers/food/snacks/icecream/icecreamcone
	name = "ice cream cone"
	gender = MALE
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 7, /datum/reagent/consumable/drink/cold/ice = 2)

/obj/item/reagent_containers/food/snacks/icecream/icecreamcone/get_ru_names()
	return alist(
		NOMINATIVE = "рожок с мороженым",
		GENITIVE = "рожка с мороженым",
		DATIVE = "рожку с мороженым",
		ACCUSATIVE = "рожок с мороженым",
		INSTRUMENTAL = "рожком с мороженым",
		PREPOSITIONAL = "рожке с мороженым",
	)

/obj/item/reagent_containers/food/snacks/icecream/icecreamcup
	name = "chocolate ice cream cone"
	gender = MALE
	icon_state = "icecream_cup"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/chocolate = 8, /datum/reagent/consumable/drink/cold/ice = 2)

/obj/item/reagent_containers/food/snacks/icecream/icecreamcup/get_ru_names()
	return alist(
		NOMINATIVE = "стаканчик шоколадного мороженого",
		GENITIVE = "стаканчика шоколадного мороженого",
		DATIVE = "стаканчику шоколадного мороженого",
		ACCUSATIVE = "стаканчик шоколадного мороженого",
		INSTRUMENTAL = "стаканчиком шоколадного мороженого",
		PREPOSITIONAL = "стаканчике шоколадного мороженого",
	)

/obj/item/reagent_containers/food/snacks/icecreamsandwich
	name = "icecream sandwich"
	gender = MALE
	desc = "Мороженое между двумя вафлями. Удобно есть на ходу."
	icon_state = "icecreamsandwich"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/drink/cold/ice = 2)
	foodtype = SUGAR | DAIRY

/obj/item/reagent_containers/food/snacks/icecreamsandwich/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич с мороженым",
		GENITIVE = "сэндвича с мороженым",
		DATIVE = "сэндвичу с мороженым",
		ACCUSATIVE = "сэндвич с мороженым",
		INSTRUMENTAL = "сэндвичем с мороженым",
		PREPOSITIONAL = "сэндвиче с мороженым",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/friedbanana
	name = "fried banana"
	gender = MALE
	desc = "Писанг горенг, или попросту жареный банан."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "friedbanana"
	list_reagents = list(/datum/reagent/consumable/sugar = 10, /datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/cornoil = 4)
	foodtype = FRIED | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/friedbanana/get_ru_names()
	return alist(
		NOMINATIVE = "жареный банан",
		GENITIVE = "жареного банана",
		DATIVE = "жареному банану",
		ACCUSATIVE = "жареный банан",
		INSTRUMENTAL = "жареным бананом",
		PREPOSITIONAL = "жареном банане",
	)

/obj/item/reagent_containers/food/snacks/ricepudding
	name = "rice pudding"
	gender = MALE
	desc = "А где же варенье?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "rpudding"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#FFFBDB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("риса" = 1, "сладости" = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/ricepudding/get_ru_names()
	return alist(
		NOMINATIVE = "рисовый пудинг",
		GENITIVE = "рисового пудинга",
		DATIVE = "рисовому пудингу",
		ACCUSATIVE = "рисовый пудинг",
		INSTRUMENTAL = "рисовым пудингом",
		PREPOSITIONAL = "рисовом пудинге",
	)

/obj/item/reagent_containers/food/snacks/spacylibertyduff
	name = "spacy liberty duff"
	desc = "Желейный десерт по рецепту из поваренной книги Альфреда Хаббарда."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "spacylibertyduff"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#42B873"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/psilocybin = 6)
	tastes = list("желе" = 1, "гриба" = 1)
	foodtype = FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/spacylibertyduff/get_ru_names()
	return alist(
		NOMINATIVE = "космическое желе свободы",
		GENITIVE = "космического желе свободы",
		DATIVE = "космическому желе свободы",
		ACCUSATIVE = "космическое желе свободы",
		INSTRUMENTAL = "космическим желе свободы",
		PREPOSITIONAL = "космическом желе свободы",
	)

/obj/item/reagent_containers/food/snacks/amanitajelly
	name = "amanita jelly"
	desc = "Выглядит подозрительно ядовито."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "amanitajelly"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#ED0758"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/amanitin = 6, /datum/reagent/psilocybin = 3)
	tastes = list("желе" = 1, "гриба" = 1)
	foodtype = VEGETABLES | SUGAR
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/amanitajelly/get_ru_names()
	return alist(
		NOMINATIVE = "желе из мухоморов",
		GENITIVE = "желе из мухоморов",
		DATIVE = "желе из мухоморов",
		ACCUSATIVE = "желе из мухоморов",
		INSTRUMENTAL = "желе из мухоморов",
		PREPOSITIONAL = "желе из мухоморов",
	)

/obj/item/reagent_containers/food/snacks/candiedapple
	name = "candied apple"
	desc = "Яблоко в хрустящей сахарной оболочке."
	icon_state = "candiedapple"
	filling_color = "#F21873"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 5)
	tastes = list("яблока" = 2, "сладости" = 2)
	foodtype = FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/candiedapple/get_ru_names()
	return alist(
		NOMINATIVE = "яблоко в карамели",
		GENITIVE = "яблока в карамели",
		DATIVE = "яблоку в карамели",
		ACCUSATIVE = "яблоко в карамели",
		INSTRUMENTAL = "яблоком в карамели",
		PREPOSITIONAL = "яблоке в карамели",
	)

/obj/item/reagent_containers/food/snacks/mint
	name = "mint"
	gender = FEMALE
	desc = "Совсем тоненькая мятная конфета."
	icon_state = "mint"
	bitesize = 1
	filling_color = "#F2F2F2"
	list_reagents = list(/datum/reagent/minttoxin = 1)

/obj/item/reagent_containers/food/snacks/mint/get_ru_names()
	return alist(
		NOMINATIVE = "мятная конфета",
		GENITIVE = "мятной конфеты",
		DATIVE = "мятной конфете",
		ACCUSATIVE = "мятную конфету",
		INSTRUMENTAL = "мятной конфетой",
		PREPOSITIONAL = "мятной конфете",
	)
