/// SSdonations refuses a var edit without R_PERMISSIONS (no `usr` here) and logs the refused value html-encoded.
/datum/unit_test/donations_vv_edit

/datum/unit_test/donations_vv_edit/Run()
	var/old_text = SSdonations.donations_text
	var/log_length = length(GLOB.admin_log)
	var/accepted = SSdonations.vv_edit_var(NAMEOF(SSdonations, donations_text), "<b>donations_vv_edit</b>")
	var/edited_text = SSdonations.donations_text
	// The text and the log are put back before the asserts, which return on failure.
	SSdonations.donations_text = old_text
	var/list/new_entries = GLOB.admin_log.Copy(log_length + 1)
	GLOB.admin_log.Cut(log_length + 1)
	TEST_ASSERT(!accepted, "A donations_text edit was accepted without R_PERMISSIONS")
	TEST_ASSERT_EQUAL(edited_text, old_text, "A refused edit changed donations_text")
	TEST_ASSERT_EQUAL(length(new_entries), 1, "The refusal was not logged once: [length(new_entries)] entries")
	TEST_ASSERT(findtext(new_entries[1], "&lt;b&gt;donations_vv_edit"), "The refused value was not html-encoded: [html_encode(new_entries[1])]")
