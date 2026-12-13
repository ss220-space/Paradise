#define TRAUMA_SAFE_DELIVERY 0.55
#define TRAUMA_SYNCOPE_DELIVERY 0.35
#define TRAUMA_WAKE_DELIVERY 0.60
#define TRAUMA_ARREST_DEBT 26
#define TRAUMA_CRACK_RECOVERY 90
#define TRAUMA_FRACTURE_RECOVERY 240
#define TRAUMA_INTERNAL_CLOT_TIME 65
#define TRAUMA_ANOXIA_SECONDS 420
#define TRAUMA_PROLONGED_ARREST 60
#define TRAUMA_CPR_DELIVERY 0.08
#define TRAUMA_RHYTHM_DELIVERY 0.16
#define TRAUMA_CRITICAL_HEART_INJURY 0.85
#define TRAUMA_ORGAN_RECOVERY_PER_MINUTE 1

/mob/living/carbon/human/proc/uses_field_trauma()
	return dna?.species?.supports_field_trauma && (!HAS_TRAIT(src, TRAIT_NO_BLOOD) || dna.species.forced_heartattack) && !HAS_TRAIT(src, TRAIT_NO_INTORGANS) && !HAS_TRAIT(src, TRAIT_I_WANT_BRAINS) && !ischangeling(src)

/// A plasmaman's gas pump can fail, but its output is independent of the blood inventory.
/mob/living/carbon/human/proc/field_circulating_volume()
	return HAS_TRAIT(src, TRAIT_NO_BLOOD) ? BLOOD_VOLUME_NORMAL : blood_volume

/mob/living/carbon/human/proc/field_cryo_suppressed()
	var/cryo_threshold = min(TCRYO, get_body_temp_normal(apply_change = FALSE) - (BODYTEMP_NORMAL - TCRYO))
	return dna.species.coldmod > 0 && bodytemperature < cryo_threshold

/// Only scalar injury state follows genetic transformations; anatomy and native organ properties come from the new species.
/obj/item/organ/proc/field_injury_vars()
	return null

/obj/item/organ/internal/field_injury_vars()
	return list(NAMEOF(src, field_injury_remainder), NAMEOF(src, donor_blood_group), NAMEOF(src, rejection_seconds))

/obj/item/organ/internal/heart/field_injury_vars()
	return ..() + list(NAMEOF(src, beating), NAMEOF(src, field_rhythm), NAMEOF(src, arrest_seconds), NAMEOF(src, resuscitation_seconds))

/obj/item/organ/internal/brain/field_injury_vars()
	return ..() + list(NAMEOF(src, concussion_remaining), NAMEOF(src, concussion_blackout), NAMEOF(src, cerebral_contusion), NAMEOF(src, cerebral_swelling), NAMEOF(src, intracranial_blood))

/obj/item/organ/internal/lungs/field_injury_vars()
	return ..() + list(NAMEOF(src, pulmonary_contusion), NAMEOF(src, contusion_swelling), NAMEOF(src, inhaled_pneumalin))

/obj/item/organ/external/field_injury_vars()
	return list(NAMEOF(src, bleeding_amount), NAMEOF(src, internal_bleed_severity), NAMEOF(src, internal_clot_progress), NAMEOF(src, fracture_recovery), NAMEOF(src, perma_injury), NAMEOF(src, limb_ischemia))

/obj/item/organ/external/chest/field_injury_vars()
	return ..() + list(NAMEOF(src, pleural_air), NAMEOF(src, pleural_leak), NAMEOF(src, pleural_blood), NAMEOF(src, traps_pleural_air))

/obj/item/organ/proc/save_field_injuries()
	var/list/saved = list()
	for(var/key in field_injury_vars())
		saved[key] = vars[key]
	return saved

/obj/item/organ/proc/restore_field_injuries(list/saved)
	for(var/key in field_injury_vars())
		if(key in saved)
			vars[key] = saved[key]

/obj/item/organ/internal/heart/restore_field_injuries(list/saved)
	..()
	update_icon()

