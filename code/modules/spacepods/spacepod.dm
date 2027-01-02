/// Whether the mob is currently the pilot of a spacepod.
/proc/is_spacepod_pilot(mob/user)
	if(!user || !isspacepod(user.loc))
		return FALSE
	var/obj/spacepod/pod = user.loc
	return pod.pilot == user

// MARK: Basic spacepod
/obj/spacepod
	name = "not complete spacepod"
	desc = "Незавершенный космический челнок."
	icon = 'icons/goonstation/48x48/pods.dmi'
	icon_state = "pod_civ"
	density = TRUE
	move_resist = MOVE_FORCE_EXTREMELY_STRONG
	move_force = MOVE_FORCE_VERY_STRONG
	resistance_flags = ACID_PROOF
	movement_type = FLYING
	layer = BEHIND_MOB_LAYER
	infra_luminosity = 15
	/// Frame integrity
	max_integrity = 200
	/// The pod moves by its own pixel offsets, so the client must not add tile gliding on top of them.
	glide_size = 0
	animate_movement = NO_STEPS
	set_dir_on_move = FALSE

	/// Current pilot
	var/mob/living/pilot = null
	/// List of passengers into pod
	var/list/mob/passengers = list()
	/// Maximum of passengers count
	var/max_passengers = 0
	/// Cabin internal storage
	var/obj/item/storage/internal/cargo_hold

	/// Internal pod system
	var/datum/spacepod_systems/systems = null

	/// Air in cabin
	var/datum/gas_mixture/cabin_air
	/// Air tank for cabin
	var/obj/machinery/portable_atmospherics/canister/internal_tank

	/// Enable external lights
	var/lights = FALSE
	/// External lights power
	var/lights_power = 6
	/// Complete assembly flag
	var/assemble_process = TRUE
	/// Hant state flag
	var/hatch_opened = FALSE

	/// Movement speed coefficient (use smaller value for higher speed)
	var/pod_speed_coeff = POD_SPEED_COEFF
	/// Velocity vector in pixels per second
	var/vector/velocity
	/// Hull rotation angle in degrees, 0 is north and positive is clockwise
	var/rotation_angle = 0
	/// Vertical movement cooldown
	COOLDOWN_DECLARE(spacepod_zmove_cooldown)
	/// Absolute X pixel position of the pod's lower-left corner
	var/pos_x = 0
	/// Absolute Y pixel position of the pod's lower-left corner
	var/pos_y = 0
	/// Local movement input held by the pilot: NORTH/SOUTH forward/back, EAST/WEST right/left
	var/input_dir = NONE
	/// Time of the last movement input from the pilot
	var/last_input_time = 0
	/// Whether the pilot holds an active movement input
	var/active_moving = FALSE
	/// Whether the pod is being destroyed and must not rejoin the movement ticker
	var/destroying = FALSE
	/// Cardinal directions whose tile move failed and is being retried after a delay
	var/blocked_dirs = NONE
	/// World time until blocked_dirs stops suppressing tile move attempts
	var/blocked_until = 0
	/// Accumulated pixel distance since the last COMSIG_SPACEPOD_MOVED signal
	var/distance_since_signal = 0
	/// True while the pod itself calls Move() to cross a tile border
	var/self_tile_move = FALSE
	/// Client pixel offsets of occupants before the pod started shifting their view, keyed by occupant
	var/list/occupant_camera_bases = list()
	/// Ion trail effect
	var/datum/effect_system/trail_follow/spacepod/ion_trail

	// Actions
	var/datum/action/innate/pod/pod_eject/eject_action = new
	var/datum/action/innate/pod/pod_panel/panel_action = new
	var/datum/action/innate/pod/misc/misc_action = new
	/// list of passengers actions (one list by one passenger)
	var/alist/passengers_actions = new

	// tgui
	var/datum/ui_module/spacepod_control_panels/control_panels

	/// Weapon balloon alert cooldown
	COOLDOWN_DECLARE(weapon_balloon_cooldown)
	/// Repairing spacepod flag
	var/repairing = FALSE

/obj/spacepod/get_ru_names()
	return alist(
		NOMINATIVE = "космический челнок",
		GENITIVE = "космического челнока",
		DATIVE = "космическому челноку",
		ACCUSATIVE = "космический челнок",
		INSTRUMENTAL = "космическим челноком",
		PREPOSITIONAL = "космическом челноке",
	)

/obj/spacepod/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_IGNORE_OWN_PROJECTILE, INNATE_TRAIT)
	RegisterSignal(src, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	register_context()
	bound_width = 64
	bound_height = 64
	velocity = vector(0, 0)
	rotation_angle = dir2angle(dir) || 0
	sync_position_from_loc()
	update_pod_visuals(null, TRUE, TRUE)
	create_internal_system()
	add_cabin()
	add_airtank()
	GLOB.spacepods_list += src
	START_PROCESSING(SSobj, src)
	ion_trail = new
	ion_trail.set_up(src)
	ion_trail.start()
	control_panels = new()
	control_panels.pod = src

/obj/spacepod/proc/create_internal_system()
	systems = new()
	systems.pod = src
	return systems

/obj/spacepod/proc/add_cabin()
	cabin_air = new
	cabin_air.set_temperature(T20C)
	cabin_air.volume = 200
	cabin_air.set_gas(/datum/gas/oxygen, O2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))
	cabin_air.set_gas(/datum/gas/nitrogen, N2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))
	return cabin_air

/obj/spacepod/proc/add_airtank()
	internal_tank = new /obj/machinery/portable_atmospherics/canister/air(src)
	ADD_TRAIT(internal_tank, TRAIT_SPACEPOD_INTERNAL, INNATE_TRAIT)
	return internal_tank

/obj/spacepod/proc/create_cargo_hold()
	if(!isnull(cargo_hold))
		return
	cargo_hold = new /obj/item/storage/internal(src)
	ADD_TRAIT(cargo_hold, TRAIT_SPACEPOD_INTERNAL, INNATE_TRAIT)
	cargo_hold.w_class = 5 //so you can put bags in
	cargo_hold.storage_slots = 4
	cargo_hold.max_w_class = 5
	cargo_hold.max_combined_w_class = 14

/obj/spacepod/proc/remove_cargo_hold()
	if(isnull(cargo_hold))
		return
	var/turf/drop_location = get_turf(src)
	while(length(cargo_hold.contents))
		var/obj/item/stored_item = cargo_hold.contents[length(cargo_hold.contents)]
		stored_item.forceMove(drop_location)
	REMOVE_TRAIT(cargo_hold, TRAIT_SPACEPOD_INTERNAL, INNATE_TRAIT)
	QDEL_NULL(cargo_hold)

/obj/spacepod/Destroy()
	destroying = TRUE
	stop_spacepod_movement()
	remove_from_spacepod_ticker()
	while(length(passengers))
		eject_occupant(passengers[length(passengers)])
	for(var/mob/living/occupant as anything in occupant_camera_bases.Copy())
		clear_occupant_camera(occupant)
	occupant_camera_bases.Cut()
	if(!isnull(pilot))
		clear_occupant_references(pilot)
	QDEL_NULL(cargo_hold)
	QDEL_NULL(systems)
	QDEL_NULL(cabin_air)
	QDEL_NULL(internal_tank)
	QDEL_NULL(ion_trail)
	QDEL_NULL(eject_action)
	QDEL_NULL(panel_action)
	QDEL_NULL(misc_action)
	QDEL_NULL(control_panels)
	occupant_sanity_check()

	GLOB.spacepods_list -= src
	STOP_PROCESSING(SSobj, src)
	remove_from_spacepod_ticker()
	return ..()


