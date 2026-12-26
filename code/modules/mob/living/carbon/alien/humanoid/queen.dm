/**
 * # Alien Queen
 *
 * The xenomorph queen caste.
 */
/mob/living/carbon/alien/humanoid/queen
	name = "alien queen"
	desc = "Королева — во всём своём великолепии."
	maxHealth = 750
	health = 750
	icon = 'icons/mob/xeno/queen.dmi'
	icon_state = "queen"
	caste_icon_prefix = "queen"
	footstep_type = FOOTSTEP_MOB_ALIEN_MEDIUM
	base_pixel_x = -16
	pixel_x = -16
	status_flags = CANPARALYSE
	large = TRUE
	caste_movement_delay = 1.5
	ventcrawler_trait = null
	attack_damage = 40
	disarm_stamina_damage = 50
	armour_penetration = 50
	obj_damage = 80
	time_to_open_doors = 0.2 SECONDS
	environment_smash = ENVIRONMENT_SMASH_RWALLS
	pressure_resistance = 200
	antag_datum_type = /datum/antagonist/xenomorph/queen
	tts_seed = "Queen"
	death_sound = 'sound/creatures/alien/alien_queen_died.ogg'
	/// Overlay shown during the terror shriek.
	var/mutable_appearance/shriek_wave_overlay
	/// Overlay shown during the tail lash.
	var/mutable_appearance/tail_swing_overlay
	/// Whether this queen was created by evolution and counted in the static queen_count.
	var/queen_counted = FALSE
	/// Current pheromone type: "recovery", "warding", "frenzy", or null.
	var/current_pheromone = null
	/// The range of pheromones.
	var/pheromone_range = 9
	/// Cost of including pheromones.
	var/pheromone_activation_cost = 50
	/// Plasma consumption per Life-tick when pheromones are active.
	var/pheromone_upkeep = 7
	var/datum/action/innate/alien/queen_pheromones/pheromone_action

/mob/living/carbon/alien/humanoid/queen/get_ru_names()
	return alist(
		NOMINATIVE = "королева ксеноморфов",
		GENITIVE = "королевы ксеноморфов",
		DATIVE = "королеве ксеноморфов",
		ACCUSATIVE = "королеву ксеноморфов",
		INSTRUMENTAL = "королевой ксеноморфов",
		PREPOSITIONAL = "королеве ксеноморфов",
	)

/mob/living/carbon/alien/humanoid/queen/grants_queen_arrow()
	return FALSE

/mob/living/carbon/alien/humanoid/queen/Initialize(mapload)
	//there should only be one queen
	for(var/mob/living/carbon/alien/humanoid/queen/existing_queen in GLOB.alive_mob_list)
		if(existing_queen == src)
			continue
		if(existing_queen.stat == DEAD)
			continue
		if(existing_queen.client)
			name = "alien princess ([rand(1, 999)])"	//if this is too cutesy feel free to change it/remove it.
			break

	real_name = name
	grant_all_babel_languages()
	. = ..()
	AddSpell(new /datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno)
	AddSpell(new /datum/action/cooldown/spell/aoe/repulse/tail_lash)
	pheromone_action = new
	pheromone_action.Grant(src)

/mob/living/carbon/alien/humanoid/queen/Destroy()
	stop_pheromone_aura()
	if(pheromone_action)
		pheromone_action.Remove(src)
		pheromone_action = null
	return ..()

/mob/living/carbon/alien/humanoid/queen/Life(seconds, times_fired)
	. = ..()
	if(stat == DEAD || !current_pheromone)
		return
	if(get_plasma() < pheromone_upkeep)
		stop_pheromone_aura()
		to_chat(src, span_warning("Плазма закончилась — феромоны перестали выделяться."))
		return
	adjust_alien_plasma(-pheromone_upkeep)
	apply_pheromone_aura()

/mob/living/carbon/alien/humanoid/queen/proc/apply_pheromone_aura()
	var/effect_type
	switch(current_pheromone)
		if("recovery")
			effect_type = /datum/status_effect/xeno_pheromone/recovery
		if("warding")
			effect_type = /datum/status_effect/xeno_pheromone/warding
		if("frenzy")
			effect_type = /datum/status_effect/xeno_pheromone/frenzy
	if(!effect_type)
		return
	for(var/mob/living/carbon/alien/A in GLOB.aliens_list)
		if(QDELETED(A) || A.stat == DEAD || A.z != z)
			continue
		if(get_dist(src, A) > pheromone_range)
			continue
		A.apply_status_effect(effect_type)

/mob/living/carbon/alien/humanoid/queen/proc/stop_pheromone_aura()
	current_pheromone = null
	for(var/mob/living/carbon/alien/A in GLOB.aliens_list)
		if(QDELETED(A))
			continue
		A.remove_status_effect(/datum/status_effect/xeno_pheromone/recovery)
		A.remove_status_effect(/datum/status_effect/xeno_pheromone/warding)
		A.remove_status_effect(/datum/status_effect/xeno_pheromone/frenzy)

/// Refreshes the queen's overlays after the base icon update.
/mob/living/carbon/alien/humanoid/queen/update_icons()
	. = ..()
	if(stat == DEAD)
		return
	if(shriek_wave_overlay)
		add_overlay(shriek_wave_overlay)
	if(tail_swing_overlay)
		add_overlay(tail_swing_overlay)

/mob/living/carbon/alien/humanoid/queen/get_caste_organs()
	. = ..()
	. += list(
		/obj/item/organ/internal/xenos/plasmavessel/queen,
		/obj/item/organ/internal/xenos/eggsac,
		/obj/item/organ/internal/xenos/resinspinner,
		/obj/item/organ/internal/xenos/neurotoxin,
	)

/// Handles queen-specific cleanup on death.
/mob/living/carbon/alien/humanoid/queen/death(gibbed)
	. = ..()
	stop_pheromone_aura()
	if(queen_counted)
		queen_count = max(0, queen_count - 1)
		queen_counted = FALSE
	SSshuttle.remove_hostile_environment(src)
	if(shriek_wave_overlay)
		cut_overlay(shriek_wave_overlay)
		shriek_wave_overlay = null
	if(tail_swing_overlay)
		cut_overlay(tail_swing_overlay)
		tail_swing_overlay = null

/mob/living/carbon/alien/humanoid/queen/can_inject(mob/user, error_msg, target_zone, penetrate_thick, ignore_pierceimmune)
	return FALSE

/mob/living/carbon/alien/humanoid/queen/is_strong()
	return TRUE
