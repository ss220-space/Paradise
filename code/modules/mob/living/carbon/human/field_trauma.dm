// All durations below are in seconds of active simulation. A body in stasis does not accrue them.
#define TRAUMA_SAFE_DELIVERY 0.55
#define TRAUMA_SYNCOPE_DELIVERY 0.35
#define TRAUMA_WAKE_DELIVERY 0.60
#define TRAUMA_ARREST_DEBT 26
#define TRAUMA_CRACK_RECOVERY 90
#define TRAUMA_FRACTURE_RECOVERY 240
#define TRAUMA_INTERNAL_CLOT_TIME 65
#define TRAUMA_ANOXIA_SECONDS 420

/mob/living/carbon/human
	var/low_delivery_seconds = 0
	var/recovery_seconds = 0
	var/perfusion_unconscious = FALSE
	/// Portion of blood_volume contributed by fluid without an oxygen carrier.
	var/dilution_volume = 0
	/// Carry sub-precision volume changes between ticks, including slow seepage during arrest.
	var/blood_volume_remainder = 0
	var/last_compression = -1 MINUTES
	var/systemic_pain = 0
	var/pain_exposure = 0
	var/pain_blackout = 0
	var/pain_faint_recovery = 0
	/// Available endogenous reagent units. External injections do not refill the reserve.
	var/adrenaline_reserve = 8
	/// Accumulated cardiac oxygen deficit, in effective seconds of severe shock.
	var/cardiac_debt = 0
	/// Persistent systemic acid burden from underperfused tissue and impaired clearance.
	var/metabolic_acid_load = 0
	var/burn_shock = 0
	var/field_arrest_visible = FALSE
	var/field_beat_timer

/mob/living/carbon/human/proc/uses_field_trauma()
	return istype(dna?.species, /datum/species/human) && CONFIG_GET(flag/field_trauma) && !HAS_TRAIT(src, TRAIT_NO_BLOOD) && !HAS_TRAIT(src, TRAIT_NO_INTORGANS) && !HAS_TRAIT(src, TRAIT_I_WANT_BRAINS) && !ischangeling(src)

/mob/living/carbon/human/proc/field_cardiac_filling()
	var/volume_fraction = blood_volume / BLOOD_VOLUME_NORMAL
	var/filling = clamp((volume_fraction - 0.16) / 0.84, 0, 1)
	var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
	if(istype(chest))
		filling *= 1 - 0.45 * clamp((chest.pleural_compression() - 0.5) * 2, 0, 1)
		filling *= 1 - 0.75 * chest.pneumothorax_tension()
	return filling * (1 - 0.60 * burn_shock)

/mob/living/carbon/human/proc/field_pulse_strength(rate = null)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart?.beating || heart.is_dead())
		return 0
	if(isnull(rate))
		rate = field_electrical_rate()
	var/stroke = heart.field_function() * (1 - 0.35 * clamp((rate - 145) / 50, 0, 1))
	return field_cardiac_filling() * max(0, stroke) * (1 - 0.30 * metabolic_acid_load)

/mob/living/carbon/human/proc/effective_blood_flow()
	if(stat == DEAD)
		return 0
	var/rate = field_electrical_rate()
	var/flow = field_pulse_strength(rate) * min(field_heart_rate(electrical_rate = rate) / 76, 1.3)
	if(world.time - last_compression < 6 SECONDS)
		flow = max(flow, 0.30 * field_cardiac_filling())
	return min(1, flow)

/mob/living/carbon/human/proc/field_perfusion_pressure()
	var/tone = clamp(1 - blood_volume / BLOOD_VOLUME_NORMAL, 0, 0.4)
	return min(1, effective_blood_flow() * (1 + tone * 0.65) * (1 - 0.2 * metabolic_acid_load) * (1 - 0.45 * burn_shock))

/mob/living/carbon/human/proc/oxygen_delivery()
	if(blood_volume <= 0)
		return 0
	var/carrier = clamp(1 - dilution_volume / blood_volume, 0, 1)
	return effective_blood_flow() * carrier * field_saturation()

