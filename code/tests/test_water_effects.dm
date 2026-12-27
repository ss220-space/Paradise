/// Hears sounds without a client, as playsound() counts it among the players
/mob/living/simple_animal/water_test_ear
	/// The sounds that reached it
	var/list/heard = list()

/mob/living/simple_animal/water_test_ear/playsound_local(turf/turf_source, soundin, vol as num, vary, frequency, falloff_exponent = SOUND_FALLOFF_EXPONENT, channel = 0, pressure_affected = TRUE, sound/sound_to_use, max_distance, falloff_distance = SOUND_DEFAULT_FALLOFF_DISTANCE, distance_multiplier = 1, use_reverb = TRUE, wait = FALSE, min_volume = 5)
	heard += "[soundin]"

/// Shared setup of the tests of what water looks and sounds like. The bottom row of the room has two tiles of a full pool with floor around them.
/datum/unit_test/room_test/water_pool/heat/ice/effects
	abstract_type = /datum/unit_test/room_test/water_pool/heat/ice/effects
	/// Floor beside the pool
	var/turf/dry
	var/turf/simulated/floor/pool/tile
	var/turf/simulated/floor/pool/other
	var/datum/water_pool/pool
	var/mob/living/simple_animal/water_test_ear/ear

/datum/unit_test/room_test/water_pool/heat/ice/effects/Run()
	dry = spot(0)
	tile = place(1)
	other = place(2)
	pool = tile.pool
	fill_pool(pool, 2000, T20C)
	ear = allocate(/mob/living/simple_animal/water_test_ear, spot(4, 4))
	ear.enable_client_mobs_in_contents()
	check()
	ear.clear_important_client_contents()

/datum/unit_test/room_test/water_pool/heat/ice/effects/Destroy()
	dry = null
	tile = null
	other = null
	pool = null
	ear = null
	for(var/turf/simulated/floor/water/scenery in available_turfs)
		scenery.ChangeTurf(/turf/simulated/floor/plasteel)
	return ..()

/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/check()
	return

/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/spot(x, y = 0)
	RETURN_TYPE(/turf)
	var/turf/corner = run_loc_floor_bottom_left
	return locate(corner.x + x, corner.y + y, corner.z)

/// How often the ear heard a sound whose path has `part` in it
/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/heard(part)
	. = 0
	for(var/sound_path in ear.heard)
		if(findtext(sound_path, part))
			.++

/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/wait(time)
	var/deadline = world.time + time
	UNTIL(world.time >= deadline)

/// The water shared by all watery turfs
/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/get_water()
	RETURN_TYPE(/datum/element/watery_tile)
	return SSdcs.GetElement(list(/datum/element/watery_tile))

/// Splashes in the room
/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/splashes()
	. = 0
	for(var/turf/place in available_turfs)
		for(var/obj/effect/temp_visual/water_splash/splash in place)
			.++

/// Forgets all splashes and sounds
/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/calm()
	var/datum/element/watery_tile/water = get_water()
	for(var/turf/place in available_turfs)
		for(var/obj/effect/temp_visual/water_splash/splash in place)
			qdel(splash)
		if(!isnull(water.last_splashes[place]))
			water.last_splashes[place] = world.time - 1 SECONDS
	ear.heard.Cut()

/// Moves a thing from one turf to another and compares the splashes and their sounds with what is expected
/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/expect_splash(atom/movable/thing, atom/from, turf/goal, sprites, sounds, label)
	thing.forceMove(from)
	calm()
	thing.forceMove(goal)
	expect_calm(sprites, sounds, label)

/datum/unit_test/room_test/water_pool/heat/ice/effects/proc/expect_calm(sprites, sounds, label)
	if(splashes() != sprites || heard("water/splash") != sounds)
		TEST_FAIL("[label]: [splashes()] splashes with [heard("water/splash")] sounds, expected [sprites] with [sounds]")

