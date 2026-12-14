/// Base for the tests that reload a fixture config folder; not a test itself. Puts back the globals and the shared config error list that a reload replaces.
/datum/unit_test/config_reload
	abstract_type = /datum/unit_test/config_reload
	/// The fixture this test writes and reloads
	var/datum/config_chain_fixture/fixture
	/// Copy of the shared config error list from before the test, which a reload empties
	var/list/saved_errors
	/// The overflow whitelist from before the test
	var/list/saved_overflow_whitelist
	/// The Twitch censor list from before the test
	var/list/saved_twitch_censor_list
	/// The ISP blacklist from before the test, which Load() replaces
	var/list/saved_isp_blacklist
	/// The ISP whitelist from before the test, which Load() replaces
	var/list/saved_isp_whitelist
	/// The away mission list from before the test, which Load() replaces
	var/list/saved_away_missions
	/// The respawn delay from before the test, which RESPAWN_DELAY sets as it loads
	var/saved_respawn_delay

/datum/unit_test/config_reload/New()
	. = ..()
	saved_errors = config.configuration_errors.Copy()
	saved_overflow_whitelist = GLOB.overflow_whitelist.Copy()
	saved_twitch_censor_list = GLOB.twitch_censor_list
	saved_isp_blacklist = GLOB.isp_blacklist
	saved_isp_whitelist = GLOB.isp_whitelist
	saved_away_missions = GLOB.potentialRandomZlevels
	saved_respawn_delay = GLOB.respawn_delay

/datum/unit_test/config_reload/Destroy()
	QDEL_NULL(fixture)
	var/list/errors = config.configuration_errors
	errors.Cut()
	errors += saved_errors
	GLOB.overflow_whitelist.Cut()
	GLOB.overflow_whitelist += saved_overflow_whitelist
	GLOB.twitch_censor_list = saved_twitch_censor_list
	GLOB.isp_blacklist = saved_isp_blacklist
	GLOB.isp_whitelist = saved_isp_whitelist
	GLOB.potentialRandomZlevels = saved_away_missions
	GLOB.respawn_delay = saved_respawn_delay
	return ..()

/// Writes `files` into a new fixture named `name` and loads its `conf` folder. Returns TRUE if every file was written.
/datum/unit_test/config_reload/proc/load_fixture(name, list/files)
	fixture = new(name)
	if(!fixture.write(files))
		return FALSE
	fixture.load()
	return TRUE

/// Reloads the fixture's `conf` folder and returns what reload() returned
/datum/unit_test/config_reload/proc/reload()
	return fixture.loader.reload(fixture.loader.directory)

/// A reload creates new entries: type-level hidden and locked flags come back, an `@` lock comes back from the file and goes when the file drops it. The global config keeps its entries.
/datum/unit_test/config_reload/flags

