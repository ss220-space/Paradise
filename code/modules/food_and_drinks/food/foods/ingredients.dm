
//////////////////////
//	Tofu & Soy		//
//////////////////////

/obj/item/reagent_containers/food/snacks/tofu
	name = "tofu"
	gender = MALE
	icon_state = "tofu"
	desc = "Нежный соевый сыр. Как его не любить?"
	filling_color = "#FFFEE0"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 2)
	tastes = list("тофу" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/tofu/get_ru_names()
	return alist(
		NOMINATIVE = "тофу",
		GENITIVE = "тофу",
		DATIVE = "тофу",
		ACCUSATIVE = "тофу",
		INSTRUMENTAL = "тофу",
		PREPOSITIONAL = "тофу",
	)

/obj/item/reagent_containers/food/snacks/fried_tofu
	name = "fried tofu"
	gender = MALE
	icon_state = "tofu"
	desc = "Доказательство того, что и вегетарианцам порой хочется жареного."
	filling_color = "#FFFEE0"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 3)
	tastes = list("тофу" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/fried_tofu/get_ru_names()
	return alist(
		NOMINATIVE = "жареный тофу",
		GENITIVE = "жареного тофу",
		DATIVE = "жареному тофу",
		ACCUSATIVE = "жареный тофу",
		INSTRUMENTAL = "жареным тофу",
		PREPOSITIONAL = "жареном тофу",
	)

/obj/item/reagent_containers/food/snacks/soydope
	name = "soy dope"
	gender = FEMALE
	desc = "Та же дурь, но для тех, кто следит за питанием."
	icon_state = "soydope"
	trash = /obj/item/trash/plate
	filling_color = "#C4BF76"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("сои" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/soydope/get_ru_names()
	return alist(
		NOMINATIVE = "соевая дурь",
		GENITIVE = "соевой дури",
		DATIVE = "соевой дури",
		ACCUSATIVE = "соевую дурь",
		INSTRUMENTAL = "соевой дурью",
		PREPOSITIONAL = "соевой дури",
	)

//////////////////////
//		Cheese		//
//////////////////////

/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	name = "cheese wheel"
	gender = FEMALE
	desc = "Большая головка ароматного чеддера."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "cheesewheel"
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge
	slices_num = 5
	filling_color = "#FFF700"
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/vitamin = 5, /datum/reagent/consumable/cheese = 20)
	tastes = list("сыра" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/get_ru_names()
	return alist(
		NOMINATIVE = "головка сыра",
		GENITIVE = "головки сыра",
		DATIVE = "головке сыра",
		ACCUSATIVE = "головку сыра",
		INSTRUMENTAL = "головкой сыра",
		PREPOSITIONAL = "головке сыра",
	)

/obj/item/reagent_containers/food/snacks/cheesewedge
	name = "cheese wedge"
	gender = MALE
	desc = "Ломтик чеддера. Головка, от которой его отрезали, вряд ли успела далеко укатиться."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "cheesewedge"
	filling_color = "#FFF700"
	tastes = list("сыра" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/cheesewedge/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик сыра",
		GENITIVE = "ломтика сыра",
		DATIVE = "ломтику сыра",
		ACCUSATIVE = "ломтик сыра",
		INSTRUMENTAL = "ломтиком сыра",
		PREPOSITIONAL = "ломтике сыра",
	)

/obj/item/reagent_containers/food/snacks/weirdcheesewedge
	name = "weird cheese"
	gender = MALE
	desc = "Что-то тягучее, липкое и бесформенное. Сыром это можно назвать только с натяжкой."
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "weirdcheesewedge"
	filling_color = "#00FF33"
	list_reagents = list(/datum/reagent/mercury = 5, /datum/reagent/lsd = 5, /datum/reagent/consumable/ethanol = 5, /datum/reagent/consumable/weird_cheese = 5)
	foodtype = DAIRY | TOXIC

/obj/item/reagent_containers/food/snacks/weirdcheesewedge/get_ru_names()
	return alist(
		NOMINATIVE = "странный сыр",
		GENITIVE = "странного сыра",
		DATIVE = "странному сыру",
		ACCUSATIVE = "странный сыр",
		INSTRUMENTAL = "странным сыром",
		PREPOSITIONAL = "странном сыре",
	)

//////////////////////
//		Plants		//
//////////////////////

/obj/item/reagent_containers/food/snacks/hugemushroomslice
	name = "huge mushroom slice"
	gender = MALE
	desc = "Ломтик, срезанный с огромного гриба."
	icon_state = "hugemushroomslice"
	filling_color = "#E0D7C5"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("гриба" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/hugemushroomslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик гигантского гриба",
		GENITIVE = "ломтика гигантского гриба",
		DATIVE = "ломтику гигантского гриба",
		ACCUSATIVE = "ломтик гигантского гриба",
		INSTRUMENTAL = "ломтиком гигантского гриба",
		PREPOSITIONAL = "ломтике гигантского гриба",
	)

/obj/item/reagent_containers/food/snacks/tomatomeat
	name = "tomato slice"
	gender = MALE
	desc = "Ломтик огромного помидора."
	icon_state = "tomatomeat"
	filling_color = "#DB0000"
	bitesize = 6
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)
	tastes = list("помидора" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/tomatomeat/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик помидора",
		GENITIVE = "ломтика помидора",
		DATIVE = "ломтику помидора",
		ACCUSATIVE = "ломтик помидора",
		INSTRUMENTAL = "ломтиком помидора",
		PREPOSITIONAL = "ломтике помидора",
	)

/obj/item/reagent_containers/food/snacks/cucumberslice
	name = "cucumber slice"
	gender = MALE
	desc = "Тонкий кружок свежего огурца."
	icon_state = "cucumberslice"
	filling_color = "#00DB00"
	bitesize = 6
	list_reagents = list(/datum/reagent/medicine/kelotane = 1)
	tastes = list("огурца" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/cucumberslice/get_ru_names()
	return alist(
		NOMINATIVE = "кружок огурца",
		GENITIVE = "кружка огурца",
		DATIVE = "кружку огурца",
		ACCUSATIVE = "кружок огурца",
		INSTRUMENTAL = "кружком огурца",
		PREPOSITIONAL = "кружке огурца",
	)

/obj/item/reagent_containers/food/snacks/cucumberslice/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers/food/snacks/cucumberslice) && I != src)
		if(!user.is_in_hands(src))
			to_chat(user, span_warning("Возьмите по кружку огурца в каждую руку."))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/clothing/glasses/sunglasses/blindfold/cucumbermask/cucumbermask = new(drop_location())
		cucumbermask.add_fingerprint(user)
		to_chat(user, span_notice("Вы сделали [cucumbermask.declent_ru(ACCUSATIVE)]."))
		user.temporarily_remove_item_from_inventory(src, force = TRUE)
		user.temporarily_remove_item_from_inventory(I, force = TRUE)
		user.put_in_hands(cucumbermask)
		qdel(src)
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/reagent_containers/food/snacks/watermelonslice
	name = "watermelon slice"
	gender = MALE
	desc = "Ломтик сочного арбуза."
	icon_state = "watermelonslice" // Sprite created by https://github.com/binarysudoku for Goonstation, They have relicensed it for our use.
	filling_color = "#FF3867"
	tastes = list("арбуза" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/watermelonslice/get_ru_names()
	return alist(
		NOMINATIVE = "ломтик арбуза",
		GENITIVE = "ломтика арбуза",
		DATIVE = "ломтику арбуза",
		ACCUSATIVE = "ломтик арбуза",
		INSTRUMENTAL = "ломтиком арбуза",
		PREPOSITIONAL = "ломтике арбуза",
	)

/obj/item/reagent_containers/food/snacks/watermelonslice/self_control_slice
	name = "self control"
	desc = "Показатель невероятного самоконтроля Божественной сущности."

/obj/item/reagent_containers/food/snacks/watermelonslice/self_control_slice/get_ru_names()
	return alist(
		NOMINATIVE = "самоконтроль",
		GENITIVE = "самоконтроля",
		DATIVE = "самоконтролю",
		ACCUSATIVE = "самоконтроль",
		INSTRUMENTAL = "самоконтролем",
		PREPOSITIONAL = "самоконтроле",
	)

/obj/item/reagent_containers/food/snacks/pineappleslice
	name = "pineapple slices"
	gender = PLURAL
	desc = "Ананас, нарезанный кольцами."
	icon_state = "pineappleslice" // Sprite created by https://github.com/binarysudoku for Goonstation, They have relicensed it for our use.
	filling_color = "#e5b437"
	tastes = list("ананаса" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/pineappleslice/get_ru_names()
	return alist(
		NOMINATIVE = "кольца ананаса",
		GENITIVE = "колец ананаса",
		DATIVE = "кольцам ананаса",
		ACCUSATIVE = "кольца ананаса",
		INSTRUMENTAL = "кольцами ананаса",
		PREPOSITIONAL = "кольцах ананаса",
	)

//////////////////////
//		Dough		//
//////////////////////

/obj/item/reagent_containers/food/snacks/dough
	name = "dough"
	desc = "Комок теста, готовый к раскатке."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "dough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("теста" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/dough/get_ru_names()
	return alist(
		NOMINATIVE = "тесто",
		GENITIVE = "теста",
		DATIVE = "тесту",
		ACCUSATIVE = "тесто",
		INSTRUMENTAL = "тестом",
		PREPOSITIONAL = "тесте",
	)

/obj/item/reagent_containers/food/snacks/dough/attackby(obj/item/I, mob/user, params)
	. = ..()

	// Dough + rolling pin = flat dough
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !istype(I, /obj/item/kitchen/rollingpin))
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Нельзя раскатать [declent_ru(ACCUSATIVE)] [ismob(loc) ? "в инвентаре" : "в [loc.declent_ru(PREPOSITIONAL)]"]."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Чтобы раскатать [declent_ru(ACCUSATIVE)], положите тесто на стол или поднос."))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/reagent_containers/food/snacks/sliceable/flatdough/flatdough = new(loc)
	transfer_fingerprints_to(flatdough)
	flatdough.add_fingerprint(user)
	to_chat(user, span_notice("Вы раскатали [declent_ru(ACCUSATIVE)]."))
	qdel(src)

