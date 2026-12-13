/mob/living/carbon/update_stat(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()
	if(stat != DEAD)
		if(health <= HEALTH_THRESHOLD_DEAD && check_death_method())
			death()
			return
		if(should_lose_consciousness())
			set_stat(UNCONSCIOUS)
		else
			set_stat(CONSCIOUS)
	return ..()

/mob/living/carbon/proc/should_lose_consciousness()
	return HAS_TRAIT(src, TRAIT_KNOCKEDOUT) || (check_death_method() && (getOxyLoss() > 50 || (health <= HEALTH_THRESHOLD_CRIT && !dna?.species.ignore_critical_condition)))

/mob/living/carbon/human/should_lose_consciousness()
	if(uses_machine_trauma())
		return HAS_TRAIT(src, TRAIT_KNOCKEDOUT) || !!ipc_shutdown_reason()
	if(uses_crystal_trauma())
		return ..() || getBrainLoss() >= 80
	if(uses_field_trauma())
		var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
		return HAS_TRAIT(src, TRAIT_KNOCKEDOUT) || perfusion_unconscious || pain_blackout > 0 || brain?.concussion_blackout > 0 || getBrainLoss() >= 100
	return ..()

/mob/living/carbon/update_stamina()
	var/stam = getStaminaLoss()
	if(stam > DAMAGE_PRECISION && (max_stamina - stam) <= HEALTH_THRESHOLD_CRIT)
		if(!stat)
			enter_stamcrit()
	else if(IsStamcrited())
		remove_traits(list(TRAIT_INCAPACITATED, TRAIT_IMMOBILIZED, TRAIT_FLOORED, TRAIT_HANDS_BLOCKED), STAMINA_TRAIT)
	else
		return
	update_stamina_hud()
