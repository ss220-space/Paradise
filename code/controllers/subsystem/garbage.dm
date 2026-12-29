/*!
## Debugging GC issues

In order to debug `qdel()` failures, there are several tools available.
To enable these tools, define `TESTING` in [_compile_options.dm].

First is a verb called "Find References", which lists **every** refererence to an object in the world. This allows you to track down any indirect or obfuscated references that you might have missed.

Complementing this is another verb, "qdel() then Find References".
This does exactly what you'd expect; it calls `qdel()` on the object and then it finds all references remaining.
This is great, because it means that `Destroy()` will have been called before it starts to find references,
so the only references you'll find will be the ones preventing the object from `qdel()`ing gracefully.

If you have a datum or something you are not destroying directly (say via the singulo),
the next tool is `QDEL_HINT_FINDREFERENCE`. You can return this in `Destroy()` (where you would normally `return ..()`),
to print a list of references once it enters the GC queue.

Finally is a verb, "Show qdel() Log", which shows the deletion log that the garbage subsystem keeps. This is helpful if you are having race conditions or need to review the order of deletions.

Note that for any of these tools to work `TESTING` must be defined.
By using these methods of finding references, you can make your life far, far easier when dealing with `qdel()` failures.
*/
#ifdef LIVE_REFERENCE_HUNT
/// How many types get a live reference search per round by default. 0: off until an admin raises max_hunted_types.
#define LIVE_HUNT_MAX_TYPES 0
/// A live search that has not ended by then is treated as dead, and the next one may start.
#define LIVE_HUNT_TIMEOUT (30 MINUTES)
/// References a pending failed object has that are not leaks: its hard delete queue entry and the local variable.
#define PENDING_REFS_WE_EXPECT 2
/// How many client var checks each type gets per round by default. 0: off until an admin raises max_client_checks.
#define LIVE_HUNT_MAX_CLIENT_CHECKS 0
#endif

SUBSYSTEM_DEF(garbage)
	name = "Garbage"
	priority = FIRE_PRIORITY_GARBAGE
	wait = 2 SECONDS
	ss_flags = SS_POST_FIRE_TIMING|SS_BACKGROUND|SS_NO_INIT
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY
	init_stage = INITSTAGE_FIRST

	//Stat tracking
	var/delslasttick = 0			// number of del()'s we've done this tick
	var/totaldels = 0

	var/highest_del_time = 0
	var/highest_del_tickusage = 0

	var/list/items = list()			// Holds our qdel_item statistics datums

	var/list/collection_timeout = list(GC_FILTER_QUEUE, GC_CHECK_QUEUE, GC_DEL_QUEUE) // deciseconds to wait before moving something up in the queue to the next level
	//var/list/collection_timeout = list(GC_FILTER_QUEUE, 100, GC_DEL_QUEUE) // deciseconds to wait before moving something up in the queue to the next level
	var/totalgcs = 0
	var/gcedlasttick = 0			// number of things that gc'ed last tick
	var/list/pass_counts
	var/list/fail_counts
	var/highest_del_ms = 0
	var/highest_del_type_string = ""

	//Queue
	var/list/queues

	#ifdef LIVE_REFERENCE_HUNT
	/// Types that had a live reference search this round.
	var/list/hunted_types = list()
	/// How many types get a live reference search per round. 0 turns the search off. Admins raise it through VV or the gchunt world topic.
	var/max_hunted_types = LIVE_HUNT_MAX_TYPES
	/// text_ref() of the failed object being searched for now, or null.
	var/hunted_ref
	/// REALTIMEOFDAY when the running search started.
	var/hunt_started_at = 0
	/// text_ref() of each object the hard delete queue keeps for a search, already counted in fail_counts as a hard delete failure, to its gc_destroyed.
	var/list/hunt_counted_refs = list()
	/// world.time when the last search ended. Two searches started in one tick would skip each other's datums.
	var/last_hunt_end = -1
	/// Types that failed while a search ran, in order, each to the text_ref() of its latest failed object.
	var/list/pending_hunts = list()
	/// Why the native scanner did not load, "" once it has loaded, or null before the first try.
	var/native_scanner_error
	/// Types that had a client var check this round, each to how many checks it had.
	var/list/client_checks = list()
	/// How many client var checks each type gets per round. 0 turns the check off. Admins raise it through VV or the gchunt world topic's clientchecks parameter.
	var/max_client_checks = LIVE_HUNT_MAX_CLIENT_CHECKS
	#endif

	#ifdef REFERENCE_TRACKING
	var/list/reference_find_on_fail = list()
	#ifdef REFERENCE_TRACKING_DEBUG
	//Should we save found refs. Used for game testing
	var/should_save_refs = FALSE
	#endif
	#endif

