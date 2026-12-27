
//////////////////////
//		Breads		//
//////////////////////

/obj/item/reagent_containers/food/snacks/sliceable/bread/meat
	name = "meatbread loaf"
	gender = MALE
	desc = "Основа рациона всякого уважающего себя джентльмена."
	icon_state = "meatbread"
	slice_path = /obj/item/reagent_containers/food/snacks/meatbreadslice
	slices_num = 5
	filling_color = "#FF7575"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 20, /datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("хлеба" = 10, "мяса" = 10)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/sliceable/bread/meat/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб с мясом",
		GENITIVE = "хлеба с мясом",
		DATIVE = "хлебу с мясом",
		ACCUSATIVE = "хлеб с мясом",
		INSTRUMENTAL = "хлебом с мясом",
		PREPOSITIONAL = "хлебе с мясом",
	)

/obj/item/reagent_containers/food/snacks/meatbreadslice
	name = "meatbread slice"
	gender = MALE
	desc = "Ломтик мясного хлеба с румяной корочкой."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "meatbreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#FF7575"
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/meatbreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба с мясом",
		GENITIVE = "ломтика хлеба с мясом",
		DATIVE = "ломтику хлеба с мясом",
		ACCUSATIVE = "ломтик хлеба с мясом",
		INSTRUMENTAL = "ломтиком хлеба с мясом",
		PREPOSITIONAL = "ломтике хлеба с мясом",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread/xeno
	name = "xenomeatbread loaf"
	gender = MALE
	desc = "Хлеб для уважающего себя джентльмена с еретическими вкусами."
	icon_state = "xenomeatbread"
	slice_path = /obj/item/reagent_containers/food/snacks/xenomeatbreadslice
	slices_num = 5
	filling_color = "#8AFF75"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 20, /datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("хлеба" = 10, "кислоты" = 10)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/sliceable/bread/xeno/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб с ксеномясом",
		GENITIVE = "хлеба с ксеномясом",
		DATIVE = "хлебу с ксеномясом",
		ACCUSATIVE = "хлеб с ксеномясом",
		INSTRUMENTAL = "хлебом с ксеномясом",
		PREPOSITIONAL = "хлебе с ксеномясом",
	)

/obj/item/reagent_containers/food/snacks/xenomeatbreadslice
	name = "xenomeatbread slice"
	gender = MALE
	desc = "Сытно, вкусно и откровенно еретично."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "xenobreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#8AFF75"
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/xenomeatbreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба с ксеномясом",
		GENITIVE = "ломтика хлеба с ксеномясом",
		DATIVE = "ломтику хлеба с ксеномясом",
		ACCUSATIVE = "ломтик хлеба с ксеномясом",
		INSTRUMENTAL = "ломтиком хлеба с ксеномясом",
		PREPOSITIONAL = "ломтике хлеба с ксеномясом",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread/spider
	name = "spider meat loaf"
	gender = MALE
	desc = "Зелёный цвет этого хлеба с паучатиной почему-то совсем не успокаивает."
	icon_state = "spidermeatbread"
	slice_path = /obj/item/reagent_containers/food/snacks/spidermeatbreadslice
	slices_num = 5
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 20, /datum/reagent/consumable/nutriment = 10, /datum/reagent/toxin = 15, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("хлеба" = 10, "паутины" = 5)
	foodtype = GRAIN | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/sliceable/bread/spider/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб с мясом паука",
		GENITIVE = "хлеба с мясом паука",
		DATIVE = "хлебу с мясом паука",
		ACCUSATIVE = "хлеб с мясом паука",
		INSTRUMENTAL = "хлебом с мясом паука",
		PREPOSITIONAL = "хлебе с мясом паука",
	)

/obj/item/reagent_containers/food/snacks/spidermeatbreadslice
	name = "spider meat bread slice"
	gender = MALE
	desc = "Ломтик хлеба с мясом твари, которая, вероятно, и сейчас желает вам смерти."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "xenobreadslice"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/toxin = 2)
	foodtype = GRAIN | MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/spidermeatbreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба с мясом паука",
		GENITIVE = "ломтика хлеба с мясом паука",
		DATIVE = "ломтику хлеба с мясом паука",
		ACCUSATIVE = "ломтик хлеба с мясом паука",
		INSTRUMENTAL = "ломтиком хлеба с мясом паука",
		PREPOSITIONAL = "ломтике хлеба с мясом паука",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread/banana
	name = "banana-nut bread"
	gender = MALE
	desc = "Сладкая, ароматная и очень сытная буханка."
	icon_state = "bananabread"
	slice_path = /obj/item/reagent_containers/food/snacks/bananabreadslice
	slices_num = 5
	filling_color = "#EDE5AD"
	list_reagents = list(/datum/reagent/consumable/drink/banana = 20, /datum/reagent/consumable/nutriment = 20)
	tastes = list("хлеба" = 10)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/sliceable/bread/banana/get_ru_names()
	return alist(
		NOMINATIVE = "банановый хлеб с орехами",
		GENITIVE = "бананового хлеба с орехами",
		DATIVE = "банановому хлебу с орехами",
		ACCUSATIVE = "банановый хлеб с орехами",
		INSTRUMENTAL = "банановым хлебом с орехами",
		PREPOSITIONAL = "банановом хлебе с орехами",
	)

