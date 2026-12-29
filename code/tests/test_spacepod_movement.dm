/// Test spacepod subtype that counts Bump calls and overrides rotation input.
/obj/spacepod/template/one_engine/civilian/movement_test
	var/bump_count = 0
	/// Test rotation input; null falls back to the pilot's Q/E keys
	var/rotation_input_override = null

/obj/spacepod/template/one_engine/civilian/movement_test/Bump(atom/bumped_atom)
	bump_count++
	return ..()

/// Returns the test rotation input override or falls back to the parent pilot keys.
/obj/spacepod/template/one_engine/civilian/movement_test/get_rotation_input()
	if(!isnull(rotation_input_override))
		if(!is_pilot_valid() || !systems?.can_maneuver())
			return 0
		return rotation_input_override
	return ..()

/// Dense anchored obstacle for spacepod movement tests.
/obj/structure/spacepod_movement_blocker
	density = TRUE
	anchored = TRUE

/// Shared setup for smooth spacepod movement tests.
/datum/unit_test/room_test/spacepod_movement
	abstract_type = /datum/unit_test/room_test/spacepod_movement

/// Gives the pod maximum enabled engine thrust, a north-facing hull and a pilot.
/datum/unit_test/room_test/spacepod_movement/proc/prepare_moving_pod(obj/spacepod/pod, mob/living/pilot)
	pod.pod_speed_coeff = 1
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	set_engine_rpm(pod, TRUE)
	for(var/obj/item/spacepod_module/fuel_tank/engine/engine as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
		if(!engine.is_apu())
			engine.enable = TRUE
	pod.add_occupant(pilot, as_pilot = TRUE)

/// Returns the pod's gyroscope module.
/datum/unit_test/room_test/spacepod_movement/proc/get_pod_gyro(obj/spacepod/pod)
	for(var/obj/item/spacepod_module/gyroscope/gyro as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_GYRO))
		return gyro
	return null

/// Enables the pod's gyroscope so the hull can rotate.
/datum/unit_test/room_test/spacepod_movement/proc/enable_pod_gyro(obj/spacepod/pod)
	for(var/obj/item/spacepod_module/gyroscope/gyro as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_GYRO))
		gyro.enable = TRUE
		gyro.current_rpm = gyro.max_rpm

/// Sets the pod velocity from per-tick pixel components.
/datum/unit_test/room_test/spacepod_movement/proc/set_pod_velocity_px_per_tick(obj/spacepod/pod, velocity_x, velocity_y)
	var/ticks_per_second = (1 SECONDS) / world.tick_lag
	pod.velocity = vector(velocity_x * ticks_per_second, velocity_y * ticks_per_second)

/// Aligns the pod's pixel position with its current turf and resets residual motion state.
/datum/unit_test/room_test/spacepod_movement/proc/align_pod_to_tile(obj/spacepod/pod)
	pod.stop_spacepod_movement()
	pod.pos_x = (pod.x - 1) * ICON_SIZE_X
	pod.pos_y = (pod.y - 1) * ICON_SIZE_Y
	pod.update_pod_visuals(null, TRUE, TRUE)

/// Sets every non-APU engine of the pod to maximum or zero RPM.
/datum/unit_test/room_test/spacepod_movement/proc/set_engine_rpm(obj/spacepod/pod, at_maximum)
	for(var/obj/item/spacepod_module/fuel_tank/engine/engine as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
		if(engine.is_apu())
			continue
		engine.current_rpm = at_maximum ? engine.max_rpm : 0

/// Returns the pod's main non-APU engine.
/datum/unit_test/room_test/spacepod_movement/proc/get_main_engine(obj/spacepod/pod)
	for(var/obj/item/spacepod_module/fuel_tank/engine/engine as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
		if(engine.is_apu())
			continue
		return engine
	return null

/// Checks the pixel-per-tick speed formula, its clamps and the effects of gravity and mass.
/datum/unit_test/room_test/spacepod_movement/speed_calculation/Run()
	var/obj/spacepod/template/one_engine/civilian/pod = allocate(/obj/spacepod/template/one_engine/civilian)
	TEST_ASSERT_EQUAL(pod.get_current_speed_px_per_tick(0), 0, "A pod without thrust must not move")
	TEST_ASSERT_EQUAL(pod.get_current_speed_px_per_tick(-100), 0, "Negative thrust must not move the pod")

	var/mass = pod.systems.get_total_mass()
	TEST_ASSERT_EQUAL(pod.get_current_speed_px_per_tick(mass * 100), POD_MOVE_MAX_SPEED_PX, "Excessive thrust must be clamped to the maximum speed")
	TEST_ASSERT_EQUAL(pod.get_current_speed_px_per_tick(1), POD_MOVE_MIN_SPEED_PX, "Tiny thrust must be clamped to the minimum speed")

	var/medium_speed = pod.get_current_speed_px_per_tick(1000)
	TEST_ASSERT(medium_speed > POD_MOVE_MIN_SPEED_PX && medium_speed < POD_MOVE_MAX_SPEED_PX, "Medium thrust must give a speed between the clamps")
	TEST_ASSERT(pod.get_current_speed_px_per_tick(2000) > medium_speed, "More thrust must increase the speed")

	var/obj/item/spacepod_module/fuel_tank/engine/engine
	for(var/obj/item/spacepod_module/fuel_tank/engine/found_engine as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_ENGINE))
		if(!found_engine.is_apu())
			engine = found_engine
			break
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm
	var/thrust_without_gravity = pod.systems.get_total_thrust(FALSE)
	var/thrust_with_gravity = pod.systems.get_total_thrust(TRUE)
	TEST_ASSERT_EQUAL(thrust_with_gravity, thrust_without_gravity / POD_GRAVITY_SPEED_MOD, "Gravity must divide engine thrust")
	TEST_ASSERT(pod.get_current_speed_px_per_tick(thrust_with_gravity) < pod.get_current_speed_px_per_tick(thrust_without_gravity), "Gravity must slow the pod down")

	var/obj/item/spacepod_module/armor/light/armor = allocate(/obj/item/spacepod_module/armor/light, pod)
	TEST_ASSERT(pod.systems.add_module(pod, armor), "Could not install the armor module for the mass check")
	TEST_ASSERT(pod.get_current_speed_px_per_tick(1000) < medium_speed, "Extra mass must lower the speed")

/// Checks that the pod moves smoothly between tiles in pixel steps.
/datum/unit_test/room_test/spacepod_movement/smooth_tile_crossing/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	var/speed = pod.get_current_speed_px_per_tick(pod.systems.get_total_thrust(!pod.no_gravity(pod.loc)))
	TEST_ASSERT(speed > 0, "The engine must provide positive speed")
	set_pod_velocity_px_per_tick(pod, speed, 0)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(pod.active_moving && (SSspacepods.active_pods[pod]), "relaymove() must add the pod to the active subsystem list")

	pod.spacepod_step(1)
	TEST_ASSERT(abs((pod.pos_x - start_pos_x) - speed) < 0.001, "One tick must move the pod by exactly one tick of speed")
	TEST_ASSERT_EQUAL(pod.loc, start_turf, "The pod crossed the tile border before the full tile was travelled")
	var/offset_after_first_tick = pod.get_pod_pixel_offset_x()
	TEST_ASSERT(offset_after_first_tick > 0 && offset_after_first_tick < ICON_SIZE_X, "The pod must shift inside its tile without changing loc")

	var/steps = 1
	while(pod.loc == start_turf && steps < 10)
		pod.spacepod_step(1)
		steps++
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod did not cross the tile border after 32 pixels")
	TEST_ASSERT(steps > 1, "The pod must not cross the tile border on the first tick")
	TEST_ASSERT(pod.pos_x >= start_pos_x + ICON_SIZE_X - 0.001, "The pod did not reach the next tile position")
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "The pod loc must match its pixel position after crossing")
	var/offset_after_crossing = pod.get_pod_pixel_offset_x()
	TEST_ASSERT(offset_after_crossing >= 0 && offset_after_crossing < ICON_SIZE_X, "The pod pixel offset must stay inside the tile after crossing")
	pod.stop_spacepod_movement()

