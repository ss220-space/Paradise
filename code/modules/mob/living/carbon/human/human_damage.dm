//Updates the mob's health from organs and mob damage variables
/mob/living/carbon/human/updatehealth(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()

	if(uses_machine_trauma())
		var/obj/item/organ/internal/brain/core = get_organ_slot(INTERNAL_ORGAN_BRAIN)
		set_health(ipc_shutdown_reason() ? 0 : round(maxHealth * (1 - core.damage / core.max_damage), DAMAGE_PRECISION))
		update_stat(reason, should_log)
		update_stamina()
		return

	if(uses_crystal_trauma())
		// Preserve non-structural damage sources. Local cracks never enter the legacy HP death threshold.
		set_health(round(maxHealth * crystal_vital_integrity() - getToxLoss() - getCloneLoss() - getOxyLoss(), DAMAGE_PRECISION))
		update_stat("updatehealth([reason])", should_log)
		update_stamina()
		return

	var/total_burn  = 0
	var/total_brute = 0

	for(var/obj/item/organ/external/bodypart as anything in bodyparts)	//hardcoded to streamline things a bit
		total_brute += bodypart.brute_dam //calculates health based on organ brute and burn
		total_burn += bodypart.burn_dam

	var/toxic_damage = uses_field_trauma() ? 0 : getToxLoss()
	set_health(round(maxHealth - getOxyLoss() - toxic_damage - getCloneLoss() - total_burn - total_brute, DAMAGE_PRECISION))
	update_stat("updatehealth([reason])", should_log)
	update_stamina()

	if(((maxHealth - total_burn) < HEALTH_THRESHOLD_DEAD) && stat == DEAD)
		ChangeToHusk()

/mob/living/carbon/human/update_stamina()
	. = ..()
	update_movespeed_damage_modifiers()

/mob/living/carbon/human/update_movespeed_damage_modifiers()
	if(HAS_TRAIT(src, TRAIT_IGNOREDAMAGESLOWDOWN))
		remove_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown)
		remove_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown_flying)
		return

	var/health_deficiency = (uses_field_trauma() ? staminaloss : max(maxHealth - health, staminaloss)) - shock_reduction()
	if(health_deficiency >= 40)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown, multiplicative_slowdown = health_deficiency / 75)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown_flying, multiplicative_slowdown = health_deficiency / 25)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown)
		remove_movespeed_modifier(/datum/movespeed_modifier/damage_slowdown_flying)

