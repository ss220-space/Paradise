
//////////////////////
//		Burgers		//
//////////////////////

/obj/item/reagent_containers/food/snacks/brainburger
	name = "brainburger"
	gender = MALE
	desc = "Странный бургер. Кажется, он о чём-то задумался."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "brainburger"
	filling_color = "#F2B6EA"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/prions = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "мозгов" = 2)
	foodtype = GRAIN | MEAT
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/brainburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер с мозгом",
		GENITIVE = "бургера с мозгом",
		DATIVE = "бургеру с мозгом",
		ACCUSATIVE = "бургер с мозгом",
		INSTRUMENTAL = "бургером с мозгом",
		PREPOSITIONAL = "бургере с мозгом",
	)

/obj/item/reagent_containers/food/snacks/ghostburger
	name = "ghost burger"
	gender = MALE
	desc = "Жутковатый и с виду не слишком сытный."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "ghostburger"
	filling_color = "#FFF2FF"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "эктоплазмы" = 2)
	foodtype = GRAIN | GROSS

/obj/item/reagent_containers/food/snacks/ghostburger/get_ru_names()
	return alist(
		NOMINATIVE = "призрачный бургер",
		GENITIVE = "призрачного бургера",
		DATIVE = "призрачному бургеру",
		ACCUSATIVE = "призрачный бургер",
		INSTRUMENTAL = "призрачным бургером",
		PREPOSITIONAL = "призрачном бургере",
	)

/obj/item/reagent_containers/food/snacks/human_burger
	name = "-burger"
	gender = MALE
	desc = "Бургер с кровью."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "hburger"
	filling_color = "#D63C3C"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "нежного мяса" = 2)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/human_burger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер с человечиной",
		GENITIVE = "бургера с человечиной",
		DATIVE = "бургеру с человечиной",
		ACCUSATIVE = "бургер с человечиной",
		INSTRUMENTAL = "бургером с человечиной",
		PREPOSITIONAL = "бургере с человечиной",
	)

/obj/item/reagent_containers/food/snacks/cheeseburger
	name = "cheeseburger"
	gender = MALE
	desc = "Сыр отлично дополняет котлету."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheeseburger"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "мяса" = 1, "сыра" = 1)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/cheeseburger/get_ru_names()
	return alist(
		NOMINATIVE = "чизбургер",
		GENITIVE = "чизбургера",
		DATIVE = "чизбургеру",
		ACCUSATIVE = "чизбургер",
		INSTRUMENTAL = "чизбургером",
		PREPOSITIONAL = "чизбургере",
	)

/obj/item/reagent_containers/food/snacks/monkeyburger
	name = "burger"
	gender = MALE
	desc = "Основа любого питательного завтрака."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "hburger"
	filling_color = "#D63C3C"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "мяса" = 1, "джунглей" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/monkeyburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер",
		GENITIVE = "бургера",
		DATIVE = "бургеру",
		ACCUSATIVE = "бургер",
		INSTRUMENTAL = "бургером",
		PREPOSITIONAL = "бургере",
	)

/obj/item/reagent_containers/food/snacks/tofuburger
	name = "tofu burger"
	gender = MALE
	desc = "За такое, пожалуй, стоило бы ввести уголовную ответственность."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "tofuburger"
	filling_color = "#FFFEE0"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "тофу" = 4)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/tofuburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер с тофу",
		GENITIVE = "бургера с тофу",
		DATIVE = "бургеру с тофу",
		ACCUSATIVE = "бургер с тофу",
		INSTRUMENTAL = "бургером с тофу",
		PREPOSITIONAL = "бургере с тофу",
	)

/obj/item/reagent_containers/food/snacks/roburger
	name = "roburger"
	gender = MALE
	desc = "Лист салата — единственный органический компонент. Бип."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "roburger"
	filling_color = "#CCCCCC"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/nanomachines = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "листового салата" = 2, "илистой жижи" = 1)
	foodtype = GRAIN | GROSS
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/roburger/get_ru_names()
	return alist(
		NOMINATIVE = "робобургер",
		GENITIVE = "робобургера",
		DATIVE = "робобургеру",
		ACCUSATIVE = "робобургер",
		INSTRUMENTAL = "робобургером",
		PREPOSITIONAL = "робобургере",
	)

/obj/item/reagent_containers/food/snacks/roburgerbig
	name = "roburger"
	gender = MALE
	desc = "Эта здоровенная котлета выглядит ядовитой. Бип."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "roburger"
	filling_color = "#CCCCCC"
	volume = 120
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/nanomachines = 70, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("булочки" = 4, "листового салата" = 2, "илистой жижи" = 2)
	foodtype = GRAIN | GROSS
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/roburgerbig/get_ru_names()
	return alist(
		NOMINATIVE = "большой робобургер",
		GENITIVE = "большого робобургера",
		DATIVE = "большому робобургеру",
		ACCUSATIVE = "большой робобургер",
		INSTRUMENTAL = "большим робобургером",
		PREPOSITIONAL = "большом робобургере",
	)

