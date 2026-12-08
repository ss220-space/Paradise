#define ADDICTION_TIME 8 MINUTES
#define MINOR_ADDICTION_TIME 45 MINUTES

/datum/reagents
	/// The reagents being held
	var/list/datum/reagent/reagent_list = list()
	/// Current volume of all the reagents
	var/total_volume = 0
	/// Max volume of this holder
	var/maximum_volume = 100
	/// The atom this holder is attached to
	var/atom/my_atom = null
	/// Current temp of the holder volume
	var/chem_temp = DEFAULT_REAGENT_TEMPERATURE
	/// various flags, see code\__DEFINES\reagents.dm
	var/flags
	var/temperature_min = 0
	var/temperature_max = 10000
	var/list/datum/reagent/addiction_list = new/list()
	var/list/addiction_threshold_accumulated = new/list()
	var/locked = FALSE
	var/max_fire_rad = 5
	var/max_fire_int = 20
	var/max_fire_dur = 24
	var/min_fire_rad = 1
	var/min_fire_int = 3
	var/min_fire_dur = 3
	var/trigger_volatiles = FALSE

/datum/reagents/New(maximum = 100, new_flags = 0)
	maximum_volume = maximum
	flags = new_flags

/datum/reagents/Destroy()
	QDEL_LIST(reagent_list)
	reagent_list = null
	QDEL_LIST(addiction_list)
	addiction_list = null
	if(my_atom && my_atom.reagents == src)
		my_atom.reagents = null
	my_atom = null
	return ..()

/datum/reagents/proc/remove_any(amount = 1)
	var/list/cached_reagents = reagent_list
	var/total_transfered = 0
	var/current_list_element = 1

	current_list_element = rand(1, length(cached_reagents))

	while(total_transfered != amount)
		if(total_transfered >= amount)
			break
		if(total_volume <= 0 || !length(cached_reagents))
			break

		if(current_list_element > length(cached_reagents))
			current_list_element = 1
		var/datum/reagent/current_reagent = cached_reagents[current_list_element]

		remove_reagent(current_reagent.type, min(1, amount - total_transfered))

		current_list_element++
		total_transfered++

	handle_reactions()
	return total_transfered

/datum/reagents/proc/remove_all(amount = 1)
	if(total_volume > 0)
		var/part = amount / total_volume
		for(var/datum/reagent/reagent as anything in reagent_list)
			reagent.volume -= reagent.volume * part

		update_total()
		handle_reactions()
		return amount

/datum/reagents/proc/get_master_reagent()
	var/datum/reagent/master
	var/max_volume = 0
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.volume > max_volume)
			max_volume = R.volume
			master = R

	return master

/datum/reagents/proc/get_master_reagent_name()
	var/name
	var/max_volume = 0
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.volume > max_volume)
			max_volume = R.volume
			name = R.name

	return name

/// Get the id of the reagent there is the most of in this holder
/datum/reagents/proc/get_master_reagent_id()
	var/the_type
	var/max_volume = 0
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.volume > max_volume)
			max_volume = R.volume
			the_type = R.type

	return the_type

/datum/reagents/proc/trans_to(target, amount = 1, multiplier = 1, preserve_data = TRUE, no_react = FALSE) //if preserve_data=0, the reagents data will be lost. Usefull if you use data for some strange stuff and don't want it to be transferred.
	if(!target)
		return
	if(total_volume <= 0)
		return
	var/datum/reagents/R
	if(isobj(target))
		var/obj/O = target
		if(!O.reagents)
			return
		R = O.reagents
	else if(isliving(target))
		var/mob/living/M = target
		if(!M.reagents)
			return
		R = M.reagents
	else if(istype(target, /datum/reagents))
		R = target
	else
		return

	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)
	var/part = amount / total_volume
	var/trans_data = null
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A

		var/current_reagent_transfer = current_reagent.volume * part
		if(preserve_data)
			trans_data = copy_data(current_reagent)

		R.add_reagent(current_reagent.type, (current_reagent_transfer * multiplier), trans_data, chem_temp, no_react = TRUE)
		remove_reagent(current_reagent.type, current_reagent_transfer)

	update_total()
	R.update_total()
	if(!no_react)
		R.handle_reactions()
		handle_reactions()
	return amount

/datum/reagents/proc/copy_to(obj/target, amount = 1, multiplier = 1, preserve_data = TRUE, safety = FALSE)
	if(!target)
		return
	if(total_volume <= 0)
		return

	var/datum/reagents/R =(istype(target, /datum/reagents))? target : target?.reagents
	if(!R || !istype(R))
		return
	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)
	var/part = amount / total_volume
	var/trans_data = null
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A
		var/current_reagent_transfer = current_reagent.volume * part
		if(preserve_data)
			trans_data = copy_data(current_reagent)
		R.add_reagent(current_reagent.type, (current_reagent_transfer * multiplier), trans_data)

	update_total()
	R.update_total()
	R.handle_reactions()
	handle_reactions()
	return amount

/datum/reagents/proc/set_reagent_temp(new_temp = T0C, react = TRUE)
	var/old_temp = chem_temp
	chem_temp = clamp(new_temp, temperature_min, temperature_max)
	if(old_temp != chem_temp)
		SEND_SIGNAL(src, COMSIG_REAGENTS_TEMP_CHANGE, chem_temp, old_temp)
	if(react)
		temperature_react()
		handle_reactions()

/datum/reagents/proc/temperature_react() //Calls the temperature reaction procs without changing the temp.
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A
		current_reagent.reaction_temperature(chem_temp, 100)

