/**
 * Session datum behind the mind administration TGUI.
 *
 * A panel exists only while its window is open. It keeps a weak reference to
 * the target mind and the section selected by this administrator; the mind
 * itself holds no reference to it.
 */
/datum/mind_panel
	/// Weak reference to the mind shown by this panel.
	var/datum/weakref/mind_ref
	/// Identifier of the section currently sent to the client.
	var/selected_section
	/// Sections that can be shown for the current state of the mind, in display order.
	var/static/list/section_definitions
	/// Actions accepted from the client. Anything else is ignored.
	var/static/list/allowed_actions = list(
		"role_edit",
		"memory_edit",
		"obj_edit",
		"obj_add",
		"obj_delete",
		"obj_completed",
		"obj_announce",
		"critical_item_follow",
		"select_section",
		"implant",
		"revolution",
		"cult",
		"clock",
		"siliclock",
		"wizard",
		"changeling",
		"vampire",
		"vampthrall",
		"nuclear",
		"space_dragon",
		"eventmisc",
		"zombie",
		"devil",
		"traitor",
		"malf_ai",
		"contractor",
		"mindslave",
		"thief",
		"shadowling",
		"abductor",
		"ninja",
		"silicon",
		"blob",
		"terror",
		"swarmer",
		"xenomorph",
		"vox_raider",
		"common",
	)

/datum/mind_panel/New(datum/mind/target)
	. = ..()
	if(!target)
		qdel(src)
		return
	mind_ref = WEAKREF(target)

/datum/mind_panel/Destroy()
	mind_ref = null
	if(selected_section)
		selected_section = null
	. = ..()

/// Resolves the mind shown by this panel, or null when it has been deleted.
/datum/mind_panel/proc/resolve_mind() as /datum/mind
	RETURN_TYPE(/datum/mind)
	return mind_ref?.resolve()

/// Opens the panel for an administrator. The round mode must already exist.
/proc/open_mind_panel(mob/user, datum/mind/target)
	if(!SSticker || !SSticker.mode)
		tgui_alert(user, "Not before round-start!", "Alert")
		return FALSE
	if(!target)
		return FALSE
	var/datum/mind_panel/panel = new(target)
	panel.ui_interact(user)
	return TRUE

/datum/mind_panel/ui_state(mob/user)
	return ADMIN_STATE(R_ADMIN|R_MOD)

/datum/mind_panel/ui_status(mob/user, datum/ui_state/state)
	if(!resolve_mind())
		return UI_CLOSE
	return ..()

/datum/mind_panel/ui_interact(mob/user, datum/tgui/ui)
	if(!resolve_mind())
		SStgui.close_uis(src)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MindPanel", "Mind Panel")
		ui.open()

/datum/mind_panel/ui_data(mob/user)
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		return list()

	var/list/sections = get_available_sections()
	var/selected = ensure_selected_section(sections)
	var/list/data = list(
		"mind" = list(
			"name" = mind.name,
			"real_name" = mind.current?.real_name,
			"key" = mind.key,
			"active" = mind.active,
			"assigned_role" = mind.assigned_role,
			"special_role" = mind.special_role,
		),
		"sections" = sections,
		"selected" = selected,
		"section" = selected ? build_section(selected, user) : list(),
		"memory" = mind.memory,
		"objectives" = build_objectives(),
		"uplink" = build_uplink(user),
		"critical_items" = build_critical_items(),
	)
	return data

/datum/mind_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/datum/mind/mind = resolve_mind()
	if(!mind)
		SStgui.close_uis(src)
		return TRUE
	if(!(action in allowed_actions))
		return TRUE

	if(action == "select_section")
		var/section = params["value"]
		if(!istext(section))
			return TRUE
		for(var/list/section_data as anything in get_available_sections())
			if(section_data["id"] == section)
				selected_section = section
				break
		return TRUE

	var/list/href_list = list()
	if(!isnull(params["value"]))
		var/value = params["value"]
		if(!istext(value) && !isnum(value))
			return TRUE
		href_list[action] = value
	else
		href_list[action] = 1
	// Contracts are addressed by UID in addition to the sub-action. No other
	// action accepts extra fields.
	if(action == "contractor" && istext(params["cuid"]))
		href_list["cuid"] = params["cuid"]
	mind.admin_panel_action(href_list, ui.user)
	return TRUE

/// Returns the available sections in display order, without their contents.
/datum/mind_panel/proc/get_available_sections()
	. = list()
	for(var/list/definition as anything in get_section_definitions())
		if(!call(src, definition["available"])())
			continue
		. += list(list(
			"id" = definition["id"],
			"title" = definition["title"],
			"active" = definition["active"] ? call(src, definition["active"])() : FALSE,
		))

	var/mode_tag = SSticker.mode?.config_tag
	if(!mode_tag)
		return
	return prioritize_section_priority(., mode_tag)

