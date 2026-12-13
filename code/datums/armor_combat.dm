/datum/armor_hit
	var/damage
	var/blocked = 0
	/// The covering armor stopped this hit. Damage now holds only the transmitted impact.
	var/stopped_by_armor = FALSE

/datum/armor_hit/proc/remaining_damage()
	return damage * (1 - blocked / 100)

/datum/armor_hit/proc/effect_block(original_damage)
	if(original_damage <= 0)
		return blocked
	return clamp(100 - 100 * remaining_damage() / original_damage, 0, 100)

/proc/penetrates_armor(armor_rating, armour_penetration)
	if(armor_rating <= 0)
		return TRUE
	var/delta = armour_penetration - armor_rating + ARMOR_PENETRATION_BIAS
	var/exponent = clamp(-ARMOR_PENETRATION_STEEPNESS * delta, -50, 50)
	return prob(100 / (1 + NUM_E ** exponent))

/mob/living/proc/resolve_attack_armor(damage, damage_type, def_zone, attack_flag, armour_penetration = 0, kinetic_force, mob/living/melee_attacker)
	var/datum/armor_hit/hit = new
	hit.damage = damage
	if((attack_flag != MELEE && attack_flag != BULLET) || (damage_type != BRUTE && damage_type != STAMINA))
		hit.blocked = run_armor_check(def_zone, attack_flag, armour_penetration = armour_penetration)
		return hit

	if(damage_type == BRUTE)
		if(damage <= 0)
			return hit
		var/rating = getarmor(def_zone, attack_flag)
		if(rating < 0)
			hit.damage *= 1 - rating / 100
			return hit
		if(penetrates_armor(rating, armour_penetration))
			if(rating > 0)
				to_chat(src, span_userdanger("Ваша броня пробита!"))
			return hit
		to_chat(src, span_warning("Ваша броня выдержала удар."))
		hit.stopped_by_armor = TRUE
		if(melee_attacker)
			kinetic_force = melee_attacker.get_melee_kinetic_force(damage)
		hit.damage = (isnull(kinetic_force) ? damage : kinetic_force) / KINETIC_DAMAGE_DIVISOR

	hit.blocked = clamp(getarmor(def_zone, ABSORPTION), 0, 100)
	return hit

/mob/living/proc/get_melee_kinetic_force(damage)
	return damage * melee_kinetic_multiplier

/mob/living/carbon/human/get_melee_kinetic_force(damage)
	return damage * 4 * (1 + get_strength_level_number())

/mob/living/proc/apply_melee_hit(damage, def_zone, mob/living/attacker, damage_type = BRUTE, armour_penetration = attacker?.armour_penetration || 0, sharp = FALSE)
	var/datum/armor_hit/hit = resolve_attack_armor(damage, damage_type, def_zone, MELEE, armour_penetration, melee_attacker = attacker)
	if(sharp && hit.stopped_by_armor && ishuman(src))
		var/mob/living/carbon/human/human = src
		if(human.uses_field_trauma())
			sharp = FALSE
	apply_damage(hit.damage, damage_type, def_zone, hit.blocked, sharp = sharp)
	return hit

/mob/living/proc/apply_stamina_hit(damage, def_zone)
	return apply_damage(damage, STAMINA, def_zone, clamp(getarmor(def_zone, ABSORPTION), 0, 100))
