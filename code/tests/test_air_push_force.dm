// Wind push by force against grip (r = F / R): outcomes, grip sources, the throw cap and the gas amount from MILLA's record.

/// A human that records the wind outcome instead of acting on it, unless `acts` is set.
/mob/living/carbon/human/air_push_probe
	/// When TRUE, air_push(), air_slip() and air_throw() run their parent procs; when FALSE, they do nothing.
	var/acts = FALSE
	/// What air_push_move_key_held() returns: whether the probe counts as holding a move key
	var/move_key_held = FALSE
	/// Times the wind was heard, and the volume of the last one.
	var/sounds = 0
	/// The volume of the last air_push_sound() call; null before the first.
	var/last_volume
	/// Chat lines about the wind that were shown.
	var/chats = 0
	/// The text the probe itself saw in the last wind chat line shown; null before the first.
	var/last_self_chat
	/// The target, range and speed of the last throw_at call; the probe is not actually thrown.
	var/list/thrown

/mob/living/carbon/human/air_push_probe/air_push(direction, strength)
	if(acts)
		return ..()

/mob/living/carbon/human/air_push_probe/air_slip(direction, r)
	if(acts)
		return ..()

/mob/living/carbon/human/air_push_probe/air_throw(direction, r)
	if(acts)
		return ..()

/mob/living/carbon/human/air_push_probe/air_push_move_key_held()
	return move_key_held

/mob/living/carbon/human/air_push_probe/air_push_sound(volume)
	sounds++
	last_volume = volume

/mob/living/carbon/human/air_push_probe/air_push_chat(seen, self)
	. = ..()
	if(.)
		chats++
		last_self_chat = self

/mob/living/carbon/human/air_push_probe/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force = INFINITY, dodgeable = TRUE, block_movement = TRUE)
	thrown = list(target, range, speed)

/// A probe standing in normal gravity, free to be pushed again.
/datum/unit_test/room_test/air_push_force/proc/make_probe()
	var/mob/living/carbon/human/air_push_probe/probe = allocate(/mob/living/carbon/human/air_push_probe, run_loc_floor_bottom_left)
	probe.gravity_state = 1
	probe.last_high_pressure_movement_time = -INFINITY
	return probe

/// Pushes `probe` with `force` towards east and returns the outcome; clears the cooldown first.
/datum/unit_test/room_test/air_push_force/proc/push(mob/living/probe, force)
	probe.last_high_pressure_movement_time = -INFINITY
	return probe.experience_pressure_difference(force, EAST, null)

/// Fails without stopping, so one run shows every case that broke.
/datum/unit_test/room_test/air_push_force/proc/expect(actual, expected, message)
	if(actual != expected)
		TEST_FAIL("[message]: got [actual], expected [expected]")

/datum/unit_test/room_test/air_push_force/Run()
	var/old_cap = SSair.air_push_throw_cap
	var/old_budget = SSair.air_push_throw_budget
	// The defaults, whatever the box config says.
	var/list/old_settings = list(SSair.air_push_force_scale, SSair.air_push_r_sound, SSair.air_push_r_stagger, SSair.air_push_r_slip, SSair.air_push_r_throw)
	SSair.air_push_force_scale = AIR_PUSH_FORCE_SCALE_DEFAULT
	SSair.air_push_r_sound = AIR_PUSH_R_SOUND_DEFAULT
	SSair.air_push_r_stagger = AIR_PUSH_R_STAGGER_DEFAULT
	SSair.air_push_r_slip = AIR_PUSH_R_SLIP_DEFAULT
	SSair.air_push_r_throw = AIR_PUSH_R_THROW_DEFAULT
	SSair.air_push_throw_cap = AIR_PUSH_THROW_CAP_DEFAULT
	// Nothing below sleeps, so SSair does not refill it in between.
	SSair.air_push_throw_budget = 1000

	run_cases()

	SSair.air_push_throw_cap = old_cap
	SSair.air_push_throw_budget = old_budget
	SSair.air_push_force_scale = old_settings[1]
	SSair.air_push_r_sound = old_settings[2]
	SSair.air_push_r_stagger = old_settings[3]
	SSair.air_push_r_slip = old_settings[4]
	SSair.air_push_r_throw = old_settings[5]

