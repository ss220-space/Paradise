/obj/item/proc/make_custom_food(obj/item/reagent_containers/food/snacks/snack, mob/user, custom_type)
	. = TRUE
	if(!istype(snack) || !user.can_unEquip(snack))
		return FALSE

	var/obj/item/reagent_containers/food/snacks/customizable/custom_snack = new custom_type(drop_location())
	custom_snack.add_ingredient(snack, user)
	qdel(src)

/obj/item/reagent_containers/food/snacks/breadslice/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/sandwich))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/reagent_containers/food/snacks/bun/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/burger))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/reagent_containers/food/snacks/sliceable/flatdough/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/pizza))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/reagent_containers/food/snacks/boiledspaghetti/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/pasta))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/trash/plate/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/fullycustom))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/trash/bowl
	name = "bowl"
	gender = FEMALE
	desc = "Пустая миска. Положите в неё еду, чтобы начать готовить суп."
	icon = 'icons/obj/food/custom.dmi'
	icon_state = "soup"

/obj/item/trash/bowl/get_ru_names()
	return alist(
		NOMINATIVE = "миска для супа",
		GENITIVE = "миски для супа",
		DATIVE = "миске для супа",
		ACCUSATIVE = "миску для супа",
		INSTRUMENTAL = "миской для супа",
		PREPOSITIONAL = "миске для супа",
	)

/obj/item/trash/bowl/attackby(obj/item/I, mob/user, params)
	if(make_custom_food(I, user, /obj/item/reagent_containers/food/snacks/customizable/soup))
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/reagent_containers/food/snacks/customizable
	name = "sandwich"
	gender = MALE
	desc = "Сэндвич — классика на все времена."
	icon = 'icons/obj/food/custom.dmi'
	icon_state = "sandwichcustom"
	var/baseicon = "sandwichcustom"
	var/basename = "sandwichcustom"
	bitesize = 4
	var/top = FALSE	//Do we have a top?
	/// The image of the top
	var/image/top_image
	var/snack_overlays = FALSE	//Do we stack?
	var/ingredient_limit = 40
	var/fullycustom = FALSE
	trash = /obj/item/trash/plate
	var/list/ingredients = list()
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)

/obj/item/reagent_containers/food/snacks/customizable/get_ru_names()
	return alist(
		NOMINATIVE = "сэндвич",
		GENITIVE = "сэндвича",
		DATIVE = "сэндвичу",
		ACCUSATIVE = "сэндвич",
		INSTRUMENTAL = "сэндвичем",
		PREPOSITIONAL = "сэндвиче",
	)

/obj/item/reagent_containers/food/snacks/customizable/Initialize(mapload)
	. = ..()
	if(top)
		top_image = new(icon, "[baseicon]_top")
		add_overlay(top_image)
	if(snack_overlays)
		layer = ABOVE_ALL_MOB_LAYER	// all should see our monstrosity

/obj/item/reagent_containers/food/snacks/customizable/sandwich
	basename = "sandwich"
	snack_overlays = TRUE

/obj/item/reagent_containers/food/snacks/customizable/pizza
	name = "personal pizza"
	gender = FEMALE
	desc = "Небольшая пицца на одного, с начинкой на Ваш вкус."
	icon_state = "personal_pizza"
	baseicon = "personal_pizza"
	basename = "personal pizza"
	tastes = list("корочки" = 1, "помидора" = 1, "сыра" = 1)

/obj/item/reagent_containers/food/snacks/customizable/pizza/get_ru_names()
	return alist(
		NOMINATIVE = "порционная пицца",
		GENITIVE = "порционной пиццы",
		DATIVE = "порционной пицце",
		ACCUSATIVE = "порционную пиццу",
		INSTRUMENTAL = "порционной пиццей",
		PREPOSITIONAL = "порционной пицце",
	)

