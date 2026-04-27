// Blood system
// MARK: Definitions

///Multiplies the actually bled amount by this number for the purposes of turf reaction calculations.
#define EXOTIC_BLEED_MULTIPLIER 8

/// Natural bleed regeneration size (units per 2 sec)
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
#define OPEN_BODYPART_BLEEDING 0.75
/// Internal bleeding size (units per 2 sec)
#define BODYPART_INTERNAL_BLEEDING 0.5
/// Open fracture bleeding amount (units per 2 sec)
#define BODYPART_OPEN_FRACTURE_BLEEDING 0.5
/// Decrease bleeding size if no wounds (units per 2 sec)
#define BLEEDING_DECREASE 0.005
/// Multiplyer for bleeding calculate from bodypart value
#define BLEEDING_MODIFIER 0.45
/// How many bleeding is heavy bleeding
#define HEAVY_BLEEDING_RATE 5
/// Suppressed bleeding modifier
#define BRUISE_PACK_SUPPRESS_BLEEDING_MOD 0.80
/// Oxy damage if use tourniquet on head
#define MAX_SUPPRESS_BLEEDING_BY_HAND 15

// MARK: External organ procs

/obj/item/organ/external/proc/suppress_bloodloss(mob/living/user, mob/living/carbon/human/target, amount, duration)
	var/calculated_bleeding = max(0, bleeding_amount - bleedsuppress)
	if(calculated_bleeding <= 0)
		return
	var/suppress_amount = calculated_bleeding
	if(calculated_bleeding > amount)
		suppress_amount = amount
		balloon_alert(user, "кровотечение перевязано")
	else
		balloon_alert(user, "кровотечение ослаблено")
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
// Takes care blood loss and regeneration
/mob/living/carbon/human/handle_blood()
	if(HAS_TRAIT(src, TRAIT_GODMODE) || HAS_TRAIT(src, TRAIT_NO_BLOOD))
		bleed_rate = 0
		return
	// cryosleep or husked people do not pump the blood.
	if(bodytemperature < TCRYO || HAS_TRAIT(src, TRAIT_NO_CLONE))
		return
	// regenerate blood VERY slowly
	if(!HAS_TRAIT(src, TRAIT_NO_BLOOD_RESTORE) && blood_volume < BLOOD_VOLUME_NORMAL)
		AdjustBlood(BLOOD_REGENERATION)
	apply_current_blood_level_effect()
	calculate_current_bleeding()

/mob/living/carbon/human/proc/apply_current_blood_level_effect()
	switch(blood_volume)
		if(BLOOD_VOLUME_PALE to BLOOD_VOLUME_SAFE)
			adjust_blood_loss_damage(BLOOD_PALE_DAMAGE)

		if(BLOOD_VOLUME_OKAY to BLOOD_VOLUME_PALE)
			adjust_blood_loss_damage(BLOOD_OKAY_DAMAGE)
			if(prob(5))
				Confused(2 SECONDS)
				var/symptom = pick("слабость",
					"лёгкое головокружение",
					"небольшую тошноту")
				to_chat(src, span_warning("Вы чувствуете [symptom]."))

		if(BLOOD_VOLUME_BAD to BLOOD_VOLUME_OKAY)
			adjust_blood_loss_damage(BLOOD_BAD_DAMAGE)
			if(prob(5))
				EyeBlurry(12 SECONDS)
				Confused(12 SECONDS)
				var/symptom = pick("сильную слабость",
					"сильное головокружение",
					"нарастающую тошноту",
					"спутанность сознания")
				to_chat(src, span_warning("Вы чувствуете [symptom]."))

		if(BLOOD_VOLUME_SURVIVE to BLOOD_VOLUME_BAD)
			adjust_blood_loss_damage(BLOOD_SURVIVE_DAMAGE)
			if(prob(15))
				Confused(10 SECONDS)
				Slowed(15 SECONDS)
				Paralyse(rand(2 SECONDS, 6 SECONDS))
				var/symptom = pick("крайнюю слабость",
					"очень сильное головокружение",
					"невыносимую тошноту",
					"полную дезориентацию")
				to_chat(src, span_warning("Вы чувствуете [symptom]."))

		if(-INFINITY to BLOOD_VOLUME_SURVIVE)
			death()

