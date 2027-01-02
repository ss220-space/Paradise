/mob/new_player
	var/ready = 0
	var/spawning = 0	//Referenced when you want to delete the new_player later on in the code.
	var/totalPlayers = 0		 //Player counts for the Lobby tab
	var/totalPlayersReady = 0
	universal_speak = 1

	invisibility = INVISIBILITY_ABSTRACT

	density = FALSE
	stat = DEAD

/mob/new_player/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	if(flags & INITIALIZED)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags |= INITIALIZED
	if(length(GLOB.newplayer_start))
		forceMove(pick(GLOB.newplayer_start))
	else
		forceMove(locate(1,1,1))
	add_to_mob_list()
	return INITIALIZE_HINT_NORMAL

/mob/new_player/Destroy(force)
	if(mind)
		mind.current = null // We best null their mind as well, otherwise /every/ single new player is going to explode the server a little more going in/out of the round
	return ..()

/mob/new_player/proc/privacy_consent()
	close_window(src, "playersetup")
	var/output = GLOB.join_tos
	output += "<p><a href='byond://?src=[UID()];consent_signed=SIGNED'>Я согласен</a>"
	output += "<p><a href='byond://?src=[UID()];consent_rejected=NOTSIGNED'>Я НЕ согласен</a>"
	var/datum/browser/popup = new(src, "privacy_consent", "<div align='center'>Политика Конфидициальности</div>", 500, 400)
	popup.set_window_options("can_close=0")
	popup.set_content(output)
	popup.open(0)
	return

/mob/new_player/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data

	if(!(SSticker && SSticker.current_state == GAME_STATE_PREGAME && check_rights(R_ADMIN, FALSE, src)))
		return .
	status_tab_data[++status_tab_data.len] = list("Список игроков:", "")
	for(var/mob/new_player/player in GLOB.player_list)
		status_tab_data[++status_tab_data.len] = list("[player.key]", player.ready ? "(Готов)" : "(Не готов)")

