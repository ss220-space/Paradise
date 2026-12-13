// Used for an MMI or robotic brain being installed into a human.
/obj/item/organ/internal/brain/mmi_holder
	name = "Man-Machine Interface"
	parent_organ_zone = BODY_ZONE_CHEST
	status = ORGAN_ROBOT
	destroy_on_removal = TRUE
	var/obj/item/mmi/stored_mmi
	var/burned_out = FALSE

/obj/item/organ/internal/brain/mmi_holder/is_dead()
	return burned_out || ..()

/obj/item/organ/internal/brain/mmi_holder/heal_internal_damage(amount, robo_repair = FALSE)
	if(!burned_out)
		return ..()

/obj/item/organ/internal/brain/mmi_holder/surgeryize()
	. = ..()
	if(burned_out)
		damage = max_damage

/obj/item/organ/internal/brain/mmi_holder/Destroy()
	QDEL_NULL(stored_mmi)
	return ..()

/obj/item/organ/internal/brain/mmi_holder/insert(mob/living/target, special = ORGAN_MANIPULATION_DEFAULT)
	..()
	// To supersede the over-writing of the MMI's name from `insert`
	update_from_mmi()
	target.thought_bubble_image = "thought_bubble_machine"
	if(ishuman(target) && istype(stored_mmi?.held_brain, /obj/item/organ/internal/brain/cluwne))
		var/mob/living/carbon/human/h_target = target
		h_target.makeCluwne() //No matter where you go, no matter what you do, you cannot escape

/obj/item/organ/internal/brain/mmi_holder/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT)
	if(!special)
		if(stored_mmi)
			. = stored_mmi
			if(owner.mind)
				owner.mind.transfer_to(stored_mmi.brainmob)
			if(burned_out)
				qdel(stored_mmi)
				. = null
			else
				if(owner.uses_machine_trauma())
					stored_mmi.chassis_core_damage = damage
				stored_mmi.forceMove(get_turf(owner))
			stored_mmi = null
	..()

/obj/item/organ/internal/brain/mmi_holder/proc/update_from_mmi()
	if(!stored_mmi)
		return
	name = initial(stored_mmi.name)
	desc = stored_mmi.desc
	icon = stored_mmi.icon
	icon_state = stored_mmi.icon_state
	update_DNA(stored_mmi.brainmob.dna)