/mob/living/carbon/human/proc/adjust_blood_loss_damage(amount) //if you want override damage type
	adjustOxyLoss(amount)

/mob/living/carbon/human/proc/add_bleeding_bodypart(obj/item/organ/external/bodypart)
	bleeding_bodyparts |= bodypart

/mob/living/carbon/human/proc/calculate_current_bleeding()
	//not calculate bleeding for fake dath
	if(HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return

	var/current_bleed = 0
	var/internal_bleeding_rate = 0
	var/has_arterial_bleed = FALSE
	// calculate bleeding regeneration
	var/bleeding_regeneration = BLEEDING_DECREASE
	var/list/bleeding_regen_mods = list()
	SEND_SIGNAL(src, COMSIG_MOB_GET_BLEEDING_REGEN_MOD, bleeding_regen_mods)
	for(var/new_mod in bleeding_regen_mods)
		bleeding_regeneration *= new_mod

	// calculate total bleeding from bodyparts
	var/list/bleeding_bodyparts_cache = bleeding_bodyparts
	for(var/obj/item/organ/external/bodypart as anything in bleeding_bodyparts_cache)
		if(bodypart.is_robotic())
			bleeding_bodyparts_cache -= bodypart
			continue

		if(bodypart.tourniquet) //all bloodloss suppressed
			continue

		if(bodypart.has_internal_bleeding())
			internal_bleeding_rate += BODYPART_INTERNAL_BLEEDING

		if(bodypart.has_fracture() && bodypart.fracture == FRACTURE_TYPE_OPEN && !bodypart.is_splinted())
			current_bleed += BODYPART_OPEN_FRACTURE_BLEEDING

		if(bodypart.has_arterial_bleeding() && left_hand_bleed_suppress_lib != bodypart && right_hand_bleed_suppress_lib != bodypart)
			has_arterial_bleed = TRUE

		if(bodypart.bleeding_amount > 0)
			bodypart.bleeding_amount = max(0, bodypart.bleeding_amount - bleeding_regeneration)
			if(bodypart.bleedsuppress > bodypart.bleeding_amount)
				bodypart.bleedsuppress = bodypart.bleeding_amount

		var/bodypart_bleeding = max(bodypart.bleeding_amount - bodypart.bleedsuppress, 0)
		bodypart_bleeding = bodypart_bleeding * BLEEDING_MODIFIER * bodypart.bleeding_mod

		// suppress bleeding by hands
		if(left_hand_bleed_suppress_lib == bodypart)
			bodypart_bleeding = max(0, bodypart_bleeding - MAX_SUPPRESS_BLEEDING_BY_HAND)

		if(right_hand_bleed_suppress_lib == bodypart)
			bodypart_bleeding = max(0, bodypart_bleeding - MAX_SUPPRESS_BLEEDING_BY_HAND)

		current_bleed += bodypart_bleeding
		var/embedded_length = LAZYLEN(bodypart.embedded_objects)

		if(embedded_length && bodypart.bleedsuppress > 0)
			current_bleed += EMBEDDED_ITEM_BLEEDING * embedded_length

		if(bodypart.open)
			current_bleed += OPEN_BODYPART_BLEEDING

		if(bodypart.bleeding_amount <= 0 && !bodypart.has_internal_bleeding() && !embedded_length && !bodypart.open)
			bleeding_bodyparts_cache -= bodypart

	// calculate bleed rate with regenretion and current bleed
	var/prev_bleed_rate = bleed_rate
	bleed_rate = current_bleed
	//manage alert
	if(prev_bleed_rate <= 0 && bleed_rate > 0)
		throw_alert(ALERT_BLEEDING, /atom/movable/screen/alert/bleeding)

	if(prev_bleed_rate > 0 && bleed_rate <= 0)
		clear_alert(ALERT_BLEEDING)

	// calculate addition bleeding from reagents
	var/additional_bleed_mod = 1
	var/heparin_amount = reagents.get_reagent_amount("heparin")
	if(heparin_amount > 0)
		additional_bleed_mod += round(clamp((heparin_amount / 20), 0, 1) * 0.75, 0.05) //heparin worsens existing bleeding

	var/traneksam_amount = reagents.get_reagent_amount("traneksam_acid")
	if(traneksam_amount > 0)
		additional_bleed_mod -= round(clamp((traneksam_amount / 10), 0, 1) * 0.75, 0.05) //traneksam acid suppress existing bleeding

	var/list/bleeding_mods = list()
	SEND_SIGNAL(src, COMSIG_MOB_GET_BLEEDING_MOD, bleeding_mods)
	for(var/new_mod in bleeding_mods)
		additional_bleed_mod *= new_mod

	// calculate speed mod by blood volume
	var/speed_by_volume = get_bloodloss_speed_mod_by_volume()
	// calculate speed mod by body temperature
	var/speed_by_bodytemperature = get_bloodloss_speed_mod_by_temperature()

	// apply internal bleeding
	if(internal_bleeding_rate)
		bleed_internal(internal_bleeding_rate * additional_bleed_mod * speed_by_volume * speed_by_bodytemperature)

	// apply bleeding
	if(bleed_rate && !bleedsuppress)
		bleed(bleed_rate * additional_bleed_mod * speed_by_volume * speed_by_bodytemperature)

	// make bloodsplatter for arterial bleeding
	if(has_arterial_bleed)
		var/blood_color = dna.species.blood_color
		var/splatter_dir = rand(0, 360)
		var/target_loc = get_turf(src)
		new /obj/effect/temp_visual/dir_setting/bloodsplatter(target_loc, splatter_dir, blood_color)

/mob/living/carbon/human/proc/get_bloodloss_speed_mod_by_volume()
	var/blood_volume_percent = clamp(blood_volume / BLOOD_VOLUME_NORMAL, 0, 1)
	return BLOODLOSS_SPEED_BY_VOLUME_MIN + (BLOODLOSS_SPEED_BY_VOLUME_MAX - BLOODLOSS_SPEED_BY_VOLUME_MIN) * blood_volume_percent

/mob/living/carbon/human/proc/get_bloodloss_speed_mod_by_temperature()
	if(bodytemperature >= BODYTEMP_NORMAL * 0.75)
		return BLOODLOSS_SPEED_BY_TEMP_MAX

	if(bodytemperature <= T0C)
		return BLOODLOSS_SPEED_BY_TEMP_MIN

	var/temperature_percent = clamp((bodytemperature - T0C) / (BODYTEMP_NORMAL * 0.75 - T0C), 0, 1)
	return BLOODLOSS_SPEED_BY_TEMP_MIN + (BLOODLOSS_SPEED_BY_TEMP_MAX - BLOODLOSS_SPEED_BY_TEMP_MIN) * temperature_percent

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
	var/datum/reagent/blood_reagent = GLOB.chemical_reagents_list[get_blood_id()]
	if(!istype(blood_reagent) || !isturf(loc))
		return .
	blood_reagent.reaction_turf(loc, amt * EXOTIC_BLEED_MULTIPLIER, dna.species.blood_color)

/mob/living/carbon/proc/bleed_internal(amt)
	if(!blood_volume)
		return FALSE

	. = TRUE

	AdjustBlood(-amt)

	if(prob(10 * amt)) // +5% chance per internal bleeding site that we'll cough up blood on a given tick.
		custom_emote(EMOTE_AUDIBLE, "кашля%(ет, ют)% кровью!")
		add_splatter_floor(loc, small_drip = TRUE)
		return .

/mob/living/carbon/human/bleed_internal(amt)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return FALSE
	amt *= physiology.bleed_mod
	. = ..()
	if(!. || !HAS_TRAIT(src, TRAIT_EXOTIC_BLOOD))
		return .
	var/datum/reagent/blood_reagent = GLOB.chemical_reagents_list[get_blood_id()]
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

	return ..(amount)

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

	var/blood_id = get_blood_id()
	if(!blood_id)
		return 0

	AdjustBlood(-amount)

	var/list/blood_data = get_blood_data(blood_id)

	if(iscarbon(AM))
		var/mob/living/carbon/C = AM
		if(blood_data["diseases"])
			for(var/datum/disease/virus/V in blood_data["diseases"])
				if(V.spread_flags < BLOOD)
					continue
				V.Contract(C)
		if(blood_id == C.get_blood_id() && !HAS_TRAIT(C, TRAIT_NO_BLOOD_RESTORE))//both mobs have the same blood substance
			if(blood_id == "blood") //normal blood
				if(!(blood_data["blood_type"] in get_safe_blood(C.dna.blood_type)) || !(blood_data["blood_species"] == C.dna.species.blood_species))
					C.reagents.add_reagent("toxin", amount * 0.5)
					return 1

			C.setBlood(min(C.blood_volume + round(amount, 0.1), BLOOD_VOLUME_NORMAL))
			return 1

	AM.reagents.add_reagent(blood_id, amount, blood_data, bodytemperature)
	return 1

/// Returns the color of the mob's blood.
/mob/living/proc/get_blood_color()
	var/bloodcolor = BLOOD_COLOR_RED
	var/list/b_data = get_blood_data(get_blood_id())
	if(b_data)
		bloodcolor = b_data["blood_color"] || BLOOD_COLOR_RED
	return bloodcolor

/mob/living/carbon/alien/get_blood_color()
	return BLOOD_COLOR_XENO

/mob/living/proc/get_blood_data(blood_id)
	return

/mob/living/carbon/human/get_blood_data(blood_id)
	var/blood_data = list()
	if(blood_id in GLOB.diseases_carrier_reagents)
		blood_data["diseases"] = list()
		for(var/datum/disease/D in diseases)
			blood_data["diseases"] += D.Copy()
		if(LAZYLEN(resistances))
			blood_data["resistances"] = resistances.Copy()

	switch(blood_id)
		if("blood")
			blood_data["donor"] = src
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

		if("slimejelly")
			blood_data["colour"] = dna.species.blood_color
			blood_data["blood_color"] = dna.species.blood_color

		if("cryoxadone")
			blood_data["blood_color"] = dna.species.blood_color

	return blood_data

//get the id of the substance this mob use as blood.
/mob/proc/get_blood_id()
	return ""

/mob/living/simple_animal/get_blood_id()
	if(blood_volume)
		return "blood"
	return ""

/mob/living/carbon/human/get_blood_id()
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return ""
	if(HAS_TRAIT(src, TRAIT_EXOTIC_BLOOD))	//some races may bleed water..or kethcup..
		return dna.species.exotic_blood
	return "blood"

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
	var/static/list/acceptable_blood = list("blood", "cryoxadone", "slimejelly")
	var/check_blood = get_blood_id()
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
 */
/mob/living/carbon/proc/spray_blood(splatter_direction, splatter_strength = 3)
	if(!isturf(loc))
		return
	var/obj/effect/decal/cleanable/blood/hitsplatter/our_splatter = new(loc, splatter_strength)

	our_splatter.blood_dna_info = get_blood_dna_list()
	our_splatter.transfer_mob_blood_dna(src)
	var/turf/target_turf = get_ranged_target_turf(src, splatter_direction, splatter_strength)
	our_splatter.fly_towards(target_turf, splatter_strength)

#undef EXOTIC_BLEED_MULTIPLIER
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
#undef BRUISE_PACK_SUPPRESS_BLEEDING_MOD
#undef HEAVY_BLEEDING_RATE
#undef BODYPART_INTERNAL_BLEEDING
#undef BODYPART_OPEN_FRACTURE_BLEEDING
#undef MAX_SUPPRESS_BLEEDING_BY_HAND
