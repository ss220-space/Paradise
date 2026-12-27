// Apple
/obj/item/seeds/apple
	name = "pack of apple seeds"
	packet_contents = "семян яблони"
	desc = "Из этих семян вырастает яблоня."
	icon_state = "seed-apple"
	species = "apple"
	plantname = "Apple Tree"
	plant_name_ru = "яблоня"
	product = /obj/item/reagent_containers/food/snacks/grown/apple
	lifespan = 55
	endurance = 35
	yield = 5
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "apple-grow"
	icon_dead = "apple-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/apple/gold)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/apple
	seed = /obj/item/seeds/apple
	name = "apple"
	desc = "Маленький кусочек рая."
	icon_state = "apple"
	filling_color = "#FF4500"
	bitesize = 100 // Always eat the apple in one bite
	tastes = list("apple" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/cider

/obj/item/reagent_containers/food/snacks/grown/apple/get_ru_names()
	return alist(
		NOMINATIVE = "яблоко",
		GENITIVE = "яблока",
		DATIVE = "яблоку",
		ACCUSATIVE = "яблоко",
		INSTRUMENTAL = "яблоком",
		PREPOSITIONAL = "яблоке",
	)

// Posioned Apple
/obj/item/seeds/apple/poisoned
	name = "pack of a strange apple seeds"
	packet_contents = "семян странной яблони"
	product = /obj/item/reagent_containers/food/snacks/grown/apple/poisoned
	mutatelist = list()
	reagents_add = list(/datum/reagent/cyanide = 0.5, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 50 // Source of cyanide, and hard (almost impossible) to obtain normally.

/obj/item/reagent_containers/food/snacks/grown/apple/poisoned
	seed = /obj/item/seeds/apple/poisoned

// Gold Apple
/obj/item/seeds/apple/gold
	name = "pack of golden apple seeds"
	packet_contents = "семян золотой яблони"
	desc = "Из этих семян вырастает золотая яблоня. Хорошо, что в космосе не водятся жар-птицы."
	icon_state = "seed-goldapple"
	species = "goldapple"
	plantname = "Golden Apple Tree"
	plant_name_ru = "золотая яблоня"
	product = /obj/item/reagent_containers/food/snacks/grown/apple/gold
	maturation = 10
	production = 10
	mutatelist = list()
	reagents_add = list(/datum/reagent/gold = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 40 // Alchemy!

/obj/item/reagent_containers/food/snacks/grown/apple/gold
	seed = /obj/item/seeds/apple/gold
	name = "golden apple"
	desc = "На золотой кожице начертано слово \"Каллисти\" — прекраснейшей."
	icon_state = "goldapple"
	filling_color = "#FFD700"
	origin_tech = "biotech=4;materials=5"
	distill_reagent = null
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/apple/gold/get_ru_names()
	return alist(
		NOMINATIVE = "золотое яблоко",
		GENITIVE = "золотого яблока",
		DATIVE = "золотому яблоку",
		ACCUSATIVE = "золотое яблоко",
		INSTRUMENTAL = "золотым яблоком",
		PREPOSITIONAL = "золотом яблоке",
	)
