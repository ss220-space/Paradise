/**
 * # FPV drone
 * A small radio-controlled quadcopter with a camera.
 * The drone exists in two states:
 * * [/obj/item/fpv_drone] — an inert item that can be carried around and paired with a controller.
 * * [/mob/fpv_drone] — a flying body created when the paired controller is used.
 * The drone keeps its momentum, so the operator controls thrust rather than direct movement.
 */

/// A handheld body of the FPV drone
/obj/item/fpv_drone
	name = "FPV drone"
	desc = "Небольшой маневренный дрон с камерой и четырьмя винтами. Привязывается к пульту управления и позволяет оператору летать и смотреть на мир с высоты птичьего полёта."
	icon = 'icons/obj/drone.dmi'
	icon_state = "fpv"
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	/// Grenade attached to the drone. It primes only when the flying drone crashes into something.
	var/obj/item/grenade/attached_grenade

/obj/item/fpv_drone/get_ru_names()
	return alist(
		NOMINATIVE = "FPV-дрон",
		GENITIVE = "FPV-дрона",
		DATIVE = "FPV-дрону",
		ACCUSATIVE = "FPV-дрон",
		INSTRUMENTAL = "FPV-дроном",
		PREPOSITIONAL = "FPV-дроне",
	)

/obj/item/fpv_drone/examine(mob/user)
	. = ..()
	if(attached_grenade)
		. += span_notice("К дрону прикреплена [attached_grenade.declent_ru(NOMINATIVE)].")

/obj/item/fpv_drone/update_icon_state()
	icon_state = attached_grenade ? "fpv_payload" : initial(icon_state)

/obj/item/fpv_drone/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(isgrenade(tool))
		if(attached_grenade)
			balloon_alert(user, "граната уже прикреплена")
			return ITEM_INTERACT_BLOCKING
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING
		attach_grenade(tool)
		balloon_alert(user, "граната прикреплена")
		return ITEM_INTERACT_SUCCESS

	if(!istype(tool, /obj/item/fpv_radio_control))
		return ..()

	var/obj/item/fpv_radio_control/controller = tool
	controller.link_drone(src, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/fpv_drone/screwdriver_act(mob/living/user, obj/item/tool)
	if(!attached_grenade)
		return ..()

	detach_grenade(drop_location())
	tool.play_tool_sound(src)
	balloon_alert(user, "граната откручена")
	return TRUE

/obj/item/fpv_drone/proc/attach_grenade(obj/item/grenade/grenade)
	attached_grenade = grenade
	grenade.forceMove(src)
	update_icon(UPDATE_ICON_STATE)

/obj/item/fpv_drone/proc/detach_grenade(atom/destination)
	if(!attached_grenade)
		return
	var/obj/item/grenade/grenade = attached_grenade
	attached_grenade = null
	update_icon(UPDATE_ICON_STATE)
	if(destination)
		grenade.forceMove(destination)

/obj/item/fpv_drone/Destroy()
	if(attached_grenade)
		var/atom/drop_point = drop_location()
		if(drop_point)
			attached_grenade.forceMove(drop_point)
		else
			QDEL_NULL(attached_grenade)
		attached_grenade = null
	return ..()

/obj/item/fpv_drone/proc/launch(obj/item/fpv_radio_control/controller, mob/pilot)
	var/turf/launch_turf = get_turf(src)
	if(!launch_turf || QDELETED(pilot) || !pilot.client)
		return

	var/mob/fpv_drone/flying_drone = new(launch_turf)
	flying_drone.dir = dir
	if(attached_grenade)
		var/obj/item/grenade/grenade = attached_grenade
		attached_grenade = null
		flying_drone.attach_grenade(grenade)
	flying_drone.start_flight(pilot, controller)
	qdel(src)

/// A handheld radio controller used to pair with and fly
/obj/item/fpv_radio_control
	name = "FPV radio control"
	desc = "Пульт с экраном и парой стиков, предназначенный для управления FPV-дроном. Сначала привяжите к нему дрон, ударив пультом по лежащему на полу дрону, затем активируйте пульт в руке."
	icon = 'icons/obj/drone.dmi'
	icon_state = "radio_control"
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	/// Drone item currently paired with this controller. Cleared when the drone is destroyed or launched.
	var/obj/item/fpv_drone/paired_drone
	/// Flying drone currently controlled through this controller, if any.
	var/mob/fpv_drone/flying_drone

/obj/item/fpv_radio_control/get_ru_names()
	return alist(
		NOMINATIVE = "пульт управления FPV-дроном",
		GENITIVE = "пульта управления FPV-дроном",
		DATIVE = "пульту управления FPV-дроном",
		ACCUSATIVE = "пульт управления FPV-дроном",
		INSTRUMENTAL = "пультом управления FPV-дроном",
		PREPOSITIONAL = "пульте управления FPV-дроном",
	)

/obj/item/fpv_radio_control/examine(mob/user)
	. = ..()
	if(QDELETED(paired_drone))
		paired_drone = null
	if(paired_drone)
		. += span_notice("К пульту привязан [paired_drone.declent_ru(NOMINATIVE)].")
		return
	. += span_notice("К пульту не привязан ни один дрон.")

/obj/item/fpv_radio_control/attack_self(mob/user)
	if(flying_drone)
		balloon_alert(user, "дрон уже в воздухе")
		return
	if(QDELETED(paired_drone))
		paired_drone = null
	if(!paired_drone)
		balloon_alert(user, "пульт не привязан")
		return
	if(!isturf(paired_drone.loc))
		balloon_alert(user, "положите дрон на пол")
		return

	paired_drone.launch(src, user)


/obj/item/fpv_radio_control/proc/link_drone(obj/item/fpv_drone/drone, mob/user)
	if(flying_drone)
		balloon_alert(user, "сначала посадите дрон")
		return
	if(paired_drone == drone)
		return

	if(paired_drone)
		UnregisterSignal(paired_drone, COMSIG_QDELETING)

	paired_drone = drone
	RegisterSignal(paired_drone, COMSIG_QDELETING, PROC_REF(on_paired_drone_deleted))
	if(user)
		balloon_alert(user, "дрон привязан")


/obj/item/fpv_radio_control/proc/on_paired_drone_deleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_QDELETING)
	paired_drone = null

