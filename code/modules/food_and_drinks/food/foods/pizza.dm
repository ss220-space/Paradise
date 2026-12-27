
//////////////////////
//		Pizzas		//
//////////////////////

/obj/item/reagent_containers/food/snacks/sliceable/pizza
	icon = 'icons/obj/food/pizza.dmi'
	slices_num = 6
	filling_color = "#BAA14C"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/pizza/margherita
	name = "margherita pizza"
	gender = FEMALE
	desc = "Классическая пицца. Золотой стандарт для всех остальных."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "pizzamargherita"
	slice_path = /obj/item/reagent_containers/food/snacks/margheritaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/drink/tomatojuice = 6, /datum/reagent/consumable/nutriment/vitamin = 5)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/margherita/get_ru_names()
	return alist(
		NOMINATIVE = "пицца \"Маргарита\"",
		GENITIVE = "пиццы \"Маргарита\"",
		DATIVE = "пицце \"Маргарита\"",
		ACCUSATIVE = "пиццу \"Маргарита\"",
		INSTRUMENTAL = "пиццей \"Маргарита\"",
		PREPOSITIONAL = "пицце \"Маргарита\"",
	)

/obj/item/reagent_containers/food/snacks/margheritaslice
	name = "margherita slice"
	gender = MALE
	desc = "Кусок классической пиццы."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "pizzamargheritaslice"
	filling_color = "#BAA14C"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1)

/obj/item/reagent_containers/food/snacks/margheritaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы \"Маргарита\"",
		GENITIVE = "куска пиццы \"Маргарита\"",
		DATIVE = "куску пиццы \"Маргарита\"",
		ACCUSATIVE = "кусок пиццы \"Маргарита\"",
		INSTRUMENTAL = "куском пиццы \"Маргарита\"",
		PREPOSITIONAL = "куске пиццы \"Маргарита\"",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/meatpizza
	name = "meat pizza"
	gender = FEMALE
	desc = "Пицца с щедрой мясной начинкой."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "meatpizza"
	slice_path = /obj/item/reagent_containers/food/snacks/meatpizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 30, /datum/reagent/consumable/drink/tomatojuice = 6, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "мяса" = 1)
	foodtype = GRAIN | DAIRY | MEAT

/obj/item/reagent_containers/food/snacks/sliceable/pizza/meatpizza/get_ru_names()
	return alist(
		NOMINATIVE = "мясная пицца",
		GENITIVE = "мясной пиццы",
		DATIVE = "мясной пицце",
		ACCUSATIVE = "мясную пиццу",
		INSTRUMENTAL = "мясной пиццей",
		PREPOSITIONAL = "мясной пицце",
	)

/obj/item/reagent_containers/food/snacks/meatpizzaslice
	name = "meat pizza slice"
	gender = MALE
	desc = "Сытный кусок пиццы с мясом."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "meatpizzaslice"
	filling_color = "#BAA14C"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "мяса" = 1)

/obj/item/reagent_containers/food/snacks/meatpizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок мясной пиццы",
		GENITIVE = "куска мясной пиццы",
		DATIVE = "куску мясной пиццы",
		ACCUSATIVE = "кусок мясной пиццы",
		INSTRUMENTAL = "куском мясной пиццы",
		PREPOSITIONAL = "куске мясной пиццы",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/mushroompizza
	name = "mushroom pizza"
	gender = FEMALE
	desc = "Пицца с весьма особенными грибами."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "mushroompizza"
	slice_path = /obj/item/reagent_containers/food/snacks/mushroompizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 30, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "гриба" = 1)
	foodtype = GRAIN | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/sliceable/pizza/mushroompizza/get_ru_names()
	return alist(
		NOMINATIVE = "грибная пицца",
		GENITIVE = "грибной пиццы",
		DATIVE = "грибной пицце",
		ACCUSATIVE = "грибную пиццу",
		INSTRUMENTAL = "грибной пиццей",
		PREPOSITIONAL = "грибной пицце",
	)

