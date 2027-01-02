// Berries
/obj/item/seeds/berry
	name = "pack of berry seeds"
	packet_contents = "семян ягодного куста"
	desc = "Из этих семян вырастает ягодный куст."
	icon_state = "seed-berry"
	species = "berry"
	plantname = "Berry Bush"
	plant_name_ru = "ягодный куст"
	product = /obj/item/reagent_containers/food/snacks/grown/berries
	lifespan = 20
	maturation = 5
	production = 5
	yield = 2
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "berry-grow" // Uses one growth icons set for all the subtypes
	icon_dead = "berry-dead" // Same for the dead icon
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/berry/glow, /obj/item/seeds/berry/poison)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/berries
	seed = /obj/item/seeds/berry
	name = "bunch of berries"
	gender = FEMALE
	desc = "Питательно!"
	icon_state = "berrypile"
	filling_color = "#FF00FF"
	bitesize_mod = 2
	tastes = list("berry" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/gin

/obj/item/reagent_containers/food/snacks/grown/berries/get_ru_names()
	return alist(
		NOMINATIVE = "горсть ягод",
		GENITIVE = "горсти ягод",
		DATIVE = "горсти ягод",
		ACCUSATIVE = "горсть ягод",
		INSTRUMENTAL = "горстью ягод",
		PREPOSITIONAL = "горсти ягод",
	)

// Poison Berries
/obj/item/seeds/berry/poison
	name = "pack of poison-berry seeds"
	packet_contents = "семян ядовитых ягод"
	desc = "Из этих семян вырастает куст ядовитых ягод."
	icon_state = "seed-poisonberry"
	species = "poisonberry"
	plantname = "Poison-Berry Bush"
	plant_name_ru = "куст ядовитых ягод"
	product = /obj/item/reagent_containers/food/snacks/grown/berries/poison
	mutatelist = list(/obj/item/seeds/berry/death)
	reagents_add = list(/datum/reagent/cyanide = 0.15, /datum/reagent/staminatoxin = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 10 // Mildly poisonous berries are common in reality

/obj/item/reagent_containers/food/snacks/grown/berries/poison
	seed = /obj/item/seeds/berry/poison
	name = "bunch of poison-berries"
	desc = "Вкус такой, что умереть можно!"
	icon_state = "poisonberrypile"
	filling_color = "#C71585"
	tastes = list("poison-berry" = 1)
	distill_reagent = null
	wine_power = 0.35

/obj/item/reagent_containers/food/snacks/grown/berries/poison/get_ru_names()
	return alist(
		NOMINATIVE = "горсть ядовитых ягод",
		GENITIVE = "горсти ядовитых ягод",
		DATIVE = "горсти ядовитых ягод",
		ACCUSATIVE = "горсть ядовитых ягод",
		INSTRUMENTAL = "горстью ядовитых ягод",
		PREPOSITIONAL = "горсти ядовитых ягод",
	)

// Death Berries
/obj/item/seeds/berry/death
	name = "pack of death-berry seeds"
	packet_contents = "семян смертоягод"
	desc = "Из этих семян вырастает куст смертоягод."
	icon_state = "seed-deathberry"
	species = "deathberry"
	plantname = "Death Berry Bush"
	plant_name_ru = "куст смертоягод"
	product = /obj/item/reagent_containers/food/snacks/grown/berries/death
	lifespan = 30
	potency = 50
	mutatelist = list()
	reagents_add = list(/datum/reagent/coniine = 0.08, /datum/reagent/staminatoxin = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 30

/obj/item/reagent_containers/food/snacks/grown/berries/death
	seed = /obj/item/seeds/berry/death
	name = "bunch of death-berries"
	desc = "Вкус такой, что умереть можно!"
	icon_state = "deathberrypile"
	filling_color = "#708090"
	tastes = list("death-berry" = 1)
	distill_reagent = null
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/berries/death/get_ru_names()
	return alist(
		NOMINATIVE = "горсть смертоягод",
		GENITIVE = "горсти смертоягод",
		DATIVE = "горсти смертоягод",
		ACCUSATIVE = "горсть смертоягод",
		INSTRUMENTAL = "горстью смертоягод",
		PREPOSITIONAL = "горсти смертоягод",
	)

// Glow Berries
/obj/item/seeds/berry/glow
	name = "pack of glow-berry seeds"
	packet_contents = "семян светоягод"
	desc = "Из этих семян вырастает куст светоягод."
	icon_state = "seed-glowberry"
	species = "glowberry"
	plantname = "Glow-Berry Bush"
	plant_name_ru = "куст светоягод"
	product = /obj/item/reagent_containers/food/snacks/grown/berries/glow
	lifespan = 30
	endurance = 25
	mutatelist = list()
	genes = list(/datum/plant_gene/trait/glow/berry , /datum/plant_gene/trait/noreact, /datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/uranium = 0.25, /datum/reagent/iodine = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/berries/glow
	seed = /obj/item/seeds/berry/glow
	name = "bunch of glow-berries"
	desc = "Ягоды испускают мягкий свет."
	icon_state = "glowberrypile"
	filling_color = "#7CFC00"
	origin_tech = "plasmatech=6"
	light_color = "#006622"
	distill_reagent = null
	wine_power = 0.6
	tastes = list("glow-berry" = 1)
	wine_flavor = "warmth"

/obj/item/reagent_containers/food/snacks/grown/berries/glow/get_ru_names()
	return alist(
		NOMINATIVE = "горсть светоягод",
		GENITIVE = "горсти светоягод",
		DATIVE = "горсти светоягод",
		ACCUSATIVE = "горсть светоягод",
		INSTRUMENTAL = "горстью светоягод",
		PREPOSITIONAL = "горсти светоягод",
	)

// Cherries
/obj/item/seeds/cherry
	name = "pack of cherry pits"
	packet_contents = "вишнёвых косточек"
	desc = "Осторожно, не сломайте о них зуб."
	icon_state = "seed-cherry"
	species = "cherry"
	plantname = "Cherry Tree"
	plant_name_ru = "вишня"
	product = /obj/item/reagent_containers/food/snacks/grown/cherries
	lifespan = 35
	endurance = 35
	maturation = 5
	production = 5
	growthstages = 5
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "cherry-grow"
	icon_dead = "cherry-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/cherry/blue)
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.07, /datum/reagent/consumable/sugar = 0.07)

/obj/item/reagent_containers/food/snacks/grown/cherries
	seed = /obj/item/seeds/cherry
	name = "cherries"
	gender = PLURAL
	desc = "Отличное украшение для десерта!"
	icon_state = "cherry"
	filling_color = "#FF0000"
	bitesize_mod = 2
	tastes = list("cherry" = 1)
	wine_power = 0.3

/obj/item/reagent_containers/food/snacks/grown/cherries/get_ru_names()
	return alist(
		NOMINATIVE = "вишни",
		GENITIVE = "вишен",
		DATIVE = "вишням",
		ACCUSATIVE = "вишни",
		INSTRUMENTAL = "вишнями",
		PREPOSITIONAL = "вишнях",
	)

// Blue Cherries
/obj/item/seeds/cherry/blue
	name = "pack of blue cherry pits"
	packet_contents = "косточек синей вишни"
	desc = "Вишни этого сорта синие."
	icon_state = "seed-bluecherry"
	species = "bluecherry"
	plantname = "Blue Cherry Tree"
	plant_name_ru = "синяя вишня"
	product = /obj/item/reagent_containers/food/snacks/grown/bluecherries
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.07, /datum/reagent/consumable/sugar = 0.07)
	rarity = 10

/obj/item/reagent_containers/food/snacks/grown/bluecherries
	seed = /obj/item/seeds/cherry/blue
	name = "blue cherries"
	gender = PLURAL
	desc = "Вишни как вишни, только синие."
	icon_state = "bluecherry"
	filling_color = "#6495ED"
	bitesize_mod = 2
	tastes = list("blue cherry" = 1)
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/bluecherries/get_ru_names()
	return alist(
		NOMINATIVE = "синие вишни",
		GENITIVE = "синих вишен",
		DATIVE = "синим вишням",
		ACCUSATIVE = "синие вишни",
		INSTRUMENTAL = "синими вишнями",
		PREPOSITIONAL = "синих вишнях",
	)

// Grapes
/obj/item/seeds/grape
	name = "pack of grape seeds"
	packet_contents = "семян винограда"
	desc = "Из этих семян вырастает виноградная лоза."
	icon_state = "seed-grapes"
	species = "grape"
	plantname = "Grape Vine"
	plant_name_ru = "виноградная лоза"
	product = /obj/item/reagent_containers/food/snacks/grown/grapes
	lifespan = 50
	endurance = 25
	maturation = 3
	production = 5
	yield = 4
	growthstages = 2
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "grape-grow"
	icon_dead = "grape-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/grape/green)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1, /datum/reagent/consumable/sugar = 0.1)

/obj/item/reagent_containers/food/snacks/grown/grapes
	seed = /obj/item/seeds/grape
	name = "bunch of grapes"
	gender = FEMALE
	desc = "Питательно!"
	icon_state = "grapes"
	dried_type = /obj/item/reagent_containers/food/snacks/no_raisin/healthy
	filling_color = "#FF1493"
	bitesize_mod = 2
	tastes = list("grapes" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/wine

/obj/item/reagent_containers/food/snacks/grown/grapes/get_ru_names()
	return alist(
		NOMINATIVE = "гроздь винограда",
		GENITIVE = "грозди винограда",
		DATIVE = "грозди винограда",
		ACCUSATIVE = "гроздь винограда",
		INSTRUMENTAL = "гроздью винограда",
		PREPOSITIONAL = "грозди винограда",
	)

// Green Grapes
/obj/item/seeds/grape/green
	name = "pack of green grape seeds"
	packet_contents = "семян зелёного винограда"
	desc = "Из этих семян вырастает лоза зелёного винограда."
	icon_state = "seed-greengrapes"
	species = "greengrape"
	plantname = "Green-Grape Vine"
	plant_name_ru = "лоза зелёного винограда"
	product = /obj/item/reagent_containers/food/snacks/grown/grapes/green
	reagents_add = list(/datum/reagent/medicine/kelotane = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1, /datum/reagent/consumable/sugar = 0.1)
	// No rarity: technically it's a beneficial mutant, but it's not exactly "new"...
	mutatelist = list()

/obj/item/reagent_containers/food/snacks/grown/grapes/green
	seed = /obj/item/seeds/grape/green
	name = "bunch of green grapes"
	icon_state = "greengrapes"
	filling_color = "#7FFF00"
	tastes = list("green grape" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/cognac

/obj/item/reagent_containers/food/snacks/grown/grapes/green/get_ru_names()
	return alist(
		NOMINATIVE = "гроздь зелёного винограда",
		GENITIVE = "грозди зелёного винограда",
		DATIVE = "грозди зелёного винограда",
		ACCUSATIVE = "гроздь зелёного винограда",
		INSTRUMENTAL = "гроздью зелёного винограда",
		PREPOSITIONAL = "грозди зелёного винограда",
	)
