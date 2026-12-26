/datum/award/score/survival_series
	name = "Серия выживаний"
	desc = "Текущая серия смен подряд, которую пережил ваш персонаж."
	database_id = SURVIVAL_SERIES_SCORE
	category = ACHIEVEMENT_CATEGORY_SURVIVAL
	track_high_scores = FALSE

/// The record is saved as an absolute value instead of the increment used by other scores
/datum/award/score/survival_series/get_changed_rows(datum/achievement_data/holder)
	if(!database_id || !holder.owner_ckey || !name)
		return
	var/survival_series = holder.data[type]
	if(isnull(survival_series))
		return
	if(!isnull(holder.original_cached_data[type]) && survival_series == holder.original_cached_data[type])
		return
	return list(
		"ckey" = holder.owner_ckey,
		"achievement_key" = database_id,
		"value" = survival_series,
	)

/datum/award/achievement/survival
	category = ACHIEVEMENT_CATEGORY_SURVIVAL
	icon_state = "elephant"

/datum/award/achievement/survival/survivor
	name = "Выживший"
	desc = "Пять смен подряд вы вернулись на ЦК живым и выполнили цель смены."
	database_id = SURVIVAL_MEDAL_5

/datum/award/achievement/survival/tempered
	name = "Закалённый"
	desc = "Десять смен подряд вы вернулись на ЦК живым и выполнили цель смены."
	database_id = SURVIVAL_MEDAL_10

/datum/award/achievement/survival/indomitable
	name = "Несгибаемый"
	desc = "Двадцать пять смен подряд вы вернулись на ЦК живым и выполнили цель смены."
	database_id = SURVIVAL_MEDAL_25

/datum/award/achievement/survival/station_legend
	name = "Легенда станции"
	desc = "Пятьдесят смен подряд вы вернулись на ЦК живым и выполнили цель смены."
	database_id = SURVIVAL_MEDAL_50

/// Survival series value to the achievement awarded when the series reaches it
GLOBAL_LIST_INIT(survival_series_milestones, alist(
	5 = /datum/award/achievement/survival/survivor,
	10 = /datum/award/achievement/survival/tempered,
	25 = /datum/award/achievement/survival/indomitable,
	50 = /datum/award/achievement/survival/station_legend,
))
