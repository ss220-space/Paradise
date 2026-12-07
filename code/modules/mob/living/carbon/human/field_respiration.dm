// Inspired gas is sampled by atmos. Blood gases advance on the physiology clock.
/mob/living/carbon/human
	var/inspired_breathable_gas = 1
	var/inspired_co2_excess = 0
	var/arterial_saturation = 1
	/// Deviation from normal CO2. Negative values indicate excessive washout.
	var/retained_co2 = 0
	var/respiratory_rate = 16
	var/respiratory_fatigue = 0
	var/last_assisted_breath = -1 MINUTES
	var/assisted_breath_gas = 0
	var/assisted_co2_excess = 0

/mob/living/carbon/human/proc/reset_field_respiration()
	inspired_breathable_gas = initial(inspired_breathable_gas)
	inspired_co2_excess = 0
	arterial_saturation = initial(arterial_saturation)
	retained_co2 = 0
	respiratory_rate = initial(respiratory_rate)
	respiratory_fatigue = 0
	last_assisted_breath = -1 MINUTES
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
	return chest ? chest.chest_ventilation() * (1 - 0.5 * respiratory_fatigue) : 0

/mob/living/carbon/human/proc/field_airway_patency()
	var/obj/item/organ/external/head = get_organ(BODY_ZONE_HEAD)
	var/datum/field_wound/burn/burn = locate() in head?.field_wounds
	if(!burn || burn.grade < 3)
		return 1
	var/restriction = clamp((burn.remaining_impact() - 32) / 60, 0, 1)
	return 1 - restriction * (burn.covered ? 0.5 : 0.93)

/// Relative minute ventilation after accounting for the unproductive part of a shallow breath.
/mob/living/carbon/human/proc/field_ventilation()
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_NO_BREATH) || !field_organ_function(INTERNAL_ORGAN_LUNGS))
		return 0
	var/rate = field_respiratory_rate()
	if(world.time - last_assisted_breath < 6 SECONDS)
		rate = max(rate, 12)
	return rate / 16 * max(0, (field_breath_depth() - 0.08) / 0.92) * field_airway_patency()

/mob/living/carbon/human/proc/advance_respiratory_drive(seconds)
	var/hypoxia = 1 - field_saturation()
	var/demand = 16 + min(12, systemic_pain * 0.12) + 13 * hypoxia + 16 * retained_co2 + 15 * metabolic_acid_load
	demand += 8 * (1 - effective_blood_flow())
	var/work = clamp((demand - 21) / 18, 0, 1) * max(1 - field_breath_depth(), hypoxia, metabolic_acid_load)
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
	if(istype(chest))
		chest.advance_pleural_injury(seconds)
	if(istype(lungs))
		lungs.advance_contusion(seconds)
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		reset_field_respiration()
		return
	advance_respiratory_drive(seconds)
	var/ventilation = field_ventilation()
	var/exchange = istype(lungs) ? lungs.field_gas_exchange() : 0
	var/assisted_fraction = world.time - last_assisted_breath < 6 SECONDS ? clamp(1 - field_respiratory_rate() / 12, 0, 1) : 0
	var/available = inspired_breathable_gas + assisted_fraction * (assisted_breath_gas - inspired_breathable_gas)
	var/ambient_co2 = inspired_co2_excess + assisted_fraction * (assisted_co2_excess - inspired_co2_excess)
	var/target_saturation = available * min(1, ventilation, field_breath_depth() * 1.15) * exchange
	// A new breath changes the direction of the trend, not the entire oxygen reserve.
	var/change = target_saturation > arterial_saturation ? 0.035 * effective_blood_flow() : 0.022
	arterial_saturation += clamp(target_saturation - arterial_saturation, -change * seconds, change * seconds)
	var/target_co2 = clamp(1 - ventilation * exchange * (1 - ambient_co2), -0.45, 1)
	retained_co2 += clamp(target_co2 - retained_co2, -0.025 * seconds, 0.012 * seconds)

/mob/living/carbon/human/proc/field_saturation()
	// Direct oxygen-loss effects (e.g. poisons) can also impair oxygenation.
	return min(arterial_saturation, clamp(1 - getOxyLoss() / 100, 0, 1))

/obj/item/organ/internal/lungs
	var/pulmonary_contusion = 0
	var/contusion_swelling = 0

/obj/item/organ/internal/lungs/proc/advance_contusion(seconds)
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
	pulmonary_contusion = 0
	contusion_swelling = 0
	return ..()

/obj/item/organ/external/chest
	/// Air occupies a fraction of the chest cavity. Blood is stored in actual lost volume units.
	var/pleural_air = 0
	var/pleural_leak = 0
	var/pleural_blood = 0
	var/traps_pleural_air = FALSE

/obj/item/organ/external/chest/proc/record_thoracic_impact(impact, depth, penetrating, silent, forced)
	var/load = depth / max_damage
	var/fresh_load = impact / max_damage
	if(penetrating)
		if(load < 0.20)
			return
		pleural_leak = min(1, pleural_leak + fresh_load * 0.7)
		if(load >= 0.65)
			traps_pleural_air = TRUE
		if(!forced && load >= 0.45)
			worsen_internal_bleeding(load * 3, silent)
		return
	if(load <= 0.15)
		return
	var/obj/item/organ/internal/lungs/lungs = owner.get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(istype(lungs) && !lungs.is_robotic() && !lungs.is_dead())
		var/transmitted = clamp((load - 0.15) / 0.20, 0, 1)
		lungs.pulmonary_contusion = min(1, lungs.pulmonary_contusion + transmitted * fresh_load * 0.8)
	if(!forced && has_fracture() && load >= 0.65)
		pleural_leak = min(1, pleural_leak + fresh_load * 0.8)
		if(load >= 0.85)
			traps_pleural_air = TRUE

/obj/item/organ/external/chest/proc/advance_pleural_injury(seconds)
	if(pleural_leak)
		var/inflow = 0.014 * pleural_leak * (1 - pleural_air)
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
	pleural_air = 0
	pleural_leak = 0
	pleural_blood = 0
	traps_pleural_air = FALSE
	return ..()