// slicable into 3xdoughslices
/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	name = "flat dough"
	desc = "Тонкий пласт теста. Его можно разрезать на несколько частей."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "flat dough"
	slice_path = /obj/item/reagent_containers/food/snacks/doughslice
	slices_num = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("теста" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/sliceable/flatdough/get_ru_names()
	return alist(
		NOMINATIVE = "раскатанное тесто",
		GENITIVE = "раскатанного теста",
		DATIVE = "раскатанному тесту",
		ACCUSATIVE = "раскатанное тесто",
		INSTRUMENTAL = "раскатанным тестом",
		PREPOSITIONAL = "раскатанном тесте",
	)

/obj/item/reagent_containers/food/snacks/doughslice
	name = "dough slice"
	gender = MALE
	desc = "С такого кусочка может начаться отличное блюдо."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "doughslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	tastes = list("теста" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/doughslice/get_ru_names()
	return alist(
		NOMINATIVE = "кусочек теста",
		GENITIVE = "кусочка теста",
		DATIVE = "кусочку теста",
		ACCUSATIVE = "кусочек теста",
		INSTRUMENTAL = "кусочком теста",
		PREPOSITIONAL = "кусочке теста",
	)

/obj/item/reagent_containers/food/snacks/doughslice/attackby(obj/item/I, mob/user, params)
	. = ..()

	// Dough + rolling pin = flat dough
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !istype(I, /obj/item/reagent_containers/food/snacks/rawcutlet))
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Здесь пельмени не слепить. Положите тесто на стол или поднос."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Чтобы слепить пельмени, нужен стол или хотя бы поднос."))
		return .

	if(!user.drop_transfer_item_to_loc(I, src))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/reagent_containers/food/snacks/pelmeni/pelmeni = new(loc)
	transfer_fingerprints_to(pelmeni)
	pelmeni.add_fingerprint(user)
	to_chat(user, span_notice("Вы слепили пельмени."))
	qdel(src)
	qdel(I)

