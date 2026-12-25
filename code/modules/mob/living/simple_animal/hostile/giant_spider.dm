//basic spider mob, these generally guard nests
/mob/living/simple_animal/hostile/poison/giant_spider
	name = "giant spider"
	desc = "Мохнатый и тёмно-коричневый, от одного взгляда на него пробирает дрожь. У этого — тёмно-красные глаза."
	icon_state = "guard"
	var/butcher_state = 8 // Icon state for dead spider icons
	icon_living = "guard"
	icon_dead = "guard_dead"
	speak_emote = list("щебечет")
	emote_hear = list("щебечет")
	tts_seed = "Anubarak"
	speak_chance = 5
	turns_per_move = 5
	nightvision = 8
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	butcher_results = list(/obj/item/reagent_containers/food/snacks/monstermeat/spidermeat= 2, /obj/item/reagent_containers/food/snacks/monstermeat/spiderleg= 8)
	response_help  = "гладит"
	response_disarm = "осторожно отодвигает"
	response_harm   = "бьёт"
	unsuitable_cold_damage = 10
	unsuitable_heat_damage = 10
	maxHealth = 200
	health = 200
	obj_damage = 60
	melee_damage_lower = 15
	melee_damage_upper = 20
	faction = list("spiders")
	pass_flags = PASSTABLE
	move_to_delay = 6
	attacktext = "кусает"
	attack_sound = 'sound/weapons/bite.ogg'
	death_sound = 'sound/creatures/spider_death.ogg'
	talk_sound = list('sound/creatures/spider_talk1.ogg', 'sound/creatures/spider_talk2.ogg')
	damaged_sound = list('sound/creatures/spider_attack1.ogg', 'sound/creatures/spider_attack2.ogg')
	gold_core_spawnable = HOSTILE_SPAWN
	var/busy = 0
	footstep_type = FOOTSTEP_MOB_CLAW
	AI_delay_max = 0.5 SECONDS
	hud_type = /datum/hud/simple_animal/spider

/mob/living/simple_animal/hostile/poison/giant_spider/get_ru_names()
	return alist(
		NOMINATIVE = "гигантский паук",
		GENITIVE = "гигантского паука",
		DATIVE = "гигантскому пауку",
		ACCUSATIVE = "гигантского паука",
		INSTRUMENTAL = "гигантским пауком",
		PREPOSITIONAL = "гигантском пауке",
	)

/mob/living/simple_animal/hostile/poison/giant_spider/Initialize(mapload)
	. = ..()
	var/datum/action/innate/web_giant_spider/web_action = new()
	web_action.Grant(src)

/mob/living/simple_animal/hostile/poison/giant_spider/get_spacemove_backup(moving_direction, continuous_move)
	. = ..()
	// If we don't find any normal thing to use, attempt to use any nearby spider structure instead.
	if(!.)
		for(var/obj/structure/spider/spider_thing in range(1, get_turf(src)))
			return spider_thing

//nursemaids - these create webs and eggs
/mob/living/simple_animal/hostile/poison/giant_spider/nurse
	desc = "Мохнатый и бледно-зелёный, от одного взгляда на него пробирает дрожь. У этого — ярко-зелёные глаза."
	icon_state = "nurse"
	icon_living = "nurse"
	icon_dead = "nurse_dead"
	butcher_results = list(/obj/item/reagent_containers/food/snacks/monstermeat/spidermeat= 2, /obj/item/reagent_containers/food/snacks/monstermeat/spiderleg= 8, /obj/item/reagent_containers/food/snacks/monstermeat/spidereggs= 4)

	maxHealth = 40
	health = 40
	melee_damage_lower = 5
	melee_damage_upper = 10
	var/atom/cocoon_target
	var/fed = 0

/mob/living/simple_animal/hostile/poison/giant_spider/nurse/Initialize(mapload)
	. = ..()

	AddElement( \
		/datum/element/reagent_attack, \
		/datum/reagent/spider_venom, \
		30, \
		FALSE, \
		null, \
		list(BODY_ZONE_CHEST, BODY_ZONE_HEAD), \
		)
	var/datum/action/innate/wrap_giant_spider/wrap_action = new()
	wrap_action.Grant(src)
	var/datum/action/innate/lay_eggs_giant_spider/egg_action = new()
	egg_action.Grant(src)

