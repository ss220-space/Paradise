
//////////////////////
//		Mexican		//
//////////////////////

/obj/item/reagent_containers/food/snacks/taco
	name = "taco"
	gender = MALE
	desc = "Так и просится в рот."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "taco"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("тако" = 4, "мяса" = 2, "сыра" = 2, "листового салата" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/taco/get_ru_names()
	return alist(
		NOMINATIVE = "тако",
		GENITIVE = "тако",
		DATIVE = "тако",
		ACCUSATIVE = "тако",
		INSTRUMENTAL = "тако",
		PREPOSITIONAL = "тако",
	)

/obj/item/reagent_containers/food/snacks/burrito
	name = "burrito"
	gender = MALE
	desc = "Мясо, фасоль, сыр и рис в лепёшке. Удобно есть руками."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "burrito"
	trash = /obj/item/trash/plate
	filling_color = "#A36A1F"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("тортильи" = 2, "мяса" = 3)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/burrito/get_ru_names()
	return alist(
		NOMINATIVE = "буррито",
		GENITIVE = "буррито",
		DATIVE = "буррито",
		ACCUSATIVE = "буррито",
		INSTRUMENTAL = "буррито",
		PREPOSITIONAL = "буррито",
	)

/obj/item/reagent_containers/food/snacks/chimichanga
	name = "chimichanga"
	gender = FEMALE
	desc = "Время съесть чертовски хорошую чимичангу."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chimichanga"
	trash = /obj/item/trash/plate
	filling_color = "#A36A1F"
	list_reagents = list(/datum/reagent/medicine/omnizine = 4, /datum/reagent/consumable/cheese = 2) //Deadpool reference. Deal with it.
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/chimichanga/get_ru_names()
	return alist(
		NOMINATIVE = "чимичанга",
		GENITIVE = "чимичанги",
		DATIVE = "чимичанге",
		ACCUSATIVE = "чимичангу",
		INSTRUMENTAL = "чимичангой",
		PREPOSITIONAL = "чимичанге",
	)

/obj/item/reagent_containers/food/snacks/enchiladas
	name = "enchiladas"
	gender = PLURAL
	desc = "Да здравствует Мексика!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "enchiladas"
	trash = /obj/item/trash/tray
	filling_color = "#A36A1F"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/capsaicin = 6)
	tastes = list("жгучего перца" = 1, "мяса" = 3, "сыра" = 1, "сметаны" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/enchiladas/get_ru_names()
	return alist(
		NOMINATIVE = "энчилады",
		GENITIVE = "энчилад",
		DATIVE = "энчиладам",
		ACCUSATIVE = "энчилады",
		INSTRUMENTAL = "энчиладами",
		PREPOSITIONAL = "энчиладах",
	)

/obj/item/reagent_containers/food/snacks/cornchips
	name = "corn chips"
	gender = PLURAL
	desc = "С сальсой ещё вкуснее. Оле!"
	icon_state = "chips"
	bitesize = 1
	trash = /obj/item/trash/chips
	filling_color = "#E8C31E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	foodtype = FRIED | GRAIN

/obj/item/reagent_containers/food/snacks/cornchips/get_ru_names()
	return alist(
		NOMINATIVE = "кукурузные чипсы",
		GENITIVE = "кукурузных чипсов",
		DATIVE = "кукурузным чипсам",
		ACCUSATIVE = "кукурузные чипсы",
		INSTRUMENTAL = "кукурузными чипсами",
		PREPOSITIONAL = "кукурузных чипсах",
	)

/obj/item/reagent_containers/food/snacks/tortilla
	name = "Tortilla"
	gender = FEMALE
	desc = "Аста ла виста, бэйби."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "tortilla"
	trash = /obj/item/trash/plate
	filling_color = "#E8C31E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("кукурузы" = 2)
	foodtype = FRIED | GRAIN

/obj/item/reagent_containers/food/snacks/tortilla/get_ru_names()
	return alist(
		NOMINATIVE = "тортилья",
		GENITIVE = "тортильи",
		DATIVE = "тортилье",
		ACCUSATIVE = "тортилью",
		INSTRUMENTAL = "тортильей",
		PREPOSITIONAL = "тортилье",
	)

/obj/item/reagent_containers/food/snacks/nachos
	name = "Nachos"
	gender = PLURAL
	desc = "Буэнос диас!"
	icon_state = "nachos"
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/plate
	filling_color = "#E8C31E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sodiumchloride = 1)
	tastes = list("кукурузы" = 2)
	bitesize = 3
	foodtype = FRIED | GRAIN

/obj/item/reagent_containers/food/snacks/nachos/get_ru_names()
	return alist(
		NOMINATIVE = "начос",
		GENITIVE = "начос",
		DATIVE = "начос",
		ACCUSATIVE = "начос",
		INSTRUMENTAL = "начос",
		PREPOSITIONAL = "начос",
	)

/obj/item/reagent_containers/food/snacks/cheesenachos
	name = "Cheese nachos"
	gender = PLURAL
	desc = "Привет из Мексики, теперь с сыром."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheesenachos"
	trash = /obj/item/trash/plate
	filling_color = "#f1d65c"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/sodiumchloride = 1)
	tastes = list("кукурузы" = 1, "сыра" = 2)
	bitesize = 4
	foodtype = FRIED | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/cheesenachos/get_ru_names()
	return alist(
		NOMINATIVE = "начос с сыром",
		GENITIVE = "начос с сыром",
		DATIVE = "начос с сыром",
		ACCUSATIVE = "начос с сыром",
		INSTRUMENTAL = "начос с сыром",
		PREPOSITIONAL = "начос с сыром",
	)

