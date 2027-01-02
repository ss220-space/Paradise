

// ***********************************************************
// Candy! Delicious and sugary candy!
// Separated for organization and such
// ***********************************************************

//Candy / Candy Ingredients
//Subclass so we can pass on values
/obj/item/reagent_containers/food/snacks/candy
	name = "generic candy"
	gender = FEMALE
	desc = "Конфета-заглушка. В игре её быть не должно."
	icon = 'icons/obj/food/candy.dmi'
	icon_state = "candy"
	tastes = list("конфет" = 1)
	foodtype = SUGAR

/obj/item/reagent_containers/food/snacks/candy/get_ru_names()
	return alist(
		NOMINATIVE = "конфета",
		GENITIVE = "конфеты",
		DATIVE = "конфете",
		ACCUSATIVE = "конфету",
		INSTRUMENTAL = "конфетой",
		PREPOSITIONAL = "конфете",
	)

// ***********************************************************
// Candy Ingredients / Flavorings / Byproduct
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/caramel
	name = "caramel"
	desc = "Плотная тягучая карамель, которая тает во рту."
	icon_state = "caramel"
	filling_color = "#DB944D"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 2, /datum/reagent/consumable/sugar = 2)

/obj/item/reagent_containers/food/snacks/candy/caramel/get_ru_names()
	return alist(
		NOMINATIVE = "карамель",
		GENITIVE = "карамели",
		DATIVE = "карамели",
		ACCUSATIVE = "карамель",
		INSTRUMENTAL = "карамелью",
		PREPOSITIONAL = "карамели",
	)

/obj/item/reagent_containers/food/snacks/candy/toffee
	name = "toffee"
	desc = "Твёрдая ломкая ириска с узнаваемым вкусом."
	icon_state = "toffee"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/toffee/get_ru_names()
	return alist(
		NOMINATIVE = "ириска",
		GENITIVE = "ириски",
		DATIVE = "ириске",
		ACCUSATIVE = "ириску",
		INSTRUMENTAL = "ириской",
		PREPOSITIONAL = "ириске",
	)

/obj/item/reagent_containers/food/snacks/candy/nougat
	name = "nougat"
	desc = "Мягкая тягучая сладость, которую часто добавляют в батончики."
	icon_state = "nougat"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/nougat/get_ru_names()
	return alist(
		NOMINATIVE = "нуга",
		GENITIVE = "нуги",
		DATIVE = "нуге",
		ACCUSATIVE = "нугу",
		INSTRUMENTAL = "нугой",
		PREPOSITIONAL = "нуге",
	)

/obj/item/reagent_containers/food/snacks/candy/taffy
	name = "saltwater taffy"
	desc = "Старомодная тянучка с солоноватым привкусом. Жевать не пережевать!"
	icon_state = "candy1"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/taffy/get_ru_names()
	return alist(
		NOMINATIVE = "морская тянучка",
		GENITIVE = "морской тянучки",
		DATIVE = "морской тянучке",
		ACCUSATIVE = "морскую тянучку",
		INSTRUMENTAL = "морской тянучкой",
		PREPOSITIONAL = "морской тянучке",
	)

/obj/item/reagent_containers/food/snacks/candy/taffy/Initialize(mapload)
	. = ..()
	icon_state = pick("candy1", "candy2", "candy3", "candy4", "candy5")

/obj/item/reagent_containers/food/snacks/candy/fudge
	name = "fudge"
	desc = "Шоколадная помадка — классика на все времена."
	icon_state = "fudge"
	filling_color = "#7D5F46"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 3, /datum/reagent/consumable/chocolate = 6)

/obj/item/reagent_containers/food/snacks/candy/fudge/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная помадка",
		GENITIVE = "шоколадной помадки",
		DATIVE = "шоколадной помадке",
		ACCUSATIVE = "шоколадную помадку",
		INSTRUMENTAL = "шоколадной помадкой",
		PREPOSITIONAL = "шоколадной помадке",
	)

