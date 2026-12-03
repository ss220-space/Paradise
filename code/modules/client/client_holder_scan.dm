#ifdef LIVE_REFERENCE_HUNT
// A search for what still holds a client when it is deleted. `delete_holders_text()` checks the known
// holders only; this walks every var of GLOB, of every subsystem and of the native globals, so a delete
// that still has more references than the known baseline names the rest in the game log. One full walk
// takes longer than a tick, so it is split into slices: each such delete scans the next slice, until every
// var has been scanned once in this process. Runs on Main only (config flag).

/// Entries one slice of the holder scan reads at most (about 160 ms on the box).
#define HOLDER_SCAN_SLICE_BUDGET 200000
/// Lists longer than this are checked with the native `in` (keys only) instead of being walked.
#define HOLDER_SCAN_BIG_LIST 5000
/// Entries the native `in` checks in the time the walk reads one (about 1.5 ns against 550 ns on the box); a big list costs its length divided by this.
#define HOLDER_SCAN_IN_ENTRIES_PER_READ 300
/// References a deleted client keeps at the log_delete call after the holder fixes; a delete with more runs a slice.
#define HOLDER_SCAN_MIN_REFS 7
/// Holder and big-list paths written to the log line at most.
#define HOLDER_SCAN_MAX_LOGGED 20

/// Finds the vars and lists that hold `target`, within a budget of entries. Synchronous, it never sleeps: a client must still exist while it runs.
/datum/holder_scan
	/// The object searched for.
	var/target
	/// Entries read at most; the scan stops when it is used up.
	var/budget
	/// How many levels of nested lists below a var the scan descends into.
	var/max_depth
	/// Lists longer than this are only checked with `in`: their keys, not their values or sublists.
	var/big_list
	/// Entries read so far.
	var/checked = 0
	/// TRUE once the scan stopped on the budget.
	var/budget_hit = FALSE
	/// Paths of every place `target` was found, as `ROOT.var[index]`, `ROOT.var[index].value` or `ROOT.var[in]`.
	var/list/found = list()
	/// Paths of the lists checked with `in` only.
	var/list/big_lists = list()
	/// Paths of the lists whose values cannot be read by key (built-in lists); only their keys were checked.
	var/list/unread = list()

/datum/holder_scan/New(target, budget = HOLDER_SCAN_SLICE_BUDGET, max_depth = 4, big_list = HOLDER_SCAN_BIG_LIST)
	src.target = target
	src.budget = budget
	src.max_depth = max_depth
	src.big_list = big_list

/// Records `value` at `path` if it is the target, and descends into it if it is a list within the depth limit. Returns FALSE once the budget is used up.
/datum/holder_scan/proc/check_value(value, path, depth)
	if(budget_hit)
		return FALSE
	if(++checked > budget)
		budget_hit = TRUE
		return FALSE
	if(value == target)
		found += path
	else if(islist(value) && depth < max_depth)
		scan_list(value, path, depth + 1)
	return !budget_hit

/// Checks each key of `checked_list` and, when the list is associative, its value. Builds an entry's path only on a hit or to descend into it.
/datum/holder_scan/proc/scan_list(list/checked_list, path, depth)
	var/list_length = length(checked_list)
	if(!list_length)
		return
	if(list_length > big_list)
		checked += CEILING(list_length / HOLDER_SCAN_IN_ENTRIES_PER_READ, 1)
		if(checked > budget)
			budget_hit = TRUE
			return
		big_lists += path
		if(target in checked_list)
			found += "[path]\[in\]"
		return
	var/is_alist = isalist(checked_list)
	var/read_values = TRUE
	var/index = 0
	for(var/key in checked_list)
		index++
		if(++checked > budget)
			budget_hit = TRUE
			return
		if(key == target)
			found += "[path]\[[index]\]"
		else if(islist(key) && depth < max_depth)
			scan_list(key, "[path]\[[index]\]", depth + 1)
			if(budget_hit)
				return
		// A number key in a plain list is an index, not an association.
		if(!read_values || (!is_alist && isnum(key)))
			continue
		var/value
		// BYOND's built-in lists (an atom's overlays, contents, verbs) runtime on a read by key; their keys are still checked.
		try
			value = checked_list[key]
		catch
			read_values = FALSE
			unread += path
			continue
		if(isnull(value))
			continue
		if(++checked > budget)
			budget_hit = TRUE
			return
		if(value == target)
			found += "[path]\[[index]\].value"
		else if(islist(value) && depth < max_depth)
			scan_list(value, "[path]\[[index]\].value", depth + 1)
			if(budget_hit)
				return

/// The work of a holder scan split over several client deletes: every var of every root, in order, and how far the scan got.
/datum/holder_scan_plan
	/// The root of each unit: a datum, or null for the native globals.
	var/list/unit_roots = list()
	/// The var name of each unit.
	var/list/unit_vars = list()
	/// The log path of each unit, as `ROOT.var`.
	var/list/unit_paths = list()
	/// The next unit to scan.
	var/cursor = 1
	/// Slices run so far.
	var/slices = 0
	/// Paths of the units that used up a whole slice on their own; each is skipped after that.
	var/list/too_big = list()
	/// The units whose scan hit a runtime, as `path (error at file:line)`; each is skipped after that.
	var/list/runtimes = list()
	/// The scan type each slice runs; a test swaps in a subtype.
	var/scan_type = /datum/holder_scan

