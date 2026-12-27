/// What the last balloon alert over a person said
GLOBAL_VAR_INIT(moving_water_alert, "")

/mob/living/carbon/human/balloon_alert(mob/viewer, text)
	GLOB.moving_water_alert = text
	return ..()

/// A floor that counts how often its look changed
/turf/simulated/floor/plating/wet_floor_test/counting
	var/looks = 0

/turf/simulated/floor/plating/wet_floor_test/counting/add_overlay(list/add_overlays)
	looks++
	return ..()

/// A cleanbot that counts its searches
/mob/living/simple_animal/bot/cleanbot/moving_water_test
	var/searches = 0

/mob/living/simple_animal/bot/cleanbot/moving_water_test/find_work()
	searches++
	return ..()

/mob/living/simple_animal/bot/cleanbot/moving_water_test/scan(atom/scan_type, atom/old_target, scan_range = DEFAULT_SCAN_RANGE)
	searches++
	return ..()

/// Shared setup of the tests of what brings water to a floor and takes it away
/datum/unit_test/room_test/wet_floor/moving
	abstract_type = /datum/unit_test/room_test/wet_floor/moving
	/// How far litres may be off after an action
	var/margin = 0.001

/// Litres of water on a tile
/datum/unit_test/room_test/wet_floor/moving/proc/litres_on(turf/tile)
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	return wet_floor ? wet_floor.water : 0

/// The wet floor of a tile, with exactly this much on it. The air leaves it alone.
/datum/unit_test/room_test/wet_floor/moving/make_wet(turf/simulated/tile, water, ice = 0)
	var/datum/component/wet_floor/wet_floor = ..()
	wet_floor.next_look = world.time + 10 MINUTES
	return wet_floor

/datum/unit_test/room_test/wet_floor/moving/proc/make_dry(turf/tile)
	qdel(tile.GetComponent(/datum/component/wet_floor))

/// A container of this type with nothing but `units` of a reagent
/datum/unit_test/room_test/wet_floor/moving/proc/fill(atom/movable/container, units, reagent = /datum/reagent/water)
	container.reagents.clear_reagents()
	if(units)
		container.reagents.add_reagent(reagent, units)

/datum/unit_test/room_test/wet_floor/moving/proc/click(mob/living/user, obj/item/tool, atom/target, right = FALSE)
	user.next_move = 0
	tool.melee_attack_chain(user, target, right ? list(RIGHT_CLICK = "1") : list())

/datum/unit_test/room_test/wet_floor/moving/proc/make_user(turf/place)
	RETURN_TYPE(/mob/living/carbon/human)
	return allocate(/mob/living/carbon/human, place)

/// Waits until the condition of a callback holds, for 5 seconds at most
/datum/unit_test/room_test/wet_floor/moving/proc/wait_for(datum/callback/condition, label)
	var/deadline = world.time + 5 SECONDS
	UNTIL(condition.Invoke() || world.time > deadline)
	if(!condition.Invoke())
		TEST_FAIL("[label]: never ended")

// MARK: Pouring out

/// Water that is poured out lands on the floor, all of it and once
/datum/unit_test/room_test/wet_floor/moving/pouring