/datum/controller/subsystem/garbage/PreInit()
	InitQueues()

/datum/controller/subsystem/garbage/OnConfigLoad()
	collection_timeout[GC_QUEUE_HARDDELETE] = CONFIG_GET(number/hard_delete_wait) SECONDS

/datum/controller/subsystem/garbage/get_stat_details()
	var/list/msg = list()
	var/list/counts = list()
	for(var/list/L in queues)
		counts += length(L)
	msg += "Queue:[counts.Join(",")] | Del's:[delslasttick] | Soft:[gcedlasttick] |"
	msg += "GCR:"
	if(!(delslasttick + gcedlasttick))
		msg += "n/a|"
	else
		msg += "[round((gcedlasttick / (delslasttick + gcedlasttick)) * 100, 0.01)]% |"

	msg += "Total Dels:[totaldels] | Soft:[totalgcs] |"
	if(!(totaldels + totalgcs))
		msg += "n/a|"
	else
		msg += "TGCR:[round((totalgcs / (totaldels + totalgcs)) * 100, 0.01)]% |"
	msg += " Pass:[pass_counts.Join(",")]"
	msg += " | Fail:[fail_counts.Join(",")]"
	msg += "del's:[delslasttick] | Total del's:[totaldels]"
	return msg.Join("")

/datum/controller/subsystem/garbage/get_metrics()
	. = ..()
	var/list/custom_data = list()
	if((delslasttick + gcedlasttick) == 0) // Account for DIV0
		custom_data["gcr"] = 0
	else
		custom_data["gcr"] = (gcedlasttick / (delslasttick + gcedlasttick))
	custom_data["total_harddels"] = totaldels
	custom_data["total_softdels"] = totalgcs
	var/index = 0
	for(var/list/list in queues)
		index++
		custom_data["queue_[index]"] = length(list)

	.["custom"] = custom_data

/datum/controller/subsystem/garbage/Shutdown()
	//Adds the del() log to the qdel log file
	var/list/dellog = list()

	//sort by how long it's wasted hard deleting
	sortTim(items, GLOBAL_PROC_REF(cmp_qdel_item_time), associative = TRUE)
	for(var/path in items)
		var/datum/qdel_item/I = items[path]
		dellog += "Path: [path]"
		if(I.failures)
			dellog += "\tFailures: [I.failures]"
		dellog += "\tqdel() Count: [I.qdels]"
		dellog += "\tDestroy() Cost: [I.destroy_time]ms"
		if(I.hard_deletes)
			dellog += "\tTotal Hard Deletes [I.hard_deletes]"
			dellog += "\tTime Spent Hard Deleting: [I.hard_delete_time]ms"
			dellog += "\tHighest Time Spent Hard Deleting: [I.hard_delete_max]ms"
		if(I.slept_destroy)
			dellog += "\tSleeps: [I.slept_destroy]"
		if(I.no_respect_force)
			dellog += "\tIgnored force: [I.no_respect_force] times"
		if(I.no_hint)
			dellog += "\tNo hint: [I.no_hint] times"
		if(LAZYLEN(I.extra_details))
			dellog += "\tExtra Info: [I.extra_details.Join(" | ")]"
	log_qdel(dellog.Join("\n"))