/// Checks that a blocked tile crossing stops the pod, clamps the position and does not spam Bump.
/datum/unit_test/room_test/spacepod_movement/blocked_by_structure/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	var/turf/blocked_turf = locate(start_turf.x + 2, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	for(var/i in 1 to 3)
		pod.spacepod_step(1)

	TEST_ASSERT_EQUAL(pod.loc, start_turf, "The pod must not enter a blocked tile")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x, "The 2x2 pod box must not move into the adjacent blocked tile")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "A blocked move must bump only once per retry delay")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "A fully blocked pod must clear its velocity")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "Repeated ticks while blocked must not spam Bump")
	pod.stop_spacepod_movement()

/// Checks that a blocked clamp crossing a tile border still moves loc and keeps pos/pixel invariant.
/datum/unit_test/room_test/spacepod_movement/clamped_crossing_keeps_tile_invariant/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	pod.pod_speed_coeff = 1000

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	var/thrust = pod.systems.get_total_thrust(!pod.no_gravity(pod.loc))
	TEST_ASSERT_EQUAL(pod.get_current_speed_px_per_tick(thrust), POD_MOVE_MIN_SPEED_PX, "The regression requires the minimum speed")
	set_pod_velocity_px_per_tick(pod, POD_MOVE_MIN_SPEED_PX, 0)

	var/turf/blocked_turf = locate(start_turf.x + 3, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	// Put the lower-left corner 0.6 px before the tile border, so the minimum-speed step crosses it.
	pod.pos_x = start_pos_x + ICON_SIZE_X - 0.6
	pod.update_pod_pixel_position(null, TRUE)
	TEST_ASSERT(pod.get_pod_pixel_offset_x() >= 0 && pod.get_pod_pixel_offset_x() < ICON_SIZE_X, "Initial pixel offset must be inside the tile")
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "Initial position must match loc")

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "pos_x crossing must move loc with it")
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod must enter the free tile before the blocker")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x + ICON_SIZE_X, "The pod box must stop on the blocker border")
	var/offset_x = pod.get_pod_pixel_offset_x()
	TEST_ASSERT(offset_x >= 0 && offset_x < ICON_SIZE_X, "The pod pixel offset must stay inside 0..31")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "The blocker must bump once during the crossing")

	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "Repeated step must keep pos and loc consistent")
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "Repeated step must not enter the blocker tile")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x + ICON_SIZE_X, "Repeated step must not move into the blocker")
	TEST_ASSERT_EQUAL(pod.get_pod_pixel_offset_x(), 0, "Repeated step must keep the pixel offset consistent")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "Repeated step must not spam Bump")
	pod.stop_spacepod_movement()

/// Checks that a blocker one tile past the 2x2 box allows crossing one tile, then stops.
/datum/unit_test/room_test/spacepod_movement/blocked_one_tile_ahead/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	set_pod_velocity_px_per_tick(pod, POD_MOVE_MAX_SPEED_PX, 0)
	var/turf/blocked_turf = locate(start_turf.x + 3, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.loc, start_turf, "The pod crossed its tile before moving a full tile of pixels")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x + POD_MOVE_MAX_SPEED_PX, "The first tick must shift the pod inside its tile")

	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod must cross into the free tile")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x + ICON_SIZE_X, "The pod must complete one tile of travel")

	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod must stop at the blocker behind the free tile")
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x + ICON_SIZE_X, "The pod box must stop on the blocker border")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "The blocker must bump once")
	pod.stop_spacepod_movement()

/// Checks that a two-tile-high corridor lets the 2x2 pod move along it.
/datum/unit_test/room_test/spacepod_movement/two_tile_corridor/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)

	var/turf/start_turf = pod.loc
	for(var/offset_x in 2 to 3)
		for(var/offset_y in list(-1, 2))
			var/turf/wall_turf = locate(start_turf.x + offset_x, start_turf.y + offset_y, start_turf.z)
			TEST_ASSERT_NOTNULL(wall_turf, "Could not find a turf for the corridor wall")
			allocate(/obj/structure/spacepod_movement_blocker, wall_turf)

	set_pod_velocity_px_per_tick(pod, POD_MOVE_MAX_SPEED_PX, 0)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod must move through the two-tile corridor")
	TEST_ASSERT_EQUAL(pod.bump_count, 0, "Side walls must not block the pod inside the corridor")
	pod.stop_spacepod_movement()

/// Counts COMSIG_SPACEPOD_MOVED signals emitted by a pod.
/datum/unit_test/room_test/spacepod_movement/movement_signal
	var/moved_signals = 0

/datum/unit_test/room_test/spacepod_movement/movement_signal/proc/on_spacepod_moved(datum/source)
	SIGNAL_HANDLER
	moved_signals++

