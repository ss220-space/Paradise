// The "Air Tuning" admin panel and the setter it changes the air settings through.

/// Stands in for the admin's client.
/datum/air_tuning_client_standin
	/// Same var as `/client`: the key of the admin's rights in GLOB.admin_datums.
	var/ckey = "airtuningtestadmin"

/// Stands in for the admin's mob, as `usr` and as the panel's viewer.
/datum/air_tuning_user_standin
	/// Same var as `/mob`: the admin's client.
	var/datum/air_tuning_client_standin/client
	/// Same var as `/mob`: the key of the admin's rights in GLOB.admin_datums.
	var/ckey

/// Stands in for the panel's `/datum/tgui`.
/datum/air_tuning_tgui_standin
	/// Same var as `/datum/tgui`, checked by `/datum/ui_act()`.
	var/status = UI_INTERACTIVE

/// Holds an admin with settable rights and an open panel, with the air settings at the shipped defaults.
/datum/unit_test/room_test/air_tuning
	abstract_type = /datum/unit_test/room_test/air_tuning
	/// Puts the config back when the test ends or fails.
	var/datum/air_config_hold/hold
	/// The admin's rights; null for a user who is no admin.
	var/datum/admins/holder
	/// The admin's client.
	var/datum/air_tuning_client_standin/client
	/// The admin's mob.
	var/datum/air_tuning_user_standin/user
	/// The panel's window.
	var/datum/air_tuning_tgui_standin/window
	/// The panel under test.
	var/datum/air_tuning_panel/panel
	/// How long the admin log was before the test.
	var/old_log_length

/datum/unit_test/room_test/air_tuning/New()
	..()
	old_log_length = length(GLOB.admin_log)
	hold = new(list(
		/datum/config_entry/number/air_breach_speed = 0.5,
		/datum/config_entry/number/air_spread = 1,
		/datum/config_entry/number/air_pull = 1,
		/datum/config_entry/number/air_mixing_scale = 1,
		/datum/config_entry/number/air_cycle_wait = 0.1,
	))
	client = new
	user = new
	user.client = client
	user.ckey = client.ckey
	window = new
	panel = new

/datum/unit_test/room_test/air_tuning/Destroy()
	set_rights(null)
	user.client = null
	QDEL_NULL(user)
	QDEL_NULL(client)
	QDEL_NULL(window)
	QDEL_NULL(panel)
	QDEL_NULL(hold)
	GLOB.admin_log.Cut(old_log_length + 1)
	return ..()

/// Gives the admin these rights and no others; null makes them no admin.
/datum/unit_test/room_test/air_tuning/proc/set_rights(rights)
	if(holder)
		GLOB.admin_datums -= client.ckey
		QDEL_NULL(holder)
	if(!isnull(rights))
		holder = new("Air Tuning Test", rights, client.ckey)

/// Sends the panel an action as the admin.
/datum/unit_test/room_test/air_tuning/proc/act(action, list/params)
	var/old_usr = usr
	usr = user
	panel.ui_act(action, params, window)
	usr = old_usr

/// Fails unless the config holds these values, in the order of SSair.get_air_setting_entries(), and the admin log got these lines since the last check.
/datum/unit_test/room_test/air_tuning/proc/check(what, list/expected_values, list/expected_lines)
	var/list/values = SSair.get_air_settings()
	for(var/i in 1 to length(expected_values))
		if(abs(values[values[i]] - expected_values[i]) > 0.0001)
			TEST_FAIL("[what]: [values[i]] is [values[values[i]]], expected [expected_values[i]]")
	var/list/lines = GLOB.admin_log.Copy(old_log_length + 1)
	GLOB.admin_log.Cut(old_log_length + 1)
	if(length(lines) != length(expected_lines))
		TEST_FAIL("[what]: [length(lines)] lines in the admin log, expected [length(expected_lines)]: [json_encode(lines)]")
		return
	for(var/i in 1 to length(expected_lines))
		if(!findtext(lines[i], "changed the air setting [expected_lines[i]]."))
			TEST_FAIL("[what]: the admin log says '[lines[i]]', expected '[expected_lines[i]]'")

/// Only +SERVER or +EVENT opens the panel or changes a setting, and an open window does not keep a lost right.
/datum/unit_test/room_test/air_tuning/rights