// MARK: examine
/// Adds hull, assembly and maintenance hatch details to the pod examine text.
/obj/spacepod/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/hull_state = get_hull_state_text()
	if(hull_state)
		examine_list += hull_state

	if(assemble_process)
		examine_list += span_notice("Сборка пода не завершена.")
		var/list/errors = systems.check_complete()
		if(length(errors) > 0)
			for(var/error_msg in errors)
				examine_list += error_msg
			return
		examine_list += span_notice("Для завершения сборки используйте мультитул.")

	if(hatch_opened)
		examine_list += span_notice("Люк техобслуживания открыт.")
		if(!length(systems.modules))
			examine_list += span_notice("Модули не установлены.")
			return
		examine_list += span_notice("Установленные модули:")

/obj/spacepod/proc/get_hull_state_text()
	if(max_integrity <= 0)
		return null
	var/hull_percent = clamp(round(obj_integrity * 100 / max_integrity), 0, 100)
	switch(hull_percent)
		if(100)
			return span_notice("Корпус целый.")
		if(85 to 99)
			return span_notice("Корпус в мелких царапинах.")
		if(65 to 84)
			return span_notice("Корпус слегка повреждён.")
		if(45 to 64)
			return span_warning("Корпус заметно повреждён.")
		if(20 to 44)
			return span_warning("Корпус сильно повреждён.")
		if(1 to 19)
			return span_danger("Корпус едва держится.")
	return span_danger("Корпус разрушен.")


// MARK: Assemble procs
/obj/spacepod/multitool_act(mob/living/user, obj/item/tool)
	if(!assemble_process)
		if(!hatch_opened)
			return ..()
		return switch_to_assemble_mode(user)
	. = TRUE
	var/list/assemble_errors = systems.check_complete()
	if(length(assemble_errors) > 0)
		to_chat(user, span_warning("Сборка не завершена, осмотрите челнок чтобы узнать какие детали отсутствуют для завершения сборки."))
		return
	var/new_name = tgui_input_text(user, "Название челнока", "Задать название челнока", default = name, max_length = MAX_NAME_LEN, encode = TRUE)
	if(length(new_name) == 0 || !assemble_process)
		return
	var/new_desc = tgui_input_text(user, "Описание челнока", "Задать описание челнока", default = desc, max_length = MAX_MESSAGE_LEN, encode = TRUE)
	if(length(new_desc) == 0 || !assemble_process)
		return
	name = new_name
	desc = new_desc
	ru_names = alist(
		NOMINATIVE = "космический челнок \"[new_name]\"",
		GENITIVE = "космического челнока \"[new_name]\"",
		DATIVE = "космическому челноку \"[new_name]\"",
		ACCUSATIVE = "космический челнок \"[new_name]\"",
		INSTRUMENTAL = "космическим челноком \"[new_name]\"",
		PREPOSITIONAL = "космическом челноке \"[new_name]\"",
	)
	assemble_process = FALSE

/obj/spacepod/crowbar_act(mob/living/user, obj/item/tool)
	if(assemble_process)
		. = TRUE
		if(!length(systems.modules))
			return
		var/obj/item/spacepod_module/extracted_module = tgui_input_list(user, "Выберите модуль для удаления:", "Удаление модуля", systems.modules)
		if(isnull(extracted_module) || isnull(extracted_module.systems))
			return
		systems.remove_module(src, extracted_module)
		extracted_module.forceMove(src.loc)
		to_chat(user, span_notice("Модуль [extracted_module.module_name] извлечен."))
		return

	if(!is_unlocked())
		balloon_alert(user, "замок закрыт")
		return ..()

	. = TRUE
	if(hatch_opened)
		hatch_opened = FALSE
		balloon_alert(user, "люк техобслуживания закрыт")
	else
		hatch_opened = TRUE
		balloon_alert(user, "люк техобслуживания открыт")


/obj/spacepod/welder_act(mob/living/user, obj/item/welder)
	if(user.a_intent == INTENT_HARM)
		return
	if(!assemble_process && !hatch_opened)
		return
	. = TRUE
	if(!welder.tool_use_check(user, 0))
		return
	if(obj_integrity >= max_integrity)
		balloon_alert(user, "челнок целый!")
		return
	if(repairing)
		balloon_alert(user, "челнок уже ремонтируется!")
		return
	WELDER_ATTEMPT_REPAIR_MESSAGE
	repairing = TRUE
	while(obj_integrity < max_integrity)
		if(!welder.use_tool(src, user, 15, volume = welder.tool_volume))
			break
		if(obj_integrity < max_integrity)
			user.visible_message(
				span_notice("[user] частично отремонтировал[GEND_A_O_I(user)] [name]."),
				span_notice("Вы частично отремонтировали [name].")
			)
			var/integrity_before = obj_integrity
			repair_damage(min(10, max_integrity - obj_integrity))
			if(obj_integrity <= integrity_before)
				break

	if(obj_integrity >= max_integrity)
		balloon_alert(user, "челнок полностью отремонтирован!")
	repairing = FALSE

/// Adds contextual screentip hints for installing modules, fueling and maintenance tools.
/obj/spacepod/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()
	if(assemble_process && istype(held_item, /obj/item/spacepod_module))
		var/obj/item/spacepod_module/module = held_item
		if(systems.can_add_module(module))
			context[SCREENTIP_CONTEXT_LMB] = "Установить модуль"
			return CONTEXTUAL_SCREENTIP_SET
	if(hatch_opened)
		if(isgun(held_item))
			for(var/obj/item/spacepod_module/weapon/weapon as anything in systems.get_slot(SPACEPOD_MODULE_SLOT_WEAPON))
				if(weapon.has_free_slot())
					context[SCREENTIP_CONTEXT_LMB] = "Установить оружие"
					return CONTEXTUAL_SCREENTIP_SET
		if(istype(held_item, /obj/item/tank/internals))
			context[SCREENTIP_CONTEXT_LMB] = "Заправить топливом"
			return CONTEXTUAL_SCREENTIP_SET
		if(iscell(held_item) && length(systems.get_slot(SPACEPOD_MODULE_SLOT_BATTERY)))
			context[SCREENTIP_CONTEXT_LMB] = "Зарядить батарею"
			return CONTEXTUAL_SCREENTIP_SET
		if(istype(held_item, /obj/item/spacepod_key) && !isnull(systems.get_misc_module(/obj/item/spacepod_module/key_lock)))
			context[SCREENTIP_CONTEXT_LMB] = "Использовать ключ"
			return CONTEXTUAL_SCREENTIP_SET
	switch(held_item?.tool_behaviour)
		if(TOOL_MULTITOOL)
			if(assemble_process)
				context[SCREENTIP_CONTEXT_LMB] = "Завершить сборку"
				return CONTEXTUAL_SCREENTIP_SET
			if(hatch_opened)
				context[SCREENTIP_CONTEXT_LMB] = "Режим сборки"
				return CONTEXTUAL_SCREENTIP_SET
		if(TOOL_CROWBAR)
			if(assemble_process)
				if(length(systems.modules))
					context[SCREENTIP_CONTEXT_LMB] = "Извлечь модуль"
					return CONTEXTUAL_SCREENTIP_SET
			else if(is_unlocked())
				context[SCREENTIP_CONTEXT_LMB] = hatch_opened ? "Закрыть люк" : "Открыть люк"
				return CONTEXTUAL_SCREENTIP_SET
		if(TOOL_WELDER)
			if(obj_integrity < max_integrity && (assemble_process || hatch_opened))
				context[SCREENTIP_CONTEXT_LMB] = "Отремонтировать"
				return CONTEXTUAL_SCREENTIP_SET
	return .

