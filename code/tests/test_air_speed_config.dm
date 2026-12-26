// The air speed settings: config entries that SSair applies at the start of each air cycle.

/// Sets config entries for one test and applies them; deleting it puts the old values back.
/datum/air_config_hold
	/// The values before the test, by entry type.
	var/list/old_values = list()

/datum/air_config_hold/New(list/new_values)
	for(var/entry in new_values)
		old_values[entry] = global.config.Get(entry)
		global.config.Set(entry, new_values[entry])
	apply()

/datum/air_config_hold/Destroy()
	for(var/entry in old_values)
		global.config.Set(entry, old_values[entry])
	apply()
	return ..()

/// Makes SSair read its speed and wind settings from the config again.
/datum/air_config_hold/proc/apply()
	SSair.load_air_speed_config()
	SSair.load_air_push_config()

/// The shipped defaults, and that SSair and MILLA run with the config from the start.
/datum/unit_test/air_speed_config_start

/datum/unit_test/air_speed_config_start/Run()
	var/list/defaults = list(
		/datum/config_entry/number/air_breach_speed = 0.5,
		/datum/config_entry/number/air_spread = 1,
		/datum/config_entry/number/air_mixing_scale = 1,
		/datum/config_entry/number/air_pull = 1,
		/datum/config_entry/number/air_cycle_wait = 0.1,
	)
	for(var/datum/config_entry/number/entry_type as anything in defaults)
		TEST_ASSERT_EQUAL(initial(entry_type.default), defaults[entry_type], "[entry_type] ships with another default")
	var/list/live = get_milla_air_model()
	TEST_ASSERT_EQUAL(live[MILLA_AIR_BREACH], CONFIG_GET(number/air_breach_speed), "MILLA does not run with the config's breach speed")
	TEST_ASSERT_EQUAL(live[MILLA_AIR_SPREAD], CONFIG_GET(number/air_spread), "MILLA does not run with the config's spread")
	TEST_ASSERT_EQUAL(live[MILLA_AIR_MIXING], CONFIG_GET(number/air_mixing_scale), "MILLA does not run with the config's mixing scale")
	TEST_ASSERT_EQUAL(SSair.self_wait, CONFIG_GET(number/air_cycle_wait) SECONDS, "SSair does not run with the config's cycle wait")

/// An edit of an entry through VV works from the start of the next air cycle, clamped; a value that is not a number changes nothing.
/// MILLA is not called while nothing changes, and a cycle wait set by hand stays.
/datum/unit_test/air_speed_config_live
	/// Puts the config back when the test ends or fails.
	var/datum/air_config_hold/hold

/datum/unit_test/air_speed_config_live/Destroy()
	QDEL_NULL(hold)
	return ..()