///cookies by Ume

/obj/item/reagent_containers/food/snacks/cookiedough
	name = "pastry dough"
	icon = 'icons/obj/food/food_ingredients.dmi'
	desc = "Основа для будущего печенья."
	icon_state = "cookiedough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sugar = 1)
	tastes = list("теста" = 1, "сахара" = 1)
	foodtype = GRAIN|SUGAR
	var/flat = FALSE

/obj/item/reagent_containers/food/snacks/cookiedough/get_ru_names()
	return alist(
		NOMINATIVE = "тесто для печенья",
		GENITIVE = "теста для печенья",
		DATIVE = "тесту для печенья",
		ACCUSATIVE = "тесто для печенья",
		INSTRUMENTAL = "тестом для печенья",
		PREPOSITIONAL = "тесте для печенья",
	)

/obj/item/reagent_containers/food/snacks/cookiedough/update_icon_state()
	icon_state = "cookiedough[flat ? "_flat" : ""]"

/obj/item/reagent_containers/food/snacks/cookiedough/update_name(updates = ALL)
	. = ..()
	name = flat ? "flat pastry dough" : initial(name)
	if(flat)
		ru_names = alist(
			NOMINATIVE = "раскатанное тесто для печенья",
			GENITIVE = "раскатанного теста для печенья",
			DATIVE = "раскатанному тесту для печенья",
			ACCUSATIVE = "раскатанное тесто для печенья",
			INSTRUMENTAL = "раскатанным тестом для печенья",
			PREPOSITIONAL = "раскатанном тесте для печенья",
		)
	else
		ru_names = null