/// Which things splash, and from where
/datum/unit_test/room_test/water_pool/heat/ice/effects/splash

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/check()
	check_kinds()
	check_places()
	check_above()
	check_bridge()
	check_ice()
	check_sounds()
	check_limit()

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_kinds()
	var/list/loud = list(
		/mob/living/carbon/human,
		/mob/living/simple_animal/mouse,
		/obj/structure/closet,
		/obj/machinery/pool_panel,
		/obj/vehicle/ridden,
		/obj/mecha/working/ripley,
	)
	for(var/path in loud)
		var/atom/movable/thing = allocate(path, dry)
		expect_splash(thing, dry, tile, 1, 1, "[path] into a pool")
		qdel(thing)
	// A ghost needs a body to come from.
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, spot(6))
	for(var/path in list(/obj/effect/overlay, /mob/dead/observer, /obj/projectile))
		var/atom/movable/thing = allocate(path, ispath(path, /mob) ? body : dry)
		expect_splash(thing, dry, tile, 0, 0, "[path] into a pool")
		// Not even when they are thrown
		get_water().on_throw_landed(thing)
		expect_calm(0, 0, "[path] thrown into a pool")
		qdel(thing)
	qdel(body)
	var/obj/item/crowbar/item = allocate(/obj/item/crowbar, dry)
	item.w_class = WEIGHT_CLASS_NORMAL
	expect_splash(item, dry, tile, 1, 1, "an item of normal size")
	item.w_class = WEIGHT_CLASS_SMALL
	expect_splash(item, dry, tile, 0, 0, "a small item")
	item.w_class = WEIGHT_CLASS_BULKY
	expect_splash(item, dry, tile, 1, 1, "a bulky item")
	ADD_TRAIT(item, TRAIT_WALLMOUNTED, "water_effects_test")
	expect_splash(item, dry, tile, 0, 0, "a thing on a wall")
	qdel(item)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_places()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, dry)
	expect_splash(person, tile, other, 0, 0, "a step from water to water")
	calm()
	person.forceMove(dry)
	expect_calm(0, 0, "a step out of the water")
	expect_splash(person, dry, other, 1, 1, "a step into the water")

	calm()
	var/obj/structure/closet/made = allocate(/obj/structure/closet, tile)
	expect_calm(0, 0, "a closet made in the water")
	made.moveToNullspace()
	made.forceMove(tile)
	expect_calm(0, 0, "a closet out of nowhere")
	expect_splash(person, made, tile, 0, 0, "a person out of a closet under water")
	expect_splash(person, dry, tile, 1, 1, "a person who comes back into the water")
	qdel(made)

	// Water that comes to those who are there already
	pool.take_water(2000)
	person.forceMove(tile)
	calm()
	pool.add_water(2000, T20C)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_IMMERSED), "a person in a filled pool isn't in the water")
	expect_calm(0, 0, "water let in around a person")

	// Any water does it, not only that of pools.
	var/turf/scenery = spot(1, 3)
	scenery = scenery.ChangeTurf(/turf/simulated/floor/water)
	expect_splash(person, dry, scenery, 1, 1, "a step into a river")
	expect_splash(person, tile, scenery, 0, 0, "a step from a pool into a river")
	qdel(person)

