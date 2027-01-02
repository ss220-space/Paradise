GAME_VERB(/mob/living, pray, VERB_PRAY, VERB_CATEGORY_IC)
	VERB_ARG(message, VERB_ARG_TYPE_TEXT, VERB_ARG_SOURCE_INPUT)
	message = sanitize(copytext_char(message, 1, MAX_MESSAGE_LEN))
	if(!message)
		return

	if(client)
		if(check_mute(client.ckey, MUTE_PRAY))
			to_chat(src, span_warning("You cannot pray (muted)."), confidential = TRUE)
			return
		if(client.handle_spam_prevention(message, MUTE_PRAY, OOC_COOLDOWN))
			return

	var/image/cross = image('icons/obj/library.dmi',"bible")
	var/font_color = "purple"
	var/prayer_type = DEFAULT_PRAYER
	var/deity
	if(job == JOB_TITLE_CHAPLAIN)
		if(SSticker?.Bible_deity_name)
			deity = SSticker.Bible_deity_name
		cross = image('icons/obj/library.dmi',"bible_kingyellow")
		font_color = "blue"
		prayer_type = CHAPLAIN_PRAYER
	else if(iscultist(src))
		cross = image('icons/obj/cult.dmi',"tome")
		font_color = "red"
		prayer_type = CULT_PRAYER
		deity = SSticker.cultdat.entity_name
	else if(HAS_TRAIT(src, TRAIT_EVIL))
		prayer_type = EVIL_PRAYER

	add_game_logs("Prayed to the gods: [message]", src)
	GLOB.requests.pray(client, message, job == JOB_TITLE_CHAPLAIN)

	message = "<b><span style='color: [font_color];'>[prayer_type][deity ? " (to [deity])" : ""][HAS_TRAIT(src, TRAIT_HOLY) ? " (blessings: [mind.num_blessed])" : ""]:</span> [key_name(src, 1)] ([ADMIN_QUE(src,"?")]) ([ADMIN_PP(src,"PP")]) ([ADMIN_VV(src,"VV")]) ([ADMIN_TP(src,"TP")]) ([ADMIN_SM(src,"SM")]) ([admin_jump_link(src)]) ([ADMIN_SC(src,"SC")]) (<a href='byond://?_src_=holder;[HrefToken()];Bless=[UID()]'>BLESS</a>) (<a href='byond://?_src_=holder;[HrefToken()];Smite=[UID()]'>SMITE</a>):</b> [message]"
	for(var/client/X in GLOB.admins)
		if(check_rights(R_EVENT, FALSE, X.mob))
			to_chat(X, "[span_notice("[icon2html(cross, X.mob)] [message]")]", confidential = TRUE)
			if(X.prefs.sound & SOUND_PRAYERNOTIFY)
				SEND_SOUND(X, sound('sound/items/PDA/ambicha4-short.ogg'))
	to_chat(src, "Your prayers have been received by the gods.", confidential = TRUE)

	BLACKBOX_LOG_ADMIN_VERB("Pray")

/proc/Centcomm_announce(text, mob/Sender)
	var/msg = sanitize(copytext_char(text, 1, MAX_MESSAGE_LEN))
	GLOB.requests.message_centcom(Sender.client, msg)
	msg = "[span_boldnotice("<span style='color: orange;'>CENTCOMM: ")][key_name(Sender, 1)] ([ADMIN_PP(Sender,"PP")]) ([ADMIN_VV(Sender,"VV")]) ([ADMIN_TP(Sender,"TP")]) ([ADMIN_SM(Sender,"SM")]) ([admin_jump_link(Sender)]) ([ADMIN_BSA(Sender,"BSA")]) ([ADMIN_CENTCOM_REPLY(Sender,"RPLY")])):</span> [msg]"
	for(var/client/X in GLOB.admins)
		if(R_EVENT & X.holder.rights)
			to_chat(X, msg, confidential = TRUE)
			if(X.prefs.sound & SOUND_ADMINHELP)
				SEND_SOUND(X, sound('sound/effects/adminhelp.ogg'))

/proc/Syndicate_announce(text, mob/Sender)
	var/msg = sanitize(copytext_char(text, 1, MAX_MESSAGE_LEN))
	GLOB.requests.message_syndicate(Sender.client, msg)
	msg = "[span_boldnotice("<span style='color: #DC143C;'>SYNDICATE: ")][key_name(Sender, 1)] ([ADMIN_PP(Sender,"PP")]) ([ADMIN_VV(Sender,"VV")]) ([ADMIN_TP(Sender,"TP")]) ([ADMIN_SM(Sender,"SM")]) ([admin_jump_link(Sender)]) ([ADMIN_BSA(Sender,"BSA")]) ([ADMIN_SYNDICATE_REPLY(Sender,"RPLY")]):</span> [msg]"
	for(var/client/X in GLOB.admins)
		if(check_rights(R_EVENT, FALSE, X.mob))
			to_chat(X, msg, confidential = TRUE)
			if(X.prefs.sound & SOUND_ADMINHELP)
				SEND_SOUND(X, sound('sound/effects/adminhelp.ogg'))

