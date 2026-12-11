/// The file a finished, stopped or time-limited census writes, under the server's folder.
#define LIST_CENSUS_FILE "data/list_census.json"
/// Added to the result path for the file the census writes first; it replaces the result only once complete, so a census that fails or is cut off by a reboot leaves the previous result as it was.
#define LIST_CENSUS_PARTIAL_SUFFIX ".partial"
/// A census stops itself after running this long, keeping what it counted so far.
#define LIST_CENSUS_MAX_DURATION (90 MINUTES)
/// Minutes the start announcement tells players to expect lag for: the stop at [LIST_CENSUS_MAX_DURATION].
#define LIST_CENSUS_ANNOUNCED_MINUTES round(LIST_CENSUS_MAX_DURATION / (1 MINUTES))
/// A census stops itself after this many slices in a row that it pushed over [LIST_CENSUS_OVERRUN_USAGE].
#define LIST_CENSUS_MAX_OVERRUN_TICKS 20
/// The world.tick_usage at the end of a census slice above which the slice counts as an overrun tick.
#define LIST_CENSUS_OVERRUN_USAGE 100
/// The census starts a slice only while world.tick_usage is at or under this, well below the MC's own limit (TICK_LIMIT_RUNNING, up to 98).
#define LIST_CENSUS_TICK_BUDGET 50
/// The most of a tick, in percent, one slice uses beyond the usage it started at, within [LIST_CENSUS_TICK_BUDGET].
#define LIST_CENSUS_SLICE_USAGE 25
/// The part of a tick, in percent, one slice always gets, so the walk advances when it starts close to [LIST_CENSUS_TICK_BUDGET]. Also all a slice gets before the MC has run in its tick, since the MC's work comes on top of it.
#define LIST_CENSUS_SLICE_MIN 1
/// Lists nested deeper than this below a var are not counted.
#define LIST_CENSUS_MAX_DEPTH 8
/// How many owner keys the status reply lists, by list count and by element count.
#define LIST_CENSUS_TOP_OWNERS 20
/// How often a running census recomputes the top owners that status shows.
#define LIST_CENSUS_TOP_REFRESH (30 SECONDS)
/// Slots of the seen-list bitmap: 16 bits each, so every 24-bit list id has one bit.
#define LIST_CENSUS_BITMAP_SLOTS 1048576
/// Owner keys written to the result file between two tick checks.
#define LIST_CENSUS_KEYS_PER_WRITE 200
/// Vars, list elements and roots the walk reads between two budget checks.
#define LIST_CENSUS_CHECK_EVERY 32
/// Bitmap slots or owner keys freed between two budget checks when the census ends; on the box, 1,024 keys whose strings go with them cost under 2 ms.
#define LIST_CENSUS_FREE_CHUNK 1024
/// The stop reason of a census stopped by `listcensus=stop`.
#define LIST_CENSUS_TOPIC_STOP "stopped by topic"
/// The stop reason of a census stopped by the end of the round.
#define LIST_CENSUS_ROUND_END_STOP "round ended"
/// Why per-owner list counts are lower bounds, in the status reply and the result file.
#define LIST_CENSUS_LOWER_BOUND_NOTE "Per-owner list counts are lower bounds: BYOND gives a new list the id of a freed one at once, so a list made during the walk under an id already counted is booked as a shared ref of its owner, not as a list."
/// When the result file's summary was taken; the slices of writing and freeing come after it, so status can show higher slice figures.
#define LIST_CENSUS_SUMMARY_MOMENT "end of walk before writing and freeing"
/// The holder of a DNA or species instance that the walk never reached from a var or list.
#define LIST_CENSUS_HOLDER_UNKNOWN "?"
/// Counts one step of the walk and, every [var/check_every] steps, runs check_tick(). Inline, since it runs for every var and element.
#define LIST_CENSUS_STEP (++unchecked >= check_every && check_tick())

#define LIST_CENSUS_RUNNING "running"
#define LIST_CENSUS_DONE "done"
#define LIST_CENSUS_STOPPED "stopped"
#define LIST_CENSUS_FAILED "failed"
/// The phase of a census writing its result, which a stop no longer changes.
#define LIST_CENSUS_WRITING "writing"
/// The phase of a census freeing its counting state after its walk, which a stop no longer changes.
#define LIST_CENSUS_FREEING "freeing"

/// The last list census started by the listcensus world topic, kept after it ends for its summary.
GLOBAL_DATUM(list_census, /datum/list_census)

