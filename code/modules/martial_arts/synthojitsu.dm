/datum/martial_art/synthojitsu
	name = "Synthojitsu"
	weight = 4
	change_musculs = FALSE
	has_explaination_verb = TRUE
	combos = list(/datum/martial_combo/synthojitsu/lock, /datum/martial_combo/synthojitsu/overload, /datum/martial_combo/synthojitsu/reanimate)

/datum/martial_art/synthojitsu/can_use(mob/living/carbon/human/H)
	if(!ismachineperson(H) || H.nutrition == 0)
		return FALSE
	return ..()

/datum/martial_art/synthojitsu/harm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	MARTIAL_ARTS_ACT_CHECK
	add_attack_logs(A, D, "Melee attacked with martial-art [src]", ATKLOG_ALL)
	A.do_attack_animation(D)
	D.apply_damage(5, BURN)
	objective_damage(A, D, 5, BURN)
	D.apply_damage(5, BRUTE)
	objective_damage(A, D, 5, BRUTE)
	A.adjust_nutrition(-10)
	playsound(get_turf(D), 'sound/weapons/cqchit1.ogg', 50, TRUE, -1)
	D.visible_message(
		span_danger("[A] electrocuted [D]!"), \
		span_userdanger("[A] elecrtrocuted you!")
	)
	add_attack_logs(A, D, "Melee attacked with martial-art [src]", ATKLOG_ALL)
	return TRUE

/datum/martial_art/synthojitsu/disarm_act(mob/living/carbon/human/A, mob/living/carbon/human/D)
	MARTIAL_ARTS_ACT_CHECK
	A.do_attack_animation(D)
	add_attack_logs(A, D, "Melee attacked with martial-art [src]", ATKLOG_ALL)
	D.apply_damage(30, STAMINA)
	A.adjust_nutrition(-10)
	playsound(get_turf(D), 'sound/weapons/contractorbatonhit.ogg', 50, TRUE, -1)
	D.visible_message(
		span_danger("[A] tapped [D]!"), \
		span_userdanger("[A] tapped you!")
	)
	return TRUE

/obj/item/ipc_combat_upgrade
	name = "IPC combat upgrade"
	desc = "Усовершенствованный носитель данных, совместимый с позитронными системами. Содержит алгоритмы ближнего боя и перезаписанные протоколы безопасности микробатареи."
	icon = 'icons/obj/ipc_upgrade.dmi'
	icon_state ="viable"
	var/is_used = FALSE

/// Returns the six default Russian case forms.
/obj/item/ipc_combat_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "боевое обновление КПБ",
		GENITIVE = "боевого обновления КПБ",
		DATIVE = "боевому обновлению КПБ",
		ACCUSATIVE = "боевое обновление КПБ",
		INSTRUMENTAL = "боевым обновлением КПБ",
		PREPOSITIONAL = "боевом обновлении КПБ",
	)

/obj/item/ipc_combat_upgrade/update_icon_state()
	icon_state = "[is_used ? "un" : ""]viable"

/obj/item/ipc_combat_upgrade/update_desc(updates = ALL)
	. = ..()
	if(!is_used)
		desc = initial(desc)
		return
	desc = "[initial(desc)] Носитель заблокирован."

/obj/item/ipc_combat_upgrade/attack_self(mob/user)
	if(!ismachineperson(user) || is_used)
		return
	to_chat(user, span_notice("Installation sequence initialized. It will take some time..."))
	if(do_after(user, 10 SECONDS, user))
		var/mob/living/carbon/human/H = user
		var/datum/martial_art/synthojitsu/F = new/datum/martial_art/synthojitsu(null)
		F.teach(H)
		H.apply_damage(50, BRAIN)
		H.Weaken(10 SECONDS)
		to_chat(H, span_boldannounceic("Melee algorithms installed. Safety disabled."))
		is_used = TRUE
		update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)

/datum/martial_art/synthojitsu/explaination_header(user)
	to_chat(user, "<b><i>You reapload some of the basics of synthojitsu.</i></b>")

/datum/martial_art/synthojitsu/explaination_footer(user)
	to_chat(user, "<b><i>In addition, your attacks will deal additional burn damage. Your disarm attempts will exhaust opponent. All attacks and combos will draw your internal battery.</i></b>")