/datum/reagents/proc/temperature_reagents(exposed_temperature, divisor = 35, change_cap = 15) //This is what you use to change the temp of a reagent holder.
	//Do not manually change the reagent unless you know what youre doing.
	var/old_temp = chem_temp
	var/difference = abs(chem_temp - exposed_temperature)
	var/change = min(max((difference / divisor), 1), change_cap)
	if(exposed_temperature > chem_temp)
		chem_temp += change
	else if(exposed_temperature < chem_temp)
		chem_temp -= change

	chem_temp = max(min(chem_temp, temperature_max), temperature_min) //Cap for the moment.
	if(old_temp != chem_temp)
		SEND_SIGNAL(src, COMSIG_REAGENTS_TEMP_CHANGE, chem_temp, old_temp)
	temperature_react()

	handle_reactions()

/**
 * Call in case of electrical current exposure, rapid heating or blunt force, things that would set off explosives and alike.
 *
 * Arguments:
 * * power_charge - If we were triggered from electric current, how much power was dumped into us?
 * * spark_flags - Set of flags describing the interaction
 * * banned_reagents - List of reagent types which we may want to have custom handling for and should avoid checking in here
 */
/datum/reagents/proc/spark_act(power_charge = 0, spark_flags = NONE, list/banned_reagents)
	if(!islist(banned_reagents))
		banned_reagents = banned_reagents ? list(banned_reagents) : list()
	var/result = NONE
	var/update = FALSE
	for(var/datum/reagent/reagent as anything in reagent_list)
		if(is_type_in_list(reagent, banned_reagents))
			continue
		var/reagent_result = reagent.on_spark_act(power_charge, spark_flags)
		if(!reagent_result)
			continue
		result |= (reagent_result & SPARK_ACT_RETURNS)
		if(!(reagent_result & SPARK_ACT_KEEP_REAGENT))
			reagent.volume = 0
			update = TRUE

	if(result & SPARK_ACT_CLEAR_ALL)
		clear_reagents()
	else if(update)
		update_total()
	return result

/datum/reagents/proc/trans_id_to(obj/target, reagent, amount = 1, preserve_data = TRUE) //Not sure why this proc didn't exist before. It does now! /N
	if(!target)
		return
	if(!target.reagents || total_volume <= 0 || !get_reagent_amount(reagent))
		return

	if(!isnum(amount) || amount <= 0 || !IS_FINITE(amount))
		return

	var/datum/reagents/R = target.reagents
	if(get_reagent_amount(reagent) < amount)
		amount = get_reagent_amount(reagent)
	amount = min(amount, R.maximum_volume - R.total_volume)
	var/trans_data = null
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A
		if(current_reagent.type == reagent)
			if(preserve_data)
				trans_data = copy_data(current_reagent)
			R.add_reagent(current_reagent.type, amount, trans_data, chem_temp)
			remove_reagent(current_reagent.type, amount, TRUE)
			break

	update_total()
	R.update_total()
	R.handle_reactions()
	return amount

/datum/reagents/proc/get_transferred_reagents(obj/target, amount = 1, multiplier = 1, preserve_data = TRUE, safety = FALSE) //позволяет сохранить список перенесённых реагентов с их количеством (боргам нада)
	if(!target)
		return
	if(!target.reagents || total_volume <= 0)
		return
	var/datum/reagents/R = target.reagents
	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)
	var/part = amount / total_volume
	var/list/transfered = list()
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A
		var/current_reagent_transfer = current_reagent.volume * part
		transfered[current_reagent.type] = current_reagent_transfer

	return transfered

/datum/reagents/proc/can_metabolize(mob/living/carbon/human/H, datum/reagent/R)
	if(!H.dna.species || !H.dna.species.reagent_tag)
		return FALSE
	if(R.process_flags & H.dna.species.reagent_tag)
		return TRUE