/mob/living/carbon/human/adjustBrainLoss(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return STATUS_UPDATE_NONE

	if(!forced && amount > 0)
		amount *= ((100 - clamp(blocked + get_blocking_resistance(amount, BRAIN, used_weapon = used_weapon), 0, 100)) / 100)
		amount *= get_incoming_damage_modifier(amount, BRAIN, used_weapon = used_weapon)
		if(amount <= 0)
			return STATUS_UPDATE_NONE

	if(dna.species.has_organ[INTERNAL_ORGAN_BRAIN])
		var/obj/item/organ/internal/brain/sponge = get_int_organ(/obj/item/organ/internal/brain)
		if(sponge)
			if(amount < 0 && uses_field_trauma() && sponge.requires_neural_repair())
				return STATUS_UPDATE_NONE
			sponge.damage = clamp(round(sponge.damage + amount, DAMAGE_PRECISION), 0, 120)
			if(sponge.damage >= 120 && stat != DEAD)
				handle_brain_death(sponge)
	if(updating_health)
		if(uses_crystal_trauma() || uses_machine_trauma())
			updatehealth("adjustBrainLoss")
		else
			update_stat("adjustBrainLoss")
	return STATUS_UPDATE_STAT

/mob/living/carbon/human/setBrainLoss(amount, updating_health = TRUE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return STATUS_UPDATE_NONE

	if(dna.species.has_organ[INTERNAL_ORGAN_BRAIN])
		var/obj/item/organ/internal/brain/sponge = get_int_organ(/obj/item/organ/internal/brain)
		if(sponge)
			sponge.damage = clamp(round(amount, DAMAGE_PRECISION), 0, 120)
			if(sponge.damage >= 120 && stat != DEAD)
				handle_brain_death(sponge)
	if(updating_health)
		if(uses_crystal_trauma() || uses_machine_trauma())
			updatehealth("setBrainLoss")
		else
			update_stat("setBrainLoss")
	return STATUS_UPDATE_STAT

/// Damage at the brain-death threshold must travel with the actual organ.
/mob/living/carbon/human/proc/handle_brain_death(obj/item/organ/internal/brain/brain)
	if(uses_field_trauma())
		if(!brain.is_robotic() && brain.vital && !brain.is_dead())
			brain.necrotize(TRUE) // Vital organ necrosis also calls death().
	else if(uses_machine_trauma())
		burn_out_ipc_core()
	else
		visible_message(span_alert("<b>[DECLENT_RU_CAP(src, NOMINATIVE)]</b> обмяк[GEND_LA_LO_LI(src)], [GEND_HIS_HER(src)] выражение лица совершенно пустое."))
	if(stat != DEAD)
		death()

/mob/living/carbon/human/getBrainLoss()
	. = 0
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return .

	if(!dna.species.has_organ[INTERNAL_ORGAN_BRAIN])
		return .

	var/obj/item/organ/internal/brain/sponge = get_int_organ(/obj/item/organ/internal/brain)
	if(sponge)
		return min(sponge.damage, maxHealth * 2)

	if(ischangeling(src) || HAS_TRAIT(src, TRAIT_I_WANT_BRAINS))
		// if a changeling has no brain, they have no brain damage.
		return 0

	return 200

/mob/living/carbon/human/adjustHeartLoss(amount, updating_health = TRUE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return STATUS_UPDATE_NONE

	if(dna.species.has_organ[INTERNAL_ORGAN_HEART])
		var/obj/item/organ/internal/heart/hearty = get_int_organ(/obj/item/organ/internal/heart)
		if(hearty)
			hearty.internal_receive_damage(amount)
	if(updating_health)
		update_stat("adjustHeartLoss")
	return STATUS_UPDATE_STAT

/mob/living/carbon/human/setHeartLoss(amount, updating_health = TRUE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return STATUS_UPDATE_NONE	//godmode

	if(dna.species.has_organ[INTERNAL_ORGAN_HEART])
		var/obj/item/organ/internal/heart/hearty = get_int_organ(/obj/item/organ/internal/heart)
		if(hearty)
			hearty.damage = clamp(round(amount, DAMAGE_PRECISION), 0, hearty.max_damage)
			hearty.check_pump_drive()
			if(hearty.damage >= hearty.max_damage)
				hearty.necrotize()
			else if(hearty.damage == 0)
				hearty.unnecrotize()
	if(updating_health)
		update_stat("setHeartLoss")
	return STATUS_UPDATE_STAT

/mob/living/carbon/human/getHeartLoss()
	. = 0
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return .

	if(!dna.species.has_organ[INTERNAL_ORGAN_HEART])
		return .

	var/obj/item/organ/internal/heart/hearty = get_int_organ(/obj/item/organ/internal/heart)
	if(hearty)
		return min(hearty.damage, maxHealth * 2)

	return 200

/mob/living/carbon/human/check_brain_for_complex_interactions()
	if(getBrainLoss() >= 60 || prob(getBrainLoss()))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_I_WANT_BRAINS))
		return FALSE
	var/datum/disease/virus/advance/A = locate(/datum/disease/virus/advance) in diseases
	if(istype(A))
		var/datum/symptom/headache/S = locate(/datum/symptom/headache) in A.symptoms
		if(istype(S))
			return FALSE
	return TRUE

//These procs fetch a cumulative total damage from all organs
/mob/living/carbon/human/getBruteLoss()
	. = 0
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return .
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		. += bodypart.brute_dam

/mob/living/carbon/human/getFireLoss()
	. = 0
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return .
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		. += bodypart.burn_dam

/mob/living/carbon/human/adjustBruteLoss(
	amount = 0,
	updating_health = TRUE,
	def_zone = null,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = null,
)
	. = STATUS_UPDATE_NONE
	if(isnull(affect_robotic))
		affect_robotic = amount > 0 || !uses_field_trauma()
	if(amount > 0)
		. |= take_overall_damage(amount, 0, blocked, forced, updating_health, used_weapon, sharp, silent, affect_robotic)
	else if(def_zone && !affect_robotic && uses_field_trauma())
		var/obj/item/organ/external/part = isexternalorgan(def_zone) ? def_zone : get_organ(def_zone)
		if(part)
			treat_field_tissue(-amount, 0, part)
	else
		. |= heal_overall_damage(amount, 0, updating_health, FALSE, affect_robotic)

/mob/living/carbon/human/adjustFireLoss(
	amount = 0,
	updating_health = TRUE,
	def_zone = null,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = null,
)
	. = STATUS_UPDATE_NONE
	if(isnull(affect_robotic))
		affect_robotic = amount > 0 || !uses_field_trauma()
	if(amount > 0)
		. |= take_overall_damage(0, amount, blocked, forced, updating_health, used_weapon, sharp, silent, affect_robotic)
	else if(def_zone && !affect_robotic && uses_field_trauma())
		var/obj/item/organ/external/part = isexternalorgan(def_zone) ? def_zone : get_organ(def_zone)
		if(part)
			treat_field_tissue(0, -amount, part)
	else
		. |= heal_overall_damage(0, amount, updating_health, FALSE, affect_robotic)

/mob/living/carbon/human/setCloneLoss(amount, updating_health = TRUE)
	. = ..()
	if(!. || getCloneLoss() > 1)	//assuming cloneloss was set to 0
		return .
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		bodypart.unmutate()

/mob/living/carbon/human/adjustCloneLoss(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
)
	. = ..()
	if(!.)
		return .

	var/new_cloneloss = getCloneLoss()
	if(new_cloneloss < 1)	//no cloneloss, fixes organs
		for(var/obj/item/organ/external/bodypart as anything in bodyparts)
			bodypart.unmutate()
		return .

	if(amount > 0) //cloneloss is being added
		if(prob(min(80, new_cloneloss + 10)))
			var/list/obj/item/organ/external/candidates = list() //TYPECASTED LISTS ARE NOT A FUCKING THING WHAT THE FUCK
			for(var/obj/item/organ/external/bodypart as anything in bodyparts)
				if(bodypart.is_robotic())
					continue
				if(!bodypart.is_mutated())
					candidates += bodypart

			var/obj/item/organ/external/chosen_bodypart = safepick(candidates)
			if(chosen_bodypart)
				chosen_bodypart.mutate()
				chosen_bodypart.add_autopsy_data("Mutation", amount)
		return .

	//cloneloss is being subtracted
	if(prob(max(0, 80 - new_cloneloss)))
		for(var/obj/item/organ/external/bodypart as anything in bodyparts)
			if(bodypart.unmutate())
				break

/mob/living/carbon/human/adjustOxyLoss(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
)
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		var/old_oxyloss = getOxyLoss()
		oxyloss = 0
		if(old_oxyloss != 0)
			updatehealth("adjustOxyLoss")
		return STATUS_UPDATE_NONE
	return ..()

/mob/living/carbon/human/setOxyLoss(amount = 0, updating_health = TRUE)
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		var/old_oxyloss = getOxyLoss()
		oxyloss = 0
		if(old_oxyloss != 0)
			updatehealth("setOxyLoss")
		return STATUS_UPDATE_NONE
	return ..()

/mob/living/carbon/human/getToxLoss()
	// Old callers (detox drugs, vomiting and objectives) read the actual circulating dose.
	return ..() + reagents?.get_reagent_amount(/datum/reagent/toxic_metabolites)

/mob/living/carbon/human/store_tox_loss(amount)
	if(!reagents)
		return ..()
	var/present = reagents.get_reagent_amount(/datum/reagent/toxic_metabolites)
	if(!uses_field_trauma())
		..(amount)
		if(present)
			reagents.del_reagent(/datum/reagent/toxic_metabolites)
		return
	toxloss = 0
	if(amount > present)
		reagents.add_reagent(/datum/reagent/toxic_metabolites, amount - present, reagtemp = bodytemperature, no_react = TRUE, endogenous = TRUE)
	else if(amount < present)
		reagents.remove_reagent(/datum/reagent/toxic_metabolites, present - amount, safety = TRUE)

/mob/living/carbon/human/adjustToxLoss(
	amount = 0,
	updating_health = TRUE,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
)
	. = ..()
	if(. == STATUS_UPDATE_NONE)
		return .

	if(TOX_VOMIT_THRESHOLD_REACHED(src, TOX_VOMIT_REQUIRED_TOXLOSS))
		apply_status_effect(STATUS_EFFECT_VOMIT)

	if(!mind)
		return .

	for(var/datum/objective/pain_hunter/objective in GLOB.all_objectives)
		if(mind == objective.target)
			objective.take_damage(amount, TOX)

	return .

/mob/living/carbon/human/setToxLoss(amount, updating_health = TRUE)
	. = ..()
	if(. == STATUS_UPDATE_NONE)
		return .

	if(TOX_VOMIT_THRESHOLD_REACHED(src, TOX_VOMIT_REQUIRED_TOXLOSS))
		apply_status_effect(STATUS_EFFECT_VOMIT)

	return .

////////////////////////////////////////////

// returns a list of damaged organs that meet the given criteria
// brute and burn are boolean values for checking that type of damage
// flags determine what kind of organs to include, by default is set to AFFECT_ALL_EXTERNAL_PARTS
// see more in code/__DEFINES/flags.dm line 179-189
/mob/living/carbon/human/proc/get_damaged_organs(brute, burn, flags = AFFECT_ALL_EXTERNAL_PARTS)

	var/list/obj/item/organ/organs = list()
	var/list/obj/item/organ/parts = list()
	if(AFFECT_EXTERNAL_ORGANS & flags)
		organs += bodyparts
	if(AFFECT_INTERNAL_ORGANS & flags)
		organs += internal_organs
	for(var/obj/item/organ/organ as anything in organs)
		var/damaged = organ.is_damaged(brute, burn)
		if(damaged)
			if(!(flags & AFFECT_ROBOTIC_ORGAN) && organ.is_robotic())
				continue
			if(!(flags & AFFECT_ORGANIC_ORGAN) && !organ.is_robotic())
				continue
			parts += organ
	return parts


//Returns a list of damageable organs
/mob/living/carbon/human/proc/get_damageable_organs(affect_robotic = TRUE)
	var/list/obj/item/organ/external/parts = list()
	var/machine = uses_machine_trauma()
	var/local_injuries = uses_field_trauma() || uses_crystal_trauma()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(!affect_robotic && bodypart.is_robotic())
			continue
		if(machine || (local_injuries && !bodypart.is_robotic()) || bodypart.brute_dam + bodypart.burn_dam < bodypart.max_damage)
			parts += bodypart
	return parts

/mob/living/carbon/human/heal_organ_damage(
	brute = 0,
	burn = 0,
	updating_health = TRUE,
	internal = FALSE,
	affect_robotic = FALSE,
)
	. = STATUS_UPDATE_NONE
	if(uses_field_trauma() && !affect_robotic && !internal)
		treat_field_tissue(brute, burn, single_part = TRUE)
		return .
	var/obj/item/organ/external/picked = safepick(get_damaged_organs(brute, burn, flags = affect_robotic ? AFFECT_ALL_EXTERNAL_PARTS : AFFECT_ORGANIC_EXTERNAL_PARTS))
	if(!picked)
		return .
	var/brute_was = picked.brute_dam
	var/burn_was = picked.burn_dam
	if(picked.heal_damage(brute, burn, internal, affect_robotic, updating_health = FALSE))
		UpdateDamageIcon()
	if(picked.brute_dam != brute_was || picked.burn_dam != burn_was)
		. |= STATUS_UPDATE_HEALTH
		if(updating_health)
			updatehealth("heal organ damage")

/mob/living/carbon/human/take_organ_damage(
	brute = 0,
	burn = 0,
	blocked = 0,
	forced = FALSE,
	updating_health = TRUE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = TRUE,
)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()
	. = STATUS_UPDATE_NONE
	var/obj/item/organ/external/picked = safepick(get_damageable_organs(affect_robotic))
	if(!picked)
		return .
	var/brute_was = picked.brute_dam
	var/burn_was = picked.burn_dam
	if(picked.external_receive_damage(brute, burn, blocked, sharp, used_weapon, forced = forced, updating_health = FALSE, silent = silent))
		UpdateDamageIcon()
	if(QDELETED(picked) || picked.loc != src || picked.brute_dam != brute_was || picked.burn_dam != burn_was)
		. |= STATUS_UPDATE_HEALTH
		if(updating_health)
			updatehealth("take organ damage")

/mob/living/carbon/human/heal_overall_damage(
	brute = 0,
	burn = 0,
	updating_health = TRUE,
	internal = FALSE,
	affect_robotic = FALSE,
)
	. = STATUS_UPDATE_NONE

	// treat negative args as positive
	brute = abs(brute)
	burn = abs(burn)
	if(uses_field_trauma() && !affect_robotic && !internal)
		treat_field_tissue(brute, burn)
		return .

	var/list/obj/item/organ/external/parts = get_damaged_organs(brute, burn, flags = affect_robotic ? AFFECT_ALL_EXTERNAL_PARTS : AFFECT_ORGANIC_EXTERNAL_PARTS)

	var/should_update_health = FALSE
	var/update_damage_icon = NONE
	while(length(parts) && (brute > 0 || burn > 0))
		var/obj/item/organ/external/picked = pick(parts)
		var/brute_per_part = round(brute/length(parts), DAMAGE_PRECISION)
		var/burn_per_part = round(burn/length(parts), DAMAGE_PRECISION)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam

		update_damage_icon |= picked.heal_damage(brute_per_part, burn_per_part, internal, affect_robotic, updating_health = FALSE)

		if(picked.brute_dam != brute_was || picked.burn_dam != burn_was)
			should_update_health = TRUE

		brute = max(brute - brute_per_part, 0)
		burn = max(burn - burn_per_part, 0)

		parts -= picked

	if(should_update_health)
		. |= STATUS_UPDATE_HEALTH
		if(updating_health)
			updatehealth("heal overall damage")

	if(update_damage_icon)
		UpdateDamageIcon()

/mob/living/carbon/human/take_overall_damage(
	brute = 0,
	burn = 0,
	blocked = 0,
	forced = FALSE,
	updating_health = TRUE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = TRUE,
)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()	//godmode

	. = STATUS_UPDATE_NONE

	var/list/obj/item/organ/external/parts = get_damageable_organs(affect_robotic)
	if(!length(parts))
		return .

	// treat negative args as positive
	brute = abs(brute)
	burn = abs(burn)

	var/should_update_health = FALSE
	var/update_damage_icon = NONE
	var/defer_pain = uses_field_trauma()
	while(length(parts) && (brute > 0 || burn > 0))
		var/obj/item/organ/external/picked = pick(parts)
		var/brute_per_part = round(brute/length(parts), DAMAGE_PRECISION)
		var/burn_per_part = round(burn/length(parts), DAMAGE_PRECISION)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam

		update_damage_icon |= picked.external_receive_damage(brute_per_part, burn_per_part, blocked, sharp, used_weapon, forced = forced, updating_health = FALSE, silent = silent, defer_pain = defer_pain)

		if(QDELETED(picked) || picked.loc != src || picked.brute_dam != brute_was || picked.burn_dam != burn_was)
			should_update_health = TRUE

		brute = max(brute - brute_per_part, 0)
		burn = max(burn - burn_per_part, 0)

		parts -= picked

	if(should_update_health)
		. |= STATUS_UPDATE_HEALTH
		if(defer_pain)
			react_to_field_injury()
		if(updating_health)
			updatehealth("take overall damage")

	if(update_damage_icon)
		UpdateDamageIcon()

////////////////////////////////////////////

/*
This function restores all organs.
*/
/mob/living/carbon/human/restore_all_organs()
	for(var/obj/item/organ/external/current_organ as anything in bodyparts)
		current_organ.rejuvenate()

/mob/living/carbon/human/get_organ(zone)
	if(!zone)
		zone = BODY_ZONE_CHEST
	if(zone in list(BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH))
		zone = BODY_ZONE_HEAD
	return bodyparts_by_name[zone]

/mob/living/carbon/human/proc/get_affecting_limb_bodypart(obj/item/organ/external/affecting)
	switch(affecting.limb_zone)
		if(BODY_ZONE_L_ARM)
			return get_organ(BODY_ZONE_PRECISE_L_HAND)
		if(BODY_ZONE_R_ARM)
			return get_organ(BODY_ZONE_PRECISE_R_HAND)
		if(BODY_ZONE_PRECISE_L_HAND)
			return get_organ(BODY_ZONE_L_ARM)
		if(BODY_ZONE_PRECISE_R_HAND)
			return get_organ(BODY_ZONE_R_ARM)
		if(BODY_ZONE_L_LEG)
			return get_organ(BODY_ZONE_PRECISE_L_FOOT)
		if(BODY_ZONE_R_LEG)
			return get_organ(BODY_ZONE_PRECISE_R_FOOT)
		if(BODY_ZONE_PRECISE_L_FOOT)
			return get_organ(BODY_ZONE_L_LEG)
		if(BODY_ZONE_PRECISE_R_FOOT)
			return get_organ(BODY_ZONE_R_LEG)

	return null

/mob/living/carbon/human/apply_damage(
	damage = 0,
	damagetype = BRUTE,
	def_zone = null,
	blocked = 0,
	sharp = FALSE,
	used_weapon = null,
	spread_damage = FALSE,
	forced = FALSE,
	silent = FALSE,
	updating_health = TRUE,
	update_damage_icon = TRUE,
)
	// Spread damage should always have def zone be null
	if(spread_damage)
		def_zone = null

	// Otherwise if def zone is null, we'll get a random bodypart / zone to hit.
	// ALso we'll automatically covnert string def zones into bodyparts to pass into parent call.
	else if(!isexternalorgan(def_zone))
		var/random_zone = def_zone || ran_zone(def_zone)
		def_zone = get_organ(random_zone) || get_organ(BODY_ZONE_CHEST)
		if(!def_zone)
			CRASH("Human somehow has no chest bodypart.")

	. = ..()

	// Taking brute or burn to bodyparts gives a damage flash
	if(. && def_zone && (damagetype == BRUTE || damagetype == BURN))
		damageoverlaytemp = 20

/mob/living/carbon/human/apply_damages(
	brute = 0,
	burn = 0,
	tox = 0,
	oxy = 0,
	clone = 0,
	stamina = 0,
	brain = 0,
	def_zone = null,
	blocked = 0,
	sharp = FALSE,
	used_weapon = null,
	spread_damage = FALSE,
	forced = FALSE,
	silent = FALSE,
	updating_health = TRUE,
)
	if(spread_damage)
		def_zone = null

	else if(!isexternalorgan(def_zone))
		var/random_zone = def_zone || ran_zone(def_zone)
		def_zone = get_organ(random_zone) || get_organ(BODY_ZONE_CHEST)
		if(!def_zone)
			CRASH("Human somehow has no chest bodypart.")

	return ..()

/mob/living/carbon/human/get_blocking_resistance(
	damage = 0,
	damagetype = BRUTE,
	def_zone = null,
	sharp = FALSE,
	used_weapon = null,
)
	. = ..()
	if(!physiology)
		return
	// Add relevant DR modifiers into blocked value
	. += physiology.damage_resistance
	. += dna.species.damage_resistance

/mob/living/carbon/human/get_incoming_damage_modifier(
	damage = 0,
	damagetype = BRUTE,
	def_zone = null,
	sharp = FALSE,
	used_weapon = null,
)
	. = ..()
	if(!physiology)
		return
	switch(damagetype)
		if(BRUTE)
			. = . * dna.species.brute_mod * physiology.brute_mod
		if(BURN)
			. = . * dna.species.burn_mod * physiology.burn_mod
		if(TOX)
			. = . * dna.species.tox_mod * physiology.tox_mod
		if(OXY)
			. = . * dna.species.oxy_mod * physiology.oxy_mod
		if(CLONE)
			. = . * dna.species.clone_mod * physiology.clone_mod
		if(STAMINA)
			. = . * dna.species.stamina_mod * physiology.stamina_mod
		if(BRAIN)
			. = . * dna.species.brain_mod * physiology.brain_mod

