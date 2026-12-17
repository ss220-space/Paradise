/mob/living/carbon/alien/humanoid/hunter
	name = "alien hunter"
	caste = "h"
	maxHealth = 280
	health = 280
	devour_time = 2 SECONDS
	icon = 'icons/mob/xeno/hunter.dmi'
	icon_state = "hunter"
	caste_icon_prefix = "hunter"
	caste_movement_delay = -0.8
	role_text = "Вы — Охотник. Ваша основная задача — добыча носителей для заражения их грудоломами."
	base_pixel_x = -8
	pixel_x = -8
	var/invisibility_active = FALSE
	var/invisibility_alpha = 20
	var/invisibility_plasma_cost = 5

/mob/living/carbon/alien/humanoid/hunter/get_ru_names()
	return alist(
		NOMINATIVE = "ксеноморф-охотник",
		GENITIVE = "ксеноморфа-охотника",
		DATIVE = "ксеноморфу-охотнику",
		ACCUSATIVE = "ксеноморфа-охотника",
		INSTRUMENTAL = "ксеноморфом-охотником",
		PREPOSITIONAL = "ксеноморфе-охотнике",
	)

/mob/living/carbon/alien/humanoid/hunter/Initialize(mapload)
	. = ..()

	if(name == "alien hunter")
		name = text("alien hunter ([rand(1, 1000)])")
	real_name = name

	AddSpell(new /datum/action/cooldown/spell/pointed/break_vent)

/mob/living/carbon/alien/humanoid/hunter/Destroy()
	deactivate_invisibility()
	return ..()

/mob/living/carbon/alien/humanoid/hunter/death(gibbed)
	deactivate_invisibility()
	return ..(gibbed)

/mob/living/carbon/alien/humanoid/hunter/toggle_move_intent(new_move_intent)
	. = ..()
	update_walk_invisibility()

/mob/living/carbon/alien/humanoid/hunter/Life(seconds, times_fired)
	. = ..()
	if(invisibility_active)
		adjust_alien_plasma(-invisibility_plasma_cost)

/mob/living/carbon/alien/humanoid/hunter/proc/update_walk_invisibility()
	if(stat != CONSCIOUS || resting || m_intent != MOVE_INTENT_WALK)
		deactivate_invisibility()
		return
	if(get_plasma() < invisibility_plasma_cost)
		deactivate_invisibility()
		return
	activate_invisibility()

/mob/living/carbon/alien/humanoid/hunter/proc/activate_invisibility()
	if(invisibility_active)
		return
	invisibility_active = TRUE
	alpha = invisibility_alpha

/mob/living/carbon/alien/humanoid/hunter/proc/deactivate_invisibility()
	if(!invisibility_active)
		return
	invisibility_active = FALSE
	alpha = initial(alpha)

/mob/living/carbon/alien/humanoid/hunter/get_caste_organs()
	. = ..()
	. += /obj/item/organ/internal/xenos/plasmavessel/hunter
