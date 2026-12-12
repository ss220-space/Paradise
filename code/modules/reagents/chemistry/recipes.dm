///////////////////////////////////////////////////////////////////////////////////
/datum/chemical_reaction
	var/name = null
	var/id = null
	var/result = null
	var/list/required_reagents = list()
	var/list/required_catalysts = list()
	/// Count of required catalysts. -1 if required all catalysts
	var/count_of_catalysts = -1
	var/list/required_blood_group  = null //requested blood groups, for example, "A+"
	var/list/required_blood_species = null //requested blood's species name, for example, "Vox"

	// Both of these variables are mostly going to be used with slime cores - but if you want to, you can use them for other things
	var/atom/required_container = null // the container required for the reaction to happen
	var/required_other = 0 // an integer required for the reaction to happen

	var/result_amount = 0
	var/list/secondary_results = list()		//additional reagents produced by the reaction
	var/min_temp = 0		//Minimum temperature required for the reaction to occur (heat to/above this). min_temp = 0 means no requirement
	var/max_temp = 9999		//Maximum temperature allowed for the reaction to occur (cool to/below this).
	var/mix_message = "The solution begins to bubble."
	var/mix_sound = 'sound/effects/bubbles.ogg'

/datum/chemical_reaction/proc/on_reaction(datum/reagents/holder, created_volume)
	return

/datum/chemical_reaction/proc/last_can_react_check(datum/reagents/holder)
	return TRUE

/datum/chemical_reaction/proc/make_vaporation(list/reagents, datum/reagents/holder, amount, radius)
	if(!holder || !holder.my_atom)
		return
	var/turf/T = get_turf(holder.my_atom)
	if(!T)
		return

	T.visible_message(span_warning("Раствор образует сильный пар!"))

	var/datum/reagents/reagents_list = new (amount * length(reagents))
	for(var/reagent in reagents)
		reagents_list.add_reagent(reagent, amount)

	var/datum/effect_system/fluid_spread/smoke/chem/quick/vapor/smoke = new
	smoke.attach(T)
	smoke.set_up(range = radius, location = T, carry = reagents_list, silent = TRUE)
	smoke.start()

	playsound(T, 'sound/effects/smoke.ogg', 50, TRUE, -3)

/datum/chemical_reaction/proc/chemical_mob_spawn(datum/reagents/holder, amount_to_spawn, reaction_name, mob_class = HOSTILE_SPAWN, mob_faction = "chemicalsummon", random = TRUE, gold_core_spawn = FALSE)
	if(holder?.my_atom)
		var/atom/A = holder.my_atom
		var/turf/T = get_turf(A)
		var/message = "A [reaction_name] reaction has occurred in [ADMIN_VERBOSEJMP(T)]"
		message += " ([ADMIN_VV(A,"VV")])"

		var/mob/M = get(A, /mob)
		if(M)
			message += " - Carried By: [ADMIN_LOOKUPFLW(M)]"
		else
			message += " - Last Fingerprint: [(A.fingerprintslast ? A.fingerprintslast : "N/A")]"

		message_admins(message)
		add_game_logs("[reaction_name] chemical mob spawn reaction occuring at [AREACOORD(T)] carried by [key_name_log(M)] with last fingerprint [A.fingerprintslast? A.fingerprintslast : "N/A"]", M)

		playsound(get_turf(holder.my_atom), 'sound/effects/phasein.ogg', 100, TRUE)

		for(var/mob/living/carbon/C in viewers(get_turf(holder.my_atom), null))
			C.flash_eyes()

		for(var/i in 1 to amount_to_spawn)
			var/mob/living/spawned_mob
			if(random)
				spawned_mob = create_random_mob(get_turf(holder.my_atom), mob_class)
			else
				spawned_mob = new mob_class(get_turf(holder.my_atom))//Spawn our specific mob_class
			if(gold_core_spawn) //For tracking xenobiology mobs
				spawned_mob.xenobiology_spawned = TRUE
			spawned_mob.faction |= mob_faction
			if(prob(50))
				for(var/j = 1, j <= rand(1, 3), j++)
					step(spawned_mob, pick(NORTH, SOUTH, EAST, WEST))

