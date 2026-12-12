/datum/reagent
	var/name = "Реагент"
	var/id = "reagent"
	var/tags = 0
	var/description = ""
	var/datum/reagents/holder = null
	var/list/data = null
	var/volume = 0
	var/metabolization_rate = REAGENTS_METABOLISM
	var/color = "#000000" // rgb: 0, 0, 0 (does not support alpha channels - yet!)
	var/shock_reduction = 0
	var/heart_rate_increase = 0
	var/heart_rate_decrease = 0
	var/heart_rate_stop = 0
	var/penetrates_skin = FALSE //Whether or not a reagent penetrates the skin
	/// Shows how the reagent penetrates the protection from clothing in TOUCH reactions. Should be [0-1]. 0 by default, 1 - full penetration.
	var/clothing_penetration = 0
	//Processing flags, defines the type of mobs the reagent will affect
	//By default, all reagents will ONLY affect organics, not synthetics. Re-define in the reagent's definition if the reagent is meant to affect synths
	var/process_flags = ORGANIC
	var/harmless = FALSE //flag used for attack logs
	var/can_synth = TRUE //whether or not a mech syringe gun and synthesize this reagent
	var/overdose_threshold = 0
	var/addiction_chance = 0
	var/addiction_chance_additional = 100 // If we want to lower the chance of addiction even more, set this
	var/addiction_threshold = 0 // How much of a chem do we have to absorb before we can start rolling for its ill effects?
	var/minor_addiction = FALSE
	var/addiction_stage = 1
	var/last_addiction_dose = 0
	var/overdosed = FALSE // You fucked up and this is now triggering it's overdose effects, purge that shit quick.
	var/current_cycle = 1
	var/drink_icon = null
	var/drink_name = "стакан... чего?"
	var/drink_desc = "Вы понятия не имеете, чем это может быть."
	var/taste_mult = 1 //how easy it is to taste - the more the easier
	var/taste_description = "метафорической соли"
	var/addict_supertype = /datum/reagent
	var/devil_regen_ignored = FALSE

	// For chemical fire
	var/chemfiresupp = FALSE
	var/chemfirescpec = FALSE
	var/intensitymod = 0
	var/durationmod = 0
	var/radiusmod = 0
	// For chemical fire from flamethrowers
	var/intensityfire = 0
	var/durationfire = 0
	var/rangefire = 0 // Set to -1 if you want an infinite range
	var/flameshape = FLAMESHAPE_LINE
	var/fire_penetrating = FALSE // Whether it can damage fire-immune xenos
	// For both chemical fires
	var/burn_sprite = "dynamic"
	var/burncolor = "#f88818"
	var/burncolormod = 1
	var/fire_type = FIRE_VARIANT_DEFAULT //Unique types of fire not modeled by chemfire (1 = Armor Shredding Greenfire). Effects in flamer.dm

	// borer roundstart reagents located at GLOB.borer_reagents.
	/// borer special chemical description.
	var/chemdesc
	var/chemuse = 30
	var/quantity = 10

	var/metabolizing
	var/list/metabolized_traits
	var/list/datum/chem_property/properties

/datum/reagent/New()
	addict_supertype = type
	if(properties)
		properties = string_assoc_list(properties_to_datums())
	recalculate_variables()

/datum/reagent/Destroy()
	properties = null
	. = ..()
	holder = null
	if(islist(data))
		data.Cut()
	data = null

/datum/reagent/proc/recalculate_variables()
	for(var/datum/chem_property/property, level in properties)
		property.reset_reagent(src)

	for(var/datum/chem_property/property, level in properties)
		property.update_reagent(src, level)

	for(var/datum/chem_property/property, level in properties)
		property.post_update_reagent(src, level)

/datum/reagent/proc/properties_to_datums()
#ifdef UNIT_TESTS
	if(!GLOB.chemical_properties_list)
		CRASH("Chemistry reagents are not set up!")
#endif

	var/list/new_properties = list()
	for(var/prop, level in properties)
		if(istype(prop, /datum/chem_property))
			new_properties += prop
			continue
		var/datum/chem_property/chem = GLOB.chemical_properties_list[prop]
		if(!chem)
			continue
		new_properties[chem] = level
	return new_properties

/datum/reagent/proc/reaction_temperature(exposed_temperature, exposed_volume) //By default we do nothing.
	return

