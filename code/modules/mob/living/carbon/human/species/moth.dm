#define COCOON_WEAVE_DELAY 5 SECONDS
#define COCOON_EMERGE_DELAY 15 SECONDS
#define COCOON_HARM_AMOUNT 50
#define COCON_HEAL_AMOUNT 20
#define COCOON_NUTRITION_AMOUNT -200
#define FLYSWATTER_DAMAGE_MULTIPLIER 10
#define MOTH_PITCH_SHIFT 0.15 // a bit higher emotes

/datum/species/moth
	name = SPECIES_MOTH
	name_plural = "Nianae"
	ru_genitive = "луам"
	language = LANGUAGE_MOTH
	icobase = 'icons/mob/human_races/r_moth.dmi'
	deform = 'icons/mob/human_races/r_moth.dmi'
	inherent_factions = list("moth")
	inherent_traits = list(
		TRAIT_HAS_REGENERATION,
	)
	clothing_flags = HAS_UNDERWEAR | HAS_UNDERSHIRT
	bodyflags = HAS_HEAD_ACCESSORY | HAS_HEAD_MARKINGS | HAS_BODY_MARKINGS | HAS_WING | HAS_SKIN_COLOR
	reagent_tag = ORGANIC
	tox_mod = 1.5
	blood_species = "Nian"
	blood_color = BLOOD_COLOR_MOTH
	unarmed_type = /datum/unarmed_attack/claws
	scream_verb = "жужж%(ит,ат)%"
	female_giggle_sound = list('sound/voice/mothchitter.ogg')
	male_giggle_sound = list('sound/voice/mothchitter.ogg')
	male_scream_sound = list('sound/voice/scream_moth.ogg')
	female_scream_sound = list('sound/voice/scream_moth.ogg')
	male_sneeze_sound = list('sound/effects/mob_effects/mothsneeze.ogg')
	female_sneeze_sound = list('sound/effects/mob_effects/mothsneeze.ogg')
	female_laugh_sound = list('sound/voice/mothlaugh.ogg')
	male_laugh_sound = list('sound/voice/mothlaugh.ogg')
	female_cough_sounds = list('sound/effects/mob_effects/mothcough.ogg')
	male_cough_sounds = list('sound/effects/mob_effects/mothcough.ogg')
	default_headacc = "Plain Antennae"
	default_headacc_colour = "#F7D896"
	default_bodyacc = "Plain Wings"
	wing = "plain"
	eyes = "moth_eyes_s"
	butt_sprite = "nian"
	siemens_coeff = 1.5

	has_organ = list(
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/heart/nian,
		INTERNAL_ORGAN_LUNGS = /obj/item/organ/internal/lungs/nian,
		INTERNAL_ORGAN_LIVER = /obj/item/organ/internal/liver/nian,
		INTERNAL_ORGAN_KIDNEYS = /obj/item/organ/internal/kidneys/nian,
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain/nian,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes/nian,
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears/nian,
	)

	meat_type = /obj/item/reagent_containers/food/snacks/meat/humanoid/nian

	has_limbs = list(
		BODY_ZONE_CHEST = list("path" = /obj/item/organ/external/chest),
		BODY_ZONE_PRECISE_GROIN = list("path" = /obj/item/organ/external/groin),
		BODY_ZONE_HEAD = list("path" = /obj/item/organ/external/head),
		BODY_ZONE_L_ARM = list("path" = /obj/item/organ/external/arm),
		BODY_ZONE_R_ARM = list("path" = /obj/item/organ/external/arm/right),
		BODY_ZONE_L_LEG = list("path" = /obj/item/organ/external/leg),
		BODY_ZONE_R_LEG = list("path" = /obj/item/organ/external/leg/right),
		BODY_ZONE_PRECISE_L_HAND = list("path" = /obj/item/organ/external/hand),
		BODY_ZONE_PRECISE_R_HAND = list("path" = /obj/item/organ/external/hand/right),
		BODY_ZONE_PRECISE_L_FOOT = list("path" = /obj/item/organ/external/foot),
		BODY_ZONE_PRECISE_R_FOOT = list("path" = /obj/item/organ/external/foot/right),
		BODY_ZONE_WING = list("path" = /obj/item/organ/external/wing/nian),
	)

	optional_body_accessory = FALSE

	suicide_messages = list(
		"откусывает свои усики!",
		"вспарывает себе живот!",
		"отрывает себе крылья!",
		"заддерживает своё дыхание!",
	)
	toxic_food = MEAT | JUNKFOOD
	disliked_food = FRIED | RAW | EGG
	liked_food = SUGAR | GROSS | FRUIT | VEGETABLES
	special_diet = MATERIAL_CLASS_CLOTH

	age_sheet = list(
		SPECIES_AGE_MIN = 3,
		SPECIES_AGE_MAX = 60,
		JOB_MIN_AGE_HIGH_ED = 15,
		JOB_MIN_AGE_COMMAND = 15,
	)

	max_select_skills = list(
		/datum/skill/service/cleaning = 3,
		/datum/skill/combat/accuracy = 1,
	)

