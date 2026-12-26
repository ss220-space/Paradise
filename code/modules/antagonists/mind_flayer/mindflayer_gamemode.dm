/datum/game_mode/proc/auto_declare_completion_mindflayer()
	if(!length(mindflayers))
		return

	var/list/text = list(span_bold(span_fontsize2("Пожирателями разума были:")))
	for(var/datum/mind/mindflayer in mindflayers)
		var/traitorwin = TRUE
		text += printplayer(mindflayer) + "<br>"

		var/list/all_objectives = mindflayer.get_all_objectives()

		if(length(all_objectives))
			var/count = 1
			for(var/datum/objective/objective in all_objectives)
				if(objective.check_completion())
					text += "<br><b>Цель #[count]</b>: [objective.explanation_text] <font color='green'><b>Выполнена!</b></font>"
					if(istype(objective, /datum/objective/steal))
						var/datum/objective/steal/steal_objective = objective
						SSblackbox.record_feedback("nested tally", "mindflayer_steal_objective", 1, list("Steal [steal_objective.steal_target]", "SUCCESS"))
					else
						SSblackbox.record_feedback("nested tally", "mindflayer_objective", 1, list("[objective.type]", "SUCCESS"))
				else
					text += "<br><b>Цель #[count]</b>: [objective.explanation_text] <font color='red'>Провалена.</font>"
					if(istype(objective, /datum/objective/steal))
						var/datum/objective/steal/steal_objective = objective
						SSblackbox.record_feedback("nested tally", "mindflayer_steal_objective", 1, list("Steal [steal_objective.steal_target]", "FAIL"))
					else
						SSblackbox.record_feedback("nested tally", "mindflayer_objective", 1, list("[objective.type]", "FAIL"))
					traitorwin = FALSE
				count++

		if(traitorwin)
			SSblackbox.record_feedback("tally", "mindflayer_success", 1, "SUCCESS")
		else
			SSblackbox.record_feedback("tally", "mindflayer_success", 1, "FAIL")

	return text.Join("")
