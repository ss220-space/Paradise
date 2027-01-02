//generic procs copied from obj/effect/alien
/obj/structure/spider
	name = "web"
	desc = "it's stringy and sticky"
	gender = FEMALE
	icon = 'icons/effects/effects.dmi'
	anchored = TRUE
	max_integrity = 15
	cares_about_temperature = TRUE
	var/mob/living/carbon/human/master_commander = null
	var/new_mind_memory = "Я свободный паук."

/obj/structure/spider/get_ru_names()
	return alist(
		NOMINATIVE = "паутина",
		GENITIVE = "паутины",
		DATIVE = "паутине",
		ACCUSATIVE = "паутину",
		INSTRUMENTAL = "паутиной",
		PREPOSITIONAL = "паутине",
	)

/obj/structure/spider/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	if(damage_type == BURN)//the stickiness of the web mutes all attack sounds except fire damage type
		playsound(loc, 'sound/items/welder.ogg', 100, TRUE)

/obj/structure/spider/run_obj_armor(damage_amount, damage_type, damage_flag = 0, attack_dir)
	if(damage_flag == MELEE)
		switch(damage_type)
			if(BURN)
				damage_amount *= 2
			if(BRUTE)
				damage_amount *= 0.25
	. = ..()

/obj/structure/spider/Destroy()
	master_commander = null
	return ..()

/obj/structure/spider/has_prints()
	return FALSE

/obj/structure/spider/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > 300)
		take_damage(5, BURN, 0, 0)

/obj/structure/spider/stickyweb
	icon_state = "stickyweb1"

/obj/structure/spider/stickyweb/Initialize(mapload)
	. = ..()
	if(prob(50))
		icon_state = "stickyweb2"

/obj/structure/spider/stickyweb/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(checkpass(mover))
		return TRUE
	if(istype(mover, /mob/living/simple_animal/hostile/poison/giant_spider) || isterrorspider(mover))
		return TRUE
	if(isliving(mover) && prob(50))
		to_chat(mover, span_danger("Вы на мгновение застреваете в [declent_ru(PREPOSITIONAL)]."))
		return FALSE
	if(isprojectile(mover))
		return prob(30)

/obj/structure/spider/eggcluster
	name = "egg cluster"
	desc = "Кажется, оно слегка пульсирует внутренней жизнью."
	icon_state = "eggs"
	var/amount_grown = 0
	var/grown_tick_count = 100
	var/player_spiders = 0
	var/list/faction = list("spiders")

/obj/structure/spider/eggcluster/get_ru_names()
	return alist(
		NOMINATIVE = "кладка яиц",
		GENITIVE = "кладки яиц",
		DATIVE = "кладке яиц",
		ACCUSATIVE = "кладку яиц",
		INSTRUMENTAL = "кладкой яиц",
		PREPOSITIONAL = "кладке яиц",
	)

/obj/structure/spider/eggcluster/Initialize(mapload)
	. = ..()
	pixel_x = rand(3,-3)
	pixel_y = rand(3,-3)
	START_PROCESSING(SSobj, src)

/obj/structure/spider/eggcluster/process()
	if(SSmobs.xenobiology_mobs > MAX_GOLD_CORE_MOBS - 10) //eggs gonna chill out until there is less spiders
		return

	amount_grown += rand(0,2)
	if(amount_grown >= grown_tick_count)
		var/num = rand(3, 12)
		for(var/i in 1 to num)
			var/obj/structure/spider/spiderling/S = new /obj/structure/spider/spiderling(loc)
			S.faction = faction.Copy()
			S.master_commander = master_commander
			S.new_mind_memory = master_commander ? "<b>Мой хозяин [master_commander.name], выполню [GEND_HIS_HER(master_commander)] цели любой ценой!</b>" : new_mind_memory
			if(player_spiders)
				S.player_spiders = 1
		qdel(src)

/obj/structure/spider/spiderling
	name = "spiderling"
	desc = "Оно никогда надолго не замирает."
	icon_state = "spiderling"
	anchored = FALSE
	layer = 2.75
	max_integrity = 3
	var/amount_grown = 0
	var/grow_as = null
	var/obj/machinery/atmospherics/unary/vent_pump/entry_vent
	var/travelling_in_vent = FALSE
	var/player_spiders = 0
	var/list/faction = list("spiders")
	var/selecting_player = 0
	///Is this spiderling created from a xenobiology mob?
	var/xenobiology_spawned = FALSE

