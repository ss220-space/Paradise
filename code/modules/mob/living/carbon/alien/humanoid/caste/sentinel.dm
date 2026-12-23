#define PRAETORIAN_SHIELD_BLOCK_CHANCE 30

/mob/living/carbon/alien/humanoid/sentinel
	name = "alien sentinel"
	desc = "Мощный ксеноморф с бронированным панцирем."
	maxHealth = 300
	health = 300
	time_to_open_doors = 0.2 SECONDS
	icon = 'icons/mob/xeno/warrior.dmi'
	icon_state = "sentinel"
	caste_icon_prefix = "sentinel"
	footstep_type = FOOTSTEP_MOB_ALIEN_MEDIUM
	ventcrawler_trait = null
	caste_movement_delay = 0.75
	role_text = "Вы — Страж. Ваша основная задача — защита гнезда от непрошенных гостей."
	can_evolve = TRUE
	base_pixel_x = -16
	pixel_x = -16
	death_sound = 'sound/creatures/alien/predalien_roar.ogg'

/mob/living/carbon/alien/humanoid/sentinel/get_ru_names()
	return alist(
		NOMINATIVE = "ксеноморф-страж",
		GENITIVE = "ксеноморфа-стража",
		DATIVE = "ксеноморфу-стражу",
		ACCUSATIVE = "ксеноморфа-стража",
		INSTRUMENTAL = "ксеноморфом-стражем",
		PREPOSITIONAL = "ксеноморфе-страже",
	)

/mob/living/carbon/alien/humanoid/sentinel/Initialize(mapload)
	if(name == "alien sentinel")
		name = text("alien sentinel ([rand(1, 1000)])")
	real_name = name
	. = ..()
	AddSpell(new /datum/action/cooldown/spell/evolve/praetorian)

/mob/living/carbon/alien/humanoid/sentinel/get_caste_organs()
	. = ..()
	. += list(
		/obj/item/organ/internal/xenos/plasmavessel/sentinel,
		/obj/item/organ/internal/xenos/neurotoxin/sentinel
	)


/mob/living/carbon/alien/humanoid/praetorian
	name = "alien praetorian"
	icon = 'icons/mob/xeno/warrior.dmi'
	icon_state = "praetorian"
	caste_icon_prefix = "praetorian"
	footstep_type = FOOTSTEP_MOB_ALIEN_MEDIUM
	base_pixel_x = -16
	pixel_x = -16
	maxHealth = 500
	health = 500
	status_flags = CANPARALYSE
	large = TRUE
	caste_movement_delay = 1
	ventcrawler_trait = null
	attack_damage = 30
	disarm_stamina_damage = 34
	armour_penetration = 30
	obj_damage = 80
	time_to_open_doors = 0.2 SECONDS
	environment_smash = ENVIRONMENT_SMASH_WALLS
	role_text = "Вы — Преторианец. Вы являетесь более сильной и неповоротливой версией Часового. Ваша основная задача — защита гнезда от непрошенных гостей."
	death_sound = 'sound/creatures/alien/xeno_pretor_died.ogg'
	var/shield_active = FALSE
	var/shield_timer_id
	var/datum/action/cooldown/spell/praetorian_shield/praetorian_shield

/mob/living/carbon/alien/humanoid/praetorian/get_ru_names()
	return alist(
		NOMINATIVE = "ксеноморф-преторианец",
		GENITIVE = "ксеноморфа-преторианца",
		DATIVE = "ксеноморфу-преторианцу",
		ACCUSATIVE = "ксеноморфа-преторианца",
		INSTRUMENTAL = "ксеноморфом-преторианцем",
		PREPOSITIONAL = "ксеноморфе-преторианце",
	)

/mob/living/carbon/alien/humanoid/praetorian/Initialize(mapload)
	. = ..()
	if(name == "alien praetorian")
		name = text("alien praetorian ([rand(1, 1000)])")
	real_name = name
	AddSpell(new /datum/action/cooldown/spell/praetorian_shield)
	praetorian_count++

/mob/living/carbon/alien/humanoid/praetorian/Destroy()
	if(shield_timer_id)
		deltimer(shield_timer_id)
		shield_timer_id = null
	return ..()

/mob/living/carbon/alien/humanoid/praetorian/death(gibbed)
	// Only execute the below if we successfully died
	. = ..(gibbed)
	if(.)
		praetorian_count--
		deactivate_shield()

/mob/living/carbon/alien/humanoid/praetorian/is_strong()
	return TRUE

/mob/living/carbon/alien/humanoid/praetorian/get_caste_organs()
	. = ..()
	. += list(
		/obj/item/organ/internal/xenos/plasmavessel/praetorian,
		/obj/item/organ/internal/xenos/neurotoxin
	)

/mob/living/carbon/alien/humanoid/praetorian/UnarmedAttack(atom/target, proximity_flag, list/modifiers)
	if(shield_active)
		return
	. = ..(target, proximity_flag, modifiers)

/mob/living/carbon/alien/humanoid/praetorian/RangedAttack(atom/A, params)
	if(shield_active)
		return
	. = ..(A, params)

