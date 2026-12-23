/mob/living/carbon/alien/humanoid/drone
	name = "alien drone"
	desc = "Строитель очень больших ульев."
	maxHealth = 220
	health = 220
	icon = 'icons/mob/xeno/drone.dmi'
	icon_state = "drone"
	caste_icon_prefix = "drone"
	footstep_type = FOOTSTEP_MOB_ALIEN_MEDIUM
	time_to_open_doors = 0.2 SECONDS
	ventcrawler_trait = null
	can_evolve = TRUE
	role_text = "Вы — Дрон. Ваша основная задача — помощь Королеве в обустройстве гнезда. Если в улье её всё ещё нет, вам необходимо как можно быстрее в неё эволюционировать."
	var/sterile = FALSE
	base_pixel_x = -16
	pixel_x = -16

/mob/living/carbon/alien/humanoid/drone/get_ru_names()
	return alist(
		NOMINATIVE = "ксеноморф-дрон",
		GENITIVE = "ксеноморфа-дрона",
		DATIVE = "ксеноморфу-дрону",
		ACCUSATIVE = "ксеноморфа-дрона",
		INSTRUMENTAL = "ксеноморфом-дроном",
		PREPOSITIONAL = "ксеноморфе-дроне",
	)

/mob/living/carbon/alien/humanoid/drone/Initialize(mapload)
	. = ..()
	if(name == "alien drone")
		name = "alien drone ([rand(1, 1000)])"
	real_name = name

	if(!sterile && can_evolve)
		AddSpell(new /datum/action/cooldown/spell/evolve/drone)

/mob/living/carbon/alien/humanoid/drone/get_caste_organs()
	. = ..()
	. += list(
		/obj/item/organ/internal/xenos/plasmavessel/drone,
		/obj/item/organ/internal/xenos/resinspinner,
	)

/mob/living/carbon/alien/humanoid/drone/no_queen
	sterile = TRUE

/mob/living/carbon/alien/humanoid/drone/resin_drone
	name = "alien resin drone"
	maxHealth = 180
	health = 180
	icon_state = "resin_drone"
	caste_icon_prefix = "resin_drone"
	caste_movement_delay = 0.8
	ventcrawler_trait = null
	can_evolve = FALSE
	role_text = "Вы — смоляной дрон. Вы можете строить смоляные стены, которые прочнее обычных. Вы больше не можете эволюционировать в Королеву."
	/// Maximum number of growing resin fruits this drone can have at once.
	var/max_fruits = 6
	/// List of resin fruits currently growing under this drone's care.
	var/list/current_fruits = list()
	/// Action that opens the resin fruit planting menu.
	var/datum/action/innate/alien/plant_resin_fruit/plant_fruit_action

/mob/living/carbon/alien/humanoid/drone/resin_drone/Initialize(mapload)
	. = ..()
	if(name == "alien resin drone")
		name = "alien resin drone ([rand(1, 1000)])"
	real_name = name
	AddSpell(new /datum/action/cooldown/spell/aoe/resin_drone_healing)
	plant_fruit_action = new
	plant_fruit_action.Grant(src)

/mob/living/carbon/alien/humanoid/drone/resin_drone/Destroy()
	for(var/obj/structure/alien/fruit/fruit in current_fruits)
		if(!QDELETED(fruit))
			fruit.bound_xeno = null
	current_fruits.Cut()
	if(plant_fruit_action)
		plant_fruit_action.Remove(src)
		plant_fruit_action = null
	return ..()

/mob/living/carbon/alien/humanoid/drone/resin_drone/get_caste_organs()
	return list(
		/obj/item/organ/internal/brain/xeno,
		/obj/item/organ/internal/xenos/hivenode,
		/obj/item/organ/internal/ears,
		/obj/item/organ/internal/xenos/plasmavessel/drone/resin_drone,
		/obj/item/organ/internal/xenos/resinspinner,
	)
