// Five small atmos fixes ported from upstream ParadiseSS13, plus the turf CanAtmosPass rule that matches MILLA's seal walk.

/// A fresh SSair cycle starts from its first stage, even if the last cycle was cut off in a later one.
/datum/unit_test/air_fresh_cycle_first_stage

/datum/unit_test/air_fresh_cycle_first_stage/Run()
	// SSAIR_PIPENETS and SSAIR_BOUND_MIXTURES; the defines are undefined outside air.dm.
	var/first_stage = 1
	var/stale_stage = 6
	var/deadline = world.time + 30 SECONDS
	UNTIL((!SSair.in_cycle && SSair.currentpart == first_stage) || world.time > deadline)
	TEST_ASSERT(!SSair.in_cycle && SSair.currentpart == first_stage, "SSair was not between cycles within 30 s")

	// Stands in for a cycle cut off in a later stage (like by an MC restart): the next fire is fresh, not resumed.
	// The pipenet stage runs only in a machinery cycle, so the next cycle is made one.
	var/datum/air_stage_probe/probe = new()
	SSair.currentpart = stale_stage
	SSair.next_machinery_run = 0
	SSair.pipenets += probe
	UNTIL(!isnull(probe.seen_part) || world.time > deadline)
	SSair.pipenets -= probe
	if(!SSair.in_cycle && SSair.currentpart == stale_stage)
		SSair.currentpart = first_stage

	TEST_ASSERT(!isnull(probe.seen_part), "SSair did not process pipenets within 30 s")
	TEST_ASSERT_EQUAL(probe.seen_part, first_stage, "a fresh SSair cycle ran its first stage while it still remembered a later one")

/// Sits in SSair.pipenets and records the stage SSair thinks it is in when it processes this.
/datum/air_stage_probe
	/// SSair.currentpart when SSair processed this probe; null until then.
	var/seen_part

/datum/air_stage_probe/process()
	seen_part = SSair.currentpart
	SSair.pipenets -= src

/// A hot tile joins SSair.hotspots only when fuel burnt there.
/datum/unit_test/room_test/air_hotspot_needs_fuel

/datum/unit_test/room_test/air_hotspot_needs_fuel/Run()
	var/deadline = world.time + 60 SECONDS
	UNTIL(islist(SSair.hotspots) || world.time > deadline)
	TEST_ASSERT(islist(SSair.hotspots), "SSair did not make its hotspot list in 60 s")

	var/no_fuel_type = run_loc_floor_bottom_left.type
	var/burning_type = run_loc_floor_top_right.type
	var/turf/simulated/floor/plating/hotspot_update_counter/no_fuel = run_loc_floor_bottom_left.ChangeTurf(/turf/simulated/floor/plating/hotspot_update_counter)
	var/turf/simulated/floor/plating/hotspot_update_counter/burning = run_loc_floor_top_right.ChangeTurf(/turf/simulated/floor/plating/hotspot_update_counter)
	TEST_ASSERT(istype(no_fuel) && istype(burning), "the test tiles did not become counter tiles")

	// Stands in for MILLA reporting both tiles as hot every cycle, with fuel burnt on one of them.
	SSair.test_interesting_tiles += hot_tile_entry(no_fuel, 0)
	SSair.test_interesting_tiles += hot_tile_entry(burning, 1)
	var/windows = SSair.machinery_tick + 4
	UNTIL(SSair.machinery_tick >= windows || world.time > deadline)
	SSair.test_interesting_tiles.Cut()
	no_fuel.counting = FALSE
	burning.counting = FALSE
	var/no_fuel_updates = no_fuel.hotspot_updates
	var/burning_updates = burning.hotspot_updates
	SSair.hotspots -= no_fuel
	SSair.hotspots -= burning
	SSair.new_hotspots?.Remove(no_fuel, burning)
	no_fuel.ChangeTurf(no_fuel_type)
	burning.ChangeTurf(burning_type)

	TEST_ASSERT(SSair.machinery_tick >= windows, "SSair did not run 4 machinery windows in 60 s")
	TEST_ASSERT_EQUAL(no_fuel_updates, 0, "a hot tile where nothing burnt got hotspot updates")
	TEST_ASSERT(burning_updates >= 2, "a hot tile where fuel burnt got [burning_updates] hotspot updates in 4 machinery windows")

