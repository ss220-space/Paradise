/// Wound contents are isolated from the bloodstream and cannot react as a beaker.
/// Small fractions matter here: a single uncovered powder tick can use less than 0.04 units.
/datum/reagents/wound/update_total()
	total_volume = 0
	for(var/datum/reagent/reagent as anything in reagent_list)
		if(reagent.volume <= 0.00001)
			del_reagent(reagent.type)
			return
		total_volume += reagent.volume

/datum/field_wound/proc/topical_capacity(datum/reagent/medicine/medicine)
	if(operating || !medicine?.wound_duration || !(istype(src, /datum/field_wound/burn) ? medicine.treats_burn : medicine.treats_brute))
		return 0
	var/needed = FIELD_WOUND_DOSE * (1 - recovery / healing_time)
	// A faster agent can replace a slow course, but a mender cannot keep topping up a paid dose.
	for(var/datum/reagent/medicine/current as anything in reagents?.reagent_list)
		if(current.wound_duration <= medicine.wound_duration)
			needed -= current.volume
	return needed > 0.0001 ? needed : 0

/datum/field_wound/proc/apply_topical(datum/reagent/medicine/medicine, amount)
	var/dose = min(amount, topical_capacity(medicine))
	if(dose <= 0)
		return 0
	if(!reagents)
		reagents = new
	reagents.add_reagent(medicine.type, dose, no_react = TRUE)
	return dose

/// Process the fastest available treatment first. A mixture shares one clock, even on long ticks.
/datum/field_wound/proc/metabolize_topicals(seconds)
	if(!covered)
		seconds /= 3
	var/used = 0
	while(seconds > 0 && reagents.total_volume > 0)
		var/datum/reagent/medicine/active
		for(var/datum/reagent/medicine/candidate as anything in reagents.reagent_list)
			if(!active || candidate.wound_duration < active.wound_duration)
				active = candidate
		if(!active?.wound_duration)
			break
		var/amount = min(active.volume, seconds * FIELD_WOUND_DOSE / active.wound_duration)
		seconds -= amount * active.wound_duration / FIELD_WOUND_DOSE
		used += amount
		reagents.remove_reagent(active.type, amount, TRUE)
		if(seconds < 0.00001)
			break
	if(!reagents.total_volume)
		QDEL_NULL(reagents)
	return healing_time * used / FIELD_WOUND_DOSE

/obj/item/organ/external/proc/can_apply_topical(datum/field_wound/wound)
	return !QDELETED(wound) && (wound in field_wounds) && !wound.operating && !is_robotic() && !is_dead() && open == ORGAN_CLOSED && owner?.uses_field_trauma()

/// Share a single contact dose between compatible sites on this limb (patch) or body (smoke).
/// Weight by the remaining dose, so small injuries never waste another wound's share.
/mob/living/carbon/human/proc/distribute_topical(datum/reagent/medicine/medicine, amount, obj/item/organ/external/local_part, check_clothing = FALSE)
	if(amount <= 0 || stat == DEAD || !uses_field_trauma() || (local_part && local_part.owner != src))
		return 0
	var/list/sites
	var/total = 0
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if((local_part && local_part != part) || !length(part.field_wounds) || part.is_robotic() || part.is_dead() || part.open != ORGAN_CLOSED)
			continue
		var/penetration = check_clothing ? clamp(get_permeability_protection_organ(part) + medicine.clothing_penetration, 0, 1) : 1
		if(!penetration)
			continue
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			var/needed = wound.topical_capacity(medicine)
			if(needed)
				LAZYSET(sites, wound, needed * penetration)
				total += needed
	if(!total)
		return 0
	var/fraction = min(1, amount / total)
	var/applied = 0
	for(var/datum/field_wound/wound as anything in sites)
		applied += wound.apply_topical(medicine, sites[wound] * fraction)
	if(applied)
		SEND_SIGNAL(src, COMSIG_HUMAN_SURFACE_CHANGED)
	return applied

/// Systemic treatment is finite and belongs to a particular wound. One dose cannot
/// be spent on every limb, saved on a healthy patient or carried into a new injury.
#define FIELD_DOSE_SECONDS 4
#define FIELD_MAX_TREATMENT_SECONDS 36