/// Checks that the movement signal fires every ~32 pixels and never while fully blocked.
/datum/unit_test/room_test/spacepod_movement/movement_signal/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	RegisterSignal(pod, COMSIG_SPACEPOD_MOVED, PROC_REF(on_spacepod_moved))
	set_pod_velocity_px_per_tick(pod, POD_MOVE_MAX_SPEED_PX, 0)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(moved_signals, 0, "The movement signal fired before 32 pixels of travel")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(moved_signals, 1, "The movement signal did not fire after 32 pixels of travel")

	pod.stop_spacepod_movement()
	pod.pos_x = (pod.x - 1) * ICON_SIZE_X
	pod.pos_y = (pod.y - 1) * ICON_SIZE_Y
	pod.update_pod_pixel_position(null, TRUE)
	var/turf/current_turf = pod.loc
	var/turf/blocked_turf = locate(current_turf.x + 2, current_turf.y, current_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input after stopping")
	for(var/i in 1 to 3)
		pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(moved_signals, 1, "The movement signal fired while the pod was blocked")
	pod.stop_spacepod_movement()
	UnregisterSignal(pod, COMSIG_SPACEPOD_MOVED)

/// Checks RPM-driven thrust acceleration, coasting, and smooth idle spindown.
/datum/unit_test/room_test/spacepod_movement/smooth_acceleration/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	pod.pod_speed_coeff = POD_SPEED_COEFF
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	pod.add_occupant(pilot, as_pilot = TRUE)

	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/expected_gain = engine.max_rpm * POD_ENGINE_THROTTLE_RPM_GAIN * seconds_per_tick
	var/idle_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	var/expected_decay = engine.ignition_acceleration * seconds_per_tick
	var/rpm_before = engine.current_rpm
	var/target_px_s = pod.get_current_speed_px_per_tick(pod.systems.get_total_thrust(!pod.no_gravity(pod.loc))) * (1 SECONDS) / world.tick_lag
	var/start_pos_x = pod.pos_x
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	var/first_velocity_step = target_px_s / POD_ACCELERATION_TIME * seconds_per_tick
	TEST_ASSERT(abs(pod.velocity.size - first_velocity_step) < 0.001, "Thrust must accelerate velocity at the configured rate")
	TEST_ASSERT(abs((pod.pos_x - start_pos_x) - pod.velocity.x * seconds_per_tick) < 0.001, "Position must advance by the accelerated velocity")
	TEST_ASSERT(abs((engine.current_rpm - rpm_before) - expected_gain) < 0.001, "Engine RPM must grow at the throttle rate per tick")

	var/previous_rpm = engine.current_rpm
	var/previous_velocity = pod.velocity.size
	for(var/i in 1 to 4)
		var/tick_target_px_s = pod.get_current_speed_px_per_tick(pod.systems.get_total_thrust(!pod.no_gravity(pod.loc))) * (1 SECONDS) / world.tick_lag
		var/tick_start_pos = pod.pos_x
		pod.spacepod_step(1)
		TEST_ASSERT(pod.velocity.size > previous_velocity, "Velocity must grow monotonically while thrusting")
		TEST_ASSERT(pod.velocity.size <= tick_target_px_s + 0.001, "Thrust must not accelerate beyond the current RPM target speed")
		TEST_ASSERT(abs((pod.velocity.size - previous_velocity) - tick_target_px_s / POD_ACCELERATION_TIME * seconds_per_tick) < 0.001, "Velocity gain must match the acceleration formula")
		TEST_ASSERT(abs((pod.pos_x - tick_start_pos) - pod.velocity.x * seconds_per_tick) < 0.001, "Each tick must move by the resulting velocity")
		TEST_ASSERT(engine.current_rpm > previous_rpm, "Engine RPM must grow monotonically while thrusting")
		TEST_ASSERT(abs((engine.current_rpm - previous_rpm) - expected_gain) < 0.001, "RPM growth per tick must match the throttle rate")
		previous_rpm = engine.current_rpm
		previous_velocity = pod.velocity.size

	pod.stop_spacepod_thrust()
	TEST_ASSERT(!pod.active_moving, "Releasing input must stop thrust")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay active for coasting and RPM spindown")

	engine.engine_idle_cooldown = 0
	var/rpm_before_spindown = engine.current_rpm
	var/coasting_velocity = pod.velocity.size
	var/pos_before_coast = pod.pos_x
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.velocity.size - coasting_velocity) < 0.001, "Coasting must preserve velocity")
	TEST_ASSERT(abs((pod.pos_x - pos_before_coast) - pod.velocity.x * seconds_per_tick) < 0.001, "Coasting must move by the preserved velocity")
	TEST_ASSERT(abs((rpm_before_spindown - engine.current_rpm) - expected_decay) < 0.001, "RPM must fall smoothly per tick while coasting")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay active while coasting")

	var/guard = 0
	while(engine.current_rpm > idle_rpm && guard < 100)
		pod.spacepod_step(1)
		guard++
	TEST_ASSERT(abs(engine.current_rpm - idle_rpm) < 0.001, "RPM must return to idle")
	TEST_ASSERT(SSspacepods.active_pods[pod], "Coasting velocity must keep the pod active even at idle RPM")

	pod.velocity = vector(0, 0)
	pod.spacepod_step(1)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must leave the active list once velocity and RPM are stable")

	engine.current_rpm = idle_rpm - expected_decay * 1.5
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "An enabled engine below idle must wake the ticker")
	pod.spacepod_step(1)
	TEST_ASSERT(abs((engine.current_rpm - (idle_rpm - expected_decay * 1.5)) - expected_decay) < 0.001, "RPM must rise smoothly toward idle")
	pod.spacepod_step(1)
	TEST_ASSERT(abs(engine.current_rpm - idle_rpm) < 0.001, "RPM must stop at idle")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must leave the active list at idle")

/// Checks that engine RPM grows smoothly per tick of thrust and not in signal bursts.
/datum/unit_test/room_test/spacepod_movement/engine_rpm_rises_smoothly/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	pod.pod_speed_coeff = 1
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	pod.add_occupant(pilot, as_pilot = TRUE)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/expected_gain = engine.max_rpm * POD_ENGINE_THROTTLE_RPM_GAIN * seconds_per_tick
	var/rpm_before = engine.current_rpm

	pod.spacepod_step(1)
	var/first_gain = engine.current_rpm - rpm_before
	TEST_ASSERT(first_gain > 0, "The active engine must gain RPM while the pod moves")
	TEST_ASSERT(abs(first_gain - expected_gain) < 0.001, "Engine RPM must grow at the per-second throttle rate on each tick")
	TEST_ASSERT(first_gain < engine.max_rpm * 0.15, "Engine RPM must not jump by the old per-move gain")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The moving pod must stay in the active list")

	var/rpm_mid = engine.current_rpm
	pod.spacepod_step(1)
	TEST_ASSERT(abs((engine.current_rpm - rpm_mid) - expected_gain) < 0.001, "Second tick RPM growth must also be smooth")

	var/rpm_before_signal = engine.current_rpm
	SEND_SIGNAL(pod, COMSIG_SPACEPOD_MOVED)
	TEST_ASSERT_EQUAL(engine.current_rpm, rpm_before_signal, "The movement signal must not add RPM in a burst")
	pod.stop_spacepod_movement()

/// Checks that a disabled engine spins down smoothly below idle to zero per tick.
/datum/unit_test/room_test/spacepod_movement/engine_rpm_spindown_below_idle/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/expected_decay = engine.ignition_acceleration * seconds_per_tick
	var/idle_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.enable = FALSE
	engine.current_rpm = expected_decay * 1.5
	TEST_ASSERT(engine.current_rpm < idle_rpm, "The test must start below idle RPM")
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "A disabled engine below idle still needs spindown ticks")

	pod.spacepod_step(1)
	TEST_ASSERT(abs((expected_decay * 1.5 - engine.current_rpm) - expected_decay) < 0.001, "Disabled engine RPM must fall smoothly per tick")
	TEST_ASSERT(engine.current_rpm > 0, "Spindown must not jump straight to zero")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay active while RPM is above zero")

	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(engine.current_rpm, 0, "Disabled engine RPM must reach zero")
	TEST_ASSERT(!(SSspacepods.active_pods[pod]), "The pod must leave the active list after spindown completes")

/// Checks that a blocked pod does not move, does not raise RPM and decelerates smoothly.
/datum/unit_test/room_test/spacepod_movement/blocked_stall_keeps_engine_stable/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	pod.pod_speed_coeff = 1
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * 0.5
	engine.engine_idle_cooldown = 0
	pod.add_occupant(pilot, as_pilot = TRUE)

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	var/turf/blocked_turf = locate(start_turf.x + 2, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/expected_decay = engine.ignition_acceleration * seconds_per_tick
	var/rpm_before = engine.current_rpm
	for(var/i in 1 to 3)
		pod.spacepod_step(1)
		TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x, "A blocked pod must not move")
		TEST_ASSERT(engine.current_rpm < rpm_before, "A blocked pod must not raise engine RPM")
		TEST_ASSERT(abs((rpm_before - engine.current_rpm) - expected_decay) < 0.001, "Blocked engine RPM must decelerate smoothly per tick")
		rpm_before = engine.current_rpm
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "A blocked pod must not spam Bump")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "A blocked pod must not keep thrust velocity")
	pod.stop_spacepod_movement()