/// Returns the entry MILLA would report for a hot tile that burnt this much fuel, with no hotspot and air at room temperature.
/datum/unit_test/room_test/air_hotspot_needs_fuel/proc/hot_tile_entry(turf/tile, fuel_burnt)
	var/list/entry = new /list(MILLA_INTERESTING_TILE_SIZE)
	entry[MILLA_INDEX_TURF] = tile
	entry[MILLA_INDEX_INTERESTING_REASONS] = MILLA_INTERESTING_REASON_HOT
	// Room temperature, so the heat exposure of the tile, its walls and its contents does nothing.
	entry[MILLA_INDEX_TEMPERATURE] = T20C
	entry[MILLA_INDEX_FUEL_BURNT] = fuel_burnt
	entry[MILLA_INDEX_HOTSPOT_TEMPERATURE] = 0
	entry[MILLA_INDEX_HOTSPOT_VOLUME] = 0
	entry[MILLA_INDEX_FREON] = 0
	return entry

/// Counts the hotspot updates SSair runs on it, and never keeps a hotspot.
/turf/simulated/floor/plating/hotspot_update_counter
	/// While TRUE, update_hotspot() counts its calls; the test clears it to stop the count.
	var/counting = TRUE
	/// update_hotspot() calls counted
	var/hotspot_updates = 0

/turf/simulated/floor/plating/hotspot_update_counter/update_hotspot(update_interval)
	if(counting)
		hotspot_updates++
	return FALSE

/// Corn oil and firefighting foam put out a fire without cooling the tile below room temperature; water keeps its own floor.
/datum/unit_test/room_test/air_quench_floor

/datum/unit_test/room_test/air_quench_floor/Run()
	var/turf/simulated/tile = run_loc_floor_bottom_left
	TEST_ASSERT(istype(tile), "the test tile is not simulated")
	var/datum/milla_safe/air_quench_floor_probe/probe = new()
	var/deadline = world.time + 30 SECONDS
	probe.invoke_async(tile)
	UNTIL(probe.done || world.time > deadline)
	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")

	var/list/expected = list(
		"corn oil" = T20C,
		"firefighting foam" = T20C,
		"water at 250 K" = 250,
		"corn oil on a 150 K tile" = 150,
		"water at 250 K on a 150 K tile" = 150,
	)
	for(var/label in expected)
		if(!(label in probe.temperatures))
			TEST_FAIL("[label]: never read")
			continue
		if(abs(probe.temperatures[label] - expected[label]) > 0.01)
			TEST_FAIL("[label]: a burning tile ended at [probe.temperatures[label]] K, expected [expected[label]] K")

/// Quenches a hot burning tile with each liquid and reads its temperature before MILLA ticks again.
/datum/milla_safe/air_quench_floor_probe
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// The runtime caught in on_run(); null when nothing failed
	var/error
	/// Label of the quench -> the tile's temperature in K right after it
	var/list/temperatures = list()

/datum/milla_safe/air_quench_floor_probe/on_run(turf/simulated/tile)
	var/datum/gas_mixture/air = get_turf_air(tile)
	var/saved_temperature = air.temperature()
	try
		var/datum/reagent/corn_oil = new /datum/reagent/consumable/cornoil()
		temperatures["corn oil"] = quench_with(tile, corn_oil)
		qdel(corn_oil)

		var/datum/reagent/foam = new /datum/reagent/firefighting_foam()
		temperatures["firefighting foam"] = quench_with(tile, foam)
		qdel(foam)
		for(var/obj/effect/decal/cleanable/flour/foam/mess in tile)
			qdel(mess)

		temperatures["water at 250 K"] = quench_with(tile, null, 250)

		// A quench never warms a tile that is already colder than its floor (a freon fire burns below 283 K).
		corn_oil = new /datum/reagent/consumable/cornoil()
		temperatures["corn oil on a 150 K tile"] = quench_with(tile, corn_oil, null, 150)
		qdel(corn_oil)
		temperatures["water at 250 K on a 150 K tile"] = quench_with(tile, null, 250, 150)
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	for(var/obj/effect/hotspot/hotspot in tile)
		qdel(hotspot)
	air = get_turf_air(tile)
	air.set_temperature(saved_temperature)
	done = TRUE

