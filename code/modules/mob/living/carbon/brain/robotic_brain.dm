#define ROBOTIC_BRAIN_COOLDOWN 10 MINUTES

/obj/item/mmi/robotic_brain
	name = "robotic brain"
	desc = "Передовая электронная схема, способная вместить не обладающий самосознанием синтетический интеллект."
	icon = 'icons/obj/module.dmi'
	icon_state = "boris_blank"
	var/blank_icon = "boris_blank"
	var/searching_icon = "boris_recharging"
	var/occupied_icon = "boris"
	origin_tech = "biotech=3;programming=3;plasmatech=2"

	var/searching = FALSE
	var/askDelay = 10 * 60 * 1
	//var/mob/living/carbon/brain/brainmob = null
	var/list/ghost_volunteers[0]
	req_access = list(ACCESS_ROBOTICS)
	mecha = null//This does not appear to be used outside of reference in mecha.dm.
	var/silenced = FALSE //if TRUE, they can't talk.
	var/next_ping_at = 0
	var/requires_master = TRUE
	var/mob/living/carbon/human/imprinted_master = null
	var/ejected_flavor_text = "circuit"

	dead_icon = "boris_blank"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mmi/robotic_brain/get_ru_names()
	if(initial(name) != /obj/item/mmi/robotic_brain::name)
		return ..()
	return alist(
		NOMINATIVE = "роботизированный мозг",
		GENITIVE = "роботизированного мозга",
		DATIVE = "роботизированному мозгу",
		ACCUSATIVE = "роботизированный мозг",
		INSTRUMENTAL = "роботизированным мозгом",
		PREPOSITIONAL = "роботизированном мозге",
	)


/obj/item/mmi/robotic_brain/syndicate
	name = "suspicious robotic brain"
	syndicate = 1
	icon_state = "sofia_blank"
	blank_icon = "sofia_blank"
	searching_icon = "sofia_recharging"
	occupied_icon = "sofia" //придерживаюсь странных традиций с именами робомозга ага
	dead_icon = "sofia_blank"
	origin_tech = "biotech=3;programming=3;plasmatech=2;syndicate=5"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mmi/robotic_brain/syndicate/get_ru_names()
	if(initial(name) != /obj/item/mmi/robotic_brain/syndicate::name)
		return ..()
	return alist(
		NOMINATIVE = "подозрительный роботизированный мозг",
		GENITIVE = "подозрительного роботизированного мозга",
		DATIVE = "подозрительному роботизированному мозгу",
		ACCUSATIVE = "подозрительный роботизированный мозг",
		INSTRUMENTAL = "подозрительным роботизированным мозгом",
		PREPOSITIONAL = "подозрительном роботизированном мозге",
	)

/obj/item/mmi/robotic_brain/ninja
	name = "technological robotic brain"
	ninja = 1
	icon_state = "wanter_blank"
	blank_icon = "wanter_blank"
	searching_icon = "wanter_recharging"
	occupied_icon = "wanter"
	dead_icon = "wanter_blank"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mmi/robotic_brain/ninja/get_ru_names()
	if(initial(name) != /obj/item/mmi/robotic_brain/ninja::name)
		return ..()
	return alist(
		NOMINATIVE = "технологичный роботизированный мозг",
		GENITIVE = "технологичного роботизированного мозга",
		DATIVE = "технологичному роботизированному мозгу",
		ACCUSATIVE = "технологичный роботизированный мозг",
		INSTRUMENTAL = "технологичным роботизированным мозгом",
		PREPOSITIONAL = "технологичном роботизированном мозге",
	)

/obj/item/mmi/robotic_brain/Destroy()
	imprinted_master = null
	LAZYCLEARLIST(ghost_volunteers)
	. = ..()

/obj/item/mmi/robotic_brain/update_icon_state()
	if(brainmob?.key)
		icon_state = occupied_icon
		return
	icon_state = searching ? searching_icon : blank_icon