/obj/item/fpv_radio_control/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	var/mob/fpv_drone/drone = flying_drone
	if(!QDELETED(drone))
		drone.land_and_exit()

/obj/item/fpv_radio_control/Destroy()
	var/mob/fpv_drone/drone = flying_drone
	flying_drone = null
	if(!QDELETED(drone))
		drone.land_and_exit()
	if(paired_drone)
		UnregisterSignal(paired_drone, COMSIG_QDELETING)
		paired_drone = null
	return ..()

/// The flying body of an FPV drone.
/mob/fpv_drone
	name = "FPV drone"
	desc = "Небольшой квадрокоптер с камерой на подвесе. Винты задорно гудят."
	icon = 'icons/obj/drone.dmi'
	icon_state = "drone"
	layer = FLY_LAYER
	density = TRUE
	movement_type = FLYING
	set_dir_on_move = FALSE
	/// Position is set by shifting pixel offsets, so any gliding would move the sprite twice.
	glide_size = 0
	animate_movement = NO_STEPS
	/// Current horizontal velocity in pixels per second. Positive values move east.
	var/velocity_x = 0
	/// Current vertical velocity in pixels per second. Positive values move north.
	var/velocity_y = 0
	/// Maximum absolute velocity along a single axis, in pixels per second.
	var/max_speed = 144
	/// Acceleration gained while the matching thrust key is held, in pixels per second squared.
	var/acceleration = 160
	/// Minimum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_min = 10
	/// Maximum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_max = 15
	/// Grenade attached to the flying drone. Primed when the drone crashes.
	var/obj/item/grenade/attached_grenade
	/// Absolute-pixel trajectory used to move the drone without manual pixel shifting.
	var/datum/point_precise/vector/trajectory
	/// Directions currently held by the pilot.
	var/thrust_dir = NONE
	/// Mob currently at the controller. Cleared when the flight ends.
	var/mob/pilot
	/// Client pixel offsets the pilot had before the flight started, restored when it ends.
	var/pilot_pixel_x = 0
	var/pilot_pixel_y = 0
	/// Looping rotor sound played while the drone is in flight.
	var/datum/looping_sound/fpv_drone/flight_sound
	/// Weak reference to the controller that launched this drone.
	var/datum/weakref/controller_ref
	/// Action button that lets the pilot stop flying.
	var/datum/action/innate/fpv_drone_exit/exit_action
	/// Guards against re-entering flight teardown from several paths at once.
	var/ending_flight = FALSE
	/// Whether the drone is currently coasting through open space, where thrust controls do nothing.
	var/space_coasting = FALSE

