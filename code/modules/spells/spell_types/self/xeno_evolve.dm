/// Radial menu labels for drone evolution.
#define XENO_EVOLVE_DRONE_CHOICE_QUEEN "Королева"
#define XENO_EVOLVE_DRONE_CHOICE_RESIN_DRONE "Смоляной дрон"
/// Radial menu labels for larva evolution.
#define XENO_EVOLVE_LARVA_CHOICE_HUNTER "Охотник"
#define XENO_EVOLVE_LARVA_CHOICE_SENTINEL "Страж"
#define XENO_EVOLVE_LARVA_CHOICE_DRONE "Дрон"

/datum/action/cooldown/spell/evolve
	name = "Эволюционировать"
	desc = "Эволюционируйте в следующую касту ксеноморфов."
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "alien_evolve"
	background_icon_state = "bg_alien"
	spell_requirements = NONE
	var/evolution_path = /mob/living/carbon/alien/larva

/datum/action/cooldown/spell/evolve/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src)
	return handler

/datum/action/cooldown/spell/evolve/larva
	desc = "Эволюционируйте во взрослого Ксеноморфа."

/datum/action/cooldown/spell/evolve/praetorian
	desc = "Станьте преторианцем — стражем Королевы."
	evolution_path = /mob/living/carbon/alien/humanoid/praetorian

/datum/action/cooldown/spell/evolve/resin_drone
	desc = "Станьте смоляным рабочим — улучшенной кастой рабочих, способной возводить толстые смоляные стены."
	evolution_path = /mob/living/carbon/alien/humanoid/drone/resin_drone

/datum/action/cooldown/spell/evolve/drone
	desc = "Эволюционируйте в касту рабочих или королеву."

/datum/action/cooldown/spell/evolve/drone/cast(atom/cast_on)
	if(!isalien(cast_on))
		return
	var/mob/living/carbon/alien/xeno = cast_on
	to_chat(xeno, span_boldnotice("Вы эволюционируете в продвинутую касту рабочих! Пришло время выбрать свой путь."))
	to_chat(xeno, span_notice("Есть два пути на выбор:"))
	to_chat(xeno, span_notice("<b>Королева</b> — матриарх улья, способная откладывать яйца и производить новых ксеносов."))
	to_chat(xeno, span_notice("<b>Смоляной дрон</b> — улучшенный строитель, способный возводить толстые смоляные стены."))
	var/static/list/to_evolve = list(XENO_EVOLVE_DRONE_CHOICE_QUEEN = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "queen"),
		XENO_EVOLVE_DRONE_CHOICE_RESIN_DRONE = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "drone"))
	var/choosen_type = show_radial_menu(cast_on, cast_on, to_evolve, src, radius = 40, custom_check = CALLBACK(src, PROC_REF(IsAvailable)))
	if(!choosen_type)
		reset_spell_cooldown()
		return
	if(!IsAvailable() || owner != cast_on)
		reset_spell_cooldown()
		return
	if(QDELETED(xeno) || xeno.stat != CONSCIOUS || !can_cast_spell(FALSE))
		reset_spell_cooldown()
		return
	var/datum/team/xenomorph/team = locate(/datum/team/xenomorph) in GLOB.antagonist_teams
	switch(choosen_type)
		if(XENO_EVOLVE_DRONE_CHOICE_QUEEN)
			if(xeno.queen_count >= xeno.queen_maximum)
				to_chat(cast_on, span_warning("У нас уже есть королева."))
				reset_spell_cooldown()
				return
			if(team?.current_queen?.current && team.current_queen.current.stat != DEAD)
				to_chat(cast_on, span_warning("Королева всё ещё жива."))
				reset_spell_cooldown()
				return
			evolution_path = /mob/living/carbon/alien/humanoid/queen
		if(XENO_EVOLVE_DRONE_CHOICE_RESIN_DRONE)
			if(!team?.current_queen?.current || team.current_queen.current.stat == DEAD)
				to_chat(cast_on, span_warning("Нет живой королевы — смоляной дрон не может эволюционировать."))
				reset_spell_cooldown()
				return
			evolution_path = /mob/living/carbon/alien/humanoid/drone/resin_drone
	..()

