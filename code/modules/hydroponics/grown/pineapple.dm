// Pineapple!
/obj/item/seeds/pineapple
	name = "pack of pineapple seeds"
	packet_contents = "семян ананаса"
	desc = "О-о-о-о-о!"
	icon_state = "seed-pineapple"
	species = "pineapple"
	plantname = "Pineapple Plant"
	plant_name_ru = "ананас"
	product = /obj/item/reagent_containers/food/snacks/grown/pineapple
	lifespan = 40
	endurance = 30
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/apple)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.02, /datum/reagent/consumable/nutriment/plantmatter = 0.2, /datum/reagent/water = 0.04)

/obj/item/reagent_containers/food/snacks/grown/pineapple
	seed = /obj/item/seeds/pineapple
	name = "pineapple"
	gender = MALE
	desc = "Под колючей кожурой скрывается сочная сладкая мякоть."
	icon_state = "pineapple"
	force = 4
	throwforce = 8
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("стукнул")
	throw_speed = 1
	throw_range = 5
	slice_path = /obj/item/reagent_containers/food/snacks/pineappleslice
	slices_num = 3
	filling_color = "#F6CB0B"
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("pineapple" = 1)
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/pineapple/get_ru_names()
	return alist(
		NOMINATIVE = "ананас",
		GENITIVE = "ананаса",
		DATIVE = "ананасу",
		ACCUSATIVE = "ананас",
		INSTRUMENTAL = "ананасом",
		PREPOSITIONAL = "ананасе",
	)
