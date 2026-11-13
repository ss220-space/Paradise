// Base flayer power type — extends existing /datum/action/cooldown/spell
/datum/action/cooldown/spell/flayer
	name = "Mindflayer Ability"
	desc = "A mindflayer power."
	background_icon_state = "bg_flayer"
	spell_requirements = NONE
	/// Reference to the mindflayer antag datum that owns this power
	var/datum/antagonist/mindflayer/cling
	/// Determines whether the power is innate (free) or purchasable
	var/power_type = FLAYER_UNOBTAINABLE_POWER
	/// The cost in swarms to purchase this ability (0 for innate)
	var/base_cost = 0
	/// Current cost to purchase/upgrade (updated when added)
	var/current_cost = 0
	/// Category tree this power belongs to (FLAYER_CATEGORY_GENERAL/DESTROYER/INTRUDER)
	var/category = FLAYER_CATEGORY_GENERAL
	/// Stage required to unlock this power (1-4)
	var/stage = 1
	/// Max level for upgrades
	var/max_level = 1
	/// Current ability level (incremented on purchase/upgrade)
	var/level = 1
	/// Text shown in the shop UI for upgrade descriptions
	var/upgrade_info = "TODO add upgrade info"
	/// Whether this power checks for nullification implant
	var/checks_nullification = TRUE

/datum/action/cooldown/spell/flayer/proc/on_purchase(mob/user, datum/antagonist/mindflayer/antag)
	SHOULD_CALL_PARENT(TRUE)
	if(!user || !user.mind || !antag)
		qdel(src)
		return FALSE
	cling = antag
	Grant(user)
	return TRUE

/datum/action/cooldown/spell/flayer/Destroy(force)
	if(cling)
		cling.powers -= src
	cling = null
	return ..()

/datum/action/cooldown/spell/flayer/weapon
	name = "Manifest Weapon"
	desc = "Create a weapon from nanite mass."
	power_type = FLAYER_UNOBTAINABLE_POWER
	var/weapon_type
	var/obj/item/weapon_ref

/datum/action/cooldown/spell/flayer/weapon/New()
	. = ..()

/datum/action/cooldown/spell/flayer/weapon/Destroy(force, ...)
	weapon_ref = null
	return ..()

/datum/action/cooldown/spell/flayer/weapon/proc/create_new_weapon()
	if(!isnull(weapon_ref))
		return
	weapon_ref = new weapon_type(src)

/datum/action/cooldown/spell/flayer/weapon/cast(atom/cast_on)
	var/mob/living/carbon/human/user = cast_on
	if(!user)
		user = cling?.owner?.current
	if(!user)
		return FALSE

	if(weapon_ref && (user.l_hand == weapon_ref || user.r_hand == weapon_ref))
		retract(user)
		return TRUE

	SEND_SIGNAL(user, COMSIG_MOB_WEAPON_APPEARS)

	create_new_weapon()
	if(isnull(weapon_ref))
		return FALSE

	weapon_ref.flags |= ABSTRACT
	ADD_TRAIT(weapon_ref, TRAIT_NODROP, INNATE_TRAIT)

	if(HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || (!user.get_organ("r_hand") && !user.get_organ("l_hand")))
		cling.send_swarm_message("Мы не можем достать [weapon_ref.declent_ru(ACCUSATIVE)] в этой руке...")
		return FALSE

	user.put_in_hands(weapon_ref)
	RegisterSignal(user, COMSIG_MOB_KEY_DROP_ITEM_DOWN, PROC_REF(retract), override = TRUE)
	RegisterSignal(user, COMSIG_MOB_WEAPON_APPEARS, PROC_REF(retract), override = TRUE)
	return weapon_ref

/datum/action/cooldown/spell/flayer/weapon/proc/retract(mob/user, any_hand = FALSE)
	SIGNAL_HANDLER
	if(!user)
		return
	if(!any_hand && !istype(user.get_active_hand(), weapon_type))
		return
	var/done = FALSE
	if(istype(user.get_active_hand(), weapon_type))
		qdel(user.get_active_hand())
		done = TRUE
	if(!any_hand && istype(user.get_inactive_hand(), weapon_type))
		qdel(user.get_inactive_hand())
		done = TRUE
	if(done)
		. = COMPONENT_CANCEL_DROP
		UnregisterSignal(owner, list(COMSIG_MOB_KEY_DROP_ITEM_DOWN, COMSIG_MOB_WEAPON_APPEARS))
		weapon_ref = null

/datum/action/cooldown/spell/flayer/augment_menu
	name = "Протоколы улучшения"
	desc = "Выберите, как мы усовершенствуем себя."
	background_icon_state = "choose_module"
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
	if(user.stat)
		return

	switch(action)
		if("purchase")
			var/path = text2path(params["ability_path"])
			on_purchase(user, path)
			update_static_data(ui.user)

/datum/action/cooldown/spell/flayer/augment_menu/proc/get_powers_of_category(category)
	var/list/powers = list()
	for(var/path in ability_list)
		if(ispath(path, /datum/spell))
			var/datum/spell/flayer/spell = path
			if(spell.category == category)
				powers += list(list(
					"name" = spell.name,
					"desc" = spell.desc,
					"max_level" = spell.max_level,
					"cost" = spell.base_cost,
					"stage" = spell.stage,
					"ability_path" = spell.type
				))
		else
			var/datum/mindflayer_passive/passive = path
			if(passive.category == category)
				powers += list(list(
					"name" = passive.name,
					"desc" = passive.purchase_text,
					"max_level" = passive.max_level,
					"cost" = passive.base_cost,
					"stage" = passive.stage,
					"ability_path" = passive.type
				))

	return powers

