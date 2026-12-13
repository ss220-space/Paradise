/// Natural blood regeneration size (units per 2 sec)
#define BLOOD_REGENERATION 0.1

// Blood level damage constants
/// Damage for blood volume from BLOOD_VOLUME_PALE to BLOOD_VOLUME_SAFE
#define BLOOD_PALE_DAMAGE 1
/// Damage for blood volume from BLOOD_VOLUME_OKAY to BLOOD_VOLUME_PALE
#define BLOOD_OKAY_DAMAGE 2
/// Damage for blood volume from BLOOD_VOLUME_BAD to BLOOD_VOLUME_OKAY
#define BLOOD_BAD_DAMAGE 4
/// Damage for blood volume from BLOOD_VOLUME_SURVIVE to BLOOD_VOLUME_BAD
#define BLOOD_SURVIVE_DAMAGE 8

#define BLOODLOSS_SPEED_BY_VOLUME_MAX 1
#define BLOODLOSS_SPEED_BY_VOLUME_MIN 0.5

#define BLOODLOSS_SPEED_BY_TEMP_MAX 1
#define BLOODLOSS_SPEED_BY_TEMP_MIN 0.5

// Bledding calculation constants
/// Bleeding per embedded item (units per 2 sec)
#define EMBEDDED_ITEM_BLEEDING 0.2
/// Open bodypart bleeding (units per 2 sec)
#define OPEN_BODYPART_BLEEDING 0.2
/// Internal bleeding size (units per 2 sec)
#define BODYPART_INTERNAL_BLEEDING 0.75
/// Open fracture bleeding amount (units per 2 sec)
#define BODYPART_OPEN_FRACTURE_BLEEDING 0.5
/// Decrease bleeding size if no wounds (units per 2 sec)
#define BLEEDING_DECREASE 0.05
/// Multiplyer for bleeding calculate from bodypart value
#define BLEEDING_MODIFIER 0.5
/// Amount bleeding decreases when pressing wound hand
#define MAX_SUPPRESS_BLEEDING_BY_HAND 15

// MARK: Sybsystem
SUBSYSTEM_DEF(blood)
	name = "Blood"
	priority = FIRE_PRIORITY_MOBS
	ss_flags = SS_KEEP_TIMING | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	wait = 2 SECONDS
	/// List of current processing humans
	var/list/currentrun = list()

/datum/controller/subsystem/blood/get_metrics()
	. = ..()
	var/list/custom_data = list()
	custom_data["processing"] = length(GLOB.human_list)
	.["custom"] = custom_data

/datum/controller/subsystem/blood/get_stat_details()
	return "P:[length(GLOB.human_list)]"

