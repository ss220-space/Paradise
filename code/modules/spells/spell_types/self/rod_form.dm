/// The base distance a wizard rod will go without upgrades.
#define BASE_WIZ_ROD_RANGE 15
/datum/action/cooldown/spell/rod_form
	name = "Форма прута"
	english_name = "Rod Form"
	desc = "Примите форму неостановимого стержня, сметающего всё на своём пути."
	cooldown_time = 1 MINUTES
	cooldown_reduction_per_rank = 8 SECONDS
	invocation = "CLANG!"
	invocation_type = INVOCATION_SHOUT
	button_icon_state = "immrod"
	sound = 'sound/effects/whoosh.ogg'
	/// The max distance the rod goes on cast
	var/rod_max_distance = BASE_WIZ_ROD_RANGE
	/// Rod speed
	var/rod_delay = 2

/datum/action/cooldown/spell/rod_form/cast(atom/cast_on)
	. = ..()
	var/turf/start = get_turf(cast_on)
	if(is_admin_level(start))
		return

	var/flight_dist = rod_max_distance + spell_level * 3
	var/turf/distant_turf = get_ranged_target_turf(start, cast_on.dir, flight_dist)
	new /obj/effect/immovablerod/wizard(start, distant_turf, null, rod_delay, FALSE, cast_on, flight_dist)

/**
 * Wizard Version of the Immovable Rod
 */
/obj/effect/immovablerod/wizard
	notify = FALSE
	/// The wizard who's piloting our rod.
	var/mob/living/wizard
	/// The distance the rod will go.
	var/max_distance = BASE_WIZ_ROD_RANGE
	/// The turf the rod started from, to calcuate distance.
	var/turf/start_turf

/obj/effect/immovablerod/wizard/Initialize(mapload, atom/target_atom, atom/specific_target, move_delay = 1, force_looping = FALSE, mob/living/wizard, max_distance = BASE_WIZ_ROD_RANGE)
	. = ..()
	if(wizard)
		set_wizard(wizard)
	src.start_turf = get_turf(src)
	src.max_distance = max_distance

/obj/effect/immovablerod/wizard/Destroy(force)
	start_turf = null
	if(wizard)
		eject_wizard()
	return ..()

/obj/effect/immovablerod/wizard/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	if(get_dist(start_turf, get_turf(src)) >= max_distance)
		qdel(src)
		return
	return ..()

/// Should never happen, but better safe than sorry
/obj/effect/immovablerod/wizard/penetrate(mob/living/smeared_mob)
	if(smeared_mob.can_block_magic())
		smeared_mob.visible_message(
			span_danger("[src] hits [smeared_mob], but it bounces back, then vanishes!"),
			span_userdanger("[src] hits you... but it bounces back, then vanishes!"),
			span_danger("You hear a weak, sad, CLANG.")
			)
		stop_travel()
		return

	if(smeared_mob == wizard)
		return
	return ..()

/**
 * Called when the wizard rod reaches its maximum distance
 * or is otherwise stopped by something.
 * Dumps out the wizard, and deletes.
 */
/obj/effect/immovablerod/wizard/proc/stop_travel()
	eject_wizard()
	qdel(src)

/**
 * Set wizard as our_wizard, placing them in the rod
 * and preparing them for travel.
 */
/obj/effect/immovablerod/wizard/proc/set_wizard(mob/living/wizard)
	setDir(wizard.dir)
	src.wizard = wizard
	wizard.forceMove(src)
	wizard.add_traits(list(TRAIT_GODMODE, TRAIT_NO_TRANSFORM), UNIQUE_TRAIT_SOURCE(src))

/**
 * Eject our current wizard, removing them from the rod
 * and fixing all of the variables we changed.
 */
/obj/effect/immovablerod/wizard/proc/eject_wizard()
	if(QDELETED(wizard))
		wizard = null
		return

	wizard.remove_traits(list(TRAIT_GODMODE, TRAIT_NO_TRANSFORM), UNIQUE_TRAIT_SOURCE(src))
	wizard.forceMove(get_turf(src))
	wizard = null

/obj/effect/immovablerod/wizard/suplex_effect(mob/living/carbon/human/human)
	human.visible_message(
		span_boldwarning("[DECLENT_RU_CAP(src, NOMINATIVE)] превраща[PLUR_ET_YUT(src)]ся в [wizard.declent_ru(ACCUSATIVE)] из-за того что [human.declent_ru(NOMINATIVE)] схватил[GEND_A_O_I(human)] его!"),
		span_warning("Вы хватаете [declent_ru(ACCUSATIVE)], и [declent_ru(NOMINATIVE)] внезапно превращается в [wizard.declent_ru(INSTRUMENTAL)].")
	)
	to_chat(wizard, span_boldwarning("Вас внезапно выдернуло из формы жезла, когда [human.declent_ru(NOMINATIVE)] каким-то образом сумел[GEND_A_O_I(human)] схватить вас!"))
	wizard.Knockdown(6 SECONDS)
	wizard.apply_damage(25, BRUTE)
	qdel(src)

#undef BASE_WIZ_ROD_RANGE
