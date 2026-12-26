/datum/antagonist/mindflayer
	name = "Mindflayer"
	roundend_category = "mindflayers"
	job_rank = ROLE_MIND_FLAYER
	special_role = SPECIAL_ROLE_MIND_FLAYER
	antag_hud_type = ANTAG_HUD_MIND_FLAYER
	antag_hud_name = "hudflayer"
	wiki_page_name = "Mindflayer"
	russian_wiki_name = "Пожиратель разума"
	antag_menu_name = "Пожиратель разума"

	/// The current amount of swarms the mind flayer has access to purchase with.
	var/usable_swarms = 0
	/// The total points of brain damage the flayer has harvested, only used for logging purposes.
	var/total_swarms_gathered = 0
	/// The current person being drained.
	var/mob/living/carbon/human/harvesting
	/// The list of all purchased spell and passive objects.
	var/list/powers = list()
	/// A list of all powers and passives mindflayers can buy.
	var/list/ability_list = list()
	/// Cached shop metadata for ability_list, split by category.
	/// Built once per datum; reading typepaths through typed vars would instantiate them on every UI update.
	var/list/ability_catalog = null
	/// List for keeping track of who has already been drained.
	var/list/drained_humans = list()
	/// How fast the flayer's touch drains.
	var/drain_multiplier = 1
	/// The base brain damage dealt per tick of the drain.
	var/drain_amount = 0.5
	/// A list of the categories and their associated stages of the power.
	var/list/category_stage = list(FLAYER_CATEGORY_GENERAL = 1, FLAYER_CATEGORY_DESTROYER = 1, FLAYER_CATEGORY_INTRUDER = 1)
	/// If the mindflayer can still pick a stage 4 ability.
	var/can_pick_capstone = TRUE
	/// Have we notified that our victim does not give swarms from draining.
	var/has_notified = FALSE
	/// A name that will display in place of the flayer's real name when speaking.
	var/mimicking = ""
	/// TTS seed used in mimic voice ability.
	var/tts_mimicking = ""
	/// Last rounded swarm amount rendered into the HUD counter's maptext.
	var/displayed_swarms = null

/datum/antagonist/mindflayer/New()
	. = ..()
	if(!length(ability_list))
		ability_list = get_spells_of_type(FLAYER_PURCHASABLE_POWER)
		ability_list += get_passives_of_type(FLAYER_PURCHASABLE_POWER)
	build_ability_catalog()

/datum/antagonist/mindflayer/can_be_owned(datum/mind/new_owner)
	. = ..()
	if(!.)
		return FALSE

	var/datum/mind/check = new_owner || owner
	if(!check?.current || !ismachineperson(check.current))
		log_admin("Failed to make mindflayer antagonist, owner is not an IPC!")
		return FALSE

	return TRUE

/datum/antagonist/mindflayer/add_owner_to_gamemode()
	SSticker.mode.mindflayers += owner

/datum/antagonist/mindflayer/remove_owner_from_gamemode()
	SSticker.mode.mindflayers -= owner

/datum/antagonist/mindflayer/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/user = .
	if(user)
		user.faction |= "flayer"

/datum/antagonist/mindflayer/remove_innate_effects(mob/living/mob_override)
	var/mob/living/user = mob_override || owner.current
	. = ..()
	if(user)
		user.faction -= "flayer"

/// Moves passive effects from the old body to the new one when the owner's mind changes bodies.
///
/// Arguments:
/// * old_body - body the mind is leaving
/// * new_body - body the mind is entering
/datum/antagonist/mindflayer/on_body_transfer(mob/living/old_body, mob/living/new_body)
	. = ..()
	if(!new_body || QDELETED(new_body))
		return
	for(var/datum/mindflayer_passive/passive in powers)
		passive.transfer_to_body(new_body)

/datum/antagonist/mindflayer/greet()
	var/list/messages = list()
	SEND_SOUND(owner.current, sound('sound/ambience/antag/mindflayer_alert.ogg'))
	messages.Add(span_userdanger("Вы чувствуете, как внутри вашего корпуса что-то шевелится... Вы <b>Пожиратель Разума!</b>"))
	messages.Add("Поглощайте интеллект, нацеливая пустую руку на область мозга жертвы с намерением <b>Вред (4)</b>, чтобы усилить свой рой!");
	return messages

