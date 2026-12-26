/// How many types, most failures first, [/datum/world_topic_handler/gcstats] lists.
#define GCSTATS_TOP_TYPES 50

/datum/world_topic_handler/gcstats
	topic_key = "gcstats"
	requires_commskey = TRUE
	requires_localhost = TRUE

/datum/world_topic_handler/gcstats/execute(list/input, key_valid)
	var/list/stats = list()
	var/list/queue_lengths = list()
	for(var/list/queue as anything in SSgarbage.queues)
		queue_lengths += length(queue)
	stats["queues"] = queue_lengths
	stats["totaldels"] = SSgarbage.totaldels
	stats["totalgcs"] = SSgarbage.totalgcs
	stats["delslasttick"] = SSgarbage.delslasttick
	stats["gcedlasttick"] = SSgarbage.gcedlasttick
	stats["failing_types"] = top_failing_types()

	#ifdef LIVE_REFERENCE_HUNT
	var/list/hunt = list()
	hunt["enabled"] = !!CONFIG_GET(flag/live_reference_hunt)
	hunt["max_hunted_types"] = SSgarbage.max_hunted_types
	hunt["max_client_checks"] = SSgarbage.max_client_checks
	hunt["hunted_types"] = length(SSgarbage.hunted_types)
	var/datum/hunted = SSgarbage.hunted_ref ? locate(SSgarbage.hunted_ref) : null
	hunt["searching"] = !!SSgarbage.hunted_ref
	hunt["searched_type"] = hunted ? "[hunted.type]" : null
	hunt["pending_hunts"] = length(SSgarbage.pending_hunts)
	hunt["last_hunt_end"] = SSgarbage.last_hunt_end
	stats["hunt"] = hunt
	#endif

	return json_encode(stats)

/// Returns up to [GCSTATS_TOP_TYPES] types that failed to garbage collect, most failures first, each as a list of counts.
/datum/world_topic_handler/gcstats/proc/top_failing_types()
	var/list/failed_items = list()
	for(var/path in SSgarbage.items)
		var/datum/qdel_item/item = SSgarbage.items[path]
		if(item.failures)
			failed_items += item
	sortTim(failed_items, GLOBAL_PROC_REF(cmp_qdel_item_failures))
	if(length(failed_items) > GCSTATS_TOP_TYPES)
		failed_items.Cut(GCSTATS_TOP_TYPES + 1)

	var/list/types = list()
	for(var/datum/qdel_item/item as anything in failed_items)
		var/list/entry = list()
		entry["type"] = item.name
		entry["failures"] = item.failures
		entry["qdels"] = item.qdels
		entry["hard_deletes"] = item.hard_deletes
		entry["hard_delete_time"] = item.hard_delete_time
		types += list(entry)
	return types

#undef GCSTATS_TOP_TYPES
