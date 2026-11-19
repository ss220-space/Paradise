// Swarmprod - shape arm into sparking nanites (melee baton).
/datum/action/cooldown/spell/flayer/weapon/swarmprod
	name = "Свармпрод"
	desc = "Мы превращаем свою руку в вытянутую массу искрящихся нанитов."
	button_icon_state = "swarmprod"
	max_level = 3
	base_cost = 50
	current_cost = 50
	upgrade_info = "Ускоряет зарядку внутреннего источника питания."
	power_type = FLAYER_INNATE_POWER
	weapon_type = /obj/item/melee/baton/security/flayerprod
	cooldown_time = 1 SECONDS

/datum/action/cooldown/spell/flayer/weapon/swarmprod/on_apply()
	var/obj/item/melee/baton/security/flayerprod/prod = weapon_ref
	if(!prod)
		create_new_weapon()
		if(!weapon_ref)
			return
		prod = weapon_ref
	var/obj/item/stock_parts/cell/flayerprod/cell = prod.cell
	cell.chargerate = initial(cell.chargerate) + 200 * level

/datum/action/cooldown/spell/flayer/weapon/swarmprod/cast(atom/cast_on)
	var/mob/living/user = cast_on
	if(!user || !istype(user, /mob/living))
		return FALSE
	return ..(cast_on)