/// A catwalk or a table over the water is a dry place
/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_bridge()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, dry)
	var/obj/structure/lattice/catwalk/bridge = allocate(/obj/structure/lattice/catwalk, tile)
	expect_splash(person, dry, tile, 0, 0, "a step onto a catwalk over the water")
	expect_splash(person, tile, other, 1, 1, "a step from a catwalk into the water")
	expect_splash(person, other, tile, 0, 0, "a step from the water onto a catwalk")
	get_water().on_throw_landed(person)
	expect_calm(0, 0, "a person thrown onto a catwalk")
	qdel(bridge)
	expect_splash(person, dry, tile, 1, 1, "a step into the water where a catwalk was")

	var/obj/structure/table/table = allocate(/obj/structure/table, tile)
	var/obj/item/crowbar/item = allocate(/obj/item/crowbar, dry)
	item.w_class = WEIGHT_CLASS_NORMAL
	expect_splash(item, person, tile, 0, 0, "an item put on a table in the water")
	qdel(item)
	qdel(table)
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_above()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, dry)
	ADD_TRAIT(person, TRAIT_MOVE_FLYING, "water_effects_test")
	expect_splash(person, dry, tile, 0, 0, "a person who flies")
	REMOVE_TRAIT(person, TRAIT_MOVE_FLYING, "water_effects_test")
	expect_splash(person, dry, tile, 1, 1, "a person who flies no more")
	var/movement_type = person.movement_type
	person.movement_type |= FLOATING
	expect_splash(person, dry, tile, 0, 0, "a person who floats")
	person.movement_type = movement_type

	person.forceMove(dry)
	var/obj/structure/chair/chair = allocate(/obj/structure/chair, dry)
	person.buckled = chair
	chair.movement_type |= FLYING
	expect_splash(person, dry, tile, 0, 0, "a person on a flying chair")
	chair.movement_type &= ~FLYING
	expect_splash(person, dry, tile, 1, 1, "a person on a chair")
	person.buckled = null
	qdel(chair)

	// What is thrown splashes where it lands and nowhere before.
	var/obj/item/pen/pen = allocate(/obj/item/pen, dry)
	pen.w_class = WEIGHT_CLASS_TINY
	// Out of the way of the pen
	person.forceMove(spot(6))
	calm()
	throw_to(pen, other)
	TEST_ASSERT(pen.loc == other, "a pen thrown into the pool lies at [pen.x],[pen.y]")
	expect_calm(1, 1, "a pen thrown into the pool")
	if(locate(/obj/effect/temp_visual/water_splash) in tile)
		TEST_FAIL("a pen splashed in water it flew over")
	person.forceMove(dry)
	calm()
	throw_to(person, spot(4))
	TEST_ASSERT(person.x > other.x, "a person thrown over the pool fell in at [person.x]")
	expect_calm(0, 0, "a person thrown over the pool")
	person.forceMove(dry)
	person.m_intent = MOVE_INTENT_WALK
	calm()
	throw_to(person, other)
	expect_calm(1, 1, "a person with walk intent thrown into the pool")
	ADD_TRAIT(person, TRAIT_MOVE_FLYING, "water_effects_test")
	calm()
	get_water().on_throw_landed(person)
	expect_calm(0, 0, "a thrown person who flies on")
	qdel(pen)
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/throw_to(atom/movable/thing, turf/goal)
	thing.throw_at(goal, get_dist(thing, goal), 1, spin = FALSE)
	var/deadline = world.time + 5 SECONDS
	UNTIL(!thing.throwing || world.time > deadline)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_ice()
	fill_pool(pool, 2000, T0C)
	set_ice(pool, 0.2)
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, dry)
	expect_splash(closet, dry, tile, 0, 0, "a closet onto the ice")
	get_water().on_throw_landed(closet)
	expect_calm(0, 0, "a closet thrown onto the ice")
	fill_pool(pool, 2000, T20C)
	expect_splash(closet, dry, tile, 1, 1, "a closet into the pool without its ice")
	qdel(closet)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_sounds()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, dry)
	person.m_intent = MOVE_INTENT_WALK
	expect_splash(person, dry, tile, 1, 0, "a person who walks")
	person.moving_from_pull = ear
	expect_splash(person, dry, tile, 1, 1, "a person with walk intent who is dragged")
	person.moving_from_pull = null
	person.m_intent = MOVE_INTENT_RUN
	expect_splash(person, dry, tile, 1, 1, "a person who runs")
	ADD_TRAIT(person, TRAIT_SILENT_FOOTSTEPS, "water_effects_test")
	expect_splash(person, dry, tile, 1, 0, "a person with silent steps")
	REMOVE_TRAIT(person, TRAIT_SILENT_FOOTSTEPS, "water_effects_test")
	var/silent_steps = person.dna.species.silent_steps
	person.dna.species.silent_steps = TRUE
	expect_splash(person, dry, tile, 1, 0, "a person of a silent species")
	person.dna.species.silent_steps = silent_steps
	var/obj/item/clothing/shoes/shoes = allocate(/obj/item/clothing/shoes, dry)
	person.shoes = shoes
	expect_splash(person, dry, tile, 1, 1, "a person in shoes")
	shoes.silence_steps = TRUE
	expect_splash(person, dry, tile, 1, 0, "a person in silent shoes")
	person.shoes = null
	qdel(shoes)
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/splash/proc/check_limit()
	var/list/pens = list()
	for(var/i in 1 to 4)
		pens += allocate(/obj/item/pen, dry)
	calm()
	for(var/i in 1 to 3)
		var/obj/item/pen/pen = pens[i]
		pen.throw_at(tile, 1, 1, spin = FALSE)
	wait(0.3 SECONDS)
	for(var/obj/item/pen/pen as anything in pens)
		TEST_ASSERT(!pen.throwing, "a pen still flies")
	expect_calm(1, 1, "three pens thrown at one turf at once")
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, dry)
	closet.forceMove(other)
	expect_calm(2, 2, "a closet into the next turf")
	wait(0.6 SECONDS)
	closet.forceMove(dry)
	closet.forceMove(tile)
	expect_calm(3, 3, "a closet 0.6 s later")
	wait(2 SECONDS)
	expect_calm(0, 3, "splashes 2 s later")
	QDEL_LIST(pens)
	qdel(closet)

