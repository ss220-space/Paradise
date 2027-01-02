/obj/machinery/computer/aiupload/ninjadrain_act(obj/item/clothing/suit/space/space_ninja/ninja_suit, mob/living/carbon/human/ninja, obj/item/clothing/gloves/space_ninja/ninja_gloves)
	if(!ninja_suit || !ninja || !ninja_gloves || drain_act_protected)
		return INVALID_DRAIN
	if(machine_stat & NOPOWER)
		to_chat(usr, "The upload computer has no power!")
		return
	if(machine_stat & BROKEN)
		to_chat(usr, "The upload computer is broken!")
		return

	var/datum/mind/ninja_mind = ninja.mind
	if(!ninja_mind)
		return INVALID_DRAIN

	var/datum/objective/ai_corrupt/objective = locate() in ninja_mind.get_all_objectives()
	if(!objective)
		return INVALID_DRAIN
	if(objective.completed)
		to_chat(ninja, span_warning("Вы уже заразили их системы вирусом. Повторная установка ничего не даст!"))
		return INVALID_DRAIN
	if(!istype(get_area(src), /area/station/ai/upload/chamber))
		to_chat(usr, span_warning("Консоль в этой зоне не подключена к необходимому бэкдору. Вирус не возымеет эффекта!"))
		return INVALID_DRAIN

	. = DRAIN_RD_HACK_FAILED

	to_chat(ninja, span_notice("Заготовленный бэкдор обнаружен. Установка вируса..."))
	AI_notify_hack()
	if(do_after(ninja, 30 SECONDS, src))
		if(machine_stat & NOPOWER)
			to_chat(usr, "The upload computer has no power!")
			return
		if(machine_stat & BROKEN)
			to_chat(usr, "The upload computer is broken!")
			return
		for(var/mob/living/silicon/ai/currentAI as anything in GLOB.ai_list)
			if(currentAI.stat != DEAD && currentAI.nightvision != 0)
				currentAI.laws.clear_inherent_laws()
				SSticker?.score?.save_silicon_laws(currentAI, ninja, "AI upload hacked by ninja, all inherent laws were deleted", log_all_laws = TRUE)

		add_attack_logs(ninja, null, "hacked AI upload, causing Ion storms!", ATKLOG_FEW)
		new /datum/event/ion_typhoon(cause = ninja)
		new /datum/event/ion_typhoon(cause = ninja)
		new /datum/event/ion_typhoon(cause = ninja)

		to_chat(ninja, span_notice("Искусственный интеллект станции успешно взломан!"))
		objective.completed = TRUE
