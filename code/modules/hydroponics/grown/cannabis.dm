// Cannabis
/obj/item/seeds/cannabis
	name = "pack of cannabis seeds"
	packet_contents = "семян конопли"
	desc = "Облагается налогом."
	icon_state = "seed-cannabis"
	species = "cannabis"
	plantname = "Cannabis Plant"
	plant_name_ru = "конопля"
	product = /obj/item/reagent_containers/food/snacks/grown/cannabis
	maturation = 8
	potency = 20
	growthstages = 1
	growing_icon = 'icons/goonstation/objects/hydroponics.dmi'
	icon_grow = "cannabis-grow" // Uses one growth icons set for all the subtypes
	icon_dead = "cannabis-dead" // Same for the dead icon
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(
		/obj/item/seeds/cannabis/rainbow,
		/obj/item/seeds/cannabis/white,
	)
	reagents_add = list(/datum/reagent/thc = 0.15, /datum/reagent/cbd = 0.15)

/obj/item/seeds/cannabis/rainbow
	name = "pack of rainbow weed seeds"
	packet_contents = "семян радужной конопли"
	desc = "Из этих семян вырастает радужная конопля. Вот это кайф."
	icon_state = "seed-megacannabis"
	species = "megacannabis"
	plantname = "Rainbow Weed"
	plant_name_ru = "радужная конопля"
	product = /obj/item/reagent_containers/food/snacks/grown/cannabis/rainbow
	mutatelist = list(
		/obj/item/seeds/cannabis/death,
		/obj/item/seeds/cannabis/ultimate,
	)
	reagents_add = list(/datum/reagent/lsd = 0.15, /datum/reagent/thc = 0.15, /datum/reagent/cbd = 0.15)
	rarity = 40

/obj/item/seeds/cannabis/death
	name = "pack of deathweed seeds"
	packet_contents = "семян смертельной конопли"
	desc = "Из этих семян вырастает смертельная конопля. Уже не кайф."
	icon_state = "seed-blackcannabis"
	species = "blackcannabis"
	plantname = "Deathweed"
	plant_name_ru = "смертельная конопля"
	product = /obj/item/reagent_containers/food/snacks/grown/cannabis/death
	mutatelist = list()
	reagents_add = list(/datum/reagent/cyanide = 0.35, /datum/reagent/thc = 0.15, /datum/reagent/cbd = 0.15)
	rarity = 40

/obj/item/seeds/cannabis/white
	name = "pack of lifeweed seeds"
	packet_contents = "семян живительной конопли"
	desc = "Алчущему дам даром от источника вечного жора."
	icon_state = "seed-whitecannabis"
	species = "whitecannabis"
	plantname = "Lifeweed"
	plant_name_ru = "живительная конопля"
	product = /obj/item/reagent_containers/food/snacks/grown/cannabis/white
	mutatelist = list(
		/obj/item/seeds/cannabis/death,
		/obj/item/seeds/cannabis/ultimate,
	)
	reagents_add = list(/datum/reagent/medicine/omnizine = 0.35, /datum/reagent/thc = 0.15, /datum/reagent/cbd = 0.15)
	rarity = 40

/obj/item/seeds/cannabis/ultimate
	name = "pack of omega weed seeds"
	packet_contents = "семян омега-конопли"
	desc = "Из этих семян вырастает омега-конопля."
	icon_state = "seed-ocannabis"
	species = "ocannabis"
	plantname = "Omega Weed"
	plant_name_ru = "омега-конопля"
	product = /obj/item/reagent_containers/food/snacks/grown/cannabis/ultimate
	mutatelist = list()
	reagents_add = list(/datum/reagent/lsd = 0.05,
						/datum/reagent/consumable/ethanol/suicider = 0.05,
						/datum/reagent/space_drugs = 0.05,
						/datum/reagent/mercury = 0.05,
						/datum/reagent/lithium = 0.05,
						/datum/reagent/medicine/ephedrine = 0.05,
						/datum/reagent/medicine/haloperidol = 0.05,
						/datum/reagent/methamphetamine = 0.05,
						/datum/reagent/thc = 0.05,
						/datum/reagent/cbd = 0.05,
						/datum/reagent/psilocybin = 0.05,
						/datum/reagent/hairgrownium = 0.05,
						/datum/reagent/ectoplasm = 0.05,
						/datum/reagent/bath_salts = 0.05,
						/datum/reagent/itching_powder = 0.05,
						/datum/reagent/crank = 0.05,
						/datum/reagent/krokodil = 0.05,
						/datum/reagent/histamine = 0.05)
	rarity = 69

