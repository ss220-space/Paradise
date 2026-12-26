/// Reads of a level MILLA doesn't have give breathable air and raise one runtime for all of them, and none once MILLA has crashed.
/// MILLA reports at most once a minute, so a failed read in a test soon after this one is not reported.
/datum/unit_test/milla_read_failure
	/// The number of levels before the test, or null when it added none.
	var/old_maxz

/datum/unit_test/milla_read_failure/Destroy()
	if(!isnull(old_maxz))
		world.maxz = old_maxz
	return ..()

/datum/unit_test/milla_read_failure/Run()
	old_maxz = world.maxz
	// Without milla_init_z(), so MILLA has no such level.
	world.maxz++
	var/turf/tile = locate(1, 1, world.maxz)

	var/errors_before = length(GLOB.error_cache.errors)
	var/list/milla_tile
	for(var/i in 1 to 3)
		milla_tile = new /list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, milla_tile)
	var/old_flags = SSair.ss_flags
	SSair.ss_flags |= SS_NO_FIRE
	milla_read_failed(tile, "read after a crash", 1)
	SSair.ss_flags = old_flags

	var/reports = 0
	var/reports_after_crash = 0
	for(var/i in errors_before + 1 to length(GLOB.error_cache.errors))
		var/datum/error_viewer/error_entry/entry = GLOB.error_cache.errors[i]
		if(findtext(entry.exc?.name, "MILLA has no level [world.maxz]. Failed reads since the last report: 1."))
			reports++
		else if(findtext(entry.exc?.name, "read after a crash"))
			reports_after_crash++
	// The expected runtime must not fail the test run. Any other one still does.
	GLOB.total_runtimes -= reports

	TEST_ASSERT_EQUAL(milla_tile[MILLA_INDEX_OXYGEN], 20, "Oxygen of a tile that MILLA can't read")
	TEST_ASSERT_EQUAL(milla_tile[MILLA_INDEX_NITROGEN], 80, "Nitrogen of a tile that MILLA can't read")
	TEST_ASSERT_EQUAL(reports, 1, "Reports of three failed reads with their reason and count")
	TEST_ASSERT_EQUAL(reports_after_crash, 0, "Reports of a failed read after a MILLA crash")
