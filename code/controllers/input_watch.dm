/// How many slow SSinput items [/proc/input_watch_record_slow] keeps for the mcstats world topic.
#define INPUT_WATCH_KEEP 5
/// Least real time between two admin messages about slow SSinput items.
#define INPUT_WATCH_ADMIN_MESSAGE_DS (1 MINUTES)

/// Kind of the item SSinput is running now ([INPUT_WATCH_CLICK] or [INPUT_WATCH_MOVE]), null between items.
GLOBAL_VAR(input_watch_kind)
/// The verb callback or the mob SSinput is running now.
GLOBAL_DATUM(input_watch_item, /datum)
/// REALTIMEOFDAY when SSinput started the running item.
GLOBAL_VAR(input_watch_started)
/// The last [INPUT_WATCH_KEEP] slow items, as [/proc/input_watch_describe] lists with "ms" added. Types only, no keys.
GLOBAL_LIST_EMPTY(input_watch_slow)
/// REALTIMEOFDAY before which slow items are logged without an admin message.
GLOBAL_VAR_INIT(input_watch_next_admin_message, 0)

/**
 * Describes the item SSinput is running now for logs and the mcstats world topic.
 *
 * Holds proc and type paths only, no player keys. Returns null between items.
 */
/proc/input_watch_describe()
	var/kind = GLOB.input_watch_kind
	if(isnull(kind))
		return null
	var/list/described = list("kind" = kind)
	var/datum/item = GLOB.input_watch_item
	if(istype(item, /datum/callback))
		var/datum/callback/callback = item
		var/mob/user = callback.user?.resolve()
		described["proc"] = "[callback.delegate]"
		described["target_type"] = callback.object == GLOBAL_PROC ? "global" : "[isdatum(callback.object) ? callback.object.type : null]"
		described["mob_type"] = "[user?.type]"
		var/obj/item/held = user?.get_active_hand()
		described["held_type"] = "[held?.type]"
		var/list/arguments = callback.arguments
		if(length(arguments) >= 3 && istext(arguments[3]))
			var/list/params = params2list(arguments[3])
			var/list/modifiers = list()
			for(var/modifier in list("left", "middle", "right", "shift", "ctrl", "alt"))
				if(params[modifier])
					modifiers += modifier
			described["modifiers"] = jointext(modifiers, "+")
	else if(ismob(item))
		var/mob/mover = item
		described["proc"] = "keyLoop"
		described["target_type"] = "[mover.focus?.type]"
		described["mob_type"] = "[mover.type]"
		described["loc_type"] = "[mover.loc?.type]"
	if(!isnull(GLOB.input_watch_started))
		described["running_ms"] = round((REALTIMEOFDAY - GLOB.input_watch_started) * 100)
	return described

/// The key of the player whose item SSinput is running now, for the game log.
/proc/input_watch_key()
	var/datum/item = GLOB.input_watch_item
	if(istype(item, /datum/callback))
		var/datum/callback/callback = item
		var/mob/user = callback.user?.resolve()
		return user?.ckey
	if(ismob(item))
		var/mob/mover = item
		return mover.ckey
	return null

/// One line on the running item for the game log and admins.
/proc/input_watch_line(list/described)
	var/details = "mob [described["mob_type"]]"
	if(described["loc_type"])
		details += " in [described["loc_type"]]"
	if(described["held_type"])
		details += ", holding [described["held_type"]]"
	if(described["modifiers"])
		details += ", [described["modifiers"]]"
	return "[described["kind"]] [described["proc"]] on [described["target_type"]] by [input_watch_key() || "no key"] ([details]) for [described["running_ms"]] ms"

/**
 * Called by [INPUT_WATCH_END] when the item took [INPUT_WATCH_SLOW_DS] or more: keeps it for mcstats and logs it.
 *
 * Arguments:
 * * note - how the item ended when it did not reach [INPUT_WATCH_END], for the log line
 */
/proc/input_watch_record_slow(note)
	var/list/described = input_watch_describe()
	if(!described)
		return
	var/list/kept = described.Copy()
	kept["ms"] = kept["running_ms"]
	kept -= "running_ms"
	kept["at"] = world.time
	if(note)
		kept["note"] = note
	GLOB.input_watch_slow += list(kept)
	if(length(GLOB.input_watch_slow) > INPUT_WATCH_KEEP)
		GLOB.input_watch_slow.Cut(1, 2)
	var/text = "Slow SSinput [input_watch_line(described)][note ? ", [note]" : ""]"
	log_game(text)
	var/now = REALTIMEOFDAY
	if(now >= GLOB.input_watch_next_admin_message)
		GLOB.input_watch_next_admin_message = now + INPUT_WATCH_ADMIN_MESSAGE_DS
		message_admins(text)

/// Called by [INPUT_WATCH_BEGIN] when the last item never reached [INPUT_WATCH_END] because a `try` above SSinput caught its runtime: logs it if slow and clears the record.
/proc/input_watch_end_leftover()
	try
		if(!isnull(GLOB.input_watch_started) && REALTIMEOFDAY - GLOB.input_watch_started >= INPUT_WATCH_SLOW_DS)
			input_watch_record_slow("ended in a runtime, the time is an upper bound")
	catch(var/exception/error)
		log_game("Slow SSinput: could not log the left-over item: [error]")
	GLOB.input_watch_kind = null
	GLOB.input_watch_item = null
	GLOB.input_watch_started = null

/**
 * Logs what SSinput is running when the Failsafe finds the MC stuck.
 *
 * Arguments:
 * * reason - what the Failsafe is doing, for the log line
 */
/proc/input_watch_report(reason)
	var/list/described = input_watch_describe()
	if(!described)
		log_game("[reason]; SSinput is between items.")
		return
	var/text = "[reason]; SSinput is running [input_watch_line(described)]"
	log_game(text)
	message_admins(text)

#undef INPUT_WATCH_KEEP
#undef INPUT_WATCH_ADMIN_MESSAGE_DS
