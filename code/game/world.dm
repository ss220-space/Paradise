GLOBAL_LIST_INIT(map_transition_config, MAP_TRANSITION_CONFIG)

#ifdef TEST_RUNNER
GLOBAL_DATUM(test_runner, /datum/test_runner)
#endif

/world/New()
#ifdef USE_BYOND_TRACY
	#warn USE_BYOND_TRACY is enabled
	prof_init()
#endif
	// IMPORTANT
	// If you do any SQL operations inside this proc, they must ***NOT*** be ran async. Otherwise players can join mid query
	// This is BAD.

	//temporary file used to record errors with loading config and the database, moved to log directory once logging is set up
	GLOB.config_error_log = GLOB.world_game_log = GLOB.world_runtime_log = GLOB.sql_log = "data/logs/config_error.log"

	// Proc to enable the extools debugger, which allows breakpoints, live var checking, and many other useful tools
	// The DLL is injected into the env by visual studio code. If not running VSCode, the proc will not call the initialization
	var/debug_server = world.GetConfig("env", "AUXTOOLS_DEBUG_DLL")
	if(debug_server)
		CALL_EXT(debug_server, "auxtools_init")()
		enable_debugging()

	load_configuration()
	// Right off the bat, load up the DB
	SSdbcore.CheckSchemaVersion() // This doesnt just check the schema version, it also connects to the db! This needs to happen super early! I cannot stress this enough!
	SSdbcore.SetRoundID() // Set the round ID here
	load_poll_data()

	#ifdef MULTIINSTANCE
	SSinstancing.seed_data() // Set us up in the DB
	#endif

	// Setup all log paths and stamp them with startups, including round IDs
	SetupLogs()

	// This needs to happen early, otherwise people can get a null species, nuking their character
	makeDatumRefLists()

	TgsNew(new /datum/tgs_event_handler/impl, TGS_SECURITY_TRUSTED) // creates a new TGS object
	log_world("World loaded at [time_stamp()]")
	log_world("[length(GLOB.vars) - length(GLOB.gvars_datum_in_built_vars)] global variables")
	GLOB.revision_info.log_info()
	load_admins(run_async=FALSE) // This better happen early on.

	#ifdef TEST_RUNNER
	log_world("Test runner enabled.")
	#endif

	if(byond_version < MIN_COMPILER_VERSION || byond_build < MIN_COMPILER_BUILD)
		log_world("Your server's byond version does not meet the recommended requirements for this code. Please update BYOND")

	apply_config_to_world()

	GLOB.timezoneOffset = timezone * 36000

	startup_procs() // Call procs that need to occur on startup (Generate lists, load MOTD, etc)

	src.update_status()

	GLOB.space_manager.initialize() //Before the MC starts up

	. = ..()

	Master.Initialize(10, FALSE, TRUE)

	RunUnattendedFunctions()

	return

/// Runs after the call to Master.Initialize, but before the delay kicks in. Used to turn the world execution into some single function then exit
/world/proc/RunUnattendedFunctions()
	#ifdef TEST_RUNNER
	GLOB.test_runner = new
	GLOB.test_runner.Start()
	#endif

	#ifdef PERFORMANCE_TESTS
	queue_performance_tests()
	#endif
	return

// This is basically a replacement for hook/startup. Please dont shove random bullshit here
// If it doesnt need to happen IMMEDIATELY on world load, make a subsystem for it
/world/proc/startup_procs()
	LoadBans() // Load up who is banned and who isnt. DONT PUT THIS IN A SUBSYSTEM IT WILL TAKE TOO LONG TO BE CALLED
	jobban_loadbanfile() // Load up jobbans. Again, DO NOT PUT THIS IN A SUBSYSTEM IT WILL TAKE TOO LONG TO BE CALLED
	load_motd() // Loads up the MOTD (Welcome message players see when joining the server)
	load_mode() // Loads up the gamemode

