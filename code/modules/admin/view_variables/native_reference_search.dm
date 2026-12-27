#ifdef LIVE_REFERENCE_HUNT
/// The native reference scanner from a release of https://github.com/ss220-space/byond-runtime, v2-ss1984.4 or newer. Not in the repo: a host puts it in the server's folder.
#define NATIVE_REFSCAN_LIB "./libdatum_refscanner.so"
/// Most holder lines one search logs.
#define NATIVE_REFSCAN_MAX_LINES 40
/// Longest scanner reply, in bytes, that is decoded. The scanner itself has no limit on its rows.
#define NATIVE_REFSCAN_MAX_REPLY 1000000

/**
 * Logs what holds `failed` to gc_debug.log with the native scanner, which reads the whole server memory in one call.
 *
 * The server stands still for the scan. It does not see references of the running proc and its callers or the contents of atoms, and it skips SSgarbage's own.
 * Returns TRUE if the scan worked, also when it found no holder, and FALSE without the library or after a failed scan.
 */
/datum/controller/subsystem/garbage/proc/native_search(datum/failed, refs_to_find)
	if(!native_scanner_ready())
		return FALSE
	var/usage_before = TICK_USAGE_REAL
	var/list/rows = native_scan(failed)
	return native_log_scan(failed, refs_to_find, rows, TICK_USAGE_TO_MS(usage_before))

/// Logs the `rows` that a scan for `failed` returned and where it lies. Returns TRUE, or FALSE without logging if `rows` is null, which means the scan failed.
/datum/controller/subsystem/garbage/proc/native_log_scan(datum/failed, refs_to_find, list/rows, scan_ms)
	if(isnull(rows))
		return FALSE
	log_reftracker("(native) [failed.type] [text_ref(failed)]: [length(rows)] holder lines, [refs_to_find] references expected, scan took [round(scan_ms, 0.1)] ms.")
	var/location = native_location_text(failed)
	if(location)
		log_reftracker("(native) [location]")
	for(var/line in native_scan_lines(rows))
		log_reftracker("(native) [line]")
	return TRUE

/// Describes where a deleted atom still lies, by the type of its place and the coordinates of the turf under it, or returns null if it lies nowhere. Its place's contents hold it, which the scanner does not see.
/datum/controller/subsystem/garbage/proc/native_location_text(datum/failed)
	var/atom/failed_atom = failed
	if(!isatom(failed_atom) || !failed_atom.loc)
		return null
	var/turf/turf_under = get_turf(failed_atom)
	return "in the contents of [failed_atom.loc.type] [text_ref(failed_atom.loc)] at [COORD(turf_under)]"

/**
 * Loads the native scanner on the first call that finds its file. Returns TRUE if it is ready; a failed load is logged once and not tried again.
 *
 * refscanner_init_scan_only leaves BYOND's own code unhooked. Releases that print list keys, such as ckeys, to the server's output lack it, so they do not load.
 */
/datum/controller/subsystem/garbage/proc/native_scanner_ready()
	if(!fexists(NATIVE_REFSCAN_LIB))
		return FALSE
	if(isnull(native_scanner_error))
		try
			native_scanner_error = call_ext(NATIVE_REFSCAN_LIB, "refscanner_init_scan_only")() || ""
		catch(var/exception/error)
			native_scanner_error = "[error]"
		if(native_scanner_error)
			log_reftracker("(native) The scanner did not load: [native_scanner_error]")
	return !native_scanner_error

/// Returns the scanner's rows for `target`, one per reference and one per owner of a list that leads to it, or null if the scan failed.
/datum/controller/subsystem/garbage/proc/native_scan(datum/target)
	try
		call_ext(NATIVE_REFSCAN_LIB, "refscanner_clear")()
		var/scan_error = call_ext(NATIVE_REFSCAN_LIB, "refscanner_scan_now")(text_ref(target))
		if(scan_error)
			log_reftracker("(native) The scan failed: [scan_error]")
			return null
		var/reply = call_ext(NATIVE_REFSCAN_LIB, "refscanner_get_findings_json")()
		if(length(reply) > NATIVE_REFSCAN_MAX_REPLY)
			log_reftracker("(native) The scan's reply is too long to read: [length(reply)] bytes.")
			return null
		return native_decode(reply)
	catch(var/exception/error)
		log_reftracker("(native) The scan failed: [error]")
	return null

