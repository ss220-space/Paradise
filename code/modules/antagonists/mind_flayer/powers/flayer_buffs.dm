// Quick Reboot - heal yourself.
/datum/action/cooldown/spell/flayer/rejuv
	name = "Быстрая перезагрузка"
	desc = "Исцелите себя и снимите все оглушающие эффекты."
	power_type = FLAYER_INNATE_POWER
	button_icon_state = "quick_reboot"
	upgrade_info = "Увеличьте объём исцеления."
	max_level = 4
	cooldown_time = 20 SECONDS
	stat_allowed = UNCONSCIOUS
	base_cost = 50
	current_cost = 50
	static_upgrade_increase = 25
	var/extra_healing = 0

/datum/action/cooldown/spell/flayer/rejuv/cast(atom/cast_on)
	var/mob/living/user = cast_on
	if(!user || !istype(user, /mob/living))
		return FALSE
	to_chat(user, span_notice("Мы начинаем быстро исцеляться."))
	user.apply_status_effect(STATUS_EFFECT_FLAYER_REJUV, extra_healing)

/datum/action/cooldown/spell/flayer/rejuv/on_apply()
	switch(level)
		if(FLAYER_POWER_LEVEL_TWO)
			extra_healing = 3
		if(FLAYER_POWER_LEVEL_THREE)
			extra_healing = 7
		if(FLAYER_POWER_LEVEL_FOUR)
			extra_healing = 12

// Quick silver
/datum/action/cooldown/spell/flayer/quicksilver_form
	name = "Форма ртути"
	desc = "Позволяет нам преобразовывать нашу физическую форму, позволяя нам проходить сквозь стекло и нетвердые объекты."
	button_icon_state = "blink"
	power_type = FLAYER_PURCHASABLE_POWER
	cooldown_time = 40 SECONDS
	category = FLAYER_CATEGORY_DESTROYER
	stage = 2
	base_cost = 100
	max_level = 3
	upgrade_info = "После первого улучшения мы также отражаем выпущенные в нас снаряды. После второго улучшения продолжительность эффекта удваивается."
	/// Do we get bullet reflection
	var/should_get_reflection = FALSE
	/// Extra duration we gain from upgrading
	var/extra_duration = 0 // Base duration is 10 seconds

/datum/action/cooldown/spell/flayer/quicksilver_form/cast(list/targets, mob/living/user)
	user.apply_status_effect(STATUS_EFFECT_QUICKSILVER_FORM, extra_duration, should_get_reflection)

/datum/action/cooldown/spell/flayer/quicksilver_form/on_apply()
	switch(level)
		if(FLAYER_POWER_LEVEL_TWO)
			should_get_reflection = TRUE
		if(FLAYER_POWER_LEVEL_THREE)
			extra_duration += 10 SECONDS

// Overclock
/// A toggle ability that makes you speedy and attack faster while heating up, level one cast is guaranteed to hurt a bit.
// /datum/spell/flayer/self/overclock
// 	name = "Overclock"
// 	desc = "Allows us to move and attack faster, at the cost of putting extra strain on our motors and heating us up a dangerous amount."
// 	power_type = FLAYER_PURCHASABLE_POWER
// 	base_cooldown = 15 SECONDS
// 	category = FLAYER_CATEGORY_DESTROYER
// 	action_icon_state = "strained_muscles"
// 	stage = 3
// 	max_level = 3
// 	base_cost = 125
// 	upgrade_info = "Upgrading this improves our heat sinks, making us heat up slower."
// 	var/heat_per_tick = 22

// /datum/spell/flayer/self/overclock/cast(list/targets, mob/living/user)
// 	if(user.has_status_effect(STATUS_EFFECT_OVERCLOCK))
// 		user.remove_status_effect(STATUS_EFFECT_OVERCLOCK)
// 		return
// 	user.apply_status_effect(STATUS_EFFECT_OVERCLOCK, heat_per_tick)

// /datum/spell/flayer/self/overclock/on_apply()
// 	..()
// 	heat_per_tick -= 5