/obj/item/reagent_containers/food/snacks/cubannachos
	name = "Cuban nachos"
	gender = PLURAL
	desc = "Очень горячий привет!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cubannachos"
	trash = /obj/item/trash/plate
	filling_color = "#ec5c23"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/sodiumchloride = 1, /datum/reagent/consumable/capsaicin = 3, /datum/reagent/consumable/nutriment/plantmatter = 1)
	tastes = list("кукурузы" = 1, "перца чили" = 2)
	bitesize = 4
	foodtype = FRIED | GRAIN

/obj/item/reagent_containers/food/snacks/cubannachos/get_ru_names()
	return alist(
		NOMINATIVE = "начос по-кубински",
		GENITIVE = "начос по-кубински",
		DATIVE = "начос по-кубински",
		ACCUSATIVE = "начос по-кубински",
		INSTRUMENTAL = "начос по-кубински",
		PREPOSITIONAL = "начос по-кубински",
	)

/obj/item/reagent_containers/food/snacks/carneburrito
	name = "Carne de burrito asado"
	gender = MALE
	desc = "Классический буррито с добавкой жареного мяса."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "carneburrito"
	filling_color = "#69250b"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/soysauce = 1)
	tastes = list("кукурузы" = 1, "мяса" = 2, "фасоли" = 1)
	bitesize = 4
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/carneburrito/get_ru_names()
	return alist(
		NOMINATIVE = "буррито с жареным мясом",
		GENITIVE = "буррито с жареным мясом",
		DATIVE = "буррито с жареным мясом",
		ACCUSATIVE = "буррито с жареным мясом",
		INSTRUMENTAL = "буррито с жареным мясом",
		PREPOSITIONAL = "буррито с жареным мясом",
	)

/obj/item/reagent_containers/food/snacks/cheeseburrito
	name = "Cheese burrito"
	gender = MALE
	desc = "Сыр в тёплой лепёшке. Что тут ещё скажешь?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheeseburrito"
	filling_color = "#f1d65c"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/soysauce = 2)
	tastes = list("кукурузы" = 1, "фасоли" = 1, "сыра" = 2)
	bitesize = 4
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/cheeseburrito/get_ru_names()
	return alist(
		NOMINATIVE = "буррито с сыром",
		GENITIVE = "буррито с сыром",
		DATIVE = "буррито с сыром",
		ACCUSATIVE = "буррито с сыром",
		INSTRUMENTAL = "буррито с сыром",
		PREPOSITIONAL = "буррито с сыром",
	)

/obj/item/reagent_containers/food/snacks/plasmaburrito
	name = "Fuego Plasma Burrito"
	gender = MALE
	desc = "Очень остро, амиго!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "plasmaburrito"
	filling_color = "#f35a46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/plantmatter = 4, /datum/reagent/consumable/capsaicin = 4)
	tastes = list("кукурузы" = 1, "фасоли" = 1, "перца чили" = 2)
	bitesize = 4
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/plasmaburrito/get_ru_names()
	return alist(
		NOMINATIVE = "плазменный буррито",
		GENITIVE = "плазменного буррито",
		DATIVE = "плазменному буррито",
		ACCUSATIVE = "плазменный буррито",
		INSTRUMENTAL = "плазменным буррито",
		PREPOSITIONAL = "плазменном буррито",
	)