/datum/controller/subsystem/blood/fire(resumed = FALSE)
	if(!resumed)
		src.currentrun = GLOB.human_list.Copy()

	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/mob/living/carbon/human/target = currentrun[length(currentrun)]
		currentrun.len--
		process_human(target)
		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/blood/proc/process_human(mob/living/carbon/human/target)
	target.recovering_organs = FALSE
	var/obj/structure/bed/medical_stasis/bed = target.buckled
	if(istype(bed) && !bed.advance_blood_clock())
		return
	var/field_trauma = target.uses_field_trauma()
	if(field_trauma && target.has_clonepod_support())
		return
	// Convert once, also for bodies that changed species before their first wound tick.
	if(target.reagents && (field_trauma ? target.toxloss : target.reagents.has_reagent(/datum/reagent/toxic_metabolites)))
		target.store_tox_loss(target.getToxLoss())
		target.updatehealth("toxin physiology changed")
	if(!field_trauma && target.using_field_wounds)
		for(var/obj/item/organ/external/part as anything in target.bodyparts)
			part.export_field_wounds()
			if(part.is_robotic())
				part.update_wound_disability()
		target.using_field_wounds = FALSE
		target.field_arrest_visible = FALSE
		target.reset_field_respiration()
		target.metabolic_acid_load = 0
		target.burn_shock = 0
		target.traumatic_shock = 0
		target.hemorrhage_tachycardia = 0
		var/obj/item/organ/internal/heart/heart = target.get_organ_slot(INTERNAL_ORGAN_HEART)
		if(heart)
			heart.field_rhythm = heart.beating ? FIELD_RHYTHM_SINUS : FIELD_RHYTHM_ASYSTOLE
			heart.arrest_seconds = 0
			heart.resuscitation_seconds = 0
	if(!field_trauma && (target.presyncope_stage || target.last_weightbearing_step >= 0 || target.low_delivery_seconds || target.perfusion_unconscious || target.systemic_pain || target.pain_sensitization || target.pain_blackout || target.pain_faint_recovery || target.cardiac_debt))
		target.clear_field_symptoms()
		target.perfusion_unconscious = FALSE
		target.low_delivery_seconds = 0
		target.recovery_seconds = 0
		target.cardiac_debt = 0
		target.update_stat("physiology changed")
	if(HAS_TRAIT(target, TRAIT_NO_BLOOD))
		if(field_trauma)
			if(target.bleed_rate)
				target.bleed_rate = 0
				target.clear_alert(ALERT_BLEEDING)
			target.process_field_trauma(wait / (1 SECONDS))
		return

	if(field_trauma && (target.stat == DEAD || HAS_TRAIT(target, TRAIT_STASIS)))
		return
	if(!field_trauma || (target.blood_volume > BLOOD_VOLUME_SURVIVE && !target.undergoing_cardiac_arrest()))
		restore_blood_volume(target)

	if(HAS_TRAIT(target, TRAIT_GODMODE))
		return // admin abuse

	if(field_trauma)
		var/volume_before_bleeding = target.blood_volume
		process_bleeding(target, field_trauma = TRUE)
		var/seconds = wait / (1 SECONDS)
		target.update_hemorrhage_pulse(volume_before_bleeding - target.blood_volume, seconds)
		target.process_field_trauma(seconds)
	else
		apply_current_blood_level_effect(target)
		process_bleeding(target)

/datum/controller/subsystem/blood/proc/restore_blood_volume(mob/living/carbon/human/target)
	if(target.stat == DEAD)
		return // death human can not restore blood
	if(HAS_TRAIT(target, TRAIT_NO_BLOOD_RESTORE))
		return // specific trait for disable restore blood
	if(target.blood_volume >= BLOOD_VOLUME_NORMAL)
		if(target.dilution_volume > 0)
			target.dilution_volume = max(0, target.dilution_volume - BLOOD_REGENERATION * calculate_reagents_regen_mod(target))
		return
	var/regen_mod = calculate_reagents_regen_mod(target)
	target.AdjustBlood(BLOOD_REGENERATION * regen_mod)

/datum/controller/subsystem/blood/proc/calculate_reagents_regen_mod(mob/living/carbon/human/target)
	// calculate blood regeneration speed-up from reagents
	var/mod = 1
	var/iron_amount = target.reagents.get_reagent_amount(/datum/reagent/iron)
	if(iron_amount > 0)
		mod += round(clamp((iron_amount / 10), 0, 1) * 8, 0.05) // iron speeds up blood regeneration up to x9
	return mod

/datum/controller/subsystem/blood/proc/apply_current_blood_level_effect(mob/living/carbon/human/target)
	if(target.stat == DEAD)
		return // dead humans can not have low blood effect

	switch(target.blood_volume)
		if(BLOOD_VOLUME_PALE to BLOOD_VOLUME_SAFE)
			target.adjust_blood_loss_damage(BLOOD_PALE_DAMAGE)

		if(BLOOD_VOLUME_OKAY to BLOOD_VOLUME_PALE)
			target.adjust_blood_loss_damage(BLOOD_OKAY_DAMAGE)
			if(prob(5))
				target.Confused(2 SECONDS)
				var/symptom = pick("слабость",
					"лёгкое головокружение",
					"небольшую тошноту")
				to_chat(target, span_warning("Вы чувствуете [symptom]."))

		if(BLOOD_VOLUME_BAD to BLOOD_VOLUME_OKAY)
			target.adjust_blood_loss_damage(BLOOD_BAD_DAMAGE)
			if(prob(5))
				target.EyeBlurry(12 SECONDS)
				target.Confused(12 SECONDS)
				var/symptom = pick("сильную слабость",
					"сильное головокружение",
					"нарастающую тошноту",
					"спутанность сознания")
				to_chat(target, span_warning("Вы чувствуете [symptom]."))

		if(BLOOD_VOLUME_SURVIVE to BLOOD_VOLUME_BAD)
			target.adjust_blood_loss_damage(BLOOD_SURVIVE_DAMAGE)
			if(prob(15))
				target.Confused(10 SECONDS)
				target.Slowed(15 SECONDS)
				target.Paralyse(rand(2 SECONDS, 6 SECONDS))
				var/symptom = pick("крайнюю слабость",
					"очень сильное головокружение",
					"невыносимую тошноту",
					"полную дезориентацию")
				to_chat(target, span_warning("Вы чувствуете [symptom]."))

		if(1 to BLOOD_VOLUME_SURVIVE)
			if(!target.undergoing_cardiac_arrest())
				target.set_heartattack(TRUE)
			if(!target.incapacitated)
				target.Stun(30 SECONDS)

		if(-INFINITY to 1)
			target.death()

