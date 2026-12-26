/// Shortest time between two splashes on one turf
#define WATER_SPLASH_COOLDOWN (0.5 SECONDS)

/datum/element/watery_tile
	element_flags = ELEMENT_DETACH_ON_HOST_DESTROY
	/// List of atoms that are present in this element's turfs
	var/list/atom/movable/wet_dogs = list()
	/// The turfs with this element, each with the world.time of its last splash
	var/list/turf/last_splashes = list()

/datum/element/watery_tile/Destroy(force)
	wet_dogs = null
	last_splashes = null
	return ..()

/datum/element/watery_tile/Attach(turf/target)
	. = ..()
	if(!isturf(target))
		return ELEMENT_INCOMPATIBLE

	last_splashes[target] = -WATER_SPLASH_COOLDOWN
	RegisterSignal(target, COMSIG_ATOM_ENTERED, PROC_REF(on_entered))
	RegisterSignal(target, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, PROC_REF(enter_water))
	RegisterSignal(target, COMSIG_ATOM_EXITED, PROC_REF(out_of_water))
	RegisterSignal(target, COMSIG_ATOM_GRAB_ATTACK, PROC_REF(on_grab_attack))
	for(var/atom/movable/movable as anything in target.contents)
		if(!(movable.flags & INITIALIZED) || movable.invisibility >= INVISIBILITY_OBSERVER) //turfs initialize before movables
			continue
		enter_water(target, movable)

/datum/element/watery_tile/Detach(turf/source)
	UnregisterSignal(source, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, COMSIG_ATOM_EXITED, COMSIG_ATOM_GRAB_ATTACK))
	for(var/atom/movable/movable as anything in source.contents)
		out_of_water(source, movable)
	last_splashes -= source
	return ..()

/// Lets in what comes to the turf, with a splash if it comes from a place without water
/datum/element/watery_tile/proc/on_entered(turf/source, atom/movable/arrived, atom/old_loc)
	SIGNAL_HANDLER
	enter_water(source, arrived)
	// Things that were made here or came with the map have no old place.
	var/turf/old_turf = get_turf(old_loc)
	if(!old_turf || (!isnull(last_splashes[old_turf]) && !HAS_TRAIT(old_turf, TRAIT_IMMERSE_STOPPED)))
		return
	if(is_in_water(arrived) && is_big_enough_to_splash(arrived))
		splash(source, silent = is_sneaking(arrived))

/// Makes the splash of a thrown thing that comes down in the water
/datum/element/watery_tile/proc/on_throw_landed(atom/movable/source)
	SIGNAL_HANDLER
	if(!isnull(last_splashes[source.loc]) && is_in_water(source) && !is_type_in_typecache(source, GLOB.immerse_ignored_movable))
		splash(source.loc)

/// Shows a splash and plays its sound, unless the turf had one a moment ago
/datum/element/watery_tile/proc/splash(turf/source, silent = FALSE)
	if(world.time - last_splashes[source] < WATER_SPLASH_COOLDOWN)
		return
	last_splashes[source] = world.time
	new /obj/effect/temp_visual/water_splash(source)
	if(!silent)
		playsound(source, 'sound/effects/water/splash.ogg', 20, TRUE, -5)

/// Whether a thing on a watery turf is in the water, not above it, on a bridge or a table over it, or on a wall
/datum/element/watery_tile/proc/is_in_water(atom/movable/thing)
	if(QDELETED(thing) || HAS_TRAIT(thing, TRAIT_WALLMOUNTED) || HAS_TRAIT(thing.loc, TRAIT_IMMERSE_STOPPED))
		return FALSE
	var/atom/movable/carrier = thing
	if(isliving(thing))
		var/mob/living/rider = thing
		carrier = rider.buckled || rider
	return !carrier.throwing && !(carrier.movement_type & MOVETYPES_NOT_TOUCHING_GROUND)

/// Whether a thing makes a splash when it comes into water without being thrown
/datum/element/watery_tile/proc/is_big_enough_to_splash(atom/movable/thing)
	if(isitem(thing))
		var/obj/item/item = thing
		return item.w_class >= WEIGHT_CLASS_NORMAL
	return isliving(thing) || isstructure(thing) || ismachinery(thing) || isvehicle(thing) || ismecha(thing)

/// Whether someone comes on their own feet and makes no noise with them
/datum/element/watery_tile/proc/is_sneaking(mob/living/walker)
	if(!isliving(walker) || walker.moving_from_pull)
		return FALSE
	if(walker.m_intent == MOVE_INTENT_WALK || HAS_TRAIT(walker, TRAIT_SILENT_FOOTSTEPS))
		return TRUE
	if(!ishuman(walker))
		return FALSE
	var/mob/living/carbon/human/human = walker
	var/obj/item/clothing/shoes/shoes = human.shoes
	return human.dna.species.silent_steps || (istype(shoes) && shoes.silence_steps)

