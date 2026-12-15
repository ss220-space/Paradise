/// A test type that declares SQL errors, created by `unit_test_restores_sql_errors`; abstract, so the runner never runs it.
/datum/unit_test/sql_error_probe
	abstract_type = /datum/unit_test/sql_error_probe
	causes_sql_errors = TRUE

/// Deleting a test that declares `causes_sql_errors` puts back the database error counters it raised; deleting one that doesn't leaves them as they are.
/datum/unit_test/unit_test_restores_sql_errors

/datum/unit_test/unit_test_restores_sql_errors/Run()
	var/errors_before = SSdbcore.total_errors
	var/failed_before = SSdbcore.failed_connections
	// Counters above zero, so a reset to zero can't pass for a restore of the saved values
	SSdbcore.total_errors += 5
	SSdbcore.failed_connections += 4
	check_restore(errors_before + 5, failed_before + 4)
	SSdbcore.total_errors = errors_before
	SSdbcore.failed_connections = failed_before

/// The checks of Run(), in their own proc so that a failed assert still lets Run() put the counters back
/datum/unit_test/unit_test_restores_sql_errors/proc/check_restore(errors_start, failed_start)
	var/datum/unit_test/sql_error_probe/probe = new
	SSdbcore.total_errors += 3
	SSdbcore.failed_connections += 2
	qdel(probe)
	TEST_ASSERT_EQUAL(SSdbcore.total_errors, errors_start, "Deleting a test with causes_sql_errors did not put back the SQL error count")
	TEST_ASSERT_EQUAL(SSdbcore.failed_connections, failed_start, "Deleting a test with causes_sql_errors did not put back the failed connection count")

	probe = new
	probe.causes_sql_errors = FALSE
	SSdbcore.total_errors += 3
	SSdbcore.failed_connections += 2
	qdel(probe)
	TEST_ASSERT_EQUAL(SSdbcore.total_errors, errors_start + 3, "Deleting a test without causes_sql_errors changed the SQL error count")
	TEST_ASSERT_EQUAL(SSdbcore.failed_connections, failed_start + 2, "Deleting a test without causes_sql_errors changed the failed connection count")
