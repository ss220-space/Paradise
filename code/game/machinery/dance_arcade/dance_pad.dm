#define DANCE_PAD_CENTER_PIXEL_Y 8

/obj/machinery/dance_pad
	name = "dance arcade pad"
	desc = "Сенсорная напольная платформа с подсветкой стрелок для танцевального игрового автомата."
	icon = 'icons/obj/machines/dance_arcade.dmi'
	icon_state = "pad_idle"
	anchored = TRUE
	can_buckle = TRUE
	buckle_lying = 0
	idle_power_usage = 50
	active_power_usage = 250
	var/obj/machinery/dance_arcade/linked_arcade_machine = null
	var/mob/living/current_dancer = null
	var/spin_step_index = 0
	var/is_dancing_prone = FALSE
	var/last_dance_dir = null
	var/next_allowed_spin_time = 0
	var/spin_until_time = 0
	var/look_reset_timer_id = null
	var/prone_recover_timer_id = null
	var/active_pad_dir = null
	var/pad_flash_timer_id = null
	var/last_step_anim_time = 0
	var/list/held_directions = list()

/obj/machinery/dance_pad/get_ru_names()
	return alist(
		NOMINATIVE = "танцевальная платформа",
		GENITIVE = "танцевальной платформы",
		DATIVE = "танцевальной платформе",
		ACCUSATIVE = "танцевальную платформу",
		INSTRUMENTAL = "танцевальной платформой",
		PREPOSITIONAL = "танцевальной платформе",
	)

/obj/machinery/dance_pad/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/dance_pad(null)
	component_parts += new /obj/item/stock_parts/manipulator(null)
	component_parts += new /obj/item/stock_parts/manipulator(null)
	RefreshParts()

/obj/machinery/dance_pad/Destroy()
	if(pad_flash_timer_id)
		deltimer(pad_flash_timer_id)
		pad_flash_timer_id = null
	release_dancer(step_off_pad = FALSE)
	unlink_from_arcade()
	return ..()

/obj/machinery/dance_pad/power_change(forced = FALSE)
	. = ..()
	if(stat & (NOPOWER | BROKEN))
		if(linked_arcade_machine?.session_running)
			linked_arcade_machine.stop_current_session(interrupted = TRUE)
		else if(current_dancer)
			release_dancer(step_off_pad = FALSE)
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_pad/obj_break(damage_flag)
	. = ..()
	if(linked_arcade_machine?.session_running)
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
	else if(current_dancer)
		release_dancer(step_off_pad = FALSE)
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_pad/ex_act(severity, target)
	if(linked_arcade_machine?.session_running)
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
	else if(current_dancer)
		release_dancer(step_off_pad = FALSE)
	return ..()

/obj/machinery/dance_pad/proc/unlink_from_arcade()
	if(linked_arcade_machine)
		var/obj/machinery/dance_arcade/machine = linked_arcade_machine
		linked_arcade_machine = null
		machine.unregister_dance_pad(src)
		update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_pad/multitool_act(mob/living/user, obj/item/multitool/tool)
	. = TRUE
	if(!tool.use_tool(src, user, 0, volume = tool.tool_volume))
		return
	if(!panel_open)
		to_chat(user, span_warning("Сначала откройте техническую панель платформы отвёрткой."))
		return
	tool.set_multitool_buffer(user, src)
	to_chat(user, span_notice("Вы сохранили идентификатор [declent_ru(GENITIVE)] в буфер мультитула."))

/obj/machinery/dance_pad/screwdriver_act(mob/living/user, obj/item/tool)
	if(current_dancer)
		to_chat(user, span_warning("Нельзя открыть техническую панель во время танца!"))
		return TRUE
	if(default_deconstruction_screwdriver(user, "pad_open", "pad_idle", tool))
		update_icon(UPDATE_ICON_STATE)
		return TRUE
	return ..()

/obj/machinery/dance_pad/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(default_deconstruction_crowbar(user, tool))
		unlink_from_arcade()