/// Checks that thrust accelerates velocity to the RPM target, coasts after release and zeroes tiny velocity.
/datum/unit_test/room_test/spacepod_movement/inertia_acceleration_and_coast/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	pod.pod_speed_coeff = 1000
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm
	pod.add_occupant(pilot, as_pilot = TRUE)

	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/target_px_s = POD_MOVE_MIN_SPEED_PX * (1 SECONDS) / world.tick_lag
	var/start_pos_y = pod.pos_y
	TEST_ASSERT(pod.relaymove(pilot, NORTH), "relaymove() must accept forward input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.y > 0 && abs(pod.velocity.x) < 0.001, "Forward input must accelerate north at rotation 0")
	TEST_ASSERT(pod.velocity.size < target_px_s, "The pod must not reach target speed in one tick")
	TEST_ASSERT(pod.pos_y > start_pos_y, "The pod must start moving from thrust acceleration")

	var/previous_speed = pod.velocity.size
	var/guard = 0
	while(pod.velocity.size < target_px_s - 0.001 && guard < 100)
		pod.spacepod_step(1)
		guard++
		TEST_ASSERT(pod.velocity.size >= previous_speed - 0.001, "Velocity must grow monotonically while accelerating")
		TEST_ASSERT(pod.velocity.size <= target_px_s + 0.001, "Velocity must not exceed the target speed")
		previous_speed = pod.velocity.size
	TEST_ASSERT(abs(pod.velocity.size - target_px_s) < 0.001, "Thrust must reach but not exceed the target speed")

	pod.relaymove(pilot, NONE)
	TEST_ASSERT(!pod.active_moving, "Releasing input must stop thrust")
	TEST_ASSERT(abs(pod.velocity.size - target_px_s) < 0.001, "Releasing input must preserve velocity")
	engine.enable = FALSE
	engine.current_rpm = 0
	var/pos_before_coast = pod.pos_y
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.velocity.size - target_px_s) < 0.001, "Coasting must not change velocity")
	TEST_ASSERT(pod.pos_y > pos_before_coast, "Coasting must keep moving the pod")
	TEST_ASSERT(SSspacepods.active_pods[pod], "Inertia must keep the pod in active_pods")

	pod.velocity = vector(POD_VELOCITY_STOP_EPSILON * 0.5, 0)
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "Velocity below the stop epsilon must be zeroed")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must leave active_pods after velocity and RPM stabilize")

/// Checks local forward/back/strafe axes, reverse thrust, and diagonal normalization.
/datum/unit_test/room_test/spacepod_movement/local_thrust_axes_and_reverse/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	pod.pod_speed_coeff = 1000
	pod.update_pod_visuals(null, TRUE, TRUE)
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm
	pod.add_occupant(pilot, as_pilot = TRUE)

	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	align_pod_to_tile(pod)
	TEST_ASSERT(pod.relaymove(pilot, NORTH), "relaymove() must accept forward input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.y > 0 && abs(pod.velocity.x) < 0.001, "At rotation 0 forward input must thrust north")

	align_pod_to_tile(pod)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept strafe input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.x > 0 && abs(pod.velocity.y) < 0.001, "At rotation 0 right input must thrust east")

	pod.rotation_angle = 90
	pod.update_pod_visuals(null, TRUE, TRUE)
	align_pod_to_tile(pod)
	TEST_ASSERT(pod.relaymove(pilot, NORTH), "relaymove() must accept forward input at rotation 90")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.x > 0 && abs(pod.velocity.y) < 0.001, "At rotation 90 forward input must thrust east")

	align_pod_to_tile(pod)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept strafe input at rotation 90")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.y < 0 && abs(pod.velocity.x) < 0.001, "At rotation 90 right input must thrust south")

	align_pod_to_tile(pod)
	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	pod.velocity = vector(0, 0.8)
	TEST_ASSERT(pod.relaymove(pilot, SOUTH), "relaymove() must accept reverse input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.y > 0 && pod.velocity.y < 0.8, "Reverse thrust must first brake northward velocity")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.y < 0, "Reverse thrust must then turn velocity southward")

	align_pod_to_tile(pod)
	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	TEST_ASSERT(pod.relaymove(pilot, NORTH), "relaymove() must accept forward input for diagonal comparison")
	pod.spacepod_step(1)
	var/axial_speed = pod.velocity.size
	align_pod_to_tile(pod)
	TEST_ASSERT(pod.relaymove(pilot, NORTH|EAST), "relaymove() must accept diagonal input")
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.velocity.size - axial_speed) < 0.001, "Diagonal acceleration must not be faster than axial")
	TEST_ASSERT(pod.velocity.x > 0 && pod.velocity.y > 0, "Diagonal input must thrust on both axes")

/// Checks that stopping, ejecting the pilot and Destroy clean the active subsystem list.
/datum/unit_test/room_test/spacepod_movement/active_list_cleanup/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(pod.active_moving && (SSspacepods.active_pods[pod]), "relaymove() must activate the pod")
	pod.stop_spacepod_movement()
	TEST_ASSERT(!pod.active_moving, "Stopping input must clear active_moving")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay active while engine RPM is above idle")

	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.spacepod_step(1)
	TEST_ASSERT(!(SSspacepods.active_pods[pod]), "The pod must leave the active list when RPM is stabilized at idle")

	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	engine.enable = FALSE
	engine.current_rpm = engine.ignition_acceleration * seconds_per_tick * 1.5
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "A disabled engine with RPM must keep the pod active for spindown")
	pod.spacepod_step(1)
	TEST_ASSERT(engine.current_rpm > 0 && (SSspacepods.active_pods[pod]), "Spindown must continue while RPM is above zero")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(engine.current_rpm, 0, "A disabled engine must spin down to zero")
	TEST_ASSERT(!(SSspacepods.active_pods[pod]), "The pod must leave the active list when RPM stops")

	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	TEST_ASSERT_NOTNULL(LAZYACCESS(pilot._listen_lookup, COMSIG_MOB_KEYDOWN), "Pilot must be listened to for Q/E keydown")
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(pod.active_moving && (SSspacepods.active_pods[pod]), "The pod must be active again")
	pod.velocity = vector(100, 0)
	pod.eject_occupant(pilot)
	TEST_ASSERT(!pod.active_moving, "Ejecting the pilot must stop the pod")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "Ejecting the pilot must clear inertia")
	TEST_ASSERT_NULL(LAZYACCESS(pilot._listen_lookup, COMSIG_MOB_KEYDOWN), "Ejecting the pilot must remove the Q/E keydown listener")
	TEST_ASSERT(!(SSspacepods.active_pods[pod]), "Ejecting the pilot with stable RPM must remove the pod from the active list")

	pod.add_occupant(pilot, as_pilot = TRUE)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input before deletion")
	TEST_ASSERT(pod.active_moving && SSspacepods.active_pods[pod], "The pod must be active before deletion")
	qdel(pod)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Destroy() must remove the pod from the active subsystem list")

/// Checks that Destroy() with a pilot and non-idle RPM leaves no active_pods entry.
/datum/unit_test/room_test/spacepod_movement/destroy_with_pilot_and_active_engine/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	TEST_ASSERT(engine.enable && engine.current_rpm != engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO, "The engine must have non-idle RPM before deletion")

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must be active before deletion")
	qdel(pod)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Destroy with pilot and non-idle RPM must not leave the pod in active_pods")

