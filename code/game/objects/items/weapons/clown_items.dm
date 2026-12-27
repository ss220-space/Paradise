/* Clown Items
 * Contains:
 *		Banana Peels
 *		Soap
 *		Bike Horns
 */

/*
 * Bike Horns
 */

/obj/item/bikehorn
	name = "bike horn"
	gender = MALE
	desc = "Клаксон, снятый с велосипеда."
	icon_state = "bike_horn"
	item_state = "bike_horn"
	hitsound = null
	throwforce = 3
	w_class = WEIGHT_CLASS_TINY
	var/list/honk_sounds = list('sound/items/bikehorn.ogg')
	throw_speed = 3
	throw_range = 15
	attack_verb = list("хонкнул")

/obj/item/bikehorn/get_ru_names()
	return alist(
		NOMINATIVE = "велосипедный клаксон",
		GENITIVE = "велосипедного клаксона",
		DATIVE = "велосипедному клаксону",
		ACCUSATIVE = "велосипедный клаксон",
		INSTRUMENTAL = "велосипедным клаксоном",
		PREPOSITIONAL = "велосипедном клаксоне",
	)

/obj/item/bikehorn/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, honk_sounds, 50, falloff_exponent = 20) //die off quick please

/obj/item/bikehorn/airhorn
	name = "air horn"
	desc = "Ну и где вы такое раздобыли?"
	icon_state = "air_horn"
	origin_tech = "materials=4;engineering=4"
	honk_sounds = list('sound/items/airhorn2.ogg')

/obj/item/bikehorn/airhorn/get_ru_names()
	return alist(
		NOMINATIVE = "пневматический гудок",
		GENITIVE = "пневматического гудка",
		DATIVE = "пневматическому гудку",
		ACCUSATIVE = "пневматический гудок",
		INSTRUMENTAL = "пневматическим гудком",
		PREPOSITIONAL = "пневматическом гудке",
	)

/obj/item/bikehorn/golden
	name = "golden bike horn"
	desc = "Думаете, золото? Да он же явно из бананиума! Хонк!"
	icon_state = "gold_horn"
	item_state = "gold_horn"

/obj/item/bikehorn/golden/get_ru_names()
	return alist(
		NOMINATIVE = "золотой велосипедный клаксон",
		GENITIVE = "золотого велосипедного клаксона",
		DATIVE = "золотому велосипедному клаксону",
		ACCUSATIVE = "золотой велосипедный клаксон",
		INSTRUMENTAL = "золотым велосипедным клаксоном",
		PREPOSITIONAL = "золотом велосипедном клаксоне",
	)

/obj/item/bikehorn/golden/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(ATTACK_CHAIN_SUCCESS_CHECK(.))
		flip_mobs()

/obj/item/bikehorn/golden/attack_self(mob/user)
	flip_mobs()
	..()

/obj/item/bikehorn/golden/proc/flip_mobs(mob/living/carbon/M, mob/user)
	var/turf/T = get_turf(src)
	for(M in ohearers(7, T))
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(HAS_TRAIT(H, TRAIT_DEAF))
				continue
		M.emote("flip")

#define LAUGH_COOLDOWN 30 SECONDS
#define LAUGH_COOLDOWN_CMAG 10 SECONDS

/obj/item/clown_recorder
	name = "clown recorder"
	gender = MALE
	desc = "Если публика не смеётся, просто включите запись."
	icon = 'icons/obj/device.dmi'
	icon_state = "clown_recorder"
	item_state = "analyzer"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	materials = list(MAT_METAL = 180, MAT_GLASS = 90)
	force = 2
	actions_types = list(/datum/action/item_action/laugh_track)
	var/cooldown = 0

/obj/item/clown_recorder/get_ru_names()
	return alist(
		NOMINATIVE = "клоунский магнитофон",
		GENITIVE = "клоунского магнитофона",
		DATIVE = "клоунскому магнитофону",
		ACCUSATIVE = "клоунский магнитофон",
		INSTRUMENTAL = "клоунским магнитофоном",
		PREPOSITIONAL = "клоунском магнитофоне",
	)

/obj/item/clown_recorder/attack_self(mob/user)
	if(cooldown > world.time)
		to_chat(user, span_notice("Плёнка ещё перематывается."))
		return
	playsound(src, pick('sound/voice/sitcom_laugh1.ogg', 'sound/voice/sitcom_laugh2.ogg', 'sound/voice/sitcom_laugh3.ogg', 'sound/voice/sitcom_laugh4.ogg', 'sound/voice/sitcom_laugh5.ogg'), 50, FALSE)

	if(!(obj_flags & CMAGGED))
		cooldown = world.time + LAUGH_COOLDOWN
	else
		cooldown = world.time + LAUGH_COOLDOWN_CMAG

/obj/item/clown_recorder/cmag_act(mob/user, obj/item/card/cmag/cmag_card)
	. = ..()
	if(obj_flags & CMAGGED)
		return FALSE
	to_chat(user, span_notice("Бананиумовая слизь ускорила работу заводного механизма!"))
	obj_flags |= CMAGGED
	return TRUE

#undef LAUGH_COOLDOWN
#undef LAUGH_COOLDOWN_CMAG