/mob/fpv_drone/get_ru_names()
	return alist(
		NOMINATIVE = "FPV-дрон",
		GENITIVE = "FPV-дрона",
		DATIVE = "FPV-дрону",
		ACCUSATIVE = "FPV-дрон",
		INSTRUMENTAL = "FPV-дроном",
		PREPOSITIONAL = "FPV-дроне",
	)

/mob/fpv_drone/examine(mob/user)
	. = ..()
	if(attached_grenade)
		. += span_notice("К дрону прикреплена [attached_grenade.declent_ru(NOMINATIVE)].")

/// The pilot must not walk while flying the drone.
/mob/fpv_drone/keyLoop(client/user)
	return FALSE

/mob/fpv_drone/update_icon_state()
	icon_state = "[initial(icon_state)][attached_grenade ? "_payload" : ""]"

/mob/fpv_drone/proc/attach_grenade(obj/item/grenade/grenade)
	attached_grenade = grenade
	grenade.forceMove(src)
	update_icon(UPDATE_ICON_STATE)

/mob/fpv_drone/proc/detach_grenade(atom/destination)
	if(!attached_grenade)
		return
	var/obj/item/grenade/grenade = attached_grenade
	attached_grenade = null
	update_icon(UPDATE_ICON_STATE)
	if(destination)
		grenade.forceMove(destination)

/mob/fpv_drone/proc/prime_grenade()
	if(!attached_grenade)
		return
	var/obj/item/grenade/grenade = attached_grenade
	attached_grenade = null
	update_icon(UPDATE_ICON_STATE)
	var/turf/impact_turf = get_turf(src)
	if(impact_turf)
		grenade.forceMove(impact_turf)
	grenade.prime()

/// Continuous rotor noise of a flying FPV drone.
/datum/looping_sound/fpv_drone
	mid_sounds = list('sound/items/drone_fly.ogg' = 1)
	mid_length = 5 SECONDS
	volume = 40
	use_sound_tokens = TRUE

/mob/fpv_drone/proc/start_flight(mob/new_pilot, obj/item/fpv_radio_control/controller)
	pilot = new_pilot
	controller_ref = WEAKREF(controller)
	controller.flying_drone = src

	RegisterSignal(pilot, COMSIG_QDELETING, PROC_REF(on_pilot_gone))
	RegisterSignal(pilot, COMSIG_MOB_LOGOUT, PROC_REF(on_pilot_gone))
	RegisterSignal(controller, COMSIG_QDELETING, PROC_REF(on_controller_gone))

	exit_action = new /datum/action/innate/fpv_drone_exit(src)
	exit_action.Grant(pilot)

	RegisterSignal(pilot, COMSIG_KB_MOVEMENT_NORTH_DOWN, PROC_REF(on_thrust_north))
	RegisterSignal(pilot, DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_NORTH_DOWN), PROC_REF(off_thrust_north))
	RegisterSignal(pilot, COMSIG_KB_MOVEMENT_SOUTH_DOWN, PROC_REF(on_thrust_south))
	RegisterSignal(pilot, DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_SOUTH_DOWN), PROC_REF(off_thrust_south))
	RegisterSignal(pilot, COMSIG_KB_MOVEMENT_EAST_DOWN, PROC_REF(on_thrust_east))
	RegisterSignal(pilot, DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_EAST_DOWN), PROC_REF(off_thrust_east))
	RegisterSignal(pilot, COMSIG_KB_MOVEMENT_WEST_DOWN, PROC_REF(on_thrust_west))
	RegisterSignal(pilot, DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_WEST_DOWN), PROC_REF(off_thrust_west))

	pilot_pixel_x = pilot.client?.pixel_x || 0
	pilot_pixel_y = pilot.client?.pixel_y || 0
	trajectory = new /datum/point_precise/vector(src, null, null, null, null, 0, 0)
	pilot.set_focus(src)
	sync_camera()
	flight_sound = new(src, TRUE)
	SSfpv_drones.active_drones += src
	to_chat(pilot, span_notice("Вы подключаетесь к FPV-дрону. WASD управляют тягой: дрон набирает скорость и не останавливается сам. Чтобы посадить дрон, нажмите кнопку сверху."))

