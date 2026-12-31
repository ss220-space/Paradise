/**
 * Here lie mob spawns for thunderdome which define what items will your brawler have.
 */
/obj/effect/mob_spawn/human/thunderdome
	roundstart = FALSE
	death = FALSE
	allow_tts_pick = FALSE
	banType = ROLE_THUNDERDOME
	skills_ref_job = JOB_TITLE_OFFICER
	use_antag_skills = TRUE
	var/datum/mini_game/thunderdome_battle/thunderdome

/obj/effect/mob_spawn/human/thunderdome/Destroy()
	thunderdome?.fighters -= src
	thunderdome = null
	return ..()

/obj/effect/mob_spawn/human/thunderdome/attack_ghost(mob/dead/observer/user)
	if(SSticker.current_state != GAME_STATE_PLAYING || !loc || !ghost_usable)
		return
	if(jobban_isbanned(user, banType))
		to_chat(user, span_warning("You are jobanned!"), confidential = TRUE)
		return
	if(CONFIG_GET(flag/use_exp_restrictions) && min_hours)
		if(user.client.get_exp_type_num(exp_type) < min_hours * 60 && !check_rights(R_ADMIN|R_MOD, FALSE, usr))
			to_chat(user, span_warning("У вас недостаточно часов для игры на этой роли. Требуется набрать [min_hours] час[DECL_0_A_OV(min_hours)] типа [exp_type] для доступа к ней."), confidential = FALSE)
			return
	var/mob_use_prefs = FALSE
	var/_mob_species = FALSE
	var/_mob_gender = FALSE
	var/_mob_name = FALSE
	if(!loc || !uses || QDELETED(src) || QDELETED(user))
		to_chat(user, span_warning("The [name] is no longer usable!"), confidential = FALSE)
		return
	if(id_job == null)
		add_game_logs("[user.ckey] became [mob_name]", user)
	else
		add_game_logs("[user.ckey] became [mob_name]. Job: [id_job]", user)
	create(plr = user, prefs = mob_use_prefs, _mob_name = _mob_name, _mob_gender = _mob_gender, _mob_species = _mob_species)

/obj/effect/mob_spawn/human/thunderdome/create(mob/dead/observer/plr, flavour, name, prefs, _mob_name, _mob_gender, _mob_species)
	var/death_time_before = plr.persistent_client.time_of_death
	var/datum/mini_game/thunderdome_battle/battle = thunderdome
	var/mob/living/created = ..()
	if(!created || !battle)
		return
	battle.fighters += created
	created.ignore_slowdown(THUNDERDOME_TRAIT)
	created.AddComponent(/datum/component/thunderdome_death_signaler, battle)
	created.AddComponent(/datum/component/death_timer_reset, death_time_before)

/obj/effect/mob_spawn/human/thunderdome/cqc
	name = "CQC Thunderdome Brawler"
	mob_name = "Fighter"
	icon = 'icons/mob/thunderdome_previews.dmi'
	icon_state = "thunderman_preview_CqC"
	flavour_text = "Станьте лучшим бойцом арены среди любителей ближнего боя!"
	outfit = /datum/outfit/thunderdome/cqc

/obj/effect/mob_spawn/human/thunderdome/ranged
	name = "Ranged Thunderdome Brawler"
	mob_name = "Ranger"
	icon = 'icons/mob/thunderdome_previews.dmi'
	icon_state = "thunderman_preview_Ranged"
	flavour_text = "Станьте лучшим бойцом арены среди любителей дальнего боя!"
	outfit = /datum/outfit/thunderdome/ranged

/obj/effect/mob_spawn/human/thunderdome/mixed
	name = "Mixed Thunderdome Brawler"
	mob_name = "Gladiator"
	icon = 'icons/mob/thunderdome_previews.dmi'
	icon_state = "thunderman_preview_Mixed"
	flavour_text = "Станьте лучшим бойцом арены среди любителей любого боя!"
	outfit = /datum/outfit/thunderdome/mixed
