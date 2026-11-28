/proc/overmap_release_hull(mob/living/user, obj/overmap/entity/ship)
	if(QDELETED(user) || QDELETED(ship))
		return
	var/turf/spot = get_turf(user)
	if(is_hyperspace_turf(spot) && SSovermap.frame_owner(spot) == ship)
		ship.eject_to_bubble(user, spot)

/proc/overmap_grab_hull(mob/living/user, atom/clicked)
	if(!istype(user) || user.a_intent != INTENT_GRAB || IS_DEAD_OR_INCAP(user) || user.buckled || user.body_position == LYING_DOWN || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !isturf(user.loc) || !clicked)
		return FALSE
	var/turf/origin = user.loc
	var/datum/frame = SSovermap.frame_owner(origin)
	if(!frame)
		return FALSE
	var/turf/target = get_turf(clicked)
	var/obj/overmap/entity/ship = SSovermap.frame_owner(target)
	var/turf/destination
	var/turf/target_hull = target
	if(istype(ship) && ship.hull_turfs[target])
		if(ship.hull_turfs[origin] || fog_hides_from(user.client, target))
			return FALSE
		var/turf/contact = frame == ship ? target : SSovermap.mirror_turf(target, origin)
		if(!contact || get_dist(origin, contact) > 2)
			return FALSE
		if(user.get_active_hand())
			return contact.Adjacent(user) && !istype(user.get_active_hand(), /obj/item/overmap_hull_grip)
		destination = ship.grip_position(target, origin, frame)
	else if(isspaceturf(clicked) && !user.get_active_hand() && ship == frame && target.Adjacent(user))
		var/nearest = INFINITY
		for(var/obj/effect/abstract/hull_proxy_tile/tile in range(2, target))
			var/turf/source = tile.hull_turf
			if(!source)
				continue
			var/obj/overmap/entity/other = SSovermap.frame_owner(source)
			if(!istype(other) || other == frame || !other.hull_turfs[source])
				continue
			var/turf/projected = SSovermap.mirror_turf(source, origin)
			if(!projected || get_dist(projected, target) > 1 || fog_hides_from(user.client, source))
				continue
			var/distance = (projected.x - target.x) ** 2 + (projected.y - target.y) ** 2
			if(distance >= nearest)
				continue
			var/turf/anchor = other.grip_position(source, origin, frame)
			if(anchor)
				nearest = distance
				ship = other
				destination = anchor
				target_hull = source
	if(!destination)
		return FALSE
	var/obj/item/overmap_hull_grip/grip = new
	if(user.put_in_active_hand(grip))
		grip.hold(user, ship, target_hull, destination)
	else
		qdel(grip)
	return TRUE

/proc/overmap_hull_gripped(atom/movable/thing, obj/overmap/entity/ship)
	if(!ship.free_flight_view)
		return FALSE
	for(var/obj/item/overmap_hull_grip/grip as anything in SSovermap.hull_grips)
		if(grip.vessel == ship && grip.carrying && grip.carried_pull == thing && grip.loc == grip.holder)
			return TRUE
	var/mob/living/user = isliving(thing) ? thing : thing.pulledby
	if(!istype(user))
		return FALSE
	for(var/obj/item/overmap_hull_grip/grip in list(user.get_active_hand(), user.get_inactive_hand()))
		if(!QDELETED(grip) && grip.holder == user && grip.vessel == ship)
			return TRUE
	return FALSE

/proc/overmap_board_from_drag(mob/living/user, turf/target)
	if(!istype(user) || IS_DEAD_OR_INCAP(user) || user.buckled || !isturf(user.loc) || !target || target.is_blocked_turf(exclude_mobs = TRUE) || !target.Adjacent(user))
		return
	var/datum/source_frame = SSovermap.frame_owner(user.loc)
	var/datum/target_frame = SSovermap.frame_owner(target)
	if(!source_frame || !target_frame || SSovermap.frame_sector(source_frame) != SSovermap.frame_sector(target_frame))
		return
	if(!do_after(user, 1 SECONDS, target = target))
		return
	if(target.is_blocked_turf(exclude_mobs = TRUE) || !target.Adjacent(user))
		return
	for(var/obj/item/overmap_hull_grip/grip in list(user.get_active_hand(), user.get_inactive_hand()))
		grip.carrying = TRUE
	cross_frame_with_pull(user, target)
	for(var/obj/item/overmap_hull_grip/grip in list(user.get_active_hand(), user.get_inactive_hand()))
		qdel(grip)