//hunters have the most poison and move the fastest, so they can find prey
/mob/living/simple_animal/hostile/poison/giant_spider/hunter
	desc = "Мохнатый и тёмно-фиолетовый, от одного взгляда на него пробирает дрожь. У этого — сверкающие фиолетовые глаза."
	icon_state = "hunter"
	icon_living = "hunter"
	icon_dead = "hunter_dead"
	maxHealth = 120
	health = 120
	melee_damage_lower = 10
	move_to_delay = 5

/mob/living/simple_animal/hostile/poison/giant_spider/hunter/Initialize(mapload)
	. = ..()

	AddElement(
		/datum/element/reagent_attack, \
		/datum/reagent/spider_venom, \
		10, \
		FALSE, \
		null, \
		list(BODY_ZONE_CHEST, BODY_ZONE_HEAD), \
		)

/mob/living/simple_animal/hostile/poison/giant_spider/handle_automated_movement() //Hacky and ugly.
	. = ..()
	if(AIStatus != AI_IDLE)
		return .

	. = TRUE

	//1% chance to skitter madly away
	if(busy || !prob(1))
		return .

	var/turf/where
	for(var/turf/check as anything in RANGE_TURFS(20, src))
		if(!check.density)
			where = check
			break
	if(!where)
		return .

	stop_automated_movement = TRUE
	Goto(where, move_to_delay)
	addtimer(CALLBACK(src, PROC_REF(start_automated_movement)), 5 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)

/mob/living/simple_animal/hostile/poison/giant_spider/proc/start_automated_movement()
	GLOB.move_manager.stop_looping(src)
	stop_automated_movement = FALSE

/mob/living/simple_animal/hostile/poison/giant_spider/nurse/proc/GiveUp(C)
	spawn(100)
		if(busy == MOVING_TO_TARGET)
			if(cocoon_target == C && get_dist(src,cocoon_target) > 1)
				cocoon_target = null
			busy = 0
			stop_automated_movement = 0

/mob/living/simple_animal/hostile/poison/giant_spider/nurse/handle_automated_movement() //Hacky and ugly.
	if(..())
		var/list/can_see = view(src, 10)
		if(!busy && prob(30))	//30% chance to stop wandering and do something
			//first, check for potential food nearby to cocoon
			for(var/mob/living/C in can_see)
				if(C.stat && !istype(C, /mob/living/simple_animal/hostile/poison/giant_spider) && !C.anchored)
					cocoon_target = C
					busy = MOVING_TO_TARGET
					Goto(C, move_to_delay)
					//give up if we can't reach them after 10 seconds
					GiveUp(C)
					return
			//second, spin a sticky spiderweb on this tile
			var/obj/structure/spider/stickyweb/W = locate() in get_turf(src)
			if(!W)
				Web()
			else
				//third, lay an egg cluster there
				if(fed)
					LayEggs()
				else
					//fourthly, cocoon any nearby items so those pesky pinkskins can't use them
					for(var/obj/O in can_see)
						if(O.anchored)
							continue

						if(isitem(O) || isstructure(O) || ismachinery(O))
							cocoon_target = O
							busy = MOVING_TO_TARGET
							stop_automated_movement = 1
							Goto(O, move_to_delay)
							//give up if we can't reach them after 10 seconds
							GiveUp(O)

		else if(busy == MOVING_TO_TARGET && cocoon_target)
			if(get_dist(src, cocoon_target) <= 1)
				Wrap()

	else
		busy = 0
		stop_automated_movement = 0

/datum/action/innate/web_giant_spider
	name = "Плести паутину"
	desc = "Растягивает липкую паутину, чтобы замедлить добычу."
	button_icon = 'icons/effects/effects.dmi'
	button_icon_state = "stickyweb1"

/datum/action/innate/web_giant_spider/Activate()
	var/mob/living/simple_animal/hostile/poison/giant_spider/user = owner
	user.Web()

/mob/living/simple_animal/hostile/poison/giant_spider/proc/Web()
	var/T = src.loc

	if(busy != SPINNING_WEB)
		busy = SPINNING_WEB
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] начина[PLUR_ET_YUT(src)] выделять липкое вещество."))
		stop_automated_movement = 1
		spawn(40)
			if(busy == SPINNING_WEB && src.loc == T)
				new /obj/structure/spider/stickyweb(T)
			busy = 0
			stop_automated_movement = 0

