	////////////
	//SECURITY//
	////////////

#define UPLOAD_LIMIT 10485760 //Restricts client uploads to the server to 10MB //Boosted this thing. What's the worst that can happen?
#define MIN_CLIENT_VERSION 516 // Minimum byond major version required to play.
									//I would just like the code ready should it ever need to be used.
#define SUGGESTED_CLIENT_VERSION 516 // only integers (e.g: 513, 514) are useful here. This is the part BEFORE the ".", IE 513 out of 513.1536
#define SUGGESTED_CLIENT_BUILD 1694 // only integers (e.g: 1536, 1539) are useful here. This is the part AFTER the ".", IE 1536 out of 513.1536

#define SSD_WARNING_TIMER 30 // cycles, not seconds, so 30=60s

#define LIMITER_SIZE 5
#define CURRENT_SECOND 1
#define SECOND_COUNT 2
#define CURRENT_MINUTE 3
#define MINUTE_COUNT 4
#define ADMINSWARNED_AT 5

	/*
	When somebody clicks a link in game, this Topic is called first.
	It does the stuff in this proc and  then is redirected to the Topic() proc for the src=[0xWhatever]
	(if specified in the link). ie locate(hsrc).Topic()

	Such links can be spoofed.

	Because of this certain things MUST be considered whenever adding a Topic() for something:
		- Can it be fed harmful values which could cause runtimes?
		- Is the Topic call an admin-only thing?
		- If so, does it have checks to see if the person who called it (usr.client) is an admin?
		- Are the processes being called by Topic() particularly laggy?
		- If so, is there any protection against somebody spam-clicking a link?
	If you have any  questions about this stuff feel free to ask. ~Carn
	*/
/client/Topic(href, href_list, hsrc)
	if(!usr || usr != mob)	//stops us calling Topic for somebody else's client. Also helps prevent usr=null
		return

	// src should always be a UID; if it isn't, warn instead of failing entirely
	if(href_list["src"])
		hsrc = locate_topic_src(href_list["src"])
		if(hsrc && findtext(href_list["src"], "\[0x", 1, 4))
			var/hsrc_info = datum_info_line(hsrc) || "[hsrc]"
			stack_trace("Got \\ref-based src in topic from [src] for [hsrc_info], should be UID: [href]")

	// asset_cache
	var/asset_cache_job
	if(href_list["asset_cache_confirm_arrival"])
		asset_cache_job = asset_cache_confirm_arrival(href_list["asset_cache_confirm_arrival"])
		if(!asset_cache_job)
			return

	// Rate limiting
	var/mtl = CONFIG_GET(number/minute_topic_limit)
	if(!holder && (href_list["window_id"] != "statbrowser") && mtl) // Admins are allowed to spam click, deal with it.
		var/minute = round(world.time, 600)
		if(!topiclimiter)
			topiclimiter = new(LIMITER_SIZE)
		if(minute != topiclimiter[CURRENT_MINUTE])
			topiclimiter[CURRENT_MINUTE] = minute
			topiclimiter[MINUTE_COUNT] = 0

		topiclimiter[MINUTE_COUNT] += 1
		if(topiclimiter[MINUTE_COUNT] > mtl)
			var/msg = "Ваше предыдущее действие было проигнорировано, потому что вы совершили слишком много действий за минуту."
			if(minute != topiclimiter[ADMINSWARNED_AT]) //only one admin message per-minute. (if they spam the admins can just boot/ban them)
				topiclimiter[ADMINSWARNED_AT] = minute
				msg += " Администраторы были уведомлены."
				add_game_logs("has hit the per-minute topic limit of [mtl] topic calls in a given game minute", src)
				message_admins("[ADMIN_LOOKUPFLW(usr)] Has hit the per-minute topic limit of [mtl] topic calls in a given game minute")
			to_chat(src, span_danger("[msg]"), confidential = TRUE)
			return

	var/stl = CONFIG_GET(number/second_topic_limit)
	if(!holder && stl) // Admins are allowed to spam click, deal with it.
		var/second = round(world.time, 10)
		if(!topiclimiter)
			topiclimiter = new(LIMITER_SIZE)
		if(second != topiclimiter[CURRENT_SECOND])
			topiclimiter[CURRENT_SECOND] = second
			topiclimiter[SECOND_COUNT] = 0

		topiclimiter[SECOND_COUNT] += 1
		if(topiclimiter[SECOND_COUNT] > stl)
			to_chat(src, span_danger("Ваше предыдущее действие было проигнорировано, потому что вы совершили слишком много действий за секунду."), confidential = TRUE)
			return

	//search the href for script injection
	if(findtext(href,"<script",1,0))
		log_world("Attempted use of scripts within a topic call, by [src]")
		stack_trace("Attempted use of scripts within a topic call, by [src]")
		message_admins("Attempted use of scripts within a topic call, by [src]")
		return

	//Admin PM
	if(href_list["priv_msg"])
		var/ckey_txt = href_list["priv_msg"]

		cmd_admin_pm(ckey_txt, null, href_list["type"], ticket_id = text2num(href_list["ticket_id"]))
		return

	if(href_list["discord_msg"])
		if(!holder && received_discord_pm < world.time - 6000) // Worse they can do is spam discord for 10 minutes
			to_chat(usr, span_warning("Вы больше не можете воспользоваться этой функцией, так как с момента ответа администратора Discord прошло более 10 минут."), confidential = TRUE)
			return
		if(check_mute(ckey, MUTE_ADMINHELP))
			to_chat(usr, span_warning("Вы не можете воспользоваться этой функцией, поскольку ваш клиент был отключён от возможности отправлять сообщения администраторам в Discord."), confidential = TRUE)
			return
		cmd_admin_discord_pm()
		return

	//Logs all hrefs
	if(config && CONFIG_GET(flag/log_hrefs))
		log_href("[src] (usr:[usr]\[[COORD(usr)]\]) : [hsrc ? "[hsrc] " : ""][href]")

	if(href_list["commandbar_typing"])
		handle_commandbar_typing(href_list)

	switch(href_list["_src_"])
		if("holder")	hsrc = holder
		if("usr")		hsrc = mob
		if("prefs")		return prefs.process_link(usr,href_list)
		if("vars")		return view_var_Topic(href,href_list,hsrc)

	if(href_list["ssdwarning"])
		ssd_warning_acknowledged = TRUE
		to_chat(src, span_notice("Предупреждение об SSD подтверждено."), confidential = TRUE)
		return	//Otherwise, we will get 30+ messages of acknowledgement.
	if(href_list["link_forum_account"])
		link_forum_account()
		return // prevents a recursive loop where the ..() 5 lines after this makes the proc endlessly re-call itself

	if(href_list["__keydown"])
		var/keycode = href_list["__keydown"]
		if(keycode)
			keyDown(keycode)
		return

	if(href_list["__keyup"])
		var/keycode = href_list["__keyup"]
		if(keycode)
			keyUp(keycode)
		return

	// Tgui Topic middleware
	if(tgui_Topic(href_list))
		return

	if(href_list["reload_statbrowser"])
		stat_panel.reinitialize()

	if(href_list["reload_tguipanel"])
		nuke_chat(show_panel = FALSE)

	//byond bug ID:2256651
	if(asset_cache_job && (asset_cache_job in completed_asset_jobs))
		to_chat(src, span_danger(" Обнаружена ошибка в получении ресурсов вашим клиентом. Попытка исправления.... (Если вы продолжаете видеть эти сообщения, возможно, вам стоит закрыть Byond и подключиться заново.)"), confidential = TRUE)
		src << browse("...", "window=asset_cache_browser")
		return

	if(href_list["asset_cache_preload_data"])
		asset_cache_preload_data(href_list["asset_cache_preload_data"])
		return

	switch(href_list["action"])
		if("openLink")
			src << link(href_list["link"])

	//fun fact: Topic() acts like a verb and is executed at the end of the tick like other verbs. So we have to queue it if the server is
	//overloaded
	if(hsrc && hsrc != holder && DEFAULT_TRY_QUEUE_VERB(VERB_CALLBACK(src, PROC_REF(_Topic), hsrc, href, href_list)))
		return

	..()	//redirect to hsrc.Topic()

///dumb workaround because byond doesnt seem to recognize the Topic() typepath for /datum/proc/Topic() from the client Topic,
///so we cant queue it without this
/client/proc/_Topic(datum/hsrc, href, list/href_list)
	return hsrc.Topic(href, href_list)

/client/proc/is_content_unlocked()
	if(!prefs.unlock_content)
		to_chat(src, "Станьте участником BYOND, чтобы получить доступ к преимуществам и возможностям, а также поддержать движок, на котором работает эта игра. <a href='http://www.byond.com/membership'>Нажмите здесь, чтобы узнать больше.</a>.", confidential = TRUE)
		return 0
	return 1

//Like for /atoms, but clients are their own snowflake FUCK
/client/proc/setDir(newdir)
	dir = newdir

/client/vv_edit_var(var_name, var_value)
	switch(var_name)
		if(NAMEOF(src, holder))
			return FALSE
		if(NAMEOF(src, ckey))
			return FALSE
		if(NAMEOF(src, key))
			return FALSE
		// With these a player could hide from the game and not from the recording
		if(NAMEOF(src, recorded_key), NAMEOF(src, recorded_key_refused))
			return FALSE
		if(NAMEOF(src, view))
			view_size.setDefault(var_value)
			return TRUE
	return ..()

/client/proc/rescale_view(change, min, max)
	view_size.setTo(clamp(change, min, max), clamp(change, min, max))

