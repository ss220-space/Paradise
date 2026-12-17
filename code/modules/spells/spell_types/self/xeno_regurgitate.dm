/datum/action/cooldown/spell/regurgitate
	name = "Изрыгнуть"
	desc = "Вываливает содержимое вашего желудка на землю."
	button_icon_state = "alien_barf"
	background_icon_state = "bg_alien"
	spell_requirements = NONE
	check_flags = AB_CHECK_CONSCIOUS
	cooldown_time = 5 SECONDS

/datum/action/cooldown/spell/regurgitate/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src)
	return handler

/datum/action/cooldown/spell/regurgitate/cast(atom/cast_on)
	. = ..()
	if(!istype(cast_on, /mob/living/carbon/alien/humanoid))
		return
	var/mob/living/carbon/alien/humanoid/xeno = cast_on
	var/regurgitated = FALSE
	if(length(xeno.stomach_contents))
		for(var/mob/mob in xeno.stomach_contents.Copy())
			if(QDELETED(mob))
				continue
			mob.forceMove(xeno.loc)
			LAZYREMOVE(xeno.stomach_contents, mob)
			regurgitated = TRUE
	if(regurgitated)
		xeno.visible_message(span_alertalien("<b>[DECLENT_RU_CAP(xeno, NOMINATIVE)] изрыга[PLUR_ET_UT(xeno)] содержимое своего желудка!</b>"))
	else
		xeno.visible_message(span_alertalien("<b>[DECLENT_RU_CAP(xeno, NOMINATIVE)] содрога[PLUR_ET_UT(xeno)]ся в рвотных позывах!</b>"))