/datum/unit_test/room_test/wet_floor/moving/pouring/Run()
	var/turf/simulated/floor/tile = place(1, 1)
	check_splash(tile)
	check_people(tile)
	check_clicks(tile)
	check_others(tile)
	check_places()
	check_pool()

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_splash(turf/simulated/floor/tile)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	for(var/units in list(1, 2, 3, 50, 99))
		make_dry(tile)
		fill(bucket, units)
		bucket.splash_reagents(tile)
		expect(litres_on(tile), units * 0.1, margin, "[units] units splashed on a floor")
		expect(bucket.reagents.total_volume, 0, 0, "units left of [units]")
	make_wet(tile, 8)
	fill(bucket, 50)
	bucket.splash_reagents(tile)
	expect(litres_on(tile), 10, margin, "5 l splashed on 8 l")

	// Only water becomes litres, and the rest acts as ever.
	make_dry(tile)
	fill(bucket, 20, /datum/reagent/water/mineral)
	bucket.reagents.add_reagent(/datum/reagent/water, 10)
	bucket.reagents.add_reagent(/datum/reagent/lube, 10)
	bucket.splash_reagents(tile)
	expect(litres_on(tile), 3, margin, "3 l of two waters with lube")
	if(!(tile.is_wet() & TURF_WET_LUBE))
		TEST_FAIL("lube splashed with water is gone")
	make_dry(tile)
	fill(bucket, 30, /datum/reagent/consumable/drink/milk)
	bucket.splash_reagents(tile)
	expect(litres_on(tile), 0, 0, "litres of milk")

	// Sprinkling uses nothing up, and leaves a film.
	make_dry(tile)
	var/datum/reagent/water/water = new()
	water.reaction_turf(tile, 2)
	expect(litres_on(tile), 0, 0, "2 units sprinkled")
	water.reaction_turf(tile, 3)
	expect(litres_on(tile), 0.005, 0.0001, "3 units sprinkled")
	water.reaction_turf(tile, 100)
	expect(litres_on(tile), 0.005, 0.0001, "100 units sprinkled")
	make_dry(tile)

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_people(turf/simulated/floor/tile)
	var/mob/living/carbon/human/victim = make_user(tile)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	fill(bucket, 50)
	bucket.splash_reagents(victim)
	expect(litres_on(tile), 0, 0, "litres past a person who got all of it")
	// 0 to 5 tenths of a thrown bucket miss the person.
	var/most = 0
	for(var/attempt in 1 to 40)
		make_dry(tile)
		fill(bucket, 50)
		bucket.splash_reagents(victim, was_thrown = TRUE)
		var/litres = litres_on(tile)
		most = max(most, litres)
		expect(litres, round(litres, 0.5), margin, "litres past a person, in tenths of the bucket")
		if(most >= 1)
			break
	if(most < 1 || most > 2.5 + margin)
		TEST_FAIL("up to [most] l went past a person")
	qdel(victim)
	make_dry(tile)

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_clicks(turf/simulated/floor/tile)
	var/turf/simulated/floor/stand = place(1, 0)
	var/mob/living/carbon/human/user = make_user(stand)
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	user.put_in_active_hand(bucket)
	user.a_intent = INTENT_HARM
	fill(bucket, 40)
	click(user, bucket, tile, TRUE)
	expect(litres_on(tile), 4, margin, "4 l poured out with a click")
	expect(bucket.reagents.total_volume, 0, 0, "units left after a click")
	user.a_intent = INTENT_HELP
	user.drop_item_ground(bucket, force = TRUE)

	var/obj/item/crowbar/crowbar = allocate(/obj/item/crowbar)
	crowbar.toolspeed = 0.02
	user.put_in_active_hand(crowbar)
	for(var/path in list(/obj/structure/mopbucket, /obj/structure/janitorialcart))
		make_dry(tile)
		var/obj/structure/emptied = allocate(path, tile)
		fill(emptied, 60)
		INVOKE_ASYNC(src, PROC_REF(click), user, crowbar, emptied)
		wait_for(CALLBACK(src, PROC_REF(is_empty), emptied), "emptying [path]")
		expect(litres_on(tile), 6, margin, "6 l out of [path]")
		qdel(emptied)
	qdel(user)
	make_dry(tile)

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/is_empty(atom/container)
	return !container.reagents.total_volume

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_others(turf/simulated/floor/tile)
	var/obj/item/toy/waterballoon/balloon = allocate(/obj/item/toy/waterballoon)
	fill(balloon, 10)
	balloon.balloon_burst(tile)
	balloon.balloon_burst(tile)
	expect(litres_on(tile), 1, margin, "1 l in a balloon that burst")
	make_dry(tile)
	var/obj/item/tripwire/tripwire = allocate(/obj/item/tripwire, tile)
	var/obj/item/reagent_containers/cup/glass/drinkingglass/glass = allocate(/obj/item/reagent_containers/cup/glass/drinkingglass)
	fill(glass, 30)
	glass.on_tripwire_trigger(tripwire)
	expect(litres_on(tile), 3, margin, "3 l in a glass on a tripwire")
	for(var/obj/item/shard/shard in tile)
		qdel(shard)
	make_dry(tile)
	// A paint bucket pours 5 units at a time.
	var/obj/item/reagent_containers/cup/paint/red/paint = allocate(/obj/item/reagent_containers/cup/paint/red)
	fill(paint, 20)
	paint.afterattack(tile, make_user(place(1, 0)), TRUE, list())
	var/deadline = world.time + 1 SECONDS
	UNTIL(world.time >= deadline)
	expect(litres_on(tile), 0.5, margin, "5 units of water out of a paint bucket")
	expect(paint.reagents.total_volume, 15, 0.001, "units left in a paint bucket")
	make_dry(tile)
	// Water dries as it lands on the drying agent.
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	fill(bucket, 40)
	bucket.reagents.add_reagent(/datum/reagent/drying_agent, 1)
	bucket.splash_reagents(tile)
	expect(litres_on(tile), 3, margin, "4 l with a unit of drying agent")
	make_dry(tile)
	// Carpet replaces the floor, and the water stays on it.
	var/turf/simulated/floor/covered = place(3, 3, /turf/simulated/floor/plating)
	fill(bucket, 40)
	bucket.reagents.add_reagent(/datum/reagent/carpet, 5)
	bucket.splash_reagents(covered)
	covered = place_of(3, 3)
	if(!istype(covered, /turf/simulated/floor/carpet))
		TEST_FAIL("carpet reagent made [covered.type]")
	expect(litres_on(covered), 4, margin, "4 l with carpet")
	covered = place(3, 3, /turf/simulated/floor/plating)
	make_wet(covered, 2, 1)
	fill(bucket, 40)
	bucket.reagents.add_reagent(/datum/reagent/carpet, 5)
	bucket.reagents.add_reagent(/datum/reagent/drying_agent, 1)
	bucket.splash_reagents(covered)
	expect_litres(place_of(3, 3), 5, 1, "4 l with carpet and drying agent on 2 l and ice")
	make_dry(place_of(3, 3))
	check_wall()
	check_open_space()

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/place_of(x, y)
	return locate(run_loc_floor_bottom_left.x + x, run_loc_floor_bottom_left.y + y, run_loc_floor_bottom_left.z)

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_wall()
	var/turf/simulated/wall/wall = place(3, 3, /turf/simulated/wall)
	var/obj/item/reagent_containers/cup/paint/red/paint = allocate(/obj/item/reagent_containers/cup/paint/red)
	var/mob/living/carbon/human/user = make_user(place(3, 2))
	fill(paint, 20)
	paint.afterattack(wall, user, TRUE, list())
	var/deadline = world.time + 1 SECONDS
	UNTIL(world.time >= deadline)
	expect(litres_on(wall), 0.005, 0.0001, "a paint bucket on a wall")
	if(findtext(jointext(wall.examine(user), "\n"), "влажный"))
		TEST_FAIL("examining tells that a wall is a wet floor")
	make_dry(wall)

