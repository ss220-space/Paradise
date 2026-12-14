// Game test to check SQL version has been updated properly.,
/datum/unit_test/sql_version/Run()
	if(CONFIG_GET(number/db_version) != SQL_VERSION)
		TEST_FAIL("SQL version error: Game is running V[SQL_VERSION] but config is V[CONFIG_GET(number/db_version)]. Update DB_VERSION in config/dbconfig.txt.")

	// The msk unit-test pool runs without a database; CI starts MySQL, so a server that failed to reach it would skip every query unseen.
	if(world.GetConfig("env", "GITHUB_ACTIONS") == "true" && !SSdbcore.IsConnected())
		TEST_FAIL("The database is not connected on CI: SQL_ENABLED is off, the connection failed or the schema did not validate. See the dbcore log above.")

	if(SSdbcore.total_errors > 0)
		TEST_FAIL("SQL errors occured on startup. Please fix them.")

