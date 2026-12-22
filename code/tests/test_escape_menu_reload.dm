/// An escape menu without a client or a browser window, which unit tests cannot create
/datum/escape_menu/unit_test_stub
	/// TRUE once hide_window() has run
	var/window_hidden = FALSE
	/// How many times the compat mode visibility was reapplied
	var/compat_applied = 0
	/// menu_open at the last reapply, since update_skin_visibility() reads it
	var/open_at_compat

/datum/escape_menu/unit_test_stub/New()
	return

/datum/escape_menu/unit_test_stub/process(seconds_per_tick)
	return PROCESS_KILL

/datum/escape_menu/unit_test_stub/send_init()
	return

/datum/escape_menu/unit_test_stub/hide_window()
	window_hidden = TRUE

/datum/escape_menu/unit_test_stub/apply_wine_compat_mode()
	compat_applied++
	open_at_compat = menu_open

/// A page reloaded while the menu is open starts closed, so "ready" must close the menu on the server and in the skin too
/datum/unit_test/escape_menu_reload/Run()
	var/datum/escape_menu/unit_test_stub/menu = new
	menu.menu_open = TRUE
	START_PROCESSING(SSescape_menu, menu)

	menu.on_message("ready")
	var/still_processing = (menu in SSescape_menu.processing)
	STOP_PROCESSING(SSescape_menu, menu)
	TEST_ASSERT(!menu.menu_open, "menu_open must be reset when the page reloads while the menu is open")
	TEST_ASSERT(!still_processing, "the menu must stop processing when the page reloads while it is open")
	TEST_ASSERT(menu.window_hidden, "the skin element must be hidden when the page reloads while the menu is open")
	TEST_ASSERT_EQUAL(menu.compat_applied, 1, "the compat mode visibility must be reapplied once after the reset")
	TEST_ASSERT(!menu.open_at_compat, "the compat mode visibility must be reapplied after menu_open is reset, not before")

	menu.window_hidden = FALSE
	menu.on_message("ready")
	TEST_ASSERT(!menu.window_hidden, "a page load with the menu closed must not touch the skin element")
	TEST_ASSERT_EQUAL(menu.compat_applied, 1, "a page load with the menu closed must not touch the visibility")

	qdel(menu)
