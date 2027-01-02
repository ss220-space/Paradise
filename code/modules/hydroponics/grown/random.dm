//Random seeds; stats, traits, and plant type are randomized for each seed.

/obj/item/seeds/random
	name = "pack of strange seeds"
	packet_contents = "странных семян"
	desc = "Таинственные семена. От одного их вида становится не по себе."
	icon_state = "seed-x"
	species = "?????"
	plantname = "strange plant"
	plant_name_ru = "странное растение"
	product = /obj/item/reagent_containers/food/snacks/grown/random
	icon_grow = "xpod-grow"
	icon_dead = "xpod-dead"
	icon_harvest = "xpod-harvest"
	growthstages = 4

/obj/item/seeds/random/Initialize(mapload)
	. = ..()
	randomize_stats()
	if(prob(60))
		add_random_reagents()
	if(prob(50))
		add_random_traits()
	add_random_plant_type(35)

/obj/item/seeds/random/transform_into_random()
	return

/obj/item/seeds/random/labelled
	name = "pack of exotic strange seeds"
	packet_contents = "экзотических странных семян"

/obj/item/seeds/random/labelled/Initialize(mapload)
	. = ..()
	add_random_traits(1, 2)
	add_random_plant_type(100)
	desc = "Этикетка: \n" + get_analyzer_text()

/obj/item/reagent_containers/food/snacks/grown/random
	seed = /obj/item/seeds/random
	name = "strange plant"
	desc = "Что это вообще такое?"
	icon_state = "crunchy"
	bitesize_mod = 2

/obj/item/reagent_containers/food/snacks/grown/random/get_ru_names()
	return alist(
		NOMINATIVE = "странное растение",
		GENITIVE = "странного растения",
		DATIVE = "странному растению",
		ACCUSATIVE = "странное растение",
		INSTRUMENTAL = "странным растением",
		PREPOSITIONAL = "странном растении",
	)

/obj/item/reagent_containers/food/snacks/grown/random/Initialize(mapload)
	. = ..()
	wine_power = randfloat(0.1, 1.5)
	if(prob(1))
		wine_power = 2

