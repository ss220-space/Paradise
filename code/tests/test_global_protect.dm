// GLOBAL_PROTECT expands to nothing in TESTING builds.
#ifndef TESTING
/// Globals passed to GLOBAL_PROTECT can't be read or edited through VV.
/datum/unit_test/global_protect

/datum/unit_test/global_protect/Run()
	for(var/var_name in list("href_token", "shutdown_shell_command", "log_directory", "admin_datums"))
		TEST_ASSERT(GLOB.gvars_datum_protected_varlist[var_name], "[var_name] is not in the protected list")
		TEST_ASSERT(!GLOB.can_vv_get(var_name), "[var_name] can be read through VV")

	// The command is put back before the asserts, which return on failure.
	var/old_command = GLOB.shutdown_shell_command
	var/edit_allowed = GLOB.vv_edit_var(NAMEOF(GLOB, shutdown_shell_command), "global_protect_test")
	var/edited_command = GLOB.shutdown_shell_command
	GLOB.shutdown_shell_command = old_command
	TEST_ASSERT(!edit_allowed, "shutdown_shell_command can be edited through VV")
	TEST_ASSERT_EQUAL(edited_command, old_command, "A refused edit changed shutdown_shell_command")

	TEST_ASSERT(GLOB.can_vv_get("master_mode"), "An unprotected global can't be read through VV")
#endif
