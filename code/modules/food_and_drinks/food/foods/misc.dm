
//////////////////////
//		Meals		//
//////////////////////

/obj/item/reagent_containers/food/snacks/eggplantparm
	name = "eggplant parmigiana"
	gender = MALE
	desc = "Пожалуй, лучший повод приготовить баклажан."
	icon_state = "eggplantparm"
	trash = /obj/item/trash/plate
	filling_color = "#4D2F5E"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("баклажана" = 2, "сыра" = 2)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/eggplantparm/get_ru_names()
	return alist(
		NOMINATIVE = "баклажан под пармезаном",
		GENITIVE = "баклажана под пармезаном",
		DATIVE = "баклажану под пармезаном",
		ACCUSATIVE = "баклажан под пармезаном",
		INSTRUMENTAL = "баклажаном под пармезаном",
		PREPOSITIONAL = "баклажане под пармезаном",
	)

/obj/item/reagent_containers/food/snacks/soylentgreen
	name = "soylent green"
	gender = MALE
	desc = "Не из людей. Честное слово." //Totally people.
	icon_state = "soylent_green"
	trash = /obj/item/trash/waffles
	filling_color = "#B8E6B5"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("вафель" = 7, "людей" = 1)
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/soylentgreen/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный сойлент",
		GENITIVE = "зелёного сойлента",
		DATIVE = "зелёному сойленту",
		ACCUSATIVE = "зелёный сойлент",
		INSTRUMENTAL = "зелёным сойлентом",
		PREPOSITIONAL = "зелёном сойленте",
	)

/obj/item/reagent_containers/food/snacks/soylentviridians
	name = "soylent virdians"
	gender = MALE
	desc = "Не из людей. Честное слово." //Actually honest for once.
	icon_state = "soylent_yellow"
	trash = /obj/item/trash/waffles
	filling_color = "#E6FA61"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("вафель" = 10)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soylentviridians/get_ru_names()
	return alist(
		NOMINATIVE = "растительный сойлент",
		GENITIVE = "растительного сойлента",
		DATIVE = "растительному сойленту",
		ACCUSATIVE = "растительный сойлент",
		INSTRUMENTAL = "растительным сойлентом",
		PREPOSITIONAL = "растительном сойленте",
	)