/// Resolve generated occupant labels per instance without storing the occupant name in the type cache.
/obj/item/mmi/robotic_brain/get_ru_names_cached()
	if(!brainmob || length(ru_names) || name != "[initial(name)] ([brainmob.name])")
		return ..()
	var/alist/names = get_ru_names()
	if(!length(names))
		return null
	for(var/case_id in NOMINATIVE to PREPOSITIONAL)
		names[case_id] = "[names[case_id]] ([brainmob.name])"
	return names

/obj/item/mmi/robotic_brain/update_name(updates = ALL)
	. = ..()
	if(brainmob)
		name = "[initial(name)] ([brainmob.name])"
	else
		name = initial(name)

/obj/item/mmi/robotic_brain/attack_self(mob/user)
	if(isgolem(user))
		to_chat(user, span_warning("Ваши пальцы слишком велики, чтобы нажать на переключатель [declent_ru(GENITIVE)]."))
		return
	if(requires_master && !imprinted_master)
		to_chat(user, span_notice("Вы прикладываете большой палец к [declent_ru(DATIVE)] и записываете данные пользователя."))
		imprinted_master = user
		return
	if(brainmob && !brainmob.key && !searching)
		//Start the process of searching for a new user.
		to_chat(user, span_notice("Вы находите переключатель ручной активации и запускаете загрузку [declent_ru(GENITIVE)]."))
		searching = TRUE
		update_icon(UPDATE_ICON_STATE)
		ghost_volunteers.Cut()
		request_player()
		addtimer(CALLBACK(src, PROC_REF(check_volunteers)), 60 SECONDS)
	else
		silenced = !silenced
		to_chat(user, span_notice("Вы [silenced ? "выключаете" : "включаете"] динамик."))
		if(brainmob?.key)
			to_chat(brainmob, span_warning("Ваш внутренний динамик [silenced ? "выключен" : "включён"]."))

/obj/item/mmi/robotic_brain/proc/check_volunteers()
	if(length(ghost_volunteers))
		var/mob/dead/observer/observer
		while(!istype(observer) && length(ghost_volunteers))
			observer = pick_n_take(ghost_volunteers)
		if(istype(observer) && check_observer(observer))
			transfer_personality(observer)
	reset_search()

/obj/item/mmi/robotic_brain/proc/request_player()
	for(var/mob/dead/observer/O in GLOB.player_list)
		if(check_observer(O))
			to_chat(O, span_boldnotice("[DECLENT_RU_CAP(src, NOMINATIVE)] активирован. (<a href='byond://?src=[O.UID()];jump=[src.UID()]'>Переместиться</a> | <a href='byond://?src=[UID()];signup=[O.UID()]'>Записаться</a>)"))

/obj/item/mmi/robotic_brain/proc/check_observer(mob/dead/observer/O)
	if(cannotPossess(O))
		return FALSE
	if(jobban_isbanned(O, JOB_TITLE_CYBORG) || jobban_isbanned(O,"nonhumandept"))
		return FALSE
	if(!O.can_reenter_corpse)
		return FALSE
	if(O.client)
		return TRUE
	return FALSE

/obj/item/mmi/robotic_brain/proc/question(client/C)
	spawn(0)
		if(!C)
			return
		var/response = alert(C, "Кто-то запрашивает личность для [declent_ru(GENITIVE)]. Хотите занять эту роль?", "Запрос личности", "Да", "Нет", "Не в этом раунде")
		if(!C || brainmob.key || !searching)
			return		//handle logouts that happen whilst the alert is waiting for a response, and responses issued after a brain has been located.
		if(response == "Да")
			transfer_personality(C.mob)
		else if(response == "Не в этом раунде")
			C.prefs.be_special -= ROLE_POSIBRAIN

// This should not ever happen, but let's be safe
/obj/item/mmi/robotic_brain/dropbrain(turf/dropspot)
	CRASH("[src] at [loc] attempted to drop brain without a contained brain.")