/obj/item/reagent_containers/food/snacks/candy/fudge/peanut
	name = "peanut fudge"
	desc = "В шоколаде видны кусочки арахиса. При аллергии на орехи лучше не рисковать."
	icon_state = "fudge_peanut"

/obj/item/reagent_containers/food/snacks/candy/fudge/peanut/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная помадка с арахисом",
		GENITIVE = "шоколадной помадки с арахисом",
		DATIVE = "шоколадной помадке с арахисом",
		ACCUSATIVE = "шоколадную помадку с арахисом",
		INSTRUMENTAL = "шоколадной помадкой с арахисом",
		PREPOSITIONAL = "шоколадной помадке с арахисом",
	)

/obj/item/reagent_containers/food/snacks/candy/fudge/cherry
	name = "chocolate cherry fudge"
	desc = "Сладкая вишня под слоем шоколада. Хитрый способ накормить детей фруктами."
	icon_state = "fudge_cherry"
	foodtype = SUGAR | FRUIT

/obj/item/reagent_containers/food/snacks/candy/fudge/cherry/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная помадка с вишней",
		GENITIVE = "шоколадной помадки с вишней",
		DATIVE = "шоколадной помадке с вишней",
		ACCUSATIVE = "шоколадную помадку с вишней",
		INSTRUMENTAL = "шоколадной помадкой с вишней",
		PREPOSITIONAL = "шоколадной помадке с вишней",
	)

/obj/item/reagent_containers/food/snacks/candy/fudge/cookies_n_cream
	name = "cookies 'n' cream fudge"
	desc = "Нежная сливочная помадка с хрустящими кусочками шоколадного печенья."
	icon_state = "fudge_cookies_n_cream"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 6, /datum/reagent/consumable/chocolate = 6)

/obj/item/reagent_containers/food/snacks/candy/fudge/cookies_n_cream/get_ru_names()
	return alist(
		NOMINATIVE = "сливочная помадка с печеньем",
		GENITIVE = "сливочной помадки с печеньем",
		DATIVE = "сливочной помадке с печеньем",
		ACCUSATIVE = "сливочную помадку с печеньем",
		INSTRUMENTAL = "сливочной помадкой с печеньем",
		PREPOSITIONAL = "сливочной помадке с печеньем",
	)

/obj/item/reagent_containers/food/snacks/candy/fudge/turtle
	name = "turtle fudge"
	desc = "Шоколадная помадка с карамелью и орехами. К счастью, без черепах."
	icon_state = "fudge_turtle"

/obj/item/reagent_containers/food/snacks/candy/fudge/turtle/get_ru_names()
	return alist(
		NOMINATIVE = "помадка \"Черепашка\"",
		GENITIVE = "помадки \"Черепашка\"",
		DATIVE = "помадке \"Черепашка\"",
		ACCUSATIVE = "помадку \"Черепашка\"",
		INSTRUMENTAL = "помадкой \"Черепашка\"",
		PREPOSITIONAL = "помадке \"Черепашка\"",
	)

// ***********************************************************
// Candy Products (Pre-existing)
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/mre
	name = "MRE"
	gender = MALE
	desc = "Готов к употреблению."
	trash = /obj/item/trash/candy
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/sugar = 10)

/obj/item/reagent_containers/food/snacks/candy/mre/get_ru_names()
	return alist(
		NOMINATIVE = "сухой паёк",
		GENITIVE = "сухого пайка",
		DATIVE = "сухому пайку",
		ACCUSATIVE = "сухой паёк",
		INSTRUMENTAL = "сухим пайком",
		PREPOSITIONAL = "сухом пайке",
	)

/obj/item/reagent_containers/food/snacks/candy/donor
	name = "donor candy"
	desc = "Небольшое угощение для тех, кто сдаёт кровь."
	trash = /obj/item/trash/candy
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/donor/get_ru_names()
	return alist(
		NOMINATIVE = "донорская конфета",
		GENITIVE = "донорской конфеты",
		DATIVE = "донорской конфете",
		ACCUSATIVE = "донорскую конфету",
		INSTRUMENTAL = "донорской конфетой",
		PREPOSITIONAL = "донорской конфете",
	)