/obj/structure/spider/spiderling/get_ru_names()
	return alist(
		NOMINATIVE = "паучок",
		GENITIVE = "паучка",
		DATIVE = "паучку",
		ACCUSATIVE = "паучка",
		INSTRUMENTAL = "паучком",
		PREPOSITIONAL = "паучке",
	)

/obj/structure/spider/spiderling/Initialize(mapload)
	. = ..()
	pixel_x = rand(6,-6)
	pixel_y = rand(6,-6)
	START_PROCESSING(SSobj, src)
	AddComponent(/datum/component/swarming)

/obj/structure/spider/spiderling/Destroy()
	STOP_PROCESSING(SSobj, src)
	// Release possible ref if a walk is still being processed
	walk(src, NONE)
	entry_vent = null
	new /obj/effect/decal/cleanable/spiderling_remains(get_turf(src))
	return ..()

/obj/structure/spider/spiderling/attack_hand(mob/living/user)
	. = ..()
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if(user.a_intent == INTENT_HELP)
			visible_message(span_notice("Вы пощекотали брюшко [declent_ru(DATIVE)]."), span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] пощекотал[GEND_A_O_I(user)] брюшко [declent_ru(DATIVE)]."))
			playsound(loc, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
		else
			user.changeNext_move(CLICK_CD_MELEE)
			var/datum/unarmed_attack/attack = human_user.get_unarmed_attack()
			user.do_attack_animation(src, attack.animation_type)
			playsound(src.loc, attack.attack_sound, 25, TRUE, -1)
			attack_generic(user, max_integrity/3)

/obj/structure/spider/spiderling/proc/cancel_vent_move()
	forceMove(entry_vent)
	entry_vent = null

/obj/structure/spider/spiderling/proc/vent_move(obj/machinery/atmospherics/unary/vent_pump/exit_vent)
	if(QDELETED(exit_vent) || exit_vent.welded)
		cancel_vent_move()
		return

	forceMove(exit_vent)
	var/travel_time = round(get_dist(loc, exit_vent.loc) / 2)
	addtimer(CALLBACK(src, PROC_REF(do_vent_move), exit_vent, travel_time), travel_time)

/obj/structure/spider/spiderling/proc/do_vent_move(obj/machinery/atmospherics/unary/vent_pump/exit_vent, travel_time)
	if(QDELETED(exit_vent) || exit_vent.welded)
		cancel_vent_move()
		return

	if(prob(50))
		audible_message(span_hear("Вы слышите, как что-то шуршит в вентиляционных шахтах."))

	addtimer(CALLBACK(src, PROC_REF(finish_vent_move), exit_vent), travel_time)

/obj/structure/spider/spiderling/proc/finish_vent_move(obj/machinery/atmospherics/unary/vent_pump/exit_vent)
	if(QDELETED(exit_vent) || exit_vent.welded)
		cancel_vent_move()
		return
	forceMove(exit_vent.loc)
	entry_vent = null

/obj/structure/spider/spiderling/process()
	if(travelling_in_vent)
		if(!isturf(loc))
			return
		travelling_in_vent = FALSE
		entry_vent = null
		return

	if(entry_vent)
		if(get_dist(src, entry_vent) > 1)
			return
		var/list/vents = list()
		var/datum/pipeline/entry_vent_parent = entry_vent.parent
		for(var/obj/machinery/atmospherics/unary/vent_pump/temp_vent in entry_vent_parent.other_atmosmch)
			vents.Add(temp_vent)
		if(!length(vents))
			entry_vent = null
			return
		var/obj/machinery/atmospherics/unary/vent_pump/exit_vent = pick(vents)
		if(prob(50))
			visible_message("<b>[DECLENT_RU_CAP(src, NOMINATIVE)] забира[PLUR_ET_YUT(src)]ся в вентиляционные шахты!</b>", span_hear("Вы слышите, как что-то шуршит в вентиляционных шахтах."))

		addtimer(CALLBACK(src, PROC_REF(vent_move), exit_vent), rand(2 SECONDS, 6 SECONDS))
		return

	//=================

	if(prob(33))
		if(random_skitter() && prob(40))
			visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] прыгает [pick("прочь"," вокруг", "")]."))
		return

	if(prob(10))
		//ventcrawl!
		for(var/obj/machinery/atmospherics/unary/vent_pump/vent in view(7,src))
			if(vent.welded)
				continue
			entry_vent = vent
			GLOB.move_manager.move_to(src, entry_vent, 1, rand(2, 4))
			break
		return

	if(!isturf(loc))
		return

	amount_grown += rand(0, 2)

	if(amount_grown < 100)
		return

	if(SSmobs.xenobiology_mobs > MAX_GOLD_CORE_MOBS && xenobiology_spawned)
		qdel(src)
		return

	if(!grow_as)
		grow_as = pick(typesof(/mob/living/simple_animal/hostile/poison/giant_spider))

	var/mob/living/simple_animal/hostile/poison/giant_spider/spider = new grow_as(src.loc)
	spider.faction = faction.Copy()
	spider.master_commander = master_commander
	spider.mind?.store_memory(new_mind_memory)
	spider.xenobiology_spawned = xenobiology_spawned
	if(xenobiology_spawned)
		SSmobs.xenobiology_mobs++

	if(player_spiders && !selecting_player)
		selecting_player = TRUE
		INVOKE_ASYNC(src, PROC_REF(find_player_for_spider), spider)
		invisibility = INVISIBILITY_ABSTRACT
	else
		qdel(src)

