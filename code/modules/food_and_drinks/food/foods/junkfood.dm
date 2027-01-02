
//////////////////////
//		Vendor		//
//////////////////////

/obj/item/reagent_containers/food/snacks/chips
	name = "chips"
	gender = FEMALE
	desc = "Фирменные чипсы коммандера Райкера."
	icon_state = "chips"
	bitesize = 1
	trash = /obj/item/trash/chips
	filling_color = "#E8C31E"
	junkiness = 20
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sodiumchloride = 1, /datum/reagent/consumable/sugar = 2)
	tastes = list("картофельных чипсов" = 1)
	foodtype = JUNKFOOD | FRIED

/obj/item/reagent_containers/food/snacks/chips/get_ru_names()
	return alist(
		NOMINATIVE = "пачка чипсов",
		GENITIVE = "пачки чипсов",
		DATIVE = "пачке чипсов",
		ACCUSATIVE = "пачку чипсов",
		INSTRUMENTAL = "пачкой чипсов",
		PREPOSITIONAL = "пачке чипсов",
	)

/obj/item/reagent_containers/food/snacks/sosjerky
	name = "Scaredy's Private Reserve Beef Jerky"
	gender = FEMALE
	icon_state = "sosjerky"
	desc = "Вяленое мясо лучших космических коров."
	trash = /obj/item/trash/sosjerky
	filling_color = "#631212"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("жёсткой говядины" = 1)
	foodtype = JUNKFOOD | MEAT

/obj/item/reagent_containers/food/snacks/sosjerky/get_ru_names()
	return alist(
		NOMINATIVE = "вяленая говядина \"Особый запас\"",
		GENITIVE = "вяленой говядины \"Особый запас\"",
		DATIVE = "вяленой говядине \"Особый запас\"",
		ACCUSATIVE = "вяленую говядину \"Особый запас\"",
		INSTRUMENTAL = "вяленой говядиной \"Особый запас\"",
		PREPOSITIONAL = "вяленой говядине \"Особый запас\"",
	)

/obj/item/reagent_containers/food/snacks/pistachios
	name = "pistachios"
	gender = PLURAL
	icon_state = "pistachios"
	desc = "Горсть солёных фисташек. Вполне законный выбор..."
	trash = /obj/item/trash/pistachios
	filling_color = "#BAD145"
	junkiness = 20
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/sodiumchloride = 1, /datum/reagent/consumable/sugar = 2)
	tastes = list("фисташек" = 1)
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/pistachios/get_ru_names()
	return alist(
		NOMINATIVE = "солёные фисташки",
		GENITIVE = "солёных фисташек",
		DATIVE = "солёным фисташкам",
		ACCUSATIVE = "солёные фисташки",
		INSTRUMENTAL = "солёными фисташками",
		PREPOSITIONAL = "солёных фисташках",
	)

/obj/item/reagent_containers/food/snacks/no_raisin
	name = "raisins 1984"
	icon_state = "1984_raisins"
	desc = "Пачка сухого изюма производства \"DonkCo\". Слоган на упаковке гласит: \"Вы любите этот вкус. Вы всегда любили его. Даже не пытайтесь думать иначе\"."
	trash = /obj/item/trash/raisins
	filling_color = "#343834"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/sugar = 2)
	tastes = list("вяленого изюма" = 1)
	foodtype = JUNKFOOD | FRUIT

/obj/item/reagent_containers/food/snacks/no_raisin/get_ru_names()
	return alist(
		NOMINATIVE = "изюм \"1984\"",
		GENITIVE = "изюма \"1984\"",
		DATIVE = "изюму \"1984\"",
		ACCUSATIVE = "изюм \"1984\"",
		INSTRUMENTAL = "изюмом \"1984\"",
		PREPOSITIONAL = "изюме \"1984\""
	)

/obj/item/reagent_containers/food/snacks/spacetwinkie
	name = "Space Twinkie"
	gender = MALE
	icon_state = "space_twinkie"
	desc = "Гарантированно переживёт Вас."
	trash = /obj/item/trash/spacetwinkie
	filling_color = "#FFE591"
	junkiness = 25
	list_reagents = list(/datum/reagent/consumable/sugar = 4)
	tastes = list("бисквитных пирожных" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/spacetwinkie/get_ru_names()
	return alist(
		NOMINATIVE = "космический твинки",
		GENITIVE = "космического твинки",
		DATIVE = "космическому твинки",
		ACCUSATIVE = "космический твинки",
		INSTRUMENTAL = "космическим твинки",
		PREPOSITIONAL = "космическом твинки",
	)

/obj/item/reagent_containers/food/snacks/cheesiehonkers
	name = "Cheesie Honkers"
	gender = PLURAL
	icon_state = "cheesie_honkers"
	desc = "Маленькие сырные закуски. Хонк во рту обеспечен."
	trash = /obj/item/trash/cheesie
	filling_color = "#FFA305"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/fake_cheese = 2, /datum/reagent/consumable/sugar = 3)
	tastes = list("сыра" = 1, "картофельных чипсов" = 2)
	foodtype = JUNKFOOD | DAIRY