/datum/reagents/proc/metabolize(mob/living/M)
	if(M)
		temperature_reagents(M.bodytemperature - 30)

	for(var/thing in addiction_threshold_accumulated)
		if(has_addict_supertype_reagent(thing))
			continue // if we have the reagent in our system, then don't deplete the addiction threshold
		addiction_threshold_accumulated[thing] -= 0.01 // Otherwise very slowly deplete the buildup
		if(addiction_threshold_accumulated[thing] <= 0)
			addiction_threshold_accumulated -= thing

	// a bitfield filled in by each reagent's `on_mob_life` to find out which states to update
	var/update_flags = STATUS_UPDATE_NONE
	for(var/datum/reagent/reagent as anything in reagent_list)
		if(!reagent.holder)
			continue

		if(!M)
			M = reagent.holder.my_atom

		if(!reagent.metabolizing)
			reagent.metabolizing = TRUE
			reagent.on_mob_metabolize(M)

		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			//Check if this mob's species is set and can process this type of reagent
			var/can_process = can_metabolize(H, reagent)
			//If handle_reagents returns 0, it's doing the reagent removal on its own
			var/species_handled = !(H.dna.species.handle_reagents(H, reagent))
			can_process = can_process && !species_handled
			//If the mob can't process it, remove the reagent at it's normal rate without doing any addictions, overdoses, or on_mob_life() for the reagent
			if(!can_process)
				if(!species_handled)
					reagent.holder.remove_reagent(reagent.type, reagent.metabolization_rate)
				continue
		//We'll assume that non-human mobs lack the ability to process synthetic-oriented reagents (adjust this if we need to change that assumption)
		else
			if(reagent.process_flags == SYNTHETIC)
				reagent.holder.remove_reagent(reagent.type, reagent.metabolization_rate)
				continue
		//If you got this far, that means we can process whatever reagent this iteration is for. Handle things normally from here.
		if(M && reagent)
			update_flags |= reagent.on_mob_life(M)
			if(reagent.volume >= reagent.overdose_threshold && !reagent.overdosed && reagent.overdose_threshold > 0)
				reagent.overdosed = TRUE
				reagent.overdose_start(M)
			if(reagent.volume < reagent.overdose_threshold && reagent.overdosed)
				reagent.overdosed = FALSE
				reagent.overdose_end(M)
			if(reagent.overdosed)
				var/list/overdose_results = reagent.overdose_process(M, reagent.volume >= reagent.overdose_threshold * 2 ? 2 : 1)
				if(overdose_results) // to protect against poorly-coded overdose procs
					update_flags |= overdose_results[REAGENT_OVERDOSE_FLAGS]
				else
					stack_trace("Reagent '[reagent.name]' does not return an overdose info list!")

	for(var/AB in addiction_list)
		var/datum/reagent/R = AB
		if(M && R)
			var/addiction_time
			if(R.minor_addiction)
				addiction_time = MINOR_ADDICTION_TIME
			else
				addiction_time = ADDICTION_TIME
			if(R.addiction_stage < 5)
				if(R.minor_addiction)
					if(prob(5) && (world.timeofday > (R.last_addiction_dose + addiction_time / 5) * R.addiction_stage))
						R.addiction_stage++
				else
					if(prob(5))
						R.addiction_stage++
			if(world.timeofday > R.last_addiction_dose) //time check so addiction act doesn't play over and over. Allows incremental dosages to work.
				switch(R.addiction_stage)
					if(1)
						update_flags |= R.addiction_act_stage1(M)
					if(2)
						update_flags |= R.addiction_act_stage2(M)
					if(3)
						update_flags |= R.addiction_act_stage3(M)
					if(4)
						update_flags |= R.addiction_act_stage4(M)
					if(5)
						update_flags |= R.addiction_act_stage5(M)
			if(prob(20) && (world.timeofday > (R.last_addiction_dose + addiction_time))) //Each addiction lasts 8 minutes before it can end
				to_chat(M, span_notice("Вы больше не чувствуете зависимости от [R]!"))
				addiction_list.Remove(R)
				qdel(R)

	if(update_flags & (STATUS_UPDATE_HEALTH|STATUS_UPDATE_STAMINA))
		M.updatehealth("reagent metabolism")
	else if(update_flags & STATUS_UPDATE_STAT)
		// update_stat is called in updatehealth
		M.update_stat("reagent metabolism")
	if(update_flags & STATUS_UPDATE_BLIND)
		M.update_blind_effects()
	if(update_flags & STATUS_UPDATE_NEARSIGHTED)
		M.update_nearsighted_effects()
	update_total()

/datum/reagents/proc/death_metabolize(mob/living/M)
	if(QDELETED(M))
		return
	if(M.stat != DEAD)				//what part of DEATH_metabolize don't you get?
		return
	for(var/datum/reagent/reagent as anything in reagent_list)
		if(reagent.metabolizing)
			reagent.metabolizing = FALSE
			reagent.on_mob_end_metabolize(M)
		reagent.on_mob_death(M)

/datum/reagents/proc/overdose_list()
	var/od_chems[0]
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.overdosed)
			od_chems.Add(R.type)
	return od_chems

/datum/reagents/proc/set_reacting(react = TRUE)
	if(react)
		flags &= ~(NO_REACT)
	else
		flags |= NO_REACT

/datum/reagents/proc/conditional_update_move(atom/A, Running = FALSE)
	for(var/AB in reagent_list)
		var/datum/reagent/R = AB
		R.on_move(A, Running)
	update_total()

/datum/reagents/proc/conditional_update(atom/A)
	for(var/AB in reagent_list)
		var/datum/reagent/R = AB
		R.on_update(A)
	update_total()

/datum/reagents/proc/find_blood_group(datum/chemical_reaction/reaction)
	for(var/K in reaction.required_blood_group)
		var/datum/reagent/I = has_reagent(/datum/reagent/blood, reaction.required_reagents[/datum/reagent/blood])
		if(I.data["blood_group"] == K)
			return TRUE
	return FALSE

/datum/reagents/proc/find_blood_species(datum/chemical_reaction/reaction)
	for(var/K in reaction.required_blood_species)
		var/datum/reagent/I = has_reagent(/datum/reagent/blood, reaction.required_reagents[/datum/reagent/blood])
		if(I.data["blood_species"] == K)
			return TRUE
	return FALSE

