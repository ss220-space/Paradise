/obj/item/organ/internal/lungs
	name = "lungs"
	desc = "Парный орган, отвечающий за газообмен между внешней средой и кровотоком организма гуманоида. Эти принадлежали человеку."
	gender = PLURAL
	icon_state = "lungs"
	slot = INTERNAL_ORGAN_LUNGS
	w_class = WEIGHT_CLASS_NORMAL

	/// Our previous breath's partial pressures, in the form gas id -> partial pressure
	var/alist/last_partial_pressures = alist()
	/// List of gas to treat as other gas, in the form list(inital_gas, treat_as, multiplier)
	var/list/treat_as = list()
	/// Alist of procs to run while a gas is present, in the form gas id -> proc_path
	var/alist/breath_present = alist()
	/// Alist of procs to run when a gas is immediately removed from the breath, in the form gas id -> proc_path
	var/alist/breath_lost = alist()
	/// Alist of procs to always run, in the form gas_id -> proc_path
	var/alist/breathe_always = alist()

	/// Gas mixture to breath out when we're done processing a breath
	/// Will get emptied out when it's all done
	var/datum/gas_mixture/immutable/breath_out

	//Breath damage
		//Breath damage
	//These thresholds are checked against what amounts to total_mix_pressure * (gas_type_mols/total_mols)
	var/safe_oxygen_min = 16 // Minimum safe partial pressure of O2, in kPa
	var/safe_oxygen_max = 0
	var/safe_nitro_min = 0
	var/safe_co2_max = 10 // Yes it's an arbitrary value who cares?
	var/safe_plasma_min = 0
	///How much breath partial pressure is a safe amount of plasma. 0 means that we are immune to plasma.
	var/safe_plasma_max = 0.05
	var/n2o_detect_min = 0.08 //Minimum n2o for effects
	var/n2o_para_min = 1 //Sleeping agent
	var/n2o_sleep_min = 5 //Sleeping agent
	var/BZ_trip_balls_min = 1 //BZ gas
	var/BZ_brain_damage_min = 10 //Give people some room to play around without killing the station
	var/gas_stimulation_min = 0.002 // For, Pluoxium, Nitrium and Freon
	///Minimum amount of healium to make you unconscious for 4 seconds
	var/healium_para_min = 3
	///Minimum amount of healium to knock you down for good
	var/healium_sleep_min = 6
	///Minimum amount of helium to affect speech
	var/helium_speech_min = 5
	///Whether these lungs react negatively to miasma
	var/suffers_miasma = TRUE
	// Vars for N2O/healium induced euphoria, stun, and sleep.
	var/n2o_euphoria = EUPHORIA_LAST_FLAG
	var/healium_euphoria = EUPHORIA_LAST_FLAG

	/// All incoming breaths will have their pressure multiplied against this. Higher values allow more air to be breathed at once,
	/// while lower values can cause suffocation in low pressure environments.
	var/received_pressure_mult = 1

	var/oxy_breath_dam_min = MIN_TOXIC_GAS_DAMAGE
	var/oxy_breath_dam_max = MAX_TOXIC_GAS_DAMAGE
	var/oxy_damage_type = OXY
	var/nitro_breath_dam_min = MIN_TOXIC_GAS_DAMAGE
	var/nitro_breath_dam_max = MAX_TOXIC_GAS_DAMAGE
	var/nitro_damage_type = OXY
	var/co2_breath_dam_min = MIN_TOXIC_GAS_DAMAGE
	var/co2_breath_dam_max = MAX_TOXIC_GAS_DAMAGE
	var/co2_damage_type = OXY
	var/plas_breath_dam_min = MIN_TOXIC_GAS_DAMAGE
	var/plas_breath_dam_max = MAX_TOXIC_GAS_DAMAGE
	var/plas_damage_type = TOX

	var/tritium_irradiation_moles_min = 1
	var/tritium_irradiation_moles_max = 15
	var/tritium_irradiation_probability_min = 10
	var/tritium_irradiation_probability_max = 60

	var/antinoblium_irradiation_moles_min = 0.5
	var/antinoblium_irradiation_moles_max = 30
	var/antinoblium_irradiation_probability_min = 5
	var/antinoblium_irradiation_probability_max = 90

	var/cold_message = ", что ваши дыхательные пути замораживаются"
	var/cold_level_1_threshold = COLD_LEVEL_1_THRESHOLD
	var/cold_level_2_threshold = COLD_LEVEL_2_THRESHOLD
	var/cold_level_3_threshold = COLD_LEVEL_3_THRESHOLD
	var/cold_level_1_damage = COLD_GAS_DAMAGE_LEVEL_1 //Keep in mind with gas damage levels, you can set these to be negative, if you want someone to heal, instead.
	var/cold_level_2_damage = COLD_GAS_DAMAGE_LEVEL_2
	var/cold_level_3_damage = COLD_GAS_DAMAGE_LEVEL_3
	var/cold_damage_types = list(BURN = 1)

	var/hot_message = "your face burning and a searing heat"
	var/heat_level_1_threshold = HEAT_LEVEL_1_THRESHOLD
	var/heat_level_2_threshold = HEAT_LEVEL_2_THRESHOLD
	var/heat_level_3_threshold = HEAT_LEVEL_3_THRESHOLD
	var/heat_level_1_damage = HEAT_GAS_DAMAGE_LEVEL_1
	var/heat_level_2_damage = HEAT_GAS_DAMAGE_LEVEL_2
	var/heat_level_3_damage = HEAT_GAS_DAMAGE_LEVEL_3
	var/heat_damage_types = list(BURN = 1)

	var/breath_noise = "steady in- and exhalation"

	var/pulmonary_contusion = 0
	var/contusion_swelling = 0
	/// Local reserve delivered by inhalation. Treatment advances on the organ's physiology clock.
	var/inhaled_pneumalin = 0

/obj/item/organ/internal/lungs/get_ru_names()
	return alist(
		NOMINATIVE = "лёгкие человека",
		GENITIVE = "лёгких человека",
		DATIVE = "лёгким человека",
		ACCUSATIVE = "лёгкие человека",
		INSTRUMENTAL = "лёгкими человека",
		PREPOSITIONAL = "лёгких человека",
	)

/obj/item/organ/internal/lungs/Initialize(mapload)
	. = ..()

	if(heat_damage_types)
		heat_damage_types = string_assoc_list(heat_damage_types)

	if(cold_damage_types)
		cold_damage_types = string_assoc_list(cold_damage_types)

	breath_out = new(BREATH_VOLUME)
	register_reactions()