/**
 * Counts the lists held by vars, per owner key `<type>|<var>` (`global|<var>` for global vars), during a live round.
 * Clients count under their type, `/client|<var>`.
 *
 * Lists inside a list, as elements or assoc values, count under `<key>[]` per level, down to [LIST_CENSUS_MAX_DEPTH].
 * Each list counts once, at the first key that reaches it; later refs to it count as shared. The walk works in slices
 * of at most [LIST_CENSUS_SLICE_USAGE] percent of a tick, only while the tick is under [LIST_CENSUS_TICK_BUDGET], and stops
 * itself after [LIST_CENSUS_MAX_DURATION], [LIST_CENSUS_MAX_OVERRUN_TICKS] overrun slices in a row or at the end of the round. It holds no ref to anything it counted while it sleeps, other than the lists and datum or client it
 * is reading at that moment, and the global client list during the clients phase.
 *
 * It also counts each `/datum/dna` and `/datum/species` instance under the owner key that reached it first, as `<type> @ <key>`
 * in the result file's `holders`. A species reached through a DNA's `species` var takes that DNA's holder once the walk ends,
 * so a DNA walked before its holder still ends under it. If that DNA has no holder, the species takes the first owner key that reached
 * it directly, if any; an instance no key reached counts under [LIST_CENSUS_HOLDER_UNKNOWN].
 * Instances are known by their `ref()` text only, so a DNA freed during the walk and one made under its ref later count once.
 */
/datum/list_census
	/// [LIST_CENSUS_RUNNING], [LIST_CENSUS_DONE], [LIST_CENSUS_STOPPED] or [LIST_CENSUS_FAILED].
	var/state = LIST_CENSUS_RUNNING
	/// The part of the walk running now, or the last one reached.
	var/phase = "setup"
	/// Why the census stopped before the end of its walk, or null.
	var/stop_reason
	/// `file:line` of the runtime that ended a failed census.
	var/failure
	/// REALTIMEOFDAY when the census started.
	var/started_at
	/// The file the result goes to.
	var/result_path = LIST_CENSUS_FILE
	/// REALTIMEOFDAY when the census ended.
	var/finished_at
	/// The type byte of a plain list in a `\ref`, as hex text; lists with another one count in [var/other_refs].
	var/list_prefix
	/// One bit per list id already counted. Freed when the census ends.
	var/list/seen_ids
	/// Lists counted per owner key. Freed when the census ends.
	var/list/lists_by_key
	/// Elements of the counted lists per owner key. Freed when the census ends.
	var/list/elements_by_key
	/// Refs to an already counted list per owner key. Freed when the census ends.
	var/list/shared_by_key
	/// Refs to lists outside the plain list id space (alists and other kinds), per type byte.
	var/list/other_refs = list()
	/// Lists counted.
	var/lists_counted = 0
	/// Elements of the counted lists.
	var/elements_counted = 0
	/// Refs to an already counted list.
	var/shared_refs = 0
	/// Global vars read.
	var/globals_walked = 0
	/// Datums whose vars were read, atoms excluded.
	var/datums_walked = 0
	/// Atoms whose vars were read.
	var/atoms_walked = 0
	/// Clients whose vars were read.
	var/clients_walked = 0
	/// One row per phase the walk entered, in order: its name, the seconds since the start and the running totals when it began.
	var/list/phase_rows = list()
	/// The type of the last datum, atom or client whose vars the walk read, or `global` in the globals phase.
	var/last_type
	/// The phase the walk was in when a stop ended it, or null.
	var/stopped_in_phase
	/// Datums skipped because they were being deleted when the walk reached them.
	var/skipped_deleted = 0
	/// Times the walk yielded.
	var/slices = 0
	/// Slices that started under [LIST_CENSUS_OVERRUN_USAGE] and ended over it.
	var/overrun_ticks = 0
	/// Such slices in a row, up to now; slices that started over the line neither add to it nor reset it.
	var/consecutive_overruns = 0
	/// Highest world.tick_usage seen at the end of a slice.
	var/max_slice_usage = 0
	/// Most tick percent one slice used, from its start to its end.
	var/max_slice_work = 0
	/// Walk steps since the last budget check.
	var/unchecked = 0
	/// Walk steps between two budget checks.
	var/check_every = LIST_CENSUS_CHECK_EVERY
	/// Entries freed between two budget checks when the census ends.
	var/free_chunk = LIST_CENSUS_FREE_CHUNK
	/// world.tick_usage when the current slice started.
	var/slice_start_usage = 0
	/// The world.tick_usage past which the current slice yields.
	var/slice_limit = LIST_CENSUS_TICK_BUDGET
	/// Top owner keys by list count, as list(key, count) pairs.
	var/list/top_by_lists = list()
	/// Top owner keys by element count, as list(key, count) pairs.
	var/list/top_by_elements = list()
	/// REALTIMEOFDAY of the last top owner refresh.
	var/top_at
	/// The phase the census was in when it passed [LIST_CENSUS_MAX_DURATION], or null; from then on it no longer waits for a quiet tick, whatever its phase.
	var/time_limit_phase
	/// The type of each DNA or species instance walked or reached, by `ref()` text. Freed when the census ends.
	var/list/held_types
	/// The first owner key that reached each DNA or species instance, by `ref()` text; for a species reached through a DNA's `species` var, that DNA's `ref()` text instead. Freed when the census ends.
	var/list/holder_by_ref
	/// The first owner key that reached a species after a DNA's `species` var did, by `ref()` text; the species takes it when that DNA has no holder. Freed when the census ends.
	var/list/fallback_holder_by_ref
	/// DNA and species instances per `<type> @ <holder key>`, counted once the walk ends. Freed when the census ends.
	var/list/holder_counts
	/// The types whose instances the census books under their holder. Not static: a static var is a global, and the census would count it.
	var/list/holder_typecache
	/// Built-in list vars of atoms, images and clients, which the walk skips.
	var/static/list/builtin_atom_vars = list("contents" = TRUE, "overlays" = TRUE, "underlays" = TRUE, "verbs" = TRUE, "vis_contents" = TRUE, "vis_locs" = TRUE, "filters" = TRUE, "locs" = TRUE, "color" = TRUE, "screen" = TRUE, "images" = TRUE)