/datum/unit_test/room_test/air_tuning/rights/Run()
	var/list/defaults = list(0.5, 1, 1, 1, 0.1)
	var/datum/ui_state/state = panel.ui_state(user)
	for(var/rights in list(null, R_ADMIN|R_DEBUG|R_VAREDIT|R_VIEWRUNTIMES))
		set_rights(rights)
		TEST_ASSERT_EQUAL(panel.ui_status(user, state), UI_CLOSE, "the panel opens with the rights [rights || "of a player"]")
		act("set", list("setting" = "air_breach_speed", "value" = 2))
		act("preset", list("preset" = "soft"))
		check("rights [rights || "of a player"]", defaults, list())

	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/admin_ghost/ghost = allocate(/mob/dead/observer/admin_ghost, body)
	TEST_ASSERT_EQUAL(panel.ui_status(ghost, state), UI_CLOSE, "the panel opens to an admin ghost without the rights")

	for(var/rights in list(R_SERVER, R_EVENT))
		set_rights(rights)
		TEST_ASSERT_EQUAL(panel.ui_status(user, state), UI_INTERACTIVE, "the panel does not open with the rights [rights]")
		act("set", list("setting" = "air_breach_speed", "value" = 2))
		check("rights [rights]", list(2, 1, 1, 1, 0.1), list("air_breach_speed from 0.5 to 2"))
		act("set", list("setting" = "air_breach_speed", "value" = 0.5))
		check("rights [rights], back", defaults, list("air_breach_speed from 2 to 0.5"))

	window.status = UI_CLOSE
	act("set", list("setting" = "air_breach_speed", "value" = 2))
	check("a closed window", defaults, list())
	panel.ui_close(user)
	var/closed_panel_deleted = QDELETED(panel)
	panel = null
	TEST_ASSERT(closed_panel_deleted, "a closed panel is not deleted")
	TEST_ASSERT_EQUAL(/datum/admin_verb/air_tuning::permissions, R_SERVER|R_EVENT, "the verb asks for other rights")

/// Every setting is changed, clamped by its entry and logged once with the stored value; anything but a finite number for one of the settings changes nothing.
/datum/unit_test/room_test/air_tuning/set_setting

/datum/unit_test/room_test/air_tuning/set_setting/Run()
	set_rights(R_EVENT)
	var/list/tallied = tally()
	act("set", list("setting" = "air_breach_speed", "value" = 1000))
	act("set", list("setting" = "air_spread", "value" = -1))
	act("set", list("setting" = "air_pull", "value" = 0))
	act("set", list("setting" = "air_mixing_scale", "value" = 0.35))
	act("set", list("setting" = "air_cycle_wait", "value" = 0.15))
	var/list/changed = list(3.65, 0.25, 0, 0.35, 0.15)
	check("a change of each", changed, list(
		"air_breach_speed from 0.5 to 3.65",
		"air_spread from 1 to 0.25",
		"air_pull from 1 to 0",
		"air_mixing_scale from 1 to 0.35",
		"air_cycle_wait from 0.1 to 0.15",
	))
	var/list/tallied_now = tally()
	for(var/setting in SSair.get_air_settings())
		TEST_ASSERT_EQUAL(tallied_now[setting] - tallied[setting], 1, "the changes of [setting] in the blackbox")

	act("set", list("setting" = "air_breach_speed", "value" = 1000))
	check("the stored value again", changed, list())
	var/infinite = 1e38
	infinite *= infinite
	TEST_ASSERT(isinf(infinite), "the test made no infinite number")
	for(var/bad in list(null, "", "1", "fast", list(1), infinite, -infinite, infinite - infinite))
		act("set", list("setting" = "air_breach_speed", "value" = bad))
		check("the value '[islist(bad) ? "a list" : bad]'", changed, list())

	var/push_scale = CONFIG_GET(number/air_push_force_scale)
	for(var/bad in list(null, 1, 100000, "", "no_such_entry", "air_push_force_scale", list("air_pull")))
		act("set", list("setting" = bad, "value" = push_scale + 1))
		check("the setting '[json_encode(bad)]'", changed, list())
	TEST_ASSERT_EQUAL(CONFIG_GET(number/air_push_force_scale), push_scale, "the panel changed an entry it does not offer")

	// An admin can edit any list they can reach, so the offered entries must come from none that lasts.
	var/list/entries = SSair.get_air_setting_entries()
	entries += /datum/config_entry/number/air_push_force_scale
	TEST_ASSERT_EQUAL(length(SSair.get_air_settings()), length(changed), "the settings after an entry was added to a list of them")
	for(var/var_name in SSair.vars)
		var/list/value = SSair.vars[var_name]
		TEST_ASSERT(!islist(value) || !(/datum/config_entry/number/air_breach_speed in value), "SSair.[var_name] holds the offered entries, where VV can edit them")

