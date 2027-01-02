#define ASH_WALKER_SPAWN_THRESHOLD 2
#define ASH_WALKER_EGG_MATURATION_TIME (3 MINUTES)

GLOBAL_LIST_EMPTY(ash_walker_eggs)
GLOBAL_LIST_EMPTY(ash_walker_dens)
GLOBAL_LIST_EMPTY(ash_walker_spawn_turfs)

//The ash walker den consumes corpses or unconscious mobs to create ash walker eggs.
/obj/structure/lavaland/ash_walker
	name = "necropolis tendril nest"
	desc = "Щупальце искажённой злобы. Вокруг него обустроено гнездо, полное быстро растущих яиц..."
	icon = 'icons/mob/nest.dmi'
	icon_state = "ash_walker_nest"

	move_resist = INFINITY // just killing it tears a massive hole in the ground, let's not move it
	anchored = TRUE
	density = TRUE

	resistance_flags = FIRE_PROOF | LAVA_PROOF
	max_integrity = 200

	var/faction = list("ashwalker")
	var/meat_counter = 6

/obj/structure/lavaland/ash_walker/get_ru_names()
	return alist(
		NOMINATIVE = "гнездо некрополя",
		GENITIVE = "гнезда некрополя",
		DATIVE = "гнезду некрополя",
		ACCUSATIVE = "гнездо некрополя",
		INSTRUMENTAL = "гнездом некрополя",
		PREPOSITIONAL = "гнезде некрополя",
	)

/obj/structure/lavaland/ash_walker/Initialize(mapload)
	. = ..()
	AddComponent( \
			/datum/component/aura_healing, \
			range = 4, \
			brute_heal = 0.4, \
			burn_heal = 0.4, \
			toxin_heal = 0.4, \
			blood_heal = 0.4, \
			simple_heal = 1.2, \
			requires_visibility = FALSE, \
			limit_to_trait = TRAIT_HEALS_FROM_ASH_TENDRIL, \
			healing_color = COLOR_GREEN, \
			robot_heal = FALSE, \
		)
	START_PROCESSING(SSprocessing, src)
	GLOB.ash_walker_dens |= src
	for(var/turf/candidate in range(1, get_turf(src)))
		if(is_safe_ash_walker_spawn_turf(candidate))
			GLOB.ash_walker_spawn_turfs |= candidate
	while(meat_counter >= ASH_WALKER_SPAWN_THRESHOLD)
		spawn_mob()

/obj/structure/lavaland/ash_walker/Destroy()
	GLOB.ash_walker_dens -= src
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/structure/lavaland/ash_walker/deconstruct(disassembled)
	var/core_to_drop = pick(subtypesof(/obj/item/assembly/signaler/core))
	new core_to_drop (get_step(loc, pick(GLOB.alldirs)))
	new	/obj/effect/collapse(loc)
	return ..()

/obj/structure/lavaland/ash_walker/process()
	consume()
	spawn_mob()

/obj/structure/lavaland/ash_walker/proc/consume()
	for(var/mob/living/H in view(src, 1)) //Only for corpse right next to/on same tile
		if(!H.stat || isashwalker(H))
			continue
		visible_message(span_warning("Шипастые усики жадно подтаскивают тело [H.declent_ru(GENITIVE)] и разрывают его на куски, окропляя кровью растущие яйца."))
		playsound(get_turf(src),'sound/magic/demon_consume.ogg', 100, TRUE)
		for(var/obj/item/W in H)
			if(!H.drop_item_ground(W))
				qdel(W)
		if(ismegafauna(H))
			meat_counter += 20
		else
			meat_counter++
		H.gib()
		repair_damage(max_integrity * 0.05)//restores 5% hp of tendril

