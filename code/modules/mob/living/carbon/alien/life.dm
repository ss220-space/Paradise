/mob/living/carbon/alien/Life(seconds, times_fired)
	. = ..()
	handle_resin_movement()
	if(. && can_evolve && evolution_points < max_evolution_points)
		var/points_to_add = 1
		if(locate(/obj/structure/alien/weeds) in loc)
			points_to_add *= 2
		if(body_position == LYING_DOWN)
			points_to_add *= 2
		evolution_points = min(evolution_points + points_to_add, max_evolution_points)
		var/datum/action/cooldown/spell/evolve/evolution = locate() in actions
		evolution?.build_all_button_icons()

/mob/living/carbon/alien/check_breath(datum/gas_mixture/breath)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return

	if(!breath || (breath.total_moles() == 0))
		//Aliens breathe in vaccuum
		return 0

	if(health <= HEALTH_THRESHOLD_CRIT)
		adjustOxyLoss(2)

	var/plasma_used = 0
	var/plas_detect_threshold = 0.02
	var/breath_pressure = (breath.total_moles() * R_IDEAL_GAS_EQUATION * breath.temperature()) / BREATH_VOLUME
	var/list/breath_moles = breath.moles

	breath.assert_gases(/datum/gas/plasma, /datum/gas/oxygen)
	var/plasma = breath_moles[/datum/gas/plasma]
	//Partial pressure of the plasma in our breath
	var/plasma_pp = (plasma / breath.total_moles()) * breath_pressure

	if(plasma_pp > plas_detect_threshold) // Detect plasma in air
		adjust_alien_plasma(plasma * 250)
		throw_alert(ALERT_XENO_PLASMA, /atom/movable/screen/alert/alien_plas)

		plasma_used = plasma

	else
		clear_alert(ALERT_XENO_PLASMA)

	//Breathe in plasma and out oxygen
	breath_moles[/datum/gas/plasma] -= plasma_used
	breath_moles[/datum/gas/oxygen] += plasma_used

	breath.garbage_collect()

	//BREATH TEMPERATURE
	handle_breath_temperature(breath)

/mob/living/carbon/alien/handle_status_effects()
	..()
	//natural reduction of movement delay due to stun.
	if(move_delay_add > 0)
		move_delay_add = max(0, move_delay_add - rand(1, 2))
		if(move_delay_add > 0)
			add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/alien_stun_delay, multiplicative_slowdown = move_delay_add)
		else
			remove_movespeed_modifier(/datum/movespeed_modifier/alien_stun_delay)

/mob/living/carbon/alien/handle_fire()//Aliens on fire code
	. = ..()
	if(!.) //if the mob isn't on fire anymore
		return
	if(is_on_alien_weeds() && fire_stacks > 0)
		adjust_fire_stacks(-0.25)
	if(on_fire)
		adjust_bodytemperature(BODYTEMP_HEATING_MAX) //If you're on fire, you heat up!

/mob/living/carbon/alien/handle_stomach(times_fired)
	for(var/thing in stomach_contents)
		var/mob/living/M = thing
		if(M.loc != src)
			LAZYREMOVE(stomach_contents, M)
			continue
		if(stat != DEAD)
			M.SetWeakened(4 SECONDS)
			M.SetEyeBlind(4 SECONDS)
			M.adjustBruteLoss(1.5)
