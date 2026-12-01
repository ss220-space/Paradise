/// Stands in for a `/client`, which unit tests cannot create.
/datum/client_standin
	var/prefs
	var/tgui_panel
	var/tgui_say
	var/view_size
	var/list/tgui_windows = list()

/// Has the vars through which the client's datums point back at it.
/datum/client_holder_standin
	var/parent
	var/client
	var/chief

/// `release_client_holders()` must leave no reference to the client in its own datums, so `del` has nothing to search for.
/datum/unit_test/hard_delete_client_refs/Run()
	var/datum/client_standin/owner = new
	var/baseline = refcount(owner)

	var/datum/client_holder_standin/prefs = new
	prefs.parent = owner
	owner.prefs = prefs
	var/datum/client_holder_standin/panel = new
	panel.client = owner
	owner.tgui_panel = panel
	var/datum/client_holder_standin/say = new
	say.client = owner
	owner.tgui_say = say
	var/datum/client_holder_standin/view = new
	view.chief = owner
	owner.view_size = view
	var/datum/tgui_window/window = new(owner, "unit_test_window")
	window.subscriber_object = owner

	TEST_ASSERT_EQUAL(refcount(owner), baseline + 6, "the stand-in holders should add six references")
	release_client_holders(owner)
	TEST_ASSERT_EQUAL(refcount(owner), baseline, "references to the client left after release_client_holders()")
	TEST_ASSERT_EQUAL(owner.tgui_windows["unit_test_window"], window, "the client's own window list must stay as it was")

	// Holders that already point at another client (the same ckey reconnected) must keep pointing at it.
	var/datum/client_standin/other = new
	prefs.parent = other
	panel.client = other
	say.client = other
	view.chief = other
	window.client = other
	window.subscriber_object = other
	release_client_holders(owner)
	TEST_ASSERT_EQUAL(prefs.parent, other, "prefs.parent of another client was cleared")
	TEST_ASSERT_EQUAL(panel.client, other, "tgui_panel.client of another client was cleared")
	TEST_ASSERT_EQUAL(say.client, other, "tgui_say.client of another client was cleared")
	TEST_ASSERT_EQUAL(view.chief, other, "view_size.chief of another client was cleared")
	TEST_ASSERT_EQUAL(window.client, other, "tgui_window.client of another client was cleared")
	TEST_ASSERT_EQUAL(window.subscriber_object, other, "tgui_window.subscriber_object of another client was cleared")
