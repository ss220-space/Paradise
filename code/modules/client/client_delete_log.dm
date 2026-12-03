// Logs each client connect and delete. BYOND's `del` searches the world for every
// reference left to a deleted client, and that search stalls the server; the delete
// line names the known holders and the next tick logs how long the stall took.

/client/proc/log_connect()
	log_game("CLIENT NEW: [ckey] byond=[byond_version].[byond_build]")

/// Called at the end of `/client/Del`, after `Destroy`, right before the engine's reference search.
/client/proc/log_delete(server_deleted)
	var/session = connection_realtime ? round((world.realtime - connection_realtime) / 10) : -1
	var/refs = refcount(src)
	log_game("CLIENT DEL: [ckey] path=[server_deleted ? "qdel" : "disconnect"] session=[session]s refs=[refs] tick_usage=[round(TICK_USAGE)] holders=[delete_holders_text()]")
	#ifdef LIVE_REFERENCE_HUNT
	// A runtime in the scan must not cost the stall line below.
	try
		try_holder_scan(refs)
	catch(var/exception/error)
		log_game("CLIENT DEL SCAN: [ckey] runtime=[error] at [error.file]:[error.line]")
	#endif
	rustg_time_reset("client_delete_[ckey]")
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(log_client_delete_stall), ckey)

/// Names the known objects that still reference this client after Destroy. Cheap checks only, no world search.
/client/proc/delete_holders_text()
	var/list/holders = list()

	var/flick_lists = 0
	for(var/datum/timedevent/timer as anything in SStimer.clienttime_timers)
		var/datum/callback/callback = timer?.callBack
		if(callback?.delegate != GLOBAL_PROC_REF(remove_image_from_clients) || length(callback.arguments) < 2)
			continue
		var/list/shown_to = callback.arguments[2]
		if(islist(shown_to) && (src in shown_to))
			flick_lists++
	if(flick_lists)
		holders += "flick_overlay:[flick_lists]"

	if(SSparallax.currentrun && (src in SSparallax.currentrun))
		holders += "parallax_run"
	if(src in SSstatpanels.currentrun)
		holders += "statpanel_run"
	if(SSserver_maint.currentrun && (src in SSserver_maint.currentrun))
		holders += "server_maint_run"
	if((src in SStickets.open_detail_uis) || (src in SSmentor_tickets.open_detail_uis))
		holders += "ticket_ui"

	if(prefs?.parent == src)
		holders += "prefs"
	if(tgui_panel?.client == src)
		holders += "tgui_panel"
	if(tgui_say?.client == src)
		holders += "tgui_say"
	if(stat_panel?.subscriber_object == src)
		holders += "stat_panel_sub"
	if(view_size?.chief == src)
		holders += "view_size"
	if(admin_verb_panel?.owner == src)
		holders += "admin_verb_panel"
	if(click_intercept?.holder == src)
		holders += "click_intercept"

	var/windows = 0
	for(var/window_id in tgui_windows)
		var/datum/tgui_window/window = tgui_windows[window_id]
		if(window?.client == src)
			windows++
	if(windows)
		holders += "tgui_window:[windows]"

	var/pm_convos = 0
	for(var/client/other as anything in GLOB.clients)
		var/datum/pm_convo/convo = other?.pm_tracker?.pms[key]
		if(convo?.client == src)
			pm_convos++
	if(pm_convos)
		holders += "pm_convo:[pm_convos]"

	var/requests = 0
	for(var/datum/request/request as anything in GLOB.requests.requests[ckey])
		if(request?.owner == src)
			requests++
	if(requests)
		holders += "request:[requests]"

	if(holder)
		var/tickets = 0
		for(var/datum/ticket/ticket as anything in SStickets.allTickets + SSmentor_tickets.allTickets)
			if(ticket?.staffAssigned == src || ticket?.lastStaffResponse == src)
				tickets++
		if(tickets)
			holders += "ticket:[tickets]"

	return length(holders) ? jointext(holders, ",") : "none"

/// Runs on the next tick after a client delete: the time includes the rest of the delete's tick (up to one tick_lag) and the engine's reference search.
/proc/log_client_delete_stall(ckey)
	sleep(world.tick_lag)
	log_game("CLIENT DEL STALL: [ckey] ms=[rustg_time_milliseconds("client_delete_[ckey]")] tick_lag_ms=[world.tick_lag * 100]")