/// List of all world topic spam prevention handlers. See code/modules/world_topic/_spam_prevention_handler.dm
GLOBAL_LIST_EMPTY(world_topic_spam_prevention_handlers)
/// List of all world topic handler datums. Populated inside makeDatumRefLists()
GLOBAL_LIST_EMPTY(world_topic_handlers)

/world/Tick()
	if(REPLAY_RECORDING && SSreplays.recorded_at != world.time)
		SSreplays.record_tick()

/world/Topic(T, addr, master, key)
	TGS_TOPIC
	var/list/input = params2list(T)
	var/logged_query = T
	if(input["key"])
		var/list/logged_input = input.Copy()
		logged_input["key"] = "SECRET"
		logged_query = list2params(logged_input)
	log_misc("WORLD/TOPIC: \"[logged_query]\", from:[addr], master:[master], key:[key == CONFIG_GET(string/comms_password) ? "*secret*" : key]")

	// Handle spam prevention
	if(!(addr in CONFIG_GET(str_list/topic_filtering_whitelist)))
		if(!GLOB.world_topic_spam_prevention_handlers[addr])
			GLOB.world_topic_spam_prevention_handlers[addr] = new /datum/world_topic_spam_prevention_handler(addr)

		var/datum/world_topic_spam_prevention_handler/sph = GLOB.world_topic_spam_prevention_handlers[addr]

		// Lock the user out and cancel their topic if needed
		if(sph.check_lockout())
			return

	var/datum/world_topic_handler/wth

	for(var/H in GLOB.world_topic_handlers)
		if(H in input)
			wth = GLOB.world_topic_handlers[H]
			break

	if(!wth)
		return

	// If we are here, the handler exists, so it needs to be invoked
	wth = new wth()
	return wth.invoke(input, addr)

/world/Reboot(reason, fast_track = FALSE)
	//special reboot, do none of the normal stuff
	if((reason == 1) || fast_track) // Do NOT change this to if(reason). You WILL break the entirety of world rebooting
		log_debug("Hard reboot initiated")
		if(usr)
			if(!check_rights(R_SERVER))
				log_and_message_admins("attempted to restart the server via the Profiler, without access.")
				return
			log_and_message_admins("has requested an immediate world restart via client side debugging tools")
			to_chat(world, span_boldannounceooc("Rebooting world immediately due to host request"), confidential = FALSE)

		// The fast path skips Master.Shutdown(), and the recorder's library must let go of the engine before the world goes
		SSreplays?.Shutdown()

		// Now handle a reboot
		if(config && CONFIG_GET(flag/shutdown_on_reboot))
			if(CONFIG_GET(flag/kill_on_shutdown))
				world.KillImmediately()
				return

			rustlib_clear_uuid_storage()
			rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
			sleep(0)
			if(GLOB.shutdown_shell_command)
				shell(GLOB.shutdown_shell_command)
			del(world)
			TgsEndProcess() // We want to shutdown on reboot. That means kill our TGS process "gracefully", instead of the watchdog crying
			return
		else
			rustlib_clear_uuid_storage()
			rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
			TgsReboot() // Tell TGS we did a reboot
			return ..(1)

	// If we got here, we are in a "normal" reboot
	log_debug("Dumping overlay manager stats...")
	GLOB.overlay_manager.dump_stats()
	log_debug("Shutting down Master...")
	Master.Shutdown() // Shutdown subsystems

	// If we were running unit tests, finish that run
	#ifdef TEST_RUNNER
	GLOB.test_runner.Finalize()
	return
	#endif

	// If we had an update or pending TM, set a 60 second timeout
	if(GLOB.pending_server_update)
		to_chat(world, span_boldannounceooc("Reboot will take a little longer, due to pending updates."), confidential = FALSE)

	log_debug("Shutting down...")
	// And begin the real shutdown
	if(config && CONFIG_GET(flag/shutdown_on_reboot))
		if(CONFIG_GET(flag/kill_on_shutdown))
			world.KillImmediately()
			return

		rustlib_clear_uuid_storage()
		rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
		sleep(0)
		if(GLOB.shutdown_shell_command)
			shell(GLOB.shutdown_shell_command)
		rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
		del(world)
		TgsEndProcess() // We want to shutdown on reboot. That means kill our TGS process "gracefully", instead of the watchdog crying
		return
	else
		rustlib_clear_uuid_storage()
		rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
		TgsReboot() // We did a normal reboot. Tell TGS we did a normal reboot.
		..(0)