/// Pushes probes just above and just below the line of each outcome and compares what happens.
/datum/unit_test/room_test/air_push_force/proc/run_cases()
	var/mob/living/carbon/human/air_push_probe/standing = make_probe()
	var/mob/living/carbon/human/air_push_probe/walking = make_probe()
	walking.m_intent = MOVE_INTENT_WALK
	var/mob/living/carbon/human/air_push_probe/lying = make_probe()
	lying.body_position = LYING_DOWN
	var/mob/living/carbon/human/air_push_probe/no_slip = make_probe()
	ADD_TRAIT(no_slip, TRAIT_NO_SLIP_WATER, "air_push_test")

	// A standing human (R = 1000) staggers from r = 0.5: just above it a stagger, just below nothing.
	expect(push(standing, 501), AIR_PUSH_STAGGER, "a standing human just above the stagger line")
	expect(push(standing, 499), AIR_PUSH_NONE, "a standing human just below the stagger line")

	// Grip: walking, lying and no-slip shoes each hold where standing staggers, and give way at their own factor.
	var/force = 600
	expect(push(standing, force), AIR_PUSH_STAGGER, "a standing human at [force]")
	expect(push(walking, force), AIR_PUSH_NONE, "a walking human at [force]")
	expect(push(lying, force), AIR_PUSH_NONE, "a lying human at [force]")
	expect(push(no_slip, force), AIR_PUSH_NONE, "a human with no-slip shoes at [force]")
	expect(push(walking, force * AIR_PUSH_GRIP_WALKING), AIR_PUSH_STAGGER, "a walking human at [force] times its grip")
	expect(push(lying, force * AIR_PUSH_GRIP_LYING), AIR_PUSH_STAGGER, "a lying human at [force] times its grip")
	expect(push(no_slip, force * AIR_PUSH_GRIP_NO_SLIP), AIR_PUSH_STAGGER, "a no-slip human at [force] times its grip")

	// Slip and throw by r for a standing human (R = 1000).
	expect(push(standing, 2500), AIR_PUSH_SLIP, "a standing human at r = 2.5")
	expect(push(standing, 11900), AIR_PUSH_SLIP, "a standing human just below the throw line")
	// Next to a fresh 1-tile breach at AIR_BREACH_SPEED 1, measured in a 30x30 hall: q = 38728.
	expect(push(standing, 2.5 * 38728), AIR_PUSH_THROW, "a standing human next to a fresh breach")

	// Magboots: grip 300, not immunity. Next to a breach at AIR_BREACH_SPEED 1 the flow is 230 tiles of air per second, so q = 230^2 * pressure in atm:
	// they hold at 1 atm (F = 132250, r 0.44) and give way at 150 kPa (F = 198375, r 0.66).
	var/mob/living/carbon/human/air_push_probe/booted = make_probe()
	var/obj/item/clothing/shoes/magboots/boots = allocate(/obj/item/clothing/shoes/magboots)
	TEST_ASSERT(booted.equip_to_slot_if_possible(boots, ITEM_SLOT_FEET), "the probe could not wear magboots")
	boots.toggle_magpulse(booted, silent = TRUE)
	TEST_ASSERT(booted.mob_negates_gravity(), "magboots on did not negate gravity on the test floor")
	expect(push(booted, 132250), AIR_PUSH_NONE, "magboots at a full-pressure breach")
	expect(push(booted, 198375), AIR_PUSH_STAGGER, "magboots at 150 kPa next to a breach")
	// With no gravity they still count gravity as 1.
	booted.gravity_state = 0
	expect(push(booted, 132250), AIR_PUSH_NONE, "magboots at a full-pressure breach in no gravity")

	// No gravity: the same wind that makes a human slip throws them.
	var/mob/living/carbon/human/air_push_probe/floating = make_probe()
	floating.gravity_state = 0
	expect(push(standing, 2221), AIR_PUSH_SLIP, "a human in gravity at F = 2221")
	expect(push(floating, 2221), AIR_PUSH_THROW, "a human in no gravity at F = 2221")

	// Immune: gust protection, and a buckle to an anchored chair.
	var/mob/living/carbon/human/air_push_probe/gusty = make_probe()
	ADD_TRAIT(gusty, TRAIT_GUSTPROTECTION, "air_push_test")
	expect(push(gusty, 100000), AIR_PUSH_NONE, "a human with gust protection")
	var/mob/living/carbon/human/air_push_probe/seated = make_probe()
	var/obj/structure/chair/chair = allocate(/obj/structure/chair, run_loc_floor_bottom_left)
	// Bolted down, like a mapped chair.
	chair.anchored = TRUE
	TEST_ASSERT(chair.buckle_mob(seated, force = TRUE), "the probe could not be buckled to the chair")
	expect(push(seated, 100000), AIR_PUSH_NONE, "a human buckled to an anchored chair")
	chair.unbuckle_mob(seated, force = TRUE)

	// The throw budget: the last throw it allows, then a slip.
	var/mob/living/carbon/human/air_push_probe/first = make_probe()
	var/mob/living/carbon/human/air_push_probe/second = make_probe()
	SSair.air_push_throw_budget = 1.5
	expect(push(first, 96820), AIR_PUSH_THROW, "the last throw the budget allows")
	expect(SSair.air_push_throw_budget, 0.5, "the throw was not taken from the budget")
	expect(push(second, 96820), AIR_PUSH_SLIP, "a throw over the budget")
	expect(SSair.air_push_throw_budget, 0.5, "a capped throw was taken from the budget")
	SSair.air_push_throw_budget = 1000

	// A player holding a movement key staggers in place: slowed, not stepped.
	var/mob/living/carbon/human/air_push_probe/holding = make_probe()
	holding.acts = TRUE
	holding.move_key_held = TRUE
	var/turf/start = get_turf(holding)
	expect(push(holding, 1500), AIR_PUSH_STAGGER, "a player holding a movement key")
	expect(!!holding.has_status_effect(STATUS_EFFECT_UNBALANCED), TRUE, "a player holding a movement key is unbalanced")
	// The slow against the wind grows with r - 1: 10 * 0.5 at r = 1.5.
	var/datum/status_effect/incapacitating/directional_slow/slow = holding.has_status_effect(STATUS_EFFECT_DIRECTIONAL_SLOW)
	expect(slow?.slowdown_value, 5, "the slow of a stagger at r = 1.5")
	expect(slow?.direction, WEST, "the direction a stagger east slows")
	expect(get_turf(holding), start, "a player holding a movement key was stepped")
	holding.move_key_held = FALSE
	expect(push(holding, 1500), AIR_PUSH_STAGGER, "a player not holding a movement key")
	expect(get_turf(holding), get_step(start, EAST), "a player not holding a movement key was not stepped")

	// Under r = 1 a stagger does not slow, and never speeds the mob up against the wind.
	var/mob/living/carbon/human/air_push_probe/light = make_probe()
	light.acts = TRUE
	expect(push(light, 600), AIR_PUSH_STAGGER, "a human at r = 0.6")
	var/datum/status_effect/incapacitating/directional_slow/light_slow = light.has_status_effect(STATUS_EFFECT_DIRECTIONAL_SLOW)
	expect(light_slow?.slowdown_value, null, "the slow of a stagger at r = 0.6")