/datum/action/cooldown/spell/flayer/augment_menu/proc/build_ability_tabs()
	var/list/ability_tabs = list()
	for(var/category in category_stage)
		ability_tabs += list(list(
			"category_name" = category,
			"category_stage" = category_stage[category],
			"abilities" = get_powers_of_category(category)
			))
	return ability_tabs

/datum/action/cooldown/spell/flayer/augment_menu/ui_data(mob/user)
	var/list/data = list()
	var/list/known_abilities = list()
	data["usable_swarms"] = flayer.usable_swarms
	for(var/datum/mindflayer_passive/passive in flayer.powers)
		known_abilities += list(list(
									"name" = passive.name,
										"current_level" = passive.level,
										"max_level" = passive.max_level,
										"cost" = passive.current_cost,
										"upgrade_text" = passive.upgrade_info,
										"ability_path" = passive.type
									))

	for(var/datum/spell/flayer/spell in flayer.powers)
		known_abilities += list(list(
									"name" = spell.name,
									"current_level" = spell.level,
									"max_level" = spell.max_level,
									"cost" = spell.current_cost,
									"upgrade_text" = spell.upgrade_info,
									"ability_path" = spell.type
								))
	data["known_abilities"] = known_abilities
	return data

/datum/action/cooldown/spell/flayer/augment_menu/ui_static_data(mob/user)
	var/list/static_data = list()
	static_data["ability_tabs"] = flayer.build_ability_tabs()
	return static_data

/*
 * Given a spell, checks if a mindflayer is able to afford, and has the prerequisites for that spell.
 * If so it adds the ability and increments the category stage if needed, then returns TRUE
 * otherwise, returns FALSE
 */
/datum/antagonist/mindflayer/proc/try_purchase_spell(datum/spell/flayer/to_add)
	var/datum/spell/flayer/existing_spell = has_spell(to_add)
	if(existing_spell && (existing_spell.level >= existing_spell.max_level))
		send_swarm_message("That function is already at its strongest.")
		qdel(to_add)
		return FALSE

	if(to_add.current_cost > get_swarms())
		send_swarm_message("We need [to_add.current_cost - get_swarms()] more swarm\s for this...")
		qdel(to_add)
		return FALSE

	if(category_stage[to_add.category] < to_add.stage)
		send_swarm_message("We do not have all the knowledge needed for this.")
		qdel(to_add)
		return FALSE

	if(to_add.stage == FLAYER_CAPSTONE_STAGE)
		if(!can_pick_capstone && !existing_spell)
			send_swarm_message("We have already forsaken that knowledge.")
			qdel(to_add)
			return FALSE

		can_pick_capstone = FALSE
		send_swarm_message("We evolve to the ultimate being.")

	if(category_stage[to_add.category] == to_add.stage)
		category_stage[to_add.category] += 1

	to_add.current_cost = to_add.base_cost
	adjust_swarms(-to_add.current_cost)
	add_ability(to_add) // Level gets set to 1 when AddSpell is called later, it also handles the cost
	return TRUE // The reason we do this is cause we don't have the spell object that will get added to the mindflayer yet

/*
 * Given a passive, checks if a mindflayer is able to afford, and has the prerequisites for that spell.
 * If so it adds the ability and increments the category stage if needed, then returns TRUE
 * otherwise, returns FALSE
 */
/datum/antagonist/mindflayer/proc/try_purchase_passive(datum/mindflayer_passive/to_add)
	var/datum/mindflayer_passive/existing_passive = has_passive(to_add)
	if(existing_passive)
		if(existing_passive.level >= to_add.max_level)
			send_swarm_message("That function is already at its strongest.")
			return FALSE
		to_add.current_cost = existing_passive.current_cost

	if(to_add.current_cost > get_swarms())
		send_swarm_message("We need [to_add.current_cost - get_swarms()] more swarm\s for this...")
		return FALSE

	if(category_stage[to_add.category] < to_add.stage)
		send_swarm_message("We do not have all the knowledge needed for this...")
		return FALSE

	if(to_add.stage == FLAYER_CAPSTONE_STAGE)
		if(!can_pick_capstone && !existing_passive)
			send_swarm_message("We have already forsaken that knowledge.")
			return FALSE
		can_pick_capstone = FALSE
		send_swarm_message("We evolve to the ultimate being.")
	if(category_stage[to_add.category] == to_add.stage)
		category_stage[to_add.category] += 1

	adjust_swarms(-to_add.current_cost)
	add_passive(to_add, src)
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
	if(ispath(path, /datum/spell))
		var/datum/action/cooldown/spell/flayer/to_add = new path(user)
		return flayer.try_purchase_spell(to_add)

	var/datum/mindflayer_passive/to_add = new path(user) //If its not a spell, it's a passive
	return flayer.try_purchase_passive(to_add)

/// This is the proc that handles spell upgrades, override this to have upgrades change duration/strength etc
/datum/action/cooldown/spell/flayer/proc/on_apply()
	SHOULD_CALL_PARENT(TRUE)
	level++
	current_cost += static_upgrade_increase

	SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, list(name, "upgraded", level))

/// This is a proc that is called when the ability is purchased and first added to the flayer
/datum/spell/flayer/proc/spell_purchased() // I'd call it `on_purchased` but that is already taken
	return
