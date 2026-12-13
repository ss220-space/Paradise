// Blood system
// MARK: Definitions

///Multiplies the actually bled amount by this number for the purposes of turf reaction calculations.
#define EXOTIC_BLEED_MULTIPLIER 5
/// How many bleeding is heavy bleeding
#define HEAVY_BLEEDING_RATE 5

// MARK: External organ procs

/obj/item/organ/external/proc/suppress_bloodloss(mob/living/user, mob/living/carbon/human/target, amount, duration)
	var/calculated_bleeding = max(0, bleeding_amount - bleedsuppress)
	if(calculated_bleeding <= 0)
		return
	var/suppress_amount = calculated_bleeding
	if(calculated_bleeding > amount)
		suppress_amount = amount
		balloon_alert(user, "кровотечение ослаблено")
	else
		balloon_alert(user, "кровотечение перевязано")
	bleedsuppress += suppress_amount
	addtimer(CALLBACK(src, PROC_REF(resume_bleeding), target, suppress_amount), duration)

/obj/item/organ/external/proc/resume_bleeding(mob/living/carbon/human/target, amount)
	bleedsuppress = max(bleedsuppress - amount, 0)
	if(target.stat != DEAD && (bleeding_amount - bleedsuppress) > 0)
		to_chat(target, span_warning("Повязка полностью пропиталась кровью и больше не ослабляет кровотечение."))

/obj/item/organ/external/proc/heal_bleeding(mob/living/user, mob/living/carbon/human/target, bleeding_heal_amount, brute_damage)
	bleeding_amount = max(0, bleeding_amount - bleeding_heal_amount)
	if(brute_damage > 0)
		target.apply_damage(brute_damage, def_zone = src)
	if(!bleeding_amount)
		balloon_alert(user, "кровотечение остановлено")
		return
	balloon_alert(user, "кровотечение ослаблено")

/mob/living/carbon/human/has_bleeding()
	return bleed_rate > 0

/mob/living/carbon/human/has_heavy_bleeding()
	return bleed_rate >= HEAVY_BLEEDING_RATE


// MARK: Human bleeding
/mob/living/carbon/human/proc/adjust_blood_loss_damage(amount) //if you want override damage type
	adjustOxyLoss(amount)

/mob/living/carbon/human/proc/add_bleeding_bodypart(obj/item/organ/external/bodypart)
	bleeding_bodyparts |= bodypart

/// Makes a blood drop, leaking amt units of blood from the mob
/mob/living/carbon/proc/bleed(amt)
	if(!blood_volume)
		return FALSE

	. = TRUE
	AdjustBlood(-amt)

	//Blood loss still happens in locker, floor stays clean
	if(!isturf(loc))
		return

	if(amt >= 10)
		add_splatter_floor(loc)
	else
		add_splatter_floor(loc, small_drip = TRUE)

/mob/living/carbon/human/bleed(amt)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return FALSE
	amt *= physiology.bleed_mod
	. = ..()
	if(!. || !HAS_TRAIT(src, TRAIT_EXOTIC_BLOOD))
		return .
	var/datum/reagent/blood_reagent = GLOB.chemical_reagents_list[get_blood_type()]
	if(!istype(blood_reagent) || !isturf(loc))
		return .
	blood_reagent.reaction_turf(loc, amt * EXOTIC_BLEED_MULTIPLIER, dna.species.blood_color)

/mob/living/carbon/proc/bleed_internal(amt, chest_source = TRUE)
	if(!blood_volume)
		return FALSE

	. = TRUE

	AdjustBlood(-amt)

	if(chest_source && prob(10 * amt)) // +5% chance per internal bleeding site that we'll cough up blood on a given tick.
		custom_emote(EMOTE_AUDIBLE, "кашля%(ет, ют)% кровью!")
		add_splatter_floor(loc, small_drip = TRUE)
		return .

/mob/living/carbon/human/bleed_internal(amt, chest_source = TRUE)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return FALSE
	amt *= physiology.bleed_mod
	. = ..()
	if(!. || !chest_source || !HAS_TRAIT(src, TRAIT_EXOTIC_BLOOD))
		return .
	var/datum/reagent/blood_reagent = GLOB.chemical_reagents_list[get_blood_type()]
	if(!istype(blood_reagent) || !isturf(loc))
		return .
	blood_reagent.reaction_turf(loc, amt * EXOTIC_BLEED_MULTIPLIER, dna.species.blood_color)

/mob/living/proc/AdjustBlood(amount = 0)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return FALSE

	if(SEND_SIGNAL(src, COMSIG_LIVING_BLOOD_ADJUST, amount) & COMPONENT_PREVENT_BLOODLOSS)
		return FALSE

	blood_volume = max(round(blood_volume + amount, DAMAGE_PRECISION), 0)
	SEND_SIGNAL(src, COMSIG_LIVING_BLOOD_ADJUSTED, amount)

	return TRUE