//MARK: item interaction
/obj/spacepod/item_interaction(mob/living/user, obj/item/item, list/modifiers)
	if(user.a_intent == INTENT_HARM)
		return NONE

	if(assemble_process && istype(item, /obj/item/spacepod_module))
		var/obj/item/spacepod_module/module = item
		if(!systems.can_add_module(module))
			to_chat(user, span_notice("В челноке нет свободного места для этого модуля!"))
			return ITEM_INTERACT_BLOCKING
		if(!module.install_to(user, src))
			return ITEM_INTERACT_BLOCKING
		if(!user.drop_transfer_item_to_loc(item, src))
			return NONE
		systems.add_module(src, module)
		to_chat(user, span_notice("Модуль [module.module_name] установлен."))
		update_icon(UPDATE_ICON_STATE)
		return ITEM_INTERACT_SUCCESS

	if(!hatch_opened)
		return NONE

	if(istype(item, /obj/item/tank/internals))
		var/obj/item/tank/internals/fuel_tank = item
		if(fuel_tank.air_contents.get_gas(/datum/gas/plasma) <= 0)
			to_chat(user, span_notice("Нет нужного топлива!"))
			return ITEM_INTERACT_BLOCKING
		var/available_fuel = fuel_tank.air_contents.get_gas(/datum/gas/plasma) * POD_FUEL_COEFFICIENT
		var/last_fuel = systems.fill_fuel_tanks(available_fuel)
		fuel_tank.air_contents.set_gas(/datum/gas/plasma, last_fuel / POD_FUEL_COEFFICIENT)
		to_chat(user, span_notice("Заправлено [available_fuel - last_fuel] топлива из [available_fuel]."))
		return ITEM_INTERACT_SUCCESS

	return NONE

/obj/spacepod/proc/switch_to_assemble_mode(mob/living/user)
	to_chat(user, span_notice("Системы космического челнока переведены в режим сборки."))
	assemble_process = TRUE
	var/list/batteries = systems.get_slot(SPACEPOD_MODULE_SLOT_BATTERY)
	for(var/obj/item/spacepod_module/battery/battery as anything in batteries)
		if(battery.on_assemble_mode(user))
			break
	return TRUE

/// Returns TRUE when the pod doors are not locked by an installed key lock.
/obj/spacepod/proc/is_unlocked()
	var/obj/item/spacepod_module/key_lock/key_lock = systems?.get_misc_module(/obj/item/spacepod_module/key_lock)
	if(isnull(key_lock))
		return TRUE
	return !key_lock.locked


//MARK: Attack hand
/obj/spacepod/attack_hand(mob/user)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(user.a_intent == INTENT_GRAB && is_unlocked())
		eject_any_occupant(user)
		return

	if(!hatch_opened)
		return ..()

	if(isnull(cargo_hold))
		balloon_alert(user, "грузовой отсек отсутствует")
		return
	cargo_hold.open(user)

/obj/spacepod/attack_hand_secondary(mob/user, list/modifiers)
	if(user.a_intent == INTENT_HARM || !hatch_opened)
		return ..()

	var/list/weapons = systems.get_slot(SPACEPOD_MODULE_SLOT_WEAPON)
	var/obj/item/spacepod_module/weapon/weapon = length(weapons) ? weapons[1] : null
	if(isnull(weapon))
		balloon_alert(user, "вооружение не установлено")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	weapon.handle_hatch_secondary(user)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN


// MARK: Process (update)
/obj/spacepod/process(seconds_per_tick)
	systems.process_work(seconds_per_tick, src)
	occupant_sanity_check()
	refresh_spacepod_ticker()

/obj/spacepod/proc/give_air()
	if(!internal_tank)
		return
	var/datum/gas_mixture/tank_air = internal_tank.return_obj_air()
	var/release_pressure = ONE_ATMOSPHERE
	var/cabin_pressure = cabin_air.return_pressure()
	var/pressure_delta = min(release_pressure - cabin_pressure, (tank_air.return_pressure() - cabin_pressure) / 2)
	var/transfer_moles = 0
	if(pressure_delta > 0) //cabin pressure lower than release pressure
		if(tank_air.temperature() > 0)
			transfer_moles = pressure_delta * cabin_air.return_volume() / (cabin_air.temperature() * R_IDEAL_GAS_EQUATION)
			var/datum/gas_mixture/removed = tank_air.remove(transfer_moles)
			cabin_air.merge(removed)
		return

	//cabin pressure higher than release pressure
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/t_air = location.get_air()
	pressure_delta = cabin_pressure - release_pressure

	if(t_air)
		pressure_delta = min(cabin_pressure - t_air.return_pressure(), pressure_delta)

	if(pressure_delta <= 0) //if location pressure is lower than cabin pressure
		return

	transfer_moles = pressure_delta * cabin_air.return_volume() / (cabin_air.temperature() * R_IDEAL_GAS_EQUATION)
	var/datum/gas_mixture/removed = cabin_air.remove(transfer_moles)
	if(t_air)
		location.blind_release_air(removed)
	else //just delete the cabin gas, we're in space or some shit
		qdel(removed)

/obj/spacepod/proc/regulate_temp()
	if(cabin_air && cabin_air.return_volume() > 0)
		var/delta = cabin_air.temperature() - T20C
		cabin_air.set_temperature(max(0, cabin_air.temperature() - max(-10, min(10, round(delta / 4, 0.1)))))


// MARK: Passenger procs
/obj/spacepod/AllowDrop()
	return TRUE