/**
 * Sets the round's master mode: the one an admin saved in-game, else the `DEFAULT_GAME_MODE` config entry, else `extended`.
 * A saved or configured mode that is no loaded mode's tag, `secret` or `random` is logged and skipped.
 *
 * Arguments:
 * * saved_path - the file `save_mode()` writes to
 */
/world/proc/load_mode(saved_path = SAVED_GAME_MODE_FILE)
	var/list/lines = world.file2list(saved_path)
	var/saved_mode = length(lines) ? lowertext(trim(lines[1])) : null
	if(saved_mode)
		if(config.is_master_mode(saved_mode))
			GLOB.master_mode = saved_mode
			add_game_logs("Saved mode is '[saved_mode]'")
			return
		log_config("Ignoring the unknown game mode '[saved_mode]' saved in [saved_path]")
	var/default_mode = CONFIG_GET(string/default_game_mode)
	if(config.is_master_mode(default_mode))
		GLOB.master_mode = default_mode
		return
	config.log_config_error("DEFAULT_GAME_MODE '[default_mode]' is not a game mode, secret or random; starting extended")
	GLOB.master_mode = "extended"

/// Saves `the_mode` as the master mode the next rounds start with, over the `DEFAULT_GAME_MODE` config entry.
/world/proc/save_mode(the_mode, saved_path = SAVED_GAME_MODE_FILE)
	var/F = file(saved_path)
	fdel(F)
	F << the_mode

/world/proc/check_for_lowpop()
	if(!CONFIG_GET(number/auto_extended_players_num))
		return

	var/totalPlayersReady = 0
	for(var/mob/new_player/player in GLOB.player_list)
		if(player.ready)
			totalPlayersReady++

	if(totalPlayersReady <= CONFIG_GET(number/auto_extended_players_num))
		GLOB.master_mode = "extended"
		to_chat(world, span_boldnotice("Due to the lowpop the mode has been changed."))
	to_chat(world, span_boldnotice("The mode is now: [GLOB.master_mode]"))

/world/proc/load_motd()
	GLOB.join_motd = file2text(config_file_path("motd.txt"))
	GLOB.join_tos = file2text(config_file_path("tos.txt"))

/proc/load_configuration()
	config = new /datum/controller/configuration()
	config.Load(world.params[OVERRIDE_CONFIG_DIRECTORY_PARAMETER])

/// Applies the config values that the world adjusts after a load: the port suffix of the server name. Run after every load, since a reload reads the name back from disk.
/proc/apply_config_to_world()
	if(config && CONFIG_GET(string/servername) != null && CONFIG_GET(number/server_suffix) && world.port > 0)
		CONFIG_SET(string/servername, CONFIG_GET(string/servername) + " #[(world.port % 1000) / 100]")

/world/proc/update_status()
	status = get_status_text()

/proc/get_world_status_text()
	return world.get_status_text()