// ---------------------------------------------------------------

/obj/item/reagent_containers/food/snacks/grown/cannabis
	seed = /obj/item/seeds/cannabis
	icon = 'icons/goonstation/objects/hydroponics.dmi'
	name = "cannabis leaf"
	gender = MALE
	desc = "Недавно легализован в большинстве галактик."
	icon_state = "cannabis"
	filling_color = "#00FF00"
	bitesize_mod = 2
	tastes = list("cannabis" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/cannabis/get_ru_names()
	return alist(
		NOMINATIVE = "лист конопли",
		GENITIVE = "листа конопли",
		DATIVE = "листу конопли",
		ACCUSATIVE = "лист конопли",
		INSTRUMENTAL = "листом конопли",
		PREPOSITIONAL = "листе конопли",
	)

/obj/item/reagent_containers/food/snacks/grown/cannabis/rainbow
	seed = /obj/item/seeds/cannabis/rainbow
	name = "rainbow cannabis leaf"
	desc = "Он и должен так светиться?"
	icon_state = "megacannabis"
	wine_power = 0.6

/obj/item/reagent_containers/food/snacks/grown/cannabis/rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "лист радужной конопли",
		GENITIVE = "листа радужной конопли",
		DATIVE = "листу радужной конопли",
		ACCUSATIVE = "лист радужной конопли",
		INSTRUMENTAL = "листом радужной конопли",
		PREPOSITIONAL = "листе радужной конопли",
	)

/obj/item/reagent_containers/food/snacks/grown/cannabis/death
	seed = /obj/item/seeds/cannabis/death
	name = "death cannabis leaf"
	desc = "Выглядит мрачновато. Ну да ладно."
	icon_state = "blackcannabis"
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/cannabis/death/get_ru_names()
	return alist(
		NOMINATIVE = "лист смертельной конопли",
		GENITIVE = "листа смертельной конопли",
		DATIVE = "листу смертельной конопли",
		ACCUSATIVE = "лист смертельной конопли",
		INSTRUMENTAL = "листом смертельной конопли",
		PREPOSITIONAL = "листе смертельной конопли",
	)

/obj/item/reagent_containers/food/snacks/grown/cannabis/white
	seed = /obj/item/seeds/cannabis/white
	name = "white cannabis leaf"
	desc = "Гладкий и приятный на ощупь."
	icon_state = "whitecannabis"
	wine_power = 0.1

/obj/item/reagent_containers/food/snacks/grown/cannabis/white/get_ru_names()
	return alist(
		NOMINATIVE = "лист белой конопли",
		GENITIVE = "листа белой конопли",
		DATIVE = "листу белой конопли",
		ACCUSATIVE = "лист белой конопли",
		INSTRUMENTAL = "листом белой конопли",
		PREPOSITIONAL = "листе белой конопли",
	)

/obj/item/reagent_containers/food/snacks/grown/cannabis/ultimate
	seed = /obj/item/seeds/cannabis/ultimate
	name = "omega cannibas leaf"
	desc = "От одного взгляда на него кружится голова. Что за чертовщина?"
	icon_state = "ocannabis"
	wine_power = 0.9

/obj/item/reagent_containers/food/snacks/grown/cannabis/ultimate/get_ru_names()
	return alist(
		NOMINATIVE = "лист омега-конопли",
		GENITIVE = "листа омега-конопли",
		DATIVE = "листу омега-конопли",
		ACCUSATIVE = "лист омега-конопли",
		INSTRUMENTAL = "листом омега-конопли",
		PREPOSITIONAL = "листе омега-конопли",
	)