/datum/controller/subsystem/blood/proc/process_bleeding(mob/living/carbon/human/target, field_trauma = FALSE)
	if(target.stat == DEAD)
		return // dead bodies do not pump blood, so they neither bleed nor cough it up.

	if((field_trauma ? target.field_cryo_suppressed() : target.bodytemperature < TCRYO) || HAS_TRAIT(target, TRAIT_NO_CLONE))
		return // cryosleep or husked people do not pump the blood.

	if(!length(target.bleeding_bodyparts) && !target.bleed_rate)
		return

	var/current_bleed = 0
	var/internal_bleeding_rate = 0
	var/chest_bleeding_rate = 0
	var/head_bleeding_rate = 0
	var/abdominal_bleeding_rate = 0
	var/has_arterial_bleed = FALSE
	// calculate total bleeding from bodyparts
	var/list/bleeding_bodyparts_cache = target.bleeding_bodyparts
	for(var/obj/item/organ/external/bodypart as anything in bleeding_bodyparts_cache)
		if(bodypart.is_robotic())
			target.bleeding_bodyparts -= bodypart
			continue

		if(bodypart.tourniquet) //all bloodloss suppressed
			continue

		if(bodypart.has_internal_bleeding() && !bodypart.vessel_clamp(FALSE))
			var/severity = field_trauma ? bodypart.internal_bleed_severity : 1
			var/source_rate = BODYPART_INTERNAL_BLEEDING * severity * (1 + (severity - 1) * 0.4)
			if(field_trauma)
				source_rate *= bodypart.internal_bleed_fraction()
			if(bodypart.limb_zone == BODY_ZONE_CHEST)
				chest_bleeding_rate += source_rate
			else if(bodypart.limb_zone == BODY_ZONE_HEAD)
				head_bleeding_rate += source_rate
			else if(bodypart.limb_zone == BODY_ZONE_PRECISE_GROIN)
				abdominal_bleeding_rate += source_rate
			internal_bleeding_rate += source_rate

		var/assisted_pressure = bodypart.has_assisted_pressure()
		if(bodypart.has_arterial_bleeding() && !bodypart.vessel_clamp(TRUE) && !assisted_pressure && target.left_hand_bleed_suppress_lib != bodypart && target.right_hand_bleed_suppress_lib != bodypart)
			has_arterial_bleed = TRUE

		if(bodypart.bleeding_amount > 0)
			if(!field_trauma || !bodypart.has_arterial_bleeding())
				var/clot_rate = BLEEDING_DECREASE
				if(field_trauma)
					clot_rate *= bodypart.bleedsuppress > 0 ? 3 : 0.2
				bodypart.bleeding_amount = max(0, bodypart.bleeding_amount - clot_rate)
			if(bodypart.bleedsuppress > bodypart.bleeding_amount)
				bodypart.bleedsuppress = bodypart.bleeding_amount

		var/surface_loss = field_trauma ? bodypart.surface_bleeding() : bodypart.bleeding_amount
		current_bleed += external_bleed_rate(bodypart, field_trauma, assisted_pressure, surface_loss)
		var/embedded_length = length(bodypart.embedded_objects)

		if(surface_loss <= 0 && !bodypart.has_internal_bleeding() && !embedded_length && !bodypart.open && bodypart.fracture != FRACTURE_TYPE_OPEN)
			target.bleeding_bodyparts -= bodypart

	// calculate bleed rate with regenretion and current bleed
	var/prev_bleed_rate = target.bleed_rate
	target.bleed_rate = current_bleed
	//manage alert
	if(prev_bleed_rate <= 0 && target.bleed_rate > 0)
		target.throw_alert(ALERT_BLEEDING, /atom/movable/screen/alert/bleeding)

	if(prev_bleed_rate > 0 && target.bleed_rate <= 0)
		target.clear_alert(ALERT_BLEEDING)

	if(!current_bleed && !internal_bleeding_rate && !has_arterial_bleed)
		return

	var/reagents_bleed_mod = calculate_reagents_bleed_mod(target)
	var/speed_by_volume = get_bloodloss_speed_mod_by_volume(target)
	var/speed_by_bodytemperature = get_bloodloss_speed_mod_by_temperature(target)
	var/total_bleed_mod = reagents_bleed_mod * speed_by_volume * speed_by_bodytemperature

	if(field_trauma)
		var/rate = target.field_electrical_rate()
		var/rhythm = clamp(target.field_heart_rate(electrical_rate = rate) / 76, 0, 1.85)
		total_bleed_mod *= 0.35 + 0.65 * target.effective_blood_flow(rate) * rhythm

	// apply internal bleeding
	if(internal_bleeding_rate)
		var/volume_before_loss = target.blood_volume
		target.bleed_internal(internal_bleeding_rate * total_bleed_mod, !field_trauma)
		if(field_trauma)
			var/lost_per_rate = max(0, volume_before_loss - target.blood_volume) / internal_bleeding_rate
			if(chest_bleeding_rate && target.dna.species.has_organ[INTERNAL_ORGAN_LUNGS])
				var/obj/item/organ/external/chest/chest = target.get_organ(BODY_ZONE_CHEST)
				if(istype(chest))
					chest.pleural_blood += lost_per_rate * chest_bleeding_rate
			if(head_bleeding_rate)
				var/obj/item/organ/internal/brain/brain = target.get_organ_slot(INTERNAL_ORGAN_BRAIN)
				if(brain?.parent_organ_zone == BODY_ZONE_HEAD)
					brain.intracranial_blood += lost_per_rate * head_bleeding_rate
			if(abdominal_bleeding_rate)
				var/obj/item/organ/external/abdomen = target.get_organ(BODY_ZONE_PRECISE_GROIN)
				abdomen?.damage_field_organ(INTERNAL_ORGAN_LIVER, lost_per_rate * abdominal_bleeding_rate * 0.12)
				abdomen?.damage_field_organ(INTERNAL_ORGAN_KIDNEYS, lost_per_rate * abdominal_bleeding_rate * 0.10)

	// apply bleeding
	if(current_bleed)
		target.bleed(current_bleed * total_bleed_mod)

	// make bloodsplatter for arterial bleeding
	if(has_arterial_bleed && (!field_trauma || !target.undergoing_cardiac_arrest()))
		create_arterial_bleeding_splatter(target)