/world/proc/get_status_text()
	var/s = ""

	if(config && CONFIG_GET(string/servername))
		s += "<b>[CONFIG_GET(string/servername)]</b> &#8212; "
	s += "<b>[english_station_name()]</b> "
	if(config && CONFIG_GET(string/githuburl))
		s+= "([GLOB.game_version])"

	if(config && CONFIG_GET(string/server_tag_line))
		s += "<br>[CONFIG_GET(string/server_tag_line)]"

	if(SSticker && ROUND_TIME > 0)
		s += "<br>[ROUND_TIME_TEXT()], " + capitalize(SSsecurity_level.get_current_level_as_text())
	else
		s += "<br><b>STARTING</b>"

	s += "<br>"
	var/list/features = list()

	if(!GLOB.enter_allowed)
		features += "closed"

	if(config && CONFIG_GET(string/server_extra_features))
		features += CONFIG_GET(string/server_extra_features)

	if(config && CONFIG_GET(flag/allow_vote_gamemode))
		features += "vote"

	if(config && CONFIG_GET(string/wikiurl))
		features += "<a href=\"[CONFIG_GET(string/wikiurl)]\">Wiki</a>"

	if(GLOB.abandon_allowed)
		features += "respawn"

	if(features)
		s += "[jointext(features, ", ")]"

	return s

/world/proc/SetupLogs()
	if(GLOB.round_id && !CONFIG_GET(flag/full_day_logs))
		GLOB.log_directory = "data/logs/[time2text(world.realtime, "YYYY/MM-Month/DD-Day")]/round-[GLOB.round_id]"
	else
		GLOB.log_directory = "data/logs/[time2text(world.realtime, "YYYY/MM-Month/DD-Day")]" // Dont stick a round ID if we dont have one

	GLOB.world_game_log = "[GLOB.log_directory]/game.log"
	GLOB.world_href_log = "[GLOB.log_directory]/hrefs.log"
	GLOB.world_runtime_log = "[GLOB.log_directory]/runtime.log"
	GLOB.world_qdel_log = "[GLOB.log_directory]/qdel.log"
	GLOB.world_asset_log = "[GLOB.log_directory]/asset.log"
	GLOB.tgui_log = "[GLOB.log_directory]/tgui.log"
	GLOB.http_log = "[GLOB.log_directory]/http.log"
	GLOB.sql_log = "[GLOB.log_directory]/sql.log"
	GLOB.mapmanip_log = "[GLOB.log_directory]/mapmanip.log"
	GLOB.signal_log = "[GLOB.log_directory]/signal.log"
	GLOB.circuit_log = "[GLOB.log_directory]/circuit.log"

	start_log(GLOB.world_game_log)
	start_log(GLOB.world_href_log)
	start_log(GLOB.world_runtime_log)
	start_log(GLOB.world_qdel_log)
	start_log(GLOB.tgui_log)
	start_log(GLOB.http_log)
	start_log(GLOB.sql_log)
	start_log(GLOB.mapmanip_log)
	start_log(GLOB.signal_log)
	start_log(GLOB.circuit_log)

	#ifdef REFERENCE_TRACKING
	GLOB.gc_log = "[GLOB.log_directory]/gc_debug.log"
	#if defined(LIVE_REFERENCE_HUNT) && !defined(UNIT_TESTS)
	if(CONFIG_GET(flag/live_reference_hunt))
		start_log(GLOB.gc_log)
	#else
	start_log(GLOB.gc_log)
	#endif
	#endif

	// This log follows a special format and this path should NOT be used for anything else
	GLOB.runtime_summary_log = "data/logs/runtime_summary.log"
	if(fexists(GLOB.runtime_summary_log))
		fdel(GLOB.runtime_summary_log)
	start_log(GLOB.runtime_summary_log)
	// And back to sanity

	if(fexists(GLOB.config_error_log))
		fcopy(GLOB.config_error_log, "[GLOB.log_directory]/config_error.log")
		fdel(GLOB.config_error_log)

	// Save the current round's log path to a text file for other scripts to use.
	var/F = file("data/logpath.txt")
	fdel(F)
	F << GLOB.log_directory

	var/latest_changelog = file("html/changelogs/archive/" + time2text(world.timeofday, "YYYY-MM") + ".yml")
	GLOB.changelog_hash = fexists(latest_changelog) ? md5(latest_changelog) : 0 //for telling if the changelog has changed recently