/obj/item/reagent_containers/food/snacks/customizable/pasta
	name = "spaghetti"
	gender = PLURAL
	desc = "Лапша с начинкой по вкусу повара."
	icon_state = "pasta_bot"
	baseicon = "pasta_bot"
	basename = "pasta"

/obj/item/reagent_containers/food/snacks/customizable/pasta/get_ru_names()
	return alist(
		NOMINATIVE = "спагетти",
		GENITIVE = "спагетти",
		DATIVE = "спагетти",
		ACCUSATIVE = "спагетти",
		INSTRUMENTAL = "спагетти",
		PREPOSITIONAL = "спагетти",
	)
/obj/item/reagent_containers/food/snacks/customizable/cook/bread
	name = "bread"
	desc = "Свежий хлеб с добавками на выбор повара."
	icon_state = "breadcustom"
	baseicon = "breadcustom"
	basename = "bread"
	tastes = list("хлеба" = 10)

/obj/item/reagent_containers/food/snacks/customizable/cook/bread/get_ru_names()
	return alist(
		NOMINATIVE = "хлеб",
		GENITIVE = "хлеба",
		DATIVE = "хлебу",
		ACCUSATIVE = "хлеб",
		INSTRUMENTAL = "хлебом",
		PREPOSITIONAL = "хлебе",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/pie
	name = "pie"
	desc = "Пирог с начинкой по рецепту повара."
	icon_state = "piecustom"
	baseicon = "piecustom"
	basename = "pie"
	tastes = list("пирога" = 1)

/obj/item/reagent_containers/food/snacks/customizable/cook/pie/get_ru_names()
	return alist(
		NOMINATIVE = "пирог",
		GENITIVE = "пирога",
		DATIVE = "пирогу",
		ACCUSATIVE = "пирог",
		INSTRUMENTAL = "пирогом",
		PREPOSITIONAL = "пироге",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/cake
	name = "cake"
	desc = "Популярная группа. А ещё десерт."
	icon_state = "cakecustom"
	baseicon = "cakecustom"
	basename = "cake"
	tastes = list("торта" = 1)

/obj/item/reagent_containers/food/snacks/customizable/cook/cake/get_ru_names()
	return alist(
		NOMINATIVE = "торт",
		GENITIVE = "торта",
		DATIVE = "торту",
		ACCUSATIVE = "торт",
		INSTRUMENTAL = "тортом",
		PREPOSITIONAL = "торте",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/jelly
	name = "jelly"
	gender = NEUTER
	desc = "Самое настоящее желе."
	icon_state = "jellycustom"
	baseicon = "jellycustom"
	basename = "jelly"

/obj/item/reagent_containers/food/snacks/customizable/cook/jelly/get_ru_names()
	return alist(
		NOMINATIVE = "желе",
		GENITIVE = "желе",
		DATIVE = "желе",
		ACCUSATIVE = "желе",
		INSTRUMENTAL = "желе",
		PREPOSITIONAL = "желе",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/donkpocket
	name = "donk pocket"
	desc = "Внутрь можно добавить... А, неважно."
	icon_state = "donkcustom"
	baseicon = "donkcustom"
	basename = "donk pocket"

/obj/item/reagent_containers/food/snacks/customizable/cook/donkpocket/get_ru_names()
	return alist(
		NOMINATIVE = "донк-покет",
		GENITIVE = "донк-покета",
		DATIVE = "донк-покету",
		ACCUSATIVE = "донк-покет",
		INSTRUMENTAL = "донк-покетом",
		PREPOSITIONAL = "донк-покете",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/kebab
	name = "kebab"
	desc = "Кебаб или кабоб? Всё равно вкусно."
	icon_state = "kababcustom"
	baseicon = "kababcustom"
	basename = "kebab"
	tastes = list("мяса" = 3, "металла" = 1)

/obj/item/reagent_containers/food/snacks/customizable/cook/kebab/get_ru_names()
	return alist(
		NOMINATIVE = "кебаб",
		GENITIVE = "кебаба",
		DATIVE = "кебабу",
		ACCUSATIVE = "кебаб",
		INSTRUMENTAL = "кебабом",
		PREPOSITIONAL = "кебабе",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/salad
	name = "salad"
	desc = "Свежий салат из того, что нашлось на кухне."
	icon_state = "saladcustom"
	baseicon = "saladcustom"
	basename = "salad"
	tastes = list("листвы" = 1)

/obj/item/reagent_containers/food/snacks/customizable/cook/salad/get_ru_names()
	return alist(
		NOMINATIVE = "салат",
		GENITIVE = "салата",
		DATIVE = "салату",
		ACCUSATIVE = "салат",
		INSTRUMENTAL = "салатом",
		PREPOSITIONAL = "салате",
	)

/obj/item/reagent_containers/food/snacks/customizable/cook/waffles
	name = "waffles"
	gender = PLURAL
	desc = "Приготовлены с любовью."
	icon_state = "wafflecustom"
	baseicon = "wafflecustom"
	basename = "waffles"
	tastes = list("вафель" = 1)

/obj/item/reagent_containers/food/snacks/customizable/cook/waffles/get_ru_names()
	return alist(
		NOMINATIVE = "вафли",
		GENITIVE = "вафель",
		DATIVE = "вафлям",
		ACCUSATIVE = "вафли",
		INSTRUMENTAL = "вафлями",
		PREPOSITIONAL = "вафлях",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/cookie
	name = "cookie"
	gender = NEUTER
	desc = "Печенье!"
	icon_state = "cookiecustom"
	baseicon = "cookiecustom"
	basename = "cookie"
	tastes = list("печенья" = 1)

/obj/item/reagent_containers/food/snacks/customizable/candy/cookie/get_ru_names()
	return alist(
		NOMINATIVE = "печенье",
		GENITIVE = "печенья",
		DATIVE = "печенью",
		ACCUSATIVE = "печенье",
		INSTRUMENTAL = "печеньем",
		PREPOSITIONAL = "печенье",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/cotton
	name = "flavored cotton candy"
	gender = FEMALE
	desc = "Пышное облако сладкой ваты с добавками на Ваш вкус."
	icon_state = "cottoncandycustom"
	baseicon = "cottoncandycustom"
	basename = "flavored cotton candy"

/obj/item/reagent_containers/food/snacks/customizable/candy/cotton/get_ru_names()
	return alist(
		NOMINATIVE = "сахарная вата",
		GENITIVE = "сахарной ваты",
		DATIVE = "сахарной вате",
		ACCUSATIVE = "сахарную вату",
		INSTRUMENTAL = "сахарной ватой",
		PREPOSITIONAL = "сахарной вате",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/gummybear
	name = "flavored giant gummy bear"
	desc = "Большой мягкий мармеладный мишка."
	icon_state = "gummybearcustom"
	baseicon = "gummybearcustom"
	basename = "flavored giant gummy bear"

/obj/item/reagent_containers/food/snacks/customizable/candy/gummybear/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный мишка",
		GENITIVE = "мармеладного мишки",
		DATIVE = "мармеладному мишке",
		ACCUSATIVE = "мармеладного мишку",
		INSTRUMENTAL = "мармеладным мишкой",
		PREPOSITIONAL = "мармеладном мишке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/gummyworm
	name = "flavored giant gummy worm"
	desc = "Большой тягучий червячок из желатина."
	icon_state = "gummywormcustom"
	baseicon = "gummywormcustom"
	basename = "flavored giant gummy worm"

/obj/item/reagent_containers/food/snacks/customizable/candy/gummyworm/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный червячок",
		GENITIVE = "мармеладного червячка",
		DATIVE = "мармеладному червячку",
		ACCUSATIVE = "мармеладного червячка",
		INSTRUMENTAL = "мармеладным червячком",
		PREPOSITIONAL = "мармеладном червячке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/jellybean
	name = "flavored giant jelly bean"
	desc = "Огромный сладкий боб."
	icon_state = "jellybeancustom"
	baseicon = "jellybeancustom"
	basename = "flavored giant jelly bean"

/obj/item/reagent_containers/food/snacks/customizable/candy/jellybean/get_ru_names()
	return alist(
		NOMINATIVE = "мармеладный боб",
		GENITIVE = "мармеладного боба",
		DATIVE = "мармеладному бобу",
		ACCUSATIVE = "мармеладный боб",
		INSTRUMENTAL = "мармеладным бобом",
		PREPOSITIONAL = "мармеладном бобе",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/jawbreaker
	name = "flavored jawbreaker"
	desc = "Твёрдая конфета, к которой нужен особый подход."
	icon_state = "jawbreakercustom"
	baseicon = "jawbreakercustom"
	basename = "flavored jawbreaker"

/obj/item/reagent_containers/food/snacks/customizable/candy/jawbreaker/get_ru_names()
	return alist(
		NOMINATIVE = "леденец-зубодробилка",
		GENITIVE = "леденца-зубодробилки",
		DATIVE = "леденцу-зубодробилке",
		ACCUSATIVE = "леденец-зубодробилку",
		INSTRUMENTAL = "леденцом-зубодробилкой",
		PREPOSITIONAL = "леденце-зубодробилке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/candycane
	name = "flavored candy cane"
	desc = "Изогнутый леденец с добавками на выбор кондитера."
	icon_state = "candycanecustom"
	baseicon = "candycanecustom"
	basename = "flavored candy cane"

/obj/item/reagent_containers/food/snacks/customizable/candy/candycane/get_ru_names()
	return alist(
		NOMINATIVE = "леденец-тросточка",
		GENITIVE = "леденца-тросточки",
		DATIVE = "леденцу-тросточке",
		ACCUSATIVE = "леденец-тросточку",
		INSTRUMENTAL = "леденцом-тросточкой",
		PREPOSITIONAL = "леденце-тросточке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/gum
	name = "flavored gum"
	gender = FEMALE
	desc = "Жвачка с начинкой на усмотрение повара."
	icon_state = "gumcustom"
	baseicon = "gumcustom"
	basename = "flavored gum"

/obj/item/reagent_containers/food/snacks/customizable/candy/gum/get_ru_names()
	return alist(
		NOMINATIVE = "жевательная резинка",
		GENITIVE = "жевательной резинки",
		DATIVE = "жевательной резинке",
		ACCUSATIVE = "жевательную резинку",
		INSTRUMENTAL = "жевательной резинкой",
		PREPOSITIONAL = "жевательной резинке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/donut
	name = "filled donut"
	desc = "Не откусывай слишком много за раз!" // kill me
	icon_state = "donutcustom"
	baseicon = "donutcustom"
	basename = "filled donut"

/obj/item/reagent_containers/food/snacks/customizable/candy/donut/get_ru_names()
	return alist(
		NOMINATIVE = "пончик с начинкой",
		GENITIVE = "пончика с начинкой",
		DATIVE = "пончику с начинкой",
		ACCUSATIVE = "пончик с начинкой",
		INSTRUMENTAL = "пончиком с начинкой",
		PREPOSITIONAL = "пончике с начинкой",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/bar
	name = "flavored chocolate bar"
	desc = "Как на кондитерской фабрике, только начинку выбираете Вы."
	icon_state = "barcustom_filling"
	baseicon = "barcustom"
	basename = "flavored chocolate bar"

/obj/item/reagent_containers/food/snacks/customizable/candy/bar/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадный батончик",
		GENITIVE = "шоколадного батончика",
		DATIVE = "шоколадному батончику",
		ACCUSATIVE = "шоколадный батончик",
		INSTRUMENTAL = "шоколадным батончиком",
		PREPOSITIONAL = "шоколадном батончике",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/sucker
	name = "flavored sucker"
	desc = "Сладость, которой хватает надолго."
	icon_state = "suckercustom"
	baseicon = "suckercustom"
	basename = "flavored sucker"

/obj/item/reagent_containers/food/snacks/customizable/candy/sucker/get_ru_names()
	return alist(
		NOMINATIVE = "леденец на палочке",
		GENITIVE = "леденца на палочке",
		DATIVE = "леденцу на палочке",
		ACCUSATIVE = "леденец на палочке",
		INSTRUMENTAL = "леденцом на палочке",
		PREPOSITIONAL = "леденце на палочке",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/cash
	name = "flavored chocolate cash"
	gender = FEMALE
	desc = "Вот это капитал!"
	icon_state = "cashcustom"
	baseicon = "cashcustom"
	basename = "flavored cash"

/obj/item/reagent_containers/food/snacks/customizable/candy/cash/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная купюра",
		GENITIVE = "шоколадной купюры",
		DATIVE = "шоколадной купюре",
		ACCUSATIVE = "шоколадную купюру",
		INSTRUMENTAL = "шоколадной купюрой",
		PREPOSITIONAL = "шоколадной купюре",
	)

/obj/item/reagent_containers/food/snacks/customizable/candy/coin
	name = "flavored chocolate coin"
	gender = FEMALE
	desc = "Почти звенит, как настоящая."
	icon_state = "coincustom"
	baseicon = "coincustom"
	basename = "flavored coin"

/obj/item/reagent_containers/food/snacks/customizable/candy/coin/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная монета",
		GENITIVE = "шоколадной монеты",
		DATIVE = "шоколадной монете",
		ACCUSATIVE = "шоколадную монету",
		INSTRUMENTAL = "шоколадной монетой",
		PREPOSITIONAL = "шоколадной монете",
	)

/obj/item/reagent_containers/food/snacks/customizable/fullycustom // In the event you fuckers find something I forgot to add a customizable food for.
	name = "on a plate"
	gender = NEUTER
	desc = "Блюдо по собственному рецепту."
	icon_state = "fullycustom"
	baseicon = "fullycustom"
	basename = "on a plate"
	ingredient_limit = 20
	fullycustom = TRUE

/obj/item/reagent_containers/food/snacks/customizable/fullycustom/get_ru_names()
	return alist(
		NOMINATIVE = "блюдо на тарелке",
		GENITIVE = "блюда на тарелке",
		DATIVE = "блюду на тарелке",
		ACCUSATIVE = "блюдо на тарелке",
		INSTRUMENTAL = "блюдом на тарелке",
		PREPOSITIONAL = "блюде на тарелке",
	)

/obj/item/reagent_containers/food/snacks/customizable/soup
	name = "soup"
	desc = "Миска бульона, в котором что-то плавает."
	icon_state = "soup"
	baseicon = "soup"
	basename = "soup"
	trash = /obj/item/trash/bowl
	tastes = list("супа" = 1)

/obj/item/reagent_containers/food/snacks/customizable/soup/get_ru_names()
	return alist(
		NOMINATIVE = "суп",
		GENITIVE = "супа",
		DATIVE = "супу",
		ACCUSATIVE = "суп",
		INSTRUMENTAL = "супом",
		PREPOSITIONAL = "супе",
	)

/obj/item/reagent_containers/food/snacks/customizable/burger
	name = "burger bun"
	desc = "Булочка для бургера с добавками по вкусу повара."
	icon_state = "burgercustom"
	baseicon = "burgercustom"
	basename = "burger"
	top = TRUE
	snack_overlays = TRUE
	tastes = list("булочки" = 4)

/obj/item/reagent_containers/food/snacks/customizable/burger/get_ru_names()
	return alist(
		NOMINATIVE = "бургер",
		GENITIVE = "бургера",
		DATIVE = "бургеру",
		ACCUSATIVE = "бургер",
		INSTRUMENTAL = "бургером",
		PREPOSITIONAL = "бургере",
	)

/obj/item/reagent_containers/food/snacks/customizable/Destroy()
	QDEL_LIST(ingredients)
	return ..()

/obj/item/reagent_containers/food/snacks/customizable/examine(mob/user)
	. = ..()
	if(LAZYLEN(ingredients))
		var/obj/item/whatsinside = pick(ingredients)
		. += span_notice("Кажется, внутри видне[PLUR_ET_YUT(whatsinside)]ся [whatsinside.declent_ru(NOMINATIVE)].")

/obj/item/reagent_containers/food/snacks/customizable/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/reagent_containers/food/snacks))
		to_chat(user, span_warning("Вряд ли Вам захочется съесть [I.declent_ru(ACCUSATIVE)]."))
		return ..()

	if(!user.can_unEquip(I))
		return ..()

	if(add_ingredient(I, user))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/**
 * Tries to add one ingredient and it's ingredients, if any and applicable, to this snack
 *
 * Arguments:
 * * snack - The ingredient that will be added
 * * user - chef
 */
/obj/item/reagent_containers/food/snacks/customizable/proc/add_ingredient(obj/item/reagent_containers/food/snacks/snack, mob/user)
	. = FALSE

	add_fingerprint(user)
	if(length(ingredients) > ingredient_limit)
		to_chat(user, span_warning("Если добавить ещё хоть что-нибудь, блюдо развалится."))
		return .

	// Fully custom snacks don't add the ingredients. So no need to check
	var/fullycustom_check = !fullycustom && istype(snack, /obj/item/reagent_containers/food/snacks/customizable)
	if(fullycustom_check)
		var/obj/item/reagent_containers/food/snacks/customizable/origin = snack
		if(length(ingredients) + length(origin.ingredients) > ingredient_limit)
			to_chat(user, span_warning("Вместе эти блюда не поместятся."))
			return .

	. = TRUE

	to_chat(user, span_notice("Вы добавляете [snack.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."))
	user.drop_transfer_item_to_loc(snack, src)
	snack.reagents.trans_to(src, snack.reagents.total_volume)

	var/list/added_ingredients = list(snack)

	// Only merge when it is not fullycustom. Else it looks weird
	if(fullycustom_check)
		var/obj/item/reagent_containers/food/snacks/customizable/origin = snack
		added_ingredients += origin.ingredients
		origin.ingredients.Cut()
		origin.name = initial(origin.name) // Reset the name for the examine text
		origin.ru_names = null

	LAZYSET(cooktype, basename, TRUE)
	add_ingredients(added_ingredients)
	name = newname()
	var/list/ingredient_names = list()
	for(var/obj/item/ingredient in ingredients)
		if(!istype(ingredient, /obj/item/shard))
			ingredient_names += ingredient.declent_ru(NOMINATIVE)
	var/label = jointext(ingredient_names, ", ")
	if(length_char(label) > 80)
		label = "ассорти"
	if(length(label))
		set_ru_names_suffix(" ([label])")

/obj/item/reagent_containers/food/snacks/customizable/proc/add_ingredients(list/new_ingredients)
	cut_overlay(top_image) // Remove the top image so we can change it again

	var/ingredient_num = length(ingredients)
	ingredients += new_ingredients
	for(var/obj/item/reagent_containers/food/snacks/food as anything in new_ingredients)
		ingredient_num++
		var/image/ingredient_image
		if(!fullycustom)
			ingredient_image = new(icon, "[baseicon]_filling")
			if(!food.filling_color == "#FFFFFF")
				ingredient_image.color = food.filling_color
			else
				ingredient_image.color = pick("#FF0000", "#0000FF", "#008000", "#FFFF00")
			if(snack_overlays)
				ingredient_image.pixel_w = rand(2) - 1
				ingredient_image.pixel_z = ingredient_num * 2 + 1
		else
			ingredient_image = new(food.icon, food.icon_state)
			ingredient_image.pixel_w = rand(2) - 1
			ingredient_image.pixel_z = rand(2) - 1
			add_overlay(food.overlays)

		add_overlay(ingredient_image)

	if(top_image)
		top_image.pixel_w = rand(2) - 1
		top_image.pixel_z = ingredient_num * 2 + 1
		add_overlay(top_image)

/obj/item/reagent_containers/food/snacks/customizable/proc/newname()
	var/unsorteditems[0]
	var/sorteditems[0]
	var/unsortedtypes[0]
	var/sortedtypes[0]
	var/endpart = ""
	var/c = 0
	var/ci = 0
	var/ct = 0
	var/seperator = ""
	var/sendback = ""
	var/list/levels = list("", "double", "triple", "quad", "huge")

	for(var/obj/item/ing in ingredients)
		if(istype(ing, /obj/item/shard))
			continue

		if(istype(ing, /obj/item/reagent_containers/food/snacks/customizable))				// split the ingredients into ones with basenames (sandwich, burger, etc) and ones without, keeping track of how many of each there are
			var/obj/item/reagent_containers/food/snacks/customizable/gettype = ing
			if(unsortedtypes[gettype.basename])
				unsortedtypes[gettype.basename]++
				if(unsortedtypes[gettype.basename] > ct)
					ct = unsortedtypes[gettype.basename]
			else
				(unsortedtypes[gettype.basename]) = 1
				if(unsortedtypes[gettype.basename] > ct)
					ct = unsortedtypes[gettype.basename]
		else
			if(unsorteditems[ing.name])
				unsorteditems[ing.name]++
				if(unsorteditems[ing.name] > ci)
					ci = unsorteditems[ing.name]
			else
				unsorteditems[ing.name] = 1
				if(unsorteditems[ing.name] > ci)
					ci = unsorteditems[ing.name]

	sorteditems = sortlist(unsorteditems, ci)				//order both types going from the lowest number to the highest number
	sortedtypes = sortlist(unsortedtypes, ct)

	for(var/ings in sorteditems)			   //add the non-basename items to the name, sorting out the , and the and
		c++
		if(c == length(sorteditems) - 1)
			seperator = " and "
		else if(c == length(sorteditems))
			seperator = " "
		else
			seperator = ", "

		if(sorteditems[ings] > length(levels))
			sorteditems[ings] = levels.len

		if(sorteditems[ings] <= 1)
			sendback +="[ings][seperator]"
		else
			sendback +="[levels[sorteditems[ings]]] [ings][seperator]"

	for(var/ingtype in sortedtypes)   // now add the types basenames, keeping the src one seperate so it can go on the end
		if(sortedtypes[ingtype] > length(levels))
			sortedtypes[ingtype] = levels.len
		if(ingtype == basename)
			if(sortedtypes[ingtype] < length(levels))
				sortedtypes[ingtype]++
			endpart = "[levels[sortedtypes[ingtype]]] decker [basename]"
			continue
		if(sortedtypes[ingtype] >= 2)
			sendback += "[levels[sortedtypes[ingtype]]] decker [ingtype] "
		else
			sendback += "[ingtype] "

	if(endpart)
		sendback += endpart
	else
		sendback += basename

	if(length(sendback) > 80)
		sendback = "[pick(list("absurd","colossal","enormous","ridiculous","massive","oversized","cardiac-arresting","pipe-clogging","edible but sickening","sickening","gargantuan","mega","belly-burster","chest-burster"))] [basename]"
	return sendback

/obj/item/reagent_containers/food/snacks/customizable/proc/sortlist(list/unsorted, highest)
	var/sorted[0]
	for(var/i = 1, i<= highest, i++)
		for(var/it in unsorted)
			if(unsorted[it] == i)
				sorted[it] = i
	return sorted