/datum/field_wound/proc/treatment_capacity()
	if(!is_stabilized())
		return 0
	return max(0, min(FIELD_MAX_TREATMENT_SECONDS, healing_time - recovery) - treatment_seconds)

/obj/item/organ/external/proc/accepts_tissue_treatment()
	return !is_robotic() && !is_dead() && !tourniquet && open == ORGAN_CLOSED

/// The two budgets are independent. Skip incompatible sites rather than losing their share.
/mob/living/carbon/human/proc/treat_field_tissue(brute, burn, obj/item/organ/external/local_part, single_part = FALSE)
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_STASIS) || (local_part && local_part.owner != src))
		return FALSE
	var/brute_time = max(0, brute) * FIELD_DOSE_SECONDS
	var/burn_time = max(0, burn) * FIELD_DOSE_SECONDS
	var/brute_capacity = 0
	var/burn_capacity = 0
	var/list/eligible
	// Select eligible wounds once. Numerical damage estimates may be stale or rounded.
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if((local_part && part != local_part) || !part.accepts_tissue_treatment())
			continue
		part.import_field_wounds()
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			var/is_burn = istype(wound, /datum/field_wound/burn)
			if(!(is_burn ? burn_time : brute_time))
				continue
			var/capacity = wound.treatment_capacity()
			if(!capacity)
				continue
			LAZYSET(eligible, wound, capacity)
			if(is_burn)
				burn_capacity += capacity
			else
				brute_capacity += capacity
		if(single_part && length(eligible))
			break
	if(!length(eligible))
		return FALSE
	var/brute_fraction = brute_capacity ? min(1, brute_time / brute_capacity) : 0
	var/burn_fraction = burn_capacity ? min(1, burn_time / burn_capacity) : 0
	for(var/datum/field_wound/wound as anything in eligible)
		wound.treatment_seconds += eligible[wound] * (istype(wound, /datum/field_wound/burn) ? burn_fraction : brute_fraction)
	return TRUE

#undef FIELD_DOSE_SECONDS
#undef FIELD_MAX_TREATMENT_SECONDS

/// Drug and device decisions share the same clinical categories as the medical HUD.
/mob/living/proc/medical_crisis(legacy_threshold = 0)
	return health <= legacy_threshold

/mob/living/carbon/human/medical_crisis(legacy_threshold = 0)
	if(!uses_field_trauma())
		return ..()
	return stat == DEAD || undergoing_cardiac_arrest() || field_condition_band() >= 3

/mob/living/proc/medical_hypoxia(threshold)
	return getOxyLoss() >= threshold

/mob/living/carbon/human/medical_hypoxia(threshold)
	if(!uses_field_trauma())
		return ..()
	return !HAS_TRAIT(src, TRAIT_NO_BREATH) && 100 * (1 - field_saturation()) >= threshold

/// Supernatural or autonomous regeneration can reconstruct exposed tissue. The source
/// must explicitly opt in. Vessel, bone and implant repairs remain separate capabilities.
/mob/living/proc/regenerate_tissue(brute = 0, burn = 0, updating_health = TRUE, internal = FALSE, affect_robotic = FALSE)
	return heal_overall_damage(brute, burn, updating_health, internal, affect_robotic)

