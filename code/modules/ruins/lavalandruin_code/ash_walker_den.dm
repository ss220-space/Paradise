#define ASH_WALKER_SPAWN_THRESHOLD 2

//The ash walker den consumes corpses or unconscious mobs to create ash walker eggs. For more info on those, check ghost_role_spawners.dm
/obj/structure/lavaland/ash_walker
	name = "necropolis tendril nest"
	desc = "Щупальце искажённой злобы. Вокруг него обустроено гнездо, полное быстро растущих яиц..."
	icon = 'icons/mob/nest.dmi'
	icon_state = "ash_walker_nest"
	layer = TOPDOWN_ABOVE_WATER_LAYER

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

/obj/structure/lavaland/ash_walker/Destroy()
	. = ..()
	STOP_PROCESSING(SSprocessing, src)

/obj/structure/lavaland/ash_walker/deconstruct(disassembled)
	var/core_to_drop = pick(subtypesof(/obj/item/assembly/signaler/core))
	new core_to_drop (get_step(loc, pick(GLOB.alldirs)))
	var/sound/tendril_destroyed = sound('sound/effects/tendril_destroyed.ogg')
	for(var/mob/a in GLOB.player_list)
		if(HAS_MIND_TRAIT(a, TRAIT_ASH_WALKER))
			to_chat(a, span_userdanger("Вы чувствуете как утрачиваете связь с Некрополем. Что-то ужасное случилось в Логове!"))
			a.playsound_local(a, null, 100, FALSE, 0, FALSE, pressure_affected = FALSE, sound_to_use = tendril_destroyed)
	new	/obj/effect/collapse(loc)
	return ..()

/obj/structure/lavaland/ash_walker/process()
	consume()
	spawn_mob()

/obj/structure/lavaland/ash_walker/proc/consume()
	for(var/mob/living/H in view(src, 1)) //Only for corpse right next to/on same tile
		if(H.stat)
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
	if(meat_counter >= ASH_WALKER_SPAWN_THRESHOLD)
		//spawn a shaman if there isn't a living one, or an egg for one
		var/shaman = TRUE
		for(var/mob/living/carbon/human/lizardfinder in GLOB.mob_living_list)
			if(is_species(lizardfinder, /datum/species/unathi/ashwalker/shaman))
				shaman = FALSE //lizard found
		if(shaman)
			for(var/spawners in GLOB.mob_spawners)//if an admin spawns in a shaman egg somewhere randomly, that will prevent any eggs from spawning normally
				for(var/egg in GLOB.mob_spawners[spawners])
					if(istype(egg, /obj/effect/mob_spawn/human/ash_walker/shaman))
						shaman = FALSE
						break
		if(shaman)//is a shaman being spawned?
			new /obj/effect/mob_spawn/human/ash_walker/shaman(get_step(loc, pick(GLOB.alldirs)))
		else
			new /obj/effect/mob_spawn/human/ash_walker(get_step(loc, pick(GLOB.alldirs)))
		visible_message(span_danger("Одно из яиц вырастает до огромных размеров и открепляется от щупальца. Оно готово к вылуплению!"))
		meat_counter -= ASH_WALKER_SPAWN_THRESHOLD

/obj/effect/mob_spawn/human/ash_walker
	name = "Ash walker egg"
	desc = "Жёлтое яйцо размером с человека, порождённое каким-то непостижимым существом. Внутри проглядывает гуманоидный силуэт."
	mob_name = "an ash walker"
	icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	icon_state = "ashwalker_egg"
	allow_species_pick = TRUE
	pickable_species = list(SPECIES_UNATHI)
	mob_species = /datum/species/unathi/ashwalker
	outfit = /datum/outfit/ashwalker
	mob_gender = MALE
	allow_prefs_prompt = TRUE
	allow_name_pick = TRUE
	allow_tts_pick = FALSE
	roundstart = FALSE
	death = FALSE
	anchored = FALSE
	move_resist = MOVE_FORCE_NORMAL
	density = FALSE
	important_info = "Не покидайте Лазис без разрешения администратора. Нападать на шахтёрский аванпост можно только в ответ на агрессию."
	description = "Вы — пеплоходец, дикарь из племени коренных обитателей Лазиса. Выживайте, охотьтесь и защищайте своё гнездо. Пользуйтесь примитивными племенными технологиями. Скармливайте трупы щупальцу в гнезде, дабы оно порождало яйца новых пеплоходцев. Вам разрешено атаковать шахтёров и других чужаков."
	flavour_text = "Ваше племя поклоняется Некрополю.\nПустоши для вас — священные земли, а местные чудища — их щедрые дары умелым охотникам.\n\
					Вы видели вдали огни... Они предвещают прибытие чужаков, желающих разорить ваши земли и даже сам Некрополь.\n\
					Но для вас они — лишь очередные подношения для гнезда.\n\n\
					Добывайте для гнезда трупы гуманоидов и зверей. Щупальце поглотит их, порождая яйца новых пеплоходцев. Слава Некрополю!"
	assignedrole = "Ash Walker"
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
		/datum/skill/service/mining = SKILL_LEVEL_BASIC,
		/datum/skill/medical/heal = SKILL_LEVEL_BEGINNER,
	)
	var/eggtype = "пеплоходца"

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
	new_spawn.set_species(/datum/species/unathi/ashwalker)
	new_spawn.faction += "ashwalker"
	ADD_TRAIT(new_spawn.mind, TRAIT_ASH_WALKER, UNIQUE_TRAIT_SOURCE(new_spawn.mind))
	new_spawn.s_tone = 0
	new_spawn.skin_colour = "#000000"
	new_spawn.gender = "male"
	new_spawn.regenerate_icons()
	new_spawn.remove_language(LANGUAGE_CLOWN, LANGUAGE_GUTTER, LANGUAGE_NEO_RUSSIAN, LANGUAGE_TRADER)