/obj/item/reagent_containers/food/snacks/candy/candy_corn
	name = "candy corn"
	gender = PLURAL
	desc = "Горсть конфет в форме кукурузных зёрен. В шляпе детектива их, увы, не спрятать."
	icon_state = "candycorn"
	filling_color = "#FFFCB0"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 1)
	tastes = list("конфет-кукурузин" = 1)

/obj/item/reagent_containers/food/snacks/candy/candy_corn/get_ru_names()
	return alist(
		NOMINATIVE = "конфеты-кукурузины",
		GENITIVE = "конфет-кукурузин",
		DATIVE = "конфетам-кукурузинам",
		ACCUSATIVE = "конфеты-кукурузины",
		INSTRUMENTAL = "конфетами-кукурузинами",
		PREPOSITIONAL = "конфетах-кукурузинах",
	)

// ***********************************************************
// Candy Products (plain / unflavored)
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/cotton
	name = "cotton candy"
	desc = "Лёгкая и пушистая, словно сладкое облако."
	icon_state = "cottoncandy_plain"
	trash = /obj/item/c_tube
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/sugar = 10)

/obj/item/reagent_containers/food/snacks/candy/cotton/get_ru_names()
	return alist(
		NOMINATIVE = "сахарная вата",
		GENITIVE = "сахарной ваты",
		DATIVE = "сахарной вате",
		ACCUSATIVE = "сахарную вату",
		INSTRUMENTAL = "сахарной ватой",
		PREPOSITIONAL = "сахарной вате",
	)

/obj/item/reagent_containers/food/snacks/candy/candybar
	name = "candy"
	gender = MALE
	desc = "Шоколадный батончик в шуршащей фольге."
	trash = /obj/item/trash/candy
	filling_color = "#7D5F46"
	bitesize = 3
	junkiness = 25
	antable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/chocolate = 1)
	tastes = list("шоколада" = 1)

/obj/item/reagent_containers/food/snacks/candy/candybar/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадный батончик",
		GENITIVE = "шоколадного батончика",
		DATIVE = "шоколадному батончику",
		ACCUSATIVE = "шоколадный батончик",
		INSTRUMENTAL = "шоколадным батончиком",
		PREPOSITIONAL = "шоколадном батончике",
	)

/obj/item/reagent_containers/food/snacks/candy/candycane
	name = "candy cane"
	gender = MALE
	desc = "Праздничная мятная тросточка."
	icon_state = "candycane"
	filling_color = "#F2F2F2"
	list_reagents = list(/datum/reagent/minttoxin = 1, /datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/candycane/get_ru_names()
	return alist(
		NOMINATIVE = "леденец-тросточка",
		GENITIVE = "леденца-тросточки",
		DATIVE = "леденцу-тросточке",
		ACCUSATIVE = "леденец-тросточку",
		INSTRUMENTAL = "леденцом-тросточкой",
		PREPOSITIONAL = "леденце-тросточке",
	)

/obj/item/reagent_containers/food/snacks/candy/gummybear
	name = "gummy bear"
	gender = MALE
	desc = "Маленький съедобный мишка. Мягкий и тягучий!"
	icon_state = "gbear"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/gummybear/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный мишка",
		GENITIVE = "мармеладного мишки",
		DATIVE = "мармеладному мишке",
		ACCUSATIVE = "мармеладного мишку",
		INSTRUMENTAL = "мармеладным мишкой",
		PREPOSITIONAL = "мармеладном мишке",
	)

/obj/item/reagent_containers/food/snacks/candy/gummyworm
	name = "gummy worm"
	gender = MALE
	desc = "Съедобный червячок из желатина."
	icon_state = "gworm"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный червячок",
		GENITIVE = "мармеладного червячка",
		DATIVE = "мармеладному червячку",
		ACCUSATIVE = "мармеладного червячка",
		INSTRUMENTAL = "мармеладным червячком",
		PREPOSITIONAL = "мармеладном червячке",
	)

