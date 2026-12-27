// Tea
/obj/item/seeds/tea
	name = "pack of tea aspera seeds"
	packet_contents = "семян чая аспера"
	desc = "Из этих семян вырастает чай аспера."
	icon_state = "seed-teaaspera"
	species = "teaaspera"
	plantname = "Tea Aspera Plant"
	plant_name_ru = "чай аспера"
	product = /obj/item/reagent_containers/food/snacks/grown/tea
	lifespan = 20
	maturation = 5
	production = 5
	yield = 5
	growthstages = 5
	icon_dead = "tea-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/tea/astra)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/toxin/teapowder = 0.1)

/obj/item/reagent_containers/food/snacks/grown/tea
	seed = /obj/item/seeds/tea
	name = "Tea Aspera tips"
	gender = PLURAL
	desc = "Ароматные верхушки чайных побегов. Высушите их, чтобы заварить чай."
	icon_state = "tea_aspera_leaves"
	tastes = list("tea leaves" = 1)
	filling_color = "#008000"
	can_distill = FALSE

/obj/item/reagent_containers/food/snacks/grown/tea/get_ru_names()
	return alist(
		NOMINATIVE = "почки чая аспера",
		GENITIVE = "почек чая аспера",
		DATIVE = "почкам чая аспера",
		ACCUSATIVE = "почки чая аспера",
		INSTRUMENTAL = "почками чая аспера",
		PREPOSITIONAL = "почках чая аспера",
	)

// Tea Astra
/obj/item/seeds/tea/astra
	name = "pack of tea astra seeds"
	packet_contents = "семян чая астра"
	icon_state = "seed-teaastra"
	desc = "Из этих семян вырастает чай астра — более крепкая разновидность чая."
	species = "teaastra"
	plantname = "Tea Astra Plant"
	plant_name_ru = "чай астра"
	product = /obj/item/reagent_containers/food/snacks/grown/tea/astra
	mutatelist = list()
	reagents_add = list(/datum/reagent/medicine/synaptizine = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/toxin/teapowder = 0.1)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/tea/astra
	seed = /obj/item/seeds/tea/astra
	name = "Tea Astra tips"
	desc = "Прогоняют усталость!"
	icon_state = "tea_astra_leaves"
	tastes = list("tea leaves" = 1, "pure energy" = 1)
	filling_color = "#4582B4"

/obj/item/reagent_containers/food/snacks/grown/tea/astra/get_ru_names()
	return alist(
		NOMINATIVE = "почки чая астра",
		GENITIVE = "почек чая астра",
		DATIVE = "почкам чая астра",
		ACCUSATIVE = "почки чая астра",
		INSTRUMENTAL = "почками чая астра",
		PREPOSITIONAL = "почках чая астра",
	)

// Coffee
/obj/item/seeds/coffee
	name = "pack of coffee arabica seeds"
	packet_contents = "семян кофе арабика"
	desc = "Из этих семян вырастает кофейный куст арабики."
	icon_state = "seed-coffeea"
	species = "coffeea"
	plantname = "Coffee Arabica Bush"
	plant_name_ru = "кофейный куст арабики"
	product = /obj/item/reagent_containers/food/snacks/grown/coffee
	lifespan = 30
	endurance = 20
	maturation = 5
	production = 5
	yield = 5
	growthstages = 5
	icon_dead = "coffee-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/coffee/robusta)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/toxin/coffeepowder = 0.1)

/obj/item/reagent_containers/food/snacks/grown/coffee
	seed = /obj/item/seeds/coffee
	name = "coffee arabica beans"
	gender = PLURAL
	desc = "Высушите их, чтобы приготовить кофе."
	icon_state = "coffee_arabica"
	filling_color = "#DC143C"
	tastes = list("coffee beans" = 1)
	bitesize_mod = 2
	distill_reagent = /datum/reagent/consumable/ethanol/kahlua

/obj/item/reagent_containers/food/snacks/grown/coffee/get_ru_names()
	return alist(
		NOMINATIVE = "зёрна кофе арабика",
		GENITIVE = "зёрен кофе арабика",
		DATIVE = "зёрнам кофе арабика",
		ACCUSATIVE = "зёрна кофе арабика",
		INSTRUMENTAL = "зёрнами кофе арабика",
		PREPOSITIONAL = "зёрнах кофе арабика",
	)

/obj/item/reagent_containers/food/snacks/grown/coffee/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/coffeemaker_item_loader)

// Coffee Robusta
/obj/item/seeds/coffee/robusta
	name = "pack of coffee robusta seeds"
	packet_contents = "семян кофе робуста"
	desc = "Из этих семян вырастает кофейный куст робусты."
	icon_state = "seed-coffeer"
	species = "coffeer"
	plantname = "Coffee Robusta Bush"
	plant_name_ru = "кофейный куст робусты"
	product = /obj/item/reagent_containers/food/snacks/grown/coffee/robusta
	mutatelist = list()
	reagents_add = list(/datum/reagent/medicine/ephedrine = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/toxin/coffeepowder = 0.1)
	rarity = 20

/obj/item/reagent_containers/food/snacks/grown/coffee/robusta
	seed = /obj/item/seeds/coffee/robusta
	name = "coffee robusta beans"
	desc = "Повышают робастность на 37 процентов!"
	tastes = list("coffee beans" = 1, "robustness" = 1)
	icon_state = "coffee_robusta"

/obj/item/reagent_containers/food/snacks/grown/coffee/robusta/get_ru_names()
	return alist(
		NOMINATIVE = "зёрна кофе робуста",
		GENITIVE = "зёрен кофе робуста",
		DATIVE = "зёрнам кофе робуста",
		ACCUSATIVE = "зёрна кофе робуста",
		INSTRUMENTAL = "зёрнами кофе робуста",
		PREPOSITIONAL = "зёрнах кофе робуста",
	)