/obj/item/organ/internal/lungs/proc/register_reactions()
	// Sets up what gases we want to react to, and in what way
	// always is always processed, while_present is called when the gas is in the breath, and on_loss is called right after a gas is lost
	// The naming convention goes like this
	// always : breath_{gas_type}
	// safe/neutral while_present : consume_{gas_type}
	// safe/neutral on_loss : lose_{gas_type}
	// dangerous while_present : too_much_{gas_type}
	// dangerous on_loss : safe_{gas_type}
	// These are reccomendations, if something seems better feel free to ignore them. S a bit vibes based
	if(safe_oxygen_min)
		add_gas_reaction(/datum/gas/oxygen, always = PROC_REF(breathe_oxygen))
	if(safe_oxygen_max)
		add_gas_reaction(/datum/gas/oxygen, while_present = PROC_REF(too_much_oxygen), on_loss = PROC_REF(safe_oxygen))
	add_gas_reaction(/datum/gas/pluoxium, while_present = PROC_REF(consume_pluoxium))
	// We treat a mole of ploux as 8 moles of oxygen
	add_gas_relationship(/datum/gas/pluoxium, /datum/gas/oxygen, PLUOXIUM_PROPORTION)
	if(safe_nitro_min)
		add_gas_reaction(/datum/gas/nitrogen, always = PROC_REF(breathe_nitro))
	if(safe_co2_max)
		add_gas_reaction(/datum/gas/carbon_dioxide, while_present = PROC_REF(too_much_co2), on_loss = PROC_REF(safe_co2))
	if(safe_plasma_min)
		add_gas_reaction(/datum/gas/plasma, always = PROC_REF(breathe_plasma))
	if(safe_plasma_max)
		add_gas_reaction(/datum/gas/plasma, while_present = PROC_REF(too_much_plasma), on_loss = PROC_REF(safe_plasma))
	add_gas_reaction(/datum/gas/bz, while_present = PROC_REF(too_much_bz))
	add_gas_reaction(/datum/gas/freon, while_present = PROC_REF(too_much_freon))
	add_gas_reaction(/datum/gas/halon, while_present = PROC_REF(too_much_halon))
	add_gas_reaction(/datum/gas/healium, while_present = PROC_REF(consume_healium), on_loss = PROC_REF(lose_healium))
	add_gas_reaction(/datum/gas/helium, while_present = PROC_REF(consume_helium), on_loss = PROC_REF(lose_helium))
	add_gas_reaction(/datum/gas/hypernoblium, while_present = PROC_REF(consume_hypernoblium))
	if(suffers_miasma)
		add_gas_reaction(/datum/gas/miasma, while_present = PROC_REF(too_much_miasma), on_loss = PROC_REF(safe_miasma))
	add_gas_reaction(/datum/gas/nitrous_oxide, while_present = PROC_REF(too_much_n2o), on_loss = PROC_REF(safe_n2o))
	add_gas_reaction(/datum/gas/nitrium, while_present = PROC_REF(too_much_nitrium))
	add_gas_reaction(/datum/gas/tritium, while_present = PROC_REF(too_much_tritium))
	add_gas_reaction(/datum/gas/zauker, while_present = PROC_REF(too_much_zauker))
	add_gas_reaction(/datum/gas/antinoblium, while_present = PROC_REF(too_much_antinoblium))

/obj/item/organ/internal/lungs/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF || !is_robotic())
		return
	if(owner)
		var/losstime = 40 SECONDS
		if(HAS_TRAIT(owner, TRAIT_ADVANCED_CYBERIMPLANTS))
			losstime /= 2

		owner.LoseBreath(losstime)

/obj/item/organ/internal/lungs/insert(mob/living/carbon/target, special = ORGAN_MANIPULATION_DEFAULT)
	..()
	target.clear_alert(ALERT_NOT_ENOUGH_OXYGEN)
	target.clear_alert(ALERT_NOT_ENOUGH_CO2)
	target.clear_alert(ALERT_NOT_ENOUGH_NITRO)
	target.clear_alert(ALERT_NOT_ENOUGH_PLASMA)
	target.clear_alert(ALERT_NOT_ENOUGH_N2O)
	update_bronchodilation_alerts()

/obj/item/organ/internal/lungs/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()
	// This is very "manual" I realize, but it's useful to ensure cleanup for gases we're removing happens
	// Avoids stuck alerts and such
	var/static/datum/gas_mixture/immutable/dummy = new(BREATH_VOLUME)
	for(var/gas_id, partial_pressure in last_partial_pressures)
		var/on_loss = breath_lost[gas_id]
		if(!on_loss)
			continue

		call(src, on_loss)(M, dummy, partial_pressure)
	dummy.garbage_collect()

/**
 * Tells the lungs to pay attention to the passed in gas type
 * We'll check for it when breathing, in a few possible ways
 * Accepts 3 optional arguments:
 *
 * proc/while_present * Called while the gas is present in our breath. Return BREATH_LOST to call on_loss afterwards
 * proc/on_loss * Called after we have lost a gas from our breath.
 * proc/always * Always called. Best suited for breathing procs, like oxygen
 *
 * while_present and always get the same arguments (mob/living/carbon/breather, datum/gas_mixture/breath, pp, old_pp)
 * on_loss is almost exactly the same, except it doesn't pass in a current partial pressure, since one isn't avalible
 */
/obj/item/organ/internal/lungs/proc/add_gas_reaction(gas_type, while_present = null, on_loss = null, always = null)
	if(always)
		breathe_always[gas_type] = always

	if(isnull(while_present) && isnull(on_loss))
		return

	if(while_present)
		breath_present[gas_type] = while_present
	if(on_loss)
		breath_lost[gas_type] = on_loss

#define BREATH_RELATIONSHIP_INITIAL_GAS 1
#define BREATH_RELATIONSHIP_CONVERT 2
#define BREATH_RELATIONSHIP_MULTIPLIER 3
/**
 * Tells the lungs to treat the passed in gas type as another passed in gas type
 * Takes the gas to check for as an argument, alongside the gas to convert and the multiplier to use
 * These act in the order of insertion, use that how you will
 */
/obj/item/organ/internal/lungs/proc/add_gas_relationship(gas_type, convert_to, multiplier)
	if(isnull(gas_type) || isnull(convert_to) || multiplier == 0)
		return

	var/list/add = new /list(BREATH_RELATIONSHIP_MULTIPLIER)
	add[BREATH_RELATIONSHIP_INITIAL_GAS] = gas_type
	add[BREATH_RELATIONSHIP_CONVERT] = convert_to
	add[BREATH_RELATIONSHIP_MULTIPLIER] = multiplier
	treat_as += list(add)

/// Clears away a gas relationship. Takes the same args as the initial addition
/obj/item/organ/internal/lungs/proc/remove_gas_relationship(gas_type, convert_to, multiplier)
	if(isnull(gas_type) || isnull(convert_to) || multiplier == 0)
		return

	for(var/packet in treat_as)
		if(packet[BREATH_RELATIONSHIP_INITIAL_GAS] != gas_type)
			continue
		if(packet[BREATH_RELATIONSHIP_CONVERT] != convert_to)
			continue
		if(packet[BREATH_RELATIONSHIP_MULTIPLIER] != multiplier)
			continue
		treat_as -= packet
		return

/// Handles oxygen breathing. Always called by things that need o2, no matter what
/obj/item/organ/internal/lungs/proc/breathe_oxygen(mob/living/carbon/breather, datum/gas_mixture/breath, o2_pp, old_o2_pp, assisted = FALSE)
	if(o2_pp < safe_oxygen_min && !HAS_TRAIT(breather, TRAIT_NO_BREATHLESS_DAMAGE))
		// Not safe to check the old pp because of can_breath_vacuum
		breather.throw_alert(ALERT_NOT_ENOUGH_OXYGEN, /atom/movable/screen/alert/not_enough_oxy)

		var/gas_breathed = handle_suffocation(breather, o2_pp, safe_oxygen_min, breath.moles[/datum/gas/oxygen])
		if(o2_pp)
			breathe_gas_volume(breath, /datum/gas/oxygen, /datum/gas/carbon_dioxide, volume = gas_breathed)
		return

	// If we used to not have enough, clear the alert
	// Note this can be redundant, because of the vacuum check. It is fail safe tho, so it's ok
	if(old_o2_pp < safe_oxygen_min)
		breather.failed_last_breath = FALSE
		breather.clear_alert(ALERT_NOT_ENOUGH_OXYGEN)

	breathe_gas_volume(breath, /datum/gas/oxygen, /datum/gas/carbon_dioxide)
	// Heal mob if not in crit.
	if(!assisted && breather.health >= HEALTH_THRESHOLD_CRIT && breather.getOxyLoss())
		breather.heal_damage_type(HUMAN_MAX_OXYLOSS, OXY)

/// Maximum Oxygen effects. "Too much O2!"
/obj/item/organ/internal/lungs/proc/too_much_oxygen(mob/living/carbon/breather, datum/gas_mixture/breath, o2_pp, old_o2_pp)
	// If too much Oxygen is poisonous.
	if(o2_pp <= safe_oxygen_max)
		if(old_o2_pp > safe_oxygen_max)
			return BREATH_LOST
		return

	var/ratio = (breath.moles[/datum/gas/oxygen] / safe_oxygen_max) * 10
	breather.apply_damage(clamp(ratio, oxy_breath_dam_min, oxy_breath_dam_max), oxy_damage_type, spread_damage = TRUE)
	if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
		breather.throw_alert(ALERT_TOO_MUCH_OXYGEN, /atom/movable/screen/alert/too_much_oxy)
	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(o2_pp * 0.5, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(o2_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))