/// Adds every var of `root` as a unit; a null `root` adds the native globals (`global.vars`).
/datum/holder_scan_plan/proc/add_root(root_name, datum/root)
	var/list/var_names = root ? root.vars : global.vars
	for(var/var_name in var_names)
		if(var_name == "vars")
			continue
		unit_roots.len++
		unit_roots[length(unit_roots)] = root
		unit_vars += var_name
		unit_paths += "[root_name].[var_name]"

/// Moves the first `offset` units to the end, so a scan that does not finish in one round starts elsewhere in the next.
/datum/holder_scan_plan/proc/rotate(offset)
	var/count = length(unit_vars)
	if(!count)
		return
	offset %= count
	if(offset <= 0)
		return
	var/list/new_roots = list()
	var/list/new_vars = list()
	var/list/new_paths = list()
	for(var/i in 1 to count)
		var/source = (i + offset - 1) % count + 1
		new_roots.len++
		new_roots[i] = unit_roots[source]
		new_vars += unit_vars[source]
		new_paths += unit_paths[source]
	unit_roots = new_roots
	unit_vars = new_vars
	unit_paths = new_paths

/// TRUE once every unit has been scanned.
/datum/holder_scan_plan/proc/is_complete()
	return cursor > length(unit_vars)

/// Scans units from the cursor for `target` until `budget` entries are read, and returns the scan. A unit the budget stops in is scanned again by the next slice, unless it started the slice: then it is too big and skipped. A unit that runtimes is reported and skipped, so the cursor always moves on.
/datum/holder_scan_plan/proc/run_slice(target, budget = HOLDER_SCAN_SLICE_BUDGET, max_depth = 4, big_list = HOLDER_SCAN_BIG_LIST)
	var/datum/holder_scan/scan = new scan_type(target, budget, max_depth, big_list)
	var/first_unit = cursor
	slices++
	while(cursor <= length(unit_vars))
		var/datum/root = unit_roots[cursor]
		var/var_name = unit_vars[cursor]
		var/unread_before = length(scan.unread)
		var/big_lists_before = length(scan.big_lists)
		var/scanned
		try
			var/value = root ? root.vars[var_name] : global.vars[var_name]
			scanned = scan.check_value(value, unit_paths[cursor], 0)
		catch(var/exception/error)
			runtimes += "[unit_paths[cursor]] ([error] at [error.file]:[error.line])"
			cursor++
			if(scan.budget_hit)
				break
			continue
		if(scanned)
			cursor++
			continue
		if(cursor == first_unit)
			too_big += unit_paths[cursor]
			cursor++
		else
			// The next slice scans this unit again from its start. Its hits stay: that slice looks for another client.
			scan.unread.Cut(unread_before + 1)
			scan.big_lists.Cut(big_lists_before + 1)
		break
	return scan

/// Builds the plan of a client holder scan: GLOB, every subsystem, then the native globals, started at a random unit so rounds that do not finish cover different parts.
/proc/client_holder_scan_plan()
	var/datum/holder_scan_plan/plan = new
	plan.add_root("GLOB", GLOB)
	for(var/datum/controller/subsystem/subsystem as anything in Master.subsystems)
		plan.add_root("SS:[subsystem.name]", subsystem)
	plan.add_root("global", null)
	plan.rotate(rand(0, length(plan.unit_vars) - 1))
	return plan

/// Joins the first [HOLDER_SCAN_MAX_LOGGED] entries of `paths` for the log, or "none".
/proc/holder_scan_log_paths(list/paths)
	if(!length(paths))
		return "none"
	return jointext(paths.Copy(1, min(length(paths), HOLDER_SCAN_MAX_LOGGED) + 1), ",")

/// Runs the next slice of the holder scan on a delete that still holds more references than the fixed baseline, until every unit has been scanned once in this process, and logs where the references are.
/client/proc/try_holder_scan(refs)
	var/static/datum/holder_scan_plan/plan
	if(refs < HOLDER_SCAN_MIN_REFS || !CONFIG_GET(flag/live_reference_hunt))
		return
	if(plan?.is_complete())
		return
	rustg_time_reset("client_holder_scan")
	if(!plan)
		plan = client_holder_scan_plan()
	var/first_unit = plan.cursor
	var/too_big_before = length(plan.too_big)
	var/runtimes_before = length(plan.runtimes)
	var/datum/holder_scan/scan = plan.run_slice(src)
	var/last_unit = plan.cursor - 1
	var/list/new_too_big = plan.too_big.Copy(too_big_before + 1)
	var/list/new_runtimes = plan.runtimes.Copy(runtimes_before + 1)
	var/range = last_unit >= first_unit ? "[plan.unit_paths[first_unit]]..[plan.unit_paths[last_unit]]" : "none"
	log_game("CLIENT DEL SCAN: [ckey] refs=[refs] slice=[plan.slices] units=[first_unit]-[last_unit]/[length(plan.unit_vars)] range=[range] complete=[plan.is_complete()] ms=[rustg_time_milliseconds("client_holder_scan")] checked=[scan.checked] too_big=[holder_scan_log_paths(new_too_big)] runtimes=[holder_scan_log_paths(new_runtimes)] unread=[length(scan.unread)] unread_lists=[holder_scan_log_paths(scan.unread)] big_lists=[length(scan.big_lists)] big=[holder_scan_log_paths(scan.big_lists)] found=[length(scan.found)] holders=[holder_scan_log_paths(scan.found)]")

#undef HOLDER_SCAN_SLICE_BUDGET
#undef HOLDER_SCAN_BIG_LIST
#undef HOLDER_SCAN_IN_ENTRIES_PER_READ
#undef HOLDER_SCAN_MIN_REFS
#undef HOLDER_SCAN_MAX_LOGGED
#endif