/obj/item/reagent_containers/food/snacks/monkeysdelight
	name = "monkey's delight"
	gender = MALE
	desc = "У-у-у! А-а-а!"
	icon_state = "monkeysdelight"
	trash = /obj/item/trash/tray
	filling_color = "#5C3C11"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/drink/banana = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("банана" = 1, "джунглей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/monkeysdelight/get_ru_names()
	return alist(
		NOMINATIVE = "деликатес обезьяны",
		GENITIVE = "деликатеса обезьяны",
		DATIVE = "деликатесу обезьяны",
		ACCUSATIVE = "деликатес обезьяны",
		INSTRUMENTAL = "деликатесом обезьяны",
		PREPOSITIONAL = "деликатесе обезьяны",
	)

/obj/item/reagent_containers/food/snacks/dionaroast
	name = "roast diona"
	desc = "Похоже на гигантскую морковку с жёсткой кожицей. И с глазом."
	icon_state = "dionaroast"
	trash = /obj/item/trash/plate
	filling_color = "#75754B"
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 4, /datum/reagent/consumable/nutriment = 2, /datum/reagent/radium = 2, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("жёстких овощей" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/dionaroast/get_ru_names()
	return alist(
		NOMINATIVE = "жаркое из дионы",
		GENITIVE = "жаркого из дионы",
		DATIVE = "жаркому из дионы",
		ACCUSATIVE = "жаркое из дионы",
		INSTRUMENTAL = "жарким из дионы",
		PREPOSITIONAL = "жарком из дионы",
	)

/obj/item/reagent_containers/food/snacks/tofurkey
	name = "tofurkey"
	gender = FEMALE
	desc = "Ни одна индейка при приготовлении не пострадала."
	icon_state = "tofurkey"
	filling_color = "#FFFEE0"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/medicine/ether = 3)
	tastes = list("тофу" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/tofurkey/get_ru_names()
	return alist(
		NOMINATIVE = "индейка из тофу",
		GENITIVE = "индейки из тофу",
		DATIVE = "индейке из тофу",
		ACCUSATIVE = "индейку из тофу",
		INSTRUMENTAL = "индейкой из тофу",
		PREPOSITIONAL = "индейке из тофу",
	)

//////////////////////
//		Salads		//
//////////////////////

/obj/item/reagent_containers/food/snacks/aesirsalad
	name = "aesir salad"
	gender = MALE
	desc = "Простым смертным едва ли дано оценить его по достоинству."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "aesirsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#468C00"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/medicine/omnizine = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("божественности" = 1, "листового салата" = 1)
	foodtype = VEGETABLES | FRUIT

/obj/item/reagent_containers/food/snacks/aesirsalad/get_ru_names()
	return alist(
		NOMINATIVE = "салат асов",
		GENITIVE = "салата асов",
		DATIVE = "салату асов",
		ACCUSATIVE = "салат асов",
		INSTRUMENTAL = "салатом асов",
		PREPOSITIONAL = "салате асов",
	)

/obj/item/reagent_containers/food/snacks/herbsalad
	name = "herb salad"
	gender = MALE
	desc = "Салат из трав с дольками яблока."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "herbsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#76B87F"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("листового салата" = 1, "яблока" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/herbsalad/get_ru_names()
	return alist(
		NOMINATIVE = "салат из зелени",
		GENITIVE = "салата из зелени",
		DATIVE = "салату из зелени",
		ACCUSATIVE = "салат из зелени",
		INSTRUMENTAL = "салатом из зелени",
		PREPOSITIONAL = "салате из зелени",
	)

/obj/item/reagent_containers/food/snacks/validsalad
	name = "valid salad"
	gender = MALE
	desc = "Всего лишь зелень, фрикадельки и жареный картофель. Ничего подозрительного."
	icon_state = "validsalad"
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/snack_bowl
	filling_color = "#76B87F"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/medicine/salglu_solution = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("жареного картофеля" = 1, "листового салата" = 1, "мяса" = 1, "законных целей" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/validsalad/get_ru_names()
	return alist(
		NOMINATIVE = "салат охотника",
		GENITIVE = "салата охотника",
		DATIVE = "салату охотника",
		ACCUSATIVE = "салат охотника",
		INSTRUMENTAL = "салатом охотника",
		PREPOSITIONAL = "салате охотника",
	)

/obj/item/reagent_containers/food/snacks/oliviersalad
	name = "olivier salad"
	gender = MALE
	desc = "Не трогайте, это на Новый год!"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "oliviersalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#C2CFAB"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/medicine/kelotane = 2, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("варёного картофеля" = 1, "солёных огурцов" = 1, "моркови" = 1, "яйца" = 1, "Нового года" = 3)

/obj/item/reagent_containers/food/snacks/oliviersalad/get_ru_names()
	return alist(
		NOMINATIVE = "салат оливье",
		GENITIVE = "салата оливье",
		DATIVE = "салату оливье",
		ACCUSATIVE = "салат оливье",
		INSTRUMENTAL = "салатом оливье",
		PREPOSITIONAL = "салате оливье",
	)

/obj/item/reagent_containers/food/snacks/vegisalad
	name = "vegetable salad"
	gender = MALE
	desc = "Помидоры с огурцами — проверенное сочетание."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "validsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#C2CFAB"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/medicine/kelotane = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("помидора" = 2, "огурца" = 2, "сметаны" = 2)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/vegisalad/get_ru_names()
	return alist(
		NOMINATIVE = "овощной салат",
		GENITIVE = "овощного салата",
		DATIVE = "овощному салату",
		ACCUSATIVE = "овощной салат",
		INSTRUMENTAL = "овощным салатом",
		PREPOSITIONAL = "овощном салате",
	)

/obj/item/reagent_containers/food/snacks/weirdoliviersalad
	name = "weird olivier salad"
	gender = MALE
	desc = "Что вы сделали с салатом, чудовище?"
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "oliviersalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#C2CFAB"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/medicine/kelotane = 2, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("варёного картофеля" = 1, "солёных огурцов" = 1, "моркови" = 1, "яйца" = 1, "чего-то странного" = 3, "Нового года" = 3)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/weirdoliviersalad/get_ru_names()
	return alist(
		NOMINATIVE = "странный оливье",
		GENITIVE = "странного оливье",
		DATIVE = "странному оливье",
		ACCUSATIVE = "странный оливье",
		INSTRUMENTAL = "странным оливье",
		PREPOSITIONAL = "странном оливье",
	)

/obj/item/reagent_containers/food/snacks/fruitcup
	name = "Dina's fruit cup"
	gender = FEMALE
	desc = "Порция фруктового салата в съедобной посуде."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "fruitcup"
	filling_color = "#C2CFAB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/drink/watermelonjuice = 5, /datum/reagent/consumable/drink/orangejuice = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("яблока" = 2, "банана" = 2, "арбуза" = 2, "лимона" = 1, "амброзии" = 1)
	bitesize = 4
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/fruitcup/get_ru_names()
	return alist(
		NOMINATIVE = "фруктовая чашечка Дины",
		GENITIVE = "фруктовой чашечки Дины",
		DATIVE = "фруктовой чашечке Дины",
		ACCUSATIVE = "фруктовую чашечку Дины",
		INSTRUMENTAL = "фруктовой чашечкой Дины",
		PREPOSITIONAL = "фруктовой чашечке Дины",
	)

/obj/item/reagent_containers/food/snacks/junglesalad
	name = "Jungle salad"
	gender = MALE
	desc = "Прямиком из чащи."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "junglesalad"
	filling_color = "#C2CFAB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/drink/watermelonjuice = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("яблока" = 1, "банана" = 2, "арбуза" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/junglesalad/get_ru_names()
	return alist(
		NOMINATIVE = "салат из джунглей",
		GENITIVE = "салата из джунглей",
		DATIVE = "салату из джунглей",
		ACCUSATIVE = "салат из джунглей",
		INSTRUMENTAL = "салатом из джунглей",
		PREPOSITIONAL = "салате из джунглей",
	)

/obj/item/reagent_containers/food/snacks/delightsalad
	name = "Delight salad"
	gender = MALE
	desc = "Настоящая радость для любителей цитрусовых."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "delightsalad"
	filling_color = "#C2CFAB"
	trash = /obj/item/trash/snack_bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/drink/lemonjuice = 4, /datum/reagent/consumable/drink/orangejuice = 4, /datum/reagent/consumable/nutriment/vitamin = 4, /datum/reagent/consumable/drink/limejuice = 4)
	tastes = list("лимона" = 1, "лайма" = 2, "апельсина" = 1)
	bitesize = 4
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/delightsalad/get_ru_names()
	return alist(
		NOMINATIVE = "цитрусовый салат",
		GENITIVE = "цитрусового салата",
		DATIVE = "цитрусовому салату",
		ACCUSATIVE = "цитрусовый салат",
		INSTRUMENTAL = "цитрусовым салатом",
		PREPOSITIONAL = "цитрусовом салате",
	)

//////////////////////
//	Donk Pockets	//
//////////////////////

/obj/item/reagent_containers/food/snacks/donkpocket
	name = "Donk-pocket"
	gender = MALE
	desc = "Любимая закуска бывалого предателя."
	icon_state = "donkpocket"
	filling_color = "#DEDEAB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("мяса" = 2, "теста" = 2, "лени" = 1)
	foodtype = JUNKFOOD | MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/donkpocket/get_ru_names()
	return alist(
		NOMINATIVE = "донк-покет",
		GENITIVE = "донк-покета",
		DATIVE = "донк-покету",
		ACCUSATIVE = "донк-покет",
		INSTRUMENTAL = "донк-покетом",
		PREPOSITIONAL = "донк-покете",
	)

/obj/item/reagent_containers/food/snacks/warmdonkpocket
	name = "warm Donk-pocket"
	gender = MALE
	desc = "Любимая закуска бывалого предателя. Ещё горячая!"
	icon_state = "donkpocket"
	filling_color = "#DEDEAB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("мяса" = 2, "теста" = 2, "лени" = 1)
	foodtype = JUNKFOOD | MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/warmdonkpocket/get_ru_names()
	return alist(
		NOMINATIVE = "горячий донк-покет",
		GENITIVE = "горячего донк-покета",
		DATIVE = "горячему донк-покету",
		ACCUSATIVE = "горячий донк-покет",
		INSTRUMENTAL = "горячим донк-покетом",
		PREPOSITIONAL = "горячем донк-покете",
	)

/obj/item/reagent_containers/food/snacks/warmdonkpocket/Post_Consume(mob/living/M)
	M.reagents.add_reagent(/datum/reagent/medicine/omnizine, 15)

/obj/item/reagent_containers/food/snacks/warmdonkpocket_weak
	name = "lukewarm Donk-pocket"
	gender = MALE
	desc = "Любимая закуска бывалого предателя. Эта уже остывает."
	icon_state = "donkpocket"
	filling_color = "#DEDEAB"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/medicine/omnizine_diluted = 3)
	foodtype = JUNKFOOD | MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/warmdonkpocket_weak/get_ru_names()
	return alist(
		NOMINATIVE = "тёплый донк-покет",
		GENITIVE = "тёплого донк-покета",
		DATIVE = "тёплому донк-покету",
		ACCUSATIVE = "тёплый донк-покет",
		INSTRUMENTAL = "тёплым донк-покетом",
		PREPOSITIONAL = "тёплом донк-покете",
	)

/obj/item/reagent_containers/food/snacks/syndidonkpocket
	name = "Donk-pocket"
	gender = MALE
	desc = "От этого донк-покета исходит слабое тепло."
	icon_state = "donkpocket"
	filling_color = "#DEDEAB"
	bitesize = 100 //nom the whole thing at once.
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	foodtype = JUNKFOOD | MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/syndidonkpocket/get_ru_names()
	return alist(
		NOMINATIVE = "донк-покет",
		GENITIVE = "донк-покета",
		DATIVE = "донк-покету",
		ACCUSATIVE = "донк-покет",
		INSTRUMENTAL = "донк-покетом",
		PREPOSITIONAL = "донк-покете",
	)

/obj/item/reagent_containers/food/snacks/syndidonkpocket/Post_Consume(mob/living/M)
	M.reagents.add_reagent(/datum/reagent/medicine/omnizine, 15)
	M.reagents.add_reagent(/datum/reagent/medicine/teporone, 15)
	M.reagents.add_reagent(/datum/reagent/medicine/synaptizine, 15)
	M.reagents.add_reagent(/datum/reagent/medicine/salglu_solution, 15)
	M.reagents.add_reagent(/datum/reagent/medicine/salbutamol, 15)
	M.reagents.add_reagent(/datum/reagent/methamphetamine, 15)

//////////////////////
//  Buckwheat       //
//////////////////////

/obj/item/reagent_containers/food/snacks/boiledbuckwheat
	name = "boiled buckwheat"
	gender = FEMALE
	desc = "Варёная гречка. Родина гордилась бы вами."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "boiledbuckwheat"
	trash = /obj/item/trash/plate
	filling_color = "#8E633C"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("гречки" = 1, "родины" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/boiledbuckwheat/get_ru_names()
	return alist(
		NOMINATIVE = "гречневая каша",
		GENITIVE = "гречневой каши",
		DATIVE = "гречневой каше",
		ACCUSATIVE = "гречневую кашу",
		INSTRUMENTAL = "гречневой кашей",
		PREPOSITIONAL = "гречневой каше",
	)

/obj/item/reagent_containers/food/snacks/buckwheat_merchant
	name = "merchant's buckwheat porridge"
	gender = FEMALE
	desc = "Над кашей вьётся пар. Без советских шпионов тут точно не обошлось."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "buckwheat_merchant"
	trash = /obj/item/trash/plate
	filling_color = "#8E633C"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("гречки" = 2, "мяса" = 2, "томатного соуса" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/buckwheat_merchant/get_ru_names()
	return alist(
		NOMINATIVE = "гречка по-купечески",
		GENITIVE = "гречки по-купечески",
		DATIVE = "гречке по-купечески",
		ACCUSATIVE = "гречку по-купечески",
		INSTRUMENTAL = "гречкой по-купечески",
		PREPOSITIONAL = "гречке по-купечески",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/boiledslimecore
	name = "boiled slime core"
	desc = "Что-то красное и варёное."
	icon_state = "boiledrorocore"
	bitesize = 3
	list_reagents = list(/datum/reagent/slimejelly = 5)
	tastes = list("желе" = 3)
	foodtype = MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/boiledslimecore/get_ru_names()
	return alist(
		NOMINATIVE = "варёное ядро слайма",
		GENITIVE = "варёного ядра слайма",
		DATIVE = "варёному ядру слайма",
		ACCUSATIVE = "варёное ядро слайма",
		INSTRUMENTAL = "варёным ядром слайма",
		PREPOSITIONAL = "варёном ядре слайма",
	)

/obj/item/reagent_containers/food/snacks/pickles
	name = "pickles"
	gender = PLURAL
	desc = "Целая гора солёных огурцов."
	icon_state = "pickles"
	trash = /obj/item/reagent_containers/food/snacks/brine
	filling_color = "#C2CFAB"
	bitesize = 8
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("солёных огурцов" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/pickles/get_ru_names()
	return alist(
		NOMINATIVE = "солёные огурцы",
		GENITIVE = "солёных огурцов",
		DATIVE = "солёным огурцам",
		ACCUSATIVE = "солёные огурцы",
		INSTRUMENTAL = "солёными огурцами",
		PREPOSITIONAL = "солёных огурцах",
	)

/obj/item/reagent_containers/food/snacks/brine
	name = "brine"
	gender = MALE
	desc = "На утро после шумного вечера."
	consume_sound = 'sound/items/drink.ogg'
	icon_state = "brine"
	filling_color = "#C2CFAB"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/medicine/antihol = 2)
	tastes = list("рассола" = 3)

/obj/item/reagent_containers/food/snacks/brine/get_ru_names()
	return alist(
		NOMINATIVE = "рассол",
		GENITIVE = "рассола",
		DATIVE = "рассолу",
		ACCUSATIVE = "рассол",
		INSTRUMENTAL = "рассолом",
		PREPOSITIONAL = "рассоле",
	)

/obj/item/reagent_containers/food/snacks/popcorn
	name = "popcorn"
	gender = MALE
	desc = "Осталось найти хороший фильм."
	icon_state = "popcorn"
	trash = /obj/item/trash/popcorn
	var/unpopped = 0
	filling_color = "#FFFAD4"
	bitesize = 0.1 //this snack is supposed to be eating during looooong time. And this it not dinner food! --rastaf0
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("попкорна" = 3, "сливочного масла" = 1)
	foodtype = JUNKFOOD | FRIED

/obj/item/reagent_containers/food/snacks/popcorn/get_ru_names()
	return alist(
		NOMINATIVE = "попкорн",
		GENITIVE = "попкорна",
		DATIVE = "попкорну",
		ACCUSATIVE = "попкорн",
		INSTRUMENTAL = "попкорном",
		PREPOSITIONAL = "попкорне",
	)

/obj/item/reagent_containers/food/snacks/popcorn/Initialize(mapload)
	. = ..()
	unpopped = rand(1, 10)

/obj/item/reagent_containers/food/snacks/popcorn/On_Consume(mob/M, mob/user)
	if(prob(unpopped))	//lol ...what's the point?
		to_chat(user, span_userdanger("Вам под зуб попалось нераскрывшееся зерно!"))
		unpopped = max(0, unpopped-1)
	..()

/obj/item/reagent_containers/food/snacks/liquidfood
	name = "LiquidFood ration"
	gender = MALE
	desc = "Серая питательная кашица в упаковке содержит всё, что нужно космонавту в дороге. А хрустеть она должна?"
	icon_state = "liquidfood"
	trash = /obj/item/trash/liquidfood
	filling_color = "#A8A8A8"
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/iron = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/liquidfood/get_ru_names()
	return alist(
		NOMINATIVE = "паёк \"LiquidFood\"",
		GENITIVE = "пайка \"LiquidFood\"",
		DATIVE = "пайку \"LiquidFood\"",
		ACCUSATIVE = "паёк \"LiquidFood\"",
		INSTRUMENTAL = "пайком \"LiquidFood\"",
		PREPOSITIONAL = "пайке \"LiquidFood\"",
	)

// Disk croutons
/obj/item/reagent_containers/food/snacks/disk
	name = "disk snack"
	desc = "Вкуснейшие сухарики с запахом дымка!"
	icon_state = "disk"
	item_state = "chips"
	bitesize = 3
	junkiness = 20
	antable = FALSE
	trash = /obj/item/trash/disk
	filling_color = "#d1ac45"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sodiumchloride = 1, /datum/reagent/ash = 1, /datum/reagent/saltpetre = 1)
	tastes = list("хлеб" = 3, "соль" = 1, "пепел" = 1)

/obj/item/reagent_containers/food/snacks/disk/get_ru_names()
	return alist(
		NOMINATIVE = "cухарики \"Диск\"",
		GENITIVE = "cухариков \"Диск\"",
		DATIVE = "cухарикам \"Диск\"",
		ACCUSATIVE = "cухарики \"Диск\"",
		INSTRUMENTAL = "cухариками \"Диск\"",
		PREPOSITIONAL = "cухариках \"Диск\"",
	)

/obj/item/trash/disk
	name = "disk snack"
	icon_state = "disk"
	item_state = "chips"

/obj/item/trash/disk/get_ru_names()
	return alist(
		NOMINATIVE = "cухарики \"Диск\"",
		GENITIVE = "cухариков \"Диск\"",
		DATIVE = "cухарикам \"Диск\"",
		ACCUSATIVE = "cухарики \"Диск\"",
		INSTRUMENTAL = "cухариками \"Диск\"",
		PREPOSITIONAL = "cухариках \"Диск\"",
	)
