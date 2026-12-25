// MARK: Tripwire map spawner

/**
 * Creates a complete tripwire trap between two turfs and optionally attaches a payload.
 *
 * Arguments:
 * * start_turf - Turf where the primary tripwire base and payload are placed.
 * * wire_dir - Cardinal direction the wire extends toward from start_turf.
 * * tripwire_length - Total wire length in turfs, including both bases (minimum 1).
 * * base_type - Typepath of the tripwire base to spawn.
 * * wire_color - Color applied to the spawned wire segments.
 * * preset_payload_type - Optional item typepath spawned and attached if no valid item is already on start_turf.
 * * check_obstacles - If TRUE, stops extending the wire when encountering a dense turf.
 */
/proc/create_tripwire_trap(turf/start_turf, wire_dir = SOUTH, tripwire_length = 3, base_type = /obj/item/tripwire, wire_color = COLOR_RED, preset_payload_type = null, check_obstacles = TRUE)
	if(!start_turf)
		return

	var/actual_length = max(1, tripwire_length)
	var/steps = actual_length - 1
	var/turf/end_turf = start_turf

	if(steps > 0)
		var/turf/iter_turf = start_turf
		for(var/i in 1 to steps)
			var/turf/next_turf = get_step(iter_turf, wire_dir)
			if(!next_turf)
				break
			if(check_obstacles && next_turf.density)
				break
			iter_turf = next_turf
		end_turf = iter_turf

	var/obj/item/payload = null
	for(var/obj/item/candidate in start_turf.contents)
		if(HAS_TRAIT(candidate, TRAIT_CAN_ATTACH_TO_TRIPWIRE))
			payload = candidate
			break

	var/spawned_new = FALSE
	if(!payload && ispath(preset_payload_type, /obj/item))
		payload = new preset_payload_type(start_turf)
		spawned_new = TRUE

	// wall_dir points into the supporting wall, so the starting base faces away from the wire direction.
	var/obj/item/tripwire/first_base = new base_type(start_turf)
	first_base.anchor_to_direction(turn(wire_dir, 180))

	var/obj/item/tripwire/second_base = new base_type(end_turf)
	second_base.anchor_to_direction(wire_dir)

	if(payload && !first_base.attach_payload_direct(payload) && spawned_new)
		qdel(payload)

	first_base.connect_to(second_base, null, wire_color)

/obj/effect/spawner/tripwire
	name = "tripwire spawner"
	icon = 'icons/obj/tripwire.dmi'
	icon_state = "tripwire_spawner"

	/// Total wire length in turfs, including both anchor turfs (minimum 1).
	var/tripwire_length = 3
	/// Typepath of the tripwire base spawned by this spawner.
	var/base_type = /obj/item/tripwire
	/// Color applied to the spawned wire segments.
	var/wire_color = COLOR_RED
	/// Fallback payload path if no valid item is placed on the spawner's turf in the map editor.
	var/preset_payload_type = null
	/// Stop extending the wire if a dense turf is encountered (prevents wiring through walls/rock on Lavaland).
	var/check_obstacles = TRUE

/obj/effect/spawner/tripwire/Initialize(mapload)
	. = ..()
	// Defer spawning until LateInitialize so map-placed payloads on the same turf finish initializing first.
	return INITIALIZE_HINT_LATELOAD

/obj/effect/spawner/tripwire/LateInitialize()
	create_tripwire_trap(
		start_turf = get_turf(src),
		wire_dir = dir,
		tripwire_length = tripwire_length,
		base_type = base_type,
		wire_color = wire_color,
		preset_payload_type = preset_payload_type,
		check_obstacles = check_obstacles,
	)
	qdel(src)