/obj/item/reagent_containers/food/snacks/bananabreadslice
	name = "banana-nut bread slice"
	gender = MALE
	desc = "Ломтик сладкого хлеба с бананами и орехами."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "bananabreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#EDE5AD"
	tastes = list("хлеба" = 10)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/bananabreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик бананового хлеба",
		GENITIVE = "ломтика бананового хлеба",
		DATIVE = "ломтику бананового хлеба",
		ACCUSATIVE = "ломтик бананового хлеба",
		INSTRUMENTAL = "ломтиком бананового хлеба",
		PREPOSITIONAL = "ломтике бананового хлеба",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread/tofu
	name = "tofubread"
	gender = MALE
	desc = "Как мясной хлеб, только для вегетарианцев. Сверхспособности не гарантированы."
	icon_state = "Like meatbread but for vegetarians. Not guaranteed to give superpowers."
	icon_state = "tofubread"
	slice_path = /obj/item/reagent_containers/food/snacks/tofubreadslice
	slices_num = 5
	filling_color = "#F7FFE0"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("хлеба" = 10, "тофу" = 10)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/sliceable/bread/tofu/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб с тофу",
		GENITIVE = "хлеба с тофу",
		DATIVE = "хлебу с тофу",
		ACCUSATIVE = "хлеб с тофу",
		INSTRUMENTAL = "хлебом с тофу",
		PREPOSITIONAL = "хлебе с тофу",
	)

/obj/item/reagent_containers/food/snacks/tofubreadslice
	name = "tofubread slice"
	gender = MALE
	desc = "Ломтик вегетарианского хлеба с тофу."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "tofubreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#F7FFE0"
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/tofubreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба с тофу",
		GENITIVE = "ломтика хлеба с тофу",
		DATIVE = "ломтику хлеба с тофу",
		ACCUSATIVE = "ломтик хлеба с тофу",
		INSTRUMENTAL = "ломтиком хлеба с тофу",
		PREPOSITIONAL = "ломтике хлеба с тофу",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread
	name = "bread"
	gender = FEMALE
	desc = "Обычный хлеб по старинному земному рецепту."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bread"
	slice_path = /obj/item/reagent_containers/food/snacks/breadslice
	slices_num = 6
	filling_color = "#FFE396"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10)
	tastes = list("хлеба" = 10)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/bread/get_ru_names()
	return alist(
		NOMINATIVE = "буханка хлеба",
		GENITIVE = "буханки хлеба",
		DATIVE = "буханке хлеба",
		ACCUSATIVE = "буханку хлеба",
		INSTRUMENTAL = "буханкой хлеба",
		PREPOSITIONAL = "буханке хлеба",
	)

/obj/item/reagent_containers/food/snacks/sliceable/bread/on_teleported()
	if(length(GLOB.bread_monsters) < GLOB.bread_monsters_maxcap)
		new /mob/living/simple_animal/hostile/bread_monster(get_turf(src))
		qdel(src)
	return

/obj/item/reagent_containers/food/snacks/breadslice
	name = "bread slice"
	gender = MALE
	desc = "Ломтик со вкусом дома."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "breadslice"
	trash = /obj/item/trash/plate
	filling_color = "#D27332"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/bread = 5)
	tastes = list("хлеба" = 10)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/breadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба",
		GENITIVE = "ломтика хлеба",
		DATIVE = "ломтику хлеба",
		ACCUSATIVE = "ломтик хлеба",
		INSTRUMENTAL = "ломтиком хлеба",
		PREPOSITIONAL = "ломтике хлеба",
	)

/obj/item/reagent_containers/food/snacks/breadslice/stale
	name = "stale bread"
	desc = "Похоже, ваши похитители позаботились о вашем питании."
	trash = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/bread = 5)

/obj/item/reagent_containers/food/snacks/breadslice/stale/get_ru_names()
	return alist(
		NOMINATIVE = "чёрствый хлеб",
		GENITIVE = "чёрствого хлеба",
		DATIVE = "чёрствому хлебу",
		ACCUSATIVE = "чёрствый хлеб",
		INSTRUMENTAL = "чёрствым хлебом",
		PREPOSITIONAL = "чёрством хлебе",
	)

