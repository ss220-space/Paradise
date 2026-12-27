// Tobacco
/obj/item/seeds/tobacco
	name = "pack of tobacco seeds"
	packet_contents = "семян табака"
	desc = "Из этих семян вырастает табак."
	icon_state = "seed-tobacco"
	species = "tobacco"
	plantname = "Tobacco Plant"
	plant_name_ru = "табак"
	product = /obj/item/reagent_containers/food/snacks/grown/tobacco
	lifespan = 20
	maturation = 5
	production = 5
	yield = 10
	growthstages = 3
	icon_dead = "tobacco-dead"
	mutatelist = list(/obj/item/seeds/tobacco/space)
	reagents_add = list(/datum/reagent/nicotine = 0.03, /datum/reagent/consumable/nutriment/plantmatter = 0.03)

/obj/item/reagent_containers/food/snacks/grown/tobacco
	seed = /obj/item/seeds/tobacco
	name = "tobacco leaves"
	gender = PLURAL
	desc = "Если высушить, пойдут на самокрутки."
	icon_state = "tobacco_leaves"
	tastes = list("tobacco" = 1)
	filling_color = "#008000"
	distill_reagent = "creme_de_menthe" //Menthol, I guess.

/obj/item/reagent_containers/food/snacks/grown/tobacco/get_ru_names()
	return alist(
		NOMINATIVE = "листья табака",
		GENITIVE = "листьев табака",
		DATIVE = "листьям табака",
		ACCUSATIVE = "листья табака",
		INSTRUMENTAL = "листьями табака",
		PREPOSITIONAL = "листьях табака",
	)

// Space Tobacco
/obj/item/seeds/tobacco/space
	name = "pack of space tobacco seeds"
	packet_contents = "семян космического табака"
	desc = "Из этих семян вырастает космический табак."
	icon_state = "seed-stobacco"
	species = "stobacco"
	plantname = "Space Tobacco Plant"
	plant_name_ru = "космический табак"
	product = /obj/item/reagent_containers/food/snacks/grown/tobacco/space
	mutatelist = list()
	reagents_add = list(/datum/reagent/medicine/salbutamol = 0.05, /datum/reagent/nicotine = 0.08, /datum/reagent/consumable/nutriment/plantmatter = 0.03)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/tobacco/space
	seed = /obj/item/seeds/tobacco/space
	name = "space tobacco leaves"
	desc = "Если высушить, пойдут на космические самокрутки."
	icon_state = "stobacco_leaves"
	tastes = list("space tobacco" = 1)
	distill_reagent = null
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/tobacco/space/get_ru_names()
	return alist(
		NOMINATIVE = "листья космического табака",
		GENITIVE = "листьев космического табака",
		DATIVE = "листьям космического табака",
		ACCUSATIVE = "листья космического табака",
		INSTRUMENTAL = "листьями космического табака",
		PREPOSITIONAL = "листьях космического табака",
	)