/// Handles NOT having too much o2. only relevant if safe_oxygen_max has a value
/obj/item/organ/internal/lungs/proc/safe_oxygen(mob/living/carbon/breather, datum/gas_mixture/breath, old_o2_pp)
	breather.clear_alert(ALERT_TOO_MUCH_OXYGEN)

/// Behaves like Oxygen with 8X efficacy, but metabolizes into a reagent.
/obj/item/organ/internal/lungs/proc/consume_pluoxium(mob/living/carbon/breather, datum/gas_mixture/breath, pluoxium_pp, old_pluoxium_pp)
	breathe_gas_volume(breath, /datum/gas/pluoxium)
	// Metabolize to reagent.
	if(pluoxium_pp > gas_stimulation_min)
		var/existing = breather.reagents.get_reagent_amount(/datum/reagent/pluoxium)
		breather.reagents.add_reagent(/datum/reagent/pluoxium, max(0, 1 - existing))

/// If the lungs need Nitrogen to breathe properly, N2 is exchanged with CO2.
/obj/item/organ/internal/lungs/proc/breathe_nitro(mob/living/carbon/breather, datum/gas_mixture/breath, nitro_pp, old_nitro_pp, assisted = FALSE)
	if(nitro_pp < safe_nitro_min && !HAS_TRAIT(breather, TRAIT_NO_BREATHLESS_DAMAGE))
		// Suffocation side-effects.
		// Not safe to check the old pp because of can_breath_vacuum
		if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
			breather.throw_alert(ALERT_NOT_ENOUGH_NITRO, /atom/movable/screen/alert/not_enough_nitro)
		var/gas_breathed = handle_suffocation(breather, nitro_pp, safe_nitro_min, breath.moles[/datum/gas/nitrogen])
		if(nitro_pp)
			breathe_gas_volume(breath, /datum/gas/nitrogen, /datum/gas/carbon_dioxide, volume = gas_breathed)
		return

	if(old_nitro_pp < safe_nitro_min)
		breather.failed_last_breath = FALSE
		breather.clear_alert(ALERT_NOT_ENOUGH_NITRO)

	// Inhale N2, exhale equivalent amount of CO2. Look ma, sideways breathing!
	breathe_gas_volume(breath, /datum/gas/nitrogen, /datum/gas/carbon_dioxide)
	// Heal mob if not in crit.
	if(!assisted && breather.health >= HEALTH_THRESHOLD_CRIT && breather.getOxyLoss())
		breather.heal_damage_type(HUMAN_MAX_OXYLOSS, OXY)

/// Maximum CO2 effects. "Too much CO2!"
/obj/item/organ/internal/lungs/proc/too_much_co2(mob/living/carbon/breather, datum/gas_mixture/breath, co2_pp, old_co2_pp)
	if(co2_pp <= safe_co2_max)
		if(old_co2_pp > safe_co2_max)
			return BREATH_LOST
		return

	if(ishuman(breather))
		var/mob/living/carbon/human/human = breather
		if(human.uses_field_trauma())
			human.throw_alert(ALERT_TOO_MUCH_CO2, /atom/movable/screen/alert/too_much_co2)
			return

	// If it's the first breath with too much CO2 in it, lets start a counter, then have them pass out after 12s or so.
	if(old_co2_pp < safe_co2_max)
		breather.co2overloadtime = world.time

	// CO2 side-effects.
	// Give the mob a chance to notice.
	if(prob(20))
		breather.emote("cough")

	if((world.time - breather.co2overloadtime) > 12 SECONDS)
		if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
			breather.throw_alert(ALERT_TOO_MUCH_CO2, /atom/movable/screen/alert/too_much_co2)
		breather.unconscious(6 SECONDS)
		// Lets hurt em a little, let them know we mean business.
		breather.apply_damage(3, co2_damage_type, spread_damage = TRUE)
		// They've been in here 30s now, start to kill them for their own good!
		if((world.time - breather.co2overloadtime) > 30 SECONDS)
			breather.apply_damage(8, co2_damage_type, spread_damage = TRUE)

/// Handles NOT having too much co2. only relevant if safe_co2_max has a value
/obj/item/organ/internal/lungs/proc/safe_co2(mob/living/carbon/breather, datum/gas_mixture/breath, old_co2_pp)
	// Reset side-effects.
	breather.co2overloadtime = 0
	breather.clear_alert(ALERT_TOO_MUCH_CO2)

/// If the lungs need Plasma to breathe properly, Plasma is exchanged with CO2.
/obj/item/organ/internal/lungs/proc/breathe_plasma(mob/living/carbon/breather, datum/gas_mixture/breath, plasma_pp, old_plasma_pp, assisted = FALSE)
	// Suffocation side-effects.
	if(plasma_pp < safe_plasma_min && !HAS_TRAIT(breather, TRAIT_NO_BREATHLESS_DAMAGE))
		// Could check old_plasma_pp but vacuum breathing hates me
		if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
			breather.throw_alert(ALERT_NOT_ENOUGH_PLASMA, /atom/movable/screen/alert/not_enough_plas)
		// Breathe insufficient amount of Plasma, exhale CO2.
		var/gas_breathed = handle_suffocation(breather, plasma_pp, safe_plasma_min, breath.moles[/datum/gas/plasma])
		if(plasma_pp)
			breathe_gas_volume(breath, /datum/gas/plasma, /datum/gas/carbon_dioxide, volume = gas_breathed)
		return

	if(old_plasma_pp < safe_plasma_min)
		breather.failed_last_breath = FALSE
		breather.clear_alert(ALERT_NOT_ENOUGH_PLASMA)
	// Inhale Plasma, exhale equivalent amount of CO2.
	breathe_gas_volume(breath, /datum/gas/plasma, /datum/gas/carbon_dioxide)
	// Heal mob if not in crit.
	if(!assisted && breather.health >= HEALTH_THRESHOLD_CRIT && breather.getOxyLoss())
		breather.heal_damage_type(HUMAN_MAX_OXYLOSS, OXY)

/// Maximum Plasma effects. "Too much Plasma!"
/obj/item/organ/internal/lungs/proc/too_much_plasma(mob/living/carbon/breather, datum/gas_mixture/breath, plasma_pp, old_plasma_pp)
	if(plasma_pp <= safe_plasma_max)
		if(old_plasma_pp > safe_plasma_max)
			return BREATH_LOST
		return

	if(old_plasma_pp < safe_plasma_max)
		if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
			breather.throw_alert(ALERT_TOO_MUCH_PLASMA, /atom/movable/screen/alert/too_much_plas)

	var/ratio = (breath.moles[/datum/gas/plasma] / safe_plasma_max) * 10
	breather.apply_damage(clamp(ratio, plas_breath_dam_min, plas_breath_dam_max), plas_damage_type, spread_damage = TRUE)
	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(plasma_pp * 0.5, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(plasma_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))

/// Resets plasma side effects
/obj/item/organ/internal/lungs/proc/safe_plasma(mob/living/carbon/breather, datum/gas_mixture/breath, old_plasma_pp)
	breather.clear_alert(ALERT_TOO_MUCH_PLASMA)

/// Too much funny gas, time to get brain damage
/obj/item/organ/internal/lungs/proc/too_much_bz(mob/living/carbon/breather, datum/gas_mixture/breath, bz_pp, old_bz_pp)
	if(bz_pp > BZ_trip_balls_min)
		breather.reagents.add_reagent(/datum/reagent/bz_metabolites, clamp(bz_pp, 1, 5))
	if(bz_pp > BZ_brain_damage_min && prob(33))
		breather.adjust_organ_loss(INTERNAL_ORGAN_BRAIN, 3, 150)