/mob/living/carbon/alien/humanoid/praetorian/attackby(obj/item/I, mob/living/user, list/modifiers)
	if(shield_active && user == src)
		return
	. = ..(I, user, modifiers)

/mob/living/carbon/alien/humanoid/praetorian/proc/activate_shield(duration)
	shield_active = TRUE
	SetSlowed(duration, 2)
	update_icons()
	shield_timer_id = addtimer(CALLBACK(src, PROC_REF(deactivate_shield)), duration, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_STOPPABLE)

/mob/living/carbon/alien/humanoid/praetorian/proc/deactivate_shield()
	if(shield_timer_id)
		deltimer(shield_timer_id)
		shield_timer_id = null
	if(!shield_active)
		return
	shield_active = FALSE
	update_icons()
	for(var/datum/action/cooldown/spell/praetorian_shield/action in actions)
		action.status_text = null
		action.UpdateButtonIcon()

/mob/living/carbon/alien/humanoid/praetorian/update_icons()
	. = ..()
	if(stat == DEAD)
		return
	if(shield_active)
		icon_state = "praetorian_shield"

/mob/living/carbon/alien/humanoid/praetorian/bullet_act(obj/projectile/proj, def_zone)
	var/impact_dir = NONE
	if(shield_active)
		var/atom/source = proj.firer || proj.starting
		if(source)
			impact_dir = get_dir(src, source)
		if(get_shield_direction_bonus(impact_dir))
			if(prob(PRAETORIAN_SHIELD_BLOCK_CHANCE))
				if(prob(50))
					visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] отражает [proj.declent_ru(ACCUSATIVE)]!"), \
						span_userdanger("Вы отражаете [proj.declent_ru(ACCUSATIVE)]!"))
					proj.reflect_back(src)
					return -1
				else
					visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] поглощает [proj.declent_ru(ACCUSATIVE)]!"), \
						span_userdanger("Вы поглощаете [proj.declent_ru(ACCUSATIVE)]!"))
					return proj.on_hit(src, 100, def_zone)

	var/base_armor = run_armor_check(def_zone, proj.flag, armour_penetration = proj.armour_penetration)
	var/bonus = shield_active ? get_shield_direction_bonus(impact_dir) : 0
	var/armor = min(100, base_armor + bonus)
	if(!proj.nodamage && !QDELETED(src))
		apply_damage(proj.damage, proj.damage_type, def_zone, armor)
		if(proj.dismemberment)
			check_projectile_dismemberment(proj, def_zone)
	return proj.on_hit(src, armor, def_zone)

/// Returns the armor bonus for an impact coming from [impact_dir]: 25 for the front arc, 10 for the sides, 0 for the back.
/mob/living/carbon/alien/humanoid/praetorian/proc/get_shield_direction_bonus(impact_dir)
	if(impact_dir == src.dir || impact_dir == turn(src.dir, 45) || impact_dir == turn(src.dir, -45))
		return 25
	if(impact_dir == turn(src.dir, 90) || impact_dir == turn(src.dir, -90))
		return 10
	return 0

/mob/living/carbon/alien/humanoid/praetorian/ex_act(severity, target)
	var/shielded = shield_active ? 1 : 0
	var/b_loss = 0
	var/f_loss = 0
	switch(severity)
		if(EXPLODE_DEVASTATE)
			gib()
			return
		if(EXPLODE_HEAVY)
			if(!shielded)
				b_loss += 60
			f_loss += 60
			AdjustDeaf(120 SECONDS)
		if(EXPLODE_LIGHT)
			b_loss += 30
			if(prob(50) && !shielded)
				Paralyse(2 SECONDS)
			AdjustDeaf(60 SECONDS)
	take_overall_damage(b_loss, f_loss)

/mob/living/carbon/alien/humanoid/praetorian/getarmor(def_zone, attack_flag)
	. = ..()
	if(shield_active && attack_flag == BOMB)
		. += 25

/mob/living/carbon/alien/humanoid/praetorian/Paralyse(amount, ignore_canparalyse = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canparalyse)

/mob/living/carbon/alien/humanoid/praetorian/SetParalysis(amount, ignore_canparalyse = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canparalyse)

/mob/living/carbon/alien/humanoid/praetorian/Weaken(amount, ignore_canweaken = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canweaken)

/mob/living/carbon/alien/humanoid/praetorian/SetWeakened(amount, ignore_canweaken = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canweaken)

/mob/living/carbon/alien/humanoid/praetorian/Stun(amount, ignore_canstun = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canstun)

/mob/living/carbon/alien/humanoid/praetorian/SetStunned(amount, ignore_canstun = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canstun)

/mob/living/carbon/alien/humanoid/praetorian/Knockdown(amount, ignore_canknockdown = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canknockdown)

/mob/living/carbon/alien/humanoid/praetorian/SetKnockdown(amount, ignore_canknockdown = FALSE)
	if(shield_active)
		return
	return ..(amount, ignore_canknockdown)

#undef PRAETORIAN_SHIELD_BLOCK_CHANCE
