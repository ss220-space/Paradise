GLOBAL_VAR_INIT(global_degenerate, FALSE)

/datum/team/terror_spiders
	name = "Пауки Ужаса"
	antag_datum_type = /datum/antagonist/terror_spider
	need_antag_hud = FALSE
	var/list/main_spiders = list(TERROR_QUEEN = list(), TERROR_PRINCE = list(), TERROR_PRINCESS = list(), TERROR_DEFILER = list())
	var/list/terror_infections = list()
	var/list/terror_eggs = list()
	var/datum/objective/spider_get_power/eat_humans/prince_target
	var/datum/objective/spider_get_power/alife_spiders/lay_eggs_target
	var/datum/objective/spider_get_power/spider_infections/infect_target
	var/datum/objective/spider_protect/other_target
	var/datum/objective/spider_protect_egg/protect_egg
	var/obj/structure/spider/eggcluster/terror_eggcluster/empress/empress_egg
	var/terror_announce = FALSE
	var/terror_stage = TERROR_STAGE_START
	var/delay_terror_end = FALSE

/datum/team/terror_spiders/New(list/starting_members)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_EMPRESS_EGG_DESTROYED, PROC_REF(on_empress_egg_destroyed))
	RegisterSignal(SSdcs, COMSIG_GLOB_EMPRESS_EGG_BURST, PROC_REF(on_empress_egg_burst))
	RegisterSignal(SSdcs, COMSIG_GLOB_IFECTION_CREATED, PROC_REF(on_terror_infection_created))
	RegisterSignal(SSdcs, COMSIG_GLOB_IFECTION_REMOVED, PROC_REF(on_terror_infection_removed))

/datum/team/terror_spiders/Destroy(force)
	. = ..()
	UnregisterSignal(SSdcs, list(COMSIG_GLOB_EMPRESS_EGG_DESTROYED, COMSIG_GLOB_IFECTION_REMOVED, COMSIG_GLOB_EMPRESS_EGG_BURST, COMSIG_GLOB_IFECTION_CREATED))

/datum/team/terror_spiders/add_member(datum/mind/new_member, add_objectives)
	if(!new_member?.current || !isterrorspider(new_member.current))
		return
	var/already_in = (new_member in members)
	var/mob/living/simple_animal/hostile/poison/terror_spider/spider = new_member.current
	spider.add_datum_if_not_exist()
	. = ..()
	if(!already_in)
		on_minor_spider_created(new_member)

/datum/team/terror_spiders/proc/spider_announce()
	GLOB.major_announcement.announce(
		message = "Вспышка биологической угрозы 3-го уровня зафиксирована на борту станции [station_name()]. Всему персоналу надлежит сдержать её распространение любой ценой! Особая директива распечатана на всех консолях связи.",
		new_title = ANNOUNCE_BIOHAZARD_RU,
		new_sound = 'sound/effects/siren-spooky.ogg',
		new_sound2 = 'sound/AI/outbreak_terror.ogg'
	)
	SSticker?.mode?.special_directive()
	SSshuttle?.emergency.cancel()
	for(var/datum/mind/mind as anything in get_main_spiders())
		if(mind.current && mind.current.stat != DEAD)
			SSshuttle?.add_hostile_environment(mind)

/datum/team/terror_spiders/proc/egg_announce()
	if(QDELETED(empress_egg))
		return
	GLOB.major_announcement.announce(
		message = "На борту станции [station_name()] зафиксирована биологическая сигнатура яйца Императрицы Ужаса в [get_area(empress_egg)]. Уничтожьте его, пока ситуация не вышла из под контроля.",
		new_title = ANNOUNCE_BIOHAZARD_RU,
		new_sound = 'sound/effects/siren-spooky.ogg'
	)

