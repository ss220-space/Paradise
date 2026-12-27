// cucumber
/obj/item/seeds/cucumber
	name = "pack of cucumber seeds"
	packet_contents = "семян огурца"
	desc = "Из этих семян вырастает огурец."
	icon_state = "seed-cucumber"
	species = "cucumber"
	plantname = "cucumber Plants"
	plant_name_ru = "огурец"
	product = /obj/item/reagent_containers/food/snacks/grown/cucumber
	lifespan = 40
	endurance = 70
	potency = 30
	yield = 5
	maturation = 8
	weed_rate = 4
	growthstages = 2
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "cucumber-grow"
	icon_dead = "cucumber-dead"
	reagents_add = list(/datum/reagent/water = 0.15, /datum/reagent/medicine/kelotane = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/cucumber
	seed = /obj/item/seeds/cucumber
	name = "cucumber"
	gender = MALE
	desc = "Сила самой земли!"
	icon_state = "cucumber"
	slice_path = /obj/item/reagent_containers/food/snacks/cucumberslice
	slices_num = 5
	filling_color = "#47FF91"
	tastes = list("cucumber" = 1)
	bitesize_mod = 2
	distill_reagent = /datum/reagent/consumable/enzyme

/obj/item/reagent_containers/food/snacks/grown/cucumber/get_ru_names()
	return alist(
		NOMINATIVE = "огурец",
		GENITIVE = "огурца",
		DATIVE = "огурцу",
		ACCUSATIVE = "огурец",
		INSTRUMENTAL = "огурцом",
		PREPOSITIONAL = "огурце",
	)
