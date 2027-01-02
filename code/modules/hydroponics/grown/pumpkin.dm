// Pumpkin
/obj/item/seeds/pumpkin
	name = "pack of pumpkin seeds"
	packet_contents = "семян тыквы"
	desc = "Из этих семян вырастает тыква."
	icon_state = "seed-pumpkin"
	species = "pumpkin"
	plantname = "Pumpkin Vines"
	plant_name_ru = "тыква"
	product = /obj/item/reagent_containers/food/snacks/grown/pumpkin
	lifespan = 50
	endurance = 40
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "pumpkin-grow"
	icon_dead = "pumpkin-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/pumpkin/blumpkin)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.2)

/obj/item/reagent_containers/food/snacks/grown/pumpkin
	seed = /obj/item/seeds/pumpkin
	name = "pumpkin"
	gender = FEMALE
	desc = "Большая и жуткая."
	icon_state = "pumpkin"
	filling_color = "#FFA500"
	bitesize_mod = 2
	tastes = list("pumpkin" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/pumpkin/get_ru_names()
	return alist(
		NOMINATIVE = "тыква",
		GENITIVE = "тыквы",
		DATIVE = "тыкве",
		ACCUSATIVE = "тыкву",
		INSTRUMENTAL = "тыквой",
		PREPOSITIONAL = "тыкве",
	)

/obj/item/reagent_containers/food/snacks/grown/pumpkin/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		to_chat(user, span_notice("Вы вырезали рожицу на [declent_ru(PREPOSITIONAL)]."))
		var/obj/item/clothing/head/hardhat/pumpkinhead/pumpkinhead = new(drop_location())
		transfer_fingerprints_to(pumpkinhead)
		pumpkinhead.add_fingerprint(user)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
			user.put_in_hands(pumpkinhead)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

// Blumpkin
/obj/item/seeds/pumpkin/blumpkin
	name = "pack of blumpkin seeds"
	packet_contents = "семян синей тыквы"
	desc = "Из этих семян вырастает синяя тыква."
	icon_state = "seed-blumpkin"
	species = "blumpkin"
	plantname = "Blumpkin Vines"
	plant_name_ru = "синяя тыква"
	product = /obj/item/reagent_containers/food/snacks/grown/blumpkin
	mutatelist = list()
	reagents_add = list(/datum/reagent/ammonia = 0.2, /datum/reagent/chlorine = 0.1, /datum/reagent/plasma = 0.1, /datum/reagent/consumable/nutriment/plantmatter = 0.2)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/blumpkin
	seed = /obj/item/seeds/pumpkin/blumpkin
	name = "blumpkin"
	gender = FEMALE
	desc = "Ядовитая родственница обычной тыквы."
	icon_state = "blumpkin"
	filling_color = "#87CEFA"
	bitesize_mod = 2
	tastes = list("blumpkin" = 1)
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/blumpkin/get_ru_names()
	return alist(
		NOMINATIVE = "синяя тыква",
		GENITIVE = "синей тыквы",
		DATIVE = "синей тыкве",
		ACCUSATIVE = "синюю тыкву",
		INSTRUMENTAL = "синей тыквой",
		PREPOSITIONAL = "синей тыкве",
	)