/datum/list_census/New()
	started_at = REALTIMEOFDAY
	top_at = started_at
	var/list/probe = list()
	var/probe_ref = "\ref[probe]"
	list_prefix = copytext(probe_ref, 4, length(probe_ref) - 6)
	seen_ids = new /list(LIST_CENSUS_BITMAP_SLOTS)
	lists_by_key = list()
	elements_by_key = list()
	shared_by_key = list()
	held_types = list()
	holder_typecache = typecacheof(list(/datum/dna, /datum/species))
	holder_by_ref = list()
	fallback_holder_by_ref = list()
	holder_counts = list()

/// Walks global vars, every client, every datum and every atom, then writes the result file. Ends the census on a runtime.
/datum/list_census/proc/walk_world()
	try
		begin_slice()
		if(!stop_reason)
			begin_phase("globals")
			walk_globals()
		// Before the datums, so a stop late in the walk does not cut it: a client is not in the world's datum loop.
		if(!stop_reason)
			begin_phase("clients")
			walk_clients(census_clients())
		var/images_seen = FALSE
		if(!stop_reason)
			begin_phase("datums")
			images_seen = walk_all_datums()
		if(!stop_reason && !images_seen)
			begin_phase("images")
			walk_images()
		if(!stop_reason)
			begin_phase("atoms")
			walk_atoms()
		finish()
	catch(var/exception/error)
		fail_with(error)

/// Makes `name` the phase and adds its row to [var/phase_rows], with the time and the running totals now.
/datum/list_census/proc/begin_phase(name)
	phase = name
	var/list/row = list()
	row["phase"] = name
	row["start_seconds"] = (REALTIMEOFDAY - started_at) / 10
	row["walked_at_start"] = walked_total()
	row["lists_at_start"] = lists_counted
	row["elements_at_start"] = elements_counted
	row["shared_refs_at_start"] = shared_refs
	phase_rows += list(row)

/// Global vars, clients, datums and atoms read so far.
/datum/list_census/proc/walked_total()
	return globals_walked + clients_walked + datums_walked + atoms_walked

/// Copies of [var/phase_rows], each with `walked`: the things read in that phase, up to now for the last one.
/datum/list_census/proc/phase_report()
	. = list()
	var/rows = length(phase_rows)
	for(var/index in 1 to rows)
		var/list/row = phase_rows[index]
		row = row.Copy()
		var/list/next_row = index < rows ? phase_rows[index + 1] : null
		row["walked"] = (next_row ? next_row["walked_at_start"] : walked_total()) - row["walked_at_start"]
		. += list(row)

/// Counts the lists in global vars.
/datum/list_census/proc/walk_globals()
	var/list/global_vars = global.vars
	last_type = "global"
	for(var/name in global_vars)
		var/value = global_vars[name]
		globals_walked++
		if(islist(value))
			visit_list(value, "global|[name]", 0)
		else if(isdatum(value))
			var/datum/held = value
			if(holder_typecache[held.type])
				note_holder(held, "global|[name]")
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// The clients the clients phase walks: the live list, read by index, so no copy of it outlives the phase.
/datum/list_census/proc/census_clients()
	return GLOB.clients

/// Walks the vars of each client in `clients`, by index: a client that leaves shifts the rest, so one may be skipped.
/datum/list_census/proc/walk_clients(list/clients)
	for(var/index in 1 to length(clients))
		if(index > length(clients))
			return
		walk_client(clients[index])
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// Counts the lists in the vars of `thing`, a client, skipping its built-in list vars. Owner keys name its type only.
/datum/list_census/proc/walk_client(client/thing)
	if(QDELETED(thing))
		return
	clients_walked++
	var/type = thing.type
	last_type = type
	var/list/thing_vars = thing.vars
	for(var/name in thing_vars)
		if(name == "vars" || builtin_atom_vars[name])
			continue
		var/value = thing_vars[name]
		if(islist(value))
			visit_list(value, "[type]|[name]", 0)
			if(stop_reason || QDELETED(thing))
				return
		else if(isdatum(value))
			var/datum/held = value
			if(holder_typecache[held.type])
				note_holder(held, "[type]|[name]")
		if(LIST_CENSUS_STEP && (stop_reason || QDELETED(thing)))
			return