/obj/item/reagent_containers/food/snacks/cheesiehonkers/get_ru_names()
	return alist(
		NOMINATIVE = "сырные хонкеры",
		GENITIVE = "сырных хонкеров",
		DATIVE = "сырным хонкерам",
		ACCUSATIVE = "сырные хонкеры",
		INSTRUMENTAL = "сырными хонкерами",
		PREPOSITIONAL = "сырных хонкерах",
	)

/obj/item/reagent_containers/food/snacks/syndicake
	name = "Syndi-Cakes"
	gender = MALE
	icon_state = "syndi_cakes"
	desc = "Такой сочный кекс даже ядерный взрыв не испортит."
	filling_color = "#FF5D05"
	trash = /obj/item/trash/syndi_cakes
	bitesize = 3
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/medicine/salglu_solution = 5)
	tastes = list("сладости" = 3, "торта" = 1)
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/syndicake/get_ru_names()
	return alist(
		NOMINATIVE = "синди-кекс",
		GENITIVE = "синди-кекса",
		DATIVE = "синди-кексу",
		ACCUSATIVE = "синди-кекс",
		INSTRUMENTAL = "синди-кексом",
		PREPOSITIONAL = "синди-кексе",
	)

/obj/item/reagent_containers/food/snacks/tastybread
	name = "bread tube"
	gender = MALE
	desc = "Тягучий и на удивление вкусный хлеб прямо из тюбика."
	icon_state = "tastybread"
	trash = /obj/item/trash/tastybread
	filling_color = "#A66829"
	junkiness = 20
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/sugar = 2)
	tastes = list("хлеба" = 1)
	foodtype = JUNKFOOD | GRAIN

/obj/item/reagent_containers/food/snacks/tastybread/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб в тюбике",
		GENITIVE = "хлеба в тюбике",
		DATIVE = "хлебу в тюбике",
		ACCUSATIVE = "хлеб в тюбике",
		INSTRUMENTAL = "хлебом в тюбике",
		PREPOSITIONAL = "хлебе в тюбике",
	)

/obj/item/reagent_containers/food/snacks/doshik
	name = "Doshi Co"
	gender = FEMALE
	desc = "Знаменитая лапша быстрого приготовления. Откроешь упаковку — и уже заварилась!"
	icon_state = "doshik"
	trash = /obj/item/trash/doshik
	filling_color = "#d1a62f"
	junkiness = 20
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3)
	tastes = list("лапши быстрого приготовления" = 1, "удовольствия" = 1)
	foodtype = JUNKFOOD | MEAT
	opened = FALSE

/obj/item/reagent_containers/food/snacks/doshik/get_ru_names()
	return alist(
		NOMINATIVE = "лапша \"Доши Ко\"",
		GENITIVE = "лапши \"Доши Ко\"",
		DATIVE = "лапше \"Доши Ко\"",
		ACCUSATIVE = "лапшу \"Доши Ко\"",
		INSTRUMENTAL = "лапшей \"Доши Ко\"",
		PREPOSITIONAL = "лапше \"Доши Ко\"",
	)

/obj/item/reagent_containers/food/snacks/doshik_spicy
	name = "Doshi Co Special"
	gender = FEMALE
	desc = "Та самая мгновенно заваривающаяся лапша, только с острыми специями."
	icon_state = "doshikspicy"
	trash = /obj/item/trash/doshik
	filling_color = "#d16a2f"
	junkiness = 20
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/capsaicin = 5)
	tastes = list("лапши быстрого приготовления" = 1, "боли" = 1, "удовольствия" = 1)
	foodtype = JUNKFOOD | MEAT
	opened = FALSE

/obj/item/reagent_containers/food/snacks/doshik_spicy/get_ru_names()
	return alist(
		NOMINATIVE = "острая лапша \"Доши Ко\"",
		GENITIVE = "острой лапши \"Доши Ко\"",
		DATIVE = "острой лапше \"Доши Ко\"",
		ACCUSATIVE = "острую лапшу \"Доши Ко\"",
		INSTRUMENTAL = "острой лапшей \"Доши Ко\"",
		PREPOSITIONAL = "острой лапше \"Доши Ко\"",
	)

//////////////////////
//		Homemade	//
//////////////////////

/obj/item/reagent_containers/food/snacks/sosjerky/healthy
	name = "homemade beef jerky"
	desc = "Вяленое вручную мясо лучших космических коров."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	junkiness = 0
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/sosjerky/healthy/get_ru_names()
	return alist(
		NOMINATIVE = "домашняя вяленая говядина",
		GENITIVE = "домашней вяленой говядины",
		DATIVE = "домашней вяленой говядине",
		ACCUSATIVE = "домашнюю вяленую говядину",
		INSTRUMENTAL = "домашней вяленой говядиной",
		PREPOSITIONAL = "домашней вяленой говядине",
	)

/obj/item/reagent_containers/food/snacks/no_raisin/healthy
	name = "homemade raisins"
	gender = MALE
	desc = "Изюм домашней сушки. Лучший в космосе."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	junkiness = 0
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/no_raisin/healthy/get_ru_names()
	return alist(
		NOMINATIVE = "домашний изюм",
		GENITIVE = "домашнего изюма",
		DATIVE = "домашнему изюму",
		ACCUSATIVE = "домашний изюм",
		INSTRUMENTAL = "домашним изюмом",
		PREPOSITIONAL = "домашнем изюме",
	)