/obj/item/reagent_containers/food/snacks/mushroompizzaslice
	name = "mushroom pizza slice"
	gender = MALE
	desc = "Возможно, последняя пицца в Вашей жизни."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "mushroompizzaslice"
	filling_color = "#BAA14C"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "гриба" = 1)
	foodtype = GRAIN | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/mushroompizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок грибной пиццы",
		GENITIVE = "куска грибной пиццы",
		DATIVE = "куску грибной пиццы",
		ACCUSATIVE = "кусок грибной пиццы",
		INSTRUMENTAL = "куском грибной пиццы",
		PREPOSITIONAL = "куске грибной пиццы",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/vegetablepizza
	name = "vegetable pizza"
	gender = FEMALE
	desc = "Ни один разумный помидор при приготовлении не пострадал."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "vegetablepizza"
	slice_path = /obj/item/reagent_containers/food/snacks/vegetablepizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 25, /datum/reagent/consumable/drink/tomatojuice = 6, /datum/reagent/medicine/oculine = 12, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "моркови" = 1, "овощей" = 1)
	foodtype = GRAIN | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/sliceable/pizza/vegetablepizza/get_ru_names()
	return alist(
		NOMINATIVE = "овощная пицца",
		GENITIVE = "овощной пиццы",
		DATIVE = "овощной пицце",
		ACCUSATIVE = "овощную пиццу",
		INSTRUMENTAL = "овощной пиццей",
		PREPOSITIONAL = "овощной пицце",
	)

/obj/item/reagent_containers/food/snacks/vegetablepizzaslice
	name = "vegetable pizza slice"
	gender = MALE
	desc = "Самая зелёная пицца из тех, где нет ни одного зелёного ингредиента."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "vegetablepizzaslice"
	filling_color = "#BAA14C"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "моркови" = 1, "овощей" = 1)
	foodtype = GRAIN | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/vegetablepizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок овощной пиццы",
		GENITIVE = "куска овощной пиццы",
		DATIVE = "куску овощной пиццы",
		ACCUSATIVE = "кусок овощной пиццы",
		INSTRUMENTAL = "куском овощной пиццы",
		PREPOSITIONAL = "куске овощной пиццы",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/hawaiianpizza
	name = "hawaiian pizza"
	gender = FEMALE
	desc = "Сочный ананас на пицце. Одни в восторге, другие требуют вернуть деньги."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "hawaiianpizza" //NEEDED
	slice_path = /obj/item/reagent_containers/food/snacks/hawaiianpizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 15, /datum/reagent/consumable/drink/tomatojuice = 6, /datum/reagent/consumable/nutriment/plantmatter = 20, /datum/reagent/consumable/drink/pineapplejuice = 6, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "ананаса" = 1)
	foodtype = GRAIN | DAIRY | FRUIT | MEAT

/obj/item/reagent_containers/food/snacks/sliceable/pizza/hawaiianpizza/get_ru_names()
	return alist(
		NOMINATIVE = "гавайская пицца",
		GENITIVE = "гавайской пиццы",
		DATIVE = "гавайской пицце",
		ACCUSATIVE = "гавайскую пиццу",
		INSTRUMENTAL = "гавайской пиццей",
		PREPOSITIONAL = "гавайской пицце",
	)

/obj/item/reagent_containers/food/snacks/hawaiianpizzaslice
	name = "hawaiian pizza slice"
	gender = MALE
	desc = "Один кусок — и спор об ананасах на пицце начинается заново."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "hawaiianpizzaslice"
	filling_color = "#e5b437"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1, "ананаса" = 1)
	foodtype = GRAIN | DAIRY | FRUIT | MEAT

/obj/item/reagent_containers/food/snacks/hawaiianpizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок гавайской пиццы",
		GENITIVE = "куска гавайской пиццы",
		DATIVE = "куску гавайской пиццы",
		ACCUSATIVE = "кусок гавайской пиццы",
		INSTRUMENTAL = "куском гавайской пиццы",
		PREPOSITIONAL = "куске гавайской пиццы",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/macpizza
	name = "mac 'n' cheese pizza"
	gender = FEMALE
	desc = "Гастрономы до сих пор спорят, можно ли называть это пиццей."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "macpizza"
	slice_path = /obj/item/reagent_containers/food/snacks/macpizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 40, /datum/reagent/consumable/nutriment/vitamin = 5) //More nutriment because carbs, but it's not any more vitaminicious
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 2, "макарон" = 1)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/macpizza/get_ru_names()
	return alist(
		NOMINATIVE = "пицца с макаронами и сыром",
		GENITIVE = "пиццы с макаронами и сыром",
		DATIVE = "пицце с макаронами и сыром",
		ACCUSATIVE = "пиццу с макаронами и сыром",
		INSTRUMENTAL = "пиццей с макаронами и сыром",
		PREPOSITIONAL = "пицце с макаронами и сыром",
	)