/mob/new_player/Topic(href, href_list[])
	if(!client)
		return FALSE

	if(href_list["consent_signed"])
		var/datum/db_query/query = SSdbcore.NewQuery("REPLACE INTO [format_table_name("privacy")] (ckey, datetime, consent) VALUES (:ckey, Now(), 1)", list(
			"ckey" = ckey
		))
		// If the query fails we dont want them permenantly stuck on being unable to accept TOS
		query.warn_execute()
		qdel(query)
		close_window(src, "privacy_consent")
		client.tos_consent = TRUE

	if(href_list["consent_rejected"])
		client.tos_consent = FALSE
		to_chat(usr, span_warning("Прежде чем присоединиться, вы должны согласиться с политикой конфиденциальности!"), confidential = FALSE)
		var/datum/db_query/query = SSdbcore.NewQuery("REPLACE INTO [format_table_name("privacy")] (ckey, datetime, consent) VALUES (:ckey, Now(), 0)", list(
			"ckey" = ckey
		))
		// If the query fails we dont want them permenantly stuck on being unable to accept TOS
		query.warn_execute()
		qdel(query)

	if(href_list["show_preferences"])
		client.prefs.current_tab = 0
		client.prefs.ShowChoices(src)
		return TRUE

	if(href_list["ready"])
		if(!client.tos_consent)
			to_chat(usr, span_warning("Прежде чем присоединиться, вы должны согласиться с политикой конфиденциальности!"), confidential = FALSE)
			privacy_consent()
			return FALSE
		if(client.version_blocked)
			client.show_update_notice()
			return FALSE
		if(CONFIG_GET(number/minimum_byondacc_age) && client.byondacc_age <= CONFIG_GET(number/minimum_byondacc_age))
			if(!client.prefs.discord_id || (client.prefs.discord_id && length(client.prefs.discord_id) == 32))
				client.prefs.load_preferences(client)
				to_chat(usr, span_danger("Вам необходимо привязать ваш профиль в Discord к аккаунту!"), confidential = FALSE)
				to_chat(usr, span_warning("Нажмите на кнопку \"Привязка Discord\" во вкладке \"Special Verbs\", чтобы получить необходимые инструкции."), confidential = FALSE)
				return FALSE
		if(!is_used_species_available(client.prefs.species))
			to_chat(usr, span_warning("Вы не можете играть за выбранную расу персонажа, так как она в данный момент недоступна для вас! Пожалуйста, выберите другую расу."), confidential = FALSE)
			return FALSE
		if(CONFIG_GET(flag/tts_enabled))
			if(!client.prefs.tts_seed)
				to_chat(usr, span_danger("Пожалуйста, настройте голос вашего персонажа! Не забудьте сохранить изменения."), confidential = FALSE)
				client.prefs.ShowChoices(src)
				return FALSE
			var/datum/tts_seed/seed = SStts.tts_seeds[client.prefs.tts_seed]
			if(client.donator_level < seed.donator_level)
				to_chat(usr, span_danger("К сожалению, выбранный вами голос персонажа больше не доступен на вашем текущем уровне подписки."), confidential = FALSE)
				client.prefs.ShowChoices(src)
				return FALSE
		ready = !ready
		client << output(ready, "title_browser:ready")

	if(href_list["skip_antag"])
		client.prefs?.skip_antag = !client.prefs?.skip_antag
		client << output(client.prefs.skip_antag, "title_browser:skip_antag")

	if(href_list["game_preferences"])
		client.prefs.current_tab = 1
		client.prefs.ShowChoices(usr)

	if(href_list["job_preferences"])
		client.prefs.SetChoices(usr)

	if(href_list["wiki"])
		if(tgui_alert(usr, "Открыть вики проекта?", "Вики", list("Да", "Нет")) != "Да")
			return
		client << link(CONFIG_GET(string/wikiurl))

	if(href_list["discord"])
		if(tgui_alert(usr, "Перейти на Discord сервер?", "Discord", list("Да", "Нет")) != "Да")
			return
		client << link(CONFIG_GET(string/discordurl))

	if(href_list["changelog"])
		client.changelog()

	if(href_list["sound_options"])
		client.volume_mixer()

	if(href_list["poll_panel"])
		handle_player_polling()

	if(href_list["viewpoll"])
		var/datum/poll_question/poll = locateUID(href_list["viewpoll"])
		poll_player(poll)

	if(href_list["votepollref"])
		var/datum/poll_question/poll = locateUID(href_list["votepollref"])
		vote_on_poll_handler(poll, href_list)

	if(href_list["refresh"])
		close_window(src, "playersetup")		//closes the player setup window

	if(href_list["observe"])
		if(!client.tos_consent)
			to_chat(usr, span_warning("Прежде чем присоединиться, вы должны согласиться с политикой конфиденциальности!"), confidential = FALSE)
			privacy_consent()
			return FALSE
		if(client.version_blocked)
			client.show_update_notice()
			return FALSE
		if(CONFIG_GET(number/minimum_byondacc_age) && client.byondacc_age <= CONFIG_GET(number/minimum_byondacc_age))
			if(!client.prefs.discord_id || (client.prefs.discord_id && length(client.prefs.discord_id) == 32))
				client.prefs.load_preferences(client)
				to_chat(usr, span_danger("Вам необходимо привязать ваш профиль в Discord к аккаунту!"), confidential = FALSE)
				to_chat(usr, span_warning("Нажмите на кнопку \"Привязка Discord\" во вкладке \"Special Verbs\", чтобы получить необходимые инструкции."), confidential = FALSE)
				return FALSE
		if(!SSticker || SSticker.current_state == GAME_STATE_STARTUP)
			to_chat(usr, span_warning("Пожалуйста, подождите, пока сервер полностью запустится, прежде чем присоединяться!"), confidential = FALSE)
			return FALSE

		if(tgui_alert(src,"Вы уверены что хотите стать наблюдателем?[(CONFIG_GET(flag/respawn_observer) ? "" : " Вы не сможете принять участие в этом раунде в качестве члена экипажа после этого!")]","Наблюдать", list("Да","Нет")) == "Да")
			if(!client)
				return 1
			var/mob/dead/observer/observer = new()
			close_window(src, "playersetup")
			spawning = 1
			// stop_sound_channel(CHANNEL_LOBBYMUSIC)
			client?.tgui_panel?.stop_music()

			observer.started_as_observer = 1
			close_spawn_windows()
			var/obj/O = locate(/obj/effect/landmark/observer_start)
			to_chat(src, span_notice("Телепортация."), confidential = FALSE)
			observer.abstract_move(get_turf(O))
			client.prefs.update_preview_icon(1)
			observer.icon = client.prefs.preview_icon
			observer.alpha = 127

			if(client.prefs.be_random_name)
				client.prefs.real_name = random_name(client.prefs.gender,client.prefs.species)
			observer.real_name = client.prefs.real_name
			observer.name = observer.real_name
			observer.possess_by_player(key)
			observer.persistent_client.time_of_death = world.time
			if(CONFIG_GET(flag/respawn_observer))
				observer.add_to_respawnable_list()			// If enabled in config - observer cant respawn as Player
			qdel(src)
			return 1

	if(href_list["tos"])
		privacy_consent()
		return FALSE

	if(href_list["late_join"])
		if(!client.tos_consent)
			to_chat(usr, span_warning("Прежде чем присоединиться, вы должны согласиться с политикой конфиденциальности!"), confidential = FALSE)
			privacy_consent()
			return FALSE
		if(client.version_blocked)
			client.show_update_notice()
			return FALSE
		if(CONFIG_GET(number/minimum_byondacc_age) && client.byondacc_age <= CONFIG_GET(number/minimum_byondacc_age))
			if(!client.prefs.discord_id || (client.prefs.discord_id && length(client.prefs.discord_id) == 32))
				client.prefs.load_preferences(client)
				to_chat(usr, span_danger("Вам необходимо привязать ваш профиль в Discord к аккаунту!"), confidential = FALSE)
				to_chat(usr, span_warning("Нажмите на кнопку \"Привязка Discord\" во вкладке \"Special Verbs\", чтобы получить необходимые инструкции."), confidential = FALSE)
				return FALSE
		if(!SSticker || SSticker.current_state != GAME_STATE_PLAYING)
			to_chat(usr, span_warning("Раунд либо ещё не готов, либо в данный момент уже завершён..."), confidential = FALSE)
			return
		if(!is_used_species_available(client.prefs.species))
			to_chat(usr, span_warning("Вы не можете играть за выбранную расу персонажа, так как она в данный момент недоступна для вас! Пожалуйста, выберите другую расу."), confidential = FALSE)
			return
		if(CONFIG_GET(flag/tts_enabled))
			if(!client.prefs.tts_seed)
				to_chat(usr, span_danger("Пожалуйста, настройте голос вашего персонажа! Не забудьте сохранить изменения."), confidential = FALSE)
				client.prefs.ShowChoices(src)
				return FALSE
			var/datum/tts_seed/seed = SStts.tts_seeds[client.prefs.tts_seed]
			if(client.donator_level < seed.donator_level)
				to_chat(usr, span_danger("К сожалению, выбранный вами голос персонажа больше не доступен на вашем текущем уровне подписки."), confidential = FALSE)
				client.prefs.ShowChoices(src)
				return FALSE
		if(SSticker?.mode?.late_join(src))
			return
		LateChoices()

	if(href_list["manifest"])
		ViewManifest()

	if(href_list["connect_discord"])
		client?.link_discord_account()

	if(href_list["SelectedJob"])

		if(!GLOB.enter_allowed)
			to_chat(usr, span_notice("Вход в игру невозможен из-за блокировки администрацией!"), confidential = FALSE)
			return

		if(client.prefs.toggles2 & PREFTOGGLE_2_RANDOMSLOT)
			client.prefs.load_random_character_slot(client)

		if(!is_used_species_available(client.prefs.species))
			to_chat(usr, span_warning("Вы не можете играть за выбранную расу персонажа, так как она в данный момент недоступна для вас! Пожалуйста, выберите другую расу."), confidential = FALSE)
			return

		//Prevents people rejoining as same character.
		if(!is_admin(usr)) //Админам можно всё
			for(var/C in GLOB.human_names_list)
				var/char_name = client.prefs.real_name
				if(char_name == C)
					to_chat (usr, span_danger("Уже существует персонаж с таким именем: <b>[C]</b>, пожалуйста, выберите другое имя."), confidential = FALSE)
					return
		if(href_list["SelectedJob"] == JOB_TITLE_PRISONER)
			client.prefs.spawnpoint = "Permabrig"
		AttemptLateSpawn(href_list["SelectedJob"],client.prefs.spawnpoint)
		return

	if(!ready && href_list["preference"])
		if(client)
			client.prefs.process_link(src, href_list)

	if(href_list["change_picture"])
		if(!usr.client.holder.CheckAdminHref(href, href_list))
			return
		SSadmin_verbs.dynamic_invoke_verb(client, /datum/admin_verb/admin_change_title_screen)
		return

	if(href_list["leave_notice"])
		if(!usr.client.holder.CheckAdminHref(href, href_list))
			return
		SSadmin_verbs.dynamic_invoke_verb(client, /datum/admin_verb/change_title_screen_notice)
		return

	if(href_list["switch_server"])
		var/selected_port = text2num(href_list["switch_server"])
		if(selected_port == world.port)
			to_chat(usr, span_warning("Вы уже подключены к данному серверу."), confidential = FALSE)
			return

		to_chat(usr, span_warning("Подключение к новому серверу..."), confidential = FALSE)

		// Formulate a connection URL
		var/target = "byond://[world.internet_address]:[selected_port]"
		src << link(target)
		return

	if(href_list["focus"])
		winset(client, SKIN_MAPWINDOW_MAP, "focus=true")
		return