/client/proc/handle_spam_prevention(message, mute_type, throttle = 0)
	if(throttle)
		if((last_message_time + throttle > world.time) && !check_rights(R_ADMIN, FALSE))
			var/wait_time = round(((last_message_time + throttle) - world.time) / 10, 1)
			to_chat(src, span_danger("Вы слишком быстро отправляете сообщения. Пожалуйста, подождите [wait_time] секунд[DECL_U_Y_0(wait_time)] перед отправкой нового сообщения."), confidential = TRUE)
			return 1
		last_message_time = world.time
	if(CONFIG_GET(flag/automute_on) && !check_rights(R_ADMIN, FALSE) && last_message == message)
		last_message_count++
		if(SEND_SIGNAL(mob, COMSIG_MOB_AUTOMUTE_CHECK, src, last_message, mute_type) & WAIVE_AUTOMUTE_CHECK)
			return FALSE
		if(last_message_count >= SPAM_TRIGGER_AUTOMUTE)
			to_chat(src, span_danger("Вы достигли предела допустимого количества одинаковых сообщений, который был установлен спам-фильтром. Система автоматически отключила вашу отправку."), confidential = TRUE)
			cmd_admin_mute(mob, mute_type, 1)
			return 1
		if(last_message_count >= SPAM_TRIGGER_WARNING)
			to_chat(src, span_danger("Вы приближаетесь к пределу, который устанавливает спам-фильтр для одинаковых сообщений."), confidential = TRUE)
			return 0
	else
		last_message = message
		last_message_count = 0
		return 0

//This stops files larger than UPLOAD_LIMIT being sent from client to server via input(), client.Import() etc.
/client/AllowUpload(filename, filelength)
	if(filelength > UPLOAD_LIMIT)
		to_chat(src, span_red("Ошибка: AllowUpload(): Загрузка слишком большого файла. Ограничение на загрузку: [UPLOAD_LIMIT/1024]КБ."), confidential = TRUE)
		return FALSE
	return TRUE

	///////////
	//CONNECT//
	///////////
/client/New(TopicData)
	var/tdata = TopicData //save this for later use
	TopicData = null //Prevent calls to client.Topic from connect

	stat_panel = new(src, "statbrowser")
	stat_panel.subscribe(src, PROC_REF(on_stat_panel_message))
	emote_panel = new(src, "statemotes")

	// Create a PM tracker bound to this ckey.
	pm_tracker = new(ckey)

	//kill old tgui panel
	winset(src, OUTPUT_SELECTOR_LEGACY_OUTPUT_SELECTOR, "left=output_legacy")
	tgui_panel = new(src, "browseroutput")
	tgui_say = new(src, "tgui_say")

	initialize_commandbar_spy()

	set_right_click_menu_mode(TRUE)

	if(connection != "seeker") //Invalid connection type.
		return null

	if(byond_version < MIN_CLIENT_VERSION) // Too out of date to play at all. Unfortunately, we can't send them a message here.
		version_blocked = TRUE

	if(byond_build < CONFIG_GET(number/minimum_client_build))
		version_blocked = TRUE

	var/show_update_prompt = FALSE
	if(byond_version < SUGGESTED_CLIENT_VERSION) // Update is suggested, but not required.
		show_update_prompt = TRUE
	else if(byond_version == SUGGESTED_CLIENT_VERSION && byond_build < SUGGESTED_CLIENT_BUILD)
		show_update_prompt = TRUE

	// Actually sent to client much later, so it appears after MOTD.
	to_chat(src, span_warning("Если вы видите чёрный экран, это означает, что процесс загрузки ещё продолжается. Пожалуйста, подождите немного, пока не появится начальный экран."), confidential = TRUE)

	GLOB.directory[ckey] = src

	if(GLOB.persistent_clients_by_ckey[ckey])
		persistent_client = GLOB.persistent_clients_by_ckey[ckey]
		persistent_client.byond_build = byond_build
		persistent_client.byond_version = byond_version
	else
		persistent_client = new(ckey)
		persistent_client.byond_build = byond_build
		persistent_client.byond_version = byond_version

	if(byond_version >= 516)
		winset(src, null, list("browser-options" = "+find"))
		winset(src, null, list("browser-options" = "+refresh"))

	//Admin Authorisation
	// Automatically makes localhost connection an admin
	if(!CONFIG_GET(flag/disable_localhost_admin))
		if(is_connecting_from_localhost())
			new /datum/admins("!LOCALHOST!", R_HOST, ckey) // Makes localhost rank
	holder = GLOB.admin_datums[ckey]
	if(holder)
		GLOB.admins += src
		holder.owner = src
	// Before anything can sleep: a tick in between would record the real key of who hides
	if(REPLAY_RECORDING)
		SSreplays.update_hiding(src, tells_again = FALSE)

	// We have a holder. Inform the relevant places
	INVOKE_ASYNC(src, PROC_REF(announce_join))

	//preferences datum - also holds some persistant data for the client (because we may as well keep these datums to a minimum)
	prefs = GLOB.preferences_datums[ckey]
	if(!prefs)
		prefs = new /datum/preferences(src)
		GLOB.preferences_datums[ckey] = prefs
	else
		prefs.parent = src
	if(REPLAY_RECORDING)
		SSreplays.record_volume_mixer(src)

	if(SSinput.initialized)
		set_macros()

	prefs.init_keybindings(prefs.keybindings_overrides) //The earliest sane place to do it where prefs are not null, if they are null you can't do crap at lobby
	prefs.last_ip = address				//these are gonna be used for banning
	prefs.last_id = computer_id			//these are gonna be used for banning
	if(prefs.clientfps)
		fps = prefs.clientfps
	else
		fps = CONFIG_GET(number/clientfps)

	// Check if the client has or has not accepted TOS
	check_tos_consent()

	#ifdef MULTIINSTANCE
	// This sleeps so it has to go here. Dont fucking move it.
	SSinstancing.update_playercache(ckey)
	#endif

	// This has to go here to avoid issues
	// If you sleep past this point, you will get SSinput errors as well as goonchat errors
	// DO NOT STUFF RANDOM SQL QUERIES BELOW THIS POINT WITHOUT USING `INVOKE_ASYNC()` OR SIMILAR
	// YOU WILL BREAK STUFF. SERIOUSLY. -aa07
	GLOB.clients += src

	if((world.address == address || !address) && !GLOB.host)
		GLOB.host = key
		world.update_status()

	if(holder)
		add_admin_verbs()
		// Must be async because any sleeps (happen in sql queries) will break connectings clients
		INVOKE_ASYNC(src, PROC_REF(admin_memo_output), "Show", FALSE, TRUE)

	// Forcibly enable hardware-accelerated graphics, as we need them for the lighting overlays.
	winset(src, null, "command=\".configure graphics-hwmode on\"")

	// Try doing this before mob login
	generate_clickcatcher()
	apply_clickcatcher()

	connection_time = world.time
	connection_realtime = world.realtime
	connection_timeofday = world.timeofday
	log_client_to_db(tdata)
	. = ..()	//calls mob.Login()

	INVOKE_ASYNC(src, PROC_REF(acquire_dpi))
	if(ckey in GLOB.clientmessages)
		for(var/message in GLOB.clientmessages[ckey])
			to_chat(src, message, confidential = TRUE)
		GLOB.clientmessages.Remove(ckey)

	if(SSinput.initialized)
		set_macros()

	// Initialize tgui panel
	tgui_panel.initialize()
	// Initialize stat panel
	stat_panel.initialize(
		inline_html = file2text('html/statbrowser.html'),
		inline_js = file2text('html/statbrowser.js'),
		inline_css = file2text('html/statbrowser.css'),
	)
	addtimer(CALLBACK(src, PROC_REF(check_panel_loaded)), 30 SECONDS)

	// Initialize tgui say
	tgui_say.initialize()
	initialize_escape_menu()

	donator_check()
	check_ip_intel()
	send_resources()

	if(GLOB.changelog_hash && prefs.lastchangelog != GLOB.changelog_hash) //bolds the changelog button on the interface so we know there are updates.
		to_chat(src, span_notice("У вас есть непрочитанные сообщения в журнале обновлений."), confidential = TRUE)

	if(show_update_prompt)
		show_update_notice()

	check_forum_link()

	if(GLOB.custom_event_msg && GLOB.custom_event_msg != "")
		to_chat(src, span_alert("<h1>Специальный ивент</h1>"))
		to_chat(src, span_alert("<h1>Происходит нестандартный ивент. OOC-информация:</h1>"))
		to_chat(src, span_alert("[html_encode(GLOB.custom_event_msg)]"), confidential = FALSE)
		to_chat(src, "<br>")

	if(!winexists(src, "asset_cache_browser")) // The client is using a custom skin, tell them.
		to_chat(src, span_warning("Невозможно получить доступ к кэшу в браузере, если вы используете пользовательские файлы скинов, пожалуйста, позвольте DS загрузить обновленную версию, если нет, то сделайте сообщение об ошибке. Это не критичная проблема, но может вызвать проблемы с загрузкой ресурсов, так как невозможно узнать, когда к вам поступили дополнительные ресурсы."), confidential = TRUE) // I don't know what this is about. Let it be the translation.

	update_ambience_pref()

	if(!geoip)
		geoip = new(src, address)

	url = winget(src, null, "url")

	//This is down here because of the browse() calls in tooltip/New()
	if(!tooltips)
		tooltips = new /datum/tooltip(src)

	loot_panel = new(src)

	skills_select_window = new()

	view_size = new(src)
	view_size.resetFormat()
	view_size.setZoomMode()
	view_size.apply()

	Master.UpdateTickRate()

	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_CLIENT_CONNECT, src)
	fully_created = TRUE
	set_fullscreen()

	// Check total playercount
	var/playercount = 0
	for(var/mob/M in GLOB.player_list)
		if(M.client)
			playercount += 1
	spawn(10 SECONDS)
		load_donations()

	// Update the state of the panic bunker based on current playercount
	var/threshold = CONFIG_GET(number/panic_bunker_threshold)

	if((playercount > threshold) && (GLOB.panic_bunker_enabled == FALSE))
		GLOB.panic_bunker_enabled = TRUE
		message_admins("Panic bunker has been automatically enabled due to playercount rising above [threshold]")

	if((playercount < threshold) && (GLOB.panic_bunker_enabled == TRUE))
		GLOB.panic_bunker_enabled = FALSE
		message_admins("Panic bunker has been automatically disabled due to playercount dropping below [threshold]")