/// Breathing in refridgerator coolent, shit's caustic
/obj/item/organ/internal/lungs/proc/too_much_freon(mob/living/carbon/breather, datum/gas_mixture/breath, freon_pp, old_freon_pp)
	// Inhale Freon. Exhale nothing.
	breathe_gas_volume(breath, /datum/gas/freon)
	if(freon_pp > gas_stimulation_min)
		breather.reagents.add_reagent(/datum/reagent/freon, 1)
	if(freon_pp > 40)
		breather.emote("gasp")
		breather.adjustFireLoss(15)
		if(prob(freon_pp / 2))
			to_chat(breather, span_alert("Ваше горло сжимается!"))
			breather.AdjustSilence(6 SECONDS, bound_upper = 6 SECONDS)
	else
		breather.adjustFireLoss(freon_pp / 4)
	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(freon_pp * 0.5, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(freon_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))


/// Breathing in halon, convert it to a reagent
/obj/item/organ/internal/lungs/proc/too_much_halon(mob/living/carbon/breather, datum/gas_mixture/breath, halon_pp, old_halon_pp)
	// Inhale Halon. Exhale nothing.
	breathe_gas_volume(breath, /datum/gas/halon)
	// Metabolize to reagent.
	if(halon_pp > gas_stimulation_min)
		breather.adjustOxyLoss(5)
		breather.reagents.add_reagent(/datum/reagent/halon, max(0, 1 - breather.reagents.get_reagent_amount(/datum/reagent/halon)))

/// Sleeping gas with healing properties.
/obj/item/organ/internal/lungs/proc/consume_healium(mob/living/carbon/breather, datum/gas_mixture/breath, healium_pp, old_healium_pp)
	breathe_gas_volume(breath, /datum/gas/healium)
	// Euphoria side-effect.
	if(healium_pp > gas_stimulation_min)
		if(prob(15))
			to_chat(breather, span_alert("У вас кружится голова, а лёгкие горят!"))
			healium_euphoria = EUPHORIA_ACTIVE
			breather.emote("gasp")
	else
		healium_euphoria = EUPHORIA_INACTIVE
	// Stun/Sleep side-effects.
	if(healium_pp > healium_para_min && !breather.IsSleeping() && prob(30))
		breather.Sleeping(rand(3 SECONDS, 5 SECONDS))
	// Metabolize to reagent when concentration is high enough.
	if(healium_pp > healium_sleep_min)
		breather.reagents.add_reagent(/datum/reagent/healium, max(0, 1 - breather.reagents.get_reagent_amount(/datum/reagent/healium)))

/// Lose healium side effects
/obj/item/organ/internal/lungs/proc/lose_healium(mob/living/carbon/breather, datum/gas_mixture/breath, old_healium_pp)
	healium_euphoria = EUPHORIA_INACTIVE

/// Activates helium speech when partial pressure gets high enough
/obj/item/organ/internal/lungs/proc/consume_helium(mob/living/carbon/breather, datum/gas_mixture/breath, helium_pp, old_helium_pp)
	breathe_gas_volume(breath, /datum/gas/helium)
	if(helium_pp > helium_speech_min)
		if(old_helium_pp <= helium_speech_min)
			RegisterSignal(breather, COMSIG_MOB_SAY, PROC_REF(handle_helium_speech), override = TRUE)
	else
		if(old_helium_pp > helium_speech_min)
			UnregisterSignal(breather, COMSIG_MOB_SAY)

/// Lose helium high pitched voice
/obj/item/organ/internal/lungs/proc/lose_helium(mob/living/carbon/breather, datum/gas_mixture/breath, old_helium_pp)
	UnregisterSignal(breather, COMSIG_MOB_SAY)

/// React to speach while hopped up on the high pitched voice juice
/obj/item/organ/internal/lungs/proc/handle_helium_speech(mob/living/carbon/breather, message, verb = "говор[PLUR_IT_YAT(src)]", sanitize = TRUE, ignore_speech_problems = FALSE, ignore_atmospherics = FALSE, ignore_languages = FALSE)
	SIGNAL_HANDLER
	return COMPONENT_SMALL_SPEECH

/// Gain hypernob effects if we have enough of the stuff
/obj/item/organ/internal/lungs/proc/consume_hypernoblium(mob/living/carbon/breather, datum/gas_mixture/breath, hypernob_pp, old_hypernob_pp)
	breathe_gas_volume(breath, /datum/gas/hypernoblium)
	if(hypernob_pp > gas_stimulation_min)
		var/existing = breather.reagents.get_reagent_amount(/datum/reagent/hypernoblium)
		breather.reagents.add_reagent(/datum/reagent/hypernoblium, max(0, 1 - existing))

/// Breathing in the stink gas
/obj/item/organ/internal/lungs/proc/too_much_miasma(mob/living/carbon/breather, datum/gas_mixture/breath, miasma_pp, old_miasma_pp)
	// Inhale Miasma. Exhale nothing.
	breathe_gas_volume(breath, /datum/gas/miasma)
	// Miasma side effects
	if(prob(0.5 * miasma_pp))
		for(var/datum/disease as anything in breather.diseases)
			if(is_type_in_list(disease, GLOB.floor_diseases))
				return
		var/random_disease = pick_weight_classic(GLOB.floor_diseases)
		var/datum/disease/inflicted_disease = new random_disease
		inflicted_disease.Contract(breather)
	if(HAS_TRAIT(breather, TRAIT_ANOSMIA)) //Anosmia quirk holder cannot smell miasma, but can get diseases from it.
		return
	switch(miasma_pp)
		if(0.25 to 5)
			// At lower pp, give out a little warning
			//breather.clear_mood_event("smell")
			if(prob(5))
				to_chat(breather, span_notice("В воздухе неприятно пахнет."))
		if(5 to 15)
			//At somewhat higher pp, warning becomes more obvious
			if(prob(15))
				to_chat(breather, span_warning("Вы чувствуете ужасный запах гнили в этой комнате."))
				//breather.add_mood_event("smell", /datum/mood_event/disgust/bad_smell)
		if(15 to 30)
			//Small chance to vomit. By now, people have internals on anyway
			if(prob(5))
				to_chat(breather, span_warning("Вонь разлагающихся трупов невыносима!"))
				//breather.add_mood_event("smell", /datum/mood_event/disgust/nauseating_stench)
				breather.vomit(VOMIT_CATEGORY_DEFAULT)
		if(30 to INFINITY)
			//Higher chance to vomit. Let the horror start
			if(prob(15))
				to_chat(breather, span_warning("Вонь разлагающихся трупов невыносима!"))
				//breather.add_mood_event("smell", /datum/mood_event/disgust/nauseating_stench)
				breather.vomit(VOMIT_CATEGORY_DEFAULT)
		//else
			//breather.clear_mood_event("smell")
	// In a full miasma atmosphere with 101.34 pKa, about 10 disgust per breath, is pretty low compared to threshholds
	// Then again, this is a purely hypothetical scenario and hardly reachable
	breather.AdjustDisgust(0.1 * miasma_pp)

/// We're free from the stick, clear out its impacts
/obj/item/organ/internal/lungs/proc/safe_miasma(mob/living/carbon/breather, datum/gas_mixture/breath, old_miasma_pp)
	// Clear out moods when immune to miasma, or if there's no miasma at all.
	//breather.clear_mood_event("smell")
	return