/obj/item/reagent_containers/food/snacks/candy/jellybean
	name = "jelly bean"
	gender = MALE
	desc = "Сладкий боб без нежелательных последствий для пищеварения."
	icon_state = "jbean"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/jellybean/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный боб",
		GENITIVE = "мармеладного боба",
		DATIVE = "мармеладному бобу",
		ACCUSATIVE = "мармеладный боб",
		INSTRUMENTAL = "мармеладным бобом",
		PREPOSITIONAL = "мармеладном бобе",
	)

/obj/item/reagent_containers/food/snacks/candy/jawbreaker
	name = "jawbreaker"
	gender = MALE
	desc = "Невероятно твёрдый леденец. Название говорит само за себя."
	icon_state = "jawbreaker"
	filling_color = "#ED0758"
	bitesize = 0.1	//this is gonna take a while, you'll be working at this all shift.
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/snacks/candy/jawbreaker/get_ru_names()
	return alist(
		NOMINATIVE = "леденец-зубодробилка",
		GENITIVE = "леденца-зубодробилки",
		DATIVE = "леденцу-зубодробилке",
		ACCUSATIVE = "леденец-зубодробилку",
		INSTRUMENTAL = "леденцом-зубодробилкой",
		PREPOSITIONAL = "леденце-зубодробилке",
	)

/obj/item/reagent_containers/food/snacks/candy/cash
	name = "candy cash"
	desc = "Расплатиться ею нельзя. Зато вкусно."
	icon_state = "candy_cash"
	filling_color = "#302000"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("шоколада" = 1)

/obj/item/reagent_containers/food/snacks/candy/cash/get_ru_names()
	return alist(
		NOMINATIVE = "сладкая купюра",
		GENITIVE = "сладкой купюры",
		DATIVE = "сладкой купюре",
		ACCUSATIVE = "сладкую купюру",
		INSTRUMENTAL = "сладкой купюрой",
		PREPOSITIONAL = "сладкой купюре",
	)

/obj/item/reagent_containers/food/snacks/candy/coin
	name = "chocolate coin"
	desc = "Торговый автомат такую вряд ли примет."
	icon_state = "choc_coin"
	filling_color = "#302000"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("шоколада" = 1)

/obj/item/reagent_containers/food/snacks/candy/coin/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная монета",
		GENITIVE = "шоколадной монеты",
		DATIVE = "шоколадной монете",
		ACCUSATIVE = "шоколадную монету",
		INSTRUMENTAL = "шоколадной монетой",
		PREPOSITIONAL = "шоколадной монете",
	)

/obj/item/reagent_containers/food/snacks/candy/gum
	name = "bubblegum"
	desc = "Жевать — не пережевать!"
	icon_state = "bubblegum"
	trash = /obj/item/trash/gum
	filling_color = "#FF7495"
	bitesize = 0.2
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/gum/get_ru_names()
	return alist(
		NOMINATIVE = "жевательная резинка",
		GENITIVE = "жевательной резинки",
		DATIVE = "жевательной резинке",
		ACCUSATIVE = "жевательную резинку",
		INSTRUMENTAL = "жевательной резинкой",
		PREPOSITIONAL = "жевательной резинке",
	)

/obj/item/reagent_containers/food/snacks/candy/sucker
	name = "sucker"
	gender = MALE
	desc = "Награда за хорошее поведение!"
	icon_state = "sucker"
	list_reagents = list(/datum/reagent/consumable/sugar = 3)

/obj/item/reagent_containers/food/snacks/candy/sucker/get_ru_names()
	return alist(
		NOMINATIVE = "леденец на палочке",
		GENITIVE = "леденца на палочке",
		DATIVE = "леденцу на палочке",
		ACCUSATIVE = "леденец на палочке",
		INSTRUMENTAL = "леденцом на палочке",
		PREPOSITIONAL = "леденце на палочке",
	)

