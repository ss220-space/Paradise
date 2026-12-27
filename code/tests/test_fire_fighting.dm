// Firefighting foam and Nanofrost put out a burning 3x3.

/// The test room with a fire in it.
/datum/unit_test/room_test/air_alarm_refill/fire
	abstract_type = /datum/unit_test/room_test/air_alarm_refill/fire
	var/list/scrubbers = list()
	var/datum/pipeline/scrubber_net

/datum/unit_test/room_test/air_alarm_refill/fire/Destroy()
	for(var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber as anything in scrubbers)
		scrubber.on = FALSE
		scrubber.node = null
		scrubber.parent = null
	scrubbers.Cut()
	QDEL_NULL(scrubber_net)
	return ..()

/// Puts `count` scrubbers in the room, all off, on an empty pipenet of their own.
/datum/unit_test/room_test/air_alarm_refill/fire/proc/setup_scrubbers(count)
	scrubber_net = new
	scrubber_net.air = new
	scrubber_net.air.volume = 4000000
	scrubber_net.air.set_temperature(T20C)
	for(var/i in 1 to count)
		var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber, locate(run_loc_floor_bottom_left.x + (i - 1) * 3 + 1, run_loc_floor_top_right.y, run_loc_floor_bottom_left.z))
		scrubber.on = FALSE
		scrubber.node = scrubber
		scrubber.parent = scrubber_net
		scrubber_net.other_airs |= scrubber.air_contents
		scrubber_net.other_atmosmch |= scrubber
		scrubbers += scrubber

/// Sets the air of `tiles` and waits until it is written.
/datum/unit_test/room_test/air_alarm_refill/fire/proc/write_gas(list/tiles, plasma, temperature, fraction = 1)
	var/datum/milla_safe/fire_test_write/writer = new()
	writer.invoke_async(tiles, plasma, temperature, fraction)
	var/deadline = world.time + 30 SECONDS
	UNTIL(writer.done || world.time > deadline)

/// Waits until this much game time has passed.
/datum/unit_test/room_test/air_alarm_refill/fire/proc/pause(time)
	var/until = world.time + time
	UNTIL(world.time >= until)

/// What the air of `tiles` holds, as a /datum/milla_safe/fire_test_read.
/datum/unit_test/room_test/air_alarm_refill/fire/proc/read_gas(list/tiles)
	RETURN_TYPE(/datum/milla_safe/fire_test_read)
	var/datum/milla_safe/fire_test_read/reader = new()
	reader.invoke_async(tiles)
	var/deadline = world.time + 30 SECONDS
	UNTIL(reader.done || world.time > deadline)
	return reader

/// Fails the test, without stopping it, unless every scrubber is on with these settings.
/datum/unit_test/room_test/air_alarm_refill/fire/proc/check_scrubbers(scrubbing, wide, what)
	for(var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber as anything in scrubbers)
		if(!scrubber.on || !!scrubber.scrubbing != scrubbing || !!scrubber.widenet != wide)
			TEST_FAIL("[what]: a scrubber has on [scrubber.on], scrubbing [scrubber.scrubbing], widenet [scrubber.widenet]")
			return

/datum/milla_safe/fire_test_write
	var/done = FALSE

/datum/milla_safe/fire_test_write/on_run(list/tiles, plasma, temperature, fraction)
	for(var/turf/simulated/tile in tiles)
		if(tile.blocks_air)
			continue
		var/datum/gas_mixture/air = get_turf_air(tile)
		for(var/gas_id in air.moles)
			air.moles[gas_id] = 0
		air.set_gas(/datum/gas/oxygen, MOLES_O2STANDARD * fraction)
		air.set_gas(/datum/gas/nitrogen, MOLES_N2STANDARD * fraction)
		air.set_gas(/datum/gas/plasma, plasma)
		air.set_temperature(temperature)
	done = TRUE

/datum/milla_safe/fire_test_read
	var/done = FALSE
	/// How many of the tiles burn
	var/burning = 0
	/// Moles of plasma on all tiles
	var/plasma = 0
	/// The highest temperature
	var/hottest = 0
	/// The mean pressure
	var/pressure = 0

/datum/milla_safe/fire_test_read/on_run(list/tiles)
	var/count = 0
	for(var/turf/simulated/tile in tiles)
		if(tile.blocks_air)
			continue
		var/datum/gas_mixture/air = get_turf_air(tile)
		count++
		if(air.fuel_burnt() >= 0.001)
			burning++
		plasma += air.moles[/datum/gas/plasma]
		hottest = max(hottest, air.temperature())
		pressure += air.return_pressure()
	pressure /= count
	done = TRUE

/// Each tool puts out a burning 3x3 that burns on without it.
/datum/unit_test/room_test/air_alarm_refill/fire/tools

