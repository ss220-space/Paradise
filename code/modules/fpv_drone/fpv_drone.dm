/**
 * # FPV drone
 * A small radio-controlled quadcopter with a camera.
 * The drone exists in two states:
 * * [/obj/item/fpv_drone] — an inert item that can be carried around and paired with a controller.
 * * [/mob/fpv_drone] — a flying body created when the paired controller is used.
 * The drone keeps its momentum, so the operator controls thrust rather than direct movement.
 */

/// Signal interference starts beyond this distance from the controller.
#define FPV_SIGNAL_WEAK_DISTANCE 50
/// Interference becomes strong beyond this distance.
#define FPV_SIGNAL_STRONG_DISTANCE 70
/// The screen is fully obscured beyond this distance.
#define FPV_SIGNAL_BLIND_DISTANCE 90
/// The drone loses signal and lands beyond this distance.
#define FPV_SIGNAL_LOST_DISTANCE 100

/// Signal interference levels used by the drone's screen effects.
#define FPV_SIGNAL_LEVEL_NONE 0
#define FPV_SIGNAL_LEVEL_WEAK 1
#define FPV_SIGNAL_LEVEL_STRONG 2
#define FPV_SIGNAL_LEVEL_BLIND 3

/// A handheld body of the FPV drone
/obj/item/fpv_drone
	name = "FPV drone"
	desc = "Небольшой маневренный дрон с камерой и четырьмя винтами. Привязывается к пульту управления и позволяет оператору летать и смотреть на мир с высоты птичьего полёта."
	icon = 'icons/obj/drone.dmi'
	icon_state = "fpv"
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	/// Payload attached to the drone: a grenade, a mortar shell or a rocket round. It detonates when the flying drone crashes into something.
	var/obj/item/attached_payload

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
	if(attached_payload)
		. += span_notice("К дрону прикреплён боеприпас: [attached_payload.declent_ru(NOMINATIVE)].")

/obj/item/fpv_drone/update_icon_state()
	icon_state = attached_payload ? "fpv_payload" : initial(icon_state)

/obj/item/fpv_drone/proc/is_valid_payload(obj/item/payload)
	if(isgrenade(payload))
		return TRUE
	if(istype(payload, /obj/item/ammo_casing/caseless/rocket))
		var/obj/item/ammo_casing/caseless/rocket/rocket = payload
		return rocket.BB && !QDELETED(rocket.BB)
	if(ismortarcasing(payload))
		var/obj/item/mortar_shell/shell = payload
		return shell.locked
	return FALSE