/obj/item/reagent_containers/food/snacks/macpizzaslice
	name = "mac 'n' cheese pizza slice"
	gender = MALE
	desc = "Макароны с сыром прямо на пицце. Кто до этого додумался?"
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "macpizzaslice"
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 2, "макарон" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/macpizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы с макаронами и сыром",
		GENITIVE = "куска пиццы с макаронами и сыром",
		DATIVE = "куску пиццы с макаронами и сыром",
		ACCUSATIVE = "кусок пиццы с макаронами и сыром",
		INSTRUMENTAL = "куском пиццы с макаронами и сыром",
		PREPOSITIONAL = "куске пиццы с макаронами и сыром",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/seafood
	name = "seafood pizza"
	gender = FEMALE
	desc = "Дары космических озёр, сыр и лёгкая кислинка."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "fishpizza"
	slice_path = /obj/item/reagent_containers/food/snacks/seapizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/nutriment/vitamin = 15, /datum/reagent/consumable/nutriment/protein = 15)
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "чеснока" = 1, "сыра" = 2, "морепродуктов" = 1, "кислинки" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/pizza/seafood/get_ru_names()
	return alist(
		NOMINATIVE = "пицца с морепродуктами",
		GENITIVE = "пиццы с морепродуктами",
		DATIVE = "пицце с морепродуктами",
		ACCUSATIVE = "пиццу с морепродуктами",
		INSTRUMENTAL = "пиццей с морепродуктами",
		PREPOSITIONAL = "пицце с морепродуктами",
	)

/obj/item/reagent_containers/food/snacks/seapizzaslice
	name = "seafood pizza slice"
	gender = MALE
	desc = "Кусок пиццы с морепродуктами под сыром."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "fishpizzaslice"
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "чеснока" = 1, "сыра" = 2, "морепродуктов" = 1, "кислинки" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/seapizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы с морепродуктами",
		GENITIVE = "куска пиццы с морепродуктами",
		DATIVE = "куску пиццы с морепродуктами",
		ACCUSATIVE = "кусок пиццы с морепродуктами",
		INSTRUMENTAL = "куском пиццы с морепродуктами",
		PREPOSITIONAL = "куске пиццы с морепродуктами",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/bacon
	name = "bacon and mushrooms pizza"
	gender = FEMALE
	desc = "Классическая грибная начинка с обжаренным беконом."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "baconpizza"
	slice_path = /obj/item/reagent_containers/food/snacks/baconpizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 40, /datum/reagent/consumable/nutriment/vitamin = 5, /datum/reagent/consumable/nutriment/protein = 15)
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "гриба" = 1, "сыра" = 2, "бекона" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/pizza/bacon/get_ru_names()
	return alist(
		NOMINATIVE = "пицца с беконом и грибами",
		GENITIVE = "пиццы с беконом и грибами",
		DATIVE = "пицце с беконом и грибами",
		ACCUSATIVE = "пиццу с беконом и грибами",
		INSTRUMENTAL = "пиццей с беконом и грибами",
		PREPOSITIONAL = "пицце с беконом и грибами",
	)

/obj/item/reagent_containers/food/snacks/baconpizzaslice
	name = "bacon and mushrooms pizza slice"
	gender = MALE
	desc = "Кусок пиццы с хрустящим беконом и грибами."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "baconpizzaslice"
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "гриба" = 1, "сыра" = 2, "бекона" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/baconpizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы с беконом и грибами",
		GENITIVE = "куска пиццы с беконом и грибами",
		DATIVE = "куску пиццы с беконом и грибами",
		ACCUSATIVE = "кусок пиццы с беконом и грибами",
		INSTRUMENTAL = "куском пиццы с беконом и грибами",
		PREPOSITIONAL = "куске пиццы с беконом и грибами",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/tajaroni
	name = "tajaroni pizza"
	gender = FEMALE
	desc = "Острые колбаски таярони под сыром, а сверху ещё и оливки. Что из этого страшнее?"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "tajarpizza"
	slice_path = /obj/item/reagent_containers/food/snacks/tajpizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/nutriment/vitamin = 15, /datum/reagent/consumable/nutriment/protein = 15)
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 2, "таярони" = 1, "оливок" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/pizza/tajaroni/get_ru_names()
	return alist(
		NOMINATIVE = "пицца с таярони",
		GENITIVE = "пиццы с таярони",
		DATIVE = "пицце с таярони",
		ACCUSATIVE = "пиццу с таярони",
		INSTRUMENTAL = "пиццей с таярони",
		PREPOSITIONAL = "пицце с таярони",
	)

/obj/item/reagent_containers/food/snacks/tajpizzaslice
	name = "tajaroni pizza slice"
	gender = MALE
	desc = "Кусок пиццы с таярони и оливками."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "tajarpizzaslice"
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 2, "таярони" = 1, "оливок" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/tajpizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы с таярони",
		GENITIVE = "куска пиццы с таярони",
		DATIVE = "куску пиццы с таярони",
		ACCUSATIVE = "кусок пиццы с таярони",
		INSTRUMENTAL = "куском пиццы с таярони",
		PREPOSITIONAL = "куске пиццы с таярони",
	)

