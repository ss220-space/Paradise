/// Wind pushes a movable at most once per AIR_PUSH_COOLDOWN of game time, however short the air cycle is.
/datum/unit_test/room_test/air_push_cooldown

/datum/unit_test/room_test/air_push_cooldown/Run()
	TEST_ASSERT_EQUAL(AIR_PUSH_COOLDOWN, 1 SECONDS, "wind keeps the old push rate of once per game second")
	var/obj/item/paper/air_push_counter/counter = allocate(/obj/item/paper/air_push_counter, run_loc_floor_bottom_left)
	var/turf/T = get_turf(counter)
	var/datum/gas_mixture/air = T.get_air()
	TEST_ASSERT(air.total_moles() > 0, "the test turf has air")
	// A strong eastward wind: far above any item's push threshold at standard pressure.
	var/flow = 1000

	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN
	counter.experience_pressure_difference(flow, 0)
	TEST_ASSERT_EQUAL(counter.pushes, 1, "pushes once the cooldown has passed")

	counter.experience_pressure_difference(flow, 0)
	TEST_ASSERT_EQUAL(counter.pushes, 1, "no second push at the same game time")

	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN + 1
	counter.experience_pressure_difference(flow, 0)
	TEST_ASSERT_EQUAL(counter.pushes, 1, "no push 1 ds before the cooldown ends")

/// Counts wind pushes instead of moving.
/obj/item/paper/air_push_counter
	var/pushes = 0

/obj/item/paper/air_push_counter/air_push(direction, strength)
	pushes++
