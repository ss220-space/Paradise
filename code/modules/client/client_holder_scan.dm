#ifdef LIVE_REFERENCE_HUNT
// A search for what still holds a client when it is deleted. `delete_holders_text()` checks the known
// holders only; this walks every var of GLOB, of every subsystem and of the native globals, then the vars
// of the datums it meets there, up to HOLDER_SCAN_DATUM_LEVELS levels down, so a delete that still has more
// references than the known baseline names the rest in the game log. One full walk takes longer than a
// tick, so it is split into slices: each such delete scans the next slice, until every var has been
// scanned once in this process. Runs on Main only (config flag).

/// Entries one slice of the holder scan reads at most (about 160 ms of root vars on the box).
#define HOLDER_SCAN_SLICE_BUDGET 200000
/// Milliseconds after which a slice stops, past its first unit: datum vars cost about twice a root var's entries.
#define HOLDER_SCAN_SLICE_MS 150
/// rust_g timer of the running slice.
#define HOLDER_SCAN_SLICE_TIMER "client_holder_scan_slice"
/// A time-limited unit reads the slice timer once per this many entries.
#define HOLDER_SCAN_TIME_CHECK_EVERY 4096
/// TRUE once a scan proc has used up its entries, or its time in a time-limited unit; counts one entry.
#define HOLDER_SCAN_SPENT (++checked > budget || (!isnull(max_ms) && !(checked % HOLDER_SCAN_TIME_CHECK_EVERY) && rustg_time_milliseconds(HOLDER_SCAN_SLICE_TIMER) > max_ms))
/// Lists longer than this are checked with the native `in` (keys only) instead of being walked.
#define HOLDER_SCAN_BIG_LIST 5000
/// Entries the native `in` checks in the time the walk reads one (about 1.5 ns against 550 ns on the box); a big list costs its length divided by this.
#define HOLDER_SCAN_IN_ENTRIES_PER_READ 300
/// References a deleted client keeps at the log_delete call after the holder fixes; a delete with more runs a slice.
#define HOLDER_SCAN_MIN_REFS 7
/// Holder and big-list paths written to the log line at most.
#define HOLDER_SCAN_MAX_LOGGED 20
/// Levels of datums below a root var whose vars are scanned too (about 41 slices for a full walk of Delta at 2).
#define HOLDER_SCAN_DATUM_LEVELS 2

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
	/// Milliseconds of the slice timer after which the unit being scanned stops, as on a used-up budget; null for no limit (a slice's first unit).
	var/max_ms
	/// TRUE once the scan stopped on the budget.
	var/budget_hit = FALSE
	/// Paths of every place `target` was found, as `ROOT.var[index]`, `ROOT.var[index].value` or `ROOT.var[in]`.
	var/list/found = list()
	/// Paths of the lists checked with `in` only.
	var/list/big_lists = list()
	/// Paths of the lists whose values cannot be read by key (built-in lists); only their keys were checked.
	var/list/unread = list()
	/// Datums met in the unit being scanned that its plan may queue, as `text_ref` -> list(type, path). Holds no reference to them.
	var/list/met = list()
	/// Units this scan read, and the paths of its first and last one.
	var/units = 0
	var/first_path
	var/last_path
	/// The plan's `text_ref` -> level of every datum queued so far (0 for a root); read only.
	var/list/queued
	/// TRUE while the unit being scanned may offer the datums it meets to its plan.
	var/offer_datums = FALSE
	/// The level the datums met in the unit being scanned would be queued at.
	var/offer_level = 1
	/// Types whose vars cannot hold a client or that are too many to scan: turfs, areas and objs are left out separately.
	var/static/list/skip_types = typecacheof(list(
		/datum/armor,
		/datum/asset_cache_item,
		/datum/component/overlay_lighting,
		/datum/element/decal,
		/datum/gas_mixture,
		/datum/greyscale_layer,
		/datum/instrument_key,
		/datum/keybinding,
		/datum/light_source,
		/datum/lighting_corner,
		/datum/movespeed_modifier,
		/datum/plant_gene,
		/datum/spatial_grid_cell,
		/datum/stack_recipe,
		/datum/weakref,
		/icon,
		/image,
		/mob/oranges_ear,
		/mutable_appearance,
	))

/datum/holder_scan/New(target, budget = HOLDER_SCAN_SLICE_BUDGET, max_depth = 4, big_list = HOLDER_SCAN_BIG_LIST)
	src.target = target
	src.budget = budget
	src.max_depth = max_depth
	src.big_list = big_list