/client/proc/load_donations()
	UNTIL(SSdonations.initialized)

	if(!SSdbcore.IsConnected())
		return

	tgui_panel.window.send_message("donations/load_data", list(
		"monthDonations" = SSdonations.month_donations,
		"targetDonation" = SSdonations.target_donation,
		"ttsTargetDonation" = SSdonations.tts_target_donation,
		"donationsText" = SSdonations.donations_text,
		"boostyUrl" = SSdonations.boosty_url,
		"kofiUrl" = SSdonations.kofi_url,
		"discordUrl"= SSdonations.discord_url,
	))
	check_donator_achivements()

/client/proc/check_donator_achivements()
	var/count = SSdonations.get_donations_count(ckey)
	var/amount = SSdonations.get_donations_amount(ckey)

	if(!count)
		return

	if(count >= 0)
		give_award(/datum/award/achievement/donations/first_time, mob)

	if(count >= PERMANENT_SPONSOR_COUNT)
		give_award(/datum/award/achievement/donations/permanent_sponsor, mob)

	if(amount >= BRONZE_LEVEL)
		give_award(/datum/award/achievement/donations/bronze_sponsor, mob)

	if(amount >= PLATINUM_LEVEL)
		give_award(/datum/award/achievement/donations/platinum_sponsor, mob)

	if(amount < PROJECT_PILLAR_LEVEL)
		return

	give_award(/datum/award/achievement/donations/project_pillar, mob)

/client/proc/is_connecting_from_localhost()
	var/localhost_addresses = list("127.0.0.1", "::1", "0.0.0.0") // Adresses
	if(!isnull(address) && (address in localhost_addresses) || !address)
		return TRUE
	return FALSE

//////////////
//DISCONNECT//
//////////////

/client/Del()
	if(!gc_destroyed)
		gc_destroyed = world.time
		if(!QDELING(src))
			stack_trace("Client does not purport to be QDELING, this is going to cause bugs in other places!")

		// Yes this is the same as what's found in qdel(). Yes it does need to be here
		// Get off my back
		SEND_SIGNAL(src, COMSIG_QDELETING, TRUE)
		Destroy() //Clean up signals and timers.
	return ..()

/client/Destroy()
	SSdebugview.stop_processing(src)
	mob?.become_uncliented()

	announce_leave() // Do not put this below

	if(holder)
		holder.owner = null
		GLOB.admins -= src

	GLOB.directory -= ckey
	GLOB.clients -= src

	persistent_client?.client = null

	#ifdef MULTIINSTANCE
	INVOKE_ASYNC(SSinstancing, TYPE_PROC_REF(/datum/controller/subsystem/instancing, update_playercache)) // Clear us out
	#endif

	if(movingmob)
		LAZYREMOVE(movingmob.client_mobs_in_contents, mob)
		movingmob = null

	sound_tokens = null

	SSambience.remove_ambience_client(src)
	SSmouse_entered.hovers -= src
	SSping.currentrun -= src
	SSsound_tokens.clients_needing_update -= src
	SSsound_tokens.currentrun -= src
	QDEL_NULL(void)
	QDEL_NULL(tooltips)
	QDEL_NULL(loot_panel)
	QDEL_NULL(parallax_rock)
	QDEL_NULL(skills_select_window)
	seen_messages = null
	sound_tokens = null
	release_client_holders(src)
	Master.UpdateTickRate()
	..() //Even though we're going to be hard deleted there are still some things that want to know the destroy is happening
	return QDEL_HINT_HARDDEL_NOW

/// Clears the references that the client's own datums keep back to it. BYOND's `del` searches the whole world
/// for every reference left to a deleted client, and the server stalls for the length of that search.
/proc/release_client_holders(client/owner)
	if(owner.prefs?.parent == owner)
		owner.prefs.parent = null
	if(owner.tgui_panel?.client == owner)
		owner.tgui_panel.client = null
	if(owner.tgui_say?.client == owner)
		owner.tgui_say.client = null
	if(owner.view_size?.chief == owner)
		owner.view_size.chief = null
	for(var/window_id in owner.tgui_windows)
		var/datum/tgui_window/window = owner.tgui_windows[window_id]
		if(window?.client == owner)
			window.client = null
		if(window?.subscriber_object == owner)
			window.subscriber_object = null

#define REDIS_ANNOUNCER_NAME "Смотритель"

/client/proc/announce_join()
	if(!holder)
		return

	if(!SSredis.connected)
		return

	if(check_rights(R_ADMIN, FALSE))
		var/list/admincounter = staff_countup(R_ADMIN)
		var/msg = "<b>[ckey]</b> зашел на сервер. Админов в сети: <b>[admincounter[1]]</b>."
		var/list/data = list()
		data["author"] = REDIS_ANNOUNCER_NAME
		data["source"] = CONFIG_GET(string/instance_id)
		data["message"] = msg
		SSredis.publish("byond.asay", json_encode(data))

	else if(check_rights(R_MENTOR, FALSE))
		var/list/mentorcounter = staff_countup(R_MENTOR)
		var/msg = "<b>[ckey]</b> зашел на сервер. Менторов в сети: <b>[mentorcounter[1]]</b>."
		var/list/data = list()
		data["author"] = REDIS_ANNOUNCER_NAME
		data["source"] = CONFIG_GET(string/instance_id)
		data["message"] = msg
		SSredis.publish("byond.msay", json_encode(data))

/client/proc/announce_leave()
	if(!holder)
		return

	if(!SSredis.connected)
		return

	if(check_rights(R_ADMIN, FALSE))
		var/list/admincounter = staff_countup(R_ADMIN)
		var/admin_count = admincounter[1]
		if(!(holder.fakekey || is_afk()))
			admin_count-- // Exclude ourself
		var/msg = "<b>[ckey]</b> покинул сервер. Админов в сети: <b>[admin_count]</b>."
		var/list/data = list()
		data["author"] = REDIS_ANNOUNCER_NAME
		data["source"] = CONFIG_GET(string/instance_id)
		data["message"] = msg
		SSredis.publish("byond.asay", json_encode(data))

	else if(check_rights(R_MENTOR, FALSE))
		var/list/mentorcounter = staff_countup(R_MENTOR)
		var/mentor_count = mentorcounter[1]
		if(!(holder.fakekey || is_afk()))
			mentor_count-- // Exclude ourself
		var/msg = "<b>[ckey]</b> покинул сервер. Менторов в сети: <b>[mentor_count]</b>."
		var/list/data = list()
		data["author"] = REDIS_ANNOUNCER_NAME
		data["source"] = CONFIG_GET(string/instance_id)
		data["message"] = msg
		SSredis.publish("byond.msay", json_encode(data))

#undef REDIS_ANNOUNCER_NAME

