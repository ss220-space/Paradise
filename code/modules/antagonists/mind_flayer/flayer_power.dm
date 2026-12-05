// Base flayer power type — extends existing /datum/action/cooldown/spell
/datum/action/cooldown/spell/flayer
	name = "Mindflayer Ability"
	desc = "A mindflayer power."
	background_icon_state = "bg_flayer"
	spell_requirements = NONE
	/// Reference to the mindflayer antag datum that owns this power
	var/datum/antagonist/mindflayer/flayer
	/// Determines whether the power is innate (free) or purchasable
	var/power_type = FLAYER_UNOBTAINABLE_POWER
	/// The cost in swarms to purchase this ability (0 for innate)
	var/base_cost = 0
	/// Should this spell's cost increase by a static amount every purchase? 0 means it will stay the base cost for every upgrade.
	var/static_upgrade_increase = 0
	/// Current cost to purchase/upgrade (updated when added)
	var/current_cost = 0
	/// Category tree this power belongs to (FLAYER_CATEGORY_GENERAL/DESTROYER/INTRUDER)
	var/category = FLAYER_CATEGORY_GENERAL
	/// Stage required to unlock this power (1-4)
	var/stage = 1
	/// Text shown in the shop UI for upgrade descriptions
	var/upgrade_info = ""
	/// Whether this power checks for nullification implant
	var/checks_nullification = TRUE

/// Override level_spell to only increase level and cost, not reduce cooldown.
/// Flayer uses swarm cost for upgrades, not cooldown reduction.
/datum/action/cooldown/spell/flayer/level_spell(bypass_cap = FALSE)
	if(!bypass_cap && (spell_level >= spell_max_level))
		return FALSE
	spell_level++
	current_cost += static_upgrade_increase
	build_all_button_icons(UPDATE_BUTTON_NAME)
	SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, list(name, "upgraded", spell_level))
	return TRUE

/// Override delevel_spell to only decrease level and cost.
/datum/action/cooldown/spell/flayer/delevel_spell()
	if(spell_level <= 1)
		return FALSE
	spell_level--
	if(static_upgrade_increase > 0)
		current_cost -= static_upgrade_increase
	if(current_cost < base_cost)
		current_cost = base_cost
	build_all_button_icons(UPDATE_BUTTON_NAME)
	SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, list(name, "degraded", spell_level))
	return TRUE

/datum/action/cooldown/spell/flayer/Destroy(force)
	if(flayer)
		flayer.powers -= src
	flayer = null
	return ..()

/datum/action/cooldown/spell/flayer/weapon
	name = "Manifest Weapon"
	desc = "Create a weapon from nanite mass."
	power_type = FLAYER_UNOBTAINABLE_POWER
	var/weapon_type
	var/obj/item/weapon_ref

/datum/action/cooldown/spell/flayer/weapon/Destroy(force)
	QDEL_NULL(weapon_ref)
	return ..()

/datum/action/cooldown/spell/flayer/weapon/proc/create_new_weapon()
	if(!QDELETED(weapon_ref))
		return
	weapon_ref = new weapon_type(null)
	weapon_ref.flags |= ABSTRACT
	ADD_TRAIT(weapon_ref, TRAIT_NODROP, INNATE_TRAIT)

/datum/action/cooldown/spell/flayer/weapon/cast(atom/cast_on)
	var/mob/living/user = owner
	if(!user)
		return FALSE

	if(weapon_ref && (user.l_hand == weapon_ref || user.r_hand == weapon_ref))
		retract(user)
		return TRUE

	// The weapon is a persistent object: while retracted it stays in nullspace
	// and keeps recharging, so its charge/ammo must never be thrown away here.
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
		//put_in_hands drops the item on the floor if it fails - hide it in nullspace again
		weapon_ref.move_to_null_space()
		return FALSE

	RegisterSignal(user, COMSIG_MOB_KEY_DROP_ITEM_DOWN, PROC_REF(dropkey), override = TRUE)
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

	if(QDELETED(weapon_ref))
		weapon_ref = null
		user.update_held_items()
		return

	user.drop_item_ground(weapon_ref, force = TRUE, silent = TRUE)
	// Keep the weapon object alive in nullspace: its cell/ammo keeps recharging
	// and is not reset to full on the next manifestation.
	weapon_ref.move_to_null_space()
	user.update_held_items()


/datum/action/cooldown/spell/flayer/augment_menu
	name = "Протоколы улучшения"
	desc = "Выберите, как мы усовершенствуем себя."
	button_icon_state = "choose_module"
	power_type = FLAYER_INNATE_POWER

/datum/action/cooldown/spell/flayer/augment_menu/ui_state(mob/user)
	return GLOB.always_state

/datum/action/cooldown/spell/flayer/augment_menu/cast(mob/user)
	ui_interact(user)

