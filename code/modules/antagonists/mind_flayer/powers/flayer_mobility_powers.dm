//Basically shadow anchor, but the entry and exit point must be computers.
/datum/action/cooldown/spell/flayer/computer_recall
	name = "Маршрутизатор"
	desc = "Позволяет нам наложить метку практически на любую машинерию. Используйте эту способность рядом с другой машинерией, чтобы прыгнуть к помеченной. Чтобы проверить текущую активную метку: нажмите ПКМ."
	upgrade_info = "Сокращение времени перезарядки вдвое."
	cooldown_time = 60 SECONDS
	button_icon_state = "pd_cablehop"
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	stage = 2
	base_cost = 125
	current_cost = 125
	static_upgrade_increase = 25
	click_to_activate = TRUE
	spell_max_level = 2
	/// The console we currently have a mark on
	var/datum/weakref/marked_computer
	/// If TRUE, the next StartCooldown() call will be suppressed (used when marking or on failed teleport)
	var/skip_next_cooldown = FALSE
	/// The typecache of things we are allowed to teleport to and from
	var/static/list/machine_typecache = list()

/datum/action/cooldown/spell/flayer/computer_recall/New()
	. = ..()
	if(length(machine_typecache))
		return
	machine_typecache = typecacheof(
		list(/obj/machinery/computer,
			/obj/machinery/power/apc,
			/obj/machinery/alarm,
			/obj/machinery/autolathe,
			/obj/machinery/newscaster,
			/obj/machinery/mecha_part_fabricator,
			/obj/machinery/status_display,
			/obj/machinery/requests_console,
			/obj/item/radio/intercom,
			/obj/machinery/vending,
			/obj/machinery/atm,
			/obj/machinery/chem_dispenser,
			/obj/machinery/chem_master,
			/obj/machinery/reagentgrinder,
			/obj/machinery/sleeper,
			/obj/machinery/bodyscanner,
			/obj/machinery/photocopier,
		))

/datum/action/cooldown/spell/flayer/computer_recall/Destroy(force, ...)
	marked_computer = null
	return ..()

/datum/action/cooldown/spell/flayer/computer_recall/StartCooldown(override_cooldown_time, override_melee_cooldown_time)
	if(skip_next_cooldown)
		skip_next_cooldown = FALSE
		return
	return ..()

/datum/action/cooldown/spell/flayer/computer_recall/unset_click_ability(mob/on_who, refund_cooldown)
	. = ..()
	var/obj/mc = null
	if(marked_computer)
		mc = marked_computer.resolve()
	if(!mc || refund_cooldown)
		return
	return TRUE

/datum/action/cooldown/spell/flayer/computer_recall/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	if(!istype(user))
		return FALSE
	var/obj/target = cast_on

	if(!is_type_in_typecache(target, machine_typecache))
		flayer.send_swarm_message("Неподходящая цель!")
		skip_next_cooldown = TRUE
		unset_click_ability(user)
		return FALSE

	var/obj/mc = null
	if(marked_computer)
		mc = marked_computer.resolve()
	if(!mc)
		marked_computer = null

	if(!marked_computer)
		marked_computer = WEAKREF(target)
		user.balloon_alert(user, "отмечено")
		flayer.send_swarm_message("Вы незаметно касаетесь [target.declent_ru(ACCUSATIVE)] и помечаете его как свой домашний компьютер.")
		skip_next_cooldown = TRUE
		unset_click_ability(user)
		return FALSE

	mc = marked_computer.resolve()
	if(!mc || QDELETED(mc))
		flayer.send_swarm_message("Ваша метка больше не ведёт ни к чему. Отметьте машинерию заново.")
		marked_computer = null
		skip_next_cooldown = TRUE
		unset_click_ability(user)
		return FALSE

	if(QDELETED(target) || !target.IsReachableBy(user))
		skip_next_cooldown = TRUE
		return FALSE

	if(SEND_SIGNAL(user, COMSIG_MOVABLE_TELEPORTING, get_turf(user)) & COMPONENT_BLOCK_TELEPORT)
		skip_next_cooldown = TRUE
		return FALSE

	var/turf/start_turf = get_turf(target)
	var/turf/end_turf = get_turf(mc)
	if(end_turf.z != start_turf.z)
		flayer.send_swarm_message("Соединение между [target.declent_ru(INSTRUMENTAL)] и [mc.declent_ru(INSTRUMENTAL)] слишком нестабильно!")
		skip_next_cooldown = TRUE
		return FALSE

	if(!do_after(user, 2 SECONDS, target, max_interact_count = 1))
		return
	user.visible_message(
		span_danger("[user] дематериализу[PLUR_ET_YUT(user)]ся и прыга[PLUR_ET_YUT(user)] сквозь экран [target.declent_ru(GENITIVE)]!"),
		span_warning("Вы дематериализуетесь и прыгаете в [target.declent_ru(ACCUSATIVE)]!")
	)

	user.set_body_position(STANDING_UP)
	var/matrix/previous = user.transform
	var/previous_pixel_x = user.pixel_x
	var/previous_pixel_y = user.pixel_y
	var/matrix/shrank = user.transform.Scale(0.25)
	var/direction = get_dir(user, target)
	var/list/direction_signs = list((direction & EAST) ? 1 : ((direction & WEST) ? -1 : 0), (direction & NORTH) ? 1 : ((direction & SOUTH) ? -1 : 0))
	animate(user, 0.5 SECONDS, 0, transform = shrank, pixel_x = 32 * direction_signs[1], pixel_y = 32 * direction_signs[2], dir = direction, easing = BACK_EASING|EASE_IN)
	user.Immobilize(0.5 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(finish_recall), user, target, WEAKREF(mc), previous, start_turf, end_turf, previous_pixel_x, previous_pixel_y), 0.5 SECONDS)
	return TRUE