/obj/item/reagent_containers/food/snacks/sliceable/pizza/diablo
	name = "diablo pizza"
	gender = FEMALE
	desc = "Жгучая пицца с кусочками мяса. Говорят, от такой можно угодить в красное пространство."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "diablopizza"
	slice_path = /obj/item/reagent_containers/food/snacks/diablopizzaslice
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/nutriment/vitamin = 15, /datum/reagent/consumable/nutriment/protein = 15, /datum/reagent/consumable/capsaicin = 15)
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "жгучей остроты" = 1, "сыра" = 2, "мяса" = 1, "специй" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/pizza/diablo/get_ru_names()
	return alist(
		NOMINATIVE = "пицца \"Диабло\"",
		GENITIVE = "пиццы \"Диабло\"",
		DATIVE = "пицце \"Диабло\"",
		ACCUSATIVE = "пиццу \"Диабло\"",
		INSTRUMENTAL = "пиццей \"Диабло\"",
		PREPOSITIONAL = "пицце \"Диабло\"",
	)

/obj/item/reagent_containers/food/snacks/diablopizzaslice
	name = "diablo pizza slice"
	gender = MALE
	desc = "Кусок пиццы с мясом и обжигающим соусом."
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "diablopizzaslice"
	filling_color = "#ffe45d"
	tastes = list("корочки" = 1, "жгучей остроты" = 1, "сыра" = 2, "мяса" = 1, "специй" = 1)
	foodtype = MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/diablopizzaslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусок пиццы \"Диабло\"",
		GENITIVE = "куска пиццы \"Диабло\"",
		DATIVE = "куску пиццы \"Диабло\"",
		ACCUSATIVE = "кусок пиццы \"Диабло\"",
		INSTRUMENTAL = "куском пиццы \"Диабло\"",
		PREPOSITIONAL = "куске пиццы \"Диабло\"",
	)

//////////////////////
//		Boxes		//
//////////////////////

/obj/item/pizzabox
	name = "pizza box"
	gender = FEMALE
	desc = "Картонная коробка для пиццы."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "pizzabox1"

	var/open = FALSE // Is the box open?
	var/is_messy = FALSE // Fancy mess on the lid
	var/obj/item/reagent_containers/food/snacks/sliceable/pizza/pizza // Content pizza
	var/list/boxes = list() // If the boxes are stacked, they come here
	var/box_tag = ""

/obj/item/pizzabox/get_ru_names()
	return alist(
		NOMINATIVE = "коробка для пиццы",
		GENITIVE = "коробки для пиццы",
		DATIVE = "коробке для пиццы",
		ACCUSATIVE = "коробку для пиццы",
		INSTRUMENTAL = "коробкой для пиццы",
		PREPOSITIONAL = "коробке для пиццы",
	)

/obj/item/pizzabox/open
	icon_state = "pizzabox_open"
	open = TRUE

/obj/item/pizzabox/Initialize(mapload)
	. = ..()
	update_appearance(UPDATE_DESC|UPDATE_ICON)

/obj/item/pizzabox/Destroy()
	QDEL_NULL(pizza)
	LAZYCLEARLIST(boxes)
	return ..()

/obj/item/pizzabox/update_desc(updates = ALL)
	. = ..()
	if(open && pizza)
		desc = "Коробка для пиццы. Внутри — [pizza.declent_ru(NOMINATIVE)]."
	else if(length(boxes))
		desc = "Стопка коробок для пиццы. Всего коробок: [length(boxes) + 1]."
		var/obj/item/pizzabox/top_box = boxes[length(boxes)]
		var/top_tag = top_box.box_tag
		if(top_tag != "")
			desc = "[desc] На верхней коробке надпись: [top_tag]."
	else
		desc = "Картонная коробка для пиццы."
		if(box_tag != "")
			desc = "[desc] Надпись на коробке: [box_tag]."

/obj/item/pizzabox/update_icon_state()
	if(open)
		if(is_messy)
			icon_state = "pizzabox_messy"
		else
			icon_state = "pizzabox_open"
		return
	icon_state = "pizzabox[length(boxes) + 1]"

