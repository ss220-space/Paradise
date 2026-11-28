/obj/item/overmap_hull_grip
	name = "захват обшивки"
	desc = "Вы держитесь за обшивку."
	icon = 'icons/mob/screen_gen.dmi'
	icon_state = "grab_passive"
	layer = ABOVE_HUD_LAYER
	plane = ABOVE_HUD_PLANE
	item_flags = DROPDEL|ABSTRACT|NOBLUDGEON
	w_class = WEIGHT_CLASS_HUGE
	var/mob/living/holder
	var/obj/overmap/entity/vessel
	var/anchor_x
	var/anchor_y
	var/carrying = FALSE
	var/atom/movable/carried_pull
	var/turf/gripped_turf

/obj/item/overmap_hull_grip/Destroy()
	SSovermap.hull_grips -= src
	if(holder)
		UnregisterSignal(holder, list(COMSIG_MOB_CLIENT_PRE_MOVE, COMSIG_LIVING_RESTING, COMSIG_LIVING_SET_BODY_POSITION, COMSIG_MOVABLE_MOVED))
		var/turf/spot = get_turf(holder)
		if(vessel && is_hyperspace_turf(spot) && SSovermap.frame_owner(spot) == vessel)
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(overmap_release_hull), holder, vessel), 0)
	holder = null
	vessel = null
	return ..()

/obj/item/overmap_hull_grip/attack_self(mob/user)
	qdel(src)

/obj/item/overmap_hull_grip/proc/release()
	SIGNAL_HANDLER
	qdel(src)

/obj/item/overmap_hull_grip/proc/on_moved()
	SIGNAL_HANDLER
	if(!carrying)
		qdel(src)

/obj/overmap/entity/proc/grip_position(turf/contact, turf/origin, datum/frame)
	var/turf/destination
	var/nearest = INFINITY
	for(var/direction in GLOB.alldirs)
		var/turf/candidate = get_step(contact, direction)
		if(!candidate || hull_turfs[candidate] || SSovermap.frame_owner(candidate) != src || candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		if(ISDIAGONALDIR(direction) && !contact.Adjacent(candidate))
			continue
		var/turf/projected = frame == src ? candidate : SSovermap.mirror_turf(candidate, origin)
		if(!projected || !projected.Adjacent(origin) || (projected != origin && projected.is_blocked_turf(exclude_mobs = TRUE)))
			continue
		var/distance = (projected.x - origin.x) ** 2 + (projected.y - origin.y) ** 2
		if(distance < nearest)
			destination = candidate
			nearest = distance
	return destination

/obj/item/overmap_hull_grip/proc/hold(mob/living/user, obj/overmap/entity/ship, turf/contact, turf/destination)
	holder = user
	vessel = ship
	gripped_turf = contact
	anchor_x = destination.x
	anchor_y = destination.y
	SEND_SIGNAL(user, COMSIG_MOVABLE_NEWTONIAN_MOVE, NONE, 0)
	SSovermap.hull_grips += src
	carried_pull = user.pulling
	carrying = TRUE
	cross_frame_with_pull(user, destination)
	carrying = FALSE
	carried_pull = null
	RegisterSignal(user, COMSIG_MOB_CLIENT_PRE_MOVE, PROC_REF(release))
	RegisterSignal(user, COMSIG_LIVING_RESTING, PROC_REF(release))
	RegisterSignal(user, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(release))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	playsound(user, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	return TRUE

/obj/item/overmap_hull_grip/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(user != holder || IS_DEAD_OR_INCAP(holder))
		return
	var/obj/effect/abstract/hull_proxy_tile/proxy = target
	var/turf/spot = istype(proxy) ? proxy.source_turf() : get_turf(target)
	if(!spot || SSovermap.frame_owner(spot) != vessel || fog_hides_from(holder.client, spot))
		return
	if(vessel.hull_area_turfs[spot] && !spot.is_blocked_turf(exclude_mobs = TRUE))
		if(!spot.Adjacent(holder))
			return
		carried_pull = holder.pulling
		carrying = TRUE
		cross_frame_with_pull(holder, spot)
		carrying = FALSE
		carried_pull = null
		qdel(src)
		return
	if(!vessel.hull_turfs[spot] || !gripped_turf || get_dist(gripped_turf, spot) > 1)
		return
	var/turf/destination = vessel.grip_position(spot, get_turf(holder), vessel)
	if(!destination)
		return
	carried_pull = holder.pulling
	carrying = TRUE
	cross_frame_with_pull(holder, destination)
	carrying = FALSE
	carried_pull = null
	anchor_x = destination.x
	anchor_y = destination.y
	gripped_turf = spot
	playsound(holder, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)

/obj/item/overmap_hull_grip/proc/carry()
	if(QDELETED(holder) || QDELETED(vessel) || loc != holder || IS_DEAD_OR_INCAP(holder) || holder.body_position == LYING_DOWN || !vessel.free_flight_view)
		qdel(src)
		return
	var/datum/frame = SSovermap.frame_owner(get_turf(holder))
	if(!frame || SSovermap.frame_sector(frame) != vessel.sector)
		qdel(src)
		return
	if(frame == vessel)
		return
	var/list/point_world = vessel.hull_to_world(anchor_x, anchor_y)
	var/turf/target = SSovermap.world_to_frame(frame, point_world[1], point_world[2])
	if(!target || target.is_blocked_turf(exclude_mobs = TRUE))
		qdel(src)
		return
	carrying = TRUE
	cross_frame_with_pull(holder, target)
	carrying = FALSE
