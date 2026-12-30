/// Z-levels with test instances that should not be shown in the critical items list.
GLOBAL_LIST_INIT(antagonist_critical_item_ignored_z, list(1, 2))

/datum/ui_module/admin/antagonist_menu
	name = "Antagonist Menu"
	var/list/cached_data
	/// Cached critical item entries served as static UI data.
	var/list/cached_critical_items
	/// TRUE when `cached_critical_items` must be rebuilt from the world lists.
	var/critical_items_dirty = TRUE
	COOLDOWN_DECLARE(cache_cooldown)

/datum/ui_module/admin/antagonist_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AdminAntagMenu", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/ui_module/admin/antagonist_menu/ui_data(mob/user)
	if(COOLDOWN_FINISHED(src, cache_cooldown))
		update_cached_data()
		COOLDOWN_START(src, cache_cooldown, 1 SECONDS)
	return cached_data

/datum/ui_module/admin/antagonist_menu/ui_static_data(mob/user)
	var/list/static_data = list()
	static_data["critical_items"] = get_critical_items()
	return static_data

/datum/ui_module/admin/antagonist_menu/proc/update_cached_data()
	cached_data = list()
	cached_data["antagonists"] = list()
	var/list/antagonists = cached_data["antagonists"]
	prepare_nodatum_antags(cached_data, antagonists)
	for(var/datum/antagonist/antagonist as anything in GLOB.antagonists)
		var/datum/mind/antag_mind = antagonist.owner
		if(!antag_mind || !antagonist.check_anatag_menu_ability())
			continue
		prepare_antag_data(antag_mind, cached_data, antagonist.get_antag_menu_name(), antagonists)

	cached_data["objectives"] = list()
	for(var/datum/objective/objective as anything in GLOB.all_objectives)
		if(!objective.check_anatag_menu_ability())
			continue
		var/list/temp_list = list()
		temp_list["obj_name"] = objective.antag_menu_name || objective.name || objective.type
		temp_list["obj_desc"] = objective.explanation_text
		temp_list["obj_uid"] = objective.UID()

		temp_list["status"] = objective.completed
		if(!objective.owner)
			temp_list["owner_uid"] = "Это дерьмо сломано"
			temp_list["owner_name"] = "???"
			if(istype(objective.owner, /datum/mind))
				// special handling for contractor objectives I guess
				temp_list["owner_uid"] = objective.owner.UID()
				temp_list["owner_name"] = objective.owner.name
		else
			var/datum/thingy = objective.owner
			temp_list["owner_uid"] = thingy.UID()
			if(istype(thingy, /datum/antagonist))
				var/datum/antagonist/antag = thingy
				temp_list["owner_name"] = antag.owner.name
			else
				temp_list["owner_name"] = "[thingy]"

		var/datum/the_target = objective.target
		temp_list["no_target"] = (!objective.needs_target && !the_target)
		temp_list["target_name"] = "\[Нет назначенной цели\]"
		temp_list["track"] = list()
		if(istype(the_target, /datum/mind))
			var/datum/mind/mind = the_target
			temp_list["target_name"] = mind.name
			temp_list["track"] = list(the_target.UID())

		if(istype(objective, /datum/objective/steal))
			var/datum/objective/steal/steal_obj = objective
			var/datum/theft_objective/theft = steal_obj.steal_target
			if(!theft)
				continue
			temp_list["target_name"] = theft.name
			var/list/target_uids = list()
			for(var/atom/target in GLOB.high_value_items)
				if(!istype(target, theft.typepath))
					continue
				var/turf/T = get_turf(target)
				if(!T || is_admin_level(T.z))
					continue
				target_uids += target.UID()
			temp_list["track"] = target_uids

		cached_data["objectives"] += list(temp_list)

	cached_data["high_value_items"] = list()
	for(var/atom/target in GLOB.high_value_items)
		if(QDELETED(target))
			continue
		var/list/temp_list = list()
		temp_list["name"] = target.name
		temp_list["person"] = get(target, /mob/living)
		temp_list["loc"] = target.loc.name
		temp_list["uid"] = target.UID()
		var/turf/T = get_turf(target)
		temp_list["admin_z"] = !T || is_admin_level(T.z)
		cached_data["high_value_items"] += list(temp_list)

	cached_data["security"] = list()
	var/list/security_list = SSticker.mode.get_all_sec()
	security_list |= SSticker.mode.ert
	for(var/mob/living/silicon/robot/robot in GLOB.silicon_mob_list)
		if(robot.mind && istype(robot.module, /obj/item/robot_module/security))
			security_list |= robot.mind

	for(var/datum/mind/sec_mind as anything in security_list)
		var/mob/living/carbon/human/player = sec_mind.current
		var/role = determine_role(player)
		var/list/temp_list = list()
		temp_list["name"] = (!player)? sec_mind.name : player.real_name
		temp_list["role"] = (!isrobot(player))? role : \
							(sec_mind.special_role == SPECIAL_ROLE_ERT )? "ОБР [role]" : "СБ [role]"
		temp_list["mind_uid"] = sec_mind.UID()
		temp_list["ckey"] = ckey(sec_mind.key)
		temp_list["status"] = player.stat
		temp_list["antag"] = (isAntag(player) && sec_mind.special_role != SPECIAL_ROLE_ERT ? sec_mind.special_role : "")
		temp_list["broken_bone"] = FALSE
		temp_list["internal_bleeding"] = FALSE
		if(istype(player))
			for(var/name in player.bodyparts_by_name)
				var/obj/item/organ/external/e = player.bodyparts_by_name[name]
				if(!e)
					continue
				temp_list["broken_bone"] |= (e.status & ORGAN_BROKEN)
				temp_list["internal_bleeding"] |= (e.status & ORGAN_INT_BLEED)
		temp_list["health"] = player.health
		temp_list["max_health"] = player.maxHealth
		cached_data["security"] += list(temp_list)

