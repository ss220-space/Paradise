/datum/job/ash_walker
	title = JOB_TITLE_ASH_WALKER
	flag = JOB_FLAG_ASH_WALKER
	department_flag = JOBCAT_KARMA
	department = STATION_DEPARTMENT_OTHER
	total_positions = -1
	spawn_positions = -1
	supervisors = "Некрополем"
	selection_color = "#9e6b3f"
	access = list()
	minimal_access = list()
	outfit = /datum/outfit/ashwalker
	announce_job = FALSE
	transfer_allowed = FALSE
	allow_bureaucratic_error = FALSE
	insurance_type = INSURANCE_TYPE_NONE
	landmark_spawn = FALSE
	allow_random_job = FALSE
	skill_levels = list(
		/datum/skill/general/mod_use = SKILL_LEVEL_NONE,
		/datum/skill/medical/chemistry = SKILL_LEVEL_NONE,
		/datum/skill/medical/genetic = SKILL_LEVEL_NONE,
		/datum/skill/medical/virusology = SKILL_LEVEL_NONE,
		/datum/skill/combat/fists = SKILL_LEVEL_ADVANCED,
		/datum/skill/combat/melee = SKILL_LEVEL_ADVANCED,
		/datum/skill/combat/bows = SKILL_LEVEL_BASIC,
	)
	discount_skill_category = list(/datum/skill/combat)
	var/ash_walker_species = /datum/species/unathi/ashwalker
	var/wants_shaman_egg = FALSE

/datum/job/ash_walker/New()
	. = ..()
	discount_skill_category = typecacheof(discount_skill_category)

/datum/job/ash_walker/equip(mob/living/carbon/human/H, visualsOnly = FALSE, announce = TRUE)
	if(!H)
		return 0
	H.set_species(ash_walker_species)
	return ..()

/datum/job/ash_walker/after_spawn(mob/living/carbon/human/spawned, client/player_client)
	. = ..()
	if(!spawned)
		return
	setup_ash_walker(spawned)
	var/turf/spawn_turf = spawned.mind?.reserved_ash_walker_turf
	if(spawned.mind)
		spawned.mind.reserved_ash_walker_turf = null
	if(!spawn_turf || !is_safe_ash_walker_spawn_turf(spawn_turf))
		spawn_turf = get_ash_walker_spawn_turf()
	if(!spawn_turf)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(fail_ash_walker_spawn), spawned), 0)
		return
	spawned.forceMove(spawn_turf)

/datum/job/ash_walker/proc/after_assign(mob/new_player/player)
	if(!player?.mind)
		return
	var/obj/effect/mob_spawn/human/ash_walker/egg = find_free_ash_walker_egg_of_type(wants_shaman_egg)
	if(!egg)
		return
	var/turf/egg_turf = get_turf(egg)
	if(egg_turf)
		player.mind.reserved_ash_walker_turf = egg_turf
	qdel(egg)

/datum/job/ash_walker/is_position_available()
	return count_free_ash_walker_eggs(wants_shaman_egg) > 0

/proc/fail_ash_walker_spawn(mob/living/carbon/human/spawned)
	if(QDELETED(spawned))
		return
	to_chat(spawned, span_warning("Не удалось найти безопасное место для появления пеплоходца. Вы отправлены в госты."))
	spawned.timeofdeath = world.time
	spawned.ghostize()
	QDEL_IN(spawned, 0)

/datum/job/ash_walker/check_custom_requirements(client/user_client)
	if(!user_client)
		return FALSE
	if(jobban_isbanned(user_client.mob, ROLE_GHOST))
		return FALSE
	if(SSticker.current_state == GAME_STATE_PREGAME)
		return ..()
	if(!count_free_ash_walker_eggs(wants_shaman_egg))
		return FALSE
	if(!get_ash_walker_spawn_turf())
		return FALSE
	return ..()

/datum/job/ash_walker/announce(mob/living/carbon/human/H)
	to_chat(H, custom_boxed_message("green_box", "Вы — пеплоходец, дикарь из племени коренных обитателей Лазиса. Защищайте гнездо, добывайте трупы для щупальца и не покидайте Лазис без разрешения администратора."))

/datum/job/ash_walker/shaman
	title = JOB_TITLE_ASH_WALKER_SHAMAN
	flag = JOB_FLAG_ASH_WALKER_SHAMAN
	outfit = /datum/outfit/ashwalker/shaman
	ash_walker_species = /datum/species/unathi/ashwalker/shaman
	wants_shaman_egg = TRUE
	discount_skill_category = list(/datum/skill/combat, /datum/skill/medical)

/datum/job/ash_walker/shaman/is_position_available()
	return !has_living_shaman() && ..()

/datum/job/ash_walker/shaman/check_custom_requirements(client/user_client)
	if(has_living_shaman())
		return FALSE
	return ..()

/datum/job/ash_walker/shaman/announce(mob/living/carbon/human/H)
	to_chat(H, custom_boxed_message("green_box", "Вы — шаман племени пеплоходцев. Обеспечьте выживание и лечение соплеменников, проводите обряды и защищайте гнездо вместе с охотниками."))