/client/proc/donator_check()
	set waitfor = FALSE // This needs to run async because any sleep() inside /client/New() breaks stuff badly
	if(is_guest_key(key))
		return

	#ifdef FAST_LOAD
	donator_level = DONATOR_LEVEL_MAX
	donor_loadout_points()
	return
	#endif

	if(!SSdbcore.IsConnected())
		return

	if(check_rights(R_ADMIN, FALSE, mob)) // Yes, the mob is required, regardless of other examples in this file, it won't work otherwise
		donator_level = DONATOR_LEVEL_MAX
		donor_loadout_points()
		return

	//Donator stuff.
	var/datum/db_query/query_donor_select = SSdbcore.NewQuery({"
		SELECT CAST(SUM(amount) as UNSIGNED INTEGER) FROM [CONFIG_GET(string/utility_database)].[format_table_name("budget")]
		WHERE ckey=:ckey
			AND is_valid=true
			AND date_start <= NOW()
			AND (NOW() < date_end OR date_end IS NULL)
		GROUP BY ckey
	"}, list("ckey" = ckey))

	if(!query_donor_select.warn_execute())
		qdel(query_donor_select)
		return

	if(query_donor_select.NextRow())
		var/total = query_donor_select.item[1]
		if(total >= 100)
			donator_level = DONATOR_TIER_I
		if(total >= 300)
			donator_level = DONATOR_TIER_II
		if(total >= 500)
			donator_level = DONATOR_TIER_III
		if(total >= 1000)
			donator_level = DONATOR_LEVEL_MAX
		donor_loadout_points()
	qdel(query_donor_select)

/client/proc/donor_loadout_points()
	if(donator_level > 0 && prefs)
		prefs.max_gear_slots = CONFIG_GET(number/max_loadout_points) + 15

/client/proc/send_to_server_by_url(url)
	if(!url)
		return
	var/datum/browser/browser = new(src, "redirect_[url]", null, 400, 400)
	browser.set_window_options("border=0;titlebar=0;focus=1;can_close=0;can_resize=0;")
	browser.set_content({"
			<h1>Вы перенаправлены на сервер [url].<br> Нажмите на ссылку, если переход не произошел автоматически.</h1>
			<a id='link' href='[url]' style='text-align: center; width=100%;' onclick='closeByond()' >
				Ссылка
			</a>
			<script type='text/javascript'>
				function closeByond(){
					window.location="byond://winset?command=.quit"
				}
				document.getElementById("link").click();
			</script>
			"})
	browser.open(FALSE)
	DIRECT_OUTPUT(src, link(url))
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(qdel), src), 10 SECONDS)

/client/proc/log_client_to_db(connectiontopic)
	set waitfor = FALSE // This needs to run async because any sleep() inside /client/New() breaks stuff badly
	if(is_guest_key(key))
		return

	if(!SSdbcore.IsConnected())
		return

	var/datum/db_query/query = SSdbcore.NewQuery("SELECT id, datediff(Now(),firstseen) as age FROM [format_table_name("player")] WHERE ckey=:ckey", list(
		"ckey" = ckey
	))
	if(!query.warn_execute())
		qdel(query)
		return

	var/sql_id = 0
	player_age = 0	// New players won't have an entry so knowing we have a connection we set this to zero to be updated if there is a record.
	while(query.NextRow())
		sql_id = query.item[1]
		player_age = text2num(query.item[2])
		break

	qdel(query)
	var/datum/db_query/query_ip = SSdbcore.NewQuery("SELECT ckey FROM [format_table_name("player")] WHERE ip=:address", list(
		"address" = address
	))
	if(!query_ip.warn_execute())
		qdel(query_ip)
		return
	related_accounts_ip = list()
	while(query_ip.NextRow())
		if(ckey != query_ip.item[1])
			related_accounts_ip.Add("[query_ip.item[1]]")

	qdel(query_ip)

	var/datum/db_query/query_cid = SSdbcore.NewQuery("SELECT ckey FROM [format_table_name("player")] WHERE computerid=:cid", list(
		"cid" = computer_id
	))
	if(!query_cid.warn_execute())
		qdel(query_cid)
		return

	related_accounts_cid = list()
	while(query_cid.NextRow())
		if(ckey != query_cid.item[1])
			related_accounts_cid.Add("[query_cid.item[1]]")

	qdel(query_cid)

	var/admin_rank = PLAYER_RANK
	if(holder)
		admin_rank = holder.rank
	// Admins don't get slammed by this, I guess
	else
		if(check_randomizer(connectiontopic))
			return

	//Log all the alts
	if(length(related_accounts_cid))
		log_admin("[key_name(src)] alts:[jointext(related_accounts_cid, " - ")]", is_recorded = !SSreplays?.is_big_brother(ckey))

	var/watchreason = check_watchlist(ckey)
	if(watchreason)
		message_admins(span_red("<b>Notice: </b></font><font color='#EB4E00'>[key_name_admin(src)] is on the watchlist and has just connected - Reason: [watchreason]"))
		GLOB.discord_manager.send2discord_simple_noadmins("**\[Watchlist]** [key_name(src)] is on the watchlist and has just connected - Reason: [watchreason]")

	//Just the standard check to see if it's actually a number
	if(sql_id)
		if(istext(sql_id))
			sql_id = text2num(sql_id)
		if(!isnum(sql_id))
			return

	var/is_tutorial_needed = FALSE

	if(sql_id)
		var/client_address = address
		if(!client_address) // Localhost can sometimes have no address set
			client_address = "127.0.0.1"

		if(CONFIG_GET(string/tutorial_server_url))
			var/datum/db_query/exp_read = SSdbcore.NewQuery(
				"SELECT exp FROM [format_table_name("player")] WHERE ckey=:ckey",
				list("ckey" = ckey)
			)
			exp_read.warn_execute()

			var/list/exp = list()
			exp = params2list(exp_read.rows[1][1])
			if(!exp[EXP_TYPE_BASE_TUTORIAL])
				if(exp[EXP_TYPE_LIVING] && text2num(exp[EXP_TYPE_LIVING]) > 300)
					exp[EXP_TYPE_BASE_TUTORIAL] = TRUE
					var/datum/db_query/update_query = SSdbcore.NewQuery(
						"UPDATE [format_table_name("player")] SET exp =:newexp WHERE ckey=:ckey",
						list(
							"newexp" = list2params(exp),
							"ckey" = ckey
						)
					)
					update_query.warn_execute()
					qdel(update_query)
				else
					is_tutorial_needed = TRUE
			qdel(exp_read)

		//Player already identified previously, we need to just update the 'lastseen', 'ip' and 'computer_id' variables
		var/datum/db_query/query_update = SSdbcore.NewQuery("UPDATE [format_table_name("player")] SET lastseen = Now(), ip=:sql_ip, computerid=:sql_cid, lastadminrank=:sql_ar WHERE id=:sql_id", list(
			"sql_ip" = client_address,
			"sql_cid" = computer_id,
			"sql_ar" = admin_rank,
			"sql_id" = sql_id
		))

		if(!query_update.warn_execute())
			qdel(query_update)
			return
		qdel(query_update)
		// After the regular update
		INVOKE_ASYNC(src, TYPE_PROC_REF(/client, get_byond_account_date), FALSE) // Async to avoid other procs in the client chain being delayed by a web request
	else
		//New player!! Need to insert all the stuff

		// Check new peeps for panic bunker
		if(GLOB.panic_bunker_enabled)
			var/threshold = CONFIG_GET(number/panic_bunker_threshold)
			src << "Server is not accepting connections from never-before-seen players until player count is less than [threshold]. Please try again later."
			qdel(src)
			return // Dont insert or they can just go in again

		is_tutorial_needed = !!CONFIG_GET(string/tutorial_server_url)

		var/datum/db_query/query_insert = SSdbcore.NewQuery("INSERT INTO [format_table_name("player")] (id, ckey, firstseen, lastseen, ip, computerid, lastadminrank) VALUES (null, :ckey, Now(), Now(), :ip, :cid, :rank)", list(
			"ckey" = ckey,
			"ip" = "[address ? address : ""]", // This is important. NULL is not the same as "", and if you directly open the `.dmb` file, you get a NULL IP.
			"cid" = computer_id,
			"rank" = admin_rank
		))
		if(!query_insert.warn_execute())
			qdel(query_insert)
			return
		qdel(query_insert)
		// This is their first connection instance, so TRUE here to nofiy admins
		// This needs to happen here to ensure they actually have a row to update
		INVOKE_ASYNC(src, TYPE_PROC_REF(/client, get_byond_account_date), TRUE) // Async to avoid other procs in the client chain being delayed by a web request

	// Log player connections to DB
	var/datum/db_query/query_accesslog = SSdbcore.NewQuery("INSERT INTO `[format_table_name("connection_log")]` (`datetime`, `ckey`, `ip`, `computerid`, `server_id`) VALUES(Now(), :ckey, :ip, :cid, :server_id)", list(
		"ckey" = ckey,
		"ip" = "[address ? address : ""]", // This is important. NULL is not the same as "", and if you directly open the `.dmb` file, you get a NULL IP.
		"cid" = computer_id,
		"server_id" = CONFIG_GET(string/instance_id)
	))
	// We do nothing with output here, or anything else after, so we dont need to if() wrap it
	// If you ever extend this proc below this point, please wrap these with an if() in the same way its done above
	query_accesslog.warn_execute()
	qdel(query_accesslog)
	if(is_tutorial_needed)
		send_to_server_by_url(CONFIG_GET(string/tutorial_server_url))

/client/proc/check_ip_intel()
	set waitfor = 0 //we sleep when getting the intel, no need to hold up the client connection while we sleep
	if(CONFIG_GET(string/ipintel_email))
		if(CONFIG_GET(number/ipintel_maxplaytime) && CONFIG_GET(flag/use_exp_tracking))
			var/living_hours = get_exp_type_num(EXP_TYPE_LIVING) / 60
			if(living_hours >= CONFIG_GET(number/ipintel_maxplaytime))
				return

		if(is_connecting_from_localhost())
			log_debug("check_ip_intel: skip check for player [key_name_admin(src)] connecting from localhost.")
			return

		if(vpn_whitelist_check(ckey))
			log_debug("check_ip_intel: skip check for player [key_name_admin(src)] [address] on whitelist.")
			return

		var/datum/ipintel/res = get_ip_intel(address)
		ip_intel = res.intel
		verify_ip_intel()

/client/proc/verify_ip_intel()
	if(ip_intel >= CONFIG_GET(number/ipintel_rating_bad))
		var/detailsurl = CONFIG_GET(string/ipintel_detailsurl) ? "(<a href='[CONFIG_GET(string/ipintel_detailsurl)][address]'>IP Info</a>)" : ""
		if(CONFIG_GET(flag/ipintel_whitelist))
			spawn(40) // This is necessary because without it, they won't see the message, and addtimer cannot be used because the timer system may not have initialized yet
				message_admins_unrecorded(span_adminnotice("IPIntel: [key_name_admin(src)] on IP [address] was rejected. [detailsurl]"))
				var/blockmsg = "<b>Ошибка: обнаружен прокси-сервер или VPN. Использование прокси-сервера или VPN не разрешено. Пожалуйста, отключите их перед повторным подключением.</b>"
				if(CONFIG_GET(string/banappeals))
					blockmsg += "\nЕсли вы не используете прокси-сервер или VPN, или у вас нет другого выбора, кроме как использовать их, пожалуйста, запросите белый список: [CONFIG_GET(string/banappeals)]"
				to_chat(src, blockmsg, confidential = TRUE)
				qdel(src)
		else
			message_admins_unrecorded(span_adminnotice("IPIntel: [key_name_admin(src)] on IP [address] is likely to be using a Proxy/VPN. [detailsurl]"))

/client/proc/check_forum_link()
	if(!CONFIG_GET(string/forum_link_url) || !prefs || prefs.fuid)
		return
	if(CONFIG_GET(flag/use_exp_tracking))
		var/living_hours = get_exp_type_num(EXP_TYPE_LIVING) / 60
		if(living_hours < 20)
			return
	to_chat(src, "<b>You have no verified forum account. <a href='byond://?src=[UID()];link_forum_account=true'>VERIFY FORUM ACCOUNT</a></b>", confidential = TRUE)

/client/proc/create_oauth_token()
	var/datum/db_query/query_find_token = SSdbcore.NewQuery("SELECT token FROM [format_table_name("oauth_tokens")] WHERE ckey=:ckey limit 1", list(
		"ckey" = ckey
	))
	// These queries have log_error=FALSE to avoid auth tokens being in plaintext logs
	if(!query_find_token.warn_execute(log_error=FALSE))
		qdel(query_find_token)
		return
	if(query_find_token.NextRow())
		var/tkn = query_find_token.item[1]
		qdel(query_find_token)
		return tkn
	qdel(query_find_token)

	var/tokenstr = md5("[rand(0,9999)][world.time][rand(0,9999)][ckey][rand(0,9999)][address][rand(0,9999)][computer_id][rand(0,9999)]")

	var/datum/db_query/query_insert_token = SSdbcore.NewQuery("INSERT INTO [format_table_name("oauth_tokens")] (ckey, token) VALUES(:ckey, :tokenstr)", list(
		"ckey" = ckey,
		"tokenstr" = tokenstr,
	))
	// These queries have log_error=FALSE to avoid auth tokens being in plaintext logs
	if(!query_insert_token.warn_execute(log_error=FALSE))
		qdel(query_insert_token)
		return
	qdel(query_insert_token)
	return tokenstr

/client/proc/link_forum_account(fromban)
	if(!CONFIG_GET(string/forum_link_url))
		return
	if(is_guest_key(key))
		to_chat(src, "Guest keys cannot be linked.", confidential = TRUE)
		return
	if(prefs?.fuid)
		if(!fromban)
			to_chat(src, "Your forum account is already set.", confidential = TRUE)
		return
	var/datum/db_query/query_find_link = SSdbcore.NewQuery("SELECT fuid FROM [format_table_name("player")] WHERE ckey=:ckey LIMIT 1", list(
		"ckey" = ckey
	))
	if(!query_find_link.warn_execute())
		qdel(query_find_link)
		return
	if(query_find_link.NextRow())
		if(query_find_link.item[1])
			if(!fromban)
				to_chat(src, "Your forum account is already set. (" + query_find_link.item[1] + ")", confidential = TRUE)
			qdel(query_find_link)
			return
	qdel(query_find_link)
	var/tokenid = create_oauth_token()
	if(!tokenid)
		to_chat(src, "link_forum_account: unable to create token", confidential = TRUE)
		return
	var/url = "[CONFIG_GET(string/forum_link_url)][tokenid]"
	if(fromban)
		url += "&fwd=appeal"
		to_chat(src, {"Now opening a window to verify your information with the forums, so that you can appeal your ban. If the window does not load, please copy/paste this link: <a href="[url]">[url]</a>"}, confidential = TRUE)
	else
		to_chat(src, {"Now opening a window to verify your information with the forums. If the window does not load, please go to: <a href="[url]">[url]</a>"}, confidential = TRUE)
	src << link(url)
	return

#undef UPLOAD_LIMIT
#undef MIN_CLIENT_VERSION

// Returns true if a randomizer is being used
/client/proc/check_randomizer(topic)
	set waitfor = FALSE // Yes I know this is already called from an async proc but someone may change that without thinking properly
	. = FALSE
	if(connection != "seeker")					//Invalid connection type.
		return null
	topic = params2list(topic)
	if(!CONFIG_GET(flag/check_randomizer))
		return
	// Stash o' ckeys
	var/static/cidcheck = list()
	var/static/tokens = list()
	// Ckeys that failed the test, stored to send acceptance messages only for atoners
	var/static/cidcheck_failedckeys = list()
	var/static/cidcheck_spoofckeys = list()

	var/oldcid = cidcheck[ckey]

	if(!oldcid)
		var/datum/db_query/query_cidcheck = SSdbcore.NewQuery("SELECT computerid FROM [format_table_name("player")] WHERE ckey=:ckey", list(
			"ckey" = ckey
		))
		if(!query_cidcheck.warn_execute())
			qdel(query_cidcheck)
			return

		var/lastcid = computer_id
		if(query_cidcheck.NextRow())
			lastcid = query_cidcheck.item[1]
		qdel(query_cidcheck)

		if(computer_id != lastcid)
			// Their current CID does not match what the DB says - OFF WITH THEIR HEAD
			cidcheck[ckey] = computer_id

			// Disable the reconnect button to force a CID change
			winset(src, "reconnectbutton", "is-disabled=true")

			tokens[ckey] = cid_check_reconnect()
			sleep(10) // Since browse is non-instant, and kinda async

			to_chat(src, "<pre class=\"system system\">you're a huge nerd. wakka wakka doodle doop nobody's ever gonna see this, the chat system shouldn't be online by this point</pre>", confidential = TRUE)
			qdel(src)
			return TRUE
	else
		if(!topic || !topic["token"] || !tokens[ckey] || topic["token"] != tokens[ckey])
			if(!cidcheck_spoofckeys[ckey])
				message_admins(span_adminnotice("[ADMIN_LOOKUP(src)] appears to have attempted to spoof a cid randomizer check."))
				cidcheck_spoofckeys[ckey] = TRUE
			cidcheck[ckey] = computer_id
			tokens[ckey] = cid_check_reconnect()

			sleep(10) //browse is queued, we don't want them to disconnect before getting the browse() command.
			qdel(src)
			return TRUE
		// We DO have their cached CID handy - compare it, now
		if(oldcid != computer_id)
			// Change detected, they are randomizing
			cidcheck -= ckey	// To allow them to try again after removing CID randomization

			to_chat(src, span_userdanger("Ошибка соединения:"), confidential = TRUE)
			to_chat(src, span_danger("Неверный ComputerID (поддельный). Пожалуйста, удалите спуфер ComputerID из вашей установки BYOND и попробуйте снова."), confidential = TRUE)

			if(!cidcheck_failedckeys[ckey])
				message_admins(span_adminnotice("[ADMIN_LOOKUP(src)] has been detected as using a CID randomizer. Connection rejected."))
				GLOB.discord_manager.send2discord_simple_noadmins("**\[Warning]** [key_name(src)] has been detected as using a CID randomizer. Connection rejected.")
				cidcheck_failedckeys[ckey] = TRUE
				note_randomizer_user()

			log_adminwarn("Failed Login: [key] [computer_id] [address] - CID randomizer confirmed (oldcid: [oldcid])")

			qdel(src)
			return TRUE
		else
			// don't shoot, I'm innocent
			if(cidcheck_failedckeys[ckey])
				// Atonement
				message_admins(span_adminnotice("[ADMIN_LOOKUP(src)] has been allowed to connect after showing they removed their cid randomizer"))
				GLOB.discord_manager.send2discord_simple_noadmins("**\[Info]** [key_name(src)] has been allowed to connect after showing they removed their cid randomizer.")
				cidcheck_failedckeys -= ckey
			if(cidcheck_spoofckeys[ckey])
				message_admins(span_adminnotice("[ADMIN_LOOKUP(src)] has been allowed to connect after appearing to have attempted to spoof a cid randomizer check because it <i>appears</i> they aren't spoofing one this time"))
				cidcheck_spoofckeys -= ckey
			cidcheck -= ckey

/client/proc/note_randomizer_user()
	var/const/adminckey = "CID-Error"

	// Check for notes in the last day - only 1 note per 24 hours
	var/datum/db_query/query_get_notes = SSdbcore.NewQuery("SELECT id from [CONFIG_GET(string/utility_database)].[format_table_name("notes")] WHERE ckey=:ckey AND adminckey=:adminckey AND timestamp + INTERVAL 1 DAY < NOW()", list(
		"ckey" = ckey,
		"adminckey" = adminckey
	))
	if(!query_get_notes.warn_execute())
		qdel(query_get_notes)
		return
	if(query_get_notes.NextRow())
		qdel(query_get_notes)
		return
	qdel(query_get_notes)

	// Only add a note if their most recent note isn't from the randomizer blocker, either
	var/datum/db_query/query_get_note = SSdbcore.NewQuery("SELECT adminckey FROM [CONFIG_GET(string/utility_database)].[format_table_name("notes")] WHERE ckey=:ckey ORDER BY timestamp DESC LIMIT 1", list(
		"ckey" = ckey
	))
	if(!query_get_note.warn_execute())
		qdel(query_get_note)
		return
	if(query_get_note.NextRow())
		if(query_get_note.item[1] == adminckey)
			qdel(query_get_note)
			return
	qdel(query_get_note)
	add_note(ckey, "Detected as using a cid randomizer.", null, adminckey, logged = 0)

/client/proc/cid_check_reconnect()
	var/token = md5("[rand(0,9999)][world.time][rand(0,9999)][ckey][rand(0,9999)][address][rand(0,9999)][computer_id][rand(0,9999)]")
	. = token
	log_adminwarn("Failed Login: [key] [computer_id] [address] - CID randomizer check")
	var/url = winget(src, null, "url")
	//special javascript to make them reconnect under a new window.
	src << browse("<!DOCTYPE html><a id='link' href='byond://[url]?token=[token]'>\
		byond://[url]?token=[token]\
	</a>\
	<script type='text/javascript'>\
		document.getElementById(\"link\").click();\
		window.location=\"byond://winset?command=.quit\"\
	</script>",
	"border=0;titlebar=0;size=1x1")
	to_chat(src, "<a href='byond://[url]?token=[token]'>You will be automatically taken to the game, if not, click here to be taken manually</a>. Except you can't, since the chat window doesn't exist yet.", confidential = TRUE)

/client/proc/is_afk(duration = 5 MINUTES)
	if(inactivity > duration)
		return inactivity
	return FALSE

/// Send resources to the client.
/// Sends both game resources and browser assets.
/client/proc/send_resources()
#if(PRELOAD_RSC == 0)
	var/static/next_external_rsc = 0
	var/list/external_rsc_urls = CONFIG_GET(keyed_list/external_rsc_urls)
	if(length(external_rsc_urls))
		next_external_rsc = WRAP(next_external_rsc+1, 1, external_rsc_urls.len+1)
		preload_rsc = external_rsc_urls[next_external_rsc]
#endif

	spawn (10) //removing this spawn causes all clients to not get verbs. (this can't be addtimer because these assets may be needed before the mc inits)

		//load info on what assets the client has
		src << browse('code/modules/asset_cache/validate_assets.html', "window=asset_cache_browser")

		//Precache the client with all other assets slowly, so as to not block other browse() calls
		if(CONFIG_GET(flag/asset_simple_preload))
			queue_asset_preload(src, 5 SECONDS)

		#if(PRELOAD_RSC == 0)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/client, preload_vox)), 1 MINUTES)
		#endif

#if(PRELOAD_RSC == 0)
/client/proc/preload_vox()
	for(var/name in GLOB.vox_sounds)
		var/file = GLOB.vox_sounds[name]
		Export("##action=load_rsc", file)
		stoplag()
#endif

/**
 * Queues the slow send of the transport's preload assets to a client.
 *
 * The client must be the timer's callback object, so `/datum/Destroy` removes the timer when the client
 * goes. A timer holding the client as an argument keeps a client that left referenced until it fires,
 * and BYOND's `del` of a referenced client stalls the server while it searches for the reference.
 *
 * Arguments:
 * * target - the client to send the assets to
 * * delay - how long to wait before sending
 *
 * Returns the timer id.
 */
/proc/queue_asset_preload(client/target, delay)
	return addtimer(CALLBACK(target, TYPE_PROC_REF(/client, send_preload_assets)), delay, TIMER_STOPPABLE)

/// Sends the transport's preload assets to this client slowly.
/client/proc/send_preload_assets()
	SSassets.transport.send_assets_slow(src, SSassets.transport.preload)

//For debugging purposes
/client/proc/list_all_languages()
	for(var/L in GLOB.all_languages)
		var/datum/language/lang = GLOB.all_languages[L]
		var/message = "[lang.name] : [lang.type]"
		if(lang.flags & RESTRICTED)
			message += " (RESTRICTED)"
		to_chat(world, "[message]", confidential = TRUE)

/client/proc/colour_transition(list/colour_to = null, time = 10) //Call this with no parameters to reset to default.
	animate(src, color = colour_to, time = time, easing = SINE_EASING)

/client/proc/on_varedit()
	datum_flags |= DF_VAR_EDITED

/client/Click(atom/object, atom/location, control, params)
	if(click_intercept_time)
		if(click_intercept_time >= world.time)
			click_intercept_time = 0 //Reset and return. Next click should work, but not this one.
			return
		click_intercept_time = 0 //Just reset. Let's not keep re-checking forever.

	var/ab = FALSE
	var/list/modifiers = params2list(params)

	if(REPLAY_RECORDING)
		SSreplays.record_pointer(REPLAY_INPUT_CLICK, src, object, location, null, modifiers)

	var/button_clicked = LAZYACCESS(modifiers, BUTTON)

	var/dragged = LAZYACCESS(modifiers, DRAG)
	if(dragged && button_clicked != dragged)
		return

	if(object && IS_WEAKREF_OF(object, middle_drag_atom_ref) && button_clicked == LEFT_CLICK)
		ab = max(0, 5 SECONDS - (world.time - middragtime) * 0.1)

	var/mcl = CONFIG_GET(number/minute_click_limit)
	if(!holder && mcl)
		var/minute = round(world.time, 600)

		if(!clicklimiter)
			clicklimiter = new(LIMITER_SIZE)

		if(minute != clicklimiter[CURRENT_MINUTE])
			clicklimiter[CURRENT_MINUTE] = minute
			clicklimiter[MINUTE_COUNT] = 0

		clicklimiter[MINUTE_COUNT] += 1 + (ab)

		if(clicklimiter[MINUTE_COUNT] > mcl)
			var/msg = "Ваш предыдущий клик был проигнорирован, потому что вы сделали слишком много кликов за минуту."
			if(minute != clicklimiter[ADMINSWARNED_AT]) //only one admin message per-minute. (if they spam the admins can just boot/ban them)
				clicklimiter[ADMINSWARNED_AT] = minute
				msg += " Администраторы были уведомлены."
				if(ab)
					add_game_logs("is using the middle click aimbot exploit.", src)
					message_admins(span_adminnotice("[ADMIN_LOOKUPFLW(usr)] [ADMIN_KICK(usr)] is using the middle click aimbot exploit."))
				add_game_logs("has hit the per-minute click limit of [mcl] clicks in a given game minute.", src)
				message_admins(span_adminnotice("[ADMIN_LOOKUPFLW(usr)] has hit the per-minute click limit of [mcl] clicks in a given game minute."))
			to_chat(src, span_danger("[msg]"), confidential = TRUE)
			return

	var/scl = CONFIG_GET(number/second_click_limit)
	if(!holder && scl)
		var/second = round(world.time, 10)
		if(!clicklimiter)
			clicklimiter = new(LIMITER_SIZE)

		if(second != clicklimiter[CURRENT_SECOND])
			clicklimiter[CURRENT_SECOND] = second
			clicklimiter[SECOND_COUNT] = 0

		clicklimiter[SECOND_COUNT] += 1 + (!!ab)

		if(clicklimiter[SECOND_COUNT] > scl)
			to_chat(src, span_danger("Ваш предыдущий клик был проигнорирован, потому что вы сделали слишком много кликов за секунду."), confidential = TRUE)
			return

	//check if the server is overloaded and if it is then queue up the click for next tick
	//yes having it call a wrapping proc on the subsystem is fucking stupid glad we agree unfortunately byond insists its reasonable
	if(!QDELETED(object) && TRY_QUEUE_VERB(VERB_CALLBACK(object, TYPE_PROC_REF(/atom, _Click), location, control, params), VERB_HIGH_PRIORITY_QUEUE_THRESHOLD, SSinput, control))
		return

	SEND_SIGNAL(src, COMSIG_CLIENT_CLICK, object, location, control, params, usr)

	..()

/client/DblClick(atom/object, atom/location, control, params)
	if(REPLAY_RECORDING)
		SSreplays.record_pointer(REPLAY_INPUT_DOUBLE_CLICK, src, object, location, null, params2list(params))
	..()

/client/proc/generate_clickcatcher()
	if(!void)
		void = new()
		screen += void

/client/proc/apply_clickcatcher()
	generate_clickcatcher()
	var/list/actualview = getviewsize(view)
	void.UpdateGreed(actualview[1],actualview[2])

/client/proc/change_view(new_size)
	if(isnull(new_size))
		CRASH("change_view called without argument.")

	view = new_size
	SEND_SIGNAL(src, COMSIG_VIEW_SET, new_size)
	apply_clickcatcher()
	mob.hud_used?.reload_fullscreen()
	if(isliving(mob))
		var/mob/living/M = mob
		M.update_damage_hud()
	fit_viewport()

/client/proc/send_ssd_warning(mob/M)
	if(!CONFIG_GET(flag/ssd_warning))
		return FALSE
	if(ssd_warning_acknowledged)
		return FALSE
	if(M && M.player_logged < SSD_WARNING_TIMER)
		return FALSE
	to_chat(src, "Вы отправляете этого человека в криохранилище или оказываете ему медицинскую помощь? Если это так, то <a href='byond://?src=[UID()];ssdwarning=accepted'>подтвердите это</a> и продолжайте. Взаимодействие с игроками SSD в других случаях противоречит правилам сервера, если вы не спросили разрешения у администрации.", confidential = TRUE)
	return TRUE

#undef SSD_WARNING_TIMER

/// Attempts to make the client orbit the given object, for administrative purposes.
/// If they are not an observer, will try to aghost them.
/client/proc/admin_follow(atom/movable/target)
	if(!isobserver(mob))
		SSadmin_verbs.dynamic_invoke_verb(src, /datum/admin_verb/admin_ghost)

	var/mob/dead/observer/observer = mob
	observer.ManualFollow(target)

GAME_VERB(/client, toggle_fullscreen, "Полный экран", VERB_CATEGORY_OOC)

	fullscreen = !fullscreen

	set_fullscreen()

/client/proc/set_fullscreen()
	winset(src, SKIN_MAINWINDOW, "is-fullscreen=[fullscreen ? "true" : "false"]")
	attempt_auto_fit_viewport()

/// Clears the client's screen, aside from ones that opt out
/client/proc/clear_screen()
	for(var/object in screen)
		if(is_screen_atom(object))
			var/atom/movable/screen/screen_object = object
			if(!screen_object.clear_with_screen)
				continue
		screen -= object

// Ported from /tg/, full credit to SpaceManiac and Timberpoes.
GAME_VERB_DESC(/client, fit_viewport, "Подгонка области видимости", "Fit the size of the map window to match the viewport.", VERB_CATEGORY_SPECIALVERBS)
	// Fetch aspect ratio
	var/view_size = getviewsize(view)
	var/aspect_ratio = view_size[1] / view_size[2]

	// Calculate desired pixel width using window size and aspect ratio
	var/list/sizes = params2list(winget(src, "[SKIN_MAINWINDOW_SPLIT];[SKIN_MAPWINDOW]", "size"))

	// Client closed the window? Some other error? This is unexpected behaviour, let's
	// CRASH with some info.
	if(!sizes["[SKIN_MAPWINDOW].size"])
		CRASH("sizes does not contain mapwindow.size key. This means a winget failed to return what we wanted. --- sizes var: [sizes] --- sizes length: [length(sizes)]")

	var/list/map_size = splittext(sizes["[SKIN_MAPWINDOW].size"], "x")

	var/split_size = splittext(sizes["[SKIN_MAINWINDOW_SPLIT].size"], "x")
	var/split_width = text2num(split_size[1])

	// Window is minimized, we can't get proper data so return to avoid division by 0
	if(!split_width)
		return

	// Gets the type of zoom we're currently using from our view datum
	// If it's 0 we do our pixel calculations based off the size of the mapwindow
	// If it's not, we already know how big we want our window to be, since zoom is the exact pixel ratio of the map
	var/zoom_value = src.view_size?.zoom || 0

	var/desired_width = 0
	if(zoom_value)
		desired_width = round(view_size[1] * zoom_value * ICON_SIZE_X)
	else

		// Looks like we expect mapwindow.size to be "ixj" where i and j are numbers.
		// If we don't get our expected 2 outputs, let's give some useful error info.
		if(length(map_size) != 2)
			CRASH("map_size of incorrect length --- map_size var: [map_size] --- map_size length: [length(map_size)]")
		var/height = text2num(map_size[2])
		desired_width = round(height * aspect_ratio)

	if(text2num(map_size[1]) == desired_width)
		// Nothing to do
		return

	// Avoid auto-resizing the statpanel and chat into nothing.
	desired_width = min(desired_width, split_width - 300)

	// Calculate and apply a best estimate
	// +4 pixels are for the width of the splitter's handle
	var/pct = 100 * (desired_width + 4) / split_width
	winset(src, SKIN_MAINWINDOW_SPLIT, "splitter=[pct]")

	// Apply an ever-lowering offset until we finish or fail
	var/delta
	for(var/safety in 1 to 10)
		var/after_size = winget(src, SKIN_MAPWINDOW, "size")
		map_size = splittext(after_size, "x")
		var/got_width = text2num(map_size[1])

		if(got_width == desired_width)
			// success
			return
		else if(isnull(delta))
			// calculate a probable delta value based on the difference
			delta = 100 * (desired_width - got_width) / split_width
		else if((delta > 0 && got_width > desired_width) || (delta < 0 && got_width < desired_width))
			// if we overshot, halve the delta and reverse direction
			delta = -delta/2

		pct += delta
		winset(src, SKIN_MAINWINDOW_SPLIT, "splitter=[pct]")

/// Attempt to automatically fit the viewport, assuming the user wants it
/client/proc/attempt_auto_fit_viewport()
	/*
	if(!prefs?.read_preference(/datum/preference/toggle/auto_fit_viewport))
		return
	*/
	// No need to attempt to fit the viewport on non-initialized clients as they'll auto-fit viewport right before finishing init
	if(fully_created)
		INVOKE_ASYNC(src, VERB_REF(fit_viewport))

GAME_VERB_HIDDEN(/client, fix_stat_panel, "Fix Stat Panel")
	init_verbs()

/**
 * Reloads the titlescreen if it is bugged for someone.
 */
GAME_VERB_DESC(/client, fix_title_screen, "Починить меню лобби", "Lobbyscreen broke? Press this.", VERB_CATEGORY_SPECIALVERBS)
	if(isnewplayer(mob))
		SStitle.show_title_screen_to(src)
	else
		SStitle.hide_title_screen_from(src)

GAME_VERB_HIDDEN(/client, fitviewport, "")// wrapper for mainwindow
	fit_viewport()

GAME_VERB_DESC(/client, link_discord_account, "Привязка Discord", "Привязать аккаунт Discord для удобного просмотра игровой статистики на нашем Discord-сервере.", VERB_CATEGORY_SPECIALVERBS)

	if(!CONFIG_GET(string/discordurl))
		return
	if(is_guest_key(key))
		to_chat(usr, "Гостевой аккаунт не может быть связан.", confidential = TRUE)
		return
	if(prefs)
		prefs.load_preferences(usr)
	if(prefs?.discord_id && length(prefs.discord_id) < 32)
		to_chat(usr, custom_boxed_message("red_box center", span_darkmblue("Аккаунт Discord уже привязан!<br>Чтобы отвязать, обратитесь к администрации сервера в Discord-сообществе!")), confidential = TRUE)
		return
	var/token = md5("[world.time+rand(1000,1000000)]")
	if(SSdbcore.IsConnected())
		var/datum/db_query/query_update_token = SSdbcore.NewQuery("UPDATE [format_table_name("player")] SET discord_id=:token WHERE ckey =:ckey", list("token" = token, "ckey" = ckey))
		if(!query_update_token.warn_execute())
			to_chat(usr, span_warning("Ошибка записи токена в БД! Обратитесь к администрации."), confidential = TRUE)
			log_debug("link_discord_account: failed db update discord_id for ckey [ckey]")
			qdel(query_update_token)
			return
		qdel(query_update_token)
		to_chat(usr, custom_boxed_message("blue_box", span_darkmblue("Для завершения привязки используйте команду<br>[span_boldannounceooc("/привязать_аккаунт [token]")]<br>В канале <b>#дом-бота</b> в Discord-сообществе!")), confidential = TRUE)
		if(prefs)
			prefs.load_preferences(usr)

/client/proc/check_say_flood(rate = 5)
	client_keysend_amount += rate

	if(keysend_tripped && next_keysend_trip_reset <= world.time)
		keysend_tripped = FALSE

	if(next_keysend_reset <= world.time)
		client_keysend_amount = 0
		next_keysend_reset = world.time + (1 SECONDS)

	if(client_keysend_amount >= MAX_KEYPRESS_AUTOKICK)
		if(!keysend_tripped)
			keysend_tripped = TRUE
			next_keysend_trip_reset = world.time + (2 SECONDS)
		else
			to_chat(usr, span_warning(span_big("<b>Вы были кикнуты из игры за спам. Пожалуйста постарайтесь не делать этого в следующий раз.</b>")), confidential = TRUE)
			log_admin("Client [ckey] was just autokicked for flooding Say/Emote sends; likely abuse but potentially lagspike.")
			message_admins("Client [ckey] was just autokicked for flooding Say/Emote sends; likely abuse but potentially lagspike.")
			qdel(src)
			return

/**
 * Retrieves the BYOND accounts data from the BYOND servers
 *
 * Makes a web request to byond.com to retrieve the details for the BYOND account associated with the clients ckey.
 * Returns the data in a parsed, associative list
 */
/client/proc/retrieve_byondacc_data()
	// Do not refactor this to use SShttp, because that requires the subsystem to be firing for requests to be made, and this will be triggered before the MC has finished loading
	var/list/http[] = world.Export("http://www.byond.com/members/[ckey]?format=text")
	if(http)
		var/status = text2num(http["STATUS"])

		if(status == 200)
			// This is wrapped in try/catch because lummox could change the format on any day without informing anyone
			try
				var/list/lines = splittext(file2text(http["CONTENT"]), "\n")
				var/list/initial_data = list()
				var/current_index = ""
				for(var/L in lines)
					if(L == "")
						continue
					if(!findtext(L, "\t"))
						current_index = L
						initial_data[current_index] = list()
						continue
					initial_data[current_index] += replacetext(replacetext(L, "\t", ""), "\"", "")

				var/list/parsed_data = list()

				for(var/key in initial_data)
					var/inner_list = list()
					for(var/entry in initial_data[key])
						var/list/split = splittext(entry, " = ")
						var/inner_key = split[1]
						var/inner_value = split[2]
						inner_list[inner_key] = inner_value

					parsed_data[key] = inner_list

				// Main return is here
				return parsed_data
			catch
				log_debug("Error parsing byond.com data for [ckey]. Please inform maintainers.")
				return null
		else
			log_debug("Error retrieving data from byond.com for [ckey]. Invalid status code (Expected: 200 | Got: [status]).")
			return null
	else
		log_debug("Failed to retrieve data from byond.com for [ckey]. Connection failed.")
		return null

/**
 * Sets the clients BYOND date up properly
 *
 * If the client does not have a saved BYOND account creation date, retrieve it from the website
 * If they do have a saved date, use that from the DB, because this value will never change
 * Arguments:
 * * notify - Do we notify admins of this new accounts date
 */
/client/proc/get_byond_account_date(notify = FALSE)
	// First we see if the client has a saved date in the DB
	var/datum/db_query/query_date = SSdbcore.NewQuery("SELECT byond_date, DATEDIFF(Now(), byond_date) FROM [format_table_name("player")] WHERE ckey=:ckey", list(
		"ckey" = ckey
	))
	if(!query_date.warn_execute())
		qdel(query_date)
		return

	while(query_date.NextRow())
		byondacc_date = query_date.item[1]
		byondacc_age = max(text2num(query_date.item[2]), 0) // Ensure account isnt negative days old

	qdel(query_date)

	// They have a date, lets bail
	if(byondacc_date)
		return

	// They dont have a date, lets grab one
	var/list/byond_data = retrieve_byondacc_data()
	if(isnull(byond_data) || !(byond_data["general"]["joined"]))
		log_debug("Failed to retrieve an account creation date for [ckey].")
		return

	byondacc_date = byond_data["general"]["joined"]

	// Now save it
	var/datum/db_query/query_update = SSdbcore.NewQuery("UPDATE [format_table_name("player")] SET byond_date=:date WHERE ckey=:ckey", list(
		"date" = byondacc_date,
		"ckey" = ckey
	))
	if(!query_update.warn_execute())
		qdel(query_update)
		return
	qdel(query_update)

	// Now retrieve the age again because BYOND doesnt have native methods for this
	var/datum/db_query/query_age = SSdbcore.NewQuery("SELECT DATEDIFF(Now(), byond_date) FROM [format_table_name("player")] WHERE ckey=:ckey", list(
		"ckey" = ckey
	))
	if(!query_age.warn_execute())
		qdel(query_age)
		return

	while(query_age.NextRow())
		byondacc_age = max(text2num(query_age.item[1]), 0) // Ensure account isnt negative days old
	qdel(query_age)

	// Notify admins on new clients connecting, if the byond account age is less than a config value
	if(notify && (byondacc_age < CONFIG_GET(number/byond_account_age_threshold)))
		message_admins("[key] has just connected with BYOND v[byond_version].[byond_build] for the first time. BYOND account registered on [byondacc_date] ([byondacc_age] days old)")
		log_adminwarn("[key] has just connected with BYOND v[byond_version].[byond_build] for the first time. BYOND account registered on [byondacc_date] ([byondacc_age] days old)")

/client/proc/show_update_notice()
	var/list/msg = list()
	msg += "<b>Ваша версия BYOND устарела:</b><br>"
	msg += "Это может привести к проблемам, таким как к неправильному отображением вещей или лагам.<br><br>"
	msg += "Ваша версия: [byond_version].[byond_build]<br>"
	msg += "Требуемая версия, чтобы убрать это окно: [SUGGESTED_CLIENT_VERSION].[SUGGESTED_CLIENT_BUILD] или выше<br>"
	msg += "Посетите <a href=\"https://secure.byond.com/download\">сайт BYOND</a>, чтобы скачать последнюю версию.<br>"
	var/datum/browser/popup = new(src, "warning_popup", "Warning")
	popup.set_content(msg.Join(""))
	popup.open(FALSE)
	to_chat(src, span_userdanger("Ваш клиент BYOND (версия: [byond_version].[byond_build]) устарел. Это может вызвать лаги. Мы крайне рекомендуем скачать последнюю версию с <a href='https://www.byond.com/download/'>byond.com</a> Прежде чем играть. Также можете обновиться через приложение BYOND."), confidential = TRUE)

/client/proc/update_ambience_pref()
	if(prefs.sound & SOUND_AMBIENCE)
		if(SSambience.ambience_listening_clients[src] > world.time)
			return // If already properly set we don't want to reset the timer.
		SSambience.ambience_listening_clients[src] = world.time + 10 SECONDS //Just wait 10 seconds before the next one aight mate? cheers.
	else
		SSambience.remove_ambience_client(src)

/client/proc/set_eye(new_eye)
	if(new_eye == eye)
		return
	var/atom/old_eye = eye
	eye = new_eye

	for(var/mob/dead/observer/observe in mob.inventory_observers)
		if(!observe.client)
			observe.handle_when_autoobserve_move()
			LAZYREMOVE(mob.inventory_observers, observe)
			continue
		observe.client.eye = new_eye

	SEND_SIGNAL(src, COMSIG_CLIENT_SET_EYE, old_eye, new_eye)

/**
 * Checks if the client has accepted TOS
 *
 * Runs some checks against vars and the DB to see if the client has accepted TOS.
 * Returns TRUE or FALSE if they have or have not
 */
/client/proc/check_tos_consent()
	// If there is no TOS, auto accept
	if(!GLOB.join_tos)
		tos_consent = TRUE
		return TRUE

	// If theres no DB, assume yes
	if(!SSdbcore.IsConnected())
		tos_consent = TRUE
		return TRUE

	var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey FROM [format_table_name("privacy")] WHERE ckey=:ckey AND consent=1", list(
		"ckey" = ckey
	))
	if(!query.warn_execute())
		qdel(query)
		// If our query failed, just assume yes
		tos_consent = TRUE
		return TRUE

	// If we returned a row, they accepted
	while(query.NextRow())
		qdel(query)
		tos_consent = TRUE
		return TRUE

	qdel(query)
	// If we are here, they have not accepted, and need to read it
	return FALSE