/datum/species/moth/on_species_gain(mob/living/carbon/human/H)
	. = ..()
	H.add_movespeed_mod_immunities(type, /datum/movespeed_modifier/limbless)
	var/datum/action/innate/cocoon/cocoon = locate() in H.actions
	if(!cocoon)
		cocoon = new
		cocoon.Grant(H)
	RegisterSignal(H, COMSIG_LIVING_FIRE_TICK, PROC_REF(check_burn_wings))
	RegisterSignal(H, COMSIG_LIVING_AHEAL, PROC_REF(on_aheal))
	RegisterSignal(H, COMSIG_HUMAN_CHANGE_BODY_ACCESSORY, PROC_REF(on_change_body_accessory))
	RegisterSignal(H, COMSIG_HUMAN_CHANGE_HEAD_ACCESSORY, PROC_REF(on_change_head_accessory))
	RegisterSignal(H, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(damage_weakness))

/datum/species/monkey/gain_muscles(mob/living/target, default, max_level, can_become_stronger)
	..(target, STRENGTH_LEVEL_WEAK, STRENGTH_LEVEL_STRONG, can_become_stronger)

/datum/species/moth/on_species_loss(mob/living/carbon/human/H)
	. = ..()
	H.remove_movespeed_mod_immunities(type, /datum/movespeed_modifier/limbless)
	var/datum/action/innate/cocoon/cocoon = locate() in H.actions
	cocoon?.Remove(H)
	UnregisterSignal(H, COMSIG_LIVING_FIRE_TICK)
	UnregisterSignal(H, COMSIG_LIVING_AHEAL)
	UnregisterSignal(H, COMSIG_HUMAN_CHANGE_BODY_ACCESSORY)
	UnregisterSignal(H, COMSIG_HUMAN_CHANGE_HEAD_ACCESSORY)
	UnregisterSignal(H, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	H.remove_status_effect(STATUS_EFFECT_BURNT_WINGS)

/datum/species/moth/handle_reagents(mob/living/carbon/human/H, datum/reagent/R)
	if(R.type == /datum/reagent/pestkiller)
		H.adjustToxLoss(3)
		H.reagents.remove_reagent(R.type, REAGENTS_METABOLISM)
		return TRUE

	return ..()

/datum/species/moth/get_species_runechat_color(mob/living/carbon/human/H)
	return H.m_colours["body"]

/datum/species/moth/proc/damage_weakness(datum/source, list/damage_mods, damage_amount, damagetype, def_zone, sharp, obj/item/used_weapon)
	SIGNAL_HANDLER

	if(istype(used_weapon, /obj/item/melee/flyswatter))
		damage_mods += FLYSWATTER_DAMAGE_MULTIPLIER // Yes, a 10x damage modifier

/datum/species/moth/spec_Process_Spacemove(mob/living/carbon/human/user, movement_dir, continuous_move = FALSE)
	. = FALSE
	var/turf/user_turf = get_turf(user)
	if(!user_turf)
		return .
	if(isspaceturf(user_turf))
		return .
	if(user.has_status_effect(STATUS_EFFECT_BURNT_WINGS) || !user.get_organ(BODY_ZONE_WING))
		return .
	if(isobj(user.loc))
		// Can't fly if you're in a box/mech/whatever.
		return FALSE
	var/datum/gas_mixture/current = user_turf.get_air()
	if(current && (current.return_pressure() >= ONE_ATMOSPHERE * 0.85)) //as long as there's reasonable pressure and no gravity, flight is possible
		return TRUE

/datum/species/moth/spec_thunk(mob/living/carbon/human/H)
	if(!H.has_status_effect(STATUS_EFFECT_BURNT_WINGS))
		return TRUE

/datum/species/moth/proc/check_burn_wings(mob/living/carbon/human/H) //do not go into the extremely hot light. you will not survive
	SIGNAL_HANDLER
	if(H.on_fire && !H.has_status_effect(STATUS_EFFECT_BURNT_WINGS) && H.bodytemperature >= 400 && H.fire_stacks > 0)
		to_chat(H, span_warning("Ваши драгоценные крылья сгорят дотла!"))
		H.apply_status_effect(STATUS_EFFECT_BURNT_WINGS)

/datum/species/moth/proc/on_aheal(mob/living/carbon/human/H)
	SIGNAL_HANDLER
	H.remove_status_effect(STATUS_EFFECT_BURNT_WINGS)

/// Blocks body accessory changes while the wings are burnt.
/datum/species/moth/proc/on_change_body_accessory(mob/living/carbon/human/changed_moth)
	SIGNAL_HANDLER
	var/datum/status_effect/burnt_wings/effect = changed_moth.has_status_effect(STATUS_EFFECT_BURNT_WINGS)
	if(effect && !effect.restoring)
		return COMSIG_HUMAN_NO_CHANGE_APPEARANCE

/// Same as above, for head accessories.
/datum/species/moth/proc/on_change_head_accessory(mob/living/carbon/human/changed_moth)
	SIGNAL_HANDLER
	var/datum/status_effect/burnt_wings/effect = changed_moth.has_status_effect(STATUS_EFFECT_BURNT_WINGS)
	if(effect && !effect.restoring)
		return COMSIG_HUMAN_NO_CHANGE_APPEARANCE

/datum/action/innate/cocoon
	name = "Кокон"
	desc = "Восстанавливает крылья и усики, а также лечит повреждения. Если кокон будет разрушен извне, вы получите серьёзные травмы!"
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED|AB_CHECK_TURF
	button_icon = 'icons/effects/effects.dmi'
	button_icon_state = "cocoon1"

/datum/action/innate/cocoon/Activate()
	var/mob/living/carbon/human/moth/H = owner
	if(H.nutrition < COCOON_NUTRITION_AMOUNT)
		to_chat(H, span_warning("Вы слишком голодны для создания кокона!"))
		return
	H.visible_message(span_notice("[H] замирает, начиная плести кокон..."), span_notice("Вы концентрируетесь на создании кокона... (Это займёт [COCOON_WEAVE_DELAY / 10] секунд, вы должны оставаться неподвижным.)"))
	if(do_after(H, COCOON_WEAVE_DELAY, H, DEFAULT_DOAFTER_IGNORE|DA_IGNORE_HELD_ITEM))
		if(H.incapacitated)
			to_chat(H, span_warning("Вы не можете создать кокон в текущем состоянии."))
			return
		H.visible_message(span_notice("[H] заканчивает плести кокон!"), span_notice("Вы заканчиваете плести свой кокон."))
		add_game_logs("weaved [src] at [AREACOORD(H)].", H)
		var/obj/structure/moth/cocoon/C = new(get_turf(H))
		ADD_TRAIT(H, TRAIT_KNOCKEDOUT, COCOONED_TRAIT)
		H.forceMove(C)
		addtimer(CALLBACK(src, PROC_REF(emerge), C), COCOON_EMERGE_DELAY, TIMER_UNIQUE)
	else
		to_chat(H, span_warning("Для создания кокона необходимо оставаться неподвижным!"))

/**
 * Removes moth from cocoon, restores burnt wings */

/datum/action/innate/cocoon/proc/emerge(obj/structure/moth/cocoon/C)
	C.preparing_to_emerge = FALSE
	qdel(C)

/obj/structure/moth/cocoon
	name = "Кокон Ниан"
	desc = "Кто-то завернулся в кокон."
	icon = 'icons/effects/effects.dmi'
	icon_state = "cocoon1"
	color = LIGHT_COLOR_DIM_YELLOW //So tiders (hopefully) don't decide to immediately bust them open
	max_integrity = 60
	var/preparing_to_emerge = TRUE

/obj/structure/moth/cocoon/Initialize(mapload)
	. = ..()
	icon_state = pick("cocoon1", "cocoon2", "cocoon3")

/obj/structure/moth/cocoon/Destroy()
	if(preparing_to_emerge)
		visible_message(span_danger("[src] разбивается, нанося вред Ниан внутри!"))
		for(var/mob/living/carbon/human/H in contents)
			H.forceMove(loc)
			REMOVE_TRAIT(H, TRAIT_KNOCKEDOUT, COCOONED_TRAIT)
			H.take_overall_damage(COCOON_HARM_AMOUNT, COCOON_HARM_AMOUNT)
			H.AdjustWeakened(10 SECONDS)
		return ..()

	visible_message(span_danger("[src] раскрывается изнутри!"))
	for(var/mob/living/carbon/human/H in contents)
		H.forceMove(loc)
		H.adjust_nutrition(COCOON_NUTRITION_AMOUNT)
		H.remove_status_effect(STATUS_EFFECT_BURNT_WINGS)
		REMOVE_TRAIT(H, TRAIT_KNOCKEDOUT, COCOONED_TRAIT)
		H.heal_overall_damage(COCON_HEAL_AMOUNT, COCON_HEAL_AMOUNT)
	return ..()

/// Burnt wings: remembers the old accessories, swaps in the burnt ones and restores everything on removal.
/datum/status_effect/burnt_wings
	id = "burnt_wings"
	alert_type = null
	/// Previous body accessory, restored in on_remove().
	var/old_body_accessory
	/// Previous head accessory style (ha_style).
	var/old_head_accessory
	/// While TRUE the effect itself is changing the appearance, so the signal handlers don't block it.
	var/restoring = FALSE

/datum/status_effect/burnt_wings/on_creation(mob/living/new_owner, ...)
	. = ..()
	var/mob/living/carbon/human/burnt_moth = new_owner
	if(!istype(burnt_moth))
		return
	restoring = TRUE
	// The organ is the source of truth: update_wing_layer() draws from it,
	// while the mob's field may be stale after change_body_accessory().
	var/obj/item/organ/external/wing/wing_organ = burnt_moth.get_organ(BODY_ZONE_WING)
	var/datum/body_accessory/current = wing_organ?.body_accessory || burnt_moth.body_accessory
	if(current && !istype(current, /datum/body_accessory/wing/burnt_off))
		old_body_accessory = current.name
	var/obj/item/organ/external/head/head_organ = burnt_moth.get_organ(BODY_ZONE_HEAD)
	old_head_accessory = head_organ?.ha_style
	REMOVE_TRAIT(burnt_moth, TRAIT_WINGS_OPEN, TRAIT_WINGS_OPEN)
	ADD_TRAIT(burnt_moth, TRAIT_BURNT_WINGS, STATUS_EFFECT_BURNT_WINGS)
	burnt_moth.change_head_accessory(/datum/sprite_accessory/head_accessory/moth/burnt_off::name)
	burnt_moth.change_body_accessory(/datum/body_accessory/wing/burnt_off::name, burnt_moth)
	restoring = FALSE

/// Restores the moth's previous wings and antennae.
/datum/status_effect/burnt_wings/on_remove()
	var/mob/living/carbon/human/recovering_moth = owner
	if(istype(recovering_moth))
		restoring = TRUE
		if(old_body_accessory)
			recovering_moth.change_body_accessory(old_body_accessory, recovering_moth)
			var/obj/item/organ/external/wing/wing_organ = recovering_moth.get_organ(BODY_ZONE_WING)
			if(wing_organ)
				wing_organ.body_accessory = GLOB.body_accessory_by_name[old_body_accessory]
		if(old_head_accessory && SSaccessories.head_accessory_list[old_head_accessory])
			recovering_moth.change_head_accessory(old_head_accessory)
		REMOVE_TRAIT(recovering_moth, TRAIT_WINGS_OPEN, TRAIT_WINGS_OPEN)
		REMOVE_TRAIT(recovering_moth, TRAIT_BURNT_WINGS, STATUS_EFFECT_BURNT_WINGS)
		recovering_moth.update_body()
		recovering_moth.update_wing_layer()
	restoring = FALSE
	return ..()

/datum/species/moth/get_emote_pitch(mob/living/carbon/human/H, tolerance)
	. = ..()
	. += MOTH_PITCH_SHIFT

#undef COCOON_WEAVE_DELAY
#undef COCOON_EMERGE_DELAY
#undef COCOON_HARM_AMOUNT
#undef COCON_HEAL_AMOUNT
#undef COCOON_NUTRITION_AMOUNT
#undef FLYSWATTER_DAMAGE_MULTIPLIER
#undef MOTH_PITCH_SHIFT