/datum/unit_test/config_reload/flags/Run()
	TEST_ASSERT(load_fixture("reload_flags", list("conf/config.txt" = list("@WIKIURL locked_wiki", "TARGET_DONATION 5"))), "Could not write the fixture")
	var/datum/config_entry/old_wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT_EQUAL(reload(), TRUE, "The reload did not finish")

	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT(wiki != old_wiki, "The reload kept the old wikiurl entry")
	TEST_ASSERT_EQUAL(wiki.config_entry_value, "locked_wiki", "wikiurl was not read again")
	TEST_ASSERT(wiki.protection & CONFIG_ENTRY_LOCKED, "The @ lock on wikiurl was lost on reload")
	var/datum/config_entry/donation = fixture.entry(/datum/config_entry/number/target_donation)
	TEST_ASSERT_EQUAL(donation.config_entry_value, 5, "target_donation was not read again")
	TEST_ASSERT(donation.protection & CONFIG_ENTRY_HIDDEN, "target_donation is not hidden after a reload")
	TEST_ASSERT(donation.protection & CONFIG_ENTRY_LOCKED, "target_donation is not locked after a reload")

	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("WIKIURL open_wiki"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The second reload did not finish")
	wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT_EQUAL(wiki.config_entry_value, "open_wiki", "wikiurl was not read again")
	TEST_ASSERT(!(wiki.protection & CONFIG_ENTRY_LOCKED), "wikiurl stayed locked after its @ was removed")

	TEST_ASSERT(config.entries["wikiurl"], "Reloading another controller removed wikiurl from the global config")
	TEST_ASSERT(config.entries_by_type[/datum/config_entry/string/wikiurl], "Reloading another controller removed wikiurl from the global config's types")

/// A reload is refused, with the entries kept, while another one runs or when the folder has no config.txt; a finished reload releases its lock.
/datum/unit_test/config_reload/refused

/datum/unit_test/config_reload/refused/Run()
	TEST_ASSERT(load_fixture("reload_refused", list("conf/config.txt" = list("WIKIURL kept"))), "Could not write the fixture")
	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)

	fixture.loader.reload_in_progress = TRUE
	var/busy_result = reload()
	fixture.loader.reload_in_progress = FALSE
	TEST_ASSERT_NULL(busy_result, "A reload during another one was not refused")
	TEST_ASSERT(fixture.entry(/datum/config_entry/string/wikiurl) == wiki, "A refused reload replaced the entries")

	TEST_ASSERT_NULL(fixture.loader.reload("[fixture.root]no_such_folder"), "A reload from a folder without config.txt was not refused")
	TEST_ASSERT(fixture.entry(/datum/config_entry/string/wikiurl) == wiki, "A reload from a folder without config.txt replaced the entries")
	TEST_ASSERT_EQUAL(wiki.config_entry_value, "kept", "A refused reload changed wikiurl")

	TEST_ASSERT_EQUAL(reload(), TRUE, "The reload did not finish")
	TEST_ASSERT(!fixture.loader.reload_in_progress, "A finished reload kept its lock")

/// Two reloads leave the overflow whitelist without duplicates, a reload reads the ISP and away mission lists from the reloaded folder, and a Twitch censor file removed before a reload empties the list.
/datum/unit_test/config_reload/lists

/datum/unit_test/config_reload/lists/Run()
	TEST_ASSERT(load_fixture("reload_lists", list(
		"conf/config.txt" = list("WIKIURL lists"),
		"conf/ofwhitelist.txt" = list("# comment", "ckeyone", "", "ckeytwo"),
		"conf/twitch_censor.txt" = list("bad=good"),
		"conf/isp_blacklist.txt" = list("Reloaded ISP"),
		"conf/away_mission_config.txt" = list("_maps/map_files/test/reloaded.dmm"),
	)), "Could not write the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The first reload did not finish")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The second reload did not finish")
	TEST_ASSERT(GLOB.overflow_whitelist ~= list("ckeyone", "ckeytwo"), "The overflow whitelist after two reloads is [json_encode(GLOB.overflow_whitelist)]")
	TEST_ASSERT_EQUAL(GLOB.twitch_censor_list?["bad"], "good", "twitch_censor.txt was not loaded")
	TEST_ASSERT_EQUAL(jointext(GLOB.isp_blacklist, "|"), "Reloaded ISP", "The ISP blacklist was not read from the reloaded folder")
	TEST_ASSERT_EQUAL(jointext(GLOB.potentialRandomZlevels || list(), "|"), "_maps/map_files/test/reloaded.dmm", "The away mission list was not read from the reloaded folder")

	fdel("[fixture.root]conf/twitch_censor.txt")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The third reload did not finish")
	TEST_ASSERT_NULL(GLOB.twitch_censor_list, "The Twitch censor list outlived its file")

/// Values of hidden entries stay out of the duplicate-setting error, the unknown-setting error for a value glued to the key, and the validation-failure log and stack trace.
/datum/unit_test/config_reload/hidden_values