/// Places the sections of the current mode first, keeping the rest in order.
/datum/mind_panel/proc/prioritize_section_priority(list/sections, mode_tag)
	var/list/priority = list(mode_tag)
	switch(mode_tag)
		if("traitorchan")
			priority += list("traitor", "changeling")
		if("traitorvamp")
			priority += list("traitor", "vampire")
		if("thiefchan")
			priority += list("thief", "changeling")
		if("vampirethief")
			priority += list("vampire", "thief")
		if("traitorthiefchan")
			priority += list("traitor", "thief", "changeling")
		if("traitorthiefvamp")
			priority += list("traitor", "thief", "vampire")
	var/list/ordered = list()
	var/list/picked = list()
	for(var/id in priority)
		for(var/list/section_data as anything in sections)
			if(section_data["id"] == id)
				ordered += list(section_data)
				picked[id] = TRUE
				break
	for(var/list/section_data as anything in sections)
		if(!picked[section_data["id"]])
			ordered += list(section_data)
	return ordered

/**
 * Returns the static section definitions in display order.
 *
 * Each definition is a list with an `id`, a `title`, an `available` proc ref
 * that checks whether the section applies to the current mind, an optional
 * `active` proc ref that highlights the section when the mind holds that role,
 * and a `build` proc ref that produces the section contents.
 *
 * The list is built once and cached on the type; callers must not modify it.
 */