/// External sources visible to the patient. Internal hemorrhage is diagnosed separately.
/datum/controller/subsystem/blood/proc/external_bleed_rate(obj/item/organ/external/part, field_trauma, assisted_pressure, surface_loss, surface_only = FALSE)
	var/mob/living/carbon/human/owner = part.owner
	if(!owner || part.tourniquet || part.is_robotic())
		return 0
	if(isnull(surface_loss))
		surface_loss = field_trauma ? part.surface_bleeding() : part.bleeding_amount
	var/rate = max(0, surface_loss - min(part.bleeding_amount, part.bleedsuppress)) * BLEEDING_MODIFIER * part.bleeding_mod
	if(assisted_pressure || owner.left_hand_bleed_suppress_lib == part)
		rate = max(0, rate - MAX_SUPPRESS_BLEEDING_BY_HAND)
	if(owner.right_hand_bleed_suppress_lib == part)
		rate = max(0, rate - MAX_SUPPRESS_BLEEDING_BY_HAND)
	// Hand pressure only affects surface loss. Do not offer it for a fracture or incision alone.
	if(surface_only)
		return rate
	if(part.has_fracture() && part.fracture == FRACTURE_TYPE_OPEN && !part.is_splinted())
		rate += BODYPART_OPEN_FRACTURE_BLEEDING
	if(part.bleedsuppress > 0)
		for(var/obj/item/embedded as anything in part.embedded_objects)
			if(!field_trauma || !istype(embedded, /obj/item/embedded/lodged_bullet))
				rate += EMBEDDED_ITEM_BLEEDING
	// A field incision already contributes through its own wound, including pressure and clamps.
	if(part.open && !part.field_incision)
		rate += OPEN_BODYPART_BLEEDING
	return rate