/// Checks that external forceMove/setLoc stop movement and resync pixel position.
/datum/unit_test/room_test/spacepod_movement/external_move_resyncs/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")

	var/turf/start_turf = pod.loc
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.active_moving && SSspacepods.active_pods[pod], "The moving pod must be active")
	TEST_ASSERT_NOT(pod.pos_x == (start_turf.x - 1) * ICON_SIZE_X, "The pod must have moved inside the tile before the external move")

	var/turf/north_turf = get_step(start_turf, NORTH)
	TEST_ASSERT_NOTNULL(north_turf, "Could not find a turf north of the pod")
	pod.forceMove(north_turf)
	TEST_ASSERT(!pod.active_moving, "External forceMove must stop movement")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "External forceMove must clear inertia")
	TEST_ASSERT_EQUAL(pod.loc, north_turf, "forceMove must change the pod turf")
	TEST_ASSERT_EQUAL(pod.pos_x, (pod.x - 1) * ICON_SIZE_X + pod.pixel_x, "forceMove must resync pos_x with loc and pixel_x")
	TEST_ASSERT_EQUAL(pod.pos_y, (pod.y - 1) * ICON_SIZE_Y + pod.pixel_y, "forceMove must resync pos_y with loc and pixel_y")
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "pos_x and loc.x must stay consistent after forceMove")
	TEST_ASSERT_EQUAL(pod.y, floor(pod.pos_y / ICON_SIZE_Y) + 1, "pos_y and loc.y must stay consistent after forceMove")
	TEST_ASSERT(pod.get_pod_pixel_offset_x() >= 0 && pod.get_pod_pixel_offset_x() < ICON_SIZE_X, "pixel_x offset must stay inside the tile")
	TEST_ASSERT(pod.get_pod_pixel_offset_y() >= 0 && pod.get_pod_pixel_offset_y() < ICON_SIZE_Y, "pixel_y offset must stay inside the tile")
	TEST_ASSERT(SSspacepods.active_pods[pod], "Non-idle engine must keep the externally moved pod ticked")

	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.spacepod_step(1)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must leave active_pods when RPM stabilizes after forceMove")

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input before setLoc")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must be active before setLoc")
	pod.velocity = vector(100, 0)
	pod.setLoc(start_turf)
	TEST_ASSERT(!pod.active_moving, "setLoc must stop movement")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "setLoc must clear inertia")
	TEST_ASSERT_EQUAL(pod.loc, start_turf, "setLoc must change the pod turf")
	TEST_ASSERT_EQUAL(pod.pos_x, (pod.x - 1) * ICON_SIZE_X + pod.pixel_x, "setLoc must resync pos_x with loc and pixel_x")
	TEST_ASSERT_EQUAL(pod.pos_y, (pod.y - 1) * ICON_SIZE_Y + pod.pixel_y, "setLoc must resync pos_y with loc and pixel_y")
	TEST_ASSERT_EQUAL(pod.x, floor(pod.pos_x / ICON_SIZE_X) + 1, "pos_x and loc.x must stay consistent after setLoc")
	TEST_ASSERT_EQUAL(pod.y, floor(pod.pos_y / ICON_SIZE_Y) + 1, "pos_y and loc.y must stay consistent after setLoc")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A stable pod must leave active_pods after setLoc")

/// Checks that fuel starvation stops thrust, coasts inertia, spins RPM down and eventually clears active_pods.
/datum/unit_test/room_test/spacepod_movement/loss_of_thrust_stops_and_spins_down/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/expected_decay = engine.ignition_acceleration * seconds_per_tick

	var/start_pos_x = pod.pos_x
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.pos_x > start_pos_x, "The pod must move before losing thrust")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The moving pod must be active")

	engine.current_rpm = expected_decay * 2
	engine.fuel_amount = 0
	pod.process(seconds_per_tick)
	TEST_ASSERT(!engine.enable, "Fuel starvation must turn the engine off")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay active during engine spindown")

	var/pos_before_loss = pod.pos_x
	pod.spacepod_step(1)
	TEST_ASSERT(!pod.active_moving, "Thrust loss must stop thrust input")
	TEST_ASSERT(pod.pos_x > pos_before_loss, "The pod must coast on its inertia after losing thrust")
	TEST_ASSERT(pod.velocity.size > 0, "Thrust loss must preserve inertia")
	TEST_ASSERT(abs((expected_decay * 2 - engine.current_rpm) - expected_decay) < 0.001, "RPM must fall smoothly after thrust loss")
	TEST_ASSERT(engine.current_rpm > 0 && SSspacepods.active_pods[pod], "The pod must stay active while coasting or spinning down")

	pod.velocity = vector(0, 0)
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(engine.current_rpm, 0, "Disabled engine RPM must reach zero")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must leave active_pods after spindown completes")

/// Checks that losing or deleting the pilot stops movement without runtimes.
/datum/unit_test/room_test/spacepod_movement/pilot_loss_stops_movement/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")

	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.active_moving && SSspacepods.active_pods[pod], "The moving pod must be active")

	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.occupant_camera_bases[pilot] = list(0, 0)
	qdel(pilot)
	var/pos_before_loss = pod.pos_x
	pod.spacepod_step(1)
	TEST_ASSERT(!pod.active_moving, "A pod without a pilot must stop movement")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "A pod without a pilot must clear inertia")
	TEST_ASSERT_EQUAL(pod.pos_x, pos_before_loss, "A pod without a pilot must not move")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A stable pod without a pilot must leave active_pods")
	TEST_ASSERT_NULL(pod.pilot, "A deleted pilot reference must be cleared")
	TEST_ASSERT(!(pilot in pod.passengers), "A deleted pilot must be removed from passengers")
	TEST_ASSERT_EQUAL(length(pod.occupant_camera_bases), 0, "A deleted pilot camera base must be cleared")
	TEST_ASSERT_NULL(LAZYACCESS(pod.occupant_camera_bases, pilot), "A deleted pilot must not keep a camera base entry")
	TEST_ASSERT_NULL(LAZYACCESS(pod._signal_procs, pilot), "A deleted pilot must not remain subscribed to the pod")
	TEST_ASSERT_NULL(pod.eject_action.owner, "A deleted pilot must not remain the owner of the eject action")
	TEST_ASSERT_NULL(pod.panel_action.owner, "A deleted pilot must not remain the owner of the control panel action")
	TEST_ASSERT_NULL(pod.misc_action.owner, "A deleted pilot must not remain the owner of the misc action")

/// Checks that a deleted passenger is removed from pod lists, cameras and actions.
/datum/unit_test/room_test/spacepod_movement/deleted_passenger_cleanup/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/passenger = allocate(/mob/living/carbon/human)
	pod.add_occupant(passenger, as_pilot = FALSE)
	TEST_ASSERT(passenger in pod.passengers, "The passenger must be added to the pod")
	TEST_ASSERT_NOTNULL(pod.passengers_actions[passenger], "The passenger must receive pod actions")
	pod.occupant_camera_bases[passenger] = list(0, 0)

	qdel(passenger)
	pod.occupant_sanity_check()
	TEST_ASSERT(!(passenger in pod.passengers), "A deleted passenger must be removed from passengers")
	TEST_ASSERT_EQUAL(length(pod.occupant_camera_bases), 0, "A deleted passenger camera base must be cleared")
	TEST_ASSERT_NULL(pod.passengers_actions[passenger], "A deleted passenger must be removed from passengers_actions")
	TEST_ASSERT_EQUAL(length(pod.passengers_actions), 0, "A deleted passenger must not leave an action list")
	TEST_ASSERT_NULL(pod.pilot, "A deleted passenger must not become the pilot")