/datum/reagent/proc/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = TRUE) // Some reagents transfer on touch, others don't; dependent on if they penetrate the skin or not.
	if(holder)  // for catching rare runtimes
		if(method == REAGENT_TOUCH && penetrates_skin && M.reagents && volume >= 1)
			M.reagents.add_reagent(type, volume)

		if(method == REAGENT_INGEST) //Yes, even Xenos can get addicted to drugs.
			var/can_become_addicted = M.reagents.reaction_check(M, src)
			if(can_become_addicted)
				if(count_by_type(M.reagents.addiction_list, addict_supertype) > 0)
					to_chat(M, span_notice("Вы чувствуете себя немногим лучше, но надолго ли?")) // sate_addiction handles this now, but kept this for the feed back.

		return TRUE

/datum/reagent/proc/reaction_obj(obj/O, volume)
	return

/datum/reagent/proc/reaction_turf(turf/T, volume, color)
	return

/datum/reagent/proc/on_mob_life(mob/living/M)
	current_cycle++
	var/total_depletion_rate = metabolization_rate * M.metabolism_efficiency * M.digestion_ratio // Cache it

	handle_addiction(M, total_depletion_rate)
	sate_addiction(M)

	holder.remove_reagent(type, total_depletion_rate) //By default it slowly disappears.
	return STATUS_UPDATE_NONE

/// Called when this reagent first starts being metabolized by a liver
/datum/reagent/proc/on_mob_metabolize(mob/living/affected_mob)
	SHOULD_CALL_PARENT(TRUE)
	if(metabolized_traits)
		affected_mob.add_traits(metabolized_traits, "metabolize:[type]")

/// Called when this reagent stops being metabolized by a liver
/datum/reagent/proc/on_mob_end_metabolize(mob/living/affected_mob)
	SHOULD_CALL_PARENT(TRUE)
	REMOVE_TRAITS_IN(affected_mob, "metabolize:[type]")

/datum/reagent/proc/handle_addiction(mob/living/M, consumption_rate)
	if(addiction_chance && count_by_type(M.reagents.addiction_list, addict_supertype) < 1)
		var/datum/reagent/new_reagent = new addict_supertype()
		M.reagents.addiction_threshold_accumulated[new_reagent.type] += consumption_rate
		var/current_threshold_accumulated = M.reagents.addiction_threshold_accumulated[new_reagent.type]

		if(addiction_threshold < current_threshold_accumulated && prob(addiction_chance) && prob(addiction_chance_additional))
			to_chat(M, span_danger("Вы чувствуете сильную эйфорию с лёгким оттенком вины..."))
			new_reagent.last_addiction_dose = world.timeofday
			M.reagents.addiction_list.Add(new_reagent)

/datum/reagent/proc/sate_addiction(mob/living/M) //reagents sate their own withdrawals
	for(var/datum/reagent/AD in M.reagents.addiction_list)
		if(AD && istype(AD, addict_supertype))
			AD.last_addiction_dose = world.timeofday
			AD.addiction_stage = 1

/datum/reagent/proc/on_mob_death(mob/living/M)	//use this to have chems have a "death-triggered" effect
	return

/**
 * Flashfire is a proc used to log fire causing chemical reactions.
 *
 * Call this whenever you have a chemical reaction that makes fire flashes.
 * Arguments:
 * * holder: the beaker that the reagent is in
 * * name: name of the reagent / reaction
 */
/proc/fire_flash_log(datum/reagents/holder, name)
	if(!holder.my_atom)
		return
	if(holder.my_atom.fingerprintslast)
		var/mob/M = get_mob_by_key(holder.my_atom.fingerprintslast)
		add_attack_logs(M, COORD(holder.my_atom.loc), "Caused a flashfire reaction of [name]. Last associated key is [holder.my_atom.fingerprintslast]", ATKLOG_FEW)
	holder.my_atom.investigate_log("A Flashfire reaction, (reagent type [name]) last touched by [holder.my_atom.fingerprintslast ? "[holder.my_atom.fingerprintslast]" : "*null*"], triggered at [COORD(holder.my_atom.loc)].", INVESTIGATE_BOMB)

/// Called when this reagent is first added to a mob
/datum/reagent/proc/on_mob_add(mob/living/carbon/human/user)
	SHOULD_CALL_PARENT(TRUE)

	if(shock_reduction && ishuman(user))
		user.update_movespeed_damage_modifiers()

	if(tags & REAGENT_TAG_ANTI_STUN)
		ADD_TRAIT(user, TRAIT_ANTI_STUN_REAGENT, id)

/// Called when this reagent is removed while inside a mob
/datum/reagent/proc/on_mob_delete(mob/living/carbon/human/user)
	SHOULD_CALL_PARENT(TRUE)

	if(shock_reduction)
		user.update_movespeed_damage_modifiers()

	if(tags & REAGENT_TAG_ANTI_STUN)
		REMOVE_TRAIT(user, TRAIT_ANTI_STUN_REAGENT, id)