/obj/item/organ/internal/brain/restore_field_injuries(list/saved)
	..()
	if(parent_organ_zone != BODY_ZONE_HEAD || HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		intracranial_blood = 0

/obj/item/organ/external/chest/restore_field_injuries(list/saved)
	..()
	if(HAS_TRAIT(owner, TRAIT_NO_BLOOD) || !owner.dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		pleural_blood = 0
	if(!owner.dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		pleural_leak = 0
		pleural_air = 0
		traps_pleural_air = FALSE
		for(var/datum/field_wound/puncture/channel in field_wounds)
			channel.external_air_leak = 0

/obj/item/organ/external/save_field_injuries()
	var/list/saved = ..()
	import_field_wounds()
	saved["wounds"] = field_wounds
	field_wounds = null // Keep the actual wound sites and their dressings alive while the limb is replaced.
	saved["embedded"] = embedded_objects?.Copy()
	remove_all_embedded_objects(owner, clear_alert = FALSE)
	return saved

/obj/item/organ/external/restore_field_injuries(list/saved)
	..()
	field_wounds = saved["wounds"]
	sync_field_wound_bleeding()
	field_wounds_initialized = TRUE
	refresh_wound_estimates()
	update_wound_disability()
	for(var/obj/item/embedded as anything in saved["embedded"])
		add_embedded_object(embedded)
	if(surface_bleeding())
		owner.add_bleeding_bodypart(src)
	update_state()

/mob/living/carbon/human/proc/field_cardiac_filling()
	var/volume_fraction = field_circulating_volume() / BLOOD_VOLUME_NORMAL
	var/filling = clamp((volume_fraction - 0.16) / 0.84, 0, 1)
	var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
	if(istype(chest) && dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		filling *= 1 - 0.45 * clamp((chest.pleural_compression() - 0.5) * 2, 0, 1)
		filling *= 1 - 0.75 * chest.pneumothorax_tension()
	return filling * (1 - 0.60 * burn_shock) / (1 + 2 * traumatic_shock)

/mob/living/carbon/human/proc/field_pulse_strength(rate = null)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart?.beating || heart.is_dead())
		return 0
	if(isnull(rate))
		rate = field_electrical_rate()
	var/stroke = heart.field_function() * (1 - 0.35 * clamp((rate - 145) / 50, 0, 1))
	return field_cardiac_filling() * max(0, stroke) * (1 - 0.30 * metabolic_acid_load)

/mob/living/carbon/human/proc/effective_blood_flow(rate = null)
	if(stat == DEAD)
		return 0
	if(isnull(rate))
		rate = field_electrical_rate()
	var/flow = field_pulse_strength(rate) * min(field_heart_rate(electrical_rate = rate) / 76, 1.3)
	if(cardiac_pump)
		flow = max(flow, 0.95 * field_cardiac_filling())
	else if(world.time - last_compression < 6 SECONDS)
		flow = max(flow, 0.30 * field_cardiac_filling())
	return min(1, flow)

/mob/living/carbon/human/proc/field_perfusion_pressure(flow = null)
	if(isnull(flow))
		flow = effective_blood_flow()
	var/tone = clamp(1 - field_circulating_volume() / BLOOD_VOLUME_NORMAL, 0, 0.4)
	return min(1, flow * (1 + tone * 0.65) * (1 - 0.2 * metabolic_acid_load) * (1 - 0.45 * burn_shock))

/mob/living/carbon/human/proc/oxygen_delivery(flow = null)
	if(isnull(flow))
		flow = effective_blood_flow()
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return flow * field_saturation()
	if(blood_volume <= 0)
		return 0
	var/carrier = clamp(1 - dilution_volume / blood_volume, 0, 1)
	return flow * carrier * field_saturation()

/// The response to fresh loss subsides over tens of seconds once hemostasis is effective.
/mob/living/carbon/human/proc/update_hemorrhage_pulse(lost_volume, seconds)
	if(seconds <= 0)
		return
	var/target_rate_increase = clamp(4 * lost_volume / seconds, 0, 12)
	hemorrhage_tachycardia += clamp(target_rate_increase - hemorrhage_tachycardia, -0.3 * seconds, seconds)

/// Organized electrical complexes per minute. Fibrillation has no countable complexes.
/mob/living/carbon/human/proc/field_electrical_rate(reading = FALSE)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart || heart.is_dead() || (reading && HAS_TRAIT(src, TRAIT_FAKEDEATH)))
		return 0
	if(heart.is_robotic())
		if(!heart.beating)
			return heart.field_rhythm == FIELD_RHYTHM_PEA ? 40 : 0
		return 76
	if(!heart.beating)
		return heart.field_rhythm == FIELD_RHYTHM_PEA ? max(25, 55 - round(heart.arrest_seconds / 2)) : 0
	var/rate = 76 + systemic_pain * 0.5 + min(42, reagents?.get_reagent_amount(/datum/reagent/medicine/adrenaline) * 16)
	rate += hemorrhage_tachycardia + 40 * clamp(1 - field_circulating_volume() / BLOOD_VOLUME_NORMAL, 0, 1)
	var/saturation = field_saturation()
	rate += 16 * (1 - saturation)
	rate += 18 * metabolic_acid_load
	rate += 32 * burn_shock
	if(heart.field_rhythm == FIELD_RHYTHM_ECTOPY)
		rate += 22
	// Late hypoxia can slow an otherwise compensating sinus rhythm.
	rate -= 65 * clamp((0.5 - saturation) * 2, 0, 1) * clamp(cardiac_debt / 18, 0, 1)
	// Compare with the species baseline even when fever has raised the thermoregulatory target.
	var/core_deviation = coretemperature - get_body_temp_normal(apply_change = FALSE)
	if(dna.species.coldmod > 0)
		rate -= clamp(-core_deviation - 8, 0, 45)
	rate += clamp((core_deviation - 1) * 3, 0, 30)
	var/faster = FALSE
	var/slower = FALSE
	for(var/datum/reagent/drug as anything in reagents?.reagent_list)
		if(reading && drug.heart_rate_stop)
			return 0
		faster ||= drug.heart_rate_increase
		slower ||= drug.heart_rate_decrease
	return round(clamp(rate + (faster ? 25 : 0) - (slower ? 25 : 0), 30, 195))

/// Some premature beats fail to create a peripheral pulse.
/mob/living/carbon/human/proc/field_heart_rate(reading = FALSE, electrical_rate = null)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!heart?.beating)
		return 0
	if(isnull(electrical_rate))
		electrical_rate = field_electrical_rate(reading)
	return heart.field_rhythm == FIELD_RHYTHM_ECTOPY ? round(electrical_rate * 0.72) : electrical_rate

/mob/living/carbon/human/get_pulse(method)
	if(!uses_field_trauma())
		return ..()
	if(method == GETPULSE_HAND && HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return "0"
	var/electrical_rate = field_electrical_rate(reading = TRUE)
	var/rate = field_heart_rate(electrical_rate = electrical_rate)
	var/strength = field_pulse_strength(electrical_rate)
	if(strength < 0.07)
		rate = 0
	if(method == GETPULSE_HAND && rate)
		if(strength < 0.10)
			return "не прощупывается"
		if(strength < 0.35)
			return "едва прощупывается"
		rate = round(rate, 5)
		var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
		if(heart.field_rhythm == FIELD_RHYTHM_ECTOPY)
			return "около [rate] уд/мин, с перебоями"
	return num2text(rate)

/mob/living/carbon/human/proc/needs_field_resuscitation()
	if(uses_field_trauma())
		return stat != DEAD && (undergoing_cardiac_arrest() || (stat == UNCONSCIOUS && (oxygen_delivery() < TRAUMA_SAFE_DELIVERY || (!HAS_TRAIT(src, TRAIT_NO_BREATH) && !field_respiratory_rate()))))
	return health <= HEALTH_THRESHOLD_CRIT

/// Some game systems also count legacy hard-crit humans as dead.
/mob/living/carbon/human/proc/counts_as_dead()
	return stat == DEAD || (!uses_field_trauma() && !check_death_method() && health <= HEALTH_THRESHOLD_DEAD)

/// Spontaneous healing and accelerated local metabolism share the same oxygen limits.
/mob/living/carbon/human/proc/wound_recovery_rate()
	return clamp((oxygen_delivery() - 0.25) / (TRAUMA_SAFE_DELIVERY - 0.25), 0, 1)

/mob/living/carbon/human/proc/process_field_trauma(seconds)
	recovering_organs = FALSE
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_GODMODE) || HAS_TRAIT(src, TRAIT_STASIS))
		return
	var/metabolic_seconds = seconds
	var/cold = field_cryo_suppressed()
	if(cold)
		metabolic_seconds *= 0.25
	process_field_respiration(metabolic_seconds)
	var/healing = FALSE
	var/exposed_burn = 0
	var/peripheral_surface = 0
	var/central_surface = 0
	var/central_disruption = 0
	var/recovery_rate
	var/clotting = field_clotting_capacity()
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(part.is_robotic())
			part.update_wound_disability()
			continue
		if(!part.field_wounds_initialized)
			part.import_field_wounds()
		if(!length(part.field_wounds) && !part.has_fracture() && !part.has_internal_bleeding() && !part.assistant_applying_pressure && part.germ_level < INFECTION_LEVEL_ONE / 2)
			continue
		if(length(part.field_wounds))
			if(part.burn_dam)
				exposed_burn += part.exposed_burn_surface()
			// Bound the contribution of each region. An isolated extremity cannot cause systemic
			// collapse through this route, even if the same limb is hit indefinitely.
			var/disruption = part.field_tissue_disruption()
			var/area = part.body_surface_share() * clamp((disruption - 0.25) / 0.60, 0, 1)
			if(part.limb_zone == BODY_ZONE_CHEST || part.limb_zone == BODY_ZONE_PRECISE_GROIN)
				central_surface += area
				central_disruption = max(central_disruption, disruption - 1.10)
			else if(part.limb_zone == BODY_ZONE_HEAD)
				central_surface += area
				// Local swelling and cerebral trauma already account for isolated head wounds.
				central_disruption = max(central_disruption, disruption - 1.4)
			else
				peripheral_surface += area
		if(!cold && !part.is_dead())
			if(isnull(recovery_rate))
				// Use circulation at the start of this step for every region, independent of iteration order.
				recovery_rate = wound_recovery_rate()
			var/previous_estimate = part.brute_dam + part.burn_dam
			part.recover_field_injuries(seconds, clotting, recovery_rate)
			healing ||= previous_estimate != part.brute_dam + part.burn_dam
	// One badly hurt extremity contributes little to shock, even alongside a torso bruise.
	// Only extensive peripheral injury reaches full weight. Without a central injury,
	// bleeding can still impair circulation, but the wounds themselves cannot.
	var/combined_surface = central_surface + peripheral_surface * min(1, peripheral_surface / 40)
	var/polytrauma = max(0, (combined_surface - 30) / 14) * min(1, central_surface / 12)
	// Compensation is most effective near the onset of shock and exhausted
	// by extensive destruction. It buys no fixed grace period.
	var/strain = max(central_disruption, polytrauma)
	traumatic_shock = min(6, strain * min(1, 0.40 + 0.60 * strain))
	if(healing)
		updatehealth("wound recovery")
	var/pain_changed_consciousness = process_systemic_pain(total_wound_pain(), metabolic_seconds)

	var/flow = effective_blood_flow()
	var/metabolites = process_field_toxins(metabolic_seconds, flow)
	var/organ_exposure = clamp((metabolites - 5) / 75, 0, 1.5) * flow
	var/poisoning = clamp((metabolites - 55) / 90, 0, 1.5)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(poisoning && heart && !heart.is_robotic() && !heart.is_dead())
		heart.apply_field_organ_injury(poisoning * flow * 0.35 * metabolic_seconds)
		flow = effective_blood_flow()
	if(getCloneLoss() > 60)
		adjustBrainLoss(min(0.5, (getCloneLoss() - 60) / 160) * metabolic_seconds, updating_health = FALSE)
	var/delivery = oxygen_delivery(flow)
	var/burn_target = clamp((exposed_burn - 28) / 120, 0, 0.6)
	burn_shock += clamp(burn_target - burn_shock, -0.012 * metabolic_seconds, 0.05 * metabolic_seconds)
	process_field_metabolism(metabolic_seconds, delivery)
	if(heart && !heart.is_dead())
		advance_field_rhythm(heart, metabolic_seconds, delivery, poisoning)
		delivery = oxygen_delivery()
	sync_field_arrest()
	// Uncomplicated anoxia keeps its seven-minute course. Shock makes already ischemic
	// tissue less tolerant of oxygen loss. Restoring delivery stops this damage entirely.
	var/volume_deficit = max(0, 1 - field_circulating_volume() / BLOOD_VOLUME_BAD)
	// The initial stress response saturates. Extensive destruction adds a steeper penalty.
	var/tissue_stress = min(1, 3 * traumatic_shock) + 0.65 * traumatic_shock * traumatic_shock
	var/ischemic_seconds = metabolic_seconds * (1 + max(3 * volume_deficit, tissue_stress, 3 * burn_shock))
	// Stasis protects tissue, not circulation. The monitor, CPR and respiratory drive still use actual delivery.
	var/in_stasis = istype(buckled, /obj/structure/bed/medical_stasis)
	if((!in_stasis && delivery < TRAUMA_SAFE_DELIVERY) || organ_exposure)
		var/ischemia = in_stasis ? 0 : max(0, 1 - delivery / TRAUMA_SAFE_DELIVERY)
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			if(organ.slot == INTERNAL_ORGAN_BRAIN || !dna.species.has_organ[organ.slot] || organ.is_robotic() || organ.is_dead())
				continue
			var/dose = ischemia * ischemic_seconds * 40 / TRAUMA_ANOXIA_SECONDS
			if(organ.slot == INTERNAL_ORGAN_LIVER)
				dose += 0.2 * organ_exposure * metabolic_seconds
			else if(organ.slot == INTERNAL_ORGAN_KIDNEYS)
				dose += 0.1 * organ_exposure * metabolic_seconds
			organ.apply_field_organ_injury(dose)
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	brain?.advance_cerebral_swelling(metabolic_seconds)
	var/brain_delivery = delivery * (1 - 0.90 * brain?.cerebral_swelling) * (1 - 0.95 * min(1, brain?.intracranial_blood / 18))
	brain_delivery *= 1 - 0.12 * clamp((-retained_co2 - 0.20) / 0.25, 0, 1)
	// A running pump cannot compensate for prolonged failure to clear metabolic waste.
	if(brain && !brain.is_robotic())
		brain_delivery *= 1 - 0.85 * clamp((metabolic_acid_load - 0.5) * 2, 0, 1)
	if(brain_delivery < TRAUMA_SAFE_DELIVERY)
		if(!in_stasis && brain && world.time >= brain.hypoxia_protected_until)
			brain.apply_field_organ_injury((1 - brain_delivery / TRAUMA_SAFE_DELIVERY) * ischemic_seconds * 120 / TRAUMA_ANOXIA_SECONDS)
	else if(!cold && !organ_exposure && brain_delivery >= TRAUMA_WAKE_DELIVERY)
		recovering_organs = recover_field_organs(metabolic_seconds, heart)
	if(stat == DEAD)
		return
	var/was_unconscious = perfusion_unconscious
	if(brain_delivery < TRAUMA_SYNCOPE_DELIVERY)
		low_delivery_seconds = min(8, low_delivery_seconds + seconds)
		if(low_delivery_seconds >= 8)
			perfusion_unconscious = TRUE
	else
		low_delivery_seconds = 0
	if(brain_delivery > TRAUMA_WAKE_DELIVERY)
		recovery_seconds = min(10, recovery_seconds + seconds)
		if(recovery_seconds >= 10)
			perfusion_unconscious = FALSE
	else
		recovery_seconds = 0
	var/blackout_ended = brain?.recover_concussion(metabolic_seconds, brain_delivery >= TRAUMA_SAFE_DELIVERY)
	if(was_unconscious != perfusion_unconscious || pain_changed_consciousness || blackout_ended || getBrainLoss() >= 100)
		update_stat("field trauma")
	if(stat != CONSCIOUS)
		set_presyncope(0)
	else if(low_delivery_seconds >= 4)
		set_presyncope(2)
	else if(brain_delivery < TRAUMA_SAFE_DELIVERY)
		set_presyncope(1)
	else if(recovery_seconds >= 4)
		set_presyncope(0)
	if(last_weightbearing_step >= 0)
		update_field_gait()
	update_field_oxygen_overlay(brain_delivery)
	med_hud_set_health()
	med_hud_set_status()

