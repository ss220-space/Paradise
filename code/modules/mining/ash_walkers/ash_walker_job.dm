/datum/job/ash_walker
	title = JOB_TITLE_ASH_WALKER
	flag = JOB_FLAG_ASH_WALKER
	department_flag = JOBCAT_KARMA
	department = STATION_DEPARTMENT_OTHER
	total_positions = 4
	spawn_positions = 4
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
	var/turf/spawn_turf = get_ash_walker_spawn_turf()
	if(spawn_turf)
		spawned.forceMove(spawn_turf)

/datum/job/ash_walker/announce(mob/living/carbon/human/H)
	to_chat(H, custom_boxed_message("green_box", "Вы — пеплоходец, дикарь из племени коренных обитателей Лазиса. Защищайте гнездо, добывайте трупы для щупальца и не покидайте Лазис без разрешения администратора."))

/datum/job/ash_walker/shaman
	title = JOB_TITLE_ASH_WALKER_SHAMAN
	flag = JOB_FLAG_ASH_WALKER_SHAMAN
	total_positions = 1
	spawn_positions = 1
	outfit = /datum/outfit/ashwalker/shaman
	ash_walker_species = /datum/species/unathi/ashwalker/shaman
	discount_skill_category = list(/datum/skill/combat, /datum/skill/medical)

/datum/job/ash_walker/shaman/announce(mob/living/carbon/human/H)
	to_chat(H, custom_boxed_message("green_box", "Вы — шаман племени пеплоходцев. Обеспечьте выживание и лечение соплеменников, проводите обряды и защищайте гнездо вместе с охотниками."))

