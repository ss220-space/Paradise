// Swarmprod - shape arm into sparking nanites (melee baton).
/datum/action/cooldown/spell/flayer/weapon/swarmprod
	name = "Свармпрод"
	desc = "Мы превращаем свою руку в вытянутую массу искрящихся нанитов."
	upgrade_info = "Ускоряет зарядку внутреннего источника питания."
	button_icon_state = "swarmprod"
	spell_max_level = 3
	base_cost = 50
	current_cost = 50
	power_type = FLAYER_INNATE_POWER
	weapon_type = /obj/item/melee/baton/security/flayerprod
	cooldown_time = 1 SECONDS

/datum/action/cooldown/spell/flayer/weapon/swarmprod/on_apply()
	..()
	var/obj/item/melee/baton/security/flayerprod/prod = weapon_ref
	if(!prod)
		create_new_weapon()
		if(!weapon_ref)
			return
		prod = weapon_ref
	var/obj/item/stock_parts/cell/flayerprod/cell = prod.cell
	cell.chargerate = cell.chargerate + 200 * spell_level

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

/datum/action/cooldown/spell/flayer/weapon/on_apply()
	..()
	if(!weapon_ref)
		create_new_weapon()

	var/obj/item/gun/energy/laser/mounted/laser = weapon_ref
	laser.charge_delay = initial(laser.charge_delay) - 1 * spell_level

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
	current_cost = 75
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
	current_cost = 50
	spell_max_level = 3
	weapon_type = /obj/item/gun/projectile/revolver/doublebarrel/flayer

/obj/item/gun/projectile/revolver/doublebarrel/flayer
	name = "integrated shrapnel cannon"
	desc = "Позволяет метать осколки на высоких скоростях. Невозможно зарядить обычными ружейными патронами."
	icon_state = "shell_cannon"
	righthand_file = 'icons/mob/inhands/implants_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/implants_lefthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/shot/flayer
	w_class = WEIGHT_CLASS_BULKY
	flags = ABSTRACT