/obj/item/reagent_containers/food/snacks/cookiedough/attackby(obj/item/I, mob/user, params)
	. = ..()

	// Dough + rolling pin = flat cookie dough // Flat dough + circular cutter = unbaked cookies
	var/rolling = istype(I, /obj/item/kitchen/rollingpin)
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || (!rolling && !istype(I, /obj/item/kitchen/cutter)))
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Здесь нельзя [rolling ? "раскатать" : "нарезать"] [declent_ru(ACCUSATIVE)]."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Чтобы [rolling ? "раскатать" : "нарезать"] [declent_ru(ACCUSATIVE)], нужен стол или хотя бы поднос."))
		return .

	if(rolling && flat)
		to_chat(user, span_warning("Тесто уже раскатано."))
		return .

	if(!rolling && !flat)
		to_chat(user, span_warning("Сначала раскатайте тесто."))
		return .

	if(rolling)
		to_chat(user, span_notice("Вы раскатали [declent_ru(ACCUSATIVE)]."))
		flat = TRUE
		update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)
		return .|ATTACK_CHAIN_SUCCESS

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/reagent_containers/food/snacks/rawcookies/cookies = new(loc)
	transfer_fingerprints_to(cookies)
	cookies.add_fingerprint(user)
	to_chat(user, span_notice("Вы вырезали из теста заготовки для печенья."))
	qdel(src)

/obj/item/reagent_containers/food/snacks/rawcookies
	name = "raw cookies"
	gender = PLURAL
	desc = "Можно отправлять в печь!"
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "unbaked_cookies"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sugar = 2)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/rawcookies/get_ru_names()
	return alist(
		NOMINATIVE = "заготовки для печенья",
		GENITIVE = "заготовок для печенья",
		DATIVE = "заготовкам для печенья",
		ACCUSATIVE = "заготовки для печенья",
		INSTRUMENTAL = "заготовками для печенья",
		PREPOSITIONAL = "заготовках для печенья",
	)

