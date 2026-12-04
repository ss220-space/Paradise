/datum/world_topic_handler/mcstats
	topic_key = "mcstats"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/mcstats/execute(list/input, key_valid)
	var/list/stats = list()
	stats["time_dilation_current"] = SStime_track.time_dilation_current
	stats["time_dilation_avg_fast"] = SStime_track.time_dilation_avg_fast
	stats["time_dilation_avg"] = SStime_track.time_dilation_avg
	stats["time_dilation_avg_slow"] = SStime_track.time_dilation_avg_slow
	stats["cpu"] = world.cpu
	stats["map_cpu"] = world.map_cpu
	stats["tick_usage"] = world.tick_usage
	stats["time"] = world.time
	stats["tickdrift"] = Master.tickdrift
	stats["iteration"] = Master.iteration
	var/datum/controller/subsystem/last_subsystem = Master.last_type_processed
	stats["last_subsystem"] = istype(last_subsystem) ? "[last_subsystem.type]" : null
	stats["input_current"] = input_watch_describe()
	stats["input_slow"] = GLOB.input_watch_slow

	var/list/subsystems = list()
	for(var/datum/controller/subsystem/subsystem as anything in Master.subsystems)
		var/list/entry = list()
		entry["name"] = subsystem.name
		entry["wait"] = subsystem.wait
		entry["can_fire"] = subsystem.can_fire
		entry["ss_flags"] = subsystem.ss_flags
		entry["state"] = subsystem.state
		entry["metrics"] = subsystem.get_metrics()
		subsystems += list(entry)
	stats["subsystems"] = subsystems

	return json_encode(stats)
