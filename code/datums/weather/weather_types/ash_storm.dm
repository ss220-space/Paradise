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
	immunity_type = TRAIT_ASHSTORM_IMMUNE

	probability = 90
	wind_sign = -1
	barometer_predictable = TRUE

	weather_flags = (WEATHER_MOBS | WEATHER_BAROMETER)
	turf_thunder_chance = THUNDER_CHANCE_VERY_RARE
	thunder_color = "#7a0000"

	var/list/weak_sounds = list()
	var/list/strong_sounds = list()

/datum/weather/particle/ash_storm/proc/is_shuttle_docked(shuttleId, dockId)
	var/obj/docking_port/mobile/M = SSshuttle.getShuttle(shuttleId)
	var/obj/docking_port/stationary/S = M.get_docked()

	return S.id == dockId

/datum/weather/particle/ash_storm/telegraph()
	for(var/area/impacted_area as anything in impacted_areas)
		if(impacted_area.outdoors)
			weak_sounds[impacted_area] = /datum/looping_sound/weak_outside_ashstorm
			strong_sounds[impacted_area] = /datum/looping_sound/active_outside_ashstorm
		else
			weak_sounds[impacted_area] = /datum/looping_sound/weak_inside_ashstorm
			strong_sounds[impacted_area] = /datum/looping_sound/active_inside_ashstorm

	// We modify this list instead of setting it to weak/strong sounds in order to preserve things that hold a reference to it.
	// It's essentially a playlist for a bunch of components that chose what sound to loop based on the area a player is in.
	GLOB.ash_storm_sounds += weak_sounds
	return ..()

/datum/weather/particle/ash_storm/start()
	GLOB.ash_storm_sounds -= weak_sounds
	GLOB.ash_storm_sounds += strong_sounds
	return ..()

/datum/weather/particle/ash_storm/wind_down()
	GLOB.ash_storm_sounds -= strong_sounds
	GLOB.ash_storm_sounds += weak_sounds
	return ..()

/datum/weather/particle/ash_storm/end()
	GLOB.ash_storm_sounds -= weak_sounds
	GLOB.ash_storm_sounds -= strong_sounds
	for(var/turf/simulated/floor/plating/asteroid/basalt/basalt as anything in GLOB.dug_up_basalt)
		if(!(basalt.loc in impacted_areas) || !(basalt.z in impacted_z_levels))
			continue
		basalt.refill_dug()
	return ..()

/datum/weather/particle/ash_storm/recursive_weather_protection_check(atom/to_check)
	. = ..()
	if(. || !ishuman(to_check))
		return
	var/mob/living/carbon/human/human_to_check = to_check
	if(human_to_check.get_main_thermal_protection() >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
		return TRUE

/datum/weather/particle/ash_storm/weather_act_mob(mob/living/victim)
	victim.adjustFireLoss(4)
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
	aesthetic = TRUE

	probability = 10

/particles/weather/ash_storm
	icon = 'icons/effects/particles/smoke.dmi'
	icon_state = list("chill_1" = 4, "chill_2" = 3, "chill_3" = 2)
	position = generator(GEN_BOX, list(-510, -256, 0), list(400, 512, 0))
	grow = list(-0.01, -0.01)
	gravity_y_min = -12
	gravity_y_max = -12
	drift = generator(GEN_BOX, list(-1, -1, 0), list(1, 0, 0))
	friction = 0.3
	min_spawn = 20
	max_spawn = 400
	wind_strength = 16
	spin = generator(GEN_NUM, -5, 5, NORMAL_RAND)

/particles/weather/ash_storm/embers
	icon = 'icons/effects/particles/generic.dmi'
	icon_state = list("dot" = 4, "cross" = 2, "curl" = 1)
	fade = 2 SECONDS
	fadein = 1 SECONDS
	max_spawn = 250
	min_spawn = 50
	color = LIGHT_COLOR_FIRE

/particles/weather/ash_storm/emberfall
	min_spawn = 20
	max_spawn = 200
	wind_strength = 3

/particles/weather/ash_storm/embers/emberfall
	min_spawn = 20
	max_spawn = 200
	wind_strength = 3
