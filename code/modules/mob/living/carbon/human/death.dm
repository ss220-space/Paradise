/mob/living/carbon/human/gib()
	if(!death(TRUE) && stat != DEAD)
		return FALSE
	var/atom/movable/overlay/animation = null
	ADD_TRAIT(src, TRAIT_NO_TRANSFORM, PERMANENT_TRANSFORMATION_TRAIT)
	icon = null
	invisibility = INVISIBILITY_ABSTRACT
	if(!ismachineperson(src))
		animation = new(loc)
		animation.icon_state = "blank"
		animation.icon = 'icons/mob/mob.dmi'
		animation.master = src

		playsound(src.loc, 'sound/goonstation/effects/gib.ogg', 50, TRUE)
	else
		playsound(src.loc, 'sound/goonstation/effects/robogib.ogg', 50, TRUE)

	var/drop_loc = drop_location()
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		var/atom/movable/thing = organ.remove(src)
		if(!QDELETED(thing))
			thing.forceMove(drop_loc)
			if(isturf(thing.loc))
				thing.throw_at(get_edge_target_turf(src, pick(GLOB.alldirs)), rand(1,3), 5)

	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		if(ischest(bodypart))
			continue
		// Only make the limb drop if it's not too damaged
		if(prob(100 - bodypart.get_damage()))
			// Override the current limb status and don't cause an explosion
			bodypart.droplimb()

	for(var/mob/M in src)
		LAZYREMOVE(stomach_contents, M)
		M.forceMove(drop_loc)
		visible_message(span_danger("[M] bursts out of [src]!"))

	if(!ismachineperson(src))
		flick("gibbed-h", animation)
		hgibs(loc, dna)
	else
		new /obj/effect/decal/cleanable/blood/gibs/robot(loc)
		do_sparks(3, TRUE, src)
	QDEL_IN(animation, 15)
	QDEL_IN(src, 0)
	return TRUE

/mob/living/carbon/human/dust_animation()
	var/atom/movable/overlay/animation = null

	animation = new(loc)
	animation.icon_state = "blank"
	animation.icon = 'icons/mob/mob.dmi'
	animation.master = src

	flick("dust-h", animation)
	new dna.species.remains_type(get_turf(src))
	QDEL_IN(animation, 15)
	return TRUE

/mob/living/carbon/human/melt()
	if(!death(TRUE) && stat != DEAD)
		return FALSE
	var/atom/movable/overlay/animation = null
	ADD_TRAIT(src, TRAIT_NO_TRANSFORM, PERMANENT_TRANSFORMATION_TRAIT)
	icon = null
	invisibility = INVISIBILITY_ABSTRACT

	animation = new(loc)
	animation.icon_state = "blank"
	animation.icon = 'icons/mob/mob.dmi'
	animation.master = src

	flick("liquify", animation)
	QDEL_IN(src, 0)
	QDEL_IN(animation, 15)
	//new /obj/effect/decal/remains/human(loc)
	return TRUE

/mob/living/carbon/human/should_deathgasp()
	return ..() && !(uses_field_trauma() && field_arrest_visible)

/mob/living/carbon/human/death(gibbed)

	// Only execute the below if we successfully died
	. = ..(gibbed)
	if(!.)
		return FALSE

	for(var/obj/item/organ/external/part as anything in bleeding_bodyparts)
		part.clear_assisted_pressure()
	clear_field_symptoms()
	set_heartattack(uses_field_trauma())
	SSmobs.cubemonkeys -= src
	if(dna.species)
		//Handle species-specific deaths.
		dna.species.handle_death(gibbed, src)

	if(SSticker?.mode)
		SSblackbox.ReportDeath(src)

/mob/living/carbon/human/can_be_revived()
	if(uses_field_trauma())
		return !field_brain_dead()
	if(uses_machine_trauma() && ipc_shutdown_reason())
		return FALSE
	return ..()

/mob/living/carbon/human/update_revive(updating = TRUE, force = FALSE, defib_revive = FALSE, restart_heart = TRUE)
	. = ..(updating, force, defib_revive)
	if(. && uses_field_trauma())
		if(restart_heart)
			set_heartattack(FALSE)
		sync_field_arrest()
		med_hud_set_health()
		med_hud_set_status()
	if(. && healthdoll)
		update_health_hud()
		update_stamina_hud()
	// Update healthdoll
	if(dna.species)
		dna.species.update_sight(src)