/datum/team/terror_spiders/proc/spider_win_announce()
	GLOB.major_announcement.announce(
		message = "Подтверждено наличие Императрицы Ужаса на борту [station_name()]. Станция переклассифицированна в гнездо биоугрозы 3-го уровня. Взведение устройства самоуничтожения персоналом или внешними силами в данный момент не представляется возможным. Активация протоколов изоляции.",
		new_title = "Отчёт об объекте [station_name()].",
		new_sound = SSstation.announcer.get_rand_report_sound(),
	)

/datum/team/terror_spiders/proc/get_main_spiders()
	return main_spiders[TERROR_QUEEN] + \
			main_spiders[TERROR_PRINCE] + \
			main_spiders[TERROR_PRINCESS] + \
			main_spiders[TERROR_DEFILER]

/datum/team/terror_spiders/proc/check_main_spiders()
	var/list/major_spiders = get_main_spiders()
	for(var/datum/mind/spider as anything in major_spiders)
		if(!QDELETED(spider) && spider?.current?.stat != DEAD)
			return TRUE
	return FALSE

/datum/team/terror_spiders/proc/on_terror_infection_created(source, eggs)
	SIGNAL_HANDLER
	terror_infections |= eggs
	check_announce()
	if(infect_target.check_completion(spider_team = src))
		for(var/datum/spider in main_spiders[TERROR_DEFILER])
			SEND_SIGNAL(spider, COMSIG_SPIDER_CAN_LAY)

/datum/team/terror_spiders/proc/on_minor_spider_created(mind)
	check_announce()
	if(lay_eggs_target?.check_completion(spider_team = src))
		for(var/datum/spider in (main_spiders[TERROR_QUEEN] + main_spiders[TERROR_PRINCESS]))
			SEND_SIGNAL(spider, COMSIG_SPIDER_CAN_LAY)

/datum/team/terror_spiders/proc/get_terror_spiders_alife_count()
	var/alife_count = 0
	for(var/datum/mind/mind as anything in members)
		if(!QDELETED(mind.current) && mind.current.stat != DEAD)
			alife_count++
	return alife_count

/datum/team/terror_spiders/proc/on_major_spider_created(mind, type)
	if(type == TERROR_OTHER)
		return
	var/list/spiders = main_spiders[type]
	spiders |= mind
	other_target?.generate_text(src)
	if(terror_announce)
		SSshuttle?.add_hostile_environment(mind)

/datum/team/terror_spiders/proc/check_announce()
	if(terror_announce)
		return TRUE
	var/crew_count = num_station_players()
	var/result = FALSE

	if(length(main_spiders[TERROR_PRINCE]))
		result = TRUE

	var/main_spider_exist = check_main_spiders()

	if(main_spider_exist && length(terror_infections) > crew_count * INFECTIONS_ANNOUNCE_TRIGGER)
		result = TRUE

	if(main_spider_exist && get_terror_spiders_alife_count() > crew_count * SPIDERS_ANNOUNCE_TRIGGER)
		result = TRUE

	if(result)
		terror_announce = TRUE
		spider_announce()
	return result

/datum/team/terror_spiders/proc/on_major_spider_died(mind, type)
	ASYNC
		SSshuttle?.remove_hostile_environment(mind)

/datum/team/terror_spiders/proc/on_terror_infection_removed(source, eggs)
	SIGNAL_HANDLER
	terror_infections -= eggs

/datum/team/terror_spiders/proc/on_empress_egg_layed(egg)
	empress_egg = egg
	terror_stage = TERROR_STAGE_PROTECT_EGG
	for(var/datum/spider as anything in members)
		SEND_SIGNAL(spider, COMSIG_EMPRESS_EGG_LAYED)
	give_protect_egg_objective()
	addtimer(CALLBACK(src, PROC_REF(egg_announce)), TIME_TO_ANNOUNCE)

/datum/team/terror_spiders/proc/give_protect_egg_objective()
	if(!protect_egg)
		protect_egg = new
		protect_egg.owner = src
		protect_egg.generate_text(spider_team = src)
	if(protect_egg in objectives)
		return

	add_objective_to_members(protect_egg)

