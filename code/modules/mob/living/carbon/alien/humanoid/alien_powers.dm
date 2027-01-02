/datum/action/innate/alien
	background_icon_state = "bg_alien"

/datum/action/innate/alien/thermal_toogle
	name = "Переключить термальное зрение"
	button_icon_state = "thermal"

/datum/action/innate/alien/thermal_toogle/Activate()
	var/mob/living/carbon/alien/host = owner

	if(!IsAvailable())
		return

	if(!host.nightvision_enabled)
		host.nightvision = 8
		host.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		host.nightvision_enabled = TRUE
		host.balloon_alert(host, "термальное")
		host.hud_used.nightvisionicon.icon_state = "nightvision1"
		host.update_sight()
		return

	if(host.nightvision_enabled)
		host.nightvision = initial(host.nightvision)
		host.lighting_alpha = initial(host.lighting_alpha)
		host.nightvision_enabled = FALSE
		host.balloon_alert(host, "обычное")
		host.hud_used.nightvisionicon.icon_state = "nightvision0"
		host.update_sight()
		return

/proc/playsound_xenobuild(object)
	var/turf/object_turf = get_turf(object)

	if(!object_turf)
		return

	playsound(object_turf, pick('sound/creatures/alien/xeno_resin_build4.ogg', \
								'sound/creatures/alien/xeno_resin_build5.ogg'), 30)

/datum/action/innate/alien/toggle_queen_arrow
	name = "Расположение королевы"
	desc = "Переключить указатель направления к Королеве"
	button_icon_state = "alien_queen_arrow"
	var/atom/movable/screen/navigate_arrow/arrow
	var/arrow_update_timer
	var/arrow_update_interval = 0.5 SECONDS

/datum/action/innate/alien/toggle_queen_arrow/Activate()
	if(!IsAvailable())
		return
	var/mob/living/carbon/alien/host = owner
	if(!host.client)
		return

	if(arrow)
		remove_arrow()
		return

	var/mob/living/carbon/alien/humanoid/Q = find_queen()
	if(!Q)
		host.balloon_alert(host, "королевы нет!")
		return

	arrow = new
	host.client.screen += arrow
	arrow_update_timer = addtimer(CALLBACK(src, PROC_REF(update_arrow)), arrow_update_interval, TIMER_UNIQUE | TIMER_LOOP | TIMER_STOPPABLE)
	update_arrow()

/datum/action/innate/alien/toggle_queen_arrow/proc/find_queen()
	for(var/mob/living/carbon/alien/humanoid/possible_queen in GLOB.aliens_list)
		if(possible_queen.stat == DEAD)
			continue
		if(isalienqueen(possible_queen) || istype(possible_queen, /mob/living/carbon/alien/humanoid/empress))
			return possible_queen
	return null

/datum/action/innate/alien/toggle_queen_arrow/proc/stop_arrow_timer()
	if(arrow_update_timer)
		deltimer(arrow_update_timer)
		arrow_update_timer = null

/datum/action/innate/alien/toggle_queen_arrow/proc/remove_arrow()
	stop_arrow_timer()
	if(arrow)
		if(owner?.client)
			owner.client.screen -= arrow
		QDEL_NULL(arrow)

/datum/action/innate/alien/toggle_queen_arrow/proc/update_arrow()
	if(!arrow || !owner?.client)
		remove_arrow()
		return
	var/mob/living/carbon/alien/humanoid/Q = find_queen()
	if(!Q)
		remove_arrow()
		owner.balloon_alert(owner, "королева мертва!")
		return
	arrow.start_effect(get_turf(Q), "#947BA1", owner)

/datum/action/innate/alien/toggle_queen_arrow/Destroy()
	remove_arrow()
	return ..()

/datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno
	name = "Крик Королевы"
	desc = "Издать пронзительный крик, ослабляющий и замедляющий врагов вокруг."
	background_icon_state = "bg_alien"
	aoe_radius = 8
	sound = 'sound/creatures/alien/alien_queen_screech.ogg'
	targeting_type = /datum/aoe_targeting/living_non_alien
	var/plasma_cost = 250

/datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src, plasma_cost)
	return handler

/datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/alien/humanoid/queen/queen = src.owner
	if(!queen)
		return
	var/mutable_appearance/shriek = mutable_appearance('icons/effects/64x64.dmi', "shriek_waves", FLOAT_LAYER)
	if(queen.shriek_wave_overlay)
		queen.cut_overlay(queen.shriek_wave_overlay)
	queen.shriek_wave_overlay = shriek
	queen.add_overlay(shriek)
	addtimer(CALLBACK(src, PROC_REF(cleanup_shriek_wave), queen), 2.5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno/proc/cleanup_shriek_wave(mob/living/carbon/alien/humanoid/queen/queen)
	if(QDELETED(queen) || !queen.shriek_wave_overlay)
		return

	queen.cut_overlay(queen.shriek_wave_overlay)
	queen.shriek_wave_overlay = null

/datum/action/cooldown/spell/aoe/terror_shriek_princess/xeno/cast_on_thing_in_aoe(atom/victim, atom/caster)
	if(iscarbon(victim))
		var/mob/living/carbon/carbon_victim = victim
		carbon_victim.Slowed(12 SECONDS)
		carbon_victim.Jitter(20 SECONDS)
		to_chat(carbon_victim, span_danger("<b>Всплеск боли пронзает вашу голову и путает ваши мысли!</b>"))

	if(issilicon(victim))
		var/mob/living/silicon/silicon_victim = victim
		to_chat(silicon_victim, span_warning("<b>ОШИБКА $!(@ ОШИБКА )#^! СЕНСОРНАЯ ПЕРЕГРУЗКА \[$(!@#</b>"))
		SEND_SOUND(silicon_victim, sound('sound/misc/interference.ogg'))
		playsound(silicon_victim, 'sound/machines/warning-buzzer.ogg', 50, TRUE)
		do_sparks(5, TRUE, silicon_victim)
		silicon_victim.Weaken(12 SECONDS)

/datum/action/cooldown/spell/aoe/repulse/tail_lash
	name = "Удар хвостом"
	desc = "Отбрасывайте нападающих ударом хвоста."
	sound = 'sound/magic/tail_swing.ogg'
	cooldown_time = 30 SECONDS
	aoe_radius = 2
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC
	sparkle_path = null
	button_icon_state = "tailsweep"
	background_icon_state = "bg_alien"
	targeting_type = /datum/aoe_targeting/living_non_alien
	invocation_type = INVOCATION_NONE
	var/plasma_cost = 100

/datum/action/cooldown/spell/aoe/repulse/tail_lash/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src, plasma_cost)
	return handler

