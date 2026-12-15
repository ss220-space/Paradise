//Ash storms happen frequently on lavaland. They heavily obscure vision, and cause high fire damage to anyone caught outside.
/datum/weather/particle/ash_storm
	name = "ash storm"
	desc = "Мощная атмосферная буря поднимает пепел с поверхности планеты, обрушивая его на землю и нанося сильные ожоги незащищённым существам."

	telegraph_message = span_boldwarning_alt("Глухой рокот нарастает вдали, превращаясь в оглушительный рёв. Горизонт застилают мрачные волны пепла. Ищите убежище!")
	telegraph_overlay = "light_ash"

	weather_message = span_userdanger_alt("<i>Раскалённый пепел обжигает кожу! Воздух наполняется гарью — прячьтесь в убежище!</i>")
	weather_duration_lower = 60 SECONDS
	weather_duration_upper = 120 SECONDS
	weather_overlay = "ash_storm"

	end_message = span_boldannounceic_alt("Буря отступила, оставив после себя лишь опалённую тишину. Можно выходить...")
	end_overlay = "light_ash"

	area_type = /area/lavaland/surface/outdoors
	target_trait = ZTRAIT_ASHSTORM
	particle_type = /particles/weather/ash_storm
	emissive_type = /particles/weather/ash_storm/embers
	/// The storm opens on the glowing embers alone; the ash field joins at MAIN_STAGE and runs through the wind-down.
	startup_emissive_only = TRUE
	overlay_planes = list(WEATHER_PLANE)
	immunity_type = TRAIT_ASHSTORM_IMMUNE

	probability = 90
	wind_sign = -1
	barometer_predictable = TRUE

	weather_flags = (WEATHER_MOBS | WEATHER_BAROMETER)
	whitelist_weather_reagents = list(/datum/reagent/ash)

	/// Fire loss per tick, split between body zones by their thermal protection weights.
	var/fire_loss_per_tick = 4
	/// Body zone -> share of the total damage. Shares sum to 1, matching THERMAL_PROTECTION_*.
	var/static/list/thermal_protection_by_zone = list(
		BODY_ZONE_HEAD = THERMAL_PROTECTION_HEAD,
		BODY_ZONE_CHEST = THERMAL_PROTECTION_UPPER_TORSO,
		BODY_ZONE_PRECISE_GROIN = THERMAL_PROTECTION_LOWER_TORSO,
		BODY_ZONE_L_ARM = THERMAL_PROTECTION_ARM_LEFT,
		BODY_ZONE_PRECISE_L_HAND = THERMAL_PROTECTION_HAND_LEFT,
		BODY_ZONE_R_ARM = THERMAL_PROTECTION_ARM_RIGHT,
		BODY_ZONE_PRECISE_R_HAND = THERMAL_PROTECTION_HAND_RIGHT,
		BODY_ZONE_L_LEG = THERMAL_PROTECTION_LEG_LEFT,
		BODY_ZONE_PRECISE_L_FOOT = THERMAL_PROTECTION_FOOT_LEFT,
		BODY_ZONE_R_LEG = THERMAL_PROTECTION_LEG_RIGHT,
		BODY_ZONE_PRECISE_R_FOOT = THERMAL_PROTECTION_FOOT_RIGHT,
	)

	var/list/weak_sounds = list()
	var/list/strong_sounds = list()

/datum/weather/particle/ash_storm/proc/is_shuttle_docked(shuttleId, dockId)
	var/obj/docking_port/mobile/M = SSshuttle.getShuttle(shuttleId)
	var/obj/docking_port/stationary/S = M.get_docked()

	return S.id == dockId

/// Rebuilds the per-area storm playlists. Runs as preparation, so a storm that finds nowhere to happen never
/// adds entries to the shared [GLOB.ash_storm_sounds] that no end() would come back for.
/datum/weather/particle/ash_storm/prepare_weather(list/weather_data)
	rebuild_sound_playlists(get_areas_in_impacted_zlevels())
	GLOB.ash_storm_sounds += weak_sounds
	if(!..(weather_data))
		GLOB.ash_storm_sounds -= weak_sounds
		return FALSE
	return TRUE

/**
 * Refills [weak_sounds] and [strong_sounds] for the given areas, by whether each one is outdoors. Also usable
 * after the storm started, when a shuttle docked and an area needs its ambience brought up to date.
 *
 * The existing lists are mutated in place on purpose: components and start()/wind_down() hold a reference to
 * them, and replacing them would make those references point at a list the shared playlist no longer contains.
 */