/datum/reagent/proc/on_move(mob/M)
	return

// Called after add_reagents creates a new reagent.
/datum/reagent/proc/on_new(data)
	return

// Called when two reagents of the same are mixing.
/datum/reagent/proc/on_merge(data)
	return

// Called in on_merge() proc if reagent can carry diseases
/datum/reagent/proc/merge_diseases_data(list/mix_data)
	if(!(type in GLOB.diseases_carrier_reagents))
		return

	if(data && mix_data)
		if(data["diseases"] || mix_data["diseases"])
			var/list/preserve = list()
			var/list/all_diseases = data["diseases"] + mix_data["diseases"]

			var/list/advances_to_mix = list()
			for(var/datum/disease/virus/advance/A in all_diseases)
				advances_to_mix += A
				all_diseases -= A

			var/datum/disease/virus/advance/A = Advance_Mix(advances_to_mix)
			if(istype(A))
				preserve += A

			// It's almost always 1-3 items in this list, so there shouldn't be any problems with nested loops.
			for(var/datum/disease/D1 in all_diseases)
				var/unique = TRUE
				for(var/datum/disease/D2 in preserve)
					if(D1.GetDiseaseID() == D2.GetDiseaseID())
						unique = FALSE
						break
				if(unique)
					preserve += D1.Copy()

			data["diseases"] = preserve

	return

/datum/reagent/proc/on_update(atom/A)
	return

// Called every time reagent containers process.
/datum/reagent/process()
	if(!holder || holder.flags & NO_REACT)
		return FALSE
	return TRUE

// Called when the reagent container is hit by an explosion
/datum/reagent/proc/on_ex_act(severity)
	return

/**
 * Called in case of electrical current exposure, rapid heating or blunt force, things that would set off explosives and alike.
 * Returning a SPARK_ACT_ flag will signal that an action has occurred as a result, for parent behavior and logging purposes.
 *
 * Arguments:
 * * power_charge - If we were triggered from electric current, how much power was dumped into us?
 * * spark_flags - Flags specific to the interaction, is it in an enclosed space, should we nerf common reagents, etc.
 */
/datum/reagent/proc/on_spark_act(power_charge = 0, spark_flags = NONE)
	return NONE

// Called if the reagent has passed the overdose threshold and is set to be triggering overdose effects
/datum/reagent/proc/overdose_process(mob/living/M, severity)
	var/effect = rand(1, 100) - severity
	var/update_flags = STATUS_UPDATE_NONE
	if(effect <= 8)
		update_flags |= (M.adjustToxLoss(severity, FALSE) ? STATUS_UPDATE_HEALTH : STATUS_UPDATE_NONE)
	return list(effect, update_flags)

/datum/reagent/proc/overdose_start(mob/living/M)
	return

/datum/reagent/proc/overdose_end(mob/living/M)
	return

/datum/reagent/proc/addiction_act_stage1(mob/living/M)
	return STATUS_UPDATE_NONE

/datum/reagent/proc/addiction_act_stage2(mob/living/M)
	if(minor_addiction)
		if(prob(4))
			to_chat(M, span_notice("Вам ненадолго приходит мысль о том, чтобы принять ещё немного [name]."))
	else
		if(prob(8))
			M.emote("shiver")
			M.Jitter(120 SECONDS)
		if(prob(8))
			M.emote("sneeze")
		if(prob(4))
			to_chat(M, span_notice("Вы чувствуете тупую головную боль."))
	return STATUS_UPDATE_NONE

/datum/reagent/proc/addiction_act_stage3(mob/living/M)
	if(minor_addiction)
		if(prob(4))
			to_chat(M, span_notice("Вам бы сейчас не помешало немного [name]."))
	else
		if(prob(8))
			M.emote("twitch_s")
			M.Jitter(160 SECONDS)
		if(prob(8))
			M.emote("shiver")
			M.Jitter(120 SECONDS)
		if(prob(4))
			to_chat(M, span_warning("У вас болит голова."))
		if(prob(4))
			to_chat(M, span_warning("Вам хочется [name]!"))
	return STATUS_UPDATE_NONE

