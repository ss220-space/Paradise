/// The air alarm judges every gas it has a limit for, also gases the air holds none of, so a room with no oxygen is in danger.
/// Guards `gas_danger_levels()`, which `process()` and the UI both use, against looping over the gases present only,
/// and its cached list of gases with a lower limit against a limit changed in game.
/datum/unit_test/room_test/air_alarm_missing_gas

/datum/unit_test/room_test/air_alarm_missing_gas/Run()
	var/obj/machinery/alarm/alarm = allocate(/obj/machinery/alarm)
	// The alarm's own Initialize sets its limits through apply_preset(), which must fill the list of minimum gases.
	TEST_ASSERT(length(alarm.TLV), "no TLV after Initialize")

	var/datum/gas_mixture/no_oxygen = new()
	no_oxygen.set_gas(/datum/gas/nitrogen, MOLES_CELLSTANDARD)
	no_oxygen.set_temperature(T20C)
	var/list/levels = alarm.gas_danger_levels(no_oxygen)
	TEST_ASSERT_EQUAL(levels[/datum/gas/oxygen], ATMOS_ALARM_DANGER, "a room of nitrogen at one atmosphere should be in danger for oxygen")

	var/datum/gas_mixture/station_air = new()
	station_air.set_gas(/datum/gas/oxygen, MOLES_O2STANDARD)
	station_air.set_gas(/datum/gas/nitrogen, MOLES_N2STANDARD)
	station_air.set_temperature(T20C)
	levels = alarm.gas_danger_levels(station_air)
	for(var/gas_key, gas_danger in levels)
		TEST_ASSERT_EQUAL(gas_danger, ATMOS_ALARM_NONE, "station air should raise no alarm for [gas_key]")

	// The result is a copy of the cached levels: station air read before must not change what a room without oxygen reads.
	levels = alarm.gas_danger_levels(no_oxygen)
	TEST_ASSERT_EQUAL(levels[/datum/gas/oxygen], ATMOS_ALARM_DANGER, "after station air, a room of nitrogen should still be in danger for oxygen")

	// A lower limit with a warning level only gives a warning, not danger, for a gas the room has none of.
	var/datum/tlv/n2o_limit = alarm.TLV[/datum/gas/nitrous_oxide]
	n2o_limit.min1 = 5
	n2o_limit.min2 = -1
	alarm.tlv_changed()
	levels = alarm.gas_danger_levels(station_air)
	TEST_ASSERT_EQUAL(levels[/datum/gas/nitrous_oxide], ATMOS_ALARM_WARNING, "a warning-only lower limit should warn for a room without that gas")

	// The UI goes through the same check, and a lower limit set in game counts for a gas the room has none of.
	var/datum/tlv/plasma_limit = alarm.TLV[/datum/gas/plasma]
	plasma_limit.min2 = 1
	alarm.tlv_changed()
	var/list/ui_data = alarm.ui_air_status()
	var/list/ui_danger = ui_data["danger"]
	TEST_ASSERT_EQUAL(ui_danger[/datum/gas/plasma], ATMOS_ALARM_DANGER, "a plasma lower limit should put a room without plasma in danger in the alarm's UI")