/// Returns the biggest number from client.view so we can do easier maths
/client/proc/maxview()
	var/list/screensize = getviewsize(view)
	return round(max(screensize[1], screensize[2]) / 2)

/// Compiles a full list of verbs and sends it to the browser
/client/proc/init_verbs()
	if(IsAdminAdvancedProcCall())
		return
	var/list/verblist = list()
	var/list/verbstoprocess = verbs.Copy()
	if(mob)
		verbstoprocess += mob.verbs
		for(var/AM in mob.contents)
			var/atom/movable/thing = AM
			verbstoprocess += thing.verbs
	panel_tabs.Cut() // panel_tabs get reset in init_verbs on JS side anyway
	for(var/thing in verbstoprocess)
		var/procpath/verb_to_init = thing
		if(!verb_to_init)
			continue
		if(verb_to_init.hidden)
			continue
		if(!istext(verb_to_init.category))
			continue
		panel_tabs |= verb_to_init.category
		verblist[++verblist.len] = list(verb_to_init.category, verb_to_init.name)
	src.stat_panel.send_message("init_verbs", list(panel_tabs = panel_tabs, verblist = verblist))
	var/list/panel_verbs = list()
	for(var/procpath/verb_to_init as anything in verbstoprocess)
		if(!verb_to_init || verb_to_init.hidden)
			continue
		var/datum/verb_metadata/meta = SSverbs.verbs_by_verb_path[verb_to_init]
		if(!meta && !SSadmin_verbs.admin_verbs_by_verb_path[verb_to_init])
			continue
		if(meta?.src_based)
			continue
		panel_verbs += list(SSverbs.serialize_verb(verb_to_init))
	tgui_panel?.window?.send_message("verbs/init", list("verbs" = panel_verbs))