/datum/controller/subsystem/blood/proc/calculate_reagents_bleed_mod(mob/living/carbon/human/target)
	// calculate addition bleeding from reagents
	var/mod = 1
	var/heparin_amount = target.reagents.get_reagent_amount(/datum/reagent/heparin)
	if(heparin_amount > 0)
		mod += round(clamp((heparin_amount / 20), 0, 1) * 0.75, 0.05) //heparin worsens existing bleeding

	var/traneksam_amount = target.reagents.get_reagent_amount(/datum/reagent/medicine/traneksam_acid)
	if(traneksam_amount > 0)
		mod -= round(clamp((traneksam_amount / 10), 0, 1) * 0.75, 0.05) //traneksam acid suppress existing bleeding

	return mod

/datum/controller/subsystem/blood/proc/get_bloodloss_speed_mod_by_volume(mob/living/carbon/human/target)
	var/blood_volume_percent = clamp(target.blood_volume / BLOOD_VOLUME_NORMAL, 0, 1)
	return BLOODLOSS_SPEED_BY_VOLUME_MIN + (BLOODLOSS_SPEED_BY_VOLUME_MAX - BLOODLOSS_SPEED_BY_VOLUME_MIN) * blood_volume_percent

/datum/controller/subsystem/blood/proc/get_bloodloss_speed_mod_by_temperature(mob/living/carbon/human/target)
	var/body_temperature = target.get_body_temp_normal()
	if(target.bodytemperature >= body_temperature * 0.75)
		return BLOODLOSS_SPEED_BY_TEMP_MAX

	if(target.bodytemperature <= T0C)
		return BLOODLOSS_SPEED_BY_TEMP_MIN

	var/temperature_percent = clamp((target.bodytemperature - T0C) / (body_temperature * 0.75 - T0C), 0, 1)
	return BLOODLOSS_SPEED_BY_TEMP_MIN + (BLOODLOSS_SPEED_BY_TEMP_MAX - BLOODLOSS_SPEED_BY_TEMP_MIN) * temperature_percent

/datum/controller/subsystem/blood/proc/create_arterial_bleeding_splatter(mob/living/carbon/human/target)
	var/splatter_color = target.get_blood_color()
	if(!splatter_color)
		return
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(target), rand(0, 360), splatter_color)

#undef BLOOD_REGENERATION
#undef BLOOD_PALE_DAMAGE
#undef BLOOD_OKAY_DAMAGE
#undef BLOOD_BAD_DAMAGE
#undef BLOOD_SURVIVE_DAMAGE
#undef BLOODLOSS_SPEED_BY_VOLUME_MAX
#undef BLOODLOSS_SPEED_BY_VOLUME_MIN
#undef BLOODLOSS_SPEED_BY_TEMP_MAX
#undef BLOODLOSS_SPEED_BY_TEMP_MIN
#undef EMBEDDED_ITEM_BLEEDING
#undef OPEN_BODYPART_BLEEDING
#undef BLEEDING_DECREASE
#undef BLEEDING_MODIFIER
#undef BODYPART_INTERNAL_BLEEDING
#undef BODYPART_OPEN_FRACTURE_BLEEDING
#undef MAX_SUPPRESS_BLEEDING_BY_HAND