/datum/team/terror_spiders/proc/on_empress_egg_burst()
	SIGNAL_HANDLER
	empress_egg = null
	RegisterSignal(SSdcs, COMSIG_GLOB_WEB_STORM_ENDED, PROC_REF(on_web_storm_ended))
	INVOKE_ASYNC(SSweather, TYPE_PROC_REF(/datum/controller/subsystem/weather, run_weather), /datum/weather/web_storm)
	protect_egg.completed = TRUE
	terror_stage = TERROR_STAGE_STORM

/datum/team/terror_spiders/proc/on_web_storm_ended()
	SIGNAL_HANDLER
	spider_win_announce()
	terror_stage = TERROR_STAGE_END
	if(delay_terror_end)
		terror_stage = TERROR_STAGE_POST_END
	else
		SSticker?.mode?.end_game()
	UnregisterSignal(SSdcs, COMSIG_GLOB_WEB_STORM_ENDED)

/datum/team/terror_spiders/proc/on_empress_egg_destroyed()
	SIGNAL_HANDLER
	GLOB.global_degenerate = TRUE
	for(var/mob/spider in GLOB.ts_spiderlist)
		if(spider)
			to_chat(spider, span_danger("Вы чувствуесте невообразимую боль. Яйцо Императрицы уничтожено."))
	erase_eggs()

/datum/team/terror_spiders/proc/erase_eggs()
	for(var/infection in terror_infections)
		qdel(infection)
	for(var/egg in terror_eggs)
		qdel(egg)

/datum/team/terror_spiders/proc/delay_terror_win()
	delay_terror_end = TRUE

/datum/team/terror_spiders/proc/return_terror_win()
	delay_terror_end = FALSE

/datum/team/terror_spiders/proc/declare_results()
	var/list/text = list()
	if(SSticker?.mode?.station_was_nuked && !terror_stage == TERROR_STAGE_POST_END)
		text += span_fontsize3("<br><br><b>Частичная победа Пауков Ужаса!</b>")
		text += "<br><b>Станция была уничтожена!</b>"
		text += "<br><b>Устройство самоуничтожения сработало, предотвратив распространение Пауков Ужаса.</b>"
	else if(protect_egg?.check_completion(src))
		text += span_fontsize3("<br><br><b>Полная победа Пауков Ужаса!</b>")
		text += "<br><b>Пауки захватили станцию!</b>"
		text += "<br><b>Императрица Ужаса появилась на свет, превратив всю станцию в гнездо.</b>"
	else if(!check_main_spiders())
		text += span_fontsize3("<br><br><b>Полная победа персонала станции!</b>")
		text += "<br><b>Экипаж защитил станцию от Пауков Ужаса!</b>"
		text += "<br><b>Пауки Ужаса были истреблены.</b>"
	else
		text += span_fontsize3("<br><br><b>Ничья!</b>")
		text += "<br><b>Экипаж эвакуирован!</b>"
		text += "<br><b>Пауки Ужаса не были истреблены.</b>"
	text += "<br/><b>Целями Пауков Ужаса было:</b>"
	if(prince_target)
		text += "<br/>Цель Принца: [prince_target.explanation_text] [prince_target.completed? span_green("<b>Успех!</b>") : span_red("Провал.") ]"
		SSblackbox.record_feedback("nested tally", "traitor_objective", 1, list("[prince_target.type]", prince_target.completed? "SUCCESS" : "FAIL"))
	if(infect_target)
		text += "<br/>Цель Осквернителя: [infect_target.explanation_text] [infect_target.check_completion(src)? span_green("<b>Успех!</b>") : span_red("Провал.") ]"
		SSblackbox.record_feedback("nested tally", "traitor_objective", 1, list("[infect_target.type]", infect_target.check_completion(src)? "SUCCESS" : "FAIL"))
	if(lay_eggs_target)
		text += "<br/>Цель Принцессы/Королевы: [lay_eggs_target.explanation_text] [lay_eggs_target.check_completion(src)? span_green("<b>Успех!</b>") : span_red("Провал.")]"
		SSblackbox.record_feedback("nested tally", "traitor_objective", 1, list("[lay_eggs_target.type]", lay_eggs_target.check_completion(src)? "SUCCESS" : "FAIL"))
	if(other_target)
		text += "<br/>Цель Пауков Ужаса: [other_target.explanation_text] [other_target.check_completion(src)? span_green("<b>Успех!</b>") : span_red("Провал.")]"
		SSblackbox.record_feedback("nested tally", "traitor_objective", 1, list("[other_target.type]", other_target.check_completion(src)? "SUCCESS" : "FAIL"))
	if(protect_egg)
		var/completed = protect_egg.check_completion(src) && (!SSticker?.mode?.station_was_nuked || terror_stage == TERROR_STAGE_POST_END)
		text += "<br/>Защита яйца: [protect_egg.explanation_text] [completed ? span_green("<b>Успех!</b>"): span_red("Провал.")]"
		SSblackbox.record_feedback("nested tally", "traitor_objective", 1, list("[protect_egg.type]", completed ? "SUCCESS" : "FAIL"))
	return text