/// Water poured into open space falls on the turf below
/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_open_space()
	var/turf/below = get_step(place_of(3, 3), DOWN)
	TEST_ASSERT_NOTNULL(below, "no level under the tests")
	var/list/links = SSmapping.multiz_levels[run_loc_floor_bottom_left.z]
	var/list/links_below = SSmapping.multiz_levels[below.z]
	var/old_link = links[Z_LEVEL_DOWN]
	var/old_link_below = links_below[Z_LEVEL_UP]
	var/old_type = below.type
	links[Z_LEVEL_DOWN] = TRUE
	links_below[Z_LEVEL_UP] = TRUE
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	for(var/list/kind in list(list(/turf/simulated/floor/plating, 5), list(/turf/simulated/wall, 0)))
		var/turf/simulated/landing = below.ChangeTurf(kind[1])
		var/turf/simulated/open = place(3, 3, /turf/simulated/openspace)
		fill(bucket, 50)
		bucket.splash_reagents(open)
		expect(litres_on(landing), kind[2], margin, "[kind[1]] under open space")
		if(litres_on(open) > 0.005001)
			TEST_FAIL("[litres_on(open)] l hang in open space over [kind[1]]")
		make_dry(landing)
		make_dry(open)
		place(3, 3)
		below = landing
	below.ChangeTurf(old_type)
	links[Z_LEVEL_DOWN] = old_link
	links_below[Z_LEVEL_UP] = old_link_below

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_places()
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	for(var/path in list(/turf/simulated/floor/noslip, /turf/simulated/floor/plating/asteroid, /turf/simulated/floor/chasm, /turf/simulated/wall))
		var/turf/simulated/place = place(3, 3, path)
		fill(bucket, 50)
		bucket.splash_reagents(place)
		expect(bucket.reagents.total_volume, 0, 0, "units left after a splash on [path]")
		if(litres_on(place) > 0.005001)
			TEST_FAIL("[path] took [litres_on(place)] l")
		make_dry(place)

/datum/unit_test/room_test/wet_floor/moving/pouring/proc/check_pool()
	var/turf/simulated/floor/pool/basin = place(3, 3, /turf/simulated/floor/pool)
	var/mob/living/carbon/human/user = make_user(place(3, 2))
	var/obj/item/reagent_containers/cup/bucket/bucket = allocate(/obj/item/reagent_containers/cup/bucket)
	user.put_in_active_hand(bucket)
	for(var/start in list(20, 500))
		basin.pool.add_water(start, T20C)
		for(var/way in list("splash", INTENT_HELP, INTENT_HARM))
			var/before = basin.pool.litres + basin.pool.litres_rest + litres_on(basin)
			fill(bucket, 50)
			if(way == "splash")
				bucket.splash_reagents(basin)
			else
				user.a_intent = way
				click(user, bucket, basin, TRUE)
			expect(basin.pool.litres + basin.pool.litres_rest + litres_on(basin) - before, 5, margin, "a bucket for a pool with [start] l or more, [way]")
			expect(bucket.reagents.total_volume, 0, 0, "units left after a pool, [way]")
	// The water keeps its temperature.
	var/cold = basin.pool.temperature
	fill(bucket, 100)
	bucket.reagents.chem_temp = T0C + 90
	bucket.splash_reagents(basin)
	var/litres = basin.pool.litres + basin.pool.litres_rest
	expect(basin.pool.temperature - cold, 10 / litres * (T0C + 90 - cold), 0.05 * 10 / litres * (T0C + 90 - cold), "kelvin a bucket of hot water warms a pool by")
	qdel(user)

// MARK: Extinguishers

/// Water of an extinguisher lands where its particles end, once
/datum/unit_test/room_test/wet_floor/moving/extinguisher

/datum/unit_test/room_test/wet_floor/moving/extinguisher/Run()
	check_particle()
	check_spray()

