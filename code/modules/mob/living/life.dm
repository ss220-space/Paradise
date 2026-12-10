/mob/living/proc/Life(seconds, times_fired)
	set waitfor = FALSE
	set invisibility = FALSE

	var/signal_result = SEND_SIGNAL(src, COMSIG_LIVING_PRE_LIFE, seconds)

	if(signal_result & COMPONENT_LIVING_CANCEL_LIFE_PROCESSING) // mmm less work
		return

	track_z()

	if(isnull(loc) || HAS_TRAIT(src, TRAIT_NO_TRANSFORM))
		return

	if(stat != DEAD)
		//Chemicals in the body
		if(reagents)
			handle_chemicals_in_body()

	SEND_SIGNAL(src, COMSIG_LIVING_LIFE, seconds)
	if(QDELETED(src)) // signal handlers such as diseases could delete the mob
		return

	if(!HAS_TRAIT(src, TRAIT_STASIS))
		if(stat != DEAD)
			//Heart Attack, if applicable
			handle_heartattack()
			//Breathing, if applicable
			handle_breathing(seconds)
			if(isnull(loc)) // Mice can die and become items from breathing
				return

		if(QDELETED(src)) // diseases can qdel the mob via transformations
			return

		// Handle temperature/pressure differences between body and environment
		var/datum/gas_mixture/readonly_environment = astype(loc, /obj)?.return_obj_air()

		if(isnull(readonly_environment))
			var/turf/location = get_turf(src)
			if(!isnull(location))
				readonly_environment = location.get_air()

		if(readonly_environment)
			handle_environment(readonly_environment, seconds)

		handle_gravity(seconds, times_fired)

	handle_hyperspace_exposure()

	handle_fire()

	var/datum/antagonist/vampire/vamp = mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vamp)
		vamp.handle_vampire()

	if(pulledby && pulledby.grab_state > GRAB_PASSIVE)
		pull_on_life()

	if(stat != DEAD)
		handle_critical_condition()

	if(stat != DEAD) // Status & health update, are we dead or alive etc.
		handle_disabilities() // eye, ear, brain damages

	if(stat != DEAD)
		handle_status_effects() //all special effects, stunned, weakened, jitteryness, hallucination, sleeping, etc

	if(stat != DEAD)
		if(forced_look && !isnum(forced_look))
			var/atom/A = locateUID(forced_look)
			if(istype(A))
				var/view = client ? client.maxview() : world.view
				if(get_dist(src, A) > view || !(src in viewers(view, A)))
					clear_forced_look(TRUE)
					to_chat(src, span_notice("Цель направления покинула ваше поле зрения, вы больше никуда не направлены."))
			else
				clear_forced_look(TRUE)
				to_chat(src, span_notice("Цель направления покинула ваше поле зрения, вы больше никуда не направлены."))
		// Make sure it didn't get cleared
		if(forced_look)
			setDir()

	if(machine)
		machine.check_eye(src)

	handle_SSD(seconds)

	if(stat != DEAD)
		return TRUE

/mob/living/proc/handle_breathing(seconds_per_tick)
	SEND_SIGNAL(src, COMSIG_LIVING_HANDLE_BREATHING, seconds_per_tick)

/// This divisor controls how fast body temperature changes to match the environment
#define BODYTEMP_DIVISOR 16

// Base mob environment handler for body temperature
/mob/living/proc/handle_environment(datum/gas_mixture/environment, seconds_per_tick)
	var/loc_temp = get_temperature(environment)
	var/temp_delta = loc_temp - bodytemperature

	if(ismovable(loc))
		var/atom/movable/occupied_space = loc
		temp_delta *= (1 - occupied_space.contents_thermal_insulation)

	if(temp_delta < 0) // it is cold here
		if(!on_fire) // do not reduce body temp when on fire
			adjust_bodytemperature(max(max(temp_delta / get_temp_devisor(), BODYTEMP_COOLING_MAX) * seconds_per_tick, temp_delta))
	else // this is a hot place
		adjust_bodytemperature(min(min(temp_delta / get_temp_devisor(), BODYTEMP_HEATING_MAX) * seconds_per_tick, temp_delta))

/mob/living/proc/get_temp_devisor()
	return BODYTEMP_DIVISOR

#undef BODYTEMP_DIVISOR

/mob/living/proc/handle_heartattack()
	return

/mob/living/proc/handle_chemicals_in_body()
	return