/mob/new_player/proc/IsJobAvailable(rank)
	var/datum/job/job = SSjobs.GetJob(rank)
	if(!job)
		return 0
	if(!job.is_position_available())
		return 0
	if(jobban_isbanned(src,rank))
		return 0
	if(!job.player_old_enough(client))
		return 0
	if(job.admin_only && !(check_rights(R_ADMIN, FALSE)))
		return 0
	if(job.available_in_playtime(client))
		return 0
	if(!job.can_novice_play(client))
		return 0
	if(istype(job, /datum/job/ash_walker) && !job.check_custom_requirements(client))
		return 0

	if(CONFIG_GET(flag/assistant_limit))
		if(job.title == JOB_TITLE_CIVILIAN)
			var/count = 0
			var/datum/job/security/officer = SSjobs.GetJob(JOB_TITLE_OFFICER)
			var/datum/job/security/warden = SSjobs.GetJob(JOB_TITLE_WARDEN)
			var/datum/job/head_of_staff/hos = SSjobs.GetJob(JOB_TITLE_HOS)
			count += (officer.current_positions + warden.current_positions + hos.current_positions)
			if(job.current_positions > (CONFIG_GET(number/assistant_ratio) * count))
				if(count >= 5) // if theres more than 5 security on the station just let assistants join regardless, they should be able to handle the tide
					return 1
				return 0
	return 1