/obj/item/reagent_containers/food/snacks/candy/sucker/lollipop
	name = "lollipop"
	desc = "Награда за храбрость на приёме у врача."
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 2)

/obj/item/reagent_containers/food/snacks/candy/sucker/lollipop/get_ru_names()
	return alist(
		NOMINATIVE = "леденец для храбрых пациентов",
		GENITIVE = "леденца для храбрых пациентов",
		DATIVE = "леденцу для храбрых пациентов",
		ACCUSATIVE = "леденец для храбрых пациентов",
		INSTRUMENTAL = "леденцом для храбрых пациентов",
		PREPOSITIONAL = "леденце для храбрых пациентов",
	)

/obj/item/reagent_containers/food/snacks/candy/sucker/lollipop/Initialize(mapload)
	. = ..()
	icon_state = pick("sucker_blue", "sucker_green", "sucker_orange", "sucker_purple", "sucker_red", "sucker_yellow")

// ***********************************************************
// Gummy Bear Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/gummybear/red
	desc = "Красный мармеладный мишка."
	icon_state = "gbear_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/blue
	desc = "Синий мармеладный мишка."
	icon_state = "gbear_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/poison
	desc = "Синий мармеладный мишка."
	icon_state = "gbear_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)

/obj/item/reagent_containers/food/snacks/candy/gummybear/green
	desc = "Зелёный мармеладный мишка."
	icon_state = "gbear_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/yellow
	desc = "Жёлтый мармеладный мишка."
	icon_state = "gbear_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/orange
	desc = "Оранжевый мармеладный мишка."
	icon_state = "gbear_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/purple
	desc = "Фиолетовый мармеладный мишка."
	icon_state = "gbear_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummybear/wtf
	desc = "Маленький мишка. Стоп... что?"
	icon_state = "gbear_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Gummy Worm Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/gummyworm/red
	desc = "Красный съедобный червячок из желатина."
	icon_state = "gworm_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/blue
	desc = "Синий съедобный червячок из желатина."
	icon_state = "gworm_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/poison
	desc = "Синий съедобный червячок из желатина."
	icon_state = "gworm_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)
	foodtype = SUGAR | TOXIC

/obj/item/reagent_containers/food/snacks/candy/gummyworm/green
	desc = "Зелёный съедобный червячок из желатина."
	icon_state = "gworm_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/yellow
	desc = "Жёлтый съедобный червячок из желатина."
	icon_state = "gworm_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/orange
	desc = "Оранжевый съедобный червячок из желатина."
	icon_state = "gworm_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/purple
	desc = "Фиолетовый съедобный червячок из желатина."
	icon_state = "gworm_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/gummyworm/wtf
	desc = "Съедобный червячок. Он что, только что шевельнулся?"
	icon_state = "gworm_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Jelly Bean Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/jellybean/red
	desc = "Красный мармеладный боб."
	icon_state = "jbean_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/cherryjelly = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/blue
	desc = "Синий мармеладный боб."
	icon_state = "jbean_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/berryjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/poison
	desc = "Синий мармеладный боб."
	icon_state = "jbean_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 12)

/obj/item/reagent_containers/food/snacks/candy/jellybean/green
	desc = "Зелёный мармеладный боб."
	icon_state = "jbean_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/limejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/yellow
	desc = "Жёлтый мармеладный боб."
	icon_state = "jbean_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/lemonjuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/orange
	desc = "Оранжевый мармеладный боб."
	icon_state = "jbean_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/orangejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/purple
	desc = "Фиолетовый мармеладный боб."
	icon_state = "jbean_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/grapejuice = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/chocolate
	desc = "Мармеладный боб со вкусом шоколада."
	icon_state = "jbean_choc"
	filling_color = "#302000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/chocolate = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/popcorn
	desc = "Мармеладный боб со вкусом попкорна."
	icon_state = "jbean_popcorn"
	filling_color = "#664330"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/nutriment = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/cola
	desc = "Мармеладный боб со вкусом колы."
	icon_state = "jbean_cola"
	filling_color = "#102000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/cold/space_cola = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/drgibb
	desc = "Мармеладный боб со вкусом доктора Гибба."
	icon_state = "jbean_cola"
	filling_color = "#102000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/cold/dr_gibb = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/coffee
	desc = "Мармеладный боб со вкусом кофе."
	icon_state = "jbean_choc"
	filling_color = "#482000"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/drink/coffee = 2)