/// Litres on the floors around the room, and none in the way
/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/litres_around()
	. = 0
	for(var/turf/simulated/tile in range(12, run_loc_floor_bottom_left))
		. += litres_on(tile)

/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/dry_around()
	for(var/turf/simulated/tile in range(12, run_loc_floor_bottom_left))
		make_dry(tile)

/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/no_particles()
	for(var/obj/effect/particle_effect/water/extinguisher/particle in range(12, run_loc_floor_bottom_left))
		return FALSE
	return TRUE

/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/make_particle(turf/start, units = 1)
	RETURN_TYPE(/obj/effect/particle_effect/water/extinguisher)
	var/obj/effect/particle_effect/water/extinguisher/particle = new(start)
	particle.reagents = new /datum/reagents(5)
	particle.reagents.my_atom = particle
	particle.reagents.add_reagent(/datum/reagent/water, units)
	return particle

/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/check_particle()
	dry_around()
	var/turf/simulated/floor/start = place(0, 0)
	var/turf/simulated/floor/end = place(3, 0)
	var/obj/effect/particle_effect/water/extinguisher/particle = make_particle(start)
	particle.move_at(end, 1, 3)
	expect(litres_around(), 0, 0, "litres before a particle lands")
	wait_for(CALLBACK(src, PROC_REF(no_particles)), "a flying particle")
	expect(litres_on(end), 0.1, margin, "litres where a particle ends")
	expect(litres_around(), 0.1, margin, "litres of a particle")

	dry_around()
	qdel(make_particle(start))
	expect(litres_on(start), 0.1, margin, "litres of a particle deleted in its way")
	dry_around()
	var/turf/simulated/wall/wall = place(3, 3, /turf/simulated/wall)
	qdel(make_particle(wall))
	expect(litres_around(), 0, 0, "litres of a particle in a wall")
	place(3, 3)

/datum/unit_test/room_test/wet_floor/moving/extinguisher/proc/check_spray()
	var/mob/living/carbon/human/user = make_user(place(0, 0))
	var/obj/item/extinguisher/extinguisher = allocate(/obj/item/extinguisher)
	user.put_in_active_hand(extinguisher)
	extinguisher.safety = FALSE
	for(var/list/amounts in list(list(50, 45), list(1.05, 0)))
		dry_around()
		fill(extinguisher, amounts[1])
		COOLDOWN_RESET(extinguisher, last_use)
		extinguisher.afterattack(place(3, 2), user, FALSE, list())
		expect(extinguisher.reagents.total_volume, amounts[2], 0.0001, "units left of [amounts[1]] in an extinguisher")
		wait_for(CALLBACK(src, PROC_REF(no_particles)), "a spray")
		expect(litres_around(), (amounts[1] - amounts[2]) * 0.1, margin, "litres of a spray of [amounts[1]] units")
	dry_around()

// MARK: Mops

/// A mop lays a film on a damp floor, and takes up a puddle into itself and a bucket
/datum/unit_test/room_test/wet_floor/moving/mop
	var/mob/living/carbon/human/user
	var/obj/item/mop/mop
	var/turf/simulated/floor/tile

/datum/unit_test/room_test/wet_floor/moving/mop/Destroy()
	user = null
	mop = null
	tile = null
	return ..()

/datum/unit_test/room_test/wet_floor/moving/mop/Run()
	tile = place(1, 1)
	user = make_user(place(1, 0))
	mop = allocate(/obj/item/mop)
	user.put_in_active_hand(mop)
	var/datum/component/cleaner/cleaner = mop.GetComponent(/datum/component/cleaner)
	cleaner.base_cleaning_duration = 1
	check_laying()
	check_mop()
	check_buckets()
	for(var/path in list(/obj/structure/mopbucket, /obj/structure/janitorialcart))
		check_dip(path)

/datum/unit_test/room_test/wet_floor/moving/mop/proc/is_done()
	for(var/atom/cleaned as anything in tile.contents + tile)
		if(HAS_TRAIT(cleaned, TRAIT_CURRENTLY_CLEANING))
			return FALSE
	return TRUE

/// A stroke of a mop with `units` of water over `water` litres. Fails unless this much is on the floor and in the mop after it.
/datum/unit_test/room_test/wet_floor/moving/mop/proc/stroke(units, water, wanted_water, wanted_units, label, alert = "", ice = 0, reagent = /datum/reagent/water, obj/structure/removed, atom/target = tile)
	make_dry(tile)
	if(water || ice)
		make_wet(tile, water, ice)
	fill(mop, units, reagent)
	GLOB.moving_water_alert = ""
	click(user, mop, target)
	if(removed)
		qdel(removed)
	wait_for(CALLBACK(src, PROC_REF(is_done)), label)
	expect(litres_on(tile), wanted_water, margin, "[label], litres on the floor")
	expect(mop.reagents.total_volume, wanted_units, 0.01, "[label], units in the mop")
	if(GLOB.moving_water_alert != alert)
		TEST_FAIL("[label]: the alert is \"[GLOB.moving_water_alert]\", expected \"[alert]\"")
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	expect(wet_floor ? wet_floor.ice : 0, ice, margin, "[label], litres of ice")