/datum/unit_test/room_test/air_alarm_refill/fire/tools/Run()
	setup_room(2)
	var/turf/centre = locate(run_loc_floor_bottom_left.x + 6, run_loc_floor_bottom_left.y + 1, run_loc_floor_bottom_left.z)
	var/obj/machinery/atmospherics/unary/vent_pump/vent = vents[1]
	vent.forceMove(locate(centre.x + 2, centre.y, centre.z))
	var/obj/machinery/atmospherics/unary/vent_pump/far_vent = vents[2]
	far_vent.forceMove(locate(centre.x - 3, centre.y, centre.z))
	for(var/tool in list("nothing", "foam", "nanofrost"))
		var/datum/milla_safe/fire_test_read/before = light(centre)
		if(before.burning != 9)
			TEST_FAIL("[tool]: only [before.burning] of 9 tiles burn before it is used")
		switch(tool)
			if("foam")
				var/datum/effect_system/fluid_spread/foam/firefighting/foam = new()
				foam.set_up(amount = 12, location = centre)
				foam.start()
			if("nanofrost")
				var/obj/effect/nanofrost_container/shell = new(centre)
				shell.Smoke()
		pause(2 SECONDS)
		var/datum/milla_safe/fire_test_read/after = read_gas(RANGE_TURFS(1, centre))
		var/result = "[tool]: [after.burning] of 9 tiles burn after 2 s, [after.plasma] moles of plasma, [after.hottest] K"
		if(tool == "nothing")
			if(after.burning != 9 || vent.welded)
				TEST_FAIL(result)
			continue
		if(after.burning || after.hottest > (tool == "nanofrost" ? T0C : PLASMA_MINIMUM_BURN_TEMPERATURE))
			TEST_FAIL(result)
		if(!!vent.welded != (tool == "nanofrost"))
			TEST_FAIL("[tool]: the vent two tiles away has welded [vent.welded]")
		if(far_vent.welded)
			TEST_FAIL("[tool]: the vent three tiles away is welded")

	// Foam leaves plasma that doesn't burn.
	write_gas(get_area_turfs(room_area.type), 5, T20C)
	for(var/turf/tile as anything in get_area_turfs(room_area.type))
		for(var/obj/effect/hotspot/hotspot in tile)
			qdel(hotspot)
	var/datum/effect_system/fluid_spread/foam/firefighting/foam = new()
	foam.set_up(amount = 12, location = centre)
	foam.start()
	pause(1.5 SECONDS)
	var/datum/milla_safe/fire_test_read/cold = read_gas(RANGE_TURFS(1, centre))
	if(cold.plasma < 44)
		TEST_FAIL("foam took plasma that doesn't burn: [cold.plasma] of 45 moles are left")
	check_wall(centre, vent)

/// Nanofrost puts out its side of a wall and changes nothing behind it, but the smoke of the decontamination event does.
/datum/unit_test/room_test/air_alarm_refill/fire/tools/proc/check_wall(turf/centre, obj/machinery/atmospherics/unary/vent_pump/vent)
	for(var/turf/tile as anything in block(centre.x + 1, centre.y - 2, centre.z, centre.x + 1, centre.y + 3, centre.z))
		TEST_ASSERT(isfloorturf(tile), "[tile.type] where the wall must stand")
		replace_turf(tile, /turf/simulated/wall/indestructible)
	var/list/turf/behind = block(centre.x + 2, centre.y - 1, centre.z, centre.x + 2, centre.y + 1, centre.z)
	light(centre)
	write_gas(behind, 20, 700)
	pause(0.5 SECONDS)
	if(freezes_vent(centre, vent))
		TEST_FAIL("Nanofrost froze a vent behind a wall")
	pause(0.5 SECONDS)
	var/datum/milla_safe/fire_test_read/our_side = read_gas(block(centre.x - 1, centre.y - 1, centre.z, centre.x, centre.y + 1, centre.z))
	var/datum/milla_safe/fire_test_read/other_side = read_gas(behind)
	if(our_side.burning || our_side.hottest > T0C)
		TEST_FAIL("[our_side.burning] of 6 tiles burn at up to [our_side.hottest] K on the side of a wall where Nanofrost went off")
	if(other_side.burning != 3 || other_side.hottest < 500)
		TEST_FAIL("Nanofrost went through a wall: [other_side.burning] of 3 tiles burn behind it, at up to [other_side.hottest] K")

	var/datum/effect_system/fluid_spread/smoke/freezing/decon/smoke = new
	// The whole room, as the fire has spread behind the wall by now
	smoke.set_up(amount = 1, location = centre, blast_radius = 9)
	smoke.start()
	pause(0.5 SECONDS)
	other_side = read_gas(behind)
	if(other_side.burning)
		TEST_FAIL("the decontamination smoke stopped at a wall: [other_side.burning] of 3 tiles burn behind it")

	// A doorway in the wall, with a closed door and without one
	var/turf/doorway = replace_turf(locate(centre.x + 1, centre.y, centre.z), /turf/simulated/floor/plasteel)
	var/obj/machinery/door/door = allocate(/obj/machinery/door/poddoor, doorway)
	if(freezes_vent(centre, vent))
		TEST_FAIL("Nanofrost froze a vent behind a closed door")
	qdel(door)
	if(!freezes_vent(centre, vent))
		TEST_FAIL("Nanofrost didn't freeze a vent behind an open doorway")

	// Last, as the room loses its air through the hole
	var/turf/hole = replace_turf(centre, /turf/space)
	if(!freezes_vent(hole, vent))
		TEST_FAIL("Nanofrost that went off in space didn't freeze a vent two tiles away")
	// Smoke that is deleted while it still spreads is a runtime.
	pause(1 SECONDS)

/// Sets Nanofrost off on `spot`. TRUE when that froze the vent.
/datum/unit_test/room_test/air_alarm_refill/fire/tools/proc/freezes_vent(turf/spot, obj/machinery/atmospherics/unary/vent_pump/vent)
	vent.welded = FALSE
	var/obj/effect/nanofrost_container/shell = new(spot)
	shell.Smoke()
	return vent.welded

/// A fire on the 3x3 around `centre`, in a room of station air.
/datum/unit_test/room_test/air_alarm_refill/fire/tools/proc/light(turf/centre)
	RETURN_TYPE(/datum/milla_safe/fire_test_read)
	for(var/turf/tile as anything in get_area_turfs(room_area.type))
		for(var/obj/effect/particle_effect/fluid/fluid in tile)
			qdel(fluid)
	write_gas(get_area_turfs(room_area.type), 0, T20C)
	write_gas(RANGE_TURFS(1, centre), 20, 700)
	pause(0.5 SECONDS)
	return read_gas(RANGE_TURFS(1, centre))
