/obj/projectile/magmite_blast
	name = "magmite blast"
	icon = null
	damage = 30
	damage_type = BURN
	flag = "fire"
	range = 5
	speed = 1.4

/obj/projectile/magmite_blast/get_ru_names()
	return alist(
		NOMINATIVE = "опаляющий выброс",
		GENITIVE = "опаляющего выброса",
		DATIVE = "опаляющему выбросу",
		ACCUSATIVE = "опаляющий выброс",
		INSTRUMENTAL = "опаляющим выбросом",
		PREPOSITIONAL = "опаляющем выбросе",
	)

/obj/projectile/magmite_blast/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	var/turf/location = get_turf(src)
	if(location)
		var/obj/effect/hotspot/hotspot = new /obj/effect/hotspot/fake(location)
		hotspot.temperature = 1000
		hotspot.recolor()
		location.hotspot_expose(700, 50)

/obj/projectile/magmite_blast/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(.)
		var/mob/living/L = target
		var/turf/location = get_turf(L)
		if(istype(L))
			L.adjust_fire_stacks(3)
			L.IgniteMob()

			var/obj/effect/hotspot/hotspot = new /obj/effect/hotspot/fake(location)
			hotspot.temperature = 1000
			hotspot.recolor()
			location.hotspot_expose(700, 50)