/datum/element/watery_tile/proc/enter_water(atom/source, atom/movable/entered)
	SIGNAL_HANDLER

	if(QDELETED(entered) || HAS_TRAIT(entered, TRAIT_WALLMOUNTED))
		return

	if(HAS_TRAIT(entered, TRAIT_IMMERSED))
		dip_in(entered)

	if(entered in wet_dogs)
		return

	RegisterSignal(entered, SIGNAL_ADDTRAIT(TRAIT_IMMERSED), PROC_REF(dip_in))
	RegisterSignal(entered, COMSIG_QDELETING, PROC_REF(on_content_del))
	RegisterSignal(entered, COMSIG_MOVABLE_THROW_LANDED, PROC_REF(on_throw_landed))
	if(isliving(entered))
		RegisterSignal(entered, SIGNAL_REMOVETRAIT(TRAIT_IMMERSED), PROC_REF(dip_out))
	wet_dogs |= entered

/datum/element/watery_tile/proc/dip_in(atom/movable/source)
	SIGNAL_HANDLER
	source.extinguish()
	if(!isliving(source))
		return
	var/mob/living/our_mob = source
	our_mob.adjust_wet_stacks(3)
	our_mob.WetMob()
	our_mob.apply_status_effect(/datum/status_effect/watery_tile_wetness)

/datum/element/watery_tile/proc/out_of_water(atom/source, atom/movable/gone)
	SIGNAL_HANDLER
	on_content_del(gone)
	if(isliving(gone))
		dip_out(gone)

/datum/element/watery_tile/proc/on_content_del(atom/movable/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(SIGNAL_ADDTRAIT(TRAIT_IMMERSED), SIGNAL_REMOVETRAIT(TRAIT_IMMERSED), COMSIG_QDELETING, COMSIG_MOVABLE_THROW_LANDED))
	wet_dogs -= source

/datum/element/watery_tile/proc/dip_out(mob/living/source)
	SIGNAL_HANDLER
	source.remove_status_effect(/datum/status_effect/watery_tile_wetness)

/// Signal handler for [COMSIG_ATOM_GRAB_ATTACK] on watery turfs.
/// Starts an asynchronous drowning sequence ([/datum/element/watery_tile/proc/dunk_in_water])
/// if the grabber holds a living mob in at least a neck grab (`GRAB_NECK`) on this turf.
///
/// Arguments:
/// * source - The watery turf being clicked with a grabbed target.
/// * grabber - The living mob performing the grab attack.
/// * grabbed_thing - The movable atom currently pulled by the grabber.
///
/// Returns `FALSE` if the grab state is insufficient, the target is not living, or the victim
/// is not located on `source` (allowing normal grab-pull movement to proceed).
/// Returns `TRUE` if a drowning interaction is already active or successfully initiated,
/// ensuring the grab attack click cooldown is applied.
/datum/element/watery_tile/proc/on_grab_attack(turf/source, mob/living/grabber, atom/movable/grabbed_thing)
	SIGNAL_HANDLER
	if(grabber.grab_state < GRAB_NECK || !isliving(grabbed_thing))
		return FALSE

	var/mob/living/victim = grabbed_thing
	if(victim.loc != source)
		return FALSE

	if(DOING_INTERACTION_WITH_TARGET(grabber, victim))
		return TRUE

	INVOKE_ASYNC(src, PROC_REF(dunk_in_water), source, grabber, victim)
	return TRUE

/// Runs the continuous drowning loop against a grabbed victim on a watery turf.
///
/// State changes & effects:
/// * Forces the victim into a horizontal state via [knockdown_drowning_victim] before and during the loop.
/// * Emits visible/audible messages, plays splash/bubble sounds, and logs attack actions.
/// * Applies 3.5 seconds of breath loss and 10 oxygen damage per 2-second cycle if the victim
///   lacks internals, externals, [TRAIT_WATERBREATH], or [TRAIT_NODROWN].
///
/// Stop conditions:
/// * Either `grabber` or `victim` is deleted (`QDELETED`), or `victim` dies (`DEAD`).
/// * The `victim` leaves the watery `source` turf.
/// * The `grabber` drops the pull, downgrades the grab below `GRAB_NECK`, or moves/interrupts the 2-second `do_after`.
/// * A knockdown check fails while the victim is standing.
///
/// Arguments:
/// * source - The watery turf where the drowning takes place.
/// * grabber - The mob holding and drowning the victim.
/// * victim - The living mob being drowned.

#define FORCE_DROWN_LOSEBREATHE_TIME (3.5 SECONDS)
#define FORCE_DROWN_OXYLOSS_AMOUNT 10

