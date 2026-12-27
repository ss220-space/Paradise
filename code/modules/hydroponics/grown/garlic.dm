/obj/item/seeds/garlic
	name = "pack of garlic seeds"
	packet_contents = "семян чеснока"
	desc = "Даже через упаковку чувствуется резкий запах."
	icon_state = "seed-garlic"
	species = "garlic"
	plantname = "Garlic Sprouts"
	plant_name_ru = "чеснок"
	product = /obj/item/reagent_containers/food/snacks/grown/garlic
	yield = 6
	potency = 25
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	reagents_add = list(/datum/reagent/consumable/garlic = 0.15, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/garlic
	seed = /obj/item/seeds/garlic
	name = "garlic"
	gender = MALE
	desc = "Вкусный, но запах сшибает с ног."
	icon_state = "garlic"
	filling_color = "#C0C9A0"
	bitesize_mod = 2
	tastes = list("garlic" = 1)

/obj/item/reagent_containers/food/snacks/grown/garlic/get_ru_names()
	return alist(
		NOMINATIVE = "чеснок",
		GENITIVE = "чеснока",
		DATIVE = "чесноку",
		ACCUSATIVE = "чеснок",
		INSTRUMENTAL = "чесноком",
		PREPOSITIONAL = "чесноке",
	)