/// Stability depends on current circulation, not consciousness or the amount
/// of old brain damage. Never regenerate a failed, infected or rejecting graft.
/mob/living/carbon/human/proc/recover_field_organs(seconds, obj/item/organ/internal/heart/heart)
	if(seconds <= 0 || !heart?.beating || cardiac_pump || cardiac_debt || bleed_rate > 0 || traumatic_shock || burn_shock > 0.05 || metabolic_acid_load > 0.25)
		return FALSE
	if(nutrition <= NUTRITION_LEVEL_STARVING && !HAS_TRAIT(src, TRAIT_NO_HUNGER))
		return FALSE
	for(var/obj/item/organ/external/part as anything in bleeding_bodyparts)
		if(part.has_internal_bleeding() && !part.vessel_clamp(FALSE) && !part.tourniquet)
			return FALSE
	// heal_internal_damage keeps fractional amounts. At a two-second tick
	// rounding to DAMAGE_PRECISION would discard the whole recovery.
	var/amount = TRAUMA_ORGAN_RECOVERY_PER_MINUTE * seconds / 60
	var/healing = FALSE
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(organ.damage <= 0 || organ.damage >= organ.max_damage || !dna.species.has_organ[organ.slot] || organ.is_robotic() || organ.is_dead() || organ.is_rejecting() || organ.germ_level >= INFECTION_LEVEL_ONE)
			continue
		if(organ.slot == INTERNAL_ORGAN_BRAIN)
			var/obj/item/organ/internal/brain/brain = organ
			if(brain.intracranial_blood || brain.cerebral_swelling)
				continue
		organ.heal_internal_damage(organ.damage < amount + 0.0001 ? organ.damage : amount)
		healing = TRUE
	return healing

/obj/item/organ/internal/proc/apply_field_organ_injury(amount)
	if(amount <= 0)
		return
	field_injury_remainder += amount
	var/dose = round(field_injury_remainder, DAMAGE_PRECISION)
	if(dose <= 0)
		return
	field_injury_remainder -= dose
	if(slot == INTERNAL_ORGAN_BRAIN)
		owner.adjustBrainLoss(dose, updating_health = FALSE, forced = TRUE)
	else
		internal_receive_damage(dose, silent = TRUE)

/obj/item/organ/internal/rejuvenate()
	field_injury_remainder = 0
	return ..()

/obj/item/organ/internal/proc/field_function()
	if(is_dead())
		return 0
	var/injury = damage / max_damage
	if(is_robotic() && owner?.uses_field_trauma())
		return clamp((PROSTHETIC_FAILURE - injury) / (PROSTHETIC_FAILURE - CYBER_ORGAN_RESERVE), 0, 1)
	return clamp(1 - injury - max(0, injury - 0.5) * 0.65, 0, 1)

/mob/living/carbon/human/proc/field_organ_function(slot)
	var/obj/item/organ/internal/organ = get_organ_slot(slot)
	return organ ? organ.field_function() : 0