/datum/unit_test/config_reload/hidden_values/Run()
	var/exception/caught
	try
		load_fixture("reload_hidden", list("conf/config.txt" = list("COMMS_PASSWORD dup_s3ntinel_one", "COMMS_PASSWORD dup_s3ntinel_two", "COMMS_PASSWORDglued_s3ntinel", "TARGET_DONATION bad_s3ntinel")))
	catch(var/exception/stack)
		caught = stack
	TEST_ASSERT(caught, "The bad target_donation value raised no stack trace")
	TEST_ASSERT(findtext(caught.name, "target_donation"), "The stack trace does not name target_donation: [caught.name]")
	TEST_ASSERT(!findtext(caught.name, "s3ntinel"), "The stack trace shows the hidden target_donation value")
	TEST_ASSERT(fixture.has_error(list("Duplicate setting for comms_password", "*hidden*")), "The duplicate comms_password was not reported with its value masked")
	TEST_ASSERT(fixture.has_error(list("Unknown setting", "comms_password*hidden*")), "A value glued to comms_password was not reported as masked")
	var/list/errors = fixture.loader.configuration_errors
	for(var/i in fixture.error_baseline + 1 to length(errors))
		TEST_ASSERT(!findtext(errors[i], "s3ntinel"), "A config error shows a hidden value")

/// A setting that changes game state outside its entry, set by the file or through VV and no longer set by the file after a reload, is reported until the file sets it again, since the reload can't undo its effect.
/datum/unit_test/config_reload/stale_settings