/datum/controller/subsystem/garbage/fire()
	//the fact that this resets its processing each fire (rather then resume where it left off) is intentional.
	var/queue = GC_QUEUE_FILTER

	while(state == SS_RUNNING)
		switch(queue)
			if(GC_QUEUE_FILTER)
				HandleQueue(GC_QUEUE_FILTER)
				queue = GC_QUEUE_FILTER+1
			if(GC_QUEUE_CHECK)
				HandleQueue(GC_QUEUE_CHECK)
				queue = GC_QUEUE_CHECK+1
			if(GC_QUEUE_HARDDELETE)
				HandleQueue(GC_QUEUE_HARDDELETE)
				if(state == SS_PAUSED) //make us wait again before the next run.
					state = SS_RUNNING
				break

/datum/controller/subsystem/garbage/proc/InitQueues()
	if(isnull(queues)) // Only init the queues if they don't already exist, prevents overriding of recovered lists
		queues = new(GC_QUEUE_COUNT)
		pass_counts = new(GC_QUEUE_COUNT)
		fail_counts = new(GC_QUEUE_COUNT)
		for(var/i in 1 to GC_QUEUE_COUNT)
			queues[i] = list()
			pass_counts[i] = 0
			fail_counts[i] = 0

/datum/controller/subsystem/garbage/proc/HandleQueue(level = GC_QUEUE_FILTER)
	if(level == GC_QUEUE_FILTER)
		delslasttick = 0
		gcedlasttick = 0
	var/cut_off_time = world.time - collection_timeout[level] //ignore entries newer then this
	var/list/queue = queues[level]
	var/static/lastlevel
	var/static/count = 0
	if(count) //runtime last run before we could do this.
		var/c = count
		count = 0 //so if we runtime on the Cut, we don't try again.
		var/list/lastqueue = queues[lastlevel]
		lastqueue.Cut(1, c + 1)

	lastlevel = level