/// Organized electrical complexes per minute. Fibrillation has no countable complexes.
/mob/living/carbon/human/proc/field_electrical_rate(reading = FALSE)
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart || heart.is_dead() || (reading && HAS_TRAIT(src, TRAIT_FAKEDEATH)))
		return 0
	if(!heart.beating)
		return heart.field_rhythm == FIELD_RHYTHM_PEA ? max(25, 55 - round(heart.arrest_seconds / 2)) : 0
	var/rate = 76 + systemic_pain * 0.5 + min(42, reagents?.get_reagent_amount(/datum/reagent/medicine/adrenaline) * 16)
	rate += 40 * clamp(1 - blood_volume / BLOOD_VOLUME_NORMAL, 0, 1)
	rate += 16 * (1 - field_saturation())
	rate += 18 * metabolic_acid_load
	rate += 32 * burn_shock
	if(heart.field_rhythm == FIELD_RHYTHM_ECTOPY)
		rate += 22
	// Late hypoxia and cold can slow an otherwise compensating sinus rhythm.
	rate -= 65 * clamp((0.5 - field_saturation()) * 2, 0, 1) * clamp(cardiac_debt / 18, 0, 1)
	rate -= 45 * clamp((BODYTEMP_NORMAL - bodytemperature - 8) / 45, 0, 1)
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
	var/rate = field_heart_rate(reading = TRUE)
	var/strength = field_pulse_strength()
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

/mob/living/carbon/human/proc/process_field_trauma(seconds)
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_GODMODE) || HAS_TRAIT(src, TRAIT_STASIS))
		return
	var/metabolic_seconds = seconds
	var/cold = bodytemperature < TCRYO
	if(cold)
		metabolic_seconds *= 0.25
	process_field_respiration(metabolic_seconds)
	var/healing = FALSE
	var/exposed_burn = 0
	var/clotting = field_clotting_capacity()
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(part.is_robotic())
			continue
		part.import_field_wounds()
		exposed_burn += part.exposed_burn_surface()
		if(!cold && !part.is_dead())
			var/previous_estimate = part.brute_dam + part.burn_dam
			part.recover_field_injuries(seconds, clotting)
			healing ||= previous_estimate != part.brute_dam + part.burn_dam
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
	if(getCloneLoss() > 60)
		adjustBrainLoss(min(0.5, (getCloneLoss() - 60) / 160) * metabolic_seconds, updating_health = FALSE)
	var/delivery = oxygen_delivery()
	var/burn_target = clamp((exposed_burn - 28) / 120, 0, 0.6)
	burn_shock += clamp(burn_target - burn_shock, -0.012 * metabolic_seconds, 0.05 * metabolic_seconds)
	process_field_metabolism(metabolic_seconds, delivery)
	if(heart && !heart.is_dead())
		advance_field_rhythm(heart, metabolic_seconds, delivery, poisoning)
		delivery = oxygen_delivery()
	sync_field_arrest()
	if(delivery < TRAUMA_SAFE_DELIVERY || organ_exposure)
		var/ischemia = max(0, 1 - delivery / TRAUMA_SAFE_DELIVERY)
		for(var/obj/item/organ/internal/organ as anything in internal_organs)
			if(organ.slot == INTERNAL_ORGAN_BRAIN || !dna.species.has_organ[organ.slot] || organ.is_robotic() || organ.is_dead())
				continue
			var/dose = ischemia * 40 / TRAUMA_ANOXIA_SECONDS
			if(organ.slot == INTERNAL_ORGAN_LIVER)
				dose += 0.2 * organ_exposure
			else if(organ.slot == INTERNAL_ORGAN_KIDNEYS)
				dose += 0.1 * organ_exposure
			organ.apply_field_organ_injury(dose * metabolic_seconds)
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	brain?.advance_cerebral_swelling(metabolic_seconds)
	var/brain_delivery = delivery * (1 - 0.90 * brain?.cerebral_swelling) * (1 - 0.95 * min(1, brain?.intracranial_blood / 18))
	brain_delivery *= 1 - 0.12 * clamp((-retained_co2 - 0.20) / 0.25, 0, 1)
	if(brain_delivery < TRAUMA_SAFE_DELIVERY)
		var/obj/item/organ/external/chest = get_organ(BODY_ZONE_CHEST)
		if(stat == CONSCIOUS && COOLDOWN_FINISHED(src, laboured_breath) && field_saturation() < TRAUMA_SAFE_DELIVERY)
			if(chest && chest.chest_ventilation() < TRAUMA_SAFE_DELIVERY)
				to_chat(src, span_userdanger("Вы пытаетесь вдохнуть глубже, но грудная клетка едва движется!"))
			else
				to_chat(src, span_userdanger("Вы судорожно пытаетесь отдышаться. Вам не хватает воздуха!"))
			COOLDOWN_START(src, laboured_breath, 20 SECONDS)
		brain?.apply_field_organ_injury((1 - brain_delivery / TRAUMA_SAFE_DELIVERY) * metabolic_seconds * 120 / TRAUMA_ANOXIA_SECONDS)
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