//////////////////////
//		Chinese		//
//////////////////////

/obj/item/reagent_containers/food/snacks/chinese/chowmein
	name = "chow mein"
	gender = FEMALE
	desc = "Интересно, что же туда положили?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chinese1"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/beans = 3, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 1)
	tastes = list("лапши" = 1, "овощей" = 1)
	foodtype = FRIED | VEGETABLES

/obj/item/reagent_containers/food/snacks/chinese/chowmein/get_ru_names()
	return alist(
		NOMINATIVE = "лапша чоу-мейн",
		GENITIVE = "лапши чоу-мейн",
		DATIVE = "лапше чоу-мейн",
		ACCUSATIVE = "лапшу чоу-мейн",
		INSTRUMENTAL = "лапшей чоу-мейн",
		PREPOSITIONAL = "лапше чоу-мейн",
	)

/obj/item/reagent_containers/food/snacks/chinese/sweetsourchickenball
	name = "sweet & sour chicken balls"
	gender = PLURAL
	desc = "Хочется верить, что курица как следует прожарилась."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chickenball"
	item_state = "chinese3"
	junkiness = 25
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 5)
	tastes = list("курицы" = 1, "сладости" = 1)
	foodtype = FRIED | MEAT

/obj/item/reagent_containers/food/snacks/chinese/sweetsourchickenball/get_ru_names()
	return alist(
		NOMINATIVE = "куриные шарики в кисло-сладком соусе",
		GENITIVE = "куриных шариков в кисло-сладком соусе",
		DATIVE = "куриным шарикам в кисло-сладком соусе",
		ACCUSATIVE = "куриные шарики в кисло-сладком соусе",
		INSTRUMENTAL = "куриными шариками в кисло-сладком соусе",
		PREPOSITIONAL = "куриных шариках в кисло-сладком соусе",
	)

/obj/item/reagent_containers/food/snacks/chinese/tao
	name = "Admiral Yamamoto carp"
	gender = MALE
	desc = "На вкус как курица."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chinese2"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/protein = 1, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 5)
	tastes = list("курицы" = 1)
	foodtype = FRIED | MEAT

/obj/item/reagent_containers/food/snacks/chinese/tao/get_ru_names()
	return alist(
		NOMINATIVE = "карп адмирала Ямамото",
		GENITIVE = "карпа адмирала Ямамото",
		DATIVE = "карпу адмирала Ямамото",
		ACCUSATIVE = "карп адмирала Ямамото",
		INSTRUMENTAL = "карпом адмирала Ямамото",
		PREPOSITIONAL = "карпе адмирала Ямамото",
	)

/obj/item/reagent_containers/food/snacks/chinese/newdles
	name = "chinese newdles"
	gender = FEMALE
	desc = "Свежая партия каждую неделю!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chinese3"
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 3)
	tastes = list("лапши" = 1)
	foodtype = FRIED | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/chinese/newdles/get_ru_names()
	return alist(
		NOMINATIVE = "китайская лапша",
		GENITIVE = "китайской лапши",
		DATIVE = "китайской лапше",
		ACCUSATIVE = "китайскую лапшу",
		INSTRUMENTAL = "китайской лапшей",
		PREPOSITIONAL = "китайской лапше",
	)

/obj/item/reagent_containers/food/snacks/chinese/rice
	name = "fried rice"
	gender = MALE
	desc = "Классика вне времени."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "chinese4"
	item_state = "chinese2"
	junkiness = 20
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/rice = 3, /datum/reagent/msg = 4, /datum/reagent/consumable/sugar = 1)
	tastes = list("риса" = 1)
	foodtype = FRIED | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/chinese/rice/get_ru_names()
	return alist(
		NOMINATIVE = "жареный рис",
		GENITIVE = "жареного риса",
		DATIVE = "жареному рису",
		ACCUSATIVE = "жареный рис",
		INSTRUMENTAL = "жареным рисом",
		PREPOSITIONAL = "жареном рисе",
	)

//////////////////////
//	Japanese		//
//////////////////////