/datum/action/cooldown/spell/flayer/augment_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AugmentMenu", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/action/cooldown/spell/flayer/augment_menu/ui_act(action, list/params, datum/tgui/ui)
	var/mob/user = ui.user
	if(!flayer || !user || user.stat)
		return FALSE

	switch(action)
		if("purchase")
			if(!length(params) || !params["ability_path"])
				return FALSE
			var/path = text2path(params["ability_path"])
			if(!ispath(path))
				return FALSE
			if(!(path in flayer.ability_list) && !flayer.has_power_type(path))
				return FALSE
			on_purchase(user, path)
			return TRUE

	return FALSE

/// Builds the shop catalog once so UI updates never instantiate ability datums.
/datum/antagonist/mindflayer/proc/build_ability_catalog()
	ability_catalog = list()
	for(var/path in ability_list)
		var/list/entry = get_ability_metadata(path)
		if(!entry)
			continue
		var/category = entry["category"]
		if(!ability_catalog[category])
			ability_catalog[category] = list()
		ability_catalog[category] += list(entry)
	return ability_catalog

/// Returns the static shop metadata for a single ability typepath.
/datum/antagonist/mindflayer/proc/get_ability_metadata(path)
	if(ispath(path, /datum/action/cooldown/spell/flayer))
		var/datum/action/cooldown/spell/flayer/spell = new path()
		. = list(
			"name" = spell.name,
			"desc" = spell.desc,
			"upgrade_info" = spell.upgrade_info,
			"max_level" = spell.spell_max_level,
			"cost" = spell.base_cost,
			"upgrade_increase" = spell.static_upgrade_increase,
			"stage" = spell.stage,
			"category" = spell.category,
			"kind" = "spell",
			"ability_path" = spell.type,
		)
		qdel(spell)
		return .

	var/datum/mindflayer_passive/passive = new path()
	. = list(
		"name" = passive.name,
		"desc" = passive.purchase_text,
		"upgrade_info" = passive.upgrade_info,
		"max_level" = passive.max_level,
		"cost" = passive.base_cost,
		"upgrade_increase" = passive.static_upgrade_increase,
		"stage" = passive.stage,
		"category" = passive.category,
		"kind" = "passive",
		"ability_path" = passive.type,
	)
	qdel(passive)
	return .

/datum/antagonist/mindflayer/proc/get_powers_of_category(category)
	if(!ability_catalog)
		build_ability_catalog()
	return ability_catalog[category] || list()

/datum/antagonist/mindflayer/proc/build_ability_tabs()
	var/list/ability_tabs = list()
	for(var/category in category_stage)
		ability_tabs += list(list(
			"category_name" = category,
			"abilities" = get_powers_of_category(category)
			))
	return ability_tabs

/// Current unlock stage of every category, sent with the dynamic data so purchases only require a partial update.
/datum/antagonist/mindflayer/proc/get_category_stages()
	var/list/stages = list()
	for(var/category in category_stage)
		stages += list(list(
			"category_name" = category,
			"category_stage" = category_stage[category],
		))
	return stages

/datum/action/cooldown/spell/flayer/augment_menu/ui_data(mob/user)
	var/list/data = list()
	var/list/known_abilities = list()
	if(!flayer)
		return data
	data["usable_swarms"] = flayer.usable_swarms
	data["can_pick_capstone"] = flayer.can_pick_capstone
	data["category_stages"] = flayer.get_category_stages()
	for(var/datum/mindflayer_passive/passive in flayer.powers)
		known_abilities += list(list(
			"name" = passive.name,
			"desc" = passive.purchase_text,
			"upgrade_info" = passive.upgrade_info,
			"current_level" = passive.level,
			"max_level" = passive.max_level,
			"cost" = passive.current_cost,
			"upgrade_increase" = passive.static_upgrade_increase,
			"stage" = passive.stage,
			"category" = passive.category,
			"kind" = "passive",
			"is_maxed" = passive.level >= passive.max_level,
			"ability_path" = passive.type
		))

	for(var/datum/action/cooldown/spell/flayer/spell in flayer.powers)
		if(istype(spell, /datum/action/cooldown/spell/flayer/augment_menu))
			continue
		known_abilities += list(list(
			"name" = spell.name,
			"desc" = spell.desc,
			"upgrade_info" = spell.upgrade_info,
			"current_level" = spell.spell_level,
			"max_level" = spell.spell_max_level,
			"cost" = spell.current_cost,
			"upgrade_increase" = spell.static_upgrade_increase,
			"stage" = spell.stage,
			"category" = spell.category,
			"kind" = "spell",
			"is_maxed" = spell.spell_level >= spell.spell_max_level,
			"ability_path" = spell.type
		))
	data["known_abilities"] = known_abilities
	return data

