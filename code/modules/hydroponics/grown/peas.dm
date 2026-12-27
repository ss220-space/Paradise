// Finally, peas. Base plant.
/obj/item/seeds/peas
	name = "pack of pea pods"
	packet_contents = "стручков гороха"
	desc = "Из этих семян вырастает горох, богатый витаминами!"
	icon_state = "seed-peas"
	species = "peas"
	plantname = "Pea Vines"
	plant_name_ru = "горох"
	product = /obj/item/reagent_containers/food/snacks/grown/peas
	maturation = 3
	potency = 25
	weed_rate = 3
	weed_chance = 10
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "peas-grow"
	icon_dead = "peas-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/peas/laugh)
	reagents_add = list (/datum/reagent/consumable/nutriment/vitamin = 0.1, /datum/reagent/consumable/nutriment = 0.05, /datum/reagent/water = 0.05)

/obj/item/reagent_containers/food/snacks/grown/peas
	seed = /obj/item/seeds/peas
	name = "peapod"
	gender = MALE
	desc = "Наконец-то... горох."
	icon_state = "peas"
	tastes = list ("peas" = 1, "chalky saltiness" = 1)
	wine_power = 0.5
	wine_flavor = "what is, distressingly, fermented peas."

/obj/item/reagent_containers/food/snacks/grown/peas/get_ru_names()
	return alist(
		NOMINATIVE = "стручок гороха",
		GENITIVE = "стручка гороха",
		DATIVE = "стручку гороха",
		ACCUSATIVE = "стручок гороха",
		INSTRUMENTAL = "стручком гороха",
		PREPOSITIONAL = "стручке гороха",
	)

// Laughin' Peas
/obj/item/seeds/peas/laugh
	name = "pack of laughin' peas"
	packet_contents = "семян смешливого гороха"
	desc = "Семена слабо светятся фиолетовым. Из них должен вырасти смешливый горох."
	icon_state = "seed-laughpeas"
	species = "laughpeas"
	plantname = "Laughin' Peas"
	plant_name_ru = "смешливый горох"
	product = /obj/item/reagent_containers/food/snacks/grown/peaslaugh
	maturation = 7
	potency = 10
	yield = 7
	production = 5
	weed_chance = 15
	icon_grow = "laughpeas-grow"
	icon_dead = "laughpeas-dead"
	genes = list (/datum/plant_gene/trait/repeated_harvest, /datum/plant_gene/trait/glow/purple, /datum/plant_gene/trait/plant_laughter)
	mutatelist = list (/obj/item/seeds/peas/laugh/peace)
	reagents_add = list (/datum/reagent/consumable/laughter = 0.05, /datum/reagent/consumable/sugar = 0.05, /datum/reagent/consumable/nutriment = 0.07)
	rarity = 25 //It actually might make Central Command Officials loosen up a smidge, eh?

/obj/item/reagent_containers/food/snacks/grown/peaslaugh
	seed = /obj/item/seeds/peas/laugh
	name = "pod of laughin' peas"
	gender = MALE
	desc = "<i>Ridens Cicer</i>. Такой горох гарантированно поднимет настроение!"
	icon_state = "laughpeas"
	tastes = list ("a prancing rabbit" = 1) //Vib Ribbon sends her regards.. wherever she is.
	wine_power = 0.9
	wine_flavor = "a vector-graphic rabbit dancing on your tongue"

/obj/item/reagent_containers/food/snacks/grown/peaslaugh/get_ru_names()
	return alist(
		NOMINATIVE = "стручок смешливого гороха",
		GENITIVE = "стручка смешливого гороха",
		DATIVE = "стручку смешливого гороха",
		ACCUSATIVE = "стручок смешливого гороха",
		INSTRUMENTAL = "стручком смешливого гороха",
		PREPOSITIONAL = "стручке смешливого гороха",
	)

// World Peas - Peace at last, peace at last...
/obj/item/seeds/peas/laugh/peace
	name = "pack of world peas"
	packet_contents = "семян мирного гороха"
	desc = "Эти крупные горошины излучают успокаивающий голубой свет..."
	icon_state = "seed-worldpeas"
	species = "worldpeas"
	plantname = "World Peas"
	plant_name_ru = "мирный горох"
	product = /obj/item/reagent_containers/food/snacks/grown/peaspeace
	maturation = 15
	potency = 75
	yield = 1
	production = 10
	weed_chance = 25
	icon_grow = "worldpeas-grow"
	icon_dead = "worldpeas-dead"
	genes = list (/datum/plant_gene/trait/glow/blue)
	reagents_add = list (/datum/reagent/medicine/fomepizole = 0.1, /datum/reagent/love = 0.1, /datum/reagent/consumable/nutriment = 0.15)
	rarity = 50 // This absolutely will make even the most hardened Syndicate Operators relax.
	mutatelist = list()

/obj/item/reagent_containers/food/snacks/grown/peaspeace
	seed = /obj/item/seeds/peas/laugh/peace
	name = "cluster of world peas"
	gender = FEMALE
	desc = "Плод долгой работы генетиков и селекционеров. Говорят, он умиротворяет каждого, кто его съест. Ботаники прозвали его \"Pax Mundi\"." //at last... world peas. I'm not sorry.
	icon_state = "worldpeas"
	bitesize = 100
	tastes = list ("numbing tranquility" = 2, "warmth" = 1)
	wine_power = 1
	wine_flavor = "mind-numbing peace and warmth"

/obj/item/reagent_containers/food/snacks/grown/peaspeace/get_ru_names()
	return alist(
		NOMINATIVE = "кисть мирного гороха",
		GENITIVE = "кисти мирного гороха",
		DATIVE = "кисти мирного гороха",
		ACCUSATIVE = "кисть мирного гороха",
		INSTRUMENTAL = "кистью мирного гороха",
		PREPOSITIONAL = "кисти мирного гороха",
	)