/obj/machinery/dance_pad/update_icon_state()
	if(stat & BROKEN)
		icon_state = "pad_broken"
		return
	if(stat & NOPOWER)
		icon_state = "pad_off"
		return
	if(panel_open)
		icon_state = "pad_open"
		return
	if(active_pad_dir)
		icon_state = "pad_[active_pad_dir]"
		return
	var/is_emagged = linked_arcade_machine && (linked_arcade_machine.obj_flags & EMAGGED)
	icon_state = is_emagged ? "pad_idle_emag" : "pad_idle"

/obj/machinery/dance_pad/proc/flash_pad_direction(direction_key)
	if(stat & (NOPOWER|BROKEN) || panel_open)
		return
	active_pad_dir = direction_key
	update_icon(UPDATE_ICON_STATE)
	if(pad_flash_timer_id)
		deltimer(pad_flash_timer_id)
	pad_flash_timer_id = addtimer(CALLBACK(src, PROC_REF(reset_pad_flash)), 0.18 SECONDS, TIMER_STOPPABLE)

/obj/machinery/dance_pad/proc/reset_pad_flash()
	pad_flash_timer_id = null
	active_pad_dir = null
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_pad/proc/face_arcade_machine()
	if(!current_dancer)
		return
	if(linked_arcade_machine && !QDELETED(linked_arcade_machine))
		var/direction_to_machine = get_dir(current_dancer, linked_arcade_machine)
		if(direction_to_machine)
			current_dancer.setDir(direction_to_machine)
			return
	current_dancer.setDir(SOUTH)

/obj/machinery/dance_pad/proc/bind_dancer(mob/living/dancer)
	if(current_dancer)
		release_dancer(step_off_pad = FALSE)
	dancer.forceMove(get_turf(src))
	if(!buckle_mob(dancer, force = TRUE))
		return FALSE
	current_dancer = dancer
	spin_step_index = 0
	spin_until_time = 0
	last_dance_dir = null
	next_allowed_spin_time = 0
	held_directions.Cut()
	is_dancing_prone = FALSE
	current_dancer.set_focus(src)
	animate(
		current_dancer,
		pixel_x = 0,
		pixel_y = DANCE_PAD_CENTER_PIXEL_Y,
		transform = matrix(),
		time = 0.2 SECONDS,
		easing = QUAD_EASING,
	)
	face_arcade_machine()
	RegisterSignal(current_dancer, COMSIG_MOB_LOGOUT, PROC_REF(on_dancer_logout))
	RegisterSignal(current_dancer, COMSIG_MOVABLE_MOVED, PROC_REF(on_dancer_moved))
	use_power = ACTIVE_POWER_USE
	return TRUE

/obj/machinery/dance_pad/proc/on_dancer_qdeleting()
	SIGNAL_HANDLER
	if(linked_arcade_machine?.session_running)
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
	else
		release_dancer(step_off_pad = FALSE)
/obj/machinery/dance_pad/proc/on_dancer_logout()
	SIGNAL_HANDLER
	if(linked_arcade_machine?.session_running)
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
	else
		release_dancer(step_off_pad = FALSE)
/obj/machinery/dance_pad/proc/on_dancer_moved()
	SIGNAL_HANDLER
	if(!current_dancer || get_turf(current_dancer) == get_turf(src))
		return
	if(linked_arcade_machine?.is_session_active())
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
	else
		release_dancer(step_off_pad = FALSE)