/datum/action/innate/wrap_giant_spider
	name = "Завернуть"
	desc = "Заворачивает добычу для трапезы, а предметы — для сохранности."
	button_icon = 'icons/effects/effects.dmi'
	button_icon_state = "cocoon_large1"

/datum/action/innate/wrap_giant_spider/Activate()
	var/mob/living/simple_animal/hostile/poison/giant_spider/nurse/user = owner
	user.Wrap()

/mob/living/simple_animal/hostile/poison/giant_spider/nurse/proc/Wrap()
	if(!cocoon_target)
		var/list/choices = list()
		for(var/mob/living/L in view(1, src))
			if(L == src)
				continue
			if(L.stat != DEAD)
				continue
			if(istype(L, /mob/living/simple_animal/hostile/poison/giant_spider))
				continue
			if(Adjacent(L))
				choices += L
		for(var/obj/O in get_turf(src))
			if(O.anchored)
				continue
			if(!(isitem(O) || isstructure(O) || ismachinery(O)))
				continue
			if(Adjacent(O))
				choices += O
		if(length(choices))
			cocoon_target = tgui_input_list(src, "Что вы хотите завернуть в кокон?", , choices)
		else
			to_chat(src, span_warning("Рядом не найдено подходящей мёртвой добычи или объектов, которые можно обернуть."))
			return

	if(cocoon_target && busy != SPINNING_COCOON)
		busy = SPINNING_COCOON
		src.visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] начина[PLUR_ET_YUT(src)] выделять липкое вещество вокруг [cocoon_target.declent_ru(GENITIVE)]."))
		stop_automated_movement = 1
		GLOB.move_manager.stop_looping(src)
		spawn(50)
			if(busy == SPINNING_COCOON)
				if(cocoon_target && isturf(cocoon_target.loc) && get_dist(src,cocoon_target) <= 1)
					var/obj/structure/spider/cocoon/C = new(cocoon_target.loc)
					var/large_cocoon = 0
					C.pixel_x = cocoon_target.pixel_x
					C.pixel_y = cocoon_target.pixel_y
					for(var/obj/item/I in C.loc)
						I.loc = C
					for(var/obj/structure/S in C.loc)
						if(!S.anchored)
							S.loc = C
							large_cocoon = 1
					for(var/obj/machinery/M in C.loc)
						if(!M.anchored)
							M.loc = C
							large_cocoon = 1
					for(var/mob/living/L in C.loc)
						if(istype(L, /mob/living/simple_animal/hostile/poison/giant_spider))
							continue
						if(L.stat != DEAD)
							continue
						large_cocoon = 1
						L.forceMove(C)
						C.pixel_x = L.pixel_x
						C.pixel_y = L.pixel_y
						fed++
						visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] вонза[PLUR_ET_YUT(src)] хоботок в [L.declent_ru(GENITIVE)] и высасывает вязкое вещество."))

						break
					if(large_cocoon)
						C.icon_state = pick("cocoon_large1","cocoon_large2","cocoon_large3")
			cocoon_target = null
			busy = 0
			stop_automated_movement = 0

/datum/action/innate/lay_eggs_giant_spider
	name = "Отложить яйца"
	desc = "Откладывает кладку яиц, но сначала нужно обернуть существо для кормления."
	button_icon = 'icons/effects/effects.dmi'
	button_icon_state = "eggs"

/datum/action/innate/lay_eggs_giant_spider/Activate()
	var/mob/living/simple_animal/hostile/poison/giant_spider/nurse/user = owner
	user.LayEggs()

/mob/living/simple_animal/hostile/poison/giant_spider/nurse/proc/LayEggs()
	var/obj/structure/spider/eggcluster/E = locate() in get_turf(src)
	if(E)
		src.balloon_alert(src, "нет места!")
	else if(!fed)
		src.balloon_alert(src, "вы слишком голодны!")
	else if(busy != LAYING_EGGS)
		busy = LAYING_EGGS
		src.visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] начина[PLUR_ET_YUT(src)] откладывать кладку яиц."))
		stop_automated_movement = 1
		spawn(50)
			if(busy == LAYING_EGGS)
				E = locate() in get_turf(src)
				if(!E)
					var/obj/structure/spider/eggcluster/C = new /obj/structure/spider/eggcluster(src.loc)
					C.faction = faction.Copy()
					C.master_commander = master_commander
					if(ckey)
						C.player_spiders = 1
					fed--
			busy = 0
			stop_automated_movement = 0