/datum/action/cooldown/spell/aoe/repulse/tail_lash/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/alien/humanoid/queen/queen = src.owner
	if(!queen)
		return
	var/mutable_appearance/swing = mutable_appearance('icons/effects/96x96.dmi', "tail_swing", FLOAT_LAYER)
	swing.pixel_x = -16
	if(queen.tail_swing_overlay)
		queen.cut_overlay(queen.tail_swing_overlay)
	queen.tail_swing_overlay = swing
	queen.add_overlay(swing)
	addtimer(CALLBACK(src, PROC_REF(cleanup_tail_swing_overlay), queen), 1.0 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
	queen.spin(4, 1)
	playsound(queen.loc, 'sound/creatures/alien/alien_tail_swipe.ogg', 80, TRUE)

/datum/action/cooldown/spell/aoe/repulse/tail_lash/proc/cleanup_tail_swing_overlay(mob/living/carbon/alien/humanoid/queen/queen)
	if(QDELETED(queen) || !queen.tail_swing_overlay)
		return
	queen.cut_overlay(queen.tail_swing_overlay)
	queen.tail_swing_overlay = null

/datum/action/cooldown/spell/aoe/repulse/tail_lash/cast_on_thing_in_aoe(atom/victim, atom/caster)
	if(iscarbon(victim))
		var/mob/living/carbon/carbon_victim = victim
		var/dir = get_dir(caster, victim)
		step(victim, dir)
		step(victim, dir)
		step(victim, dir)

		carbon_victim.Knockdown(3 SECONDS)
		carbon_victim.Weaken(5 SECONDS)
		carbon_victim.apply_damage(30, BRUTE, null, carbon_victim.run_armor_check(null, MELEE))
		to_chat(carbon_victim, span_danger("<b>Хвост ксеноморфа сбивает вас с ног!</b>"))

	if(issilicon(victim))
		var/mob/living/silicon/silicon_victim = victim
		SEND_SOUND(silicon_victim, sound('sound/misc/interference.ogg'))
		playsound(silicon_victim, 'sound/machines/warning-buzzer.ogg', 50, TRUE)
		do_sparks(5, TRUE, silicon_victim)
		silicon_victim.Weaken(8 SECONDS)

/// Alternate appearance used for the small sprite view.
/// Hides the wound overlay from the mob itself and adjusts the queen's temporary overlays
/// so they stay aligned with the small sprite. Other players keep seeing the normal sprite.
/datum/atom_hud/alternate_appearance/basic/alien_small_sprite
	/// Pixel x offset applied to the queen's shriek overlay in the small sprite view.
	var/shriek_pixel_x = -16
	/// Pixel x offset applied to the queen's tail lash overlay in the small sprite view.
	var/tail_swing_pixel_x = -24

/datum/atom_hud/alternate_appearance/basic/alien_small_sprite/New(key, image/hud, options = AA_TARGET_SEE_APPEARANCE)
	..()
	if(transfer_overlays && target)
		copy_overlays(target, TRUE)

/datum/atom_hud/alternate_appearance/basic/alien_small_sprite/copy_overlays(atom/other, cut_old)
	if(!other)
		if(cut_old)
			image.cut_overlays()
		return

	var/list/source_overlays = other.overlays
	if(!length(source_overlays))
		if(cut_old)
			image.cut_overlays()
		return

	var/is_queen = isalienqueen(other)

	var/list/copied_overlays = list()
	for(var/mutable_appearance/overlay as anything in source_overlays)
		if(isnull(overlay))
			continue
		if(overlay.layer == -H_DAMAGE_LAYER)
			continue
		if(is_queen && overlay.icon == 'icons/effects/64x64.dmi' && overlay.icon_state == "shriek_waves" && !isnull(shriek_pixel_x))
			copied_overlays += offset_overlay(overlay, shriek_pixel_x)
			continue
		if(is_queen && overlay.icon == 'icons/effects/96x96.dmi' && overlay.icon_state == "tail_swing" && !isnull(tail_swing_pixel_x))
			copied_overlays += offset_overlay(overlay, tail_swing_pixel_x)
			continue
		copied_overlays += overlay

	if(cut_old)
		image.overlays = copied_overlays
	else
		image.overlays |= copied_overlays

/// Returns a copy of the passed overlay with its pixel_x replaced.
/datum/atom_hud/alternate_appearance/basic/alien_small_sprite/proc/offset_overlay(overlay, pixel_x)
	var/mutable_appearance/adjusted = new /mutable_appearance()
	adjusted.appearance = overlay
	adjusted.pixel_x = pixel_x
	return adjusted

/datum/action/innate/alien/sprite_toggle
	name = "Изменить размер спрайта"
	desc = "Остальные продолжат видеть вас огромным."
	button_icon_state = "alien_toggle_size"
	check_flags = AB_CHECK_CONSCIOUS
	var/small = FALSE
	var/small_icon = 'icons/mob/alien.dmi'
	var/small_icon_state = "normalsize_xeno"

/datum/action/innate/alien/sprite_toggle/Trigger(mob/clicker, trigger_flags)
	. = ..()
	if(!.)
		return

	if(!small)
		var/image/small_image = image(icon = small_icon, icon_state = small_icon_state, loc = owner)
		small_image.override = TRUE
		small_image.pixel_w -= owner.pixel_x
		small_image.pixel_z -= owner.pixel_y
		owner.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/alien_small_sprite, "smallsprite", small_image, AA_TARGET_SEE_APPEARANCE | AA_MATCH_TARGET_OVERLAYS)
		small = TRUE
	else
		owner.remove_alt_appearance("smallsprite")
		small = FALSE

/datum/action/cooldown/spell/aoe/resin_drone_healing
	name = "Исцеляющие феромоны"
	desc = "Излечить ксеноморфов на смоляных зарослях вокруг."
	button_icon_state = "alien_health"
	background_icon_state = "bg_alien"
	cooldown_time = 40 SECONDS
	aoe_radius = 6
	spell_requirements = NONE
	targeting_type = /datum/aoe_targeting/alien_on_resin
	sound = 'sound/creatures/terrorspiders/heal.ogg'
	var/heal_amount = 30
	var/plasma_cost = 150

/datum/action/cooldown/spell/aoe/resin_drone_healing/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src, plasma_cost)
	return handler

/datum/action/cooldown/spell/aoe/resin_drone_healing/cast(atom/cast_on)
	. = ..()
	if(!QDELETED(owner))
		owner.visible_message(span_green("[DECLENT_RU_CAP(owner, NOMINATIVE)] источает целительные феромоны!"))

/datum/action/cooldown/spell/aoe/resin_drone_healing/cast_on_thing_in_aoe(atom/victim, atom/caster)
	if(!isalien(victim))
		return
	var/mob/living/carbon/alien/alien_victim = victim
	alien_victim.adjustBruteLoss(-heal_amount)
	alien_victim.adjustFireLoss(-heal_amount)
	new /obj/effect/temp_visual/heal(get_turf(alien_victim), "#00ff0d")