/mob/new_player/proc/IsAdminJob(rank)
	var/datum/job/job = SSjobs.GetJob(rank)
	if(job.admin_only)
		return 1
	else
		return 0

/mob/new_player/proc/is_used_species_available(species)
	if(has_admin_rights())
		return TRUE
	var/list/available_species = list(SPECIES_HUMAN)
	available_species += CONFIG_GET(str_list/playable_species)
	if(species in available_species)
		return TRUE
	else
		return FALSE

/mob/new_player/proc/IsERTSpawnJob(rank)
	var/datum/job/job = SSjobs.GetJob(rank)
	if(job.spawn_ert)
		return 1
	else
		return 0

/mob/new_player/proc/IsSyndicateCommand(rank)
	var/datum/job/job = SSjobs.GetJob(rank)
	if(job.syndicate_command)
		return 1
	else
		return 0

/mob/new_player/proc/random_job()
	var/jobs_available = list()
	for(var/datum/job/job in SSjobs.occupations)
		if(job && job.allow_random_job && IsJobAvailable(job.title) && !job.barred_by_disability(client) && job.check_custom_requirements(client))
			jobs_available += job.title
	if(!length(jobs_available))
		return FALSE
	return pick(jobs_available)

/mob/proc/move_to_spawn(list/spawn_turfs)
	if(length(GLOB.start_override))
		forceMove(pick(GLOB.start_override))
		return

	forceMove(pick(spawn_turfs))

/mob/proc/spawn_equip(rank)
	if(GLOB.start_override_outfit)
		var/datum/outfit/outfit_override = new GLOB.start_override_outfit
		outfit_override.equip(src)
		return src

	. = SSjobs.EquipRank(src, rank, 1)
	EquipCustomItems(.)