/// Steps in shallow and deep water, on the ice and on the dry bottom
/datum/unit_test/room_test/water_pool/heat/ice/effects/steps

/datum/unit_test/room_test/water_pool/heat/ice/effects/steps/check()
	for(var/list/sounds as anything in list(GLOB.footstep, GLOB.barefootstep, GLOB.clawfootstep, GLOB.heavyfootstep))
		if(length(sounds[FOOTSTEP_DEEP_WATER]?[1]) != 4)
			TEST_FAIL("a kind of steps has [length(sounds[FOOTSTEP_DEEP_WATER]?[1])] sounds for deep water")
	fill_pool(pool, 0, T20C)
	var/list/dry_steps = steps_of(tile)
	expect_steps(tile, FOOTSTEP_WATER, FALSE, "a dry pool")
	fill_pool(pool, 2 * POOL_SHALLOW_LITRES, T20C)
	expect_steps(tile, FOOTSTEP_WATER, TRUE, "ankle-deep water")
	fill_pool(pool, 2 * (POOL_DEEP_LITRES - 1), T20C)
	expect_steps(tile, FOOTSTEP_WATER, TRUE, "599 l")
	fill_pool(pool, 2 * POOL_DEEP_LITRES, T0C)
	expect_steps(tile, FOOTSTEP_DEEP_WATER, TRUE, "600 l")
	set_ice(pool, 0.2)
	if(steps_of(tile) ~! dry_steps)
		TEST_FAIL("steps on the ice sound like [json_encode(steps_of(tile))]")
	fill_pool(pool, 2000, T20C)

	for(var/list/kind as anything in list(
		list(/turf/simulated/floor/water, FOOTSTEP_WATER),
		list(/turf/simulated/floor/water/beach, FOOTSTEP_WATER),
		list(/turf/simulated/floor/water/no_planet_atmos/deep, FOOTSTEP_DEEP_WATER),
		list(/turf/simulated/floor/water/deep_beach, FOOTSTEP_DEEP_WATER),
	))
		var/turf/scenery = spot(1, 3)
		scenery = scenery.ChangeTurf(kind[1])
		expect_steps(scenery, kind[2], TRUE, "[kind[1]]")

	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, tile)
	expect_walk(person, "deepwading", "footstep/water", "deep water")
	fill_pool(pool, 800, T20C)
	expect_walk(person, "footstep/water", "deepwading", "shallow water")
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/steps/proc/steps_of(turf/place)
	return list(place.footstep, place.barefootstep, place.clawfootstep, place.heavyfootstep)

/datum/unit_test/room_test/water_pool/heat/ice/effects/steps/proc/expect_steps(turf/place, step, expected, label)
	for(var/found in steps_of(place))
		if((found == step) != expected)
			TEST_FAIL("steps in [label] sound like [json_encode(steps_of(place))]")
			return

/// Four steps play the sound of two
/datum/unit_test/room_test/water_pool/heat/ice/effects/steps/proc/expect_walk(mob/living/person, wanted, unwanted, label)
	person.forceMove(tile)
	person.m_intent = MOVE_INTENT_RUN
	ear.heard.Cut()
	for(var/direction in list(EAST, WEST, EAST, WEST))
		person.Move(get_step(person, direction), direction)
	if(!heard(wanted) || heard(unwanted))
		TEST_FAIL("steps in [label] sound like [json_encode(ear.heard)]")