/obj/item/pizzabox/update_overlays()
	. = ..()
	if(open && pizza)
		. += image("food/pizza.dmi", icon_state = pizza.icon_state, pixel_z = -3)
		return
	else
		// Stupid code because byondcode sucks
		var/set_tag = TRUE
		if(length(boxes))
			var/obj/item/pizzabox/top_box = boxes[length(boxes)]
			if(top_box.box_tag != "")
				set_tag = TRUE
		else
			if(box_tag != "")
				set_tag = TRUE
		if(!open && set_tag)
			. += image("food/pizza.dmi", icon_state = "pizzabox_tag", pixel_z = length(boxes) * 3)

/obj/item/pizzabox/attack_hand(mob/user)
	if(open && pizza)
		pizza.forceMove_turf()
		user.put_in_hands(pizza, ignore_anim = FALSE)
		to_chat(user, span_warning("Вы достаёте [pizza.declent_ru(ACCUSATIVE)] из коробки."))
		pizza = null
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		return

	if(length(boxes) > 0)
		if(user.is_in_inactive_hand(src))
			..()
			return
		var/obj/item/pizzabox/box = boxes[length(boxes)]
		boxes -= box
		box.forceMove_turf()
		user.put_in_hands(box, ignore_anim = FALSE)
		to_chat(user, span_warning("Вы снимаете верхнюю коробку со стопки."))
		box.update_appearance(UPDATE_DESC|UPDATE_ICON)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		return
	..()

/obj/item/pizzabox/attack_self(mob/user)
	if(length(boxes))
		return
	open = !open
	if(open && pizza)
		is_messy = TRUE
	update_appearance(UPDATE_DESC|UPDATE_ICON)

/obj/item/pizzabox/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		add_fingerprint(user)
		if(open)
			to_chat(user, span_warning("Закройте коробку, чтобы сделать надпись."))
			return ATTACK_CHAIN_PROCEED
		var/new_name = tgui_input_text(user, "Что написать на коробке?", "Надпись", MAX_NAME_LEN)
		if(!new_name)
			return ATTACK_CHAIN_PROCEED
		var/obj/item/pizzabox/boxtotagto = src
		if(length(boxes))
			boxtotagto = boxes[length(boxes)]
		boxtotagto.box_tag = copytext("[boxtotagto.box_tag][new_name]", 1, 30)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/pizzabox) && I != src)
		add_fingerprint(user)
		var/obj/item/pizzabox/box = I
		if(box.open || open)
			to_chat(user, span_warning("Обе коробки должны быть закрыты."))
			return ATTACK_CHAIN_PROCEED
		// Make a list of all boxes to be added
		var/list/boxestoadd = list()
		boxestoadd += box
		for(var/obj/item/pizzabox/found_box in box.boxes)
			boxestoadd += found_box
		if((length(boxes) + 1) + length(boxestoadd) > 5)
			to_chat(user, span_warning("Стопка слишком высокая!"))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(box, src))
			return ..()
		box.boxes = list() // Clear the box boxes so we don't have boxes inside boxes. - Xzibit
		boxes.Add(boxestoadd)
		box.update_appearance(UPDATE_DESC|UPDATE_ICON)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		to_chat(user, span_warning("Вы кладёте коробку на стопку!"))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/reagent_containers/food/snacks/sliceable/pizza)) // Long ass fucking object name
		add_fingerprint(user)
		if(!open)
			to_chat(user, span_warning("Не получается протолкнуть [I.declent_ru(ACCUSATIVE)] сквозь крышку!"))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		pizza = I
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		to_chat(user, span_notice("Вы кладёте [I.declent_ru(ACCUSATIVE)] в коробку."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/pizzabox/margherita/Initialize(mapload)
	pizza = new /obj/item/reagent_containers/food/snacks/sliceable/pizza/margherita(src)
	box_tag = "Маргарита делюкс"
	. = ..()

/obj/item/pizzabox/vegetable/Initialize(mapload)
	pizza = new /obj/item/reagent_containers/food/snacks/sliceable/pizza/vegetablepizza(src)
	box_tag = "Овощная для гурманов"
	. = ..()

/obj/item/pizzabox/mushroom/Initialize(mapload)
	pizza = new /obj/item/reagent_containers/food/snacks/sliceable/pizza/mushroompizza(src)
	box_tag = "Фирменная грибная"
	. = ..()

/obj/item/pizzabox/meat/Initialize(mapload)
	pizza = new /obj/item/reagent_containers/food/snacks/sliceable/pizza/meatpizza(src)
	box_tag = "Мечта мясоеда"
	. = ..()

/obj/item/pizzabox/hawaiian/Initialize(mapload)
	pizza = new /obj/item/reagent_containers/food/snacks/sliceable/pizza/hawaiianpizza(src)
	box_tag = "Гавайский пир"
	. = ..()