/// Carry sub-precision doses with the organ so the dose per second is independent of tick length.
/obj/item/organ/internal
	var/field_injury_remainder = 0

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
	return clamp(1 - injury - max(0, injury - 0.5) * 0.65, 0, 1)

/mob/living/carbon/human/proc/field_organ_function(slot)
	var/obj/item/organ/internal/organ = get_organ_slot(slot)
	return organ ? organ.field_function() : 0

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
	var/rate = (liver_clearance + 0.1 * field_organ_function(INTERNAL_ORGAN_KIDNEYS)) * flow * metabolism_efficiency
	if(rate <= 0)
		return amount
	var/exposed_seconds = min(seconds, amount / rate)
	var/cleared = min(amount, rate * seconds)
	reagents.remove_reagent(/datum/reagent/toxic_metabolites, cleared, safety = TRUE)
	return (amount - cleared * 0.5) * exposed_seconds / seconds

/mob/living/carbon/human/proc/process_field_metabolism(seconds, delivery)
	var/filtration = field_organ_function(INTERNAL_ORGAN_KIDNEYS)
	var/liver_function = field_clotting_capacity()
	var/ischemia = clamp(1 - delivery / TRAUMA_SAFE_DELIVERY, 0, 1)
	var/acid_production = 0.006 * ischemia + 0.005 * (1 - filtration) + 0.002 * (1 - liver_function)
	var/clearance = 0.010 * filtration * (0.5 + 0.5 * liver_function) * clamp(delivery, 0, 1)
	metabolic_acid_load = clamp(metabolic_acid_load + seconds * (acid_production - clearance), 0, 1)

/mob/living/carbon/human/proc/advance_field_rhythm(obj/item/organ/internal/heart/heart, seconds, delivery, poisoning)
	if(!heart.beating)
		heart.arrest_seconds += seconds
		var/compressions = world.time - last_compression < 6 SECONDS
		if(heart.field_rhythm != FIELD_RHYTHM_FIBRILLATION && compressions && delivery >= 0.16 && field_saturation() >= 0.5 && metabolic_acid_load < 0.8 && heart.damage < heart.max_damage * 0.85 && poisoning < 0.6)
			heart.resuscitation_seconds += seconds
			if(heart.resuscitation_seconds >= 8)
				set_heartattack(FALSE)
				return
		else
			heart.resuscitation_seconds = 0
		if(heart.field_rhythm != FIELD_RHYTHM_ASYSTOLE && heart.arrest_seconds >= 55 && delivery < 0.10)
			heart.Stop(FIELD_RHYTHM_ASYSTOLE)
		return
	var/pump_injury = clamp((heart.damage / heart.max_damage - 0.45) * 2, 0, 1)
	var/metabolic_strain = clamp((metabolic_acid_load - 0.45) * 2, 0, 1)
	var/instability = max(pump_injury, metabolic_strain, poisoning)
	var/strain = max(1 - delivery / TRAUMA_SAFE_DELIVERY, instability, burn_shock)
	if(strain > 0)
		cardiac_debt += strain * seconds
	else
		cardiac_debt = max(0, cardiac_debt - 2 * seconds)
	if(instability >= 0.25 && cardiac_debt >= 5)
		heart.field_rhythm = FIELD_RHYTHM_ECTOPY
	else if(cardiac_debt < 2)
		heart.field_rhythm = FIELD_RHYTHM_SINUS
	if(blood_volume <= BLOOD_VOLUME_SURVIVE || cardiac_debt >= TRAUMA_ARREST_DEBT || heart.damage >= heart.max_damage * 0.85)
		var/shockable = field_cardiac_filling() >= 0.4 && instability >= 0.25
		heart.Stop(shockable ? FIELD_RHYTHM_FIBRILLATION : FIELD_RHYTHM_PEA)
		pulse = PULSE_NONE

