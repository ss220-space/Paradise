
/obj/item/fish_eggs
	name = "fish eggs"
	gender = FEMALE
	desc = "Кладка рыбьей икры. Кажется, она пустая."
	icon = 'icons/obj/fish_items.dmi'
	icon_state = "eggs"
	w_class = WEIGHT_CLASS_SMALL
	var/datum/fish/fish_type = null			//Holds the datum of the fish that the egg is for, null means dud eggs

/obj/item/fish_eggs/get_ru_names()
	return alist(
		NOMINATIVE = "икра рыбы",
		GENITIVE = "икры рыбы",
		DATIVE = "икре рыбы",
		ACCUSATIVE = "икру рыбы",
		INSTRUMENTAL = "икрой рыбы",
		PREPOSITIONAL = "икре рыбы",
	)

/obj/item/fish_eggs/goldfish
	name = "goldfish eggs"
	desc = "Как ни странно, настоящего золота в этих икринках нет."
	icon_state = "gold_eggs"
	fish_type = /datum/fish/goldfish

/obj/item/fish_eggs/goldfish/get_ru_names()
	return alist(
		NOMINATIVE = "икра золотой рыбки",
		GENITIVE = "икры золотой рыбки",
		DATIVE = "икре золотой рыбки",
		ACCUSATIVE = "икру золотой рыбки",
		INSTRUMENTAL = "икрой золотой рыбки",
		PREPOSITIONAL = "икре золотой рыбки",
	)

/obj/item/fish_eggs/clownfish
	name = "clownfish eggs"
	desc = "Даже в икринках эти рыбы смешнее клоуна. Хонк!"
	icon_state = "clown_eggs"
	fish_type = /datum/fish/clownfish

/obj/item/fish_eggs/clownfish/get_ru_names()
	return alist(
		NOMINATIVE = "икра рыбы-клоуна",
		GENITIVE = "икры рыбы-клоуна",
		DATIVE = "икре рыбы-клоуна",
		ACCUSATIVE = "икру рыбы-клоуна",
		INSTRUMENTAL = "икрой рыбы-клоуна",
		PREPOSITIONAL = "икре рыбы-клоуна",
	)

/obj/item/fish_eggs/shark
	name = "shark eggs"
	desc = "Нам понадобится лодка побольше... Хотя погодите, это пока всего лишь икра."
	icon_state = "shark_eggs"
	fish_type = /datum/fish/shark

/obj/item/fish_eggs/shark/get_ru_names()
	return alist(
		NOMINATIVE = "икра акулы",
		GENITIVE = "икры акулы",
		DATIVE = "икре акулы",
		ACCUSATIVE = "икру акулы",
		INSTRUMENTAL = "икрой акулы",
		PREPOSITIONAL = "икре акулы",
	)

/obj/item/fish_eggs/babycarp
	name = "baby space carp eggs"
	desc = "Икра миниатюрного родственника межгалактической грозы."
	icon_state = "babycarp_eggs"
	fish_type = /datum/fish/babycarp

/obj/item/fish_eggs/babycarp/get_ru_names()
	return alist(
		NOMINATIVE = "икра малого космического карпа",
		GENITIVE = "икры малого космического карпа",
		DATIVE = "икре малого космического карпа",
		ACCUSATIVE = "икру малого космического карпа",
		INSTRUMENTAL = "икрой малого космического карпа",
		PREPOSITIONAL = "икре малого космического карпа",
	)

/obj/item/fish_eggs/catfish
	name = "catfish eggs"
	desc = "Донная рыба с усами. Сходство с кошками и таярами на этом заканчивается."
	icon_state = "catfish_eggs"
	fish_type = /datum/fish/catfish

/obj/item/fish_eggs/catfish/get_ru_names()
	return alist(
		NOMINATIVE = "икра сома",
		GENITIVE = "икры сома",
		DATIVE = "икре сома",
		ACCUSATIVE = "икру сома",
		INSTRUMENTAL = "икрой сома",
		PREPOSITIONAL = "икре сома",
	)

