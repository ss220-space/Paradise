#ifdef LIVE_REFERENCE_HUNT
/// Stands in for a player's ckey as the text key of a scanned list.
#define NATIVE_SEARCH_TEST_KEY "nativesearchtestckey"
/// Most holder lines one native search logs.
#define NATIVE_SEARCH_TEST_MAX_LINES 40

/// Where SSgarbage looks for the native scanner.
#define NATIVE_SEARCH_TEST_LIB "./libdatum_refscanner.so"

/// Checks the text SSgarbage's native search logs for each kind of scanner row, that it leaves out the row's text key, and the line limit.
/datum/unit_test/native_reference_search
	/// Scanner rows as JSON, without the `key` field that Run() adds to each, to the text expected for them.
	var/list/expected_texts = list(
		@'{"holder_kind":"datum","holder_id":7,"typepath":"/datum/foo","var_name":"owner"}' = "in /datum/foo #7 var owner",
		@'{"holder_kind":"client","holder_id":1,"var_name":"eye"}' = "in client #1 var eye",
		@'{"holder_kind":"global_var","var_name":"GLOB.mob_list"}' = "in global var mob_list",
		@'{"holder_kind":"list","list_id":5,"index":0,"length":3}' = "in list #5, element 1 of 3",
		@'{"holder_kind":"list_assoc_value","list_id":5}' = "in list #5, as the value of a key",
		@'{"holder_kind":"alist_value","alist_id":6}' = "in alist #6, as the value of a key",
		@'{"holder_kind":"list_key","list_id":5}' = "in list #5, as a key",
		@'{"holder_kind":"alist_key","alist_id":6}' = "in alist #6, as a key",
		@'{"holder_kind":"suspended_proc","proc_name":"/proc/foo","filename":"code/foo.dm","line":12,"field":"local","index":0}' = "in sleeping /proc/foo (code/foo.dm:12), local 1",
		@'{"holder_kind":"suspended_proc","proc_name":"/proc/foo","filename":"code/foo.dm","line":12,"field":"src"}' = "in sleeping /proc/foo (code/foo.dm:12), src",
		@'{"holder_kind":"suspended_proc_list_owner","list_id":5,"proc_name":"/proc/foo","filename":"code/foo.dm","line":12,"field":"arg","index":1}' = "list #5 is in sleeping /proc/foo (code/foo.dm:12), arg 2",
		@'{"holder_kind":"list_owner","list_id":5,"owner_kind":"datum","holder_id":7,"typepath":"/datum/foo","var_name":"things"}' = "list #5 is in /datum/foo #7 var things",
		@'{"holder_kind":"list_owner","list_id":5,"owner_kind":"global_var","var_name":"GLOB.things"}' = "list #5 is in global var things",
		@'{"holder_kind":"list_owner","alist_id":6,"owner_kind":"list","holder_id":8,"index":3}' = "alist #6 is in list #8, element 4",
		@'{"holder_kind":"list_owner","list_id":5,"owner_kind":"list","holder_id":8,"slot":"key"}' = "list #5 is in list #8, as a key",
		@'{"holder_kind":"list_owner","list_id":5,"owner_kind":"list","holder_id":8,"slot":"value"}' = "list #5 is in list #8, as the value of a key",
	)

/datum/unit_test/native_reference_search/Run()
	var/list/rows = list()
	for(var/row_json in expected_texts)
		var/list/row = json_decode(row_json)
		row["key"] = NATIVE_SEARCH_TEST_KEY
		rows += list(row)
	var/list/lines = SSgarbage.native_scan_lines(rows)
	TEST_ASSERT_EQUAL(length(lines), length(rows), "lines for [length(rows)] rows")
	for(var/row_json in expected_texts)
		TEST_ASSERT(expected_texts[row_json] in lines, "no line `[expected_texts[row_json]]` for row [row_json] in: [jointext(lines, "; ")]")

	var/list/list_row = json_decode(@'{"holder_kind":"list","list_id":5,"index":0,"length":3}')
	var/list/full = list()
	for(var/i in 1 to NATIVE_SEARCH_TEST_MAX_LINES)
		full += list(list_row)
	TEST_ASSERT_EQUAL(length(SSgarbage.native_scan_lines(full)), NATIVE_SEARCH_TEST_MAX_LINES, "lines for as many rows as the limit")
	full += list(json_decode(@'{"holder_kind":"list_owner","list_id":5,"owner_kind":"global_var","var_name":"GLOB.things"}'))
	full += list(json_decode(@'{"holder_kind":"suspended_proc","proc_name":"/proc/foo","filename":"code/foo.dm","line":12,"field":"src"}'))
	var/list/cut_lines = SSgarbage.native_scan_lines(full)
	TEST_ASSERT_EQUAL(length(cut_lines), NATIVE_SEARCH_TEST_MAX_LINES + 1, "lines for two rows over the limit")
	TEST_ASSERT_EQUAL(cut_lines[length(cut_lines)], "2 more lines not shown", "last line for two rows over the limit")
	TEST_ASSERT_EQUAL(cut_lines[1], "list #5 is in global var things", "first line, for a global behind a full limit of list rows")
	TEST_ASSERT_EQUAL(cut_lines[2], "in sleeping /proc/foo (code/foo.dm:12), src", "second line, for a proc behind a full limit of list rows")

