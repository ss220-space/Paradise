/obj/item/shield
	name = "shield"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 30, BIO = 0, FIRE = 80, ACID = 70)
	obj_integrity = 380
	max_integrity = 380
	abstract_type = /obj/item/shield

/obj/item/shield/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.5, _parry_time_out_time = PARRY_SHIELD_TIMEOUT, _parryable_attack_types = ALL_ATTACK_TYPES, _block_callback = CALLBACK(src, PROC_REF(on_block)))

/obj/item/shield/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	var/attack_angle = get_angle(owner, hitby)
	var/facing_angle = dir2angle(owner.dir)
	var/incidence = GET_ANGLE_OF_INCIDENCE(facing_angle, attack_angle)
	if(incidence > 90 && incidence < 270)
		return HIT_RESULT_FAILED // blocking only in front of us
	return ..()

/obj/item/shield/proc/on_block(obj/attack_obj)
	var/damage_type = BRUTE
	var/attack_obj_armor_penetration = 0
	if(isprojectile(attack_obj))
		var/obj/projectile/projectile = attack_obj
		attack_obj_armor_penetration = max(attack_obj_armor_penetration, projectile.armour_penetration)
		if(projectile.shield_buster)
			take_damage(180, damage_type, sound_effect = FALSE) //2 shots for tele, 3 for riot
		damage_type = attack_obj.damtype

	else if(isitem(attack_obj))
		var/obj/item/hitby_obj = attack_obj
		attack_obj_armor_penetration = max(attack_obj_armor_penetration, hitby_obj.armour_penetration)
		damage_type = attack_obj.damtype
	take_damage(attack_obj_armor_penetration, damage_type, sound_effect = FALSE)

/obj/item/shield/obj_destruction(damage_flag)
	playsound(src, 'sound/weapons/smash.ogg', 50)
	..()

/obj/item/shield/riot
	name = "riot shield"
	desc = "A shield adept at blocking blunt objects from connecting with the torso of the shield wielder."
	icon_state = "riot"
	slot_flags = ITEM_SLOT_BACK
	force = 10
	throwforce = 5
	throw_range = 3
	obj_integrity = 400
	max_integrity = 400
	w_class = WEIGHT_CLASS_BULKY
	materials = list(MAT_GLASS=7500, MAT_METAL=1000)
	origin_tech = "materials=3;combat=4"
	attack_verb = list("долбанул", "ударил")
	/// Shield bash cooldown
	COOLDOWN_DECLARE(cooldown)

/obj/item/shield/riot/attackby(obj/item/I, mob/user, params)
	if(isbaton(I) && COOLDOWN_FINISHED(src, cooldown))
		COOLDOWN_START(src, cooldown, 2.5 SECONDS)
		user.visible_message(
			span_warning("[user] bashes [src] with [I]!"),
			span_notice("You bash [src] with [I]."),
			span_italics("You hear heavy bashing noises."),
		)
		playsound(user.loc, 'sound/effects/shieldbash.ogg', 50, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/item/shield/riot/roman
	name = "roman shield"
	desc = "Bears an inscription on the inside: <i>\"Romanes venio domus\"</i>."
	icon_state = "roman_shield"
	item_state = "roman_shield"
	materials = list(MAT_METAL=8500)
	obj_integrity = 380
	max_integrity = 380

/obj/item/shield/riot/roman/fake
	desc = "Bears an inscription on the inside: <i>\"Romanes venio domus\"</i>. It appears to be a bit flimsy."
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 0, fire = 0, acid = 0)

/obj/item/shield/riot/roman/fake/add_parry_component()
	return

/obj/item/shield/riot/buckler
	name = "wooden buckler"
	desc = "A medieval wooden buckler."
	icon_state = "buckler"
	item_state = "buckler"
	materials = list()
	origin_tech = "materials=1;combat=3;biotech=2"
	resistance_flags = FLAMMABLE
	obj_integrity = 380
	max_integrity = 380

/obj/item/shield/riot/buckler/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.7, _parry_time_out_time = PARRY_SHIELD_TIMEOUT, _parryable_attack_types = ALL_ATTACK_TYPES, _parry_cooldown = (7 / 3) SECONDS) // 2.3333 seconds of cooldown for 30% uptime

/obj/item/shield/riot/goliath
	name = "goliath shield"
	desc = "Щит, сплетённый из пластин шкуры голиафа."
	icon_state = "goliath_shield"
	item_state = "goliath_shield"
	materials = list()
	origin_tech = "materials=1;combat=3;biotech=2"
	obj_integrity = 380
	max_integrity = 380

/obj/item/shield/riot/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "щит из пластин голиафа",
		GENITIVE = "щита из пластин голиафа",
		DATIVE = "щиту из пластин голиафа",
		ACCUSATIVE = "щит из пластин голиафа",
		INSTRUMENTAL = "щитом из пластин голиафа",
		PREPOSITIONAL = "щите из пластин голиафа",
	)

