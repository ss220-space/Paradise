/// Returns the wind histogram collected so far this round (see /datum/wind_histogram), as JSON.
/datum/world_topic_handler/windstats
	topic_key = "windstats"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/windstats/execute(list/input, key_valid)
	var/datum/wind_histogram/histogram = SSwind_histogram.histogram
	if(!histogram)
		return json_encode(list("error" = "wind histogram not started"))
	return histogram.to_json("topic")