// MARK: Premaded tripwires
/obj/effect/spawner/tripwire/lavaland
	name = "lavaland tripwire spawner"
	icon_state = "tripwire_spawner_wood"
	base_type = /obj/item/tripwire/wood
	wire_color = COLOR_DARK_MODERATE_ORANGE
	/// Minimum randomized wire length in turfs.
	var/min_length = 1
	/// Maximum randomized wire length in turfs.
	var/max_length = 3
	/// If TRUE, tests cardinal directions in random order instead of using the spawner's fixed dir.
	var/randomize_dir = TRUE
	/// Weighted pool of payloads used if no item is placed on the turf and preset_payload_type is null.
	var/static/list/random_payload_pool = list(
		/obj/item/grenade/flashbang = 25,
		/obj/item/grenade/smokebomb = 25,
		/obj/item/lavaland_fish/deep_water/sulfuric_tramp = 15,
		/obj/item/flash = 10,
		/obj/item/camera = 5,
		/obj/item/grenade/iedcasing/filled = 20,
		/obj/item/grenade/chem_grenade/napalm_trap = 15,
	)

/**
 * Checks whether a straight line of turfs from src is free of dense turfs and dense objects.
 *
 * Arguments:
 * * check_dir - Cardinal direction to check.
 * * target_length - Total length in turfs to validate, including the starting turf.
 *
 * Returns TRUE if the entire path is unobstructed, FALSE otherwise.
 */
/obj/effect/spawner/tripwire/lavaland/proc/is_dir_clear(check_dir, target_length)
	var/turf/iter_turf = get_turf(src)
	if(!iter_turf)
		return FALSE

	var/steps = max(1, target_length) - 1
	for(var/i in 0 to steps)
		if(!iter_turf || iter_turf.density)
			return FALSE
		for(var/atom/movable/obstacle in iter_turf.contents)
			if(obstacle.density && obstacle != src)
				return FALSE
		if(i < steps)
			iter_turf = get_step(iter_turf, check_dir)

	return TRUE

/obj/effect/spawner/tripwire/lavaland/LateInitialize()
	var/turf/start_turf = get_turf(src)
	if(!start_turf)
		qdel(src)
		return

	var/rock_neighbors = 0
	for(var/cardinal_dir in GLOB.cardinal)
		var/turf/neighbor = get_step(start_turf, cardinal_dir)
		if(!neighbor || ismineralturf(neighbor))
			rock_neighbors++

	// If wedged into a mountain or wall notch, seal the 1x1 turf back into volcanic rock.
	if(rock_neighbors >= 2)
		if(istype(start_turf, /turf/simulated/floor/plating/asteroid/basalt))
			start_turf.ChangeTurf(/turf/simulated/mineral/random/volcanic)
		qdel(src)
		return

	var/actual_length = (min_length && max_length) ? rand(min_length, max_length) : tripwire_length
	var/chosen_dir = null
	var/list/dirs_to_try = randomize_dir ? shuffle(GLOB.cardinal.Copy()) : list(dir)
	for(var/candidate_dir in dirs_to_try)
		if(is_dir_clear(candidate_dir, actual_length))
			chosen_dir = candidate_dir
			break

	if(!chosen_dir)
		qdel(src)
		return

	var/chosen_payload = preset_payload_type
	if(!chosen_payload && length(random_payload_pool))
		chosen_payload = pickweight(random_payload_pool)

	create_tripwire_trap(
		start_turf = start_turf,
		wire_dir = chosen_dir,
		tripwire_length = actual_length,
		base_type = base_type,
		wire_color = wire_color,
		preset_payload_type = chosen_payload,
		check_obstacles = check_obstacles,
	)
	qdel(src)