/client/proc/check_panel_loaded()
	if(stat_panel.is_ready())
		return
	to_chat(src, span_userdanger("Statpanel failed to load, click <a href='byond://?src=[UID()];reload_statbrowser=1'>here</a> to reload the panel "), confidential = TRUE)

/**
 * Handles incoming messages from the stat-panel TGUI.
 */
/client/proc/on_stat_panel_message(type, payload)
	switch(type)
		if("Update-Verbs")
			init_verbs()
		if("Remove-Tabs")
			panel_tabs -= payload["tab"]
		if("Send-Tabs")
			panel_tabs |= payload["tab"]
		if("Reset-Tabs")
			panel_tabs = list()
		if("Set-Tab")
			stat_tab = payload["tab"]
			SSstatpanels.immediate_send_stat_data(src)
		// Uncomment to enable log_debug in stat panel code.
		// Disabled normally due to HREF exploit concerns.
		//if("Statpanel-Debug")
		//	log_debug(payload)
		if("Resend-Asset")
			SSassets.transport.send_assets(src, list(payload))
		if("Debug-Stat-Entry")
			var/stat_item = locateUID(payload["stat_item_uid"])
			if(!check_rights(R_DEBUG | R_VIEWRUNTIMES) || !stat_item)
				return
			var/class
			if(istype(stat_item, /datum/controller/subsystem))
				class = "subsystem"
			else if(istype(stat_item, /datum/controller))
				class = "controller"
			else if(isdatum(stat_item))
				class = "datum"
			else
				class = "unknown"
			debug_variables(stat_item)
			message_admins("Admin [key_name_admin(usr)] is debugging the [stat_item] [class].")

