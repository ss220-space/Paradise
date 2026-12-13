#define DAMAGE_TO_SPRAY_BLOOD 10

/mob/living/carbon/hitby(atom/movable/AM, skipcatch, hitpush = TRUE, blocked = FALSE, datum/thrownthing/throwingdatum)
	if(skipcatch || !isitem(AM))
		return ..()

	var/obj/item/check = AM
	if(check.carbon_skip_catch_check(src))
		return ..()

	put_in_active_hand(AM)
	visible_message(span_warning("[src] лов[PLUR_IT_YAT(src)] [AM.declent_ru(ACCUSATIVE)]."))
	throw_mode_off()
	SEND_SIGNAL(src, COMSIG_CARBON_THROWN_ITEM_CAUGHT, AM)
	return TRUE

/**
 * Individual check for items to skip catching.
 */
/obj/item/proc/carbon_skip_catch_check(mob/living/carbon/user)
	. = TRUE
	if(!isturf(loc))
		return .
	if(!user.in_throw_mode)
		return .
	if(!(user.mobility_flags & MOBILITY_MOVE))
		return .
	if(HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return .
	if(user.get_active_hand())
		return .
	if(GetComponent(/datum/component/two_handed) && user.get_inactive_hand())
		return .
	. = FALSE

/mob/living/carbon/water_act(volume, temperature, source, method = REAGENT_TOUCH)
	. = ..()
	if(volume > 10) // Anything over 10 volume will make the mob wetter.
		adjust_wet_stacks(1)

/mob/living/carbon/attackby(obj/item/item, mob/living/user, list/modifiers)
	if(user.a_intent != INTENT_HELP)
		return ..()

	for(var/datum/surgery/surgery as anything in surgeries)
		if(surgery.next_step(user, src))
			return ATTACK_CHAIN_BLOCKED_ALL

	// Blunt tools and pills have no sharp-item attack signal.
	if(ishuman(src) && body_position == LYING_DOWN && !HAS_TRAIT(item, TRAIT_SURGERY_INITIATOR))
		var/mob/living/carbon/human/patient = src
		var/obj/item/organ/external/part = patient.get_organ(user.zone_selected)
		if(part?.can_start_blunt_action(item, user.zone_selected) && patient.use_surgical_tool(user, item))
			return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/mob/living/carbon/attack_hand(mob/living/carbon/human/user)
	if(!iscarbon(user))
		return

	if(SEND_SIGNAL(src, COMSIG_ATOM_ATTACK_HAND, user) & COMPONENT_CANCEL_ATTACK_CHAIN)
		. = TRUE

	for(var/datum/disease/virus/V in diseases)
		V.Contract(user, act_type = CONTACT, need_protection_check = TRUE, zone = user.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)

	for(var/datum/disease/virus/V in user.diseases)
		V.Contract(src, act_type = CONTACT, need_protection_check = TRUE, zone = user.zone_selected)

	if(body_position == LYING_DOWN && length(surgeries))
		if(user.a_intent == INTENT_HELP)
			for(var/datum/surgery/S in surgeries)
				if(S.next_step(user, src))
					return TRUE
	return FALSE

/mob/living/carbon/attack_slime(mob/living/simple_animal/slime/M)
	if(..()) //successful slime attack
		if(M.powerlevel > 0)
			var/stunprob = M.powerlevel * 7 + 10  // 17 at level 1, 80 at level 10
			if(prob(stunprob))
				M.powerlevel -= 3
				if(M.powerlevel < 0)
					M.powerlevel = 0
				visible_message(span_danger("[M.name] шокиру[PLUR_ET_YUT(M)] [src]!"), \
				span_userdanger("[M.name] шокиру[PLUR_ET_YUT(M)] вас!"))
				do_sparks(5, TRUE, src)
				var/power = (M.powerlevel + rand(0,3)) STATUS_EFFECT_CONSTANT
				Knockdown(power)
				Stuttering(power)
				if(prob(stunprob) && M.powerlevel >= 8)
					adjustFireLoss(M.powerlevel * rand(6, 6 + M.age_state.damage))
		return TRUE

/mob/living/carbon/is_mouth_covered(head_only = FALSE, mask_only = FALSE)
	if((!mask_only && head && (head.flags_cover & HEADCOVERSMOUTH)) || (!head_only && wear_mask && (wear_mask.flags_cover & MASKCOVERSMOUTH)))
		return TRUE

//Called when drawing cult runes/using cult spells. Deal damage to a random arm/hand, or chest if not there.
/mob/living/carbon/cult_self_harm(damage)
	var/dam_zone = pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
	var/obj/item/organ/external/affecting = get_organ(dam_zone)
	if(!affecting)
		affecting = get_organ(BODY_ZONE_CHEST)
	if(!affecting) //bruh where's your chest
		return FALSE
	apply_damage(damage, BRUTE, affecting)

/mob/living/carbon/bullet_act(obj/projectile/proj, def_zone)
	var/datum/armor_hit/hit = proj.check_hit_armor(src, def_zone)
	var/mob/living/carbon/human/patient = src
	var/closed_impact = hit.stopped_by_armor && ishuman(src) && patient.uses_field_trauma()
	if(!proj.nodamage && !QDELETED(src))
		var/obj/projectile/wound_source
		if(proj.causes_puncture && !hit.stopped_by_armor && proj.damage_type == BRUTE)
			wound_source = proj
		else if(proj.damage_type == BURN && proj.flag == LASER && istype(proj, /obj/projectile/beam))
			wound_source = proj
		apply_damage(hit.damage, proj.damage_type, def_zone, hit.blocked, used_weapon = wound_source)
		var/final_damage = hit.remaining_damage()
		if(!closed_impact && proj.damage_type == BRUTE && final_damage > DAMAGE_TO_SPRAY_BLOOD)
			spray_blood(get_dir(proj.starting, src), min(rand(1, max(1, floor(final_damage / 10))), 5), final_damage)
		if(!closed_impact && proj.dismemberment && final_damage > 0)
			check_projectile_dismemberment(proj, def_zone)
	// Penetration-dependent payloads see a stopped round as blocked. The blunt hit was applied above.
	if(closed_impact && proj.stamina && hit.blocked < 100 && !QDELETED(src))
		apply_stamina_hit(proj.stamina, def_zone)
	return proj.on_hit(src, closed_impact ? 100 : hit.blocked, def_zone)

#undef DAMAGE_TO_SPRAY_BLOOD