/obj/item/reagent_containers/food/snacks/candy/jellybean/wtf
	desc = "Мармеладный боб. Даже цвет у него трудно определить."
	icon_state = "jbean_rainbow"
	filling_color = "#60A584"
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/space_drugs = 2)

// ***********************************************************
// Cotton Candy Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/cotton/red
	icon_state = "cottoncandy_red"
	filling_color = "#801E28"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/cherryjelly = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/blue
	icon_state = "cottoncandy_blue"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/berryjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/poison
	icon_state = "cottoncandy_blue"
	filling_color = "#863353"
	list_reagents = list(/datum/reagent/consumable/drink/poisonberryjuice = 20)

/obj/item/reagent_containers/food/snacks/candy/cotton/green
	icon_state = "cottoncandy_green"
	filling_color = "#365E30"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/limejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/yellow
	icon_state = "cottoncandy_yellow"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/lemonjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/orange
	icon_state = "cottoncandy_orange"
	filling_color = "#E78108"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/orangejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/purple
	icon_state = "cottoncandy_purple"
	filling_color = "#993399"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/grapejuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/pink
	icon_state = "cottoncandy_pink"
	filling_color = "#863333"
	list_reagents = list(/datum/reagent/consumable/sugar = 15, /datum/reagent/consumable/drink/watermelonjuice = 5)

/obj/item/reagent_containers/food/snacks/candy/cotton/rainbow
	name = "rainbow cotton candy"
	icon_state = "cottoncandy_rainbow"
	filling_color = "#C8A5DC"
	list_reagents = list(/datum/reagent/medicine/omnizine = 20)

/obj/item/reagent_containers/food/snacks/candy/cotton/rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "радужная сахарная вата",
		GENITIVE = "радужной сахарной ваты",
		DATIVE = "радужной сахарной вате",
		ACCUSATIVE = "радужную сахарную вату",
		INSTRUMENTAL = "радужной сахарной ватой",
		PREPOSITIONAL = "радужной сахарной вате",
	)

/obj/item/reagent_containers/food/snacks/candy/cotton/bad_rainbow
	name = "bad rainbow cotton candy"
	icon_state = "cottoncandy_rainbow"
	filling_color = "#32127A"
	list_reagents = list(/datum/reagent/sulfonal = 20)
	log_eating = TRUE

/obj/item/reagent_containers/food/snacks/candy/cotton/bad_rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "подозрительная радужная сахарная вата",
		GENITIVE = "подозрительной радужной сахарной ваты",
		DATIVE = "подозрительной радужной сахарной вате",
		ACCUSATIVE = "подозрительную радужную сахарную вату",
		INSTRUMENTAL = "подозрительной радужной сахарной ватой",
		PREPOSITIONAL = "подозрительной радужной сахарной вате",
	)

// ***********************************************************
// Candybar Flavors
// ***********************************************************

/obj/item/reagent_containers/food/snacks/candy/confectionery
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/chocolate = 1)

/obj/item/reagent_containers/food/snacks/candy/confectionery/rice
	name = "Asteroid Crunch Bar"
	gender = MALE
	desc = "Хрустящие вкрапления риса в шоколаде. Любимец шахтёров по всей галактике."
	icon_state = "asteroidcrunch"
	trash = /obj/item/trash/candy
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/rice/get_ru_names()
	return alist(
		NOMINATIVE = "батончик \"Хруст астероида\"",
		GENITIVE = "батончика \"Хруст астероида\"",
		DATIVE = "батончику \"Хруст астероида\"",
		ACCUSATIVE = "батончик \"Хруст астероида\"",
		INSTRUMENTAL = "батончиком \"Хруст астероида\"",
		PREPOSITIONAL = "батончике \"Хруст астероида\"",
	)

