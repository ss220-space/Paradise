#ifdef LIVE_REFERENCE_HUNT
/// Lowest value [/datum/world_topic_handler/gchunt] sets SSgarbage.max_hunted_types to.
#define GCHUNT_MIN_TYPES 0
/// Highest value [/datum/world_topic_handler/gchunt] sets SSgarbage.max_hunted_types to.
#define GCHUNT_MAX_TYPES 10

/datum/world_topic_handler/gchunt
	topic_key = "gchunt"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/gchunt/execute(list/input, key_valid)
	if(!CONFIG_GET(flag/live_reference_hunt))
		return json_encode(list("error" = "hunt off"))
	var/static/regex/digits_only = regex(@"^[0-9]{1,2}$")
	var/raw_value = input[topic_key]
	var/new_value = (istext(raw_value) && digits_only.Find(raw_value)) ? text2num(raw_value) : null
	if(isnull(new_value) || new_value < GCHUNT_MIN_TYPES || new_value > GCHUNT_MAX_TYPES)
		return json_encode(list("error" = "gchunt takes an integer from [GCHUNT_MIN_TYPES] to [GCHUNT_MAX_TYPES]"))

	var/old_value = SSgarbage.max_hunted_types
	SSgarbage.max_hunted_types = new_value
	var/message = "World topic gchunt from [source_addr] changed SSgarbage.max_hunted_types from [old_value] to [new_value]."
	message_admins(message)
	log_admin(message)
	return json_encode(list("success" = TRUE, "old_value" = old_value, "new_value" = new_value))

#undef GCHUNT_MIN_TYPES
#undef GCHUNT_MAX_TYPES
#endif
