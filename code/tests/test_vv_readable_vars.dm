/// A VV text edit's `[name]` parts only take vars the target lets VV read: a hidden config value can't be copied into a readable var.
/datum/unit_test/vv_readable_vars

/datum/unit_test/vv_readable_vars/Run()
	var/datum/config_entry/hidden_entry = config.entries_by_type[/datum/config_entry/string/feedback_login]
	TEST_ASSERT(hidden_entry, "No feedback_login config entry")
	var/list/names = vv_readable_vars(hidden_entry, "\[config_entry_value] \[name]")
	TEST_ASSERT(!("config_entry_value" in names), "A hidden config value is offered for substitution: [json_encode(names)]")
	TEST_ASSERT("name" in names, "A readable var is not offered for substitution: [json_encode(names)]")

	var/datum/vv_readable_test_target/target = new
	names = vv_readable_vars(target, "\[shown]\[hidden]\[missing]")
	// A mass edit's "Unique" mode fills names checked on one instance from every other one.
	var/filled = vv_fill_vars(target, "\[shown]-\[hidden]", list("shown", "hidden"))
	var/unlisted = vv_fill_vars(target, "\[shown]", list())
	qdel(target)
	TEST_ASSERT_EQUAL(length(names), 1, "Wrong names offered: [json_encode(names)]")
	TEST_ASSERT("shown" in names, "A readable var is not offered: [json_encode(names)]")
	TEST_ASSERT_EQUAL(filled, "1-\[hidden]", "A hidden var was filled in, or a readable one was not")
	TEST_ASSERT_EQUAL(unlisted, "\[shown]", "A var not in the list was filled in")

/// A datum whose own `can_vv_get` hides one var.
/datum/vv_readable_test_target
	/// Readable through VV.
	var/shown = 1
	/// Hidden by `can_vv_get`.
	var/hidden = 2

/datum/vv_readable_test_target/can_vv_get(var_name)
	if(var_name == NAMEOF(src, hidden))
		return FALSE
	return ..()