/obj/item/reagent_containers/food/snacks/breadslice/moldy
	name = "moldy bread"
	trash = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/bread = 5, /datum/reagent/fungus = 1)

/obj/item/reagent_containers/food/snacks/breadslice/moldy/get_ru_names()
	return alist(
			NOMINATIVE = "заплесневелый хлеб",
			GENITIVE = "заплесневелого хлеба",
			DATIVE = "заплесневелому хлебу",
			ACCUSATIVE = "заплесневелый хлеб",
			INSTRUMENTAL = "заплесневелым хлебом",
			PREPOSITIONAL = "заплесневелом хлебе",
		)

/obj/item/reagent_containers/food/snacks/breadslice/burned
	name = "burned bread slice"
	desc = "Обуглившаяся корочка выглядит не слишком съедобной."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/bread = 5, /datum/reagent/questionmark = 2)
	tastes = list("хлеба" = 10)
	foodtype = GRAIN | TOXIC

/obj/item/reagent_containers/food/snacks/breadslice/burned/get_ru_names()
	return alist(
		NOMINATIVE = "подгоревший ломтик хлеба",
		GENITIVE = "подгоревшего ломтика хлеба",
		DATIVE = "подгоревшему ломтику хлеба",
		ACCUSATIVE = "подгоревший ломтик хлеба",
		INSTRUMENTAL = "подгоревшим ломтиком хлеба",
		PREPOSITIONAL = "подгоревшем ломтике хлеба",
	)

/obj/item/reagent_containers/food/snacks/sliceable/creamcheesebread
	name = "cream cheese bread"
	gender = MALE
	desc = "Нежный сырный хлеб. Пальчики оближешь!"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "creamcheesebread"
	slice_path = /obj/item/reagent_containers/food/snacks/creamcheesebreadslice
	slices_num = 5
	filling_color = "#FFF896"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("хлеба" = 10, "сыра" = 10)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/creamcheesebread/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб со сливочным сыром",
		GENITIVE = "хлеба со сливочным сыром",
		DATIVE = "хлебу со сливочным сыром",
		ACCUSATIVE = "хлеб со сливочным сыром",
		INSTRUMENTAL = "хлебом со сливочным сыром",
		PREPOSITIONAL = "хлебе со сливочным сыром",
	)