/mob/new_player/proc/AttemptLateSpawn(rank, spawning_at)
	if(src != usr)
		return FALSE

	if(!SSticker || SSticker.current_state != GAME_STATE_PLAYING)
		to_chat(usr, span_warning("Раунд либо ещё не готов, либо уже завершился..."))
		return FALSE

	if(!GLOB.enter_allowed)
		to_chat(usr, span_notice("Администратор заблокировал вход в игру!"))
		return FALSE

	if("[client.prefs.default_slot]" in persistent_client.joined_as_slots)
		tgui_alert(usr, "Вы уже играли за этого персонажа в этом раунде!")
		return FALSE

	if(rank == "RandomJob")
		rank = random_job()
		if(!rank)
			var/msg = "Нет свободных ролей. Пожалуйста, попробуйте позже."
			to_chat(src, msg)
			tgui_alert(usr, msg)
			return FALSE

	if(!IsJobAvailable(rank))
		var/msg = "Должность [rank] недоступна. Пожалуйста, попробуйте другую."
		to_chat(src, span_warning(msg))
		tgui_alert(usr, msg)
		return FALSE

	var/datum/job/thisjob = SSjobs.GetJob(rank)
	if(thisjob.barred_by_disability(client))
		var/msg = "Должность [rank] недоступна в связи с инвалидностью персонажа. Пожалуйста, попробуйте другую."
		to_chat(src, span_warning(msg))
		tgui_alert(usr, msg)
		return FALSE

	if(!thisjob.character_old_enough(client))
		var/datum/species/species = GLOB.all_species[client?.prefs.species]
		var/msg = "Должность [rank] недоступна в связи с недостаточным возрастом персонажа ([client?.prefs.age]). Минимальный возраст — [get_age_limits(species, thisjob.min_age_type)]"
		to_chat(src, span_warning(msg))
		tgui_alert(usr, msg)
		return FALSE

	if(thisjob.species_in_blacklist(client))
		var/msg = "Должность [rank] недоступна для данной расы. Пожалуйста, попробуйте другую."
		to_chat(src, span_warning(msg))
		tgui_alert(usr, msg)
		return FALSE

	if(!thisjob.check_custom_requirements(client))
		var/msg = "Должность [rank] доступна только после получения достижения \"Опора проекта\". Пожалуйста, попробуйте другую."
		to_chat(src, span_warning(msg))
		tgui_alert(usr, msg)
		return FALSE

	SSjobs.AssignRole(src, rank, 1)

	var/mob/living/character = create_character()	//creates the human and transfers vars and mind
	character = SSjobs.AssignRank(character, rank, 1)					//equips the human

	// AIs don't need a spawnpoint, they must spawn at an empty core
	if(character.mind.assigned_role == JOB_TITLE_AI)
		var/mob/living/silicon/ai/ai_character = character.AIize() // AIize the character, but don't move them yet

		// IsJobAvailable for AI checks that there is an empty core available in this list
		ai_character.moveToEmptyCore()
		AnnounceCyborg(ai_character, rank, "был загружен в пустое ядро в [get_area(ai_character)]")

		SSticker.mode.latespawn(ai_character)
		SSticker?.score?.save_silicon_laws(ai_character, additional_info = "latespawn", log_all_laws = TRUE)
		qdel(src)
		return

	//Find our spawning point.
	var/join_message
	var/datum/spawnpoint/spawnpoint

	if(IsAdminJob(rank))
		if(IsERTSpawnJob(rank))
			character.loc = pick(GLOB.ertdirector)

		else if(IsSyndicateCommand(rank))
			character.loc = pick(GLOB.syndicateofficer)

		else
			character.forceMove(pick(GLOB.aroomwarp))

		join_message = "прибыл"

	else
		if(spawning_at)
			spawnpoint = GLOB.spawntypes[spawning_at]

		if(spawnpoint && istype(spawnpoint))
			if(spawnpoint.check_job_spawning(rank))
				character.move_to_spawn(spawnpoint.turfs)
				join_message = spawnpoint.msg

			else
				to_chat(character, "Выбранная вами зона появления ([spawnpoint.display_name]) недоступна для выбранной вами профессии. Вместо этого мы отправляем вас на шаттл Прибытия.")
				character.move_to_spawn(GLOB.latejoin)
				join_message = "прибыл на станцию"

		else
			if(character.mind.assigned_role == JOB_TITLE_PRISONER && length(GLOB.latejoin_prisoner))
				character.move_to_spawn(GLOB.latejoin_prisoner)
				join_message = "очнулся от криогенного сна"

			else
				character.move_to_spawn(GLOB.latejoin)
				join_message = "прибыл на станцию"

	character.lastarea = get_area(loc)
	character = character.spawn_equip(rank)
	SSticker.mode.latespawn(character)

	if(character.mind.assigned_role == JOB_TITLE_CYBORG)
		var/mob/living/silicon/robot/R = character
		AnnounceCyborg(character, R.mind.role_alt_title ? R.mind.role_alt_title : JOB_TITLE_CYBORG, join_message)
		if(!thisjob.is_position_available() && (thisjob in SSjobs.prioritized_jobs))
			SSjobs.prioritized_jobs -= thisjob

		qdel(src)
		return

	SSticker.minds += character.mind//Cyborgs and AIs handle this in the transform proc.	//TODO!!!!! ~Carn
	if(!IsAdminJob(rank))
		GLOB.data_core.manifest_inject(character)
		AnnounceArrival(character, rank, join_message)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(add_employment_contract), character), 3 SECONDS)

		if(GLOB.summon_guns_triggered)
			give_guns(character)
		if(GLOB.summon_magic_triggered)
			give_magic(character)

	if(!thisjob.is_position_available() && (thisjob in SSjobs.prioritized_jobs))
		SSjobs.prioritized_jobs -= thisjob

	qdel(src)