/// Walks every datum other than the census, atoms excluded. Returns TRUE if the loop also reached images.
/datum/list_census/proc/walk_all_datums()
	for(var/datum/thing)
		if(thing == src)
			continue
		if(isimage(thing))
			. = TRUE
		walk_datum(thing)
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// Walks every image, for a BYOND whose datum loop leaves them out.
/datum/list_census/proc/walk_images()
	for(var/image/thing)
		walk_datum(thing)
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// Walks every atom in the world.
/datum/list_census/proc/walk_atoms()
	for(var/atom/thing in world)
		walk_datum(thing)
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// Walks the vars of each datum in `roots`, as the world walk does for every datum, yielding between them.
/datum/list_census/proc/walk_roots(list/roots)
	for(var/datum/thing as anything in roots)
		walk_datum(thing)
		LIST_CENSUS_STEP
		if(stop_reason)
			return

/// Counts the lists in the vars of `thing`, skipping the built-in list vars of atoms and images. Notes `thing` if it is a DNA or species, and the DNA or species its vars hold.
/datum/list_census/proc/walk_datum(datum/thing)
	if(QDELETED(thing))
		skipped_deleted++
		return
	var/skip_builtins = isatom(thing) || isimage(thing)
	if(isatom(thing))
		atoms_walked++
	else
		datums_walked++
	var/type = thing.type
	last_type = type
	var/thing_ref
	if(holder_typecache[type])
		thing_ref = ref(thing)
		if(!held_types[thing_ref])
			held_types[thing_ref] = type
	var/list/thing_vars = thing.vars
	// Reading a vars list by index costs time that grows with the index (3.5 ms for a 158-var turf on the box); by name it does not.
	for(var/name in thing_vars)
		if(name == "vars" || (skip_builtins && builtin_atom_vars[name]))
			continue
		var/value = thing_vars[name]
		if(islist(value))
			visit_list(value, "[type]|[name]", 0)
			if(stop_reason || QDELETED(thing))
				return
		else if(isdatum(value))
			var/datum/held = value
			if(holder_typecache[held.type])
				// The DNA's own holder is known only once the walk ends.
				note_holder(held, thing_ref && name == "species" && istype(thing, /datum/dna) ? thing_ref : "[type]|[name]")
		if(LIST_CENSUS_STEP && (stop_reason || QDELETED(thing)))
			return

/// Books `held`, a DNA or species, under `holder` unless a holder reached it before. `holder` is an owner key, or the `ref()` text of the DNA whose `species` var holds `held`.
/datum/list_census/proc/note_holder(datum/held, holder)
	var/held_ref = ref(held)
	if(!held_types[held_ref])
		held_types[held_ref] = held.type
	var/first_holder = holder_by_ref[held_ref]
	if(!first_holder)
		holder_by_ref[held_ref] = holder
	else if(copytext(first_holder, 1, 2) == "\[" && copytext(holder, 1, 2) != "\[" && !fallback_holder_by_ref[held_ref])
		fallback_holder_by_ref[held_ref] = holder

/// Counts `target` under `key` unless it was counted before, then the lists inside it one level deeper.
/datum/list_census/proc/visit_list(list/target, key, depth)
	var/ref = "\ref[target]"
	var/ref_length = length(ref)
	var/prefix = copytext(ref, 4, ref_length - 6)
	if(prefix != list_prefix)
		other_refs[prefix] = (other_refs[prefix] || 0) + 1
		return
	var/id = text2num(copytext(ref, ref_length - 6, ref_length), 16)
	var/slot = (id >> 4) + 1
	var/bit = 1 << (id & 15)
	if(seen_ids[slot] & bit)
		shared_by_key[key] = (shared_by_key[key] || 0) + 1
		shared_refs++
		return
	seen_ids[slot] |= bit
	var/target_length = length(target)
	lists_by_key[key] = (lists_by_key[key] || 0) + 1
	elements_by_key[key] = (elements_by_key[key] || 0) + target_length
	lists_counted++
	elements_counted += target_length
	if(!target_length || depth >= LIST_CENSUS_MAX_DEPTH)
		return
	var/inner_key
	for(var/index in 1 to target_length)
		// The list can shrink while the walk sleeps.
		if(index > length(target))
			return
		var/item = target[index]
		if(islist(item))
			inner_key ||= "[key]\[]"
			visit_list(item, inner_key, depth + 1)
			if(stop_reason)
				return
		else if(isdatum(item))
			var/datum/held = item
			if(holder_typecache[held.type])
				inner_key ||= "[key]\[]"
				note_holder(held, inner_key)
		if(!isnull(item) && !isnum(item))
			var/value = target[item]
			if(islist(value))
				inner_key ||= "[key]\[]"
				visit_list(value, inner_key, depth + 1)
				if(stop_reason)
					return
			else if(isdatum(value))
				var/datum/held_value = value
				if(holder_typecache[held_value.type])
					inner_key ||= "[key]\[]"
					note_holder(held_value, inner_key)
		if(LIST_CENSUS_STEP && stop_reason)
			return