/// Checks the text SSgarbage's native search logs for where a deleted atom still lies, and that a scan without holders counts as done and logs it.
/datum/unit_test/room_test/native_reference_search_location

/datum/unit_test/room_test/native_reference_search_location/Run()
	var/obj/item/crowbar/crowbar = allocate(/obj/item/crowbar, run_loc_floor_bottom_left)
	var/turf/floor = run_loc_floor_bottom_left
	TEST_ASSERT_EQUAL(SSgarbage.native_location_text(crowbar), "in the contents of [floor.type] [text_ref(floor)] at ([floor.x],[floor.y],[floor.z])", "text for an item on the floor")
	var/obj/item/storage/box/box = allocate(/obj/item/storage/box, floor)
	crowbar.forceMove(box)
	var/box_text = "in the contents of [box.type] [text_ref(box)] at ([floor.x],[floor.y],[floor.z])"
	TEST_ASSERT_EQUAL(SSgarbage.native_location_text(crowbar), box_text, "text for an item in a box on the floor")

	var/log_length = length(file2text(GLOB.gc_log))
	TEST_ASSERT(SSgarbage.native_log_scan(crowbar, 1, list(), 0), "a scan that found no holder counts as failed")
	TEST_ASSERT(findtext(copytext(file2text(GLOB.gc_log), log_length + 1), box_text), "gc_debug.log does not say where the scanned item lies")

	crowbar.move_to_null_space()
	TEST_ASSERT_NULL(SSgarbage.native_location_text(crowbar), "text for an item that lies nowhere")
	var/datum/native_search_target/target = new
	TEST_ASSERT_NULL(SSgarbage.native_location_text(target), "text for a datum")
	qdel(target)

/// The object the failed-load test searches for. Its DM search only notes that it ran.
/datum/native_search_target
	/// TRUE once the DM search ran.
	var/dm_searched = FALSE

/datum/native_search_target/_search_references()
	dm_searched = TRUE

/// Checks that a library file that does not load is logged once, that a failed load and a failed scan leave the search to the DM code, and that an unreadable reply is logged without its text.
/datum/unit_test/native_reference_search_failure

/datum/unit_test/native_reference_search_failure/Run()
	if(fexists(NATIVE_SEARCH_TEST_LIB))
		TEST_FAIL("[NATIVE_SEARCH_TEST_LIB] is already in the server's folder: remove it to run this test")
		return
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	var/old_error = SSgarbage.native_scanner_error
	var/old_last_hunt_end = SSgarbage.last_hunt_end
	var/log_length = length(file2text(GLOB.gc_log))
	var/datum/native_search_target/target = new
	text2file("not a library", NATIVE_SEARCH_TEST_LIB)
	var/ready_first = SSgarbage.native_scanner_ready()
	SSgarbage.hunt_references(target, 1)
	var/ready_after = SSgarbage.native_scanner_ready()
	var/datum/native_search_target/scan_target = new
	SSgarbage.native_scanner_error = ""
	SSgarbage.hunt_references(scan_target, 1)
	fdel(NATIVE_SEARCH_TEST_LIB)
	var/list/bad_reply_rows = SSgarbage.native_decode("\[{\"key\":[NATIVE_SEARCH_TEST_KEY]")
	var/new_log = copytext(file2text(GLOB.gc_log), log_length + 1)
	var/dm_searched = target.dm_searched
	var/dm_searched_after_scan = scan_target.dm_searched
	SSgarbage.native_scanner_error = old_error
	SSgarbage.last_hunt_end = old_last_hunt_end
	qdel(target)
	qdel(scan_target)

	TEST_ASSERT(!ready_first && !ready_after, "a text file was taken for a scanner that is ready")
	TEST_ASSERT(dm_searched, "the DM search did not run after a failed load")
	TEST_ASSERT(findtext(new_log, "The scan failed"), "no log line about a failed scan")
	TEST_ASSERT(dm_searched_after_scan, "the DM search did not run after a failed scan")
	TEST_ASSERT_EQUAL(length(splittext(new_log, "The scanner did not load")) - 1, 1, "log lines about the failed load")
	TEST_ASSERT_NULL(bad_reply_rows, "rows of a reply that is not JSON")
	TEST_ASSERT(findtext(new_log, "not valid JSON"), "no log line about a reply that is not JSON")
	TEST_ASSERT(!findtext(new_log, NATIVE_SEARCH_TEST_KEY), "gc_debug.log quotes a reply that is not JSON")

#undef NATIVE_SEARCH_TEST_LIB
#undef NATIVE_SEARCH_TEST_KEY
#undef NATIVE_SEARCH_TEST_MAX_LINES
#endif