/obj/structure/spider/spiderling/proc/find_player_for_spider(mob/living/simple_animal/hostile/poison/giant_spider/spider)
	var/list/candidates = SSghost_spawns.poll_candidates("Хотите играть за гигантского паука?", ROLE_GSPIDER, TRUE, source = spider)
	if(!length(candidates))
		qdel(src)
		return
	var/mob/candidate = pick(candidates)
	if(!candidate)
		qdel(src)
		return
	spider.possess_by_player(candidate.key)
	if(spider.master_commander)
		to_chat(spider, span_biggerdanger("Вы — паук, преданный [spider.master_commander]; подчиняйтесь каждому приказу [spider.master_commander] и помогайте [GEND_HIM_HER(spider.master_commander)] в достижении [GEND_HIS_HER(spider.master_commander)] целей любой ценой."))
	add_game_logs("was made giant spider, master: [spider.master_commander ? spider.master_commander : "None"]")
	qdel(src)

/obj/structure/spider/spiderling/proc/random_skitter()
	var/list/available_turfs = list()
	for(var/turf/simulated/S in oview(10, src))
		// no !isspaceturf check needed since /turf/simulated is not a subtype of /turf/space
		if(S.density)
			continue
		available_turfs += S
	if(!length(available_turfs))
		return FALSE
	GLOB.move_manager.move_to(src, pick(available_turfs), 1, rand(2, 4))
	return TRUE

/obj/structure/spider/spiderling/decompile_act(obj/item/matter_decompiler/C, mob/user)
	if(!isdrone(user))
		user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] засасыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] в свой декомпилятор."))
		C.stored_comms["wood"] += 2
		C.stored_comms["glass"] += 2
		qdel(src)
		return TRUE
	return ..()

/obj/effect/decal/cleanable/spiderling_remains
	name = "spiderling remains"
	desc = "Зелёное хлюпающее месиво."
	icon_state = "greenshatter"

/obj/effect/decal/cleanable/spiderling_remains/get_ru_names()
	return alist(
		NOMINATIVE = "останки паучка",
		GENITIVE = "останков паучка",
		DATIVE = "останкам паучка",
		ACCUSATIVE = "останки паучка",
		INSTRUMENTAL = "останками паучка",
		PREPOSITIONAL = "останках паучка",
	)

/obj/structure/spider/cocoon
	name = "cocoon"
	desc = "Нечто, завёрнутое в шёлковистую паутину."
	icon_state = "cocoon1"
	max_integrity = 60

/obj/structure/spider/cocoon/get_ru_names()
	return alist(
		NOMINATIVE = "кокон",
		GENITIVE = "кокона",
		DATIVE = "кокону",
		ACCUSATIVE = "кокон",
		INSTRUMENTAL = "коконом",
		PREPOSITIONAL = "коконе",
	)

/obj/structure/spider/cocoon/Initialize(mapload)
	. = ..()
	icon_state = pick("cocoon1","cocoon2","cocoon3")

/obj/structure/spider/cocoon/Destroy()
	visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] разрывается!"))
	for(var/atom/movable/A in contents)
		A.forceMove(loc)
	return ..()
