// Accuracy datum for /obj/item/gun

GLOBAL_DATUM_INIT(gun_accuracy_sniper, /datum/gun_accuracy, GUN_ACCURACY_SNIPER)

//MARK: Accuracy datum
/datum/gun_accuracy
	var/head = 100
	var/chest = 100
	var/arms = 100
	var/legs = 100
	var/hands = 100
	var/foots = 100
	var/other = 100
	/// Two hand gun bonus spread
	var/dual_wield_spread = 24
	/// Shot spread in ange
	var/min_spread = 0
	var/max_spread = 0
	var/spread_restore_duration = 0
	var/spread_increase_step = 0
	// runtime variables
	var/current_spread = 0
	var/last_shot_time = 0
	var/spread_skill_mod = SPREAD_MOD
	var/accuracy_skill_mod = ACCURACY_MOD

/datum/gun_accuracy/proc/add_accuracy(delta = 0)
	head += delta
	chest += delta
	arms += delta
	legs += delta
	hands += delta
	foots += delta
	other += delta

/datum/gun_accuracy/proc/getList()
	return list("head" = head, "chest" = chest, "arms" = arms, "legs" = legs, "hands" = hands, "foots" = foots, "other" = other, "min_spread" = min_spread, "max_spread" = max_spread, "dual_wield_spread" = dual_wield_spread)