/// Causes random euphoria and giggling. Large amounts knock you down
/obj/item/organ/internal/lungs/proc/too_much_n2o(mob/living/carbon/breather, datum/gas_mixture/breath, n2o_pp, old_n2o_pp)
	if(n2o_pp < n2o_para_min)
		// Small amount of N2O, small side-effects.
		if(n2o_pp <= n2o_detect_min)
			if(old_n2o_pp > n2o_detect_min)
				return BREATH_LOST
			return
		// No alert for small amounts, but the mob randomly feels euphoric.
		if(old_n2o_pp >= n2o_para_min || old_n2o_pp <= n2o_detect_min)
			breather.clear_alert(ALERT_TOO_MUCH_N2O)

		if(prob(20))
			n2o_euphoria = EUPHORIA_ACTIVE
			breather.emote(pick("giggle", "laugh"))
			breather.SetDruggy(30 SECONDS)
		else
			n2o_euphoria = EUPHORIA_INACTIVE
		return

	// More N2O, more severe side-effects. Causes stun/sleep.
	if(old_n2o_pp < n2o_para_min)
		if(!HAS_TRAIT(breather, TRAIT_ANOSMIA))
			breather.throw_alert(ALERT_TOO_MUCH_N2O, /atom/movable/screen/alert/too_much_n2o)
	n2o_euphoria = EUPHORIA_ACTIVE

	// give them one second of grace to wake up and run away a bit!
	if(!HAS_TRAIT(breather, TRAIT_SLEEPIMMUNE))
		breather.unconscious(6 SECONDS)
	// Enough to make the mob sleep.
	if(n2o_pp > n2o_sleep_min)
		breather.Sleeping(min(breather.AmountSleeping() + 100, 200))

/// N2O side-effects. "Too much N2O!"
/obj/item/organ/internal/lungs/proc/safe_n2o(mob/living/carbon/breather, datum/gas_mixture/breath, old_n2o_pp)
	n2o_euphoria = EUPHORIA_INACTIVE
	breather.clear_alert(ALERT_TOO_MUCH_N2O)

// Breathe in nitrium. It's helpful, but has nasty side effects
/obj/item/organ/internal/lungs/proc/too_much_nitrium(mob/living/carbon/breather, datum/gas_mixture/breath, nitrium_pp, old_nitrium_pp)
	breathe_gas_volume(breath, /datum/gas/nitrium)

	if(prob(20))
		breather.emote("burp")

	if(prob(5))
		breather.AdjustDizzy(1.5 SECONDS)

	// Random chance to inflict side effects increases with pressure.
	if((prob(nitrium_pp) && (nitrium_pp > 15)))
		// Nitrium side-effect.
		breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(nitrium_pp * 0.1, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))
	// Metabolize to reagents.
	if(nitrium_pp > 5)
		var/existing = breather.reagents.get_reagent_amount(/datum/reagent/nitrium_low_metabolization)
		breather.reagents.add_reagent(/datum/reagent/nitrium_low_metabolization, max(0, 2 - existing))
	if(nitrium_pp > 10)
		var/existing = breather.reagents.get_reagent_amount(/datum/reagent/nitrium_high_metabolization)
		breather.reagents.add_reagent(/datum/reagent/nitrium_high_metabolization, max(0, 2 - existing))

/// Radioactive, green gas. Toxin damage, and a radiation chance
/obj/item/organ/internal/lungs/proc/too_much_tritium(mob/living/carbon/breather, datum/gas_mixture/breath, trit_pp, old_trit_pp)
	var/gas_breathed = breathe_gas_volume(breath, /datum/gas/tritium)
	var/moles_visible = GLOB.meta_gas_info[META_GAS_MOLES_VISIBLE][/datum/gas/tritium] * BREATH_PERCENTAGE
	// Tritium side-effects.
	if(gas_breathed > moles_visible)
		var/ratio = gas_breathed * 15
		breather.adjustToxLoss(clamp(ratio, MIN_TOXIC_GAS_DAMAGE, MAX_TOXIC_GAS_DAMAGE))
	// If you're breathing in half an atmosphere of radioactive gas, you fucked up.
	if((trit_pp > tritium_irradiation_moles_min) && SSradiation.can_irradiate_basic(breather))
		var/lerp_scale = min(tritium_irradiation_moles_max, trit_pp - tritium_irradiation_moles_min) / (tritium_irradiation_moles_max - tritium_irradiation_moles_min)
		var/chance = LERP(tritium_irradiation_probability_min, tritium_irradiation_probability_max, lerp_scale)
		if(prob(chance))
			breather.AddComponent(/datum/component/irradiated)
	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(trit_pp * 1, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(trit_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))

/// Extremelly radioactive gas with severe toxin damage
/obj/item/organ/internal/lungs/proc/too_much_antinoblium(mob/living/carbon/breather, datum/gas_mixture/breath, antinoblium_pp, old_antinoblium_pp)
	var/gas_breathed = breathe_gas_volume(breath, /datum/gas/antinoblium)
	var/moles_visible = GLOB.meta_gas_info[META_GAS_MOLES_VISIBLE][/datum/gas/antinoblium] * BREATH_PERCENTAGE
	// more severe side effects than trit
	if(gas_breathed > moles_visible)
		var/ratio = gas_breathed * 30
		breather.adjustToxLoss(clamp(ratio, MIN_TOXIC_GAS_DAMAGE, MAX_TOXIC_GAS_DAMAGE))
	if((antinoblium_pp > antinoblium_irradiation_moles_min) && SSradiation.can_irradiate_basic(breather))
		var/lerp_scale = min(antinoblium_irradiation_moles_max, antinoblium_pp - antinoblium_irradiation_moles_min) / (antinoblium_irradiation_moles_max - antinoblium_irradiation_moles_min)
		var/chance = LERP(antinoblium_irradiation_probability_min, antinoblium_irradiation_probability_max, lerp_scale)
		if(prob(chance))
			breather.AddComponent(/datum/component/irradiated)

	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(antinoblium_pp * 1, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(antinoblium_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))

/// Really toxic stuff, very much trying to kill you
/obj/item/organ/internal/lungs/proc/too_much_zauker(mob/living/carbon/breather, datum/gas_mixture/breath, zauker_pp, old_zauker_pp)
	breathe_gas_volume(breath, /datum/gas/zauker)
	// Metabolize to reagent.
	if(zauker_pp > gas_stimulation_min)
		var/existing = breather.reagents.get_reagent_amount(/datum/reagent/zauker)
		breather.reagents.add_reagent(/datum/reagent/zauker, max(0, 1 - existing))

	breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, clamp(zauker_pp * 2, MIN_TOXIC_GAS_LUNG_DAMAGE, MAX_TOXIC_GAS_LUNG_DAMAGE))
	if(prob(zauker_pp))
		to_chat(breather, span_alert("Вы чувствуете жжение в груди."))

/**
 * This proc tests if the lungs can breathe, if they can breathe a given gas mixture, and throws/clears gas alerts.
 * It does this by calling subprocs "registered" to pay attention to different gas types
 * There's also support for gases that should always be checked for, and procs that should run when a gas is finished
 *
 *
 * Returns TRUE if the breath was successful, or FALSE if otherwise.
 *
 * Arguments:
 * * breath: A gas mixture to test, or null.
 * * breather: A carbon mob that is using the lungs to breathe.
 * * assisted: The physiology tick handles oxygen delivery for a ventilator breath.
 */
