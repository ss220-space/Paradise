// Wheat
/obj/item/seeds/wheat
	name = "pack of wheat seeds"
	packet_contents = "семян пшеницы"
	desc = "Возможно, здесь вырастет пшеница. А возможно, и нет."
	icon_state = "seed-wheat"
	species = "wheat"
	plantname = "Wheat Stalks"
	plant_name_ru = "пшеница"
	product = /obj/item/reagent_containers/food/snacks/grown/wheat
	production = 1
	yield = 4
	potency = 15
	icon_dead = "wheat-dead"
	mutatelist = list(/obj/item/seeds/wheat/oat)
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.04)

/obj/item/reagent_containers/food/snacks/grown/wheat
	seed = /obj/item/seeds/wheat
	name = "wheat"
	gender = FEMALE
	desc = "Эх, опять пшеница... Зерно за зерном."
	icon_state = "wheat"
	filling_color = "#F0E68C"
	tastes = list("wheat" = 1)
	bitesize_mod = 2
	distill_reagent = /datum/reagent/consumable/ethanol/beer

/obj/item/reagent_containers/food/snacks/grown/wheat/get_ru_names()
	return alist(
		NOMINATIVE = "пшеница",
		GENITIVE = "пшеницы",
		DATIVE = "пшенице",
		ACCUSATIVE = "пшеницу",
		INSTRUMENTAL = "пшеницей",
		PREPOSITIONAL = "пшенице",
	)

// Oat
/obj/item/seeds/wheat/oat
	name = "pack of oat seeds"
	packet_contents = "семян овса"
	desc = "Возможно, здесь вырастет овёс. А возможно, и нет."
	icon_state = "seed-oat"
	species = "oat"
	plantname = "Oat Stalks"
	plant_name_ru = "овёс"
	product = /obj/item/reagent_containers/food/snacks/grown/oat
	mutatelist = list(/obj/item/seeds/wheat/buckwheat)

/obj/item/reagent_containers/food/snacks/grown/oat
	seed = /obj/item/seeds/wheat/oat
	name = "oat"
	gender = MALE
	desc = "Ешь овёс — быстрее пойдёт кросс."
	icon_state = "oat"
	filling_color = "#556B2F"
	tastes = list("oat" = 1)
	bitesize_mod = 2
	distill_reagent = /datum/reagent/consumable/ethanol/ale

/obj/item/reagent_containers/food/snacks/grown/oat/get_ru_names()
	return alist(
		NOMINATIVE = "овёс",
		GENITIVE = "овса",
		DATIVE = "овсу",
		ACCUSATIVE = "овёс",
		INSTRUMENTAL = "овсом",
		PREPOSITIONAL = "овсе",
	)

// Buckwheat
/obj/item/seeds/wheat/buckwheat
	name = "pack of buckwheat seeds"
	packet_contents = "семян гречихи"
	desc = "Возможно, здесь вырастет гречиха. А возможно, и нет."
	icon_state = "seed-buckwheat"
	species = "buckwheat"
	plantname = "Buckwheat Stalks"
	plant_name_ru = "гречиха"
	product = /obj/item/reagent_containers/food/snacks/grown/buckwheat
	mutatelist = list()

/obj/item/reagent_containers/food/snacks/grown/buckwheat
	seed = /obj/item/seeds/wheat/buckwheat
	name = "buckwheat"
	gender = FEMALE
	desc = "Сами просили."
	icon_state = "buckwheat"
	filling_color = "#8e633c"
	bitesize_mod = 2
	tastes = list("buckwheat" = 1)
	can_distill = FALSE

/obj/item/reagent_containers/food/snacks/grown/buckwheat/get_ru_names()
	return alist(
		NOMINATIVE = "гречиха",
		GENITIVE = "гречихи",
		DATIVE = "гречихе",
		ACCUSATIVE = "гречиху",
		INSTRUMENTAL = "гречихой",
		PREPOSITIONAL = "гречихе",
	)

// Rice
/obj/item/seeds/wheat/rice
	name = "pack of rice seeds"
	packet_contents = "семян риса"
	desc = "Возможно, здесь вырастет рис. А возможно, и нет."
	icon_state = "seed-rice"
	species = "rice"
	plantname = "Rice Stalks"
	plant_name_ru = "рис"
	product = /obj/item/reagent_containers/food/snacks/grown/rice
	mutatelist = list()
	growthstages = 3

/obj/item/reagent_containers/food/snacks/grown/rice
	seed = /obj/item/seeds/wheat/rice
	name = "rice"
	gender = MALE
	desc = "Рад с Вами порисоваться."
	icon_state = "rice"
	filling_color = "#FAFAD2"
	bitesize_mod = 2
	tastes = list("rice" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/sake

/obj/item/reagent_containers/food/snacks/grown/rice/get_ru_names()
	return alist(
		NOMINATIVE = "рис",
		GENITIVE = "риса",
		DATIVE = "рису",
		ACCUSATIVE = "рис",
		INSTRUMENTAL = "рисом",
		PREPOSITIONAL = "рисе",
	)

//Meatwheat - grows into synthetic meat
/obj/item/seeds/wheat/meat
	name = "pack of meatwheat seeds"
	packet_contents = "семян мясопшеницы"
	desc = "Если Вы хотели свести вегетарианца с ума, вот Ваш шанс."
	icon_state = "seed-meatwheat"
	species = "meatwheat"
	plantname = "Meatwheat"
	plant_name_ru = "мясопшеница"
	product = /obj/item/reagent_containers/food/snacks/grown/meatwheat
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/protein = 0.04)

/obj/item/reagent_containers/food/snacks/grown/meatwheat
	name = "meatwheat"
	gender = FEMALE
	desc = "Стебли пшеницы, пропитанные кровью. Если их размять и хорошенько прищуриться, получится что-то похожее на мясо."
	icon_state = "meatwheat"
	filling_color = rgb(150, 0, 0)
	bitesize_mod = 2
	seed = /obj/item/seeds/wheat/meat
	tastes = list("meatwheat" = 1)
	can_distill = FALSE

/obj/item/reagent_containers/food/snacks/grown/meatwheat/get_ru_names()
	return alist(
		NOMINATIVE = "мясопшеница",
		GENITIVE = "мясопшеницы",
		DATIVE = "мясопшенице",
		ACCUSATIVE = "мясопшеницу",
		INSTRUMENTAL = "мясопшеницей",
		PREPOSITIONAL = "мясопшенице",
	)

/obj/item/reagent_containers/food/snacks/grown/meatwheat/attack_self(mob/living/user)
	user.visible_message(span_notice("[user] размина[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] до состояния фарша."), span_notice("Вы разминаете [declent_ru(ACCUSATIVE)]. Получается нечто похожее на мясо."))
	playsound(user, 'sound/effects/blobattack.ogg', 50, TRUE)
	var/obj/item/reagent_containers/food/snacks/meat/meatwheat/M = new(drop_location())
	user.temporarily_remove_item_from_inventory(src)
	qdel(src)
	user.put_in_hands(M, ignore_anim = FALSE)
	return 1
