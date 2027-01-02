/obj/structure/light_fake
	name = "light fixture"
	gender = MALE
	desc = "Настенный светильник."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "tube1"
	anchored = TRUE
	layer = ABOVE_ALL_MOB_LAYER
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | FREEZE_PROOF | ACID_PROOF | UNACIDABLE
	light_range = 8

/obj/structure/light_fake/get_ru_names()
	return alist(
		NOMINATIVE = "светильник",
		GENITIVE = "светильника",
		DATIVE = "светильнику",
		ACCUSATIVE = "светильник",
		INSTRUMENTAL = "светильником",
		PREPOSITIONAL = "светильнике",
	)

/obj/structure/light_fake/small
	desc = "Компактный настенный светильник."
	icon_state = "bulb1"
	light_color = "#a0a080"
	light_range = 4

/obj/structure/light_fake/small/get_ru_names()
	return alist(
		NOMINATIVE = "малый светильник",
		GENITIVE = "малого светильника",
		DATIVE = "малому светильнику",
		ACCUSATIVE = "малый светильник",
		INSTRUMENTAL = "малым светильником",
		PREPOSITIONAL = "малом светильнике",
	)

/obj/structure/light_fake/floor
	name = "floor light"
	desc = "Небольшой светильник, утопленный в пол."
	icon_state = "floor1"
	light_color = "#a0a080"
	light_range = 4

/obj/structure/light_fake/floor/get_ru_names()
	return alist(
		NOMINATIVE = "напольный светильник",
		GENITIVE = "напольного светильника",
		DATIVE = "напольному светильнику",
		ACCUSATIVE = "напольный светильник",
		INSTRUMENTAL = "напольным светильником",
		PREPOSITIONAL = "напольном светильнике",
	)

/obj/structure/light_fake/spot
	name = "spotlight"
	light_range = 12
	light_power = 4

/obj/structure/light_fake/spot/get_ru_names()
	return alist(
		NOMINATIVE = "прожектор",
		GENITIVE = "прожектора",
		DATIVE = "прожектору",
		ACCUSATIVE = "прожектор",
		INSTRUMENTAL = "прожектором",
		PREPOSITIONAL = "прожекторе",
	)

/obj/structure/light_fake/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			playsound(loc, 'sound/effects/glasshit.ogg', 90, TRUE)
		if(BURN)
			playsound(loc, 'sound/items/welder.ogg', 100, TRUE)
