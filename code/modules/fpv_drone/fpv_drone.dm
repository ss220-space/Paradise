/**
 * # Remote-controlled quadcopter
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

/// A handheld body of the military quadcopter
/obj/item/fpv_drone
	name = "military quadcopter"
	desc = "Небольшой маневренный военный квадрокоптер с камерой и четырьмя винтами. Оснащён универсальным креплением для боеприпасов: гранат, миномётных снарядов и ракет. Привязывается к пульту управления и позволяет оператору летать и смотреть на мир с высоты птичьего полёта."
	icon = 'icons/obj/drone.dmi'
	icon_state = "fpv_military"
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	/// Base icon state of this drone variant.
	base_icon_state = "fpv_military"
	/// Icon state used by the flying version of this drone.
	var/flying_icon_state = "drone_military"
	/// Whether this drone has a universal mount for payloads.
	var/can_attach_payload = TRUE
	/// Payload attached to the drone: a grenade, a mortar shell or a rocket round. It detonates when the flying drone crashes into something.
	var/obj/item/attached_payload

/obj/item/fpv_drone/get_ru_names()
	return alist(
		NOMINATIVE = "военный квадрокоптер",
		GENITIVE = "военного квадрокоптера",
		DATIVE = "военному квадрокоптеру",
		ACCUSATIVE = "военный квадрокоптер",
		INSTRUMENTAL = "военным квадрокоптером",
		PREPOSITIONAL = "военном квадрокоптере",
	)

/obj/item/fpv_drone/examine(mob/user)
	. = ..()
	if(attached_payload)
		. += span_notice("К квадрокоптеру прикреплён боеприпас: [attached_payload.declent_ru(NOMINATIVE)].")

/obj/item/fpv_drone/update_icon_state()
	icon_state = "[base_icon_state][attached_payload ? "_payload" : ""]"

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
	if(!can_attach_payload && (is_valid_payload(tool) || ismortarcasing(tool)))
		balloon_alert(user, "у квадрокоптера нет крепления для боеприпасов")
		return ITEM_INTERACT_BLOCKING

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
	flying_drone.base_icon_state = flying_icon_state
	flying_drone.icon_state = flying_icon_state
	flying_drone.landing_type = type
	if(attached_payload)
		var/obj/item/payload = attached_payload
		attached_payload = null
		flying_drone.attach_payload(payload)
	flying_drone.start_flight(pilot, controller)
	qdel(src)

/obj/item/fpv_drone/civilian
	name = "civilian quadcopter"
	desc = "Небольшой гражданский квадрокоптер с камерой и четырьмя винтами. Не имеет крепления для боеприпасов. Привязывается к пульту управления и позволяет оператору летать и смотреть на мир с высоты птичьего полёта."
	icon_state = "fpv"
	base_icon_state = "fpv"
	flying_icon_state = "drone"
	can_attach_payload = FALSE

/obj/item/fpv_drone/civilian/get_ru_names()
	return alist(
		NOMINATIVE = "гражданский квадрокоптер",
		GENITIVE = "гражданского квадрокоптера",
		DATIVE = "гражданскому квадрокоптеру",
		ACCUSATIVE = "гражданский квадрокоптер",
		INSTRUMENTAL = "гражданским квадрокоптером",
		PREPOSITIONAL = "гражданском квадрокоптере",
	)

/// A handheld radio controller used to pair with and fly
/obj/item/fpv_radio_control
	name = "quadcopter radio control"
	desc = "Пульт с экраном и парой стиков, предназначенный для управления квадрокоптером. Сначала привяжите к нему квадрокоптер, ударив пультом по лежащему на полу квадрокоптеру, затем активируйте пульт в руке. Чтобы видеть мир через камеру квадрокоптера, привяжите к пульту очки оператора, ударив пультом по очкам."
	icon = 'icons/obj/drone.dmi'
	icon_state = "radio_control"
	w_class = WEIGHT_CLASS_SMALL
	gender = MALE
	/// Weak reference to the drone item currently paired with this controller. Cleared when the drone is destroyed or launched.
	var/datum/weakref/paired_drone_ref
	/// Weak reference to the operator glasses currently linked to this controller, if any.
	var/datum/weakref/linked_glasses_ref
	/// Flying drone currently controlled through this controller, if any.
	var/mob/fpv_drone/flying_drone

/obj/item/fpv_radio_control/get_ru_names()
	return alist(
		NOMINATIVE = "пульт управления квадрокоптером",
		GENITIVE = "пульта управления квадрокоптером",
		DATIVE = "пульту управления квадрокоптером",
		ACCUSATIVE = "пульт управления квадрокоптером",
		INSTRUMENTAL = "пультом управления квадрокоптером",
		PREPOSITIONAL = "пульте управления квадрокоптером",
	)

/obj/item/fpv_radio_control/examine(mob/user)
	. = ..()
	var/obj/item/fpv_drone/paired_drone = paired_drone_ref?.resolve()
	if(QDELETED(paired_drone))
		paired_drone_ref = null
		paired_drone = null
	if(paired_drone)
		. += span_notice("К пульту привязан [paired_drone.declent_ru(NOMINATIVE)].")
	else
		. += span_notice("К пульту не привязан ни один квадрокоптер.")
	var/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/glasses = linked_glasses_ref?.resolve()
	if(QDELETED(glasses))
		linked_glasses_ref = null
		glasses = null
	if(glasses)
		. += span_notice("К пульту привязаны [glasses.declent_ru(NOMINATIVE)].")


/obj/item/fpv_radio_control/update_overlays()
	. = ..()
	if(!paired_drone_ref && !flying_drone)
		return
	. += mutable_appearance(initial(icon), "radio_control_link")

/obj/item/fpv_radio_control/attack_self(mob/user)
	if(flying_drone)
		balloon_alert(user, "квадрокоптер уже в воздухе")
		return
	var/obj/item/fpv_drone/paired_drone = paired_drone_ref?.resolve()
	if(QDELETED(paired_drone))
		paired_drone_ref = null
		paired_drone = null
		update_appearance(UPDATE_OVERLAYS)
	if(!paired_drone)
		balloon_alert(user, "пульт не привязан")
		return
	if(!isturf(paired_drone.loc))
		balloon_alert(user, "положите квадрокоптер на пол")
		return

	paired_drone.launch(src, user)


/obj/item/fpv_radio_control/proc/link_drone(obj/item/fpv_drone/drone, mob/user)
	if(flying_drone)
		balloon_alert(user, "сначала посадите квадрокоптер")
		return
	var/obj/item/fpv_drone/old_drone = paired_drone_ref?.resolve()
	if(old_drone == drone)
		return

	if(old_drone)
		UnregisterSignal(old_drone, COMSIG_QDELETING)

	paired_drone_ref = WEAKREF(drone)
	RegisterSignal(drone, COMSIG_QDELETING, PROC_REF(on_paired_drone_deleted))
	if(user)
		balloon_alert(user, "квадрокоптер привязан")
	update_appearance(UPDATE_OVERLAYS)


/obj/item/fpv_radio_control/proc/on_paired_drone_deleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_QDELETING)
	paired_drone_ref = null
	update_appearance(UPDATE_OVERLAYS)


/// Links these glasses to the controller, replacing and unlinking any previous pair.
/// Shows a balloon alert to `user` when it is provided. Returns nothing.
/obj/item/fpv_radio_control/proc/link_glasses(obj/item/clothing/glasses/sunglasses/fpv_drone_operator/glasses, mob/user)
	if(IS_WEAKREF_OF(glasses, linked_glasses_ref))
		if(user)
			balloon_alert(user, "очки уже привязаны")
		return
	unlink_glasses()
	linked_glasses_ref = WEAKREF(glasses)
	glasses.link_controller(src)
	if(user)
		balloon_alert(user, "очки привязаны")


/// Clears the glasses link on both the controller and the glasses. Returns nothing.
/obj/item/fpv_radio_control/proc/unlink_glasses()
	var/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/glasses = linked_glasses_ref?.resolve()
	linked_glasses_ref = null
	if(QDELETED(glasses))
		return
	if(IS_WEAKREF_OF(src, glasses.paired_controller_ref))
		glasses.paired_controller_ref = null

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
	unlink_glasses()
	if(paired_drone_ref)
		var/obj/item/fpv_drone/paired_drone = paired_drone_ref.resolve()
		if(paired_drone)
			UnregisterSignal(paired_drone, COMSIG_QDELETING)
		paired_drone_ref = null
	return ..()

/// Sunglasses that receive the camera feed of a linked quadcopter.
/obj/item/clothing/glasses/sunglasses/fpv_drone_operator
	name = "quadcopter operator glasses"
	desc = "Солнцезащитные очки со встроенным приёмником видеосигнала. Привязываются к пульту управления ударом пульта по очкам и позволяют оператору видеть мир через камеру квадрокоптера."
	icon_state = "googles"
	item_state = "googles"
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/eyes.dmi',
	)
	/// Weak reference to the controller these glasses are linked to.
	var/datum/weakref/paired_controller_ref

/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/get_ru_names()
	return alist(
		NOMINATIVE = "очки оператора квадрокоптера",
		GENITIVE = "очков оператора квадрокоптера",
		DATIVE = "очкам оператора квадрокоптера",
		ACCUSATIVE = "очки оператора квадрокоптера",
		INSTRUMENTAL = "очками оператора квадрокоптера",
		PREPOSITIONAL = "очках оператора квадрокоптера",
	)

/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!istype(tool, /obj/item/fpv_radio_control))
		return ..()
	var/obj/item/fpv_radio_control/controller = tool
	controller.link_glasses(src, user)
	return ITEM_INTERACT_SUCCESS

/// Links these glasses to `controller`, unlinking them from any previous controller. Returns nothing.
/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/proc/link_controller(obj/item/fpv_radio_control/controller)
	var/obj/item/fpv_radio_control/old_controller = paired_controller_ref?.resolve()
	if(!QDELETED(old_controller) && old_controller != controller)
		old_controller.unlink_glasses()
	paired_controller_ref = WEAKREF(controller)

/// Clears the controller link on both the glasses and the controller. Returns nothing.
/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/proc/unlink_controller()
	var/obj/item/fpv_radio_control/controller = paired_controller_ref?.resolve()
	paired_controller_ref = null
	if(QDELETED(controller))
		return
	if(IS_WEAKREF_OF(src, controller.linked_glasses_ref))
		controller.linked_glasses_ref = null

/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/Destroy()
	unlink_controller()
	return ..()

/// The flying body of a quadcopter.
/mob/fpv_drone
	name = "quadcopter"
	desc = "Небольшой квадрокоптер с камерой на подвесе. Винты задорно гудят."
	icon = 'icons/obj/drone.dmi'
	icon_state = "drone_military"
	layer = FLY_LAYER
	movement_type = FLYING
	set_dir_on_move = FALSE
	/// Base icon state of the current drone variant.
	base_icon_state = "drone_military"
	/// Type of the item created when this drone lands.
	var/landing_type = /obj/item/fpv_drone
	/// Position is set by shifting pixel offsets, so any gliding would move the sprite twice.
	glide_size = 0
	animate_movement = NO_STEPS
	/// Current velocity vector in pixels per second.
	var/vector/velocity
	/// Maximum absolute velocity along a single axis, in pixels per second.
	var/max_speed = 128
	/// Acceleration gained while the matching thrust key is held, in pixels per second squared.
	var/acceleration = 160
	/// Minimum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_min = 10
	/// Maximum brute damage dealt to a mob the drone crashes into.
	var/collision_damage_max = 15
	/// Current hull integrity.
	var/health = 25
	/// Maximum hull integrity.
	var/max_health = 25
	/// Payload attached to the flying drone. Detonated when the drone crashes.
	var/obj/item/attached_payload
	/// Absolute-pixel trajectory used to move the drone without manual pixel shifting.
	var/datum/point_precise/vector/trajectory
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
	/// Action button that detonates the attached payload.
	var/datum/action/innate/fpv_drone_detonate/detonate_action
	/// Guards against re-entering flight teardown from several paths at once.
	var/ending_flight = FALSE
	/// Whether the drone is currently coasting through open space, where thrust controls do nothing.
	var/space_coasting = FALSE
	/// Current signal interference level: FPV_SIGNAL_LEVEL_NONE, FPV_SIGNAL_LEVEL_WEAK, FPV_SIGNAL_LEVEL_STRONG or FPV_SIGNAL_LEVEL_BLIND.
	var/signal_level = FPV_SIGNAL_LEVEL_NONE
	/// Whether the pilot is currently viewing the world through the drone camera.
	var/camera_link_active = FALSE

/mob/fpv_drone/Initialize(mapload)
	. = ..()
	velocity = vector(0, 0)
	health = max_health

/mob/fpv_drone/get_ru_names()
	return alist(
		NOMINATIVE = "квадрокоптер",
		GENITIVE = "квадрокоптера",
		DATIVE = "квадрокоптеру",
		ACCUSATIVE = "квадрокоптер",
		INSTRUMENTAL = "квадрокоптером",
		PREPOSITIONAL = "квадрокоптере",
	)

/mob/fpv_drone/examine(mob/user)
	. = ..()
	if(attached_payload)
		. += span_notice("К квадрокоптеру прикреплён боеприпас: [attached_payload.declent_ru(NOMINATIVE)].")

/// The pilot must not walk while flying the drone.
/mob/fpv_drone/keyLoop(client/user)
	return FALSE

/mob/fpv_drone/update_icon_state()
	icon_state = "[base_icon_state][attached_payload ? "_payload" : ""]"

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

/mob/fpv_drone/proc/start_flight(mob/new_pilot, obj/item/fpv_radio_control/controller)
	pilot = new_pilot
	controller_ref = WEAKREF(controller)
	controller.flying_drone = src

	RegisterSignal(pilot, COMSIG_QDELETING, PROC_REF(on_pilot_gone))
	RegisterSignal(pilot, COMSIG_MOB_LOGOUT, PROC_REF(on_pilot_gone))
	RegisterSignal(controller, COMSIG_QDELETING, PROC_REF(on_controller_gone))

	exit_action = new /datum/action/innate/fpv_drone_exit(src)
	exit_action.Grant(pilot)

	if(attached_payload)
		detonate_action = new /datum/action/innate/fpv_drone_detonate(src)
		detonate_action.Grant(pilot)

	pilot_pixel_x = pilot.client?.pixel_x || 0
	pilot_pixel_y = pilot.client?.pixel_y || 0
	trajectory = new /datum/point_precise/vector(src, null, null, null, null, 0, 0)
	pilot.set_focus(src)
	update_camera_link(force = TRUE)
	flight_sound = new(src, TRUE)
	SSremote_control_drones.active_drones += src
	to_chat(pilot, span_notice("Вы подключаетесь к квадрокоптеру. WASD управляют тягой: квадрокоптер набирает скорость и не останавливается сам. Чтобы посадить квадрокоптер, нажмите кнопку сверху."))
	if(!camera_link_active)
		to_chat(pilot, span_notice("Очки оператора не привязаны к пульту или не надеты — вы управляете квадрокоптером без вида с камеры."))

/// Advances one tick of flight. Called by [/datum/controller/subsystem/remote_control_drones].
/mob/fpv_drone/proc/physics_tick(seconds_per_tick)
	if(ending_flight)
		return
	if(!pilot || QDELETED(pilot) || !pilot.client)
		emergency_land()
		return

	update_camera_link()
	if(update_signal_effects())
		return

	var/now_coasting = !can_maneuver()
	if(now_coasting != space_coasting)
		space_coasting = now_coasting
		if(!QDELETED(pilot))
			if(space_coasting)
				to_chat(pilot, span_warning("В открытом космосе квадрокоптер не слушается управления и летит по инерции."))
			else
				to_chat(pilot, span_notice("Управление квадрокоптером восстановлено."))

	var/thrust = space_coasting ? NONE : get_thrust()
	if(thrust)
		var/acceleration_step = acceleration * seconds_per_tick
		velocity += dir2vector(thrust) * acceleration_step
		velocity = clamp(velocity, vector(-max_speed, -max_speed), vector(max_speed, max_speed))

	update_flight_dir()
	advance_position(seconds_per_tick)

/mob/fpv_drone/proc/get_signal_distance()
	if(QDELETED(pilot) || z != pilot.z)
		return FPV_SIGNAL_LOST_DISTANCE
	return get_dist(src, pilot)

/// Returns the operator glasses linked to this drone's controller, if they still exist.
/mob/fpv_drone/proc/get_linked_glasses()
	var/obj/item/fpv_radio_control/controller = controller_ref?.resolve()
	if(QDELETED(controller))
		controller_ref = null
		return null
	var/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/glasses = controller.linked_glasses_ref?.resolve()
	if(QDELETED(glasses))
		controller.linked_glasses_ref = null
		return null
	return glasses

/// Whether the pilot wears glasses linked to this drone's controller.
/mob/fpv_drone/proc/has_camera_link()
	if(!pilot || QDELETED(pilot))
		return FALSE
	var/obj/item/clothing/glasses/sunglasses/fpv_drone_operator/glasses = get_linked_glasses()
	if(QDELETED(glasses))
		return FALSE
	return pilot.get_item_by_slot(ITEM_SLOT_EYES) == glasses

/// Moves the pilot's view and pixel offsets between their own eyes and the drone camera.
/mob/fpv_drone/proc/update_camera_link(force = FALSE)
	if(!pilot || QDELETED(pilot))
		return
	var/new_state = has_camera_link()
	if(!force && new_state == camera_link_active)
		return
	camera_link_active = new_state
	signal_level = FPV_SIGNAL_LEVEL_NONE
	if(!pilot.client)
		return
	if(camera_link_active)
		pilot.reset_perspective(src)
		pilot.client.pixel_x = pilot_pixel_x + pixel_x
		pilot.client.pixel_y = pilot_pixel_y + pixel_y
		return
	pilot.reset_perspective(pilot)
	pilot.client.pixel_x = pilot_pixel_x
	pilot.client.pixel_y = pilot_pixel_y
	pilot.clear_fullscreen("fpv_signal_backdrop", 0)
	pilot.clear_fullscreen("fpv_signal_noise", 0)

/mob/fpv_drone/proc/update_signal_effects()
	var/distance = get_signal_distance()
	if(distance >= FPV_SIGNAL_LOST_DISTANCE)
		if(!QDELETED(pilot))
			to_chat(pilot, span_userdanger("Сигнал с квадрокоптером потерян!"))
		emergency_land()
		return TRUE

	if(!camera_link_active)
		return FALSE

	var/new_level = FPV_SIGNAL_LEVEL_NONE
	switch(distance)
		if(FPV_SIGNAL_WEAK_DISTANCE to (FPV_SIGNAL_STRONG_DISTANCE - 1))
			new_level = FPV_SIGNAL_LEVEL_WEAK
		if(FPV_SIGNAL_STRONG_DISTANCE to FPV_SIGNAL_BLIND_DISTANCE)
			new_level = FPV_SIGNAL_LEVEL_STRONG
		if((FPV_SIGNAL_BLIND_DISTANCE + 1) to (FPV_SIGNAL_LOST_DISTANCE - 1))
			new_level = FPV_SIGNAL_LEVEL_BLIND

	if(new_level == signal_level)
		return FALSE
	var/old_level = signal_level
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
	if(old_level == FPV_SIGNAL_LEVEL_NONE)
		backdrop.alpha = 0
		noise.alpha = 0
	animate(backdrop, alpha = backdrop_alpha, time = 1 SECONDS, flags = ANIMATION_END_NOW)
	animate(noise, alpha = noise_alpha, time = 1 SECONDS, flags = ANIMATION_END_NOW)
	return FALSE

/mob/fpv_drone/proc/get_thrust()
	var/client/pilot_client = pilot?.client
	if(!pilot_client)
		return NONE

	return pilot_client.intended_direction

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

	var/speed = velocity.size
	if(speed < 0.1)
		return

	trajectory.set_speed(speed * seconds_per_tick)
	trajectory.set_angle(delta_to_angle(velocity.x, velocity.y))
	trajectory.increment()

	var/turf/old_turf = loc
	var/turf/destination = trajectory.return_turf()
	if(destination != loc && !try_step(destination))
		return

	var/new_px = floor(trajectory.return_px())
	var/new_py = floor(trajectory.return_py())
	var/client/pilot_client = camera_link_active ? pilot?.client : null
	if(old_turf && loc != old_turf)
		var/shift_x = (x - old_turf.x) * ICON_SIZE_X
		var/shift_y = (y - old_turf.y) * ICON_SIZE_Y
		pixel_x -= shift_x
		pixel_y -= shift_y
		if(pilot_client)
			pilot_client.pixel_x -= shift_x
			pilot_client.pixel_y -= shift_y
	animate(src, pixel_x = new_px, pixel_y = new_py, time = world.tick_lag, flags = ANIMATION_END_NOW)
	if(pilot_client)
		animate(pilot_client, pixel_x = pilot_pixel_x + new_px, pixel_y = pilot_pixel_y + new_py, time = world.tick_lag, flags = ANIMATION_END_NOW)

/mob/fpv_drone/proc/try_step(turf/destination)
	if(!destination)
		crash()
		return FALSE

	var/direction = get_dir(src, destination)
	if(!destination.CanPass(src, direction))
		Bump(destination)
		return FALSE

	for(var/atom/movable/obstacle as anything in destination)
		if(obstacle == src)
			continue
		if(!obstacle.CanPass(src, direction))
			Bump(obstacle)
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

/mob/fpv_drone/bullet_act(obj/projectile/projectile, def_zone)
	. = ..()
	if(ending_flight || QDELETED(src) || projectile.nodamage || projectile.damage <= 0)
		return
	if(projectile.damage_type != BRUTE && projectile.damage_type != BURN)
		return

	health -= projectile.damage
	if(health <= 0)
		shot_down()
		return

	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] дёргается от попадания!"))

/mob/fpv_drone/proc/crash_into_mob(mob/living/victim)
	if(ending_flight || QDELETED(victim))
		return

	if(pilot && !QDELETED(pilot))
		add_attack_logs(pilot, victim, "quadcopter collision")

	victim.apply_damage(rand(collision_damage_min, collision_damage_max), BRUTE, victim.get_random_valid_zone(even_weights = TRUE))
	crash()

/// Drops the drone to the floor and disconnects it from the controller.
/mob/fpv_drone/proc/fall()
	if(ending_flight)
		return
	if(!QDELETED(pilot))
		to_chat(pilot, span_warning("Квадрокоптер врезается в препятствие и падает на пол. Связь с пультом потеряна."))
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] врезается в препятствие и падает."))
	finish_flight(land = TRUE, link_controller = FALSE)
	qdel(src)

/// Drops or destroys the drone after it is shot down, detonating the payload if present.
/mob/fpv_drone/proc/shot_down()
	if(ending_flight)
		return

	if(!attached_payload)
		if(!QDELETED(pilot))
			to_chat(pilot, span_warning("Квадрокоптер сбит и падает на пол. Связь с пультом потеряна."))
		visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] сбит и падает."))
		finish_flight(land = TRUE, link_controller = FALSE)
		qdel(src)
		return

	var/turf/impact_turf = get_turf(src)
	var/obj/item/payload = detach_payload(impact_turf)
	if(!QDELETED(pilot))
		to_chat(pilot, span_userdanger("Квадрокоптер сбит, боеприпас детонирует!"))
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] сбит, и боеприпас детонирует!"))
	do_sparks(3, TRUE, src)
	playsound(src, 'sound/effects/sparks4.ogg', 50, TRUE)
	finish_flight(land = FALSE)
	if(payload && impact_turf)
		detonate_payload(payload, impact_turf)
	qdel(src)

/// Destroys the drone after it hits an obstacle
/mob/fpv_drone/proc/crash()
	if(ending_flight)
		return
	if(!attached_payload)
		fall()
		return
	var/turf/impact_turf = get_turf(src)
	var/obj/item/payload = detach_payload(impact_turf)
	if(!QDELETED(pilot))
		to_chat(pilot, span_userdanger("Квадрокоптер врезается в препятствие и разлетается на куски!"))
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
		to_chat(previous_pilot, span_notice("Вы отключаетесь от управления квадрокоптером."))
	qdel(src)

/mob/fpv_drone/proc/emergency_land()
	if(ending_flight)
		return
	finish_flight(land = TRUE)
	qdel(src)

/mob/fpv_drone/proc/finish_flight(land = TRUE, link_controller = TRUE)
	if(ending_flight)
		return
	ending_flight = TRUE
	SSremote_control_drones.active_drones -= src
	camera_link_active = FALSE

	var/mob/previous_pilot = pilot
	pilot = null
	if(!QDELETED(previous_pilot))
		UnregisterSignal(previous_pilot, list(COMSIG_QDELETING, COMSIG_MOB_LOGOUT))
		if(exit_action)
			exit_action.Remove(previous_pilot)
		if(detonate_action)
			detonate_action.Remove(previous_pilot)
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
	QDEL_NULL(detonate_action)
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

	var/obj/item/fpv_drone/landed_drone = new landing_type(landing_turf)
	landed_drone.setDir(dir)
	if(attached_payload)
		var/obj/item/payload = attached_payload
		attached_payload = null
		update_icon(UPDATE_ICON_STATE)
		landed_drone.attach_payload(payload)
	if(link_controller && !QDELETED(controller))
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
	name = "Покинуть квадрокоптер"
	button_icon_state = "camera_off"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/fpv_drone_exit/Activate()
	var/mob/fpv_drone/drone = target
	if(QDELETED(drone) || !istype(drone))
		return
	drone.land_and_exit()

/// Action button that detonates the attached payload.
/datum/action/innate/fpv_drone_detonate
	name = "Подорвать квадрокоптер"
	button_icon_state = "detonate_rcds"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/innate/fpv_drone_detonate/Activate()
	var/mob/fpv_drone/drone = target
	if(QDELETED(drone) || !istype(drone))
		return
	drone.crash()


/obj/item/storage/box/civilian_fpv
	name = "civilian quadcopter kit"

/obj/item/storage/box/civilian_fpv/get_ru_names()
	return alist(
		NOMINATIVE = "гражданский набор квадрокоптера",
		GENITIVE = "гражданского набора квадрокоптера",
		DATIVE = "гражданскому набору квадрокоптера",
		ACCUSATIVE = "гражданский набор квадрокоптера",
		INSTRUMENTAL = "гражданским набором квадрокоптера",
		PREPOSITIONAL = "гражданском наборе квадрокоптера",
	)

/obj/item/storage/box/civilian_fpv/populate_contents()
	new /obj/item/fpv_radio_control(src)
	new /obj/item/clothing/glasses/sunglasses/fpv_drone_operator(src)
	new /obj/item/fpv_drone/civilian(src)

#undef FPV_SIGNAL_WEAK_DISTANCE
#undef FPV_SIGNAL_STRONG_DISTANCE
#undef FPV_SIGNAL_BLIND_DISTANCE
#undef FPV_SIGNAL_LOST_DISTANCE
#undef FPV_SIGNAL_LEVEL_NONE
#undef FPV_SIGNAL_LEVEL_WEAK
#undef FPV_SIGNAL_LEVEL_STRONG
#undef FPV_SIGNAL_LEVEL_BLIND
