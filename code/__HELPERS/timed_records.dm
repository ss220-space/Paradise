// Records keep their time apart from their text: a string that starts with the time would make every record a new string
// sorted after the previous one, and BYOND's string table stalls the server on long runs of such strings.

/// The whole second a record's `time` falls in, the precision its line shows; an untimed record's null stays null.
#define TIMED_RECORD_SECOND(time) (isnum(time) ? round((time) / (1 SECONDS)) : (time))

/**
 * Appends a timed record to `records`: `REALTIMEOFDAY` as a number, then `text` without the time.
 * With `untimed`, the time is null and the record is shown as its text alone.
 */
/proc/add_timed_record(list/records, text, untimed = FALSE)
	records += untimed ? null : REALTIMEOFDAY
	records += text

/**
 * Appends to `target` each record of `source` that `target` doesn't already hold with the same text in the same second.
 * A record whose text is not text (an admin's edit of the raw list) counts as held when `target` has the same value,
 * a list by reference, in the same second. Records stay whole and in order, and transferring the same records again adds nothing.
 */
/proc/merge_timed_records(list/target, list/source)
	if(!length(target))
		target += source
		return
	var/list/held_times = list()
	for(var/i in 1 to length(target) - 1 step 2)
		var/text = target[i + 1]
		if(istext(text))
			LAZYADD(held_times[text], TIMED_RECORD_SECOND(target[i]))
	for(var/i in 1 to length(source) - 1 step 2)
		var/time = source[i]
		var/text = source[i + 1]
		var/second = TIMED_RECORD_SECOND(time)
		// A non-text here comes from an admin's edit of the raw list and can't be a key; a list added on its own would be spread into its items
		if(!istext(text))
			var/held = FALSE
			// Only value slots are compared: a number could equal a stored time
			for(var/j in 1 to length(target) - 1 step 2)
				if(target[j + 1] == text && TIMED_RECORD_SECOND(target[j]) == second)
					held = TRUE
					break
			if(!held)
				target += list(time, text)
			continue
		if(second in held_times[text])
			continue
		target += time
		target += text
		LAZYADD(held_times[text], second)

/**
 * Turns timed records into `"[YYYY-MM-DDThh:mm:ss]text"` lines in the time zone `timezone` (hours from UTC);
 * an untimed record gives its text alone.
 */
/proc/timed_records_to_text(list/records, timezone = world.timezone)
	. = list()
	var/offset = timezone HOURS
	// `world.realtime` of the UTC midnight that starts day 0 of `REALTIMEOFDAY`
	var/first_midnight = world.realtime - REALTIMEOFDAY
	for(var/i in 1 to length(records) - 1 step 2)
		var/time = records[i]
		var/text = records[i + 1]
		if(!isnum(time))
			. += "[text]"
			continue
		var/local_time = time + offset
		var/day = round(local_time / MIDNIGHT_ROLLOVER)
		// The date is read at local noon: `world.realtime` is a float that is off by up to a minute at this size
		var/date = time2text(first_midnight - offset + (day + 0.5) * MIDNIGHT_ROLLOVER, "YYYY-MM-DD", timezone)
		. += "\[[date]T[time2text(local_time - day * MIDNIGHT_ROLLOVER, "hh:mm:ss", 0)]\][text]"

/**
 * View Variables row for a var that holds timed records. The `/list` link opens the raw records for editing;
 * under it, every record is listed as the line [/proc/timed_records_to_text] builds, at any list length.
 */
/proc/debug_timed_records(var_name, list/records, datum/owner)
	var/row = debug_variable(var_name, records, 0, owner, display_flags = VV_ALWAYS_CONTRACT_LIST)
	if(!islist(records) || !length(records))
		return row
	var/list/lines = timed_records_to_text(records)
	var/list/items = list()
	for(var/i in 1 to length(lines))
		items += debug_variable(i, lines[i], 1)
	return "[copytext(row, 1, -length("</li>"))]<ul>[items.Join()]</ul></li>"

#undef TIMED_RECORD_SECOND
