/datum/action/cooldown/spell/flayer/weapon
	name = "Manifest Weapon"
	desc = "Create a weapon from nanite mass."
	var/weapon_type
	var/obj/item/weapon_ref

/datum/action/cooldown/spell/flayer/weapon/Destroy(force)
	QDEL_NULL(weapon_ref)
	if(owner && !QDELETED(owner))
		UnregisterSignal(owner, COMSIG_MOB_KEY_DROP_ITEM_DOWN)
		UnregisterSignal(owner, COMSIG_CARBON_LOSE_ORGAN)
	return ..()

/datum/action/cooldown/spell/flayer/weapon/proc/create_new_weapon()
	if(!QDELETED(weapon_ref))
		return
	weapon_ref = new weapon_type(null)
	weapon_ref.flags |= ABSTRACT
	ADD_TRAIT(weapon_ref, TRAIT_NODROP, INNATE_TRAIT)

/datum/action/cooldown/spell/flayer/weapon/cast(atom/cast_on)
	..()
	var/mob/living/user = owner
	if(!user)
		return FALSE


	if(weapon_ref && (user.l_hand == weapon_ref || user.r_hand == weapon_ref))
		retract(user)
		return TRUE

	if(QDELETED(weapon_ref))
		weapon_ref = null

	if(!weapon_ref)
		create_new_weapon()
	if(!weapon_ref)
		return FALSE

	if(HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || (!user.get_organ("r_hand") && !user.get_organ("l_hand")))
		flayer.send_swarm_message("Мы не можем достать [weapon_ref.declent_ru(ACCUSATIVE)] в этой руке...")
		return FALSE

	if(!user.put_in_hands(weapon_ref) || (user.l_hand != weapon_ref && user.r_hand != weapon_ref))
		weapon_ref.move_to_null_space()
		return FALSE

	RegisterSignal(user, COMSIG_MOB_KEY_DROP_ITEM_DOWN, PROC_REF(dropkey), override = TRUE)
	RegisterSignal(user, COMSIG_CARBON_LOSE_ORGAN, PROC_REF(on_organ_lost))
	return TRUE

/datum/action/cooldown/spell/flayer/weapon/proc/dropkey(mob/living/host)
	SIGNAL_HANDLER
	if(weapon_ref && (host.l_hand == weapon_ref || host.r_hand == weapon_ref))
		retract(host)
		return COMPONENT_CANCEL_DROP
	return NONE

/datum/action/cooldown/spell/flayer/weapon/proc/retract(mob/user)
	SIGNAL_HANDLER
	if(!user)
		return

	UnregisterSignal(user, COMSIG_MOB_KEY_DROP_ITEM_DOWN)
	UnregisterSignal(user, COMSIG_CARBON_LOSE_ORGAN)

	if(QDELETED(weapon_ref))
		weapon_ref = null
		user.update_held_items()
		return

	user.drop_item_ground(weapon_ref, force = TRUE, silent = TRUE)
	// Keep the weapon object alive in nullspace: its cell/ammo keeps recharging
	// and is not reset to full on the next manifestation.
	weapon_ref.move_to_null_space()
	user.update_held_items()