/// Species without discrete kidneys clear waste through their liver or through the tissues themselves.
/mob/living/carbon/human/proc/field_filtration()
	if(dna.species.has_organ[INTERNAL_ORGAN_KIDNEYS])
		return field_organ_function(INTERNAL_ORGAN_KIDNEYS)
	return field_clotting_capacity()

/// Mean circulating dose over this physiology step. Clearance and injury share one clock.
/mob/living/carbon/human/proc/process_field_toxins(seconds, flow)
	var/amount = reagents.get_reagent_amount(/datum/reagent/toxic_metabolites)
	if(!amount || seconds <= 0)
		return 0
	if(amount >= TOX_VOMIT_REQUIRED_TOXLOSS && !has_status_effect(STATUS_EFFECT_VOMIT))
		apply_status_effect(STATUS_EFFECT_VOMIT)
	if(!flow || HAS_TRAIT(src, TRAIT_BLOCK_METABOLIZE))
		return amount
	var/obj/item/organ/internal/liver/liver = get_organ_slot(INTERNAL_ORGAN_LIVER)
	var/liver_clearance = istype(liver) ? max(0, -liver.toxin_healing) * 2 * liver.field_function() : 0
	if(!liver && !dna.species.has_organ[INTERNAL_ORGAN_LIVER])
		liver_clearance = -2 * /obj/item/organ/internal/liver::toxin_healing
	var/rate = (liver_clearance + 0.1 * field_filtration()) * flow * metabolism_efficiency
	if(rate <= 0)
		return amount
	var/exposed_seconds = min(seconds, amount / rate)
	var/cleared = min(amount, rate * seconds)
	reagents.remove_reagent(/datum/reagent/toxic_metabolites, cleared, safety = TRUE)
	return (amount - cleared * 0.5) * exposed_seconds / seconds

/mob/living/carbon/human/proc/process_field_metabolism(seconds, delivery)
	var/filtration = field_filtration()
	var/liver_function = field_clotting_capacity()
	var/ischemia = clamp(1 - delivery / TRAUMA_SAFE_DELIVERY, 0, 1)
	var/acid_production = 0.006 * ischemia + 0.005 * (1 - filtration) + 0.002 * (1 - liver_function)
	var/clearance = 0.010 * filtration * (0.5 + 0.5 * liver_function) * clamp(delivery, 0, 1)
	// Pump-assisted clearance requires actual oxygen delivery.
	// No clearing in anoxia, exsanguination or with a completely obstructed chest.
	if(cardiac_pump)
		clearance += 0.026 * clamp((delivery - 0.15) / 0.50, 0, 1)
	metabolic_acid_load = clamp(metabolic_acid_load + seconds * (acid_production - clearance), 0, 1)

/mob/living/carbon/human/proc/advance_field_rhythm(obj/item/organ/internal/heart/heart, seconds, delivery, poisoning)
	if(heart.is_robotic())
		cardiac_warning_stage = 0
		cardiac_debt = 0
		if(!heart.field_function())
			if(heart.beating || heart.field_rhythm != FIELD_RHYTHM_ASYSTOLE)
				heart.Stop()
		else if(heart.beating && field_circulating_volume() <= BLOOD_VOLUME_SURVIVE)
			heart.Stop(FIELD_RHYTHM_PEA)
		else if(!heart.beating && heart.field_rhythm == FIELD_RHYTHM_PEA && field_circulating_volume() > BLOOD_VOLUME_BAD)
			heart.Restart()
		else if(!heart.beating && field_circulating_volume() > BLOOD_VOLUME_SURVIVE && world.time - last_compression < 6 SECONDS)
			heart.resuscitation_seconds += seconds
			if(heart.resuscitation_seconds >= 8)
				heart.Restart()
		else
			heart.resuscitation_seconds = 0
		if(!heart.beating)
			heart.arrest_seconds += seconds
		return
	if(!heart.beating)
		cardiac_warning_stage = 0
		heart.arrest_seconds += seconds
		var/compressions = cardiac_pump || world.time - last_compression < 6 SECONDS
		// Epinephrine only augments effective support, including preparation for defibrillation in VF.
		if(compressions && delivery >= TRAUMA_CPR_DELIVERY)
			var/datum/reagent/medicine/epinephrine/epi = reagents?.has_reagent(/datum/reagent/medicine/epinephrine, 1)
			heart.resuscitation_seconds += seconds * (epi && epi.volume < epi.overdose_threshold ? 1.5 : 1)
		else if(compressions || world.time - last_compression >= 10 SECONDS)
			heart.resuscitation_seconds = 0
		var/required_support = heart.arrest_seconds >= TRAUMA_PROLONGED_ARREST ? 20 : 8
		if(compressions && heart.resuscitation_seconds >= required_support && heart.field_rhythm != FIELD_RHYTHM_FIBRILLATION && delivery >= TRAUMA_RHYTHM_DELIVERY && metabolic_acid_load < 0.8 && heart.damage < heart.max_damage * TRAUMA_CRITICAL_HEART_INJURY && poisoning < 0.6)
			if(set_heartattack(FALSE))
				return
		if(heart.field_rhythm != FIELD_RHYTHM_ASYSTOLE && heart.arrest_seconds >= 55 && delivery < 0.10)
			heart.Stop(FIELD_RHYTHM_ASYSTOLE)
		return
	var/pump_injury = clamp((heart.damage / heart.max_damage - 0.45) * 2, 0, 1)
	var/metabolic_strain = clamp((metabolic_acid_load - 0.45) * 2, 0, 1)
	if(cardiac_pump)
		metabolic_strain *= 1 - clamp(delivery / TRAUMA_SAFE_DELIVERY, 0, 1)
	var/instability = max(pump_injury, metabolic_strain, poisoning)
	// A small supply deficit is tolerable; profound hypoxia exhausts reserve at the original rate.
	var/deficit = max(0, 1 - delivery / TRAUMA_SAFE_DELIVERY)
	var/oxygen_strain = max(0, (deficit * deficit - 0.015) / 0.985)
	// Myocardial injury can cause ectopy before it can drive arrest on its own.
	var/pump_strain = clamp((heart.damage / heart.max_damage - 0.60) / 0.25, 0, 1)
	var/shock_strain = min(2, 0.5 * traumatic_shock * traumatic_shock * deficit)
	var/strain = max(oxygen_strain, shock_strain, pump_strain * pump_strain, metabolic_strain, poisoning, burn_shock)
	// A badly damaged but still viable heart deteriorates over several biological ticks.
	if(heart.damage >= heart.max_damage * TRAUMA_CRITICAL_HEART_INJURY)
		strain = max(strain, TRAUMA_ARREST_DEBT / 8)
	else if(strain > 0 && delivery >= TRAUMA_RHYTHM_DELIVERY && reagents?.has_reagent(/datum/reagent/medicine/corazone, 1))
		strain *= 0.7
	if(strain > 0)
		cardiac_debt += strain * seconds
	else
		cardiac_debt = max(0, cardiac_debt - 2 * seconds)
	if(instability >= 0.25 && cardiac_debt >= 5)
		heart.field_rhythm = FIELD_RHYTHM_ECTOPY
	else if(cardiac_debt < 2)
		heart.field_rhythm = FIELD_RHYTHM_SINUS
	update_cardiac_warning(heart)
	if(field_circulating_volume() <= BLOOD_VOLUME_SURVIVE || cardiac_debt >= TRAUMA_ARREST_DEBT)
		var/shockable = field_cardiac_filling() >= 0.4 && instability >= 0.25
		heart.Stop(shockable ? FIELD_RHYTHM_FIBRILLATION : FIELD_RHYTHM_PEA)
		pulse = PULSE_NONE