/// How often the blackbox counted a change of each setting, by the setting's name.
/datum/unit_test/room_test/air_tuning/set_setting/proc/tally()
	var/datum/feedback_variable/feedback = SSblackbox.find_feedback_datum("air_setting_changed", "tally")
	var/list/counts = feedback.json["data"]
	return counts?.Copy() || list()

/// A preset sets breach speed, spread and pull, logs only what it changed and leaves the expert settings.
/datum/unit_test/room_test/air_tuning/presets
	/// SSair's own list, which the test replaces.
	var/list/old_round_start

/datum/unit_test/room_test/air_tuning/presets/Destroy()
	SSair.round_start_air_settings = old_round_start
	return ..()

/datum/unit_test/room_test/air_tuning/presets/Run()
	old_round_start = SSair.round_start_air_settings
	TEST_ASSERT_EQUAL(length(old_round_start), length(SSair.get_air_setting_entries()), "the settings SSair kept from the round start")
	SSair.round_start_air_settings = list("air_breach_speed" = 1, "air_spread" = 1.25, "air_pull" = 2, "air_mixing_scale" = 0.5, "air_cycle_wait" = 0.2)
	set_rights(R_SERVER)
	act("preset", list("preset" = "hardcore"))
	check("hardcore", list(3.65, 1, 1, 1, 0.1), list("air_breach_speed from 0.5 to 3.65"))
	act("preset", list("preset" = "soft"))
	check("soft", list(0.5, 0.5, 1, 1, 0.1), list("air_breach_speed from 3.65 to 0.5", "air_spread from 1 to 0.5"))
	act("preset", list("preset" = "forgiving"))
	check("forgiving", list(0.25, 0.5, 0.5, 1, 0.1), list("air_breach_speed from 0.5 to 0.25", "air_pull from 1 to 0.5"))
	act("preset", list("preset" = "default"))
	check("default", list(0.5, 1, 1, 1, 0.1), list("air_breach_speed from 0.25 to 0.5", "air_spread from 0.5 to 1", "air_pull from 0.5 to 1"))
	act("preset", list("preset" = "round_start"))
	check("round start", list(1, 1.25, 2, 1, 0.1), list("air_breach_speed from 0.5 to 1", "air_spread from 1 to 1.25", "air_pull from 1 to 2"))
	for(var/bad in list(null, 1, 100, "no_such_preset", list("soft")))
		act("preset", list("preset" = bad))
		check("the preset '[json_encode(bad)]'", list(1, 1.25, 2, 1, 0.1), list())

	SSair.round_start_air_settings = null
	var/list/before_start = panel.ui_static_data(user)["presets"]["round_start"]
	TEST_ASSERT_EQUAL(before_start?["air_spread"], 1.25, "the round start's spread while SSair has not initialized")

/// The panel shows the entries' ranges and values, and what the running air reports, not what is set.
/datum/unit_test/room_test/air_tuning/data
	/// SSair's own counts, which the test replaces.
	var/list/old_counts

/datum/unit_test/room_test/air_tuning/data/Destroy()
	if(old_counts)
		SSair.alarm_pressure_trips = old_counts[1]
		SSair.windy_tile_count = old_counts[2]
	return ..()