/// world.tick_usage, through a proc so tests can set it.
/datum/list_census/proc/tick_usage()
	return TICK_USAGE

/// TRUE when the MC has not run yet in this tick.
/datum/list_census/proc/before_master()
	return RUNNING_BEFORE_MASTER

/// Starts a slice at the usage now: it may run [LIST_CENSUS_SLICE_USAGE] further, within [LIST_CENSUS_TICK_BUDGET], and at least [LIST_CENSUS_SLICE_MIN]; before the MC, only [LIST_CENSUS_SLICE_MIN].
/datum/list_census/proc/begin_slice()
	slice_start_usage = tick_usage()
	if(before_master())
		slice_limit = slice_start_usage + LIST_CENSUS_SLICE_MIN
		return
	slice_limit = max(min(slice_start_usage + LIST_CENSUS_SLICE_USAGE, LIST_CENSUS_TICK_BUDGET), slice_start_usage + LIST_CENSUS_SLICE_MIN)

/// TRUE when the current slice has used its share of the tick.
/datum/list_census/proc/over_budget()
	return tick_usage() > slice_limit

/// TRUE when the tick is too busy for the census to start a slice.
/datum/list_census/proc/tick_busy()
	return tick_usage() > LIST_CENSUS_TICK_BUDGET

/// Yields if the slice is used up, then refreshes the top owners when they are due and the census is not stopping. Returns TRUE if it yielded or the census is stopping, so the walk ends there.
/datum/list_census/proc/check_tick()
	unchecked = 0
	if(stop_reason)
		return TRUE
	if(!over_budget())
		return FALSE
	end_slice()
	if(!stop_reason && REALTIMEOFDAY - top_at >= LIST_CENSUS_TOP_REFRESH)
		refresh_top()
	return TRUE

/// Records the slice that ends now, sleeps until a tick has room under [LIST_CENSUS_TICK_BUDGET], the census stops or it passes its time limit, then starts the next slice.
/datum/list_census/proc/end_slice()
	note_slice_end(slice_start_usage, tick_usage())
	do
		pause()
		check_limits()
	while(!stop_reason && !time_limit_phase && tick_busy())
	begin_slice()

/// Counts a slice that started at `start_usage` and ended at `end_usage` percent of the tick. It overran only if it started under [LIST_CENSUS_OVERRUN_USAGE] and ended over it.
/datum/list_census/proc/note_slice_end(start_usage, end_usage)
	slices++
	max_slice_usage = max(max_slice_usage, end_usage)
	max_slice_work = max(max_slice_work, end_usage - start_usage)
	if(start_usage > LIST_CENSUS_OVERRUN_USAGE)
		return
	if(end_usage > LIST_CENSUS_OVERRUN_USAGE)
		overrun_ticks++
		consecutive_overruns++
	else
		consecutive_overruns = 0

/// Sleeps for one tick, then, if the MC has not run yet in the new tick, lets it run first.
/datum/list_census/proc/pause()
	sleep(world.tick_lag)
	// sleep(0) resumes after the procs already due in this tick, the MC among them; the next sleep then stays behind the MC's.
	if(before_master())
		sleep(0)

/// Stops the census when it ran too long, overran too many ticks in a row or the round ended. Past the time limit, a census already writing or freeing keeps its stop reason and only stops waiting for quiet ticks.
/datum/list_census/proc/check_limits()
	if(REALTIMEOFDAY - started_at > LIST_CENSUS_MAX_DURATION)
		time_limit_phase ||= phase
		stop("ran [LIST_CENSUS_MAX_DURATION / (1 MINUTES)] minutes")
	else if(consecutive_overruns >= LIST_CENSUS_MAX_OVERRUN_TICKS)
		stop("[LIST_CENSUS_MAX_OVERRUN_TICKS] overrun ticks in a row")
	else if(SSticker?.current_state == GAME_STATE_FINISHED)
		stop(LIST_CENSUS_ROUND_END_STOP)

/// Ends the walk at its next step; what it counted so far is kept and written. Does nothing once the census ended, or once the result is being written or the state freed.
/datum/list_census/proc/stop(reason)
	if(state != LIST_CENSUS_RUNNING || phase == LIST_CENSUS_WRITING || phase == LIST_CENSUS_FREEING)
		return
	stop_reason ||= reason

