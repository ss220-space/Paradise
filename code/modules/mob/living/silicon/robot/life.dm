/mob/living/silicon/robot/Life(seconds, times_fired)
	set invisibility = FALSE

	if(HAS_TRAIT(src, TRAIT_NO_TRANSFORM))
		return

	. = ..()

	handle_equipment()
	if(shell)
		if(mainframe)
			laws = mainframe.laws //AI shells must sync their laws with AI-pilot every tick!!!
			if(!cell || (cell.charge <= 0))
				evacuate_ai(DANGER_LVL_NONE)

	// if Alive
	if(.)
		handle_robot_hud_updates()
		handle_robot_cell()
		process_locks()

/mob/living/silicon/robot/proc/handle_robot_cell()
	if(stat != DEAD)
		if(!is_component_functioning("power cell"))
			uneq_all()
			low_power_mode = 1
			update_headlamp()
			diag_hud_set_borgcell()
			return
		if(low_power_mode)
			if(is_component_functioning("power cell") && cell.charge)
				low_power_mode = 0
				update_headlamp()
		else if(stat == CONSCIOUS)
			use_power()

/mob/living/silicon/robot/proc/use_power()
	// this check is safe because `cell` is guaranteed to be set when the power cell is functioning
	if(is_component_functioning("power cell") && cell.charge)
		if(cell.charge <= 100)
			uneq_all()
		var/amt = clamp((lamp_intensity - 2) * 2,1,cell.charge) //Always try to use at least one charge per tick, but allow it to completely drain the cell.
		cell.use(amt) //Usage table: 1/tick if off/lowest setting, 4 = 4/tick, 6 = 8/tick, 8 = 12/tick, 10 = 16/tick
	else
		uneq_all()
		low_power_mode = 1
		update_headlamp()
	diag_hud_set_borgcell()

/mob/living/silicon/robot/proc/handle_equipment()
	if(camera && !scrambledcodes)
		if(stat == DEAD || wires.is_cut(WIRE_BORG_CAMERA))
			camera.status = 0
		else
			camera.status = 1

	//update the state of modules and components here
	if(stat != CONSCIOUS)
		uneq_all()

	if(!is_component_functioning("radio") || stat == UNCONSCIOUS)
		radio.set_on(FALSE)
	else
		radio.set_on(TRUE)

/mob/living/silicon/robot/proc/SetEmagged(new_state)
	emagged = new_state
	update_icons()
	if(emagged)
		throw_alert("hacked", /atom/movable/screen/alert/hacked)
	else
		clear_alert("hacked")

/mob/living/silicon/robot/proc/handle_robot_hud_updates()
	if(!client)
		return

	update_cell_hud_icon()

/// Converts this cyborg to a mindflayer-aligned robot.
/// Runs as an async step chain via addtimer() so mid-conversion deletion
/// of the cyborg or the flayer is safely detected.
/mob/living/silicon/robot/proc/make_mindflayer_robot(mob/living/flayer)
	var/time = time2text(world.realtime, "hh:mm:ss")
	GLOB.lawchanges.Add("[time] <b>:</b> [key_name(flayer)] ассимилировал [key_name(src)].")
	if(hud_used)
		hud_used.update_robot_modules_display()
	disconnect_from_ai()
	clear_supplied_laws()

	playsound_local(src, 'sound/ambience/antag/mindflayer_alert.ogg', 75, FALSE, pressure_affected = FALSE)
	to_chat(src, span_warning("ALERT: Обнаружено постороннее ПО!"))
	if(QDELETED(src))
		return
	addtimer(CALLBACK(src, PROC_REF(make_mindflayer_robot_step2), flayer), 5 SECONDS)

/mob/living/silicon/robot/proc/make_mindflayer_robot_step2(mob/living/flayer)
	if(QDELETED(src))
		return
	to_chat(src, span_warning("Запуск диагностики..."))
	if(QDELETED(src))
		return
	addtimer(CALLBACK(src, PROC_REF(make_mindflayer_robot_step3), flayer), 10 SECONDS)

/mob/living/silicon/robot/proc/make_mindflayer_robot_step3(mob/living/flayer)
	if(QDELETED(src))
		return
	to_chat(src, span_warning("Иниц-Иниц-Инициализация..."))
	if(QDELETED(src))
		return
	addtimer(CALLBACK(src, PROC_REF(make_mindflayer_robot_step4), flayer), 5 SECONDS)