/// Advances one tick of flight. Called by [/datum/controller/subsystem/fpv_drones].
/mob/fpv_drone/proc/physics_tick()
	if(ending_flight)
		return
	if(!pilot || QDELETED(pilot) || !pilot.client)
		emergency_land()
		return

	var/seconds_per_tick = SSfpv_drones.wait * world.tick_lag * 0.1
	var/now_coasting = !can_maneuver()
	if(now_coasting != space_coasting)
		space_coasting = now_coasting
		if(!QDELETED(pilot))
			if(space_coasting)
				to_chat(pilot, span_warning("В открытом космосе дрон не слушается управления и летит по инерции."))
			else
				to_chat(pilot, span_notice("Управление дроном восстановлено."))

	var/thrust = space_coasting ? NONE : get_thrust()
	if(thrust)
		var/thrust_angle = dir2angle(thrust)
		var/acceleration_step = acceleration * seconds_per_tick
		velocity_x = clamp(velocity_x + sin(thrust_angle) * acceleration_step, -max_speed, max_speed)
		velocity_y = clamp(velocity_y + cos(thrust_angle) * acceleration_step, -max_speed, max_speed)

	update_flight_dir()
	advance_position(seconds_per_tick)
	sync_camera()

/mob/fpv_drone/proc/get_thrust()
	var/thrust = thrust_dir
	if((thrust & NORTH) && (thrust & SOUTH))
		thrust &= ~(NORTH|SOUTH)
	if((thrust & EAST) && (thrust & WEST))
		thrust &= ~(EAST|WEST)
	return thrust

/mob/fpv_drone/proc/on_thrust_north(datum/source)
	SIGNAL_HANDLER
	thrust_dir |= NORTH
	return NONE

/mob/fpv_drone/proc/off_thrust_north(datum/source)
	SIGNAL_HANDLER
	thrust_dir &= ~NORTH
	return NONE

/mob/fpv_drone/proc/on_thrust_south(datum/source)
	SIGNAL_HANDLER
	thrust_dir |= SOUTH
	return NONE

/mob/fpv_drone/proc/off_thrust_south(datum/source)
	SIGNAL_HANDLER
	thrust_dir &= ~SOUTH
	return NONE

/mob/fpv_drone/proc/on_thrust_east(datum/source)
	SIGNAL_HANDLER
	thrust_dir |= EAST
	return NONE

/mob/fpv_drone/proc/off_thrust_east(datum/source)
	SIGNAL_HANDLER
	thrust_dir &= ~EAST
	return NONE

/mob/fpv_drone/proc/on_thrust_west(datum/source)
	SIGNAL_HANDLER
	thrust_dir |= WEST
	return NONE

/mob/fpv_drone/proc/off_thrust_west(datum/source)
	SIGNAL_HANDLER
	thrust_dir &= ~WEST
	return NONE

/// Whether thrust controls currently do anything. In open space the drone only keeps its existing vector.
/mob/fpv_drone/proc/can_maneuver()
	if(!isturf(loc))
		return FALSE
	return !isspaceturf(loc) || isopenspaceturf(loc)

/// Points the sprite along the direction of travel.
/mob/fpv_drone/proc/update_flight_dir()
	if(!velocity_x && !velocity_y)
		return

	var/new_dir = angle2dir_cardinal(delta_to_angle(velocity_x, velocity_y))
	if(dir == new_dir)
		return
	setDir(new_dir)

/mob/fpv_drone/proc/advance_position(seconds_per_tick)
	if(!trajectory)
		return

	var/speed = sqrt(velocity_x * velocity_x + velocity_y * velocity_y)
	if(speed < 0.1)
		return

	trajectory.set_speed(speed * seconds_per_tick)
	trajectory.set_angle(delta_to_angle(velocity_x, velocity_y))
	trajectory.increment()

	var/turf/destination = trajectory.return_turf()
	if(destination != loc && !try_step(destination))
		return

	pixel_x = trajectory.return_px()
	pixel_y = trajectory.return_py()

/// Moves the pilot's view by the drone's sub-tile offset, since pixel offsets of the eye itself are not applied.
/mob/fpv_drone/proc/sync_camera()
	if(ending_flight || !pilot || QDELETED(pilot) || !pilot.client)
		return

	pilot.client.pixel_x = pilot_pixel_x + pixel_x
	pilot.client.pixel_y = pilot_pixel_y + pixel_y

/mob/fpv_drone/proc/try_step(turf/destination)
	if(!destination)
		crash()
		return FALSE

	if(!destination.Enter(src))
		if(!QDELETED(src))
			crash()
		return FALSE

	forceMove(destination)
	return !QDELETED(src)

/mob/fpv_drone/Bump(atom/bumped_atom)
	..()
	if(ending_flight)
		return

	if(isliving(bumped_atom))
		crash_into_mob(bumped_atom)
	else
		crash()