/// Recomputes the top owner keys by list and element count, yielding as the walk does. A stop during the walk ends it at its next yield, keeping the previous top owners; the final refresh while writing runs to the end.
/datum/list_census/proc/refresh_top()
	top_at = REALTIMEOFDAY
	var/list/new_by_lists = list()
	var/list/new_by_elements = list()
	for(var/index in 1 to length(lists_by_key))
		if(index > length(lists_by_key))
			break
		var/key = lists_by_key[index]
		var/shared = shared_by_key[key] || 0
		offer_top(new_by_lists, key, lists_by_key[key], shared)
		offer_top(new_by_elements, key, elements_by_key[key], shared)
		if(over_budget())
			end_slice()
			if(stop_reason && phase != LIST_CENSUS_WRITING)
				return
	top_by_lists = new_by_lists
	top_by_elements = new_by_elements

/// Puts list(`key`, `value`, `shared`) into `top`, kept sorted by value, highest first, at most [LIST_CENSUS_TOP_OWNERS] long.
/datum/list_census/proc/offer_top(list/top, key, value, shared)
	var/top_length = length(top)
	if(top_length >= LIST_CENSUS_TOP_OWNERS)
		var/list/lowest = top[top_length]
		if(value <= lowest[2])
			return
	var/index = top_length + 1
	while(index > 1)
		var/list/above = top[index - 1]
		if(above[2] >= value)
			break
		index--
	top.Insert(index, list(list(key, value, shared)))
	if(length(top) > LIST_CENSUS_TOP_OWNERS)
		top.Cut(LIST_CENSUS_TOP_OWNERS + 1)

/// Writes the result file, then frees the counting state over as many slices as it needs, keeping the summary. A stopped census records the phase its walk ended in.
/datum/list_census/proc/finish()
	if(stop_reason)
		stopped_in_phase = phase
	begin_phase(LIST_CENSUS_WRITING)
	refresh_top()
	write_result()
	release_state()
	phase = LIST_CENSUS_DONE
	state = stop_reason ? LIST_CENSUS_STOPPED : LIST_CENSUS_DONE
	finished_at = REALTIMEOFDAY
	var/message = "List census [state][stop_reason ? " ([stop_reason])" : ""]: [lists_counted] lists in [(finished_at - started_at) / 10] s, written to [result_path]."
	log_admin(message)
	message_admins(message)

/// Ends the census after a runtime in its walk, keeping only where it happened. It stays running while it frees its state, so no new census starts before that.
/datum/list_census/proc/fail_with(exception/error)
	failure = "[error.file]:[error.line]"
	var/failed_phase = phase
	try
		release_state()
	catch
		free_state()
	phase = failed_phase
	state = LIST_CENSUS_FAILED
	finished_at = REALTIMEOFDAY
	var/message = "List census failed at [failure] in phase [phase]."
	log_admin(message)
	message_admins(message)

/// Frees the bitmap and the per-key counters [var/free_chunk] entries at a time, yielding as the walk does: dropping them whole cost 80 ms in one tick on the box (74,408 keys).
/datum/list_census/proc/release_state()
	phase = LIST_CENSUS_FREEING
	for(var/list/counter in list(seen_ids, lists_by_key, elements_by_key, shared_by_key, held_types, holder_by_ref, fallback_holder_by_ref, holder_counts))
		drain(counter)
	free_state()

/// Empties `target` from its end, [var/free_chunk] entries per cut, yielding whenever the slice is used up. Cutting from the end moves no entries.
/datum/list_census/proc/drain(list/target)
	while(length(target))
		target.Cut(max(1, length(target) - free_chunk + 1))
		if(over_budget())
			end_slice()

/// Drops the bitmap and the per-key counters at once.
/datum/list_census/proc/free_state()
	seen_ids = null
	lists_by_key = null
	elements_by_key = null
	shared_by_key = null
	held_types = null
	holder_by_ref = null
	fallback_holder_by_ref = null
	holder_counts = null

/// Counts every DNA and species instance noted in [var/held_types] under `<type> @ <holder key>` in [var/holder_counts], yielding as the walk does. A species held through a DNA takes that DNA's holder, or its fallback holder when that DNA has none.
/datum/list_census/proc/count_holders()
	for(var/index in 1 to length(held_types))
		var/held_ref = held_types[index]
		var/holder = holder_by_ref[held_ref]
		if(copytext(holder, 1, 2) == "\[")
			holder = holder_by_ref[holder] || fallback_holder_by_ref[held_ref]
		var/key = "[held_types[held_ref]] @ [holder || LIST_CENSUS_HOLDER_UNKNOWN]"
		holder_counts[key] = (holder_counts[key] || 0) + 1
		if(over_budget())
			end_slice()

