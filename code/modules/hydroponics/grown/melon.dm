// Watermelon
/obj/item/seeds/watermelon
	name = "pack of watermelon seeds"
	packet_contents = "семян арбуза"
	desc = "Из этих семян вырастает арбуз."
	icon_state = "seed-watermelon"
	species = "watermelon"
	plantname = "Watermelon Vines"
	plant_name_ru = "арбуз"
	product = /obj/item/reagent_containers/food/snacks/grown/watermelon
	lifespan = 50
	endurance = 40
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_dead = "watermelon-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/watermelon/holy)
	reagents_add = list(/datum/reagent/water = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.2)

/obj/item/seeds/watermelon/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] проглатыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]! Похоже на попытку самоубийства!"))
	user.gib()
	new product(drop_location())
	qdel(src)
	return OBLITERATION

/obj/item/reagent_containers/food/snacks/grown/watermelon
	seed = /obj/item/seeds/watermelon
	name = "watermelon"
	gender = MALE
	desc = "Полон сладкого сока."
	icon_state = "watermelon" // Sprite created by https://github.com/binarysudoku for Goonstation, They have relicensed it for our use.
	slice_path = /obj/item/reagent_containers/food/snacks/watermelonslice
	slices_num = 5
	dried_type = null
	w_class = WEIGHT_CLASS_NORMAL
	filling_color = "#008000"
	tastes = list("watermelon" = 1)
	bitesize_mod = 3
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/watermelon/get_ru_names()
	return alist(
		NOMINATIVE = "арбуз",
		GENITIVE = "арбуза",
		DATIVE = "арбузу",
		ACCUSATIVE = "арбуз",
		INSTRUMENTAL = "арбузом",
		PREPOSITIONAL = "арбузе",
	)

// Holymelon
/obj/item/seeds/watermelon/holy
	name = "pack of holymelon seeds"
	packet_contents = "семян святого арбуза"
	desc = "Из этих семян вырастает святой арбуз."
	icon_state = "seed-holymelon"
	species = "holymelon"
	plantname = "Holy Melon Vines"
	plant_name_ru = "святой арбуз"
	product = /obj/item/reagent_containers/food/snacks/grown/holymelon
	genes = list(/datum/plant_gene/trait/glow/yellow, /datum/plant_gene/trait/anti_magic)
	mutatelist = list()
	reagents_add = list(/datum/reagent/holywater = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)
	rarity = 10

/obj/item/reagent_containers/food/snacks/grown/holymelon
	seed = /obj/item/seeds/watermelon/holy
	name = "holymelon"
	gender = MALE
	desc = "Сок этого арбуза благословило какое-то божество, явно неравнодушное к бахчевым."
	icon_state = "holymelon" // Sprite created by https://github.com/binarysudoku for Goonstation, They have relicensed it for our use.
	filling_color = "#FFD700"
	dried_type = null
	wine_power = 0.7 //Water to wine, baby.
	tastes = list("melon" = 1, "divinity" = 1)
	wine_flavor = "divinity"

/obj/item/reagent_containers/food/snacks/grown/holymelon/get_ru_names()
	return alist(
		NOMINATIVE = "святой арбуз",
		GENITIVE = "святого арбуза",
		DATIVE = "святому арбузу",
		ACCUSATIVE = "святой арбуз",
		INSTRUMENTAL = "святым арбузом",
		PREPOSITIONAL = "святом арбузе",
	)
