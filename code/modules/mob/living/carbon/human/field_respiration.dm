// Inspired gas is sampled by atmos. Blood gases advance on the physiology clock.
/mob/living/carbon/human/proc/reset_field_respiration()
	inspired_breathable_gas = initial(inspired_breathable_gas)
	inspired_co2_excess = 0
	arterial_saturation = initial(arterial_saturation)
	retained_co2 = 0
	respiratory_rate = initial(respiratory_rate)
	respiratory_fatigue = 0
	last_assisted_breath = -1 MINUTES
	ventilator_tank_active = FALSE
	assisted_breath_rate = initial(assisted_breath_rate)
	assisted_breath_gas = 0
	assisted_co2_excess = 0

/mob/living/carbon/human/proc/field_respiratory_rate()
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_NO_BREATH) || AmountLoseBreath() || reagents?.has_reagent(/datum/reagent/lexorin))
		return 0
	if(undergoing_cardiac_arrest())
		return 0
	return round(respiratory_rate * min(1, field_organ_function(INTERNAL_ORGAN_LUNGS) / 0.4))

/mob/living/carbon/human/proc/field_breath_depth()
	var/obj/item/organ/external/chest = get_organ(BODY_ZONE_CHEST)
	if(!chest)
		return 0
	var/depth = chest.chest_ventilation()
	// Assisted breaths bypass muscle fatigue, but not a mechanically restricted chest.
	if(world.time - last_assisted_breath < 6 SECONDS && field_respiratory_rate() <= assisted_breath_rate)
		return depth
	return depth * (1 - 0.5 * respiratory_fatigue)

/mob/living/carbon/human/proc/field_airway_patency()
	var/obj/item/organ/external/head = get_organ(BODY_ZONE_HEAD)
	var/datum/field_wound/burn/burn = locate() in head?.field_wounds
	if(!burn || burn.grade < 3)
		return 1
	var/restriction = clamp((burn.remaining_impact() - 32) / 60, 0, 1)
	return 1 - restriction * (burn.covered ? 0.5 : 0.93)

/// Relative minute ventilation after accounting for the unproductive part of a shallow breath.
/mob/living/carbon/human/proc/field_ventilation(depth = null, airway = field_airway_patency())
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_NO_BREATH) || !field_organ_function(INTERNAL_ORGAN_LUNGS))
		return 0
	var/rate = field_respiratory_rate()
	if(world.time - last_assisted_breath < 6 SECONDS)
		rate = max(rate, assisted_breath_rate)
	if(isnull(depth))
		depth = field_breath_depth()
	return rate / 16 * max(0, (depth - 0.08) / 0.92) * airway

/mob/living/carbon/human/proc/field_assisted_fraction()
	if(world.time - last_assisted_breath >= 6 SECONDS || !assisted_breath_rate)
		return 0
	if(ventilator_tank_active)
		return 1
	return clamp(1 - field_respiratory_rate() / assisted_breath_rate, 0, 1)

/// Breathing and medicines share the same gas source, including assisted breaths during apnea.
/mob/living/carbon/human/proc/field_oxygen_ceiling(depth, ventilation, exchange, assisted_fraction)
	var/available = inspired_breathable_gas + assisted_fraction * (assisted_breath_gas - inspired_breathable_gas)
	return available * min(1, ventilation * (assisted_fraction ? 1.3 : 1), depth * 1.15) * exchange

/mob/living/carbon/human/proc/advance_respiratory_drive(seconds, flow)
	var/hypoxia = 1 - field_saturation()
	var/demand = 16 + min(12, systemic_pain * 0.12) + 13 * hypoxia + 16 * retained_co2 + 15 * metabolic_acid_load
	demand += 8 * (1 - flow)
	// Oxygen demand alone cannot exhaust the respiratory muscles during apnea.
	var/work = 0
	if(demand > 21 && field_respiratory_rate())
		work = min(1, (demand - 21) / 18) * max(1 - field_breath_depth(), hypoxia, metabolic_acid_load)
	respiratory_fatigue = clamp(respiratory_fatigue + (work * 0.009 - 0.002) * seconds, 0, 1)
	var/drive = 1 - 0.8 * clamp((retained_co2 - 0.65) / 0.35, 0, 1)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!heart?.beating)
		drive *= heart ? clamp(1 - heart.arrest_seconds / 55, 0, 1) : 0
	var/brain_depression = clamp((getBrainLoss() - 70) / 50, 0, 1)
	var/target_rate = clamp(demand, 6, 40) * drive * (1 - 0.85 * brain_depression) * (1 - 0.65 * respiratory_fatigue)
	respiratory_rate += clamp(target_rate - respiratory_rate, -2 * seconds, 2 * seconds)