/datum/antagonist/mindflayer/Destroy(force)
	harvesting = null
	LAZYCLEARLIST(drained_humans)
	var/datum/mind/flayer_mind = owner
	for(var/datum/action/cooldown/spell/flayer/spell in powers.Copy())
		powers -= spell
		if(flayer_mind)
			flayer_mind.RemoveSpell(spell)
		else
			qdel(spell)
	for(var/datum/mindflayer_passive/passive in powers.Copy())
		powers -= passive
		qdel(passive)
	var/mob/living/user = owner?.current
	if(user && !QDELETED(user))
		var/datum/hud/hud = user.hud_used
		if(hud && !QDELETED(hud))
			hud.remove_mindflayer_hud()
	. = ..()

/datum/antagonist/mindflayer/vv_edit_var(var_name, var_value)
	. = ..()
	if(var_name == "usable_swarms")
		update_swarm_hud()

/// Returns the amount of swarm points available to the mindflayer.
/datum/antagonist/mindflayer/proc/get_swarms()
	return usable_swarms

/// Sets the available swarm points and refreshes the swarm HUD.
///
/// Arguments:
/// * amount - new amount of usable swarms
/// * update_total - if TRUE, a positive change is added to `total_swarms_gathered`
/datum/antagonist/mindflayer/proc/set_swarms(amount, update_total = FALSE)
	var/old_swarm_amount = usable_swarms
	usable_swarms = amount
	if(update_total)
		var/difference = usable_swarms - old_swarm_amount
		if(difference > 0)
			total_swarms_gathered += difference
	update_swarm_hud()

/// Changes the available swarm points by `amount`, clamped to the given bounds, and refreshes the HUD.
///
/// Arguments:
/// * amount - delta applied to `usable_swarms`, may be negative
/// * bound_lower - minimum allowed swarm amount
/// * bound_upper - maximum allowed swarm amount
/datum/antagonist/mindflayer/proc/adjust_swarms(amount, bound_lower = 0, bound_upper = INFINITY)
	set_swarms(clamp(usable_swarms + amount, bound_lower, bound_upper), TRUE)

/// Returns spent swarm points to the flayer without counting them as harvested.
///
/// Arguments:
/// * amount - swarm amount to give back
/datum/antagonist/mindflayer/proc/refund_swarms(amount)
	set_swarms(clamp(usable_swarms + amount, 0, INFINITY), FALSE)

/// Refreshes the swarm counter shown on the mindflayer's HUD.
/datum/antagonist/mindflayer/proc/update_swarm_hud()
	handle_mindflayer()

/// Sends a swarm message to the mindflayer's current mob, garbling it while the flayer is nullified.
///
/// Arguments:
/// * message - text to show
/datum/antagonist/mindflayer/proc/send_swarm_message(message)
	var/mob/living/user = owner?.current
	if(!user || QDELETED(user))
		return
	if(HAS_TRAIT(user, TRAIT_MINDFLAYER_NULLIFIED))
		message = "zzt... [message]"
	to_chat(user, span_userdanger("[message]"))

/// Retracts every manifested weapon when the swarm is suppressed by an implant.
/datum/antagonist/mindflayer/proc/retract_manifested_weapons()
	var/mob/living/user = owner?.current
	if(!user || QDELETED(user))
		return
	for(var/datum/action/cooldown/spell/flayer/weapon/weapon_power in powers)
		var/obj/item/weapon_ref = weapon_power.weapon_ref
		if(weapon_ref && (user.l_hand == weapon_ref || user.r_hand == weapon_ref))
			weapon_power.retract(user)

/// Returns TRUE while this datum is alive and still held by its owner's mind.
/datum/antagonist/mindflayer/proc/is_role_active()
	if(QDELETED(src) || !owner)
		return FALSE
	return owner.has_antag_datum(/datum/antagonist/mindflayer) == src

