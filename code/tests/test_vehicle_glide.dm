/// A driven vehicle glides from tile to tile in the time between two of its steps, whatever glide a push or a drift left on it.
/datum/unit_test/room_test/vehicle_glide
	abstract_type = /datum/unit_test/room_test/vehicle_glide
	/// The value of GLOB.gravity_is_on before the test
	var/old_gravity

/datum/unit_test/room_test/vehicle_glide/New()
	. = ..()
	old_gravity = GLOB.gravity_is_on

/datum/unit_test/room_test/vehicle_glide/Destroy()
	GLOB.gravity_is_on = old_gravity
	return ..()

/// Returns a new vehicle of this type with a driver, who is buckled to it and holds what it is driven with.
/datum/unit_test/room_test/vehicle_glide/proc/make_driven(vehicle_type, turf/place)
	var/obj/vehicle/ridden/vehicle = allocate(vehicle_type, place)
	var/mob/living/carbon/human/driver = allocate(/mob/living/carbon/human, place)
	if(vehicle.key_type)
		vehicle.inserted_key = allocate(vehicle.key_type, vehicle)
	TEST_ASSERT(vehicle.buckle_mob(driver, TRUE, FALSE), "[vehicle_type] took no driver")
	return vehicle

/// Makes the driver take one step, as a key press does.
/datum/unit_test/room_test/vehicle_glide/proc/drive(obj/vehicle/ridden/vehicle, direction)
	var/datum/component/riding/vehicle/riding = vehicle.GetComponent(/datum/component/riding/vehicle)
	COOLDOWN_RESET(riding, vehicle_move_cooldown)
	var/turf/old_loc = vehicle.loc
	vehicle.relaymove(vehicle.buckled_mobs[1], direction)
	return vehicle.loc != old_loc

/datum/unit_test/room_test/vehicle_glide/after_push/Run()
	GLOB.gravity_is_on = TRUE
	// Each one needs this many deciseconds for a tile
	var/list/time_by_type = list(
		/obj/vehicle/ridden/speedbike = 1,
		/obj/vehicle/ridden/atv = 1.5,
		/obj/vehicle/ridden/secway = 2, // its delay is 1.75, and it steps on the next tick
		/obj/vehicle/ridden/ambulance = 2,
		/obj/vehicle/ridden/wheelchair = 3,
	)
	for(var/vehicle_type in time_by_type)
		var/turf/place = get_step(run_loc_floor_bottom_left, NORTHEAST)
		var/obj/vehicle/ridden/vehicle = make_driven(vehicle_type, place)
		var/mob/living/driver = vehicle.buckled_mobs[1]
		var/mob/living/carbon/human/pusher = allocate(/mob/living/carbon/human, get_step(place, WEST))
		var/obj/structure/closet/pulled = allocate(/obj/structure/closet, get_step(place, SOUTH))
		driver.start_pulling(pulled)
		pusher.set_glide_size(5)
		pusher.PushAM(vehicle, MOVE_FORCE_OVERPOWERING)
		TEST_ASSERT_EQUAL(vehicle.glide_size, 5, "[vehicle_type] did not take over the glide of who pushed it, so the test shows nothing")

		TEST_ASSERT(drive(vehicle, NORTH), "[vehicle_type] did not move")
		var/expected = ICON_SIZE_ALL * world.tick_lag / time_by_type[vehicle_type] * GLOB.glide_size_multiplier
		TEST_ASSERT_EQUAL(vehicle.glide_size, expected, "[vehicle_type] does not glide at its own speed after a push")
		TEST_ASSERT_EQUAL(driver.glide_size, expected, "the driver of [vehicle_type] does not glide with it")
		TEST_ASSERT_EQUAL(driver.pulling, pulled, "the driver of [vehicle_type] let go of the closet")
		TEST_ASSERT_EQUAL(pulled.glide_size, expected, "what the driver of [vehicle_type] pulls does not glide with it")
		qdel(vehicle)
		qdel(driver)
		qdel(pusher)
		qdel(pulled)

/// In space each step starts a drift, which is slower than the bike.
/datum/unit_test/room_test/vehicle_glide/in_space/Run()
	GLOB.gravity_is_on = FALSE
	var/obj/vehicle/ridden/vehicle = make_driven(/obj/vehicle/ridden/speedbike, get_step(run_loc_floor_bottom_left, NORTHEAST))
	for(var/i in 1 to 2)
		TEST_ASSERT(drive(vehicle, EAST), "the speedbike did not move in space at step [i]")
		TEST_ASSERT_NOTNULL(vehicle.GetComponent(/datum/component/drift), "the speedbike does not drift after step [i], so the test shows nothing")
		TEST_ASSERT_EQUAL(vehicle.glide_size, ICON_SIZE_ALL * world.tick_lag * GLOB.glide_size_multiplier, "the speedbike does not glide at its own speed in space at step [i]")

/// A vehicle that can't be driven in space drifts on as before while its driver holds a key.
/datum/unit_test/room_test/vehicle_glide/helpless_in_space/Run()
	GLOB.gravity_is_on = FALSE
	var/obj/vehicle/ridden/vehicle = make_driven(/obj/vehicle/ridden/atv, get_step(run_loc_floor_bottom_left, NORTHEAST))
	TEST_ASSERT(vehicle.newtonian_move(EAST), "the vehicle does not drift, so the test shows nothing")
	var/glide_size = vehicle.glide_size
	var/datum/component/drift/drift = vehicle.GetComponent(/datum/component/drift)
	var/next_step = drift.drifting_loop.timer
	TEST_ASSERT(!drive(vehicle, NORTH), "the vehicle moved in space")
	TEST_ASSERT_EQUAL(vehicle.glide_size, glide_size, "a key press changed the glide of a drifting vehicle")
	TEST_ASSERT_EQUAL(drift.drifting_loop.timer, next_step, "a key press held up the drift")

/// Driving into something in space does not hold up the drift either.
/datum/unit_test/room_test/vehicle_glide/blocked_in_space/Run()
	GLOB.gravity_is_on = FALSE
	var/turf/place = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/vehicle/ridden/vehicle = make_driven(/obj/vehicle/ridden/speedbike, place)
	allocate(/obj/structure/closet, get_step(place, NORTH))
	TEST_ASSERT(vehicle.newtonian_move(EAST), "the speedbike does not drift, so the test shows nothing")
	var/datum/component/drift/drift = vehicle.GetComponent(/datum/component/drift)
	var/next_step = drift.drifting_loop.timer
	TEST_ASSERT(!drive(vehicle, NORTH), "the speedbike drove through a closet")
	TEST_ASSERT_EQUAL(drift.drifting_loop.timer, next_step, "a step into a closet held up the drift")