/datum/reagent/proc/addiction_act_stage4(mob/living/M)
	if(minor_addiction)
		if(prob(8))
			to_chat(M, span_notice("Вам ОЧЕНЬ хочется [name]. <b>Прямо сейчас!</b>"))
		if(prob(4))
			M.emote("twitch")
			M.Jitter(160 SECONDS)
	else
		if(prob(8))
			M.emote("twitch")
			M.Jitter(160 SECONDS)
		if(prob(4))
			to_chat(M, span_warning("У вас пульсирующая головная боль!"))
		if(prob(4))
			to_chat(M, span_warning("Вы чувствуете сильное желание принять [name]!"))
		else if(prob(4))
			to_chat(M, span_warning("Вам РЕАЛЬНО НУЖЕН [name]!"))
	return STATUS_UPDATE_NONE

/datum/reagent/proc/addiction_act_stage5(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(minor_addiction)
		if(prob(8))
			to_chat(M, span_notice("Вы не можете перестать думать о [name]..."))
		if(prob(4))
			M.emote(pick("twitch", "twitch_s", "shiver"))
			M.Jitter(160 SECONDS)
	else
		if(prob(6))
			to_chat(M, span_warning("У вас болезненно сводит желудок!"))
			M.visible_message(span_warning("[M] давится и блюёт!"))
			M.Weaken(rand(4 SECONDS, 8 SECONDS))
		if(prob(8))
			M.emote(pick("twitch", "twitch_s", "shiver"))
			M.Jitter(160 SECONDS)
		if(prob(4))
			to_chat(M, span_warning("Голова раскалывается от боли..."))
		if(prob(5))
			to_chat(M, span_warning("Вы чувствуете, что не можете жить без [name]!"))
		else if(prob(5))
			to_chat(M, span_warning("Вы готовы СДОХНУТЬ ради одной дозы [name]!"))
	return update_flags

/datum/reagent/proc/fakedeath(mob/living/M)
	if(HAS_TRAIT_FROM(M, TRAIT_FAKEDEATH, id))
		return

	if(!(M.status_flags & CANPARALYSE))
		return

	M.emote("deathgasp")
	ADD_TRAIT(M, TRAIT_FAKEDEATH, id)
	M.updatehealth("fakedeath reagent")

/datum/reagent/proc/fakerevive(mob/living/M)
	if(!HAS_TRAIT_FROM(M, TRAIT_FAKEDEATH, id))
		return

	REMOVE_TRAIT(M, TRAIT_FAKEDEATH, id)
	if(M.healthdoll)
		M.healthdoll.cached_healthdoll_overlays.Cut()
	M.updatehealth("fakedeath reagent end")

/datum/reagent/proc/taste_amplification(mob/living/user)
	. = list()
	var/taste_desc = taste_description
	var/taste_amount = volume * taste_mult
	.[taste_desc] = taste_amount

/**
 * Input a reagent_list, outputs pretty readable text!
 * Default output will be formatted as
 * * water, 5 | silicon, 6 | soup, 4 | space lube, 8
 *
 * * names_only will remove the amount displays, showing
 * * water | silicon | soup | space lube
 *
 * * join_text will alter the text between reagents
 * * setting to ", " will result in
 * * water, 5, silicon, 6, soup, 4, space lube, 8
 *
 * * final_and should be combined with the above. will format as
 * * water, 5, silicon, 6, soup, 4, and space lube, 8
 *
 * * capitalize_names will result in
 * * Water, 5 | Silicon, 6 | Soup, 4 | Space lube, 8
 *
 * * * use (reagents.reagent_list, names_only, join_text = ", ", final_and, capitalize_names) for the formatting
 * * * Water, Silicon, Soup, and Space Lube
 */
/proc/pretty_string_from_reagent_list(list/reagent_list, names_only, join_text = " | ", final_and, capitalize_names)
	//Convert reagent list to a printable string for logging etc
	var/list/reagent_strings = list()
	var/reagents_left = length(reagent_list)
	var/intial_list_length = reagents_left
	for(var/datum/reagent/reagent as anything in reagent_list)
		reagents_left--
		if(final_and && intial_list_length > 1 && reagents_left == 0)
			reagent_strings += "and [capitalize_names ? capitalize(reagent.name) : reagent.name][names_only ? null : ", [reagent.volume]"]"
		else
			reagent_strings += "[capitalize_names ? capitalize(reagent.name) : reagent.name][names_only ? null : ", [reagent.volume]"]"

	return reagent_strings.Join(join_text)

/// Should return a associative list where keys are taste descriptions and values are strength ratios
/datum/reagent/proc/get_taste_description(mob/living/taster)
	return list("[taste_description]" = 1)
	/*
	if(isnull(taster) || !HAS_TRAIT(taster, TRAIT_DETECTIVES_TASTE))
		return list("[taste_description]" = 1)
	return list("[LOWER_TEXT(name)]" = 1)
	*/