/obj/item/fpv_drone/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(is_valid_payload(tool))
		if(attached_payload)
			balloon_alert(user, "боеприпас уже прикреплён")
			return ITEM_INTERACT_BLOCKING
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING
		attach_payload(tool)
		balloon_alert(user, "боеприпас прикреплён")
		return ITEM_INTERACT_SUCCESS

	if(ismortarcasing(tool))
		balloon_alert(user, "снаряд не закреплён")
		return ITEM_INTERACT_BLOCKING

	if(!istype(tool, /obj/item/fpv_radio_control))
		return ..()

	var/obj/item/fpv_radio_control/controller = tool
	controller.link_drone(src, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/fpv_drone/screwdriver_act(mob/living/user, obj/item/tool)
	if(!attached_payload)
		return ..()

	detach_payload(drop_location())
	tool.play_tool_sound(src)
	balloon_alert(user, "боеприпас откреплён")
	return TRUE

/obj/item/fpv_drone/proc/attach_payload(obj/item/payload)
	attached_payload = payload
	payload.forceMove(src)
	update_icon(UPDATE_ICON_STATE)

/obj/item/fpv_drone/proc/detach_payload(atom/destination)
	if(!attached_payload)
		return
	var/obj/item/payload = attached_payload
	attached_payload = null
	update_icon(UPDATE_ICON_STATE)
	if(destination)
		payload.forceMove(destination)
	return payload

/obj/item/fpv_drone/Destroy()
	if(attached_payload)
		var/atom/drop_point = drop_location()
		if(drop_point)
			attached_payload.forceMove(drop_point)
		else
			QDEL_NULL(attached_payload)
		attached_payload = null
	return ..()

/obj/item/fpv_drone/proc/launch(obj/item/fpv_radio_control/controller, mob/pilot)
	var/turf/launch_turf = get_turf(src)
	if(!launch_turf || QDELETED(pilot) || !pilot.client)
		return

	var/mob/fpv_drone/flying_drone = new(launch_turf)
	flying_drone.dir = dir
	if(attached_payload)
		var/obj/item/payload = attached_payload
		attached_payload = null
		flying_drone.attach_payload(payload)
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
	movement_type = FLYING
	set_dir_on_move = FALSE
	/// Position is set by shifting pixel offsets, so any gliding would move the sprite twice.
	glide_size = 0
	animate_movement = NO_STEPS
	/// Current velocity vector in pixels per second.
	var/vector/velocity
	/// Maximum absolute velocity along a single axis, in pixels per second.
	var/max_speed = 64 //144
	/// Acceleration gained while the matching thrust key is held, in pixels per second squared.
	var/acceleration = 160
	/// Minimum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_min = 10
	/// Maximum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_max = 15
	/// Payload attached to the flying drone. Detonated when the drone crashes.
	var/obj/item/attached_payload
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
	/// Current signal interference level: FPV_SIGNAL_LEVEL_NONE, FPV_SIGNAL_LEVEL_WEAK, FPV_SIGNAL_LEVEL_STRONG or FPV_SIGNAL_LEVEL_BLIND.
	var/signal_level = FPV_SIGNAL_LEVEL_NONE

/mob/fpv_drone/Initialize(mapload)
	. = ..()
	velocity = vector(0, 0)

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
	if(attached_payload)
		. += span_notice("К дрону прикреплён боеприпас: [attached_payload.declent_ru(NOMINATIVE)].")

/// The pilot must not walk while flying the drone.
/mob/fpv_drone/keyLoop(client/user)
	return FALSE

/mob/fpv_drone/update_icon_state()
	icon_state = "[initial(icon_state)][attached_payload ? "_payload" : ""]"

/mob/fpv_drone/proc/attach_payload(obj/item/payload)
	attached_payload = payload
	payload.forceMove(src)
	update_icon(UPDATE_ICON_STATE)

/mob/fpv_drone/proc/detach_payload(atom/destination)
	if(!attached_payload)
		return
	var/obj/item/payload = attached_payload
	attached_payload = null
	update_icon(UPDATE_ICON_STATE)
	if(destination)
		payload.forceMove(destination)
	return payload

/mob/fpv_drone/proc/detonate_payload(obj/item/payload, turf/impact_turf)
	if(isgrenade(payload))
		var/obj/item/grenade/grenade = payload
		grenade.prime()
		return

	if(ismortarcasing(payload))
		var/obj/item/mortar_shell/shell = payload
		shell.sended = TRUE
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(detonate_mortar_shell), shell, impact_turf)
		return

	if(!istype(payload, /obj/item/ammo_casing/caseless/rocket))
		return

	var/obj/item/ammo_casing/caseless/rocket/rocket = payload
	var/obj/projectile/rocket_projectile = rocket.BB
	rocket.BB = null
	if(!rocket_projectile || QDELETED(rocket_projectile))
		rocket_projectile = new rocket.projectile_type(impact_turf)
	rocket_projectile.forceMove(impact_turf)
	rocket_projectile.on_hit(impact_turf)
	qdel(rocket_projectile)
	qdel(rocket)

/// Detonates a mortar shell after its falling animation and removes it.
/proc/detonate_mortar_shell(obj/item/mortar_shell/shell, turf/impact_turf)
	shell.detonate(impact_turf)
	qdel(shell)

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

	if(update_signal_effects())
		return

	var/seconds_per_tick = SSfpv_drones.wait * 0.1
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
		velocity += vector(sin(thrust_angle), cos(thrust_angle)) * acceleration_step
		velocity = clamp(velocity, vector(-max_speed, -max_speed), vector(max_speed, max_speed))

	update_flight_dir()
	advance_position(seconds_per_tick)
	sync_camera()

/mob/fpv_drone/proc/get_signal_distance()
	if(!pilot || QDELETED(pilot) || z != pilot.z)
		return FPV_SIGNAL_LOST_DISTANCE
	return get_dist(src, pilot)

