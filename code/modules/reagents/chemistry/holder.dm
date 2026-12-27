#define ADDICTION_TIME 8 MINUTES
#define MINOR_ADDICTION_TIME 45 MINUTES

/datum/reagents
	var/list/datum/reagent/reagent_list = new/list()
	var/total_volume = 0
	var/maximum_volume = 100
	var/atom/my_atom = null
	var/chem_temp = T20C
	var/temperature_min = 0
	var/temperature_max = 10000
	var/list/datum/reagent/addiction_list = new/list()
	var/list/addiction_threshold_accumulated = new/list()
	var/flags
	var/locked = FALSE
	var/max_fire_rad = 5
	var/max_fire_int = 20
	var/max_fire_dur = 24
	var/min_fire_rad = 1
	var/min_fire_int = 3
	var/min_fire_dur = 3
	var/trigger_volatiles = FALSE
	/**
	 * TRUE when the last handle_reactions() found every reaction of these reagents missing a required reagent or catalyst type.
	 * Only a reagent type joining the holder can change that, so handle_reactions() returns at once while it is set.
	 * Amounts, reagent data, the temperature, the container and required_other are not part of it: a reaction that fails
	 * only on them leaves this FALSE. add_reagent(), remove_reagent(), del_reagent(), clear_reagents() and update_total() clear it.
	 */
	var/reactions_idle = FALSE

/datum/reagents/New(maximum = 100, temperature_minimum, temperature_maximum)
	maximum_volume = maximum
	if(temperature_minimum)
		temperature_min = temperature_minimum
	if(temperature_maximum)
		temperature_max = temperature_maximum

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
		update_total()

	handle_reactions()
	return total_transfered

/datum/reagents/proc/remove_all(amount = 1)
	if(total_volume > 0)
		var/part = amount / total_volume
		for(var/A in reagent_list)
			var/datum/reagent/R = A
			remove_reagent(R.type, R.volume * part)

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
	chem_temp = clamp(new_temp, temperature_min, temperature_max)
	if(react)
		temperature_react()
		handle_reactions()

/datum/reagents/proc/temperature_react() //Calls the temperature reaction procs without changing the temp.
	for(var/A in reagent_list)
		var/datum/reagent/current_reagent = A
		current_reagent.reaction_temperature(chem_temp, 100)

/datum/reagents/proc/temperature_reagents(exposed_temperature, divisor = 35, change_cap = 15) //This is what you use to change the temp of a reagent holder.
	//Do not manually change the reagent unless you know what youre doing.
	var/difference = abs(chem_temp - exposed_temperature)
	var/change = min(max((difference / divisor), 1), change_cap)
	if(exposed_temperature > chem_temp)
		chem_temp += change
	else if(exposed_temperature < chem_temp)
		chem_temp -= change

	chem_temp = max(min(chem_temp, temperature_max), temperature_min) //Cap for the moment.
	temperature_react()

	handle_reactions()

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
		flags &= ~(REAGENT_NOREACT)
	else
		flags |= REAGENT_NOREACT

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
	if(flags & REAGENT_NOREACT)
		return //Yup, no reactions here. No siree.
	// Heat on an ash pile and the like: nothing changed that could start a reaction since the last check.
	if(reactions_idle && !trigger_volatiles)
		return FALSE

	var/reaction_occured = FALSE
	var/reaction_possible = FALSE
	do
		reaction_occured = FALSE
		// Judged on the last pass, the one that found nothing to react.
		reaction_possible = FALSE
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
				// A required reagent type is missing. A reagent that is only short, or blood of another group, does not count:
				// code outside this file can change volume and data without telling the holder.
				var/missing_type = FALSE
				var/present_catalysts = 0
				for(var/B in C.required_reagents)
					var/datum/reagent/required_reagent = has_reagent(B, C.required_reagents[B])
					if(!required_reagent)
						missing_type = !has_reagent(B, 0)
						break
					if((B == /datum/reagent/blood) && (C.required_blood_group || C.required_blood_species))
						if(C.required_blood_group)
							if(!find_blood_group(C))
								break
						if(C.required_blood_species)
							if(!find_blood_species(C))
								break
					total_matching_reagents++
					multipliers += round(required_reagent.volume / C.required_reagents[B])
				for(var/B in C.required_catalysts)
					if(has_reagent(B, C.required_catalysts[B]))
						total_matching_catalysts++
						present_catalysts++
					else if(has_reagent(B, 0))
						present_catalysts++
				if(!missing_type && present_catalysts >= total_required_catalysts)
					reaction_possible = TRUE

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
					if(multiplier < 1)
						continue
					var/preserved_data = null
					for(var/B in C.required_reagents)
						if(!preserved_data)
							preserved_data = get_data(B)
						remove_reagent(B, (multiplier * C.required_reagents[B]), safety = TRUE)

					var/created_volume = C.result_amount*multiplier
					if(C.result)
						SSblackbox.record_feedback("tally", "chemical_reaction", C.result_amount * multiplier, C.result)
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
					break
	while(reaction_occured)
	if(trigger_volatiles)
		var/list/combust_data = calc_combust_data()
		if(combust_data)
			clear_reagents()
			combust(get_turf(my_atom), combust_data[COMBUST_DATA_RADIUS], combust_data[COMBUST_DATA_INTENSITY], combust_data[COMBUST_DATA_DURATION], combust_data[COMBUST_DATA_SUPPLEMENTED], combust_data[COMBUST_DATA_FIRECOLOR], combust_data[COMBUST_DATA_PENETRATING])
		trigger_volatiles = FALSE
	update_total()
	reactions_idle = !reaction_possible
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
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.type != reagent)
			del_reagent(R.type)
			update_total()