/// Records `value` at `path` if it is the target, and descends into it if it is a list within the depth limit. Returns FALSE once the budget is used up.
/datum/holder_scan/proc/check_value(value, path, depth)
	if(budget_hit)
		return FALSE
	if(HOLDER_SCAN_SPENT)
		budget_hit = TRUE
		return FALSE
	if(value == target)
		found += path
	else if(islist(value))
		if(depth < max_depth)
			scan_list(value, path, depth + 1)
	else if(offer_datums && isdatum(value))
		var/datum/thing = value
		var/ref = offer_ref(thing)
		if(ref)
			met[ref] = list(thing.type, path)
	return !budget_hit

/// Returns the `text_ref` of `thing` if its plan may queue it: not met yet in this unit, not a kind left out, and not queued yet at offer_level or closer to a root. A datum queued deeper is queued again here, so the datums it holds are reached from its closest root var. The caller notes it in `met` with its path, so a path is built only for a datum noted.
/datum/holder_scan/proc/offer_ref(datum/thing)
	// Screen objects (`/atom/movable/screen`) are not objs and stay in: HUDs keep their client's mob and client in them.
	if(isturf(thing) || isarea(thing) || isobj(thing) || is_type_in_typecache(thing, skip_types))
		return
	var/ref = text_ref(thing)
	if(met[ref])
		return
	var/queued_level = queued?[ref]
	if(!isnull(queued_level) && queued_level <= offer_level)
		return
	return ref

/// Checks every var of `thing` but the ones BYOND fills itself, as one unit at `path`. Returns FALSE once the budget is used up.
/datum/holder_scan/proc/check_datum(datum/thing, path)
	var/is_atom = isatom(thing)
	var/list/var_values = thing.vars
	// check_value() inlined, so a var's path text is built only on a hit, to descend or to note a datum.
	for(var/var_name in var_values)
		if(var_name == "vars" || (is_atom && (var_name == "vis_locs" || var_name == "overlays" || var_name == "underlays" || var_name == "filters" || var_name == "verbs")))
			continue
		if(HOLDER_SCAN_SPENT)
			budget_hit = TRUE
			return FALSE
		var/value = var_values[var_name]
		if(value == target)
			found += "[path].[var_name]"
		else if(islist(value))
			if(max_depth > 0)
				scan_list(value, "[path].[var_name]", 1)
				if(budget_hit)
					return FALSE
		else if(offer_datums && isdatum(value))
			var/datum/held = value
			var/ref = offer_ref(held)
			if(ref)
				met[ref] = list(held.type, "[path].[var_name]")
	return TRUE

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
		if(HOLDER_SCAN_SPENT)
			budget_hit = TRUE
			return
		if(key == target)
			found += "[path]\[[index]\]"
		else if(islist(key))
			if(depth < max_depth)
				scan_list(key, "[path]\[[index]\]", depth + 1)
				if(budget_hit)
					return
		else if(offer_datums && isdatum(key))
			var/datum/key_datum = key
			var/key_ref = offer_ref(key_datum)
			if(key_ref)
				met[key_ref] = list(key_datum.type, "[path]\[[index]\]")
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
		if(HOLDER_SCAN_SPENT)
			budget_hit = TRUE
			return
		if(value == target)
			found += "[path]\[[index]\].value"
		else if(islist(value))
			if(depth < max_depth)
				scan_list(value, "[path]\[[index]\].value", depth + 1)
				if(budget_hit)
					return
		else if(offer_datums && isdatum(value))
			var/datum/value_datum = value
			var/value_ref = offer_ref(value_datum)
			if(value_ref)
				met[value_ref] = list(value_datum.type, "[path]\[[index]\].value")