#define ARRIVALS_ANNOUNCEMENT_COMPUTER "Уведомитель о прибытии"

/mob/new_player/proc/AnnounceArrival(mob/living/carbon/human/character, rank, join_message)
	if(!character.mind || character.mind.offstation_role)
		return
	if(SSticker.current_state == GAME_STATE_PLAYING)
		var/ailist[] = list()
		for(var/mob/living/silicon/ai/A in GLOB.alive_mob_list)
			if(A.announce_arrivals)
				ailist += A
		if(length(ailist))
			var/mob/living/silicon/ai/announcer = pick(ailist)
			if(character.mind)
				if((character.mind.assigned_role != JOB_TITLE_CYBORG) && (character.mind.assigned_role != character.mind.special_role))
					var/arrivalmessage = create_announce_message(character, rank, join_message, announcer.arrivalmsg)
					announcer.say(";[arrivalmessage]")

		else
			if(character.mind)
				if((character.mind.assigned_role != JOB_TITLE_CYBORG) && (character.mind.assigned_role != character.mind.special_role))
					var/arrivalmessage = create_announce_message(character, rank, join_message, GLOB.global_announcer_base_text)
					radio_announce(arrivalmessage, ARRIVALS_ANNOUNCEMENT_COMPUTER, PUB_FREQ, follow_target_override = character)

/mob/new_player/proc/create_announce_message(mob/living/carbon/human/arrived, rank, join_message, message)
	if(arrived.mind.role_alt_title)
		rank = arrived.mind.role_alt_title
	message = replacetext(message,"$name",arrived.real_name)
	message = replacetext(message,"$rank",rank ? "[rank]" : "visitor")
	message = replacetext(message,"$species",arrived.dna.species.name)
	message = replacetext(message,"$age",num2text(arrived.age))
	message = replacetext(message,"$gender",arrived.gender == FEMALE ? "Female" : "Male")
	message = replacetext(message,"$join_message",join_message)
	return message

/proc/add_employment_contract(mob/living/carbon/human/employee)
	if(employee.mind?.offstation_role)
		return
	for(var/obj/structure/filingcabinet/employment/cabinet as anything in GLOB.employmentCabinets)
		if(cabinet.populated)
			cabinet.addFile(employee)

/mob/new_player/proc/AnnounceCyborg(mob/living/character, rank, join_message)
	if(SSticker.current_state == GAME_STATE_PLAYING)
		var/ailist[] = list()
		for(var/mob/living/silicon/ai/A in GLOB.alive_mob_list)
			ailist += A
		if(length(ailist))
			var/mob/living/silicon/ai/announcer = pick(ailist)
			if(character.mind)
				if(character.mind.assigned_role != character.mind.special_role)
					var/arrivalmessage = "Новый [rank ? "[rank]" : "турист" ] [join_message ? join_message : "прибыл на станцию"]."
					announcer.say(";[arrivalmessage]", ignore_languages = TRUE)
		else
			if(character.mind)
				if(character.mind.assigned_role != character.mind.special_role)
					// can't use their name here, since cyborg namepicking is done post-spawn, so we'll just say "A new Cyborg has arrived"/"A new Android has arrived"/etc.
					radio_announce("Новый [rank ? " [rank]" : " турист" ] [join_message ? join_message : "прибыл на станцию"].", ARRIVALS_ANNOUNCEMENT_COMPUTER, PUB_FREQ, follow_target_override = character)

#undef ARRIVALS_ANNOUNCEMENT_COMPUTER

