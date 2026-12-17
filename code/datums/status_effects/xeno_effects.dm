/datum/movespeed_modifier/alien_off_resin
	variable = TRUE
	multiplicative_slowdown = 1.55

/datum/movespeed_modifier/alien_weeds_slow
	multiplicative_slowdown = 1.55

/datum/movespeed_modifier/xeno_fruit_speed
	multiplicative_slowdown = -2.30

/datum/movespeed_modifier/xeno_pheromone_frenzy
	multiplicative_slowdown = -2.10

/datum/status_effect/xeno_off_resin
	id = "xeno_off_resin"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = -1
	alert_type = /atom/movable/screen/alert/status_effect/xeno_off_resin

/atom/movable/screen/alert/status_effect/xeno_off_resin
	name = "Истощение"
	desc = "Нахождение вне смолы замедляет нас."
	icon = 'icons/mob/actions/actions.dmi'
	icon_state = "agility_off"

/mob/living/proc/handle_alien_weeds_slowdown()
	if(stat == DEAD || isalien(src) || istype(src, /mob/living/simple_animal/hostile/facehugger))
		if(has_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow))
			remove_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow)
		return
	if(is_on_alien_weeds())
		if(!has_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow))
			add_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow)
	else if(has_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow))
		remove_movespeed_modifier(/datum/movespeed_modifier/alien_weeds_slow)

/datum/status_effect/xeno_fruit_heal
	id = "xeno_fruit_heal"
	duration = 8 SECONDS
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/xeno_fruit_heal

/datum/status_effect/xeno_fruit_heal/tick(seconds_between_ticks)
	if(!owner || owner.stat == DEAD)
		return
	var/heal_left = 10
	var/brute_loss = owner.getBruteLoss()
	if(brute_loss > 0)
		var/heal_brute = min(brute_loss, heal_left)
		owner.adjustBruteLoss(-heal_brute, updating_health = FALSE)
		heal_left -= heal_brute
	if(heal_left > 0)
		var/burn_loss = owner.getFireLoss()
		if(burn_loss > 0)
			owner.adjustFireLoss(-min(burn_loss, heal_left), updating_health = FALSE)
	owner.updatehealth()

/atom/movable/screen/alert/status_effect/xeno_fruit_heal
	name = "Плод лечения"
	desc = "Скорость регенерации здоровья увеличена."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_greater"

/datum/status_effect/xeno_fruit_plasma
	id = "xeno_fruit_plasma"
	duration = 10 SECONDS
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/xeno_fruit_plasma

/datum/status_effect/xeno_fruit_plasma/tick(seconds_between_ticks)
	if(!owner || owner.stat == DEAD)
		return
	if(istype(owner, /mob/living/carbon))
		var/mob/living/carbon/carbon_owner = owner
		carbon_owner.adjust_alien_plasma(20)

/atom/movable/screen/alert/status_effect/xeno_fruit_plasma
	name = "Плод плазмы"
	desc = "Скорость регенерации плазмы увеличена."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_plasma"

/datum/status_effect/xeno_fruit_protection
	id = "xeno_fruit_protection"
	duration = 10 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/xeno_fruit_protection

/atom/movable/screen/alert/status_effect/xeno_fruit_protection
	name = "Плод защиты"
	desc = "Мы получаем меньше повреждений."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_unstable"

/datum/status_effect/xeno_fruit_speed
	id = "xeno_fruit_speed"
	duration = 15 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/xeno_fruit_speed

/datum/status_effect/xeno_fruit_speed/on_apply()
	. = ..()
	if(istype(owner, /mob/living))
		owner.add_movespeed_modifier(/datum/movespeed_modifier/xeno_fruit_speed)

/datum/status_effect/xeno_fruit_speed/on_remove()
	if(istype(owner, /mob/living))
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/xeno_fruit_speed)
	return ..()

/atom/movable/screen/alert/status_effect/xeno_fruit_speed
	name = "Плод скорости"
	desc = "Скорость передвижениия увеличена."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_speed"

/datum/status_effect/xeno_pheromone
	duration = 5 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/xeno_pheromone/recovery
	id = "xeno_pheromone_recovery"
	alert_type = /atom/movable/screen/alert/status_effect/xeno_pheromone_recovery

/atom/movable/screen/alert/status_effect/xeno_pheromone_recovery
	name = "Феромоны восстановления"
	desc = "Феромоны королевы ускоряют наше лечение и восстановление плазмы."
	icon = 'icons/mob/xeno/radial_xenos.dmi'
	icon_state = "phero_recov"

/datum/status_effect/xeno_pheromone/warding
	id = "xeno_pheromone_warding"
	alert_type = /atom/movable/screen/alert/status_effect/xeno_pheromone_warding

/atom/movable/screen/alert/status_effect/xeno_pheromone_warding
	name = "Феромоны защиты"
	desc = "Феромоны королевы снижают получаемый нами урон."
	icon = 'icons/mob/xeno/radial_xenos.dmi'
	icon_state = "phero_warding"

/datum/status_effect/xeno_pheromone/frenzy
	id = "xeno_pheromone_frenzy"
	alert_type = /atom/movable/screen/alert/status_effect/xeno_pheromone_frenzy

/datum/status_effect/xeno_pheromone/frenzy/on_apply()
	. = ..()
	if(istype(owner, /mob/living))
		owner.add_movespeed_modifier(/datum/movespeed_modifier/xeno_pheromone_frenzy)

/datum/status_effect/xeno_pheromone/frenzy/on_remove()
	if(istype(owner, /mob/living))
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/xeno_pheromone_frenzy)
	return ..()

/atom/movable/screen/alert/status_effect/xeno_pheromone_frenzy
	name = "Феромоны безумия"
	desc = "Феромоны королевы ускоряют нас."
	icon = 'icons/mob/xeno/radial_xenos.dmi'
	icon_state = "phero_frenzy"