/datum/weather/particle/ash_storm/proc/rebuild_sound_playlists(list/areas)
	weak_sounds.Cut()
	strong_sounds.Cut()
	for(var/area/impacted_area as anything in areas)
		if(is_area_shuttle(impacted_area))
			continue
		if(impacted_area.outdoors)
			weak_sounds[impacted_area] = /datum/looping_sound/weak_outside_ashstorm
			strong_sounds[impacted_area] = /datum/looping_sound/active_outside_ashstorm
		else
			weak_sounds[impacted_area] = /datum/looping_sound/weak_inside_ashstorm
			strong_sounds[impacted_area] = /datum/looping_sound/active_inside_ashstorm

/datum/weather/particle/ash_storm/start()
	GLOB.ash_storm_sounds -= weak_sounds
	GLOB.ash_storm_sounds += strong_sounds
	return ..()

/datum/weather/particle/ash_storm/wind_down()
	GLOB.ash_storm_sounds -= strong_sounds
	GLOB.ash_storm_sounds += weak_sounds
	return ..()

/datum/weather/particle/ash_storm/end()
	return ..()

/// Drops the storm's playlists and refills the basalt it dug up. Both are pure world state, so this also
/// runs when the storm is deleted early instead of winding down on its own.
/datum/weather/particle/ash_storm/revert_effects()
	GLOB.ash_storm_sounds -= weak_sounds
	GLOB.ash_storm_sounds -= strong_sounds
	for(var/turf/simulated/floor/plating/asteroid/basalt/basalt as anything in GLOB.dug_up_basalt)
		if(!(basalt.loc in impacted_areas) || !(basalt.z in impacted_z_levels))
			continue
		basalt.refill_dug()

/datum/weather/particle/ash_storm/recursive_weather_protection_check(atom/to_check)
	. = ..()
	if(.)
		return TRUE
	if(ishuman(to_check))
		var/mob/living/carbon/human/human_to_check = to_check
		if(human_to_check.get_main_thermal_protection() >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
			return TRUE
	else if(isborer(to_check))
		var/mob/living/simple_animal/borer/borer = to_check
		if(borer.host?.get_main_thermal_protection() >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
			return TRUE

/datum/weather/particle/ash_storm/weather_act_mob(mob/living/victim)
	// Only living humans benefit from zone armor; mindless roundstart corpses and non-humans take flat damage.
	if(!ishuman(victim) || (!victim.mind && victim.stat == DEAD))
		victim.adjustFireLoss(fire_loss_per_tick)
		return ..()

	var/mob/living/carbon/human/human_victim = victim
	for(var/zone, protection_weight in thermal_protection_by_zone)
		var/armor = min(human_victim.getarmor(zone, FIRE), 100)
		var/damage = (1 - armor / 100) * protection_weight * fire_loss_per_tick
		if(damage > 0)
			human_victim.apply_damage(damage, BURN, zone)
	return ..()

//Emberfalls are the result of an ash storm passing by close to the playable area of lavaland. They have a 10% chance to trigger in place of an ash storm.
/datum/weather/particle/ash_storm/emberfall
	name = "emberfall"
	desc = "Проходящая пепельная буря покрывает землю безвредными угольками."

	weather_message = span_notice_alt("Мягкие угольки опадают вокруг, словно уродливый снег. Кажется, буря обошла вас стороной...")
	weather_overlay = "light_ash"

	end_message = span_notice_alt("Пеплопад ослабевает и прекращается. Ещё один слой затвердевшей сажи ложится на базальт под ногами.")
	end_sound = null
	particle_type = /particles/weather/ash_storm/emberfall
	emissive_type = /particles/weather/ash_storm/embers/emberfall
	/// The emberfall shows both fields from the start, unlike its parent ash storm.
	startup_emissive_only = FALSE
	aesthetic = TRUE

	probability = 10

/particles/weather/ash_storm
	icon = 'icons/effects/particles/smoke.dmi'
	icon_state = list("ash_1" = 1, "ash_2" = 1, "chill_1" = 3, "chill_2" = 3)
	position = generator(GEN_BOX, list(-510, -256, 0), list(400, 512, 0))
	grow = list(-0.01, -0.01)
	gravity_y_min = -4
	gravity_y_max = -9
	drift = generator(GEN_BOX, list(-1, -1, 0), list(1, 0, 0))
	friction = 0.3
	min_spawn = 15
	max_spawn = 120
	wind_strength = 6
	spin = generator(GEN_NUM, -5, 5, NORMAL_RAND)

/particles/weather/ash_storm/embers
	icon = 'icons/effects/particles/generic.dmi'
	icon_state = list("dot" = 4, "cross" = 2, "curl" = 1)
	fade = 2 SECONDS
	fadein = 1 SECONDS
	gravity_y_min = -1
	gravity_y_max = -3
	min_spawn = 25
	max_spawn = 110
	color = LIGHT_COLOR_FIRE

/particles/weather/ash_storm/emberfall
	min_spawn = 30
	max_spawn = 90
	wind_strength = 2

/particles/weather/ash_storm/embers/emberfall
	min_spawn = 20
	max_spawn = 50
	wind_strength = 2
