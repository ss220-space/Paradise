/mob/new_player/Login()
	if(REPLAY_RECORDING)
		SSreplays.cover_mob(client)
	client.view_size?.resetToDefault() // Resets the client.view in case it was changed.
	client?.persistent_client?.set_mob(src)
	update_Login_details()	//handles setting lastKnownIP and computer_id for use by the ban systems as well as checking for multikeying

	//Overflow rerouting, if set, forces players to be moved to a different server once a player cap is reached. Less rough than a pure kick.
	if(CONFIG_GET(number/player_reroute_cap) && CONFIG_GET(string/overflow_server_url))
		if(!whitelist_check())
			if(CONFIG_GET(number/player_reroute_cap) == 1 || length(GLOB.clients) > CONFIG_GET(number/player_reroute_cap))
				close_window(src, "privacy_consent")
				src << link(CONFIG_GET(string/overflow_server_url))

	if(GLOB.join_motd)
		// Strip source newlines so to_chat() does not turn HTML indentation into <br>.
		var/motd_html = replacetext(GLOB.join_motd, "\n", "")
		to_chat(src, span_infoplain("<div class=\"motd\">[motd_html]</div>"))

	if(GLOB.admin_notice)
		to_chat(src, span_notice("<b>Admin Notice:</b>\n \t [GLOB.admin_notice]"), confidential = FALSE)

	if(!mind)
		mind = new /datum/mind(key)
		mind.active = 1
		mind.current = src

	if(length(GLOB.newplayer_start))
		loc = pick(GLOB.newplayer_start)
	else
		loc = locate(1,1,1)

	lastarea = loc

	client.clear_screen() // Remove HUD items just in case.
	client.images = list()
	if(!hud_used)
		create_mob_hud()	 // creating a hud will add it to the client's screen, which can process a disconnect
		if(!client)
			return FALSE
	if(hud_used)
		hud_used.show_hud(hud_used.hud_version)	// see above, this can process a disconnect
		if(!client)
			return FALSE

	add_sight(SEE_TURFS)
	GLOB.player_list |= src
	GLOB.new_player_mobs |= src

	if((ckey in GLOB.de_admins) || (ckey in GLOB.de_mentors) || (ckey in GLOB.de_devs))
		ASSIGN_GAME_VERB(src, /client, readmin)
	. = TRUE

	SStitle.show_title_screen_to(client)

	client?.playtitlemusic()

/mob/new_player/proc/whitelist_check()
	// Admins are immune to overflow rerouting
	if(check_rights(rights_required = R_NONE, show_msg = FALSE))
		return TRUE

	if(CONFIG_GET(flag/usewhitelist_nojobbanned) && GLOB.jobban_assoclist[src.ckey])
		return FALSE

	//Whitelisted people are immune to overflow rerouting.
	if(CONFIG_GET(flag/usewhitelist_database) && SSdbcore.IsConnected())
		var/datum/db_query/find_ticket = SSdbcore.NewQuery(
			"SELECT ckey FROM [CONFIG_GET(string/utility_database)].[format_table_name("ckey_whitelist")] WHERE ckey=:ckey AND is_valid=true AND port=:port AND date_start<=NOW() AND (NOW()<date_end OR date_end IS NULL)",
			list("ckey" = src.ckey, "port" = "[world.port]")
		)
		if(!find_ticket.warn_execute(async = FALSE))
			QDEL_NULL(find_ticket)
			return FALSE
		if(!find_ticket.NextRow())
			QDEL_NULL(find_ticket)
			return FALSE
		QDEL_NULL(find_ticket)
		return TRUE
	else if(GLOB.overflow_whitelist.Find(lowertext(src.ckey)))
		return TRUE
	return FALSE