/datum/reagents/proc/handle_reactions()
	if(flags & NO_REACT)
		return //Yup, no reactions here. No siree.

	var/reaction_occured = FALSE
	var/any_reaction = FALSE
	do
		reaction_occured = FALSE
		for(var/A in reagent_list) // Usually a small list
			var/datum/reagent/R = A
			for(var/reaction in GLOB.chemical_reactions_list[R.type]) // Was a big list but now it should be smaller since we filtered it with our reagent id
				if(!reaction)
					continue

				var/datum/chemical_reaction/C = reaction
				var/total_required_reagents = length(C.required_reagents)
				var/total_matching_reagents = 0
				var/total_required_catalysts = C.count_of_catalysts == -1 ? length(C.required_catalysts) : C.count_of_catalysts
				var/total_matching_catalysts = 0
				var/matching_container = FALSE
				var/matching_other = FALSE
				var/list/multipliers = new/list()
				var/min_temp = C.min_temp			//Minimum temperature required for the reaction to occur (heat to/above this)
				var/max_temp = C.max_temp			//Maximum temperature allowed for the reaction to occur (cool to/below this)
				for(var/B in C.required_reagents)
					if(!has_reagent(B, C.required_reagents[B]))
						break
					if((B == /datum/reagent/blood) && (C.required_blood_group || C.required_blood_species))
						if(C.required_blood_group)
							if(!find_blood_group(C))
								break
						if(C.required_blood_species)
							if(!find_blood_species(C))
								break
					total_matching_reagents++
					multipliers += round(get_reagent_amount(B) / C.required_reagents[B])
				for(var/B in C.required_catalysts)
					if(has_reagent(B, C.required_catalysts[B]))
						total_matching_catalysts++

				if(!C.required_container)
					matching_container = TRUE

				else
					if(my_atom?.type == C.required_container)
						matching_container = TRUE

				if(!C.required_other)
					matching_other = TRUE

				else if(istype(my_atom, /obj/item/slime_extract))
					var/obj/item/slime_extract/M = my_atom

					if(M.Uses > 0) // added a limit to slime cores -- Muskets requested this
						matching_other = TRUE

				if(min_temp == 0)
					min_temp = chem_temp

				if(total_matching_reagents == total_required_reagents && total_matching_catalysts >= total_required_catalysts && matching_container && matching_other && chem_temp <= max_temp && chem_temp >= min_temp)
					if(!C.last_can_react_check(src))
						continue
					var/multiplier = min(multipliers)
					var/preserved_data = null
					for(var/B in C.required_reagents)
						if(!preserved_data)
							preserved_data = get_data(B)
						remove_reagent(B, (multiplier * C.required_reagents[B]), safety = TRUE)

					var/created_volume = C.result_amount*multiplier
					if(C.result)
						SSblackbox.record_feedback("tally", "chemical_reaction", C.result_amount * multiplier, C.result)
						multiplier = max(multiplier, 1) //this shouldnt happen ...
						add_reagent(C.result, C.result_amount*multiplier)
						set_data(C.result, preserved_data)

						//add secondary products
						for(var/S in C.secondary_results)
							add_reagent(S, C.result_amount * C.secondary_results[S] * multiplier)

					var/list/seen = viewers(4, get_turf(my_atom))
					for(var/mob/living/M in seen)
						if(C.mix_message)
							to_chat(M, span_notice("[icon2html(my_atom, M)] [C.mix_message]"))

					if(istype(my_atom, /obj/item/slime_extract))
						var/obj/item/slime_extract/ME2 = my_atom
						ME2.Uses--
						if(ME2.Uses <= 0) // give the notification that the slime core is dead
							for(var/mob/living/M in seen)
								to_chat(M, span_notice("[icon2html(my_atom, M)] Мощность [my_atom.declent_ru(GENITIVE)] расходуется в реакции."))
								ME2.name = "использованный экстракт слайма"
								ME2.desc = "Этот экстракт уже был использован."

					if(C.mix_sound)
						playsound(get_turf(my_atom), C.mix_sound, 80, TRUE)

					C.on_reaction(src, created_volume)
					reaction_occured = TRUE
					any_reaction = TRUE
					break
	while(reaction_occured)
	if(trigger_volatiles)
		var/list/combust_data = calc_combust_data()
		if(combust_data)
			clear_reagents()
			combust(get_turf(my_atom), combust_data[COMBUST_DATA_RADIUS], combust_data[COMBUST_DATA_INTENSITY], combust_data[COMBUST_DATA_DURATION], combust_data[COMBUST_DATA_SUPPLEMENTED], combust_data[COMBUST_DATA_FIRECOLOR], combust_data[COMBUST_DATA_PENETRATING])
		trigger_volatiles = FALSE
	if(any_reaction)
		update_total()
	return FALSE

/datum/reagents/proc/calc_combust_data()
	var/radius = 0
	var/intensity = 0
	var/duration = 0
	var/supplemented = 0
	var/fire_penetrating = FALSE
	var/intensityfire = 0
	var/durationfire = 0
	var/rangefire = 0
	var/max_spec_volume = 20
	var/list/supplements = list()

	for(var/datum/reagent/reagent as anything in reagent_list)
		var/reagent_volume = reagent.volume
		if(reagent.chemfiresupp)
			supplements += reagent
			supplemented += reagent.intensitymod * reagent_volume
			intensity += reagent.intensitymod * reagent_volume
			duration += reagent.durationmod * reagent_volume
			radius += reagent.radiusmod * reagent_volume
			if(reagent.fire_penetrating && reagent_volume >= CHEM_FIRE_PENETRATION_THRESHOLD)
				fire_penetrating = TRUE
		if(reagent.chemfirescpec && reagent_volume > max_spec_volume)
			max_spec_volume = reagent_volume
			intensityfire = reagent.intensityfire
			durationfire = reagent.durationfire
			rangefire = reagent.rangefire

	radius = max(radius, rangefire)
	intensity = max(intensity, intensityfire)
	duration = max(duration, durationfire)
	supplemented = max(supplemented, intensityfire)

	if(intensity <= 0)
		return null

	// some upper and lower limits
	if(radius <= min_fire_rad)
		radius = min_fire_rad
	else if(radius >= max_fire_rad)
		radius = max_fire_rad
	if(intensity <= min_fire_int)
		intensity = min_fire_int
	else if(intensity >= max_fire_int)
		intensity = max_fire_int
	if(duration <= min_fire_dur)
		duration = min_fire_dur
	else if(duration >= max_fire_dur)
		duration = max_fire_dur

	return list(
		COMBUST_DATA_RADIUS = radius,
		COMBUST_DATA_INTENSITY = intensity,
		COMBUST_DATA_DURATION = duration,
		COMBUST_DATA_SUPPLEMENTED = supplemented,
		COMBUST_DATA_FIRECOLOR = mix_burn_colors(supplements),
		COMBUST_DATA_PENETRATING = fire_penetrating,
	)

