/// Shows bubbles over a living mob that lies in deep water, as long as it looks alive, breathes and nothing holds it above the water
/datum/component/water_bubbles
	dupe_mode = COMPONENT_DUPE_SOURCES
	/// The bubbles over the mob, null while it makes none
	var/obj/effect/overlay/water_bubbles/bubbles

/datum/component/water_bubbles/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/water_bubbles/Destroy(force)
	hide_bubbles()
	return ..()

/datum/component/water_bubbles/RegisterWithParent()
	RegisterSignals(parent, list(
		COMSIG_MOB_STATCHANGE,
		COMSIG_MOVETYPE_FLAG_ENABLED,
		COMSIG_MOVETYPE_FLAG_DISABLED,
		COMSIG_MOVABLE_POST_THROW,
		COMSIG_MOVABLE_THROW_LANDED,
		SIGNAL_ADDTRAIT(TRAIT_NO_BREATH),
		SIGNAL_REMOVETRAIT(TRAIT_NO_BREATH),
		SIGNAL_ADDTRAIT(TRAIT_FAKEDEATH),
		SIGNAL_REMOVETRAIT(TRAIT_FAKEDEATH),
		SIGNAL_ADDTRAIT(TRAIT_IMMERSED),
		SIGNAL_REMOVETRAIT(TRAIT_IMMERSED),
		SIGNAL_ADDTRAIT(TRAIT_MOB_ELEVATED),
		SIGNAL_REMOVETRAIT(TRAIT_MOB_ELEVATED),
	), PROC_REF(on_change))
	RegisterSignal(parent, COMSIG_LIVING_SET_BUCKLED, PROC_REF(on_set_buckled))
	on_change(parent)

/datum/component/water_bubbles/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_MOB_STATCHANGE,
		COMSIG_MOVETYPE_FLAG_ENABLED,
		COMSIG_MOVETYPE_FLAG_DISABLED,
		COMSIG_MOVABLE_POST_THROW,
		COMSIG_MOVABLE_THROW_LANDED,
		SIGNAL_ADDTRAIT(TRAIT_NO_BREATH),
		SIGNAL_REMOVETRAIT(TRAIT_NO_BREATH),
		SIGNAL_ADDTRAIT(TRAIT_FAKEDEATH),
		SIGNAL_REMOVETRAIT(TRAIT_FAKEDEATH),
		SIGNAL_ADDTRAIT(TRAIT_IMMERSED),
		SIGNAL_REMOVETRAIT(TRAIT_IMMERSED),
		SIGNAL_ADDTRAIT(TRAIT_MOB_ELEVATED),
		SIGNAL_REMOVETRAIT(TRAIT_MOB_ELEVATED),
		COMSIG_LIVING_SET_BUCKLED,
	))

/datum/component/water_bubbles/proc/on_change(mob/living/source)
	SIGNAL_HANDLER
	update_bubbles(source.buckled)

/// The signal comes before the mob's own `buckled` changes
/datum/component/water_bubbles/proc/on_set_buckled(mob/living/source, atom/movable/new_buckled)
	SIGNAL_HANDLER
	update_bubbles(new_buckled)

/// Shows or hides the bubbles for a mob that is buckled to `buckled`
/datum/component/water_bubbles/proc/update_bubbles(atom/movable/buckled)
	var/mob/living/diver = parent
	if(buckled || !isturf(diver.loc) || IS_DEAD_OR_FAKING(diver) || HAS_TRAIT(diver.loc, TRAIT_IMMERSE_STOPPED) || !breathes(diver) || diver.throwing || (diver.movement_type & MOVETYPES_NOT_TOUCHING_GROUND) || HAS_TRAIT(diver, TRAIT_MOB_ELEVATED))
		hide_bubbles()
	else if(!bubbles)
		bubbles = new()
		diver.vis_contents += bubbles

/datum/component/water_bubbles/proc/hide_bubbles()
	if(!bubbles)
		return
	var/mob/living/diver = parent
	diver.vis_contents -= bubbles
	QDEL_NULL(bubbles)

/// Whether a mob breathes air. Animals do if they need oxygen.
/datum/component/water_bubbles/proc/breathes(mob/living/diver)
	if(HAS_TRAIT(diver, TRAIT_NO_BREATH))
		return FALSE
	var/list/needed_air
	if(isbasicmob(diver))
		var/mob/living/basic/animal = diver
		needed_air = animal.unsuitable_atmos_damage ? animal.habitable_atmos : null
	else if(isanimal(diver))
		var/mob/living/simple_animal/animal = diver
		needed_air = animal.unsuitable_atmos_damage ? animal.atmos_requirements : null
	else
		return iscarbon(diver)
	return needed_air?["min_oxy"] > 0

/// Stays upright and clear over a mob that lies, is blurred or half hidden by the water
/obj/effect/overlay/water_bubbles
	name = "bubbles"
	icon = 'icons/effects/water_effects.dmi'
	icon_state = "bubbles"
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = RESET_TRANSFORM|RESET_COLOR|RESET_ALPHA|KEEP_APART
	vis_flags = VIS_INHERIT_DIR|VIS_INHERIT_PLANE
