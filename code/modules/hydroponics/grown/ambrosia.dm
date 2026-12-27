// Ambrosia - base type
/obj/item/reagent_containers/food/snacks/grown/ambrosia
	seed = /obj/item/seeds/ambrosia
	name = "ambrosia branch"
	gender = FEMALE
	desc = "Ветка растения с узкими листьями."
	icon_state = "ambrosiavulgaris"
	slot_flags = ITEM_SLOT_HEAD
	filling_color = "#008000"
	bitesize_mod = 2
	tastes = list("ambrosia" = 1)

/obj/item/reagent_containers/food/snacks/grown/ambrosia/get_ru_names()
	return alist(
		NOMINATIVE = "ветка амброзии",
		GENITIVE = "ветки амброзии",
		DATIVE = "ветке амброзии",
		ACCUSATIVE = "ветку амброзии",
		INSTRUMENTAL = "веткой амброзии",
		PREPOSITIONAL = "ветке амброзии",
	)

// Ambrosia Vulgaris
/obj/item/seeds/ambrosia
	name = "pack of ambrosia vulgaris seeds"
	packet_contents = "семян амброзии вульгарис"
	desc = "Из этих семян вырастает амброзия вульгарис. Её выращивают ради лекарств, да и сама она растёт на лекарствах."
	icon_state = "seed-ambrosiavulgaris"
	species = "ambrosiavulgaris"
	plantname = "Ambrosia Vulgaris"
	plant_name_ru = "амброзия вульгарис"
	product = /obj/item/reagent_containers/food/snacks/grown/ambrosia/vulgaris
	lifespan = 60
	endurance = 25
	yield = 6
	potency = 5
	icon_dead = "ambrosia-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/ambrosia/deus)
	reagents_add = list(/datum/reagent/space_drugs = 0.15, /datum/reagent/medicine/bicaridine = 0.1, /datum/reagent/medicine/kelotane = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05, /datum/reagent/toxin = 0.1)

/obj/item/reagent_containers/food/snacks/grown/ambrosia/vulgaris
	name = "ambrosia vulgaris branch"
	desc = "В листьях содержится несколько целебных веществ."
	origin_tech = "biotech=2"
	wine_power = 0.2

/obj/item/reagent_containers/food/snacks/grown/ambrosia/vulgaris/get_ru_names()
	return alist(
		NOMINATIVE = "ветка амброзии вульгарис",
		GENITIVE = "ветки амброзии вульгарис",
		DATIVE = "ветке амброзии вульгарис",
		ACCUSATIVE = "ветку амброзии вульгарис",
		INSTRUMENTAL = "веткой амброзии вульгарис",
		PREPOSITIONAL = "ветке амброзии вульгарис",
	)

// Ambrosia Deus
/obj/item/seeds/ambrosia/deus
	name = "pack of ambrosia deus seeds"
	packet_contents = "семян амброзии деус"
	desc = "Из этих семян вырастает амброзия деус. Неужели это и есть пища богов?"
	icon_state = "seed-ambrosiadeus"
	species = "ambrosiadeus"
	plantname = "Ambrosia Deus"
	plant_name_ru = "амброзия деус"
	product = /obj/item/reagent_containers/food/snacks/grown/ambrosia/deus
	mutatelist = list(/obj/item/seeds/ambrosia/gaia)
	reagents_add = list(/datum/reagent/medicine/omnizine_diluted = 0.15, /datum/reagent/medicine/synaptizine = 0.15, /datum/reagent/space_drugs = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.05)
	rarity = 40

/obj/item/reagent_containers/food/snacks/grown/ambrosia/deus
	seed = /obj/item/seeds/ambrosia/deus
	name = "ambrosia deus branch"
	desc = "Стоит пожевать лист, и чувствуешь себя бессмертным!"
	icon_state = "ambrosiadeus"
	filling_color = "#008B8B"
	origin_tech = "biotech=4;materials=3"
	wine_power = 0.5
	tastes = list("ambrosia deus" = 1)

/obj/item/reagent_containers/food/snacks/grown/ambrosia/deus/get_ru_names()
	return alist(
		NOMINATIVE = "ветка амброзии деус",
		GENITIVE = "ветки амброзии деус",
		DATIVE = "ветке амброзии деус",
		ACCUSATIVE = "ветку амброзии деус",
		INSTRUMENTAL = "веткой амброзии деус",
		PREPOSITIONAL = "ветке амброзии деус",
	)

//Ambrosia Gaia
/obj/item/seeds/ambrosia/gaia
	name = "pack of ambrosia gaia seeds"
	packet_contents = "семян амброзии Гайи"
	desc = "В семенах амброзии Гайи таятся безграничные возможности."
	icon_state = "seed-ambrosia_gaia"
	species = "ambrosia_gaia"
	plantname = "Ambrosia Gaia"
	plant_name_ru = "амброзия Гайя"
	product = /obj/item/reagent_containers/food/snacks/grown/ambrosia/gaia
	mutatelist = list()
	reagents_add = list(/datum/reagent/medicine/earthsblood = 0.05, /datum/reagent/consumable/nutriment = 0.06, /datum/reagent/consumable/nutriment/vitamin = 0.05)
	rarity = 30 //These are some pretty good plants right here
	genes = list()
	weed_rate = 4
	weed_chance = 100

/obj/item/reagent_containers/food/snacks/grown/ambrosia/gaia
	name = "ambrosia gaia branch"
	desc = "Стоит пожевать лист, и <i>становишься</i> бессмертным."
	icon_state = "ambrosia_gaia"
	filling_color = rgb(255, 175, 0)
	origin_tech = "biotech=6;materials=5"
	light_range = 3
	seed = /obj/item/seeds/ambrosia/gaia
	wine_power = 0.7
	wine_flavor = "the earthmother's blessing"
	tastes = list("ambrosia gaia" = 1)

/obj/item/reagent_containers/food/snacks/grown/ambrosia/gaia/get_ru_names()
	return alist(
		NOMINATIVE = "ветка амброзии Гайи",
		GENITIVE = "ветки амброзии Гайи",
		DATIVE = "ветке амброзии Гайи",
		ACCUSATIVE = "ветку амброзии Гайи",
		INSTRUMENTAL = "веткой амброзии Гайи",
		PREPOSITIONAL = "ветке амброзии Гайи",
	)

// Ambrosia Cruciatus
/obj/item/seeds/ambrosia/cruciatus
	product = /obj/item/reagent_containers/food/snacks/grown/ambrosia/cruciatus
	potency = 50
	yield = 5
	mutatelist = list()
	reagents_add = list(/datum/reagent/thc = 0.15, /datum/reagent/medicine/kelotane = 0.15, /datum/reagent/medicine/bicaridine = 0.1, /datum/reagent/bath_salts = 0.20, /datum/reagent/consumable/nutriment/plantmatter = 0.05)

/obj/item/reagent_containers/food/snacks/grown/ambrosia/cruciatus
	seed = /obj/item/seeds/ambrosia/cruciatus
	wine_power = 0.7
	tastes = list("ambrosia cruciatus" = 1)