/// Checks that a pilot moved out of the pod stops control and leaves the ticker.
/datum/unit_test/room_test/spacepod_movement/external_pilot_exit_stops_control/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	enable_pod_gyro(pod)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	pod.rotation_input_override = 1
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.velocity.size > 0, "The pod must have inertia before the pilot escapes")
	TEST_ASSERT(SSspacepods.active_pods[pod], "The moving pod must be active before the pilot escapes")
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0

	var/turf/escape_turf = get_step(pod.loc, WEST)
	TEST_ASSERT_NOTNULL(escape_turf, "Could not find a turf beside the pod")
	pilot.forceMove(escape_turf)
	TEST_ASSERT(!is_spacepod_pilot(pilot), "An externally moved mob must not be the pod pilot")
	TEST_ASSERT(!pod.is_pilot_valid(), "An externally moved pilot must be invalid")
	TEST_ASSERT_EQUAL(pod.get_rotation_input(), 0, "An externally moved pilot must not rotate the hull")
	TEST_ASSERT(!pod.is_holding_rotation_key(), "An externally moved pilot must not hold rotation keys")
	TEST_ASSERT(pod.should_tick_spacepod(), "Inertia and active input must keep an escaped-pilot pod ticked for cleanup")
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "The pod must stay queued until the next step cleans up the escaped pilot")

	pod.spacepod_step(1)
	TEST_ASSERT_NULL(pod.pilot, "An escaped pilot reference must be cleared")
	TEST_ASSERT(!(pilot in pod.passengers), "An escaped pilot must be removed from passengers")
	TEST_ASSERT(!pod.active_moving, "An escaped pilot must stop active thrust")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "An escaped pilot must clear inertia")
	TEST_ASSERT_NULL(LAZYACCESS(pilot._listen_lookup, COMSIG_MOB_KEYDOWN), "An escaped pilot must lose the Q/E keydown listener")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A pod cleaned from an escaped pilot must leave active_pods")
	TEST_ASSERT(!pod.should_tick_spacepod(), "A cleaned pod with a stable engine must stop ticking")
	pod.rotation_input_override = null

/// Checks that the ticker cleans a deleted pilot during inertia and active input.
/datum/unit_test/room_test/spacepod_movement/ticker_cleans_deleted_pilot_during_inertia/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.velocity = vector(100, 0)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(pod.active_moving && SSspacepods.active_pods[pod], "The pod must be active before the pilot is deleted")
	pod.occupant_camera_bases[pilot] = list(0, 0)

	qdel(pilot)
	TEST_ASSERT(pod.should_tick_spacepod(), "Inertia and active input must keep the pod queued for cleanup after pilot loss")
	SSspacepods.fire()
	TEST_ASSERT(!pod.active_moving, "The ticker step must stop active thrust when the pilot is gone")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "The ticker step must clear inertia when the pilot is gone")
	TEST_ASSERT_NULL(pod.pilot, "The ticker step must clear the deleted pilot reference")
	TEST_ASSERT(!(pilot in pod.passengers), "The ticker step must remove the deleted pilot from passengers")
	TEST_ASSERT_EQUAL(length(pod.occupant_camera_bases), 0, "The ticker step must clear the deleted pilot camera base")
	TEST_ASSERT_NULL(LAZYACCESS(pod._signal_procs, pilot), "The ticker step must drop the deleted pilot signal reference")
	TEST_ASSERT_NULL(pod.eject_action.owner, "The ticker step must clear the deleted pilot action owner")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The ticker must drop the pod after cleaning a deleted pilot")
	TEST_ASSERT(!pod.should_tick_spacepod(), "A cleaned pod with a stable engine must stop ticking")

/// Checks that the ticker cleans an externally escaped pilot during inertia and active input.
/datum/unit_test/room_test/spacepod_movement/ticker_cleans_escaped_pilot_during_inertia/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.velocity = vector(100, 0)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	TEST_ASSERT(pod.active_moving && SSspacepods.active_pods[pod], "The pod must be active before the pilot escapes")
	pod.occupant_camera_bases[pilot] = list(0, 0)
	var/turf/escape_turf = get_step(pod.loc, WEST)
	TEST_ASSERT_NOTNULL(escape_turf, "Could not find a turf beside the pod")

	pilot.forceMove(escape_turf)
	TEST_ASSERT(!is_spacepod_pilot(pilot), "An externally moved mob must not be the pod pilot")
	TEST_ASSERT(pod.should_tick_spacepod(), "Inertia and active input must keep the pod queued for cleanup after the pilot escapes")
	SSspacepods.fire()
	TEST_ASSERT(!pod.active_moving, "The ticker step must stop active thrust when the pilot escapes")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "The ticker step must clear inertia when the pilot escapes")
	TEST_ASSERT_NULL(pod.pilot, "The ticker step must clear the escaped pilot reference")
	TEST_ASSERT(!(pilot in pod.passengers), "The ticker step must remove the escaped pilot from passengers")
	TEST_ASSERT_EQUAL(length(pod.occupant_camera_bases), 0, "The ticker step must clear the escaped pilot camera base")
	TEST_ASSERT_NULL(LAZYACCESS(pilot._listen_lookup, COMSIG_MOB_KEYDOWN), "The ticker step must drop the escaped pilot keydown listener")
	TEST_ASSERT_NULL(pod.eject_action.owner, "The ticker step must clear the escaped pilot action owner")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The ticker must drop the pod after cleaning an escaped pilot")
	TEST_ASSERT(!is_spacepod_pilot(pilot), "The escaped mob must still not be the pod pilot after cleanup")
	TEST_ASSERT(!pod.should_tick_spacepod(), "A cleaned pod with a stable engine must stop ticking")

/// Checks constant-rate Q/E rotation, instant stop, 360-degree turns and cardinal frame quantization.
/datum/unit_test/room_test/spacepod_movement/rotation_input_and_hull_turns/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	enable_pod_gyro(pod)
	TEST_ASSERT(pod.systems.can_maneuver(), "The gyroscope must allow rotation")

	var/seconds_per_tick = world.tick_lag / (1 SECONDS)
	var/step_angle = POD_ROTATION_SPEED * seconds_per_tick
	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	TEST_ASSERT_EQUAL(pod.dir, NORTH, "Rotation 0 must use the north cardinal frame")

	pod.rotation_input_override = 1
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.rotation_angle - step_angle) < 0.001, "E must rotate clockwise at constant angular speed")
	TEST_ASSERT_EQUAL(pod.dir, NORTH, "Small clockwise rotation must stay on the north frame")
	pod.rotation_input_override = 0
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.rotation_angle - step_angle) < 0.001, "Releasing E must stop rotation immediately")

	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	pod.rotation_input_override = -1
	pod.spacepod_step(1)
	TEST_ASSERT(abs(pod.rotation_angle + step_angle) < 0.001, "Q must rotate counterclockwise")
	var/list/both_keys = list()
	both_keys[POD_ROTATE_LEFT_KEY] = TRUE
	both_keys[POD_ROTATE_RIGHT_KEY] = TRUE
	TEST_ASSERT_EQUAL(pod.get_rotation_input_from_keys(both_keys), 0, "Q+E must cancel out")
	var/list/left_keys = list()
	left_keys[POD_ROTATE_LEFT_KEY] = TRUE
	TEST_ASSERT_EQUAL(pod.get_rotation_input_from_keys(left_keys), -1, "Q alone must give -1")
	var/list/right_keys = list()
	right_keys[POD_ROTATE_RIGHT_KEY] = TRUE
	TEST_ASSERT_EQUAL(pod.get_rotation_input_from_keys(right_keys), 1, "E alone must give +1")

	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	pod.rotation_input_override = 1
	var/full_turn_steps = 0
	while(pod.rotation_angle < 360 && full_turn_steps < 1000)
		pod.spacepod_step(1)
		full_turn_steps++
	TEST_ASSERT(pod.rotation_angle >= 360, "A full turn must pass through 360 degrees")
	TEST_ASSERT(pod.rotation_angle < 360 + step_angle + 0.001, "The hull must stop turning at the first tick past 360 degrees")
	pod.rotation_angle = 360
	pod.update_pod_visuals(null, TRUE, TRUE)
	TEST_ASSERT_EQUAL(angle2dir_cardinal(pod.rotation_angle), NORTH, "A full turn must return to north")
	TEST_ASSERT_EQUAL(pod.dir, NORTH, "A full turn must return to the north cardinal frame")
	pod.rotation_angle = 90
	pod.update_pod_visuals(null, TRUE, TRUE)
	TEST_ASSERT_EQUAL(pod.dir, EAST, "90 degrees must use the east cardinal frame")
	pod.rotation_input_override = null

