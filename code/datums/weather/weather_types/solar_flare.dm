/datum/weather/solar_flare
	name = "solar flare"
	desc = "Мощный выброс света и тепла от Солнца, затрагивающий всё пространство вокруг станции."

	telegraph_message = null // handled via event announcement

	weather_message = span_userdanger_alt("<i>Началась солнечная вспышка! Найдите укрытие!</i>")
	weather_overlay = "light_ash"
	weather_duration_lower = 5 MINUTES
	weather_duration_upper = 10 MINUTES
	weather_color = COLOR_YELLOW
	weather_sound = 'sound/misc/bloblarm.ogg' // also used by radiation storm and SM
	use_glow = FALSE

	end_duration = 10 // wind_down() does not do anything for this event, so we just trigger end() semi-immediately
	end_message = null
	protected_areas = list()
	immunity_type = TRAIT_SOLARFLARE_IMMUNE

	weather_flags = WEATHER_MOBS

/// Solar arrays sit on the hull outside the station, so the flare has to reach them even though their
/// areas do not inherit from [area_type].
/datum/weather/solar_flare/get_candidate_areas()
	. = ..()
	for(var/area/solar_area as anything in get_areas(/area/station/solars))
		if(!(solar_area.z in impacted_z_levels))
			continue
		. |= solar_area

/// Solar arrays are station areas without an outdoors flag, but the panels themselves stand in the open,
/// so the flare treats them as exposed. Their control rooms live under /area/station/maintenance/solars and
/// are not matched here, which keeps the staff inside safe.
/datum/weather/solar_flare/is_weather_exposed_area(area/checked_area)
	return istype(checked_area, /area/station/solars)

/datum/weather/solar_flare/start()
	..()
	// Solars produce 40x as much power. 240KW becomes 9.6MW. Enough to cause APCs to arc all over the station if >=2 solars are hotwired.
	SSsun.solar_gen_rate = initial(SSsun.solar_gen_rate) * 40

/datum/weather/solar_flare/weather_act_mob(mob/living/target)
	target.adjustFireLoss(1)
	if(prob(10))
		to_chat(target, span_warning("Солнечная вспышка сжигает вас! Ищите укрытие!"))

/datum/weather/solar_flare/end()
	. = ..()
	if(!.)
		return
	GLOB.minor_announcement.announce(
		message = "Солнечная вспышка прошла.",
		new_title = ANNOUNCE_SOLAR_FLARE_RU
	)

/// Ends the temporary 40x increase that happened during the weather event. Also runs when the flare is
/// deleted early, so solars never keep the boosted rate after the weather is gone.
/datum/weather/solar_flare/revert_effects()
	var/default_rate = initial(SSsun.solar_gen_rate)
	if(SSsun.solar_gen_rate == default_rate)
		return
	SSsun.solar_gen_rate = default_rate