/obj/item/reagent_containers/food/snacks/creamcheesebreadslice
	name = "cream cheese bread slice"
	gender = MALE
	desc = "Ломтик мягкого хлеба с нежным сыром."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "creamcheesebreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#FFF896"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("хлеба" = 10, "сыра" = 10)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/creamcheesebreadslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик хлеба со сливочным сыром",
		GENITIVE = "ломтика хлеба со сливочным сыром",
		DATIVE = "ломтику хлеба со сливочным сыром",
		ACCUSATIVE = "ломтик хлеба со сливочным сыром",
		INSTRUMENTAL = "ломтиком хлеба со сливочным сыром",
		PREPOSITIONAL = "ломтике хлеба со сливочным сыром",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/bun
	name = "bun"
	gender = FEMALE
	desc = "Основа любого приличного бургера."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "bun"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	tastes = list("булочки" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/bun/get_ru_names()
	return alist(
		NOMINATIVE = "булочка",
		GENITIVE = "булочки",
		DATIVE = "булочке",
		ACCUSATIVE = "булочку",
		INSTRUMENTAL = "булочкой",
		PREPOSITIONAL = "булочке",
	)

/obj/item/reagent_containers/food/snacks/bunbun
	name = "Bun Bun"
	gender = FEMALE
	desc = "Маленькая хлебная обезьянка, сложенная из двух булочек для бургеров."
	icon_state = "bunbun"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("булочки" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/bunbun/get_ru_names()
	return alist(
		NOMINATIVE = "обезьянка из булочек",
		GENITIVE = "обезьянки из булочек",
		DATIVE = "обезьянке из булочек",
		ACCUSATIVE = "обезьянку из булочек",
		INSTRUMENTAL = "обезьянкой из булочек",
		PREPOSITIONAL = "обезьянке из булочек",
	)

/obj/item/reagent_containers/food/snacks/flatbread
	name = "flatbread"
	gender = FEMALE
	desc = "Пресная, но сытная."
	w_class = WEIGHT_CLASS_NORMAL
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "flatbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("хлеба" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/flatbread/get_ru_names()
	return alist(
		NOMINATIVE = "лепёшка",
		GENITIVE = "лепёшки",
		DATIVE = "лепёшке",
		ACCUSATIVE = "лепёшку",
		INSTRUMENTAL = "лепёшкой",
		PREPOSITIONAL = "лепёшке",
	)

/obj/item/reagent_containers/food/snacks/baguette
	name = "baguette"
	desc = "Приятного аппетита!"
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "baguette"
	item_state = "baguette"
	filling_color = "#E3D796"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("хлеба" = 2)
	foodtype = GRAIN
	slot_flags = ITEM_SLOT_BELT

/obj/item/reagent_containers/food/snacks/baguette/get_ru_names()
	return alist(
		NOMINATIVE = "багет",
		GENITIVE = "багета",
		DATIVE = "багету",
		ACCUSATIVE = "багет",
		INSTRUMENTAL = "багетом",
		PREPOSITIONAL = "багете",
	)

/obj/item/reagent_containers/food/snacks/baguette/combat
	sharp = TRUE
	force = 20

/obj/item/reagent_containers/food/snacks/baguette/combat/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parryable_attack_types = ALL_ATTACK_TYPES)

/obj/item/reagent_containers/food/snacks/twobread
	name = "two bread"
	gender = MALE
	desc = "Горчит и отдаёт вином."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "twobread"
	filling_color = "#DBCC9A"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("хлеба" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/twobread/get_ru_names()
	return alist(
		NOMINATIVE = "двойной хлеб",
		GENITIVE = "двойного хлеба",
		DATIVE = "двойному хлебу",
		ACCUSATIVE = "двойной хлеб",
		INSTRUMENTAL = "двойным хлебом",
		PREPOSITIONAL = "двойном хлебе",
	)

/obj/item/reagent_containers/food/snacks/toast
	name = "toast"
	gender = MALE
	desc = "Отлично подрумяненный ломтик хлеба."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "toast"
	filling_color = "#B2580E"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	tastes = list("тоста" = 2)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/toast/get_ru_names()
	return alist(
		NOMINATIVE = "тост",
		GENITIVE = "тоста",
		DATIVE = "тосту",
		ACCUSATIVE = "тост",
		INSTRUMENTAL = "тостом",
		PREPOSITIONAL = "тосте",
	)

/obj/item/reagent_containers/food/snacks/jelliedtoast
	name = "jellied toast"
	gender = MALE
	desc = "Ломтик хлеба, щедро намазанный джемом."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "jellytoast"
	trash = /obj/item/trash/plate
	filling_color = "#B572AB"
	bitesize = 3
	tastes = list("тоста" = 1, "желе" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/jelliedtoast/get_ru_names()
	return alist(
		NOMINATIVE = "тост с джемом",
		GENITIVE = "тоста с джемом",
		DATIVE = "тосту с джемом",
		ACCUSATIVE = "тост с джемом",
		INSTRUMENTAL = "тостом с джемом",
		PREPOSITIONAL = "тосте с джемом",
	)

/obj/item/reagent_containers/food/snacks/jelliedtoast/cherry
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/cherryjelly = 5, /datum/reagent/consumable/nutriment/vitamin = 2)

/obj/item/reagent_containers/food/snacks/jelliedtoast/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/slimejelly = 5, /datum/reagent/consumable/nutriment/vitamin = 2)

/obj/item/reagent_containers/food/snacks/rofflewaffles
	name = "roffle waffles"
	gender = PLURAL
	desc = "Фирменные вафли компании Roffle Co."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "rofflewaffles"
	trash = /obj/item/trash/waffles
	filling_color = "#FF00F7"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/psilocybin = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("вафли" = 1, "грибов" = 1)
	foodtype = GRAIN | SUGAR | VEGETABLES

/obj/item/reagent_containers/food/snacks/rofflewaffles/get_ru_names()
	return alist(
		NOMINATIVE = "вафли \"Роффл\"",
		GENITIVE = "вафель \"Роффл\"",
		DATIVE = "вафлям \"Роффл\"",
		ACCUSATIVE = "вафли \"Роффл\"",
		INSTRUMENTAL = "вафлями \"Роффл\"",
		PREPOSITIONAL = "вафлях \"Роффл\"",
	)

/obj/item/reagent_containers/food/snacks/waffles
	name = "waffles"
	gender = PLURAL
	desc = "М-м-м, вафли."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "waffles"
	trash = /obj/item/trash/waffles
	filling_color = "#E6DEB5"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/waffles/get_ru_names()
	return alist(
		NOMINATIVE = "вафли",
		GENITIVE = "вафель",
		DATIVE = "вафлям",
		ACCUSATIVE = "вафли",
		INSTRUMENTAL = "вафлями",
		PREPOSITIONAL = "вафлях",
	)