/obj/item/organ/internal/lungs/proc/check_breath(datum/gas_mixture/breath, mob/living/carbon/human/breather, assisted = FALSE)
	if(HAS_TRAIT(breather, TRAIT_GODMODE))
		breather.failed_last_breath = FALSE
		breather.clear_alert(ALERT_NOT_ENOUGH_OXYGEN)
		return FALSE

	if(HAS_TRAIT(breather, TRAIT_NO_BREATH))
		return FALSE

	// If the breath is falsy or "null", we can use the backup empty_breath.
	if(!breath)
		var/static/datum/gas_mixture/immutable/empty_breath = new(BREATH_VOLUME)
		empty_breath.initial_temperature = 0
		empty_breath.garbage_collect()
		breath = empty_breath

	// Indicates if there are moles of gas in the breath.
	var/has_moles = breath.total_moles() != 0

	// Check for moles of gas and handle partial pressures / special conditions.
	if(has_moles)
		// Breath has more than 0 moles of gas.
		// Route gases through mask filter if breather is wearing one.
		var/obj/item/clothing/mask/worn_mask = breather.get_item_by_slot(ITEM_SLOT_MASK)
		if(istype(worn_mask) && worn_mask.has_filter)
			breath = worn_mask.consume_filter(breath)
	// Breath has 0 moles of gas, and we can breathe space
	else if(HAS_TRAIT(breather, TRAIT_NO_BREATHLESS_DAMAGE))
		// The lungs can breathe anyways. What are you? Some bottom-feeding, scum-sucking algae eater?
		breather.failed_last_breath = FALSE
		// Vacuum-adapted lungs regenerate oxyloss even when breathing nothing.
		if((breather.health >= HEALTH_THRESHOLD_CRIT) && breather.oxyloss)
			breather.adjustOxyLoss(-5)
	else
		// Can't breathe!
		breather.failed_last_breath = TRUE


	// The list of gases in the breath.
	var/list/breath_moles = breath.moles
	// Copy the breath's temperature into breath_out to avoid cooling the output breath down unfairly
	breath_out.set_temperature(breath.temperature())

	//var/old_euphoria = (n2o_euphoria == EUPHORIA_ACTIVE || healium_euphoria == EUPHORIA_ACTIVE)

	// Cache for sonic speed
	var/alist/last_partial_pressures = src.last_partial_pressures
	var/alist/breathe_always = src.breathe_always
	var/alist/breath_present = src.breath_present
	var/alist/breath_lost = src.breath_lost

	// Build out our partial pressures, for use as we go
	var/alist/partial_pressures = alist()
	for(var/gas_id, amount in breath_moles)
		partial_pressures[gas_id] = breath.get_breath_partial_pressure(amount * received_pressure_mult)

	// Treat gas as other types of gas
	for(var/list/conversion_packet in treat_as)
		var/read_from = conversion_packet[BREATH_RELATIONSHIP_INITIAL_GAS]
		if(!partial_pressures[read_from])
			continue
		var/convert_into = conversion_packet[BREATH_RELATIONSHIP_CONVERT]
		partial_pressures[convert_into] += partial_pressures[read_from] * conversion_packet[BREATH_RELATIONSHIP_MULTIPLIER]
		if(partial_pressures[convert_into] <= 0)
			partial_pressures -= convert_into // No negative values jeremy

	if(breather.uses_field_trauma() && (has_moles || !breather.AmountLoseBreath()))
		sample_field_gases(breather, partial_pressures[/datum/gas/oxygen], partial_pressures[/datum/gas/nitrogen], partial_pressures[/datum/gas/plasma], partial_pressures[/datum/gas/carbon_dioxide], assisted)

	// First, we breathe the stuff that always wants to be processed
	// This is typically things like o2, stuff the mob needs to live
	// Ensures the gas will always be instanciated, so people can interact with it safely
	for(var/breath_id, inhale in breathe_always)
		var/partial_pressure = partial_pressures[breath_id] || 0
		var/old_partial_pressure = last_partial_pressures[breath_id] || 0
		call(src, inhale)(breather, breath, partial_pressure, old_partial_pressure, assisted)

	// Now we'll handle the callbacks that want to be run conditionally off our current breath
	for(var/gas_id in breath_moles)
		var/when_present = breath_present[gas_id]
		if(!when_present)
			continue

		var/reaction = call(src, when_present)(breather, breath, partial_pressures[gas_id], last_partial_pressures[gas_id])
		if(reaction == BREATH_LOST)
			var/on_lose = breath_lost[gas_id]
			if(on_lose)
				call(src, on_lose)(breather, breath, partial_pressures[gas_id], last_partial_pressures[gas_id])

	// Finally, we'll run the callbacks that aren't in breath_gases, but WERE in our last breath
	for(var/gas_id, partial_pressure in last_partial_pressures)
		// If we still have it, go away
		if(partial_pressures[gas_id])
			continue
		var/on_loss = breath_lost[gas_id]
		if(!on_loss)
			continue

		call(src, on_loss)(breather, breath, partial_pressure)

	src.last_partial_pressures = partial_pressures
	/*
	// Handle chemical euphoria mood event, caused by gases such as N2O or healium.
	var/new_euphoria = (n2o_euphoria == EUPHORIA_ACTIVE || healium_euphoria == EUPHORIA_ACTIVE)
	if(!old_euphoria && new_euphoria)
		breather.add_mood_event("chemical_euphoria", /datum/mood_event/chemical_euphoria)
	else if(old_euphoria && !new_euphoria)
		breather.clear_mood_event("chemical_euphoria")
	*/
	if(has_moles)
		handle_breath_temperature(breath, breather)
		// Merge breath_out into breath. They're kept seprerate before now to ensure stupid like, order of operations shit doesn't happen
		// But that time has passed
		breath.merge(breath_out)
		// Resets immutable gas_mixture to empty.
		breath_out.garbage_collect()

	breath.garbage_collect()
	// Returning FALSE indicates the breath failed.
	if(!breather.failed_last_breath)
		return TRUE

/// Remove gas from breath. If output_gas is given, transfers the removed gas to the lung's gas_mixture.
/// Removes 100% of the given gas type unless given a volume argument.
/// Returns the amount of gas theoretically removed.
/obj/item/organ/internal/lungs/proc/breathe_gas_volume(datum/gas_mixture/breath, remove_id, exchange_id = null, volume = INFINITY)
	var/list/breath_moles = breath.moles
	volume = min(volume, breath_moles[remove_id])
	breath_moles[remove_id] -= volume
	if(exchange_id)
		breath_out.moles[exchange_id] += volume
	return volume

/// Applies suffocation side-effects to a given Human, scaling based on ratio of required pressure VS "true" pressure.
/// If pressure is greater than 0, the return value will represent the amount of gas successfully breathed.
/obj/item/organ/internal/lungs/proc/handle_suffocation(mob/living/carbon/human/suffocator = null, breath_pp = 0, safe_breath_min = 0, mole_count = 0)
	. = 0
	// Can't suffocate without a Human, or without minimum breath pressure.
	if(isnull(suffocator) || safe_breath_min <= 0)
		return

	// Mob is suffocating.
	suffocator.failed_last_breath = TRUE
	// Give them a chance to notice something is wrong.
	if(!suffocator.uses_field_trauma() && prob(25))
		suffocator.emote("gasp")

	// note: this is where crit damage is handled for mobs that breathe
	var/oxy_damage_dealt = SUFFOCATION_OXYLOSS
	if(breath_pp > 0)
		// we got a partial breath, scale the damage based on how much we got
		oxy_damage_dealt *= ((safe_breath_min - breath_pp) / safe_breath_min)
		. = mole_count

	// in hard crit, suffocation damage is reduced significantly (or to zero if the relevant trait is present)
	if(suffocator.health <= HEALTH_THRESHOLD_CRIT)
		oxy_damage_dealt *= /*(HAS_TRAIT(suffocator, TRAIT_NOCRITDAMAGE) ? 0 :*/ SUFFOCATION_OXYLOSS_CRIT_MODIFIER/*)*/

	if(isspaceturf(suffocator.loc))
		oxy_damage_dealt *= 2

	if(oxy_damage_dealt > 0 && !suffocator.uses_field_trauma())
		suffocator.apply_damage(oxy_damage_dealt, OXY)
	return .