/// The wind skips a pulled atom, as before, and pushes the same atom when nobody pulls it.
/datum/unit_test/room_test/air_push_pulled_skip

/datum/unit_test/room_test/air_push_pulled_skip/Run()
	var/obj/item/paper/air_push_counter/loose = allocate(/obj/item/paper/air_push_counter, run_loc_floor_bottom_left)
	var/obj/item/paper/air_push_counter/pulled = allocate(/obj/item/paper/air_push_counter, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/puller = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	puller.move_resist = INFINITY
	pulled.pulledby = puller
	// q = 405: a few tiles from a fresh breach.
	run_loc_floor_bottom_left.high_pressure_movements(2, 0, 405)
	pulled.pulledby = null
	TEST_ASSERT_EQUAL(loose.pushes, 1, "a loose paper on a windy tile")
	TEST_ASSERT_EQUAL(pulled.pushes, 0, "a pulled paper on a windy tile")

/// A windy tile's push and wind effect take the gas amount from MILLA's interesting-tile record, summed over all gas slots, not from the tile's air.
/datum/unit_test/room_test/air_push_record_moles

/datum/unit_test/room_test/air_push_record_moles/Run()
	var/deadline = world.time + 60 SECONDS
	UNTIL(islist(SSair.windy_tiles) || world.time > deadline)
	var/original_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/air_push_record_counter/counter = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/air_push_record_counter)
	TEST_ASSERT(istype(counter), "the test tile did not become a counter tile")

	// Stands in for MILLA reporting wind on this tile, with a gas amount unlike the tile's own air.
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = counter
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_WIND
	// |flow| = 50 tiles of air per second: alpha lands between its bounds.
	entry[MILLA_INDEX_AIRFLOW_X] = 30
	entry[MILLA_INDEX_AIRFLOW_Y] = 40
	var/moles = 0
	for(var/index in MILLA_INDEX_OXYGEN to MILLA_INDEX_HYPER_NOBLIUM)
		entry[index] = index
		moles += index
	var/expected = 50 * 50 * MOLES_CELLSTANDARD / moles
	var/expected_alpha = wind_alpha(SSair.air_push_force_scale * expected)
	counter.get_air_calls = 0
	SSair.test_interesting_tiles += entry
	UNTIL((!isnull(counter.seen_strength) && !isnull(counter.wind_effect)) || world.time > deadline)
	SSair.test_interesting_tiles -= entry
	var/seen = counter.seen_strength
	var/get_air_calls = counter.get_air_calls
	var/alpha = counter.wind_effect?.alpha
	SSair.windy_tiles -= counter
	SSair.new_windy_tiles?.Remove(counter)
	for(var/obj/effect/wind/wind in counter)
		qdel(wind)
	counter.ChangeTurf(original_type)

	TEST_ASSERT_NOTNULL(seen, "SSair did not push on the windy test tile within 60 s")
	TEST_ASSERT_NOTNULL(alpha, "SSair did not make a wind effect on the windy test tile within 60 s")
	if(abs(seen - expected) >= 0.001)
		TEST_FAIL("the push got wind strength [seen], expected [expected] from the record's 21 gas slots")
	if(expected_alpha <= WIND_ALPHA_DRIFT || expected_alpha >= 255)
		TEST_FAIL("the case's alpha [expected_alpha] sits on a bound, so it checks nothing")
	if(abs(alpha - expected_alpha) >= WIND_ALPHA_STEP)
		TEST_FAIL("the wind effect's alpha is [alpha], expected [expected_alpha]")
	if(get_air_calls != 0)
		TEST_FAIL("the windy tile read its air [get_air_calls] times")

/// Records the wind strength SSair hands to the push, and counts reads of its air by the wind stages.
/turf/simulated/floor/plating/air_push_record_counter
	/// The wind_strength of the last high_pressure_movements() call; null before the first.
	var/seen_strength = null
	/// get_air() calls made during SSair's wind stages
	var/get_air_calls = 0

/turf/simulated/floor/plating/air_push_record_counter/high_pressure_movements(flow_x, flow_y, wind_strength)
	seen_strength = wind_strength

/turf/simulated/floor/plating/air_push_record_counter/get_air()
	// Only reads by SSair's wind stages; on a station map other code reads the tile too.
	if(SSair.in_wind_stage())
		get_air_calls++
	return ..()