/obj/item/reagent_containers/food/snacks/candy/confectionery/toffee
	name = "Yum-Baton Bar"
	gender = MALE
	desc = "Шоколад с ириской в форме дубинки. Служба безопасности налегает на них с особым усердием."
	icon_state = "yumbaton"
	belt_icon = "yumbaton"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/toffee/get_ru_names()
	return alist(
		NOMINATIVE = "батончик \"Сладкая дубинка\"",
		GENITIVE = "батончика \"Сладкая дубинка\"",
		DATIVE = "батончику \"Сладкая дубинка\"",
		ACCUSATIVE = "батончик \"Сладкая дубинка\"",
		INSTRUMENTAL = "батончиком \"Сладкая дубинка\"",
		PREPOSITIONAL = "батончике \"Сладкая дубинка\"",
	)

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel
	name = "Malper Bar"
	gender = MALE
	desc = "Шоколадный шприц с карамельной инъекцией. То, что доктор прописал!"
	icon_state = "malper"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel/get_ru_names()
	return alist(
		NOMINATIVE = "батончик \"Малпер\"",
		GENITIVE = "батончика \"Малпер\"",
		DATIVE = "батончику \"Малпер\"",
		ACCUSATIVE = "батончик \"Малпер\"",
		INSTRUMENTAL = "батончиком \"Малпер\"",
		PREPOSITIONAL = "батончике \"Малпер\"",
	)

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel_nougat
	name = "Toxins Test Bar"
	gender = MALE
	desc = "Взрывная смесь шоколада, карамели и нуги. Наука ещё никогда не была такой вкусной!"
	icon_state = "toxinstest"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/caramel_nougat/get_ru_names()
	return alist(
		NOMINATIVE = "батончик \"Испытание токсинов\"",
		GENITIVE = "батончика \"Испытание токсинов\"",
		DATIVE = "батончику \"Испытание токсинов\"",
		ACCUSATIVE = "батончик \"Испытание токсинов\"",
		INSTRUMENTAL = "батончиком \"Испытание токсинов\"",
		PREPOSITIONAL = "батончике \"Испытание токсинов\"",
	)

/obj/item/reagent_containers/food/snacks/candy/confectionery/nougat
	name = "Tool-erone Bar"
	gender = MALE
	desc = "Нуга в шоколаде в форме гаечного ключа. Перекус для инженера на ходу."
	icon_state = "toolerone"
	filling_color = "#7D5F46"

/obj/item/reagent_containers/food/snacks/candy/confectionery/nougat/get_ru_names()
	return alist(
		NOMINATIVE = "батончик \"Тулерон\"",
		GENITIVE = "батончика \"Тулерон\"",
		DATIVE = "батончику \"Тулерон\"",
		ACCUSATIVE = "батончик \"Тулерон\"",
		INSTRUMENTAL = "батончиком \"Тулерон\"",
		PREPOSITIONAL = "батончике \"Тулерон\"",
	)

// ***********************************************************
// Carbon dulce
// ***********************************************************

/obj/item/reagent_containers/food/snacks/sugar_coal
	name = "Sugar coal"
	gender = MALE
	desc = "Это не настоящий уголь, так что Вас не записали в непослушные дети. Праздничная шутка волхвов!"
	icon = 'icons/obj/items.dmi'
	icon_state = "sugar_coal"
	tastes = list("сахара" = 2, "древесного угля" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 4, /datum/reagent/medicine/charcoal = 2)
	bitecount = 1
	bitesize = 4
	filling_color = "#2c2b2b"

/obj/item/reagent_containers/food/snacks/sugar_coal/get_ru_names()
	return alist(
		NOMINATIVE = "сахарный уголёк",
		GENITIVE = "сахарного уголька",
		DATIVE = "сахарному угольку",
		ACCUSATIVE = "сахарный уголёк",
		INSTRUMENTAL = "сахарным угольком",
		PREPOSITIONAL = "сахарном угольке",
	)