/obj/item/organ/internal/lungs/proc/handle_breath_temperature(datum/gas_mixture/breath, mob/living/carbon/human/breather) // called by human/life, handles temperatures
	var/breath_temperature = breath.temperature()
	breath.set_temperature(breather.bodytemperature) // The air you breathe out should match your body temperature

	if((breath_temperature > cold_level_1_threshold) && (breath_temperature < heat_level_1_threshold))
		return // safe air that isn't too hot or cold

	if(!HAS_TRAIT(breather, TRAIT_RESIST_COLD)) // COLD DAMAGE
		var/cold_modifier = abs(breather.dna.species.coldmod * breather.physiology.cold_mod)
		var/breath_effect_prob = 0
		var/cold_damage = 0
		if(breath_temperature <= cold_level_3_threshold)
			cold_damage = cold_level_3_damage
			breath_effect_prob = 100
			breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, TEMPERATURE_LUNG_DAMAGE)
		else if(breath_temperature <= cold_level_2_threshold)
			cold_damage = cold_level_2_damage
			breath_effect_prob = 50
		else if(breath_temperature <= cold_level_1_threshold)
			cold_damage = cold_level_1_damage
			breath_effect_prob = 25

		if(cold_damage)
			for(var/damage_type, value in cold_damage_types)
				breather.apply_damage(cold_damage * cold_modifier * value, damage_type, spread_damage = TRUE)

		if(breath_temperature <= cold_level_1_threshold)
			if(prob(sqrt(breath_effect_prob) * 4))
				to_chat(breather, span_warning("Вы чувствуете[cold_message] в [declent_ru(DATIVE)]!"))
				if(prob(50))
					breather.emote("shiver")
			if(prob(breath_effect_prob))
				// Breathing into your mask, no particle. We can add fogged up glasses later
				if(breather.is_mouth_covered())
					return
				// Even though breathing via internals TECHNICALLY exhales into the environment, we'll still block it
				if(breather.internal || breather.external)
					return
				emit_breath_particle(breather, /particles/fog/breath)

	if(!HAS_TRAIT(breather, TRAIT_RESIST_HEAT)) // HEAT DAMAGE
		var/heat_modifier = abs(breather.dna.species.heatmod * breather.physiology.heat_mod)
		var/heat_message_prob = 0
		var/heat_damage = 0
		if(breath_temperature >= heat_level_3_threshold)
			heat_damage = heat_level_3_damage
			heat_message_prob = 100
			breather.adjust_organ_loss(INTERNAL_ORGAN_LUNGS, TEMPERATURE_LUNG_DAMAGE)
		else if(breath_temperature >= heat_level_2_threshold)
			heat_damage = heat_level_2_damage
			heat_message_prob = 50
		else if(breath_temperature >= heat_level_1_threshold)
			heat_damage = heat_level_1_damage
			heat_message_prob = 25

		if(heat_damage)
			for(var/damage_type, value in heat_damage_types)
				breather.apply_damage(heat_damage * heat_modifier * value, damage_type, spread_damage = TRUE)

		if(breath_temperature >= heat_level_1_threshold)
			if(prob(sqrt(heat_message_prob) * 4))
				to_chat(breather, span_warning("Вы чувствуете[hot_message] в [declent_ru(DATIVE)]!"))

/// Creates a particle effect off the mouth of the passed mob.
/obj/item/organ/internal/lungs/proc/emit_breath_particle(mob/living/carbon/human/breather, particle_type)
	ASSERT(ispath(particle_type, /particles))

	var/obj/effect/abstract/particle_holder/holder = new(breather, particle_type)
	var/particles/breath_particle = holder.particles
	var/breath_dir = breather.dir

	var/list/particle_grav = list(0, 0.1, 0)
	var/list/particle_pos = list(0, /*breather.mob_height + 2*/14, 0)
	if(breath_dir & NORTH)
		particle_grav[2] = 0.2
		breath_particle.rotation = pick(-45, 45)
		// Layer it behind the mob since we're facing away from the camera
		holder.pixel_w -= 4
		holder.pixel_y += 4
	if(breath_dir & WEST)
		particle_grav[1] = -0.2
		particle_pos[1] = -5
		breath_particle.rotation = -45
	if(breath_dir & EAST)
		particle_grav[1] = 0.2
		particle_pos[1] = 5
		breath_particle.rotation = 45
	if(breath_dir & SOUTH)
		particle_grav[2] = 0.2
		breath_particle.rotation = pick(-45, 45)
		// Shouldn't be necessary but just for parity
		holder.pixel_w += 4
		holder.pixel_y -= 4

	breath_particle.gravity = particle_grav
	breath_particle.position = particle_pos

	QDEL_IN(holder, breath_particle.lifespan)

/obj/item/organ/internal/lungs/on_life()
	if(owner?.uses_field_trauma())
		// The respiration tick handles all visible signs for this profile.
		if(is_bruised() && owner.field_respiratory_rate() && prob(4))
			owner.AdjustLoseBreath(10 SECONDS)
		return
	if(germ_level > INFECTION_LEVEL_ONE)
		if(prob(5))
			owner.emote("cough")		//respitory tract infection

	if(is_bruised())
		if(prob(2))
			owner.custom_emote(EMOTE_AUDIBLE, "отхаркива%(ет,ют)% кровь!")
			owner.bleed(1)
		if(prob(4))
			owner.custom_emote(EMOTE_VISIBLE, "задыха%(ет,ют)%ся!")
			owner.AdjustLoseBreath(10 SECONDS)

/// Sample the gas supplied by a chamber or by assisted ventilation outside the normal breath callback.
/obj/item/organ/internal/lungs/proc/sample_field_atmosphere(mob/living/carbon/human/H, datum/gas_mixture/gas, assisted = FALSE)
	var/pressure_per_mole = gas?.volume > 0 ? received_pressure_mult * R_IDEAL_GAS_EQUATION * gas.temperature() / gas.volume : 0
	if(!pressure_per_mole)
		sample_field_gases(H, 0, 0, 0, 0, assisted)
		return
	sample_field_gases(H, (gas.moles[/datum/gas/oxygen] + PLUOXIUM_PROPORTION * gas.moles[/datum/gas/pluoxium]) * pressure_per_mole, gas.moles[/datum/gas/nitrogen] * pressure_per_mole, gas.moles[/datum/gas/plasma] * pressure_per_mole, gas.moles[/datum/gas/carbon_dioxide] * pressure_per_mole, assisted)

/// Use the requirements of the installed lungs, including transplanted and reconfigured lungs.
/obj/item/organ/internal/lungs/proc/sample_field_gases(mob/living/carbon/human/H, oxygen_pp, nitrogen_pp, toxins_pp, co2_pp, assisted = FALSE)
	var/available = 1
	if(safe_oxygen_min)
		available = min(available, oxygen_pp / safe_oxygen_min)
	if(safe_nitro_min)
		available = min(available, nitrogen_pp / safe_nitro_min)
	if(safe_plasma_min)
		available = min(available, toxins_pp / safe_plasma_min)
	available = clamp(available, 0, 1)
	var/co2_excess = safe_co2_max ? clamp(co2_pp / safe_co2_max - 0.5, 0, 1) : 0
	if(assisted)
		H.ventilator_tank_active = FALSE
		H.assisted_breath_rate = initial(H.assisted_breath_rate)
		H.last_assisted_breath = world.time
		H.assisted_breath_gas = available
		H.assisted_co2_excess = co2_excess
	else
		H.inspired_breathable_gas = available
		H.inspired_co2_excess = co2_excess

/obj/item/organ/internal/lungs/prepare_eat()
	var/obj/S = ..()
	S.reagents.add_reagent(/datum/reagent/medicine/salbutamol, 5)
	return S

/// Adjusting proc for [received_pressure_mult]. Updates bronchodilation alerts.
/obj/item/organ/internal/lungs/proc/adjust_received_pressure_mult(adjustment)
	received_pressure_mult = max(received_pressure_mult + adjustment, 0)
	update_bronchodilation_alerts()

/// Setter proc for [received_pressure_mult]. Updates bronchodilation alerts.
/obj/item/organ/internal/lungs/proc/set_received_pressure_mult(new_value)
	received_pressure_mult = max(new_value, 0)
	update_bronchodilation_alerts()

#define LUNG_CAPACITY_ALERT_BUFFER 0.003
/// Depending on [received_pressure_mult], gives either a bronchocontraction or bronchoconstriction alert to our owner (if we have one), or clears the alert
/// if [received_pressure_mult] is near 1.
/obj/item/organ/internal/lungs/proc/update_bronchodilation_alerts()
	if(!owner)
		return

	var/initial_value = initial(received_pressure_mult)

	// you wont really notice if youre only breathing a bit more or a bit less
	var/dilated = (received_pressure_mult > (initial_value + LUNG_CAPACITY_ALERT_BUFFER))
	var/constricted = (received_pressure_mult < (initial_value - LUNG_CAPACITY_ALERT_BUFFER))

	if(dilated)
		owner.throw_alert(ALERT_BRONCHODILATION, /atom/movable/screen/alert/bronchodilated)
	else if(constricted)
		owner.throw_alert(ALERT_BRONCHODILATION, /atom/movable/screen/alert/bronchoconstricted)
	else
		owner.clear_alert(ALERT_BRONCHODILATION)