// MARK: Admin tripwire verb
ADMIN_VERB(spawn_tripwire_trap, R_EVENT, "Создать растяжку", "Создать настроенную растяжку на текущем тайле.", ADMIN_CATEGORY_EVENTS)
	var/turf/target_turf = get_turf(user.mob)
	if(!target_turf)
		return

	var/list/dirs = list(
		"Север (North)" = NORTH,
		"Юг (South)" = SOUTH,
		"Восток (East)" = EAST,
		"Запад (West)" = WEST,
	)
	var/chosen_dir_name = tgui_input_list(user, "Направление растяжки:", "Создание растяжки", dirs)
	if(!chosen_dir_name)
		return

	var/chosen_length = tgui_input_number(user, "Длина провода в тайлах (включая стартовый):", "Создание растяжки", default = 3, max_value = 15, min_value = 1)
	if(!chosen_length)
		return

	var/list/bases = list()
	for(var/obj/item/tripwire/base_path as anything in typesof(/obj/item/tripwire))
		if(base_path == /obj/item/tripwire/two_for_craft)
			continue
		bases["[initial(base_path.name)] ([base_path])"] = base_path

	var/chosen_base_name = tgui_input_list(user, "Тип основания:", "Создание растяжки", bases)
	if(!chosen_base_name)
		return

	var/list/colors = list(
		"Красный" = COLOR_RED,
		"Жёлтый" = COLOR_YELLOW,
		"Зелёный" = COLOR_GREEN,
		"Синий" = COLOR_BLUE,
		"Жила (коричневый)" = COLOR_DARK_MODERATE_ORANGE,
		"Свой цвет (палитра)" = "CUSTOM",
	)
	var/chosen_color_name = tgui_input_list(user, "Цвет провода:", "Создание растяжки", colors)
	if(!chosen_color_name)
		return

	var/final_color = colors[chosen_color_name]
	if(final_color == "CUSTOM")
		final_color = input(user, "Выберите цвет провода:", "Цвет провода", COLOR_RED) as color|null
		if(!final_color)
			return

	var/list/payload_options = list(
		"Пустая (без снаряда)" = null,
		"Осколочная граната (/obj/item/grenade/frag)" = /obj/item/grenade/frag,
		"Светошумовая граната (/obj/item/grenade/flashbang)" = /obj/item/grenade/flashbang,
		"Зажигательная граната (/obj/item/grenade/chem_grenade/incendiary)" = /obj/item/grenade/chem_grenade/incendiary,
		"Напалмовая граната (/obj/item/grenade/chem_grenade/napalm_trap)" = /obj/item/grenade/chem_grenade/napalm_trap,
		"Самодельная бомба (/obj/item/grenade/iedcasing/filled)" = /obj/item/grenade/iedcasing/filled,
	)
	if(check_rights(R_SPAWN, FALSE, user.mob))
		payload_options["Указать свой путь..."] = "CUSTOM_PATH"
	var/chosen_payload_name = tgui_input_list(user, "Выберите снаряд:", "Создание растяжки", payload_options)
	if(!chosen_payload_name)
		return

	var/final_payload_path = payload_options[chosen_payload_name]
	if(final_payload_path == "CUSTOM_PATH")
		if(!check_rights(R_SPAWN, TRUE, user.mob))
			return
		var/raw_path = tgui_input_text(user, "Введите точный путь предмета (с TRAIT_CAN_ATTACH_TO_TRIPWIRE):", "Путь снаряда", "/obj/item/grenade/")
		if(!raw_path)
			return
		final_payload_path = text2path(raw_path)
		if(!ispath(final_payload_path, /obj/item))
			to_chat(user, span_warning("Некорректный путь: [raw_path]"))
			return

	create_tripwire_trap(
		start_turf = target_turf,
		wire_dir = dirs[chosen_dir_name],
		tripwire_length = chosen_length,
		base_type = bases[chosen_base_name],
		wire_color = final_color,
		preset_payload_type = final_payload_path,
		check_obstacles = TRUE,
	)

	log_admin("[key_name(user)] spawned a tripwire trap at [AREACOORD(target_turf)] (len: [chosen_length], payload: [final_payload_path || "none"]).")
	message_admins("[key_name_admin(user)] spawned a tripwire trap at [ADMIN_VERBOSEJMP(target_turf)].")
	BLACKBOX_LOG_ADMIN_VERB("Создать растяжку")
