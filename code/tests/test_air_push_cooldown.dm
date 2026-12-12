/// Wind staggers a movable at most once per AIR_PUSH_COOLDOWN of game time, and slips it at most once per half of it, however short the air cycle is.
/datum/unit_test/room_test/air_push_cooldown

/datum/unit_test/room_test/air_push_cooldown/Run()
	TEST_ASSERT_EQUAL(AIR_PUSH_COOLDOWN, 1 SECONDS, "wind keeps the old push rate of once per game second")
	var/obj/item/paper/air_push_counter/counter = allocate(/obj/item/paper/air_push_counter, run_loc_floor_bottom_left)
	var/old_stagger = SSair.air_push_r_stagger
	var/old_slip = SSair.air_push_r_slip
	SSair.air_push_r_stagger = AIR_PUSH_R_STAGGER_DEFAULT
	SSair.air_push_r_slip = AIR_PUSH_R_SLIP_DEFAULT
	// In normal gravity r = force / move_resist: 1.5 staggers, 3 slips.
	var/stagger_force = counter.move_resist * 1.5
	var/slip_force = counter.move_resist * 3

	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN
	counter.experience_pressure_difference(stagger_force, EAST, 1)
	var/after_cooldown = counter.pushes
	counter.experience_pressure_difference(stagger_force, EAST, 1)
	var/same_time = counter.pushes
	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN + 1
	counter.experience_pressure_difference(stagger_force, EAST, 1)
	var/before_cooldown = counter.pushes

	counter.pushes = 0
	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN / 2
	counter.experience_pressure_difference(slip_force, EAST, 1)
	var/slip_after = counter.pushes
	counter.last_high_pressure_movement_time = world.time - AIR_PUSH_COOLDOWN / 2 + 1
	counter.experience_pressure_difference(slip_force, EAST, 1)
	var/slip_before = counter.pushes
	counter.pushes = 0
	counter.last_high_pressure_movement_time = -INFINITY
	counter.experience_pressure_difference(slip_force, EAST, 1)
	counter.experience_pressure_difference(slip_force, EAST, 1)
	var/slip_same_time = counter.pushes

	SSair.air_push_r_stagger = old_stagger
	SSair.air_push_r_slip = old_slip
	TEST_ASSERT_EQUAL(after_cooldown, 1, "staggers once the cooldown has passed")
	TEST_ASSERT_EQUAL(same_time, 1, "no second stagger at the same game time")
	TEST_ASSERT_EQUAL(before_cooldown, 1, "no stagger 1 ds before the cooldown ends")
	TEST_ASSERT_EQUAL(slip_after, 1, "slips once half the cooldown has passed")
	TEST_ASSERT_EQUAL(slip_before, 1, "no slip 1 ds before half the cooldown ends")
	TEST_ASSERT_EQUAL(slip_same_time, 1, "no second slip at the same game time")

/// Counts wind pushes of every kind instead of moving.
/obj/item/paper/air_push_counter
	/// air_push(), air_slip() and air_throw() calls counted; the test resets it between checks.
	var/pushes = 0
	/// The force ratio and outcome of the last wind push.
	var/last_r
	/// The AIR_PUSH_* outcome apply_air_push() returned for the last wind push; null before the first.
	var/last_outcome

/obj/item/paper/air_push_counter/apply_air_push(r, direction)
	last_r = r
	. = ..()
	last_outcome = .

/obj/item/paper/air_push_counter/air_push(direction, strength)
	pushes++

/obj/item/paper/air_push_counter/air_slip(direction, r)
	pushes++

/obj/item/paper/air_push_counter/air_throw(direction, r)
	pushes++