/// Warn once per stage. Recovery needs a margin so a borderline patient does not spam the room.
/mob/living/carbon/human/proc/update_cardiac_warning(obj/item/organ/internal/heart/heart)
	var/volume = field_circulating_volume()
	var/injury = heart.damage / heart.max_damage
	var/stage = 0
	if(cardiac_debt >= TRAUMA_ARREST_DEBT * 0.75 || volume <= (BLOOD_VOLUME_BAD + BLOOD_VOLUME_SURVIVE) / 2 || injury >= 0.80)
		stage = 2
	else if(cardiac_debt >= 8 || volume <= BLOOD_VOLUME_BAD || injury >= 0.65)
		stage = 1
	else if(cardiac_debt < 4 && volume > BLOOD_VOLUME_BAD * 1.08 && injury < 0.60)
		cardiac_warning_stage = 0
	if(stage <= cardiac_warning_stage)
		return
	cardiac_warning_stage = stage
	if(stat == CONSCIOUS)
		if(stage == 1)
			to_chat(src, span_warning("Сердце тяжело колотится. На миг вам кажется, что оно пропустило удар."))
		else
			to_chat(src, span_userdanger("Сердце бьётся с перебоями. Вас резко охватывает слабость."))
	if(stage == 2)
		visible_message(span_warning("[src] внезапно обмякает на мгновение."), ignored_mobs = src)

/mob/living/carbon/human/proc/field_auscultation(zone = BODY_ZONE_CHEST)
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return "Сердечные тоны и дыхательные шумы отсутствуют."
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	var/obj/item/organ/internal/heart/native_heart = dna.species.has_organ[INTERNAL_ORGAN_HEART]
	var/list/sounds = list()
	if(zone == (heart ? heart.parent_organ_zone : initial(native_heart.parent_organ_zone)))
		if(heart?.is_robotic())
			if(heart.beating)
				sounds += field_pulse_strength() < 0.35 ? "Слышны щелчки привода, пульсация слабая." : "Слышны ровные щелчки сердечного насоса."
			else
				sounds += heart.field_rhythm == FIELD_RHYTHM_PEA ? "Насос гудит вхолостую." : "Сердечный насос не слышен."
		else if(!field_heart_rate(reading = TRUE))
			sounds += "Самостоятельные сердечные тоны не выслушиваются."
		else if(heart.field_rhythm == FIELD_RHYTHM_ECTOPY)
			sounds += "Тоны разной громкости, слышны внеочередные сокращения и паузы."
		else
			sounds += field_pulse_strength() < 0.35 ? "Сердечные тоны слабые, ритмичные." : "Сердечные тоны ритмичные."
	if(zone != BODY_ZONE_CHEST || !dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		return length(sounds) ? sounds.Join(" ") : "Здесь сердечные тоны и дыхательные шумы не выслушиваются."
	if(!field_ventilation() || !field_organ_function(INTERNAL_ORGAN_LUNGS))
		sounds += "Дыхательные шумы отсутствуют."
	else if(field_airway_patency() < 0.7)
		sounds += "Вдох шумный, со свистом."
	else if(field_breath_depth() < 0.75)
		sounds += "Дыхание поверхностное, шумы ослаблены."
	else
		sounds += field_respiratory_rate() > 20 ? "Слышно частое дыхание." : "Дыхание прослушивается."
	return sounds.Join(" ")

/// Both medical defibrillators analyze the same circulation before discharging.
/mob/living/carbon/human/proc/field_defib_refusal()
	if(field_brain_dead())
		return "Нет активности мозга. Требуется нейрохирургическое восстановление."
	if(stat == DEAD)
		return "Жизнеспособная активность отсутствует."
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!heart || heart.is_dead())
		return "Жизнеспособная сердечная мышца не обнаружена."
	if(heart.is_robotic())
		return "[field_rhythm_description()]. Разряд не показан."
	if(heart.beating)
		return "[field_rhythm_description()]. Разряд не показан."

/// Both units can pace an arrested organic heart. A failed discharge still uses a charge.
/mob/living/carbon/human/proc/field_defib_blocker(portable = FALSE)
	var/refusal = field_defib_refusal()
	if(refusal)
		return refusal
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(heart.damage >= heart.max_damage * TRAUMA_CRITICAL_HEART_INJURY)
		return "Пульс не восстановлен. Миокард слишком повреждён."
	if(field_circulating_volume() < BLOOD_VOLUME_BAD)
		return "Пульс не восстановлен. Восстановите объём крови."
	if(field_cardiac_filling() < 0.35)
		return "Пульс не восстановлен. Сердце плохо наполняется. Проверьте грудную клетку и признаки шока."
	var/minimum = portable ? 0.50 : 0.30
	if(field_saturation() < minimum)
		var/reason = cardiac_pump ? "Насос работает, продолжайте вентиляцию" : "Продолжайте СЛР и вентиляцию"
		if(!field_organ_function(INTERNAL_ORGAN_LUNGS))
			reason = "Лёгкие не работают"
		else if(world.time - last_assisted_breath >= 6 SECONDS)
			reason = "Нет вспомогательных вдохов"
		else if(!assisted_breath_gas)
			reason = "Газ не подходит пациенту"
		else if(field_ventilation() < 0.35)
			reason = "Недостаточная вентиляция. Проверьте грудную клетку и дыхательные пути"
		else if(!effective_blood_flow())
			reason = cardiac_pump ? "Насос работает без притока крови" : "Вентиляция есть, кровотока нет. Нужны компрессии"
		return "[reason]. Насыщение [round(100 * field_saturation())]% из необходимых [minimum * 100]%."
	if(oxygen_delivery(flow = 1) < 0.30)
		return "Пульс не восстановлен. Кровь слишком разбавлена, требуется переливание."
	if(heart.arrest_seconds >= TRAUMA_PROLONGED_ARREST)
		var/required_support = portable ? 12 : 6
		if(!cardiac_pump && world.time - last_compression >= 10 SECONDS)
			return "После длительной остановки нужны СЛР и вентиляция. Возобновите компрессии."
		if(heart.resuscitation_seconds < required_support)
			var/progress = floor(100 * heart.resuscitation_seconds / required_support)
			if(!cardiac_pump && world.time - last_compression >= 6 SECONDS)
				return "Возобновите компрессии. Подготовка к разряду [progress]%."
			var/delivery = oxygen_delivery()
			if(delivery < TRAUMA_CPR_DELIVERY)
				return "СЛР пока неэффективна. Доставка кислорода [round(100 * delivery, 0.1)]% из необходимых [100 * TRAUMA_CPR_DELIVERY]%. Проверьте вентиляцию, кровопотерю и сдавление грудной клетки."
			if(cardiac_pump)
				return "Насос поддерживает кровоток. Подготовка к разряду [progress]%."
			return "Продолжайте компрессии и вентиляцию. Подготовка к разряду [progress]%."

/mob/living/carbon/human/proc/attempt_field_defib(portable = FALSE)
	var/reason = field_defib_blocker(portable)
	if(reason)
		return reason
	if(!set_heartattack(FALSE))
		return "Ритм не восстановлен."

