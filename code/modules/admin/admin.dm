GLOBAL_VAR_INIT(BSACooldown, 0)
GLOBAL_VAR_INIT(nologevent, 0)

////////////////////////////////
/// Sends a notice, as HTML, to the admins who read the admin log in their chat.
/proc/message_admins(msg)
	send_admin_notice(msg, TRUE)

/// As `message_admins()`, for a notice that tells a player's address or computer id. The round recorder leaves it out, as staff who may not see these can read a recording.
/proc/message_admins_unrecorded(msg)
	send_admin_notice(msg, CHAT_NOT_RECORDED)

/// Sends a notice to the admins who read the admin log in their chat. `confidential` is passed on to `to_chat()`.
/proc/send_admin_notice(msg, confidential)
	msg = "<span class=\"admin\"><span class=\"prefix\">ADMIN LOG:</span> <span class=\"message\">[msg]</span></span>"
	for(var/client/C in GLOB.admins)
		if(R_ADMIN & C.holder.rights)
			if(C.prefs && !(C.prefs.toggles & PREFTOGGLE_CHAT_NO_ADMINLOGS))
				to_chat(C, msg, MESSAGE_TYPE_ADMINLOG, confidential = confidential)

/proc/msg_admin_attack(text, loglevel)
	if(!GLOB.nologevent)
		var/rendered = "<span class=\"admin_attack\"><span class=\"prefix\">ATTACK:</span> <span class=\"message\">[text]</span></span>"
		for(var/client/C in GLOB.admins)
			if((C.holder.rights & R_ADMIN) && (C.prefs?.atklog <= loglevel))
				to_chat(C, rendered, MESSAGE_TYPE_ATTACKLOG, confidential = TRUE)

/**
 * Sends a message to the staff able to see admin tickets
 * Arguments:
 * msg - The message being send
 * important - If the message is important. If TRUE it will ignore the CHAT_NO_TICKETLOGS preferences,
 * send a sound and flash the window. Defaults to FALSE
 */
/proc/message_adminTicket(msg, important = FALSE)
	for(var/client/C in GLOB.admins)
		if((R_ADMIN|R_MOD) & C.holder.rights)
			if(important || (C.prefs && !(C.prefs.toggles & PREFTOGGLE_CHAT_NO_TICKETLOGS)))
				to_chat(C, msg, MESSAGE_TYPE_ADMINPM, confidential = TRUE)
			if(important)
				if(C.prefs?.sound & SOUND_ADMINHELP)
					SEND_SOUND(C, sound('sound/effects/adminhelp.ogg'))
				window_flash(C)

/**
 * Sends a message to the staff able to see mentor tickets
 * Arguments:
 * msg - The message being send
 * important - If the message is important. If TRUE it will ignore the CHAT_NO_TICKETLOGS preferences,
 * send a sound and flash the window. Defaults to FALSE
 */
/proc/message_mentorTicket(msg, important = FALSE)
	for(var/client/C in GLOB.admins)
		if(check_rights(R_ADMIN|R_MENTOR|R_MOD, FALSE, C.mob))
			if(important || (C.prefs && !(C.prefs.toggles & PREFTOGGLE_CHAT_NO_TICKETLOGS)))
				to_chat(C, msg, MESSAGE_TYPE_MENTORPM, confidential = TRUE)
			if(important)
				if(C.prefs?.sound & SOUND_MENTORHELP)
					SEND_SOUND(C, sound('sound/effects/adminhelp.ogg'))
				window_flash(C)

/proc/admin_ban_mobsearch(mob/M, ckey_to_find, mob/admin_to_notify)
	if(!M || !M.ckey)
		if(ckey_to_find)
			for(var/mob/O in GLOB.mob_list)
				if(O.ckey && O.ckey == ckey_to_find)
					if(admin_to_notify)
						to_chat(admin_to_notify, span_warning("admin_ban_mobsearch: Player [ckey_to_find] is now in mob [O]. Pulling data from new mob."), MESSAGE_TYPE_ADMINLOG, confidential = TRUE)
						return O
			if(admin_to_notify)
				to_chat(admin_to_notify, span_warning("admin_ban_mobsearch: Player [ckey_to_find] does not seem to have any mob, anywhere. This is probably an error."), MESSAGE_TYPE_ADMINLOG, confidential = TRUE)
		else if(admin_to_notify)
			to_chat(admin_to_notify, span_warning("admin_ban_mobsearch: No mob or ckey detected."), MESSAGE_TYPE_ADMINLOG, confidential = TRUE)
	return M

