// Grass
/obj/item/seeds/grass
	name = "pack of grass seeds"
	packet_contents = "семян травы"
	desc = "Из этих семян вырастает трава. Вкуснятина!"
	icon_state = "seed-grass"
	species = "grass"
	plantname = "Grass"
	plant_name_ru = "трава"
	product = /obj/item/reagent_containers/food/snacks/grown/grass
	lifespan = 40
	endurance = 40
	maturation = 2
	production = 5
	yield = 5
	growthstages = 2
	icon_grow = "grass-grow"
	icon_dead = "grass-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/grass/carpet)
	reagents_add = list(/datum/reagent/consumable/nutriment/plantmatter = 0.02, /datum/reagent/hydrogen = 0.05)

/obj/item/reagent_containers/food/snacks/grown/grass
	seed = /obj/item/seeds/grass
	name = "grass"
	gender = FEMALE
	desc = "Густая и зелёная."
	icon_state = "grassclump"
	filling_color = "#32CD32"
	bitesize_mod = 2
	var/stacktype = /obj/item/stack/tile/grass
	var/tile_coefficient = 0.02 // 1/50
	tastes = list("grass" = 1)
	wine_power = 0.15

/obj/item/reagent_containers/food/snacks/grown/grass/get_ru_names()
	return alist(
		NOMINATIVE = "трава",
		GENITIVE = "травы",
		DATIVE = "траве",
		ACCUSATIVE = "траву",
		INSTRUMENTAL = "травой",
		PREPOSITIONAL = "траве",
	)

/obj/item/reagent_containers/food/snacks/grown/grass/attack_self(mob/user)
	to_chat(user, span_notice("Вы подготовили травяное покрытие."))
	var/grassAmt = 1 + round(seed.potency * tile_coefficient) // The grass we're holding
	for(var/obj/item/reagent_containers/food/snacks/grown/grass/G in user.loc) // The grass on the floor
		if(G.type != type)
			continue
		grassAmt += 1 + round(G.seed.potency * tile_coefficient)
		qdel(G)
	new stacktype(user.drop_location(), grassAmt)
	qdel(src)

// Carpet
/obj/item/seeds/grass/carpet
	name = "pack of carpet seeds"
	packet_contents = "семян ковра"
	desc = "Из этих семян вырастают образцы стильного коврового покрытия."
	icon_state = "seed-carpet"
	species = "carpet"
	plantname = "Carpet"
	plant_name_ru = "ковровое растение"
	product = /obj/item/reagent_containers/food/snacks/grown/grass/carpet
	mutatelist = list()
	rarity = 10

/obj/item/reagent_containers/food/snacks/grown/grass/carpet
	seed = /obj/item/seeds/grass/carpet
	name = "carpet"
	gender = MALE
	desc = "Мрачная тайна текстильной промышленности."
	icon_state = "carpetclump"
	stacktype = /obj/item/stack/tile/carpet
	tastes = list("carpet" = 1)
	can_distill = FALSE

/obj/item/reagent_containers/food/snacks/grown/grass/carpet/get_ru_names()
	return alist(
		NOMINATIVE = "ковёр",
		GENITIVE = "ковра",
		DATIVE = "ковру",
		ACCUSATIVE = "ковёр",
		INSTRUMENTAL = "ковром",
		PREPOSITIONAL = "ковре",
	)