/mob/living/carbon/human/proc/field_auscultation()
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return "Сердечные тоны и дыхательные шумы отсутствуют."
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	var/list/sounds = list()
	if(!field_heart_rate(reading = TRUE))
		sounds += "Самостоятельные сердечные тоны не выслушиваются."
	else if(heart.field_rhythm == FIELD_RHYTHM_ECTOPY)
		sounds += "Тоны разной громкости, слышны внеочередные сокращения и паузы."
	else
		sounds += field_pulse_strength() < 0.35 ? "Сердечные тоны слабые, ритмичные." : "Сердечные тоны ритмичные."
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
	if(stat == DEAD || getBrainLoss() >= 120)
		return "Жизнеспособная активность мозга отсутствует."
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!heart || heart.is_dead())
		return "Жизнеспособная сердечная мышца не обнаружена."
	if(blood_volume <= BLOOD_VOLUME_SURVIVE)
		return "Критически низкое наполнение сосудов. Восстановите объём крови."
	if(heart.field_rhythm != FIELD_RHYTHM_FIBRILLATION || heart.beating)
		return "[field_rhythm_description()]. Разряд не показан."

/mob/living/carbon/human/proc/field_rhythm_description()
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(stat == DEAD || !heart || heart.is_dead() || HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return "Электрическая активность отсутствует"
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

/obj/item/organ/external
	var/fracture_recovery = 0
	var/internal_clot_progress = 0
	var/internal_bleed_severity = 1
	var/datum/weakref/assistant_applying_pressure

/obj/item/organ/external/proc/clear_assisted_pressure()
	var/mob/living/carbon/human/helper = assistant_applying_pressure?.resolve()
	assistant_applying_pressure = null
	if(!helper)
		return
	if(helper.left_hand_bleed_suppress_lib == src)
		helper.left_hand_bleed_suppress_lib = null
	if(helper.right_hand_bleed_suppress_lib == src)
		helper.right_hand_bleed_suppress_lib = null
	helper.update_hands_HUD()

/obj/item/organ/external/proc/has_assisted_pressure()
	if(!assistant_applying_pressure)
		return FALSE
	var/mob/living/carbon/human/helper = assistant_applying_pressure.resolve()
	if(helper && owner && surface_bleeding() > 0 && !helper.incapacitated && helper.Adjacent(owner) && (helper.left_hand_bleed_suppress_lib == src || helper.right_hand_bleed_suppress_lib == src))
		return TRUE
	clear_assisted_pressure()
	return FALSE

/obj/projectile/proc/roll_lodging()
	return prob(clamp(65 - armour_penetration, 2, 85))

/obj/item/organ/external/proc/record_field_wound(brute, burn, sharp, obj/projectile/projectile, silent = FALSE, localized_hit = FALSE, forced = FALSE)
	if(burn > 0)
		var/datum/field_wound/burn/previous = locate() in field_wounds
		if(previous && previous.remaining_impact() >= 35)
			apply_deep_heat(burn)
		add_field_wound(/datum/field_wound/burn, burn)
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
		if(projectile?.causes_puncture && !HAS_TRAIT(owner, TRAIT_EMBEDIMMUNE) && projectile.roll_lodging())
			var/obj/item/embedded/lodged_bullet/bullet = new(src)
			add_embedded_object(bullet)
			bullet.add_mob_blood(owner)
			bullet.wound_channel = WEAKREF(wound)
	refresh_wound_estimates()
	if(owner && owner.stat != DEAD && !HAS_TRAIT(owner, TRAIT_STASIS) && !HAS_TRAIT(owner, TRAIT_GODMODE))
		owner.update_pain_impairment(owner.total_wound_pain())
		if(!silent)
			owner.voice_field_pain(owner.systemic_pain)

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
	if(istype(src, /obj/item/organ/external/chest))
		var/obj/item/organ/external/chest/thorax = src
		thorax.record_thoracic_impact(impact, depth, !blunt, silent, forced)
		if(blunt && !forced && depth > max_damage * 0.35)
			var/slot = wound.site == 2 ? INTERNAL_ORGAN_HEART : INTERNAL_ORGAN_LUNGS
			damage_field_organ(slot, min(impact, depth - max_damage * 0.35) * 0.8)
			if(depth >= max_damage * 0.55)
				worsen_internal_bleeding(depth / max_damage * 3, silent)
	else if(limb_zone == BODY_ZONE_HEAD && (blunt || istype(wound, /datum/field_wound/puncture)))
		var/obj/item/organ/internal/brain/brain = owner.get_organ_slot(INTERNAL_ORGAN_BRAIN)
		if(blunt && !forced)
			brain?.concuss(impact)
		var/transmitted = min(impact, max(0, depth - (blunt ? 27 : 10)))
		if(transmitted && brain && !brain.is_dead())
			damage_field_organ(INTERNAL_ORGAN_BRAIN, transmitted * (blunt ? 0.70 : 0.95))
			brain.cerebral_contusion = min(1, brain.cerebral_contusion + transmitted * 0.022)
			if(depth >= (blunt ? 45 : 24))
				worsen_internal_bleeding(depth / 32, silent)
	else if(limb_zone == BODY_ZONE_PRECISE_GROIN && (depth >= max_damage || (!forced && depth >= max_damage * 0.5)))
		worsen_internal_bleeding(depth / max_damage * 4, silent)
		if(blunt && !forced)
			var/slot = wound.site == 2 ? INTERNAL_ORGAN_KIDNEYS : INTERNAL_ORGAN_LIVER
			damage_field_organ(slot, min(impact, depth - max_damage * 0.38) * 0.85)
	else if(!forced && (limb_body_flag & (ARMS|LEGS)) && depth >= max_damage)
		worsen_internal_bleeding(depth / max_damage * 2, silent)

/obj/item/organ/external/proc/worsen_internal_bleeding(severity, silent)
	var/previous = has_internal_bleeding() ? internal_bleed_severity : 0
	internal_bleeding(silent)
	if(has_internal_bleeding())
		internal_bleed_severity = clamp(max(previous, severity) + (previous ? severity * 0.25 : 0), 1, 6)
		internal_clot_progress = 0

/obj/item/organ/external/proc/damage_field_organ(slot, amount)
	var/obj/item/organ/internal/organ = owner.get_organ_slot(slot)
	if(amount > 0 && organ && !organ.is_dead() && (organ in internal_organs))
		organ.internal_receive_damage(amount, silent = TRUE)

/// Only fresh heat crossing previously full-thickness tissue reaches the underlying anatomy.
/obj/item/organ/external/proc/apply_deep_heat(amount)
	switch(limb_zone)
		if(BODY_ZONE_HEAD)
			damage_field_organ(INTERNAL_ORGAN_BRAIN, amount * 0.65)
			damage_field_organ(INTERNAL_ORGAN_EYES, amount * 0.25)
		if(BODY_ZONE_CHEST)
			damage_field_organ(INTERNAL_ORGAN_LUNGS, amount * 0.38)
			damage_field_organ(INTERNAL_ORGAN_HEART, amount * 0.22)
		if(BODY_ZONE_PRECISE_GROIN)
			damage_field_organ(INTERNAL_ORGAN_LIVER, amount * 0.35)
			damage_field_organ(INTERNAL_ORGAN_KIDNEYS, amount * 0.30)
		else
			owner.burn_shock = min(0.6, owner.burn_shock + min(1, amount / max_damage) * body_surface_share() / 100)

/mob/living/carbon/human/proc/field_clotting_capacity()
	return field_organ_function(INTERNAL_ORGAN_LIVER)

/obj/item/organ/external/proc/recover_field_injuries(seconds, clotting = null)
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
			fracture_recovery += seconds
			var/required = fracture == FRACTURE_TYPE_CRACK ? TRAUMA_CRACK_RECOVERY : TRAUMA_FRACTURE_RECOVERY
			if(fracture_recovery >= required)
				mend_fracture()
				to_chat(owner, span_notice("Опора в [declent_ru_base(PREPOSITIONAL)] восстановилась."))
	if(has_internal_bleeding())
		if(owner.blood_volume >= BLOOD_VOLUME_BAD && owner.reagents?.has_reagent(/datum/reagent/medicine/traneksam_acid) && !owner.reagents.has_reagent(/datum/reagent/heparin))
			internal_clot_progress += seconds * clotting
			if(internal_clot_progress >= TRAUMA_INTERNAL_CLOT_TIME * internal_bleed_severity)
				stop_internal_bleeding()
	if(advance_field_wounds(seconds, clotting = clotting))
		if(update_state())
			owner.UpdateDamageIcon()

/obj/item/organ/external/proc/can_be_splinted_in_field()
	return limb_body_flag & (ARMS | LEGS | HANDS | FEET)

/mob/living/carbon/human/proc/field_trauma_report()
	var/list/findings = list()
	if(pain_blackout)
		findings += "Неврология — болевой обморок"
	else if(systemic_pain >= 60 && stat == CONSCIOUS)
		findings += "Выраженная болевая реакция"
	if(cardiac_debt >= 12 && !undergoing_cardiac_arrest())
		findings += "Кровообращение — признаки декомпенсации"
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(brain?.cerebral_contusion >= 0.2 || brain?.cerebral_swelling >= 0.2)
		findings += brain.cerebral_swelling >= 0.5 ? "Выраженный отёк мозга — признаки нарушения мозгового кровотока" : "Неврология — ушиб мозга"
	if(brain?.intracranial_blood >= 3)
		findings += "Внутричерепная гематома — признаки сдавления мозга"
	if(brain?.concussion_remaining > 0)
		findings += brain.concussion_blackout > 0 ? "Неврология — сотрясение с потерей сознания" : "Неврология — признаки сотрясения"
	if(presyncope_stage)
		findings += "Неврология — предобморочное состояние"
	var/obj/item/organ/external/chest/chest = get_organ(BODY_ZONE_CHEST)
	if(chest && chest.chest_ventilation() < TRAUMA_SAFE_DELIVERY)
		findings += "Дыхание — грудная клетка почти не расширяется, вентиляция резко снижена"
	if(istype(chest))
		if(chest.pneumothorax_tension() >= 0.2)
			findings += "Напряжённый пневмоторакс — нарушен возврат крови к сердцу"
		else if(chest.pleural_air >= 0.10)
			findings += "Воздух в плевральной полости — признаки пневмоторакса"
		if(chest.pleural_blood >= BLOOD_VOLUME_NORMAL * 0.025)
			findings += "Кровь в плевральной полости — признаки гемоторакса"
		if(chest.has_fracture())
			findings += "Повреждение рёбер ограничивает глубину вдоха"
	var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
	if(istype(lungs) && (lungs.pulmonary_contusion >= 0.2 || lungs.contusion_swelling >= 0.2))
		findings += "Ушиб лёгкого — снижен газообмен"
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(part.is_robotic())
			continue
		var/finding = part.field_wound_findings()
		if(finding)
			findings += "[part.declent_ru_base(NOMINATIVE)] — [finding]"
	return findings

/obj/item/organ/external/proc/field_wound_findings()
	var/list/findings = list()
	for(var/datum/field_wound/wound as anything in field_wounds)
		findings += wound.describe(src)
	if(disabling_wound_type)
		findings += disabling_wound_type == /datum/field_wound/burn ? "утрата функции из-за ожога" : "утрата функции из-за разрушения тканей"
	if(has_arterial_bleeding())
		findings += "повреждение крупного сосуда"
	if(has_internal_bleeding())
		findings += "внутреннее кровотечение"
	if(bleedsuppress > 0)
		findings += "давящая повязка"
	if(germ_level >= INFECTION_LEVEL_ONE)
		findings += "признаки инфекции"
	if(has_fracture())
		var/fixation = is_splinted() ? ", шина" : ""
		findings += "[fracture.description][fixation]"
	if(LAZYLEN(embedded_objects) && (locate(/obj/item/embedded/lodged_bullet) in embedded_objects))
		findings += "инородное металлическое тело"
	return findings.Join(", ")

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
