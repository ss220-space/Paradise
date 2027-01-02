
/// Stores an instance of [/datum/ui_module/ghost_hud_panel] so that ghosts can use this to open their HUD panel.
GLOBAL_DATUM_INIT(ghost_hud_panel, /datum/ui_module/ghost_hud_panel, new)

/**
 * # Ghost HUD panel
 *
 * Allows ghosts to view a TGUI window which contains toggles for all HUD types available to them.
 */
/datum/ui_module/ghost_hud_panel
	name = "Ghost HUD Panel"
	/// Associative list to get the appropriate hud type based on the string passed from TGUI.
	var/list/hud_type_lookup = list(
		"medical" = DATA_HUD_MEDICAL_ADVANCED,
		"security" = DATA_HUD_SECURITY_ADVANCED,
		"diagnostic" = DATA_HUD_DIAGNOSTIC,
		"hydroponic" = DATA_HUD_HYDROPONIC,
		"pressure" = DATA_HUD_PRESSURE,
	)

/datum/ui_module/ghost_hud_panel/ui_state(mob/user)
	return GLOB.observer_state

/datum/ui_module/ghost_hud_panel/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GhostHudPanel", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/ui_module/ghost_hud_panel/ui_data(mob/dead/observer/ghost)
	var/list/data = list()
	for(var/hud in hud_type_lookup)
		data[hud] = (hud_type_lookup[hud] in ghost.data_hud_seen)
	data["ahud"] = ghost.antagHUD
	return data

/datum/ui_module/ghost_hud_panel/ui_act(action, list/params)
	if(..())
		return

	var/mob/dead/observer/ghost = usr
	. = TRUE

	switch(action)
		if("hud_on")
			var/hud_type = hud_type_lookup[params["hud_type"]]
			ghost.show_me_the_hud(hud_type)

		if("hud_off")
			var/hud_type = hud_type_lookup[params["hud_type"]]
			ghost.remove_the_hud(hud_type)

		if("ahud_on")
			if(!check_rights(R_ADMIN | R_MOD | R_MENTOR, FALSE))
				to_chat(ghost, span_warning("У вас недостаточно прав для использования этой функции."), confidential = FALSE)
				return FALSE
			if(!CONFIG_GET(flag/allow_antag_hud) && !ghost.client.holder)
				to_chat(ghost, span_warning("Администраторы отключили это для данного раунда."), confidential = FALSE)
				return FALSE

			var/datum/persistent_client/persistent = ghost.client?.persistent_client
			if(!persistent)
				return FALSE
			// Check if this is the first time they're turning on Antag HUD.
			if(check_rights(R_MENTOR, FALSE) && !check_rights(R_ADMIN | R_MOD, FALSE) && !persistent.antaghud_enabled && CONFIG_GET(flag/antag_hud_restricted))
				var/response = tgui_alert(ghost, "Если вы включите эту функцию, вы не сможете принять участие в раунде.", "Вы уверены, что хотите включить антаг HUD?", list("Да", "Нет"))
				if(response != "Да")
					return FALSE

				persistent.antaghud_enabled = TRUE
				persistent.respawn_eligible = FALSE

				ghost.can_reenter_corpse = FALSE
				ghost.remove_from_respawnable_list()

			ghost.antagHUD = TRUE
			for(var/hud_key, hud_type in GLOB.huds)
				astype(hud_type, /datum/atom_hud/antag)?.show_to(ghost)

		if("ahud_off")
			ghost.antagHUD = FALSE
			for(var/hud_key, hud_type in GLOB.huds)
				astype(hud_type, /datum/atom_hud/antag)?.hide_from(ghost)