/proc/HONK_announce(text, mob/Sender)
	var/msg = sanitize(copytext_char(text, 1, MAX_MESSAGE_LEN))
	GLOB.requests.message_honk(Sender.client, msg)
	msg = "[span_boldnotice("<span style='color: pink;'>HONK: ")][key_name(Sender, 1)] ([ADMIN_PP(Sender,"PP")]) ([ADMIN_VV(Sender,"VV")]) ([ADMIN_TP(Sender,"TP")]) ([ADMIN_SM(Sender,"SM")]) ([admin_jump_link(Sender)]) ([ADMIN_BSA(Sender,"BSA")]) (<a href='byond://?_src_=holder;[HrefToken()];HONKReply=[Sender.UID()]'>RPLY</a>):</span> [msg]"
	for(var/client/X in GLOB.admins)
		if(R_EVENT & X.holder.rights)
			to_chat(X, msg, confidential = TRUE)
			if(X.prefs.sound & SOUND_ADMINHELP)
				SEND_SOUND(X, sound('sound/effects/adminhelp.ogg'))

/proc/ERT_Announce(text , mob/Sender, repeat_warning)
	var/msg = sanitize(copytext_char(text, 1, MAX_MESSAGE_LEN))
	var/insert_this = list(list(
		"time" = station_time_timestamp(),
		"sender_real_name" = "[Sender.real_name ? Sender.real_name : Sender.name]",
		"sender_uid" = Sender.UID(),
		"message" = msg))
	GLOB.ert_request_messages.Insert(1, insert_this) // insert it to the top of the list
	GLOB.requests.request_ert(Sender.client, msg)
	msg = span_adminnotice("<b><span style='color: orange;'>ЗАПРОС ОБР: </span>[key_name(Sender, 1)] ([ADMIN_PP(Sender,"PP")]) ([ADMIN_VV(Sender,"VV")]) ([ADMIN_TP(Sender,"TP")]) ([ADMIN_SM(Sender,"SM")]) ([admin_jump_link(Sender)]) ([ADMIN_BSA(Sender,"BSA")]) (<a href='byond://?_src_=holder;[HrefToken()];ErtReply=[Sender.UID()]'>ОТВЕТИТЬ</a>):</b> [msg]")
	if(repeat_warning)
		msg += "<br>[span_adminnotice("<b>ВНИМАНИЕ: запрос ОБР не получил ответа в течении 15 минут!</b>")]"
	for(var/client/X in GLOB.admins)
		if(check_rights(R_ADMIN, FALSE, X.mob))
			to_chat(X, msg, confidential = TRUE)
			if(X.prefs.sound & SOUND_ADMINHELP)
				SEND_SOUND(X, sound('sound/effects/adminhelp.ogg'))

/proc/Nuke_request(text , mob/Sender)
	var/nuke_code = get_nuke_code()
	var/nuke_status = get_nuke_status()
	var/msg = sanitize(copytext_char(text, 1, MAX_MESSAGE_LEN))
	GLOB.requests.nuke_request(Sender.client, msg)
	msg = span_adminnotice("<b><span style='color: orange;'>NUKE CODE REQUEST: </span>[key_name(Sender)] ([ADMIN_PP(Sender,"PP")]) ([ADMIN_VV(Sender,"VV")]) ([ADMIN_TP(Sender,"TP")]) ([ADMIN_SM(Sender,"SM")]) ([admin_jump_link(Sender)]) ([ADMIN_BSA(Sender,"BSA")]) ([ADMIN_CENTCOM_REPLY(Sender,"RPLY")]):</b> [msg]")
	for(var/client/X in GLOB.admins)
		if(check_rights(R_EVENT, FALSE, X.mob))
			to_chat(X, msg, confidential = TRUE)
			if(nuke_status == NUKE_MISSING)
				to_chat(X, span_userdanger("The nuclear device is not on station!"), confidential = TRUE)
			else
				to_chat(X, span_adminnotice("<b>The nuke code is [nuke_code].</b>"), confidential = TRUE)
				if(nuke_status == NUKE_CORE_MISSING)
					to_chat(X, span_userdanger("The nuclear device does not have a core, and will not arm!"), confidential = TRUE)
			if(X.prefs.sound & SOUND_ADMINHELP)
				SEND_SOUND(X, sound('sound/effects/adminhelp.ogg'))
