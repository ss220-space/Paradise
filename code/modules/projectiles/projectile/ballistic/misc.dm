// MARK: Magnetic spear
/obj/projectile/bullet/reusable/magspear
	name = "magnetic spear"
	desc = "БЕЛЫЙ КИТ, СВЯТОЙ ГРААЛЬ!"
	damage = 30 //takes 3 spears to kill a mega carp, one to kill a normal carp
	hitsound = 'sound/weapons/pierce.ogg'
	icon_state = "magspear"
	ammo_type = /obj/item/ammo_casing/caseless/magspear

/obj/projectile/bullet/reusable/magspear/get_ru_names()
	return alist(
		NOMINATIVE = "магнитное копье",
		GENITIVE = "магнитного копья",
		DATIVE = "магнитному копью",
		ACCUSATIVE = "магнитное копье",
		INSTRUMENTAL = "магнитным копьем",
		PREPOSITIONAL = "магнитном копье",
	)

// MARK: Gauss rifle
/obj/projectile/bullet/gauss
	name = "metal ball"
	icon_state = "gauss"
	speed = 0.4
	damage = 25
	armour_penetration = 5
	ricochet_chance = 25
	/// Minimum delay between tracer segments, in deciseconds.
	var/trail_delay = 0.5 DECISECONDS
	/// Precise trajectory point where the previous tracer segment ended.
	var/datum/point_precise/last_trail_point
	/// Cooldown for spawning the next tracer segment.
	COOLDOWN_DECLARE(gauss_trail_cooldown)

/obj/projectile/bullet/gauss/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(!has_been_fired || paused || QDELETED(src) || !trajectory || !COOLDOWN_FINISHED(src, gauss_trail_cooldown))
		return

	var/datum/point_precise/current_point = trajectory.copy_to()
	if(!current_point)
		return

	COOLDOWN_START(src, gauss_trail_cooldown, trail_delay)

	// Do not draw the tracer at the shooter's tile: start from the first
	// trajectory point the projectile reaches after leaving the muzzle.
	if(!last_trail_point)
		last_trail_point = current_point
		return
	if(last_trail_point.z != current_point.z)
		last_trail_point = current_point
		return

	spawn_gauss_beam(last_trail_point, current_point)
	last_trail_point = current_point

/obj/projectile/bullet/gauss/set_angle(new_angle)
	. = ..()
	// A ricochet or homing turn must not draw a tracer across the corner.
	if(!has_been_fired || !trajectory)
		return
	var/datum/point_precise/turn_point = trajectory.copy_to()
	if(!turn_point)
		return
	if(last_trail_point && last_trail_point.z == turn_point.z)
		spawn_gauss_beam(last_trail_point, turn_point)
	last_trail_point = turn_point

/// Draws a blue beam segment along the projectile's flight path.
/obj/projectile/bullet/gauss/proc/spawn_gauss_beam(datum/point_precise/start_point, datum/point_precise/end_point)
	var/datum/point_precise/midpoint = point_midpoint_points(start_point, end_point)

	new /obj/effect/temp_visual/gauss_beam(
		midpoint.return_turf(),
		angle_between_points(start_point, end_point),
		midpoint.return_px(),
		midpoint.return_py(),
		pixel_length_between_points(start_point, end_point),
	)

/obj/projectile/bullet/gauss/get_ru_names()
	return alist(
		NOMINATIVE = "стальной шарик",
		GENITIVE = "стального шарика",
		DATIVE = "стальному шарику",
		ACCUSATIVE = "стальной шарик",
		INSTRUMENTAL = "стальным шариком",
		PREPOSITIONAL = "стальном шарике",
	)

/obj/projectile/bullet/gauss/burst
	icon_state = "gaussweak"
	damage = 8
	armour_penetration = 0
	ricochets_max = 3
	ricochet_chance = 50
