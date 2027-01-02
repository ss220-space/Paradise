// Eggplant
/obj/item/seeds/eggplant
	name = "pack of eggplant seeds"
	packet_contents = "семян баклажана"
	desc = "Из этих семян вырастают ягоды, которые совсем не похожи на яйца."
	icon_state = "seed-eggplant"
	species = "eggplant"
	plantname = "Eggplants"
	plant_name_ru = "баклажан"
	product = /obj/item/reagent_containers/food/snacks/grown/eggplant
	yield = 2
	potency = 20
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "eggplant-grow"
	icon_dead = "eggplant-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/eggplant/eggy)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/eggplant
	seed = /obj/item/seeds/eggplant
	name = "eggplant"
	gender = MALE
	desc = "Вдруг внутри цыплёнок?"
	icon_state = "eggplant"
	filling_color = "#800080"
	bitesize_mod = 2
	tastes = list("eggplant" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/eggplant/get_ru_names()
	return alist(
		NOMINATIVE = "баклажан",
		GENITIVE = "баклажана",
		DATIVE = "баклажану",
		ACCUSATIVE = "баклажан",
		INSTRUMENTAL = "баклажаном",
		PREPOSITIONAL = "баклажане",
	)

// Egg-Plant
/obj/item/seeds/eggplant/eggy
	name = "pack of egg-plant seeds"
	packet_contents = "семян яичного баклажана"
	desc = "Из этих семян вырастают ягоды, подозрительно похожие на яйца."
	icon_state = "seed-eggy"
	species = "eggy"
	plantname = "Egg-Plants"
	plant_name_ru = "яичный баклажан"
	product = /obj/item/reagent_containers/food/snacks/grown/shell/eggy
	lifespan = 75
	production = 12
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/shell/eggy
	seed = /obj/item/seeds/eggplant/eggy
	name = "Egg-plant"
	gender = MALE
	desc = "В этом-то уж точно ДОЛЖЕН быть цыплёнок."
	icon_state = "eggyplant"
	trash = /obj/item/reagent_containers/food/snacks/egg
	filling_color = "#F8F8FF"
	bitesize_mod = 2
	tastes = list("egg-plant" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/eggnog

/obj/item/reagent_containers/food/snacks/grown/shell/eggy/get_ru_names()
	return alist(
		NOMINATIVE = "яичный баклажан",
		GENITIVE = "яичного баклажана",
		DATIVE = "яичному баклажану",
		ACCUSATIVE = "яичный баклажан",
		INSTRUMENTAL = "яичным баклажаном",
		PREPOSITIONAL = "яичном баклажане",
	)