/// Explain the same modifiers that actually contribute to the displayed sinus rate.
/mob/living/carbon/human/proc/field_cardiac_guidance()
	if(HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return
	var/advice = field_rhythm_guidance()
	if(!cardiac_pump)
		return advice
	var/list/status = list(cardiac_pump.readout())
	if(advice)
		status += advice
	if(field_organ_function(INTERNAL_ORGAN_HEART) < 0.7 || field_organ_function(INTERNAL_ORGAN_LUNGS) < 0.7)
		status += "Проверьте сердце и лёгкие до отключения насоса."
	return status.Join(" ")

/mob/living/carbon/human/proc/field_rhythm_guidance()
	if(undergoing_cardiac_arrest())
		var/reason = field_defib_blocker()
		if(reason)
			return reason
		var/portable = field_defib_blocker(TRUE)
		return portable ? "Можно использовать обычный дефибриллятор. Карманный пока не готов. [portable]" : "Условия для дефибрилляции выполнены."
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!heart?.beating || heart.field_rhythm != FIELD_RHYTHM_SINUS || field_electrical_rate(TRUE) <= 100)
		return
	var/list/causes = list()
	if(systemic_pain > 4)
		causes += "боль"
	if(reagents?.get_reagent_amount(/datum/reagent/medicine/adrenaline) > 0.1)
		causes += "адреналин"
	if(hemorrhage_tachycardia > 1)
		causes += "недавняя кровопотеря"
	if(field_circulating_volume() < BLOOD_VOLUME_NORMAL * 0.95)
		causes += "низкий объём крови"
	if(field_saturation() < 0.94)
		causes += "нехватка кислорода"
	if(metabolic_acid_load > 0.08)
		causes += "ацидоз"
	if(burn_shock > 0.05)
		causes += "ожоговый шок"
	if(coretemperature > get_body_temp_normal(apply_change = FALSE) + 1)
		causes += "перегрев"
	for(var/datum/reagent/drug as anything in reagents?.reagent_list)
		if(drug.heart_rate_increase)
			causes += "стимулятор"
			break
	if(length(causes))
		return "Факторы учащённого пульса — [causes.Join(", ")]. Устраните причины и проверьте ритм повторно. Разряд не показан."

/mob/living/carbon/human/proc/field_rhythm_description()
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart || heart.is_dead() || HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return "Электрическая активность отсутствует"
	if(heart.is_robotic())
		if(!heart.field_function())
			return "Отказ сердечного насоса"
		if(heart.field_rhythm == FIELD_RHYTHM_PEA)
			return "Холостой ход сердечного насоса"
		return heart.beating ? "Ритм сердечного насоса" : "Сердечный насос остановлен"
	switch(heart.field_rhythm)
		if(FIELD_RHYTHM_PEA)
			return "Электрическая активность без пульса"
		if(FIELD_RHYTHM_FIBRILLATION)
			return "Фибрилляция желудочков"
		if(FIELD_RHYTHM_ASYSTOLE)
			return "Асистолия"
		if(FIELD_RHYTHM_ECTOPY)
			return "Частая экстрасистолия"
	var/rate = field_electrical_rate(reading = TRUE)
	if(rate < 60)
		return "Синусовая брадикардия"
	if(rate > 100)
		return "Синусовая тахикардия"
	return "Синусовый ритм"

/// Release the hand as soon as either actor breaks contact, even if the
/// blood subsystem no longer processes the wound (clot, dressing, stasis).
/obj/item/organ/external/proc/begin_assisted_pressure(mob/living/carbon/human/helper)
	assistant_applying_pressure = WEAKREF(helper)
	RegisterSignal(helper, COMSIG_MOVABLE_MOVED, PROC_REF(check_pressure_contact))
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(check_pressure_contact))
	RegisterSignals(helper, list(COMSIG_MOB_LOGOUT, COMSIG_QDELETING), PROC_REF(clear_assisted_pressure))

/obj/item/organ/external/proc/check_pressure_contact()
	SIGNAL_HANDLER
	var/mob/living/carbon/human/helper = assistant_applying_pressure?.resolve()
	if(!helper || !owner || !helper.Adjacent(owner) || !owner.IsReachableBy(helper))
		clear_assisted_pressure()

/obj/item/organ/external/proc/clear_assisted_pressure()
	SIGNAL_HANDLER
	if(!assistant_applying_pressure)
		return
	var/mob/living/carbon/human/helper = assistant_applying_pressure.resolve()
	assistant_applying_pressure = null
	if(owner)
		UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	if(!helper)
		return
	UnregisterSignal(helper, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_LOGOUT, COMSIG_QDELETING))
	if(helper.left_hand_bleed_suppress_lib == src)
		helper.release_hand_pressure(ACTIVE_HAND_LEFT)
	if(helper.right_hand_bleed_suppress_lib == src)
		helper.release_hand_pressure(ACTIVE_HAND_RIGHT)
	helper.update_hands_HUD()

/obj/item/organ/external/proc/has_assisted_pressure()
	if(!assistant_applying_pressure)
		return FALSE
	var/mob/living/carbon/human/helper = assistant_applying_pressure.resolve()
	if(helper && owner && surface_bleeding() > 0 && !helper.incapacitated && helper.Adjacent(owner) && (helper.left_hand_bleed_suppress_lib == src || helper.right_hand_bleed_suppress_lib == src))
		return TRUE
	clear_assisted_pressure()
	return FALSE

/// Shared by punctures, thrown objects and reusable projectiles. Zero remains zero.
/proc/zone_lodging_chance(base_chance, zone)
	var/chance = clamp(base_chance, 0, 100)
	switch(check_zone(zone))
		if(BODY_ZONE_CHEST)
			return round(chance * 0.75)
		if(BODY_ZONE_PRECISE_GROIN)
			return round(chance * 0.55)
		if(BODY_ZONE_HEAD)
			return round(chance * 0.45)
	return round(chance * 0.06)

/obj/projectile/proc/roll_lodging(zone)
	return prob(zone_lodging_chance(clamp(65 - armour_penetration, 2, 85), zone))

/obj/item/organ/external/proc/record_field_wound(brute, burn, sharp, obj/projectile/projectile, silent = FALSE, localized_hit = FALSE, forced = FALSE, defer_pain = FALSE)
	if(burn > 0)
		var/datum/field_wound/burn/previous = locate() in field_wounds
		var/focused_heat = istype(projectile, /obj/projectile/beam) && projectile.flag == LASER
		var/prior_heat = previous?.remaining_impact() || 0
		// Broad heat spreads over the skin first, but a massive single exposure can
		// exhaust that protection in the same hit. Never transmit the old dose again.
		var/protection = prior_heat >= 35 ? 0 : max(0, (focused_heat ? 35 : 100) - prior_heat)
		if(burn > protection)
			apply_deep_heat(burn - protection)
		add_field_wound(/datum/field_wound/burn, burn, focused_heat = focused_heat)
	if(brute > 0)
		var/wound_type = /datum/field_wound
		if(projectile?.causes_puncture)
			wound_type = /datum/field_wound/puncture
		else if(sharp)
			wound_type = /datum/field_wound/cut
		var/datum/field_wound/wound = add_field_wound(wound_type, brute)
		if(localized_hit)
			apply_site_impact(wound, brute, silent, forced)
		else if(owner && limb_zone == BODY_ZONE_PRECISE_GROIN && brute >= max_damage)
			// A single catastrophic share of distributed damage can still rupture a vessel.
			worsen_internal_bleeding(3, silent)
		if(wound.open_rate)
			owner?.add_bleeding_bodypart(src)
		if(projectile?.causes_puncture && !HAS_TRAIT(owner, TRAIT_EMBEDIMMUNE) && projectile.roll_lodging(limb_zone))
			var/obj/item/embedded/lodged_bullet/bullet = new(src)
			add_embedded_object(bullet)
			bullet.add_mob_blood(owner)
			bullet.wound_channel = WEAKREF(wound)
	refresh_wound_estimates()
	if(!defer_pain)
		owner?.react_to_field_injury()

/// A distributed hit triggers one reaction after all affected sites have been updated.
/mob/living/carbon/human/proc/react_to_field_injury()
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_STASIS) || HAS_TRAIT(src, TRAIT_GODMODE))
		return
	update_pain_impairment(total_wound_pain())