/// Checks whether the given human can be drained right now and registers them in `drained_humans` on first contact.
///
/// Arguments:
/// * H - human to validate as a harvest target
///
/// Returns TRUE if draining may continue, DRAIN_BUT_NO_SWARMS if the victim has already given the maximum amount of swarms, or FALSE if the target is invalid.
/datum/antagonist/mindflayer/proc/check_valid_harvest(mob/living/carbon/human/H)
	if(!is_role_active() || !owner.current || QDELETED(owner.current) || !H || QDELETED(H))
		send_swarm_message("Что-то не так...")
		return FALSE

	if(HAS_TRAIT(owner.current, TRAIT_MINDFLAYER_NULLIFIED))
		send_swarm_message("У нас нет на это энергии...")
		return FALSE

	if(IS_MINDFLAYER(H))
		send_swarm_message("Их улей отвергает связь.")
		return FALSE

	var/obj/item/organ/internal/brain/brain = H.get_int_organ(/obj/item/organ/internal/brain)
	if(!istype(brain))
		send_swarm_message("У этой сущности нет мозга, который можно поглотить.")
		return FALSE

	if(!H.ckey && !H.player_ghosted)
		send_swarm_message("В этом мозге нет искры, которая питает нас.")
		return FALSE

	if(H.stat == DEAD && !H.has_status_effect(STATUS_EFFECT_RECENTLY_SUCCUMBED))
		send_swarm_message("Мы не обнаруживаем в этом мозге нейронной активности, которую можно поглотить.")
		return FALSE

	var/unique_drain_id = H.UID()
	if(isnull(drained_humans[unique_drain_id]))
		drained_humans[unique_drain_id] = 0
	else if(drained_humans[unique_drain_id] >= BRAIN_DRAIN_LIMIT)
		if(!has_notified)
			has_notified = TRUE
			send_swarm_message("Вы высосали большую часть жизненной силы из мозга [H]!")
		return DRAIN_BUT_NO_SWARMS

	return TRUE

/// Starts and runs the swarm harvest of the given human: waits for a short wind-up, then repeatedly deals brain damage and awards swarm points until the target is invalid or the action is interrupted.
///
/// Arguments:
/// * H - human to harvest
/datum/antagonist/mindflayer/proc/handle_harvest(mob/living/carbon/human/H)
	var/mob/living/carbon/human/user = owner?.current
	if(!user || QDELETED(user) || !H || QDELETED(H) || harvesting)
		return

	harvesting = H

	var/obj/item/organ/internal/brain/drained_brain = H.get_int_organ(/obj/item/organ/internal/brain)
	if(!istype(drained_brain))
		harvesting = null
		return

	user.visible_message(
		span_danger("[user] прижима[PLUR_ET_YUT(user)] пальцы к голове [H] и начина[PLUR_ET_YUT(user)] поглощение!"),
		span_userdanger("Мы начинаем поглощение [H]."),
		span_notice("Вы слышите гул электричества.")
	)

	if(!do_after(user, 2 SECONDS, H))
		if(!QDELETED(src))
			send_swarm_message("Наша связь была неполной.")
			harvesting = null
			has_notified = FALSE
		return

	if(!is_role_active())
		if(!QDELETED(src))
			harvesting = null
		return

	var/unique_drain_id = H.UID()

	while(do_after(user, DRAIN_TIME, H, NONE, interaction_key = DOAFTER_SOURCE_MINDFLAYER_HARVEST, max_interact_count = 1, show_progress = FALSE))
		if(!is_role_active())
			break
		var/check_harvest = check_valid_harvest(H)
		if(!check_harvest || check_harvest == DRAIN_BUT_NO_SWARMS)
			break
		user.face_atom(H)
		H.Beam(user, icon_state = "drain_life", icon = 'icons/effects/effects.dmi', time = DRAIN_TIME, beam_color = COLOR_ASSEMBLY_PURPLE)

		var/datum/species/victim_species = H.dna?.species
		var/species_brain_mod = (victim_species && isnum(victim_species.brain_mod)) ? victim_species.brain_mod : 1
		var/physiology_brain_mod = (H.physiology && isnum(H.physiology.brain_mod)) ? H.physiology.brain_mod : 1
		var/damage_to_deal = drain_amount * drain_multiplier * species_brain_mod * physiology_brain_mod
		H.adjustBrainLoss(damage_to_deal, forced = TRUE)

		if(check_harvest != DRAIN_BUT_NO_SWARMS)
			adjust_swarms(damage_to_deal)
			drained_humans[unique_drain_id] += damage_to_deal

	if(!QDELETED(src))
		if(is_role_active())
			send_swarm_message("Наша связь обрывается.")
		harvesting = null
		has_notified = FALSE