/mob/fpv_drone/proc/update_signal_effects()
	var/distance = get_signal_distance()
	if(distance >= FPV_SIGNAL_LOST_DISTANCE)
		if(!QDELETED(pilot))
			to_chat(pilot, span_userdanger("Сигнал с FPV-дроном потерян!"))
		emergency_land()
		return TRUE

	var/new_level = FPV_SIGNAL_LEVEL_NONE
	if(distance > FPV_SIGNAL_BLIND_DISTANCE)
		new_level = FPV_SIGNAL_LEVEL_BLIND
	else if(distance >= FPV_SIGNAL_STRONG_DISTANCE)
		new_level = FPV_SIGNAL_LEVEL_STRONG
	else if(distance >= FPV_SIGNAL_WEAK_DISTANCE)
		new_level = FPV_SIGNAL_LEVEL_WEAK

	if(new_level == signal_level)
		return FALSE
	signal_level = new_level

	var/noise_alpha = 0
	var/backdrop_alpha = 0
	switch(new_level)
		if(FPV_SIGNAL_LEVEL_BLIND)
			noise_alpha = 255
			backdrop_alpha = 255
		if(FPV_SIGNAL_LEVEL_STRONG)
			noise_alpha = 160
		if(FPV_SIGNAL_LEVEL_WEAK)
			noise_alpha = 80

	var/atom/movable/screen/fullscreen/backdrop = pilot.overlay_fullscreen("fpv_signal_backdrop", /atom/movable/screen/fullscreen/fpv_signal_backdrop)
	var/atom/movable/screen/fullscreen/noise = pilot.overlay_fullscreen("fpv_signal_noise", /atom/movable/screen/fullscreen/flash/noise)
	backdrop.alpha = backdrop_alpha
	noise.alpha = noise_alpha
	return FALSE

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

/// Whether thrust controls currently do anything. Without atmosphere the drone only keeps its existing vector.
/mob/fpv_drone/proc/can_maneuver()
	if(!isturf(loc))
		return FALSE
	var/turf/current_turf = loc
	var/datum/gas_mixture/air = current_turf.get_air()
	return air && air.return_pressure() > HAZARD_LOW_PRESSURE

/// Points the sprite along the direction of travel.
/mob/fpv_drone/proc/update_flight_dir()
	if(!velocity.x && !velocity.y)
		return

	var/new_dir = angle2dir_cardinal(delta_to_angle(velocity.x, velocity.y))
	if(dir == new_dir)
		return
	setDir(new_dir)

/mob/fpv_drone/proc/advance_position(seconds_per_tick)
	if(!trajectory)
		return

	var/speed = sqrt(velocity.x * velocity.x + velocity.y * velocity.y)
	if(speed < 0.1)
		return

	trajectory.set_speed(speed * seconds_per_tick)
	trajectory.set_angle(delta_to_angle(velocity.x, velocity.y))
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
	var/turf/impact_turf = get_turf(src)
	var/obj/item/payload = detach_payload(impact_turf)
	if(!QDELETED(pilot))
		to_chat(pilot, span_userdanger("FPV-дрон врезается в препятствие и разлетается на куски!"))
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] с грохотом врезается в препятствие и разлетается на куски!"))
	do_sparks(3, TRUE, src)
	playsound(src, 'sound/effects/sparks4.ogg', 50, TRUE)
	finish_flight(land = FALSE)
	if(payload && impact_turf)
		detonate_payload(payload, impact_turf)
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
		previous_pilot.clear_fullscreen("fpv_signal_backdrop", 0)
		previous_pilot.clear_fullscreen("fpv_signal_noise", 0)
	QDEL_NULL(exit_action)
	QDEL_NULL(flight_sound)
	QDEL_NULL(trajectory)

	var/obj/item/fpv_radio_control/controller = controller_ref?.resolve()
	controller_ref = null
	if(!QDELETED(controller))
		UnregisterSignal(controller, COMSIG_QDELETING)
		controller.flying_drone = null

	if(!land)
		detach_payload(get_turf(src))
		return

	var/turf/landing_turf = get_turf(src)
	if(!landing_turf)
		return

	var/obj/item/fpv_drone/landed_drone = new(landing_turf)
	landed_drone.dir = dir
	if(attached_payload)
		var/obj/item/payload = attached_payload
		attached_payload = null
		update_icon(UPDATE_ICON_STATE)
		landed_drone.attach_payload(payload)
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

#undef FPV_SIGNAL_WEAK_DISTANCE
#undef FPV_SIGNAL_STRONG_DISTANCE
#undef FPV_SIGNAL_BLIND_DISTANCE
#undef FPV_SIGNAL_LOST_DISTANCE
#undef FPV_SIGNAL_LEVEL_NONE
#undef FPV_SIGNAL_LEVEL_WEAK
#undef FPV_SIGNAL_LEVEL_STRONG
#undef FPV_SIGNAL_LEVEL_BLIND