/obj/item/shield/riot/goliath/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.55, _parry_time_out_time = PARRY_SHIELD_TIMEOUT, _parryable_attack_types = ALL_ATTACK_TYPES)

/obj/item/shield/energy
	name = "energy combat shield"
	desc = "A shield that reflects almost all energy projectiles, but is useless against physical attacks. It can be retracted, expanded, and stored anywhere."
	icon_state = "eshield0" // eshield1 for expanded
	force = 3
	throwforce = 3
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	origin_tech = "materials=4;magnets=5;syndicate=6"
	attack_verb = list("долбанул", "ударил")
	var/active = 0

/obj/item/shield/energy/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(isprojectile(hitby))
		var/obj/projectile/P = hitby
		if(P.shield_buster && active)
			toggle(owner, TRUE)
			to_chat(owner, span_warning("[hitby] overloaded your [src]!"))
	return HIT_RESULT_FAILED

/obj/item/shield/energy/IsReflect()
	return (active)

/obj/item/shield/energy/attack_self(mob/living/carbon/human/user)
	toggle(user, FALSE)

/obj/item/shield/energy/proc/toggle(mob/living/carbon/human/user, forced)
	if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50) && !forced)
		to_chat(user, span_warning("You beat yourself in the head with [src]."))
		user.take_organ_damage(5)
	active = !active
	if(active)
		force = 10
		throwforce = 8
		throw_speed = 2
		update_icon()
		w_class = WEIGHT_CLASS_BULKY
		playsound(user, 'sound/weapons/saberon.ogg', 35, TRUE)
		to_chat(user, span_notice("[src] is now active."))
	else
		force = 3
		throwforce = 3
		throw_speed = 3
		update_icon()
		w_class = WEIGHT_CLASS_TINY
		playsound(user, 'sound/weapons/saberoff.ogg', 35, TRUE)
		to_chat(user, span_notice("[src] can now be concealed."))
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.update_held_items()
	if(!forced)
		add_fingerprint(user)
	return

/obj/item/shield/energy/update_icon_state()
	icon_state = "eshield[active]"

/obj/item/shield/energy/syndie
	icon_state = "syndieshield0"
	desc = "Reverse-engineered shield that reflects almost all energy projectiles, but is useless against physical attacks. It can be retracted, expanded, and stored anywhere. Property of Gorlex marauders."

/obj/item/shield/energy/syndie/update_icon_state()
	icon_state = "syndieshield[active]"

/obj/item/shield/riot/tele
	name = "telescopic shield"
	gender = MALE
	desc = "Усовершенствованный противоударный щит из лёгких материалов, складывающийся для удобства хранения."
	icon_state = "teleriot0"
	origin_tech = "materials=3;combat=4;engineering=4"
	slot_flags = null
	force = 3
	throwforce = 3
	throw_speed = 3
	throw_range = 4
	w_class = WEIGHT_CLASS_NORMAL
	obj_integrity = 360
	max_integrity = 360

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/shield/riot/tele/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/shield/riot/tele/get_ru_names()
	if(initial(name) != /obj/item/shield/riot/tele::name)
		return ..()
	return alist(
		NOMINATIVE = "телескопический щит",
		GENITIVE = "телескопического щита",
		DATIVE = "телескопическому щиту",
		ACCUSATIVE = "телескопический щит",
		INSTRUMENTAL = "телескопическим щитом",
		PREPOSITIONAL = "телескопическом щите",
	)

/obj/item/shield/riot/tele/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		return ..()
	return HIT_RESULT_FAILED

/obj/item/shield/riot/tele/update_icon_state()
	icon_state = "teleriot[HAS_TRAIT(src, TRAIT_ITEM_ACTIVE)]"

/obj/item/shield/riot/tele/attack_self(mob/living/user)
	playsound(loc, 'sound/weapons/batonextend.ogg', 50, TRUE)

	if(!HAS_TRAIT(src, TRAIT_ITEM_ACTIVE))
		ADD_TRAIT(src, TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = 8
		throwforce = 5
		throw_speed = 2
		w_class = WEIGHT_CLASS_BULKY
		slot_flags = ITEM_SLOT_BACK
		to_chat(user, span_notice("You extend \the [src]."))
	else
		REMOVE_TRAIT(src,TRAIT_ITEM_ACTIVE, GENERIC_TRAIT)
		force = 3
		throwforce = 3
		throw_speed = 3
		w_class = WEIGHT_CLASS_NORMAL
		slot_flags = NONE
		to_chat(user, span_notice("[src] can now be concealed."))
	update_icon(UPDATE_ICON_STATE)
	update_equipped_item()
	add_fingerprint(user)