/obj/machinery/dance_pad/proc/release_dancer(step_off_pad = TRUE)
	if(look_reset_timer_id)
		deltimer(look_reset_timer_id)
		look_reset_timer_id = null
	if(prone_recover_timer_id)
		deltimer(prone_recover_timer_id)
		prone_recover_timer_id = null
	is_dancing_prone = FALSE
	if(!current_dancer)
		return
	var/mob/living/dancer_to_release = current_dancer
	current_dancer = null
	if(dancer_to_release.focus == src)
		dancer_to_release.set_focus(dancer_to_release)
	UnregisterSignal(dancer_to_release, COMSIG_MOB_LOGOUT)
	UnregisterSignal(dancer_to_release, COMSIG_MOVABLE_MOVED)
	if(dancer_to_release.buckled == src)
		unbuckle_mob(dancer_to_release, force = TRUE)
	animate(dancer_to_release)
	animate(
		dancer_to_release,
		pixel_x = 0,
		pixel_y = 0,
		transform = (dancer_to_release.body_position == LYING_DOWN) ? turn(matrix(), dancer_to_release.lying_angle || 90) : matrix(),
		time = 0.15 SECONDS,
		easing = QUAD_EASING,
	)
	use_power = IDLE_POWER_USE

/obj/machinery/dance_pad/user_unbuckle_mob(mob/living/buckled_mob, mob/user)
	if(buckled_mob == current_dancer && linked_arcade_machine?.is_session_active())
		if(linked_arcade_machine.obj_flags & EMAGGED)
			to_chat(user, span_userdanger("Фиксаторы платформы намертво заблокированы — сбежать до конца трека невозможно!"))
			return null
		linked_arcade_machine.stop_current_session(interrupted = TRUE)
		return buckled_mob
	return ..()

/obj/machinery/dance_pad/relaymove(mob/living/user, direction)
	return

/obj/machinery/dance_pad/proc/resolve_key_direction(key_name, client/user_client)
	var/move_dir = user_client?.movement_keys?[key_name]
	switch(move_dir)
		if(NORTH)
			return "up"
		if(SOUTH)
			return "down"
		if(WEST)
			return "left"
		if(EAST)
			return "right"
	return null

/obj/machinery/dance_pad/key_down(key, client/user, full_key)
	if(..())
		return
	if(user.mob != current_dancer || !linked_arcade_machine?.is_session_active())
		return
	if(stat & (NOPOWER|BROKEN) || panel_open)
		return

	var/dir_key = resolve_key_direction(key, user)
	if(!dir_key)
		return
	if(held_directions[dir_key] && (world.time - held_directions[dir_key]) < 2.0 SECONDS)
		return
	held_directions[dir_key] = world.time

	var/target_pixel_x = 0
	var/target_pixel_y = DANCE_PAD_CENTER_PIXEL_Y
	var/tilt_angle = 0
	var/anim_dir = NORTH
	switch(dir_key)
		if("up")
			anim_dir = NORTH
			target_pixel_y += 4
			tilt_angle -= 4
		if("down")
			anim_dir = SOUTH
			target_pixel_y -= 3
			tilt_angle += 4
		if("left")
			anim_dir = WEST
			target_pixel_x -= 5
			tilt_angle -= 8
		if("right")
			anim_dir = EAST
			target_pixel_x += 5
			tilt_angle += 8

	flash_pad_direction(dir_key)
	if(world.time >= last_step_anim_time + 1)
		last_step_anim_time = world.time
		play_dance_step_animation(anim_dir, target_pixel_x, target_pixel_y, tilt_angle)
	linked_arcade_machine.receive_pad_key_down(src, current_dancer, dir_key)

/obj/machinery/dance_pad/key_up(key, client/user)
	if(..())
		return
	if(user.mob != current_dancer || !linked_arcade_machine?.is_session_active())
		return
	var/dir_key = resolve_key_direction(key, user)
	if(dir_key)
		held_directions -= dir_key
		if(active_pad_dir == dir_key)
			if(pad_flash_timer_id)
				deltimer(pad_flash_timer_id)
			reset_pad_flash()
		linked_arcade_machine.receive_pad_key_up(src, current_dancer, dir_key)