/datum/action/cooldown/spell/flayer/computer_recall/proc/finish_recall(mob/living/user, obj/target, datum/weakref/destination_ref, matrix/previous, turf/start_turf, turf/end_turf, previous_pixel_x = 0, previous_pixel_y = 0)
	if(QDELETED(user))
		return
	var/obj/destination = null
	if(destination_ref)
		destination = destination_ref.resolve()
	if(QDELETED(target) || !destination || QDELETED(destination) || !end_turf)
		user.transform = previous
		user.pixel_x = previous_pixel_x
		user.pixel_y = previous_pixel_y
		return
	target.Beam(destination, icon_state = "rped_upgrade", icon = 'icons/effects/effects.dmi', time = 3 SECONDS, maxdistance = INFINITY)
	if(start_turf)
		playsound(start_turf, 'sound/items/pshoom.ogg', 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	playsound(end_turf, 'sound/items/pshoom.ogg', 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	user.forceMove(end_turf)
	user.pixel_x = previous_pixel_x
	user.pixel_y = previous_pixel_y
	user.set_body_position(STANDING_UP)
	animate(user, 0.5 SECONDS, 0, transform = previous)
	user.visible_message(span_warning("[user] внезапно пролеза[PLUR_ET_YUT(user)] сквозь монитор [destination.declent_ru(GENITIVE)]!"))
	marked_computer = null
	unset_click_ability(user)

/datum/action/cooldown/spell/flayer/computer_recall/level_spell(bypass_cap = FALSE)
	if(!..(bypass_cap))
		return FALSE
	if(spell_level >= FLAYER_POWER_LEVEL_TWO)
		cooldown_time = max(cooldown_time / 2, 1 SECONDS)
	return TRUE

/datum/action/cooldown/spell/flayer/computer_recall/Trigger(mob/clicker, trigger_flags, atom/target)
	if(trigger_flags & TRIGGER_SECONDARY_ACTION)
		var/obj/mc = null
		if(marked_computer)
			mc = marked_computer.resolve()
		if(mc && !QDELETED(mc))
			flayer.send_swarm_message("Активная метка: [mc.name] ([get_area_name(mc)])")
		else
			flayer.send_swarm_message("Метка не установлена.")
		return CLICK_ACTION_SUCCESS
	return ..()

/*
 * Ok so this is slightly a stretch, but it hinders enemy mobility while not hindering the flayer
 * It works like the hemomancer wall, creating up to 3 temporary walls
 * Obtained for free in the Destroyer tree when reaching stage 3
 */
/datum/action/cooldown/spell/flayer/techno_wall
	name = "Кристаллизованный Брандмауэр"
	desc = "Позволяет нам создать стену между двумя точками. Стена хрупкая и позволяет пройти только нам самим."
	upgrade_info = "Удваивает здоровье стен."
	cooldown_time = 60 SECONDS
	button_icon_state = "pd_cablehop"
	category = FLAYER_CATEGORY_DESTROYER
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 100
	static_upgrade_increase = 100
	spell_max_level = 2
	click_to_activate = TRUE
	unset_after_click = FALSE
	/// How big can we make our wall
	var/max_walls = 3
	/// Starting turf for the wall. Should be nulled after each cast or the cancelling of a cast
	var/turf/start_turf


/datum/action/cooldown/spell/flayer/techno_wall/unset_click_ability(mob/on_who, refund_cooldown)
	. = ..()
	if(refund_cooldown) // this is only true if the user intentionally turned off the spell
		start_turf = null

/datum/action/cooldown/spell/flayer/techno_wall/is_valid_target(atom/target)
	return TRUE

/datum/action/cooldown/spell/flayer/techno_wall/cast(atom/cast_on)
	. = ..()
	var/turf/target_turf = get_turf(cast_on)
	var/user_found = FALSE
	for(var/mob/living/check in target_turf.contents)
		if(check == owner)
			user_found = TRUE
			break

	if(user_found && !start_turf)
		var/odd_number = max_walls % 2
		var/walls_amount = odd_number ? ((max_walls - 1) / 2) : (max_walls / 2 - 1)
		var/dir_right = turn(owner.dir, 90)
		var/dir_left = turn(owner.dir, 270)

		new /obj/structure/tech_barrier(target_turf, 100 * spell_level)
		for(var/i in 1 to walls_amount)
			new /obj/structure/tech_barrier(get_step(target_turf, dir_right), 100 * spell_level)

		for(var/i in 1 to (odd_number ? walls_amount : walls_amount + 1))
			new /obj/structure/tech_barrier(get_step(target_turf, dir_left), 100 * spell_level)

		flayer.send_swarm_message(span_notice("Мы возводим кристаллизованный брандмауэр вокруг себя!"))
		start_turf = null
		return

	if(start_turf && target_turf == start_turf)
		flayer.send_swarm_message(span_notice("Вы убираете пометку с тайла."))
		start_turf = null
		return

	if(!start_turf)
		start_turf = target_turf
		should_go_on_cooldown = FALSE
		flayer.send_swarm_message(span_notice("Выберите вторую точку для создания стены."))
		return

	var/wall_count = 0
	for(var/turf/T as anything in get_line(target_turf, start_turf))
		if(max_walls <= wall_count)
			break
		new /obj/structure/tech_barrier(T, 100 * spell_level)
		wall_count++

	start_turf = null

	unset_click_ability(owner)

/obj/structure/tech_barrier
	name = "crystalized firewall"
	desc = "Структура из кристаллизованного брандмауэра. Она медленно тает..."
	max_integrity = 100
	icon_state = "blood_barrier"
	icon = 'icons/effects/vampire_effects.dmi'
	density = TRUE
	anchored = TRUE
	alpha = 200

/obj/structure/tech_barrier/get_ru_names()
	return alist(
		NOMINATIVE = "кристаллизованный брандмауэр",
		GENITIVE = "кристаллизованного брандмауэра",
		DATIVE = "кристаллизованному брандмауэру",
		ACCUSATIVE = "кристаллизованный брандмауэр",
		INSTRUMENTAL = "кристаллизованным брандмауэром",
		PREPOSITIONAL = "о кристаллизованном брандмауэре"
	)

/obj/structure/tech_barrier/Initialize(mapload, health)
	. = ..()
	if(health)
		max_integrity = health
		obj_integrity = health
	START_PROCESSING(SSobj, src)
	var/icon/our_icon = icon('icons/effects/vampire_effects.dmi', "blood_barrier")
	var/icon/alpha_mask
	alpha_mask = new('icons/effects/effects.dmi', "scanline")
	our_icon.AddAlphaMask(alpha_mask)
	icon = our_icon
	if(health > 100)
		color = list(-1,0,0,0, 0,-1,0,0, 0,0,-1,0, 1,1,1,1, 0,0,0,0)
	else
		color = list(0.2, 0.45, 0,0, 0,1,0,0, 0,0, 0.2,0, 0, 0,0, 1, 0, 0, 0, 0)

/obj/structure/tech_barrier/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/structure/tech_barrier/process()
	take_damage(20, sound_effect = FALSE)

/obj/structure/tech_barrier/obj_destruction(damage_flag)
	return ..()

/obj/structure/tech_barrier/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(checkpass(mover))
		return TRUE

	if(!isliving(mover))
		return FALSE

	var/mob/living/L = mover
	if(!L.mind)
		return FALSE

	if(!IS_MINDFLAYER(L))
		return FALSE

	return TRUE