/mob/living/carbon/human/AdjustBlood(amount = 0, bleed_mode_affect = FALSE)
	if(bleed_mode_affect)
		amount *= physiology.bleed_mod

	var/previous_volume = blood_volume
	var/field_trauma = uses_field_trauma()
	if(field_trauma)
		amount += blood_volume_remainder
	. = ..(amount)
	if(. && field_trauma)
		blood_volume_remainder = blood_volume > 0 ? amount - (blood_volume - previous_volume) : 0
	if(dilution_volume && blood_volume < previous_volume)
		dilution_volume *= blood_volume / previous_volume

/mob/living/carbon/human/setBlood(amount)
	var/previous_volume = blood_volume
	. = ..()
	if(.)
		blood_volume_remainder = 0
	if(dilution_volume && blood_volume < previous_volume)
		dilution_volume *= blood_volume / previous_volume

/// Volume-limited infusion. The donor fraction follows blood through bags and syringes.
/mob/living/carbon/proc/receive_blood_volume(amount, dilution_fraction = 0)
	var/accepted = min(round(amount, 0.1), BLOOD_VOLUME_NORMAL - blood_volume)
	return accepted > 0 && setBlood(blood_volume + accepted)

/mob/living/carbon/human/receive_blood_volume(amount, dilution_fraction = 0)
	var/previous_volume = blood_volume
	. = ..()
	if(!uses_field_trauma() || amount <= 0 || HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return .
	var/added = max(0, blood_volume - previous_volume)
	var/incoming_dilution = clamp(dilution_fraction, 0, 1)
	dilution_volume += added * incoming_dilution
	// At full volume a compatible, less dilute transfusion can still displace
	// diluted fluid. Never credit more oxygen carrier than the donor supplied.
	if(dilution_volume > 0 && blood_volume >= BLOOD_VOLUME_NORMAL)
		var/exchange = clamp(round(amount, 0.1) - added, 0, blood_volume)
		var/gain = exchange * max(0, dilution_volume / blood_volume - incoming_dilution)
		if(gain > 0)
			dilution_volume = max(0, dilution_volume - gain)
			return TRUE

/mob/living/proc/setBlood(amount)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return FALSE

	if(SEND_SIGNAL(src, COMSIG_LIVING_EARLY_SET_BLOOD, amount) & COMPONENT_PREVENT_BLOODLOSS)
		return FALSE

	blood_volume = max(round(amount, DAMAGE_PRECISION), 0)
	SEND_SIGNAL(src, COMSIG_LIVING_SET_BLOOD, amount)

	return TRUE

/mob/living/proc/restore_blood()
	setBlood(initial(blood_volume))

/mob/living/carbon/human/restore_blood()
	dilution_volume = 0
	setBlood(BLOOD_VOLUME_NORMAL)
	bleed_rate = 0

/****************************************************
				BLOOD TRANSFERS
****************************************************/

//Gets blood from mob to a container or other mob, preserving all data in it.
/mob/living/proc/transfer_blood_to(atom/movable/AM, amount, forced)
	if(!blood_volume || !AM.reagents)
		return 0
	if(blood_volume < BLOOD_VOLUME_BAD && !forced)
		return 0

	if(blood_volume < amount)
		amount = blood_volume

	var/blood_type = get_blood_type()
	if(!blood_type)
		return 0

	var/list/blood_data = get_blood_data(blood_type)
	if(!AdjustBlood(-amount))
		return 0

	if(iscarbon(AM))
		var/mob/living/carbon/C = AM
		if(blood_data["diseases"])
			for(var/datum/disease/virus/V in blood_data["diseases"])
				V.Contract(C)
		if(blood_type == C.get_blood_type() && !HAS_TRAIT(C, TRAIT_NO_BLOOD_RESTORE))//both mobs have the same blood substance
			if(blood_type == /datum/reagent/blood) //normal blood
				if(!(blood_data["blood_type"] in get_safe_blood(C.dna.blood_type)) || !(blood_data["blood_species"] == C.dna.species.blood_species))
					C.reagents.add_reagent(/datum/reagent/toxin, amount * 0.5)
					return 1

			C.receive_blood_volume(amount, blood_data?["dilution_fraction"])
			return 1

	AM.reagents.add_reagent(blood_type, amount, blood_data, bodytemperature)
	return 1

/// Returns the color of the mob's blood, or null if the mob has no blood.
/mob/living/proc/get_blood_color()
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return null
	var/blood_type = get_blood_type()
	var/list/blood_data = get_blood_data(blood_type)
	var/blood_color = LAZYACCESS(blood_data, "blood_color")
	if(blood_color)
		return blood_color
	var/datum/reagent/exotic = GLOB.chemical_reagents_list[blood_type]
	return exotic?.color

/mob/living/proc/get_blood_data(blood_type)
	return

/mob/living/carbon/human/get_blood_data(blood_type)
	var/blood_data = list()
	if(blood_type in GLOB.diseases_carrier_reagents)
		blood_data["diseases"] = list()
		for(var/datum/disease/D in diseases)
			blood_data["diseases"] += D.Copy()
		if(LAZYLEN(resistances))
			blood_data["resistances"] = resistances.Copy()

	switch(blood_type)
		if(/datum/reagent/blood)
			if(dilution_volume && blood_volume > 0)
				blood_data["dilution_fraction"] = clamp(dilution_volume / blood_volume, 0, 1)
			// A weakref, so a blood sample does not keep a deleted donor alive.
			blood_data["donor"] = WEAKREF(src)
			blood_data["blood_DNA"] = copytext(dna.unique_enzymes,1,0)
			var/list/temp_chem = list()
			for(var/datum/reagent/R in reagents.reagent_list)
				temp_chem[R.id] = R.volume
			blood_data["trace_chem"] = list2params(temp_chem)
			if(mind)
				blood_data["mind"] = mind
			if(ckey)
				blood_data["ckey"] = ckey
			if(!suiciding && !HAS_TRAIT(src, TRAIT_NO_SCAN))
				blood_data["cloneable"] = 1
			blood_data["blood_type"] = copytext(src.dna.blood_type, 1, 0)
			blood_data["blood_species"] = dna.species.blood_species
			blood_data["gender"] = gender
			blood_data["real_name"] = real_name
			blood_data["blood_color"] = dna.species.blood_color
			blood_data["factions"] = faction
			blood_data["dna"] = dna.Clone()

		if(/datum/reagent/slimejelly)
			blood_data["colour"] = dna.species.blood_color
			blood_data["blood_color"] = dna.species.blood_color

		if(/datum/reagent/medicine/cryoxadone)
			blood_data["blood_color"] = dna.species.blood_color

	return blood_data

//get the id of the substance this mob use as blood.
/mob/proc/get_blood_type()
	return ""

/mob/living/simple_animal/get_blood_type()
	if(blood_volume)
		return /datum/reagent/blood
	return ""

/mob/living/carbon/human/get_blood_type()
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return ""
	if(HAS_TRAIT(src, TRAIT_EXOTIC_BLOOD))	//some races may bleed water..or kethcup..
		return dna.species.exotic_blood
	return /datum/reagent/blood

// This is has more potential uses, and is probably faster than the old proc.
/proc/get_safe_blood(bloodtype)
	. = list()
	if(!bloodtype)
		return
	switch(bloodtype)
		if("A-")
			return list("A-", "O-")
		if("A+")
			return list("A-", "A+", "O-", "O+")
		if("B-")
			return list("B-", "O-")
		if("B+")
			return list("B-", "B+", "O-", "O+")
		if("AB-")
			return list("A-", "B-", "O-", "AB-")
		if("AB+")
			return list("A-", "A+", "B-", "B+", "O-", "O+", "AB-", "AB+")
		if("O-")
			return list("O-")
		if("O+")
			return list("O-", "O+")


//to add a splatter of blood or other mob liquid.
/mob/living/proc/add_splatter_floor(turf/T, small_drip, shift_x, shift_y, amt)
	var/static/list/acceptable_blood = list(/datum/reagent/blood, /datum/reagent/medicine/cryoxadone, /datum/reagent/slimejelly)
	var/check_blood = get_blood_type()
	if(!check_blood || !(check_blood in acceptable_blood))//is it blood or welding fuel?
		return
	if(!T)
		T = get_turf(src)
	if(!T || T.density || isopenspaceturf(T) && !GET_TURF_BELOW(T))
		return

	var/list/temp_blood_DNA
	var/list/b_data = get_blood_data(check_blood)

	if(small_drip)
		// Only a certain number of drips (or one large splatter) can be on a given turf.
		var/obj/effect/decal/cleanable/blood/drip/drop = locate() in T
		if(drop)
			if(drop.drips < 5)
				drop.drips++
				drop.overlays |= pick(drop.random_icon_states)
				drop.transfer_mob_blood_dna(src)
				drop.basecolor = b_data["blood_color"]
				drop.update_icon()
			else
				temp_blood_DNA = list()
				temp_blood_DNA |= drop.blood_DNA.Copy() //we transfer the dna from the drip to the splatter
				qdel(drop)
		else
			drop = new(T)
			drop.transfer_mob_blood_dna(src)
			drop.basecolor = b_data["blood_color"]
			drop.update_icon()
			return

	// Find a blood decal or create a new one.
	var/obj/effect/decal/cleanable/blood/splatter/B = locate() in T
	var/list/bloods = get_atoms_of_type(T, B, TRUE, 0, 0) //Get all the non-projectile-splattered blood on this turf (not pixel-shifted).
	if(shift_x || shift_y)
		bloods = get_atoms_of_type(T, B, TRUE, shift_x, shift_y) //Get all the projectile-splattered blood at these pixels on this turf (pixel-shifted).
		B = locate() in bloods
	if(!B)
		B = new(T)
	if(B.bloodiness < MAX_SHOE_BLOODINESS) //add more blood, up to a limit
		B.bloodiness += BLOOD_AMOUNT_PER_DECAL
	B.transfer_mob_blood_dna(src) //give blood info to the blood decal.
	if(temp_blood_DNA)
		B.blood_DNA |= temp_blood_DNA
	B.pixel_x = (shift_x)
	B.pixel_y = (shift_y)
	B.update_icon()
	if(shift_x || shift_y)
		B.off_floor = TRUE
		B.layer = BELOW_MOB_LAYER //So the blood lands ontop of things like posters, windows, etc.

/mob/living/carbon/alien/add_splatter_floor(turf/T, small_drip, shift_x, shift_y, amt)
	if(!T)
		T = get_turf(src)

	var/obj/effect/decal/cleanable/blood/xeno/splatter/B = locate() in T
	var/list/bloods = get_atoms_of_type(T, B, TRUE, 0, 0) //The more the better.
	if(shift_x || shift_y)
		bloods = get_atoms_of_type(T, B, TRUE, shift_x, shift_y)
		B = locate() in bloods
	if(!B)
		B = new(T)

	B.blood_DNA["UNKNOWN DNA"] = "X*"
	B.pixel_x = (shift_x)
	B.pixel_y = (shift_y)
	if(shift_x || shift_y)
		B.off_floor = TRUE
		B.layer = BELOW_MOB_LAYER

/mob/living/silicon/robot/add_splatter_floor(turf/T, small_drip, shift_x, shift_y, amt)
	if(!T)
		T = get_turf(src)

	var/obj/effect/decal/cleanable/blood/oil/streak/O = locate() in T
	var/list/oils = get_atoms_of_type(T, O, TRUE, 0, 0) //Don't let OSHA catch wind of this.
	if(shift_x || shift_y)
		oils = get_atoms_of_type(T, O, TRUE, shift_x, shift_y)
		O = locate() in oils
	if(!O)
		O = new(T)

	O.pixel_x = (shift_x)
	O.pixel_y = (shift_y)
	if(shift_x || shift_y)
		O.off_floor = TRUE
		O.layer = BELOW_MOB_LAYER

/mob/living/silicon/robot/cogscarab/add_splatter_floor(turf/T, small_drip, shift_x, shift_y, amt)
	if(!T)
		T = get_turf(src)

	var/obj/effect/decal/cleanable/blood/clock/streak/oil = locate() in T
	var/list/oils = get_atoms_of_type(T, oil, TRUE, 0, 0)
	if(shift_x || shift_y)
		oils = get_atoms_of_type(T, oil, TRUE, shift_x, shift_y)
		oil = locate() in oils
	if(!oil)
		oil = new(T)

	oil.pixel_x = (shift_x)
	oil.pixel_y = (shift_y)
	if(shift_x || shift_y)
		oil.off_floor = TRUE
		oil.layer = BELOW_MOB_LAYER

/**
 * This proc is a helper for spraying blood for things like slashing/piercing wounds and dismemberment.
 *
 * The strength of the splatter in the second argument determines how much it can dirty and how far it can go
 *
 * Arguments:
 * * splatter_direction: Which direction the blood is flying
 * * splatter_strength: How many tiles it can go, and how many items it can pass over and dirty
 * * damage_dealt: The final damage dealt to the mob (after armor), used to determine blood effects
 */
/mob/living/proc/spray_blood(splatter_direction, splatter_strength = 3, damage_dealt = 0)
	if(!isturf(loc))
		return
	var/splatter_color = get_blood_color()
	if(!splatter_color)
		return
	var/obj/effect/decal/cleanable/blood/hitsplatter/our_splatter = new(loc, splatter_strength)

	our_splatter.blood_dna_info = get_blood_dna_list()
	our_splatter.transfer_mob_blood_dna(src)
	our_splatter.basecolor = splatter_color
	our_splatter.damage_dealt = damage_dealt
	our_splatter.update_appearance(UPDATE_ICON)
	var/turf/target_turf = get_ranged_target_turf(src, splatter_direction, splatter_strength)
	our_splatter.fly_towards(target_turf, splatter_strength)

#undef EXOTIC_BLEED_MULTIPLIER
#undef HEAVY_BLEEDING_RATE