/mob/new_player/proc/LateChoices()
	var/mills = ROUND_TIME // 1/10 of a second, not real milliseconds but whatever
	//var/secs = ((mills % 36000) % 600) / 10 //Not really needed, but I'll leave it here for refrence.. or something
	var/mins = (mills % 36000) / 600
	var/hours = mills / 36000

	var/dat = {"<html><meta charset="UTF-8"><body><center>"}
	dat += "Продолжительность раунда: [round(hours)]h [round(mins)]m<br>"
	dat += "<b>Уровень угрозы на станции: [SSsecurity_level.get_colored_current_security_level_name()]</b><br>"

	if(EMERGENCY_ESCAPED_OR_ENDGAMED)
		dat += "<span style='color: red;'><b>Экипаж объекта был эвакуирован.</b></span><br>"
	else if((SSshuttle.emergency?.mode == SHUTTLE_CALL) || EMERGENCY_AT_LEAST_DOCKED)
		dat += "<span style='color: red;'>В настоящее время экипаж объекта проходит процедуру эвакуации.</span><br>"

	if(length(SSjobs.prioritized_jobs))
		dat += "<span style='color: lime;'>Объект отметил эти позиции как приоритетные: "
		var/amt = length(SSjobs.prioritized_jobs)
		var/amt_count
		for(var/datum/job/a in SSjobs.prioritized_jobs)
			amt_count++
			if(amt_count != amt)
				dat += " [get_job_title_ru(a.title)], "
			else
				dat += " [get_job_title_ru(a.title)]. </span><br>"

	var/num_jobs_available = 0
	var/list/activePlayers = list()
	var/list/categorizedJobs = list(
		STATION_DEPARTMENT_RU_COMMAND = list(jobs = list(), titles = GLOB.command_positions, color = "#aac1ee"),
		STATION_DEPARTMENT_RU_ENGINEERING = list(jobs = list(), titles = GLOB.engineering_positions, color = "#ffd699"),
		STATION_DEPARTMENT_RU_SECURITY = list(jobs = list(), titles = GLOB.security_positions, color = "#ff9999"),
		STATION_DEPARTMENT_RU_OTHER = list(jobs = list(), titles = list(), color = "#ffffff", colBreak = 1),
		STATION_DEPARTMENT_RU_SILICON = list(jobs = list(), titles = GLOB.nonhuman_positions, color = "#ccffcc"),
		STATION_DEPARTMENT_RU_SERVICE = list(jobs = list(), titles = GLOB.service_positions, color = "#cccccc"),
		STATION_DEPARTMENT_RU_MEDICAL = list(jobs = list(), titles = GLOB.medical_positions, color = "#99ffe6", colBreak = 1),
		STATION_DEPARTMENT_RU_SCIENCE = list(jobs = list(), titles = GLOB.science_positions, color = "#e6b3e6"),
		STATION_DEPARTMENT_RU_SUPPLY = list(jobs = list(), titles = GLOB.supply_positions, color = "#ead4ae"),
		STATION_DEPARTMENT_RU_ASH_WALKER = list(jobs = list(), titles = list(JOB_TITLE_ASH_WALKER, JOB_TITLE_ASH_WALKER_SHAMAN), color = "#9e6b3f", colBreak = 1),
	)
	for(var/datum/job/job in SSjobs.occupations)
		if(job && IsJobAvailable(job.title) && !job.barred_by_disability(client))
			num_jobs_available++
			activePlayers[job] = 0
			var/categorized = 0
			// Only players with the job assigned and AFK for less than 10 minutes count as active
			for(var/mob/M in GLOB.player_list) if(M.mind && M.client && M.mind.assigned_role == job.title && M.client.inactivity <= 10 MINUTES)
				activePlayers[job]++
			for(var/jobcat in categorizedJobs)
				var/list/jobs = categorizedJobs[jobcat]["jobs"]
				if(job.title in categorizedJobs[jobcat]["titles"])
					categorized = 1
					if(jobcat == STATION_DEPARTMENT_RU_COMMAND) // Put captain at top of command jobs
						if(job.title == JOB_TITLE_CAPTAIN)
							jobs.Insert(1, job)
						else
							jobs += job
					else // Put heads at top of non-command jobs
						if(job.title in GLOB.command_positions)
							jobs.Insert(1, job)
						else
							jobs += job
			if(!categorized)
				categorizedJobs[STATION_DEPARTMENT_RU_OTHER]["jobs"] += job

	if(num_jobs_available)
		dat += "Выберите из следующих открытых позиций:<br><br>"
		dat += "<table><tr><td valign='top'>"
		for(var/jobcat in categorizedJobs)
			if(categorizedJobs[jobcat]["colBreak"])
				dat += "</td><td valign='top'>"
			if(length(categorizedJobs[jobcat]["jobs"]) < 1)
				continue
			var/color = categorizedJobs[jobcat]["color"]
			dat += "<fieldset style='border: 2px solid [color]; display: inline'>"
			dat += "<legend align='center' style='color: [color]'>[jobcat]</legend>"
			if(jobcat == STATION_DEPARTMENT_RU_OTHER)
				dat += "<a href='byond://?src=[UID()];SelectedJob=RandomJob'>Случайно (из доступных)</a><br>"
			for(var/datum/job/job in categorizedJobs[jobcat]["jobs"])
				if(job in SSjobs.prioritized_jobs)
					dat += "<a href='byond://?src=[UID()];SelectedJob=[job.title]'><span style='color: lime;'><b>[get_job_title_ru(job.title)] ([job.current_positions]) (Активно: [activePlayers[job]])</b></span></a><br>"
				else
					dat += "<a href='byond://?src=[UID()];SelectedJob=[job.title]'>[get_job_title_ru(job.title)] ([job.current_positions]) (Активно: [activePlayers[job]])</a><br>"
			dat += "</fieldset><br>"

		dat += "</td></tr></table></center>"
	else
		dat += "<br><br><center>Открытые позиции отсутствуют.<br>Попробуйте снова через несколько минут.<br>Или зайдите за наблюдателя.</center>"
	// Added the new browser window method
	var/datum/browser/popup = new(src, "latechoices", "Выбор должности", 1250, 600)
	popup.add_stylesheet("playeroptions", 'html/browser/playeroptions.css')
	popup.add_script("delay_interactivity", 'html/browser/delay_interactivity.js')
	popup.set_content(dat)
	popup.open(0) // 0 is passed to open so that it doesn't use the onclose() proc

