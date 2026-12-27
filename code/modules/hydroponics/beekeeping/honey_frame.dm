
/obj/item/honey_frame
	name = "honey frame"
	gender = FEMALE
	desc = "На этой рамке пчёлы строят соты."
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "honey_frame"
	var/honeycomb_capacity = 10 //10 Honeycomb per frame by default, researchable frames perhaps?

/obj/item/honey_frame/get_ru_names()
	return alist(
		NOMINATIVE = "ульевая рамка",
		GENITIVE = "ульевой рамки",
		DATIVE = "ульевой рамке",
		ACCUSATIVE = "ульевую рамку",
		INSTRUMENTAL = "ульевой рамкой",
		PREPOSITIONAL = "ульевой рамке",
	)

/obj/item/honey_frame/Initialize(mapload)
	. = ..()
	pixel_x = base_pixel_x + rand(8, -8)
	pixel_y = base_pixel_y + rand(8, -8)
