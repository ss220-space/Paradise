/datum/component/ash_walker_respawn
	dupe_mode = COMPONENT_DUPE_UNIQUE

/datum/component/ash_walker_respawn/Initialize()
	. = ..()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(parent, COMSIG_LIVING_PRE_BRAIN_TRANSFER, PROC_REF(on_brain_transfer))
	RegisterSignal(parent, COMSIG_MOB_TRY_SPEECH, PROC_REF(on_try_speech))
	RegisterSignal(parent, COMSIG_MOB_PREEMOTE, PROC_REF(on_preemote))

/datum/component/ash_walker_respawn/proc/on_death(mob/living/carbon/human/ash_walker, gibbed)
	SIGNAL_HANDLER

	try_respawn(ash_walker)

/datum/component/ash_walker_respawn/proc/on_brain_transfer(mob/living/carbon/human/ash_walker)
	SIGNAL_HANDLER

	if(HAS_TRAIT(ash_walker, TRAIT_CANNOT_GHOST))
		return COMPONENT_CANCEL_BRAIN_TRANSFER
	if(try_respawn(ash_walker))
		return COMPONENT_CANCEL_BRAIN_TRANSFER
	SSblackbox.ReportDeath(ash_walker)

/datum/component/ash_walker_respawn/proc/try_respawn(mob/living/carbon/human/ash_walker)
	if(QDELETED(ash_walker) || !ash_walker.mind || !ash_walker.key || HAS_TRAIT(ash_walker, TRAIT_CANNOT_GHOST))
		return FALSE
	var/obj/effect/mob_spawn/human/ash_walker/egg = find_free_ash_walker_egg(ash_walker)
	if(!egg)
		return FALSE
	if(istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman) && has_other_living_shaman(ash_walker))
		return FALSE
	SSblackbox.ReportDeath(ash_walker)
	return egg.incubate(ash_walker)

/datum/component/ash_walker_respawn/proc/on_try_speech(mob/living/carbon/human/ash_walker, message)
	SIGNAL_HANDLER

	var/obj/effect/mob_spawn/human/ash_walker/egg = get_incubating_egg(ash_walker)
	if(!egg)
		return
	egg.shake_egg()
	return COMPONENT_CANNOT_SPEAK

/datum/component/ash_walker_respawn/proc/on_preemote(mob/living/carbon/human/ash_walker, key, intentional)
	SIGNAL_HANDLER

	var/obj/effect/mob_spawn/human/ash_walker/egg = get_incubating_egg(ash_walker)
	if(!egg)
		return
	egg.shake_egg()
	return COMPONENT_BLOCK_EMOTE_UNUSABLE

/datum/component/ash_walker_respawn/proc/get_incubating_egg(mob/living/carbon/human/ash_walker)
	var/obj/effect/mob_spawn/human/ash_walker/egg = ash_walker.loc
	if(!istype(egg) || egg.incubating_mob != ash_walker)
		return null
	return egg
