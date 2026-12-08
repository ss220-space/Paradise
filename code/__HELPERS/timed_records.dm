// Timed records (`attack_log_old`, `fingerprintshidden`) keep each record as two list values: the time of day, then the text.
// A string that starts with the time would make every record a new string sorted after the previous one,
// and BYOND's string table stalls the server on long runs of such strings.

/**
 * Appends a timed record to `records`: `world.timeofday` as a number, then `text` without the time.
 * With `untimed`, the time is null and the record is shown as its text alone.
 */
/proc/add_timed_record(list/records, text, untimed = FALSE)
	records += untimed ? null : world.timeofday
	records += text

/**
 * Appends to `target` each record of `source` that `target` doesn't already hold with the same time and text.
 * Records stay whole and in order, and transferring the same records again adds nothing.
 */
/proc/merge_timed_records(list/target, list/source)
	if(!length(target))
		target += source
		return
	var/list/held_times = list()
	for(var/i in 1 to length(target) - 1 step 2)
		var/text = target[i + 1]
		if(istext(text))
			LAZYADD(held_times[text], target[i])
	for(var/i in 1 to length(source) - 1 step 2)
		var/time = source[i]
		var/text = source[i + 1]
		// A non-text here comes from an admin's edit of the raw list and can't be a key
		if(!istext(text))
			target += time
			target += text
			continue
		if(time in held_times[text])
			continue
		target += time
		target += text
		LAZYADD(held_times[text], time)

/**
 * Turns timed records into the `"[YYYY-MM-DDThh:mm:ss]text"` lines that `time_stamp()` used to build; an untimed record gives its text alone.
 * A time later than the current time of day was recorded before the last midnight and gets the previous date.
 */
/proc/timed_records_to_text(list/records)
	. = list()
	var/now = world.timeofday
	for(var/i in 1 to length(records) - 1 step 2)
		var/time = records[i]
		var/text = records[i + 1]
		if(!isnum(time))
			. += "[text]"
			continue
		var/date = time2text(time, "YYYY-MM-DD")
		if(time > now)
			date = previous_date(date)
		. += "\[[date]T[time2text(time, "hh:mm:ss")]\][text]"

/// Returns the `"YYYY-MM-DD"` date one day before `date`, which is in the same format.
/proc/previous_date(date)
	var/static/list/month_lengths = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
	var/year = text2num(copytext(date, 1, 5))
	var/month = text2num(copytext(date, 6, 8))
	var/day = text2num(copytext(date, 9, 11)) - 1
	if(day < 1)
		month--
		if(month < 1)
			month = 12
			year--
		day = month_lengths[month]
		if(month == 2 && ((year % 4 == 0 && year % 100 != 0) || year % 400 == 0))
			day = 29
	return "[add_zero("[year]", 4)]-[add_zero("[month]", 2)]-[add_zero("[day]", 2)]"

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