/datum/unit_test/air_speed_config_live/Run()
	hold = new(list(
		/datum/config_entry/number/air_breach_speed = 1,
		/datum/config_entry/number/air_spread = 1,
		/datum/config_entry/number/air_mixing_scale = 1,
		/datum/config_entry/number/air_pull = 1,
		/datum/config_entry/number/air_cycle_wait = 0.1,
	))
	var/model = get_milla_air_model()[MILLA_AIR_MODEL]
	check_edit(list(2, 0.75, 0.5, 0.5, 0.15), list(2, 0.75, 0.5, 0.5, 0.15), "an edit")
	// One entry alone, the others kept.
	check_edit(list(2, 0.75, 0.25, 0.5, 0.15), list(2, 0.75, 0.25, 0.5, 0.15), "an edit of the mixing scale alone")
	check_edit(list(2, 1.25, 0.25, 0.5, 0.15), list(2, 1.25, 0.25, 0.5, 0.15), "an edit of the spread alone")
	check_edit(list(1000, 1000, 1000, 1000, 1000), list(3.65, 1.5, 1, 2, 0.25), "an edit over the ranges")
	check_edit(list(-1, -1, -1, -1, -1), list(0.25, 0.25, 0, 0, max(0.05, world.tick_lag / (1 SECONDS))), "an edit under the ranges")
	check_edit(list(0.5, 1, 1, 1, 0.1), list(0.5, 1, 1, 1, 0.1), "the defaults")

	// SSair never waits longer than the longest MILLA tick it allows, whatever the entry's range.
	var/old_max_tick_time = SSair.milla_max_tick_time
	SSair.milla_max_tick_time = 0.15 SECONDS
	CONFIG_SET(number/air_cycle_wait, 0.25)
	SSair.load_air_speed_config()
	var/longest_wait = SSair.self_wait
	SSair.milla_max_tick_time = old_max_tick_time
	CONFIG_SET(number/air_cycle_wait, 0.1)
	SSair.load_air_speed_config()
	TEST_ASSERT_EQUAL(longest_wait, 0.15 SECONDS, "SSair waits longer than its longest MILLA tick")

	for(var/bad in list(null, "", "fast", "nan", "inf", text2num("nan"), text2num("inf")))
		check_edit(list(bad, bad, bad, bad, bad), list(0.5, 1, 1, 1, 0.1), "an edit to '[bad]'")
	TEST_ASSERT_EQUAL(get_milla_air_model()[MILLA_AIR_MODEL], model, "an edit changed the air model")

	// Changed behind SSair's back: a cycle that finds the config as it was would only undo this by calling MILLA.
	set_milla_air_scales(3, 0.5, 0.75)
	SSair.self_wait = 0.2 SECONDS
	var/start_tick = SSair.milla_tick
	var/deadline = world.time + 10 SECONDS
	UNTIL(SSair.milla_tick >= start_tick + 3 || world.time > deadline)
	var/list/kept = get_milla_air_model()
	var/kept_wait = SSair.self_wait
	set_milla_air_scales(0.5, 1, 1)
	SSair.self_wait = 0.1 SECONDS
	TEST_ASSERT(SSair.milla_tick >= start_tick + 3, "SSair did not run 3 cycles in 10 s")
	TEST_ASSERT(kept[MILLA_AIR_BREACH] == 3 && kept[MILLA_AIR_SPREAD] == 0.5 && kept[MILLA_AIR_MIXING] == 0.75, "SSair called MILLA though no setting changed")
	TEST_ASSERT_EQUAL(kept_wait, 0.2 SECONDS, "SSair set its cycle wait though the setting did not change")

/// Edits the breach speed, spread, mixing scale, pull and cycle wait entries through VV and checks what runs once the next air cycle has started, and SSair's metrics.
/datum/unit_test/air_speed_config_live/proc/check_edit(list/values, list/expected, what)
	var/list/names = list("breach speed", "spread", "mixing scale", "pull", "cycle wait")
	var/list/types = list(
		/datum/config_entry/number/air_breach_speed,
		/datum/config_entry/number/air_spread,
		/datum/config_entry/number/air_mixing_scale,
		/datum/config_entry/number/air_pull,
		/datum/config_entry/number/air_cycle_wait,
	)
	var/start_cycle = SSair.last_tick_start
	var/start_tick = SSair.milla_tick
	for(var/i in 1 to length(types))
		var/datum/config_entry/number/entry = global.config.entries_by_type[types[i]]
		entry.vv_edit_var(NAMEOF(entry, config_entry_value), values[i])
		if(abs(entry.config_entry_value - expected[i]) > 0.0001)
			TEST_FAIL("[what]: the [names[i]] entry shows [entry.config_entry_value] after VV set it to '[values[i]]', expected [expected[i]]")
	var/deadline = world.time + 10 SECONDS
	UNTIL(SSair.last_tick_start != start_cycle || world.time > deadline)
	var/list/model = get_milla_air_model()
	// The pull is read by the same cycle's interesting-tiles stage, which may come a server tick later.
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	var/list/seen = list(model[MILLA_AIR_BREACH], model[MILLA_AIR_SPREAD], model[MILLA_AIR_MIXING], SSair.air_pull, SSair.self_wait / (1 SECONDS))
	var/list/metrics = SSair.get_metrics()["custom"]
	var/list/shown = list(metrics["air breach speed"], metrics["air spread"], metrics["air mixing scale"], metrics["air pull"], metrics["air cycle wait s"])
	for(var/i in 1 to length(types))
		if(abs(seen[i] - expected[i]) > 0.0001)
			TEST_FAIL("[what]: the [names[i]] runs at [seen[i]] a cycle after VV set it to '[values[i]]', expected [expected[i]]")
		if(shown[i] != seen[i])
			TEST_FAIL("[what]: the metrics show the [names[i]] as [shown[i]], it runs at [seen[i]]")