/// Creates the swarm counter HUD element for the flayer if it is missing and re-renders its text only when the displayed swarm amount changed.
/datum/antagonist/mindflayer/proc/handle_mindflayer()
	var/mob/living/user = owner?.current
	if(!user || QDELETED(user))
		return

	var/datum/hud/hud = user.hud_used
	if(!hud || QDELETED(hud))
		return

	var/display_created = FALSE
	if(!hud.flayer_swarm_display)
		hud.flayer_swarm_display = new /atom/movable/screen()
		hud.flayer_swarm_display.name = "Usable Swarms"
		hud.flayer_swarm_display.icon_state = "blood_display"
		hud.flayer_swarm_display.screen_loc = "WEST:7,CENTER-1:15"
		hud.static_inventory += hud.flayer_swarm_display
		hud.show_hud(hud.hud_version)
		display_created = TRUE

	var/rounded_swarms = round(usable_swarms)
	if(!display_created && rounded_swarms == displayed_swarms)
		return

	displayed_swarms = rounded_swarms
	hud.flayer_swarm_display.maptext = "<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='[COLOR_BLUE_LIGHT]'>[rounded_swarms]</font></div>"

/// Removes the swarm counter from the HUD and deletes its screen element.
/datum/hud/proc/remove_mindflayer_hud()
	if(flayer_swarm_display)
		static_inventory -= flayer_swarm_display
		QDEL_NULL(flayer_swarm_display)

/// Called when the mob becomes a mindflayer. Grants innate abilities.
/datum/antagonist/mindflayer/on_gain()
	. = ..()
	var/list/innate_powers = get_spells_of_type(FLAYER_INNATE_POWER)
	for(var/power_path in innate_powers)
		var/datum/action/cooldown/spell/flayer/spell = new power_path()
		add_ability(spell)
	owner.current.faction += list("flayer")

/datum/antagonist/mindflayer/give_objectives()
	if(!owner?.current)
		return
	add_objective(/datum/objective/swarms)
	add_objective(/datum/objective/flayer_download)
	forge_single_objective()
	forge_single_objective()
	forge_single_objective()

	add_objective(/datum/objective/escape)

/// Adds a spell ability to the mindflayer and registers it with the mind's spell list.
/datum/antagonist/mindflayer/proc/add_ability(datum/action/cooldown/spell/flayer/to_add)
	if(!to_add)
		return
	var/datum/action/cooldown/spell/flayer/existing = has_spell(to_add)
	if(existing)
		existing.on_apply()
		qdel(to_add)
		return
	to_add.flayer = src
	to_add.spell_level = 1
	// The price of the next upgrade: base cost plus one static increase per level already owned.
	to_add.current_cost = to_add.base_cost + to_add.static_upgrade_increase
	owner.AddSpell(to_add)
	powers += to_add
	to_add.spell_purchased()
	check_special_stage_ability(to_add.category)
	SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, list(to_add.name, "purchased"))

/// Removes a spell ability from the mindflayer and from its owner's spell list.
///
/// Arguments:
/// * to_remove - spell whose type should be removed
/datum/antagonist/mindflayer/proc/remove_ability(datum/action/cooldown/spell/flayer/to_remove)
	var/datum/action/cooldown/spell/flayer/existing = has_spell(to_remove.type)
	if(!existing)
		return
	owner.RemoveSpell(existing)
	powers -= existing
	qdel(existing)