/obj/effect/mob_spawn/human/ash_walker/Initialize(mapload)
	. = ..()
	var/area/A = get_area(src)
	if(A)
		notify_ghosts("Яйцо [eggtype] готово вылупиться в [A.name].", source = src, action = NOTIFY_ATTACK, flashwindow = FALSE)

//Ash walker shaman eggs: Spawns in ash walker dens in lavaland. Only one can exist at a time, they are squishier than regular ashwalkers, and have the sole purpose of keeping other ashwalkers alive.
/obj/effect/mob_spawn/human/ash_walker/shaman
	name = "Ash walker shaman egg"
	desc = "Янтарное яйцо размером с человека, порождённое каким-то непостижимым существом. Внутри проглядывает гуманоидный силуэт."
	icon_state = "shaman_egg"
	mob_name = "an ash walker shaman"
	mob_species = /datum/species/unathi/ashwalker/shaman
	pickable_species = list(SPECIES_UNATHI)
	outfit = /datum/outfit/ashwalker/shaman //might be OP, but the flavour is there
	description = "Вы — шаман племени пеплоходцев. Ваше племя поклоняется некрополю. Обеспечьте выживание и лечение подконтрольных вам пеплоходцев. Проводите обряды, направленные на исцеление тела и души, обеспечивайте охотников пропитанием."
	assignedrole = "Ash Walker Shaman"
	eggtype = "шамана пеплоходцев"
	discount_skill_category = list(/datum/skill/combat, /datum/skill/medical)
	skills = alist(
		/datum/skill/service/botany = SKILL_LEVEL_PROFESSIONAL,
		/datum/skill/medical/heal = SKILL_LEVEL_BASIC,
		/datum/skill/medical/surgery = SKILL_LEVEL_BASIC,
		/datum/skill/general/cooking = SKILL_LEVEL_PROFESSIONAL,
		/datum/skill/general/mod_use = SKILL_LEVEL_NONE,
		/datum/skill/medical/chemistry = SKILL_LEVEL_NONE,
		/datum/skill/medical/genetic = SKILL_LEVEL_NONE,
		/datum/skill/medical/virusology = SKILL_LEVEL_NONE,
		/datum/skill/combat/fists = SKILL_LEVEL_ADVANCED,
		/datum/skill/combat/melee = SKILL_LEVEL_ADVANCED,
	)

/obj/effect/mob_spawn/human/ash_walker/shaman/get_ru_names()
	return alist(
		NOMINATIVE = "яйцо шамана пеплоходцев",
		GENITIVE = "яйца шамана пеплоходцев",
		DATIVE = "яйцу шамана пеплоходцев",
		ACCUSATIVE = "яйцо шамана пеплоходцев",
		INSTRUMENTAL = "яйцом шамана пеплоходцев",
		PREPOSITIONAL = "яйце шамана пеплоходцев",
	)

/obj/effect/mob_spawn/human/ash_walker/shaman/special(mob/living/carbon/human/new_spawn)
	new_spawn.set_species(/datum/species/unathi/ashwalker/shaman)
	ADD_TRAIT(new_spawn.mind, TRAIT_ASH_WALKER, UNIQUE_TRAIT_SOURCE(new_spawn.mind))
	new_spawn.faction += "ashwalker"
	new_spawn.s_tone = 0
	new_spawn.skin_colour = "#000000"
	new_spawn.gender = "male"
	new_spawn.regenerate_icons()
	new_spawn.remove_language(LANGUAGE_CLOWN, LANGUAGE_GUTTER, LANGUAGE_NEO_RUSSIAN, LANGUAGE_TRADER)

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