/**
 * Returns the cached critical item list, rebuilding it when the item registry changed.
 *
 * Returns a list of UI entry lists for the critical items tab.
 */
/datum/ui_module/admin/antagonist_menu/proc/get_critical_items()
	if(!critical_items_dirty && cached_critical_items)
		return cached_critical_items
	if(!cached_data)
		update_cached_data()
		COOLDOWN_START(src, cache_cooldown, 1 SECONDS)
	cached_critical_items = list()
	collect_critical_items(cached_critical_items, cached_data["antagonists"])
	critical_items_dirty = FALSE
	return cached_critical_items

/**
 * Marks the critical item cache stale and sends fresh static data to every open menu.
 */
/datum/ui_module/admin/antagonist_menu/proc/invalidate_critical_items()
	critical_items_dirty = TRUE
	update_static_data_for_all_viewers()

/**
 * Marks the critical item cache of an existing antagonist menu stale after the item registry changes.
 */
/proc/invalidate_antagonist_critical_items()
	var/datum/ui_module/admin/antagonist_menu/menu = GLOB.admin_ui_modules[/datum/ui_module/admin/antagonist_menu]
	if(menu)
		menu.invalidate_critical_items()

/**
 * Fills `critical_items` with uplinks and registered critical items, deduplicated by UID.
 *
 * Arguments:
 * * critical_items - List to append the entries to.
 * * antagonists - Prepared antagonist data keyed by mind UID, used to resolve owners.
 */