/datum/reagents/proc/combust(turf/sourceturf, radius, intensity, duration, supplemented, firecolor, fire_penetrating, flush_beaker = TRUE)
	if(!sourceturf)
		return
	if(sourceturf.density || sourceturf.blocks_air)
		return // Has recently exploded, so no explosion this time. Prevents instagib satchel charges.

	var/flameshape = FLAMESHAPE_DEFAULT

	// shape
	if(supplemented > 0 && intensity > CHEM_FIRE_STAR_THRESHOLD)
		flameshape = FLAMESHAPE_STAR

	if(supplemented < 0 && intensity < CHEM_FIRE_IRREGULAR_THRESHOLD)
		flameshape = FLAMESHAPE_IRREGULAR
		radius += 2 //  to make up for tiles lost to irregular shape

	log_and_message_admins("Chemical fire with Intensity: [intensity], Duration: [duration], Radius: [radius], Flameshape: [flameshape] in [sourceturf.loc.name] ([sourceturf.x],[sourceturf.y],[sourceturf.z]).", sourceturf.x, sourceturf.y, sourceturf.z)

	var/datum/reagent/reagent = new()
	reagent.durationfire = duration
	reagent.intensityfire = intensity
	reagent.rangefire = radius

	reagent.burncolor = firecolor
	reagent.color = firecolor

	reagent.fire_penetrating = fire_penetrating

	new /obj/flamer_fire(sourceturf, reagent, radius, null, flameshape)

/datum/reagents/proc/floor_reagent(reagent)
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.type == reagent)
			R.volume = floor(R.volume)
			update_total()
			return TRUE
	return FALSE

/datum/reagents/proc/isolate_reagent(reagent)
	for(var/datum/reagent/iter_reagent as anything in reagent_list)
		if(iter_reagent.type != reagent)
			iter_reagent.volume = 0
	update_total()

/**
 * Removes an specific reagent from this holder
 * Arguments
 *
 * * [target_reagent_typepath][datum/reagent] - type typepath of the reagent to remove
 */
/datum/reagents/proc/del_reagent(datum/reagent/target_reagent_typepath)
	if(!ispath(target_reagent_typepath))
		stack_trace("invalid reagent path passed to del reagent [target_reagent_typepath]")
		return FALSE

	//setting the volume to 0 will allow update_total() to clear it up for us
	var/list/cached_reagents = reagent_list
	for(var/datum/reagent/reagent as anything in cached_reagents)
		if(reagent.type == target_reagent_typepath)
			reagent.volume = 0
			update_total()
			return TRUE

	return FALSE

/datum/reagents/proc/update_total()
	var/list/cached_reagents = reagent_list
	var/list/deleted_reagents = list()
	var/chem_index = 1
	var/num_reagents = length(cached_reagents)
	total_volume = 0

	while(chem_index <= num_reagents)
		var/datum/reagent/reagent = cached_reagents[chem_index]
		chem_index += 1

		if(reagent.volume < 0.1)
			if(isliving(my_atom))
				if(reagent.metabolizing)
					reagent.metabolizing = FALSE
					reagent.on_mob_end_metabolize(my_atom)
				reagent.on_mob_delete(my_atom)

			cached_reagents -= reagent
			deleted_reagents += reagent

			chem_index -= 1
			num_reagents -= 1
			continue

		total_volume += reagent.volume

	QDEL_LIST(deleted_reagents)

	SEND_SIGNAL(src, COMSIG_REAGENTS_HOLDER_UPDATED)
	return FALSE

/datum/reagents/proc/clear_reagents()
	for(var/datum/reagent/reagent as anything in reagent_list)
		reagent.volume = 0
	update_total()
	return FALSE

/datum/reagents/proc/reaction_check(mob/living/M, datum/reagent/R)
	var/can_process = FALSE
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		//Check if this mob's species is set and can process this type of reagent
		can_process = can_metabolize(H, R)
	//We'll assume that non-human mobs lack the ability to process synthetic-oriented reagents (adjust this if we need to change that assumption)
	else
		if(R.process_flags != SYNTHETIC)
			can_process = TRUE
	return can_process

