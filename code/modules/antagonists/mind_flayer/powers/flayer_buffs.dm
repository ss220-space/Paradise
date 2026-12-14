// Quick Reboot - heal yourself.
/datum/action/cooldown/spell/flayer/rejuv
	name = "Быстрая перезагрузка"
	desc = "Исцелите себя и снимите все оглушающие эффекты."
	upgrade_info = "Увеличьте объём и длительность исцеления."
	power_type = FLAYER_INNATE_POWER
	checks_nullification = FALSE
	button_icon_state = "quick_reboot"
	spell_max_level = 4
	cooldown_time = 20 SECONDS
	stat_allowed = UNCONSCIOUS
	base_cost = 50
	current_cost = 50
	static_upgrade_increase = 25
	var/extra_healing = 0
	var/heal_duration = 0

/datum/action/cooldown/spell/flayer/rejuv/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	to_chat(owner, span_notice("Мы начинаем быстро исцеляться."))
	user.apply_status_effect(STATUS_EFFECT_FLAYER_REJUV, heal_duration, extra_healing)

/datum/action/cooldown/spell/flayer/rejuv/level_spell(bypass_cap = FALSE)
	if(!..(bypass_cap))
		return FALSE
	cooldown_time = max(cooldown_time - 3 SECONDS, 5 SECONDS)
	return TRUE

/datum/action/cooldown/spell/flayer/rejuv/on_apply()
	..()
	switch(spell_level)
		if(FLAYER_POWER_LEVEL_TWO)
			extra_healing = 3
			heal_duration = 2 SECONDS
		if(FLAYER_POWER_LEVEL_THREE)
			extra_healing = 7
			heal_duration = 4 SECONDS
		if(FLAYER_POWER_LEVEL_FOUR)
			extra_healing = 12
			heal_duration = 6 SECONDS

// Quick silver
/datum/action/cooldown/spell/flayer/quicksilver_form
	name = "Форма ртути"
	desc = "Позволяет нам преобразовывать нашу физическую форму, позволяя нам проходить сквозь стекло и нетвердые объекты. Мы не сможем атаковать и взаимодействовать с предметами в этой форме."
	upgrade_info = "После первого улучшения мы также отражаем выпущенные в нас снаряды. После второго улучшения продолжительность эффекта удваивается."
	button_icon_state = "blink"
	power_type = FLAYER_PURCHASABLE_POWER
	cooldown_time = 40 SECONDS
	category = FLAYER_CATEGORY_DESTROYER
	stage = 2
	base_cost = 100
	spell_max_level = 3
	/// Do we get bullet reflection
	var/should_get_reflection = FALSE
	/// Extra duration we gain from upgrading
	var/extra_duration = 0 // Base duration is 10 seconds

/datum/action/cooldown/spell/flayer/quicksilver_form/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	user.apply_status_effect(STATUS_EFFECT_QUICKSILVER_FORM, extra_duration, should_get_reflection)

/datum/action/cooldown/spell/flayer/quicksilver_form/on_apply()
	..()
	switch(spell_level)
		if(FLAYER_POWER_LEVEL_TWO)
			should_get_reflection = TRUE
		if(FLAYER_POWER_LEVEL_THREE)
			extra_duration += 10 SECONDS

// Overclock
/datum/action/cooldown/spell/flayer/overclock
	name = "Разгон"
	desc = "Позволяет нам двигаться и атаковать быстрее, за счет дополнительной нагрузки на наши двигатели и опасного перегрева."
	upgrade_info = "После улучшения наши радиаторы нагреваются медленнее."
	power_type = FLAYER_PURCHASABLE_POWER
	cooldown_time = 15 SECONDS
	category = FLAYER_CATEGORY_DESTROYER
	button_icon_state = "strained_muscles"
	stage = 3
	spell_max_level = 3
	base_cost = 125
	var/heat_per_tick = 22

/datum/action/cooldown/spell/flayer/overclock/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	if(user.has_status_effect(STATUS_EFFECT_OVERCLOCK))
		user.remove_status_effect(STATUS_EFFECT_OVERCLOCK)
		return
	user.apply_status_effect(STATUS_EFFECT_OVERCLOCK, heat_per_tick)

/datum/action/cooldown/spell/flayer/overclock/on_apply()
	..()
	heat_per_tick -= 5

// Terminator
/datum/action/cooldown/spell/flayer/terminator_form
	name = "Форма T.E.R.M.I.N.A.T.O.R."
	desc = "На короткое время мы становимся неуязвимыми к смерти. Однако это нас не исцелит, и мы умрем по истечении срока действия, если будем сильно повреждены. Использование \"Быстрой перезагрузки\" в этой форме будет восстанавливать много выносливости."
	upgrade_info = "Снижение времеми перезарядки на 1 минуту."
	power_type = FLAYER_PURCHASABLE_POWER
	cooldown_time = 5 MINUTES
	category = FLAYER_CATEGORY_DESTROYER
	stage = FLAYER_CAPSTONE_STAGE
	button_icon_state = "mutate"
	base_cost = 200
	static_upgrade_increase = 50
	spell_max_level = 3

/datum/action/cooldown/spell/flayer/terminator_form/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	user.apply_status_effect(STATUS_EFFECT_TERMINATOR_FORM)

/datum/action/cooldown/spell/flayer/terminator_form/on_apply()
	..()
	cooldown_time = max(cooldown_time - 1 MINUTES, 2 MINUTES)