/datum/ui_module/admin/antagonist_menu/proc/collect_critical_items(list/critical_items, list/antagonists)
	var/list/seen_uids = list()
	var/static/list/uplink_fallbacks = alist(
		UPLINK_TYPE_TRAITOR = /datum/antagonist/traitor,
		UPLINK_TYPE_NUCLEAR = /datum/antagonist/nuclear_operative,
	)

	for(var/obj/item/uplink/uplink as anything in GLOB.world_uplinks)
		if(QDELETED(uplink))
			continue
		var/atom/host = isitem(uplink.loc) ? uplink.loc : uplink
		if(QDELETED(host))
			continue
		var/uid = host.UID()
		if(seen_uids[uid])
			continue
		seen_uids[uid] = TRUE
		var/datum/mind/owner = get_critical_uplink_owner(host, uplink, antagonists)
		add_critical_item(critical_items, host, owner, uplink_fallbacks[uplink.uplink_type], antagonists)

	for(var/atom/item as anything in GLOB.antagonist_critical_items)
		if(QDELETED(item))
			continue
		var/uid = item.UID()
		if(seen_uids[uid])
			continue
		seen_uids[uid] = TRUE
		var/datum/weakref/owner_ref = GLOB.antagonist_critical_items[item]
		var/datum/mind/owner = owner_ref?.resolve()
		if(!owner && istype(item, /obj/item/contractor_uplink))
			var/obj/item/contractor_uplink/contractor_uplink = item
			owner = contractor_uplink.hub?.owner
		if(!owner)
			owner = get_critical_item_carrier_owner(item, antagonists)
		add_critical_item(critical_items, item, owner, GLOB.antagonist_critical_item_fallback_types[item], antagonists)

/**
 * Resolves the mind an uplink was issued to, falling back to its hidden traitor datum or its carrier.
 *
 * Arguments:
 * * host - Item holding the uplink.
 * * uplink - Uplink being resolved.
 * * antagonists - Prepared antagonist data keyed by mind UID.
 *
 * Returns the owning mind, or null if none is found.
 */
/datum/ui_module/admin/antagonist_menu/proc/get_critical_uplink_owner(atom/host, obj/item/uplink/uplink, list/antagonists)
	var/datum/mind/owner = uplink.issued_mind_ref?.resolve()
	if(owner)
		return owner
	if(istype(uplink, /obj/item/uplink/hidden))
		var/obj/item/uplink/hidden/hidden_uplink = uplink
		if(hidden_uplink.traitor?.owner)
			return hidden_uplink.traitor.owner
	return get_critical_item_carrier_owner(host, antagonists)

/**
 * Returns the mind of the living mob carrying an item, if that mind is listed among the antagonists.
 *
 * Arguments:
 * * target - Item whose carrier is checked.
 * * antagonists - Prepared antagonist data keyed by mind UID.
 */
/datum/ui_module/admin/antagonist_menu/proc/get_critical_item_carrier_owner(atom/target, list/antagonists)
	var/mob/living/carrier = get(target, /mob/living)
	var/datum/mind/carrier_mind = carrier?.mind
	if(!carrier_mind || !antagonists[carrier_mind.UID()])
		return null
	return carrier_mind

/**
 * Turns a fallback type into a display name: text is returned as is, an antagonist type path yields its initial name.
 *
 * Arguments:
 * * fallback_type - Text, antagonist type path, or null.
 *
 * Returns the display name, or "—" when no fallback is available.
 */
/datum/ui_module/admin/antagonist_menu/proc/get_critical_item_fallback_name(fallback_type)
	if(!fallback_type)
		return "—"
	if(istext(fallback_type))
		return fallback_type
	if(ispath(fallback_type, /datum/antagonist))
		var/datum/antagonist/antag_type = fallback_type
		return initial(antag_type.name)
	return "—"

/**
 * Appends a critical item entry to `critical_items` unless the item lies on an ignored z-level.
 *
 * Arguments:
 * * critical_items - List to append the entry to.
 * * target - Critical item atom.
 * * owner - Mind that owns the item, or null.
 * * fallback_type - Antagonist type used when the owner has no prepared antagonist data.
 * * antagonists - Prepared antagonist data keyed by mind UID.
 */