/obj/structure/lavaland/ash_walker/proc/spawn_mob()
	if(meat_counter < ASH_WALKER_SPAWN_THRESHOLD)
		return
	var/shaman_egg_exists = FALSE
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		if(QDELETED(egg) || !istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
			continue
		shaman_egg_exists = TRUE
		break
	var/turf/egg_turf = get_ash_walker_spawn_turf() || get_turf(src)
	if(shaman_egg_exists)
		new /obj/effect/mob_spawn/human/ash_walker(egg_turf)
	else
		new /obj/effect/mob_spawn/human/ash_walker/shaman(egg_turf)
	visible_message(span_danger("Одно из яиц вырастает до огромных размеров и открепляется от щупальца. Оно готово к вылуплению!"))
	meat_counter -= ASH_WALKER_SPAWN_THRESHOLD

/obj/structure/lavaland/ash_walker/no_starting_meat
	meat_counter = 0

/proc/has_other_living_shaman(mob/living/carbon/human/ash_walker)
	for(var/mob/living/carbon/human/other_shaman as anything in GLOB.mob_living_list)
		if(other_shaman == ash_walker || other_shaman.stat == DEAD)
			continue
		if(isashwalkershaman(other_shaman))
			return TRUE
	return FALSE

/proc/has_living_shaman()
	return has_other_living_shaman(null)

/proc/count_free_ash_walker_eggs(wants_shaman)
	var/count = 0
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		if(QDELETED(egg) || egg.incubating || egg.uses <= 0)
			continue
		if(wants_shaman != istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
			continue
		count++
	return count

/proc/find_free_ash_walker_egg_of_type(wants_shaman)
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		if(QDELETED(egg) || egg.incubating || egg.uses <= 0)
			continue
		if(wants_shaman != istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
			continue
		return egg
	return null

/proc/find_free_ash_walker_egg(mob/living/carbon/human/ash_walker)
	var/wants_shaman_egg = isashwalkershaman(ash_walker)
	var/obj/effect/mob_spawn/human/ash_walker/nearest_egg
	var/nearest_distance = INFINITY
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		if(QDELETED(egg) || egg.incubating || egg.uses <= 0 || egg.z != ash_walker.z)
			continue
		if(wants_shaman_egg != istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
			continue
		var/distance = get_dist(egg, ash_walker)
		if(distance >= nearest_distance)
			continue
		nearest_egg = egg
		nearest_distance = distance
	if(nearest_egg)
		return nearest_egg
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		if(QDELETED(egg) || egg.incubating || egg.uses <= 0)
			continue
		if(wants_shaman_egg != istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
			continue
		return egg
	return null

/proc/get_ash_walker_spawn_turf()
	for(var/obj/structure/lavaland/ash_walker/den as anything in GLOB.ash_walker_dens)
		var/turf/den_turf = get_turf(den)
		if(!den_turf)
			continue
		var/list/turf/safe_turfs = list()
		for(var/turf/candidate in range(1, den_turf))
			if(is_safe_ash_walker_spawn_turf(candidate))
				safe_turfs += candidate
		if(length(safe_turfs))
			return pick(safe_turfs)
	for(var/turf/candidate as anything in GLOB.ash_walker_spawn_turfs)
		if(is_safe_ash_walker_spawn_turf(candidate))
			return candidate
	for(var/obj/effect/mob_spawn/human/ash_walker/egg as anything in GLOB.ash_walker_eggs)
		var/turf/egg_turf = get_turf(egg)
		if(is_safe_ash_walker_spawn_turf(egg_turf))
			return egg_turf
	return null

/proc/is_safe_ash_walker_spawn_turf(turf/candidate)
	if(QDELETED(candidate) || !candidate || candidate.density)
		return FALSE
	if(islava(candidate) || ischasm(candidate) || isspaceturf(candidate) || isgroundlessturf(candidate))
		return FALSE
	for(var/atom/movable/blocker as anything in candidate)
		if(blocker.density)
			return FALSE
	return TRUE

/proc/ash_walker_prompt_incubation(datum/weakref/egg_ref, mob/living/carbon/human/new_walker)
	var/obj/effect/mob_spawn/human/ash_walker/egg = egg_ref?.resolve()
	if(!istype(egg) || QDELETED(egg) || QDELETED(new_walker) || egg.incubating_mob != new_walker)
		return
	var/choice = tgui_alert(new_walker, "Начать вылупление яйца?", "Яйцо пеплоходца", list("Начать вылупление", "Сдаться и выйти"), timeout = 30 SECONDS)
	egg = egg_ref?.resolve()
	if(!istype(egg) || QDELETED(egg) || QDELETED(new_walker) || egg.incubating_mob != new_walker)
		return
	if(choice == "Сдаться и выйти")
		egg.surrender_incubation(new_walker)
		return
	egg.start_incubation(new_walker)

/proc/setup_ash_walker(mob/living/carbon/human/ash_walker)
	if(!ash_walker?.dna)
		return
	ash_walker.rename_character(ash_walker.real_name, ash_walker.dna.species.get_random_name(ash_walker.gender))
	ash_walker.faction += "ashwalker"
	if(ash_walker.mind)
		ash_walker.mind.name = ash_walker.real_name
	var/ash_walker_title = isashwalkershaman(ash_walker) ? JOB_TITLE_ASH_WALKER_SHAMAN : JOB_TITLE_ASH_WALKER
	ash_walker.job = ash_walker_title
	if(ash_walker.mind)
		ash_walker.mind.assigned_role = ash_walker_title
		ash_walker.mind.offstation_role = TRUE
	if(!ash_walker.GetComponent(/datum/component/ash_walker_respawn))
		ash_walker.AddComponent(/datum/component/ash_walker_respawn)

/obj/effect/mob_spawn/human/ash_walker
	name = "Ash walker egg"
	desc = "Жёлтое яйцо размером с человека, порождённое каким-то непостижимым существом. Внутри проглядывает гуманоидный силуэт."
	mob_name = "an ash walker"
	icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	icon_state = "ashwalker_egg"
	mob_species = /datum/species/unathi/ashwalker
	outfit = /datum/outfit/ashwalker
	mob_gender = MALE
	roundstart = FALSE
	death = FALSE
	ghost_usable = FALSE
	anchored = FALSE
	move_resist = MOVE_FORCE_NORMAL
	density = FALSE
	important_info = "Не покидайте Лазис без разрешения администратора. Нападать на шахтёрский аванпост можно только в ответ на агрессию."
	description = "Вы — пеплоходец, дикарь из племени коренных обитателей Лазиса. Выживайте, охотьтесь и защищайте своё гнездо. Пользуйтесь примитивными племенными технологиями. Скармливайте трупы щупальцу в гнезде, дабы оно порождало яйца новых пеплоходцев. Вам разрешено атаковать шахтёров и других чужаков."
	flavour_text = "Ваше племя поклоняется Некрополю.\nПустоши для вас — священные земли, а местные чудища — их щедрые дары умелым охотникам.\n\
					Вы видели вдали огни... Они предвещают прибытие чужаков, желающих разорить ваши земли и даже сам Некрополь.\n\
					Но для вас они — лишь очередные подношения для гнезда.\n\n\
					Добывайте для гнезда трупы гуманоидов и зверей. Щупальце поглотит их, порождая яйца новых пеплоходцев. Слава Некрополю!"
	assignedrole = JOB_TITLE_ASH_WALKER
	respawn_cooldown = 10 MINUTES
	skills_ref_job = JOB_TITLE_CIVILIAN
	discount_skill_category = list(/datum/skill/combat)
	skills = alist(
		/datum/skill/general/mod_use = SKILL_LEVEL_NONE,
		/datum/skill/medical/chemistry = SKILL_LEVEL_NONE,
		/datum/skill/medical/genetic = SKILL_LEVEL_NONE,
		/datum/skill/medical/virusology = SKILL_LEVEL_NONE,
		/datum/skill/combat/fists = SKILL_LEVEL_ADVANCED,
		/datum/skill/combat/melee = SKILL_LEVEL_ADVANCED,
		/datum/skill/combat/bows = SKILL_LEVEL_BASIC,
	)
	var/eggtype = "пеплоходца"
	var/incubating = FALSE
	var/mob/living/carbon/human/incubating_mob
	var/incubation_timer
	var/incubation_end_time
	var/incubating_see_invisible
	var/obj/effect/countdown/ash_walker_egg/countdown

/obj/effect/mob_spawn/human/ash_walker/get_ru_names()
	return alist(
		NOMINATIVE = "яйцо пеплоходца",
		GENITIVE = "яйца пеплоходца",
		DATIVE = "яйцу пеплоходца",
		ACCUSATIVE = "яйцо пеплоходца",
		INSTRUMENTAL = "яйцом пеплоходца",
		PREPOSITIONAL = "яйце пеплоходца",
	)

/obj/effect/mob_spawn/human/ash_walker/special(mob/living/carbon/human/new_spawn)
	setup_ash_walker(new_spawn)

/obj/effect/mob_spawn/human/ash_walker/Initialize(mapload)
	ADD_TRAIT(src, TRAIT_CHASM_DESTROYED, INNATE_TRAIT)
	. = ..()
	GLOB.ash_walker_eggs |= src

/obj/effect/mob_spawn/human/ash_walker/Destroy(force)
	if(incubation_timer)
		deltimer(incubation_timer)
	QDEL_NULL(countdown)
	GLOB.ash_walker_eggs -= src
	if(!QDELETED(incubating_mob))
		UnregisterSignal(incubating_mob, COMSIG_QDELETING)
		REMOVE_TRAIT(incubating_mob, TRAIT_CANNOT_GHOST, UNIQUE_TRAIT_SOURCE(src))
		incubating_mob.SetStunned(0)
		if(!isnull(incubating_see_invisible))
			incubating_mob.see_invisible = incubating_see_invisible
		incubating_mob.forceMove(get_turf(src))
	incubating_mob = null
	return ..()

/obj/effect/mob_spawn/human/ash_walker/proc/incubate(mob/living/carbon/human/dead_walker)
	if(incubating || QDELETED(dead_walker) || !dead_walker.mind)
		return FALSE
	var/mob/living/carbon/human/new_walker = create(plr = null, consume = FALSE)
	if(!new_walker)
		return FALSE
	new_walker.timeofdeath = dead_walker.timeofdeath || world.time
	incubating = TRUE
	incubating_mob = new_walker
	RegisterSignal(new_walker, COMSIG_QDELETING, PROC_REF(on_incubating_mob_deleted))
	dead_walker.mind.transfer_to(new_walker)
	setup_ash_walker(new_walker)
	ADD_TRAIT(new_walker, TRAIT_CANNOT_GHOST, UNIQUE_TRAIT_SOURCE(src))
	new_walker.Stun(ASH_WALKER_EGG_MATURATION_TIME)
	new_walker.forceMove(src)
	to_chat(new_walker, span_notice("Вы чувствуете, как скорлупа яйца сжимается вокруг вас."))
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(ash_walker_prompt_incubation), WEAKREF(src), new_walker), 0)
	return TRUE

/obj/effect/mob_spawn/human/ash_walker/proc/on_incubating_mob_deleted(mob/living/carbon/human/new_walker)
	SIGNAL_HANDLER

	if(incubating_mob != new_walker)
		return
	incubating = FALSE
	incubating_mob = null
	incubation_end_time = 0
	QDEL_NULL(countdown)
	if(incubation_timer)
		deltimer(incubation_timer)
		incubation_timer = null

/obj/effect/mob_spawn/human/ash_walker/proc/start_incubation(mob/living/carbon/human/new_walker)
	if(QDELETED(src) || QDELETED(new_walker) || incubating_mob != new_walker)
		return
	new_walker.Stun(ASH_WALKER_EGG_MATURATION_TIME)
	incubating_see_invisible = new_walker.see_invisible
	new_walker.see_invisible = INVISIBILITY_LEVEL_TWO
	to_chat(new_walker, span_notice("Подождите [ASH_WALKER_EGG_MATURATION_TIME / 10] секунд, пока яйцо созреет."))
	visible_message(span_danger("Одно из яиц начинает пульсировать, внутри угадывается силуэт пеплоходца."))
	incubation_end_time = world.time + ASH_WALKER_EGG_MATURATION_TIME
	QDEL_NULL(countdown)
	countdown = new(src)
	countdown.start()
	incubation_timer = addtimer(CALLBACK(src, PROC_REF(finish_incubation)), ASH_WALKER_EGG_MATURATION_TIME)

/obj/effect/mob_spawn/human/ash_walker/proc/get_incubation_seconds_left()
	if(!incubation_end_time)
		return
	return round(max(0, (incubation_end_time - world.time) / 10))

/obj/effect/mob_spawn/human/ash_walker/proc/clear_incubation_visuals(mob/living/carbon/human/new_walker)
	QDEL_NULL(countdown)
	if(!QDELETED(new_walker) && !isnull(incubating_see_invisible))
		new_walker.see_invisible = incubating_see_invisible
		incubating_see_invisible = null

/obj/effect/mob_spawn/human/ash_walker/proc/surrender_incubation(mob/living/carbon/human/new_walker)
	clear_incubation_visuals(new_walker)
	if(!QDELETED(new_walker))
		UnregisterSignal(new_walker, COMSIG_QDELETING)
		REMOVE_TRAIT(new_walker, TRAIT_CANNOT_GHOST, UNIQUE_TRAIT_SOURCE(src))
		new_walker.SetStunned(0)
		new_walker.ghostize()
		qdel(new_walker)
	incubating = FALSE
	incubating_mob = null
	incubation_end_time = 0

/obj/effect/mob_spawn/human/ash_walker/proc/finish_incubation()
	if(QDELETED(src))
		return
	incubation_timer = null
	var/mob/living/carbon/human/new_walker = incubating_mob
	incubating = FALSE
	incubating_mob = null
	clear_incubation_visuals(new_walker)
	incubation_end_time = 0
	if(!QDELETED(new_walker))
		UnregisterSignal(new_walker, COMSIG_QDELETING)
		REMOVE_TRAIT(new_walker, TRAIT_CANNOT_GHOST, UNIQUE_TRAIT_SOURCE(src))
		new_walker.SetStunned(0)
		new_walker.forceMove(get_turf(src))
		to_chat(new_walker, span_notice("Скорлупа трескается, и вы выбираетесь наружу."))
		visible_message(span_danger("Яйцо [eggtype] лопается, выпуская нового пеплоходца!"))
		playsound(get_turf(src), 'sound/magic/demon_consume.ogg', 70, TRUE)
	qdel(src)

/obj/effect/mob_spawn/human/ash_walker/proc/shake_egg()
	animate_shake(src, shake_count = 3, x_amplitude = 3, y_amplitude = 1)

//Ash walker shaman eggs: Spawn in ash walker dens and serve as respawn points for dead shamans.
/obj/effect/mob_spawn/human/ash_walker/shaman
	name = "Ash walker shaman egg"
	desc = "Янтарное яйцо размером с человека, порождённое каким-то непостижимым существом. Внутри проглядывает гуманоидный силуэт."
	icon_state = "shaman_egg"
	mob_name = "an ash walker shaman"
	mob_species = /datum/species/unathi/ashwalker/shaman
	outfit = /datum/outfit/ashwalker/shaman //might be OP, but the flavour is there
	description = "Вы — шаман племени пеплоходцев. Ваше племя поклоняется некрополю. Обеспечьте выживание и лечение подконтрольных вам пеплоходцев. Проводите обряды, направленные на исцеление тела и души, обеспечивайте охотников пропитанием."
	assignedrole = JOB_TITLE_ASH_WALKER_SHAMAN
	eggtype = "шамана пеплоходцев"
	skills_ref_job = JOB_TITLE_DOCTOR
	discount_skill_category = list(/datum/skill/combat, /datum/skill/medical)

/obj/effect/mob_spawn/human/ash_walker/shaman/get_ru_names()
	return alist(
		NOMINATIVE = "яйцо шамана пеплоходцев",
		GENITIVE = "яйца шамана пеплоходцев",
		DATIVE = "яйцу шамана пеплоходцев",
		ACCUSATIVE = "яйцо шамана пеплоходцев",
		INSTRUMENTAL = "яйцом шамана пеплоходцев",
		PREPOSITIONAL = "яйце шамана пеплоходцев",
	)

/datum/outfit/ashwalker
	name ="Ashwalker"
	uniform = /obj/item/clothing/under/ash_walker

/datum/outfit/ashwalker/shaman //yep, we adding uniform available only for lizards
	name = "Ashwalker Shaman"
	uniform = /obj/item/clothing/under/ash_walker_shaman
	head = /obj/item/clothing/head/roach
	neck = /obj/item/clothing/neck/mantle/unathi
	belt = /obj/item/storage/bag/medpouch
	gloves = /obj/item/clothing/gloves/color/black/goliath

/*
This landmark is capable of spawning our updated ash walkers den.
In order of working properly, if you make a new lavaland.dmm map, spawn it always in north-east or north-west.
Preferable coordinates - x:218, y:236.
Use about 3 tiles before lava river and 9 to 10 lava river tiles under this landmark. Watch 'delta/lavaland.dmm' for example.
*/
/obj/ash_walker_landmark
	name = "ash_walker"
	icon = 'icons/misc/Testing/turf_analysis.dmi'
	icon_state = "ash_landmark"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	anchored = TRUE

/obj/ash_walker_landmark/Initialize(mapload)
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(load_map))

/obj/ash_walker_landmark/proc/load_map()
	var/turf/spawn_area = get_turf(src)

	var/datum/map_template/ruin/lavaland/ash_walker_updated/map = new()

	map.load(spawn_area, TRUE)

	qdel(src, force=TRUE)

#undef ASH_WALKER_SPAWN_THRESHOLD
#undef ASH_WALKER_EGG_MATURATION_TIME
