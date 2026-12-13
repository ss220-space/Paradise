/mob/living/carbon/human/update_stat(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return ..()
	if(uses_machine_trauma())
		var/datum/species/machine/chassis = dna.species
		if(chassis.assembling_chassis)
			return
		if(burn_out_ipc_core() && stat != DEAD)
			death()
			return
	..()

	if(stat != DEAD)
		return

	if(!(dna.species && dna.species.can_revive_by_healing))
		return

	var/obj/item/organ/internal/brain/brain = get_int_organ(/obj/item/organ/internal/brain)

	if(!brain || (uses_machine_trauma() && ipc_shutdown_reason()))
		return

	if(mind && !mind.is_revivable())
		return

	if((health >= (HEALTH_THRESHOLD_DEAD + HEALTH_THRESHOLD_CRIT) * 0.5) && getBrainLoss() < 120)
		update_revive()

/mob/living/carbon/human/update_nearsighted_effects()
	var/obj/item/clothing/glasses/our_glasses = glasses
	if(HAS_TRAIT(src, TRAIT_NEARSIGHTED) && (!istype(our_glasses) || !our_glasses.prescription))
		overlay_fullscreen("nearsighted", /atom/movable/screen/fullscreen/impaired, 1)
	else
		clear_fullscreen("nearsighted")

/mob/living/carbon/human/has_vision(information_only = FALSE)
	if(dna?.species)
		return dna.species.has_vision(src, information_only)
	return ..()

/mob/living/carbon/human/check_death_method()
	return dna.species.dies_at_threshold && !uses_field_trauma() && !uses_machine_trauma()