/datum/ui_module/admin/antagonist_menu/proc/add_critical_item(list/critical_items, atom/target, datum/mind/owner, fallback_type, list/antagonists)
	var/turf/turf = get_turf(target)
	if(turf && (turf.z in GLOB.antagonist_critical_item_ignored_z))
		return
	var/fallback_name = get_critical_item_fallback_name(fallback_type)
	var/list/temp_list = list()
	temp_list["name"] = target.name ? target.name : target.declent_ru(NOMINATIVE)
	temp_list["antag_name"] = "—"
	temp_list["antag_type"] = fallback_name
	if(owner)
		var/list/antag_info = antagonists[owner.UID()]
		if(antag_info)
			temp_list["antag_name"] = antag_info["name"] ? antag_info["name"] : owner.name
			var/list/antag_names = antag_info["antag_names"]
			if(length(antag_names))
				temp_list["antag_type"] = jointext(antag_names, ", ")
		else
			temp_list["antag_name"] = owner.name
	temp_list["uid"] = target.UID()
	temp_list["admin_z"] = !turf || is_admin_level(turf.z)
	critical_items += list(temp_list)

/datum/ui_module/admin/antagonist_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	switch(action)
		if("refresh")
			invalidate_critical_items()
			return FALSE
		if("show_player_panel")
			var/datum/mind/mind = locateUID(params["mind_uid"])
			if(QDELETED(mind.current))
				to_chat(ui.user, span_warning("У разума нет соответствующего моба."), confidential = TRUE)
				return

			var/mob/selected_mob = mind.current
			usr.client.selectedPlayerCkey = selected_mob.ckey
			SSadmin_verbs.dynamic_invoke_verb(ui.user, /datum/admin_verb/vuap_personal, selected_mob)
		if("pm")
			ui.user.client.cmd_admin_pm(params["ckey"], null)
		if("follow")
			var/client/C = ui.user.client
			if(!isobserver(ui.user))
				if(!check_rights(R_ADMIN|R_MOD)) // Need to be mod or admin to aghost
					return
				SSadmin_verbs.dynamic_invoke_verb(C, /datum/admin_verb/admin_ghost)
			var/datum/target = locateUID(params["datum_uid"])
			if(QDELETED(target))
				to_chat(ui.user, span_warning("Датум удален!"), confidential = TRUE)
				return

			if(istype(target, /datum/mind))
				var/datum/mind/mind = target
				if(!ismob(mind.current))
					to_chat(ui.user, span_warning("Это можно использовать только для экземпляров типа /mob."), confidential = TRUE)
					return
				target = mind.current

			var/mob/dead/observer/A = C.mob
			A.ManualFollow(target)
		if("obs")
			var/client/C = ui.user.client
			var/datum/mind/mind = locateUID(params["mind_uid"])

			if(!ismob(mind.current))
				to_chat(ui.user, span_warning("Это можно использовать только для экземпляров типа /mob."), confidential = TRUE)
				return
			SSadmin_verbs.dynamic_invoke_verb(C, /datum/admin_verb/admin_observe_target, mind.current, TRUE)
		if("tp")
			var/datum/mind/mind = locateUID(params["mind_uid"])
			if(QDELETED(mind))
				to_chat(ui.user, span_warning("Нет разума!"), confidential = TRUE)
				return
			open_mind_panel(ui.user, mind)
		if("vv")
			ui.user.client.debug_variables(locateUID(params["uid"]), null)
		if("obj_owner")
			var/client/C = ui.user.client
			var/datum/target = locateUID(params["owner_uid"])
			if(QDELETED(target))
				to_chat(ui.user, span_warning("Цель, которую вы ищете, не существует или была удалена."), confidential = TRUE)
				return
			if(istype(target, /datum/antagonist))
				var/datum/antagonist/antag = target
				target = antag.owner
			if(istype(target, /datum/mind))
				var/datum/mind/mind = target
				if(!ismob(mind.current))
					to_chat(ui.user, span_warning("Это можно использовать только для экземпляров типа /mob."), confidential = TRUE)
					return
				target = mind.current
				var/mob/dead/observer/A = C.mob
				A.ManualFollow(target)
				return
			if(istype(target, /datum/team))
				ui.user.client.holder.check_teams()
				return
			to_chat(ui.user, span_warning("Тип [target.type] не поддерживает поиск владельца цели."), confidential = TRUE)