/datum/unit_test/room_test/wet_floor/moving/mop/proc/check_laying()
	stroke(5, 0, 0.005, 4, "a dry floor")
	stroke(5, 0.05, 0.05, 4, "a damp floor")
	stroke(0, 0.05, 0.05, 0, "a dry mop on a damp floor", "mop is dry!")

/datum/unit_test/room_test/wet_floor/moving/mop/proc/check_mop()
	stroke(0, 0.3, 0.005, 2.95, "a dry mop on 0.3 l")
	stroke(3, 4, 3.8, 5, "a mop with room on 4 l")
	stroke(5, 4, 4, 5, "a full mop on 4 l", "некуда собрать воду!")
	stroke(4.95, 4, 4, 4.95, "a mop full of cleaner on 4 l", "некуда собрать воду!", reagent = /datum/reagent/space_cleaner)
	stroke(1, 0.2, 0.005, 2.95, "water between ice", ice = 3)
	// A refused stroke doesn't clean either.
	for(var/list/kind in list(list(5, 4, /datum/reagent/water, TRUE), list(4.95, 4, /datum/reagent/space_cleaner, TRUE), list(5, 0.05, /datum/reagent/water, FALSE)))
		var/obj/effect/decal/cleanable/dirt/dirt = new(tile)
		var/refused = kind[4]
		stroke(kind[1], kind[2], kind[2], refused ? kind[1] : 4, "[kind[1]] units over [kind[2]] l and dirt", refused ? "некуда собрать воду!" : "", reagent = kind[3])
		if(!!QDELETED(dirt) == refused)
			TEST_FAIL("dirt under [kind[2]] l is [refused ? "gone after a refused stroke" : "still there after a stroke"]")
		qdel(dirt)
	// A click on dirt in a puddle is a stroke over the puddle. A dry mop takes water up but doesn't clean.
	for(var/list/kind in list(list(0, 0.3, 0.005, 2.95, FALSE), list(3, 0.2, 0.005, 4.95, TRUE), list(5, 4, 4, 5, FALSE), list(5, 0.05, 0.05, 4, TRUE)))
		var/obj/effect/decal/cleanable/dirt/dirt = new(tile)
		stroke(kind[1], kind[2], kind[3], kind[4], "a click with [kind[1]] units on dirt under [kind[2]] l", kind[2] == 4 ? "некуда собрать воду!" : "", target = dirt)
		if(!!QDELETED(dirt) != kind[5])
			TEST_FAIL("dirt under [kind[2]] l is [kind[5] ? "still there" : "gone"] after a click on it with [kind[1]] units")
		qdel(dirt)

/datum/unit_test/room_test/wet_floor/moving/mop/proc/check_buckets()
	for(var/path in list(/obj/structure/mopbucket, /obj/structure/janitorialcart))
		var/obj/structure/bucket = allocate(path, place(0, 0))
		fill(bucket, 50)
		stroke(5, 5, 3, 5, "a full mop next to [path]")
		expect(bucket.reagents.total_volume, 70, 0.01, "units in [path] after a full mop")
		fill(bucket, 50)
		stroke(0, 5, 2.5, 5, "a dry mop next to [path]")
		expect(bucket.reagents.total_volume, 70, 0.01, "units in [path] after a dry mop")
		fill(bucket, 95)
		stroke(5, 5, 4.5, 5, "a full mop next to [path] with room for 5")
		expect(bucket.reagents.total_volume, 100, 0.01, "units in [path] with room for 5")
		var/obj/effect/decal/cleanable/dirt/dirt = new(tile)
		stroke(5, 5, 5, 5, "a full mop next to a full [path]", "некуда собрать воду!")
		if(QDELETED(dirt))
			TEST_FAIL("a stroke refused next to a full [path] cleaned the floor")
		qdel(dirt)
		fill(bucket, 50)
		stroke(0, 0.3, 0.005, 2.95, "water that fits into the mop next to [path]")
		expect(bucket.reagents.total_volume, 50, 0.01, "units in [path] while the mop has room")
		stroke(0, 1.505, 0.005, 5, "water that fits into the mop and [path]")
		expect(bucket.reagents.total_volume, 60, 0.01, "units in [path] after what the mop had no room for")
		bucket.forceMove(place(3, 0))
		stroke(5, 5, 5, 5, "a full mop two tiles from [path]", "некуда собрать воду!")
		bucket.forceMove(place(0, 0))
		// The water a mop brings reacts with what is in the bucket.
		fill(bucket, 10, /datum/reagent/consumable/sodiumchloride)
		bucket.reagents.add_reagent(/datum/reagent/consumable/sugar, 10)
		stroke(5, 5, 3, 5, "a full mop next to [path] with salt and sugar")
		if(!bucket.reagents.has_reagent(/datum/reagent/medicine/salglu_solution))
			TEST_FAIL("the water in [path] doesn't react with salt and sugar")
		stroke(5, 5, 5, 5, "a full mop whose [path] went away", "некуда собрать воду!", removed = bucket)