/datum/reagents/proc/reaction(atom/A, method = REAGENT_TOUCH, volume_modifier = 1, show_message = TRUE, ignore_protection = FALSE, def_zone)
	var/react_type
	if(isliving(A))
		react_type = "LIVING"
	else if(isturf(A))
		react_type = "TURF"
	else if(isobj(A))
		react_type = "OBJ"
	else
		return

	if(react_type == "LIVING" && ishuman(A))
		var/mob/living/carbon/human/H = A
		if(method == REAGENT_TOUCH)
			var/obj/item/organ/external/head/affecting = H.get_organ(BODY_ZONE_HEAD)
			if(affecting)
				if(chem_temp > H.dna.species.heat_level_1)
					var/mult = H.dna.species.heatmod * H.physiology.heat_mod
					if(H.reagent_safety_check())
						if(mult > 0)
							to_chat(H, span_danger("Вы обожжены горячими химикатами!"))
							H.apply_damage(round(log(chem_temp / 50) * 10), BURN, def_zone = affecting)
							INVOKE_ASYNC(H, TYPE_PROC_REF(/mob, emote), "scream")
						H.adjust_bodytemperature(min(max((chem_temp - T0C) - 20, 5), 500))
				else if(chem_temp < H.dna.species.cold_level_1)
					var/mult = H.dna.species.coldmod * H.physiology.cold_mod
					if(H.reagent_safety_check(FALSE))
						if(mult > 0)
							to_chat(H, span_danger("Вы получили обморожение от ледяных химикатов!"))
							H.apply_damage(round(log(T0C - chem_temp / 50) * 10), BURN, def_zone = affecting)
							INVOKE_ASYNC(H, TYPE_PROC_REF(/mob, emote), "scream")
						H.adjust_bodytemperature(- min(max(T0C - chem_temp - 20, 5), 500))

		if(method == REAGENT_INGEST)
			if(chem_temp > H.dna.species.heat_level_1)
				var/mult = H.dna.species.heatmod * H.physiology.heat_mod
				if(mult > 0)
					to_chat(H, span_danger("Вы обожглись, пытаясь употребить кипящее вещество!"))
					H.adjustFireLoss(7)
				H.adjust_bodytemperature(min(max((chem_temp - T0C) - 20, 5), 700))
			else if(chem_temp < H.dna.species.cold_level_1)
				var/mult = H.dna.species.coldmod * H.physiology.cold_mod
				if(mult > 0)
					to_chat(H, span_danger("Вы получили холодовой ожог, пытаясь употребить ледяное вещество!"))
					H.adjustFireLoss(7)
				H.adjust_bodytemperature(- min(max((T0C - chem_temp) - 20, 5), 700))

	for(var/AB in reagent_list)
		var/datum/reagent/R = AB
		switch(react_type)
			if("LIVING")
				var/check = reaction_check(A, R)
				if(!check)
					continue

				var/mob/living/L = A
				var/protection = 0
				if(method == REAGENT_TOUCH && !ignore_protection)
					if(def_zone)
						var/mob/living/carbon/human/H = L
						if(istype(H))
							protection = 1 - H.get_permeability_protection_organ(H.get_organ(def_zone))
					else
						protection = L.get_permeability_protection()
					if(protection && show_message)
						to_chat(L, span_alert("Ваша одежда защищает вас от реакции."))
				var/reacting_volume = R.volume * volume_modifier * clamp(1 - protection + R.clothing_penetration, 0, 1)
				R.reaction_mob(A, method, reacting_volume, show_message)

			if("TURF")
				R.reaction_turf(A, R.volume * volume_modifier, R.color)

			if("OBJ")
				R.reaction_obj(A, R.volume * volume_modifier)

/datum/reagents/proc/add_reagent_list(list/list_reagents, list/data = null) // Like add_reagent but you can enter a list. Format it like this: list(/datum/reagent/toxin = 10, /datum/reagent/consumable/ethanol/beer = 15)
	for(var/r_id in list_reagents)
		var/amt = list_reagents[r_id]
		add_reagent(r_id, amt, data)

/datum/reagents/proc/add_reagent(reagent_type, amount, list/data=null, reagtemp = DEFAULT_REAGENT_TEMPERATURE, no_react = FALSE)
	if(!ispath(reagent_type))
		stack_trace("invalid reagent passed to add reagent [reagent_type]")
		return FALSE

	if(!IS_FINITE(amount))
		stack_trace("non finite amount passed to add reagent [amount] [reagent_type]")
		return TRUE

	if(total_volume + amount > maximum_volume)
		amount = (maximum_volume - total_volume) // Doesnt fit in. Make it disappear. Shouldnt happen. Will happen.

	if(amount <= 0)
		return FALSE

	var/old_temp = chem_temp
	chem_temp = clamp((chem_temp * total_volume + reagtemp * amount) / (total_volume + amount), temperature_min, temperature_max) // equalize with new chems
	if(old_temp != chem_temp)
		SEND_SIGNAL(src, COMSIG_REAGENTS_TEMP_CHANGE, chem_temp, old_temp)
	if(SEND_SIGNAL(src, COMSIG_EARLY_REAGENT_ADDED, reagent_type, amount, data, reagtemp, no_react, chem_temp) & COMPONENT_PREVENT_ADD_REAGENT)
		return FALSE

	var/list/cached_reagents = reagent_list
	for(var/datum/reagent/cached_reagent as anything in cached_reagents)
		if(cached_reagent.type != reagent_type)
			continue

		cached_reagent.volume += amount
		cached_reagent.on_merge(data)
		update_total()

		if(!no_react)
			temperature_react()
			handle_reactions()

		return FALSE

	var/datum/reagent/reagent = new reagent_type()
	cached_reagents += reagent
	reagent.holder = src
	reagent.volume = amount
	reagent.on_new(data)

	if(data)
		reagent.data = data

	if(isliving(my_atom))
		reagent.on_mob_add(my_atom) // Must occur befor it could posibly run on_mob_delete

	update_total()

	if(!no_react)
		temperature_react()
		handle_reactions()

	return amount


