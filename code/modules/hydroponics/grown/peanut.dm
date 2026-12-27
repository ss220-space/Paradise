// Peanuts
/obj/item/seeds/peanuts
	name = "pack of peanut seeds"
	packet_contents = "семян арахиса"
	desc = "Из этих семян вырастает арахис."
	icon_state = "seed-potato"
	species = "potato"
	plantname = "Peanut Vines"
	plant_name_ru = "арахис"
	product = /obj/item/reagent_containers/food/snacks/grown/peanuts
	lifespan = 30
	maturation = 10
	production = 1
	yield = 4
	growthstages = 4
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "potato-grow"
	icon_dead = "potato-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/peanuts
	seed = /obj/item/seeds/peanuts
	name = "patch of peanuts"
	gender = FEMALE
	desc = "Если у Вас космическая аллергия, лучше пройти мимо."
	icon_state = "peanuts"
	tastes = list("peanut" = 1, "nuttiness" = 1)

/obj/item/reagent_containers/food/snacks/grown/peanuts/get_ru_names()
	return alist(
		NOMINATIVE = "горсть арахиса",
		GENITIVE = "горсти арахиса",
		DATIVE = "горсти арахиса",
		ACCUSATIVE = "горсть арахиса",
		INSTRUMENTAL = "горстью арахиса",
		PREPOSITIONAL = "горсти арахиса",
	)
