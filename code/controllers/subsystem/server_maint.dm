#define PING_BUFFER_TIME 25

SUBSYSTEM_DEF(server_maint)
	name = "Server Tasks"
	wait = 6
	ss_flags = SS_POST_FIRE_TIMING
	priority = FIRE_PRIORITY_SERVER_MAINT
	init_stage = INITSTAGE_EARLY
	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT
	var/list/currentrun
	var/memory
	var/virtual_memory
	var/need_cache_clear = TRUE
	var/datum/vsz_guard/vsz_guard = new

/datum/controller/subsystem/server_maint/PreInit()
	world.hub_password = "" //quickly! before the hubbies see us.

/datum/controller/subsystem/server_maint/Recover()
	need_cache_clear = SSserver_maint.need_cache_clear
	vsz_guard = SSserver_maint.vsz_guard
	return ..()

/datum/controller/subsystem/server_maint/Initialize()
	if(need_cache_clear && fexists("tmp/"))
		fdel("tmp/")
	need_cache_clear = FALSE

	if(CONFIG_GET(flag/hub))
		world.update_hub_visibility(TRUE)

	var/datum/tgs_version/tgsversion = world.TgsVersion()
	if(tgsversion)
		SSblackbox.record_feedback("text", "server_tools", 1, tgsversion.raw_parameter)

	return SS_INIT_SUCCESS

/datum/controller/subsystem/server_maint/fire(resumed = FALSE)
	if(!resumed)
		if(list_clear_nulls(GLOB.clients))
			log_world("Found a null in clients list!")
		src.currentrun = GLOB.clients.Copy()

	var/list/currentrun = src.currentrun
	var/round_started = SSticker.HasRoundStarted()

	var/kick_inactive = CONFIG_GET(flag/kick_inactive)
	var/afk_period
	if(kick_inactive)
		afk_period = CONFIG_GET(number/afk_period)

	memory = rustlib_process_physical_memory()
	virtual_memory = rustlib_process_virtual_memory()
	vsz_guard.check(virtual_memory, SSticker.IsRoundInProgress() && CONFIG_GET(flag/shutdown_on_reboot))

	while(length(currentrun))
		var/client/processing_client = currentrun[length(currentrun)]
		currentrun.len--
		//handle kicking inactive players
		if(round_started && kick_inactive && !processing_client.holder && processing_client.is_afk(afk_period))
			var/cmob = processing_client.mob
			if(!isnewplayer(cmob) /* || !SSticker.queued_players.Find(cmob)*/)
				log_access_afk(processing_client)
				to_chat(processing_client, span_userdanger("You have been inactive for more than [DisplayTimeText(afk_period)] and have been disconnected.</span><br><span class='danger'>You may reconnect via the button in the file menu or by <b><u><a href='byond://winset?command=.reconnect'>clicking here to reconnect</a></u></b>."))
				QDEL_IN(processing_client, 1) //to ensure they get our message before getting disconnected
				continue

		if(MC_TICK_CHECK) //one day, when ss13 has 1000 people per server, you guys are gonna be glad I added this tick check
			return

/datum/controller/subsystem/server_maint/Shutdown()
	if(fexists("tmp/"))
		fdel("tmp/")
	kick_clients_in_lobby(span_boldannounceooc("The round came to an end with you in the lobby."), TRUE) //second parameter ensures only afk clients are kicked
	var/server = CONFIG_GET(string/server)
	for(var/client/user as anything in GLOB.clients)
		if(!user)
			continue
		user?.tgui_panel?.send_roundrestart()
		if(server) //if you set a server location in config.txt, it sends you there instead of trying to reconnect to the same world address. -- NeoFite
			user << link("byond://[server]")


/datum/controller/subsystem/server_maint/proc/UpdateHubStatus()
	if(!CONFIG_GET(flag/hub) || !CONFIG_GET(number/max_hub_pop))
		return FALSE //no point, hub / auto hub controls are disabled

	var/max_pop = CONFIG_GET(number/max_hub_pop)

	if(GLOB.clients.len > max_pop)
		world.update_hub_visibility(FALSE)
	else
		world.update_hub_visibility(TRUE)
#undef PING_BUFFER_TIME

/**
 * Acts on the virtual memory size (VSZ) of the server process, read in MiB by SSserver_maint.
 * Each threshold is a config entry in MiB, 0 turns it off, and each acts at most once per round.
 * Evacuation and round end act only while the round is in progress and only with SHUTDOWN_ON_REBOOT.
 */
/datum/vsz_guard
	var/warned = FALSE
	var/evacuated = FALSE
	var/ended = FALSE

/datum/vsz_guard/proc/check(vsz_mb, may_end_round)
	if(!warned)
		var/warn_mb = CONFIG_GET(number/vsz_warn_mb)
		if(warn_mb && vsz_mb >= warn_mb)
			warned = TRUE
			warn(vsz_mb, warn_mb)
	if(!may_end_round)
		return
	if(!evacuated)
		var/evac_mb = CONFIG_GET(number/vsz_evac_mb)
		if(evac_mb && vsz_mb >= evac_mb)
			evacuated = TRUE
			evacuate(vsz_mb, evac_mb)
	if(!ended)
		var/end_mb = CONFIG_GET(number/vsz_end_mb)
		if(end_mb && vsz_mb >= end_mb)
			ended = TRUE
			end_round(vsz_mb, end_mb)

/datum/vsz_guard/proc/warn(vsz_mb, threshold_mb)
	log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the warning threshold of [threshold_mb] MiB.")
	message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the warning threshold of [threshold_mb] MiB. The server crashes near 4000 MiB."))

/datum/vsz_guard/proc/evacuate(vsz_mb, threshold_mb)
	var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
	if(EMERGENCY_IDLE_OR_RECALLED)
		shuttle.canRecall = FALSE
		shuttle.request(null, 1, null, " Автоматическая эвакуация экипажа.")
		log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the evacuation threshold of [threshold_mb] MiB. Non-recallable shuttle called.")
		message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the evacuation threshold of [threshold_mb] MiB. Non-recallable shuttle called."))
		return
	if(shuttle?.mode == SHUTTLE_CALL)
		shuttle.canRecall = FALSE
		log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the evacuation threshold of [threshold_mb] MiB. The shuttle is already called; recall blocked.")
		message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the evacuation threshold of [threshold_mb] MiB. The shuttle is already called; recall blocked."))
		return
	log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the evacuation threshold of [threshold_mb] MiB. Shuttle not called, its mode is [shuttle?.mode || "none"].")
	message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the evacuation threshold of [threshold_mb] MiB. Shuttle not called, its mode is [shuttle?.mode || "none"]."))

/datum/vsz_guard/proc/end_round(vsz_mb, threshold_mb)
	if(SSticker.force_ending)
		log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the round end threshold of [threshold_mb] MiB. The round is already ending.")
		message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the round end threshold of [threshold_mb] MiB. The round is already ending."))
		return
	log_game("VSZ guard: virtual memory [vsz_mb] MiB reached the round end threshold of [threshold_mb] MiB. Ending the round.")
	message_admins(span_danger("Server virtual memory is [vsz_mb] MiB, over the round end threshold of [threshold_mb] MiB. Ending the round."))
	SSticker.mode_result = "server memory limit"
	SSticker.force_ending = TRUE
