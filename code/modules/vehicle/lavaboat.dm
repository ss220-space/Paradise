/obj/vehicle/ridden/lavaboat
	name = "lava boat"
	desc = "Лодка, предназначенная для передвижения по лаве."
	icon_state = "goliath_boat"
	icon = 'icons/obj/lavaland/dragonboat.dmi'
	layer = TOPDOWN_ABOVE_WATER_LAYER
	key_type = /obj/item/oar
	resistance_flags = LAVA_PROOF | FIRE_PROOF

/obj/vehicle/ridden/lavaboat/get_ru_names()
	return alist(
		NOMINATIVE = "лавовая лодка",
		GENITIVE = "лавой лодки",
		DATIVE = "лавовой лодке",
		ACCUSATIVE = "лавовую лодку",
		INSTRUMENTAL = "лавовой лодкой",
		PREPOSITIONAL = "лавовой лодке",
	)

/obj/vehicle/ridden/lavaboat/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ridable, /datum/component/riding/vehicle/lavaboat)

//Dragon Boat

/obj/item/ship_in_a_bottle
	name = "ship in a bottle"
	desc = "Крошечный корабль в бутылке."
	icon = 'icons/obj/lavaland/artefacts.dmi'
	icon_state = "ship_bottle"

/obj/item/ship_in_a_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "корабль в бутылке",
		GENITIVE = "корабля в бутылке",
		DATIVE = "кораблю в бутылке",
		ACCUSATIVE = "корабль в бутылке",
		INSTRUMENTAL = "кораблём в бутылке",
		PREPOSITIONAL = "корабле в бутылке",
	)

/obj/item/ship_in_a_bottle/attack_self(mob/user)
	to_chat(user, "Вы не совсем понимаете, как они вообще загоняют корабли в эти штуки, но кажется знаете, как его оттуда достать.")
	playsound(user.loc, 'sound/effects/glassbr1.ogg', 100, TRUE)
	new /obj/vehicle/ridden/lavaboat/dragon(get_turf(src))
	qdel(src)

/obj/vehicle/ridden/lavaboat/dragon
	name = "mysterious boat"
	desc = "Эта лодка может плыть туда, куда вы захотите, без помощи вёсел!"
	key_type = null

/obj/vehicle/ridden/lavaboat/dragon/get_ru_names()
	return alist(
		NOMINATIVE = "таинственная лодка",
		GENITIVE = "таинственной лодки",
		DATIVE = "таинственной лодке",
		ACCUSATIVE = "таинственную лодку",
		INSTRUMENTAL = "таинственной лодкой",
		PREPOSITIONAL = "таинственной лодке",
	)

/obj/vehicle/ridden/lavaboat/dragon/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ridable, /datum/component/riding/vehicle/lavaboat/dragonboat)

//all other stuff
/obj/item/oar
	name = "oar"
	icon = 'icons/obj/vehicles/vehicles.dmi'
	icon_state = "oar"
	item_state = "rods"
	desc = "Гидроприводной ручной двигатель. Не требует топлива. Cертифицировано для рек, луж и лавовых озёр." // Oh no, we've lost ore-oar joke
	attack_verb = list("ударил", "огрел", "вмазал", "стукнул", "шлёпнул", "врезал")
	force = 12
	resistance_flags = LAVA_PROOF | FIRE_PROOF

/obj/item/oar/get_ru_names()
	return alist(
		NOMINATIVE = "весло",
		GENITIVE = "весла",
		DATIVE = "веслу",
		ACCUSATIVE = "весло",
		INSTRUMENTAL = "веслом",
		PREPOSITIONAL = "весле",
	)

/datum/crafting_recipe/oar
	name = "goliath bone oar"
	result = /obj/item/oar
	reqs = list(/obj/item/stack/sheet/bone = 2)
	time = 15
	category = CAT_PRIMAL
	subcategory = CAT_MISC2

/datum/crafting_recipe/boat
	name = "goliath hide boat"
	result = /obj/vehicle/ridden/lavaboat
	reqs = list(/obj/item/stack/sheet/animalhide/goliath_hide = 3)
	time = 50
	category = CAT_PRIMAL
	subcategory = CAT_MISC2