/// Bubbles over people who lie under water
/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/bubbles_of(mob/living/person)
	for(var/obj/effect/overlay/water_bubbles/bubbles in person.vis_contents)
		return bubbles

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/expect_bubbles(mob/living/person, expected, label)
	if(!!bubbles_of(person) != expected)
		TEST_FAIL("[expected ? "no " : ""]bubbles over [label]")

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/check()
	check_position()
	check_state()
	check_water()
	check_ice()
	check_kinds()
	check_leftovers()

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_position()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, tile)
	expect_bubbles(person, FALSE, "a person who stands in deep water")
	person.set_body_position(LYING_DOWN)
	expect_bubbles(person, TRUE, "a person who lies down in deep water")
	person.forceMove(other)
	expect_bubbles(person, TRUE, "a person dragged through deep water")
	person.set_body_position(STANDING_UP)
	expect_bubbles(person, FALSE, "a person who stood up")
	person.set_body_position(LYING_DOWN)
	person.forceMove(dry)
	expect_bubbles(person, FALSE, "a person who left the water")
	person.forceMove(tile)
	expect_bubbles(person, TRUE, "a person who came into the water lying")
	var/turf/scenery = spot(1, 3)
	scenery = scenery.ChangeTurf(/turf/simulated/floor/water/no_planet_atmos/deep)
	person.forceMove(scenery)
	expect_bubbles(person, TRUE, "a person who lies in a deep river")
	scenery = scenery.ChangeTurf(/turf/simulated/floor/water)
	expect_bubbles(person, FALSE, "a person who lies in a shallow river")
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_state()
	var/mob/living/carbon/human/person = make_lying(tile)
	ADD_TRAIT(person, TRAIT_NO_BREATH, "water_effects_test")
	expect_bubbles(person, FALSE, "a person who stopped breathing")
	person.forceMove(other)
	expect_bubbles(person, FALSE, "a person who came without breath")
	REMOVE_TRAIT(person, TRAIT_NO_BREATH, "water_effects_test")
	expect_bubbles(person, TRUE, "a person who breathes again")

	// The ear carries them without a change of position, so that only the buckling counts.
	person.set_buckled(ear)
	TEST_ASSERT_EQUAL(person.body_position, LYING_DOWN, "the position of a person who is carried")
	expect_bubbles(person, FALSE, "a person who is carried")
	person.set_buckled(null)
	TEST_ASSERT_EQUAL(person.body_position, LYING_DOWN, "the position of a person who was let go")
	expect_bubbles(person, TRUE, "a person who was let go")

	ADD_TRAIT(person, TRAIT_MOVE_FLYING, "water_effects_test")
	expect_bubbles(person, FALSE, "a person who is lifted into the air")
	REMOVE_TRAIT(person, TRAIT_MOVE_FLYING, "water_effects_test")
	expect_bubbles(person, TRUE, "a person who sank back")
	ADD_TRAIT(person, TRAIT_MOB_ELEVATED, "water_effects_test")
	expect_bubbles(person, FALSE, "a person on top of a table")
	REMOVE_TRAIT(person, TRAIT_MOB_ELEVATED, "water_effects_test")
	expect_bubbles(person, TRUE, "a person who fell off the table")

	ADD_TRAIT(person, TRAIT_FAKEDEATH, "water_effects_test")
	expect_bubbles(person, FALSE, "a person who plays dead")
	REMOVE_TRAIT(person, TRAIT_FAKEDEATH, "water_effects_test")
	expect_bubbles(person, TRUE, "a person who plays dead no more")

	var/obj/structure/lattice/catwalk/bridge = allocate(/obj/structure/lattice/catwalk, person.loc)
	expect_bubbles(person, FALSE, "a person on a catwalk over the water")
	person.forceMove(tile)
	expect_bubbles(person, TRUE, "a person who was pulled off a catwalk")
	person.forceMove(other)
	expect_bubbles(person, FALSE, "a person who was pulled onto a catwalk")
	qdel(bridge)
	expect_bubbles(person, TRUE, "a person whose catwalk is gone")

	person.throw_at(tile, 1, 1, spin = FALSE)
	TEST_ASSERT(person.throwing, "a person can't be thrown")
	expect_bubbles(person, FALSE, "a person in flight")
	var/deadline = world.time + 5 SECONDS
	UNTIL(!person.throwing || world.time > deadline)
	person.set_body_position(LYING_DOWN)
	expect_bubbles(person, TRUE, "a person who was thrown into the water")

	person.death()
	expect_bubbles(person, FALSE, "a person who died")
	person.forceMove(other)
	expect_bubbles(person, FALSE, "a dead body dragged through the water")
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_water()
	var/mob/living/carbon/human/person = make_lying(tile)
	expect_bubbles(person, TRUE, "a person who lies in a full pool")
	fill_pool(pool, 2 * (POOL_DEEP_LITRES - 1), T20C)
	expect_bubbles(person, FALSE, "a person who lies in shallow water")
	fill_pool(pool, 2 * POOL_DEEP_LITRES, T20C)
	expect_bubbles(person, TRUE, "a person the water rose over")
	pool.take_water(2000)
	expect_bubbles(person, FALSE, "a person in a drained pool")
	fill_pool(pool, 2000, T20C)
	qdel(person)

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_ice()
	fill_pool(pool, 2000, T0C)
	var/mob/living/carbon/human/person = make_lying(tile)
	set_ice(pool, 0.2)
	TEST_ASSERT(is_trapped(person), "a person who lay in the water isn't under the ice")
	expect_bubbles(person, TRUE, "a person under the ice")
	var/mob/living/carbon/human/late = make_lying(tile)
	expect_bubbles(late, FALSE, "a person who lies on the ice")
	ADD_TRAIT(person, TRAIT_NO_BREATH, "water_effects_test")
	expect_bubbles(person, FALSE, "a person under the ice who doesn't breathe")
	REMOVE_TRAIT(person, TRAIT_NO_BREATH, "water_effects_test")
	expect_bubbles(person, TRUE, "a person under the ice who breathes")
	tile.break_ice()
	TEST_ASSERT(!is_trapped(person), "a person is still trapped in a hole")
	expect_bubbles(person, TRUE, "a person who lies in a hole in the ice")
	person.set_body_position(STANDING_UP)
	expect_bubbles(person, FALSE, "a person who stands in a hole in the ice")
	person.set_body_position(LYING_DOWN)
	tile.open_until = 0
	pool.close_holes()
	expect_bubbles(person, TRUE, "a person the hole closed over")
	person.death()
	expect_bubbles(person, FALSE, "a person who died under the ice")
	qdel(person)
	qdel(late)

	fill_pool(pool, 2000, T0C)
	person = make_lying(tile)
	set_ice(pool, 0.2)
	person.forceMove(dry)
	expect_bubbles(person, FALSE, "a person taken from under the ice")
	person.forceMove(tile)
	expect_bubbles(person, FALSE, "a person put onto the ice")
	qdel(person)
	fill_pool(pool, 2000, T20C)