/mob/living/carbon/human/proc/makeSkeleton(update_appearance = TRUE)
	if(isskeleton(src) || HAS_TRAIT_FROM(src, TRAIT_SKELETON, GENERIC_TRAIT))
		return FALSE

	. = TRUE
	var/obj/item/organ/external/head/head_organ = get_organ(BODY_ZONE_HEAD)
	if(head_organ)
		head_organ.disfigure()
		if(head_organ.f_style)
			head_organ.f_style = initial(head_organ.f_style)
		if(head_organ.h_style)
			head_organ.h_style = initial(head_organ.h_style)
		if(head_organ.ha_style)
			head_organ.ha_style = initial(head_organ.ha_style)
		if(head_organ.alt_head)
			head_organ.alt_head = initial(head_organ.alt_head)
			head_organ.handle_alt_icon()
	m_styles = DEFAULT_MARKING_STYLES

	ADD_TRAIT(src, TRAIT_SKELETON, GENERIC_TRAIT)
	ADD_TRAIT(src, TRAIT_NO_CLONE, TRAIT_SKELETON)
	if(update_appearance)
		UpdateAppearance()

/mob/living/carbon/human/proc/remove_skeleton(update_appearance = TRUE)
	if(isskeleton(src) || !HAS_TRAIT_FROM(src, TRAIT_SKELETON, GENERIC_TRAIT))
		return FALSE
	. = TRUE
	REMOVE_TRAIT(src, TRAIT_SKELETON, GENERIC_TRAIT)
	REMOVE_TRAIT(src, TRAIT_NO_CLONE, TRAIT_SKELETON)
	var/obj/item/organ/external/head/head_organ = get_organ(BODY_ZONE_HEAD)
	head_organ?.undisfigure()
	if(update_appearance)
		UpdateAppearance()

/mob/living/carbon/human/proc/ChangeToHusk(update_appearance = TRUE)
	// If the target has no DNA to begin with, its DNA can't be damaged beyond repair.
	if(HAS_TRAIT(src, TRAIT_NO_DNA))
		return FALSE
	if(HAS_TRAIT_FROM(src, TRAIT_HUSK, GENERIC_TRAIT))
		return FALSE

	. = TRUE
	var/obj/item/organ/external/head/head_organ = get_organ(BODY_ZONE_HEAD)
	if(head_organ)
		head_organ.disfigure()	//makes them unknown without fucking up other stuff like admintools
		if(head_organ.f_style)
			head_organ.f_style = "Shaved"		//we only change the icon_state of the hair datum, so it doesn't mess up their UI/UE
		if(head_organ.h_style)
			head_organ.h_style = "Bald"

	ADD_TRAIT(src, TRAIT_HUSK, GENERIC_TRAIT)
	if(update_appearance)
		UpdateAppearance()

/mob/living/carbon/human/proc/Drain()
	if(ChangeToHusk())
		ADD_TRAIT(src, TRAIT_NO_CLONE, TRAIT_HUSK)

/mob/living/carbon/human/proc/cure_husk(update_appearance = TRUE)
	if(!HAS_TRAIT_FROM(src, TRAIT_HUSK, GENERIC_TRAIT))
		return FALSE
	. = TRUE
	REMOVE_TRAIT(src, TRAIT_HUSK, GENERIC_TRAIT)
	var/obj/item/organ/external/head/head_organ = get_organ(BODY_ZONE_HEAD)
	head_organ?.undisfigure()
	REMOVE_TRAIT(src, TRAIT_NO_CLONE, TRAIT_HUSK)
	if(update_appearance)
		UpdateAppearance() // reset hair from DNA

/mob/living/carbon/human/proc/revive_no_clone_removal()
	for(var/trait_source in GET_TRAIT_SOURCES(src, TRAIT_NO_CLONE))
		REMOVE_TRAIT(src, TRAIT_NO_CLONE, trait_source)

/mob/living/carbon/human/proc/make_nugget(mob/living)
	for(var/obj/item/organ/external/limb as anything in bodyparts)
		if(limb.limb_body_flag == LEG_RIGHT || limb.limb_body_flag == LEG_LEFT || limb.limb_body_flag == ARM_RIGHT || limb.limb_body_flag == ARM_LEFT)
			limb.droplimb()
	emote("scream")
	playsound(src, 'sound/misc/desceration-03.ogg', 70)

