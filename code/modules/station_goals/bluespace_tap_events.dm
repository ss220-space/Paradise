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
	var/datum/gas_mixture/air = new()
	var/gas_class = rand(1, 6)
	switch(gas_class)
		if(1)
			air.set_nitrogen(250)
		if(2)
			air.set_oxygen(250)
		if(3)
			air.set_sleeping_agent(200)
		if(4)
			air.set_carbon_dioxide(250)
		if(5)
			air.set_toxins(250)
		if(6)
			air.set_agent_b(250)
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

/datum/bluespace_tap_event/radiation/trigger(obj/machinery/power/bluespace_tap/tap)
	radiation_pulse(tap, max_range = 7, threshold = RAD_EXTREME_INSULATION, chance = 100)
	return "Зафиксирован всплеск радиации класса R-1."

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