/datum/gun_accuracy/proc/get_accuracy_for(def_zone)
	switch(def_zone)
		if(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN)
			return chest
		if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH)
			return head
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			return legs
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return arms
		if(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			return foots
		if(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			return hands
		else
			return other

/proc/getAccuracy(head = 75, chest = 100, arms = 66, legs = 66, hands = 50, foots = 50, other = 50, min_spread = 0, max_spread = 0, dual_wield_spread = 24)
	var/datum/gun_accuracy/acc = new /datum/gun_accuracy()
	acc.head = head
	acc.chest = chest
	acc.arms = arms
	acc.legs = legs
	acc.hands = hands
	acc.foots = foots
	acc.other = other
	acc.min_spread = min_spread
	acc.max_spread = max_spread
	acc.dual_wield_spread = dual_wield_spread
	return acc

// MARK: Accuracy
/datum/gun_accuracy/minimal
	head = 66
	chest = 85
	arms = 50
	legs = 50
	hands = 33
	foots = 33
	other = 33
	dual_wield_spread = 45
	min_spread = 5
	max_spread = 15
	spread_increase_step = 3
	spread_restore_duration = 2 SECONDS


/datum/gun_accuracy/minimal/old
	min_spread = 15

/datum/gun_accuracy/shotgun
	head = 70
	arms = 60
	legs = 60
	hands = 40
	foots = 40
	other = 40
	dual_wield_spread = 35
	min_spread = 5
	max_spread = 30
	spread_increase_step = 5
	spread_restore_duration = 1 SECONDS

/datum/gun_accuracy/default
	head = 75
	arms = 66
	legs = 66
	hands = 50
	foots = 50
	other = 50

/datum/gun_accuracy/pistol
	head = 75
	arms = 66
	legs = 66
	hands = 50
	foots = 50
	other = 50
	min_spread = 3
	max_spread = 15
	spread_increase_step = 3
	spread_restore_duration = 1 SECONDS

/datum/gun_accuracy/pistol/enforcer
	min_spread = 2
	max_spread = 11

/datum/gun_accuracy/pistol/laser
	min_spread = 1
	max_spread = 8
	spread_increase_step = 2

/datum/gun_accuracy/pistol/uplink
	head = 80
	arms = 75
	legs = 75
	hands = 60
	foots = 60
	other = 60
	min_spread = 2
	max_spread = 10
	spread_increase_step = 2

/datum/gun_accuracy/pistol/uplink/scarecrow
	min_spread = 10
	max_spread = 35
	spread_increase_step = 1

/datum/gun_accuracy/pistol/stechkin
	min_spread = 2
	max_spread = 7

/datum/gun_accuracy/rifle
	head = 90
	chest = 120
	arms = 80
	legs = 80
	hands = 66
	foots = 66
	other = 66
	max_spread = 12
	spread_increase_step = 2
	spread_restore_duration = 1 SECONDS

/datum/gun_accuracy/rifle/laser
	max_spread = 5
	spread_increase_step = 1

/datum/gun_accuracy/rifle/uplink
	head = 95
	chest = 150
	arms = 85
	legs = 85
	hands = 75
	foots = 75
	other = 75
	min_spread = 1
	max_spread = 8
	spread_increase_step = 1

/datum/gun_accuracy/sniper
	head = 200
	chest = 200
	arms = 200
	legs = 200
	hands = 200
	foots = 200
	other = 200
	///Additional spread when dual wielding.

// MARK: Specific accuracy

/datum/gun_accuracy/rifle/extend_spread
	min_spread = 8
	max_spread = 30

/datum/gun_accuracy/minimal/gatling
	min_spread = 10
	max_spread = 40

/datum/gun_accuracy/pistol/extends_spread
	min_spread = 10
	max_spread = 23

/datum/gun_accuracy/bow
	head = 75
	arms = 66
	legs = 66
	hands = 50
	foots = 50
	other = 50
	min_spread = 10
	max_spread = 25
	spread_skill_mod = BOW_SPREAD_MOD
	accuracy_skill_mod = BOW_ACCURACY_MOD

/datum/gun_accuracy/bow/advanced
	head = 85
	arms = 76
	legs = 76
	hands = 60
	foots = 60
	other = 60
	min_spread = 8
	max_spread = 20

/datum/gun_accuracy/bow/master
	head = 90
	arms = 81
	legs = 81
	hands = 70
	foots = 70
	other = 70
	min_spread = 6
	max_spread = 15

// MARK: Procs

/datum/gun_accuracy/proc/randomize_spread(mob/living/user, bonus_spread, shoots_count)
	// no spread guns
	if(!max_spread)
		return round((rand() - 0.5) * bonus_spread)
	// spread increase logic
	if(spread_increase_step)
		current_spread = min(current_spread + spread_increase_step * shoots_count, max_spread)
	CALCULATE_SKILL_MOD(user, spread_skill_mod, skill_mod)
	// randomize spread
	var/rnd_angle = round((rand() - 0.5) * (current_spread + bonus_spread) * skill_mod)
	if(HAS_TRAIT(user, TRAIT_BADASS))
		return 0.5 * rnd_angle
	return rnd_angle

/obj/projectile/proc/calculate_hit_chance(obj/projectile/projectile, mob/living/target)
	// Once the trajectory intersects the selected patient, a failed zone roll
	// scatters over the body. Do not first roll the same distance and skill to pass through.
	if(forced_accuracy || (ishuman(target) && projectile.is_aimed_contact(target)))
		return 100
	var/distance = get_dist(starting, target)
	if(distance < 2) //point-back shot (diagonal dist is 1.414)
		return 100
	var/obj/item/gun/gun = projectile.firer_source_atom
	var/datum/gun_accuracy/gun_accuracy = GLOB.gun_accuracy_sniper
	if(istype(gun))
		gun_accuracy = gun.accuracy
	var/def_zone_accuracy = gun_accuracy.get_accuracy_for(projectile.aimed_zone || projectile.def_zone)
	var/distance_mod = accuracy_for_distance(distance) / 100
	var/skill_mod = 1
	if(projectile.firer)
		CALCULATE_SKILL_MOD(projectile.firer, ACCURACY_MOD, skill_modifier)
		skill_mod = skill_modifier
	return clamp(def_zone_accuracy * distance_mod * skill_mod, 0, 100)

#define FULL_ACCURACY_DISTANCE 3
#define MIN_ACCURACY_DISTANCE 20
#define MIN_ACCURACY_PERCENT 50
#define FULL_ACCURACY_PERCENT 100

/obj/projectile/proc/accuracy_for_distance(distance)
	if(distance < FULL_ACCURACY_DISTANCE)
		return FULL_ACCURACY_PERCENT
	var/distance_progress = 1 - clamp((distance - FULL_ACCURACY_DISTANCE) / (MIN_ACCURACY_DISTANCE - FULL_ACCURACY_DISTANCE), 0, 1)
	return clamp(distance_progress * (FULL_ACCURACY_PERCENT - MIN_ACCURACY_PERCENT) + MIN_ACCURACY_PERCENT, 0, 100)

/// This roll only selects a body part after contact. It never changes the trajectory.
/// Distance is measured from launch, with same-tile and adjacent contacts at one tile.
/// Melee has no flight distance and uses a separate progression.
/proc/aimed_zone_chance(zone, level, distance, datum/gun_accuracy/profile)
	if(level >= SKILL_LEVEL_LEGEND)
		return 100
	if(level <= SKILL_LEVEL_UNAVAILABLE)
		return 0
	var/static/list/half_range = list(1, 2, 3.5, 5.5, 8, 12)
	var/static/list/melee_head = list(3, 7, 13, 22, 34, 50)
	var/static/list/melee_small = list(5, 10, 17, 26, 38, 55)
	var/static/list/melee_limb = list(10, 18, 27, 38, 50, 68)
	var/static/list/melee_abdomen = list(22, 32, 43, 55, 68, 82)
	var/static/list/melee_chest = list(74, 77, 80, 84, 89, 94)
	var/static/datum/gun_accuracy/default/standard = new
	var/radius = half_range[level]
	zone = check_zone(zone)
	switch(zone)
		if(BODY_ZONE_HEAD)
			if(isnull(distance))
				return melee_head[level]
		if(BODY_ZONE_CHEST)
			if(isnull(distance))
				return melee_chest[level]
		if(BODY_ZONE_PRECISE_GROIN)
			if(isnull(distance))
				return melee_abdomen[level]
			radius *= 2
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			if(isnull(distance))
				return melee_limb[level]
			radius *= 1.5
		else
			if(isnull(distance))
				return melee_small[level]
			radius *= 1.15
	// Apply equipment differences to effective range, not to a second hit roll.
	if(profile)
		radius *= 1 + clamp((profile.get_accuracy_for(zone) - standard.get_accuracy_for(zone)) / 200, -0.25, 0.15)
	var/ratio = max(1, distance) / radius
	var/chance = 100 / (1 + ratio * ratio)
	// Aiming at the centre must never be worse than aiming elsewhere and scattering.
	if(zone == BODY_ZONE_CHEST)
		chance = 70 + chance * 0.30
	return clamp(round(chance), 1, 99)

/// A failed precision check cannot roll the requested part again. No incidental headshots.
/proc/scattered_hit_zone(exclude)
	if(exclude != BODY_ZONE_CHEST && prob(70))
		return BODY_ZONE_CHEST
	if(exclude != BODY_ZONE_PRECISE_GROIN && prob(33))
		return BODY_ZONE_PRECISE_GROIN
	var/static/list/limbs = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/index = limbs.Find(exclude)
	if(!index)
		return pick(limbs)
	return limbs[1 + ((index - 1 + rand(1, 3)) % 4)]

/proc/roll_aimed_zone(mob/attacker, zone, skill, distance, datum/gun_accuracy/profile)
	zone = check_zone(zone)
	GET_SKILL_LEVEL(attacker, skill, level)
	if(prob(aimed_zone_chance(zone, level, distance, profile)))
		return zone
	return scattered_hit_zone(zone)

/obj/projectile/proc/is_aimed_contact(atom/target)
	if(!firer || !original || !(isnull(aimed_zone) ? def_zone : aimed_zone))
		return FALSE
	return target == original || (isturf(original) && get_turf(target) == original)

/// Preserve the original aim across intervening objects and pass-through hits.
/obj/projectile/proc/resolve_impact_zone(atom/target, distance)
	if(forced_accuracy || !isliving(target) || target == firer)
		return
	if(isnull(aimed_zone))
		aimed_zone = def_zone
	if(!is_aimed_contact(target))
		def_zone = scattered_hit_zone()
		return
	var/obj/item/gun/gun = firer_source_atom
	var/datum/gun_accuracy/profile = istype(gun) ? gun.accuracy : null
	var/skill = profile?.accuracy_skill_mod == BOW_ACCURACY_MOD ? /datum/skill/combat/bows : /datum/skill/combat/accuracy
	def_zone = roll_aimed_zone(firer, aimed_zone, skill, distance, profile)

#undef FULL_ACCURACY_DISTANCE
#undef MIN_ACCURACY_DISTANCE
#undef MIN_ACCURACY_PERCENT
#undef FULL_ACCURACY_PERCENT
