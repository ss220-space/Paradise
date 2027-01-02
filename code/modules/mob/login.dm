//handles setting lastKnownIP and computer_id for use by the ban systems as well as checking for multikeying
/mob/proc/update_Login_details()
	//Multikey checks and logging
	lastKnownIP	= client.address
	computer_id	= client.computer_id
	log_access_in(client)
	add_game_logs("OWNERSHIP: Client [key_name(src)] has taken ownership of mob [src]([src.type])")
	if(CONFIG_GET(flag/log_access))
		for(var/mob/M in GLOB.player_list)
			if(M == src)	continue
			if(M.key && (M.key != key))
				var/matches
				if(M.lastKnownIP == client.address)
					matches += "IP ([client.address])"
				if(M.computer_id == client.computer_id)
					if(matches)	matches += " and "
					matches += "ID ([client.computer_id])"
					if(!CONFIG_GET(flag/disable_cid_warn_popup))
						spawn() alert("You have logged in already with another key this round, please log out of this one NOW or risk being banned!")
				if(matches)
					if(M.client)
						message_admins("<span style='color: red'><b>Notice: </b><span style='color: #EB4E00'><a href='byond://?src=[usr.UID()];priv_msg=[src.client.ckey]'>[key_name_admin(src)]</a> has the same [matches] as <a href='byond://?src=[usr.UID()];priv_msg=[M.client.ckey]'>[key_name_admin(M)]</a>.</span>")
						log_adminwarn("Notice: [key_name(src)] has the same [matches] as [key_name(M)].")
					else
						message_admins("span style='color: red'><b>Notice: </b><span style='color: #EB4E00'><a href='byond://?src=[usr.UID()];priv_msg=[src.client.ckey]'>[key_name_admin(src)]</a> has the same [matches] as [key_name_admin(M)] (no longer logged in). </span>")
						log_adminwarn("Notice: [key_name(src)] has the same [matches] as [key_name(M)] (no longer logged in).")

/mob/Login()
	if(!client)
		return FALSE
	canon_client = client

	client.persistent_client.set_mob(src)

	add_to_player_list()
	GLOB.left_player_list -= src

	last_known_ckey = ckey
	update_Login_details()
	world.update_status()

	client.images = list()				//remove the images such as AIs being unable to see runes
	client.clear_screen()			//remove hud items just in case
	client.set_right_click_menu_mode(shift_to_open_context_menu)


	if(!hud_used)
		create_mob_hud()	 // creating a hud will add it to the client's screen, which can process a disconnect
		if(!client)
			return FALSE

	if(hud_used)
		hud_used.show_hud(hud_used.hud_version)	// see above, this can process a disconnect
		if(!client)
			return FALSE

	next_move = 1

	//SSdemo.write_event_line("setmob [client.ckey] \ref[src]")

	add_sight(SEE_SELF)

	// DO NOT CALL PARENT HERE
	// BYOND's internal implementation of login does two things
	// 1: Set statobj to the mob being logged into (We got this covered)
	// 2: And I quote "If the mob has no location, place it near (1,1,1) if possible"
	// See, near is doing an agressive amount of legwork there
	// What it actually does is takes the area that (1,1,1) is in, and loops through all those turfs
	// If you successfully move into one, it stops
	// Because we want Move() to mean standard movements rather then just what byond treats it as (ALL moves)
	// We don't allow moves from nullspace -> somewhere. This means the loop has to iterate all the turfs in (1,1,1)'s area
	// For us, (1,1,1) is a space tile. This means roughly 200,000! calls to Move()
	// You do not want this

	reset_perspective(loc)

	if((ckey in GLOB.de_admins) || (ckey in GLOB.de_mentors) || (ckey in GLOB.de_devs))
		ASSIGN_GAME_VERB(src, /client, readmin)

	client.update_active_keybindings()

	//HUD updates (antag hud, etc)
	//readd this mob's HUDs (antag, med, etc)
	reload_huds()

	add_click_catcher()

	//Reload alternate appearances
	for(var/datum/atom_hud/alternate_appearance/alt_hud as anything in GLOB.active_alternate_appearances)
		alt_hud.check_hud(src)

	update_client_colour(0)
	update_ambience_area(get_area(src))

	if(HAS_TRAIT(src, TRAIT_DEAF))
		stop_sound_channel(CHANNEL_AMBIENCE)

	update_morgue()
	client.init_verbs()

	if(client)

		client.view_size?.resetToDefault() // Resets the client.view in case it was changed.

		for(var/datum/action/A as anything in persistent_client.player_actions)
			A.Grant(src)

		for(var/datum/callback/CB as anything in persistent_client.post_login_callbacks)
			CB.Invoke()

		//Check if they should have a stat panel, after they deadmined.
		//client.set_stat_panel()

		//Update the chat panel's job/character info for conditional highlights.
		client.tgui_panel?.send_player_info()

	if(client.click_intercept)
		if(istype(client.click_intercept, /datum/click_intercept))
			var/datum/click_intercept/intercept = client.click_intercept
			intercept.quit() // Let's not keep any old click_intercepts
		else
			// Click-to-activate actions and admin tools store themselves directly in click_intercept and have no quit().
			client.click_intercept = null

	clear_important_client_contents(client)
	enable_client_mobs_in_contents(client)

	AddElement(/datum/element/weather_listener, /datum/weather/ash_storm, ZTRAIT_ASHSTORM, GLOB.ash_storm_sounds)
	AddElement(/datum/element/weather_listener, /datum/weather/snow_storm, ZTRAIT_SNOWSTORM, GLOB.snowstorm_sounds)
	AddElement(/datum/element/weather_listener, /datum/weather/rain, ZTRAIT_RAIN, GLOB.rain_sounds)

	SEND_SIGNAL(src, COMSIG_MOB_CLIENT_LOGIN, client)
	SEND_SIGNAL(client, COMSIG_CLIENT_MOB_LOGIN, src)
	SEND_SIGNAL(src, COMSIG_MOB_LOGIN)
	return TRUE

