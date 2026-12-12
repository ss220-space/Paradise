/datum/component/ash_walker_respawn
	dupe_mode = COMPONENT_DUPE_UNIQUE

/datum/component/ash_walker_respawn/Initialize()
	. = ..()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(parent, COMSIG_LIVING_PRE_BRAIN_TRANSFER, PROC_REF(on_brain_transfer))

/datum/component/ash_walker_respawn/proc/on_death(mob/living/carbon/human/ash_walker, gibbed)
	SIGNAL_HANDLER

	try_respawn(ash_walker)

/datum/component/ash_walker_respawn/proc/on_brain_transfer(mob/living/carbon/human/ash_walker)
	SIGNAL_HANDLER

	if(HAS_TRAIT(ash_walker, TRAIT_CANNOT_GHOST))
		return COMPONENT_CANCEL_BRAIN_TRANSFER
	if(try_respawn(ash_walker))
		return COMPONENT_CANCEL_BRAIN_TRANSFER

/datum/component/ash_walker_respawn/proc/try_respawn(mob/living/carbon/human/ash_walker)
	if(QDELETED(ash_walker) || !ash_walker.mind || HAS_TRAIT(ash_walker, TRAIT_CANNOT_GHOST))
		return FALSE
	var/obj/effect/mob_spawn/human/ash_walker/egg = find_free_ash_walker_egg(ash_walker)
	if(!egg)
		return FALSE
	return egg.incubate(ash_walker)