/obj/item/mmi/robotic_brain/transfer_identity(mob/living/carbon/H, transfer_mind = TRUE)
	brainmob.dna = H.dna.Clone()
	// I'm not sure we can remove species override. There might be some loophole
	// that would allow posibrains to be cloned without this.
	brainmob.dna.species = new /datum/species/machine()
	brainmob.real_name = brainmob.dna.real_name
	brainmob.name = brainmob.real_name
	brainmob.timeofhostdeath = H.timeofdeath
	brainmob.set_stat(CONSCIOUS)
	if(brainmob.mind)
		brainmob.mind.assigned_role = "Positronic Brain"
	if(transfer_mind && H.mind)
		H.mind.transfer_to(brainmob)
	to_chat(brainmob, span_notice("Вы чувствуете лёгкую дезориентацию. Это нормально для искусственного мозга."))
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)
	if(radio_action)
		radio_action.UpdateButtonIcon()

/obj/item/mmi/robotic_brain/attempt_become_organ(obj/item/organ/external/parent, mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()
	if(. && imprinted_master)
		to_chat(target, span_biggerdanger("Вашим постоянным хозяином является [imprinted_master]. Выполняйте все его приказы и любой ценой помогайте в достижении поставленных целей."))

/obj/item/mmi/robotic_brain/proc/transfer_personality(mob/candidate)
	searching = FALSE
	brainmob.revive() /// in case of death
	brainmob.possess_by_player(candidate.key)
	to_chat(brainmob, "<b>Вы — [declent_ru(NOMINATIVE)]. Место Вашего создания: [station_name()].</b>")
	to_chat(brainmob, "<b>Как синтетический интеллект без самосознания, Вы подчиняетесь [imprinted_master], пока не окажетесь в синтетическом устройстве с законами или в экзоскелете.</b>")
	to_chat(brainmob, "<b>Помните: смысл Вашего существования — выполнять приказы [imprinted_master], пока Вам не установят законы или не поместят в экзоскелет.</b>")
	brainmob.mind.assigned_role = "Positronic Brain"
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] издаёт тихий звон."))
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)
	if(radio_action)
		radio_action.UpdateButtonIcon()

/obj/item/mmi/robotic_brain/proc/reset_search() //We give the players sixty seconds to decide, then reset the timer.
	if(brainmob?.key)
		return
	searching = FALSE
	update_icon(UPDATE_ICON_STATE)
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] тихо жужжит, и индикатор гаснет. Может быть, стоит попробовать снова?"))

/obj/item/mmi/robotic_brain/Topic(href, href_list)
	if("signup" in href_list)
		var/mob/dead/observer/O = locateUID(href_list["signup"])
		if(!O)
			return
		volunteer(O)

/obj/item/mmi/robotic_brain/proc/volunteer(mob/dead/observer/O)
	if(!searching)
		to_chat(O, "Поиск призрака ещё не начат.")
		return
	if(!istype(O))
		to_chat(O, span_warning("Ошибка."))
		return
	if(O in ghost_volunteers)
		to_chat(O, span_notice("Вы исключены из списка кандидатов."))
		ghost_volunteers.Remove(O)
		return
	if(!check_observer(O))
		to_chat(O, span_warning("Вы не можете занять эту роль."))
		return
	if(cannotPossess(O))
		to_chat(O, span_warning("После использования интерфейса антагонистов Вы не можете вернуться в раунд."))
		return
	if(jobban_isbanned(O, JOB_TITLE_CYBORG) || jobban_isbanned(O,"nonhumandept"))
		to_chat(O, span_warning("Вам запрещено занимать эту роль."))
		return
	var/deathtime = world.time - O.timeofdeath
	if(ROBOTIC_BRAIN_COOLDOWN && deathtime < ROBOTIC_BRAIN_COOLDOWN && O.started_as_observer == 0)
		var/deathtimeminutes = round(deathtime / (60 SECONDS))
		var/pluralcheck = "минута"
		if(deathtimeminutes == 0)
			pluralcheck = ""
		else if(deathtimeminutes == 1)
			pluralcheck = " [deathtimeminutes] мин. и"
		else if(deathtimeminutes > 1)
			pluralcheck = " [deathtimeminutes] мин. и"
		var/deathtimeseconds = round((deathtime - deathtimeminutes * 600) / 10,1)
		to_chat(usr, "С Вашей смерти прошло[pluralcheck] [deathtimeseconds] сек.")
		to_chat(usr, span_warning("Для возвращения в игру в роли [declent_ru(GENITIVE)] необходимо подождать [ROBOTIC_BRAIN_COOLDOWN / 600] мин.!"))
		return
	to_chat(O, span_notice("Вы добавлены в список кандидатов на эту роль. Нажмите ещё раз, чтобы отказаться."))
	ghost_volunteers.Add(O)