// 1 from the hard reference in the queue, and 1 from the variable used before this
#define REFS_WE_EXPECT 2

	//We do this rather then for(var/list/ref_info in queue) because that sort of for loop copies the whole list.
	//Normally this isn't expensive, but the gc queue can grow to 40k items, and that gets costly/causes overrun.
	for(var/i in 1 to length(queue))
		var/list/L = queue[i]
		if(length(L) < GC_QUEUE_ITEM_INDEX_COUNT)
			count++
			if(MC_TICK_CHECK)
				return
			continue

		var/queued_at_time = L[GC_QUEUE_ITEM_QUEUE_TIME]
		if(queued_at_time > cut_off_time)
			break // Everything else is newer, skip them
		count++

		var/datum/D = L[GC_QUEUE_ITEM_REF]

		// If that's all we've got, send er off
		if(refcount(D) == REFS_WE_EXPECT)
			++gcedlasttick
			++totalgcs
			pass_counts[level]++
			#ifdef LIVE_REFERENCE_HUNT
			if(level == GC_QUEUE_HARDDELETE && length(hunt_counted_refs))
				hunt_counted_refs -= text_ref(D)
			#endif
			#ifdef REFERENCE_TRACKING
			if(length(reference_find_on_fail))
				reference_find_on_fail -= text_ref(D) //It's deleted we don't care anymore.
			#endif
			if(MC_TICK_CHECK)
				return
			continue

		// Something's still referring to the qdel'd object.
		fail_counts[level]++

		#ifdef REFERENCE_TRACKING
		var/ref_searching = FALSE
		#endif

		switch(level)
			if(GC_QUEUE_CHECK)
				#ifdef REFERENCE_TRACKING
				// Decides how many refs to look for(potentially)
				// Based off the remaining and the ones we can account for
				var/remaining_refs = refcount(D) - REFS_WE_EXPECT
				if(reference_find_on_fail[text_ref(D)])
					INVOKE_ASYNC(D, TYPE_PROC_REF(/datum,find_references), remaining_refs)
					ref_searching = TRUE
				#ifdef GC_FAILURE_HARD_LOOKUP
				else
					INVOKE_ASYNC(D, TYPE_PROC_REF(/datum,find_references), remaining_refs)
					ref_searching = TRUE
				#endif
				if(length(reference_find_on_fail))
					reference_find_on_fail -= text_ref(D)
				#ifdef LIVE_REFERENCE_HUNT
				if(!ref_searching)
					try_hunt_references(D, remaining_refs)
				try_client_check(D, GLOB.clients)
				#endif
				#endif
				var/type = D.type
				var/datum/qdel_item/I = items[type]

				var/message = "## TESTING: GC: -- [text_ref(D)] | [type] was unable to be GC'd --"
				message = "[message] (ref count of [refcount(D)])"
				log_qdel(message)

				var/detail = D.dump_harddel_info()
				if(detail)
					LAZYADD(I.extra_details, detail)

				#ifdef TESTING
				for(var/c in GLOB.admins) //Using testing() here would fill the logs with ADMIN_VV garbage
					var/client/admin = c
					if(!check_rights_for(admin, R_ADMIN))
						continue
					to_chat(admin, "## TESTING: GC: -- [ADMIN_VV(D, "VV")] | [type] was unable to be GC'd --", confidential = TRUE)
				#endif
				I.failures++

				if(I.qdel_flags & QDEL_ITEM_SUSPENDED_FOR_LAG)
					#ifdef REFERENCE_TRACKING
					if(ref_searching)
						return //ref searching intentionally cancels all further fires while running so things that hold references don't end up getting deleted, so we want to return here instead of continue
					#endif
					continue
			if(GC_QUEUE_HARDDELETE)
				#ifdef LIVE_REFERENCE_HUNT
				if(hunted_ref || length(hunt_counted_refs))
					var/queued_ref = text_ref(D)
					// One failure per object: a search re-queues it every hard_delete_wait for up to LIVE_HUNT_TIMEOUT, and its last pass comes after the search ended. The gc_destroyed match skips a ref reused by another object.
					if(!isnull(hunt_counted_refs[queued_ref]) && hunt_counted_refs[queued_ref] == D.gc_destroyed)
						fail_counts[level]--
					if(hunted_ref == queued_ref)
						// Kept in the queue: a search that dies without ending never hands the object back, and only this queue deletes it.
						if(REALTIMEOFDAY < hunt_started_at + LIVE_HUNT_TIMEOUT)
							hunt_counted_refs[queued_ref] = D.gc_destroyed
							Queue(D, GC_QUEUE_HARDDELETE)
							continue
						INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(log_gc), "## REF SEARCH Live search for [hunted_ref] did not end within [DisplayTimeText(LIVE_HUNT_TIMEOUT)], hard deleting its object.")
						hunted_ref = null
						// Nothing else starts the pending types if the timed-out search never returns.
						addtimer(CALLBACK(src, PROC_REF(hunt_next_pending)), world.tick_lag)
					hunt_counted_refs -= queued_ref
				#endif
				HardDelete(D)
				if(MC_TICK_CHECK)
					return
				continue

		Queue(D, level+1)

		#ifdef REFERENCE_TRACKING
		if(ref_searching)
			return
		#endif

		if(MC_TICK_CHECK)
			return
	if(count)
		queue.Cut(1,count+1)
		count = 0

#undef REFS_WE_EXPECT

#ifdef LIVE_REFERENCE_HUNT
/// Starts a reference search for `failed` unless the hunt is off in the config, one is running or its type was searched this round.
/datum/controller/subsystem/garbage/proc/try_hunt_references(datum/failed, refs_to_find)
	if(!CONFIG_GET(flag/live_reference_hunt))
		return
	if(hunted_types[failed.type] || length(hunted_types) >= max_hunted_types)
		return
	if(world.time <= last_hunt_end)
		pending_hunts[failed.type] = text_ref(failed)
		return
	if(hunted_ref)
		if(REALTIMEOFDAY < hunt_started_at + LIVE_HUNT_TIMEOUT)
			pending_hunts[failed.type] = text_ref(failed)
			return
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(log_gc), "## REF SEARCH Live search for [hunted_ref] did not end within [DisplayTimeText(LIVE_HUNT_TIMEOUT)], starting the next one.")
	hunted_types[failed.type] = TRUE
	pending_hunts -= failed.type
	hunted_ref = text_ref(failed)
	hunt_started_at = REALTIMEOFDAY
	INVOKE_ASYNC(src, PROC_REF(hunt_references), failed, refs_to_find)

