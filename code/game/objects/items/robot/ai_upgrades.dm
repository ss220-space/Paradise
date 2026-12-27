///AI Upgrades

//Malf Picker
/obj/item/malf_upgrade
	name = "combat software upgrade"
	gender = MALE
	desc = "Строго запрещённое и крайне опасное программное обеспечение для ИИ, предоставляющее дополнительные возможности, в том числе взлом ЛКП."
	icon = 'icons/obj/module.dmi'
	icon_state = "datadisk3"

/// Returns the six default Russian case forms.
/obj/item/malf_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "модуль боевого ПО",
		GENITIVE = "модуля боевого ПО",
		DATIVE = "модулю боевого ПО",
		ACCUSATIVE = "модуль боевого ПО",
		INSTRUMENTAL = "модулем боевого ПО",
		PREPOSITIONAL = "модуле боевого ПО",
	)

/obj/item/malf_upgrade/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	var/mob/living/silicon/ai/ai_target = target

	if(!istype(ai_target))
		return

	if(ai_target.malf_picker)
		ai_target.malf_picker.processing_time += 50
		to_chat(ai_target, span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся установить уже имеющееся у вас боевое ПО. Вместо этого вы получаете 50 очков для покупки модулей сбоя."))
	else
		to_chat(ai_target, span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] устанавлива[PLUR_ET_YUT(user)] вам боевое ПО!"))
		ai_target.add_malf_picker()
	to_chat(user, span_notice("Вы обновляете ПО [ai_target.declent_ru(GENITIVE)]. Модуль при этом расходуется."))
	qdel(src)

//Lipreading
/obj/item/surveillance_upgrade
	name = "surveillance software upgrade"
	gender = MALE
	desc = "Пакет программ, позволяющий ИИ \"слышать\" через камеры, читая по губам."
	icon = 'icons/obj/module.dmi'
	icon_state = "datadisk3"

/// Returns the six default Russian case forms.
/obj/item/surveillance_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "модуль ПО наблюдения",
		GENITIVE = "модуля ПО наблюдения",
		DATIVE = "модулю ПО наблюдения",
		ACCUSATIVE = "модуль ПО наблюдения",
		INSTRUMENTAL = "модулем ПО наблюдения",
		PREPOSITIONAL = "модуле ПО наблюдения",
	)

/obj/item/surveillance_upgrade/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	var/mob/living/silicon/ai/ai_target = target

	if(!istype(ai_target))
		return

	if(ai_target.eyeobj)
		ai_target.eyeobj.relay_speech = 1
		to_chat(ai_target, span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] устанавлива[PLUR_ET_YUT(user)] вам ПО наблюдения!"))
		to_chat(ai_target, "Благодаря скрытым микрофонам и программе чтения по губам вы можете подслушивать разговоры через камеры.")
	to_chat(user, span_notice("Вы обновляете ПО [ai_target.declent_ru(GENITIVE)]. Модуль при этом расходуется."))
	qdel(src)
