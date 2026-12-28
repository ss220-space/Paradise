/// A datum guarded the way `GENERAL_PROTECT_DATUM` guards admin verbs.
/datum/vv_protect_test_target
	/// A plain var for the edit attempts.
	var/value = 1

GENERAL_PROTECT_DATUM(/datum/vv_protect_test_target)

/// Var edits of a `GENERAL_PROTECT_DATUM` datum are refused without R_PERMISSIONS (no `usr` here, so no rights).
/datum/unit_test/vv_protect_datum

/datum/unit_test/vv_protect_datum/Run()
	var/datum/vv_protect_test_target/protected = new
	var/protected_edit_allowed = protected.vv_edit_var(NAMEOF(protected, value), 2)
	var/protected_value = protected.value
	var/protected_read_allowed = protected.can_vv_get(NAMEOF(protected, value))
	qdel(protected)
	TEST_ASSERT(!protected_edit_allowed, "An edit of a protected datum was allowed")
	TEST_ASSERT_EQUAL(protected_value, 1, "An edit of a protected datum changed the var")
	TEST_ASSERT(!protected_read_allowed, "A read of a protected datum was allowed")

	// The name is put back before the asserts, which return on failure.
	var/old_name = SSadmin_verbs.name
	var/verbs_edit_allowed = SSadmin_verbs.vv_edit_var(NAMEOF(SSadmin_verbs, name), "vv_protect_test")
	var/edited_name = SSadmin_verbs.name
	SSadmin_verbs.name = old_name
	TEST_ASSERT(!verbs_edit_allowed, "An edit of SSadmin_verbs was allowed")
	TEST_ASSERT_EQUAL(edited_name, old_name, "An edit of SSadmin_verbs changed the var")

	var/datum/vv_test_plain/plain = new
	var/plain_edit_allowed = plain.vv_edit_var(NAMEOF(plain, value), 2)
	var/plain_value = plain.value
	var/flags_edit_allowed = plain.vv_edit_var(NAMEOF(plain, datum_protecting_flags), DPF_VV_EDIT_VAR)
	var/plain_flags = plain.datum_protecting_flags
	qdel(plain)
	TEST_ASSERT(plain_edit_allowed, "An edit of an unprotected datum was refused")
	TEST_ASSERT_EQUAL(plain_value, 2, "An edit of an unprotected datum did not change the var")
	TEST_ASSERT(!flags_edit_allowed, "An edit of datum_protecting_flags was allowed")
	TEST_ASSERT_EQUAL(plain_flags, NONE, "An edit of datum_protecting_flags changed it")

/// An unprotected datum for the control edits.
/datum/vv_test_plain
	/// A plain var for the edit attempts.
	var/value = 1
