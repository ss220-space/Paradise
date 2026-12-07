/obj/ash_rune_centre
	name = "ash sigil"
	desc = "Незаконченная руна, нарисованная на пепле."
	gender = MALE
	icon = 'icons/effects/ash_runes.dmi'
	icon_state = "runaash_1"
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

	///Is our rune being transformed right now? Sanity check
	var/transforming = FALSE
	///Is our rune activated? Another sanity check, love it
	var/activated = FALSE

/obj/ash_rune_centre/get_ru_names()
	return alist(
		NOMINATIVE = "пепельный сигил",
		GENITIVE = "пепельного сигила",
		DATIVE = "пепельному сигилу",
		ACCUSATIVE = "пепельный сигил",
		INSTRUMENTAL = "пепельным сигилом",
		PREPOSITIONAL = "пепельном сигиле",
	)

/obj/ash_rune_centre/Initialize(mapload)
	. = ..()
	var/number = rand(1, 36)
	icon_state = "runaash_[number]"

/obj/ash_rune_centre/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/melee/touch_attack/healtouch/shaman))
		return ..()
	if(transforming)
		return ..()
	visible_message(span_notice("[user] прикаса[PLUR_ET_YUT(user)]ся рукой к руне."))
	transforming = TRUE
	var/obj/effect/rune_animation_landmark/our_landmark = locate() in orange(3, src)
	if(!our_landmark)
		visible_message(span_warning("Но ничего не происходит..."))
	if(!activated)
		our_landmark.activate()
	for(var/obj/effect/rune_fluff_marks/runes in orange(3, src))
		runes.activate()
	for(var/mob/a in GLOB.player_list)
		if(HAS_MIND_TRAIT(a, TRAIT_ASH_WALKER))
			a.playsound_local(a, 'sound/music/ash_ritual.ogg', 200, FALSE, channel = CHANNEL_JUKEBOX, pressure_affected = FALSE, use_reverb = FALSE)
	activate_rune()
	qdel(I)
	return ATTACK_CHAIN_PROCEED

/obj/ash_rune_centre/proc/activate_rune()
	if(activated)
		return
	activated = TRUE
	name = "ash rune"
	desc = "Полностью функционирующая руна, готовая для ритуальных действий."
	ru_names = alist(
		NOMINATIVE = "пепельная руна",
		GENITIVE = "пепельной руны",
		DATIVE = "пепельной руне",
		ACCUSATIVE = "пепельную руну",
		INSTRUMENTAL = "пепельной руной",
		PREPOSITIONAL = "пепельной руне",
	)
	AddComponent( \
		/datum/component/ritual_object, \
		/datum/ritual/ashwalker, \
	)

// Our little cheat in order to make first rune activation unforgetable
/obj/effect/rune_fluff_marks
	name = "ash rune"
	gender = FEMALE
	icon = 'icons/effects/ash_runes.dmi'
	icon_state = "runaash_2"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	plane = FLOOR_PLANE
	layer = TURF_DECAL_LAYER

/obj/effect/rune_fluff_marks/get_ru_names()
	return alist(
		NOMINATIVE = "пепельная руна",
		GENITIVE = "пепельной руны",
		DATIVE = "пепельной руне",
		ACCUSATIVE = "пепельную руну",
		INSTRUMENTAL = "пепельной руной",
		PREPOSITIONAL = "пепельной руне",
	)

/obj/effect/rune_fluff_marks/Initialize(mapload)
	. = ..()
	icon_state = ""
	invisibility = INVISIBILITY_MAXIMUM

/obj/effect/rune_fluff_marks/proc/activate()
	invisibility = 0
	var/number = rand(1, 36)
	icon_state = "runaash_[number]"

/obj/effect/rune_animation_landmark
	name = "ash rune"
	gender = FEMALE
	icon = 'icons/effects/ashwalker_rune.dmi'
	icon_state = "AshRun"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	plane = FLOOR_PLANE
	layer = TURF_DECAL_LAYER

/obj/effect/rune_animation_landmark/get_ru_names()
	return alist(
		NOMINATIVE = "пепельная руна",
		GENITIVE = "пепельной руны",
		DATIVE = "пепельной руне",
		ACCUSATIVE = "пепельную руну",
		INSTRUMENTAL = "пепельной руной",
		PREPOSITIONAL = "пепельной руне",
	)

/obj/effect/rune_animation_landmark/Initialize(mapload)
	. = ..()
	icon_state = ""
	invisibility = INVISIBILITY_MAXIMUM

/obj/effect/rune_animation_landmark/proc/activate()
	invisibility = 0
	flick("3", src)
	icon_state = "AshRun"
	visible_message(span_notice("Руна полностью готова к использованию!"))