/datum/mind_panel/proc/get_section_definitions()
	if(section_definitions)
		return section_definitions
	section_definitions = list(
		list("id" = "implant", "title" = "Implant", "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_implant)),
		list("id" = "revolution", "title" = "Revolution", "active" = TYPE_PROC_REF(/datum/mind_panel, is_revolution_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_revolution)),
		list("id" = "cult", "title" = "Cult", "active" = TYPE_PROC_REF(/datum/mind_panel, is_cult_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_non_silicon_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_cult)),
		list("id" = "clockwork", "title" = "Clockwork", "active" = TYPE_PROC_REF(/datum/mind_panel, is_clockwork_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_non_silicon_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_clockwork)),
		list("id" = "wizard", "title" = "Wizard", "active" = TYPE_PROC_REF(/datum/mind_panel, is_wizard_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_wizard)),
		list("id" = "changeling", "title" = "Changeling", "active" = TYPE_PROC_REF(/datum/mind_panel, is_changeling_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_changeling)),
		list("id" = "vampire", "title" = "Vampire", "active" = TYPE_PROC_REF(/datum/mind_panel, is_vampire_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_vampire)),
		list("id" = "nuclear", "title" = "Nuclear", "active" = TYPE_PROC_REF(/datum/mind_panel, is_nuclear_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_nuclear)),
		list("id" = "traitor", "title" = "Traitor", "active" = TYPE_PROC_REF(/datum/mind_panel, is_traitor_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_traitor)),
		list("id" = "ninja", "title" = "Ninja", "active" = TYPE_PROC_REF(/datum/mind_panel, is_ninja_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_ninja)),
		list("id" = "thief", "title" = "Thief", "active" = TYPE_PROC_REF(/datum/mind_panel, is_thief_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_thief)),
		list("id" = "malf_ai", "title" = "Malf AI", "active" = TYPE_PROC_REF(/datum/mind_panel, is_malf_ai_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_ai_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_malf_ai)),
		list("id" = "blob", "title" = "Blob", "active" = TYPE_PROC_REF(/datum/mind_panel, is_blob_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_blob_target), "build" = TYPE_PROC_REF(/datum/mind_panel, build_blob)),
		list("id" = "shadowling", "title" = "Shadowling", "active" = TYPE_PROC_REF(/datum/mind_panel, is_shadowling_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_shadowling)),
		list("id" = "abductor", "title" = "Abductor", "active" = TYPE_PROC_REF(/datum/mind_panel, is_abductor_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_abductor)),
		list("id" = "vox_raider", "title" = "Vox Raider", "active" = TYPE_PROC_REF(/datum/mind_panel, is_vox_raider_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_vox_raider)),
		list("id" = "zombie", "title" = "Zombie", "active" = TYPE_PROC_REF(/datum/mind_panel, is_zombie_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_human_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_zombie)),
		list("id" = "devil", "title" = "Devil", "active" = TYPE_PROC_REF(/datum/mind_panel, is_devil_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_devil_target), "build" = TYPE_PROC_REF(/datum/mind_panel, build_devil)),
		list("id" = "space_dragon", "title" = "Space Dragon", "active" = TYPE_PROC_REF(/datum/mind_panel, is_space_dragon_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_space_dragon_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_space_dragon)),
		list("id" = "eventmisc", "title" = "Event", "active" = TYPE_PROC_REF(/datum/mind_panel, is_eventmisc_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_any_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_eventmisc)),
		list("id" = "terrors", "title" = "Terror Spiders", "active" = TYPE_PROC_REF(/datum/mind_panel, is_terror_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_terror_spider_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_terrors)),
		list("id" = "swarmers", "title" = "Swarmers", "active" = TYPE_PROC_REF(/datum/mind_panel, is_swarmer_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_swarmer_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_swarmers)),
		list("id" = "xenomorphs", "title" = "Xenomorphs", "active" = TYPE_PROC_REF(/datum/mind_panel, is_xenomorph_active), "available" = TYPE_PROC_REF(/datum/mind_panel, has_alien_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_xenomorphs)),
		list("id" = "silicon", "title" = "Silicon", "available" = TYPE_PROC_REF(/datum/mind_panel, has_silicon_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_silicon)),
		list("id" = "siliclock", "title" = "Clockwork Silicon", "available" = TYPE_PROC_REF(/datum/mind_panel, has_silicon_current), "build" = TYPE_PROC_REF(/datum/mind_panel, build_siliclock)),
	)
	return section_definitions

/**
 * Ensures the selected section id refers to one of the available sections.
 *
 * Keeps the current `selected_section` if it is present in `sections`;
 * otherwise falls back to the first available section, or to null when the
 * list is empty, and stores that choice on the panel.
 *
 * Arguments:
 * * sections - Available section entries returned by `get_available_sections()`.
 *
 * Returns the selected section id, or null when there are no sections.
 */
/datum/mind_panel/proc/ensure_selected_section(list/sections)
	if(!selected_section)
		selected_section = length(sections) ? sections[1]["id"] : null
		return selected_section
	for(var/list/section_data as anything in sections)
		if(section_data["id"] == selected_section)
			return selected_section
	selected_section = length(sections) ? sections[1]["id"] : null
	return selected_section

/datum/mind_panel/proc/build_section(section_id, mob/user)
	for(var/list/definition as anything in get_section_definitions())
		if(definition["id"] == section_id)
			return call(src, definition["build"])(user)
	return list()

/datum/mind_panel/proc/has_human_current()
	var/datum/mind/mind = resolve_mind()
	return ishuman(mind?.current)

/datum/mind_panel/proc/has_ai_current()
	var/datum/mind/mind = resolve_mind()
	return isAI(mind?.current)

/datum/mind_panel/proc/has_silicon_current()
	var/datum/mind/mind = resolve_mind()
	return issilicon(mind?.current)

/datum/mind_panel/proc/has_non_silicon_current()
	var/datum/mind/mind = resolve_mind()
	return !issilicon(mind?.current)

/datum/mind_panel/proc/has_any_current()
	return TRUE

/datum/mind_panel/proc/has_blob_target()
	var/datum/mind/mind = resolve_mind()
	return (isliving(mind?.current) && mind.current.can_be_blob()) || isblobovermind(mind)

/datum/mind_panel/proc/has_devil_target()
	var/datum/mind/mind = resolve_mind()
	var/static/list/devils_typecache = typecacheof(list(/mob/living/carbon/human, /mob/living/carbon/true_devil, /mob/living/silicon/robot))
	return is_type_in_typecache(mind?.current, devils_typecache)

/datum/mind_panel/proc/has_space_dragon_current()
	var/datum/mind/mind = resolve_mind()
	return istype(mind?.current, /mob/living/simple_animal/hostile/space_dragon)

/datum/mind_panel/proc/has_terror_spider_current()
	var/datum/mind/mind = resolve_mind()
	return isterrorspider(mind?.current)

/datum/mind_panel/proc/has_swarmer_current()
	var/datum/mind/mind = resolve_mind()
	return isswarmer(mind?.current)

/datum/mind_panel/proc/has_alien_current()
	var/datum/mind/mind = resolve_mind()
	return isalien(mind?.current)

/// Builds a line from pre-made parts. Empty parts are discarded by the client.
/datum/mind_panel/proc/line(list/parts)
	return list("parts" = parts)

/// Appends a line built from pre-made parts to the section's line list.
/// Wrapping in an extra list keeps `+=` from merging the associative `parts` key into the section.
/datum/mind_panel/proc/add_line(list/lines, list/parts)
	lines += list(list("parts" = parts))

/datum/mind_panel/proc/text_part(text, tone = null)
	return list("type" = "text", "text" = "[text]", "tone" = tone)

/datum/mind_panel/proc/button_part(label, action, value = null, tone = null, list/extra = null)
	var/list/params = list()
	if(extra)
		params += extra
	if(!isnull(value))
		params["value"] = value
	return list("type" = "button", "label" = "[label]", "action" = action, "params" = params, "tone" = tone)

/datum/mind_panel/proc/role_preference_part(role)
	if(is_role_pref_enabled(role))
		return text_part("Enabled in Prefs", "success")
	return text_part("Disabled in Prefs", "muted")

/// Returns TRUE if the target player has the given special role enabled in their preferences.
/datum/mind_panel/proc/is_role_pref_enabled(role)
	if(!role)
		return FALSE
	var/datum/mind/mind = resolve_mind()
	var/mob/mob_current = mind?.current
	var/list/be_special = mob_current?.client?.prefs?.be_special
	if(!islist(be_special))
		return FALSE
	return (role in be_special)