/**
 * This proc kills DreamDaemon (DreamSeeker if locally debugging) instance via rust std::process::exit(0).
 * This is not a normal routine and it should be used under certain circumstances (like world can't shutdown itself properly)
 * Please close spawned threads with separate PIDs (if any)
 */
/world/proc/KillImmediately()
	PrepareShutdown()
	log_world("Shutting down current instance via forceful killing from rust...")

	log_debug("Kill via rust initiated...")
	rustlib_clear_uuid_storage()
	rustg_log_close_all() // Past this point, no logging procs can be used, at risk of data loss.
	rustlib_exit_byond_process()

/world/Del()
	PrepareShutdown()
	return ..()

/world/proc/PrepareShutdown()
	var/debug_server = world.GetConfig("env", "AUXTOOLS_DEBUG_DLL")
	if(debug_server)
		CALL_EXT(debug_server, "auxtools_shutdown")()
	prof_stop()

/world/proc/update_hub_visibility(new_visibility)
	if(new_visibility == GLOB.hub_visibility)
		return
	GLOB.hub_visibility = new_visibility
	if(GLOB.hub_visibility)
		hub_password = "kMZy3U5jJHSiBQjr"
	else
		hub_password = "SORRYNOPASSWORD"

/**
 * Handles incresing the world's maxx var and intializing the new turfs and assigning them to the global area.
 * If map_load_z_cutoff is passed in, it will only load turfs up to that z level, inclusive.
 * This is because maploading will handle the turfs it loads itself.
 */
/world/proc/increase_max_x(new_maxx, map_load_z_cutoff = maxz)
	if(new_maxx <= maxx)
		return
	var/old_max = world.maxx
	maxx = new_maxx
	if(!map_load_z_cutoff)
		return
	var/area/global_area = GLOB.areas_by_type[world.area] // We're guaranteed to be touching the global area, so we'll just do this
	LISTASSERTLEN(global_area.turfs_by_zlevel, map_load_z_cutoff, list())
	for(var/zlevel in 1 to map_load_z_cutoff)
		var/list/to_add = block(
			locate(old_max + 1, 1, zlevel),
			locate(maxx, maxy, zlevel))

		global_area.turfs_by_zlevel[zlevel] += to_add

/world/proc/increase_max_y(new_maxy, map_load_z_cutoff = maxz)
	if(new_maxy <= maxy)
		return
	var/old_maxy = maxy
	maxy = new_maxy
	if(!map_load_z_cutoff)
		return
	var/area/global_area = GLOB.areas_by_type[world.area] // We're guarenteed to be touching the global area, so we'll just do this
	LISTASSERTLEN(global_area.turfs_by_zlevel, map_load_z_cutoff, list())
	for(var/zlevel in 1 to map_load_z_cutoff)
		var/list/to_add = block(
			locate(1, old_maxy + 1, 1),
			locate(maxx, maxy, map_load_z_cutoff))
		global_area.turfs_by_zlevel[zlevel] += to_add

/world/proc/incrementMaxZ()
	maxz++
	SSmobs.MaxZChanged()
	SSidlenpcpool.MaxZChanged()

/world/proc/queue_performance_tests()
	//trigger things to run the whole process
	Master.sleep_offline_after_initializations = FALSE
	SSticker.force_start = TRUE
	var/datum/callback/cb = CALLBACK(src, PROC_REF(run_performance_tests))
	SSticker.OnRoundstart(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(addtimer), cb, 10 SECONDS))

/// Stub proc intended to be filled with code that does some test, profiles it, and logs that test.
/// Intended to be used with line by line macros, but you should live your truth
/world/proc/run_performance_tests()
	// In case we do somethin that could otherwise end the round
	SSticker.delay_end = TRUE
	// Your code goes here

	// Logging goes here
	// (sample line by line) stat_tracking_export_to_csv_later("file_name.csv", GLOB.cost_list, GLOB.count_list)
	SSticker.delay_end = FALSE
	shutdown()