/mob/living/proc/handle_hyperspace_exposure()
	var/turf/spot = get_turf(src)
	if(isspacepod(loc) || !is_hyperspace_turf(spot) || is_area_shuttle(get_area(src)))
		var/atom/movable/screen/alert/pressure_alert = LAZYACCESS(alerts, "pressure")
		if(istype(pressure_alert, /atom/movable/screen/alert/highpressure/hyperspace))
			clear_alert("pressure", clear_override = TRUE)
		return
	if(hyperspace_too_close_to_border(spot))
		recover_lost_in_hyperspace(src)
		return
	throw_alert("pressure", /atom/movable/screen/alert/highpressure/hyperspace, 2, override = TRUE)
	if(stat == DEAD)
		return
	var/mob/living/carbon/human/human_victim = src
	if(istype(human_victim))
		for(var/obj/item/organ/external/part as anything in human_victim.bodyparts)
			apply_damage(OVERMAP_HYPERSPACE_LIMB_BRUTE, BRUTE, part, forced = TRUE, silent = TRUE, updating_health = FALSE)
		updatehealth("hyperspace")
		return
	apply_damage(OVERMAP_HYPERSPACE_LIMB_BRUTE * 6, BRUTE, forced = TRUE, silent = TRUE)

//this updates all special effects: mainly stamina
/mob/living/proc/handle_status_effects() // We check for the status effect in this proc as opposed to the procs below to avoid excessive proc call overhead
	return

/mob/living/proc/update_damage_hud()
	return

/mob/living/proc/handle_disabilities()
	//Eyes
	if(HAS_TRAIT(src, TRAIT_BLIND) || stat)	//blindness from disability or unconsciousness doesn't get better on its own
		EyeBlind(2 SECONDS)

// Gives a mob the vision of being dead
/mob/living/proc/grant_death_vision()
	add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
	lighting_alpha = LIGHTING_PLANE_ALPHA_INVISIBLE
	set_invis_see(SEE_INVISIBLE_OBSERVER)
	sync_lighting_plane_alpha()

/mob/living/proc/handle_critical_condition()
	return

/mob/living/update_health_hud()
	if(!client)
		return
	if(healths)
		var/severity = 0
		var/healthpercent = (health / maxHealth) * 100
		switch(healthpercent)
			if(100 to INFINITY)
				healths.icon_state = "health0"
			if(80 to 100)
				healths.icon_state = "health1"
				severity = 1
			if(60 to 80)
				healths.icon_state = "health2"
				severity = 2
			if(40 to 60)
				healths.icon_state = "health3"
				severity = 3
			if(20 to 40)
				healths.icon_state = "health4"
				severity = 4
			if(1 to 20)
				healths.icon_state = "health5"
				severity = 5
			else
				healths.icon_state = "health7"
				severity = 6
		if(severity > 0)
			overlay_fullscreen("brute", /atom/movable/screen/fullscreen/brute, severity)
		else
			clear_fullscreen("brute")
		if(health <= HEALTH_THRESHOLD_CRIT)
			throw_alert("succumb", /atom/movable/screen/alert/succumb)
		else
			clear_alert("succumb")

/mob/living/update_stamina_hud(shown_stamina_loss)
	if(!client || !stamina_bar)
		return

	var/stam_crit_threshold = max_stamina - HEALTH_THRESHOLD_CRIT

	if(stat == DEAD)
		stamina_bar.icon_state = "stamina_dead"
		return

	if(shown_stamina_loss == null)
		shown_stamina_loss = getStaminaLoss()

	if(shown_stamina_loss >= stam_crit_threshold)
		stamina_bar.icon_state = "stamina_crit"
	else if(shown_stamina_loss > max_stamina * 0.8)
		stamina_bar.icon_state = "stamina_5"
	else if(shown_stamina_loss > max_stamina * 0.6)
		stamina_bar.icon_state = "stamina_4"
	else if(shown_stamina_loss > max_stamina * 0.4)
		stamina_bar.icon_state = "stamina_3"
	else if(shown_stamina_loss > max_stamina * 0.2)
		stamina_bar.icon_state = "stamina_2"
	else if(shown_stamina_loss > 0)
		stamina_bar.icon_state = "stamina_1"
	else
		stamina_bar.icon_state = "stamina_full"

/mob/living/update_nutrition_hud()
	if(!client || !nutrition_bar)
		return

	if(HAS_TRAIT(src, TRAIT_NO_HUNGER) && dna.species.hunger_type)
		nutrition_bar.icon_state = "[dna.species.hunger_type]_" + "full"
		return

	if(dna.species.hunger_type)
		nutrition_bar.icon_state = "[dna.species.hunger_type]_" + current_nutrition_level.icon_state

	med_hud_set_status()

