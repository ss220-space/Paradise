/obj/item/seeds/nettle
	name = "pack of nettle seeds"
	packet_contents = "семян крапивы"
	desc = "Из этих семян вырастает крапива."
	icon_state = "seed-nettle"
	species = "nettle"
	plantname = "Nettles"
	plant_name_ru = "крапива"
	product = /obj/item/grown/nettle/basic
	lifespan = 30
	endurance = 40 // tuff like a toiger
	yield = 4
	growthstages = 5
	genes = list(/datum/plant_gene/trait/repeated_harvest, /datum/plant_gene/trait/plant_type/weed_hardy)
	mutatelist = list(/obj/item/seeds/nettle/death)
	reagents_add = list(/datum/reagent/acid = 0.5)

/obj/item/seeds/nettle/death
	name = "pack of death-nettle seeds"
	packet_contents = "семян смертокрапивы"
	desc = "Из этих семян вырастает смертокрапива."
	icon_state = "seed-deathnettle"
	species = "deathnettle"
	plantname = "Death Nettles"
	plant_name_ru = "смертокрапива"
	product = /obj/item/grown/nettle/death
	endurance = 25
	maturation = 8
	yield = 2
	genes = list(/datum/plant_gene/trait/repeated_harvest, /datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/stinging)
	mutatelist = list()
	reagents_add = list(/datum/reagent/acid/facid = 0.5, /datum/reagent/acid = 0.5)
	rarity = 20

/obj/item/grown/nettle //abstract type
	name = "nettle"
	gender = FEMALE
	desc = "Браться за неё голыми руками, пожалуй, <b>не стоит</b>."
	icon = 'icons/obj/items.dmi'
	icon_state = "nettle"
	damtype = "fire"
	force = 15
	hitsound = 'sound/weapons/bladeslice.ogg'
	throwforce = 5
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	origin_tech = "combat=3"
	attack_verb = list("ужалил")

/obj/item/grown/nettle/get_ru_names()
	return alist(
		NOMINATIVE = "крапива",
		GENITIVE = "крапивы",
		DATIVE = "крапиве",
		ACCUSATIVE = "крапиву",
		INSTRUMENTAL = "крапивой",
		PREPOSITIONAL = "крапиве",
	)

/obj/item/grown/nettle/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] поеда[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]! Похоже на попытку самоубийства."))
	return BRUTELOSS|TOXLOSS

/obj/item/grown/nettle/pickup(mob/living/user)
	. = ..()
	if(!ishuman(user))
		return TRUE
	var/mob/living/carbon/human/H = user
	var/obj/item/clothing/gloves = H.gloves
	if(isclothing(gloves) && gloves.clothing_flags & FINGERS_COVERED)
		return TRUE
	if(HAS_TRAIT(H, TRAIT_PIERCEIMMUNE))
		return TRUE
	H.apply_damage(force, BURN, def_zone = H.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	to_chat(H, span_userdanger("Крапива обожгла Вам голую руку!"))
	return TRUE

/obj/item/grown/nettle/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag)
		return
	if(force > 0)
		force -= rand(1, (force / 3) + 1) // When you whack someone with it, leaves fall off
	else
		to_chat(usr, "От ударов с крапивы осыпались все листья.")
		usr.temporarily_remove_item_from_inventory(src)
		qdel(src)

/obj/item/grown/nettle/basic
	seed = /obj/item/seeds/nettle

/obj/item/grown/nettle/basic/add_juice()
	..()
	force = round((5 + seed.potency / 5), 1)

/obj/item/grown/nettle/death
	seed = /obj/item/seeds/nettle/death
	name = "deathnettle"
	desc = "От одного взгляда на <span class='danger'>светящуюся</span> крапиву Вас охватывает <span class='boldannounceic'>ярость</span>!"
	icon_state = "deathnettle"
	force = 30
	throwforce = 15
	origin_tech = "combat=5"

/obj/item/grown/nettle/death/get_ru_names()
	return alist(
		NOMINATIVE = "смертокрапива",
		GENITIVE = "смертокрапивы",
		DATIVE = "смертокрапиве",
		ACCUSATIVE = "смертокрапиву",
		INSTRUMENTAL = "смертокрапивой",
		PREPOSITIONAL = "смертокрапиве",
	)

/obj/item/grown/nettle/death/add_juice()
	..()
	force = round((5 + seed.potency / 2.5), 1)

/obj/item/grown/nettle/death/pickup(mob/living/carbon/user)
	if(ishuman(user)) // If the pickup succeeded and is humanoid
		var/mob/living/carbon/human/H = user
		if(HAS_TRAIT(H, TRAIT_PIERCEIMMUNE))
			return ..()
		var/obj/item/clothing/gloves = H.gloves
		if((!isclothing(gloves) || !(gloves.clothing_flags & FINGERS_COVERED)) && prob(50))
			user.Paralyse(4 SECONDS)
			to_chat(user, span_userdanger("При попытке поднять смертокрапиву Вас оглушает жалящий ожог!"))
			return FALSE
	return ..()

/obj/item/grown/nettle/death/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	to_chat(target, span_danger("Едкая кислота смертокрапивы оглушает Вас!"))
	add_attack_logs(user, target, "Hit with [src]")
	target.AdjustEyeBlurry((force / 7) STATUS_EFFECT_CONSTANT)
	target.drop_from_active_hand()
	if(prob(20))
		target.Paralyse(2 SECONDS)