/datum/element/watery_tile/proc/dunk_in_water(turf/source, mob/living/grabber, mob/living/victim)
	if(!knockdown_drowning_victim(source, victim, grabber))
		return

	while(!QDELETED(victim) && !QDELETED(grabber) && victim.stat != DEAD && victim.loc == source)
		grabber.visible_message(
			span_danger("[DECLENT_RU_CAP(grabber, NOMINATIVE)] пыта[PLUR_ET_YUT(grabber)]ся утопить [victim.declent_ru(ACCUSATIVE)]."),
			span_danger("Вы пытаетесь утопить [victim.declent_ru(ACCUSATIVE)]!"),
			span_danger("Где-то слышны булькающие звуки и всплески воды.")
		)
		playsound(victim.loc, 'sound/effects/slosh.ogg', 25, TRUE)
		if(!do_after(grabber, 2 SECONDS, victim, NONE))
			grabber.balloon_alert(grabber, "не двигайтесь!")
			break
		if(!knockdown_drowning_victim(source, victim, grabber, 1 SECONDS, 1 SECONDS))
			break
		add_attack_logs(grabber, victim, "trying to drown")
		if(!victim.internal && !victim.external && !HAS_TRAIT(victim, TRAIT_WATERBREATH) && !HAS_TRAIT(victim, TRAIT_NODROWN) && !HAS_TRAIT(victim, TRAIT_NO_BREATH))
			victim.AdjustLoseBreath(FORCE_DROWN_LOSEBREATHE_TIME)
			victim.adjustOxyLoss(FORCE_DROWN_OXYLOSS_AMOUNT)
			playsound(victim.loc, 'sound/effects/mob_effects/slime_bubble.ogg', 30, TRUE)

#undef FORCE_DROWN_LOSEBREATHE_TIME
#undef FORCE_DROWN_OXYLOSS_AMOUNT

/// Verifies valid drowning grab conditions and forces a standing victim into a horizontal position.
///
/// State changes:
/// * If the victim is not horizontal, performs a `do_after` delay and applies `KNOCKDOWN`
///   and forced resting (`set_resting(TRUE, instant = TRUE)`).
///
/// Arguments:
/// * source - The watery turf the victim must remain on.
/// * victim - The target mob to check or knock down.
/// * grabber - The mob maintaining the neck grab.
/// * time_to_knockdown - Duration of the `do_after` required to force a standing victim down.
/// * knockdown_time - Duration of the `KNOCKDOWN` effect applied upon success.
///
/// Returns `TRUE` if the victim is validly grabbed on `source` and is already horizontal
/// (or was successfully knocked down). Returns `FALSE` if participants are deleted, dead,
/// out of `source`, the grab is lost/below `GRAB_NECK`, or the knockdown `do_after` fails.
/datum/element/watery_tile/proc/knockdown_drowning_victim(turf/source, mob/living/victim, mob/living/grabber, time_to_knockdown = 2 SECONDS, knockdown_time = 2.5 SECONDS)
	if(QDELETED(victim) || QDELETED(grabber) || victim.stat == DEAD || victim.loc != source)
		return FALSE

	// The water can drain or freeze over during the grab.
	if(!(victim in wet_dogs))
		return FALSE

	if(grabber.pulling != victim || grabber.grab_state < GRAB_NECK)
		return FALSE

	if(IS_HORIZONTAL(victim))
		return TRUE

	grabber.visible_message(
		span_danger("[DECLENT_RU_CAP(grabber, NOMINATIVE)] пыта[PLUR_ET_YUT(grabber)]ся сбить с ног [victim.declent_ru(ACCUSATIVE)]."),
		span_danger("Вы пытаетесь сбить с ног [victim.declent_ru(ACCUSATIVE)]!")
	)

	if(!do_after(grabber, time_to_knockdown, victim))
		return FALSE

	if(QDELETED(victim) || QDELETED(grabber) || victim.stat == DEAD || victim.loc != source)
		return FALSE

	if(!(victim in wet_dogs))
		return FALSE

	if(grabber.pulling != victim || grabber.grab_state < GRAB_NECK)
		return FALSE

	victim.apply_effect(knockdown_time, KNOCKDOWN)
	victim.set_resting(TRUE, instant = TRUE)
	return IS_HORIZONTAL(victim)

///Added by the watery_tile element. Keep adding wet stacks over time until removed from the watery turf.
/datum/status_effect/watery_tile_wetness
	id = "watery_tile_wetness"
	alert_type = null

/datum/status_effect/watery_tile_wetness/tick(seconds_between_ticks)
	. = ..()
	owner.adjust_wet_stacks(1)

#undef WATER_SPLASH_COOLDOWN
