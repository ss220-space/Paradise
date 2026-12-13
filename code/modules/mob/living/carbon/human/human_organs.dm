/mob/living/carbon/human/proc/update_eyes(update_body = TRUE)
	var/obj/item/organ/internal/eyes/eyes = get_int_organ(/obj/item/organ/internal/eyes)
	if(eyes)
		eyes.update_colour()
		if(update_body)
			update_body()

// Takes care of organ related updates, such as broken and missing limbs
/mob/living/carbon/human/handle_organs(seconds = 2)
	..(seconds)
	//processing internal organs is pretty cheap, do that first.
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		organ.process()

	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		bodypart.process()
		if(stat != DEAD && !HAS_TRAIT(src, TRAIT_STASIS) && (bodypart.tourniquet || bodypart.limb_ischemia))
			bodypart.advance_limb_ischemia(seconds)

		if(body_position != LYING_DOWN && world.time - l_move_time < 15)	//Moving around with fractured ribs won't do you any good
			if(bodypart.is_traumatized() && prob(15))
				custom_pain("Вы чувствуете как в вашей [bodypart.declent_ru(PREPOSITIONAL)] двигаются сломанные кости!")

	handle_grasp()

/mob/living/carbon/human/proc/handle_grasp()

	if(!l_hand && !r_hand)
		return

	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(!bodypart.can_grasp || bodypart.is_splinted())
			continue

		if(bodypart.is_traumatized() || !bodypart.properly_attached)
			var/drop_chance = bodypart.fracture.drop_chance
			if(!drop_chance || !prob(drop_chance))
				continue

			if(bodypart.limb_zone == BODY_ZONE_L_ARM || bodypart.limb_zone == BODY_ZONE_PRECISE_L_HAND)
				if(!l_hand)
					continue
				if(!drop_item_ground(l_hand))
					continue
			else
				if(!r_hand)
					continue
				if(!drop_item_ground(r_hand))
					continue

			var/emote_scream = pick("крич[PLUR_IT_AT(src)] от боли и ", "изда[PLUR_YOT_YUT(src)] резкий крик и ", "вскрикива[PLUR_ET_YUT(src)] и ")
			if(!bodypart.properly_attached && has_pain())
				visible_message(
					span_warning("[src] [emote_scream]броса[PLUR_ET_YUT(src)] предмет, который держал[GEND_A_O_I(src)] в [bodypart.declent_ru_base(PREPOSITIONAL)]!"),
					span_userdanger("Вы чувствуете острую боль, пронизывающую [bodypart.name], которая лишь немного прикреплена к [bodypart.amputation_point], вам нужно прикрепить [bodypart.declent_ru_base(GENITIVE)] хирургическим путем, прежде чем вы сможете что-либо держать!")
				)
				continue

			custom_emote(EMOTE_VISIBLE, "[(has_pain()) ? emote_scream :  "" ]броса[PLUR_ET_YUT(src)] предмет, который держал[GEND_A_O_I(src)] в [bodypart.declent_ru_base(PREPOSITIONAL)]!")

		else if(bodypart.is_malfunctioning())

			if(bodypart.limb_zone == BODY_ZONE_L_ARM || bodypart.limb_zone == BODY_ZONE_PRECISE_L_HAND)
				if(!l_hand)
					continue
				if(!drop_item_ground(l_hand))
					continue
			else
				if(!r_hand)
					continue
				if(!drop_item_ground(r_hand))
					continue

			custom_emote(EMOTE_VISIBLE, "броса[PLUR_ET_YUT(src)] предмет, который держал[GEND_A_O_I(src)], [GEND_HIS_HER(src)] [bodypart.declent_ru_base(NOMINATIVE)] выход[PLUR_IT_YAT(bodypart)] из строя!")

			do_sparks(5, FALSE, src)

/mob/living/carbon/human/handle_germs()
	..()
	if(gloves && germ_level > gloves.germ_level && prob(10))
		gloves.germ_level += 1

/mob/living/carbon/human/proc/update_fat_slowdown()
	if(HAS_TRAIT(src, TRAIT_FAT))
		add_movespeed_modifier(/datum/movespeed_modifier/obesity)
		add_movespeed_modifier(/datum/movespeed_modifier/obesity_flying)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/obesity)
		remove_movespeed_modifier(/datum/movespeed_modifier/obesity_flying)

/**
 * Handles chem traces
 */
/mob/living/carbon/human/proc/handle_trace_chems()
	//New are added for reagents to random organs.
	for(var/datum/reagent/reagent in reagents.reagent_list)
		var/obj/item/organ/external/bodypart = safepick(bodyparts)
		if(bodypart)
			LAZYSET(bodypart.trace_chemicals, reagent.name, 100)

/**
 * Sync internal and exteranl organs with DNA unique enzymes.
 *
 * Arguments:
 * * assimilate - If `TRUE`, organs that have a different UE will still have their DNA overriden by that of the host. Otherwise, this restricts itself to organs that share the UE of the host.
 * * old_ue - Set this to a UE string, and this proc will overwrite the dna of organs that have that UE, instead of the host's present UE.
 */