/// Returns the rows of the scanner's JSON `reply`, or null if it can't be read. Leaves BYOND's error out of the log: it quotes the reply, which has list keys in it.
/datum/controller/subsystem/garbage/proc/native_decode(reply)
	if(!reply)
		return list()
	try
		return json_decode(reply)
	catch
		log_reftracker("(native) The scan's reply is not valid JSON.")
	return null

/// Describes the first [NATIVE_REFSCAN_MAX_LINES] of the scanner's `rows`, one text each, and adds how many were left out. Rows that name a var, a global or a proc come before rows that name only a list.
/datum/controller/subsystem/garbage/proc/native_scan_lines(list/rows)
	. = list()
	var/list/naming_rows = list()
	var/list/other_rows = list()
	for(var/list/row as anything in rows)
		if(row["var_name"] || row["proc_name"])
			naming_rows += list(row)
		else
			other_rows += list(row)
	for(var/list/row as anything in naming_rows + other_rows)
		if(length(.) >= NATIVE_REFSCAN_MAX_LINES)
			. += "[length(rows) - NATIVE_REFSCAN_MAX_LINES] more lines not shown"
			return
		. += native_row_text(row)

/// Describes one row. Leaves out its `key` field: that is the text key of a list, which can be a player's ckey.
/datum/controller/subsystem/garbage/proc/native_row_text(list/row)
	switch(row["holder_kind"])
		if("list")
			return "in [native_container_text(row)], element [row["index"] + 1] of [row["length"]]"
		if("list_assoc_value", "alist_value")
			return "in [native_container_text(row)], as the value of a key"
		if("list_key", "alist_key")
			return "in [native_container_text(row)], as a key"
		if("suspended_proc")
			return "in [native_frame_text(row)]"
		if("suspended_proc_list_owner")
			return "[native_container_text(row)] is in [native_frame_text(row)]"
		if("list_owner")
			return "[native_container_text(row)] is in [native_owner_text(row)]"
	return "in [native_var_text(row, row["holder_kind"])]"

/// Describes what holds the list or alist of a "list_owner" row: a var, or an element, key or value of another list.
/datum/controller/subsystem/garbage/proc/native_owner_text(list/row)
	if(row["var_name"])
		return native_var_text(row, row["owner_kind"])
	var/owner = "[row["owner_kind"]] #[row["holder_id"]]"
	if(!isnull(row["index"]))
		return "[owner], element [row["index"] + 1]"
	return row["slot"] == "key" ? "[owner], as a key" : "[owner], as the value of a key"

/// Describes the global, or the var of a datum, atom or client, that a row names. `kind` stands in for a missing type path.
/datum/controller/subsystem/garbage/proc/native_var_text(list/row, kind)
	if(kind == "global_var")
		return "global var [replacetext(row["var_name"], "GLOB.", "", 1, 6)]"
	return "[row["typepath"] || kind] #[row["holder_id"]] var [row["var_name"]]"

/// Describes the list or alist that a row names.
/datum/controller/subsystem/garbage/proc/native_container_text(list/row)
	return isnull(row["alist_id"]) ? "list #[row["list_id"]]" : "alist #[row["alist_id"]]"

/// Describes the sleeping or waiting proc that a row names.
/datum/controller/subsystem/garbage/proc/native_frame_text(list/row)
	return "sleeping [row["proc_name"]] ([row["filename"]]:[row["line"]]), [row["field"]][isnull(row["index"]) ? "" : " [row["index"] + 1]"]"

#undef NATIVE_REFSCAN_LIB
#undef NATIVE_REFSCAN_MAX_LINES
#undef NATIVE_REFSCAN_MAX_REPLY
#endif