/// Logs what still holds `failed` to gc_debug.log, then lets the next search start. The slow DM search runs only if the native scan could not.
/datum/controller/subsystem/garbage/proc/hunt_references(datum/failed, refs_to_find)
	var/search_ref = text_ref(failed)
	var/failed_type = failed.type
	var/started_at = REALTIMEOFDAY
	failed.references_to_clear = refs_to_find
	var/scanned_natively = native_search(failed, refs_to_find)
	if(!scanned_natively)
		failed._search_references()
	// Past the timeout the hard delete queue deletes the object, which ends its search and nulls `failed` here.
	if(isnull(failed))
		log_reftracker("Live search for [failed_type] [search_ref] ended after [DisplayTimeText(REALTIMEOFDAY - started_at)]: its object was hard deleted first.")
	else if(!scanned_natively)
		log_reftracker("Live search for [failed_type] [search_ref] took [DisplayTimeText(REALTIMEOFDAY - started_at)], [failed.references_to_clear] of [refs_to_find] references not found.")
	last_hunt_end = world.time
	if(hunted_ref && hunted_ref != search_ref)
		return
	hunted_ref = null
	// On a later tick: hunt_next_pending() starts nothing in the tick a search ended.
	addtimer(CALLBACK(src, PROC_REF(hunt_next_pending)), world.tick_lag)

/// Starts a search for the oldest type in pending_hunts whose failed object still waits for its hard delete.
/datum/controller/subsystem/garbage/proc/hunt_next_pending()
	while(length(pending_hunts) && !hunted_ref)
		if(world.time <= last_hunt_end)
			return
		var/path = pending_hunts[1]
		var/ref = pending_hunts[path]
		pending_hunts.Cut(1, 2)
		var/datum/failed = locate(ref)
		if(failed?.type != path || !failed.gc_destroyed)
			continue
		try_hunt_references(failed, refcount(failed) - PENDING_REFS_WE_EXPECT)

/// Starts a check of the vars of `holders` for `failed` unless the hunt is off in the config or its type had max_client_checks this round. Returns TRUE if it started.
/datum/controller/subsystem/garbage/proc/try_client_check(datum/failed, list/holders)
	if(!CONFIG_GET(flag/live_reference_hunt))
		return FALSE
	if(client_checks[failed.type] >= max_client_checks)
		return FALSE
	client_checks[failed.type]++
	INVOKE_ASYNC(src, PROC_REF(client_check), failed.type, text_ref(failed), failed.gc_destroyed, holders.Copy())
	return TRUE

/**
 * Checks each of `holders` for vars that hold the failed object, then logs the result to gc_debug.log.
 *
 * Holds the object only within one holder's scan, so the check adds no reference across ticks.
 * Stops when the object at `ref` is no longer the one of type `path` queued at `destroyed_at`.
 * Returns the log lines.
 */
/datum/controller/subsystem/garbage/proc/client_check(path, ref, destroyed_at, list/holders)
	var/list/hits = list()
	var/checked = 0
	for(var/holder in holders)
		// Before the scan, so a check started or resumed over the tick budget scans nothing in that tick.
		CHECK_TICK
		if(isnull(holder))
			continue
		var/datum/failed = locate(ref)
		if(failed?.type != path || failed.gc_destroyed != destroyed_at)
			hits = null
			break
		hits += scan_holder(holder, failed)
		failed = null
		checked++
	var/list/lines = client_check_lines(path, hits, checked)
	#ifdef REFERENCE_TRACKING
	for(var/line in lines)
		log_gc(line)
	#endif
	return lines