/// Checks that a non-working gyroscope blocks rotation but not thrust.
/datum/unit_test/room_test/spacepod_movement/rotation_requires_gyro_but_not_thrust/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	pod.rotation_angle = 0
	pod.update_pod_visuals(null, TRUE, TRUE)
	TEST_ASSERT(!pod.systems.can_maneuver(), "The gyroscope must start disabled")

	pod.rotation_input_override = 1
	TEST_ASSERT(pod.relaymove(pilot, NORTH), "relaymove() must accept forward input")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.rotation_angle, 0, "A disabled gyroscope must block rotation")
	TEST_ASSERT_EQUAL(pod.dir, NORTH, "A disabled gyroscope must keep the cardinal frame")
	TEST_ASSERT(pod.velocity.y > 0 && abs(pod.velocity.x) < 0.001, "Thrust must still work without a gyroscope")
	pod.rotation_input_override = null
	pod.stop_spacepod_movement()

/// Checks that residual hull rotation stays in the transform and is not applied twice.
/datum/unit_test/room_test/spacepod_movement/rotation_transform_matches_residual/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/list/angles = list(0, 45, 90, 135, 225)
	var/list/expected_dirs = list(NORTH, NORTH, EAST, EAST, SOUTH)
	for(var/index in 1 to length(angles))
		var/angle = angles[index]
		pod.rotation_angle = angle
		pod.update_pod_visuals(null, TRUE, TRUE)
		var/expected_dir = expected_dirs[index]
		TEST_ASSERT_EQUAL(pod.dir, expected_dir, "Angle [angle] must use the nearest cardinal frame")
		var/residual = closer_angle_difference(dir2angle(expected_dir) || 0, angle)
		var/matrix/expected_transform = matrix()
		expected_transform.Turn(residual)
		TEST_ASSERT(abs(pod.transform.a - expected_transform.a) < 0.001, "Angle [angle] transform a must match the residual rotation")
		TEST_ASSERT(abs(pod.transform.b - expected_transform.b) < 0.001, "Angle [angle] transform b must match the residual rotation")
		TEST_ASSERT(abs(pod.transform.d - expected_transform.d) < 0.001, "Angle [angle] transform d must match the residual rotation")
		TEST_ASSERT(abs(pod.transform.e - expected_transform.e) < 0.001, "Angle [angle] transform e must match the residual rotation")
		TEST_ASSERT(abs(pod.transform.c) < 0.001 && abs(pod.transform.f) < 0.001, "Angle [angle] transform must not shift the sprite")

/// Checks that held Q/E without a working gyroscope or with an incapacitated pilot does not tick or rotate.
/datum/unit_test/room_test/spacepod_movement/rotation_ticker_gated_by_gyro_and_pilot/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	var/obj/item/spacepod_module/gyroscope/gyro = get_pod_gyro(pod)
	TEST_ASSERT_NOTNULL(gyro, "The civilian template must have a gyroscope")
	var/obj/item/spacepod_module/battery/battery = null
	for(var/obj/item/spacepod_module/battery/found_battery as anything in pod.systems.get_slot(SPACEPOD_MODULE_SLOT_BATTERY))
		battery = found_battery
		break
	TEST_ASSERT_NOTNULL(battery, "The civilian template must have a battery")
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	pod.add_occupant(pilot, as_pilot = TRUE)
	pod.rotation_input_override = 1

	pod.refresh_spacepod_ticker()
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Holding Q/E without a working gyroscope must not keep the pod active")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.rotation_angle, 0, "A non-working gyroscope must block rotation even with held E")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The pod must stay out of active_pods after a blocked rotation step")

	gyro.current_rpm = gyro.max_rpm * 0.5
	TEST_ASSERT(!gyro.enable, "The gyroscope must start disabled")
	gyro.turn_on()
	TEST_ASSERT(pod.systems.can_maneuver(), "The gyroscope must start working after turn_on()")
	TEST_ASSERT(SSspacepods.active_pods[pod], "Enabling a working gyroscope with held E must wake the ticker")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.rotation_angle > 0, "The woken ticker must rotate the hull")

	gyro.current_rpm = gyro.max_rpm * 0.3
	gyro.turn_off()
	TEST_ASSERT(!pod.systems.can_maneuver(), "A disabled gyroscope must not count as working")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Disabling the gyroscope with held E must remove the pod from active_pods")
	TEST_ASSERT_EQUAL(pod.get_rotation_input(), 0, "A disabled gyroscope must return no rotation input")

	battery.connection_power_net = TRUE
	gyro.connection_power_net = TRUE
	gyro.current_rpm = gyro.max_rpm * 0.24
	gyro.turn_on()
	TEST_ASSERT(!pod.systems.can_maneuver(), "A spinning-up gyroscope must work only after crossing the RPM threshold")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A spinning-up gyroscope below the threshold must not keep the pod active")
	gyro.process_work(1)
	TEST_ASSERT(pod.systems.can_maneuver(), "The powered gyroscope must cross the working threshold")
	TEST_ASSERT(SSspacepods.active_pods[pod], "Crossing the gyroscope working threshold with held E must wake the ticker")

	pilot.incapacitated = 1
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(!SSspacepods.active_pods[pod], "An incapacitated pilot must not keep the pod active")
	var/angle_before = pod.rotation_angle
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.rotation_angle, angle_before, "An incapacitated pilot must not rotate the hull")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "An incapacitated pilot must leave the pod inactive")

	pilot.incapacitated = 0
	pod.rotation_input_override = null
	gyro.turn_off()
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Releasing rotation must remove the pod from active_pods")

/// Checks that a Q/E keydown signal wakes the ticker for on-the-spot rotation and removes it after release.
/datum/unit_test/room_test/spacepod_movement/keydown_wakes_rotation_ticker/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	pod.rotation_angle = 0
	pod.velocity = vector(0, 0)
	pod.update_pod_visuals(null, TRUE, TRUE)
	enable_pod_gyro(pod)
	engine.enable = TRUE
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	pod.add_occupant(pilot, as_pilot = TRUE)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A stable stationary pod must start outside active_pods")

	pod.rotation_input_override = 1
	SEND_SIGNAL(pilot, COMSIG_MOB_KEYDOWN, POD_ROTATE_RIGHT_KEY, null, POD_ROTATE_RIGHT_KEY)
	TEST_ASSERT(SSspacepods.active_pods[pod], "A Q/E keydown must wake the rotation ticker")
	pod.spacepod_step(1)
	TEST_ASSERT(pod.rotation_angle > 0, "The woken ticker must process rotation")
	pod.rotation_input_override = 0
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(!SSspacepods.active_pods[pod], "Releasing or cancelling rotation input must remove the pod immediately")
	pod.spacepod_step(1)
	TEST_ASSERT(!SSspacepods.active_pods[pod], "The ticker must drop the pod after the rotation key is released")