/datum/reagents/proc/check_and_add(reagent, check, add)
	if(get_reagent_amount(reagent) < check)
		add_reagent(reagent, add)
		return TRUE

/datum/reagents/proc/remove_reagent(reagent, amount, safety) //Added a safety check for the trans_id_to
	if(!ispath(reagent))
		stack_trace("invalid reagent passed to remove reagent [reagent]")
		return FALSE

	if(!isnum(amount) || amount <= 0 || !IS_FINITE(amount))
		return TRUE

	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.type == reagent)
			R.volume -= amount
			update_total()
			if(!safety) //So it does not handle reactions when it need not to
				handle_reactions()
			return FALSE
	return TRUE

/datum/reagents/proc/has_blood_species(reagent)
	for(var/datum/reagent/R in reagent_list)
		if(R.data["blood_species"] == reagent)
			return R.volume
		else
			return FALSE
	return FALSE

/datum/reagents/proc/has_reagent(reagent, amount = -1)
	if(!ispath(reagent))
		stack_trace("invalid reagent passed to has reagent [reagent]")
		return FALSE

	for(var/datum/reagent/R in reagent_list)
		if(R.type == reagent)
			if(!amount)
				return R
			else
				if(R.volume >= amount)
					return R
				else
					return FALSE
	return FALSE

/datum/reagents/proc/has_addict_supertype_reagent(reagent, amount = -1)
	if(!ispath(reagent))
		stack_trace("invalid reagent passed to has addict supertype reagent [reagent]")
		return FALSE

	for(var/datum/reagent/R in reagent_list)
		if(R.addict_supertype == reagent)
			if(!amount)
				return R
			else
				if(R.volume >= amount)
					return R
				else
					return FALSE
	return FALSE

/datum/reagents/proc/get_reagent_amount(reagent)
	if(!ispath(reagent))
		return FALSE

	var/datum/reagent/found_reagent = get_reagent(reagent)
	return found_reagent ? found_reagent.volume : FALSE

/datum/reagents/proc/get_reagent_amount_by_id(reagent_id)
	if(ispath(reagent_id))
		return get_reagent_amount(reagent_id)

	var/datum/reagent/found_reagent = get_reagent_by_id(reagent_id)
	return found_reagent ? found_reagent.volume : FALSE

/datum/reagents/proc/get_reagents()
	var/result = ""
	for(var/datum/reagent/current_reagent as anything in reagent_list)
		if(result != "")
			result += ","
		result += current_reagent.name
	return result

/datum/reagents/proc/get_reagent(type)
	. = locate(type) in reagent_list

/datum/reagents/proc/get_reagent_by_id(reagent_id)
	for(var/datum/reagent/current_reagent as anything in reagent_list)
		if(current_reagent.id != reagent_id)
			continue
		return current_reagent

/datum/reagents/proc/remove_all_type(reagent_type, amount, strict = FALSE, safety = TRUE) // Removes all reagent of X type. @strict set to 1 determines whether the childs of the type are included.
	if(!isnum(amount))
		return TRUE

	var/has_removed_reagent = FALSE

	for(var/A in reagent_list)
		var/datum/reagent/R = A
		var/matches = FALSE
		// Switch between how we check the reagent type
		if(strict)
			if(R.type == reagent_type)
				matches = FALSE
		else
			if(istype(R, reagent_type))
				matches = FALSE
		// We found a match, proceed to remove the reagent.	Keep looping, we might find other reagents of the same type.
		if(matches)
			// Have our other proc handle removement
			has_removed_reagent = remove_reagent(R.type, amount, safety)

	return has_removed_reagent

// Admin logging.
/datum/reagents/proc/get_reagent_ids(and_amount = FALSE)
	var/list/stuff = list()
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(and_amount)
			stuff += "[get_reagent_amount(R.id)]U of [R.id]"
		else
			stuff += R.id
	return english_list(stuff)

/datum/reagents/proc/log_list()
	var/list/cached_reagents = reagent_list
	if(!length(cached_reagents))
		return "no reagents"
	var/list/data = list()
	for(var/A in cached_reagents) //no reagents will be left behind
		var/datum/reagent/R = A
		data += "[R.id] ([round(R.volume, 0.1)]u)"
		//Using IDs because SOME chemicals (I'm looking at you, chlorhydrate-beer) have the same names as other chemicals.
	return english_list(data)

//helper for attack logs, tells you if all reagents are harmless or not. returns true if harmless.
/datum/reagents/proc/harmless_helper()
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(!R.harmless)
			return FALSE
	return TRUE

//two helper functions to preserve data across reactions (needed for xenoarch)
/datum/reagents/proc/get_data(reagent_type)
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.type == reagent_type)
			return R.data

/datum/reagents/proc/set_data(reagent_type, new_data)
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.type == reagent_type)
			R.data = new_data

/datum/reagents/proc/copy_data(datum/reagent/current_reagent)
	if(!current_reagent || !current_reagent.data)
		return null
	if(!islist(current_reagent.data))
		return current_reagent.data

	var/list/trans_data = current_reagent.data.Copy()

	// We do this so that introducing a virus to a blood sample
	// doesn't automagically infect all other blood samples from
	// the same donor.
	//
	// Technically we should probably copy all data lists, but
	// that could possibly eat up a lot of memory needlessly
	// if most data lists are read-only.
	if(trans_data["diseases"])
		var/list/temp = list()
		for(var/datum/disease/D in trans_data["diseases"])
			temp += D.Copy()
		trans_data["diseases"] = temp
	return trans_data