/mob/living/carbon/human/proc/process_field_respiration(seconds)
	var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
	var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
	if(istype(chest) && dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		chest.advance_pleural_injury(seconds)
	if(istype(lungs))
		lungs.advance_contusion(seconds)
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		reset_field_respiration()
		return
	var/flow = effective_blood_flow()
	advance_respiratory_drive(seconds, flow)
	var/depth = field_breath_depth()
	var/airway = field_airway_patency()
	var/ventilation = field_ventilation(depth, airway)
	var/exchange = istype(lungs) ? lungs.field_gas_exchange() : 0
	var/assisted_fraction = field_assisted_fraction()
	var/ambient_co2 = inspired_co2_excess + assisted_fraction * (assisted_co2_excess - inspired_co2_excess)
	// A maintained assisted breath supplies the lungs even in apnea. Low flow
	// delays reoxygenation; it does not lower the inspired gas fraction.
	var/target_saturation = field_oxygen_ceiling(depth, ventilation, exchange, assisted_fraction)
	if(assisted_fraction && flow && target_saturation > 0 && getOxyLoss() > 0)
		adjustOxyLoss(-min(getOxyLoss(), 6 * flow * target_saturation * seconds), updating_health = FALSE)
	// Liquid carrier supports oxygenation during its own apnea. It cannot clear CO2,
	// bypass a failed organ or deliver oxygen without circulation.
	if(flow && exchange && reagents?.has_reagent(/datum/reagent/medicine/perfluorodecalin))
		target_saturation = max(target_saturation, 0.65 * exchange)
	// A new breath changes the direction of the trend, not the entire oxygen reserve.
	if(target_saturation < arterial_saturation)
		arterial_saturation = max(target_saturation, arterial_saturation - 0.022 * dna.species.oxy_mod * seconds)
	else if(target_saturation > arterial_saturation)
		arterial_saturation = min(target_saturation, arterial_saturation + (assisted_fraction ? 0.075 : 0.035) * flow * seconds)
	var/target_co2 = clamp(1 - ventilation * exchange * (1 - ambient_co2), -0.45, 1)
	retained_co2 += clamp(target_co2 - retained_co2, -0.025 * seconds, 0.012 * seconds)
	if(stat == CONSCIOUS && istype(lungs) && COOLDOWN_FINISHED(src, laboured_breath))
		show_field_breath_symptoms(lungs, chest, depth, airway)

/obj/item/organ/internal/lungs/proc/has_cough_injury()
	return !is_robotic() && !is_dead() && (pulmonary_contusion >= 0.2 || contusion_swelling >= 0.2 || is_bruised())

/mob/living/carbon/human/proc/field_bloody_cough(obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST), obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS))
	return chest?.has_internal_bleeding() && !chest.vessel_clamp(FALSE) && blood_volume && !HAS_TRAIT(src, TRAIT_NO_BLOOD) && istype(lungs) && lungs.has_cough_injury()

/mob/living/carbon/human/proc/show_field_breath_symptoms(obj/item/organ/internal/lungs/lungs, obj/item/organ/external/chest/chest, depth, airway)
	var/saturation = field_saturation()
	var/distress = saturation < 0.8 || retained_co2 >= 0.45 || depth < 0.55
	if(!distress && airway >= 0.65 && !lungs.has_cough_injury() && lungs.germ_level <= INFECTION_LEVEL_ONE)
		return
	if(!field_respiratory_rate())
		return
	if(airway < 0.65)
		emote("choke")
	else if(field_bloody_cough(chest, lungs))
		// The blood subsystem already accounts for this loss.
		if(emote("cough") && isturf(loc))
			add_splatter_floor(loc, small_drip = TRUE)
	else if(distress)
		emote("gasp")
	else
		emote("cough")
	if(saturation < 0.55)
		if(chest && chest.chest_ventilation() < 0.55)
			to_chat(src, span_userdanger("Вы пытаетесь вдохнуть глубже, но грудная клетка едва движется!"))
		else
			to_chat(src, span_userdanger("Вы судорожно пытаетесь отдышаться. Вам не хватает воздуха!"))
	COOLDOWN_START(src, laboured_breath, 20 SECONDS)
	if(COOLDOWN_TIMELEFT(src, pain_voice) < 4 SECONDS)
		COOLDOWN_START(src, pain_voice, 4 SECONDS)

/mob/living/carbon/human/proc/field_saturation()
	// Direct oxygen-loss effects (e.g. poisons) can also impair oxygenation.
	return min(arterial_saturation, clamp(1 - getOxyLoss() / 100, 0, 1))

/obj/item/organ/internal/lungs/proc/advance_contusion(seconds)
	if(inhaled_pneumalin > 0 && seconds > 0 && !is_robotic() && !is_dead())
		var/consumed = min(inhaled_pneumalin, seconds * 0.10)
		inhaled_pneumalin -= consumed
		pulmonary_contusion = max(0, pulmonary_contusion - consumed * 0.025)
		contusion_swelling = max(0, contusion_swelling - consumed * 0.020)
	if(!pulmonary_contusion && !contusion_swelling)
		return
	contusion_swelling += clamp(pulmonary_contusion - contusion_swelling, -0.001 * seconds, 0.012 * seconds)
	pulmonary_contusion = max(0, pulmonary_contusion - 0.0005 * seconds)

/obj/item/organ/internal/lungs/proc/field_gas_exchange()
	if(is_dead())
		return 0
	var/contused = pulmonary_contusion * 0.4 + contusion_swelling * 0.6
	return (1 - contused) * field_function()

