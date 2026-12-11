// MARK: Gauss rifle
/**
 * # Gauss rifle
 *
 * Electromagnetic rifle that fires metal balls with a magnetic accelerator.
 * Every shot consumes a ball from the detachable magazine and a portion of the
 * internal cell's charge. The cell can only be recharged in a recharger.
 */
/obj/item/gun/gauss
	name = "gauss rifle"
	desc = "Электромагнитная винтовка, разгоняющая металлические шарики магнитным полем. \
			Для выстрела требуются заряженный аккумулятор и установленный магазин."
	gender = FEMALE
	icon = 'icons/obj/weapons/gauss.dmi'
	icon_state = "gauss"
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	weapon_weight = WEAPON_MEDIUM
	origin_tech = "combat=5;materials=4;engineering=4"
	fire_sound = 'sound/weapons/gunshots/accelerator_cannon.ogg'
	fire_sound_text = "электромагнитный выстрел"
	magin_sound = 'sound/weapons/gun_interactions/batrifle_magin.ogg'
	magout_sound = 'sound/weapons/gun_interactions/batrifle_magout.ogg'
	fire_delay = 0.8 SECONDS
	burst_delay = 0.12 SECONDS
	extra_delay = 0.2 SECONDS
	burst_amount = 5
	gun_firemode_list = list(GUN_FIREMODE_SEMIAUTO, GUN_FIREMODE_BURSTFIRE)
	gun_flags = GUN_AMMO_COUNTER
	accuracy = GUN_ACCURACY_RIFLE
	recoil = GUN_RECOIL_MEDIUM
	/// Internal power cell that powers the magnetic accelerator.
	var/obj/item/stock_parts/cell/cell
	/// Type of the internal power cell.
	var/cell_type = /obj/item/stock_parts/cell/laser
	/// Whether the gun can be recharged in a recharger.
	var/can_charge = TRUE
	/// Type of magazine compatible with this gun.
	var/mag_type = /obj/item/ammo_box/magazine/gauss
	/// Currently inserted magazine.
	var/obj/item/ammo_box/magazine/magazine
	/// Magazine reload duration.
	var/reload_duration = 1.2 SECONDS
	/// How many full-power trigger pulls a fully charged cell should provide.
	var/charge_shots = 15
	/// Number of gauss_charge_N overlay states available in the icon.
	var/charge_overlay_steps = 3
	/// Prepared single-shot projectile casing. It is never chambered or ejected.
	var/obj/item/ammo_casing/gauss/single_shot
	/// Prepared burst projectile casing. It is never chambered or ejected.
	var/obj/item/ammo_casing/gauss/burst_shot

/obj/item/gun/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "гаусс-винтовка",
		GENITIVE = "гаусс-винтовки",
		DATIVE = "гаусс-винтовке",
		ACCUSATIVE = "гаусс-винтовку",
		INSTRUMENTAL = "гаусс-винтовкой",
		PREPOSITIONAL = "гаусс-винтовке",
	)

/obj/item/gun/gauss/Initialize(mapload)
	. = ..()
	if(cell_type)
		cell = new cell_type(src)
	else
		cell = new(src)
	cell.give(cell.maxcharge)
	single_shot = new /obj/item/ammo_casing/gauss(src)
	burst_shot = new /obj/item/ammo_casing/gauss/burst(src)
	if(!magazine && mag_type)
		magazine = new mag_type(src)
	newshot()
	update_appearance(UPDATE_ICON_STATE|UPDATE_OVERLAYS)

/obj/item/gun/gauss/Destroy()
	chambered = null
	QDEL_NULL(single_shot)
	QDEL_NULL(burst_shot)
	QDEL_NULL(cell)
	QDEL_NULL(magazine)
	return ..()

/obj/item/gun/gauss/examine(mob/user)
	. = ..()
	if(magazine)
		var/rounds = magazine.ammo_count()
		. += span_notice("В магазине: <b>[rounds]/[magazine.max_ammo]</b> шарик[DECL_0_A_OV(rounds)].")
	else
		. += span_notice("Магазин не установлен.")
	if(cell)
		. += span_notice("Заряд аккумулятора: <b>[round(cell.percent())]%</b>.")

/obj/item/gun/gauss/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(held_item == src && magazine)
		context[SCREENTIP_CONTEXT_LMB] = "Извлечь магазин"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, mag_type))
		context[SCREENTIP_CONTEXT_LMB] = magazine ? "Заменить магазин" : "Вставить магазин"
		return CONTEXTUAL_SCREENTIP_SET