/// Right clicks wring a full mop out and soak any other
/datum/unit_test/room_test/wet_floor/moving/mop/proc/check_dip(path)
	var/obj/structure/bucket = allocate(path, place(0, 0))
	for(var/list/amounts in list(
		list(5, 50, 0, 55),
		list(0, 50, 5, 50 - 5),
		list(2, 50, 5, 47),
		list(4.95, 50, 0, 54.95),
		list(5, 98, 3, 100),
		list(5, 100, 5, 100),
		list(0, 0, 0, 0),
		list(0, 3, 3, 0),
	))
		fill(mop, amounts[1])
		fill(bucket, amounts[2])
		click(user, mop, bucket, TRUE)
		expect(mop.reagents.total_volume, amounts[3], 0.001, "[path], units in a mop with [amounts[1]] dipped into [amounts[2]]")
		expect(bucket.reagents.total_volume, amounts[4], 0.001, "[path], units left of [amounts[2]] with a mop with [amounts[1]]")
		if(mop.loc != user)
			TEST_FAIL("[path]: a right click took the mop away")
			user.put_in_active_hand(mop)
	qdel(bucket)

// MARK: Drying

/// Drying things take a real amount of water, and only liquid water
/datum/unit_test/room_test/wet_floor/moving/drying

/datum/unit_test/room_test/wet_floor/moving/drying/Run()
	var/turf/simulated/floor/tile = place(1, 1)
	var/obj/item/mod/module/boot_heating/module = allocate(/obj/item/mod/module/boot_heating, tile)
	var/obj/item/clothing/shoes/galoshes/dry/boots = allocate(/obj/item/clothing/shoes/galoshes/dry, tile)
	var/datum/reagent/drying_agent/agent = new()
	var/list/ways = list(
		"the MOD module" = CALLBACK(module, TYPE_PROC_REF(/obj/item/mod/module/boot_heating, on_step)),
		"galoshes" = CALLBACK(boots, TYPE_PROC_REF(/obj/item/clothing/shoes/galoshes/dry, on_step)),
		"a unit of drying agent" = CALLBACK(agent, TYPE_PROC_REF(/datum/reagent, reaction_turf), tile, 1),
	)
	for(var/way in ways)
		var/datum/callback/dry = ways[way]
		make_wet(tile, 3, 2)
		dry.Invoke()
		expect_litres(tile, 2, 2, "3 l after [way]")
		dry.Invoke()
		dry.Invoke()
		expect_litres(tile, 0, 2, "3 l after [way] three times")
		make_wet(tile, 0.005)
		dry.Invoke()
		expect(litres_on(tile), 0, 0, "a film after [way]")
		if(way == "galoshes")
			expect_slippery(tile, TURF_DRY, "a film after [way]")
		for(var/kind in list(TURF_WET_LUBE, TURF_WET_PERMAFROST))
			make_dry(tile)
			tile.MakeSlippery(kind, 2 MINUTES)
			dry.Invoke()
			if(tile.is_wet() != kind)
				TEST_FAIL("[way] changed a floor with [kind]")
	make_wet(tile, 3)
	agent.reaction_turf(tile, 2.5)
	expect_litres(tile, 0.5, 0, "3 l after 2.5 units of drying agent")

// MARK: Cleanbots

/// Cleanbots take puddles up, after the dirt, with one search per action
/datum/unit_test/room_test/wet_floor/moving/cleanbot
	var/mob/living/simple_animal/bot/cleanbot/moving_water_test/bot

/datum/unit_test/room_test/wet_floor/moving/cleanbot/Destroy()
	bot = null
	return ..()

/// One action of the bot, and the time it takes to find a path. The bot is off between them, so that the game adds none.
/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/act()
	bot.searches = 0
	bot.on = TRUE
	bot.handle_automated_action()
	bot.on = FALSE
	var/deadline = world.time + 0.3 SECONDS
	UNTIL(world.time >= deadline)
	if(bot.searches > 1)
		TEST_FAIL("[bot.searches] searches in one action")

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/reset(turf/place)
	bot.bot_reset()
	bot.path = list()
	bot.tries = 0
	bot.mode = BOT_IDLE
	bot.forceMove(place)