/mob/living/carbon/human/regenerate_tissue(brute = 0, burn = 0, updating_health = TRUE, internal = FALSE, affect_robotic = FALSE, obj/item/organ/external/local_part)
	if(!uses_field_trauma())
		return ..(brute, burn, updating_health, internal, affect_robotic)
	if(local_part && local_part.owner != src)
		return STATUS_UPDATE_NONE
	if(HAS_TRAIT(src, TRAIT_STASIS))
		return STATUS_UPDATE_NONE
	var/list/parts = local_part ? list(local_part) : bodyparts
	var/brute_total = 0
	var/burn_total = 0
	var/changed = FALSE
	var/refresh = FALSE
	for(var/obj/item/organ/external/part as anything in parts)
		if(part.is_dead() || (part.is_robotic() && !affect_robotic))
			continue
		if(part.is_robotic())
			brute_total += part.brute_dam
			burn_total += part.burn_dam
			continue
		part.import_field_wounds()
		if(internal && (part.has_fracture() || part.has_internal_bleeding()))
			part.mend_fracture()
			part.stop_internal_bleeding()
			changed = TRUE
		// Use exact residual trauma. Rounded limb readouts can strand tiny wounds.
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			if(istype(wound, /datum/field_wound/burn))
				burn_total += wound.remaining_impact()
			else
				brute_total += wound.remaining_impact()
	var/brute_fraction = brute_total ? clamp(brute / brute_total, 0, 1) : 0
	var/burn_fraction = burn_total ? clamp(burn / burn_total, 0, 1) : 0
	if(brute_fraction || burn_fraction)
		for(var/obj/item/organ/external/part as anything in parts)
			if(part.is_dead())
				continue
			if(part.is_robotic())
				if(!affect_robotic || !(part.brute_dam * brute_fraction || part.burn_dam * burn_fraction))
					continue
				refresh |= part.heal_damage(part.brute_dam * brute_fraction, part.burn_dam * burn_fraction, robo_repair = TRUE, updating_health = FALSE)
				changed = TRUE
			else if(length(part.field_wounds) && part.advance_field_wounds(regenerate_brute = brute_fraction, regenerate_burn = burn_fraction))
				refresh |= part.update_state()
				changed = TRUE
	if(refresh)
		UpdateDamageIcon()
	if(changed && updating_health)
		updatehealth("tissue regeneration")
	return changed ? STATUS_UPDATE_HEALTH : STATUS_UPDATE_NONE

/// A few legacy powers apply a separate dose to each affected body part.
/obj/item/organ/external/proc/regenerate_local_tissue(brute, burn = 0)
	if(!owner?.uses_field_trauma())
		return heal_damage(brute, burn, updating_health = FALSE)
	owner.regenerate_tissue(brute, burn, updating_health = FALSE, local_part = src)
	return FALSE // The regeneration path already refreshed any affected limb icons.

/// Cold halts spontaneous repair. A powered cell with topical cryoxadone supplies its
/// own external treatment pulses, without reducing internal bleeding or knitting bones.
/mob/living/carbon/human/proc/receive_field_cryo()
	var/obj/machinery/atmospherics/unary/cryo_cell/cell = loc
	if(!istype(cell) || !cell.on || cell.occupant != src || bodytemperature >= TCRYO || stat == DEAD || HAS_TRAIT(src, TRAIT_STASIS))
		return STATUS_UPDATE_NONE
	if(!cell.air_contents || cell.air_contents.total_moles() < 10)
		return STATUS_UPDATE_NONE
	var/changed = FALSE
	var/refresh = FALSE
	var/stabilized = FALSE
	var/recovery = 10 * clamp(oxygen_delivery() / 0.55, 0, 1)
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(!part.accepts_tissue_treatment())
			continue
		part.import_field_wounds()
		// Prepare one exposed site per pulse. Previously treated sites heal together.
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			if(stabilized || wound.covered || wound.closed)
				continue
			wound.covered = TRUE
			stabilized = TRUE
			changed = TRUE
			break
		if(recovery && part.advance_field_wounds(seconds = recovery, clotting = 0, cryo_pulse = TRUE))
			refresh |= part.update_state()
			changed = TRUE
	if(refresh || stabilized)
		UpdateDamageIcon()
	return changed ? STATUS_UPDATE_HEALTH : STATUS_UPDATE_NONE

/// Remove the direct suffocation component. Additional gas exchange requires a
/// breathing lung, a viable atmosphere and perfusion. Never create a pulse or a breath.
/mob/living/proc/relieve_hypoxia(amount, updating_health = TRUE)
	return adjustOxyLoss(-amount, updating_health)