/// Checks inertia against a wall: the blocked axis velocity is cleared and the free axis keeps sliding.
/datum/unit_test/room_test/spacepod_movement/inertia_collision_slides_and_preserves_other_axis/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	engine.enable = FALSE
	engine.current_rpm = 0

	var/turf/start_turf = pod.loc
	var/start_pos_x = pod.pos_x
	var/start_pos_y = pod.pos_y
	var/turf/blocked_turf = locate(start_turf.x + 2, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(blocked_turf, "Could not find a turf for the obstacle")
	allocate(/obj/structure/spacepod_movement_blocker, blocked_turf)

	pod.velocity = vector(100, 80)
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "Coasting inertia must keep the pod active")
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x, "The blocked east axis must stay in place")
	TEST_ASSERT(pod.pos_y > start_pos_y, "The free north axis must keep sliding")
	TEST_ASSERT_EQUAL(pod.velocity.x, 0, "The blocked axis velocity must be cleared")
	TEST_ASSERT_EQUAL(pod.velocity.y, 80, "The perpendicular velocity must be preserved")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "The wall must bump once")

	var/pos_after_first = pod.pos_y
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.pos_x, start_pos_x, "The blocked axis must remain clamped")
	TEST_ASSERT(pod.pos_y > pos_after_first, "Sliding along the wall must continue")
	TEST_ASSERT_EQUAL(pod.velocity.y, 80, "Sliding velocity must remain unchanged")
	TEST_ASSERT_EQUAL(pod.bump_count, 1, "Sliding must not spam Bump")
	pod.stop_spacepod_movement()

/// Checks that a spacepod can pass through a spacepoddoor on its inertia path.
/datum/unit_test/room_test/spacepod_movement/spacepoddoor_passage/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)

	var/turf/start_turf = pod.loc
	var/turf/door_turf = locate(start_turf.x + 2, start_turf.y, start_turf.z)
	TEST_ASSERT_NOTNULL(door_turf, "Could not find a turf for the podlock")
	allocate(/obj/structure/spacepoddoor, door_turf)
	set_pod_velocity_px_per_tick(pod, POD_MOVE_MAX_SPEED_PX, 0)
	TEST_ASSERT(pod.relaymove(pilot, EAST), "relaymove() must accept horizontal input")
	pod.spacepod_step(1)
	pod.spacepod_step(1)
	TEST_ASSERT_EQUAL(pod.loc, get_step(start_turf, EAST), "The pod must pass through a spacepoddoor")
	TEST_ASSERT_EQUAL(pod.bump_count, 0, "A spacepoddoor must not block or bump the pod")
	pod.stop_spacepod_movement()

/// Checks that weapon fire offsets follow the hull rotation angle and pod pixel offset.
/datum/unit_test/room_test/spacepod_movement/weapon_fire_offsets_follow_rotation/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/center_x = round((pod.bound_width - ICON_SIZE_X) / 2)
	var/center_y = round((pod.bound_height - ICON_SIZE_Y) / 2)
	pod.pos_x = (pod.x - 1) * ICON_SIZE_X + 7
	pod.pos_y = (pod.y - 1) * ICON_SIZE_Y + 5
	pod.update_pod_visuals(null, TRUE, TRUE)

	pod.rotation_angle = 0
	var/list/offsets = pod.get_weapon_fire_pixel_offsets(1)
	TEST_ASSERT_EQUAL(offsets[1], center_x + POD_WEAPON_WING_OFFSET + 7, "At angle 0 the right wing must be east of the pod")
	TEST_ASSERT_EQUAL(offsets[2], center_y + 5, "At angle 0 the wing must keep the pod y offset")

	pod.rotation_angle = 90
	offsets = pod.get_weapon_fire_pixel_offsets(1)
	TEST_ASSERT_EQUAL(offsets[1], center_x + 7, "At angle 90 the right wing must have no x offset")
	TEST_ASSERT_EQUAL(offsets[2], center_y - POD_WEAPON_WING_OFFSET + 5, "At angle 90 the right wing must be south of the pod")
	offsets = pod.get_weapon_fire_pixel_offsets(-1)
	TEST_ASSERT_EQUAL(offsets[2], center_y + POD_WEAPON_WING_OFFSET + 5, "At angle 90 the left wing must be north of the pod")

	pod.rotation_angle = 180
	offsets = pod.get_weapon_fire_pixel_offsets(1)
	TEST_ASSERT_EQUAL(offsets[1], center_x - POD_WEAPON_WING_OFFSET + 7, "At angle 180 the right wing must be west of the pod")
	TEST_ASSERT_EQUAL(offsets[2], center_y + 5, "At angle 180 the wing must keep the pod y offset")

	pod.rotation_angle = 45
	offsets = pod.get_weapon_fire_pixel_offsets(1)
	TEST_ASSERT_EQUAL(offsets[1], center_x + round(cos(45) * POD_WEAPON_WING_OFFSET) + 7, "At angle 45 the right wing x must follow the rotation")
	TEST_ASSERT_EQUAL(offsets[2], center_y + round(-sin(45) * POD_WEAPON_WING_OFFSET) + 5, "At angle 45 the right wing y must follow the rotation")

/// Checks that a zMove attempt clears horizontal inertia and activity.
/datum/unit_test/room_test/spacepod_movement/z_move_clears_inertia/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	prepare_moving_pod(pod, pilot)
	var/obj/item/spacepod_module/fuel_tank/engine/engine = get_main_engine(pod)
	TEST_ASSERT_NOTNULL(engine, "The civilian template must have a main engine")
	engine.current_rpm = engine.max_rpm * POD_ENGINE_IDLE_RPM_RATIO
	engine.engine_idle_cooldown = 0
	pod.velocity = vector(200, 100)
	pod.refresh_spacepod_ticker()
	TEST_ASSERT(SSspacepods.active_pods[pod], "Inertia must put the pod in active_pods")

	pod.relaymove(pilot, UP)
	TEST_ASSERT(!pod.active_moving, "Vertical movement must stop horizontal thrust")
	TEST_ASSERT_EQUAL(pod.velocity.size, 0, "Vertical movement must clear horizontal inertia")
	TEST_ASSERT(!SSspacepods.active_pods[pod], "A stable pod must leave active_pods after vertical movement")

/// Checks the pilot predicate used to suppress Q/E item keybindings in a pod.
/datum/unit_test/room_test/spacepod_movement/pilot_predicate/Run()
	var/obj/spacepod/template/one_engine/civilian/movement_test/pod = allocate(/obj/spacepod/template/one_engine/civilian/movement_test)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	pod.add_occupant(pilot, as_pilot = TRUE)
	TEST_ASSERT(is_spacepod_pilot(pilot), "A mob piloting a pod must be recognized as the pod pilot")
	pod.eject_occupant(pilot)
	TEST_ASSERT(!is_spacepod_pilot(pilot), "An ejected mob must not be recognized as the pod pilot")
