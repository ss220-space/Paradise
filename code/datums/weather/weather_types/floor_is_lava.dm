//Causes fire damage to anyone not standing on a dense object.
/datum/weather/floor_is_lava
	name = "the floor is lava"
	desc = "Земля превращается в на удивление прохладную лаву, слегка повреждая всё, что находится на поверхности."

	telegraph_message = span_warning_alt("Вы чувствуете, как земля под вами нагревается. Волны жара искажают воздух.")
	telegraph_duration = 150

	weather_message = span_userdanger_alt("Пол — это лава! Забирайся на что-нибудь!")
	weather_duration_lower = 300
	weather_duration_upper = 600
	weather_overlay = "lava"

	end_message = span_danger_alt("Земля остывает и возвращается в своё обычное состояние.")
	end_duration = 0
	use_glow = FALSE

	area_type = /area
	protected_areas = list(/area/space)

	overlay_layer = ABOVE_OPEN_TURF_LAYER //Covers floors only
	overlay_planes = list(FLOOR_PLANE)
	immunity_type = TRAIT_LAVA_IMMUNE

	weather_flags = (WEATHER_MOBS | WEATHER_INDOORS)

/datum/weather/floor_is_lava/can_weather_act_mob(mob/living/mob_to_check)
	if(!mob_to_check.client) //Only sentient people are going along with it!
		return FALSE
	if(mob_to_check.movement_type & MOVETYPES_NOT_TOUCHING_GROUND)
		return FALSE
	. = ..()
	if(!. || issilicon(mob_to_check) || istype(mob_to_check.buckled, /obj/structure/bed))
		return FALSE
	var/turf/mob_turf = get_turf(mob_to_check)
	if(mob_turf.density) //Walls are not floors.
		return FALSE
	for(var/obj/structure/structure_to_check in mob_turf)
		if(structure_to_check.density)
			return FALSE

/datum/weather/floor_is_lava/weather_act_mob(mob/living/target)
	target.adjustFireLoss(3)

/datum/weather/floor_is_lava/fake
	name = "the floor is lava (fake)"
	aesthetic = TRUE