/mob/living/simple_animal/update_health_hud()
	if(!client)
		return
	var/severity = 0
	var/healthpercent = (health/maxHealth) * 100
	if(healths)
		..()
	if(healthdoll)
		var/atom/movable/screen/healthdoll/living/livingdoll = healthdoll
		switch(healthpercent)
			if(100 to INFINITY)
				severity = 0
			if(80 to 100)
				severity = 1
			if(60 to 80)
				severity = 2
			if(40 to 60)
				severity = 3
			if(20 to 40)
				severity = 4
			if(1 to 20)
				severity = 5
			else
				severity = 6
		livingdoll.icon_state = "living[severity]"
		if(!livingdoll.filtered)
			var/icon/mob_mask = icon(icon, icon_state)
			if(get_cached_height() > ICON_SIZE_Y || get_cached_width() > ICON_SIZE_X)
				var/health_doll_icon_state = health_doll_icon ? health_doll_icon : "megasprite"
				mob_mask = icon('icons/mob/screen_gen.dmi', health_doll_icon_state) //swap to something generic if they have no special doll
			livingdoll.add_filter("mob_shape_mask", 1, alpha_mask_filter(icon = mob_mask))
			livingdoll.add_filter("inset_drop_shadow", 2, drop_shadow_filter(size = -1))
			livingdoll.filtered = TRUE
	if(severity > 0)
		overlay_fullscreen("brute", /atom/movable/screen/fullscreen/brute, severity)
	else
		clear_fullscreen("brute")

/mob/living/proc/handle_gravity(seconds_per_tick, times_fired)
	if(gravity_state > STANDARD_GRAVITY)
		handle_high_gravity(gravity_state, seconds_per_tick, times_fired)

	if(gravity_state < HIGH_GRAVITY_SLOWDOWN)
		remove_movespeed_modifier(/datum/movespeed_modifier/high_gravity)

	if(gravity_state < GRAVITY_CANT_STAY)
		REMOVE_TRAIT(src, TRAIT_FLOORED, GRAVITATION_TRAIT)
		return

	if(!buckled)
		ADD_TRAIT(src, TRAIT_FLOORED, GRAVITATION_TRAIT)

/mob/living/proc/gravity_animate()
	if(!get_filter("gravity"))
		add_filter("gravity",1,list("type"="motion_blur", "x"=0, "y"=0))

	animate(get_filter("gravity"), y = 1, time = 10, loop = -1)
	animate(y = 0, time = 10)

/mob/living/proc/handle_high_gravity(gravity, seconds_per_tick, times_fired)
	if(abs(gravity) < HIGH_GRAVITY_SLOWDOWN)
		return

	add_movespeed_modifier(/datum/movespeed_modifier/high_gravity)

	if(abs(gravity) < GRAVITY_DAMAGE_THRESHOLD) //Aka gravity values of 3 or more
		return

	var/grav_strength = abs(gravity) - GRAVITY_DAMAGE_THRESHOLD
	adjustBruteLoss(min(GRAVITY_DAMAGE_SCALING * grav_strength, GRAVITY_DAMAGE_MAXIMUM) * seconds_per_tick)

/// Updates grabbed victim status effects.
/mob/living/proc/pull_on_life()
	var/mob/grabber = pulledby
	if(HAS_TRAIT(grabber, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		grabber.stop_pulling()
		return

	if(grabber.grab_state >= GRAB_AGGRESSIVE && grabber.zone_selected == BODY_ZONE_PRECISE_EYES && ishuman(src))
		AdjustEyeBlind(3 SECONDS, bound_upper = 6 SECONDS)

	var/breathing_tube = get_organ_slot(INTERNAL_ORGAN_BREATHING_TUBE)

	if(grabber.grab_state >= GRAB_NECK && !breathing_tube)
		adjustOxyLoss(1)

	if(grabber.grab_state >= GRAB_KILL)
		AdjustStuttering(5 SECONDS, bound_upper = 10 SECONDS)	//It will hamper your voice, being choked and all.
		if(!breathing_tube)
			AdjustLoseBreath(3 SECONDS, bound_upper = 6 SECONDS)

/// Handles mob SSD status.
/mob/living/proc/handle_SSD(seconds_per_tick)
	if(isnull(player_logged))
		return FALSE
	if(stat == DEAD)
		set_SSD(FALSE)
		return FALSE
	player_logged += seconds_per_tick SECONDS	// called every 2s. on life
	return TRUE