/// The depth belongs to this site. Only the fresh impact can add new organ damage.
/obj/item/organ/external/proc/apply_site_impact(datum/field_wound/wound, impact, silent, forced)
	var/depth = wound.initial_estimate
	var/blunt = wound.type == /datum/field_wound
	if(blunt && !forced)
		var/bone_load = depth * owner.dna.species.bonefragility * owner.physiology.bone_fragility
		if(bone_load >= min_broken_damage)
			var/datum/fracture_type/break_type = FRACTURE_TYPE_CRACK
			if(bone_load >= max(min_broken_damage * 1.4, max_damage * 0.65))
				break_type = FRACTURE_TYPE_CLOSED
			if((limb_body_flag & (ARMS|LEGS|HANDS|FEET)) && wound.grade == 4 && impact >= max_damage * 0.8)
				break_type = FRACTURE_TYPE_OPEN
			fracture(silent, break_type)
	if(ischest(src))
		var/obj/item/organ/external/chest/thorax = src
		thorax.record_thoracic_impact(impact, depth, !blunt, silent, forced, wound)
		if(istype(wound, /datum/field_wound/puncture))
			// The thoracic brain, where present, is handled at its own site below.
			if(wound.site != 3 || !(locate(/obj/item/organ/internal/brain) in internal_organs))
				var/slot = wound.site == 2 ? INTERNAL_ORGAN_HEART : INTERNAL_ORGAN_LUNGS
				var/absorbed = damage_field_organ(slot, clamp(depth - max_damage * 0.18, 0, impact) * 0.4)
				if(absorbed)
					wound.set_severity(depth - min(impact, absorbed))
			if(!forced && depth >= max_damage * 0.85 && wound.site == 2)
				arterial_bleeding(silent)
		if(blunt && !forced && depth > max_damage * 0.35)
			var/slot = wound.site == 2 ? INTERNAL_ORGAN_HEART : INTERNAL_ORGAN_LUNGS
			// Leave a repairable organ after a major isolated impact. Repeated blows
			// through the same disrupted site still transmit their full fresh share.
			damage_field_organ(slot, min(impact, depth - max_damage * 0.35) * 0.55)
			if(depth >= max_damage * 0.55)
				worsen_internal_bleeding(depth / max_damage * 3, silent)
	else if(limb_zone == BODY_ZONE_PRECISE_GROIN && (depth >= max_damage || (!forced && depth >= max_damage * 0.5)))
		worsen_internal_bleeding(depth / max_damage * 4, silent)
		if(blunt && !forced)
			var/slot = wound.site == 2 ? INTERNAL_ORGAN_KIDNEYS : INTERNAL_ORGAN_LIVER
			if(wound.site == 2 && (owner.get_organ_slot(INTERNAL_ORGAN_HEART) in internal_organs))
				slot = INTERNAL_ORGAN_HEART
			damage_field_organ(slot, min(impact, depth - max_damage * 0.38) * 0.85)
	else if(!forced && (limb_body_flag & (ARMS|LEGS)) && depth >= max_damage)
		// Crossing the threshold once starts a small source that can clot.
		// Excess depth and further impacts can still tear it open.
		var/severity = max(1, (depth / max_damage - 1) * 3)
		worsen_internal_bleeding(severity, silent)

	if(!blunt && !istype(wound, /datum/field_wound/puncture))
		return
	var/transmitted = min(impact, max(0, depth - (blunt ? 27 : 10)))
	if(limb_zone == BODY_ZONE_HEAD && wound.site == 2 && (owner.get_organ_slot(INTERNAL_ORGAN_HEART) in internal_organs))
		damage_field_organ(INTERNAL_ORGAN_HEART, transmitted * 0.8)
		return
	var/obj/item/organ/internal/brain/brain = locate() in internal_organs
	// A thoracic brain shares the chest with other organs. One of its three wound sites overlies it.
	if(!brain || brain.is_dead() || (limb_zone == BODY_ZONE_CHEST && wound.site != 3))
		return
	if(blunt && !forced)
		brain.concuss(impact)
	if(transmitted)
		var/absorbed = damage_field_organ(INTERNAL_ORGAN_BRAIN, transmitted * (blunt ? 0.70 : 0.95))
		if(!blunt && limb_zone == BODY_ZONE_CHEST && absorbed)
			wound.set_severity(depth - min(impact, absorbed))
		brain.cerebral_contusion = min(1, brain.cerebral_contusion + transmitted * 0.022)
		if(depth >= (blunt ? 45 : 24))
			worsen_internal_bleeding(depth / 32, silent)

/obj/item/organ/external/proc/worsen_internal_bleeding(severity, silent)
	var/previous = has_internal_bleeding() ? internal_bleed_severity : 0
	internal_bleeding(silent)
	if(has_internal_bleeding())
		internal_bleed_severity = clamp(max(previous, severity) + (previous ? severity * 0.25 : 0), 1, 6)
		internal_clot_progress = 0

/obj/item/organ/external/proc/damage_field_organ(slot, amount)
	var/obj/item/organ/internal/organ = owner.get_organ_slot(slot)
	if(amount > 0 && organ && !organ.is_dead() && (organ in internal_organs))
		var/previous_damage = organ.damage
		organ.internal_receive_damage(amount, silent = TRUE)
		return max(0, organ.damage - previous_damage)
	return 0

/// Only fresh heat crossing previously full-thickness tissue reaches the underlying anatomy.
/obj/item/organ/external/proc/apply_deep_heat(amount)
	var/static/list/heat_transfer = list(INTERNAL_ORGAN_BRAIN = 0.65, INTERNAL_ORGAN_EYES = 0.25, INTERNAL_ORGAN_LUNGS = 0.38, INTERNAL_ORGAN_HEART = 0.22, INTERNAL_ORGAN_LIVER = 0.35, INTERNAL_ORGAN_KIDNEYS = 0.30)
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(heat_transfer[organ.slot] && !organ.is_dead())
			organ.internal_receive_damage(amount * heat_transfer[organ.slot], silent = TRUE)
	if(!(limb_zone in list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN)))
		owner.burn_shock = min(0.6, owner.burn_shock + min(1, amount / max_damage) * body_surface_share() / 100)

/mob/living/carbon/human/proc/field_clotting_capacity()
	if(!dna.species.has_organ[INTERNAL_ORGAN_LIVER])
		return 1
	return field_organ_function(INTERNAL_ORGAN_LIVER)

/obj/item/organ/external/proc/advance_limb_ischemia(seconds)
	if(is_robotic() || is_dead() || HAS_TRAIT(owner, TRAIT_NO_BLOOD))
		return
	if(tourniquet)
		limb_ischemia += seconds * tourniquet.ischemia_rate
	else if(!owner.uses_field_trauma() || owner.effective_blood_flow() > TRAUMA_SAFE_DELIVERY)
		limb_ischemia = max(0, limb_ischemia - seconds * 0.5)
	update_wound_disability()
	if(limb_ischemia >= 240)
		necrotize()

/// A forming clot progressively limits the source before it seals. Reinjury resets progress.
/obj/item/organ/external/proc/internal_bleed_fraction()
	return 1 - 0.75 * clamp(internal_clot_progress / (TRAUMA_INTERNAL_CLOT_TIME * internal_bleed_severity), 0, 1)

