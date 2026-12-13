// Game test to check SQL version has been updated properly.,
/datum/unit_test/sql_version/Run()
	if(CONFIG_GET(number/db_version) != SQL_VERSION)
		TEST_FAIL("SQL version error: Game is running V[SQL_VERSION] but config is V[CONFIG_GET(number/db_version)]. Update DB_VERSION in config/dbconfig.txt.")

	if(SSdbcore.total_errors > 0)
		TEST_FAIL("SQL errors occured on startup. Please fix them.")

