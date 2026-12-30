/// Z-levels with test instances that should not be shown in the critical items list.
GLOBAL_LIST_INIT(antagonist_critical_item_ignored_z, list(1, 2))

/**
 * Returns tracked critical items together with their resolved owners.
 *
 * Arguments:
 * * antagonists - Prepared antagonist data keyed by mind UID. When given, a living carrier is used as a fallback owner only if that carrier is present in the list.
 *
 * Returns a list of entries with `item`, `owner` and `fallback_type` keys.
 */
/proc/get_tracked_critical_items(list/antagonists)
	var/list/entries = list()
	var/list/seen_uids = list()
	var/static/list/uplink_fallbacks = alist(
		UPLINK_TYPE_TRAITOR = /datum/antagonist/traitor,
		UPLINK_TYPE_NUCLEAR = /datum/antagonist/nuclear_operative,
	)

	for(var/obj/item/uplink/uplink as anything in GLOB.world_uplinks)
		if(QDELETED(uplink))
			continue
		var/atom/host = isitem(uplink.loc) ? uplink.loc : uplink
		if(QDELETED(host))
			continue
		var/uid = host.UID()
		if(seen_uids[uid])
			continue
		seen_uids[uid] = TRUE
		entries += list(list(
			"item" = host,
			"owner" = get_critical_uplink_owner(host, uplink, antagonists),
			"fallback_type" = uplink_fallbacks[uplink.uplink_type],
		))

	for(var/atom/item as anything in GLOB.antagonist_critical_items)
		if(QDELETED(item))
			continue
		var/uid = item.UID()
		if(seen_uids[uid])
			continue
		seen_uids[uid] = TRUE
		entries += list(list(
			"item" = item,
			"owner" = get_critical_item_owner(item, antagonists),
			"fallback_type" = GLOB.antagonist_critical_item_fallback_types[item],
		))
	return entries

/**
 * Resolves the mind an uplink was issued to, falling back to its hidden traitor datum or its carrier.
 *
 * Arguments:
 * * host - Item holding the uplink.
 * * uplink - Uplink being resolved.
 * * antagonists - Prepared antagonist data keyed by mind UID, used to validate the carrier fallback.
 *
 * Returns the owning mind, or null if none is found.
 */
/proc/get_critical_uplink_owner(atom/host, obj/item/uplink/uplink, list/antagonists)
	var/datum/mind/owner = uplink.issued_mind_ref?.resolve()
	if(owner)
		return owner
	if(istype(uplink, /obj/item/uplink/hidden))
		var/obj/item/uplink/hidden/hidden_uplink = uplink
		if(hidden_uplink.traitor?.owner)
			return hidden_uplink.traitor.owner
	return get_critical_item_carrier_owner(host, antagonists)

/**
 * Resolves the mind a registered critical item belongs to.
 *
 * Arguments:
 * * item - Critical item from `GLOB.antagonist_critical_items`.
 * * antagonists - Prepared antagonist data keyed by mind UID, used to validate the carrier fallback.
 *
 * Returns the owning mind, or null if none is found.
 */
/proc/get_critical_item_owner(atom/item, list/antagonists)
	var/datum/weakref/owner_ref = GLOB.antagonist_critical_items[item]
	var/datum/mind/owner = owner_ref?.resolve()
	if(!owner && istype(item, /obj/item/contractor_uplink))
		var/obj/item/contractor_uplink/contractor_uplink = item
		owner = contractor_uplink.hub?.owner
	if(!owner)
		owner = get_critical_item_carrier_owner(item, antagonists)
	return owner

/**
 * Returns the mind of the living mob carrying an item, if that mind is listed among the antagonists.
 *
 * Arguments:
 * * target - Item whose carrier is checked.
 * * antagonists - Prepared antagonist data keyed by mind UID.
 */
/proc/get_critical_item_carrier_owner(atom/target, list/antagonists)
	var/mob/living/carrier = get(target, /mob/living)
	var/datum/mind/carrier_mind = carrier?.mind
	if(!carrier_mind || !length(antagonists) || !antagonists[carrier_mind.UID()])
		return null
	return carrier_mind

/**
 * Turns a fallback type into a display name: text is returned as is, an antagonist type path yields its initial name.
 *
 * Arguments:
 * * fallback_type - Text, antagonist type path, or null.
 *
 * Returns the display name, or "—" when no fallback is available.
 */
/proc/get_critical_item_fallback_name(fallback_type)
	if(!fallback_type)
		return "—"
	if(istext(fallback_type))
		return fallback_type
	if(ispath(fallback_type, /datum/antagonist))
		var/datum/antagonist/antag_type = fallback_type
		return initial(antag_type.name)
	return "—"

/**
 * Returns the critical items owned by one mind in the shape used by the mind panel.
 *
 * Arguments:
 * * mind - Mind whose critical items are requested.
 *
 * Returns a list of entries with `name`, `uid` and `admin_z` keys.
 */
/proc/get_mind_critical_items(datum/mind/mind)
	if(!mind)
		return list()
	var/list/antagonists = list()
	if(mind.special_role || length(mind.antag_datums))
		antagonists[mind.UID()] = TRUE
	var/list/items = list()
	for(var/list/entry as anything in get_tracked_critical_items(antagonists))
		if(entry["owner"] != mind)
			continue
		var/atom/item = entry["item"]
		var/turf/turf = get_turf(item)
		if(turf && (turf.z in GLOB.antagonist_critical_item_ignored_z))
			continue
		items += list(list(
			"name" = item.name ? item.name : item.declent_ru(NOMINATIVE),
			"uid" = item.UID(),
			"admin_z" = !turf || is_admin_level(turf.z),
		))
	return items

/**
 * Checks whether a critical item still belongs to the given mind.
 *
 * Arguments:
 * * item - Item referenced by a mind panel action.
 * * mind - Mind the panel is open for.
 */
/proc/is_mind_critical_item(atom/item, datum/mind/mind)
	if(!item || !mind)
		return FALSE
	for(var/list/item_data as anything in get_mind_critical_items(mind))
		if(item_data["uid"] == item.UID())
			return TRUE
	return FALSE