/datum/unit_test/config_reload/stale_settings/Run()
	TEST_ASSERT(load_fixture("reload_stale", list("conf/config.txt" = list("WIKIURL stale", "RESPAWN_DELAY 20"))), "Could not write the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The first reload did not finish")
	TEST_ASSERT_EQUAL(length(fixture.loader.reload_stale_settings), 0, "A setting still in the file was reported: [json_encode(fixture.loader.reload_stale_settings)]")
	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("FORUMURL stale"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The second reload did not finish")
	TEST_ASSERT(fixture.loader.reload_stale_settings ~= list("respawn_delay"), "Stale settings after removing RESPAWN_DELAY and WIKIURL: [json_encode(fixture.loader.reload_stale_settings)]")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The third reload did not finish")
	TEST_ASSERT(fixture.loader.reload_stale_settings ~= list("respawn_delay"), "A stale setting was dropped by the next reload: [json_encode(fixture.loader.reload_stale_settings)]")
	var/datum/config_entry/guest_ban = fixture.loader.entries["guest_ban"]
	guest_ban.datum_flags |= DF_VAR_EDITED
	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("FORUMURL stale", "RESPAWN_DELAY 20"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The fourth reload did not finish")
	TEST_ASSERT(fixture.loader.reload_stale_settings ~= list("guest_ban"), "Stale settings after restoring RESPAWN_DELAY and a VV edit of GUEST_BAN: [json_encode(fixture.loader.reload_stale_settings)]")

/// A config controller whose Load() stops before loading anything, as a runtime error right after the wipe would
/datum/controller/configuration/load_stops_early

/datum/controller/configuration/load_stops_early/Load(_directory)
	return FALSE

/// A reload whose load stops after the wipe recreates every entry with its default, keeps the running values of restart-only entries and releases its lock.
/datum/unit_test/config_reload/recovers_after_failed_load

/datum/unit_test/config_reload/recovers_after_failed_load/Run()
	TEST_ASSERT(load_fixture("reload_recover", list("conf/config.txt" = list("WIKIURL recover"))), "Could not write the fixture")
	var/datum/controller/configuration/load_stops_early/stopping = new
	stopping.configuration_errors ||= list()
	stopping.directory = fixture.loader.directory
	stopping.InitEntries()
	var/datum/config_entry/old_ban_legacy = stopping.entries["ban_legacy_system"]
	old_ban_legacy.config_entry_value = TRUE
	fixture.loader.entries = null
	fixture.loader.entries_by_type = null
	fixture.loader = stopping

	TEST_ASSERT_EQUAL(reload(), FALSE, "A reload whose load stopped early reported success")
	TEST_ASSERT(!stopping.reload_in_progress, "A reload whose load stopped early kept its lock")
	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT_NOTNULL(wiki, "No wikiurl entry after a reload whose load stopped early")
	TEST_ASSERT_EQUAL(wiki.config_entry_value, wiki.default, "wikiurl did not fall back to its default")
	var/datum/config_entry/ban_legacy = stopping.entries["ban_legacy_system"]
	TEST_ASSERT(ban_legacy != old_ban_legacy, "The reload kept the old ban_legacy_system entry")
	TEST_ASSERT_EQUAL(ban_legacy.config_entry_value, TRUE, "A reload whose load stopped early dropped the running ban_legacy_system value")

/// Restart-only settings keep their running values through a reload, runtime fallbacks included; a changed file value is listed by name for after a restart, and other settings reload.
/datum/unit_test/config_reload/restart_only

/datum/unit_test/config_reload/restart_only/Run()
	TEST_ASSERT(load_fixture("reload_restart_only", list("conf/config.txt" = list("SQL_ENABLED", "FEEDBACK_PASSWORD old_s3ntinel", "TTS_TOKEN_SILERO old_t0ken", "TTS_URL_SILERO http://old.invalid", "WIKIURL old"))), "Could not write the fixture")
	var/datum/config_entry/sql_enabled = fixture.loader.entries["sql_enabled"]
	sql_enabled.config_entry_value = FALSE
	var/datum/config_entry/ban_legacy = fixture.loader.entries["ban_legacy_system"]
	ban_legacy.config_entry_value = TRUE
	var/datum/config_entry/admin_legacy = fixture.loader.entries["admin_legacy_system"]
	admin_legacy.config_entry_value = TRUE

	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("SQL_ENABLED", "FEEDBACK_PASSWORD new_s3ntinel", "TTS_TOKEN_SILERO new_t0ken", "TTS_URL_SILERO http://new.invalid", "WIKIURL new"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The reload did not finish")
	sql_enabled = fixture.loader.entries["sql_enabled"]
	TEST_ASSERT_EQUAL(sql_enabled.config_entry_value, FALSE, "The reload turned SQL back on after a runtime fallback turned it off")
	ban_legacy = fixture.loader.entries["ban_legacy_system"]
	TEST_ASSERT_EQUAL(ban_legacy.config_entry_value, TRUE, "The reload turned legacy bans off after a runtime fallback turned them on")
	admin_legacy = fixture.loader.entries["admin_legacy_system"]
	TEST_ASSERT_EQUAL(admin_legacy.config_entry_value, TRUE, "The reload turned legacy admins off after a runtime fallback turned them on")
	var/datum/config_entry/password = fixture.loader.entries["feedback_password"]
	TEST_ASSERT_EQUAL(password.config_entry_value, "old_s3ntinel", "The reload changed the running database password")
	var/datum/config_entry/tts_token = fixture.loader.entries["tts_token_silero"]
	TEST_ASSERT_EQUAL(tts_token.config_entry_value, "old_t0ken", "The reload changed the running TTS token, which requests in flight still carry")
	var/datum/config_entry/tts_url = fixture.loader.entries["tts_url_silero"]
	TEST_ASSERT_EQUAL(tts_url.config_entry_value, "http://old.invalid", "The reload changed the TTS URL, so the running token would go to another provider")
	var/datum/config_entry/wiki = fixture.loader.entries["wikiurl"]
	TEST_ASSERT_EQUAL(wiki.config_entry_value, "new", "wikiurl, not restart-only, was not reloaded")
	var/list/pending = fixture.loader.reload_restart_pending
	TEST_ASSERT_EQUAL(length(pending), 6, "Pending after the reload: [json_encode(pending)]")
	TEST_ASSERT(("sql_enabled" in pending) && ("ban_legacy_system" in pending) && ("admin_legacy_system" in pending) && ("feedback_password" in pending) && ("tts_token_silero" in pending) && ("tts_url_silero" in pending), "Pending after the reload: [json_encode(pending)]")
	TEST_ASSERT(!findtext(json_encode(pending), "s3ntinel") && !findtext(json_encode(pending), "t0ken") && !findtext(json_encode(pending), ".invalid"), "The pending list shows a hidden value")

	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("BAN_LEGACY_SYSTEM", "ADMIN_LEGACY_SYSTEM", "FEEDBACK_PASSWORD old_s3ntinel", "TTS_TOKEN_SILERO old_t0ken", "TTS_URL_SILERO http://old.invalid", "WIKIURL new"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The second reload did not finish")
	TEST_ASSERT_EQUAL(length(fixture.loader.reload_restart_pending), 0, "Settings whose file value matches the running one were listed: [json_encode(fixture.loader.reload_restart_pending)]")

/// Settings read only at startup keep their running values through a reload: TTS on or off, which SStts and the lobby must agree on, and hub visibility, which admins toggle for the round.
/datum/unit_test/config_reload/restart_only_startup_reads

/datum/unit_test/config_reload/restart_only_startup_reads/Run()
	TEST_ASSERT(load_fixture("reload_startup_reads", list("conf/config.txt" = list("TTS_ENABLED", "HUB 0"))), "Could not write the fixture")
	TEST_ASSERT(fixture.write(list("conf/config.txt" = list("HUB"))), "Could not rewrite the fixture")
	TEST_ASSERT_EQUAL(reload(), TRUE, "The reload did not finish")
	var/datum/config_entry/tts_enabled = fixture.loader.entries["tts_enabled"]
	TEST_ASSERT_EQUAL(tts_enabled.config_entry_value, TRUE, "The reload turned TTS off while SStts keeps the value it read at startup")
	var/datum/config_entry/hub = fixture.loader.entries["hub"]
	TEST_ASSERT_EQUAL(hub.config_entry_value, FALSE, "The reload turned the hub on while the visibility set at startup stays")
	var/list/pending = fixture.loader.reload_restart_pending
	TEST_ASSERT_EQUAL(length(pending), 2, "Pending after the reload: [json_encode(pending)]")
	TEST_ASSERT(("tts_enabled" in pending) && ("hub" in pending), "Pending after the reload: [json_encode(pending)]")

/// A config controller that records, as LoadModes() starts, the ban_legacy_system value that the lists and Master.OnConfigLoad() after it would see
/datum/controller/configuration/records_load_modes
	/// The ban_legacy_system value when LoadModes() was called
	var/ban_legacy_in_load_modes

/datum/controller/configuration/records_load_modes/LoadModes()
	var/datum/config_entry/ban_legacy = entries["ban_legacy_system"]
	ban_legacy_in_load_modes = ban_legacy.config_entry_value
	return ..()

/// The running values of restart-only entries are back before LoadModes(), the lists and Master.OnConfigLoad() run, so nothing loaded after the files sees the file's value.
/datum/unit_test/config_reload/restart_only_before_dependents

/datum/unit_test/config_reload/restart_only_before_dependents/Run()
	TEST_ASSERT(load_fixture("reload_restart_order", list("conf/config.txt" = list("WIKIURL order"))), "Could not write the fixture")
	var/datum/controller/configuration/records_load_modes/recording = new
	recording.configuration_errors ||= list()
	recording.directory = fixture.loader.directory
	recording.InitEntries()
	var/datum/config_entry/ban_legacy = recording.entries["ban_legacy_system"]
	ban_legacy.config_entry_value = TRUE
	fixture.loader.entries = null
	fixture.loader.entries_by_type = null
	fixture.loader = recording

	TEST_ASSERT_EQUAL(reload(), TRUE, "The reload did not finish")
	TEST_ASSERT_EQUAL(recording.ban_legacy_in_load_modes, TRUE, "LoadModes() saw the file's ban_legacy_system value instead of the running one")