/datum/unit_test/room_test/wet_floor/moving/cleanbot/Run()
	for(var/obj/effect/decal/cleanable/dirt in range(12, run_loc_floor_bottom_left))
		qdel(dirt)
	var/turf/simulated/floor/tile = place(0, 0)
	var/turf/simulated/floor/far = place(3, 0)
	bot = allocate(/mob/living/simple_animal/bot/cleanbot/moving_water_test, tile)
	bot.on = FALSE
	check_floor(tile)
	check_search(tile, far)
	check_way(tile, far)
	check_emagged(tile, far)

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/check_floor(turf/simulated/floor/tile)
	reset(tile)
	make_wet(tile, 2.5)
	for(var/left in list(1.5, 0.5, 0))
		act()
		expect(litres_on(tile), left, margin, "a floor under a cleanbot")
	make_wet(tile, 0.5, 1)
	bot.soak_up()
	expect_litres(tile, 0, 1, "ice under a cleanbot")
	make_wet(tile, 0.09)
	act()
	expect(litres_on(tile), 0.09, 0.0001, "a damp floor under a cleanbot")
	// It stays on a puddle until the floor is only damp, even with another one in view.
	var/turf/simulated/floor/far = place(3, 0)
	make_wet(tile, 1.5)
	make_wet(far, 3)
	act()
	expect_target(null, "a cleanbot on a puddle with 0.5 l left")
	act()
	expect_target(far, "a cleanbot on a floor it dried")
	reset(tile)
	make_dry(far)
	make_dry(tile)

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/expect_target(atom/wanted, label)
	if(bot.target != wanted)
		TEST_FAIL("[label]: the cleanbot goes to [bot.target || "nothing"], expected [wanted || "nothing"]")

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/check_search(turf/simulated/floor/tile, turf/simulated/floor/far)
	reset(tile)
	make_wet(far, 0.9)
	act()
	expect_target(null, "0.9 l in view")
	make_wet(far, 1.2, 0.5)
	act()
	expect_target(far, "1.2 l in view")
	// A puddle that went away is dropped, and the bot looks once more.
	make_dry(far)
	act()
	expect_target(null, "a puddle that dried")
	make_wet(far, 5)
	reset(tile)
	bot.add_to_ignore(far)
	act()
	expect_target(null, "a puddle the bot can't get to")
	// It forgets that once the puddle is gone.
	bot.ignorelistcleanuptimer = 300
	act()
	expect_target(null, "a puddle the bot can't get to, after a clean-up of the list")
	make_dry(far)
	bot.ignorelistcleanuptimer = 300
	act()
	make_wet(far, 5)
	act()
	expect_target(far, "a new puddle where the bot once didn't get to")
	// It drops the way to a puddle that it lost while it was looking for one.
	reset(tile)
	bot.on = TRUE
	INVOKE_ASYNC(bot, TYPE_PROC_REF(/mob/living/simple_animal/bot, handle_automated_action))
	expect_target(far, "a cleanbot that looks for a way")
	bot.target = null
	bot.on = FALSE
	var/deadline = world.time + 0.3 SECONDS
	UNTIL(world.time >= deadline)
	if(length(bot.path) || length(bot.ignore_list))
		TEST_FAIL("a cleanbot that lost its target keeps a way of [length(bot.path)] steps and ignores [length(bot.ignore_list)] things")
	reset(tile)
	var/mob/living/simple_animal/bot/cleanbot/other = allocate(/mob/living/simple_animal/bot/cleanbot/moving_water_test, far)
	other.on = FALSE
	act()
	expect_target(null, "a puddle with another cleanbot")
	qdel(other)
	for(var/attempt in 1 to 5)
		reset(tile)
		var/obj/effect/decal/cleanable/dirt/dirt = new(place(2, 2))
		act()
		expect_target(dirt, "dirt and a puddle in view")
		bot.target = null
		qdel(dirt)
	make_dry(far)

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/check_way(turf/simulated/floor/tile, turf/simulated/floor/far)
	reset(tile)
	make_wet(far, 2.05)
	for(var/action in 1 to 5)
		if(bot.loc == far)
			break
		act()
		// The steps of an action take this long.
		var/deadline = world.time + 0.6 SECONDS
		UNTIL(world.time >= deadline)
	if(bot.loc != far)
		TEST_FAIL("a cleanbot on its way to a puddle is at [bot.x],[bot.y]")
	for(var/left in list(1.05, 0.05, 0.05))
		act()
		expect(litres_on(far), left, margin, "a puddle a cleanbot went to")
	expect_target(null, "a puddle taken up")
	if(bot.mode != BOT_IDLE || bot.loc != far)
		TEST_FAIL("a cleanbot is in mode [bot.mode] at [bot.x],[bot.y] after a puddle")
	make_dry(far)

/datum/unit_test/room_test/wet_floor/moving/cleanbot/proc/check_emagged(turf/simulated/floor/tile, turf/simulated/floor/far)
	reset(tile)
	make_wet(tile, 3)
	make_wet(far, 3)
	bot.emagged = 2
	if(bot.soak_up() || litres_on(tile) < 2.99)
		TEST_FAIL("an emagged cleanbot took water up")
	if(bot.find_work())
		TEST_FAIL("an emagged cleanbot goes to a puddle")
	bot.emagged = 0
	if(bot.find_work() != far)
		TEST_FAIL("a cleanbot doesn't see the puddle an emagged one leaves")
	make_dry(tile)
	make_dry(far)

// MARK: Looks

/// A puddle looks like one from 1 l on, and examining a floor tells what is on it
/datum/unit_test/room_test/wet_floor/moving/looks