/datum/action/cooldown/spell/praetorian_shield
	name = "Щит преторианца"
	desc = "Укрепить броню спереди и по бокам на короткое время."
	button_icon_state = "praetorian_shield"
	background_icon_state = "bg_alien"
	cooldown_time = 30 SECONDS
	check_flags = AB_CHECK_CONSCIOUS
	spell_requirements = NONE
	var/plasma_cost = 120
	var/duration = 8 SECONDS

/datum/action/cooldown/spell/praetorian_shield/create_new_handler()
	var/datum/spell_handler/alien/handler = new(src, plasma_cost)
	return handler

/datum/action/cooldown/spell/praetorian_shield/cast(atom/cast_on)
	if(!istype(cast_on, /mob/living/carbon/alien/humanoid/praetorian))
		return
	. = ..()
	var/mob/living/carbon/alien/humanoid/praetorian/praetorian = cast_on
	praetorian.activate_shield(duration)
	status_text = "ACTIVE"
	UpdateButtonIcon()

/datum/action/cooldown/spell/praetorian_shield/IsAvailable(feedback = FALSE)
	var/mob/living/carbon/alien/humanoid/praetorian/praetorian = owner
	if(!istype(praetorian))
		return FALSE
	if(praetorian.shield_active)
		if(feedback)
			to_chat(praetorian, span_warning("Щит уже активен!"))
		return FALSE
	return ..()

/// Radial menu labels for queen pheromones.
#define XENO_PHEROMONE_CHOICE_RECOVERY "Восстановление"
#define XENO_PHEROMONE_CHOICE_WARDING "Защита"
#define XENO_PHEROMONE_CHOICE_FRENZY "Ярость"
#define XENO_PHEROMONE_CHOICE_STOP "Прекратить"

/datum/action/innate/alien/queen_pheromones
	name = "Феромоны королевы"
	desc = "Выберите феромоны для улья или прекратите их выделение."
	button_icon_state = "emit_pheromones"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/alien/queen_pheromones/Activate()
	if(!IsAvailable())
		return
	var/mob/living/carbon/alien/humanoid/queen/Q = owner
	if(!istype(Q))
		return
	var/static/list/phero_images = list(
		XENO_PHEROMONE_CHOICE_RECOVERY = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "phero_recov"),
		XENO_PHEROMONE_CHOICE_WARDING = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "phero_warding"),
		XENO_PHEROMONE_CHOICE_FRENZY = image(icon = 'icons/mob/xeno/radial_xenos.dmi', icon_state = "phero_frenzy"),
		XENO_PHEROMONE_CHOICE_STOP = image(icon = 'icons/mob/actions/actions.dmi', icon_state = "emit_pheromones"),
	)
	var/choice = show_radial_menu(Q, Q, phero_images, src, radius = 40)
	if(!choice)
		return
	if(choice == XENO_PHEROMONE_CHOICE_STOP)
		Q.stop_pheromone_aura()
		to_chat(Q, span_notice("Мы перестаём выделять феромоны."))
		return
	var/new_aura
	switch(choice)
		if(XENO_PHEROMONE_CHOICE_RECOVERY)
			new_aura = "recovery"
		if(XENO_PHEROMONE_CHOICE_WARDING)
			new_aura = "warding"
		if(XENO_PHEROMONE_CHOICE_FRENZY)
			new_aura = "frenzy"
	if(!new_aura)
		return
	if(Q.current_pheromone == new_aura)
		Q.stop_pheromone_aura()
		to_chat(Q, span_notice("Мы перестаём выделять феромоны."))
		return
	if(Q.get_plasma() < Q.pheromone_activation_cost)
		Q.balloon_alert(Q, "недостаточно плазмы!")
		return
	Q.adjust_alien_plasma(-Q.pheromone_activation_cost)
	Q.stop_pheromone_aura()
	Q.current_pheromone = new_aura
	Q.visible_message(span_noticealien("[DECLENT_RU_CAP(Q, NOMINATIVE)] начинает выделять феромоны \"[lowertext(choice)]\"."))
	playsound(Q, 'sound/creatures/alien/xeno_talk2.ogg', 25, TRUE)

#undef XENO_PHEROMONE_CHOICE_RECOVERY
#undef XENO_PHEROMONE_CHOICE_WARDING
#undef XENO_PHEROMONE_CHOICE_FRENZY
#undef XENO_PHEROMONE_CHOICE_STOP


