/datum/weather/particle/rain
	particle_type = /particles/weather/rain
	overlay_planes = list(WEATHER_PLANE)
	name = "rain"
	desc = "Мягкий дождь омывает поверхность планеты, создавая умиротворяющую атмосферу."
	telegraph_message = span_notice_alt("Небо темнеет, первые капли дождя начинают падать...")
	weather_message = span_notice_alt("<i>Дождь льёт как из ведра. Приятное журчание воды наполняет воздух.</i>")
	weather_duration_lower = 60 SECONDS
	weather_duration_upper = 180 SECONDS
	end_message = span_notice_alt("Дождь заканчивается. Последние капли падают на землю.")

	telegraph_overlay = "light_rain"
	weather_overlay = "rain"
	end_overlay = "light_rain"
	use_glow = FALSE
	cleaning = TRUE
	clean_chance = 5

	area_type = /area/planetoid
	target_trait = ZTRAIT_RAIN
	protected_areas = list(
		/area/planetoid/caves,
		/area/planetoid/lazarus,
		/area/planetoid/escape,
		/area/planetoid/lazarus/abandoned_building,
	)

	probability = 50
	lightning_chance = 5
	barometer_predictable = TRUE

	min_severity = 5
	optimal_severity = 85
	severity_variation = 2

	weather_flags = (WEATHER_TURFS | WEATHER_MOBS | WEATHER_BAROMETER)
	whitelist_weather_reagents = list(/datum/reagent/water)

	var/list/weak_sounds = list()
	var/list/strong_sounds = list()

/// Returns the global sound playlist reference for this weather type.
/datum/weather/particle/rain/get_playlist_ref()
	return GLOB.rain_sounds

/// Rebuilds the per-area rain playlists. Runs as preparation, so a rain that finds nowhere to fall never
/// adds entries to the shared [GLOB.rain_sounds] that no end() would come back for.
/datum/weather/particle/rain/prepare_weather(list/weather_data)
	// Mutate in place rather than replacing: start()/wind_down() and the sound components hold these lists.
	weak_sounds.Cut()
	strong_sounds.Cut()
	for(var/area/impacted_area as anything in get_areas_in_impacted_zlevels())
		if(is_area_shuttle(impacted_area))
			continue
		if(impacted_area.outdoors)
			weak_sounds[impacted_area] = /datum/looping_sound/weak_outside_rain
			strong_sounds[impacted_area] = /datum/looping_sound/active_outside_rain
		else
			weak_sounds[impacted_area] = /datum/looping_sound/weak_inside_rain
			strong_sounds[impacted_area] = /datum/looping_sound/active_inside_rain

	// We modify this list instead of setting it to weak/strong sounds in order to preserve things that hold a reference to it.
	GLOB.rain_sounds += weak_sounds
	// Noop when the parent already returned FALSE; a failed preparation must leave the globals alone.
	if(!..(weather_data))
		GLOB.rain_sounds -= weak_sounds
		return FALSE
	return TRUE

/datum/weather/particle/rain/start()
	GLOB.rain_sounds -= weak_sounds
	GLOB.rain_sounds += strong_sounds
	return ..()

/datum/weather/particle/rain/wind_down()
	GLOB.rain_sounds -= strong_sounds
	GLOB.rain_sounds += weak_sounds
	return ..()

/datum/weather/particle/rain/end()
	return ..()

/// Clears both rain playlists. They are shared globals, so a rain deleted early has to let go of them too.
/datum/weather/particle/rain/revert_effects()
	GLOB.rain_sounds -= weak_sounds
	GLOB.rain_sounds -= strong_sounds

/datum/weather/particle/rain/weather_act_mob(mob/living/victim)
	if(!iscarbon(victim))
		return
	var/mob/living/carbon/carbon_target = victim
	carbon_target.water_act(15, weather_temperature, src)

/datum/weather/particle/rain/drizzle
	name = "drizzle"
	desc = "Проходящий дождь задевает планету краем, оставляя лишь лёгкую морось."
	weather_message = span_notice_alt("<i>Морось тихо шепчет по крышам. Похоже, дождь обошёл вас стороной...</i>")
	end_message = span_notice_alt("Морось прекращается. Небо снова проясняется.")
	aesthetic = TRUE
	probability = 10
	optimal_severity = 20
	max_severity = 25
	clean_chance = 1

/datum/weather/particle/rain/acid
	particle_type = /particles/weather/rain/acid
	name = "acid rain"
	desc = "Кислотный дождь пропитывает поверхность планеты едкой жидкостью."
	telegraph_message = span_boldwarning_alt("Небо наливается болезненно-зелёным оттенком. Воздух обжигает горло — немедленно найдите укрытие!")
	weather_message = span_userdanger_alt("<i>Кислотный дождь разъедает кожу! Под крышу!</i>")
	end_message = span_boldannounceic_alt("Кислотный ливень стихает. Можно выходить...")
	weather_color = COLOR_PALE_GREEN_GRAY
	probability = 40

	whitelist_weather_reagents = list(
		/datum/reagent/fluorine = 3,
		/datum/reagent/acid = 2,
	)
	var/burn_per_second = 0.5
	var/acid_reagent_dose = 0.2
	var/static/list/acid_zones = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)

/datum/weather/particle/rain/acid/weather_act_mob(mob/living/victim)
	if(!ishuman(victim))
		return

	var/mob/living/carbon/human/human_target = victim
	var/acid_multiplier = ((100 - min(human_target.getarmor(BODY_ZONE_CHEST, ACID), 100)) / 100) * 6

	for(var/zone in acid_zones)
		var/armor = human_target.getarmor(zone, ACID)
		var/damage = ((100 - min(armor, 100)) / 50) * (burn_per_second / length(acid_zones))
		if(damage > 0)
			human_target.apply_damage(damage, BURN, zone)

	if(human_target.reagents && acid_multiplier > 0)
		human_target.reagents.add_reagent(/datum/reagent/fluorine, acid_reagent_dose * acid_multiplier)

	return ..()

/particles/weather/rain
	icon = 'icons/effects/particles/generic.dmi'
	icon_state = list("dot" = 2, "drop" = 6, "long_drop" = 1)
	color = "#d7ffff"
	position = generator(GEN_BOX, list(-510, -256, 0), list(400, 512, 0))
	grow = list(-0.02, -0.04)
	rotation_max = -25
	drift = generator(GEN_CIRCLE, 0, 1.5)
	friction = 0.2
	min_spawn = 50
	max_spawn = 750
	gravity_x_max = 12
	gravity_y_min = -15
	gravity_y_max = -25
	fade = 0.5 SECONDS
	fadein = 0.2 SECONDS

/particles/weather/rain/acid
	color = "#b7ffc9"