/// The work of a holder scan split over several client deletes: every var of every root, in order, and how far the scan got.
/datum/holder_scan_plan
	/// The root of each unit: a datum, or null for the native globals.
	var/list/unit_roots = list()
	/// The var name of each unit.
	var/list/unit_vars = list()
	/// The log path of each unit, as `ROOT.var`.
	var/list/unit_paths = list()
	/// The next root var unit to scan.
	var/cursor = 1
	/// The next queued datum unit to scan. Queued datums run before the next root var, so the datums below a root var are scanned right after it, wherever a round's random start puts it.
	var/datum_cursor = 1
	/// Slices run so far.
	var/slices = 0
	/// Paths of the units that used up a whole slice on their own; each is skipped after that.
	var/list/too_big = list()
	/// The units whose scan hit a runtime, as `path (error at file:line)`; each is skipped after that.
	var/list/runtimes = list()
	/// The scan type each slice runs; a test swaps in a subtype.
	var/scan_type = /datum/holder_scan
	/// The `text_ref` of each queued datum unit (null for a root var), so the plan keeps no reference to it.
	var/list/unit_refs = list()
	/// The type of each queued datum unit; a datum found at the ref with another type is not the one queued.
	var/list/unit_types = list()
	/// How many datums below a root var each unit is: 0 for a root var.
	var/list/unit_levels = list()
	/// Units a datum unit may be below a root var at most.
	var/max_datum_level = HOLDER_SCAN_DATUM_LEVELS
	/// The `text_ref` -> level of every datum queued so far (0 for a root), so each is scanned once, or twice when it is met closer to a root after it was queued.
	var/list/queued = list()
	/// Units added by add_root(); the rest were queued.
	var/root_units = 0
	/// Queued datums that were gone by the time their unit came up.
	var/gone = 0

/// Adds every var of `root` as a unit; a null `root` adds the native globals (`global.vars`).
/datum/holder_scan_plan/proc/add_root(root_name, datum/root)
	// Its vars are units already; met as a datum, it is not queued again.
	if(root)
		queued[text_ref(root)] = 0
	var/list/var_names = root ? root.vars : global.vars
	for(var/var_name in var_names)
		if(var_name == "vars")
			continue
		add_var(root, var_name, "[root_name].[var_name]")

/// Adds the var `var_name` of `root` (null for the native globals) as a root var unit at `path`. Root vars are added before any datum is queued.
/datum/holder_scan_plan/proc/add_var(datum/root, var_name, path)
	unit_roots.len++
	unit_roots[length(unit_roots)] = root
	unit_vars += var_name
	unit_paths += path
	unit_refs.len++
	unit_types.len++
	unit_levels += 0
	root_units++
	datum_cursor = root_units + 1

/// Adds the datum at `ref` of `type`, met at `path`, as a unit `level` datums below a root var.
/datum/holder_scan_plan/proc/queue_unit(ref, type, path, level)
	queued[ref] = level
	unit_roots.len++
	unit_vars.len++
	unit_paths += "[path] -> [type]"
	unit_refs += ref
	unit_types += type
	unit_levels += level

/// Queues the datums `scan` met in a unit `level` datums below a root var; offer_ref() left out the ones queued before.
/datum/holder_scan_plan/proc/queue_met(datum/holder_scan/scan, level)
	for(var/ref in scan.met)
		var/list/entry = scan.met[ref]
		queue_unit(ref, entry[1], entry[2], level + 1)

/// Moves the first `offset` units to the end, so a scan that does not finish in one round starts elsewhere in the next. Called before any datum is queued.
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
	var/list/new_refs = list()
	var/list/new_types = list()
	var/list/new_levels = list()
	for(var/i in 1 to count)
		var/source = (i + offset - 1) % count + 1
		new_roots.len++
		new_roots[i] = unit_roots[source]
		new_vars.len++
		new_vars[i] = unit_vars[source]
		new_paths += unit_paths[source]
		new_refs.len++
		new_refs[i] = unit_refs[source]
		new_types.len++
		new_types[i] = unit_types[source]
		new_levels += unit_levels[source]
	unit_roots = new_roots
	unit_vars = new_vars
	unit_paths = new_paths
	unit_refs = new_refs
	unit_types = new_types
	unit_levels = new_levels

/// TRUE once every unit has been scanned.
/datum/holder_scan_plan/proc/is_complete()
	return !next_unit()

/// The index of the unit to scan next: a queued datum first, else the next root var; 0 when none is left.
/datum/holder_scan_plan/proc/next_unit()
	if(datum_cursor <= length(unit_vars))
		return datum_cursor
	if(cursor <= root_units)
		return cursor
	return 0

/// Moves past the unit at `index`.
/datum/holder_scan_plan/proc/pass_unit(index)
	if(index == datum_cursor)
		datum_cursor++
	else
		cursor++