/obj/item/fish_eggs/feederfish
	name = "feeder fish eggs"
	desc = "Из неё выводятся маленькие рыбки, которыми охотно питаются крупные."
	icon_state = "feederfish_eggs"
	fish_type = /datum/fish/feederfish

/obj/item/fish_eggs/feederfish/get_ru_names()
	return alist(
		NOMINATIVE = "икра кормовой рыбки",
		GENITIVE = "икры кормовой рыбки",
		DATIVE = "икре кормовой рыбки",
		ACCUSATIVE = "икру кормовой рыбки",
		INSTRUMENTAL = "икрой кормовой рыбки",
		PREPOSITIONAL = "икре кормовой рыбки",
	)

/obj/item/fish_eggs/salmon
	name = "salmon eggs"
	desc = "Горсть лососёвой икры."
	icon_state = "salmon_eggs"
	fish_type = /datum/fish/salmon

/obj/item/fish_eggs/salmon/get_ru_names()
	return alist(
		NOMINATIVE = "икра лосося",
		GENITIVE = "икры лосося",
		DATIVE = "икре лосося",
		ACCUSATIVE = "икру лосося",
		INSTRUMENTAL = "икрой лосося",
		PREPOSITIONAL = "икре лосося",
	)

/obj/item/fish_eggs/shrimp
	name = "shrimp eggs"
	desc = "Для такой крохотной креветки икринки неожиданно крупные."
	icon_state = "shrimp_eggs"
	fish_type = /datum/fish/shrimp

/obj/item/fish_eggs/shrimp/get_ru_names()
	return alist(
		NOMINATIVE = "икра креветки",
		GENITIVE = "икры креветки",
		DATIVE = "икре креветки",
		ACCUSATIVE = "икру креветки",
		INSTRUMENTAL = "икрой креветки",
		PREPOSITIONAL = "икре креветки",
	)

/obj/item/fish_eggs/electric_eel
	name = "electric eel eggs"
	desc = "Кладка икры скользкой рыбы, способной ударить током."
	icon_state = "electric_eel_eggs"
	fish_type = /datum/fish/electric_eel

/obj/item/fish_eggs/electric_eel/get_ru_names()
	return alist(
		NOMINATIVE = "икра электрического угря",
		GENITIVE = "икры электрического угря",
		DATIVE = "икре электрического угря",
		ACCUSATIVE = "икру электрического угря",
		INSTRUMENTAL = "икрой электрического угря",
		PREPOSITIONAL = "икре электрического угря",
	)

/obj/item/fish_eggs/glofish
	name = "glofish eggs"
	desc = "Яркие неоновые икринки светящейся рыбы."
	icon_state = "glofish_eggs"
	fish_type = /datum/fish/glofish

/obj/item/fish_eggs/glofish/get_ru_names()
	return alist(
		NOMINATIVE = "икра светящейся рыбки",
		GENITIVE = "икры светящейся рыбки",
		DATIVE = "икре светящейся рыбки",
		ACCUSATIVE = "икру светящейся рыбки",
		INSTRUMENTAL = "икрой светящейся рыбки",
		PREPOSITIONAL = "икре светящейся рыбки",
	)

/obj/item/fish_eggs/crayfish
	name = "crayfish eggs"
	desc = "Гроздь ярко-красных икринок."
	icon = 'icons/obj/food/seafood.dmi'
	icon_state = "crayfish_eggs"
	fish_type = /datum/fish/crayfish

/obj/item/fish_eggs/crayfish/get_ru_names()
	return alist(
		NOMINATIVE = "икра рака",
		GENITIVE = "икры рака",
		DATIVE = "икре рака",
		ACCUSATIVE = "икру рака",
		INSTRUMENTAL = "икрой рака",
		PREPOSITIONAL = "икре рака",
	)
