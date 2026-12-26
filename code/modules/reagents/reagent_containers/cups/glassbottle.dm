#define BOTTLE_KNOCKDOWN_DEFAULT_DURATION (1.3 SECONDS)
#define BOTTLE_FROTH_INTENSITY_LOW 1
#define BOTTLE_FROTH_INTENSITY_MEDIUM 2
#define BOTTLE_FROTH_INTENSITY_HIGH 3
#define SABRAGE_SEVERITY_HIGH 3
#define SABRAGE_SEVERITY_MEDIUM 2
#define SABRAGE_SEVERITY_LOW 1
#define SABRAGE_SEVERITY_ZERO 0

// MARK: Base Bottle
/obj/item/reagent_containers/cup/glass/bottle
	volume = 100
	force = 15 //Smashing bottles over someone's head hurts.
	throwforce = 15
	item_state = "broken_beer"
	custom_price = PAYCHECK_LOWER
	var/broken_inhand_icon_state = "broken_beer"
	/// Directly relates to the `knockdown` duration. Lowered by armor (i.e. helmets).
	var/bottle_knockdown_duration = BOTTLE_KNOCKDOWN_DEFAULT_DURATION
	tool_behaviour = TOOL_ROLLINGPIN // Glass bottles can be used as rolling pins when empty
	toolspeed = 1.3 //it's a little awkward to use, but it's a cylinder alright.

/obj/item/reagent_containers/cup/glass/bottle/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()

	if(isliving(target) && user.a_intent == INTENT_HARM && is_glass)
		context[SCREENTIP_CONTEXT_RMB] = "Разбить бутылку о цель"
		return CONTEXTUAL_SCREENTIP_SET

/obj/item/reagent_containers/cup/glass/bottle/on_reagent_change(datum/reagents/holder, ...)
	. = ..()
	if(is_glass && !reagents?.total_volume)
		tool_behaviour = TOOL_ROLLINGPIN // Glass bottles can be used as rolling pins when empty
	else
		tool_behaviour = null

/obj/item/reagent_containers/cup/glass/bottle/interact_with_atom_secondary(atom/target, mob/living/user, list/modifiers)
	if(user.a_intent == INTENT_HARM)
		return ..()

/obj/item/reagent_containers/cup/glass/bottle/afterattack(atom/target, mob/user, proximity_flag, list/modifiers)
	if(!LAZYACCESS(modifiers, RIGHT_CLICK) || user.a_intent != INTENT_HARM || !is_glass || !proximity_flag)
		return

	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(user, span_warning("Вы не хотите навредить [target.declent_ru(DATIVE)]!"))
		return

	var/head_hitter = user.zone_selected == BODY_ZONE_HEAD && isliving(target)
	if(!QDELETED(target))
		// An attack that targets the head of a living mob will attempt to knock them down
		if(head_hitter)
			var/mob/living/living_target = target
			var/knockdown_effectiveness = bottle_knockdown_duration + ((force / 10) * 1 SECONDS) - living_target.getarmor(BODY_ZONE_HEAD, MELEE)
			if(prob(knockdown_effectiveness))
				living_target.Knockdown(min(knockdown_effectiveness, 20 SECONDS))

	// Displays a custom message which follows the attack
	if(target == user)
		user.visible_message(
			span_warning("[user] разбива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] [head_hitter ? "о свою голову" : "об себя"]!"),
			span_warning("Вы разбиваете [declent_ru(ACCUSATIVE)] [head_hitter ? "о свою голову" : "об себя"]!"),
		)

	else
		user.visible_message(
			span_warning("[user] разбива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] [head_hitter ? "о голову [target.declent_ru(GENITIVE)]" : "об [target.declent_ru(ACCUSATIVE)]"]!"),
			span_warning("Вы разбиваете [declent_ru(ACCUSATIVE)] [head_hitter ? "о голову [target.declent_ru(GENITIVE)]" : "об [target.declent_ru(ACCUSATIVE)]"]!"),
		)

	// Finally, smash the bottle. This kills (del) the bottle and also does all the logging for us
	smash(target, user)

/obj/item/reagent_containers/cup/glass/bottle/post_smash(atom/target, atom/thrower, datum/thrownthing/throwingdatum, obj/item/broken_bottle/broken)
	if(!throwingdatum && ismob(thrower))
		astype(thrower, /mob).put_in_hands(broken)
	broken.item_state = broken_inhand_icon_state

/obj/item/reagent_containers/cup/glass/bottle/try_splash(mob/user, atom/target)
	if(!is_glass)
		return ..()
	return FALSE // instead of splashing, hit them with the bottle!

/*
 * Proc to make the bottle spill some of its contents out in a froth geyser of varying intensity/height
 * Arguments:
 * * offset_x = pixel offset by x from where the froth animation will start
 * * offset_y = pixel offset by y from where the froth animation will start
 * * intensity = how strong the effect is, both visually and in the amount of reagents lost. comes in three flavours
*/
/obj/item/reagent_containers/cup/glass/bottle/proc/make_froth(offset_x, offset_y, intensity)
	if(!intensity)
		return

	if(!reagents.total_volume)
		return

	var/amount_lost = intensity * 5
	reagents.remove_all(amount_lost)

	visible_message(span_warning("Часть содержимого [declent_ru(GENITIVE)] вырывается наружу!"))
	var/intensity_state = null
	switch(intensity)
		if(BOTTLE_FROTH_INTENSITY_LOW)
			intensity_state = "low"
		if(BOTTLE_FROTH_INTENSITY_MEDIUM)
			intensity_state = "medium"
		if(BOTTLE_FROTH_INTENSITY_HIGH)
			intensity_state = "high"
	///The froth fountain that we are sticking onto the bottle
	var/mutable_appearance/froth = mutable_appearance('icons/obj/drinks/drink_effects.dmi', "froth_bottle_[intensity_state]")
	froth.pixel_w = offset_x
	froth.pixel_z = offset_y
	add_overlay(froth)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, cut_overlay), froth), 2 SECONDS)

