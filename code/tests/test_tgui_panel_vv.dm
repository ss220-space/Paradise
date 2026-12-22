/// A tgui window that opens nothing, so a panel can be made without a client.
/datum/tgui_window/vv_test/New()
	return

/// A tgui panel with the stand-in window.
/datum/tgui_panel/vv_test/New()
	window = new /datum/tgui_window/vv_test

/// The tgui panel's VV read check hides its protected var from viewers without R_ADMIN and keeps the base checks.
/datum/unit_test/tgui_panel_vv

/datum/unit_test/tgui_panel_vv/Run()
	var/datum/tgui_panel/vv_test/panel = new
	// Any non-null client: a check that takes the panel for the user reads its missing ckey and runtimes.
	panel.client = "tgui_panel_vv_test"
	var/protected_shown = panel.can_vv_get("telemetry_connections")
	var/plain_shown = panel.can_vv_get("broken")
	var/vars_shown = panel.can_vv_get("vars")
	panel.client = null
	// The panel keeps its window: /datum/tgui_panel/Del() runs when the panel is collected and calls the window.
	// The window isn't qdel'd, as /datum/tgui_window/Destroy() needs a client.
	qdel(panel)
	TEST_ASSERT(!protected_shown, "telemetry_connections can be read without R_ADMIN")
	TEST_ASSERT(plain_shown, "broken can't be read")
	TEST_ASSERT(!vars_shown, "vars can be read")