/obj/item/organ/internal/lungs/rejuvenate()
	inhaled_pneumalin = 0
	pulmonary_contusion = 0
	contusion_swelling = 0
	return ..()

/obj/item/organ/external/chest/proc/record_thoracic_impact(impact, depth, penetrating, silent, forced, datum/field_wound/wound)
	// A slash spends most of its force opening the surface. Repeated hits at the same site can reach the ribs.
	if(istype(wound, /datum/field_wound/cut) && !forced)
		var/interior = clamp(depth - max_damage * 0.50, 0, impact)
		if(!interior)
			return
		var/slot = wound.site == 2 ? INTERNAL_ORGAN_HEART : INTERNAL_ORGAN_LUNGS
		damage_field_organ(slot, interior * 0.4)
		if(owner.dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
			pleural_leak = min(1, pleural_leak + interior / max_damage * 0.18)
		if(depth >= max_damage * 0.70)
			worsen_internal_bleeding(1 + interior / max_damage, silent)
		return
	var/load = depth / max_damage
	var/fresh_load = impact / max_damage
	if(!owner.dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		if(penetrating && !forced && load >= 0.45)
			worsen_internal_bleeding(load * 3, silent)
		return
	if(penetrating)
		if(load < 0.20)
			return
		var/opening = fresh_load * 0.7
		var/vessel_injury = load * 3
		if(istype(wound, /datum/field_wound/puncture))
			var/datum/field_wound/puncture/channel = wound
			// Only the part of the channel that reaches the pleura can feed an air leak.
			opening = min(fresh_load, load - 0.15) * 0.7
			channel.external_air_leak = min(1, channel.external_air_leak + opening * 0.65)
			opening *= 0.35
			vessel_injury = 1 + (load - 0.45) * 2
		pleural_leak = min(1, pleural_leak + opening)
		if(load >= 0.65)
			traps_pleural_air = TRUE
		if(!forced && load >= 0.45)
			worsen_internal_bleeding(vessel_injury, silent)
		return
	if(load <= 0.15)
		return
	var/obj/item/organ/internal/lungs/lungs = owner.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(istype(lungs) && !lungs.is_robotic() && !lungs.is_dead())
		var/transmitted = clamp((load - 0.15) / 0.42, 0, 1)
		lungs.pulmonary_contusion = min(1, lungs.pulmonary_contusion + transmitted * fresh_load * 0.8)
	if(!forced && has_fracture() && load >= 0.65)
		pleural_leak = min(1, pleural_leak + fresh_load * 0.8)
		if(load >= 0.85)
			traps_pleural_air = TRUE

/obj/item/organ/external/chest/proc/advance_pleural_injury(seconds)
	if(attached_drain)
		if(!attached_drain.is_connected(src))
			attached_drain.disconnect()
		else
			var/air_out = min(pleural_air, 0.025 * seconds)
			var/blood_out = min(pleural_blood, 1.5 * seconds)
			attached_drain.collected_blood += blood_out
			attached_drain.blood_flow = blood_out / max(seconds, 0.01)
			attached_drain.bubbling = air_out > 0.0001
			pleural_air -= air_out
			pleural_blood -= blood_out
	var/open_leak = pleural_leak
	for(var/datum/field_wound/puncture/channel in field_wounds)
		if(!channel.covered && !channel.closed)
			open_leak += channel.external_air_leak
		channel.external_air_leak = max(0, channel.external_air_leak - seconds * 0.00065)
	if(open_leak)
		var/inflow = 0.014 * min(1, open_leak) * (1 - pleural_air)
		var/outflow = traps_pleural_air ? 0 : 0.007 * pleural_air
		pleural_air = clamp(pleural_air + seconds * (inflow - outflow), 0, 1)
		pleural_leak = max(0, pleural_leak - seconds * 0.001)
	else
		pleural_air = max(0, pleural_air - seconds * 0.0008)
		if(!pleural_air)
			traps_pleural_air = FALSE
	if(pleural_blood && !has_internal_bleeding())
		pleural_blood = max(0, pleural_blood - seconds * 0.02)

/obj/item/organ/external/chest/proc/pleural_compression()
	return clamp(pleural_air + pleural_blood / (BLOOD_VOLUME_NORMAL * 0.40), 0, 1)

/obj/item/organ/external/chest/proc/pneumothorax_tension()
	return traps_pleural_air ? clamp((pleural_air - 0.4) / 0.45, 0, 1) : 0

/obj/item/organ/external/chest/chest_ventilation()
	var/rib_mobility = 1
	if(has_fracture())
		rib_mobility = fracture == FRACTURE_TYPE_CRACK ? 0.85 : 0.62
	return ..() * rib_mobility * (1 - 0.9 * pleural_compression())

/obj/item/organ/external/chest/clear_field_wounds()
	attached_drain?.disconnect()
	pleural_air = 0
	pleural_leak = 0
	pleural_blood = 0
	traps_pleural_air = FALSE
	return ..()

/obj/item/organ/external/chest/remove(mob/living/user, special = ORGAN_MANIPULATION_DEFAULT, ignore_children = FALSE)
	attached_drain?.disconnect()
	return ..()