/mob/living/carbon/human/proc/sync_organ_dna(assimilate = TRUE, old_ue = null)
	var/ue_to_compare = (old_ue) ? old_ue : dna.unique_enzymes
	var/list/all_bits = internal_organs|bodyparts
	for(var/obj/item/organ/organ as anything in all_bits)
		if(assimilate || organ.dna?.unique_enzymes == ue_to_compare)
			organ.update_DNA(dna)

/mob/living/carbon/human/has_organic_damage()
	if(uses_field_trauma())
		if(stat == DEAD || undergoing_cardiac_arrest() || getCloneLoss() || getToxLoss() || medical_hypoxia(10) || field_perfusion_pressure() < 0.75)
			return TRUE
		for(var/obj/item/organ/external/part as anything in bodyparts)
			if(part.is_robotic())
				continue
			if(length(part.field_wounds) || part.has_fracture() || part.has_internal_bleeding() || part.bleeding_amount || part.open || part.is_dead())
				return TRUE
		var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
		if(istype(chest) && (chest.pleural_air >= 0.10 || chest.pleural_blood >= BLOOD_VOLUME_NORMAL * 0.025 || chest.pleural_leak))
			return TRUE
		var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
		if(brain && (brain.intracranial_blood || brain.cerebral_swelling || brain.cerebral_contusion || brain.concussion_remaining))
			return TRUE
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			if(!organ.is_robotic() && (organ.damage || organ.is_dead()))
				return TRUE
		return FALSE
	var/total_dmg = 0
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(bodypart.is_robotic())
			total_dmg += bodypart.brute_dam
			total_dmg += bodypart.burn_dam
	return (health < (maxHealth - total_dmg))

/mob/living/carbon/human/proc/count_infected_organs()
	. = 0
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		for(var/obj/item/organ/internal/organ as anything in bodypart.internal_organs)
			if(organ.germ_level >= INFECTION_LEVEL_ONE)
				.++
		if(bodypart.germ_level >= INFECTION_LEVEL_ONE)
			.++

/**
 * Returns a list with all fractured bodyparts.
 */
/mob/living/carbon/human/proc/check_fractures()
	var/list/fractured_bodyparts = list()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(bodypart.has_fracture())
			fractured_bodyparts += bodypart
	return fractured_bodyparts

/**
 * Returns a list with all bodyparts affected by internal bleeding.
 */
/mob/living/carbon/human/proc/check_internal_bleedings()
	var/list/bleeding_bodyparts = list()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(bodypart.has_internal_bleeding())
			bleeding_bodyparts += bodypart
	return bleeding_bodyparts

/mob/living/carbon/human/proc/check_arterial_bleedings()
	var/list/bleeding_bodyparts = list()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(bodypart.has_arterial_bleeding())
			bleeding_bodyparts += bodypart

	return bleeding_bodyparts

/mob/living/carbon/human/proc/update_splints()
	for(var/obj/item/organ/external/bodypart as anything in splinted_limbs)
		if(step_count >= bodypart.splinted_count + SPLINT_LIFE)
			bodypart.remove_splint(splint_break = TRUE)	// oh no, we actually need surgery now!

/mob/living/carbon/human/embed_item_inside(obj/item/thing, embedded_zone, silent = FALSE)
	if(isliving(thing.loc))
		var/mob/living/holder = thing.loc
		holder.drop_item_ground(thing)

	var/obj/item/organ/external/bodypart
	if(embedded_zone)
		bodypart = get_organ(embedded_zone)
		if(!bodypart)
			bodypart = get_organ(BODY_ZONE_CHEST)
	else
		bodypart = safepick(bodyparts)

	if(!bodypart)
		return FALSE

	if(!thing.can_actually_embed)
		return FALSE

	bodypart.add_embedded_object(thing)
	thing.add_mob_blood(src)	// it embedded itself in you, of course it's bloody!
	apply_damage(thing.w_class * thing.embedded_impact_pain_multiplier, def_zone = bodypart, silent = silent)
	if(!silent)
		visible_message(
			span_danger("[thing] embeds itself in [src]'s [bodypart.name]!"),
			span_userdanger("[thing] embeds itself in your [bodypart.name]!"),
		)
	return TRUE

/mob/living/carbon/human/proc/remove_embedded_object(obj/item/thing, atom/drop_loc, clear_alert = TRUE)
	var/obj/item/organ/external/bodypart = thing.loc
	if(!istype(bodypart))
		return FALSE
	return bodypart.remove_embedded_object(thing, drop_loc, clear_alert)

/mob/living/carbon/human/proc/remove_all_embedded_objects(atom/drop_loc)
	var/counter = 0
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		counter += bodypart.remove_all_embedded_objects(drop_loc, clear_alert = FALSE)
	clear_alert(ALERT_EMBEDDED)
	return counter

/mob/living/carbon/human/proc/has_embedded_objects()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(LAZYLEN(bodypart.embedded_objects))
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/check_limbs_with_embedded_objects()
	var/list/bodyparts_with_embedded = list()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(LAZYLEN(bodypart.embedded_objects))
			bodyparts_with_embedded += bodypart
	return bodyparts_with_embedded

/mob/living/carbon/human/proc/check_embedded_objects()
	var/list/embedded_items = list()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		for(var/obj/item/thing as anything in bodypart.embedded_objects)
			embedded_items += thing
	return embedded_items

