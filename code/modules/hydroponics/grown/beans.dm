// Soybeans
/obj/item/seeds/soya
	name = "pack of soybean seeds"
	packet_contents = "семян сои"
	desc = "Из этих семян вырастает соя."
	icon_state = "seed-soybean"
	species = "soybean"
	plantname = "Soybean Plants"
	plant_name_ru = "соя"
	product = /obj/item/reagent_containers/food/snacks/grown/soybeans
	maturation = 4
	production = 4
	potency = 15
	growthstages = 4
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "soybean-grow"
	icon_dead = "soybean-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/soya/koi)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05, /datum/reagent/consumable/soybeanoil = 0.03)

/obj/item/reagent_containers/food/snacks/grown/soybeans
	seed = /obj/item/seeds/soya
	name = "soybeans"
	gender = PLURAL
	desc = "Сами по себе пресноваты, но сколько у них применений!"
	icon_state = "soybeans"
	filling_color = "#F0E68C"
	bitesize_mod = 2
	tastes = list("soy" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/soybeans/get_ru_names()
	return alist(
		NOMINATIVE = "соевые бобы",
		GENITIVE = "соевых бобов",
		DATIVE = "соевым бобам",
		ACCUSATIVE = "соевые бобы",
		INSTRUMENTAL = "соевыми бобами",
		PREPOSITIONAL = "соевых бобах",
	)

// Koibean
/obj/item/seeds/soya/koi
	name = "pack of koibean seeds"
	packet_contents = "семян кои-бобов"
	desc = "Из этих семян вырастают кои-бобы."
	icon_state = "seed-koibean"
	species = "koibean"
	plantname = "Koibean Plants"
	plant_name_ru = "кои-бобы"
	product = /obj/item/reagent_containers/food/snacks/grown/koibeans
	potency = 10
	mutatelist = list()
	reagents_add = list(/datum/reagent/carpotoxin = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/koibeans
	seed = /obj/item/seeds/soya/koi
	name = "koibean"
	gender = MALE
	desc = "В этом бобе есть что-то рыбное."
	icon_state = "koibeans"
	filling_color = "#F0E68C"
	bitesize_mod = 2
	tastes = list("koi" = 1)
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/koibeans/get_ru_names()
	return alist(
		NOMINATIVE = "кои-боб",
		GENITIVE = "кои-боба",
		DATIVE = "кои-бобу",
		ACCUSATIVE = "кои-боб",
		INSTRUMENTAL = "кои-бобом",
		PREPOSITIONAL = "кои-бобе",
	)

// Olives
/obj/item/seeds/soya/olive
	name = "pack of olives seeds"
	packet_contents = "семян оливы"
	desc = "Из этих семян вырастает олива."
	icon_state = "seed-olive"
	species = "olives"
	plantname = "Olive Plants"
	plant_name_ru = "олива"
	product = /obj/item/reagent_containers/food/snacks/grown/olive
	icon_grow = "olives-grow"
	icon_dead = "olives-dead"
	icon_harvest = "olives-harvest"
	mutatelist = list(/obj/item/seeds/soya/olive/charc)
	reagents_add = list(/datum/reagent/consumable/cornoil/oliveoil = 0.3, /datum/reagent/consumable/nutriment/plantmatter = 0.05, /datum/reagent/consumable/nutriment/vitamin = 0.04)

/obj/item/reagent_containers/food/snacks/grown/olive
	seed = /obj/item/seeds/soya/olive
	name = "olives"
	gender = PLURAL
	desc = "Их либо любят, либо терпеть не могут."
	icon_state = "olives"
	filling_color = "#161220"
	tastes = list("olive" = 1)

/obj/item/reagent_containers/food/snacks/grown/olive/get_ru_names()
	return alist(
		NOMINATIVE = "оливки",
		GENITIVE = "оливок",
		DATIVE = "оливкам",
		ACCUSATIVE = "оливки",
		INSTRUMENTAL = "оливками",
		PREPOSITIONAL = "оливках",
	)

/obj/item/seeds/soya/olive/charc
	name = "pack of charcolives seeds"
	packet_contents = "семян угольной оливы"
	desc = "Из этих семян вырастает угольная олива."
	icon_state = "seed-charcolive"
	species = "charcolives"
	plantname = "Charcolive Plants"
	plant_name_ru = "угольная олива"
	product = /obj/item/reagent_containers/food/snacks/grown/olive/charc
	icon_grow = "charcolives-grow"
	icon_dead = "charcolives-dead"
	icon_harvest = "charcolives-harvest"
	reagents_add = list(/datum/reagent/medicine/charcoal = 0.4, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/olive/charc
	seed = /obj/item/seeds/soya/olive/charc
	name = "charcolives"
	desc = "Оливки с угольно-чёрной мякотью."
	icon_state = "charcolives"
	filling_color = "#000000"
	tastes = list("charcoal" = 1)

/obj/item/reagent_containers/food/snacks/grown/olive/charc/get_ru_names()
	return alist(
		NOMINATIVE = "угольные оливки",
		GENITIVE = "угольных оливок",
		DATIVE = "угольным оливкам",
		ACCUSATIVE = "угольные оливки",
		INSTRUMENTAL = "угольными оливками",
		PREPOSITIONAL = "угольных оливках",
	)