/obj/item/gun/gauss/get_cell()
	return cell

/**
 * How much charge one trigger pull costs.
 *
 * Both fire modes cost the same: a single shot uses the whole amount, while a
 * burst divides it between its projectiles.
 */
/obj/item/gun/gauss/proc/get_trigger_energy_cost()
	if(!cell)
		return 0
	return max(1, round(cell.maxcharge / charge_shots))

/// How much charge a single projectile of the current fire mode costs.
/obj/item/gun/gauss/proc/get_projectile_energy_cost()
	var/cost = get_trigger_energy_cost()
	if(gun_firemode != GUN_FIREMODE_BURSTFIRE)
		return cost
	return max(1, round(cost / burst_amount))

/// How many balls one trigger pull consumes in the current fire mode.
/obj/item/gun/gauss/proc/get_rounds_per_trigger()
	if(gun_firemode == GUN_FIREMODE_BURSTFIRE)
		return burst_amount
	return 1

/obj/item/gun/gauss/can_shoot(mob/user)
	if(!cell || cell.charge < get_trigger_energy_cost())
		return FALSE
	if(!magazine || magazine.ammo_count() < get_rounds_per_trigger())
		return FALSE
	return ..()

/obj/item/gun/gauss/newshot()
	if(chambered || !cell || !magazine)
		return
	if(cell.charge < get_projectile_energy_cost() || !magazine.ammo_count())
		return

	var/obj/item/ammo_casing/gauss/prepared_shot = (gun_firemode == GUN_FIREMODE_BURSTFIRE) ? burst_shot : single_shot
	if(!prepared_shot)
		return
	if(!prepared_shot.BB)
		prepared_shot.newshot()
	chambered = prepared_shot

/obj/item/gun/gauss/process_fire(zone_override)
	if(!chambered)
		newshot()
	if(!chambered || !magazine || !magazine.ammo_count() || !cell || cell.charge < get_projectile_energy_cost())
		chambered = null
		if(gun_user)
			shoot_with_empty_chamber(gun_user)
		return NONE
	return ..()

/obj/item/gun/gauss/handle_chamber(empty_chamber = TRUE, from_firing = TRUE, chamber_next_round = TRUE)
	if(chambered && !chambered.BB)
		consume_shot_resources()
	chambered = null
	newshot()
	gun_user?.hud_used?.update_ammo_hud(src, get_display_ammo_count())

/// Spends one ball and the energy of one projectile after a successful shot.
/obj/item/gun/gauss/proc/consume_shot_resources()
	if(magazine)
		var/obj/item/ammo_casing/spent_round = magazine.get_round()
		if(spent_round)
			qdel(spent_round)
	if(cell)
		cell.use(get_projectile_energy_cost())

/obj/item/gun/gauss/toggle_firemode(new_firemode)
	var/old_firemode = gun_firemode
	. = ..()
	if(gun_firemode == old_firemode)
		return
	chambered = null
	newshot()
	update_icon()

/obj/item/gun/gauss/update_icon_state()
	icon_state = initial(icon_state)

/obj/item/gun/gauss/update_overlays()
	. = ..()
	if(magazine)
		. += image(icon = icon, icon_state = "gauss_mag")
		. += image(icon = icon, icon_state = get_magazine_overlay_state())
	. += image(icon = icon, icon_state = get_charge_overlay_state())

/// Returns the magazine status indicator overlay for the current fire mode.
/obj/item/gun/gauss/proc/get_magazine_overlay_state()
	if(magazine.ammo_count() < get_rounds_per_trigger())
		return "gauss_mag_0"
	return "gauss_mag_1"

/// Returns the charge indicator overlay matching the current cell level.
/obj/item/gun/gauss/proc/get_charge_overlay_state()
	if(!cell || cell.charge < get_trigger_energy_cost())
		return "gauss_charge_0"

	var/steps = max(1, charge_overlay_steps)
	var/level = clamp(ceil((cell.charge / cell.maxcharge) * steps), 1, steps)
	return "gauss_charge_[level]"

/obj/item/gun/gauss/get_display_ammo_count()
	if(!magazine)
		return 0
	return magazine.ammo_count()