/obj/item/reagent_containers/food/snacks/sugar_coal/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5,5)
	pixel_y = rand(-5,5)

/obj/item/reagent_containers/food/snacks/candy/dead_moroz
	name = "Chocolate dead moroz"
	desc = "Новогодняя шоколадная конфета в яркой обертке."
	icon_state = "choco_dead_moroz_cover"
	trash = /obj/item/trash/choco_dead_moroz
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/chocolate = 4)
	var/unwrapped = FALSE

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадный дед мороз",
		GENITIVE = "шоколадного деда мороза",
		DATIVE = "шоколадному деду морозу",
		ACCUSATIVE = "шоколадного деда мороза",
		INSTRUMENTAL = "шоколадным дедом морозом",
		PREPOSITIONAL = "шоколадном деде морозе",
	)

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/update_icon_state()
	if(!unwrapped)
		icon_state = "choco_dead_moroz_cover"
	else if(bitecount >= 1)
		icon_state = "choco_dead_moroz_bite"
	else
		icon_state = "choco_dead_moroz"

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/attack_self(mob/user)
	if(!unwrapped)
		unwrapped = TRUE
		update_icon(UPDATE_ICON_STATE)
		playsound(user, 'sound/effects/pageturn2.ogg', 50, TRUE)
	else
		return ..()

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/attack(mob/living/M, mob/living/user, def_zone)
	if(!unwrapped)
		user.balloon_alert(user, "снимите обертку!")
		return FALSE
	return ..()

/obj/item/reagent_containers/food/snacks/candy/dead_moroz/On_Consume(mob/living/eater)
	update_icon(UPDATE_ICON_STATE)
	return ..()

/obj/item/reagent_containers/food/snacks/candy/choco_medal
	name = "Chocolate medal"
	desc = "Шоколадная медаль. Почти как настоящая!"
	icon_state = "choco_medal_cover"
	item_state = "choco_medal_cover"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/chocolate = 4)
	tastes = list("шоколада" = 1)
	var/unwrapped = FALSE

/obj/item/reagent_containers/food/snacks/candy/choco_medal/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная медаль",
		GENITIVE = "шоколадной медали",
		DATIVE = "шоколадной медали",
		ACCUSATIVE = "шоколадную медаль",
		INSTRUMENTAL = "шоколадной медалью",
		PREPOSITIONAL = "шоколадной медали",
	)

/obj/item/reagent_containers/food/snacks/candy/choco_medal/update_icon_state()
	if(!unwrapped)
		icon_state = "choco_medal_cover"
	else if(bitecount >= 1)
		icon_state = "choco_medal_bite"
	else
		icon_state = "choco_medal"

/obj/item/reagent_containers/food/snacks/candy/choco_medal/attack_self(mob/user)
	if(unwrapped)
		return
	unwrapped = TRUE
	update_icon(UPDATE_ICON_STATE)
	playsound(user, 'sound/effects/pageturn2.ogg', 50, TRUE)

/obj/item/reagent_containers/food/snacks/candy/choco_medal/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!unwrapped)
		return NONE

	if(istype(interacting_with, /obj/item/clothing/under))
		if(bitecount > 0)
			return NONE
		var/obj/item/clothing/under/uniform = interacting_with
		var/obj/item/clothing/accessory/medal/choco_medal/medal = new(get_turf(user))
		uniform.attach_accessory(medal, user, unequip = FALSE)
		qdel(src)
		return ITEM_INTERACT_SUCCESS

	return NONE

/obj/item/reagent_containers/food/snacks/candy/choco_medal/attack(mob/living/M, mob/living/user, def_zone)
	if(!unwrapped)
		user.balloon_alert(user, "снимите обертку!")
		return FALSE
	return ..()

/obj/item/reagent_containers/food/snacks/candy/choco_medal/On_Consume(mob/living/eater)
	update_icon(UPDATE_ICON_STATE)
	return ..()