/datum/unit_test/room_test/air_tuning/data/Run()
	var/list/static_data = panel.ui_static_data(user)
	var/list/limits = static_data["limits"]
	TEST_ASSERT_EQUAL(json_encode(limits["air_breach_speed"]), json_encode(list("min" = 0.25, "max" = 3.65, "default" = 0.5)), "the breach speed's limits")
	TEST_ASSERT_EQUAL(length(limits), length(SSair.get_air_setting_entries()), "the number of settings with limits")
	TEST_ASSERT_EQUAL(length(static_data["presets"]), 5, "the number of presets")

	// Nothing sleeps until the data is read, so no air cycle has applied these yet.
	CONFIG_SET(number/air_breach_speed, 2)
	CONFIG_SET(number/air_spread, 0.5)
	CONFIG_SET(number/air_mixing_scale, 0.35)
	CONFIG_SET(number/air_pull, 0.5)
	old_counts = list(SSair.alarm_pressure_trips, SSair.windy_tile_count)
	SSair.alarm_pressure_trips = 7
	SSair.windy_tile_count = 11
	var/list/data = panel.ui_data(user)
	var/trips_metric = SSair.get_metrics()["custom"]["alarm trips"]
	var/list/settings = data["settings"]
	var/list/live = data["live"]
	TEST_ASSERT(settings["air_breach_speed"] == 2 && settings["air_pull"] == 0.5, "the panel shows the settings [json_encode(settings)]")
	TEST_ASSERT(live["breach"] == 0.5 && live["pull"] == 1, "before the next air cycle the panel shows the running air as [json_encode(live)]")
	TEST_ASSERT(live["alarm_trips"] == 7 && live["windy_tiles"] == 11, "the panel shows other counts than SSair's: [json_encode(live)]")
	var/list/push = data["push"]
	var/list/expected_push = list(
		"force_scale" = CONFIG_GET(number/air_push_force_scale),
		"r_sound" = CONFIG_GET(number/air_push_r_sound),
		"r_stagger" = CONFIG_GET(number/air_push_r_stagger),
		"r_slip" = CONFIG_GET(number/air_push_r_slip),
		"r_throw" = CONFIG_GET(number/air_push_r_throw),
		"throw_cap" = CONFIG_GET(number/air_push_throw_cap),
	)
	TEST_ASSERT_EQUAL(json_encode(push), json_encode(expected_push), "the push settings")
	TEST_ASSERT_EQUAL(trips_metric, 7, "the alarm trips in SSair's metrics")
	TEST_ASSERT_NULL(live["cycles_per_second"], "the cycle rate before it was measured")

	var/first_tick = SSair.milla_tick
	var/first_time = world.time
	UNTIL((SSair.milla_tick >= first_tick + 3 && world.time >= first_time + 1.5 SECONDS) || world.time > first_time + 10 SECONDS)
	var/expected_rate = (SSair.milla_tick - first_tick) / ((world.time - first_time) / (1 SECONDS))
	live = panel.ui_data(user)["live"]
	var/list/air_model = get_milla_air_model()
	TEST_ASSERT(live["breach"] == 2 && live["spread"] == 0.5 && abs(live["mixing"] - 0.35) < 0.0001 && live["pull"] == 0.5, "after 3 air cycles the panel shows the running air as [json_encode(live)]")
	TEST_ASSERT(live["tick_seconds"] > 0 && live["tick_seconds"] == air_model[MILLA_AIR_TICK_SECONDS], "the panel shows a cycle of [live["tick_seconds"]] s, MILLA reports [air_model[MILLA_AIR_TICK_SECONDS]]")
	TEST_ASSERT_EQUAL(live["fallbacks"], air_model[MILLA_AIR_FALLBACKS], "the fallbacks")
	TEST_ASSERT(expected_rate > 0 && abs(live["cycles_per_second"] - expected_rate) < 0.001, "the panel shows [live["cycles_per_second"]] air cycles per second, [expected_rate] ran")
	TEST_ASSERT_EQUAL(panel.rate_start_time, world.time, "the start of the next cycle rate measurement")
	// Asked again at once, it keeps the last measurement instead of dividing by no time.
	TEST_ASSERT(abs(panel.ui_data(user)["live"]["cycles_per_second"] - expected_rate) < 0.001, "the cycle rate changed without time passing")

/// An admin ghost the default ui_status() lets into every panel.
/mob/dead/observer/admin_ghost

/mob/dead/observer/admin_ghost/can_admin_interact()
	return TRUE