/obj/item/reagent_containers/cup/glass/bottle/decompile_act(obj/item/matter_decompiler/C, mob/user)
	if(!reagents.total_volume)
		C.stored_comms["glass"] += 3
		qdel(src)
		return TRUE
	return ..()

// MARK: Broken Bottle
/obj/item/broken_bottle
	name = "broken bottle"
	desc = "Стеклянная бутылка с острым побитым дном."
	icon = 'icons/obj/drinks/drink_effects.dmi'
	icon_state = "broken_bottle"
	force = 9
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	item_state = "broken_beer"
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("уколол", "полоснул", "поранил")
	sharp = TRUE
	embed_chance = 10
	embedded_ignore_throwspeed_threshold = TRUE
	/// The mask image for mimicking a broken-off bottom of the bottle
	var/static/icon/broken_outline = icon('icons/obj/drinks/drink_effects.dmi', "broken")
	/// The mask image for mimicking a broken-off neck of the bottle
	var/static/icon/flipped_broken_outline = icon('icons/obj/drinks/drink_effects.dmi', "broken-flipped")

/obj/item/broken_bottle/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/caltrop, min_damage = force)

/obj/item/broken_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "разбитая бутылка",
		GENITIVE = "разбитой бутылки",
		DATIVE = "разбитой бутылке",
		ACCUSATIVE = "разбитую бутылку",
		INSTRUMENTAL = "разбитой бутылкой",
		PREPOSITIONAL = "разбитой бутылке",
	)

/obj/item/broken_bottle/decompile_act(obj/item/matter_decompiler/C, mob/user)
	C.stored_comms["glass"] += 3
	qdel(src)
	return TRUE

/// Mimics the appearance and properties of the passed in bottle.
/// Takes the broken bottle to mimic, and the thing the bottle was broken agaisnt as args
/obj/item/broken_bottle/proc/mimic_broken(obj/item/reagent_containers/cup/glass/to_mimic, atom/target, break_top)
	icon_state = to_mimic.icon_state
	var/icon/drink_icon = new(to_mimic.icon, icon_state)
	if(break_top) //if the bottle breaks its top off instead of the bottom
		desc = "Стеклянная бутылка с отбитым горлышком."
		drink_icon.Blend(flipped_broken_outline, ICON_OVERLAY, rand(5), 0)
	else
		drink_icon.Blend(broken_outline, ICON_OVERLAY, rand(5), 1)
	drink_icon.SwapColor(rgb(255, 0, 220, 255), rgb(0, 0, 0, 0))
	icon = drink_icon

	if(istype(to_mimic, /obj/item/reagent_containers/cup/glass/bottle/juice))
		force = 0
		throwforce = 0
		set_ru_names_suffix(" (разорван[GEND_A_O_Y(to_mimic)])")
		desc = "Картонная упаковка с разорванным дном."
	else
		if(prob(33))
			new /obj/item/shard(to_mimic.drop_location())
		playsound(src, SFX_SHATTER, 70, TRUE)
		set_ru_names_suffix(" (разбит[GEND_A_O_Y(to_mimic)])")
	name = "broken [to_mimic.name]"
	to_mimic.transfer_fingerprints_to(src)

// MARK: Alcohole Bottles
/obj/item/reagent_containers/cup/glass/bottle/gin
	name = "Griffeater Gin"
	desc = "Бутылка высококачественного джина, произведённого в Новом Лондоне."
	icon_state = "ginbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/gin = 100)