/obj/item/reagent_containers/food/snacks/chawanmushi
	name = "chawanmushi"
	desc = "Яичный пудинг, способный примирить заклятых врагов. Для кошки, пожалуй, горячеват."
	icon_state = "chawanmushi"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#F0F2E4"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("заварного крема" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/chawanmushi/get_ru_names()
	return alist(
		NOMINATIVE = "тяван-муси",
		GENITIVE = "тяван-муси",
		DATIVE = "тяван-муси",
		ACCUSATIVE = "тяван-муси",
		INSTRUMENTAL = "тяван-муси",
		PREPOSITIONAL = "тяван-муси",
	)

/obj/item/reagent_containers/food/snacks/yakiimo
	name = "yaki imo"
	gender = MALE
	desc = "Сладкий картофель, запечённый целиком."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "yakiimo"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#8B1105"
	tastes = list("батата" = 1)
	foodtype = VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/yakiimo/get_ru_names()
	return alist(
		NOMINATIVE = "печёный батат",
		GENITIVE = "печёного батата",
		DATIVE = "печёному батату",
		ACCUSATIVE = "печёный батат",
		INSTRUMENTAL = "печёным бататом",
		PREPOSITIONAL = "печёном батате",
	)

//////////////////////
//	Middle Eastern	//
//////////////////////

/obj/item/reagent_containers/food/snacks/kabob
	name = "-kabob"
	gender = MALE
	icon_state = "kabob"
	desc = "Человеческое мясо на шампуре."
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/stack/rods
	filling_color = "#A85340"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/kabob/get_ru_names()
	return alist(
		NOMINATIVE = "шашлык из человечины",
		GENITIVE = "шашлыка из человечины",
		DATIVE = "шашлыку из человечины",
		ACCUSATIVE = "шашлык из человечины",
		INSTRUMENTAL = "шашлыком из человечины",
		PREPOSITIONAL = "шашлыке из человечины",
	)

/obj/item/reagent_containers/food/snacks/monkeykabob
	name = "meat-kabob"
	gender = MALE
	icon_state = "kabob"
	desc = "Аппетитное мясо на шампуре."
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/stack/rods
	filling_color = "#A85340"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/monkeykabob/get_ru_names()
	return alist(
		NOMINATIVE = "шашлык из обезьяны",
		GENITIVE = "шашлыка из обезьяны",
		DATIVE = "шашлыку из обезьяны",
		ACCUSATIVE = "шашлык из обезьяны",
		INSTRUMENTAL = "шашлыком из обезьяны",
		PREPOSITIONAL = "шашлыке из обезьяны",
	)

/obj/item/reagent_containers/food/snacks/tofukabob
	name = "tofu-kabob"
	gender = MALE
	icon_state = "kabob"
	desc = "Веганское мясо на шампуре."
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/stack/rods
	filling_color = "#FFFEE0"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/tofukabob/get_ru_names()
	return alist(
		NOMINATIVE = "шашлык из тофу",
		GENITIVE = "шашлыка из тофу",
		DATIVE = "шашлыку из тофу",
		ACCUSATIVE = "шашлык из тофу",
		INSTRUMENTAL = "шашлыком из тофу",
		PREPOSITIONAL = "шашлыке из тофу",
	)

//////////////////////////////////
//	North-Eastern Mediterranean	//
//////////////////////////////////

/obj/item/reagent_containers/food/snacks/shawarma
	name = "shawarma"
	gender = FEMALE
	desc = "Жареное мясо со свежими овощами. Про мясо лучше не спрашивать."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "shawarma"
	filling_color = "#c0720c"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/drink/tomatojuice = 4)
	tastes = list("мяса" = 3, "овощей" = 2, "помидора" = 1, "перца" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/shawarma/get_ru_names()
	return alist(
		NOMINATIVE = "шаверма",
		GENITIVE = "шавермы",
		DATIVE = "шаверме",
		ACCUSATIVE = "шаверму",
		INSTRUMENTAL = "шавермой",
		PREPOSITIONAL = "шаверме",
	)

/obj/item/reagent_containers/food/snacks/doner_cheese
	name = "cheese doner"
	gender = MALE
	desc = "Фирменное блюдо шефа: мясо с гриля и свежие овощи под тёплым сырным соусом."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "doner_cheese"
	filling_color = "#c0720c"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/drink/tomatojuice = 4)
	tastes = list("мяса" = 3, "сыра" = 2, "овощей" = 2, "помидора" = 1, "перца" = 1)
	foodtype = MEAT | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/doner_cheese/get_ru_names()
	return alist(
		NOMINATIVE = "донер с сыром",
		GENITIVE = "донера с сыром",
		DATIVE = "донеру с сыром",
		ACCUSATIVE = "донер с сыром",
		INSTRUMENTAL = "донером с сыром",
		PREPOSITIONAL = "донере с сыром",
	)