/obj/item/reagent_containers/food/snacks/xenoburger
	name = "xenoburger"
	gender = MALE
	desc = "Едкий запах и привкус ереси."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "xburger"
	filling_color = "#43DE18"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1, /datum/reagent/xenomicrobes = 10)
	tastes = list("булочки" = 4, "кислоты" = 4)
	foodtype = GRAIN | MEAT | GROSS

/obj/item/reagent_containers/food/snacks/xenoburger/get_ru_names()
	return alist(
		NOMINATIVE = "ксенобургер",
		GENITIVE = "ксенобургера",
		DATIVE = "ксенобургеру",
		ACCUSATIVE = "ксенобургер",
		INSTRUMENTAL = "ксенобургером",
		PREPOSITIONAL = "ксенобургере",
	)

/obj/item/reagent_containers/food/snacks/clownburger
	name = "clown burger"
	gender = MALE
	desc = "У него какой-то потешный вкус..."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "clownburger"
	filling_color = "#FF00FF"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "банана" = 1, "магии" = 2)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/clownburger/get_ru_names()
	return alist(
		NOMINATIVE = "клоунский бургер",
		GENITIVE = "клоунского бургера",
		DATIVE = "клоунскому бургеру",
		ACCUSATIVE = "клоунский бургер",
		INSTRUMENTAL = "клоунским бургером",
		PREPOSITIONAL = "клоунском бургере",
	)

/obj/item/reagent_containers/food/snacks/mimeburger
	name = "mime burger"
	gender = MALE
	desc = "Его вкус не передать словами."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "mimeburger"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "тишины" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/mimeburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер мима",
		GENITIVE = "бургера мима",
		DATIVE = "бургеру мима",
		ACCUSATIVE = "бургер мима",
		INSTRUMENTAL = "бургером мима",
		PREPOSITIONAL = "бургере мима",
	)

/obj/item/reagent_containers/food/snacks/baseballburger
	name = "home run baseball burger"
	gender = MALE
	desc = "Он ещё тёплый. Отбивай!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "baseball"
	filling_color = "#CD853F"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/baseballburger/get_ru_names()
	return alist(
		NOMINATIVE = "бейсбольный бургер",
		GENITIVE = "бейсбольного бургера",
		DATIVE = "бейсбольному бургеру",
		ACCUSATIVE = "бейсбольный бургер",
		INSTRUMENTAL = "бейсбольным бургером",
		PREPOSITIONAL = "бейсбольном бургере",
	)

/obj/item/reagent_containers/food/snacks/spellburger
	name = "spell burger"
	gender = MALE
	desc = "Эй нат! Именно таков он на вкус."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "spellburger"
	filling_color = "#D505FF"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("булочки" = 4, "магии" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/spellburger/get_ru_names()
	return alist(
		NOMINATIVE = "колдовской бургер",
		GENITIVE = "колдовского бургера",
		DATIVE = "колдовскому бургеру",
		ACCUSATIVE = "колдовской бургер",
		INSTRUMENTAL = "колдовским бургером",
		PREPOSITIONAL = "колдовском бургере",
	)

/obj/item/reagent_containers/food/snacks/bigbiteburger
	name = "BigBite burger"
	gender = MALE
	desc = "Забудьте про Биг Мак. Вот оно, будущее!"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bigbiteburger"
	filling_color = "#E3D681"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("булочки" = 4, "мяса" = 2, "сыра" = 2, "диабета второго типа" = 10)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/bigbiteburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер \"Большой укус\"",
		GENITIVE = "бургера \"Большой укус\"",
		DATIVE = "бургеру \"Большой укус\"",
		ACCUSATIVE = "бургер \"Большой укус\"",
		INSTRUMENTAL = "бургером \"Большой укус\"",
		PREPOSITIONAL = "бургере \"Большой укус\"",
	)

/obj/item/reagent_containers/food/snacks/superbiteburger
	name = "SuperBite burger"
	gender = MALE
	desc = "Не бургер, а целая гора еды."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "superbiteburger"
	filling_color = "#CCA26A"
	bitesize = 7
	list_reagents = list(/datum/reagent/consumable/nutriment = 40, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("булочки" = 4, "мяса" = 2, "сыра" = 2, "диабета второго типа" = 10)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/superbiteburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер \"Суперукус\"",
		GENITIVE = "бургера \"Суперукус\"",
		DATIVE = "бургеру \"Суперукус\"",
		ACCUSATIVE = "бургер \"Суперукус\"",
		INSTRUMENTAL = "бургером \"Суперукус\"",
		PREPOSITIONAL = "бургере \"Суперукус\"",
	)

