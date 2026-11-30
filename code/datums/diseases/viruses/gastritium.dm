/// Caused by dirty food. Makes you burp out Tritium, sometimes burning hot!
/datum/disease/virus/gastritium
	name = "Гастритий"
	desc = "Если не лечить, может проявиться в виде тяжёлой изжоги от трития."
	form = "Бактерия"
	agent = "Атмобактер Пилори"
	cure_text = /datum/reagent/consumable/drink/milk::name
	cures = list(/datum/reagent/consumable/drink/milk)
	infectable_mobtypes = list(/mob/living/carbon/human)
	severity = DISEASE_SEVERITY_HARMFUL
	/// The chance of burped out tritium to be hot during max stage
	var/tritium_burp_hot_chance = 10

/datum/disease/virus/gastritium/Destroy()
	affected_mob?.remove_body_temperature_change("gastritium")
	return ..()

/datum/disease/virus/gastritium/stage_act(seconds_per_tick)
	. = ..()
	if(!.)
		return

	switch(stage)
		if(2)
			if(SPT_PROB(1, seconds_per_tick))
				affected_mob.emote("burp")
		if(3)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Твой желудок издаёт турбинные звуки..."))
			else if(SPT_PROB(1, seconds_per_tick))
				affected_mob.emote("burp")
		if(4)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Ты начинаешь чувствовать себя как камера сгорания..."))
			else if(SPT_PROB(1, seconds_per_tick))
				tritium_burp()
		if(5)
			if(SPT_PROB(1, seconds_per_tick) && affected_mob.stat < UNCONSCIOUS)
				to_chat(affected_mob, span_warning("Такое чувство, будто ты вот-вот расслоишься..."))
			else if(SPT_PROB(1, seconds_per_tick))
				tritium_burp(hot_chance = TRUE)
	var/change_limit = max(affected_mob.get_body_temp_heat_damage_limit() - 5 - affected_mob.get_body_temp_normal(apply_change = FALSE), 0)
	affected_mob.add_body_temperature_change("gastritium", min(15 * stage, change_limit))


/datum/disease/virus/gastritium/cure(id, need_immunity)
	. = ..()
	affected_mob?.remove_body_temperature_change("gastritium")

/datum/disease/virus/gastritium/proc/tritium_burp(hot_chance = FALSE)
	var/datum/gas_mixture/burp = new
	burp.set_gas(/datum/gas/tritium, MOLES_GAS_VISIBLE)
	burp.set_temperature(affected_mob.bodytemperature)
	if(hot_chance && prob(tritium_burp_hot_chance))
		burp.set_temperature(TRITIUM_MINIMUM_BURN_TEMPERATURE)
		if(affected_mob.stat < UNCONSCIOUS)
			to_chat(affected_mob, span_warning("Твоё горло ощущается горячим!"))
	affected_mob.visible_message("отрыгива[PLUR_ET_YUT(affected_mob)] зелёный газ.", visible_message_flags = EMOTE_MESSAGE)
	astype(affected_mob.loc, /turf)?.blind_release_air(burp)