ADMIN_VERB(show_old_player_panel, R_ADMIN|R_MOD, "Show Old Player Panel", ADMIN_VERB_NO_DESCRIPTION, ADMIN_CATEGORY_HIDDEN)
	VERB_ARG_TYPED(M, VERB_ARG_TYPE_OBJ, VERB_ARG_SOURCE_WORLD, /mob)
	if(!M)
		to_chat(user, "You seem to be selecting a mob that doesn't exist anymore.", confidential = TRUE)
		return

	var/our_key = M.key
	if(M.client && M.client.holder)
		if(M.client.holder.fakekey && M.client.holder.big_brother)
			our_key = M.client.holder.fakekey

	var/body = "<body>Options panel for <b>[our_key]</b>"
	if(M.client)
		body += " played by <b>[M.client]</b> "
		if(check_rights(R_PERMISSIONS, FALSE))
			body += "\[<a href='byond://?_src_=holder;[HrefToken()];editrights=rank;ckey=[M.ckey]'>[M.client.holder ? M.client.holder.rank : "Player"]</a>\] "
		else if(M.client.holder && M.client.holder.fakekey && M.client.holder.big_brother)
			body += "\[Player\] "
		else
			body += "\[[M.client.holder ? M.client.holder.rank : "Player"]\] "
		body += "\[<a href='byond://?_src_=holder;[HrefToken()];getplaytimewindow=[M.UID()]'>" + M.client.get_exp_type(EXP_TYPE_CREW) + " as [EXP_TYPE_CREW]</a>\]"
		body += "<br>BYOND account registration date: [M.client.byondacc_date || "ERROR"] [M.client.byondacc_age <= CONFIG_GET(number/byond_account_age_threshold) ? "<b>" : ""]([M.client.byondacc_age] days old)[M.client.byondacc_age <= CONFIG_GET(number/byond_account_age_threshold) ? "</b>" : ""]"
		body += "<br>Global Ban DB Lookup: [CONFIG_GET(string/centcom_ban_db_url) ? "<a href='byond://?_src_=holder;[HrefToken()];open_ccDB=[M.client.ckey]'>Lookup</a>" : "<i>Disabled</i>"]"

		body += "<br>"

	if(isnewplayer(M))
		body += " <b>Hasn't Entered Game</b> "
	else
		body += " \[<a href='byond://?_src_=holder;[HrefToken()];revive=[M.UID()]'>Heal</a>\] "

	body += "<br><br>\[ "
	body += "<a href='byond://?_src_=holder;[HrefToken()];open_logging_view=[M.UID()];'>LOGS</a> - "
	body += "<a href='byond://?_src_=vars;[HrefToken()];Vars=[M.UID()]'>VV</a> - "
	body += "[ADMIN_TP(M,"TP")] - "
	if(M.client)
		body += "<a href='byond://?src=[user.UID()];priv_msg=[M.client.ckey]'>PM</a> - "
		body += "[ADMIN_SM(M,"SM")] - "
	if(ishuman(M) && M.mind)
		body += "<a href='byond://?_src_=holder;[HrefToken()];HeadsetMessage=[M.UID()]'>HM</a> - "
	body += "[admin_jump_link(M)] - "
	body += "<a href='byond://?_src_=holder;[HrefToken()];adminalert=[M.UID()]'>SEND ALERT</a>\]</b><br>"
	body += "<b>Mob type:</b> [M.type]<br>"
	if(M.client)
		if(M.client.prefs.discord_id)
			if(length(M.client.prefs.discord_id) < 32)
				body += "<b>Discord:</b>  <@[M.client.prefs.discord_id]>  <b>[M.client.prefs.discord_name]</b><br>"
			else
				body += "<b>Discord: Привязка не завершена!</b><br>"
		if(length(M.client.related_accounts_cid))
			body += "<b>Related accounts by CID:</b> [jointext(M.client.related_accounts_cid, " - ")]<br>"
		if(length(M.client.related_accounts_ip))
			body += "<b>Related accounts by IP:</b> [jointext(M.client.related_accounts_ip, " - ")]<br><br>"

	if(M.ckey)
		body += "<a href='byond://?_src_=holder;[HrefToken()];boot2=[M.UID()]'>Kick</a> | "
		body += "<a href='byond://?_src_=holder;[HrefToken()];newban=[M.UID()];dbbanaddckey=[M.ckey]'>Ban</a> | "
		body += "<a href='byond://?_src_=holder;[HrefToken()];jobban2=[M.UID()];dbbanaddckey=[M.ckey]'>Jobban</a> | "
		body += "<a href='byond://?_src_=holder;[HrefToken()];appearanceban=[M.UID()];dbbanaddckey=[M.ckey]'>Appearance Ban</a> | "
		body += "<a href='byond://?_src_=holder;[HrefToken()];shownoteckey=[M.ckey]'>Notes</a> | "
		body += "<a href='byond://?_src_=holder;[HrefToken()];geoip=[M.UID()]'>GeoIP</a> | "
		if(CONFIG_GET(string/forum_playerinfo_url))
			body += "<a href='byond://?_src_=holder;[HrefToken()];webtools=[M.ckey]'>WebInfo</a> | "
	if(M.client)
		if(check_watchlist(M.client.ckey))
			body += "<a href='byond://?_src_=holder;[HrefToken()];watchremove=[M.ckey]'>Remove from Watchlist</a> | "
			body += "<a href='byond://?_src_=holder;[HrefToken()];watchedit=[M.ckey]'>Edit Watchlist Reason</a> "
		else
			body += "<a href='byond://?_src_=holder;[HrefToken()];watchadd=[M.ckey]'>Add to Watchlist</a> "

		body += "| <a href='byond://?_src_=holder;[HrefToken()];sendtoprison=[M.UID()]'>Prison</a> | "
		body += "\ <a href='byond://?_src_=holder;[HrefToken()];sendbacktolobby=[M.UID()]'>Send back to Lobby</a> | "
		body += {"<br><b>Mute: </b>
			\[<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_IC]'><span style='color: [check_mute(M.client.ckey, MUTE_IC) ? "#ffaa00" : "#aabbff"];'>IC</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_OOC]'><span style='color: [check_mute(M.client.ckey, MUTE_OOC) ? "#ffaa00" : "#aabbff"];'>OOC</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_PRAY]'><span style='color: [check_mute(M.client.ckey, MUTE_PRAY) ? "#ffaa00" : "#aabbff"];'>PRAY</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_ADMINHELP]'><span style='color: [check_mute(M.client.ckey, MUTE_ADMINHELP) ? "#ffaa00" : "#aabbff"];'>ADMINHELP</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_DEADCHAT]'><span style='color: [check_mute(M.client.ckey, MUTE_DEADCHAT) ?"#ffaa00" : "#aabbff"];'>DEADCHAT</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_TTS]'><span style='color: [check_mute(M.client.ckey, MUTE_TTS)?"#ffaa00":"#aabbff"];'>TTS</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_EMOTE]'><span style='color: [check_mute(M.client.ckey, MUTE_EMOTE) ? "#ffaa00" : "#aabbff"];'>EMOTE</span></a> |
			<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_INTERNET_REQUEST]'><span style='color: [check_mute(M.client.ckey, MUTE_INTERNET_REQUEST) ? "#ffaa00" : "#aabbff"];'>WEBREQ</span></a>\]
			(<a href='byond://?_src_=holder;[HrefToken()];mute=[M.UID()];mute_type=[MUTE_ALL]'><span style='color: [check_mute(M.client.ckey, MUTE_ALL) ? "#ffaa00" : "#aabbff"];'>toggle all</span></a>)
		"}
		body += {"<br><b>Mob Manipulation:</b>
			<a href='byond://?_src_=holder;[HrefToken()];randomizename=[M.UID()]'>Randomize Name</a> |
			<a href='byond://?_src_=holder;[HrefToken()];userandomname=[M.UID()]'>User Randomize Name</a> |
			<a href='byond://?_src_=holder;[HrefToken()];eraseflavortext=[M.UID()]'>Erase Flavor Text</a> |
			"}
		if(ishuman(M))
			body += {"
			<a href='byond://?_src_=holder;[HrefToken()];cma_admin=[M.UID()]'>Mirror UI to Admin</a> |
			<a href='byond://?_src_=holder;[HrefToken()];cma_self=[M.UID()]'>Mirror UI to Player</a> |
			<a href='byond://?_src_=holder;[HrefToken()];select_equip=[M.UID()]'>Select Equipment</a> |
			<a href='byond://?_src_=holder;[HrefToken()];custom_equip=[M.UID()]'>Custom Equipment</a> |
			<a href='byond://?_src_=holder;[HrefToken()];update_mob_sprite=[M.UID()]'>Update Mob Sprite</a> |
			<a href='byond://?_src_=holder;[HrefToken()];change_voice=[M.UID()]'>Change Voice</a> |
			"}
		if(isliving(M))
			body += {"<a href='byond://?_src_=holder;[HrefToken()];check_contents=[M.UID()]'>Check Contents</a> |"}
		body += {"
		<a href='byond://?_src_=holder;[HrefToken()];man_up=[M.UID()]'>Man Up</a> |
		"}

	var/jumptoeye = ""
	if(isAI(M))
		var/mob/living/silicon/ai/A = M
		if(A.client && A.eyeobj) // No point following clientless AI eyes
			jumptoeye = " <b>(<a href='byond://?_src_=holder;[HrefToken()];jumpto=[A.eyeobj.UID()]'>Eye</a>)</b>"
	body += {"<br><br>
		<a href='byond://?_src_=holder;[HrefToken()];jumpto=[M.UID()]'><b>Jump to</b></a>[jumptoeye] |
		<a href='byond://?_src_=holder;[HrefToken()];getmob=[M.UID()]'>Get</a> |
		<a href='byond://?_src_=holder;[HrefToken()];sendmob=[M.UID()]'>Send To</a>
		<br><br>
		[check_rights(R_ADMIN, FALSE) ? "[ADMIN_TP(M,"Traitor panel")] | " : "" ]
		<a href='byond://?_src_=holder;[HrefToken()];narrateto=[M.UID()]'>Narrate to</a> |
		[ADMIN_SM(M,"Subtle message")]
	"}

	if(check_rights(R_EVENT, FALSE))
		body += {" | <a href='byond://?_src_=holder;[HrefToken()];Bless=[M.UID()]'>Bless</a> | <a href='byond://?_src_=holder;[HrefToken()];Smite=[M.UID()]'>Smite</a>"}

	if(isLivingSSD(M))
		if(istype(M.loc, /obj/machinery/cryopod))
			body += {" | <a href='byond://?_src_=holder;[HrefToken()];cryossd=[M.UID()]'>De-Spawn</a> "}
		else
			body += {" | <a href='byond://?_src_=holder;[HrefToken()];cryossd=[M.UID()]'>Cryo</a> "}

	if(M.client)
		if(!isnewplayer(M))
			body += "<br><br>"
			body += "<b>Transformation:</b>"
			body += "<br>"

			//Monkey
			if(is_monkeybasic(M))
				body += "<b>Monkeyized</b> | "
			else
				body += "<a href='byond://?_src_=holder;[HrefToken()];monkeyone=[M.UID()]'>Monkeyize</a> | "

			// Gorillas! OOGAS!
			if(istype(M, /mob/living/simple_animal/hostile/gorilla))
				body += "<a href='byond://?_src_=holder;[HrefToken()];makegorilla=[M.UID()]'>Re-Gorillize</a> | "
			else
				body += "<a href='byond://?_src_=holder;[HrefToken()];makegorilla=[M.UID()]'>Gorillize</a> | "

			//AI / Cyborg
			if(isAI(M))
				body += "<b>Is an AI</b> "
			else if(ishuman(M))
				body += {"<a href='byond://?_src_=holder;[HrefToken()];makeai=[M.UID()]'>AI</a> |
					<a href='byond://?_src_=holder;[HrefToken()];makerobot=[M.UID()]'>Robot</a> |
					<a href='byond://?_src_=holder;[HrefToken()];makesuper=[M.UID()]'>Superhero</a> |
				"}

			//Simple Animals
			if(isanimal(M))
				body += "<a href='byond://?_src_=holder;[HrefToken()];makeanimal=[M.UID()]'>Re-Animalize</a> | "
			else
				body += "<a href='byond://?_src_=holder;[HrefToken()];makeanimal=[M.UID()]'>Animalize</a> | "

			if(isobserver(M))
				body += "<a href='byond://?_src_=holder;[HrefToken()];incarn_ghost=[M.UID()]'>Re-incarnate</a> | "
				body += {"<a href='byond://?_src_=holder;[HrefToken()];togglerespawnability=[M.UID()]'>Toggle Respawnability</a> | "}

			if(ispAI(M))
				body += "<b>Is a pAI</b> "
			else
				body += "<a href='byond://?_src_=holder;[HrefToken()];makePAI=[M.UID()]'>Make pAI</a> | "

			// DNA2 - Admin Hax
			if(M.dna && iscarbon(M))
				body += "<br><br>"
				body += "<b>DNA Blocks:</b><br><table border='0'><tr><th>&nbsp;</th><th>1</th><th>2</th><th>3</th><th>4</th><th>5</th>"
				for(var/block in 1 to DNA_SE_LENGTH)
					if(!((block - 1) % 5))
						body += "</tr><tr><th>[block - 1]</th>"

					body += "<td>"
					var/gene_name = GLOB.assigned_blocks[block]
					if(gene_name)
						var/text_color = "[M.dna.GetSEState(block) ? "#00cc66" : "#ffaa00"]"
						body += "<a href='byond://?_src_=holder;[HrefToken()];togmutate=[M.UID()];block=[block];version=old;' style='color:[text_color];'>[gene_name]</a><sub>[block]</sub>"
					else
						body += "[block]"
					body += "</td>"
				body += "</tr></table>"

			body += {"<br><br>
				<b>Rudimentary transformation:</b><span style='font-size: 2;'><br>These transformations only create a new mob type and copy stuff over. They do not take into account MMIs and similar mob-specific things. The buttons in 'Transformations' are preferred, when possible.</span><br>
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=observer;mob=[M.UID()]'>Observer</a> |
				\[ Alien: <a href='byond://?_src_=holder;[HrefToken()];simplemake=drone;mob=[M.UID()]'>Drone</a>,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=hunter;mob=[M.UID()]'>Hunter</a>,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=queen;mob=[M.UID()]'>Queen</a>,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=sentinel;mob=[M.UID()]'>Sentinel</a>,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=larva;mob=[M.UID()]'>Larva</a> \]
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=human;mob=[M.UID()]'>Human</a>
				\[ slime: <a href='byond://?_src_=holder;[HrefToken()];simplemake=slime;mob=[M.UID()]'>Baby</a>,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=adultslime;mob=[M.UID()]'>Adult</a> \]
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=monkey;mob=[M.UID()]'>Monkey</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=robot;mob=[M.UID()]'>Cyborg</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=cat;mob=[M.UID()]'>Cat</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=runtime;mob=[M.UID()]'>Runtime</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=corgi;mob=[M.UID()]'>Corgi</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=ian;mob=[M.UID()]'>Ian</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=crab;mob=[M.UID()]'>Crab</a> |
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=coffee;mob=[M.UID()]'>Coffee</a> |
				\[ Construct: <a href='byond://?_src_=holder;[HrefToken()];simplemake=constructarmoured;mob=[M.UID()]'>Armoured</a> ,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=constructbuilder;mob=[M.UID()]'>Builder</a> ,
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=constructwraith;mob=[M.UID()]'>Wraith</a> \]
				<a href='byond://?_src_=holder;[HrefToken()];simplemake=shade;mob=[M.UID()]'>Shade</a>
			"}

	if(M.client)
		body += {"<br><br>
			<b>Other actions:</b>
			<br>
			<a href='byond://?_src_=holder;[HrefToken()];forcespeech=[M.UID()]'>Forcesay</a> |
			<a href='byond://?_src_=holder;[HrefToken()];aroomwarp=[M.UID()]'>Admin Room</a> |
			<a href='byond://?_src_=holder;[HrefToken()];tdome1=[M.UID()]'>Thunderdome 1</a> |
			<a href='byond://?_src_=holder;[HrefToken()];tdome2=[M.UID()]'>Thunderdome 2</a> |
			<a href='byond://?_src_=holder;[HrefToken()];tdomeadmin=[M.UID()]'>Thunderdome Admin</a> |
			<a href='byond://?_src_=holder;[HrefToken()];tdomeobserve=[M.UID()]'>Thunderdome Observer</a> |
			<a href='byond://?_src_=holder;[HrefToken()];contractor_stop=[M.UID()]'>Stop Syndicate Jail Timer</a> |
			<a href='byond://?_src_=holder;[HrefToken()];contractor_start=[M.UID()]'>Start Syndicate Jail Timer</a> |
			<a href='byond://?_src_=holder;[HrefToken()];contractor_release=[M.UID()]'>Release now from Syndicate Jail</a> |
		"}

	body += {"<br></body>
	"}

	var/datum/browser/popup = new(user, "adminplayeropts", "<div align='center'>Options for [M.key]</div>", 600, 615)
	popup.set_content(body)
	popup.set_window_options("can_close=1;can_minimize=0;can_maximize=0;can_resize=0;titlebar=1;")
	popup.open(TRUE)
	onclose(user, "adminplayeropts")
	BLACKBOX_LOG_ADMIN_VERB("Show Player Panel")

ADMIN_VERB(player_notes, R_ADMIN|R_MOD, "Player Notes", "Open Player Notes panel.", ADMIN_CATEGORY_BAN)
	show_note()

ADMIN_VERB(player_notes_target, R_ADMIN|R_MOD, "Show Player Notes", "Show Player Notes panel for a given ckey.", ADMIN_CATEGORY_BAN)
	VERB_ARG(key, VERB_ARG_TYPE_TEXT, VERB_ARG_SOURCE_INPUT)
	show_note(key)

ADMIN_VERB(vpn_whitelist, R_BAN, "VPN Ckey Whitelist", "Modify ckey's presence on VPN whitelist", ADMIN_CATEGORY_BAN)
	var/key = tgui_input_text(user, "Enter ckey to add/remove, or leave blank to cancel:", "VPN Whitelist add/remove", max_length = 32)
	if(key)
		vpn_whitelist_panel(key)

/datum/admins/proc/Jobbans()
	if(!check_rights(R_BAN))
		return

	var/dat = {"<b>Job Bans!</b><hr><table>"}
	for(var/t in GLOB.jobban_keylist)
		var/r = t
		if(findtext(r,"##"))
			r = copytext( r, 1, findtext(r,"##") )//removes the description
		dat += text("<tr><td>[t] (<a href='byond://?src=[UID()];[HrefToken()];removejobban=[r]'>unban</a>)</td></tr>")
	dat += "</table>"
	var/datum/browser/popup = new(usr, "jobban", "Jobban", 400, 400)
	popup.set_content(dat)
	popup.open(FALSE)

/datum/admins/proc/Game()
	if(!check_rights(R_ADMIN))
		return

	var/list/dat = list()
	var/cached_UID = UID()
	dat += "<center>"
	dat += "<p><a href='byond://?src=[cached_UID];[HrefToken()];c_mode=1'>Change Game Mode</a><br></p>"
	if(GLOB.master_mode == "secret")
		dat += "<p><a href='byond://?src=[cached_UID];[HrefToken()];f_secret=1'>(Force Secret Mode)</a><br></p>"
	if(GLOB.master_mode == "antag-paradise" || GLOB.secret_force_mode == "antag-paradise")
		dat += "<p><a href='byond://?src=[cached_UID];[HrefToken()];change_weights=1'>Change Antag Weights</a><br></p>"

	dat += "<hr><br>"
	dat += "<a href='byond://?src=[cached_UID];[HrefToken()];spawn_panel=1'>Spawn Panel</a><br>"
	if(marked_datum && istype(marked_datum, /atom))
		dat += "<a href='byond://?src=[cached_UID];[HrefToken()];dupe_marked_datum=1'>Duplicate Marked Datum</a><br>"

	var/datum/browser/popup = new(usr, "game_panel", "<div align='center'>Game Panel</div>", 220, 300)
	popup.set_content(dat.Join(""))
	popup.set_window_options("can_close=1;can_minimize=0;can_maximize=0;can_resize=0;titlebar=1;")
	popup.open()
	return

ADMIN_VERB(toggle_hub, R_SERVER, "Toggle Hub", "Toggles the server's visilibility on the BYOND Hub.", ADMIN_CATEGORY_SERVER)
	world.update_hub_visibility(!GLOB.hub_visibility)

	log_admin("[key_name(user)] has toggled the server's hub status for the round, it is now [(GLOB.hub_visibility?"on":"off")] the hub.")
	message_admins("[key_name_admin(user)] has toggled the server's hub status for the round, it is now [(GLOB.hub_visibility?"on":"off")] the hub.")
	if(GLOB.hub_visibility && !world.reachable)
		message_admins("WARNING: The server will not show up on the hub because byond is detecting that a filewall is blocking incoming connections.")

	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggled Hub Visibility", "[GLOB.hub_visibility ? "Enabled" : "Disabled"]")) // If you are copy-pasting this, ensure the 4th parameter is unique to the new proc!

ADMIN_VERB(restart_server, R_SERVER, "Reboot World", "Restarts the world immediately.", ADMIN_CATEGORY_SERVER)
	// Give an extra popup if they are rebooting a live server
	var/is_live_server = TRUE
	if(user.is_connecting_from_localhost())
		is_live_server = FALSE

	var/list/options = list("Regular Restart", "Hard Restart")
	if(world.TgsAvailable()) // TGS lets you kill the process entirely
		options += "Terminate Process (Kill and restart DD)"

	var/result = input(user, "Select reboot method", "World Reboot", options[1]) as null|anything in options

	if(is_live_server)
		if(alert(user, "WARNING: THIS IS A LIVE SERVER, NOT A LOCAL TEST SERVER. DO YOU STILL WANT TO RESTART", "This server is live", "Restart", "Cancel") != "Restart")
			return FALSE

	if(result)
		BLACKBOX_LOG_ADMIN_VERB("Reboot World")
		var/init_by = "Initiated by [user.holder.fakekey ? "Admin" : user.key]."
		switch(result)

			if("Regular Restart")
				var/delay = tgui_input_number(user, "What delay should the restart have (in seconds)?", "Restart Delay", 5)
				if(!delay)
					return FALSE

				// These are pasted each time so that they dont false send if reboot is cancelled
				log_and_message_admins("has initiated a server restart of type [result]")
				SSticker.delay_end = FALSE // We arent delayed anymore
				SSticker.reboot_helper(init_by, "admin reboot - by [user.key] [user.holder.fakekey ? "(stealth)" : ""]", delay * 10, recorded_reason = "Initiated by Admin.")

			if("Hard Restart")
				log_and_message_admins("has initiated a server restart of type [result]")
				world.Reboot(fast_track = TRUE)

			if("Terminate Process (Kill and restart DD)")
				log_and_message_admins("has initiated a server restart of type [result]")
				world.TgsEndProcess() // Just nuke the entire process if we are royally fucked

ADMIN_VERB(end_round, R_SERVER, "End Round", "Instantly ends the round and brings up the scoreboard, in the same way that wizards dying do.", ADMIN_CATEGORY_SERVER)
	if(SSticker.force_ending)
		return

	var/response = tgui_alert(user, "Are you sure you want to end the round?", "End Round", list("Yes", "No"))
	if(response != "Yes" || SSticker.force_ending)
		return

	var/announcement = sanitize(tgui_input_text(user, "What text should players see announcing the round end? You can skip this entirely.", "Specify Announcement Text", "Shift Has Ended!", encode = FALSE))
	if(SSticker.force_ending)
		return

	log_and_message_admins("has admin ended the round[announcement ? " with message: '[announcement]'" : ""]")
	if(announcement)
		to_chat(world, span_warning("<big><b>[announcement]</b></big>"), confidential = FALSE)
	SSticker.force_ending = TRUE
	BLACKBOX_LOG_ADMIN_VERB("End Round")
	SSticker.mode_result = "admin ended"

ADMIN_VERB(announce, R_ADMIN, "Announce", "Announce your desires to the world.", ADMIN_CATEGORY_EVENTS)
	var/message = tgui_input_text(user, "Глобальное сообщение для отправки:", "Объявление администрации", null, multiline = TRUE, encode = FALSE)
	if(!message)
		return

	if(!check_rights_client(R_SERVER, FALSE, user))
		message = adminscrub(message, 500)

	message = handle_emojis(message)
	message = replacetext(message, "\n", "<br>") // required since we're putting it in a <p> tag
	log_admin("Announce: [key_name(user)] : [message]")
	send_ooc_announcement(message, user.holder.fakekey ? "Администрация" : user.key, play_sound = 'sound/effects/adminhelp.ogg', recorded_title = "Администрация")
	BLACKBOX_LOG_ADMIN_VERB("Announce")

ADMIN_VERB(toggle_ooc, R_ADMIN, "Toggle OOC", "Toggle the OOC channel on or off.", ADMIN_CATEGORY_TOGGLES)
	toggle_ooc()
	log_and_message_admins("toggled OOC.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle OOC")

ADMIN_VERB(toggle_looc, R_ADMIN, "Toggle LOOC", "Toggle the LOOC channel on or off.", ADMIN_CATEGORY_TOGGLES)
	CONFIG_SET(flag/looc_allowed, !CONFIG_GET(flag/looc_allowed))

	if(CONFIG_GET(flag/looc_allowed))
		to_chat(world, "<b>The LOOC channel has been globally enabled!</b>", confidential = FALSE)
	else
		to_chat(world, "<b>The LOOC channel has been globally disabled!</b>", confidential = FALSE)
	log_and_message_admins("toggled LOOC.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle LOOC")

ADMIN_VERB(toggle_dsay, R_ADMIN, "Toggle Dead Say", "Toggle the Dead Say channel for dead players on or off.", ADMIN_CATEGORY_TOGGLES)
	CONFIG_SET(flag/dsay_allowed, !CONFIG_GET(flag/dsay_allowed))

	if(CONFIG_GET(flag/dsay_allowed))
		to_chat(world, "<b>Deadchat has been globally enabled!</b>", confidential = FALSE)
	else
		to_chat(world, "<b>Deadchat has been globally disabled!</b>", confidential = FALSE)
	log_and_message_admins("toggled deadchat.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle Deadchat")

ADMIN_VERB(toggle_ooc_dead, R_ADMIN, "Toggle Dead OOC", "Toggle the OOC channel for dead players on or off.", ADMIN_CATEGORY_TOGGLES)
	CONFIG_SET(flag/dooc_allowed, !(CONFIG_GET(flag/dooc_allowed)))
	if(CONFIG_GET(flag/dooc_allowed))
		to_chat(world, "<b>Dead OOC has been globally enabled!</b>", confidential = FALSE)
	else
		to_chat(world, "<b>Dead OOC has been globally disabled!</b>", confidential = FALSE)
	log_and_message_admins("toggled Dead OOC.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle Dead OOC")

ADMIN_VERB(toggle_emoji, R_ADMIN, "Toggle OOC Emoji", "Toggle OOC Emoji.", ADMIN_CATEGORY_TOGGLES)
	CONFIG_SET(flag/disable_ooc_emoji, !CONFIG_GET(flag/disable_ooc_emoji))

	log_and_message_admins("toggled OOC Emoji.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle OOC Emoji")

ADMIN_VERB(start_now, R_SERVER, "Start Now", "Start the round RIGHT NOW.", ADMIN_CATEGORY_SERVER)
	if(!SSticker)
		tgui_alert(user, "Unable to start the game as it is not set up.")
		return

	if(CONFIG_GET(flag/start_now_confirmation))
		if(tgui_alert(user, "This is a live server. Are you sure you want to start now?", "Start game", list("Yes", "No")) != "Yes")
			return

	if(SSticker.current_state == GAME_STATE_PREGAME || SSticker.current_state == GAME_STATE_STARTUP)
		SSticker.force_start = TRUE
		log_admin("[user.key] has started the game.")
		var/msg = ""
		if(SSticker.current_state == GAME_STATE_STARTUP)
			msg = " (The server is still setting up, but the round will be started as soon as possible.)"
		message_admins(span_darkmblue("[user.key] has started the game.[msg]"))
		BLACKBOX_LOG_ADMIN_VERB("Start Game")
		return 1
	else
		to_chat(user, "<span style='color: red;'>Error: Start Now: Game has already started.</span>", confidential = TRUE)
		return

ADMIN_VERB(toggle_enter, R_SERVER, "Toggle Entering", "Toggle the ability to enter the game.", ADMIN_CATEGORY_TOGGLES)
	GLOB.enter_allowed = !( GLOB.enter_allowed )
	if(!( GLOB.enter_allowed))
		to_chat(world, "<b>New players may no longer enter the game.</b>", confidential = FALSE)
	else
		to_chat(world, "<b>New players may now enter the game.</b>", confidential = FALSE)
	log_and_message_admins("toggled new player game entering.")
	world.update_status()
	BLACKBOX_LOG_ADMIN_VERB("Toggle Entering")

ADMIN_VERB(toggle_ai_role, R_EVENT, "Toggle AI", "People can't be AI.", ADMIN_CATEGORY_TOGGLES)
	CONFIG_SET(flag/allow_ai, !CONFIG_GET(flag/allow_ai))
	if(!CONFIG_GET(flag/allow_ai))
		to_chat(world, "<b>The AI job is no longer chooseable.</b>", confidential = FALSE)
	else
		to_chat(world, "<b>The AI job is chooseable now.</b>", confidential = FALSE)
	log_and_message_admins("toggled AI allowed.")
	world.update_status()
	BLACKBOX_LOG_ADMIN_VERB("Toggle AI")

ADMIN_VERB(toggle_respawn, R_SERVER, "Toggle Respawn", "Toggle the ability to respawn.", ADMIN_CATEGORY_TOGGLES)
	GLOB.abandon_allowed = !( GLOB.abandon_allowed )
	if(GLOB.abandon_allowed)
		to_chat(world, "<b>You may now respawn.</b>", confidential = FALSE)
	else
		to_chat(world, "<b>You may no longer respawn :(</b>", confidential = FALSE)
	log_and_message_admins("toggled respawn to [GLOB.abandon_allowed ? "On" : "Off"].")
	world.update_status()
	BLACKBOX_LOG_ADMIN_VERB("Toggle Respawn")

ADMIN_VERB(delay, R_SERVER, "Delay Pre-Game", "Delay the game start.", ADMIN_CATEGORY_SERVER)
	if(!SSticker || SSticker.current_state != GAME_STATE_PREGAME)
		SSticker.delay_end = !SSticker.delay_end
		log_and_message_admins("[SSticker.delay_end ? "delayed the round end" : "has made the round end normally"].")
		if(SSticker.delay_end)
			SSticker.real_reboot_time = 0 // Immediately show the "Admin delayed round end" message
		return //alert("Round end delayed", null, null, null, null, null)
	if(SSticker.ticker_going)
		SSticker.ticker_going = FALSE
		SSticker.delay_end = TRUE
		to_chat(world, "<b>The game start has been delayed.</b>", confidential = FALSE)
		log_admin("[key_name(user)] delayed the game.")
	else
		SSticker.ticker_going = TRUE
		to_chat(world, "<b>The game will start soon.</b>", confidential = FALSE)
		log_admin("[key_name(user)] removed the delay.")
	BLACKBOX_LOG_ADMIN_VERB("Delay")

/**
 * A proc that return whether the mob is a "Special Character" aka Antagonist
 *
 * Arguments:
 * * M - the mob you're checking
 */
/proc/is_special_character(mob/M)
	if(!SSticker.mode)
		return FALSE
	if(!istype(M))
		return FALSE
	if(isrobot(M))
		var/mob/living/silicon/robot/R = M
		if(R.emagged)
			return TRUE
	if(M.mind?.special_role)//If they have a mind and special role, they are some type of traitor or antagonist.
		return TRUE
	return FALSE

/**
 * A proc that return an array of capitalized strings containing name of the antag types they are
 *
 * Arguments:
 * * M - the mob you're checking
 */
/proc/get_antag_type_strings_list(mob/M) // return an array of all the antag types they are with name
	var/list/antag_list = list()

	if(!SSticker.mode || !istype(M) || !M.mind)
		return FALSE

	if(M.mind in SSticker.mode.head_revolutionaries)
		antag_list += "Head Rev"
	if(M.mind in SSticker.mode.revolutionaries)
		antag_list += "Revolutionary"
	if(M.mind in SSticker.mode.cult)
		antag_list += "Cultist"
	if(M.mind.has_antag_datum(/datum/antagonist/nuclear_operative))
		antag_list += "Nuclear Operative"
	if(M.mind in SSticker.mode.wizards)
		antag_list += "Wizard"
	if(M.mind in SSticker.mode.changelings)
		antag_list += "Changeling"
	if(M.mind in SSticker.mode.abductors)
		antag_list += "Abductor"
	if(M.mind.has_antag_datum(/datum/antagonist/vampire))
		antag_list += "Vampire"
	if(M.mind.has_antag_datum(/datum/antagonist/mindflayer))
		antag_list += "Mindflayer"
	if(M.mind.has_antag_datum(/datum/antagonist/mindslave/thrall))
		antag_list += "Vampire Thrall"
	if(M.mind.has_antag_datum(/datum/antagonist/traitor))
		antag_list += "Traitor"
	if(M.mind.has_antag_datum(/datum/antagonist/mindslave, FALSE))
		antag_list += "Mindslave"
	if(isrobot(M))
		var/mob/living/silicon/robot/R = M
		if(R.emagged)
			antag_list += "Emagged Borg"
	if(!length(antag_list) && M.mind.special_role) // Snowflake check. If none of the above but still special, then other antag. Technically not accurate.
		antag_list += "Other Antag(s)"
	return antag_list

/**
 * A proc that return a string containing all the singled out antags . Empty string if not antag
 *
 * Usually, you'd return a FALSE, but since this is consumed by javascript you're in
 * for a world of hurt if you pass a byond FALSE which get converted into a fucking string anyway and pass for TRUE in check. Fuck.
 * It always append "(May be other antag)"
 *
 * Arguments:
 * * M - the mob you're checking
 */
/proc/get_antag_type_truncated_plaintext_string(mob/M as mob)
	var/list/antag_list = get_antag_type_strings_list(M)

	if(length(antag_list))
		return antag_list.Join(" &amp; ") + " " + "(May be other antag)"

	return ""

ADMIN_VERB(spawn_atom, R_SPAWN, "Spawn", "Spawn an atom.", ADMIN_CATEGORY_DEBUG)
	VERB_ARG(object, VERB_ARG_TYPE_TYPEPATH, VERB_ARG_SOURCE_INPUT)
	var/static/list/atom_types
	if(isnull(atom_types))
		atom_types = subtypesof(/atom)

	var/chosen_path = null
	var/list/preparsed = null
	if(object)
		preparsed = splittext(object, ":")
		var/list/matches = filter_fancy_list(atom_types, preparsed[1])
		if(length(matches) == 1)
			chosen_path = matches[1]

	if(!chosen_path)
		var/datum/spawn_menu/menu = user.holder.spawn_menu
		if(!menu)
			menu = new()
			user.holder.spawn_menu = menu
		menu.init_value = object
		menu.ui_interact(user.mob)
		BLACKBOX_LOG_ADMIN_VERB("Spawn Atom")
		return TRUE

	var/amount = 1
	if(length(preparsed) > 1)
		amount = clamp(text2num(preparsed[2]), 1, ADMIN_SPAWN_CAP)

	var/turf/target_turf = get_turf(user.mob)
	if(ispath(chosen_path, /turf))
		target_turf.ChangeTurf(chosen_path)
	else
		for(var/i in 1 to amount)
			var/atom/spawned = new chosen_path(target_turf)
			spawned.flags |= ADMIN_SPAWNED

	log_and_message_admins("spawned [amount] x [chosen_path] at [AREACOORD(user.mob)]")
	BLACKBOX_LOG_ADMIN_VERB("Spawn Atom")
	return TRUE

ADMIN_VERB(spawn_atom_pod, R_SPAWN, "PodSpawn", "Spawn an atom via supply drop.", ADMIN_CATEGORY_DEBUG)
	VERB_ARG(object, VERB_ARG_TYPE_TYPEPATH, VERB_ARG_SOURCE_INPUT)
	var/chosen = pick_closest_path(object)
	if(!chosen)
		return
	var/turf/target_turf = get_turf(user.mob)

	if(ispath(chosen, /turf))
		target_turf.ChangeTurf(chosen)
	else
		var/obj/structure/closet/supplypod/pod = podspawn(list(
			"target" = target_turf,
			"path" = /obj/structure/closet/supplypod/centcompod,
		))
		//we need to set the admin spawn flag for the spawned items so we do it outside of the podspawn proc
		var/atom/A = new chosen(pod)
		A.flags |= ADMIN_SPAWNED

	log_admin("[key_name(user)] pod-spawned [chosen] at [AREACOORD(user.mob)]")
	BLACKBOX_LOG_ADMIN_VERB("Podspawn Atom")

ADMIN_VERB(spawn_cargo, R_SPAWN, "Spawn Cargo", "Spawn a cargo crate.", ADMIN_CATEGORY_DEBUG)
	VERB_ARG(object, VERB_ARG_TYPE_TYPEPATH, VERB_ARG_SOURCE_INPUT)
	var/chosen = pick_closest_path(object, make_types_fancy(subtypesof(/datum/supply_order) + subtypesof(/datum/syndie_supply_packs)))
	if(!chosen)
		return
	var/datum/supply_order/order = (chosen in typecacheof(/datum/supply_packs))? new /datum/supply_order : new /datum/syndie_supply_order
	order.ordernum = 0
	order.object = new chosen
	order.orderedby = "ОШИБКА"
	order.orderedbyRank = "ОШИБКА"
	order.crates = 1
	order.createObject(get_turf(user.mob))

	log_admin("[key_name(user)] spawned cargo pack [chosen] at [AREACOORD(user.mob)]")
	BLACKBOX_LOG_ADMIN_VERB("Spawn Cargo")

ADMIN_VERB(show_traitor_panel, R_ADMIN|R_MOD, "Show Traitor Panel", ADMIN_VERB_NO_DESCRIPTION, ADMIN_CATEGORY_HIDDEN)
	VERB_ARG_TYPED(target_mob, VERB_ARG_TYPE_MOB, VERB_ARG_SOURCE_WORLD, /mob)
	var/datum/mind/target_mind = target_mob.mind
	if(!target_mind)
		to_chat(user, "This mob has no mind!", confidential = TRUE)
		return
	if(!istype(target_mob) && !istype(target_mind))
		to_chat(user, "This can only be used on instances of type /mob and /mind", confidential = TRUE)
		return
	target_mind.edit_memory()
	BLACKBOX_LOG_ADMIN_VERB("Show Traitor Panel")

ADMIN_VERB(toggle_guests, R_SERVER, "Toggle Guests", "Toggle the ability for guests to enter the game.", ADMIN_CATEGORY_TOGGLES)
	GLOB.guests_allowed = !( GLOB.guests_allowed )
	if(!( GLOB.guests_allowed))
		to_chat(world, "<b>Guests may no longer enter the game.</b>", confidential = FALSE)
	else
		to_chat(world, "<b>Guests may now enter the game.</b>", confidential = FALSE)
	log_and_message_admins("toggled guests game entering [GLOB.guests_allowed ? "" : "dis"]allowed.")
	BLACKBOX_LOG_ADMIN_VERB("Toggle Guests")

/datum/admins/proc/output_ai_laws()
	var/ai_number = 0
	var/list/messages = list()
	for(var/mob/living/silicon/S in GLOB.mob_list)
		if(istype(S, /mob/living/silicon/decoy) && !S.client)
			continue
		ai_number++
		if(isAI(S))
			messages += "<b>AI [key_name(S, TRUE)]'s laws:</b>"
		else if(isrobot(S))
			var/mob/living/silicon/robot/R = S
			messages += "<b>CYBORG [key_name(S, TRUE)]'s [R.connected_ai?"(Slaved to: [R.connected_ai])":"(Independent)"] laws:</b>"
		else if(ispAI(S))
			var/mob/living/silicon/pai/P = S
			messages += "<b>pAI [key_name(S, TRUE)]'s laws:</b>"
			messages += "[P.pai_law0]"
			if(P.pai_laws)
				messages += "[P.pai_laws]"
			continue // Skip showing normal silicon laws for pAIs - they don't have any
		else
			messages += "<b>SILICON [key_name(S, TRUE)]'s laws:</b>"

		if(S.laws == null)
			messages += "[key_name(S, TRUE)]'s laws are null. Contact a coder."
		else
			messages += S.laws.return_laws_text()
	if(!ai_number)
		messages += "<b>No AI's located.</b>" //Just so you know the thing is actually working and not just ignoring you.

	to_chat(usr, boxed_message(messages.Join("\n")), confidential = TRUE)

	log_and_message_admins("checked the AI laws")

/client/proc/update_mob_sprite(mob/living/carbon/human/H as mob)
	if(!check_rights(R_ADMIN))
		return

	if(istype(H))
		H.regenerate_icons()

/proc/formatJumpTo(location, where="")
	var/turf/loc
	if(isturf(location))
		loc = location
	else
		loc = get_turf(location)
	if(where=="")
		where=formatLocation(loc)
	return "<a href='byond://?_src_=holder;[HrefToken()];adminplayerobservecoodjump=1;X=[loc.x];Y=[loc.y];Z=[loc.z]'>[where]</a>"

/proc/formatLocation(location)
	var/turf/loc
	if(isturf(location))
		loc = location
	else
		loc = get_turf(location)
	var/area/A = get_area(location)
	return "[A.name] - [loc.x],[loc.y],[loc.z]"

/proc/formatPlayerPanel(mob/U, text="PP")
	return "[ADMIN_PP(U,"[text]")]"

//Kicks all the clients currently in the lobby. The second parameter (kick_only_afk) determins if an is_afk() check is ran, or if all clients are kicked
//defaults to kicking everyone (afk + non afk clients in the lobby)
//returns a list of ckeys of the kicked clients
/proc/kick_clients_in_lobby(message, kick_only_afk = 0)
	var/list/kicked_client_names = list()
	for(var/client/C in GLOB.clients)
		if(isnewplayer(C.mob))
			if(kick_only_afk && !C.is_afk())	//Ignore clients who are not afk
				continue
			if(message)
				to_chat(C, message, confidential = TRUE)
			kicked_client_names.Add("[C.ckey]")
			qdel(C)
	return kicked_client_names

//returns 1 to let the dragdrop code know we are trapping this event
//returns 0 if we don't plan to trap the event
/datum/admins/proc/cmd_ghost_drag(mob/dead/observer/frommob, atom/tothing)
	if(!istype(frommob))
		return //extra sanity check to make sure only observers are shoved into things

	//same as assume-direct-control perm requirements.
	if(!check_rights(R_VAREDIT, FALSE)) //no varedit, check if they have r_admin and r_debug
		if(!check_rights(R_ADMIN|R_DEBUG, FALSE)) //if they don't have r_admin and r_debug, return
			return FALSE //otherwise, if they have no varedit, but do have r_admin and r_debug, execute the rest of the code

	if(!frommob.ckey)
		return FALSE

	if(isitem(tothing))
		var/mob/living/toitem = tothing

		var/ask = tgui_alert(usr, "Вы уверены, что хотите разрешить [frommob]([frommob.key]) управлять [toitem.declent_ru(INSTRUMENTAL)]?", "Поместить призрака управлять предметом?", list("Да", "Нет"))
		if(ask != "Да")
			return TRUE

		if(!frommob || !toitem) //make sure the mobs don't go away while we waited for a response
			return TRUE

		var/mob/living/simple_animal/possessed_object/tomob = new(toitem)

		log_and_message_admins("has put [frommob.ckey] in control of [tomob.name].")
		BLACKBOX_LOG_ADMIN_VERB("Ghost Drag")

		tomob.possess_by_player(frommob.ckey)
		qdel(frommob)

	if(isliving(tothing))
		var/mob/living/tomob = tothing

		var/question = ""
		if(tomob.ckey)
			question = "У этого существа уже есть пользователь ([tomob.key]), который управляет им! "
		question += "Вы уверены, что хотите разрешить [frommob.name]([frommob.key]) управлять [tomob]?"

		var/ask = tgui_alert(usr, question, "Поместить призрака управлять существом?", list("Да", "Нет"))
		if(ask != "Да")
			return TRUE

		if(!frommob || !tomob) //make sure the mobs don't go away while we waited for a response
			return TRUE

		if(tomob.client) //no need to ghostize if there is no client
			tomob.ghostize(0)

		log_and_message_admins("has put [frommob.ckey] in control of [tomob.name].")
		BLACKBOX_LOG_ADMIN_VERB("Ghost Drag")

		tomob.possess_by_player(frommob.ckey)
		qdel(frommob)

		return TRUE

	if(istype(tothing, /obj/structure/AIcore/deactivated))

		var/question = "Вы уверены, что хотите разрешить [frommob.name]([frommob.key]) управлять пустым ядром ИИ?"

		var/ask = tgui_alert(usr, question, "Поместить призрака управлять пустым ядром ИИ?", list("Да", "Нет"))
		if(ask != "Да")
			return TRUE

		if(QDELETED(frommob) || QDELETED(tothing)) //make sure the mobs don't go away while we waited for a response
			return TRUE

		log_and_message_admins("has put [frommob.ckey] in control of an empty AI core.")
		BLACKBOX_LOG_ADMIN_VERB("Ghost Drag")

		var/transfer_key = frommob.key // frommob is qdel'd in frommob.AIize()
		var/mob/living/silicon/ai/ai_character = frommob.AIize()
		ai_character.possess_by_player(transfer_key) // this wont occur in mind transferring if the mind is not active, which causes some weird stuff. This fixes it.
		GLOB.empty_playable_ai_cores -= tothing

		ai_character.forceMove(get_turf(tothing))
		ai_character.view_core()

		qdel(tothing)

		return TRUE

// Returns a list of the number of admins in various categories
// result[1] is the number of staff that match the rank mask and are active
// result[2] is the number of staff that do not match the rank mask
// result[3] is the number of staff that match the rank mask and are inactive
/proc/staff_countup(rank_mask = R_BAN)
	var/list/result = list(0, 0, 0)
	for(var/client/X in GLOB.admins)
		if(rank_mask && !check_rights_client(rank_mask, FALSE, X))
			result[2]++
			continue
		if(X.holder.fakekey)
			result[2]++
			continue
		if(X.is_afk())
			result[3]++
			continue
		result[1]++
	return result

ADMIN_VERB(admin_change_title_screen, R_EVENT, "Title Screen: Change", "Enables an admin to upload a new titlescreen image.", ADMIN_CATEGORY_FUN)
	log_admin("[key_name(user)] is changing the title screen.")
	message_admins("[key_name_admin(user)] is changing the title screen.")

	switch(tgui_alert(user, "Изменить изображение в лобби?", "Лобби", list("Сменить", "Сбросить", "Отмена")))
		if("Сменить")
			var/file = input(user) as icon|null
			if(!file)
				return

			SStitle.set_title_image(file)
		if("Сбросить")
			SStitle.set_title_image()
		if("Отмена")
			return
	BLACKBOX_LOG_ADMIN_VERB("Admin Change Title Screen")

ADMIN_VERB(change_title_screen_notice, R_EVENT, "Title Screen: Set Notice", "Sets a titlescreen notice, a big red text on the main screen.", ADMIN_CATEGORY_FUN)
	log_admin("[key_name(user)] is setting the title screen notice.")
	message_admins("[key_name_admin(user)] is setting the title screen notice.")

	var/new_notice = tgui_input_text(user, "Введите новое сообщение для лобби:", "Уведомление в лобби")
	if(isnull(new_notice))
		return

	SStitle.set_notice(new_notice)

	for(var/mob/new_player/new_player in GLOB.player_list)
		SEND_SOUND(new_player,  sound('sound/items/bikehorn.ogg'))
	BLACKBOX_LOG_ADMIN_VERB("Change Title Screen Notice")

ADMIN_VERB(change_title_screen_html, R_DEBUG, "Title Screen: Set HTML", "An admin debug command that enables you to change the HTML on the go.", ADMIN_CATEGORY_FUN)
	log_admin("[key_name(user)] is setting the title screen HTML.")
	message_admins("[key_name_admin(user)] is setting the title screen HTML.")

	var/new_html = tgui_input_text(user, "Введите нужный HTML (ВНИМАНИЕ: ВЫ СКОРЕЕ ВСЕГО ЧТО-ТО СЛОМАЕТЕ!!!)", "РИСКОВАННО: ИЗМЕНЕНИЕ HTML ЛОББИ", max_length = 99999, multiline = TRUE, encode = FALSE)
	if(isnull(new_html))
		return

	if(tgui_alert(user, "Всё ли верно? Нигде не ошиблись? Возврата нет!", "Одумайся...", list("Рискнём", "Пожалуй нет...")) != "Рискнём")
		return

	SStitle.set_title_html(new_html)

	message_admins("[key_name_admin(user)] has changed the title screen HTML.")
	BLACKBOX_LOG_ADMIN_VERB("Change Title Screen HTML")
