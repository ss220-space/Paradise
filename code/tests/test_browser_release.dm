/// Checks that a browser window datum is freed once its caller drops it and leaves nothing on its user.
/datum/unit_test/browser_release

/// Returns how many listeners `target` has for COMSIG_QDELETING.
/datum/unit_test/browser_release/proc/qdeleting_listeners(datum/target)
	var/list/lookup = target._listen_lookup
	var/entry = lookup?[COMSIG_QDELETING]
	if(islist(entry))
		var/list/entry_list = entry
		return length(entry_list)
	return entry ? 1 : 0

/**
 * Opens and closes a browser for `user` the way callers do, then drops it.
 *
 * Runs in its own proc because a datum can stay alive after its var is nulled in the proc that called procs on it; once that proc returns, it is freed.
 * Returns list(the browser's text_ref, whether it resolved `user`).
 */
/datum/unit_test/browser_release/proc/open_and_drop(mob/user)
	var/datum/browser/popup = new(user, "test_browser_release", "Test")
	popup.set_content("<p>test</p>")
	popup.open()
	popup.close()
	return list(text_ref(popup), popup.get_user() == user)

// Every value is read into a local before any assert: TEST_ASSERT_EQUAL keeps its arguments in block vars, which would count as references to the user.
/datum/unit_test/browser_release/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	// The weakref datum is made once per user; take it before the baseline.
	WEAKREF(user)
	var/listeners_before = qdeleting_listeners(user)
	var/user_refs_before = refcount(user)

	var/list/dropped = open_and_drop(user)

	var/user_refs_after = refcount(user)
	var/listeners_after = qdeleting_listeners(user)
	var/resolves_user = dropped[2]
	var/datum/browser/found = locate(dropped[1])
	var/popup_alive = istype(found) && found.window_id == "test_browser_release"
	found = null

	TEST_ASSERT(user_refs_after == user_refs_before, "The browser holds a reference to its user: refcount [user_refs_before] -> [user_refs_after]")
	TEST_ASSERT(listeners_after == listeners_before, "The browser registered a deletion listener on its user: [listeners_before] -> [listeners_after]")
	TEST_ASSERT(resolves_user, "The browser does not resolve its live user")
	TEST_ASSERT(!popup_alive, "A closed browser dropped by its caller is still alive")

/// Checks that a modal alert waiting on its close timer doesn't hold its user, and does nothing once the user is deleted.
/datum/unit_test/browser_release_modal_alert

/datum/unit_test/browser_release_modal_alert/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	WEAKREF(user)
	var/user_refs_before = refcount(user)

	var/datum/browser/modal/alert/alert = new(user, "test", "Test", "Yes", "No", Timeout = 1)
	alert.open()
	var/user_refs_after = refcount(user)
	var/resolves_user = alert.get_user() == user
	TEST_ASSERT(user_refs_after == user_refs_before, "An open alert holds a reference to its user: refcount [user_refs_before] -> [user_refs_after]")
	TEST_ASSERT(resolves_user, "The alert does not resolve its live user")

	qdel(user)
	var/resolves_deleted = !isnull(alert.get_user())
	TEST_ASSERT(!resolves_deleted, "The alert resolves its deleted user")
	var/runtimes_before = GLOB.total_runtimes
	alert.opentime = world.time
	alert.Topic(null, list("src" = alert.UID(), "button" = "1"))
	TEST_ASSERT(alert.selectedbutton == 0, "An alert whose user was deleted took an answer")
	TEST_ASSERT(alert.opentime == 0, "An alert whose user was deleted kept waiting")
	alert.open()
	alert.close()
	TEST_ASSERT(GLOB.total_runtimes == runtimes_before, "An alert whose user was deleted runtimed on open or close")

/// Checks that the list and preference pickers take no answer and stop waiting once their user is deleted.
/datum/unit_test/browser_release_modal_pickers

/datum/unit_test/browser_release_modal_pickers/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/datum/browser/modal/listpicker/list_picker = new(user, "test", "Test", values = list())
	var/datum/browser/modal/preflikepicker/pref_picker = new(user, "test", "Test", settings = list("mainsettings" = list()))
	qdel(user)
	var/runtimes_before = GLOB.total_runtimes
	for(var/datum/browser/modal/picker as anything in list(list_picker, pref_picker))
		picker.opentime = world.time
		picker.Topic(null, list("src" = picker.UID(), "button" = "1"))
		TEST_ASSERT(picker.selectedbutton == 0, "A [picker.type] whose user was deleted took an answer")
		TEST_ASSERT(picker.opentime == 0, "A [picker.type] whose user was deleted kept waiting")
	TEST_ASSERT(GLOB.total_runtimes == runtimes_before, "A picker whose user was deleted runtimed in Topic()")
	QDEL_NULL(list_picker)
	QDEL_NULL(pref_picker)