/// The gc_debug.log lines of one client check: one per hit, or why there is none. Type paths, var names and counts only.
/datum/controller/subsystem/garbage/proc/client_check_lines(path, list/hits, checked)
	if(isnull(hits))
		return list("## CLIENT CHECK [path] was deleted before the check ended")
	if(!length(hits))
		return list("## CLIENT CHECK No client var holds [path], [checked] clients checked (as a var's value, a list var's key, its assoc value or a key of a list in its assoc value)")
	. = list()
	for(var/list/hit as anything in hits)
		. += "## CLIENT CHECK Found [path] in [hit[1]] [hit[2]] var ([hit[3]])"

/**
 * Lists the vars of `holder` that hold `failed`, each as list(holder type, var name, kind).
 *
 * Kind is "direct" for the var's value, "list" for a key of a list var, "assoc" for a value of a list var,
 * "nested" for a key of a list that is a value of a list var. Lists deeper than that are not looked at.
 */
/datum/controller/subsystem/garbage/proc/scan_holder(datum/holder, datum/failed)
	/// Built-in list vars that hold no associated values.
	var/static/list/plain_lists = list("contents", "images", "locs", "overlays", "screen", "underlays", "verbs", "vis_contents", "vis_locs")
	. = list()
	var/list/holder_vars = holder.vars
	for(var/var_name in holder_vars)
		if(var_name == "vars")
			continue
		var/value = holder_vars[var_name]
		if(value == failed)
			. += list(list(holder.type, var_name, "direct"))
			continue
		if(!islist(value))
			continue
		var/list/held = value
		if(failed in held)
			. += list(list(holder.type, var_name, "list"))
		if(var_name in plain_lists)
			continue
		try
			for(var/key in held)
				// held[number] reads by position and can runtime.
				if(isnum(key))
					continue
				var/assoc = held[key]
				if(assoc == failed)
					. += list(list(holder.type, var_name, "assoc"))
					break
				if(islist(assoc) && (failed in assoc))
					. += list(list(holder.type, var_name, "nested"))
					break
		catch
			continue
#endif

/datum/controller/subsystem/garbage/proc/Queue(datum/D, level = GC_QUEUE_FILTER)
	if(isnull(D))
		return
	if(level > GC_QUEUE_COUNT)
		HardDelete(D)
		return
	var/queue_time = world.time

	if(D.gc_destroyed <= 0)
		D.gc_destroyed = queue_time

	var/list/queue = queues[level]
	queue[++queue.len] = list(queue_time, D, D.gc_destroyed) // not += for byond reasons

/**
 * Takes `thing` off every screen it is still on. `del` would do that too, but with no list change that DM code can see.
 *
 * Returns how many of `clients` had it on their screen.
 */
/datum/controller/subsystem/garbage/proc/remove_from_screens(atom/movable/thing, list/clients = GLOB.clients)
	. = 0
	for(var/client/player as anything in clients)
		if(!(thing in player?.screen))
			continue
		player.screen -= thing
		.++

//this is mainly to separate things profile wise.
/datum/controller/subsystem/garbage/proc/HardDelete(datum/D, log_harddel = TRUE)
	++delslasttick
	++totaldels
	var/type = D.type
	var/refID = text_ref(D)
	var/datum/qdel_item/type_info = items[type]
	var/detail = D.dump_harddel_info()
	if(detail)
		LAZYADD(type_info.extra_details, detail)

	var/tick_usage = TICK_USAGE
	var/screens_left = ismovable(D) ? remove_from_screens(D) : 0
	del(D)
	tick_usage = TICK_USAGE_TO_MS(tick_usage)

	if(screens_left)
		LAZYOR(type_info.extra_details, "Was still on the screen of [screens_left] client\s")

	type_info.hard_deletes++
	type_info.hard_delete_time += tick_usage
	if(tick_usage > type_info.hard_delete_max)
		type_info.hard_delete_max = tick_usage

	if(tick_usage > highest_del_ms)
		highest_del_ms = tick_usage
		highest_del_type_string = "[type]"

	var/time = MS2DS(tick_usage)

	if(time > 0.1 SECONDS)
		postpone(time)

	var/threshold = 0
	//Issue with global config not loading can happen when hard deletions happening before config loading
	if(global.config)
		threshold = CONFIG_GET(number/hard_deletes_overrun_threshold)
	if(log_harddel)
		log_qdel("WARNING: [type]([refID]) was harddeleted")
	if(threshold && (time > threshold SECONDS))
		if(!(type_info.qdel_flags & QDEL_ITEM_ADMINS_WARNED))
			log_qdel("Error: [type]([refID]) took longer than [threshold] seconds to delete (took [round(time/10, 0.1)] seconds to delete)")
			message_admins("Error: [type]([refID]) took longer than [threshold] seconds to delete (took [round(time/10, 0.1)] seconds to delete).")
			type_info.qdel_flags |= QDEL_ITEM_ADMINS_WARNED
		type_info.hard_deletes_over_threshold++
		var/overrun_limit = CONFIG_GET(number/hard_deletes_overrun_limit)
		if(overrun_limit && type_info.hard_deletes_over_threshold >= overrun_limit)
			type_info.qdel_flags |= QDEL_ITEM_SUSPENDED_FOR_LAG

