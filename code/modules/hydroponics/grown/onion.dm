/obj/item/seeds/onion
	name = "pack of onion seeds"
	packet_contents = "семян лука"
	desc = "Из этих семян вырастает лук."
	icon_state = "seed-onion"
	species = "onion"
	plantname = "Onion Sprouts"
	plant_name_ru = "лук"
	product = /obj/item/reagent_containers/food/snacks/grown/onion
	lifespan = 20
	maturation = 3
	production = 4
	yield = 6
	endurance = 25
	growthstages = 3
	weed_chance = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)
	mutatelist = list(/obj/item/seeds/onion/red)

/obj/item/reagent_containers/food/snacks/grown/onion
	seed = /obj/item/seeds/onion
	name = "onion"
	gender = MALE
	desc = "Из-за него точно не стоит плакать."
	icon_state = "onion"
	filling_color = "#C0C9A0"
	bitesize_mod = 2
	slice_path = /obj/item/reagent_containers/food/snacks/onion_slice
	tastes = list("onion" = 1, "pungentness" = 1)
	slices_num = 2
	wine_power = 0.3
	wine_flavor = "pungentness"

/obj/item/reagent_containers/food/snacks/grown/onion/get_ru_names()
	return alist(
		NOMINATIVE = "лук",
		GENITIVE = "лука",
		DATIVE = "луку",
		ACCUSATIVE = "лук",
		INSTRUMENTAL = "луком",
		PREPOSITIONAL = "луке",
	)

/obj/item/seeds/onion/red
	name = "pack of red onion seeds"
	packet_contents = "семян красного лука"
	desc = "Из этих семян вырастает особенно ядрёный лук."
	icon_state = "seed-onionred"
	species = "onion_red"
	plantname = "Red Onion Sprouts"
	plant_name_ru = "красный лук"
	weed_chance = 1
	product = /obj/item/reagent_containers/food/snacks/grown/onion/red
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1, /datum/reagent/consumable/onion = 0.05)

/obj/item/reagent_containers/food/snacks/grown/onion/red
	seed = /obj/item/seeds/onion/red
	name = "red onion"
	desc = "Несмотря на название, цвет у него фиолетовый."
	icon_state = "onion_red"
	filling_color = "#C29ACF"
	slice_path = /obj/item/reagent_containers/food/snacks/onion_slice/red
	tastes = list("red onion" = 1, "pungentness" = 3)
	wine_power = 0.6
	wine_flavor = "powerful pungentness"

/obj/item/reagent_containers/food/snacks/grown/onion/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный лук",
		GENITIVE = "красного лука",
		DATIVE = "красному луку",
		ACCUSATIVE = "красный лук",
		INSTRUMENTAL = "красным луком",
		PREPOSITIONAL = "красном луке",
	)

/obj/item/reagent_containers/food/snacks/onion_slice
	name = "onion slices"
	gender = PLURAL
	desc = "Кольца, которые не носят на пальцах."
	icon_state = "onionslice"
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#C0C9A0"
	tastes = list("onion" = 1, "pungentness" = 1)
	cooked_type = /obj/item/reagent_containers/food/snacks/onionrings

/obj/item/reagent_containers/food/snacks/onion_slice/get_ru_names()
	return alist(
		NOMINATIVE = "луковые кольца",
		GENITIVE = "луковых колец",
		DATIVE = "луковым кольцам",
		ACCUSATIVE = "луковые кольца",
		INSTRUMENTAL = "луковыми кольцами",
		PREPOSITIONAL = "луковых кольцах",
	)

/obj/item/reagent_containers/food/snacks/onion_slice/red
	name = "red onion slices"
	desc = "Блестят, как аметисты совсем уж низкой пробы."
	icon_state = "onionslice_red"
	filling_color = "#C29ACF"
	tastes = list("red onion" = 1, "pungentness" = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment/plantmatter = 5, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/onion = 2.5)

/obj/item/reagent_containers/food/snacks/onion_slice/red/get_ru_names()
	return alist(
		NOMINATIVE = "кольца красного лука",
		GENITIVE = "колец красного лука",
		DATIVE = "кольцам красного лука",
		ACCUSATIVE = "кольца красного лука",
		INSTRUMENTAL = "кольцами красного лука",
		PREPOSITIONAL = "кольцах красного лука",
	)