/// Writes the summary, every owner key as `"key":[lists, elements, shared]` and every holder key as `"<type> @ <holder>":instances` to a partial file, yielding between batches, then moves it over [var/result_path].
/datum/list_census/proc/write_result()
	var/list/summary = status()
	summary -= list("top_by_lists", "top_by_elements", "top_age_seconds")
	summary["state"] = stop_reason ? LIST_CENSUS_STOPPED : LIST_CENSUS_DONE
	summary["max_depth"] = LIST_CENSUS_MAX_DEPTH
	summary["summary_moment"] = LIST_CENSUS_SUMMARY_MOMENT
	var/header = json_encode(summary)
	var/partial = "[result_path][LIST_CENSUS_PARTIAL_SUFFIX]"
	write_part(copytext(header, 1, length(header)) + ",\"owners\":{", partial, append = FALSE)
	var/list/batch = list()
	var/written = 0
	for(var/index in 1 to length(lists_by_key))
		var/key = lists_by_key[index]
		batch += "[json_encode(key)]:[json_encode(list(lists_by_key[key], elements_by_key[key], shared_by_key[key] || 0))]"
		written = write_batch(batch, written, partial)
	for(var/index in 1 to length(shared_by_key))
		var/key = shared_by_key[index]
		if(lists_by_key[key])
			continue
		batch += "[json_encode(key)]:[json_encode(list(0, 0, shared_by_key[key]))]"
		written = write_batch(batch, written, partial)
	end_owners(batch, written, partial)
	count_holders()
	written = 0
	for(var/index in 1 to length(holder_counts))
		var/key = holder_counts[index]
		batch += "[json_encode(key)]:[holder_counts[key]]"
		written = write_batch(batch, written, partial)
	write_batch(batch, written, partial, TRUE)
	move_result(partial)

/// Appends what is left of `batch` to the file at `path`, closes its owners and opens its holders, and empties `batch`.
/datum/list_census/proc/end_owners(list/batch, written, path)
	write_part((written && length(batch) ? "," : "") + jointext(batch, ",") + "},\"holders\":{", path)
	batch.Cut()
	if(over_budget())
		end_slice()

/// Writes `text` to the file at `path`, appending unless `append` is FALSE. Throws if rust_g reports an error: it returns the error text, or an empty string on success.
/datum/list_census/proc/write_part(text, path, append = TRUE)
	var/error = append ? rustg_file_append(text, path) : rustg_file_write(text, path)
	if(length(error))
		throw EXCEPTION("list census could not write [path]: [error]")

/// Replaces [var/result_path] with the complete result at `partial`. Throws if `partial` is gone or the copy fails, leaving `partial` in place.
/datum/list_census/proc/move_result(partial)
	// A failed fcopy can leave the destination empty, so nothing touches the result until the partial file exists.
	if(!fexists(partial))
		throw EXCEPTION("list census lost [partial]")
	if(!fcopy(partial, result_path))
		throw EXCEPTION("list census could not copy [partial] to [result_path]")
	fdel(partial)

/// Appends `batch` to the file at `path` once it holds [LIST_CENSUS_KEYS_PER_WRITE] entries, and empties it; with `last`, appends what is left and closes the file's JSON. Returns how many entries the file holds now.
/datum/list_census/proc/write_batch(list/batch, written, path, last = FALSE)
	if(last)
		write_part((written && length(batch) ? "," : "") + jointext(batch, ",") + "}}", path)
		. = written + length(batch)
		batch.Cut()
		if(over_budget())
			end_slice()
		return
	if(length(batch) < LIST_CENSUS_KEYS_PER_WRITE)
		return written
	write_part((written ? "," : "") + jointext(batch, ","), path)
	. = written + length(batch)
	batch.Cut()
	if(over_budget())
		end_slice()

/// The census's state, counts and top owners so far, as the status reply gives them. Top owners are list(key, count, shared refs) rows.
/datum/list_census/proc/status()
	var/list/reply = list()
	reply["state"] = state
	reply["phase"] = phase
	reply["stop_reason"] = stop_reason
	reply["time_limit_phase"] = time_limit_phase
	reply["failure"] = failure
	reply["elapsed_seconds"] = ((finished_at || REALTIMEOFDAY) - started_at) / 10
	reply["lists"] = lists_counted
	reply["elements"] = elements_counted
	reply["shared_refs"] = shared_refs
	reply["counts_are_lower_bounds"] = TRUE
	reply["lower_bound_note"] = LIST_CENSUS_LOWER_BOUND_NOTE
	reply["other_refs"] = other_refs.Copy()
	reply["globals"] = globals_walked
	reply["datums"] = datums_walked
	reply["atoms"] = atoms_walked
	reply["clients"] = clients_walked
	reply["phases"] = phase_report()
	reply["stopped_in_phase"] = stopped_in_phase
	reply["last_type"] = isnull(last_type) ? null : "[last_type]"
	reply["skipped_deleted"] = skipped_deleted
	reply["slices"] = slices
	reply["overrun_ticks"] = overrun_ticks
	reply["max_slice_usage"] = max_slice_usage
	reply["max_slice_work"] = max_slice_work
	reply["top_by_lists"] = top_by_lists.Copy()
	reply["top_by_elements"] = top_by_elements.Copy()
	reply["top_age_seconds"] = ((finished_at || REALTIMEOFDAY) - top_at) / 10
	reply["file"] = (state == LIST_CENSUS_DONE || state == LIST_CENSUS_STOPPED) ? result_path : null
	return reply