/obj/machinery/dance_pad/proc/play_dance_step_animation(direction, target_pixel_x, target_pixel_y, tilt_angle)
	if(!current_dancer || is_dancing_prone)
		return

	if(world.time < spin_until_time)
		last_dance_dir = direction
		return

	var/is_opposite_move = FALSE
	if((last_dance_dir == WEST && direction == EAST) || (last_dance_dir == EAST && direction == WEST))
		is_opposite_move = TRUE
	else if((last_dance_dir == NORTH && direction == SOUTH) || (last_dance_dir == SOUTH && direction == NORTH))
		is_opposite_move = TRUE

	last_dance_dir = direction
	current_dancer.setDir(direction)

	var/list/spin_angles = list(-16, 16, -24, 24)
	spin_step_index = (spin_step_index % length(spin_angles)) + 1

	if(is_opposite_move && world.time >= next_allowed_spin_time && prob(12))
		var/spin_dir = pick(-1, 1)
		var/jump_peak = rand(14, 20)
		var/step_time = rand(8, 12) / 10
		spin_until_time = world.time + (step_time * 3) + 0.05 SECONDS
		next_allowed_spin_time = spin_until_time + 1.5 SECONDS
		animate(current_dancer, pixel_x = target_pixel_x, pixel_y = target_pixel_y + round(jump_peak * 0.7), transform = turn(matrix(), 120 * spin_dir), time = step_time, easing = SINE_EASING)
		animate(pixel_x = round(target_pixel_x * 0.5), pixel_y = target_pixel_y + jump_peak, transform = turn(matrix(), 240 * spin_dir), time = step_time, easing = LINEAR_EASING)
		animate(pixel_x = 0, pixel_y = DANCE_PAD_CENTER_PIXEL_Y, transform = matrix(), time = step_time, easing = QUAD_EASING)
	else
		var/final_angle = tilt_angle + round(spin_angles[spin_step_index] * 0.4)
		animate(current_dancer, pixel_x = target_pixel_x, pixel_y = target_pixel_y + 3, transform = turn(matrix(), final_angle), time = 0.08 SECONDS, easing = SINE_EASING)
		animate(pixel_x = 0, pixel_y = DANCE_PAD_CENTER_PIXEL_Y, transform = matrix(), time = 0.14 SECONDS, easing = QUAD_EASING)

	if(look_reset_timer_id)
		deltimer(look_reset_timer_id)
	look_reset_timer_id = addtimer(CALLBACK(src, PROC_REF(face_arcade_machine)), 0.6 SECONDS, TIMER_STOPPABLE)

/obj/machinery/dance_pad/proc/trigger_stumble_prone()
	if(!current_dancer)
		return
	if(!is_dancing_prone)
		is_dancing_prone = TRUE
		if(look_reset_timer_id)
			deltimer(look_reset_timer_id)
			look_reset_timer_id = null

		var/spin_dir = pick(-1, 1)
		var/matrix/half_turn = matrix()
		half_turn.Turn(180 * spin_dir)
		var/matrix/prone_matrix = matrix()
		prone_matrix.Turn(90 * spin_dir)

		animate(
			current_dancer,
			pixel_y = DANCE_PAD_CENTER_PIXEL_Y + 14,
			transform = half_turn,
			time = 0.12 SECONDS,
			easing = SINE_EASING
		)
		animate(
			pixel_x = spin_dir > 0 ? 4 : -4,
			pixel_y = DANCE_PAD_CENTER_PIXEL_Y - 6,
			transform = prone_matrix,
			time = 0.14 SECONDS,
			easing = QUAD_EASING
		)

	if(prone_recover_timer_id)
		deltimer(prone_recover_timer_id)
	prone_recover_timer_id = addtimer(CALLBACK(src, PROC_REF(recover_from_stumble)), 2.5 SECONDS, TIMER_STOPPABLE)

/obj/machinery/dance_pad/proc/recover_from_stumble()
	prone_recover_timer_id = null
	is_dancing_prone = FALSE
	if(!current_dancer)
		return
	animate(
		current_dancer,
		pixel_x = 0,
		pixel_y = DANCE_PAD_CENTER_PIXEL_Y,
		transform = matrix(),
		time = 0.15 SECONDS,
		easing = QUAD_EASING,
	)
	face_arcade_machine()

#undef DANCE_PAD_CENTER_PIXEL_Y