/obj/item/reagent_containers/food/snacks/rawcookies/attackby(obj/item/I, mob/user, params)
	. = ..()

	// Dough + rolling pin = flat dough
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !istype(I, /obj/item/reagent_containers/food/snacks/choc_pile))
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Чтобы добавить [I.declent_ru(ACCUSATIVE)], положите [declent_ru(ACCUSATIVE)] на рабочую поверхность."))
		return .

	if(!user.drop_transfer_item_to_loc(I, src))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/reagent_containers/food/snacks/rawcookies/chocochips/chocochips = new(loc)
	transfer_fingerprints_to(chocochips)
	chocochips.add_fingerprint(user)
	to_chat(user, span_notice("Вы посыпаете печенье шоколадной крошкой."))
	qdel(src)
	qdel(I)

/obj/item/reagent_containers/food/snacks/rawcookies/chocochips
	desc = "Заготовки для печенья с шоколадной крошкой. Пора в печь!"
	icon_state = "unbaked_cookies_choco"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/chocolate = 5)
	tastes = list("теста" = 1, "сахара" = 1, "шоколада" = 1)

//////////////////////
//	Chocolate		//
//////////////////////

/obj/item/reagent_containers/food/snacks/chocolatebar
	name = "chocolate bar"
	gender = FEMALE
	desc = "Сладкая, питательная и очень калорийная."
	icon_state = "chocolatebar"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/cocoa = 2)
	tastes = list("шоколада" = 1)
	foodtype = SUGAR

/obj/item/reagent_containers/food/snacks/chocolatebar/get_ru_names()
	return alist(
		NOMINATIVE = "плитка шоколада",
		GENITIVE = "плитки шоколада",
		DATIVE = "плитке шоколада",
		ACCUSATIVE = "плитку шоколада",
		INSTRUMENTAL = "плиткой шоколада",
		PREPOSITIONAL = "плитке шоколада",
	)

/obj/item/reagent_containers/food/snacks/chocolatebar/attackby(obj/item/I, mob/user, params)
	. = ..()

	// chocolate crumbles/pile
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp)
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Здесь нельзя нарезать [declent_ru(ACCUSATIVE)]."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Чтобы нарезать [declent_ru(ACCUSATIVE)], нужен стол или хотя бы поднос."))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/reagent_containers/food/snacks/choc_pile/choc_pile = new(loc)
	transfer_fingerprints_to(choc_pile)
	choc_pile.add_fingerprint(user)
	to_chat(user, span_notice("Вы измельчили [declent_ru(ACCUSATIVE)] в крошку."))
	qdel(src)

/obj/item/reagent_containers/food/snacks/choc_pile //for reagent chocolate being spilled on turfs
	name = "pile of chocolate"
	gender = FEMALE
	desc = "Горка крошки из чистого шоколада."
	icon_state = "cocoa"
	filling_color = "#7D5F46"
	list_reagents = list(/datum/reagent/consumable/chocolate = 5)
	tastes = list("шоколада" = 1)
	foodtype = SUGAR

/obj/item/reagent_containers/food/snacks/choc_pile/get_ru_names()
	return alist(
		NOMINATIVE = "шоколадная крошка",
		GENITIVE = "шоколадной крошки",
		DATIVE = "шоколадной крошке",
		ACCUSATIVE = "шоколадную крошку",
		INSTRUMENTAL = "шоколадной крошкой",
		PREPOSITIONAL = "шоколадной крошке",
	)

//////////////////////
//		Misc		//
//////////////////////

/obj/item/reagent_containers/food/snacks/ectoplasm
	name = "ectoplasm"
	gender = FEMALE
	desc = "Светящийся сгусток того, что учёные называют призрачной слизью."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "ectoplasm"
	list_reagents = list(/datum/reagent/ectoplasm = 10)
	tastes = list("потустороннего ужаса" = 1)
	foodtype = GROSS

/obj/item/reagent_containers/food/snacks/ectoplasm/get_ru_names()
	return alist(
		NOMINATIVE = "эктоплазма",
		GENITIVE = "эктоплазмы",
		DATIVE = "эктоплазме",
		ACCUSATIVE = "эктоплазму",
		INSTRUMENTAL = "эктоплазмой",
		PREPOSITIONAL = "эктоплазме",
	)
