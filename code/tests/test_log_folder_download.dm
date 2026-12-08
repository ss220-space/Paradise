/datum/unit_test/log_folder_download/Run()
	var/old_forbid = CONFIG_GET(flag/forbid_log_download)

	CONFIG_SET(flag/forbid_log_download, FALSE)
	TEST_ASSERT_NULL(log_folder_download_denial(0), "an empty folder must be allowed")
	TEST_ASSERT_NULL(log_folder_download_denial(BROWSE_FOLDER_DOWNLOAD_MAX_FILES), "a folder at the limit must be allowed")
	TEST_ASSERT_NOTNULL(log_folder_download_denial(BROWSE_FOLDER_DOWNLOAD_MAX_FILES + 1), "a folder over the limit must be refused")

	CONFIG_SET(flag/forbid_log_download, TRUE)
	var/denial_when_forbidden = log_folder_download_denial(1)
	CONFIG_SET(flag/forbid_log_download, old_forbid)
	TEST_ASSERT_NOTNULL(denial_when_forbidden, "the config flag must refuse any folder")