/// Scans units from next_unit() for `target` until `budget` entries are read or, past the first unit, `max_ms` have passed, and returns the scan. A unit stopped by the time is cut like one stopped by the budget. A unit the budget stops in is scanned again by the next slice, unless it started the slice: then it is too big and skipped. A unit that runtimes is reported and skipped, so the cursor always moves on. The datums a finished unit met are queued as units of their own, down to max_datum_level.
/datum/holder_scan_plan/proc/run_slice(target, budget = HOLDER_SCAN_SLICE_BUDGET, max_depth = 4, big_list = HOLDER_SCAN_BIG_LIST, max_ms = HOLDER_SCAN_SLICE_MS)
	var/datum/holder_scan/scan = new scan_type(target, budget, max_depth, big_list)
	scan.queued = queued
	slices++
	rustg_time_reset(HOLDER_SCAN_SLICE_TIMER)
	var/index
	while((index = next_unit()))
		if(scan.units)
			scan.max_ms = max_ms
			if(rustg_time_milliseconds(HOLDER_SCAN_SLICE_TIMER) > scan.max_ms)
				break
		var/path = unit_paths[index]
		var/last_path_before = scan.last_path
		scan.units++
		if(scan.units == 1)
			scan.first_path = path
		scan.last_path = path
		var/unread_before = length(scan.unread)
		var/big_lists_before = length(scan.big_lists)
		var/level = unit_levels[index]
		scan.offer_datums = level < max_datum_level
		scan.offer_level = level + 1
		scan.met.Cut()
		var/scanned
		try
			var/ref = unit_refs[index]
			if(ref)
				var/datum/thing = locate(ref)
				if(thing?.type == unit_types[index])
					scanned = scan.check_datum(thing, path)
				else
					gone++
					scanned = TRUE
			else
				var/datum/root = unit_roots[index]
				var/var_name = unit_vars[index]
				var/value = root ? root.vars[var_name] : global.vars[var_name]
				scanned = scan.check_value(value, path, 0)
		catch(var/exception/error)
			runtimes += "[path] ([error] at [error.file]:[error.line])"
			pass_unit(index)
			if(scan.budget_hit)
				break
			continue
		if(scanned)
			pass_unit(index)
			queue_met(scan, level)
			continue
		if(scan.units == 1)
			too_big += path
			pass_unit(index)
			// Never scanned again, so what it met is queued now.
			queue_met(scan, level)
		else
			// The next slice scans this unit again from its start. Its hits stay: that slice looks for another client.
			scan.units--
			scan.last_path = last_path_before
			scan.unread.Cut(unread_before + 1)
			scan.big_lists.Cut(big_lists_before + 1)
		break
	return scan

/// Builds the plan of a client holder scan: GLOB, every subsystem, then the native globals, started at a random unit so rounds that do not finish cover different parts. The datums met there are queued behind them.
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
	var/too_big_before = length(plan.too_big)
	var/runtimes_before = length(plan.runtimes)
	var/datum/holder_scan/scan = plan.run_slice(src)
	var/list/new_too_big = plan.too_big.Copy(too_big_before + 1)
	var/list/new_runtimes = plan.runtimes.Copy(runtimes_before + 1)
	var/range = scan.units ? "[scan.first_path]..[scan.last_path]" : "none"
	log_game("CLIENT DEL SCAN: [ckey] refs=[refs] slice=[plan.slices] units=[scan.units] range=[range] complete=[plan.is_complete()] roots=[plan.cursor - 1]/[plan.root_units] datums=[plan.datum_cursor - plan.root_units - 1]/[length(plan.unit_vars) - plan.root_units] gone=[plan.gone] ms=[rustg_time_milliseconds("client_holder_scan")] checked=[scan.checked] too_big=[holder_scan_log_paths(new_too_big)] runtimes=[holder_scan_log_paths(new_runtimes)] unread=[length(scan.unread)] unread_lists=[holder_scan_log_paths(scan.unread)] big_lists=[length(scan.big_lists)] big=[holder_scan_log_paths(scan.big_lists)] found=[length(scan.found)] holders=[holder_scan_log_paths(scan.found)]")

#undef HOLDER_SCAN_SLICE_BUDGET
#undef HOLDER_SCAN_SLICE_MS
#undef HOLDER_SCAN_SLICE_TIMER
#undef HOLDER_SCAN_TIME_CHECK_EVERY
#undef HOLDER_SCAN_SPENT
#undef HOLDER_SCAN_BIG_LIST
#undef HOLDER_SCAN_IN_ENTRIES_PER_READ
#undef HOLDER_SCAN_MIN_REFS
#undef HOLDER_SCAN_DATUM_LEVELS
#undef HOLDER_SCAN_MAX_LOGGED
#endif