/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_kinds()
	var/mob/living/simple_animal/pet/dog/corgi/dog = allocate(/mob/living/simple_animal/pet/dog/corgi, dry)
	expect_kind(dog, TRUE, "a dog")
	dog.unsuitable_atmos_damage = 0
	expect_kind(dog, FALSE, "a dog that needs no air")
	dog.unsuitable_atmos_damage = 1
	dog.atmos_requirements = list("min_oxy" = 0, "min_plas" = 5)
	expect_kind(dog, FALSE, "a dog that needs no oxygen")
	qdel(dog)
	var/mob/living/basic/mothroach/moth = allocate(/mob/living/basic/mothroach, dry)
	expect_kind(moth, TRUE, "a mothroach")
	moth.unsuitable_atmos_damage = 0
	expect_kind(moth, FALSE, "a mothroach that needs no air")
	qdel(moth)
	var/mob/living/silicon/robot/robot = allocate(/mob/living/silicon/robot, dry)
	expect_kind(robot, FALSE, "a robot")
	qdel(robot)

/// Lays a mob into the deep water and looks for bubbles
/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/expect_kind(mob/living/diver, expected, label)
	diver.mobility_flags |= MOBILITY_LIEDOWN
	diver.set_body_position(LYING_DOWN)
	TEST_ASSERT_EQUAL(diver.body_position, LYING_DOWN, "the position of [label]")
	diver.forceMove(dry)
	diver.forceMove(tile)
	expect_bubbles(diver, expected, label)