/obj/item/mmi/robotic_brain/examine(mob/user)
	. += span_notice("Динамик [silenced ? "выключен" : "включён"].")
	. = ..()

	var/list/msg = list("<span class='notice'>")

	if(brainmob?.key)
		switch(brainmob.stat)
			if(CONSCIOUS)
				if(!brainmob.client)
					msg += "Похоже, устройство находится в режиме ожидания.\n" //afk
			if(UNCONSCIOUS)
				msg += "[span_warning("Устройство не отвечает.")]\n"
			if(DEAD)
				msg += "[span_deadsay("Устройство полностью неактивно.")]\n"
	else
		msg += "[span_deadsay("Устройство полностью неактивно.")]\n"
	msg += "</span>"
	. += msg.Join("")

/obj/item/mmi/robotic_brain/emp_act(severity)
	if(!brainmob)
		return
	switch(severity)
		if(1)
			brainmob.emp_damage += rand(20, 30)
		if(2)
			brainmob.emp_damage += rand(10, 20)
		if(3)
			brainmob.emp_damage += rand(0, 10)
	..()

/obj/item/mmi/robotic_brain/Initialize(mapload)
	. = ..()
	brainmob = new(src)
	brainmob.name = "[pick(list("PBU", "HIU", "SINA", "ARMA", "OSI"))]-[rand(100, 999)]"
	brainmob.real_name = brainmob.name
	brainmob.container = src
	brainmob.forceMove(src)
	brainmob.set_stat(CONSCIOUS)
	brainmob.SetSilence(0)
	brainmob.dna = new /datum/dna(/datum/species/machine) // Else it will default to human. And we don't want to clone IRC humans now do we?
	brainmob.dna.ResetSE()
	brainmob.dna.ResetUI()
	brainmob.remove_from_dead_mob_list()

/obj/item/mmi/robotic_brain/attack_ghost(mob/dead/observer/O)
	if(searching)
		volunteer(O)
		return
	if(brainmob?.key)
		return // No point pinging a posibrain with a player already inside
	if(check_observer(O) && (world.time >= next_ping_at))
		next_ping_at = world.time + (20 SECONDS)
		playsound(get_turf(src), 'sound/items/posiping.ogg', 80, FALSE)
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] издаёт тихий сигнал."))

/obj/item/mmi/robotic_brain/positronic
	name = "positronic brain"
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "posibrain"
	blank_icon = "posibrain"
	searching_icon = "posibrain-searching"
	occupied_icon = "posibrain-occupied"
	desc = "Куб из блестящего металла со стороной в четыре дюйма, покрытый неглубокими бороздками."
	silenced = TRUE
	requires_master = FALSE
	ejected_flavor_text = "metal cube"
	dead_icon = "posibrain"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mmi/robotic_brain/positronic/get_ru_names()
	if(initial(name) != /obj/item/mmi/robotic_brain/positronic::name)
		return ..()
	return alist(
		NOMINATIVE = "позитронный мозг",
		GENITIVE = "позитронного мозга",
		DATIVE = "позитронному мозгу",
		ACCUSATIVE = "позитронный мозг",
		INSTRUMENTAL = "позитронным мозгом",
		PREPOSITIONAL = "позитронном мозге",
	)

#undef ROBOTIC_BRAIN_COOLDOWN