/datum/unit_test/room_test/wet_floor/moving/looks/Run()
	var/turf/simulated/floor/plating/wet_floor_test/counting/tile = place(1, 1, /turf/simulated/floor/plating/wet_floor_test/counting)
	tile.test_air = make_air(T20C)
	check_steps(tile)
	check_exchange(tile)
	check_examine(tile)

/datum/unit_test/room_test/wet_floor/moving/looks/proc/expect_look(turf/simulated/floor/plating/wet_floor_test/counting/tile, wanted, changes, label)
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	var/look = "nothing"
	if(wet_floor?.current_overlay == wet_floor?.water_overlay)
		look = "damp"
	else if(wet_floor?.current_overlay == wet_floor?.ice_overlay)
		look = "ice"
	else if(wet_floor?.puddle_overlay && wet_floor.current_overlay == wet_floor.puddle_overlay)
		look = "puddle"
	if(look != wanted || tile.looks != changes)
		TEST_FAIL("[label]: the floor looks like [look] after [tile.looks] changes, expected [wanted] after [changes]")
	if(length(tile.overlays) != 1)
		TEST_FAIL("[label]: [length(tile.overlays)] overlays")
	tile.looks = 0

/datum/unit_test/room_test/wet_floor/moving/looks/proc/check_steps(turf/simulated/floor/plating/wet_floor_test/counting/tile)
	make_wet(tile, 0.99)
	expect_look(tile, "damp", 1, "0.99 l")
	tile.add_floor_water(0.02)
	expect_look(tile, "puddle", 1, "1.01 l")
	tile.add_floor_water(3)
	expect_look(tile, "puddle", 0, "4 l")
	tile.take_floor_water(3.5)
	expect_look(tile, "damp", 1, "0.5 l")
	tile.add_floor_water(2)
	expect_look(tile, "puddle", 1, "2.5 l")
	tile.MakeSlippery(TURF_WET_ICE, INFINITY, 0, INFINITY)
	expect_look(tile, "ice", 1, "2.5 l under more ice")
	make_wet(tile, 1)
	tile.looks = 0
	tile.add_floor_water(0.1)
	expect_look(tile, "puddle", 0, "1 l")
	var/datum/component/wet_floor/wet_floor = tile.GetComponent(/datum/component/wet_floor)
	var/mutable_appearance/puddle = wet_floor.current_overlay
	if(!length(puddle.overlays))
		TEST_FAIL("a puddle has the overlay of a damp floor")

/// Drying changes the look in the next pass
/datum/unit_test/room_test/wet_floor/moving/looks/proc/check_exchange(turf/simulated/floor/plating/wet_floor_test/counting/tile)
	var/datum/component/wet_floor/wet_floor = make_wet(tile, 1.001)
	tile.looks = 0
	for(var/minute in 1 to 5)
		wet_floor.exchange(make_air(T20C), 60)
	if(wet_floor.water >= 1)
		TEST_FAIL("[wet_floor.water] l left of 1.001 l after 5 minutes in dry air")
	expect_look(tile, "puddle", 0, "a puddle that dried under 1 l, before the pass")
	wet_floor.process()
	expect_look(tile, "damp", 1, "a puddle that dried under 1 l")

/datum/unit_test/room_test/wet_floor/moving/looks/proc/check_examine(turf/simulated/floor/tile)
	var/mob/living/carbon/human/user = make_user(place(1, 0))
	var/static/list/words = list("влажный", "лужа", "льдом")
	for(var/list/kind in list(
		list(0, 0, null, "a dry floor"),
		list(0.005, 0, "влажный", "a film"),
		list(0.9, 0, "влажный", "0.9 l"),
		list(1, 0, "около 1 л", "1 l"),
		list(3.4, 1, "около 3 л", "3.4 l with ice in it"),
		list(6.6, 0, "около 7 л", "6.6 l"),
		list(1, 2, "льдом", "ice"),
	))
		make_dry(tile)
		if(kind[1] || kind[2])
			make_wet(tile, kind[1], kind[2])
		var/text = jointext(tile.examine(user), "\n")
		var/told = 0
		for(var/word in words)
			told += !!findtext(text, word)
		if(told != !!kind[3] || (kind[3] && !findtext(text, kind[3])))
			TEST_FAIL("[kind[4]]: examining tells \"[text]\"")
	make_dry(tile)
	tile.MakeSlippery(TURF_WET_LUBE, 1 MINUTES)
	if(!findtext(jointext(tile.examine(user), "\n"), "влажный"))
		TEST_FAIL("examining gives lube away")
	make_dry(tile)
	tile.MakeSlippery(TURF_WET_PERMAFROST, 1 MINUTES)
	if(!findtext(jointext(tile.examine(user), "\n"), "льдом"))
		TEST_FAIL("examining doesn't tell of permafrost")
	make_dry(tile)
	tile.MakeSlippery(TURF_WET_PERMAFROST, 1 MINUTES, should_display_overlay = FALSE)
	if(findtext(jointext(tile.examine(user), "\n"), "льдом"))
		TEST_FAIL("examining tells of ice that isn't shown")
	make_dry(tile)