/// Checks if the mindflayer already has a given spell type.
/datum/antagonist/mindflayer/proc/has_spell(spell_type)
	for(var/datum/action/cooldown/spell/flayer/spell in powers)
		if(istype(spell, spell_type))
			return spell
	return null

/// Checks if a mindflayer has a given passive already
/datum/antagonist/mindflayer/proc/has_passive(datum/mindflayer_passive/to_get)
	for(var/datum/mindflayer_passive/passive in powers)
		if(passive.type == to_get.type)
			return passive
	return null

/// Checks if a mindflayer owns a power (spell or passive) of the given exact typepath.
/datum/antagonist/mindflayer/proc/has_power_type(power_type)
	for(var/datum/power in powers)
		if(power.type == power_type)
			return power
	return null

/// Adds a passive ability to the mindflayer
/datum/antagonist/mindflayer/proc/add_passive(datum/mindflayer_passive/to_add)
	if(!to_add)
		return
	var/datum/mindflayer_passive/existing = has_passive(to_add)
	if(existing)
		if(!existing.owner || QDELETED(existing.owner))
			qdel(to_add)
			return FALSE
		existing.on_apply()
		qdel(to_add)
		return TRUE

	if(!owner.current || !to_add.can_apply_to(owner.current))
		qdel(to_add)
		return FALSE

	to_add.flayer = src
	to_add.owner = owner.current
	to_add.level = 0
	powers += to_add
	to_add.on_apply()
	if(to_add.should_process)
		START_PROCESSING(SSobj, to_add)
	check_special_stage_ability(to_add.category)
	SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, list(to_add.name, "purchased"))
	return TRUE

/// Removes a passive ability from the mindflayer, cleaning up its effects
/datum/antagonist/mindflayer/proc/remove_passive(datum/mindflayer_passive/to_remove)
	var/datum/mindflayer_passive/existing = has_passive(to_remove)
	if(!existing)
		return
	powers -= existing
	qdel(existing)

/// Grants the special third-stage reward for the given power category, if the category has reached stage 3 and the reward is not owned yet.
///
/// Arguments:
/// * category - power category string (FLAYER_CATEGORY_*) to check
/datum/antagonist/mindflayer/proc/check_special_stage_ability(category)
	if(!category || category_stage[category] < 3)
		return

	switch(category)
		if(FLAYER_CATEGORY_DESTROYER)
			if(has_spell(/datum/action/cooldown/spell/flayer/techno_wall))
				return
			add_ability(new /datum/action/cooldown/spell/flayer/techno_wall)
			send_swarm_message("Мы обретаем способность воплощать наши системы защиты в кристаллизованной форме в физическом мире.")

		if(FLAYER_CATEGORY_INTRUDER)
			if(has_spell(/datum/action/cooldown/spell/flayer/weapon/access_tuner))
				return
			add_ability(new /datum/action/cooldown/spell/flayer/weapon/access_tuner)
			send_swarm_message("Мы получаем возможность управлять шлюзами на расстоянии.")

/// Returns a list of all flayer action typepaths of the given power_type.
/datum/antagonist/mindflayer/proc/get_spells_of_type(spell_type)
	var/list/spells = list()
	for(var/spell_path in subtypesof(/datum/action/cooldown/spell/flayer))
		var/datum/action/cooldown/spell/flayer/temp_spell = new spell_path()
		if(temp_spell.power_type != spell_type)
			qdel(temp_spell)
			continue
		qdel(temp_spell)
		spells += spell_path
	return spells

/// Returns a list of all flayer passive typepaths of the given power_type.
/datum/antagonist/mindflayer/proc/get_passives_of_type(power_type)
	var/list/passives = list()
	for(var/passive_path in subtypesof(/datum/mindflayer_passive))
		var/datum/mindflayer_passive/temp_passive = new passive_path()
		if(temp_passive.power_type != power_type)
			qdel(temp_passive)
			continue
		qdel(temp_passive)
		passives += passive_path
	return passives
