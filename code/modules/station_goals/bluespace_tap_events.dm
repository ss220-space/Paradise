/obj/machinery/power/bluespace_tap/proc/run_event(event_type)
	if(!ispath(event_type, /datum/bluespace_tap_event))
		return
	var/datum/bluespace_tap_event/event = new event_type
	var/message = event.trigger(src)
	announce(message)
	log_game("Bluespace harvester event [event.type] at [AREACOORD(src)].")
	qdel(event)

/datum/bluespace_tap_event/proc/trigger(obj/machinery/power/bluespace_tap/tap)
	return

/datum/bluespace_tap_event/gas/trigger(obj/machinery/power/bluespace_tap/tap)
	var/static/list/gas_amounts = list(
		/datum/gas/nitrogen = 250,
		/datum/gas/oxygen = 250,
		/datum/gas/nitrous_oxide = 200,
		/datum/gas/carbon_dioxide = 250,
		/datum/gas/plasma = 250,
		/datum/gas/agent_b = 250,
		/datum/gas/hydrogen = 250,
	)
	var/gas_class = rand(1, length(gas_amounts))
	var/gas_type = gas_amounts[gas_class]
	var/datum/gas_mixture/air = new()
	air.set_gas(gas_type, gas_amounts[gas_type])
	air.set_temperature(T20C)
	var/turf/location = get_turf(tap)
	location.blind_release_air(air)
	return "Обнаружен выброс газа класса G-[gas_class]."

/datum/bluespace_tap_event/dirty/trigger(obj/machinery/power/bluespace_tap/tap)
	tap.dirty = TRUE
	tap.update_icon(UPDATE_OVERLAYS)
	var/reagent = pick(/datum/reagent/carbon, /datum/reagent/consumable/flour, /datum/reagent/blood)
	do_chem_smoke(range = 3, holder = tap, location = get_turf(tap), reagent_type = reagent, reagent_volume = 50)
	playsound(tap, 'sound/effects/smoke.ogg', 50, TRUE)
	return "Сборщик загрязнён. Для возобновления добычи требуется очистка."

#define HARVESTER_RADIATION_ELEMENT /datum/element/radioactive, 7, RAD_EXTREME_INSULATION, 100, 0

/datum/bluespace_tap_event/radiation/trigger(obj/machinery/power/bluespace_tap/tap)
	if(tap.radiation_timer)
		deltimer(tap.radiation_timer)
	else
		tap.AddElement(HARVESTER_RADIATION_ELEMENT)
	tap.radiation_timer = addtimer(CALLBACK(tap, TYPE_PROC_REF(/obj/machinery/power/bluespace_tap, stop_radiation)), 2 MINUTES, TIMER_STOPPABLE)
	tap.add_filter("harvester_rad_glow", 2, list("type" = "outline", "color" = "#39ff1480", "size" = 2))
	addtimer(CALLBACK(tap, TYPE_PROC_REF(/datum, remove_filter), "harvester_rad_glow"), 3 MINUTES, TIMER_UNIQUE | TIMER_OVERRIDE)
	return "Зафиксирован всплеск радиации класса R-1. Сборщик будет излучать радиацию около двух минут."

/obj/machinery/power/bluespace_tap/proc/stop_radiation()
	RemoveElement(HARVESTER_RADIATION_ELEMENT)
	radiation_timer = null

#undef HARVESTER_RADIATION_ELEMENT

/datum/bluespace_tap_event/electric_arc/trigger(obj/machinery/power/bluespace_tap/tap)
	var/list/targets = list()
	for(var/mob/living/target in view(5, tap))
		targets += target
	var/single_target = prob(50)
	if(single_target && length(targets))
		targets = list(pick(targets))
	for(var/mob/living/target as anything in targets)
		target.electrocute_act(rand(5, 25), tap)
		playsound(target, 'sound/effects/eleczap.ogg', 75, TRUE)
		tap.Beam(target, icon_state = "lightning[rand(1, 12)]", icon = 'icons/effects/effects.dmi', time = 0.5 SECONDS)
	return "Зафиксирован электрический разряд класса E-[single_target ? 1 : 2]."