/// Nothing is left of the effects once the mob, the turf or the pool is gone
/datum/unit_test/room_test/water_pool/heat/ice/effects/bubbles/proc/check_leftovers()
	var/datum/element/watery_tile/water = get_water()
	var/mob/living/carbon/human/person = make_lying(tile)
	var/obj/effect/bubbles = bubbles_of(person)
	qdel(person)
	if(!QDELETED(bubbles))
		TEST_FAIL("the bubbles of a deleted person are left")
	if(person in water.wet_dogs)
		TEST_FAIL("the water still holds a deleted person")

	var/obj/item/pen/pen = allocate(/obj/item/pen, tile)
	person = make_lying(tile)
	TEST_ASSERT(LAZYACCESS(pen._listen_lookup, COMSIG_MOVABLE_THROW_LANDED), "the water doesn't wait for a pen to land")
	TEST_ASSERT(LAZYACCESS(person._listen_lookup, COMSIG_LIVING_SET_BODY_POSITION), "the water doesn't watch how a person lies")
	bubbles = bubbles_of(person)
	person.forceMove(dry)
	pen.forceMove(dry)
	if(!QDELETED(bubbles) || person.GetComponent(/datum/component/water_bubbles))
		TEST_FAIL("the bubbles of a person who left the water are left")
	for(var/signal in list(COMSIG_MOVABLE_THROW_LANDED, COMSIG_LIVING_SET_BODY_POSITION, COMSIG_MOVABLE_POST_THROW))
		if(LAZYACCESS(pen._listen_lookup, signal) || LAZYACCESS(person._listen_lookup, signal))
			TEST_FAIL("[signal] of things that left the water is still listened to")

	person.forceMove(other)
	pen.forceMove(other)
	bubbles = bubbles_of(person)
	other.ChangeTurf(/turf/simulated/floor/plasteel)
	if(!QDELETED(bubbles) || bubbles_of(person))
		TEST_FAIL("bubbles are left where the pool was filled in")
	if(!isnull(water.last_splashes[spot(2)]))
		TEST_FAIL("a floor still counts as water")
	if(LAZYACCESS(pen._listen_lookup, COMSIG_MOVABLE_THROW_LANDED))
		TEST_FAIL("water that is gone waits for a pen to land")

	person.forceMove(tile)
	bubbles = bubbles_of(person)
	TEST_ASSERT(bubbles, "no bubbles over a person who lies in what is left of the pool")
	qdel(pool)
	if(!QDELETED(bubbles) || bubbles_of(person))
		TEST_FAIL("bubbles are left in a pool without its water")
	if(tile.look || !isnull(water.last_splashes[tile]))
		TEST_FAIL("a pool turf without its water still looks wet")
	qdel(person)
	qdel(pen)

/// How deep people look immersed, and the ice in the panel
/datum/unit_test/room_test/water_pool/heat/ice/effects/look

/// The mask over the lower part of a thing, or null
/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/mask_of(atom/movable/thing)
	for(var/atom/movable/immerse_mask/mask in thing.vis_contents)
		return mask.icon_state

/// Lets water in or out until there is so much per tile
/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/set_litres(litres)
	var/change = litres * length(pool.tiles) - pool.litres
	if(change > 0)
		pool.add_water(change, T20C)
	else
		pool.take_water(-change)

/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/expect_look(atom/movable/thing, litres, mask, label = "water")
	set_litres(litres)
	if(mask_of(thing) != mask)
		TEST_FAIL("[label] at [litres] l a tile: the mask is [mask_of(thing) || "none"], expected [mask || "none"]")

/datum/unit_test/room_test/water_pool/heat/ice/effects/look/check()
	var/list/states = icon_states('icons/effects/effects.dmi')
	for(var/mask in list("immerse_shallow", "immerse", "immerse_deep"))
		if(!(mask in states))
			TEST_FAIL("there is no mask [mask]")
	set_litres(0)
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human, tile)
	for(var/list/step as anything in list(
		list(99, null),
		list(100, "immerse_shallow"),
		list(299, "immerse_shallow"),
		list(300, "immerse"),
		list(599, "immerse"),
		list(600, "immerse_deep"),
		list(1000, "immerse_deep"),
	))
		expect_look(person, step[1], step[2], "rising water")
	for(var/list/step as anything in list(
		list(600, "immerse_deep"),
		list(599.9, "immerse"),
		list(295.1, "immerse"),
		list(294.9, "immerse_shallow"),
		list(95.1, "immerse_shallow"),
		list(94.9, null),
	))
		expect_look(person, step[1], step[2], "falling water")

	for(var/line in list(100, 300))
		set_litres(line)
		var/mask = mask_of(person)
		for(var/i in 1 to 3)
			expect_look(person, line - 4.9, mask, "swaying water")
			if(tile.icon != 'icons/misc/beach.dmi')
				TEST_FAIL("the water at [line - 4.9] l a tile isn't seen")
			expect_look(person, line + 4.9, mask, "swaying water")

	for(var/list/step as anything in list(list(200, "щиколотку"), list(400, "пояс")))
		set_litres(step[1])
		if(!findtext(jointext(tile.examine(person), " "), step[2]))
			TEST_FAIL("[step[1]] l a tile aren't described as up to [step[2]]")
	check_swimming(person)
	check_effects(person)
	check_tiles(person)
	check_panel()

