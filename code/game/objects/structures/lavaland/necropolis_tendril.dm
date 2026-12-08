//Necropolis Tendrils, which spawn lavaland monsters and break into a chasm when killed
/obj/structure/spawner/lavaland
	name = "necropolis tendril"
	desc = "Мерзкий отросток скверны, проросший из глубин. Из него выползают чудовища."

	icon = 'icons/mob/nest.dmi'
	icon_state = "tendril"

	faction = list("mining")
	max_mobs = 3
	max_integrity = 300
	mob_types = list(
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/tendril = 90,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/icewing/tendril = 5,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/magmawing/tendril = 5,
	)

	move_resist = INFINITY // just killing it tears a massive hole in the ground, let's not move it
	resistance_flags = FIRE_PROOF | LAVA_PROOF

	var/obj/effect/light_emitter/tendril/emitted_light
	scanner_taggable = TRUE
	mob_gps_id = "WT"
	spawner_gps_id = "Necropolis Tendril"

/obj/structure/spawner/lavaland/get_ru_names()
	return alist(
		NOMINATIVE = "щупальце некрополя",
		GENITIVE = "щупальца некрополя",
		DATIVE = "щупальцу некрополя",
		ACCUSATIVE = "щупальце некрополя",
		INSTRUMENTAL = "щупальцем некрополя",
		PREPOSITIONAL = "щупальце некрополя",
	)

/obj/structure/spawner/lavaland/goliath
	mob_types = list(/mob/living/simple_animal/hostile/asteroid/goliath/beast/tendril)
	mob_gps_id = "GL"

/obj/structure/spawner/lavaland/legion
	mob_types = list(/mob/living/simple_animal/hostile/asteroid/hivelord/legion/tendril)
	spawn_time = 400 // say no to core farming
	mob_gps_id = "LG"

/obj/structure/spawner/lavaland/random_threat
	max_integrity = 400
	mob_types = list(
		/mob/living/simple_animal/hostile/asteroid/goliath/beast/tendril = 27,
		/mob/living/simple_animal/hostile/asteroid/hivelord/legion/tendril = 26,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/tendril = 26,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/icewing/tendril = 1,
		/mob/living/simple_animal/hostile/asteroid/marrowweaver/tendril = 20,
	)
	max_mobs = 5
	spawn_time = 250 //they spawn a little faster
	mob_gps_id = "RND"

/obj/structure/spawner/lavaland/random_threat/dangerous //rare
	max_integrity = 500
	mob_types = list(
		/mob/living/simple_animal/hostile/asteroid/goliath/beast/tendril = 17,
		/mob/living/simple_animal/hostile/asteroid/hivelord/legion/tendril = 15,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/tendril = 18,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/icewing/tendril = 12,
		/mob/living/simple_animal/hostile/asteroid/basilisk/watcher/magmawing/tendril = 12,
		/mob/living/simple_animal/hostile/asteroid/marrowweaver/tendril = 12,
		/mob/living/simple_animal/hostile/asteroid/marrowweaver/frost/tendril = 14,
	)
	mob_gps_id = "CHAOS"
	max_mobs = 7
	spawn_time = 150

GLOBAL_LIST_EMPTY(tendrils)

/obj/structure/spawner/lavaland/Initialize(mapload)
	. = ..()
	emitted_light = new(loc)
	GLOB.tendrils += src
	return INITIALIZE_HINT_LATELOAD

/obj/structure/spawner/lavaland/LateInitialize()
	for(var/F in RANGE_TURFS(1, src))
		if(ismineralturf(F))
			var/turf/simulated/mineral/M = F
			M.ChangeTurf(M.turf_type, FALSE, FALSE, CHANGETURF_IGNORE_AIR)

/obj/structure/spawner/lavaland/deconstruct(disassembled)
	new /obj/effect/collapse(loc)
	new /obj/structure/closet/crate/necropolis/tendril(loc)
	return ..()

/obj/structure/spawner/lavaland/Destroy(force)
	give_awards()
	GLOB.tendrils -= src
	QDEL_NULL(emitted_light)
	return ..()

/obj/structure/spawner/lavaland/mouse_drop_receive(mob/living/dropped, mob/living/user, params)
	if(!istype(dropped, /mob/living/simple_animal/hostile/asteroid/gutlunch) || dropped.stat != DEAD)
		return ..()
	var/mob/living/simple_animal/eaten = dropped
	if(eaten.pcollar)
		eaten.pcollar.forceMove(eaten.drop_location())
		eaten.pcollar = null
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] затягивает [dropped.declent_ru(ACCUSATIVE)] внутрь себя."))
	playsound(src, 'sound/effects/splat.ogg', 50, TRUE)
	qdel(dropped)
	return TRUE


/obj/structure/spawner/lavaland/proc/give_awards()
	var/last_tendril = TRUE
	if(length(GLOB.tendrils) > 1)
		last_tendril = FALSE

	if(!last_tendril || (flags & ADMIN_SPAWNED))
		return

	if(!SSachievements.achievements_enabled)
		return

	for(var/mob/living/mob in view(7, src))
		if(mob.stat || !mob.client)
			continue

		mob.client.give_award(/datum/award/achievement/boss/tendril_exterminator, mob)
		mob.client.give_award(/datum/award/score/tendril_score, mob) //Progresses score by one

/obj/effect/light_emitter/tendril
	light_range = 4
	light_power = 2.5
	light_color = LIGHT_COLOR_LAVA

/obj/effect/collapse
	name = "collapsing necropolis tendril"
	desc = "Отойди подальше!"
	layer = TABLE_LAYER
	icon = 'icons/mob/nest.dmi'
	icon_state = "tendril"
	density = TRUE
	var/obj/effect/light_emitter/tendril/emitted_light

/obj/effect/collapse/get_ru_names()
	return alist(
		NOMINATIVE = "разрушающееся щупальце некрополя",
		GENITIVE = "разрушающегося щупальца некрополя",
		DATIVE = "разрушающемуся щупальцу некрополя",
		ACCUSATIVE = "разрушающееся щупальце некрополя",
		INSTRUMENTAL = "разрушающимся щупальцем некрополя",
		PREPOSITIONAL = "разрушающемся щупальце некрополя",
	)

/obj/effect/collapse/Initialize(mapload)
	. = ..()
	emitted_light = new(loc)
	visible_message(span_boldannounceic("Щупальце яростно бьётся, а земля под ним рушится! Назад!"))
	visible_message(span_warning("Что-то отрывается от щупальца!"))
	playsound(loc, 'sound/effects/tendril_destroyed.ogg', 200, FALSE, 50, TRUE, TRUE)
	addtimer(CALLBACK(src, PROC_REF(collapse)), 50)

/obj/effect/collapse/Destroy()
	QDEL_NULL(emitted_light)
	return ..()

/obj/effect/collapse/proc/collapse()
	for(var/mob/M in range(7, src))
		shake_camera(M, 15, 1)
	playsound(get_turf(src),'sound/effects/explosionfar.ogg', 200, TRUE)
	visible_message(span_boldannounceic("Щупальце рушится, и почва обваливается в чёрную пропасть!"))
	for(var/turf/T in range(2,src))
		if(!T.density)
			T.ChangeTurf(/turf/simulated/floor/chasm/straight_down/lava_land_surface)
	qdel(src)
