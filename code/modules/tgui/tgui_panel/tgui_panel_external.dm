/**
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/* check_grep:ignore */ /client/var/datum/tgui_panel/tgui_panel

/**
 * tgui panel / chat troubleshooting verb
 */
GAME_VERB(/client, fix_tgui_panel, "Починить чат", VERB_CATEGORY_SPECIALVERBS)
	var/action
	log_tgui(src, "Started fixing.")

	nuke_chat()

	// Failed to fix
	action = alert(src, "Сработало?", "", "Да", "Нет, переключить на старый интерфейс")
	if(action == "Нет, переключить на старый интерфейс")
		winset(src, OUTPUT_SELECTOR_LEGACY_OUTPUT_SELECTOR, "left=output_legacy")
		log_tgui(src, "Failed to fix.")

/**
 * Restarts the chat panel from scratch, with the old chat shown until the panel starts.
 *
 * optional show_panel bool - TRUE to show the panel after 3 seconds even if it hasn't started, so its errors can be seen.
 * The panel shows itself once it starts, so a reload while the client is still downloading resources passes FALSE
 * and keeps the old chat, with the load messages, in view.
 */
/client/proc/nuke_chat(show_panel = TRUE)
	// Catch all solution (kick the whole thing in the pants)
	winset(src, OUTPUT_SELECTOR_LEGACY_OUTPUT_SELECTOR, "left=output_legacy")
	if(!tgui_panel || !istype(tgui_panel))
		log_tgui(src, "tgui_panel datum is missing")
		tgui_panel = new(src, "browseroutput")
	tgui_panel.initialize(force = TRUE)
	if(!show_panel)
		return
	sleep(3 SECONDS)
	// Force show the panel to see if there are any errors
	winset(src, OUTPUT_SELECTOR_LEGACY_OUTPUT_SELECTOR, "left=output_browser")

GAME_VERB(/client, refresh_tgui, "Обновить TGUI", VERB_CATEGORY_SPECIALVERBS)

	var/choice = alert(usr,
		"Используйте ЭТО ТОЛЬКО если у вас проблемы с окнами TGUI.\n\
		Это те интерфейсы, у которых в верхнем левом углу.\n\
		Иначе вы можете получить белое окно, которое закроется только после перезапуска игры!",
		"Обновить TGUI",
		"Обновить",
		"Отмена")
	if(choice != "Обновить")
		return
	var/refreshed_count = 0
	for(var/window_id in tgui_windows)
		var/datum/tgui_window/window = tgui_windows[window_id]
		if(!window.locked)
			window.acquire_lock()
			continue
		window.reinitialize()
		refreshed_count++
	to_chat(usr, span_notice("Окон TGUI обновлено — [refreshed_count].<br>Если появилось пустое окно — перезапустите игру или откройте предыдущее окно TGUI."))