/// Nobody who comes from a deep river swims on in water that just got too shallow for it
/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/check_swimming(mob/living/carbon/human/person)
	set_litres(1000)
	set_litres(597)
	var/turf/river = spot(1, 3)
	river = river.ChangeTurf(/turf/simulated/floor/water/no_planet_atmos/deep)
	// Things that lie on a tile already keep what comes there in the hands of the same element.
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, tile)
	person.forceMove(river)
	TEST_ASSERT(person.has_status_effect(/datum/status_effect/swimming), "nobody swims in a deep river")
	person.forceMove(tile)
	if(person.has_status_effect(/datum/status_effect/swimming))
		TEST_FAIL("a person from a deep river swims in 597 l a tile")
	qdel(closet)

/// A new mask alone doesn't wet, wash or tire anyone, as a step into the water does
/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/check_effects(mob/living/carbon/human/person)
	set_litres(200)
	var/datum/status_effect/wetness = person.has_status_effect(/datum/status_effect/watery_tile_wetness)
	TEST_ASSERT_NOTNULL(wetness, "a person in the water doesn't get wet")
	var/datum/status_effect/stacking/wet/wet = person.has_status_effect(/datum/status_effect/stacking/wet)
	TEST_ASSERT_NOTNULL(wet, "a person in the water has no wet stacks")
	wet.stacks = 1
	var/mob/living/carbon/human/flier = allocate(/mob/living/carbon/human, tile)
	ADD_TRAIT(flier, TRAIT_MOVE_FLYING, "water_effects_test")
	expect_look(person, 400, "immerse")
	if(wet.stacks != 1 || person.has_status_effect(/datum/status_effect/watery_tile_wetness) != wetness)
		TEST_FAIL("water that rises to the waist wets like a step into the water")
	if(mask_of(flier))
		TEST_FAIL("a person who flies looks immersed")
	if(HAS_TRAIT_FROM(person, TRAIT_IMMERSED, POOL_LOOK_TRAIT))
		TEST_FAIL("a new mask leaves its trait behind")
	qdel(flier)
	person.forceMove(dry)
	if(mask_of(person) || HAS_TRAIT(person, TRAIT_IMMERSED))
		TEST_FAIL("a person who left the pool still looks immersed")
	person.forceMove(tile)

/// Turfs that join, break off or open in the ice show the look of their pool
/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/check_tiles(mob/living/carbon/human/person)
	var/mob/living/carbon/human/beside = allocate(/mob/living/carbon/human, spot(3))
	set_litres(1000)
	var/turf/simulated/floor/pool/joined = place(3)
	if(tile.look != POOL_LOOK_NECK || mask_of(beside) != "immerse_deep")
		TEST_FAIL("a turf that joined a pool of 667 l a tile shows [mask_of(beside)]")
	set_litres(297)
	set_litres(200)
	set_litres(300)
	set_litres(297)
	other.ChangeTurf(/turf/simulated/floor/plasteel)
	TEST_ASSERT(tile.pool != joined.pool, "a pool cut in two is still one")
	if(mask_of(person) != "immerse" || mask_of(beside) != "immerse")
		TEST_FAIL("the halves of a pool of 297 l a tile show [mask_of(person)] and [mask_of(beside)]")
	other = place(2)
	TEST_ASSERT(tile.pool == joined.pool, "two pools with a turf between them aren't one")
	pool = tile.pool
	set_litres(1000)
	if(mask_of(person) != "immerse_deep" || mask_of(beside) != "immerse_deep")
		TEST_FAIL("a full pool of two halves shows [mask_of(person)] and [mask_of(beside)]")

	fill_pool(pool, 3000, T0C)
	set_ice(pool, 0.2)
	if(mask_of(person))
		TEST_FAIL("a person on the ice looks immersed")
	tile.break_ice()
	if(mask_of(person) != "immerse_deep")
		TEST_FAIL("a person in a hole in the ice shows [mask_of(person)]")
	tile.open_until = 0
	fill_pool(pool, 3000, T20C)
	qdel(beside)

/datum/unit_test/room_test/water_pool/heat/ice/effects/look/proc/check_panel()
	var/obj/machinery/pool_panel/panel = allocate(/obj/machinery/pool_panel, dry)
	fill_pool(pool, 3000, T0C)
	TEST_ASSERT_EQUAL(panel.ui_data()["ice"], 0, "percent of ice the panel shows for water")
	set_ice(pool, 0.001)
	TEST_ASSERT_EQUAL(panel.ui_data()["ice"], 1, "percent of ice the panel shows for a thousandth")
	set_ice(pool, 0.3)
	TEST_ASSERT_EQUAL(panel.ui_data()["ice"], 30, "percent of ice the panel shows for three tenths")
	qdel(panel)