/obj/item/reagent_containers/cup/glass/bottle/gin/get_ru_names()
	return alist(
		NOMINATIVE = "джин \"Гриффитер\"",
		GENITIVE = "джина \"Гриффитер\"",
		DATIVE = "джину \"Гриффитер\"",
		ACCUSATIVE = "джина \"Гриффитер\"",
		INSTRUMENTAL = "джином \"Гриффитер\"",
		PREPOSITIONAL = "джине \"Гриффитер\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/whiskey
	name = "Uncle Git's Special Reserve"
	desc = "Односолодовый виски премиум-класса, бережно выдержанный в туннелях ядерного бомбоубежища. ТУННЕЛЬНЫЙ ВИСКИ РУЛИТ!"
	icon_state = "whiskeybottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/whiskey = 100)

/obj/item/reagent_containers/cup/glass/bottle/whiskey/get_ru_names()
	return alist(
		NOMINATIVE = "виски \"Особые Запасы Дяди Гита\"",
		GENITIVE = "виски \"Особые Запасы Дяди Гита\"",
		DATIVE = "виски \"Особые Запасы Дяди Гита\"",
		ACCUSATIVE = "виски \"Особые Запасы Дяди Гита\"",
		INSTRUMENTAL = "виски \"Особые Запасы Дяди Гита\"",
		PREPOSITIONAL = "виски \"Особые Запасы Дяди Гита\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/vodka
	name = "Tunguska Triple Distilled"
	desc = "Высококачественная водка тройной перегонки, импортированная прямо из СССП."
	icon_state = "vodkabottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/vodka = 100)

/obj/item/reagent_containers/cup/glass/bottle/vodka/get_ru_names()
	return alist(
		NOMINATIVE = "водка \"Тунгуска Тройной Перегонки\"",
		GENITIVE = "водки \"Тунгуска Тройной Перегонки\"",
		DATIVE = "водке \"Тунгуска Тройной Перегонки\"",
		ACCUSATIVE = "водку \"Тунгуска Тройной Перегонки\"",
		INSTRUMENTAL = "водкой \"Тунгуска Тройной Перегонки\"",
		PREPOSITIONAL = "водке \"Тунгуска Тройной Перегонки\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/vodka/badminka
	name = "Badminka Vodka"
	desc = "Может и не самая дорогая, но всё ещё пригодная для употребления водка, производимая на окраинах СССП. Чёрт возьми, водка есть водка!"
	icon_state = "badminka"
	list_reagents = list(/datum/reagent/consumable/ethanol/vodka = 100)

/obj/item/reagent_containers/cup/glass/bottle/vodka/badminka/get_ru_names()
	return alist(
		NOMINATIVE = "водка \"Бадминка\"",
		GENITIVE = "водки \"Бадминка\"",
		DATIVE = "водке \"Бадминка\"",
		ACCUSATIVE = "водку \"Бадминка\"",
		INSTRUMENTAL = "водкой \"Бадминка\"",
		PREPOSITIONAL = "водке \"Бадминка\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/tequila
	name = "Caccavo Guaranteed Quality Tequila"
	desc = "Изготовлена из высококачественных нефтяных дистиллятов, чистого талидомида и других высококачественных ингредиентов!"
	icon_state = "tequilabottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/tequila = 100)

/obj/item/reagent_containers/cup/glass/bottle/tequila/get_ru_names()
	return alist(
		NOMINATIVE = "текила \"Гарантированно Качественная Каккаво\"",
		GENITIVE = "текилы \"Гарантированно Качественная Каккаво\"",
		DATIVE = "текиле \"Гарантированно Качественная Каккаво\"",
		ACCUSATIVE = "текилу \"Гарантированно Качественная Каккаво\"",
		INSTRUMENTAL = "текилой \"Гарантированно Качественная Каккаво\"",
		PREPOSITIONAL = "текиле \"Гарантированно Качественная Каккаво\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/bottleofnothing
	name = "Bottle of Nothing"
	desc = "Бутылка, наполненная Ничем."
	icon_state = "bottleofnothing"
	list_reagents = list(/datum/reagent/consumable/drink/nothing = 100)

/obj/item/reagent_containers/cup/glass/bottle/bottleofnothing/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка \"Ничего\"",
		GENITIVE = "бутылки \"Ничего\"",
		DATIVE = "бутылке \"Ничего\"",
		ACCUSATIVE = "бутылку \"Ничего\"",
		INSTRUMENTAL = "бутылкой \"Ничего\"",
		PREPOSITIONAL = "бутылке \"Ничего\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/bottleofbanana
	name = "Jolly Jug"
	desc = "Кувшин, наполненный банановым соком. Хонк!"
	icon_state = "bottleofjolly"
	list_reagents = list(/datum/reagent/consumable/drink/banana = 100)

/obj/item/reagent_containers/cup/glass/bottle/bottleofbanana/get_ru_names()
	return alist(
		NOMINATIVE = "кувшин бананового сока",
		GENITIVE = "кувшина бананового сока",
		DATIVE = "кувшину бананового сока",
		ACCUSATIVE = "кувшин бананового сока",
		INSTRUMENTAL = "кувшином бананового сока",
		PREPOSITIONAL = "кувшине бананового сока",
	)

/obj/item/reagent_containers/cup/glass/bottle/patron
	name = "Roca Patron Silver"
	desc = "Премиальная текила с серебряным отливом, которую подают в ночных клубах по всей галактике."
	icon_state = "patronbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/patron = 100)

/obj/item/reagent_containers/cup/glass/bottle/patron/get_ru_names()
	return alist(
		NOMINATIVE = "текила \"Рока Патрон Сильвер\"",
		GENITIVE = "текилы \"Рока Патрон Сильвер\"",
		DATIVE = "текиле \"Рока Патрон Сильвер\"",
		ACCUSATIVE = "текилу \"Рока Патрон Сильвер\"",
		INSTRUMENTAL = "текилой \"Рока Патрон Сильвер\"",
		PREPOSITIONAL = "текиле \"Рока Патрон Сильвер\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/rum
	name = "Captain Pete's Cuban Spiced Rum"
	desc = "Как сказал однажды мой шкипер: \"Если бледная смерть с трепетным ужасом сделает космическую пустоту нашим последним пристанищем, Бог, слышащий, как клубится тьма космоса, соизволит спасти нашу молящуюся душу\"."
	icon_state = "rumbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/rum = 100)

/obj/item/reagent_containers/cup/glass/bottle/rum/get_ru_names()
	return alist(
		NOMINATIVE = "ром \"Кубинский Пряный Капитана Пита\"",
		GENITIVE = "рома \"Кубинский Пряный Капитана Пита\"",
		DATIVE = "рому \"Кубинский Пряный Капитана Пита\"",
		ACCUSATIVE = "ром \"Кубинский Пряный Капитана Пита\"",
		INSTRUMENTAL = "ромом \"Кубинский Пряный Капитана Пита\"",
		PREPOSITIONAL = "роме \"Кубинский Пряный Капитана Пита\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/holywater
	name = "flask of holy water"
	desc = "Кувшин со святой водой, такие обычно стоят в церквях."
	icon_state = "holyflask"
	list_reagents = list(/datum/reagent/holywater = 100)

/obj/item/reagent_containers/cup/glass/bottle/holywater/get_ru_names()
	return alist(
		NOMINATIVE = "кувшин святой воды",
		GENITIVE = "кувшина святой воды",
		DATIVE = "кувшину святой воды",
		ACCUSATIVE = "кувшин святой воды",
		INSTRUMENTAL = "кувшином святой воды",
		PREPOSITIONAL = "кувшине святой воды",
	)

/obj/item/reagent_containers/cup/glass/bottle/holywater/hell
	desc = "Кувшин со святой водой... который пробыл в чреве Некрополя слишком долго."
	list_reagents = list(/datum/reagent/hellwater = 100)

/obj/item/reagent_containers/cup/glass/bottle/vermouth
	name = "Goldeneye Vermouth"
	desc = "Сладкая, сладкая сухость..."
	icon_state = "vermouthbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/vermouth = 100)

/obj/item/reagent_containers/cup/glass/bottle/vermouth/get_ru_names()
	return alist(
		NOMINATIVE = "вермут \"Золотой Глаз\"",
		GENITIVE = "вермута \"Золотой Глаз\"",
		DATIVE = "вермуту \"Золотой Глаз\"",
		ACCUSATIVE = "вермут \"Золотой Глаз\"",
		INSTRUMENTAL = "вермутом \"Золотой Глаз\"",
		PREPOSITIONAL = "вермуте \"Золотой Глаз\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/kahlua
	name = "Robert Robust's Coffee Liqueur"
	desc = "Широко известный мексиканский ликёр \"Калуа\" со вкусом кофе. Производится с 1936 года."
	icon_state = "kahluabottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/kahlua = 100)

/obj/item/reagent_containers/cup/glass/bottle/kahlua/get_ru_names()
	return alist(
		NOMINATIVE = "ликёр \"Роберт Робаст\"",
		GENITIVE = "ликёра \"Роберт Робаст\"",
		DATIVE = "ликёру \"Роберт Робаст\"",
		ACCUSATIVE = "ликёр \"Роберт Робаст\"",
		INSTRUMENTAL = "ликёром \"Роберт Робаст\"",
		PREPOSITIONAL = "ликёре \"Роберт Робаст\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/goldschlager
	name = "College Girl Goldschlager"
	desc = "Потому что они единственные, кто будет пить шнапс с корицей 100%-ой пробы."
	icon_state = "goldschlagerbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/goldschlager = 100)

/obj/item/reagent_containers/cup/glass/bottle/goldschlager/get_ru_names()
	return alist(
		NOMINATIVE = "шнапс \"Голдшлягер Студенческий\"",
		GENITIVE = "шнапса \"Голдшлягер Студенческий\"",
		DATIVE = "шнапсу \"Голдшлягер Студенческий\"",
		ACCUSATIVE = "шнапс \"Голдшлягер Студенческий\"",
		INSTRUMENTAL = "шнапсом \"Голдшлягер Студенческий\"",
		PREPOSITIONAL = "шнапсе \"Голдшлягер Студенческий\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/cognac
	name = "Chateau De Baton Premium Cognac"
	desc = "Коньяк премиального качества, изготовленный путём многочисленных дистилляций и многолетней выдержки."
	icon_state = "cognacbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/cognac = 100)

/obj/item/reagent_containers/cup/glass/bottle/cognac/get_ru_names()
	return alist(
		NOMINATIVE = "коньяк \"Шато Дэ Батон\"",
		GENITIVE = "коньяка \"Шато Дэ Батон\"",
		DATIVE = "коньяку \"Шато Дэ Батон\"",
		ACCUSATIVE = "коньяк \"Шато Дэ Батон\"",
		INSTRUMENTAL = "коньяком \"Шато Дэ Батон\"",
		PREPOSITIONAL = "коньяке \"Шато Дэ Батон\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/wine
	name = "Doublebeard Bearded Special Wine"
	desc = "Слабая аура беспокойства и боли в заднице окружает эту бутылку."
	icon_state = "winebottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/wine = 100)

/obj/item/reagent_containers/cup/glass/bottle/wine/get_ru_names()
	return alist(
		NOMINATIVE = "вино \"Особое Двухбородое\"",
		GENITIVE = "вина \"Особое Двухбородое\"",
		DATIVE = "вину \"Особое Двухбородое\"",
		ACCUSATIVE = "вино \"Особое Двухбородое\"",
		INSTRUMENTAL = "вином \"Особое Двухбородое\"",
		PREPOSITIONAL = "вине \"Особое Двухбородое\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/absinthe
	name = "Yellow Marquee Absinthe"
	desc = "Крепкий алкогольный напиток, сваренный и распространяемый компанией \"Жёлтый Шатёр\"."
	icon_state = "absinthebottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/absinthe = 100)

/obj/item/reagent_containers/cup/glass/bottle/absinthe/get_ru_names()
	return alist(
		NOMINATIVE = "абсент \"Жёлтый Шахтёр\"",
		GENITIVE = "абсента \"Жёлтый Шахтёр\"",
		DATIVE = "абсенту \"Жёлтый Шахтёр\"",
		ACCUSATIVE = "абсент \"Жёлтый Шахтёр\"",
		INSTRUMENTAL = "абсентом \"Жёлтый Шахтёр\"",
		PREPOSITIONAL = "абсенте \"Жёлтый Шахтёр\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/absinthe/premium
	name = "Gwyn's Premium Absinthe"
	desc = "Крепкий алкогольный напиток, почти заставляющий забыть о пепле в лёгких."
	icon_state = "absinthepremium"

/obj/item/reagent_containers/cup/glass/bottle/absinthe/premium/get_ru_names()
	return alist(
		NOMINATIVE = "абсент \"Премиальный от Гвена\"",
		GENITIVE = "абсента \"Премиальный от Гвена\"",
		DATIVE = "абсенту \"Премиальный от Гвена\"",
		ACCUSATIVE = "абсент \"Премиальный от Гвена\"",
		INSTRUMENTAL = "абсентом \"Премиальный от Гвена\"",
		PREPOSITIONAL = "абсенте \"Премиальный от Гвена\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/hcider
	name = "Jian Hard Cider"
	desc = "Яблочный сок для взрослых."
	icon_state = "hcider"
	volume = 50
	list_reagents = list(/datum/reagent/consumable/ethanol/suicider = 50)

/obj/item/reagent_containers/cup/glass/bottle/hcider/get_ru_names()
	return alist(
		NOMINATIVE = "сидр \"Цзянь Крепкий\"",
		GENITIVE = "сидра \"Цзянь Крепкий\"",
		DATIVE = "сидру \"Цзянь Крепкий\"",
		ACCUSATIVE = "сидр \"Цзянь Крепкий\"",
		INSTRUMENTAL = "сидром \"Цзянь Крепкий\"",
		PREPOSITIONAL = "сидре \"Цзянь Крепкий\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/fernet
	name = "Fernet Bronca"
	desc = "Бутылка фернета, произведенного на космической станции \"Кордоба\"."
	icon_state = "fernetbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/fernet = 100)

/obj/item/reagent_containers/cup/glass/bottle/fernet/get_ru_names()
	return alist(
		NOMINATIVE = "фернет \"Фернет Бронка\"",
		GENITIVE = "фернета \"Фернет Бронка\"",
		DATIVE = "фернету \"Фернет Бронка\"",
		ACCUSATIVE = "фернет \"Фернет Бронка\"",
		INSTRUMENTAL = "фернетом \"Фернет Бронка\"",
		PREPOSITIONAL = "фернете \"Фернет Бронка\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/aperol
	name = "Jungle Aperol Aperitivo"
	desc = "Настоящая засажа для вашей печени."
	icon_state = "aperolbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/aperol = 100)

/obj/item/reagent_containers/cup/glass/bottle/aperol/get_ru_names()
	return alist(
		NOMINATIVE = "апероль \"Джунгли Аперитив\"",
		GENITIVE = "апероля \"Джунгли Аперитив\"",
		DATIVE = "аперолю \"Джунгли Аперитив\"",
		ACCUSATIVE = "апероль \"Джунгли Аперитив\"",
		INSTRUMENTAL = "аперолем \"Джунгли Аперитив\"",
		PREPOSITIONAL = "апероле \"Джунгли Аперитив\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/jagermeister
	name = "Infused Space Jaegermeister"
	desc = "Das ist des Jägers Ehrenschild, daß er beschützt und hegt sein Wild, weidmännisch jagt, wie sich gehört, den Schöpfer im Geschöpfe ehrt."
	icon_state = "jagermeisterbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/jagermeister = 100)

/obj/item/reagent_containers/cup/glass/bottle/jagermeister/get_ru_names()
	return alist(
		NOMINATIVE = "ягермейстер \"Космически Настоенный\"",
		GENITIVE = "ягермейстера \"Космически Настоенный\"",
		DATIVE = "ягермейстеру \"Космически Настоенный\"",
		ACCUSATIVE = "ягермейстер \"Космически Настоенный\"",
		INSTRUMENTAL = "ягермейстером \"Космически Настоенный\"",
		PREPOSITIONAL = "ягермастере \"Космически Настоенный\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/schnaps
	name = "Grainy Mint Schnapps"
	desc = "Настоящий ужас для истинного ценителя, высококачественный мятный шнапс."
	icon_state = "schnapsbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/schnaps = 100)

/obj/item/reagent_containers/cup/glass/bottle/schnaps/get_ru_names()
	return alist(
		NOMINATIVE = "шнапс \"Мятный Зерновой\"",
		GENITIVE = "шнапса \"Мятный Зерновой\"",
		DATIVE = "шнапсу \"Мятный Зерновой\"",
		ACCUSATIVE = "шнапс \"Мятный Зерновой\"",
		INSTRUMENTAL = "шнапсом \"Мятный Зерновой\"",
		PREPOSITIONAL = "шнапсе \"Мятный Зерновой\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/sheridan
	name = "Sheridan's Coffee Layered"
	desc = "Двойное чудо с новой инновационной шеей, намного лучше, чем у вас."
	icon_state = "sheridanbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/sheridan = 100)

/obj/item/reagent_containers/cup/glass/bottle/sheridan/get_ru_names()
	return alist(
		NOMINATIVE = "ликёр \"Шериданс Кофейный\"",
		GENITIVE = "ликёра \"Шериданс Кофейный\"",
		DATIVE = "ликёру \"Шериданс Кофейный\"",
		ACCUSATIVE = "ликёр \"Шериданс Кофейный\"",
		INSTRUMENTAL = "ликёром \"Шериданс Кофейный\"",
		PREPOSITIONAL = "ликёре \"Шериданс Кофейный\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/bitter
	name = "Vacuum Cherry Bitter"
	desc = "Постарайтесь не задохнуться, выпив такую чудесную горечь."
	icon_state = "bitterbottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/bitter = 50)

/obj/item/reagent_containers/cup/glass/bottle/bitter/get_ru_names()
	return alist(
		NOMINATIVE = "битер \"Вакуумный Вишнёвый\"",
		GENITIVE = "битера \"Вакуумный Вишнёвый\"",
		DATIVE = "битеру \"Вакуумный Вишнёвый\"",
		ACCUSATIVE = "битер \"Вакуумный Вишнёвый\"",
		INSTRUMENTAL = "битером \"Вакуумный Вишнёвый\"",
		PREPOSITIONAL = "битере \"Вакуумный Вишнёвый\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/bluecuracao
	name = "Grenadier Blue Curacao"
	desc = "Взрыв — это искусство, но синий взрыв намного лучше."
	icon_state = "bluecuracao"
	list_reagents = list(/datum/reagent/consumable/ethanol/bluecuracao = 100)

/obj/item/reagent_containers/cup/glass/bottle/bluecuracao/get_ru_names()
	return alist(
		NOMINATIVE = "кюрасао \"Гренадёрский Синий\"",
		GENITIVE = "кюрасао \"Гренадёрский Синий\"",
		DATIVE = "кюрасао \"Гренадёрский Синий\"",
		ACCUSATIVE = "кюрасао \"Гренадёрский Синий\"",
		INSTRUMENTAL = "кюрасао \"Гренадёрский Синий\"",
		PREPOSITIONAL = "кюрасао \"Гренадёрский Синий\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/sambuka
	name = "The Headless Horseman's Sambuka"
	desc = "Я не пил самбуку с тех пор, как мне было двадцать."
	icon_state = "sambukabottle"
	list_reagents = list(/datum/reagent/consumable/ethanol/sambuka = 100)

/obj/item/reagent_containers/cup/glass/bottle/sambuka/get_ru_names()
	return alist(
		NOMINATIVE = "самбука \"Безголовый Всадник\"",
		GENITIVE = "самбуки \"Безголовый Всадник\"",
		DATIVE = "самбуке \"Безголовый Всадник\"",
		ACCUSATIVE = "самбуку \"Безголовый Всадник\"",
		INSTRUMENTAL = "самбукой \"Безголовый Всадник\"",
		PREPOSITIONAL = "самбуке \"Безголовый Всадник\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/arrogant_green_rat
	name = "Arrogant Green Rat"
	desc = "Лучшее вино из райского города, где трава зелёная, а девушки красивые."
	icon_state = "arrogant_green_rat"
	list_reagents = list(/datum/reagent/consumable/ethanol/wine = 100)

/obj/item/reagent_containers/cup/glass/bottle/arrogant_green_rat/get_ru_names()
	return alist(
		NOMINATIVE = "вино \"Высокомерная Зелёная Крыса\"",
		GENITIVE = "вина \"Высокомерная Зелёная Крыса\"",
		DATIVE = "вину \"Высокомерная Зелёная Крыса\"",
		ACCUSATIVE = "вино \"Высокомерная Зелёная Крыса\"",
		INSTRUMENTAL = "вином \"Высокомерная Зелёная Крыса\"",
		PREPOSITIONAL = "вине \"Высокомерная Зелёная Крыса\"",
	)

// MARK: Champagne
/obj/item/reagent_containers/cup/glass/bottle/champagne
	name = "Sparkling Sunny Champagne"
	desc = "Бутылка чистого обжигающего солнца, готовая поразить ваш мозг."
	icon_state = "champagne_bottle"
	base_icon_state = "champagne_bottle"
	initial_reagent_flags = TRANSPARENT
	list_reagents = list(/datum/reagent/consumable/ethanol/champagne = 100)
	drink_type = ALCOHOL
	/// Basic chance of succesful sabrage; increases the chance per 1 force of the attacking sharp item.
	var/sabrage_success_percentile = 5
	/// Whether this bottle was a victim of a successful sabrage attempt.
	var/sabraged = FALSE

/obj/item/reagent_containers/cup/glass/bottle/champagne/get_ru_names()
	return alist(
		NOMINATIVE = "шампанское \"Сверкающее Солнце\"",
		GENITIVE = "шампанского \"Сверкающее Солнце\"",
		DATIVE = "шампанскому \"Сверкающее Солнце\"",
		ACCUSATIVE = "шампанское \"Сверкающее Солнце\"",
		INSTRUMENTAL = "шампанским \"Сверкающее Солнце\"",
		PREPOSITIONAL = "шампанском \"Сверкающее Солнце\"",
	)

/obj/item/reagent_containers/cup/glass/bottle/champagne/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	if(!is_open_container())
		if(isnull(held_item) || held_item == src)
			context[SCREENTIP_CONTEXT_LMB] = "Открыть пробку"
			return CONTEXTUAL_SCREENTIP_SET
		if(held_item.get_sharpness())
			context[SCREENTIP_CONTEXT_LMB] = "Сделать сабраж"
			return CONTEXTUAL_SCREENTIP_SET
	return ..()

/obj/item/reagent_containers/cup/glass/bottle/champagne/examine_more(mob/user)
	. = ..()
	if(!in_range(user, src))
		return
	if(!is_open_container())
		. += span_notice("Существует традиционная техника открытия бутылок игристых вин — <i>\"сабраж\"</i>. \
			Она заключается в нанесении точного и резкого удара по горлышку подходящим острым предметом. \
			Умелые сабражисты предпочитают использовать острые <b>сабли</b>, как наиболее удобный и эффектный инструмент.")

/obj/item/reagent_containers/cup/glass/bottle/champagne/attack_self(mob/user)
	if(is_open_container())
		return ..()
	balloon_alert(user, "откупоривание...")
	if(do_after(user, 1 SECONDS, src, max_interact_count = 1))
		return pop_cork(user, sabrage = FALSE, froth_severity = pick(0, 1))

/obj/item/reagent_containers/cup/glass/bottle/champagne/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(is_open_container())
		return NONE

	// TODO: заменить на (tool.get_sharpness() != SHARP_EDGED) после порта системы sharpness с ТГ
	if(!tool.get_sharpness())
		return NONE

	if(tool.force < 5)
		balloon_alert(user, "недостаточно тяжело для удара!")
		return ITEM_INTERACT_BLOCKING

	playsound(user, 'sound/items/unsheath.ogg', 25, TRUE)
	balloon_alert(user, "подготовка к взмаху...")
	if(!do_after(user, 2 SECONDS, src, max_interact_count = 1)) //takes longer because you are supposed to take the foil off the bottle first
		return ITEM_INTERACT_BLOCKING

	// calculate success chance. example: captain's sabre - 15 force = 75% chance
	var/sabrage_chance = (tool.force * sabrage_success_percentile)

	if(prob(sabrage_chance))
		/// Severity of the resulting froth to pass to make_froth()
		var/severity_to_pass
		if(sabrage_chance > 100)
			severity_to_pass = SABRAGE_SEVERITY_ZERO
		else
			switch(sabrage_chance) //the less likely we were to succeed, the more of the drink will end up wasted in froth
				if(1 to 33)
					severity_to_pass = SABRAGE_SEVERITY_HIGH
				if(34 to 66)
					severity_to_pass = SABRAGE_SEVERITY_MEDIUM
				if(67 to 99)
					severity_to_pass = SABRAGE_SEVERITY_LOW
		return pop_cork(user, sabrage = TRUE, froth_severity = severity_to_pass) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

	user.visible_message(
		span_danger("[user] провалива[PLUR_ET_YUT(user)] сабраж и разруба[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] пополам, обливая себя!"),
		span_danger("Вы проваливаете трюк и разрубаете [declent_ru(ACCUSATIVE)] пополам, обливая себя!"),
	)
	// TODO: раскомментировать после порта системы mood_event с ТГ
	// user.add_mood_event("sabrage_fail", /datum/mood_event/sabrage_fail)
	return smash(target = user, break_top = TRUE) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

/obj/item/reagent_containers/cup/glass/bottle/champagne/update_icon_state()
	. = ..()
	if(is_open_container())
		if(sabraged)
			icon_state = "[base_icon_state]_sabrage"
		else
			icon_state = "[base_icon_state]_popped"
	else
		icon_state = base_icon_state

/obj/item/reagent_containers/cup/glass/bottle/champagne/proc/pop_cork(mob/living/user, sabrage, froth_severity)
	if(!sabrage)
		user.visible_message(
			span_danger("[user] ослабля[PLUR_ET_YUT(user)] пробку [declent_ru(GENITIVE)], и она с огромной силой вылетает из бутылки."),
			span_notice("Вы элегантно ослабляете пробку [declent_ru(GENITIVE)], и она с огромной силой вылетает из бутылки."),
		)
	else
		sabraged = TRUE
		user.visible_message(
			span_danger("[user] чисто сруба[PLUR_ET_YUT(user)] пробку [declent_ru(GENITIVE)], отправляя её в полёт с огромной силой."),
			span_notice("Вы элегантно срубаете пробку [declent_ru(GENITIVE)], отправляя её в полёт с огромной силой."),
		)
		// TODO: раскомментировать после порта системы mood_event с ТГ
		/*
		for(var/mob/living/carbon/stunt_witness in view(7, user))
			stunt_witness.clear_mood_event("sabrage_success")
			if(stunt_witness == user)
				stunt_witness.add_mood_event("sabrage_success", /datum/mood_event/sabrage_success)
				continue
			stunt_witness.add_mood_event("sabrage_witness", /datum/mood_event/sabrage_witness)
		*/

	add_container_flags(OPENCONTAINER)
	playsound(src, 'sound/items/champagne_pop.ogg', 70, TRUE)
	update_appearance()
	make_froth(offset_x = 0, offset_y = sabraged ? 13 : 15, intensity = froth_severity) //the y offset for sabraged is lower because the bottle's lip is smashed
	/// Type of cork to fire away
	var/obj/projectile/bullet/cork_to_fire = sabraged ? /obj/projectile/bullet/champagne_cork/sabrage : /obj/projectile/bullet/champagne_cork
	/// Our resulting cork projectile
	var/obj/projectile/bullet/champagne_cork/popped_cork = new cork_to_fire(drop_location())
	popped_cork.firer = user
	popped_cork.firer_source_atom = src
	popped_cork.fire(dir2angle(user.dir) + rand(-30, 30))
	return TRUE

/obj/item/reagent_containers/cup/glass/bottle/champagne/cursed
	sabrage_success_percentile = 0 //force of the sharp item used to sabrage will not increase success chance

/obj/projectile/bullet/champagne_cork
	name = "champagne cork"
	icon = 'icons/obj/drinks/drink_effects.dmi'
	icon_state = "champagne_cork"
	hitsound = 'sound/weapons/genhit.ogg'
	damage = 10
	impact_effect_type = null
	ricochets_max = 3
	ricochet_chance = 70
	range = 7
	knockdown = 2 SECONDS
	var/drop_type = /obj/item/trash/champagne_cork
	var/dropped = FALSE

/obj/projectile/bullet/champagne_cork/get_ru_names()
	return alist(
		NOMINATIVE = "пробка от шампанского",
		GENITIVE = "пробки от шампанского",
		DATIVE = "пробке от шампанского",
		ACCUSATIVE = "пробку от шампанского",
		INSTRUMENTAL = "пробкой от шампанского",
		PREPOSITIONAL = "пробке от шампанского",
	)

// TODO: заменить на AddElement(/datum/element/projectile_drop, drop_type) после порта элемента с ТГ
/obj/projectile/bullet/champagne_cork/on_hit(atom/target, blocked = 0)
	. = ..()
	handle_drop()

/obj/projectile/bullet/champagne_cork/on_range()
	handle_drop()
	..()

/obj/projectile/bullet/champagne_cork/proc/handle_drop()
	if(!dropped && drop_type)
		new drop_type(loc)
		dropped = TRUE

/obj/projectile/bullet/champagne_cork/sabrage
	icon_state = "champagne_cork_sabrage"
	damage = 12
	ricochets_max = 2 //bit heavier
	range = 6
	drop_type = /obj/item/trash/champagne_cork/sabrage

/obj/item/trash/champagne_cork
	name = "champagne cork"
	desc = "Пробка от бутылки шампанского."
	gender = FEMALE
	icon = 'icons/obj/drinks/drink_effects.dmi'
	icon_state = "champagne_cork"
	resistance_flags = NONE

/obj/item/trash/champagne_cork/get_ru_names()
	return alist(
		NOMINATIVE = "пробка от шампанского",
		GENITIVE = "пробки от шампанского",
		DATIVE = "пробке от шампанского",
		ACCUSATIVE = "пробку от шампанского",
		INSTRUMENTAL = "пробкой от шампанского",
		PREPOSITIONAL = "пробке от шампанского",
	)

/obj/item/trash/champagne_cork/sabrage
	desc = "Пробка от бутылки шампанского вместе с чисто срубленным стеклянным горлышком."
	icon_state = "champagne_cork_sabrage"

// MARK: Juice Packs

/**
 * Subtype of glass that don't break, and share a common carton hand state.
 * Meant to be a subtype for use in Molotovs.
 */
/obj/item/reagent_containers/cup/glass/bottle/juice
	item_state = "carton"
	throwforce = 0
	is_glass = FALSE
	tool_behaviour = null

/obj/item/reagent_containers/cup/glass/bottle/juice/orangejuice
	name = "orange juice"
	desc = "Полон витаминов и вкусностей!"
	icon_state = "orangejuice"
	list_reagents = list(/datum/reagent/consumable/drink/orangejuice = 100)

/obj/item/reagent_containers/cup/glass/bottle/juice/orangejuice/get_ru_names()
	return alist(
		NOMINATIVE = "пачка апельсинового сока",
		GENITIVE = "пачки апельсинового сока",
		DATIVE = "пачке апельсинового сока",
		ACCUSATIVE = "пачку апельсинового сока",
		INSTRUMENTAL = "пачкой апельсинового сока",
		PREPOSITIONAL = "пачке апельсинового сока",
	)

/obj/item/reagent_containers/cup/glass/bottle/juice/cream
	name = "milk cream"
	desc = "Это сливки. Сделаны из молока. А что ещё вы думали там найти?"
	icon_state = "cream"
	list_reagents = list(/datum/reagent/consumable/drink/milk/cream = 100)

/obj/item/reagent_containers/cup/glass/bottle/juice/cream/get_ru_names()
	return alist(
		NOMINATIVE = "пачка сливок",
		GENITIVE = "пачки сливок",
		DATIVE = "пачке сливок",
		ACCUSATIVE = "пачку сливок",
		INSTRUMENTAL = "пачкой сливок",
		PREPOSITIONAL = "пачке сливок",
	)

/obj/item/reagent_containers/cup/glass/bottle/juice/tomatojuice
	name = "tomato juice"
	desc = "Ну, по крайней мере, это выглядит как томатный сок. Слишком красное, чтобы сказать точно."
	icon_state = "tomatojuice"
	list_reagents = list(/datum/reagent/consumable/drink/tomatojuice = 100)

/obj/item/reagent_containers/cup/glass/bottle/juice/tomatojuice/get_ru_names()
	return alist(
		NOMINATIVE = "пачка томатного сока",
		GENITIVE = "пачки томатного сока",
		DATIVE = "пачке томатного сока",
		ACCUSATIVE = "пачку томатного сока",
		INSTRUMENTAL = "пачкой томатного сока",
		PREPOSITIONAL = "пачке томатного сока",
	)

/obj/item/reagent_containers/cup/glass/bottle/juice/limejuice
	name = "lime juice"
	desc = "Кисло-сладкая вкуснятина."
	icon_state = "limejuice"
	list_reagents = list(/datum/reagent/consumable/drink/limejuice = 100)

/obj/item/reagent_containers/cup/glass/bottle/juice/limejuice/get_ru_names()
	return alist(
		NOMINATIVE = "пачка лаймового сока",
		GENITIVE = "пачки лаймового сока",
		DATIVE = "пачке лаймового сока",
		ACCUSATIVE = "пачку лаймового сока",
		INSTRUMENTAL = "пачкой лаймового сока",
		PREPOSITIONAL = "пачке лаймового сока",
	)

/obj/item/reagent_containers/cup/glass/bottle/juice/milk
	name = "milk"
	desc = "Мягкое, вкусно и полезное молоко."
	icon_state = "milk"
	list_reagents = list(/datum/reagent/consumable/drink/milk = 100)

/obj/item/reagent_containers/cup/glass/bottle/juice/milk/get_ru_names()
	return alist(
		NOMINATIVE = "пачка молока",
		GENITIVE = "пачки молока",
		DATIVE = "пачке молока",
		ACCUSATIVE = "пачку молока",
		INSTRUMENTAL = "пачкой молока",
		PREPOSITIONAL = "пачке молока",
	)

// MARK: Molotov
/obj/item/reagent_containers/cup/glass/bottle/molotov
	name = "molotov cocktail"
	desc = "Бутылка с зажигательной смесью. Обязательный элемент экипировки любого бунтаря или революционера. Поджигайте и бросайте."
	icon_state = "vodkabottle"
	list_reagents = list()
	heatable = FALSE
	var/active = FALSE
	var/static/list/accelerants = list(
		/datum/reagent/consumable/ethanol,
		/datum/reagent/fuel,
		/datum/reagent/clf3,
		/datum/reagent/phlogiston,
		/datum/reagent/napalm,
		/datum/reagent/hellwater,
		/datum/reagent/plasma,
		/datum/reagent/plasma_dust
	)

/obj/item/reagent_containers/cup/glass/bottle/molotov/get_ru_names()
	return alist(
		NOMINATIVE = "коктейль Молотова",
		GENITIVE = "коктейля Молотова",
		DATIVE = "коктейлю Молотова",
		ACCUSATIVE = "коктейль Молотова",
		INSTRUMENTAL = "коктейлем Молотова",
		PREPOSITIONAL = "коктейле Молотова",
	)

/obj/item/reagent_containers/cup/glass/bottle/molotov/CheckParts(list/parts_list)
	. = ..()
	var/obj/item/reagent_containers/cup/glass/bottle/bottle = locate() in contents
	if(!bottle)
		return
	icon_state = bottle.icon_state
	bottle.reagents.copy_to(src, 100)
	if(!bottle.is_glass)
		is_glass = FALSE

/obj/item/reagent_containers/cup/glass/bottle/molotov/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum, do_splash = FALSE)
	..(hit_atom, throwingdatum, do_splash = FALSE)

/obj/item/reagent_containers/cup/glass/bottle/molotov/smash(atom/target, mob/thrower, datum/thrownthing/throwingdatum, break_top)
	var/firestarter = FALSE
	for(var/datum/reagent/contained_reagent in reagents.reagent_list)
		for(var/accelerant_type in accelerants)
			if(istype(contained_reagent, accelerant_type))
				firestarter = TRUE
				break
	..()
	if(firestarter && active)
		if(!QDELETED(target))
			target.fire_act()
		new /obj/effect/hotspot/fake(get_turf(target))

/obj/item/reagent_containers/cup/glass/bottle/molotov/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(tool.get_temperature() < FIRE_MINIMUM_TEMPERATURE_TO_EXIST || active)
		return NONE

	active = TRUE
	var/turf/bombturf = get_turf(src)
	add_game_logs("has primed a [name] for detonation at [AREACOORD(bombturf)].", user)

	user.visible_message(
		span_danger("[user] поджигает [declent_ru(ACCUSATIVE)]!"),
		span_notice("Вы поджигаете [declent_ru(ACCUSATIVE)]."),
	)
	add_overlay(GLOB.fire_overlay)
	if(!is_glass)
		addtimer(CALLBACK(src, PROC_REF(explode)), 5 SECONDS)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/glass/bottle/molotov/proc/explode()
	if(!active)
		return
	if(get_turf(src))
		var/atom/target = loc
		for(var/i in 1 to 2)
			if(isstorage(target))
				target = target.loc
		splash_reagents(target, allow_closed_splash = TRUE)
		target.fire_act()
	qdel(src)

/obj/item/reagent_containers/cup/glass/bottle/molotov/attack_self(mob/user)
	if(active)
		if(!is_glass)
			to_chat(user, span_danger("Пламя распространилось уже слишком далеко!"))
			return
		to_chat(user, span_notice("Вы гасите пламя у [declent_ru(GENITIVE)]."))
		active = FALSE
		cut_overlay(GLOB.fire_overlay)
		return
	return ..()

#undef BOTTLE_KNOCKDOWN_DEFAULT_DURATION
#undef BOTTLE_FROTH_INTENSITY_LOW
#undef BOTTLE_FROTH_INTENSITY_MEDIUM
#undef BOTTLE_FROTH_INTENSITY_HIGH
#undef SABRAGE_SEVERITY_HIGH
#undef SABRAGE_SEVERITY_MEDIUM
#undef SABRAGE_SEVERITY_LOW
#undef SABRAGE_SEVERITY_ZERO