/datum/reagents/proc/del_reagent(reagent_type)
	reactions_idle = FALSE
	var/list/cached_reagents = reagent_list
	for(var/datum/reagent/reagent as anything in cached_reagents)
		if(reagent.type == reagent_type)
			if(isliving(my_atom))
				if(reagent.metabolizing)
					reagent.metabolizing = FALSE
					reagent.on_mob_end_metabolize(my_atom)
				var/mob/living/M = my_atom
				reagent.on_mob_delete(M)
			cached_reagents -= reagent
			qdel(reagent)
			update_total()
			if(my_atom)
				my_atom.on_reagent_change()
			return FALSE
	return TRUE

/datum/reagents/proc/update_total()
	reactions_idle = FALSE
	total_volume = 0
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		if(R.volume < 0.1)
			del_reagent(R.type)
		else
			total_volume += R.volume
	return FALSE

/datum/reagents/proc/clear_reagents()
	reactions_idle = FALSE
	for(var/A in reagent_list)
		var/datum/reagent/R = A
		del_reagent(R.type)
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

/// Pours `share` of the holder on a turf: its water joins the water on the floor, and all of it reacts with the turf. Uses nothing up.
/datum/reagents/proc/pour_on(turf/target, share = 1)
	var/poured = pour_water(target, share)
	var/turf/simulated/floor = target
	var/held = poured ? floor.get_floor_water() : 0
	reaction(target, REAGENT_TOUCH, share)
	if(poured && issimulatedturf(target))
		// The film that the reaction of water leaves is a part of what was poured.
		floor.take_floor_water(floor.get_floor_water() - held)

/// Adds `share` of the water in the holder to the water on the floor, as much as fits. Uses nothing up. Returns the litres that did: none on a turf that is dense or can't get wet.
/datum/reagents/proc/pour_water(turf/simulated/floor, share = 1)
	if(!istype(floor) || floor.density)
		return 0
	return floor.add_floor_water(get_water_units() * share * POOL_LITRES_PER_UNIT, chem_temp)

/// Units of water of any kind in the holder
/datum/reagents/proc/get_water_units()
	. = 0
	for(var/datum/reagent/water/water in reagent_list)
		. += water.volume

/// Fills the holder with water, as far as there is room. Returns the litres it keeps.
/datum/reagents/proc/add_water(litres)
	var/before = total_volume
	add_reagent(/datum/reagent/water, litres / POOL_LITRES_PER_UNIT, no_react = TRUE)
	. = max(total_volume - before, 0) * POOL_LITRES_PER_UNIT
	temperature_react()
	handle_reactions()

/// Whether there is no room for more than the holder would drop
/datum/reagents/proc/is_brimful()
	return maximum_volume - total_volume < POOL_LEAST_UNITS

/datum/reagents/proc/add_reagent_list(list/list_reagents, list/data = null) // Like add_reagent but you can enter a list. Format it like this: list(/datum/reagent/toxin = 10, /datum/reagent/consumable/ethanol/beer = 15)
	for(var/r_id in list_reagents)
		var/amt = list_reagents[r_id]
		add_reagent(r_id, amt, data)

/datum/reagents/proc/add_reagent(reagent_type, amount, list/data=null, reagtemp = T20C, no_react = FALSE)
	reactions_idle = FALSE
	if(!ispath(reagent_type))
		stack_trace("invalid reagent passed to add reagent [reagent_type]")
		return FALSE

	if(!IS_FINITE(amount))
		stack_trace("non finite amount passed to add reagent [amount] [reagent_type]")
		return TRUE

	update_total()
	if(total_volume + amount > maximum_volume)
		amount = (maximum_volume - total_volume) // Doesnt fit in. Make it disappear. Shouldnt happen. Will happen.
	if(amount <= 0)
		return FALSE

	chem_temp = clamp((chem_temp * total_volume + reagtemp * amount) / (total_volume + amount), temperature_min, temperature_max) // equalize with new chems
	if(SEND_SIGNAL(src, COMSIG_EARLY_REAGENT_ADDED, reagent_type, amount, data, reagtemp, no_react, chem_temp) & COMPONENT_PREVENT_ADD_REAGENT)
		return FALSE

	var/list/cached_reagents = reagent_list
	for(var/datum/reagent/cached_reagent in cached_reagents)
		if(cached_reagent.type != reagent_type)
			continue

		cached_reagent.volume += amount
		update_total()
		if(my_atom)
			my_atom.on_reagent_change()
		cached_reagent.on_merge(data)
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
	if(my_atom)
		my_atom.on_reagent_change()

	if(!no_react)
		temperature_react()
		handle_reactions()

	return amount


/datum/reagents/proc/check_and_add(reagent, check, add)
	if(get_reagent_amount(reagent) < check)
		add_reagent(reagent, add)
		return TRUE

/datum/reagents/proc/remove_reagent(reagent, amount, safety) //Added a safety check for the trans_id_to
	reactions_idle = FALSE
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
			if(my_atom)
				my_atom.on_reagent_change()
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

///////////////////////////////////////////////////////////////////////////////////

// Convenience proc to create a reagents holder for an atom
// Max vol is maximum volume of holder
/atom/proc/create_reagents(max_vol, temperature_minimum, temperature_maximum)
	reagents = new /datum/reagents(max_vol, temperature_minimum, temperature_maximum)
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

//================================TASTE===================================================
/**
 * Returns what this holder's reagents taste like
 *
 * Arguments:
 * * mob/living/taster - who is doing the tasting. Some mobs can pick up specific flavours.
 * * minimum_percent - the lower the minimum percent, the more sensitive the message is.
 */
/datum/reagents/proc/generate_taste_message(mob/living/taster, minimum_percent)
	return generate_reagents_taste_message(reagent_list, taster, minimum_percent)