/datum/action/cooldown/spell/flayer/augment_menu/ui_static_data(mob/user)
	var/list/static_data = list()
	if(flayer)
		static_data["ability_tabs"] = flayer.build_ability_tabs()
	return static_data

/*
 * Given a spell, checks if a mindflayer is able to afford, and has the prerequisites for that spell.
 * If so it adds the ability and increments the category stage if needed, then returns TRUE
 * otherwise, returns FALSE
 */
/datum/antagonist/mindflayer/proc/try_purchase_spell(datum/action/cooldown/spell/flayer/to_add)
	var/datum/action/cooldown/spell/flayer/existing_spell = has_spell(to_add.type)
	if(existing_spell && (existing_spell.spell_level >= existing_spell.spell_max_level))
		send_swarm_message("Эта функция уже достигла своего максимума.")
		qdel(to_add)
		return FALSE

	// The price must be known before the affordability check:
	// first purchase costs base_cost, an upgrade costs the existing spell's current cost.
	to_add.current_cost = existing_spell ? existing_spell.current_cost : to_add.base_cost

	if(to_add.current_cost > get_swarms())
		send_swarm_message("Нам нужно ещё [to_add.current_cost - get_swarms()] единиц роя для этого...")
		qdel(to_add)
		return FALSE

	if(category_stage[to_add.category] < to_add.stage)
		send_swarm_message("Нам не хватает всех необходимых знаний для этого.")
		qdel(to_add)
		return FALSE

	if(to_add.stage == FLAYER_CAPSTONE_STAGE)
		if(!can_pick_capstone && !existing_spell)
			send_swarm_message("Мы уже отказались от этого знания.")
			qdel(to_add)
			return FALSE

		can_pick_capstone = FALSE
		send_swarm_message("Мы эволюционируем до высшего существа.")

	if(category_stage[to_add.category] == to_add.stage)
		category_stage[to_add.category] += 1

	adjust_swarms(-to_add.current_cost)
	add_ability(to_add)
	return TRUE

/*
 * Given a passive, checks if a mindflayer is able to afford, and has the prerequisites for that spell.
 * If so it adds the ability and increments the category stage if needed, then returns TRUE
 * otherwise, returns FALSE
 */
/datum/antagonist/mindflayer/proc/try_purchase_passive(datum/mindflayer_passive/to_add)
	var/datum/mindflayer_passive/existing_passive = has_passive(to_add)
	if(existing_passive)
		if(existing_passive.level >= to_add.max_level)
			send_swarm_message("Эта функция уже достигла своего максимума.")
			qdel(to_add)
			return FALSE
		to_add.current_cost = existing_passive.current_cost

	if(to_add.current_cost > get_swarms())
		send_swarm_message("Нам нужно ещё [to_add.current_cost - get_swarms()] единиц роя для этого...")
		qdel(to_add)
		return FALSE

	if(category_stage[to_add.category] < to_add.stage)
		send_swarm_message("Нам не хватает всех необходимых знаний для этого.")
		qdel(to_add)
		return FALSE

	if(to_add.stage == FLAYER_CAPSTONE_STAGE)
		if(!can_pick_capstone && !existing_passive)
			send_swarm_message("Мы уже отказались от этого знания.")
			qdel(to_add)
			return FALSE
		can_pick_capstone = FALSE
		send_swarm_message("Мы эволюционируем до высшего существа.")
	if(category_stage[to_add.category] == to_add.stage)
		category_stage[to_add.category] += 1

	adjust_swarms(-to_add.current_cost)
	if(!add_passive(to_add))
		adjust_swarms(to_add.current_cost) // Refund if the passive could not be applied
		return FALSE
	return TRUE
/*
 * Mindflayer code relies on on_purchase to grant powers and passives.
 * It first splits up whether the path bought was a passive or spell, then checks if the flayer can afford it.
 * Returns TRUE if an ability was added, FALSE otherwise
 */
/datum/action/cooldown/spell/flayer/proc/on_purchase(mob/user, datum/path)
	SHOULD_CALL_PARENT(TRUE)
	if(!istype(user) || !user.mind || !flayer)
		qdel(src)
		return FALSE
	if(ispath(path, /datum/action))
		var/datum/action/cooldown/spell/flayer/to_add = new path(user)
		return flayer.try_purchase_spell(to_add)

	var/datum/mindflayer_passive/to_add = new path() //If its not a spell, it's a passive; owner is assigned in add_passive()
	return flayer.try_purchase_passive(to_add)

/// This is the proc that handles spell upgrades, override this to have upgrades change duration/strength etc
/datum/action/cooldown/spell/flayer/proc/on_apply()
	SHOULD_CALL_PARENT(TRUE)
	level_spell()

/// This is a proc that is called when the ability is purchased and first added to the flayer
/datum/action/cooldown/spell/flayer/proc/spell_purchased()
	return