#undef LUNG_CAPACITY_ALERT_BUFFER

/obj/item/organ/internal/lungs/cybernetic
	name = "cybernetic lungs"
	desc = "Электронное устройство, имитирующее работу органических лёгких. Функционально не имеет никаких отличий от органического аналога, кроме производственных затрат."
	icon_state = "lungs-c"
	origin_tech = "biotech=4"
	status = ORGAN_ROBOT
	var/species_state = "человек"
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/organ/internal/lungs/cybernetic/get_ru_names()
	return alist(
		NOMINATIVE = "кибернетические лёгкие",
		GENITIVE = "кибернетических лёгких",
		DATIVE = "кибернетическим лёгким",
		ACCUSATIVE = "кибернетические лёгкие",
		INSTRUMENTAL = "кибернетическими лёгкими",
		PREPOSITIONAL = "кибернетических лёгких",
	)

/obj/item/organ/internal/lungs/cybernetic/examine(mob/user)
	. = ..()
	. += span_notice("Конфигурация параметров дыхания: [species_state].")

/obj/item/organ/internal/lungs/cybernetic/multitool_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	breathe_always.Cut()
	breath_present.Cut()
	breath_lost.Cut()
	treat_as.Cut()
	switch(species_state)
		if("человек") // from human to vox
			safe_oxygen_min = 0
			safe_oxygen_max = safe_plasma_max
			safe_nitro_min = 16
			oxy_damage_type = TOX
			to_chat(user, span_notice("Вы меняете конфигурацию [declent_ru(GENITIVE)]. Выбранный режим - \"вокс\"."))
			species_state = "вокс"
		if("вокс") // from vox to plasmamen
			safe_oxygen_max = initial(safe_oxygen_max)
			safe_plasma_min = 16
			safe_plasma_max = 0
			safe_nitro_min = initial(safe_nitro_min)
			oxy_damage_type = OXY
			to_chat(user, span_notice("Вы меняете конфигурацию [declent_ru(GENITIVE)]. Выбранный режим - \"плазмолюд\"."))
			species_state = "плазмолюд"
		if("плазмолюд") // from plasmamen to human
			safe_oxygen_min = initial(safe_oxygen_min)
			safe_plasma_min = initial(safe_plasma_min)
			safe_plasma_max = initial(safe_plasma_max)
			to_chat(user, span_notice("Вы меняете конфигурацию [declent_ru(GENITIVE)]. Выбранный режим - \"человек\"."))
			species_state = "человек"
	register_reactions()

/obj/item/organ/internal/lungs/cybernetic/upgraded
	name = "upgraded cybernetic lungs"
	desc = "Продвинутая версия кибернетических лёгких. Оснащены системой фильтрации, удаляющей токсины и углекислый газ из поступаемого воздуха. Очень уязвимы к ЭМИ."
	icon_state = "lungs-c-u"
	origin_tech = "biotech=5"

	safe_plasma_max = 20
	safe_co2_max = 20

	cold_level_1_threshold = 200
	cold_level_2_threshold = 140
	cold_level_3_threshold = 100

/obj/item/organ/internal/lungs/cybernetic/upgraded/get_ru_names()
	return alist(
		NOMINATIVE = "улучшенные кибернетические лёгкие",
		GENITIVE = "улучшенных кибернетических лёгких",
		DATIVE = "улучшенным кибернетическим лёгким",
		ACCUSATIVE = "улучшенные кибернетические лёгкие",
		INSTRUMENTAL = "улучшенными кибернетическими лёгкими",
		PREPOSITIONAL = "улучшенных кибернетических лёгких",
	)

/obj/item/organ/internal/lungs/cybernetic/upgraded/insert(mob/living/carbon/human/target, special)
	. = ..()

	if(HAS_TRAIT(target, TRAIT_ADVANCED_CYBERIMPLANTS))
		target.physiology.oxy_mod -= 0.5
		ADD_TRAIT(target, TRAIT_CYBERIMP_IMPROVED, UNIQUE_TRAIT_SOURCE(src))

/obj/item/organ/internal/lungs/cybernetic/upgraded/remove(mob/living/carbon/human/target, special)
	if(HAS_TRAIT_FROM(target, TRAIT_CYBERIMP_IMPROVED, UNIQUE_TRAIT_SOURCE(src)))
		target.physiology.oxy_mod += 0.5
		REMOVE_TRAIT(target, TRAIT_CYBERIMP_IMPROVED, UNIQUE_TRAIT_SOURCE(src))

	return ..()

/obj/item/organ/internal/lungs/lavaland
	name = "blackened frilled lungs" // blackened from necropolis exposure
	desc = "Воздействие некрополя мутировало эти лёгкие, позволив им дышать воздухом Лазис Ардракс."
	icon = 'icons/obj/species_organs/unathi.dmi'
	item_state = "unathi_lungs"
	breath_noise = "пульсирующее дымное шипение"

/obj/item/organ/internal/lungs/lavaland/get_ru_names()
	return alist(
		NOMINATIVE = "почерневшие складчатые лёгкие",
		GENITIVE = "почерневших складчатых лёгких",
		DATIVE = "почерневшим складчатым лёгким",
		ACCUSATIVE = "почерневшие складчатые лёгкие",
		INSTRUMENTAL = "почерневшими складчатыми лёгкими",
		PREPOSITIONAL = "почерневших складчатых лёгких",
	)

// Normal oxygen is 21 kPa partial pressure, but SS13 humans can tolerate down
// to 16 kPa. So it follows that ashwalkers, as humanoids, follow the same rules.
#define GAS_TOLERANCE 5

/obj/item/organ/internal/lungs/lavaland/Initialize(mapload)
	var/datum/gas_mixture/volumed_mix = new(BREATH_VOLUME * 1000) // to be safe
	var/datum/gas_mixture/immutable/planetary/mix = SSair.parse_gas_string(LAVALAND_DEFAULT_ATMOS, /datum/gas_mixture/immutable/planetary)

	volumed_mix.copy_from(mix)

	// Take a "breath" of the air
	var/datum/gas_mixture/breath = volumed_mix.remove(volumed_mix.total_moles() * BREATH_PERCENTAGE)

	var/list/breath_moles = breath.moles

	breath.assert_gases(
		/datum/gas/oxygen,
		/datum/gas/plasma,
		/datum/gas/carbon_dioxide,
		/datum/gas/nitrogen,
		/datum/gas/bz,
		/datum/gas/miasma,
	)

	var/oxygen_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/oxygen])
	var/nitrogen_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/nitrogen])
	var/plasma_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/plasma])
	var/carbon_dioxide_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/carbon_dioxide])
	var/bz_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/bz])
	var/miasma_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/miasma])

	safe_oxygen_min = max(0, oxygen_pp - GAS_TOLERANCE)
	safe_nitro_min = max(0, nitrogen_pp - GAS_TOLERANCE)
	safe_plasma_min = max(0, plasma_pp - GAS_TOLERANCE)

	// Increase plasma tolerance based on amount in base air
	safe_plasma_max += plasma_pp

	// CO2 is always a waste gas, so none is required, but ashwalkers
	// tolerate the base amount plus tolerance*2 (humans tolerate only 10 pp)

	safe_co2_max = carbon_dioxide_pp + GAS_TOLERANCE * 2

	// The lung tolerance against BZ is also increased the amount of BZ in the base air
	BZ_trip_balls_min += bz_pp
	BZ_brain_damage_min += bz_pp

	// Lungs adapted to a high miasma atmosphere do not process it, and breathe it back out
	if(miasma_pp)
		suffers_miasma = FALSE
	return ..()


#undef GAS_TOLERANCE
#undef BREATH_RELATIONSHIP_INITIAL_GAS
#undef BREATH_RELATIONSHIP_CONVERT
#undef BREATH_RELATIONSHIP_MULTIPLIER
