// Swarmprod - shape arm into sparking nanites (melee baton).
/datum/action/cooldown/spell/flayer/weapon/swarmprod
	name = "Свармпрод"
	desc = "Мы превращаем свою руку в вытянутую массу искрящихся нанитов."
	upgrade_info = "Ускоряет зарядку внутреннего источника питания."
	button_icon_state = "swarmprod"
	spell_max_level = 3
	base_cost = 50
	static_upgrade_increase = 50
	power_type = FLAYER_INNATE_POWER
	weapon_type = /obj/item/melee/baton/security/flayerprod

/datum/action/cooldown/spell/flayer/weapon/swarmprod/on_apply()
	..()
	var/obj/item/melee/baton/security/flayerprod/prod = weapon_ref
	if(!prod)
		create_new_weapon()
		if(!weapon_ref)
			return
		prod = weapon_ref
	var/obj/item/stock_parts/cell/flayerprod/cell = prod.cell
	cell.chargerate = initial(cell.chargerate) + 200 * spell_level

/datum/action/cooldown/spell/flayer/weapon/laser
	name = "Интегрированное лазерное оружие"
	desc = "Позволяет нам расплавить нашу руку, заменив ее стволом лазерного оружия."
	upgrade_info = "При улучшении внутренний элемент питания заряжается быстрее."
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
	upgrade_info = "Сократить время между выстрелами на 10 секунд."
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
	cooldown_time = 25 SECONDS - 10 SECONDS * spell_level

/obj/projectile/tether/flayer
	icon = 'icons/obj/clothing/modsuit/mod_modules.dmi'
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
	upgrade_info = "При улучшении сокращает время, необходимое нам для переработки металлолома в патроны, а последний уровень увеличивает магазин на 1."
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
	desc = "Позволяет метать осколки на высоких скоростях. Невозможно зарядить обычными ружейными патронами."
	icon_state = "shell_cannon"
	righthand_file = 'icons/mob/inhands/implants_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/implants_lefthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/shot/flayer
	w_class = WEIGHT_CLASS_BULKY
	flags = ABSTRACT
	var/reload_time = 30 SECONDS
	COOLDOWN_DECLARE(recharge_time)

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