/// Below 3 units, so no liquid leaves the tile wet.
/datum/milla_safe/air_quench_floor_probe/proc/quench_with(turf/simulated/tile, datum/reagent/reagent, water_temperature, start_temperature = 600)
	var/datum/gas_mixture/air = get_turf_air(tile)
	air.set_temperature(start_temperature)
	new /obj/effect/hotspot(tile)
	if(reagent)
		reagent.reaction_turf(tile, 1)
	else
		tile.water_act(1, water_temperature)
	air = get_turf_air(tile)
	return air.temperature()

/// With remote control off, an air alarm is view-only to users away from it, unless they are silicons or admins.
/datum/unit_test/room_test/air_alarm_rcon_ui

/datum/unit_test/room_test/air_alarm_rcon_ui/Run()
	var/turf/near_tile = run_loc_floor_bottom_left
	var/turf/far_tile = run_loc_floor_top_right
	TEST_ASSERT(get_dist(near_tile, far_tile) > 1, "the test room is too small")
	var/obj/machinery/alarm/alarm = allocate(/obj/machinery/alarm, near_tile)
	var/mob/living/carbon/human/near_human = allocate(/mob/living/carbon/human, near_tile)
	var/mob/living/carbon/human/far_human = allocate(/mob/living/carbon/human, far_tile)
	var/mob/living/silicon/robot/far_robot = allocate(/mob/living/silicon/robot, far_tile)
	var/mob/living/carbon/human/alarm_test_admin/far_admin = allocate(/mob/living/carbon/human/alarm_test_admin, far_tile)

	// RCON_NO, RCON_AUTO and RCON_YES; the defines are undefined outside alarm.dm.
	var/list/settings = list("off" = 1, "auto" = 2, "on" = 3)
	var/list/users = list("adjacent human" = near_human, "remote human" = far_human, "remote robot" = far_robot, "remote admin" = far_admin)
	var/saved_setting = alarm.rcon_setting
	for(var/setting_name in settings)
		alarm.rcon_setting = settings[setting_name]
		for(var/user_name in users)
			// always_state stands in for an atmos control console, which lets a human use every alarm.
			var/status = alarm.ui_status(users[user_name], GLOB.always_state)
			var/expected = (setting_name == "off" && user_name == "remote human") ? UI_DISABLED : UI_INTERACTIVE
			if(status != expected)
				TEST_FAIL("remote control [setting_name], [user_name]: UI status [status], expected [expected]")
	alarm.rcon_setting = saved_setting

/// A remote user who passes the admin check, the way an admin ghost does
/mob/living/carbon/human/alarm_test_admin

/mob/living/carbon/human/alarm_test_admin/can_admin_interact()
	return TRUE

/// A turf's CanAtmosPass ignores an air blocker that is being deleted, like MILLA's seal walk does.
/datum/unit_test/room_test/air_turf_pass_ignores_deleting

/datum/unit_test/room_test/air_turf_pass_ignores_deleting/Run()
	var/turf/tile = run_loc_floor_bottom_left
	var/obj/structure/air_deleting_blocker/blocker = new(tile)
	var/sealed_before = !tile.CanAtmosPass(NORTH)
	var/datum/air_deleting_blocker_result/result = new()
	blocker.result = result
	qdel(blocker)
	blocker = null

	TEST_ASSERT(sealed_before, "the test blocker did not block air")
	TEST_ASSERT(result.read, "the test blocker's Destroy() never ran")
	TEST_ASSERT(result.passes_while_deleting, "a blocker being deleted still blocked air through its turf")

/datum/air_deleting_blocker_result
	/// TRUE once the blocker's Destroy() has run on a turf and filled this in
	var/read = FALSE
	/// Whether the turf's CanAtmosPass(NORTH) let air through from inside the blocker's Destroy()
	var/passes_while_deleting = FALSE

/// Blocks air on every side and records whether its turf lets air through while it is being deleted.
/obj/structure/air_deleting_blocker
	/// Where Destroy() writes what it read; set by the test, cleared in Destroy()
	var/datum/air_deleting_blocker_result/result

/obj/structure/air_deleting_blocker/CanAtmosPass(direction)
	return FALSE

/obj/structure/air_deleting_blocker/Destroy()
	var/turf/tile = loc
	if(result && istype(tile))
		result.read = TRUE
		result.passes_while_deleting = tile.CanAtmosPass(NORTH)
	result = null
	return ..()