/obj/item/reagent_containers/food/snacks/jellyburger
	name = "jelly burger"
	gender = MALE
	desc = "Кулинарный изыск... наверное?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "jellyburger"
	filling_color = "#B572AB"
	bitesize = 3
	tastes = list("булочки" = 4, "желе" = 2)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/jellyburger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер с желе",
		GENITIVE = "бургера с желе",
		DATIVE = "бургеру с желе",
		ACCUSATIVE = "бургер с желе",
		INSTRUMENTAL = "бургером с желе",
		PREPOSITIONAL = "бургере с желе",
	)

/obj/item/reagent_containers/food/snacks/jellyburger/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/slimejelly = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	foodtype = GRAIN | TOXIC

/obj/item/reagent_containers/food/snacks/jellyburger/cherry
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/cherryjelly = 5, /datum/reagent/consumable/nutriment/vitamin = 1)

//////////////////////
//	Sandwiches		//
//////////////////////

/obj/item/reagent_containers/food/snacks/sandwich
	name = "sandwich"
	gender = MALE
	desc = "Мясо, сыр, хлеб и несколько листьев салата. Артур Дент был бы горд."
	icon_state = "sandwich"
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("мяса" = 2, "сыра" = 1, "хлеба" = 2, "листового салата" = 1)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sandwich/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич",
		GENITIVE = "сэндвича",
		DATIVE = "сэндвичу",
		ACCUSATIVE = "сэндвич",
		INSTRUMENTAL = "сэндвичем",
		PREPOSITIONAL = "сэндвиче",
	)

/obj/item/reagent_containers/food/snacks/toastedsandwich
	name = "toasted sandwich"
	gender = MALE
	desc = "Теперь бы ещё чего-нибудь острого."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "toastedsandwich"
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/carbon = 2)
	tastes = list("тоста" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/toastedsandwich/get_ru_names()
	return alist(
		NOMINATIVE = "поджаренный сэндвич",
		GENITIVE = "поджаренного сэндвича",
		DATIVE = "поджаренному сэндвичу",
		ACCUSATIVE = "поджаренный сэндвич",
		INSTRUMENTAL = "поджаренным сэндвичем",
		PREPOSITIONAL = "поджаренном сэндвиче",
	)

/obj/item/reagent_containers/food/snacks/grilledcheese
	name = "grilled cheese sandwich"
	gender = MALE
	desc = "Отлично сочетается с томатным супом."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "toastedsandwich"
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 1) //why make a regualr sandwhich when you can make grilled cheese, with this nutriment value?
	tastes = list("тоста" = 1, "поджаренного сыра" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/grilledcheese/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич с расплавленным сыром",
		GENITIVE = "сэндвича с расплавленным сыром",
		DATIVE = "сэндвичу с расплавленным сыром",
		ACCUSATIVE = "сэндвич с расплавленным сыром",
		INSTRUMENTAL = "сэндвичем с расплавленным сыром",
		PREPOSITIONAL = "сэндвиче с расплавленным сыром",
	)

/obj/item/reagent_containers/food/snacks/jellysandwich
	name = "jelly sandwich"
	gender = MALE
	desc = "Сюда бы ещё арахисовую пасту..."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "jellysandwich"
	trash = /obj/item/trash/plate
	filling_color = "#9E3A78"
	bitesize = 3
	tastes = list("тоста" = 1, "желе" = 1)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/jellysandwich/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич с джемом",
		GENITIVE = "сэндвича с джемом",
		DATIVE = "сэндвичу с джемом",
		ACCUSATIVE = "сэндвич с джемом",
		INSTRUMENTAL = "сэндвичем с джемом",
		PREPOSITIONAL = "сэндвиче с джемом",
	)

/obj/item/reagent_containers/food/snacks/jellysandwich/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/slimejelly = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtype = GRAIN | TOXIC

/obj/item/reagent_containers/food/snacks/jellysandwich/cherry
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/cherryjelly = 5, /datum/reagent/consumable/nutriment/vitamin = 2)

/obj/item/reagent_containers/food/snacks/notasandwich
	name = "not-a-sandwich"
	gender = MALE
	desc = "С ним явно что-то не так. Может, дело в усах?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "notasandwich"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("чего-то совершенно безобидного" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/notasandwich/get_ru_names()
	return alist(
		NOMINATIVE = "лжесэндвич",
		GENITIVE = "лжесэндвича",
		DATIVE = "лжесэндвичу",
		ACCUSATIVE = "лжесэндвич",
		INSTRUMENTAL = "лжесэндвичем",
		PREPOSITIONAL = "лжесэндвиче",
	)

/obj/item/reagent_containers/food/snacks/wrap
	name = "egg wrap"
	gender = MALE
	desc = "Предок сосиски в тесте."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "wrap"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("яйца" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/wrap/get_ru_names()
	return alist(
		NOMINATIVE = "яичный рулет",
		GENITIVE = "яичного рулета",
		DATIVE = "яичному рулету",
		ACCUSATIVE = "яичный рулет",
		INSTRUMENTAL = "яичным рулетом",
		PREPOSITIONAL = "яичном рулете",
	)