/datum/action/cooldown/spell/evolve/can_cast_spell(feedback)
	if(!..())
		return FALSE
	if(!isalien(owner))
		return FALSE
	var/mob/living/carbon/alien/xeno = owner
	if(!xeno.can_evolve)
		if(feedback)
			to_chat(xeno, span_warning("Нам больше некуда эволюционировать!"))
		return FALSE

	if(xeno.evolution_points < xeno.max_evolution_points)
		if(feedback)
			to_chat(xeno, span_warning("Мы ещё не готовы эволюционировать!"))
		return FALSE

	if(xeno.has_brain_worms())
		if(feedback)
			to_chat(xeno, span_warning("Мы не можем применить эту способность в данный момент!"))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/evolve/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/alien/user = cast_on
	if(!istype(user) || QDELETED(user) || !user.mind || user.stat != CONSCIOUS)
		reset_spell_cooldown()
		return

	to_chat(user, span_noticealien("Вы начинаете эволюционировать!"))
	user.visible_message(span_alertalien("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] извиваться и корчиться!"))

	var/mob/living/carbon/alien/new_xeno = new evolution_path(get_turf(user))
	user.mind.transfer_to(new_xeno)
	SEND_SIGNAL(new_xeno.mind, COMSIG_ALIEN_EVOLVE, user.type, evolution_path)
	new_xeno.mind.name = new_xeno.name
	if(isalienqueen(new_xeno))
		var/mob/living/carbon/alien/humanoid/queen/new_queen = new_xeno
		new_queen.queen_counted = TRUE
		new_queen.queen_count++

	if(HAS_TRAIT(user, TRAIT_MOVE_VENTCRAWLING))
		var/obj/machinery/atmospherics/pipe = user.loc
		if(!new_xeno.ventcrawler_trait)
			new_xeno.stop_ventcrawling(message = FALSE)
			new_xeno.visible_message(
				span_notice("[new_xeno.name] с грохотом вываливается из вентиляции!"),
				span_notice("Вы с грохотом вываливаетесь из вентиляции."),
			)

			var/turf/simulated/floor/turf = get_turf(new_xeno)
			if(istype(turf))
				playsound(turf, 'sound/effects/clang.ogg', 50, TRUE)
				turf.break_tile_to_plating()
				pipe?.deconstruct()
		else
			new_xeno.move_into_vent(pipe, message = FALSE)

	playsound_xenobuild(user.loc)
	SSblackbox.record_feedback("tally", "alien_growth", 1, "[new_xeno]")
	qdel(user)

/datum/action/cooldown/spell/evolve/larva/cast(atom/cast_on)
	to_chat(cast_on, span_boldnotice("Вы превращаетесь в прекрасного чужого! Пришло время выбрать касту."))
	to_chat(cast_on, span_notice("Есть три на выбор:"))
	to_chat(cast_on, span_notice("<b>Охотники</b> сильны и ловки, способны охотиться вдали от улья и быстро перемещаться по вентиляционным шахтам. Охотники медленно вырабатывают плазму и имеют небольшой запас."))
	to_chat(cast_on, span_notice("<b>Стражи</b> отвечают за защиту улья и смертоносны как вблизи, так и на расстоянии. Они не так быстры, как охотники."))
	to_chat(cast_on, span_notice("<b>Дроны</b> — рабочий класс, обладающий наибольшим запасом и выработкой плазмы."))
	var/static/list/to_evolve = list(XENO_EVOLVE_LARVA_CHOICE_HUNTER = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "hunter"),
									XENO_EVOLVE_LARVA_CHOICE_SENTINEL = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "sentinel"),
									XENO_EVOLVE_LARVA_CHOICE_DRONE = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "drone"))
	var/choosen_type = show_radial_menu(cast_on, cast_on, to_evolve, src, radius = 40, custom_check = CALLBACK(src, PROC_REF(IsAvailable)))
	if(!choosen_type)
		reset_spell_cooldown()
		return
	if(!IsAvailable() || owner != cast_on)
		reset_spell_cooldown()
		return
	switch(choosen_type)
		if(XENO_EVOLVE_LARVA_CHOICE_HUNTER)
			evolution_path = /mob/living/carbon/alien/humanoid/hunter
		if(XENO_EVOLVE_LARVA_CHOICE_SENTINEL)
			evolution_path = /mob/living/carbon/alien/humanoid/sentinel
		if(XENO_EVOLVE_LARVA_CHOICE_DRONE)
			evolution_path = /mob/living/carbon/alien/humanoid/drone
	..()

/datum/action/cooldown/spell/evolve/praetorian/cast(atom/cast_on)
	if(!isalien(cast_on))
		return
	var/mob/living/carbon/alien/spell_owner = cast_on

	var/living_players_count = 0
	for(var/mob/living/player in GLOB.player_list)
		if(player.client && player.stat != DEAD)
			living_players_count++

	if(spell_owner.praetorian_count < (living_players_count / XENO_PLAYERS_FOR_PRAETORIAN))
		..()
	else
		to_chat(spell_owner, span_warning("У нас слишком много преторианцев."))
		reset_spell_cooldown()

#undef XENO_EVOLVE_DRONE_CHOICE_QUEEN
#undef XENO_EVOLVE_DRONE_CHOICE_RESIN_DRONE
#undef XENO_EVOLVE_LARVA_CHOICE_HUNTER
#undef XENO_EVOLVE_LARVA_CHOICE_SENTINEL
#undef XENO_EVOLVE_LARVA_CHOICE_DRONE
