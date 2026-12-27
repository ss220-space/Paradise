// Carrot
/obj/item/seeds/carrot
	name = "pack of carrot seeds"
	packet_contents = "семян моркови"
	desc = "Из этих семян вырастает морковь."
	icon_state = "seed-carrot"
	species = "carrot"
	plantname = "Carrots"
	plant_name_ru = "морковь"
	product = /obj/item/reagent_containers/food/snacks/grown/carrot
	maturation = 10
	production = 1
	yield = 5
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	mutatelist = list(/obj/item/seeds/carrot/parsnip)
	reagents_add = list(/datum/reagent/medicine/oculine = 0.25, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/carrot
	seed = /obj/item/seeds/carrot
	name = "carrot"
	gender = FEMALE
	desc = "Говорят, полезна для глаз."
	icon_state = "carrot"
	filling_color = "#FFA500"
	bitesize_mod = 2
	tastes = list("carrot" = 1)
	wine_power = 0.3

/obj/item/reagent_containers/food/snacks/grown/carrot/get_ru_names()
	return alist(
		NOMINATIVE = "морковь",
		GENITIVE = "моркови",
		DATIVE = "моркови",
		ACCUSATIVE = "морковь",
		INSTRUMENTAL = "морковью",
		PREPOSITIONAL = "моркови",
	)

/obj/item/reagent_containers/food/snacks/grown/carrot/wedges
	name = "carrot wedges"
	gender = PLURAL
	desc = "Морковь, аккуратно нарезанная дольками."
	icon_state = "carrot_wedges"

/obj/item/reagent_containers/food/snacks/grown/carrot/wedges/get_ru_names()
	return alist(
		NOMINATIVE = "дольки моркови",
		GENITIVE = "долек моркови",
		DATIVE = "долькам моркови",
		ACCUSATIVE = "дольки моркови",
		INSTRUMENTAL = "дольками моркови",
		PREPOSITIONAL = "дольках моркови",
	)

/obj/item/reagent_containers/food/snacks/grown/carrot/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		to_chat(user, span_notice("С помощью [I.declent_ru(GENITIVE)] вы сделали заточку из [declent_ru(GENITIVE)]."))
		var/obj/item/kitchen/knife/carrotshiv/shiv = new(drop_location())
		transfer_fingerprints_to(shiv)
		shiv.add_fingerprint(user)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
			user.put_in_hands(shiv)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

// Parsnip
/obj/item/seeds/carrot/parsnip
	name = "pack of parsnip seeds"
	packet_contents = "семян пастернака"
	desc = "Из этих семян вырастает пастернак."
	icon_state = "seed-parsnip"
	species = "parsnip"
	plantname = "Parsnip"
	plant_name_ru = "пастернак"
	product = /obj/item/reagent_containers/food/snacks/grown/parsnip
	icon_dead = "carrot-dead"
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/parsnip
	seed = /obj/item/seeds/carrot/parsnip
	name = "parsnip"
	gender = MALE
	desc = "Близкий родственник моркови."
	icon_state = "parsnip"
	bitesize_mod = 2
	tastes = list("parsnip" = 1)
	wine_power = 0.35

/obj/item/reagent_containers/food/snacks/grown/parsnip/get_ru_names()
	return alist(
		NOMINATIVE = "пастернак",
		GENITIVE = "пастернака",
		DATIVE = "пастернаку",
		ACCUSATIVE = "пастернак",
		INSTRUMENTAL = "пастернаком",
		PREPOSITIONAL = "пастернаке",
	)

// White-Beet
/obj/item/seeds/whitebeet
	name = "pack of white beet seeds"
	packet_contents = "семян белой свёклы"
	desc = "Из этих семян вырастает сладкая белая свёкла."
	icon_state = "seed-whitebeet"
	species = "whitebeet"
	plantname = "White Beet Plants"
	plant_name_ru = "белая свёкла"
	product = /obj/item/reagent_containers/food/snacks/grown/whitebeet
	lifespan = 60
	endurance = 50
	yield = 6
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_dead = "whitebeet-dead"
	mutatelist = list(/obj/item/seeds/redbeet)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/sugar = 0.2, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/whitebeet
	seed = /obj/item/seeds/whitebeet
	name = "white beet"
	gender = FEMALE
	desc = "Хороша и в поле, и на кухне."
	icon_state = "whitebeet"
	filling_color = "#F4A460"
	bitesize_mod = 2
	tastes = list("white beet" = 1)
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/whitebeet/get_ru_names()
	return alist(
		NOMINATIVE = "белая свёкла",
		GENITIVE = "белой свёклы",
		DATIVE = "белой свёкле",
		ACCUSATIVE = "белую свёклу",
		INSTRUMENTAL = "белой свёклой",
		PREPOSITIONAL = "белой свёкле",
	)

// Red Beet
/obj/item/seeds/redbeet
	name = "pack of redbeet seeds"
	packet_contents = "семян красной свёклы"
	desc = "Из этих семян вырастает красная свёкла."
	icon_state = "seed-redbeet"
	species = "redbeet"
	plantname = "Red Beet Plants"
	plant_name_ru = "красная свёкла"
	product = /obj/item/reagent_containers/food/snacks/grown/redbeet
	lifespan = 60
	endurance = 50
	yield = 6
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_dead = "whitebeet-dead"
	genes = list(/datum/plant_gene/trait/maxchem)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/redbeet
	seed = /obj/item/seeds/redbeet
	name = "red beet"
	gender = FEMALE
	desc = "Свёкла с насыщенно-красной мякотью."
	icon_state = "redbeet"
	tastes = list("red beet" = 1)
	bitesize_mod = 2
	wine_power = 0.6

/obj/item/reagent_containers/food/snacks/grown/redbeet/get_ru_names()
	return alist(
		NOMINATIVE = "красная свёкла",
		GENITIVE = "красной свёклы",
		DATIVE = "красной свёкле",
		ACCUSATIVE = "красную свёклу",
		INSTRUMENTAL = "красной свёклой",
		PREPOSITIONAL = "красной свёкле",
	)