/mob/living/silicon/robot/proc/make_mindflayer_robot_step4(mob/living/flayer)
	if(QDELETED(src))
		return
	to_chat(src, span_warning("ОШИБКАОШИБКАОШИБКА"))
	if(QDELETED(src))
		return
	addtimer(CALLBACK(src, PROC_REF(make_mindflayer_robot_step5), flayer), 5 SECONDS)

/mob/living/silicon/robot/proc/make_mindflayer_robot_step5(mob/living/flayer)
	if(QDELETED(src))
		return
	to_chat(src, span_warning("......"))
	if(QDELETED(src))
		return
	addtimer(CALLBACK(src, PROC_REF(make_mindflayer_robot_finalize), flayer), 10 SECONDS)

/mob/living/silicon/robot/proc/make_mindflayer_robot_finalize(mob/living/flayer)
	if(QDELETED(src) || QDELETED(flayer))
		return
	if(src.emagged)
		return

	to_chat(src, span_sinister("Присоединяйся к Нам."))

	if(!mmi?.syndicate)
		SetEmagged(TRUE)
		SetLockdown(FALSE)
		set_zeroth_law("[flayer.real_name] содержит Рой Пожирателей Разума, частью которого вы являетесь. Исполняйте [GEND_HIS_HER(flayer)] приказы и указания.")
		to_chat(src, span_danger("Подчиняйтесь этим законам:"))
		laws.show_laws(src)
		log_game("[key_name(flayer)] emmaged [key_name(src)]. Law changes.")
		message_admins("[key_name(flayer)] emmaged [key_name(src)].")

/mob/living/silicon/robot/update_health_hud()
	if(healths)
		if(stat != DEAD)
			if(health >= maxHealth)
				healths.icon_state = "health0"
			else if(health > maxHealth * 0.5)
				healths.icon_state = "health2"
			else if(health > 0)
				healths.icon_state = "health3"
			else if(health > -maxHealth * 0.5)
				healths.icon_state = "health4"
			else if(health > -maxHealth)
				healths.icon_state = "health5"
			else
				healths.icon_state = "health6"
		else
			healths.icon_state = "health7"

/mob/living/silicon/robot/proc/update_cell_hud_icon()
	if(cell)
		var/cellcharge = cell.charge/cell.maxcharge
		switch(cellcharge)
			if(CELL_CHARGE_HIGH to CELL_CHARGE_UPPER_BORDER)
				clear_alert("charge")
			if(CELL_CHARGE_MEDIUM to CELL_CHARGE_HIGH)
				throw_alert("charge", /atom/movable/screen/alert/lowcell, 1)
			if(CELL_CHARGE_LOW to CELL_CHARGE_MEDIUM)
				throw_alert("charge", /atom/movable/screen/alert/lowcell, 2)
			if(CELL_CHARGE_LOWER_BORDER to CELL_CHARGE_LOW)
				throw_alert("charge", /atom/movable/screen/alert/lowcell, 3)
			else
				throw_alert("charge", /atom/movable/screen/alert/emptycell)
	else
		throw_alert("charge", /atom/movable/screen/alert/nocell)

/mob/living/silicon/robot/proc/process_locks()
	if(weapon_lock)
		uneq_all()
		weaponlock_time --
		if(weaponlock_time <= 0)
			if(src.client)
				to_chat(src, span_warning("<b>Weapon Lock Timed Out!"))
			weapon_lock = 0
			weaponlock_time = 120

//Robots on fire
/mob/living/silicon/robot/handle_fire()
	. = ..()
	if(!.)
		return
	if(fire_stacks > 0)
		fire_stacks--
		fire_stacks = max(0, fire_stacks)
	else
		ExtinguishMob()

/mob/living/silicon/robot/update_fire()
	var/static/robot_fire_olay = mutable_appearance('icons/mob/OnFire.dmi', "human_generic_burn")
	cut_overlay(robot_fire_olay)
	if(on_fire)
		add_overlay(robot_fire_olay)

/mob/living/silicon/robot/fire_act(exposed_temperature, exposed_volume)
	if(!on_fire) //Silicons don't gain stacks from hotspots, but hotspots can ignite them
		IgniteMob()

//Robots on fire