/client/proc/try_open_reagent_editor(atom/target)
	var/target_UID = target.UID()
	var/datum/reagents_editor/editor
	// editors is static, it can be accessed using a null reference
	editor = editor.editors[target_UID]
	if(!editor)
		editor = new /datum/reagents_editor(target)
		editor.editors[target_UID] = editor

	editor.ui_interact(mob)

/client/proc/try_add_reagent(atom/target)
	if(!target.reagents)
		var/amount = tgui_input_number(usr, "Укажите размер хранилища реагентов для [target]", "Размер хранилища", 50)
		if(amount)
			target.create_reagents(amount)
	var/chosen_id
	var/list/reagent_options = sortAssoc(GLOB.chemical_reagents_list)
	switch(tgui_alert(usr, "Выберите метод.", "Добавить реагент", list("Ввести ID", "Выбрать ID")))
		if("Ввести ID")
			var/valid_id
			while(!valid_id)
				chosen_id = tgui_input_text(usr, "Введите ID реагента, который хотите добавить.")
				if(!chosen_id) //Get me out of here!
					break
				for(var/ID in reagent_options)
					if(ID == chosen_id)
						valid_id = 1
				if(!valid_id)
					to_chat(usr, span_warning("Реагента с данным ID не существует!"), confidential = TRUE)
		if("Выбрать ID")
			chosen_id = tgui_input_list(usr, "Выберите реагент для добавления.", "Выберите реагент.", reagent_options)
	if(chosen_id)
		var/amount = tgui_input_number(usr, "Введите количество добавляемого реагента.", "Введите количество.", target.reagents.maximum_volume)
		if(amount)
			target.reagents.add_reagent(chosen_id, amount)
			log_and_message_admins("has added [amount] units of [chosen_id] to \the [target]")