/datum/controller/subsystem/garbage/Recover()
	InitQueues() //We first need to create the queues before recovering data
	OnConfigLoad()
	if(istype(SSgarbage.queues))
		for(var/i in 1 to length(SSgarbage.queues))
			queues[i] |= SSgarbage.queues[i]

/datum/qdel_item
	var/name = ""
	var/qdels = 0			//Total number of times it's passed thru qdel.
	var/destroy_time = 0	//Total amount of milliseconds spent processing this type's Destroy()
	var/failures = 0		//Times it was queued for soft deletion but failed to soft delete.
	var/hard_deletes = 0	//Different from failures because it also includes QDEL_HINT_HARDDEL deletions
	var/hard_delete_time = 0//Total amount of milliseconds spent hard deleting this type.
	var/hard_delete_max = 0 //!Highest time spent hard_deleting this in ms.
	var/hard_deletes_over_threshold = 0 //!Number of times hard deletes took longer than the configured threshold
	var/no_respect_force = 0//Number of times it's not respected force=TRUE
	var/no_hint = 0			//Number of times it's not even bother to give a qdel hint
	var/slept_destroy = 0	//Number of times it's slept in its destroy
	var/qdel_flags = 0 //!Flags related to this type's trip through qdel.
	var/list/extra_details //!Lazylist of string metadata about the deleted objects

/datum/qdel_item/New(mytype)
	name = "[mytype]"

#ifdef REFERENCE_TRACKING
/proc/qdel_and_find_ref_if_fail(datum/thing_to_del, force = FALSE)
	thing_to_del.qdel_and_find_ref_if_fail(thing_to_del, force)

/datum/proc/qdel_and_find_ref_if_fail(datum/thing_to_del, force = FALSE)
	SSgarbage.reference_find_on_fail["\ref[thing_to_del]"] = TRUE
	qdel(thing_to_del, force)

#endif