/obj/spacepod/mouse_drop_receive(mob/living/dropping, mob/living/user, params)
	if((user in passengers) || !isliving(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	if(!isliving(dropping))
		return

	occupant_sanity_check()

	if(dropping == user)
		enter_pod(user)
		return

	if(!is_unlocked())
		to_chat(user, span_danger(span_bold("Люк закрыт!")))
		return

	if(!has_free_passenger_seat())
		to_chat(user, span_danger(span_bold("Все пассажирские места заняты!")))
		return

	visible_message(span_danger("[user.name] начина[PLUR_ET_YUT(user)] загрузку [dropping.declent_ru(GENITIVE)] в челнок!"))
	if(!do_after(user, POD_OCCUPANT_INSERT_DURATION, dropping))
		return

	if(!has_free_passenger_seat())
		to_chat(user, span_danger(span_bold("Все пассажирские места заняты!")))
		return

	add_occupant(dropping)

/obj/spacepod/proc/has_free_pilot_seat()
	return QDELETED(pilot)

/obj/spacepod/proc/has_free_passenger_seat()
	var/occupied_passenger_seats = length(passengers) - (QDELETED(pilot) ? 0 : 1)
	return occupied_passenger_seats < max_passengers

/obj/spacepod/proc/add_occupant(mob/living/occupant, as_pilot = FALSE)
	passengers += occupant
	if(occupant.client && !occupant_camera_bases[occupant])
		occupant_camera_bases[occupant] = list(occupant.client.pixel_x, occupant.client.pixel_y)
	occupant.forceMove(src)
	if(as_pilot && QDELETED(pilot))
		pilot = occupant
		grant_pilot_actions(occupant)
		refresh_spacepod_ticker()
	else
		grant_passenger_actions(occupant)
	add_fingerprint(occupant)
	playsound(src, 'sound/machines/windowdoor.ogg', 50, TRUE)
	sync_occupant_cameras(get_pod_pixel_offset_x(), get_pod_pixel_offset_y(), TRUE)

/// Clears pod references, actions and camera links for an ejected or deleted occupant.
/obj/spacepod/proc/clear_occupant_references(mob/living/occupant)
	if(isnull(occupant))
		return
	clear_occupant_camera(occupant)
	occupant_camera_bases -= occupant
	passengers -= occupant
	if(occupant == pilot)
		if(!QDELETED(occupant))
			remove_pilot_actions(occupant)
			control_panels?.ui_close(occupant)
		if(_signal_procs?[occupant])
			UnregisterSignal(occupant, list(COMSIG_MOB_CLICKON, COMSIG_MOB_KEYDOWN))
			_signal_procs -= occupant
		pilot = null
		stop_spacepod_movement()
	else if(!QDELETED(occupant))
		remove_passenger_actions(occupant)
	else
		passengers_actions -= occupant

/obj/spacepod/proc/eject_occupant(mob/living/occupant)
	if(isnull(occupant) || !(occupant in passengers))
		return
	if(!QDELETED(occupant))
		occupant.forceMove(get_turf(src))
	clear_occupant_references(occupant)

/obj/spacepod/force_eject_occupant(mob/target)
	eject_occupant(target)

/obj/spacepod/proc/eject_any_occupant(mob/user)
	var/mob/living/target = pilot
	if(isnull(target) && length(passengers))
		target = passengers[1]

	if(!istype(target) || QDELETED(target))
		return
	visible_message(
		span_warning("[user] пыта[PLUR_ET_YUT(user)]ся открыть дверь и вытащить [target] из [declent_ru(GENITIVE)]!"),
		span_warning("Вы видите, как [user] пыта[PLUR_ET_YUT(user)]ся открыть дверь!")
	)
	if(!do_after(user, POD_OCCUPANT_EJECT_DURATION, src))
		target.visible_message(
			span_warning("[user] не смог[PLUR_LI(user)] открыть дверь!"),
			span_warning("Вы не дали [user] проникнуть в [declent_ru(NOMINATIVE)]!")
		)
		return

	target.Knockdown(3 SECONDS)
	eject_occupant(target)
	target.visible_message(
		span_warning("[user] распахива[PLUR_ET_YUT(user)] дверь и доста[PLUR_YOT_YUT(user)] [target] из [declent_ru(GENITIVE)]!"),
		span_warning("Дверь распахивается, и вас выбрасывает на пол!")
	)

/obj/spacepod/proc/enter_pod(mob/user)
	if(!ishuman(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return FALSE

	if(!is_unlocked())
		balloon_alert(user, "двери заблокированы!")
		return FALSE

	if(get_dist(src, user) > 2)
		balloon_alert(user, "слишком далеко!")
		return FALSE

	var/has_nuke_auth_disk = user.get_type_in_all_contents(/obj/item/disk/nuclear)
	if(has_nuke_auth_disk)
		to_chat(user, span_danger(span_bold("Диск ядерной аутентификации блокирует двери! Похоже, он не хочет попасть в челнок.")))
		return FALSE

	if(user.has_buckled_mobs()) //mob attached to us
		to_chat(user, span_warning("[user] не поместится в [declent_ru(ACCUSATIVE)] из-за прикреплённых существ!"))
		return FALSE

	move_inside(user)
	return TRUE

/obj/spacepod/proc/move_inside(mob/living/user)
	if(!istype(user))
		log_debug("SHIT'S GONE WRONG WITH THE SPACEPOD [src] AT [x], [y], [z], AREA [get_area(src)], TURF [get_turf(src)]")
		return

	occupant_sanity_check()
	if(!has_free_pilot_seat() && !has_free_passenger_seat())
		balloon_alert(user, "нет места!")
		return

	visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] забираться в [declent_ru(ACCUSATIVE)]."))
	if(!do_after(user, POD_ENTER_DURATION, src))
		balloon_alert(user, "посадка отменена")
		return

	if(!has_free_pilot_seat() && !has_free_passenger_seat())
		to_chat(user, span_notice("Вы слишком медлили. В следующий раз будьте быстрее."))
		return

	add_occupant(user, as_pilot = has_free_pilot_seat())

/obj/spacepod/proc/occupant_sanity_check()
	for(var/i = length(passengers) to 1 step -1)
		if(i > length(passengers))
			continue
		var/mob/occupant = passengers[i]
		if(isnull(occupant) || (!QDELETED(occupant) && occupant.loc == src))
			continue
		log_debug("##SPACEPOD WARNING: OCCUPANT [occupant] ESCAPED, TURF [get_turf(src)] | AREA [get_area(src)] | COORDS [x], [y], [z]")
		clear_occupant_references(occupant)
	if(!isnull(pilot) && (QDELETED(pilot) || pilot.loc != src || !(pilot in passengers)))
		log_debug("##SPACEPOD WARNING: PILOT [pilot] ESCAPED, TURF [get_turf(src)] | AREA [get_area(src)] | COORDS [x], [y], [z]")
		clear_occupant_references(pilot)
	if(length(passengers) > max_passengers + 1) // pilot is a passenger too
		log_debug("##SPACEPOD WARNING: passengers EXCEED CAP: MAX passengers [max_passengers], passengers [english_list(passengers)], TURF [get_turf(src)] | AREA [get_area(src)] | COORDS [x], [y], [z]")
		while(length(passengers) > max_passengers + 1)
			eject_occupant(passengers[length(passengers)])

/obj/spacepod/proc/exit_pod(mob/user)
	if(user.stat != CONSCIOUS) // unconscious people can't let themselves out
		return

	occupant_sanity_check()

	if(HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		to_chat(user, span_notice("Вы пытаетесь выбраться из [declent_ru(GENITIVE)]. Это займет две минуты."))
		if(pilot && pilot != user)
			to_chat(pilot, span_warning("[user] пытается выбраться из [declent_ru(GENITIVE)]."))
		if(!do_after(user, 2 MINUTES, src))
			return

	eject_occupant(user)
	to_chat(user, span_notice("Вы выбрались из [declent_ru(GENITIVE)]."))

/// Ejects the pod pilot through the installed catapult module.
/obj/spacepod/proc/catapult_pilot(force = FALSE)
	var/obj/item/spacepod_module/catapult_module/catapult = systems?.get_misc_module(/obj/item/spacepod_module/catapult_module)
	if(isnull(catapult))
		return
	catapult.catapult_pilot(src, force)

// MARK: Attack procs
/obj/spacepod/proc/click_action(atom/target, mob/user, list/modifiers)
	var/list/weapons = systems.get_slot(SPACEPOD_MODULE_SLOT_WEAPON)
	if(!length(weapons))
		return FALSE // weapons not installed

	if(user != pilot)
		return FALSE // only pilot can fire from weapons

	var/obj/item/spacepod_module/weapon/weapon = weapons[1] // can fire only from first weapon
	if(!weapon.connection_power_net || !weapon.enable)
		return FALSE // weapon module offline

	var/datum/spacepod_weapon_slot/selected_gun = weapon.get_weapon_slot(LAZYACCESS(modifiers, RIGHT_CLICK) ? "secondary" : "primary")

	if(isnull(selected_gun) || isnull(selected_gun.weapon))
		return FALSE // selected gun not exists
	if(selected_gun.safety)
		if(COOLDOWN_FINISHED(src, weapon_balloon_cooldown))
			balloon_alert(user, "оружие на предохранителе!")
			COOLDOWN_START(src, weapon_balloon_cooldown, 1 SECONDS)
		return FALSE
	if(selected_gun.charging)
		if(COOLDOWN_FINISHED(src, weapon_balloon_cooldown))
			balloon_alert(user, "оружие заряжается!")
			COOLDOWN_START(src, weapon_balloon_cooldown, 1 SECONDS)
		return FALSE

	if(selected_gun.weapon.gun_on_cooldown(user))
		return FALSE

	selected_gun.set_fire_origin(src, weapon.next_fire_side)
	if(selected_gun.weapon.fast_fire(target, user))
		weapon.next_fire_side *= -1
	return TRUE

/obj/spacepod/proc/on_pilot_click(mob/living/source, atom/target, list/modifiers)
	SIGNAL_HANDLER
	if(!isturf(target) && !isturf(target.loc)) // Prevents inventory from being drilled
		return NONE
	INVOKE_ASYNC(src, PROC_REF(click_action), target, source, modifiers)
	return COMSIG_MOB_CANCEL_CLICKON

/// Return pixel offsets from the pod's current lower-left turf position
/// Side 1 - right, -1 - left
/obj/spacepod/proc/get_weapon_fire_pixel_offsets(side)
	var/center_x = round((bound_width - ICON_SIZE_X) / 2)
	var/center_y = round((bound_height - ICON_SIZE_Y) / 2)
	var/pod_offset_x = get_pod_pixel_offset_x()
	var/pod_offset_y = get_pod_pixel_offset_y()

	var/right_x = cos(rotation_angle)
	var/right_y = -sin(rotation_angle)
	return list(
		center_x + round(right_x * side * POD_WEAPON_WING_OFFSET) + pod_offset_x,
		center_y + round(right_y * side * POD_WEAPON_WING_OFFSET) + pod_offset_y,
	)


// MARK: emp act
/obj/spacepod/emp_act(severity, pre_calculated_protection = null)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	SEND_SIGNAL(src, COMSIG_SPACEPOD_EMP, severity)


// MARK: Damage
/obj/spacepod/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)
	if(damage_type != BRUTE && damage_type != BURN)
		// ignore other damage types, only brute or burn
		return ..(0, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)

	// damage modules, and return remaining damage to frame
	damage_amount = systems.damage_modules(damage_amount)
	. = ..(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)

/obj/spacepod/obj_destruction(damage_flag)
	stop_spacepod_movement()
	SEND_SIGNAL(src, COMSIG_SPACEPOD_DESTRUCTION)
	var/turf/location = get_turf(src)
	var/list/true_contents = list()
	for(var/obj/item/stored_item in contents)
		if(stored_item == cargo_hold)
			continue
		true_contents += stored_item
	if(!isnull(cargo_hold))
		for(var/obj/item/cargo_item in cargo_hold.contents)
			true_contents += cargo_item
	for(var/obj/item/item as anything in true_contents)
		REMOVE_TRAIT(item, TRAIT_SPACEPOD_INTERNAL, INNATE_TRAIT)
		item.forceMove(location)
		item.random_throw(range_low = 1)
		if(istype(item, /obj/item/spacepod_module))
			var/obj/item/spacepod_module/module = item
			module.deal_damage(rand(5, 100))
			systems.remove_module(src, module)
	. = ..()
	explosion(location, devastation_range = 0, heavy_impact_range = 1, light_impact_range = 2, cause = "Spacepod destroy")


// MARK: Environment
/obj/spacepod/return_obj_air()
	RETURN_TYPE(/datum/gas_mixture)
	var/obj/item/spacepod_module/life_support/life_supports = systems.get_misc_module(/obj/item/spacepod_module/life_support)
	if(life_supports && life_supports.enable)
		return cabin_air
	return null

/obj/spacepod/proc/play_sound_to_riders(mysound)
	for(var/mob/occupant as anything in passengers)
		SEND_SOUND(occupant, sound(mysound, volume = 50))

/obj/spacepod/proc/message_to_riders(mymessage)
	for(var/mob/occupant as anything in passengers)
		to_chat(occupant, mymessage)

/obj/spacepod/hear_talk(mob/user, list/message_pieces)
	cargo_hold?.hear_talk(user, message_pieces)
	transmit_occupant_radio(user, message_pieces)
	..()

/obj/spacepod/proc/transmit_occupant_radio(mob/user, list/message_pieces)
	if(!(user in passengers))
		return

	var/list/transmitted_channels = list()
	for(var/obj/item/radio/radio as anything in user.get_all_contents_type(/obj/item/radio))
		if(!radio.get_broadcasting() || (radio.get_frequency() in transmitted_channels))
			continue
		if(radio.talk_into(user, message_pieces))
			transmitted_channels += radio.get_frequency()

/obj/spacepod/hear_message(mob/user, msg)
	cargo_hold?.hear_message(user, msg)
	..()


// MARK: Movement
// it looks really good with default Process_Spacemove and newtonian movement actually, should make a button to turn it on/off
/obj/spacepod/Process_Spacemove(movement_dir = NONE, continuous_move = FALSE)
	return TRUE	// obviously

/obj/spacepod/relaymove(mob/user, direction)
	if(!pilot || QDELETED(pilot) || user != pilot)
		return FALSE
	if(!direction)
		stop_spacepod_thrust()
		return FALSE

	if(direction & (UP|DOWN))
		if(!COOLDOWN_FINISHED(src, spacepod_zmove_cooldown))
			return FALSE
		COOLDOWN_START(src, spacepod_zmove_cooldown, POD_ZMOVE_COOLDOWN)
		var/thrust = systems?.get_total_thrust(!no_gravity(loc)) || 0
		if(thrust <= 0)
			return FALSE
		stop_spacepod_movement()
		. = zMove(direction)
		if(.)
			pilot.update_z(z) // after we moved
		return .

	var/thrust = systems?.get_total_thrust(!no_gravity(loc)) || 0
	if(thrust <= 0)
		return FALSE

	if(input_dir != direction)
		input_dir = direction
		blocked_dirs = NONE
		blocked_until = 0
	last_input_time = world.time
	if(!active_moving)
		active_moving = TRUE
		refresh_spacepod_ticker()
	return TRUE

/// Stops thrust input while preserving coasting inertia.
/obj/spacepod/proc/stop_spacepod_thrust()
	active_moving = FALSE
	input_dir = NONE
	last_input_time = 0
	blocked_dirs = NONE
	blocked_until = 0
	refresh_spacepod_ticker()

/// Stops thrust input and clears all velocity.
/obj/spacepod/proc/stop_spacepod_movement()
	stop_spacepod_thrust()
	velocity = vector(0, 0)
	refresh_spacepod_ticker()

/// Converts held rotation keys into -1 (Q, counterclockwise), +1 (E, clockwise) or 0.
/obj/spacepod/proc/get_rotation_input_from_keys(list/keys)
	if(!keys || !length(keys))
		return 0
	var/left = keys[POD_ROTATE_LEFT_KEY] != null
	var/right = keys[POD_ROTATE_RIGHT_KEY] != null
	if(left && right)
		return 0
	return right - left

/// Whether the pilot is conscious, inside the pod and still listed as an occupant.
/obj/spacepod/proc/is_pilot_valid()
	if(!pilot || QDELETED(pilot))
		return FALSE
	return pilot.stat == CONSCIOUS && !pilot.incapacitated && pilot.loc == src && (pilot in passengers)

/// Returns the pilot's current hull rotation input: -1 for Q, +1 for E, 0 for none/both.
/obj/spacepod/proc/get_rotation_input()
	if(!is_pilot_valid() || !systems?.can_maneuver())
		return 0
	var/list/keys = pilot.client?.keys_held
	if(!keys)
		return 0
	return get_rotation_input_from_keys(keys)

/// Whether the pilot holds either rotation key, including when Q and E cancel each other.
/obj/spacepod/proc/is_holding_rotation_key()
	if(!is_pilot_valid() || !systems?.can_maneuver())
		return FALSE
	var/list/keys = pilot.client?.keys_held
	if(!keys)
		return FALSE
	return keys[POD_ROTATE_LEFT_KEY] != null || keys[POD_ROTATE_RIGHT_KEY] != null

/// Whether any pod engine still needs per-tick RPM updates.
/obj/spacepod/proc/needs_rpm_tick()
	if(!systems)
		return FALSE
	for(var/obj/item/spacepod_module/fuel_tank/engine/engine as anything in systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
		if(engine.needs_rpm_tick())
			return TRUE
	return FALSE

/// Whether the pod should stay in SSspacepods.active_pods for movement, rotation, inertia or engine RPM ticks.
/obj/spacepod/proc/should_tick_spacepod()
	var/velocity_speed = velocity ? velocity.size : 0
	return active_moving || get_rotation_input() || is_holding_rotation_key() || velocity_speed > POD_VELOCITY_STOP_EPSILON || needs_rpm_tick()

/// Adds or removes the pod from SSspacepods.active_pods according to its current activity.
/obj/spacepod/proc/refresh_spacepod_ticker()
	if(!SSspacepods)
		return
	if(destroying || QDELETED(src) || !should_tick_spacepod())
		remove_from_spacepod_ticker()
		return
	SSspacepods.active_pods[src] = TRUE

/// Removes the pod from SSspacepods.active_pods unconditionally.
/obj/spacepod/proc/remove_from_spacepod_ticker()
	if(SSspacepods)
		SSspacepods.active_pods -= src

/// Returns the current speed in pixels per tick for the given total engine thrust.
/obj/spacepod/proc/get_current_speed_px_per_tick(thrust)
	if(thrust <= 0)
		return 0
	var/mass = systems ? systems.get_total_mass() : POD_FRAME_MASS
	var/raw_delay = pod_speed_coeff * mass / thrust
	var/speed = POD_MOVE_MAX_SPEED_PX / max(raw_delay, 1)
	return clamp(speed, POD_MOVE_MIN_SPEED_PX, POD_MOVE_MAX_SPEED_PX)

/// Returns how long one tile takes at this speed in world.time units.
/obj/spacepod/proc/get_tile_move_delay(speed)
	if(speed <= 0)
		return 0
	return ICON_SIZE_X / speed * world.tick_lag

/// Advances inertia, local thrust, hull rotation and engine RPM ticks. Called by SSspacepods.
/obj/spacepod/proc/spacepod_step(ticks = 1)
	if(QDELETED(src))
		remove_from_spacepod_ticker()
		return
	if(ticks <= 0)
		return
	occupant_sanity_check()

	if(!velocity)
		velocity = vector(0, 0)
	var/seconds_per_tick = ticks * world.tick_lag / (1 SECONDS)
	var/pilot_valid = is_pilot_valid()
	var/rotation_updated = FALSE
	var/thrust_applied = FALSE

	if(!pilot_valid || !isturf(loc))
		stop_spacepod_movement()
	else
		var/yaw = get_rotation_input()
		if(yaw && systems?.can_maneuver())
			rotation_angle += yaw * POD_ROTATION_SPEED * seconds_per_tick
			rotation_updated = TRUE

		var/thrust = systems?.get_total_thrust(!no_gravity(loc)) || 0
		var/input_fresh = active_moving && input_dir && (world.time - last_input_time <= POD_INPUT_TIMEOUT_TICKS * world.tick_lag)
		if(active_moving && !input_fresh)
			stop_spacepod_thrust()
		if(input_fresh)
			if(thrust <= 0)
				stop_spacepod_thrust()
			else
				var/fwd = ((input_dir & NORTH) ? 1 : 0) - ((input_dir & SOUTH) ? 1 : 0)
				var/rgt = ((input_dir & EAST) ? 1 : 0) - ((input_dir & WEST) ? 1 : 0)
				if(fwd || rgt)
					if(fwd && rgt)
						fwd *= 1 / SQRT_2
						rgt *= 1 / SQRT_2
					var/target_px_s = get_current_speed_px_per_tick(thrust) * (1 SECONDS) / world.tick_lag
					if(target_px_s > 0)
						var/rot_sin = sin(rotation_angle)
						var/rot_cos = cos(rotation_angle)
						var/accel_x = fwd * rot_sin + rgt * rot_cos
						var/accel_y = fwd * rot_cos - rgt * rot_sin
						if(accel_x || accel_y)
							var/old_speed = velocity.size
							velocity += vector(accel_x, accel_y) * ((target_px_s / POD_ACCELERATION_TIME) * seconds_per_tick)
							var/limit = max(old_speed, target_px_s)
							var/new_speed = velocity.size
							if(new_speed > limit && new_speed > 0)
								velocity = velocity * (limit / new_speed)
							thrust_applied = TRUE

	var/turf/old_turf = loc
	var/start_pos_x = pos_x
	var/start_pos_y = pos_y
	var/requested_x = velocity.x * seconds_per_tick
	var/requested_y = velocity.y * seconds_per_tick
	var/requested_distance = sqrt(requested_x * requested_x + requested_y * requested_y)

	if(pilot_valid && isturf(loc) && requested_distance > 0)
		var/retry_delay = get_tile_move_delay(max(velocity.size * seconds_per_tick, POD_MOVE_MIN_SPEED_PX))
		var/unit_x = requested_x / requested_distance
		var/unit_y = requested_y / requested_distance
		var/remaining = requested_distance
		var/max_substep = ICON_SIZE_X / 2
		while(remaining > 0)
			var/chunk = min(remaining, max_substep)
			if(!move_pixel_chunk(unit_x * chunk, unit_y * chunk, retry_delay))
				break
			remaining -= chunk
			if(QDELETED(src))
				remove_from_spacepod_ticker()
				return
		if(QDELETED(src))
			remove_from_spacepod_ticker()
			return

	var/moved_x = pos_x - start_pos_x
	var/moved_y = pos_y - start_pos_y

	if(requested_x && (sign(moved_x) != sign(requested_x) || abs(moved_x) + POD_TILE_BOUNDARY_EPSILON < abs(requested_x)))
		velocity = vector(0, velocity.y)
	if(requested_y && (sign(moved_y) != sign(requested_y) || abs(moved_y) + POD_TILE_BOUNDARY_EPSILON < abs(requested_y)))
		velocity = vector(velocity.x, 0)
	if(velocity.size <= POD_VELOCITY_STOP_EPSILON)
		velocity = vector(0, 0)

	var/thrusting = thrust_applied && (moved_x || moved_y)
	if(moved_x || moved_y)
		distance_since_signal += sqrt(moved_x * moved_x + moved_y * moved_y)
		while(distance_since_signal >= ICON_SIZE_X)
			distance_since_signal -= ICON_SIZE_X
			on_pod_moved()
	if(moved_x || moved_y || rotation_updated)
		update_pod_visuals(old_turf, FALSE, rotation_updated)

	if(systems)
		for(var/obj/item/spacepod_module/fuel_tank/engine/engine as anything in systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
			engine.process_rpm_tick(seconds_per_tick, thrusting)
	refresh_spacepod_ticker()

/// Moves the absolute pixel position by one substep and crosses tile borders through Move().
/obj/spacepod/proc/move_pixel_chunk(delta_x, delta_y, retry_delay)
	var/old_pos_x = pos_x
	var/old_pos_y = pos_y
	// The native diagonal Move() checks the vertical axis first.
	if(delta_y)
		var/cardinal = delta_y > 0 ? NORTH : SOUTH
		pos_y = move_box_axis(pos_y + delta_y, TRUE, cardinal, retry_delay)
	if(delta_x)
		var/cardinal = delta_x > 0 ? EAST : WEST
		pos_x = move_box_axis(pos_x + delta_x, FALSE, cardinal, retry_delay)
	return pos_x != old_pos_x || pos_y != old_pos_y

/// Moves the box along one axis and returns the accepted absolute pixel coordinate.
/obj/spacepod/proc/move_box_axis(candidate_pos, is_vertical, cardinal, retry_delay)
	var/current_pos = is_vertical ? pos_y : pos_x
	var/box_x = is_vertical ? pos_x : candidate_pos
	var/box_y = is_vertical ? candidate_pos : pos_y
	var/list/blocker_info = get_move_blocker(box_x, box_y)
	if(blocker_info)
		var/blocked_coord = is_vertical ? blocker_info[3] : blocker_info[2]
		var/clamp_limit = get_box_clamp_limit(cardinal, blocked_coord, is_vertical)
		var/clamped_pos
		if(cardinal == EAST || cardinal == NORTH)
			clamped_pos = min(candidate_pos, clamp_limit)
			if(clamped_pos < current_pos)
				clamped_pos = current_pos
		else
			clamped_pos = max(candidate_pos, clamp_limit)
			if(clamped_pos > current_pos)
				clamped_pos = current_pos
		var/tile_size = is_vertical ? ICON_SIZE_Y : ICON_SIZE_X
		var/current_coord = is_vertical ? y : x
		if(floor(clamped_pos / tile_size) + 1 != current_coord && !try_cross_tile(cardinal))
			clamped_pos = clamp_pos_inside_current_tile(cardinal, clamped_pos, current_pos, tile_size, current_coord)
		handle_box_blocked(blocker_info[1], cardinal, retry_delay)
		return clamped_pos

	blocked_dirs &= ~cardinal
	if(!blocked_dirs)
		blocked_until = 0

	var/tile_size = is_vertical ? ICON_SIZE_Y : ICON_SIZE_X
	var/desired_coord = floor(candidate_pos / tile_size) + 1
	var/current_coord = is_vertical ? y : x
	if(desired_coord == current_coord)
		return candidate_pos
	if(try_cross_tile(cardinal))
		return candidate_pos

	blocked_dirs |= cardinal
	blocked_until = world.time + retry_delay
	return current_pos

/// Crosses the pod's lower-left turf in the given cardinal direction through Move().
/obj/spacepod/proc/try_cross_tile(cardinal)
	var/turf/next_turf = get_step(src, cardinal)
	if(!next_turf)
		return FALSE
	self_tile_move = TRUE
	. = Move(next_turf, cardinal)
	self_tile_move = FALSE

/// Clamps a coordinate inside the pod's current tile along one axis.
/obj/spacepod/proc/clamp_pos_inside_current_tile(cardinal, clamped_pos, current_pos, tile_size, current_coord)
	if(cardinal == EAST || cardinal == NORTH)
		var/limit = current_coord * tile_size - POD_TILE_BOUNDARY_EPSILON
		if(limit < current_pos)
			limit = current_pos
		return min(clamped_pos, limit)
	var/limit = (current_coord - 1) * tile_size
	if(limit > current_pos)
		limit = current_pos
	return max(clamped_pos, limit)

/// Returns the first blocker of the pod's box at the candidate position as list(blocker, tile_x, tile_y), or null.
/obj/spacepod/proc/get_move_blocker(candidate_x, candidate_y)
	var/cur_min_x = floor(pos_x / ICON_SIZE_X) + 1
	var/cur_max_x = floor((pos_x + bound_width - POD_TILE_BOUNDARY_EPSILON) / ICON_SIZE_X) + 1
	var/cur_min_y = floor(pos_y / ICON_SIZE_Y) + 1
	var/cur_max_y = floor((pos_y + bound_height - POD_TILE_BOUNDARY_EPSILON) / ICON_SIZE_Y) + 1
	var/new_min_x = floor(candidate_x / ICON_SIZE_X) + 1
	var/new_max_x = floor((candidate_x + bound_width - POD_TILE_BOUNDARY_EPSILON) / ICON_SIZE_X) + 1
	var/new_min_y = floor(candidate_y / ICON_SIZE_Y) + 1
	var/new_max_y = floor((candidate_y + bound_height - POD_TILE_BOUNDARY_EPSILON) / ICON_SIZE_Y) + 1

	for(var/tile_x in new_min_x to new_max_x)
		for(var/tile_y in new_min_y to new_max_y)
			if(tile_x >= cur_min_x && tile_x <= cur_max_x && tile_y >= cur_min_y && tile_y <= cur_max_y)
				continue
			var/turf/tile = locate(tile_x, tile_y, z)
			if(!tile)
				return list(null, tile_x, tile_y)
			var/border_dir = get_dir(tile, src)
			if(!tile.CanPass(src, border_dir))
				return list(tile, tile_x, tile_y)
			for(var/atom/movable/obstacle as anything in tile)
				if(obstacle == src || obstacle == loc)
					continue
				if(!obstacle.CanPass(src, border_dir))
					return list(obstacle, tile_x, tile_y)
	return null

/// Returns the coordinate limit keeping the pod's box outside a blocked tile.
/obj/spacepod/proc/get_box_clamp_limit(cardinal, blocked_coord, is_vertical)
	var/tile_size = is_vertical ? ICON_SIZE_Y : ICON_SIZE_X
	var/box_size = is_vertical ? bound_height : bound_width
	if(cardinal == EAST || cardinal == NORTH)
		return (blocked_coord - 1) * tile_size - box_size
	return blocked_coord * tile_size

/// Records a blocked axis and bumps the blocker at most once per retry delay.
/obj/spacepod/proc/handle_box_blocked(atom/blocker, cardinal, retry_delay)
	var/was_blocked = blocked_dirs & cardinal
	if(!was_blocked || blocked_until <= world.time)
		if(isatom(blocker))
			Bump(blocker)
		blocked_until = world.time + retry_delay
	blocked_dirs |= cardinal

/obj/spacepod/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(self_tile_move)
		return
	stop_spacepod_movement()
	distance_since_signal = 0
	sync_position_from_loc()
	update_pod_pixel_position(null, TRUE)

/obj/spacepod/setLoc(turf/destination, force_update = FALSE)
	. = ..()
	if(self_tile_move)
		return
	stop_spacepod_movement()
	distance_since_signal = 0
	sync_position_from_loc()
	update_pod_pixel_position(null, TRUE)

/// Recalculates the absolute pixel position from the current turf and pixel offsets.
/obj/spacepod/proc/sync_position_from_loc()
	if(!isturf(loc))
		pos_x = 0
		pos_y = 0
		return
	pos_x = (x - 1) * ICON_SIZE_X + pixel_x
	pos_y = (y - 1) * ICON_SIZE_Y + pixel_y

/// Returns the pod's rendered pixel offset from its lower-left turf corner.
/obj/spacepod/proc/get_pod_pixel_offset_x()
	if(!isturf(loc))
		return pixel_x
	return floor(pos_x) - (x - 1) * ICON_SIZE_X

/// Returns the pod's rendered pixel offset from its lower-left turf corner.
/obj/spacepod/proc/get_pod_pixel_offset_y()
	if(!isturf(loc))
		return pixel_y
	return floor(pos_y) - (y - 1) * ICON_SIZE_Y

/// Updates the pod sprite position, cardinal frame and residual hull rotation transform.
/obj/spacepod/proc/update_pod_visuals(atom/old_turf, instant = FALSE, rotation_updated = FALSE)
	if(!isturf(loc))
		return
	var/new_px = floor(pos_x) - (x - 1) * ICON_SIZE_X
	var/new_py = floor(pos_y) - (y - 1) * ICON_SIZE_Y
	var/new_dir = angle2dir_cardinal(rotation_angle)
	var/frame_changed = dir != new_dir
	if(frame_changed)
		setDir(new_dir)
	var/residual_angle = closer_angle_difference(dir2angle(dir) || 0, rotation_angle)
	var/matrix/new_transform = matrix()
	new_transform.Turn(residual_angle)
	if(instant)
		pixel_x = new_px
		pixel_y = new_py
		transform = new_transform
		sync_occupant_cameras(new_px, new_py, TRUE)
		return
	var/position_changed = FALSE
	if(old_turf && isturf(old_turf) && loc != old_turf)
		var/shift_x = (x - old_turf.x) * ICON_SIZE_X
		var/shift_y = (y - old_turf.y) * ICON_SIZE_Y
		pixel_x -= shift_x
		pixel_y -= shift_y
		shift_occupant_cameras(shift_x, shift_y)
		position_changed = TRUE
	if(!position_changed && new_px == pixel_x && new_py == pixel_y && !rotation_updated && !frame_changed)
		return
	if(frame_changed)
		transform = new_transform
	animate(src, pixel_x = new_px, pixel_y = new_py, transform = new_transform, time = world.tick_lag, flags = ANIMATION_END_NOW)
	sync_occupant_cameras(new_px, new_py, FALSE)

/// Backwards-compatible wrapper for updating the pod's pixel position.
/obj/spacepod/proc/update_pod_pixel_position(atom/old_turf, instant = FALSE)
	update_pod_visuals(old_turf, instant)

/// Compensates occupant view offsets when the pod's loc changes so the camera does not jump a tile.
/obj/spacepod/proc/shift_occupant_cameras(shift_x, shift_y)
	for(var/mob/living/occupant as anything in passengers)
		if(QDELETED(occupant))
			continue
		var/client/occ_client = occupant.client
		if(!occ_client || QDELETED(occ_client))
			continue
		if(!occupant_camera_bases[occupant])
			occupant_camera_bases[occupant] = list(occ_client.pixel_x, occ_client.pixel_y)
		occ_client.pixel_x -= shift_x
		occ_client.pixel_y -= shift_y

/// Moves occupant client pixel offsets to follow the pod's current pixel offset.
/obj/spacepod/proc/sync_occupant_cameras(render_px, render_py, instant = FALSE)
	for(var/mob/living/occupant as anything in passengers)
		if(QDELETED(occupant))
			continue
		var/client/occ_client = occupant.client
		if(!occ_client || QDELETED(occ_client))
			continue
		var/list/base = occupant_camera_bases[occupant]
		if(!base)
			base = list(occ_client.pixel_x, occ_client.pixel_y)
			occupant_camera_bases[occupant] = base
		if(instant)
			occ_client.pixel_x = base[1] + render_px
			occ_client.pixel_y = base[2] + render_py
		else
			animate(occ_client, pixel_x = base[1] + render_px, pixel_y = base[2] + render_py, time = world.tick_lag, flags = ANIMATION_END_NOW)

/// Restores an occupant's client pixel offsets and forgets the saved values.
/obj/spacepod/proc/clear_occupant_camera(mob/living/occupant)
	if(!occupant)
		return
	var/list/base = occupant_camera_bases[occupant]
	occupant_camera_bases -= occupant
	if(!base || QDELETED(occupant))
		return
	var/client/occ_client = occupant.client
	if(!occ_client || QDELETED(occ_client))
		return
	occ_client.pixel_x = base[1]
	occ_client.pixel_y = base[2]

/obj/spacepod/proc/on_pod_moved()
	SEND_SIGNAL(src, COMSIG_SPACEPOD_MOVED)

/obj/spacepod/Bump(atom/bumped_atom)
	. = ..()
	if(.)
		return .
	var/target_dir = get_dir(get_turf(src), bumped_atom)
	if(isobj(bumped_atom))
		var/obj/bumped_object = bumped_atom
		if(!bumped_object.anchored)
			step(bumped_atom, target_dir)
	else if(ismob(bumped_atom))
		var/target_turf = get_distant_turf(get_turf(src), target_dir, 3)
		var/mob/bumped_mob = bumped_atom
		if(!bumped_mob.throw_at(target_turf, 2, 3, src, TRUE, 7))
			step(bumped_mob, target_dir)
		else
			playsound(src, SFX_SWING_HIT, 50, FALSE)
	return .


// MARK: Misc actions
/obj/spacepod/proc/toggle_doors(mob/user)
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(user != pilot)
		to_chat(user, span_notice("Вы не можете дотянуться до штурвала."))
		return
	for(var/obj/machinery/door/poddoor/multi_tile/poddoor in orange(3, src))
		for(var/mob/living/carbon/human/occupant as anything in passengers)
			if(!poddoor.check_access(occupant.get_active_hand()) && !poddoor.check_access(occupant.wear_id))
				continue
			if(poddoor.density)
				poddoor.open()
			else
				poddoor.close()
			return TRUE

		balloon_alert(user, "нет доступа!")
		return

	to_chat(user, span_warning("Рядом нет шлюзов."))

/obj/spacepod/proc/check_seat(mob/user)
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	to_chat(user, span_notice("Вы начинаете искать потерянные вещи под сиденьем."))
	if(!do_after(user, 4 SECONDS, src))
		to_chat(user, span_notice("Вы решаете не обыскивать [declent_ru(ACCUSATIVE)]."))
		return

	var/list/true_contents = list()
	for(var/obj/item/item in contents)
		if(HAS_TRAIT(item, TRAIT_SPACEPOD_INTERNAL))
			continue
		true_contents += item
	if(!length(true_contents))
		to_chat(user, span_notice("Вы не нашли ничего ценного."))
		balloon_alert(user, "пусто!")
		return
	var/obj/item/found_item = pick(true_contents)
	if(!user.put_in_any_hand_if_possible(found_item))
		to_chat(user, span_notice("Вы заметили что-то блестящее, но не можете достать!"))
		return
	contents -= found_item
	to_chat(user, span_notice("Вы находите [found_item.declent_ru(ACCUSATIVE)] [pick("под сиденьем", "под консолью", "в техническом отсеке")]!"))

/obj/spacepod/proc/toggle_lights(mob/user)
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return

	if(user != pilot)
		to_chat(user, span_notice("Вы не можете дотянуться до штурвала."))
		return

	lights = !lights

	if(lights)
		set_light(lights_power, l_on = TRUE)
	else
		set_light_on(FALSE)

	visible_message("Прожекторы [lights ? "включены" : "выключены"].")

/obj/spacepod/attack_ghost(mob/dead/observer/user)
	control_panels.ui_interact(user)
	return TRUE


// MARK: Actions
/obj/spacepod/proc/grant_pilot_actions(mob/living/user)
	eject_action.Grant(user, src)
	panel_action.Grant(user, src)
	misc_action.Grant(user, src)
	RegisterSignal(user, COMSIG_MOB_CLICKON, PROC_REF(on_pilot_click))
	RegisterSignal(user, COMSIG_MOB_KEYDOWN, PROC_REF(on_pilot_keydown))

/obj/spacepod/proc/remove_pilot_actions(mob/living/user)
	UnregisterSignal(user, list(COMSIG_MOB_CLICKON, COMSIG_MOB_KEYDOWN))
	eject_action.Remove(user)
	panel_action.Remove(user)
	misc_action.Remove(user)

/// Refreshes the movement ticker when the pilot presses a rotation key.
/obj/spacepod/proc/on_pilot_keydown(datum/source, key, client/pilot_client, full_key)
	SIGNAL_HANDLER
	if(key != POD_ROTATE_LEFT_KEY && key != POD_ROTATE_RIGHT_KEY)
		return
	if(source != pilot || !is_pilot_valid() || !systems?.can_maneuver())
		return
	refresh_spacepod_ticker()

/obj/spacepod/proc/grant_passenger_actions(mob/living/user)
	var/list/actions = list()
	var/datum/action/innate/pod/pod_eject/passenger_eject_action = new
	passenger_eject_action.Grant(user, src)
	actions += passenger_eject_action
	var/datum/action/innate/pod/pod_panel/passenger_panel_action = new
	passenger_panel_action.Grant(user, src)
	actions += passenger_panel_action
	passengers_actions[user] = actions

/obj/spacepod/proc/remove_passenger_actions(mob/living/user)
	var/list/actions = passengers_actions[user]
	if(!actions)
		return
	for(var/datum/action/passenger_action as anything in actions)
		passenger_action.Remove(user)
	passengers_actions -= user