/// Starts, stops or reports the list census: `listcensus=start` begins one in the background, `listcensus=stop` ends a running one at its next yield, `listcensus=status` returns its state and top owners.
/datum/world_topic_handler/listcensus
	topic_key = "listcensus"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/listcensus/execute(list/input, key_valid)
	switch(input[topic_key])
		if("start")
			return json_encode(start_census())
		if("stop")
			return json_encode(stop_census())
		if("status")
			return json_encode(GLOB.list_census ? GLOB.list_census.status() : list("state" = "none"))
	return json_encode(list("error" = "listcensus takes start, stop or status"))

/// Starts a census unless one is running or the round has ended. The previous result stays until the new one replaces it; a partial file a failed census left is deleted.
/datum/world_topic_handler/listcensus/proc/start_census()
	if(GLOB.list_census?.state == LIST_CENSUS_RUNNING)
		return list("error" = "a census is already running")
	if(SSticker?.current_state == GAME_STATE_FINISHED)
		return list("error" = "the round has ended")
	fdel("[LIST_CENSUS_FILE][LIST_CENSUS_PARTIAL_SUFFIX]")
	var/datum/list_census/census = new
	GLOB.list_census = census
	var/message = "World topic listcensus from [source_addr] started a list census."
	log_admin(message)
	message_admins(message)
	to_chat(world, span_boldannounceooc("Сервер собирает диагностику памяти — в ближайшие [LIST_CENSUS_ANNOUNCED_MINUTES] минут возможны небольшие лаги."))
	INVOKE_ASYNC(census, TYPE_PROC_REF(/datum/list_census, walk_world))
	return list("success" = TRUE, "file" = LIST_CENSUS_FILE)

/// Stops the running census at its next yield; it writes what it counted so far to its file.
/datum/world_topic_handler/listcensus/proc/stop_census()
	if(GLOB.list_census?.state != LIST_CENSUS_RUNNING)
		return list("error" = "no census is running")
	if(GLOB.list_census.stop_reason)
		return list("error" = "the census is already stopping")
	if(GLOB.list_census.phase == LIST_CENSUS_WRITING || GLOB.list_census.phase == LIST_CENSUS_FREEING)
		return list("error" = "the census is writing its result")
	GLOB.list_census.stop(LIST_CENSUS_TOPIC_STOP)
	var/message = "World topic listcensus from [source_addr] stopped the list census."
	log_admin(message)
	message_admins(message)
	return list("success" = TRUE, "file" = LIST_CENSUS_FILE)

#undef LIST_CENSUS_FILE
#undef LIST_CENSUS_PARTIAL_SUFFIX
#undef LIST_CENSUS_MAX_DURATION
#undef LIST_CENSUS_ANNOUNCED_MINUTES
#undef LIST_CENSUS_MAX_OVERRUN_TICKS
#undef LIST_CENSUS_OVERRUN_USAGE
#undef LIST_CENSUS_TICK_BUDGET
#undef LIST_CENSUS_SLICE_USAGE
#undef LIST_CENSUS_SLICE_MIN
#undef LIST_CENSUS_MAX_DEPTH
#undef LIST_CENSUS_TOP_OWNERS
#undef LIST_CENSUS_TOP_REFRESH
#undef LIST_CENSUS_BITMAP_SLOTS
#undef LIST_CENSUS_KEYS_PER_WRITE
#undef LIST_CENSUS_CHECK_EVERY
#undef LIST_CENSUS_FREE_CHUNK
#undef LIST_CENSUS_TOPIC_STOP
#undef LIST_CENSUS_ROUND_END_STOP
#undef LIST_CENSUS_LOWER_BOUND_NOTE
#undef LIST_CENSUS_SUMMARY_MOMENT
#undef LIST_CENSUS_HOLDER_UNKNOWN
#undef LIST_CENSUS_STEP
#undef LIST_CENSUS_RUNNING
#undef LIST_CENSUS_DONE
#undef LIST_CENSUS_STOPPED
#undef LIST_CENSUS_FAILED
#undef LIST_CENSUS_WRITING
#undef LIST_CENSUS_FREEING
