/datum/martial_art/torque
	name = "Усилитель крутящего момента"
	weight = 500 // You shouldn't be able to override this, it's a passive you actively buy
	/// What level is the passive at
	var/level = 1

/datum/martial_art/torque/harm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	MARTIAL_ARTS_ACT_CHECK
	var/attack_sound = 'sound/weapons/sonic_jackhammer.ogg'
	var/list/attack_verb = list("ударил", "огрел")
	switch(level)
		if(FLAYER_POWER_LEVEL_TWO)
			attack_sound = 'sound/effects/meteorimpact.ogg'
			attack_verb = list("вломил", "врезал")
		if(FLAYER_POWER_LEVEL_THREE)
			attack_sound = 'sound/misc/demon_attack1.ogg'
			attack_verb = list("разрушает", "сносит")

	var/datum/species/attacking = A.dna?.species
	var/damage = 5 // In case the attacker doesn't have a species somehow
	if(attacking)
		damage = rand((attacking.punchdamagelow + A.physiology.punch_damage_low) * A.physiology.punch_damage_low_mod, (attacking.punchdamagehigh + A.physiology.punch_damage_high) * A.physiology.punch_damage_high_mod)
		damage += 5 * level

	var/picked_hit_type = pick(attack_verb)
	A.do_attack_animation(D, ATTACK_EFFECT_PUNCH)

	var/obj/item/organ/external/affecting = D.get_organ(ran_zone(A.zone_selected))
	var/armor_block = D.run_armor_check(affecting, MELEE)
	D.apply_damage(damage, BRUTE, affecting, armor_block)

	// Mimic the species unarmed knockdown: it triggers when damage reaches the stun threshold.
	if(attacking && D.stat != DEAD && damage >= (attacking.punchstunthreshold + A.physiology.punch_stun_threshold))
		D.apply_effect(4 SECONDS, KNOCKDOWN, armor_block)

	if(attack_sound)
		playsound(get_turf(D), attack_sound, 50, TRUE, -1)
	D.visible_message(span_danger("[A] [picked_hit_type] [D]!"), \
					span_userdanger("[A] [picked_hit_type] вас!"))
	add_attack_logs(A, D, "Melee attacked with [src]")
	return TRUE