/obj/item/gun/gauss/attack_self(mob/living/user)
	add_fingerprint(user)
	if(!magazine)
		balloon_alert(user, "магазин не установлен")
		return

	var/obj/item/ammo_box/magazine/old_magazine = magazine
	magazine = null
	old_magazine.forceMove(drop_location())
	user.put_in_hands(old_magazine, silent = TRUE)
	old_magazine.update_appearance()
	playsound(loc, magout_sound, 50, TRUE)
	update_icon()
	gun_user?.hud_used?.update_ammo_hud(src, get_display_ammo_count())
	balloon_alert(user, "магазин извлечён")

/obj/item/gun/gauss/attackby(obj/item/item, mob/living/user, list/modifiers)
	if(!istype(item, /obj/item/ammo_box/magazine))
		return ..()

	add_fingerprint(user)
	var/obj/item/ammo_box/magazine/new_magazine = item
	if(!istype(new_magazine, mag_type))
		balloon_alert(user, "не совместимо!")
		return ATTACK_CHAIN_PROCEED
	if(!user.can_unEquip(new_magazine))
		return ..()

	reload(new_magazine, user)
	return ATTACK_CHAIN_BLOCKED_ALL

/// Replaces the current magazine with the given one, or inserts it if the gun is empty.
/obj/item/gun/gauss/proc/reload(obj/item/ammo_box/magazine/new_magazine, mob/user)
	playsound(loc, magin_sound, 50, TRUE)
	CALCULATE_SKILL_MOD(user, MAGAZINE_RELOAD_MOD, skill_modifier)
	if(!do_after(user, reload_duration * skill_modifier, src, DA_IGNORE_USER_LOC_CHANGE, max_interact_count = 1))
		return FALSE

	if(!user.drop_transfer_item_to_loc(new_magazine, src, silent = TRUE))
		return FALSE

	if(magazine)
		var/obj/item/ammo_box/magazine/old_magazine = magazine
		magazine = null
		old_magazine.forceMove(drop_location())
		old_magazine.update_appearance(UPDATE_ICON|UPDATE_DESC)
		user.put_in_hands(old_magazine, silent = TRUE)

	magazine = new_magazine
	if(magazine.loc != src)
		magazine.forceMove(src)
	magazine.update_icon()
	update_icon()
	gun_user?.hud_used?.update_ammo_hud(src, get_display_ammo_count())
	balloon_alert(user, "заряжено")
	return TRUE


// MARK: Gauss ammunition
/obj/item/ammo_casing/gauss
	name = "metall ball"
	desc = "Металлический шарик, который электромагниты гаусс-винтовки разгоняют до опасной скорости."
	icon_state = "gaussball"
	caliber = CALIBER_GAUSS
	ammo_marking = "11-мм шарики"
	projectile_type = /obj/projectile/bullet/gauss
	no_update_names = TRUE
	no_update_desc = TRUE
	muzzle_flash_color = LIGHT_COLOR_BLUE
	muzzle_flash_range = MUZZLE_FLASH_RANGE_NORMAL
	muzzle_flash_strength = MUZZLE_FLASH_STRENGTH_NORMAL

/obj/item/ammo_casing/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "стальной шарик",
		GENITIVE = "стального шарика",
		DATIVE = "стальному шарику",
		ACCUSATIVE = "стальной шарик",
		INSTRUMENTAL = "стальным шариком",
		PREPOSITIONAL = "стальном шарике",
	)

/obj/item/ammo_casing/gauss/burst
	projectile_type = /obj/projectile/bullet/gauss/burst

/obj/item/ammo_box/magazine/gauss
	name = "gauss rifle magazine"
	desc = "Съёмный магазин для гаусс-винтовки."
	gun_name = "гаусс-винтовки"
	icon_state = "gaussmag"
	ammo_type = /obj/item/ammo_casing/gauss
	caliber = CALIBER_GAUSS
	max_ammo = 50
	w_class = WEIGHT_CLASS_SMALL


// MARK: Gauss projectiles
/obj/projectile/bullet/gauss
	name = "metal ball"
	icon_state = "gauss"
	speed = 0.4
	damage = 20
	ricochets_max = 3
	ricochet_chance = 50

/obj/projectile/bullet/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "стальной шарик",
		GENITIVE = "стального шарика",
		DATIVE = "стальному шарику",
		ACCUSATIVE = "стальной шарик",
		INSTRUMENTAL = "стальным шариком",
		PREPOSITIONAL = "стальном шарике",
	)

/obj/projectile/bullet/gauss/burst
	icon_state = "gaussweak"
	damage = 5