/proc/goonchem_vortex(turf/T, setting_type, volume)
	if(setting_type)
		new /obj/effect/temp_visual/implosion(T)
		playsound(T, 'sound/effects/whoosh.ogg', 25, TRUE) //credit to Robinhood76 of Freesound.org for this.
	else
		new /obj/effect/temp_visual/shockwave_old(T)
		playsound(T, 'sound/effects/bang.ogg', 25, TRUE)
	for(var/atom/movable/X in view(2 + setting_type  + (volume > 30 ? 1 : 0), T))
		if(iseffect(X))
			continue  //stop pulling smoke and hotspots please
		if(X && !X.anchored && X.move_resist <= MOVE_FORCE_DEFAULT)
			if(setting_type)
				X.throw_at(T, 4 + round(volume / 10), 10 + round(volume / 10))
			else
				var/throwdir
				if(get_turf(X) == T)
					throwdir = pick(GLOB.alldirs)
				else
					throwdir = get_dir(T, X)
				X.throw_at(get_edge_target_turf(T, throwdir), 4 + round(volume / 10), 10 + round(volume / 10))

/proc/goonchem_vortex_weak(turf/T, setting_type, volume)
	if(setting_type)
		new /obj/effect/temp_visual/implosion(T)
		playsound(T, 'sound/effects/whoosh.ogg', 25, TRUE) //credit to Robinhood76 of Freesound.org for this.
	else
		new /obj/effect/temp_visual/shockwave_old(T)
		playsound(T, 'sound/effects/bang.ogg', 25, TRUE)
	for(var/atom/movable/X in view(2 + setting_type  + (volume > 30 ? 1 : 0), T))
		if(iseffect(X))
			continue  //stop pulling smoke and hotspots please
		if(X && !X.anchored && X.move_resist <= MOVE_FORCE_DEFAULT)
			if(setting_type)
				X.throw_at(T, 1 + round(volume / 20), 1 + round(volume / 10))
			else
				X.throw_at(get_edge_target_turf(T, get_dir(T, X)), 1 + round(volume / 20), 1 + round(volume / 10))

/**
 * Helper proc for triggering a reagent-based explosion from a holder.
 * Arguments:
 * * holder - the reagent holder containing the exploding reagent
 * * volume - the volume of the exploding reagent
 * * modifier - flat bonus to explosion power
 * * strengthdiv - divisor applied to volume to determine explosion power
 * * clear_mob_reagents - unused legacy arg for TG parity
 * * clear_holder_reagents - whether to purge all reagents from the holder afterwards
 * * flash_factor - multiplier to flash range of the explosion
 * * flame_factor - multiplier to flame range of the explosion
 */
/proc/reagent_explode(datum/reagents/holder, volume, modifier = 0, strengthdiv = 10, clear_mob_reagents = FALSE, clear_holder_reagents = TRUE, flash_factor = null, flame_factor = null)
	if(QDELETED(holder))
		return

	var/power = modifier + round(volume / strengthdiv, 1)
	if(power > 0)
		var/turf/our_turf = get_turf(holder.my_atom)
		var/inside_msg
		if(ismob(holder.my_atom))
			var/mob/owner = holder.my_atom
			inside_msg = " inside [ADMIN_LOOKUPFLW(owner)]"
		var/lastkey = holder.my_atom?.fingerprintslast
		var/touch_msg = "N/A"
		if(lastkey)
			var/mob/toucher = get_mob_by_key(lastkey)
			touch_msg = toucher ? "[ADMIN_LOOKUPFLW(toucher)]" : lastkey
		message_admins("Reagent explosion reaction occurred at [ADMIN_COORDJMP(our_turf)][inside_msg]. Last Fingerprint: [touch_msg].")
		add_game_logs("Reagent explosion reaction occurred at [AREACOORD(our_turf)]. Last Fingerprint: [lastkey ? lastkey : "N/A"].")
		holder.my_atom?.investigate_log("Reagent explosion reaction occurred at [AREACOORD(our_turf)]. Last Fingerprint: [lastkey ? lastkey : "N/A"].", INVESTIGATE_BOMB)
		var/datum/effect_system/reagents_explosion/explosion_system = new(our_turf, power, flash_fact = flash_factor, flame_fact = flame_factor)
		explosion_system.start(holder.my_atom)

	if(clear_holder_reagents && !QDELETED(holder))
		holder.clear_reagents()