/datum/action/cooldown/spell/flayer/weapon/proc/on_organ_lost(datum/source, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(!weapon_ref || QDELETED(weapon_ref))
		return
	var/mob/living/carbon/mob = source
	if(!mob)
		return
	if(!(mob.l_hand == weapon_ref || mob.r_hand == weapon_ref))
		return
	var/obj/item/organ/external/ext_organ = organ
	if(!istype(ext_organ))
		return
	var/is_right_hand = (mob.r_hand == weapon_ref)
	if(is_right_hand)
		if(!(ext_organ.limb_zone == BODY_ZONE_R_ARM || ext_organ.limb_zone == BODY_ZONE_PRECISE_R_HAND))
			return
	else
		if(!(ext_organ.limb_zone == BODY_ZONE_L_ARM || ext_organ.limb_zone == BODY_ZONE_PRECISE_L_HAND))
			return
	retract(mob)

// Swarmprod - shape arm into sparking nanites (melee baton).
/datum/action/cooldown/spell/flayer/weapon/swarmprod
	name = "Свармпрод"
	desc = "Мы превращаем свою руку в вытянутую массу искрящихся нанитов."
	upgrade_info = "Ускоряет зарядку внутреннего источника питания. 2 уровень: удар лишает цель способности говорить. 3 уровень: позволяет парировать атаки, используя свармпрод как щит. 4 уровень: цель оглушается сразу после удара, без задержки."
	button_icon_state = "swarmprod"
	spell_max_level = 4
	base_cost = 50
	static_upgrade_increase = 50
	power_type = FLAYER_INNATE_POWER
	weapon_type = /obj/item/melee/baton/security/flayerprod

/datum/action/cooldown/spell/flayer/weapon/swarmprod/on_apply()
	..()
	var/obj/item/melee/baton/security/flayerprod/prod = weapon_ref
	if(!istype(prod) || QDELETED(prod))
		weapon_ref = null
		create_new_weapon()
		prod = weapon_ref
	if(!istype(prod) || QDELETED(prod))
		return
	if(prod.cell)
		prod.cell.chargerate = initial(prod.cell.chargerate) + 200 * spell_level
	prod.mute_on_hit = spell_level >= FLAYER_POWER_LEVEL_TWO
	if(spell_level >= FLAYER_POWER_LEVEL_THREE)
		prod.enable_parry()
	else
		prod.disable_parry()
	prod.knockdown_delay_time = spell_level >= FLAYER_POWER_LEVEL_FOUR ? 0 : initial(prod.knockdown_delay_time)

/datum/action/cooldown/spell/flayer/weapon/laser
	name = "Интегрированное лазерное оружие"
	desc = "Позволяет нам расплавить нашу руку, заменив ее стволом лазерного оружия."
	upgrade_info = "Внутренний элемент питания заряжается быстрее."
	button_icon = 'icons/obj/items_cyborg.dmi'
	button_icon_state = "laser"
	power_type = FLAYER_PURCHASABLE_POWER
	weapon_type = /obj/item/gun/energy/laser/mounted
	category = FLAYER_CATEGORY_DESTROYER
	base_cost = 75
	spell_max_level = 3

/datum/action/cooldown/spell/flayer/weapon/laser/on_apply()
	..()
	if(QDELETED(weapon_ref))
		create_new_weapon()
	if(!istype(weapon_ref, /obj/item/gun/energy/laser/mounted))
		return
	var/obj/item/gun/energy/laser/mounted/laser = weapon_ref
	laser.charge_delay = max(initial(laser.charge_delay) - spell_level, 0)

/datum/action/cooldown/spell/flayer/grapple
	name = "Встроенный механизм захвата"
	desc = "Позволяет нам отстреливать руку, прикрепленную тросом. Мы перетянем себя туда, куда она попадет."
	upgrade_info = "Сокращает время между выстрелами на 10 секунд."
	button_icon = 'icons/obj/clothing/modsuit/mod_modules.dmi'
	button_icon_state = "flayer_claw"
	category = FLAYER_CATEGORY_DESTROYER
	power_type = FLAYER_PURCHASABLE_POWER
	stage = 2
	spell_max_level = 3
	base_cost = 75
	static_upgrade_increase = 75
	cooldown_time = 25 SECONDS
	click_to_activate = TRUE

/datum/action/cooldown/spell/flayer/grapple/on_apply()
	..()
	cooldown_time = max(25 SECONDS - 10 SECONDS * (spell_level - 1), 5 SECONDS)

/obj/projectile/tether/flayer
	icon_state = "flayer_tether"
	range = 15

/obj/projectile/tether/flayer/make_chain()
	if(!firer)
		return
	chain = Beam(firer, icon_state = "flayer_tether", icon = 'icons/obj/clothing/modsuit/mod_modules.dmi', time = 10 SECONDS, maxdistance = 15)

/obj/projectile/tether/flayer/on_hit(atom/target, blocked = 0)
	. = ..()
	playsound(target, 'sound/items/ratchet2.ogg', 75, TRUE)
	if(isliving(target) && blocked < 100)
		var/mob/living/creature = target
		creature.SetKnockdown(1 SECONDS)
		return

/datum/action/cooldown/spell/flayer/grapple/cast(atom/cast_on)
	. = ..()
	var/obj/projectile/tether/flayer/tether = new /obj/projectile/tether/flayer(get_turf(owner))
	tether.original = cast_on
	tether.firer = owner
	tether.preparePixelProjectile(cast_on, owner)
	tether.fire()
	INVOKE_ASYNC(tether, TYPE_PROC_REF(/obj/projectile/tether, make_chain))
	playsound(owner, 'sound/weapons/batonextend.ogg', 25, TRUE)
	unset_click_ability(owner)
	return TRUE

/datum/action/cooldown/spell/flayer/weapon/access_tuner
	name = "Встроенный настройщик доступа"
	desc = "Позволяет нам дистанционно взломать любую дверь"
	button_icon = 'icons/obj/device.dmi'
	button_icon_state = "hacktool"
	spell_max_level = 1
	category = FLAYER_CATEGORY_INTRUDER
	weapon_type = /obj/item/door_remote/omni/access_tuner/flayer

/datum/action/cooldown/spell/flayer/weapon/shotgun
	name = "Интегрированная шрапнельная пушка"
	desc = "Позволяет нам расплавить нашу руку, заменив ее самодельной пушкой, которая выпускает по 3 осколка шрапнели за раз."
	upgrade_info = "Сокращает время, необходимое для перезарядки. Последний уровень увеличивает магазин на 1."
	button_icon = 'icons/obj/weapons/projectile.dmi'
	button_icon_state = "shell_cannon"
	base_cost = 50
	static_upgrade_increase = 50
	spell_max_level = 3
	category = FLAYER_CATEGORY_DESTROYER
	power_type = FLAYER_PURCHASABLE_POWER
	weapon_type = /obj/item/gun/projectile/revolver/doublebarrel/flayer

/datum/action/cooldown/spell/flayer/weapon/shotgun/on_apply()
	..()
	if(QDELETED(weapon_ref))
		create_new_weapon()
	if(!istype(weapon_ref, /obj/item/gun/projectile/revolver/doublebarrel/flayer))
		return

	var/obj/item/gun/projectile/revolver/doublebarrel/flayer/cannon = weapon_ref
	cannon.reload_time = max(initial(cannon.reload_time) - 10 SECONDS * (spell_level - 1), 5 SECONDS)

	if(spell_level >= 3)
		var/obj/item/ammo_box/magazine/internal/shot/flayer/internal_magazine = cannon.magazine
		if(internal_magazine)
			internal_magazine.max_ammo = initial(internal_magazine.max_ammo) + 1

/obj/item/gun/projectile/revolver/doublebarrel/flayer
	name = "integrated shrapnel cannon"
	desc = "Позволяет метать осколки на высоких скоростях. Невозможно зарядить вручную."
	icon_state = "shell_cannon"
	righthand_file = 'icons/mob/inhands/implants_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/implants_lefthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/shot/flayer
	flags = ABSTRACT
	var/reload_time = 30 SECONDS
	COOLDOWN_DECLARE(recharge_time)

/obj/item/gun/projectile/revolver/doublebarrel/flayer/get_ru_names()
	return alist(
		NOMINATIVE = "интегрированная шрапнельная пушка",
		GENITIVE = "интегрированной шрапнельной пушки",
		DATIVE = "интегрированной шрапнельной пушке",
		ACCUSATIVE = "интегрированную шрапнельную пушку",
		INSTRUMENTAL = "интегрированной шрапнельной пушкой",
		PREPOSITIONAL = "интегрированной шрапнельной пушке",
	)

/obj/item/gun/projectile/revolver/doublebarrel/flayer/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/gun/projectile/revolver/doublebarrel/flayer/Destroy()
	. = ..()
	STOP_PROCESSING(SSobj, src)

/obj/item/gun/projectile/revolver/doublebarrel/flayer/process()
	if(QDELETED(chambered))
		var/obj/item/ammo_casing/casing = magazine.get_round()
		chambered = casing

	if(!COOLDOWN_FINISHED(src, recharge_time))
		return
	if(magazine.ammo_count() >= magazine.max_ammo)
		return
	magazine.stored_ammo += new magazine.ammo_type
	COOLDOWN_START(src, recharge_time, reload_time)

	// We do this twice if somehow someone managed to unload their chambered bullet, and it needs reinserting
	if(QDELETED(chambered))
		var/obj/item/ammo_casing/casing = magazine.get_round()
		chambered = casing

// The cannon forges its ammunition by itself - the player cannot load or unload it by hand.
/obj/item/gun/projectile/revolver/doublebarrel/flayer/attackby(obj/item/item, mob/user, params)
	if(isammocasing(item) || isammobox(item))
		user?.balloon_alert(user, "нельзя заряжать вручную!")
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/gun/projectile/revolver/doublebarrel/flayer/unload_act(mob/user)
	user?.balloon_alert(user, "нельзя разряжать вручную!")
	return

// Spent casings are absorbed by the nanite mass instead of being ejected.
/obj/item/gun/projectile/revolver/doublebarrel/flayer/handle_chamber(eject_casing = TRUE, empty_chamber = TRUE)
	var/obj/item/ammo_casing/spent_casing = chambered
	chambered = null
	if(!QDELETED(spent_casing))
		// The round may still be referenced by the internal magazine; drop it so it cannot be chambered again.
		if(magazine)
			magazine.stored_ammo -= spent_casing
		qdel(spent_casing)
	if(empty_chamber)
		chamber_round()