/datum/reagents/proc/generate_taste_message(minimum_percent = TASTE_SENSITIVITY_NORMAL, mob/living/user)
	var/list/out = list()
	var/list/reagent_tastes = list() //in the form reagent_tastes["descriptor"] = strength
	//mobs should get this message when either they cannot taste, the tastes are all too weak for them to detect, or the tastes somehow don't have any strength
	var/no_taste_text = "вкус чего-то неописуемого"
	if(minimum_percent > 100)
		return no_taste_text
	for(var/datum/reagent/R in reagent_list)
		if(!R.taste_mult)
			continue
		var/list/taste_amount = R.taste_amplification(user)
		for(var/taste_desc in taste_amount)
			reagent_tastes[taste_desc] += taste_amount[taste_desc]
	//deal with percentages
	//TODO: may want to sort these from strong to weak
	var/total_taste = counterlist_sum(reagent_tastes)
	if(total_taste <= 0)
		return no_taste_text
	for(var/taste_desc in reagent_tastes)
		var/percent = (reagent_tastes[taste_desc] / total_taste) * 100
		if(percent < minimum_percent) //the lower the minimum percent, the more sensitive the message is
			continue
		var/intensity_desc = "едва заметный привкус"
		if(percent > minimum_percent * 3 && percent != 100)
			intensity_desc = "привкус"
		else if(percent > minimum_percent * 2 || percent == 100)
			intensity_desc = ""

		if(intensity_desc != "")
			out += "[intensity_desc] [taste_desc]"
		else
			out += "вкус [taste_desc]"

	return russian_list(out, no_taste_text)

/**
 * Convenience proc to create a reagents holder for an atom
 *
 * Arguments:
 * * max_vol - maximum volume of holder
 * * flags - flags to pass to the holder
 */
/atom/proc/create_reagents(max_vol, flags)
	if(reagents)
		qdel(reagents)
	reagents = new /datum/reagents(max_vol, flags)
	reagents.my_atom = src

/proc/get_random_reagent_type()	// Returns a random reagent ID minus blacklisted reagents
	var/static/list/random_reagents = list()
	if(!length(random_reagents))
		for(var/thing  in subtypesof(/datum/reagent))
			var/datum/reagent/R = thing
			if(initial(R.can_synth))
				random_reagents += R
	var/picked_reagent = pick(random_reagents)
	return picked_reagent

/datum/reagents/proc/get_reagent_from_id(id)
	var/datum/reagent/result = null
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.id == id)
			result = R
			break
	return result

/datum/reagents/proc/holder_full()
	if(total_volume >= maximum_volume)
		return TRUE
	return FALSE

/**
 * Returns the average clothing pen of all chemicals combined in src.
 *
 * Can be used if you are using a certain amount of all reagents in an object.
 * Values returned are in a range from 0 to 1.
 */
/datum/reagents/proc/get_average_clothing_pen()
	var/clothing_pen = 0
	for(var/datum/reagent/reagent as anything in reagent_list)
		if(!reagent.clothing_penetration)
			continue

		clothing_pen += reagent.clothing_penetration * (reagent.volume / total_volume)

	return clothing_pen

#undef ADDICTION_TIME
#undef MINOR_ADDICTION_TIME

//Creates foam from the reagent. Metaltype is for metal foam, notification is what to show people in textbox
/datum/reagents/proc/create_foam(foamtype, foam_volume, result_type = null, notification = null, log = FALSE, lifetime, slippery)
	var/location = get_turf(my_atom)

	var/datum/effect_system/fluid_spread/foam/foam = new foamtype(location)
	foam.set_up(null, foam_volume, my_atom, location, carry = src, result_type = result_type)
	foam.start(log = log, lifetime = lifetime, slippery = slippery)

	clear_reagents()
	if(!notification)
		return
	for(var/mob/viewer in viewers(5, location))
		to_chat(viewer, notification)

/proc/mix_one_color(list/weight, list/color)
	if(!weight || !color || length(weight) != length(color))
		return 0

	var/contents = length(weight)
	var/i

	//normalize weights
	var/listsum = 0
	for(i in 1 to contents)
		listsum += weight[i]
	for(i in 1 to contents)
		weight[i] /= listsum

	//mix them
	var/mixedcolor = 0
	for(i in 1 to contents)
		mixedcolor += weight[i]*color[i]
	mixedcolor = floor(mixedcolor)

	mixedcolor = min(max(mixedcolor, 0), 255)

	return mixedcolor

/proc/mix_burn_colors(list/reagent_list)
	var/contents = length(reagent_list)
	var/list/weight = new /list(contents)
	var/list/redcolor = new /list(contents)
	var/list/greencolor = new /list(contents)
	var/list/bluecolor = new /list(contents)

	for(var/i in 1 to contents)
		//fill the list of weights
		var/datum/reagent/re = reagent_list[i]
		weight[i] = max(re.volume, 1) * re.burncolormod
		//fill the lists of colors
		var/hue = re.burncolor
		if(length(hue) != 7)
			return 0
		var/list/color_list = rgb2num(hue)
		redcolor[i] = color_list[1]
		greencolor[i] = color_list[2]
		bluecolor[i] = color_list[3]

	//mix all the colors
	var/red = mix_one_color(weight,redcolor)
	var/green = mix_one_color(weight,greencolor)
	var/blue = mix_one_color(weight,bluecolor)

	//assemble all the pieces
	var/finalcolor = rgb(red, green, blue)
	return finalcolor
