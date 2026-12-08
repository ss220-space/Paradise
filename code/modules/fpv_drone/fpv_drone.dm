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

/obj/item/fpv_drone/attackby(obj/item/tool, mob/user, params)
	if(isgrenade(tool))
		if(attached_grenade)
			balloon_alert(user, "граната уже прикреплена")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ..()
		attach_grenade(tool)
		balloon_alert(user, "граната прикреплена")
		return ATTACK_CHAIN_BLOCKED_ALL

	if(!istype(tool, /obj/item/fpv_radio_control))
		return ..()

	var/obj/item/fpv_radio_control/controller = tool
	controller.link_drone(src, user)
	return ATTACK_CHAIN_BLOCKED_ALL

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

	var/mob/fpv_drone/flying_drone = new /mob/fpv_drone(launch_turf)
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
	density = FALSE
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
	/// Sub-pixel remainder of the horizontal movement that has not been turned into a pixel offset yet.
	var/subpixel_x = 0
	/// Sub-pixel remainder of the vertical movement that has not been turned into a pixel offset yet.
	var/subpixel_y = 0
	/// Mob currently at the controller. Cleared when the flight ends.
	var/mob/pilot
	/// Invisible eye the pilot sees through. It moves tile by tile with regular gliding, so the map scrolls smoothly.
	var/mob/camera/fpv/camera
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

/// The drone reads held keys itself in [/mob/fpv_drone/proc/get_thrust], and the pilot must not walk meanwhile.
/mob/fpv_drone/keyLoop(client/user)
	return FALSE

/mob/fpv_drone/proc/attach_grenade(obj/item/grenade/grenade)
	attached_grenade = grenade
	grenade.forceMove(src)
	icon_state = "drone_payload"

/mob/fpv_drone/proc/detach_grenade(atom/destination)
	if(!attached_grenade)
		return
	var/obj/item/grenade/grenade = attached_grenade
	attached_grenade = null
	icon_state = "drone"
	if(destination)
		grenade.forceMove(destination)

/mob/fpv_drone/proc/prime_grenade()
	if(!attached_grenade)
		return
	var/obj/item/grenade/grenade = attached_grenade
	attached_grenade = null
	icon_state = "drone"
	var/turf/impact_turf = get_turf(src)
	if(impact_turf)
		grenade.forceMove(impact_turf)
	grenade.prime()

/// Invisible eye the pilot looks through while flying.
/mob/camera/fpv
	name = "FPV drone camera"
	desc = "An invisible eye used by the FPV drone."
	alpha = 0
	appearance_flags = LONG_GLIDE

/mob/fpv_drone/proc/sync_camera(seconds_per_tick)
	if(!camera || QDELETED(camera))
		return
	var/turf/drone_turf = get_turf(src)
	if(!drone_turf || camera.loc == drone_turf)
		return

	var/speed = sqrt(velocity_x * velocity_x + velocity_y * velocity_y)
	camera.set_glide_size(max(1, round(speed * seconds_per_tick)))
	camera.abstract_move(drone_turf)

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

	camera = new /mob/camera/fpv(get_turf(src))
	pilot.set_focus(src)
	pilot.reset_perspective(camera)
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

	var/seconds_per_tick = world.tick_lag * 0.1
	var/now_coasting = !can_maneuver()
	if(now_coasting != space_coasting)
		space_coasting = now_coasting
		if(!QDELETED(pilot))
			if(space_coasting)
				to_chat(pilot, span_warning("В открытом космосе дрон не слушается управления и летит по инерции."))
			else
				to_chat(pilot, span_notice("Управление дроном восстановлено."))

	var/thrust = space_coasting ? NONE : get_thrust()
	var/acceleration_step = acceleration * seconds_per_tick

	if(thrust & EAST)
		velocity_x = min(velocity_x + acceleration_step, max_speed)
	if(thrust & WEST)
		velocity_x = max(velocity_x - acceleration_step, -max_speed)
	if(thrust & NORTH)
		velocity_y = min(velocity_y + acceleration_step, max_speed)
	if(thrust & SOUTH)
		velocity_y = max(velocity_y - acceleration_step, -max_speed)

	update_flight_dir()
	advance_position(seconds_per_tick)
	sync_camera(seconds_per_tick)

