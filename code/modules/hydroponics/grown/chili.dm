// Chili
/obj/item/seeds/chili
	name = "pack of chili seeds"
	packet_contents = "семян перца чили"
	desc = "Из этих семян вырастает перец чили. Жжётся! Жжётся!"
	icon_state = "seed-chili"
	species = "chili"
	plantname = "Chili Plants"
	plant_name_ru = "перец чили"
	product = /obj/item/reagent_containers/food/snacks/grown/chili
	lifespan = 20
	maturation = 5
	production = 5
	yield = 4
	potency = 20
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "chili-grow" // Uses one growth icons set for all the subtypes
	icon_dead = "chili-dead" // Same for the dead icon
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/chili/ice, /obj/item/seeds/chili/ghost)
	reagents_add = list(/datum/reagent/consumable/capsaicin = 0.25, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.04)

/obj/item/reagent_containers/food/snacks/grown/chili
	seed = /obj/item/seeds/chili
	name = "chili"
	gender = MALE
	desc = "Острый! Постойте... ДА ОН ЖЖЁТСЯ!"
	icon_state = "chilipepper"
	filling_color = "#FF0000"
	bitesize_mod = 2
	tastes = list("chili" = 1)
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/chili/get_ru_names()
	return alist(
		NOMINATIVE = "перец чили",
		GENITIVE = "перца чили",
		DATIVE = "перцу чили",
		ACCUSATIVE = "перец чили",
		INSTRUMENTAL = "перцем чили",
		PREPOSITIONAL = "перце чили",
	)

// Ice Chili
/obj/item/seeds/chili/ice
	name = "pack of chilly pepper seeds"
	packet_contents = "семян ледяного перца"
	desc = "Из этих семян вырастает ледяной перец."
	icon_state = "seed-icepepper"
	species = "chiliice"
	plantname = "Chilly Pepper Plants"
	plant_name_ru = "ледяной перец"
	product = /obj/item/reagent_containers/food/snacks/grown/icepepper
	lifespan = 25
	maturation = 4
	production = 4
	rarity = 20
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/frostoil = 0.25, /datum/reagent/consumable/nutriment/vitamin = 0.02, /datum/reagent/consumable/nutriment/plantmatter = 0.02)

/obj/item/reagent_containers/food/snacks/grown/icepepper
	seed = /obj/item/seeds/chili/ice
	name = "chilly pepper"
	gender = MALE
	desc = "Мутировавшая разновидность перца чили."
	icon_state = "icepepper"
	filling_color = "#0000CD"
	bitesize_mod = 2
	origin_tech = "biotech=4"
	tastes = list("chilly" = 1)
	wine_power = 0.3

/obj/item/reagent_containers/food/snacks/grown/icepepper/get_ru_names()
	return alist(
		NOMINATIVE = "ледяной перец",
		GENITIVE = "ледяного перца",
		DATIVE = "ледяному перцу",
		ACCUSATIVE = "ледяной перец",
		INSTRUMENTAL = "ледяным перцем",
		PREPOSITIONAL = "ледяном перце",
	)

// Ghost Chili
/obj/item/seeds/chili/ghost
	name = "pack of ghost chili seeds"
	packet_contents = "семян призрачного перца"
	desc = "Говорят, из этих семян вырастает самый острый перец в галактике."
	icon_state = "seed-chilighost"
	species = "chilighost"
	plantname = "Ghost Chili Plants"
	plant_name_ru = "призрачный перец"
	product = /obj/item/reagent_containers/food/snacks/grown/ghost_chili
	endurance = 10
	maturation = 10
	production = 10
	yield = 3
	rarity = 20
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/condensedcapsaicin = 0.3, /datum/reagent/consumable/capsaicin = 0.55, /datum/reagent/consumable/nutriment/plantmatter = 0.04)

/obj/item/reagent_containers/food/snacks/grown/ghost_chili
	seed = /obj/item/seeds/chili/ghost
	name = "ghost chili"
	gender = MALE
	desc = "Кажется, он слегка вибрирует."
	icon_state = "ghostchilipepper"
	filling_color = "#F8F8FF"
	bitesize_mod = 4
	origin_tech = "biotech=4;magnets=5"
	tastes = list("ghost chili" = 1)
	wine_power = 0.5

/obj/item/reagent_containers/food/snacks/grown/ghost_chili/get_ru_names()
	return alist(
		NOMINATIVE = "призрачный перец",
		GENITIVE = "призрачного перца",
		DATIVE = "призрачному перцу",
		ACCUSATIVE = "призрачный перец",
		INSTRUMENTAL = "призрачным перцем",
		PREPOSITIONAL = "призрачном перце",
	)