/// AIR_PULL multiplies the force on a movable, so 0 pushes nothing and 2 pushes twice as hard.
/datum/unit_test/room_test/air_pull_scales_force
	/// Puts the config back when the test ends or fails.
	var/datum/air_config_hold/hold

/datum/unit_test/room_test/air_pull_scales_force/Destroy()
	QDEL_NULL(hold)
	return ..()

/datum/unit_test/room_test/air_pull_scales_force/Run()
	var/obj/item/paper/air_push_counter/paper = allocate(/obj/item/paper/air_push_counter, run_loc_floor_bottom_left)
	var/list/ratios = list()
	// Nothing here sleeps, so no real wind and no air cycle comes between.
	for(var/pull in list(0, 1, 2))
		QDEL_NULL(hold)
		hold = new(list(
			/datum/config_entry/number/air_pull = pull,
			/datum/config_entry/number/air_push_force_scale = AIR_PUSH_FORCE_SCALE_DEFAULT,
		))
		paper.last_r = null
		paper.last_high_pressure_movement_time = -INFINITY
		run_loc_floor_bottom_left.high_pressure_movements(1, 0, 0.6 * paper.move_resist / AIR_PUSH_FORCE_SCALE_DEFAULT)
		ratios += paper.last_r || 0
	if(ratios[1] != 0)
		TEST_FAIL("at pull 0 a paper was pushed with r = [ratios[1]]")
	if(abs(ratios[2] - 0.6) > 0.001 || abs(ratios[3] - 1.2) > 0.001)
		TEST_FAIL("r at pull 1 and 2 is [ratios[2]] and [ratios[3]], expected 0.6 and 1.2")

/// At a 0.2 s cycle wait each MILLA tick covers 0.2 s, and the atmos machines keep their rate per game second.
/datum/unit_test/air_machinery_rate/slow_cycle
	/// Puts the config back when the test ends or fails.
	var/datum/air_config_hold/hold

/datum/unit_test/air_machinery_rate/slow_cycle/Destroy()
	QDEL_NULL(hold)
	return ..()

/datum/unit_test/air_machinery_rate/slow_cycle/Run()
	hold = new(list(/datum/config_entry/number/air_cycle_wait = 0.2))
	var/start_tick = SSair.milla_tick
	var/start_time = world.time
	..()
	var/ticks = SSair.milla_tick - start_tick
	var/seconds = (world.time - start_time) / (1 SECONDS)
	TEST_ASSERT(ticks <= seconds * 5 + 2, "[ticks] air cycles ran in [seconds] s at a 0.2 s cycle wait")
	TEST_ASSERT(abs(SSair.last_milla_tick_seconds - 0.2) < 0.051, "an air cycle at a 0.2 s cycle wait sent MILLA [SSair.last_milla_tick_seconds] s")

/// At a 0.2 s cycle wait the per-tile effects keep their rate per game second.
/datum/unit_test/room_test/air_effect_rate/slow_cycle
	/// Puts the config back when the test ends or fails.
	var/datum/air_config_hold/hold

/datum/unit_test/room_test/air_effect_rate/slow_cycle/Destroy()
	QDEL_NULL(hold)
	return ..()

/datum/unit_test/room_test/air_effect_rate/slow_cycle/Run()
	hold = new(list(/datum/config_entry/number/air_cycle_wait = 0.2))
	return ..()