/obj/item/reagent_containers/food/snacks/doner_mushroom
	name = "mushroom doner"
	gender = MALE
	desc = "Мясо с гриля и свежие овощи. Среди начинки виднеются грибы."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "doner_mushroom"
	filling_color = "#c0720c"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/drink/tomatojuice = 4)
	tastes = list("мяса" = 3, "грибов" = 2, "овощей" = 2, "помидора" = 1, "перца" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/doner_mushroom/get_ru_names()
	return alist(
		NOMINATIVE = "донер с грибами",
		GENITIVE = "донера с грибами",
		DATIVE = "донеру с грибами",
		ACCUSATIVE = "донер с грибами",
		INSTRUMENTAL = "донером с грибами",
		PREPOSITIONAL = "донере с грибами",
	)

/obj/item/reagent_containers/food/snacks/doner_vegan
	name = "vegan doner"
	gender = MALE
	desc = "Свежие овощи в длинном рулете. Никакого мяса!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "doner_vegan"
	filling_color = "#c0720c"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/plantmatter = 4, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/drink/tomatojuice = 8)
	tastes = list("овощей" = 2, "помидора" = 1, "перца" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/doner_vegan/get_ru_names()
	return alist(
		NOMINATIVE = "овощной донер",
		GENITIVE = "овощного донера",
		DATIVE = "овощному донеру",
		ACCUSATIVE = "овощной донер",
		INSTRUMENTAL = "овощным донером",
		PREPOSITIONAL = "овощном донере",
	)

//////////////////////////////////
//		North Mediterranean	//
//////////////////////////////////

/obj/item/reagent_containers/food/snacks/risotto
	name = "Risotto"
	desc = "Предложение, от которого всё-таки можно отказаться."
	icon_state = "risotto"
	filling_color = "#cfae89"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/ethanol/wine = 5)
	tastes = list("сыра" = 1, "риса" = 2, "вина" = 1)
	bitesize = 3
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/risotto/get_ru_names()
	return alist(
		NOMINATIVE = "ризотто",
		GENITIVE = "ризотто",
		DATIVE = "ризотто",
		ACCUSATIVE = "ризотто",
		INSTRUMENTAL = "ризотто",
		PREPOSITIONAL = "ризотто",
	)

/obj/item/reagent_containers/food/snacks/bruschetta
	name = "Bruschetta"
	gender = FEMALE
	desc = "Поджаренный хлеб с начинкой."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "bruschetta"
	trash = /obj/item/trash/plate
	filling_color = "#a30e0e"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/drink/tomatojuice = 2, /datum/reagent/consumable/garlic = 1, /datum/reagent/consumable/sodiumchloride = 1)
	tastes = list("хлеба" = 1, "помидора" = 2, "чеснока" = 1, "сыра" = 1)
	bitesize = 4
	foodtype = DAIRY | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/bruschetta/get_ru_names()
	return alist(
		NOMINATIVE = "брускетта",
		GENITIVE = "брускетты",
		DATIVE = "брускетте",
		ACCUSATIVE = "брускетту",
		INSTRUMENTAL = "брускеттой",
		PREPOSITIONAL = "брускетте",
	)

/obj/item/reagent_containers/food/snacks/quiche
	name = "Quiche"
	gender = MALE
	desc = "От одного кусочка чувствуешь себя умнее. Поделитесь с менее развитыми формами жизни."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "quiche"
	trash = /obj/item/trash/plate
	filling_color = "#cfae89"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/plantmatter = 2, /datum/reagent/consumable/drink/tomatojuice = 2, /datum/reagent/consumable/garlic = 1)
	tastes = list("сыра" = 1, "помидора" = 1, "чеснока" = 1, "яйца" = 1)
	bitesize = 4
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/quiche/get_ru_names()
	return alist(
		NOMINATIVE = "киш",
		GENITIVE = "киша",
		DATIVE = "кишу",
		ACCUSATIVE = "киш",
		INSTRUMENTAL = "кишом",
		PREPOSITIONAL = "кише",
	)