/obj/item/organ/external/proc/recover_field_injuries(seconds, clotting = null, recovery_rate = 1)
	if(isnull(clotting))
		clotting = owner.field_clotting_capacity()
	if(assistant_applying_pressure)
		has_assisted_pressure()
	if(!sterile && !HAS_TRAIT(owner, TRAIT_NO_GERMS))
		var/exposed = (fracture == FRACTURE_TYPE_OPEN && !bleedsuppress)
		for(var/datum/field_wound/wound as anything in field_wounds)
			if(wound.grade >= 2 && !wound.covered && (wound.bleeding() || istype(wound, /datum/field_wound/burn)))
				exposed = TRUE
				break
		if(exposed && owner.germ_level > germ_level)
			germ_level = min(owner.germ_level, germ_level + seconds * 0.5)
		if(germ_level >= INFECTION_LEVEL_ONE / 2)
			handle_germs()
	if(has_fracture() && fracture != FRACTURE_TYPE_OPEN)
		var/torso_at_rest = !can_be_splinted_in_field() && owner.body_position == LYING_DOWN
		if(is_splinted() || torso_at_rest)
			fracture_recovery += seconds * recovery_rate
			var/required = fracture == FRACTURE_TYPE_CRACK ? TRAUMA_CRACK_RECOVERY : TRAUMA_FRACTURE_RECOVERY
			if(fracture_recovery >= required)
				mend_fracture()
				to_chat(owner, span_notice("Опора в [declent_ru_base(PREPOSITIONAL)] восстановилась."))
	if(has_internal_bleeding() && owner.blood_volume >= BLOOD_VOLUME_BAD && !owner.reagents?.has_reagent(/datum/reagent/heparin))
		if(owner.reagents?.has_reagent(/datum/reagent/medicine/traneksam_acid))
			internal_clot_progress += seconds * clotting
		else if(internal_bleed_severity <= 1 && owner.field_perfusion_pressure() >= TRAUMA_SAFE_DELIVERY)
			// Only a small, stable source can seal spontaneously; this takes over three minutes.
			internal_clot_progress += seconds * clotting / 3
		if(internal_clot_progress >= TRAUMA_INTERNAL_CLOT_TIME * internal_bleed_severity)
			stop_internal_bleeding()
	if(advance_field_wounds(seconds, clotting = clotting, recovery_rate = recovery_rate))
		if(update_state())
			owner.UpdateDamageIcon()

/obj/item/organ/external/proc/can_be_splinted_in_field()
	return limb_body_flag & (ARMS | LEGS | HANDS | FEET)

/mob/living/carbon/human/proc/add_clinical_signs(list/chart)
	for(var/obj/item/organ/internal/graft as anything in internal_organs)
		if(graft.rejection_seconds >= GRAFT_REJECTION_DELAY && graft.is_rejecting())
			trauma_mark(chart, graft.parent_organ_zone, "rejection", "Признаки отторжения — [graft.declent_ru(NOMINATIVE)] (донор [graft.donor_blood_group], пациент [dna.blood_type])")
	if(pain_blackout)
		trauma_mark(chart, "general", "blackout", "Неврология — болевой обморок")
	else if(systemic_pain >= 60 && stat == CONSCIOUS)
		trauma_mark(chart, "general", "pain", "Выраженная болевая реакция")
	if(traumatic_shock > 0)
		trauma_mark(chart, "general", "shock", "Травматический шок — обширное повреждение тканей снижает кровоток")
	if((cardiac_warning_stage || cardiac_debt >= 12) && !undergoing_cardiac_arrest())
		trauma_mark(chart, BODY_ZONE_CHEST, "cardiac", "Кровообращение — признаки декомпенсации")
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(brain?.cerebral_contusion >= 0.2 || brain?.cerebral_swelling >= 0.2)
		trauma_mark(chart, BODY_ZONE_HEAD, brain.cerebral_swelling >= 0.5 ? "edema" : "brain", brain.cerebral_swelling >= 0.5 ? "Выраженный отёк мозга — признаки нарушения мозгового кровотока" : "Неврология — ушиб мозга")
	if(brain?.intracranial_blood >= 3)
		trauma_mark(chart, BODY_ZONE_HEAD, "hematoma", "Внутричерепная гематома — признаки сдавления мозга")
	if(brain?.concussion_remaining > 0)
		trauma_mark(chart, BODY_ZONE_HEAD, "concussion", brain.concussion_blackout > 0 ? "Неврология — сотрясение с потерей сознания" : "Неврология — признаки сотрясения")
	if(presyncope_stage)
		trauma_mark(chart, BODY_ZONE_HEAD, "faint", "Неврология — предобморочное состояние")
	var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
	if(dna.species.has_organ[INTERNAL_ORGAN_LUNGS] && chest && chest.chest_ventilation() < TRAUMA_SAFE_DELIVERY)
		trauma_mark(chart, BODY_ZONE_CHEST, "breath", "Дыхание — грудная клетка почти не расширяется, вентиляция резко снижена")
	if(istype(chest) && dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
		if(chest.pneumothorax_tension() >= 0.2)
			trauma_mark(chart, BODY_ZONE_CHEST, "tension", "Напряжённый пневмоторакс — нарушен возврат крови к сердцу")
		else if(chest.pleural_air >= 0.10)
			trauma_mark(chart, BODY_ZONE_CHEST, "pneumo", "Воздух в плевральной полости — признаки пневмоторакса")
		if(chest.pleural_blood >= BLOOD_VOLUME_NORMAL * 0.025)
			trauma_mark(chart, BODY_ZONE_CHEST, "hemo", "Кровь в плевральной полости — признаки гемоторакса")
		if(chest.has_fracture())
			trauma_mark(chart, BODY_ZONE_CHEST, "ribs", "Повреждение рёбер ограничивает глубину вдоха")
	var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(istype(lungs) && (lungs.pulmonary_contusion >= 0.2 || lungs.contusion_swelling >= 0.2))
		trauma_mark(chart, BODY_ZONE_CHEST, "lung", "Ушиб лёгкого — снижен газообмен")
	for(var/slot in list(INTERNAL_ORGAN_HEART, INTERNAL_ORGAN_LUNGS, INTERNAL_ORGAN_LIVER, INTERNAL_ORGAN_KIDNEYS))
		var/obj/item/organ/internal/device = get_organ_slot(slot)
		if(device?.is_robotic() && device.damage)
			var/output = device.field_function()
			trauma_mark(chart, device.parent_organ_zone, "implant", "[DECLENT_RU_CAP(device, NOMINATIVE)] — [output ? "производительность [round(output * 100)]%" : "отказ импланта"]")

/obj/item/embedded/lodged_bullet
	var/datum/weakref/wound_channel
	name = "deformed bullet"
	desc = "Деформированный фрагмент пули."
	icon = 'icons/obj/shards.dmi'
	icon_state = "shrapnel1"
	w_class = WEIGHT_CLASS_TINY
	embed_chance = 0
	embedded_pain_chance = 3
	embedded_pain_multiplier = 0
	embedded_fall_chance = 0
	embedded_unsafe_removal_pain_multiplier = 3
	/// A retained fragment can irritate a nearby organ once. Leaving it alone is usually viable.
	var/irritated_organ = FALSE

/obj/item/embedded/lodged_bullet/get_ru_names()
	return alist(NOMINATIVE = "деформированная пуля", GENITIVE = "деформированной пули", DATIVE = "деформированной пуле", ACCUSATIVE = "деформированную пулю", INSTRUMENTAL = "деформированной пулей", PREPOSITIONAL = "деформированной пуле")

/obj/item/embedded/lodged_bullet/proc/irritate(mob/living/carbon/human/patient, obj/item/organ/external/part)
	if(!prob(embedded_pain_chance))
		return
	patient.custom_pain("Инородное тело ноет в [part.declent_ru_base(PREPOSITIONAL)].")
	if(!irritated_organ && !part.is_splinted() && world.time - patient.l_move_time < 2 SECONDS && length(part.internal_organs) && prob(5))
		var/obj/item/organ/internal/organ = pick(part.internal_organs)
		if(!organ.is_robotic() && !organ.is_dead())
			irritated_organ = TRUE
			organ.internal_receive_damage(1, silent = TRUE)

#undef TRAUMA_SAFE_DELIVERY
#undef TRAUMA_SYNCOPE_DELIVERY
#undef TRAUMA_WAKE_DELIVERY
#undef TRAUMA_ARREST_DEBT
#undef TRAUMA_CRACK_RECOVERY
#undef TRAUMA_FRACTURE_RECOVERY
#undef TRAUMA_INTERNAL_CLOT_TIME
#undef TRAUMA_ANOXIA_SECONDS
#undef TRAUMA_PROLONGED_ARREST
#undef TRAUMA_CPR_DELIVERY
#undef TRAUMA_RHYTHM_DELIVERY
#undef TRAUMA_CRITICAL_HEART_INJURY
#undef TRAUMA_ORGAN_RECOVERY_PER_MINUTE
