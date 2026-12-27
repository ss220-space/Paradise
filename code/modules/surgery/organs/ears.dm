/obj/item/organ/internal/ears
	name = "ears"
	desc = "Парный орган, отвечающий за аудиальное восприятие окружающей среды и получение информации о положении гуманоида в пространстве. Эти принадлежали человеку."
	gender = PLURAL
	icon_state = "ears"
	parent_organ_zone = BODY_ZONE_HEAD
	slot = INTERNAL_ORGAN_EARS

/obj/item/organ/internal/ears/get_ru_names()
	return alist(
		NOMINATIVE = "уши человека",
		GENITIVE = "ушей человека",
		DATIVE = "ушам человека",
		ACCUSATIVE = "уши человека",
		INSTRUMENTAL = "ушами человека",
		PREPOSITIONAL = "ушах человека",
	)

/obj/item/organ/internal/ears/invincible/internal_receive_damage(amount, silent)
	return FALSE

/obj/item/organ/internal/ears/on_life()
	if(!iscarbon(owner))
		return
	var/mob/living/carbon/C = owner

	if(!istype(C))
		return

	// If we have non-damage related deafness like mutations, quirks or clothing (earmuffs), don't bother processing here.
	// Ear healing from earmuffs or chems happen elsewhere
	if(HAS_TRAIT_NOT_FROM(owner, TRAIT_DEAF, EAR_DAMAGE))
		return

	if(is_dead())
		C.Deaf(2 SECONDS)
	else
		if((damage > 10) && prob(damage / 30))
			C.Deaf(8 SECONDS)

	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		if((H.l_ear && (H.l_ear.item_flags & HEALS_EARS)) || (H.r_ear && (H.r_ear.item_flags & HEALS_EARS)))
			H.AdjustDeaf(-1 SECONDS)
			heal_internal_damage(0.1)

/obj/item/organ/internal/ears/insert(mob/living/carbon/organ_owner, special)
	. = ..()
	REMOVE_TRAIT(organ_owner, TRAIT_DEAF, NO_EARS)

/obj/item/organ/internal/ears/remove(mob/living/carbon/organ_owner, special)
	. = ..()
	// Do not apply with special flag, even if it would ultimately be redundant by new ears being hot-swapped in.
	// This is so we don't trip signal_addtrait when hot-swapping ears, which could cause inappropriate behavior like nuking sound effects.
	if(!special)
		organ_owner.update_ear_deafness()

/// Recomputes only the deafness source related to the absence of an ear organ.
/mob/living/carbon/proc/update_ear_deafness()
	if(get_organ_slot(INTERNAL_ORGAN_EARS))
		REMOVE_TRAIT(src, TRAIT_DEAF, NO_EARS)
	else
		ADD_TRAIT(src, TRAIT_DEAF, NO_EARS)

/mob/living/carbon/human/update_ear_deafness()
	if(dna?.species?.hears_without_ears)
		REMOVE_TRAIT(src, TRAIT_DEAF, NO_EARS)
	else
		..()

/obj/item/organ/internal/ears/has_damage()
	. = ..()
	if(.)
		return .
	if(owner.AmountDeaf())
		return TRUE

/obj/item/organ/internal/ears/surgeryize()
	owner?.SetDeaf(0)
	heal_internal_damage(100)

/obj/item/organ/internal/ears/cybernetic
	name = "cybernetic ears"
	desc = "Электронное устройство, имитирующее работу органических ушей. Функционально не имеет никаких отличий от органического аналога, кроме производственных затрат."
	icon_state = "eyes-c"
	origin_tech = "biotech=4"
	status = ORGAN_ROBOT
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/ears/cybernetic/get_ru_names()
	return alist(
		NOMINATIVE = "кибернетические уши",
		GENITIVE = "кибернетических ушей",
		DATIVE = "кибернетическим ушам",
		ACCUSATIVE = "кибернетические уши",
		INSTRUMENTAL = "кибернетическими ушами",
		PREPOSITIONAL = "кибернетических ушах",
	)

/obj/item/organ/internal/ears/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return

	internal_receive_damage(30)

	if(!iscarbon(owner))
		return

	var/mob/living/carbon/C = owner
	var/losstime = 120 SECONDS

	if(HAS_TRAIT(C, TRAIT_ADVANCED_CYBERIMPLANTS))
		losstime /= 3

	C.AdjustDeaf(losstime)
