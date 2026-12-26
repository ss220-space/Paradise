/// Someone in the hot and humid air of a sauna stove. It relaxes them at first and harms them if they stay too long.
/datum/status_effect/sauna
	id = "sauna"
	processing_speed = STATUS_EFFECT_NORMAL_PROCESS
	alert_type = /atom/movable/screen/alert/status_effect/sauna
	/// Seconds spent in the sauna times its strain, less those worked off outside
	var/heat_time = 0
	/// world.time up to which `heat_time` is counted, inside or outside
	var/counted_until = 0
	/// world.time at which a stove last reached the owner
	var/last_stay = 0
	/// Burn damage that was too small to deal so far
	var/burn_rest = 0
	/// How far the owner has been told about the harm, one of the times in the sauna
	var/told_time = 0

/atom/movable/screen/alert/status_effect/sauna
	name = "Баня"
	desc = "Вам жарко, вы потеете и расслабляетесь. Не засиживайтесь: через несколько минут станет плохо."
	icon_state = "hotspring_regen"

/datum/status_effect/sauna/on_apply()
	counted_until = world.time
	last_stay = world.time
	to_chat(owner, span_notice("Вас окутывает горячий влажный воздух. Вы потеете и расслабляетесь."))
	return TRUE

/datum/status_effect/sauna/get_examine_text()
	if(world.time - last_stay > SAUNA_LEAVE_TIME)
		return null
	return span_notice("Обильно поте[PLUR_ET_YUT(owner)].")

/// A stove says that the owner is in its sauna, with air of this `strain`. Counts the time since the last one said so, so several stoves don't add up.
/datum/status_effect/sauna/proc/stay(strain)
	last_stay = world.time
	var/seconds = (world.time - counted_until) / (1 SECONDS)
	if(seconds <= 0)
		return
	counted_until = world.time
	if(strain >= SAUNA_MILD_STRAIN)
		heat_time += seconds * strain
	else if(heat_time <= SAUNA_MILD_TIME)
		heat_time = min(heat_time + seconds * strain, SAUNA_MILD_TIME)
	else
		cool_down(seconds, SAUNA_MILD_TIME)
		if(heat_time >= SAUNA_WARNING_TIME)
			return
	affect(seconds, strain)

/datum/status_effect/sauna/tick(seconds_between_ticks)
	if(world.time - last_stay <= SAUNA_LEAVE_TIME)
		return
	cool_down((world.time - counted_until) / (1 SECONDS), 0)
	counted_until = world.time
	if(heat_time <= 0)
		to_chat(owner, span_notice("Вы остыли после бани."))
		qdel(src)

/// Runs the time in the sauna back by `seconds` out of its heat, down to `least`
/datum/status_effect/sauna/proc/cool_down(seconds, least)
	heat_time = max(heat_time - SAUNA_RECOVERY_RATE * seconds, least)
	// What got undone is told again when it comes back, but the warning only to someone who is well rested.
	told_time = heat_time <= SAUNA_MILD_TIME ? 0 : min(told_time, max(heat_time, SAUNA_WARNING_TIME))

/// What the last `seconds` in a sauna of this `strain` do to the owner
/datum/status_effect/sauna/proc/affect(seconds, strain)
	if(passed(SAUNA_WARNING_TIME))
		to_chat(owner, span_boldwarning("Вам становится слишком жарко. Пора выходить, иначе будет плохо!"))
	if(heat_time < SAUNA_TIRING_TIME)
		owner.adjustStaminaLoss(-SAUNA_RELAXING_RATE * seconds)
		if(heat_time < SAUNA_WARNING_TIME && prob(3))
			to_chat(owner, span_notice(pick("Пот катится с вас градом.", "Мышцы приятно расслабляются.", "Жар пробирает до костей.")))
		return

	if(passed(SAUNA_TIRING_TIME))
		to_chat(owner, span_warning("От жары кружится голова, силы уходят."))
	owner.Dizzy(10 SECONDS)
	var/stamina_loss = owner.getStaminaLoss()
	if(stamina_loss <= SAUNA_TIRING_LIMIT)
		owner.setStaminaLoss(min(stamina_loss + SAUNA_TIRING_RATE * seconds, SAUNA_TIRING_LIMIT))
	if(heat_time < SAUNA_BURNING_TIME)
		return

	if(passed(SAUNA_BURNING_TIME))
		to_chat(owner, span_userdanger("Горячий пар обжигает вас! Выходите!"))
	// Health changes in steps of DAMAGE_PRECISION, the rest waits for the next pass.
	burn_rest += SAUNA_BURN_RATE * seconds * strain
	var/burn = round(burn_rest, DAMAGE_PRECISION)
	burn_rest -= burn
	owner.apply_damage(burn, BURN, spread_damage = TRUE)
	if(heat_time < SAUNA_FAINTING_TIME)
		return

	if(passed(SAUNA_FAINTING_TIME))
		owner.visible_message(
			span_warning("[DECLENT_RU_CAP(owner, NOMINATIVE)] пада[PLUR_ET_YUT(owner)] в обморок от жары!"),
			span_userdanger("Вы теряете сознание от жары..."),
		)
	owner.Sleeping(10 SECONDS)

/// Whether the owner has just been in the sauna for `time` seconds, once each time they get there
/datum/status_effect/sauna/proc/passed(time)
	if(heat_time < time || told_time >= time)
		return FALSE
	told_time = time
	return TRUE