/// Should be treated as a replacement for the 'del' keyword.
/// Datums passed to this will be given a chance to clean up references to allow the GC to collect them.
/proc/qdel(datum/to_delete, force = FALSE)
	if(!istype(to_delete))
		if(isnull(to_delete))
			return
		else if(islist(to_delete))
			stack_trace("Lists should not be directly passed to qdel! You likely want either LAZYCLEARLIST(list), QDEL_LIST(list), QDEL_LIST_ASSOC(list), or QDEL_LIST_ASSOC_VAL(list)")
		else if(to_delete != world)
			stack_trace("Tried to qdel possibly invalid value: [to_delete]")
		del(to_delete)
		return

	var/datum/qdel_item/trash = SSgarbage.items[to_delete.type]
	if(isnull(trash))
		trash = SSgarbage.items[to_delete.type] = new /datum/qdel_item(to_delete.type)
	trash.qdels++

	if(!isnull(to_delete.gc_destroyed))
		if(to_delete.gc_destroyed == GC_CURRENTLY_BEING_QDELETED)
			CRASH("[to_delete.type] destroy proc was called multiple times, likely due to a qdel loop in the Destroy logic")
		return

	// A datum whose can_vv_delete() is FALSE refuses an admin proc call's delete in its Destroy() with QDEL_HINT_LETMELIVE,
	// which a forced delete ignores; procs an admin can call, such as SSmapping.safety_clear_transit_dock(), force-delete
	// their arguments.
	if(force && !to_delete.can_vv_delete() && refuse_admin_proccall_delete(to_delete))
		return

	if(SEND_SIGNAL(to_delete, COMSIG_PREQDELETED, force)) // Give the components a chance to prevent their parent from being deleted
		return

	to_delete.gc_destroyed = GC_CURRENTLY_BEING_QDELETED
	var/start_time = world.time
	var/start_tick = world.tick_usage
	SEND_SIGNAL(to_delete, COMSIG_QDELETING, force) // Let the (remaining) components know about the result of Destroy
	var/hint = to_delete.Destroy(force) // Let our friend know they're about to get fucked up.

	if(world.time != start_time)
		trash.slept_destroy++
		log_qdel("WARNING:[to_delete.type] has sleep in Destroy")
	else
		trash.destroy_time += TICK_USAGE_TO_MS(start_tick)

	if(isnull(to_delete))
		return

	switch(hint)
		if(QDEL_HINT_QUEUE) //qdel should queue the object for deletion.
			SSgarbage.Queue(to_delete)
		if(QDEL_HINT_IWILLGC)
			to_delete.gc_destroyed = world.time
			//SSdemo.mark_destroyed(to_delete)
			return
		if(QDEL_HINT_LETMELIVE) //qdel should let the object live after calling destory.
			if(!force)
				to_delete.gc_destroyed = null //clear the gc variable (important!)
				return
			// Returning LETMELIVE after being told to force destroy
			// indicates the objects Destroy() does not respect force
			#ifdef TESTING
			if(!trash.no_respect_force)
				testing("WARNING: [to_delete.type] has been force deleted, but is \
					returning an immortal QDEL_HINT, indicating it does \
					not respect the force flag for qdel(). It has been \
					placed in the queue, further instances of this type \
					will also be queued.")
			#endif
			trash.no_respect_force++

			SSgarbage.Queue(to_delete)
		if(QDEL_HINT_HARDDEL) //qdel should assume this object won't gc, and queue a hard delete
			SSgarbage.Queue(to_delete, GC_QUEUE_HARDDELETE)
			//SSdemo.mark_destroyed(to_delete)
		if(QDEL_HINT_HARDDEL_NOW) //qdel should assume this object won't gc, and hard del it post haste.
			SSgarbage.HardDelete(to_delete, FALSE)
			//SSdemo.mark_destroyed(to_delete)
		#ifdef REFERENCE_TRACKING
		if(QDEL_HINT_FINDREFERENCE) //qdel will, if REFERENCE_TRACKING is enabled, display all references to this object, then queue the object for deletion.
			SSgarbage.Queue(to_delete)
			INVOKE_ASYNC(to_delete, TYPE_PROC_REF(/datum, find_references))
		if(QDEL_HINT_IFFAIL_FINDREFERENCE) //qdel will, if REFERENCE_TRACKING is enabled and the object fails to collect, display all references to this object.
			SSgarbage.Queue(to_delete)
			SSgarbage.reference_find_on_fail[text_ref(to_delete)] = TRUE
		#endif
		else
			#ifdef TESTING
			if(!trash.no_hint)
				testing("WARNING: [to_delete.type] is not returning a qdel hint. It is being placed in the queue. Further instances of this type will also be queued.")
			#endif
			log_qdel("WARNING:[to_delete.type] is not returning a qdel hint. It is being placed in the queue. Further instances of this type will also be queued.")
			trash.no_hint++
			SSgarbage.Queue(to_delete)

	//if(to_delete)
	//	SSdemo.mark_destroyed(to_delete)

#ifdef LIVE_REFERENCE_HUNT
#undef LIVE_HUNT_MAX_TYPES
#undef LIVE_HUNT_TIMEOUT
#undef PENDING_REFS_WE_EXPECT
#undef LIVE_HUNT_MAX_CLIENT_CHECKS
#endif
