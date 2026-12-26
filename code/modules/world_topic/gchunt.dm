#ifdef LIVE_REFERENCE_HUNT
/// Lowest value [/datum/world_topic_handler/gchunt] sets SSgarbage.max_hunted_types to.
#define GCHUNT_MIN_TYPES 0
/// Highest value [/datum/world_topic_handler/gchunt] sets SSgarbage.max_hunted_types to.
#define GCHUNT_MAX_TYPES 10
/// Lowest value the optional `clientchecks` parameter sets SSgarbage.max_client_checks to.
#define GCHUNT_MIN_CLIENT_CHECKS 0
/// Highest value the optional `clientchecks` parameter sets SSgarbage.max_client_checks to.
#define GCHUNT_MAX_CLIENT_CHECKS 10

/// Sets SSgarbage.max_hunted_types and, with the optional `clientchecks` parameter, SSgarbage.max_client_checks. Changes nothing if either value is refused.
/datum/world_topic_handler/gchunt
	topic_key = "gchunt"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/gchunt/execute(list/input, key_valid)
	if(!CONFIG_GET(flag/live_reference_hunt))
		return json_encode(list("error" = "hunt off"))
	var/new_value = parse_value(input[topic_key], GCHUNT_MIN_TYPES, GCHUNT_MAX_TYPES)
	if(isnull(new_value))
		return json_encode(list("error" = "gchunt takes an integer from [GCHUNT_MIN_TYPES] to [GCHUNT_MAX_TYPES]"))
	var/has_client_checks = ("clientchecks" in input)
	var/new_client_checks = has_client_checks ? parse_value(input["clientchecks"], GCHUNT_MIN_CLIENT_CHECKS, GCHUNT_MAX_CLIENT_CHECKS) : null
	if(has_client_checks && isnull(new_client_checks))
		return json_encode(list("error" = "clientchecks takes an integer from [GCHUNT_MIN_CLIENT_CHECKS] to [GCHUNT_MAX_CLIENT_CHECKS]"))

	var/list/reply = list("success" = TRUE)
	reply["old_value"] = SSgarbage.max_hunted_types
	reply["new_value"] = new_value
	SSgarbage.max_hunted_types = new_value
	log_change("max_hunted_types", reply["old_value"], new_value)
	if(has_client_checks)
		reply["old_client_checks"] = SSgarbage.max_client_checks
		reply["new_client_checks"] = new_client_checks
		SSgarbage.max_client_checks = new_client_checks
		log_change("max_client_checks", reply["old_client_checks"], new_client_checks)
	return json_encode(reply)

/// Returns `raw_value` as a number if it is one or two digits within `min_value`..`max_value`, else null.
/datum/world_topic_handler/gchunt/proc/parse_value(raw_value, min_value, max_value)
	var/static/regex/digits_only = regex(@"^[0-9]{1,2}$")
	if(!istext(raw_value) || !digits_only.Find(raw_value))
		return null
	var/value = text2num(raw_value)
	return (value >= min_value && value <= max_value) ? value : null

/// Tells admins and the admin log that this topic call changed SSgarbage's `var_name` from `old_value` to `new_value`.
/datum/world_topic_handler/gchunt/proc/log_change(var_name, old_value, new_value)
	var/message = "World topic gchunt from [source_addr] changed SSgarbage.[var_name] from [old_value] to [new_value]."
	message_admins(message)
	log_admin(message)

#undef GCHUNT_MIN_TYPES
#undef GCHUNT_MAX_TYPES
#undef GCHUNT_MIN_CLIENT_CHECKS
#undef GCHUNT_MAX_CLIENT_CHECKS
#endif
