/// The only address a handler with [/datum/world_topic_handler/var/requires_localhost] answers.
#define WORLD_TOPIC_LOCALHOST "127.0.0.1"

/datum/world_topic_handler
	/// Key which invokes this topic
	var/topic_key
	/// Set this to TRUE if the topic handler needs an authorised comms key
	var/requires_commskey = FALSE
	/// Set this to TRUE if the topic handler answers only [WORLD_TOPIC_LOCALHOST]. Every call to such a handler is written to the admin log file; a call from another address also to the admin log window.
	var/requires_localhost = FALSE
	/// The address the topic came from, set by [/datum/world_topic_handler/proc/invoke]
	var/source_addr

/**
 * Invokes the world/Topic handler
 *
 * This includes sanity checking for if the key is required, as well as other sanity checks
 * DO NOT OVERRIDE
 * Arguments:
 * * input - The list of topic data, sent from [world/Topic]
 * * addr - The address the topic came from, sent from [world/Topic]
 */
/datum/world_topic_handler/proc/invoke(list/input, addr)
	SHOULD_NOT_OVERRIDE(TRUE)
	source_addr = addr
	if(requires_localhost)
		var/local_call = (addr == WORLD_TOPIC_LOCALHOST)
		// Watchers poll these topics all round, and the admin log window keeps every line it gets.
		log_admin("World topic [topic_key] called from [addr]", skip_glob = local_call)
		if(!local_call)
			return json_encode(list("error" = "Address not allowed"))

	var/authorised = (CONFIG_GET(string/comms_password) && input["key"] == CONFIG_GET(string/comms_password)) // No password means no comms, not any password
	if(requires_commskey && !authorised)
		// Try keep all returns in JSON unless absolutely necessary (?ping for example)
		return(json_encode(list("error" = "Invalid Key")))

	return execute(input, authorised)

/**
 * Actually executes the user's topic
 *
 * Override this to do your work in subtypes of this topic
 *
 * Arguments:
 * * input - The list of topic data, sent from [world/Topic]
 * * key_valid - Has the user entered the correct auth key
 */
/datum/world_topic_handler/proc/execute(list/input, key_valid = FALSE)
	CRASH("execute() not implemented/overridden for [type]")

#undef WORLD_TOPIC_LOCALHOST