/mob/fpv_drone/proc/get_thrust()
	var/thrust = NONE
	var/client/pilot_client = pilot?.client
	if(!pilot_client)
		return thrust

	for(var/key in pilot_client.keys_held)
		var/direction = pilot_client.movement_keys[key]
		if(direction)
			thrust |= direction

	return thrust

/// Whether thrust controls currently do anything. In open space the drone only keeps its existing vector.
/mob/fpv_drone/proc/can_maneuver()
	if(!isturf(loc))
		return FALSE
	return !isspaceturf(loc) || isopenspaceturf(loc)

/// Points the sprite along the dominant axis of the current velocity.
/mob/fpv_drone/proc/update_flight_dir()
	var/absolute_x = abs(velocity_x)
	var/absolute_y = abs(velocity_y)
	if(absolute_x < 1 && absolute_y < 1)
		return

	var/new_dir
	if(absolute_x >= absolute_y)
		new_dir = velocity_x > 0 ? EAST : WEST
	else
		new_dir = velocity_y > 0 ? NORTH : SOUTH

	if(dir == new_dir)
		return
	setDir(new_dir)

/mob/fpv_drone/proc/advance_position(seconds_per_tick)
	subpixel_x += velocity_x * seconds_per_tick
	subpixel_y += velocity_y * seconds_per_tick

	var/pixel_delta_x = round(subpixel_x)
	var/pixel_delta_y = round(subpixel_y)
	subpixel_x -= pixel_delta_x
	subpixel_y -= pixel_delta_y

	pixel_x += pixel_delta_x
	pixel_y += pixel_delta_y

	// Offsets are shifted by half a tile at a time, so the sprite stays centred on its loc.
	while(pixel_x >= ICON_SIZE_X / 2)
		if(!try_step(EAST))
			return
		pixel_x -= ICON_SIZE_X
	while(pixel_x <= -ICON_SIZE_X / 2)
		if(!try_step(WEST))
			return
		pixel_x += ICON_SIZE_X
	while(pixel_y >= ICON_SIZE_Y / 2)
		if(!try_step(NORTH))
			return
		pixel_y -= ICON_SIZE_Y
	while(pixel_y <= -ICON_SIZE_Y / 2)
		if(!try_step(SOUTH))
			return
		pixel_y += ICON_SIZE_Y

/mob/fpv_drone/proc/try_step(direction)
	var/turf/destination = get_step(src, direction)
	if(!destination)
		crash()
		return FALSE

	for(var/mob/living/victim in destination)
		crash_into_mob(victim)
		return FALSE

	if(!Move(destination, direction))
		crash()
		return FALSE
	return !QDELETED(src)

/mob/fpv_drone/proc/crash_into_mob(mob/living/victim)
	if(ending_flight || QDELETED(victim))
		return

	if(pilot && !QDELETED(pilot))
		add_attack_logs(pilot, victim, "FPV drone collision")

	victim.apply_damage(rand(collision_damage_min, collision_damage_max), BRUTE, victim.get_random_valid_zone(even_weights = TRUE))
	crash()

/mob/fpv_drone/Cross(atom/movable/crossed_atom, border_dir)
	. = ..()
	if(isliving(crossed_atom) && !ending_flight)
		crash_into_mob(crossed_atom)
		return TRUE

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
	if(!QDELETED(previous_pilot))
		UnregisterSignal(previous_pilot, list(COMSIG_QDELETING, COMSIG_MOB_LOGOUT))
		if(exit_action)
			exit_action.Remove(previous_pilot)
		if(previous_pilot.focus == src)
			previous_pilot.set_focus(previous_pilot)
		else if(previous_pilot.client?.eye == camera)
			previous_pilot.reset_perspective(previous_pilot)
	QDEL_NULL(exit_action)
	QDEL_NULL(flight_sound)
	QDEL_NULL(camera)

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
		icon_state = "drone"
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