/datum/team/terror_spiders/declare_completion()
	var/list/terror_queens = main_spiders[TERROR_QUEEN]
	var/list/terror_princes = main_spiders[TERROR_PRINCE]
	var/list/terror_princesses = main_spiders[TERROR_PRINCESS]
	var/list/terror_defilers = main_spiders[TERROR_DEFILER]

	if(length(terror_queens) || length(terror_princes) || length(terror_princesses) || length(terror_defilers))
		var/list/text = list()
		text += declare_results()
		text += span_fontsize2("<br/><b>Основа гнезда:</b>")
		if(length(terror_queens))
			text += span_fontsize1("<br/><b>Королев[(length(terror_queens)> 1 ? "ами были" : "ой был")]:</b>")
			for(var/datum/mind/spider in terror_queens)
				text += "<br/><b>[spider.key]</b> был <b>[spider.name]</b>"
		if(length(terror_princes))
			text += span_fontsize1("<br/><b>Принц[(length(terror_queens) > 1 ? "ами были" : "ем был")]:</b>")
			for(var/datum/mind/spider in terror_princes)
				text += "<br/><b>[spider.key]</b> был <b>[spider.name]</b>"
		if(length(terror_princesses))
			text += span_fontsize1("<br/><b>Принцесс[(length(terror_queens) > 1 ? "ами были" : "ой был")]:</b>")
			for(var/datum/mind/spider in terror_princesses)
				text += "<br/><b>[spider.key]</b> был <b>[spider.name]</b>"
		if(length(terror_defilers))
			text += span_fontsize1("<br/><b>Осквернител[(length(terror_queens) > 1 ? "ями были" : "ем был")]:</b>")
			for(var/datum/mind/spider in terror_defilers)
				text += "<br/><b>[spider.key]</b> был <b>[spider.name]</b>"
		if(length(members))
			text += span_fontsize2("<br/><b>Паук[(length(members) > 1 ? "ами Ужаса были" : "ом Ужаса был")]:</b>")
			for(var/datum/mind/spider in members)
				text += "<br/><b>[spider.key]</b> был <b>[spider.name]</b>"
		return text.Join("")