// If current character can't be antagonist, try to pick random character, who can.
/mob/new_player/proc/handle_can_be_antagonist()
	if(!mind.special_role || client.prefs.can_be_antagonist)
		return

	client.prefs.get_possible_antagonist()

/mob/new_player/proc/create_character()
	spawning = TRUE
	close_spawn_windows()

	check_prefs_are_sane()
	var/mob/living/carbon/human/new_character = new(loc)
	new_character.lastarea = get_area(loc)


	handle_can_be_antagonist()
	if(SSticker.random_players || appearance_isbanned(new_character))
		client.prefs.random_character()
		client.prefs.real_name = random_name(client.prefs.gender)

	LAZYADD(persistent_client.joined_as_slots, "[client.prefs.default_slot]")

	client.prefs.copy_to(new_character)

	// stop_sound_channel(CHANNEL_LOBBYMUSIC)
	client?.tgui_panel?.stop_music()

	if(mind)
		mind.active = FALSE					// we wish to transfer the key manually

		if(mind.assigned_role == JOB_TITLE_CLOWN)				// give them a clownname if they are a clown
			new_character.real_name = pick(GLOB.clown_names)	// I hate this being here of all places but unfortunately dna is based on real_name!
			new_character.rename_self(JOB_TITLE_CLOWN)

		else if(mind.assigned_role == JOB_TITLE_MIME)
			new_character.real_name = pick(GLOB.mime_names)
			new_character.rename_self(JOB_TITLE_MIME)

		mind.set_original_mob(new_character)
		mind.transfer_to(new_character)					// won't transfer key since the mind is not active
		GLOB.human_names_list += new_character.real_name

	new_character.possess_by_player(key)		// Manually transfer the key to log them in

	return new_character

// This is to check that the player only has preferences set that they're supposed to
/mob/new_player/proc/check_prefs_are_sane()
	var/datum/species/chosen_species
	if(client.prefs.species)
		chosen_species = GLOB.all_species[client.prefs.species]
	if(!chosen_species)
		// Have to recheck admin due to no usr at roundstart. Latejoins are fine though.
		stack_trace("[src] had species [client.prefs.species], though they weren't supposed to. Setting to Human.")
		client.prefs.species = SPECIES_HUMAN

	var/datum/language/chosen_language
	if(client.prefs.language)
		chosen_language = GLOB.all_languages[client.prefs.language]
	if((!chosen_language && client.prefs.language != LANGUAGE_NONE) || (chosen_language && chosen_language.flags & RESTRICTED))
		stack_trace("[src] had language [client.prefs.language], though they weren't supposed to. Setting to None.")
		client.prefs.language = LANGUAGE_NONE
		INVOKE_ASYNC(src, PROC_REF(save_character))

/mob/new_player/proc/save_character()
	client?.prefs?.save_character(client)

/mob/new_player/proc/ViewManifest()
	GLOB.generic_crew_manifest.ui_interact(usr)

/mob/new_player/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	return FALSE

/mob/new_player/proc/close_spawn_windows()
	close_window(src, "latechoices") //closes late choices window
	close_window(src, "playersetup") //closes the player setup window
	close_window(src, "preferences") //closes preferences
	close_window(src, "mob_occupation") //closes job selection

/mob/new_player/proc/has_admin_rights()
	return check_rights(R_ADMIN, FALSE, src)

/mob/new_player/get_gender()
	if(!client || !client.prefs) ..()
	return client.prefs.gender

/mob/new_player/is_ready()
	return ready && ..()

/mob/new_player/mob_negates_gravity()
	return TRUE //no need to calculate if they have gravity.