/// This grabs the DPI of the user per their skin
/client/proc/acquire_dpi()
	window_scaling = text2num(winget(src, null, "dpi"))

// This is in its own proc so we can async it out
/client/proc/nag_516()
	if(byond_version >= 516)
		return

	var/choice = alert(src, "Внимание — Ваша версия BYOND: [byond_version].[byond_build]. Скоро минимальная требуемая версия для SS1984 Paradise будет 516, и 515 и ниже больше не будут работать.\
	ТГУИ уже не поддерживает Internet Explorer, а следовательно на 515 и ниже будет работать некорректно. \
	Обновитесь, чтобы избежать проблем в будущем.", " Предупреждение о версии BYOND", "Обновиться сейчас", "Игнорировать")
	if(choice != "Обновиться сейчас")
		return

	src << link("https://secure.byond.com/download/")

///Redirect proc that makes it easier to call the unlock achievement proc. Achievement type is the typepath to the award, user is the mob getting the award, and value is an optional variable used for leaderboard value increments
/client/proc/give_award(achievement_type, mob/user, value = 1)
	return persistent_client.achievements.unlock(achievement_type, user, value)

///Redirect proc that makes it easier to get the status of an achievement. Achievement type is the typepath to the award.
/client/proc/get_award_status(achievement_type, mob/user, value = 1)
	return persistent_client.achievements.get_achievement_status(achievement_type)

/client/proc/set_right_click_menu_mode(shift_only)
	if(shift_only)
		winset(src, SKIN_MAPWINDOW_MAP, "right-click=true")
		winset(src, "ShiftUp", "is-disabled=false")
		winset(src, "Shift", "is-disabled=false")
	else
		winset(src, SKIN_MAPWINDOW_MAP, "right-click=false")
		winset(src, SKIN_DEFAULT_SHIFT, "is-disabled=true")
		winset(src, SKIN_DEFAULT_SHIFTUP, "is-disabled=true")

/client/proc/open_filter_editor(atom/in_atom)
	if(holder)
		holder.filterrific = new /datum/filter_editor(in_atom)
		holder.filterrific.ui_interact(mob)

///opens the particle editor UI for the in_atom object for this client
/client/proc/open_particle_editor(atom/movable/in_atom)
	if(holder)
		holder.particle_test = new /datum/particle_editor(in_atom)
		holder.particle_test.ui_interact(mob)

#undef LIMITER_SIZE
#undef CURRENT_SECOND
#undef SECOND_COUNT
#undef CURRENT_MINUTE
#undef MINUTE_COUNT
#undef ADMINSWARNED_AT

#undef SUGGESTED_CLIENT_VERSION
#undef SUGGESTED_CLIENT_BUILD

GAME_VERB_DESC(/client, stop_client_sounds, "Stop Sounds", "Stop Current Sounds", VERB_CATEGORY_OOC)
	SEND_SOUND(usr, sound(null))
	tgui_panel?.stop_music()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Stop Self Sounds"))

/// Returns TRUE if the map should hide under the lobby and the escape menu: the player turned the preference on, or the server forces it for the default Wine/Proton computer ID.
/client/proc/should_enable_wine_compat_mode()
	if(prefs?.toggles3 & PREFTOGGLE_3_WINE_COMPAT_MODE)
		return TRUE
	if(CONFIG_GET(flag/force_wine_compat_mode) && computer_id == DEFAULT_WINE_CLIENT_ID)
		return TRUE
	return FALSE

/**
 * Shows or hides the map and the title browser for the Wine/Proton compatibility mode.
 *
 * In that mode the map is hidden while the title screen or the escape menu is open, and the title browser is hidden while the escape menu is open.
 * Otherwise the map is shown, and the title browser too while the title screen is up. Call it after any of these states changes.
 */
/client/proc/update_skin_visibility()
	var/compat = should_enable_wine_compat_mode()
	var/hide = compat && (title_screen_shown || escape_menu?.menu_open)
	winset(src, SKIN_MAPWINDOW_MAP, hide ? "is-visible=false" : "is-visible=true")

	if(!title_screen_shown)
		return

	var/hide_title = compat && escape_menu?.menu_open
	winset(src, "title_browser", hide_title ? "is-visible=false" : "is-visible=true")