/datum/team/terror_spiders/get_admin_texts()
	. = ..()
	var/list/terror_queens = main_spiders[TERROR_QUEEN]
	var/list/terror_princes = main_spiders[TERROR_PRINCE]
	var/list/terror_princesses = main_spiders[TERROR_PRINCESS]
	var/list/terror_defilers = main_spiders[TERROR_DEFILER]
	if(length(terror_queens) || length(terror_princes)|| length(terror_princesses) || length(terror_defilers))
		if(check_rights(R_EVENT))
			. += "<br/><a href='byond://?_src_=holder;[HrefToken()];team_command=delay_terror_end;team=[UID()]'>Отложить победу Терроров</a> Сейчас: [delay_terror_end? "ON" : "OFF"]<br>"
		var/datum/admins/holder = usr.client.holder
		. += holder.check_role_table("Королевы", terror_queens)
		. += holder.check_role_table("Принцы", terror_princes)
		. += holder.check_role_table("Принцессы", terror_princesses)
		. += holder.check_role_table("Осквернители", terror_defilers)
		var/count_eggs = 0
		var/count_spiderlings = 0
		for(var/obj/structure/spider/eggcluster/terror_eggcluster/E in GLOB.ts_egg_list)
			if(is_station_level(E.z))
				count_eggs += E.spiderling_number
		for(var/obj/structure/spider/spiderling/terror_spiderling/L in GLOB.ts_spiderling_list)
			if(!L.stillborn && is_station_level(L.z))
				count_spiderlings += 1
		. += "<table cellspacing='5'><tr><td>Растущие ПУ на станции: яйца — [count_eggs], спайдерлинги — [count_spiderlings], зараженные гуманоиды — [length(terror_infections)]. </td></tr></table>"

/datum/team/terror_spiders/admin_topic(comand)
	if(comand == "delay_terror_end")
		if(!check_rights(R_ADMIN) || !check_rights(R_EVENT))
			return

		if(!SSticker || !SSticker.mode)
			return

		if(tgui_alert(usr,"Вы действительно хотите [delay_terror_end? "вернуть" : "приостановить"] конец раунда в случае победы Пауков Ужаса?", "", list("Да", "Нет")) == "Нет")
			return

		if(!delay_terror_end)
			delay_terror_win()
		else
			return_terror_win()

		log_and_message_admins("has [delay_terror_end? "stopped" : "returned"] stopped delayed terror win")

/proc/create_terror_spiders(type, count)
	var/mob/living/simple_animal/hostile/poison/terror_spider/spider_type = get_spider_type(type)

	if(!spider_type)
		to_chat(usr, "Некорректный тип паука Ужаса.")
		return FALSE

	var/list/candidates = SSghost_spawns.poll_candidates("Вы хотите занять роль Паука Ужаса?", ROLE_TERROR_SPIDER, TRUE, 60 SECONDS, source = spider_type)
	if(length(candidates) < count)
		message_admins("Warning: not enough players volunteered to be terrors. Could only spawn [length(candidates)] out of [count]!")
		return FALSE

	var/successSpawn = FALSE
	var/vent_spawns = get_valid_vent_spawns(exclude_visible_by_mobs = TRUE)

	while(count && length(candidates))
		var/mob/ghost = pick_n_take(candidates)
		var/obj/machinery/atmospherics/components/unary/vent_pump/vent = pick(vent_spawns)
		var/mob/living/simple_animal/hostile/poison/terror_spider/spider = new spider_type(spider_type.ventcrawler_trait ? vent.loc : pick(GLOB.xeno_spawn))

		spider.possess_by_player(ghost.key)

		if(spider_type.ventcrawler_trait)
			spider.move_into_vent(vent, FALSE)

		spider.add_datum_if_not_exist()

		count--
		successSpawn = TRUE
		log_game("[spider.key] has become [spider].")

	return successSpawn

/proc/get_spider_type(text_type)
	switch(text_type)
		if(TERROR_DEFILER)
			return /mob/living/simple_animal/hostile/poison/terror_spider/defiler
		if(TERROR_PRINCESS)
			return /mob/living/simple_animal/hostile/poison/terror_spider/queen/princess
		if(TERROR_QUEEN)
			return /mob/living/simple_animal/hostile/poison/terror_spider/queen
		if(TERROR_PRINCE)
			return /mob/living/simple_animal/hostile/poison/terror_spider/prince
		else
			return null