/mob/fpv_drone/proc/crash_into_mob(mob/living/victim)
	if(ending_flight || QDELETED(victim))
		return

	if(pilot && !QDELETED(pilot))
		add_attack_logs(pilot, victim, "FPV drone collision")

	victim.apply_damage(rand(collision_damage_min, collision_damage_max), BRUTE, victim.get_random_valid_zone(even_weights = TRUE))
	crash()

/// Destroys the drone after it hits an obstacle
/mob/fpv_drone/proc/crash()
	if(ending_flight)
		return
	prime_grenade()
	if(QDELETED(src))
		return
	if(!QDELETED(pilot))
		to_chat(pilot, span_userdanger("FPV-дрон врезается в препятствие и разлетается на куски!"))
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] с грохотом врезается в препятствие и разлетается на куски!"))
	do_sparks(3, TRUE, src)
	playsound(src, 'sound/effects/sparks4.ogg', 50, TRUE)
	finish_flight(land = FALSE)
	qdel(src)

/mob/fpv_drone/proc/land_and_exit()
	if(ending_flight)
		return
	var/mob/previous_pilot = pilot
	finish_flight(land = TRUE)
	if(!QDELETED(previous_pilot))
		to_chat(previous_pilot, span_notice("Вы отключаетесь от управления дроном."))
	qdel(src)

/mob/fpv_drone/proc/emergency_land()
	if(ending_flight)
		return
	finish_flight(land = TRUE)
	qdel(src)

/mob/fpv_drone/proc/finish_flight(land = TRUE)
	if(ending_flight)
		return
	ending_flight = TRUE
	SSfpv_drones.active_drones -= src

	var/mob/previous_pilot = pilot
	pilot = null
	thrust_dir = NONE
	if(!QDELETED(previous_pilot))
		UnregisterSignal(previous_pilot, list(
			COMSIG_QDELETING,
			COMSIG_MOB_LOGOUT,
			COMSIG_KB_MOVEMENT_NORTH_DOWN,
			DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_NORTH_DOWN),
			COMSIG_KB_MOVEMENT_SOUTH_DOWN,
			DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_SOUTH_DOWN),
			COMSIG_KB_MOVEMENT_EAST_DOWN,
			DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_EAST_DOWN),
			COMSIG_KB_MOVEMENT_WEST_DOWN,
			DEACTIVATE_KEYBIND(COMSIG_KB_MOVEMENT_WEST_DOWN),
		))
		if(exit_action)
			exit_action.Remove(previous_pilot)
		if(previous_pilot.focus == src)
			previous_pilot.set_focus(previous_pilot)
		else if(previous_pilot.client?.eye == src)
			previous_pilot.reset_perspective(previous_pilot)
		if(previous_pilot.client)
			previous_pilot.client.pixel_x = pilot_pixel_x
			previous_pilot.client.pixel_y = pilot_pixel_y
	QDEL_NULL(exit_action)
	QDEL_NULL(flight_sound)
	QDEL_NULL(trajectory)

	var/obj/item/fpv_radio_control/controller = controller_ref?.resolve()
	controller_ref = null
	if(!QDELETED(controller))
		UnregisterSignal(controller, COMSIG_QDELETING)
		controller.flying_drone = null

	if(!land)
		detach_grenade(get_turf(src))
		return

	var/turf/landing_turf = get_turf(src)
	if(!landing_turf)
		return

	var/obj/item/fpv_drone/landed_drone = new(landing_turf)
	landed_drone.dir = dir
	if(attached_grenade)
		var/obj/item/grenade/grenade = attached_grenade
		attached_grenade = null
		update_icon(UPDATE_ICON_STATE)
		landed_drone.attach_grenade(grenade)
	if(!QDELETED(controller))
		controller.link_drone(landed_drone)

/mob/fpv_drone/Destroy()
	finish_flight(land = FALSE)
	return ..()

/mob/fpv_drone/proc/on_pilot_gone(datum/source)
	SIGNAL_HANDLER
	emergency_land()

/mob/fpv_drone/proc/on_controller_gone(datum/source)
	SIGNAL_HANDLER
	emergency_land()

/// Action button that ends the flight and puts the drone back on the floor.
/datum/action/innate/fpv_drone_exit
	name = "Покинуть FPV-дрон"
	button_icon_state = "camera_off"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/fpv_drone_exit/Activate()
	var/mob/fpv_drone/drone = target
	if(QDELETED(drone) || !istype(drone))
		return
	drone.land_and_exit()