/mob/living/carbon/human/relieve_hypoxia(amount, updating_health = TRUE)
	if(!uses_field_trauma())
		return ..()
	if(amount <= 0 || stat == DEAD || HAS_TRAIT(src, TRAIT_STASIS) || HAS_TRAIT(src, TRAIT_NO_BREATH))
		return STATUS_UPDATE_NONE
	var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
	var/flow = effective_blood_flow()
	if(!flow || !istype(lungs) || lungs.is_dead())
		return STATUS_UPDATE_NONE
	var/depth = field_breath_depth()
	var/ceiling = field_oxygen_ceiling(depth, field_ventilation(depth), lungs.field_gas_exchange(), field_assisted_fraction())
	if(ceiling <= 0)
		return STATUS_UPDATE_NONE
	. = ..()
	if(arterial_saturation < ceiling)
		arterial_saturation = min(ceiling, arterial_saturation + min(amount, 8) * 0.01 * flow)
		. |= STATUS_UPDATE_STAT

/// Some medicines are indicated only while the patient is unstable but still perfusing.
/mob/living/proc/medical_distress(lower, upper, minimum_band)
	return health > lower && health < upper

/mob/living/carbon/human/medical_distress(lower, upper, minimum_band)
	if(!uses_field_trauma())
		return ..()
	return stat != DEAD && !undergoing_cardiac_arrest() && field_condition_band() >= minimum_band

/mob/living/carbon/human/proc/treat_field_brain(amount)
	var/obj/item/organ/internal/brain/brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(!istype(brain) || brain.is_robotic() || brain.is_dead() || stat == DEAD || brain.damage >= 120 || HAS_TRAIT(src, TRAIT_STASIS))
		return STATUS_UPDATE_NONE
	var/delivery = oxygen_delivery()
	if(delivery < 0.3)
		return STATUS_UPDATE_NONE
	// Edema can recede, but a hematoma still needs its source controlled.
	brain.cerebral_swelling = max(0, brain.cerebral_swelling - 0.012 * amount * delivery)
	brain.cerebral_contusion = max(0, brain.cerebral_contusion - 0.004 * amount * delivery)
	if(brain.damage <= 100)
		return adjustBrainLoss(-amount * delivery, FALSE)
	return STATUS_UPDATE_NONE

/// Compact bedside readout shared by stationary and mobile treatment chambers.
/mob/living/carbon/human/proc/field_treatment_readout()
	var/wounds = 0
	var/exposed = 0
	var/bleeding = FALSE
	var/has_blood = !HAS_TRAIT(src, TRAIT_NO_BLOOD)
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if(part.is_robotic())
			continue
		if(has_blood && !bleeding)
			bleeding = SSblood.external_bleed_rate(part, TRUE, part.has_assisted_pressure()) > 0
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			wounds++
			if(!wound.can_heal_unaided() && !wound.has_treatment())
				exposed++
	var/masked = HAS_TRAIT(src, TRAIT_FAKEDEATH)
	var/flow = masked ? 0 : effective_blood_flow()
	var/list/data = list(
		"condition" = field_condition_text(),
		"perfusion" = masked ? 0 : round(100 * field_perfusion_pressure(flow)),
		"delivery" = masked ? 0 : round(100 * oxygen_delivery(flow)),
		"wounds" = wounds,
		"unprepared" = exposed,
		"bleeding" = bleeding,
		"metabolites" = round(getToxLoss(), 0.1),
	)
	return data

/// A splash advances clot formation on one minor surface injury. Coagulation must
/// still finish naturally. It cannot seal arteries or stop a deep source.
/mob/living/carbon/human/proc/promote_surface_clot(dose, show_message, zone)
	if(dose < 10 || stat == DEAD || HAS_TRAIT(src, TRAIT_STASIS) || HAS_TRAIT(src, TRAIT_NO_BLOOD) || reagents.has_reagent(/datum/reagent/heparin))
		return FALSE
	var/obj/item/organ/external/target = zone ? get_organ(zone) : null
	var/progress = min(dose * 4, 60) * field_clotting_capacity()
	if(!progress || (zone && !target))
		return FALSE
	for(var/obj/item/organ/external/part as anything in bodyparts)
		if((target && part != target) || !part.accepts_tissue_treatment())
			continue
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			if(wound.grade != 1 || !wound.bleeding() || wound.clot_seconds >= 90)
				continue
			wound.clot_seconds = min(90, wound.clot_seconds + progress)
			if(show_message)
				to_chat(src, span_notice("На поверхности раны образуется сгусток крови."))
			return TRUE
	return FALSE
