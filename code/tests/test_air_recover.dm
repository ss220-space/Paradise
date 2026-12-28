/// An SSair that replaces a crashed one keeps the alarms that wait to refill their rooms, the pressure trip table and the round's trip count.
/datum/unit_test/air_recover
	/// The SSair of the run
	var/datum/controller/subsystem/air/running
	/// The running SSair's own trip count, which the test replaces
	var/old_trips

/datum/unit_test/air_recover/Destroy()
	if(running)
		SSair = running
		running.alarm_pressure_trips = old_trips
	running = null
	return ..()

/datum/unit_test/air_recover/Run()
	// Nothing sleeps while SSair is swapped. Without an old one, a new SSair takes the global and leaves Recover() to us.
	running = SSair
	old_trips = running.alarm_pressure_trips
	running.alarm_pressure_trips = 7
	SSair = null
	var/datum/controller/subsystem/air/replacement = new()
	SSair = running
	replacement.Recover()

	var/list/not_kept = list()
	for(var/var_name in list(
		NAMEOF(replacement, auto_refill_alarms),
		NAMEOF(replacement, alarm_trip_alarms),
		NAMEOF(replacement, alarm_trip_pressure_indexes),
		NAMEOF(replacement, alarm_trip_minimums),
		NAMEOF(replacement, alarm_pressure_trips),
	))
		if(replacement.vars[var_name] != running.vars[var_name])
			not_kept += var_name
	qdel(replacement)
	TEST_ASSERT(!length(not_kept), "a new SSair did not keep [english_list(not_kept)]")
