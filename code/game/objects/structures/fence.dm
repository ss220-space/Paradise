//Chain link fences
//Sprites ported from /VG/

#define CUT_TIME 10 SECONDS
#define MESH_CUT_TIME 15 SECONDS
#define FULL_CUT_TIME 30 SECONDS

#define NO_HOLE 0 //section is intact
#define MEDIUM_HOLE 1 //medium hole in the section - can climb through
#define LARGE_HOLE 2 //large hole in the section - can walk through

/obj/structure/fence
	name = "fence"
	desc = "Сетчатый забор. Не так надёжен, как стена, но обычно не даёт людям пройти."
	density = TRUE
	anchored = TRUE
	pass_flags_self = PASSFENCE|LETPASSTHROW

	can_astar_pass = CANASTARPASS_ALWAYS_PROC

	icon = 'icons/obj/fence.dmi'
	icon_state = "straight"
	base_icon_state = "straight"

	var/cuttable = TRUE
	var/hole_size = NO_HOLE
	var/invulnerable = FALSE
	COOLDOWN_DECLARE(shock_cooldown)

/obj/structure/fence/get_ru_names()
	return alist(
		NOMINATIVE = "забор",
		GENITIVE = "забора",
		DATIVE = "забору",
		ACCUSATIVE = "забор",
		INSTRUMENTAL = "забором",
		PREPOSITIONAL = "заборе",
	)

/obj/structure/fence/Initialize(mapload)
	. = ..()
	update_cut_status()

/obj/structure/fence/examine(mob/user)
	. = ..()
	switch(hole_size)
		if(MEDIUM_HOLE)
			. += span_notice("В [declent_ru(PREPOSITIONAL)] дыра. Можно протиснуться.")
		if(LARGE_HOLE)
			. += span_warning("От [declent_ru(GENITIVE)] почти ничего не осталось.")

/obj/structure/fence/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	playsound(src.loc, 'sound/effects/fencehit.ogg', 25, TRUE)

/obj/structure/fence/end
	icon_state = "end"
	base_icon_state = "end"
	cuttable = FALSE

/obj/structure/fence/corner
	icon_state = "corner"
	base_icon_state = "corner"
	cuttable = FALSE

/obj/structure/fence/post
	icon_state = "post"
	base_icon_state = "post"
	cuttable = FALSE

/obj/structure/fence/cut/medium
	hole_size = MEDIUM_HOLE

/obj/structure/fence/cut/large
	hole_size = LARGE_HOLE

/obj/structure/fence/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(isprojectile(mover))
		return TRUE

/*
	Shock user with probability prb (if all connections & power are working)
	Returns TRUE if shocked, FALSE otherwise
	Totally not stolen from code\game\objects\structures\grille.dm
*/
/obj/structure/fence/proc/shock(mob/user, prb)
	CALCULATE_SKILL_MOD(user, ELECTRICITY_NEGATIVE_CHANCE_MOD, prob_mod)
	if(!prob(prb * prob_mod))
		return FALSE
	if(!in_range(src, user)) //To prevent TK and mech users from getting shocked
		return FALSE
	var/turf/turf_shock = get_turf(src)
	if(turf_shock.underfloor_accessibility != UNDERFLOOR_INTERACTABLE)
		return FALSE
	var/obj/structure/cable/C = turf_shock.get_cable_node()
	if(C)
		if(electrocute_mob(user, C, src, 1, TRUE))
			do_sparks(3, TRUE, src)
			return TRUE
	return FALSE

/obj/structure/fence/proc/get_repair_cost()
	return hole_size * 2

/obj/structure/fence/proc/update_cut_status()
	if(!cuttable)
		return
	switch(hole_size)
		if(NO_HOLE)
			icon_state = base_icon_state
			RemoveElement(/datum/element/climbable)
		if(MEDIUM_HOLE)
			icon_state = "[base_icon_state]_cut2"
			AddElement(/datum/element/climbable)
		if(LARGE_HOLE)
			icon_state = "[base_icon_state]_cut3"
			RemoveElement(/datum/element/climbable)
	set_density(hole_size != LARGE_HOLE)

/obj/structure/fence/wirecutter_act(mob/living/user, obj/item/W)
	. = TRUE
	if(shock(user, 100))
		return
	if(invulnerable)
		to_chat(user, span_warning("Эта сетка слишком прочна, чтобы её перекусить!"))
		return
	if(!cuttable)
		user.visible_message(
			span_warning("[user] начина[PLUR_ET_UT(user)] разбирать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)]."),
			span_warning("Вы начинаете разбирать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)].")
		)
		if(W.use_tool(src, user, FULL_CUT_TIME, volume = W.tool_volume))
			user.visible_message(
				span_notice("[user] полностью разбира[PLUR_ET_UT(user)] [declent_ru(ACCUSATIVE)]."),
				span_notice("Вы полностью разбираете [declent_ru(ACCUSATIVE)].")
			)
			qdel(src)
		return
	var/current_stage = hole_size
	user.visible_message(
		span_warning("[user] начина[PLUR_ET_UT(user)] прорезать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)]."),
		span_warning("Вы начинаете прорезать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)].")
	)
	if(!W.use_tool(src, user, CUT_TIME, volume = W.tool_volume))
		return
	if(current_stage != hole_size)
		return
	switch(hole_size)
		if(NO_HOLE)
			user.visible_message(span_notice("[user] прореза[PLUR_ET_UT(user)] дыру в [declent_ru(PREPOSITIONAL)]."))
			hole_size = MEDIUM_HOLE
		if(MEDIUM_HOLE)
			user.visible_message(span_notice("[user] полностью прореза[PLUR_ET_UT(user)] [declent_ru(ACCUSATIVE)]."))
			hole_size = LARGE_HOLE
		if(LARGE_HOLE)
			user.visible_message(span_notice("[user] полностью разбира[PLUR_ET_UT(user)] [declent_ru(ACCUSATIVE)]."))
			qdel(src)
			return
	update_cut_status()

/obj/structure/fence/attackby(obj/item/I, mob/user, params)
	if(shock(user, 90))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/stack/rods))
		add_fingerprint(user)
		if(hole_size == NO_HOLE)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] полностью цел!"))
			return ATTACK_CHAIN_PROCEED
		var/repair_cost = get_repair_cost()
		var/obj/item/stack/rods/rods = I
		if(rods.get_amount() < repair_cost)
			to_chat(user, span_warning("Вам нужно [repair_cost] стерж[DECL_EN_NYA_NEJ(repair_cost)], чтобы починить этот забор!"))
			return ATTACK_CHAIN_PROCEED
		rods.play_tool_sound(src)
		to_chat(user, span_notice("Вы начинаете чинить забор..."))
		if(!do_after(user, 3 SECONDS * rods.toolspeed, src, category = DA_CAT_TOOL) || hole_size == NO_HOLE || !rods.use(repair_cost))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы починили забор."))
		hole_size = NO_HOLE
		update_integrity(max_integrity)
		update_cut_status()
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/fence/Bumped(atom/movable/moving_atom)
	. = ..()
	if(!COOLDOWN_FINISHED(src, shock_cooldown) || !ismob(moving_atom))
		return .
	shock(moving_atom, 70)
	COOLDOWN_START(src, shock_cooldown, 1 SECONDS) // We do not want bump shock spam!

/obj/structure/fence/attack_animal(mob/user)
	. = ..()
	if(. && !QDELETED(src) && !shock(user, 70))
		take_damage(rand(5,10), BRUTE, MELEE, 1)

/obj/structure/fence/door
	name = "fence door"
	desc = "Не очень полезно без настоящего замка."
	icon_state = "door_closed"
	base_icon_state = "door_closed"
	cuttable = FALSE
	var/open = FALSE

/obj/structure/fence/door/get_ru_names()
	return alist(
		NOMINATIVE = "калитка",
		GENITIVE = "калитки",
		DATIVE = "калитке",
		ACCUSATIVE = "калитку",
		INSTRUMENTAL = "калиткой",
		PREPOSITIONAL = "калитке",
	)

/obj/structure/fence/door/Initialize(mapload)
	. = ..()
	update_door_status()

/obj/structure/fence/door/opened
	icon_state = "door_opened"
	base_icon_state = "door_opened"
	open = TRUE

/obj/structure/fence/door/attack_hand(mob/user, list/modifiers)
	add_fingerprint(user)
	if(shock(user, 70))
		return TRUE
	if(can_open(user))
		toggle(user)
	return TRUE

/obj/structure/fence/door/proc/toggle(mob/user)
	open = !open
	visible_message(span_notice("[user] [open ? "открывает" : "закрывает"] [declent_ru(ACCUSATIVE)]."))
	update_door_status()
	playsound(src, 'sound/machines/door_open.ogg', 100, TRUE)

/obj/structure/fence/door/proc/update_door_status()
	set_density(!open)
	icon_state = open ? "door_opened" : "door_closed"

/obj/structure/fence/door/proc/can_open(mob/user)
	return TRUE

/obj/structure/fence/meshfence
	desc = "Большая металлическая сетка, натянутая между двумя столбами. Дешёвый способ разделить зоны, не мешая обзору."
	icon = 'icons/obj/electric_fence.dmi'
	icon_state = "fence0"
	layer = ABOVE_OBJ_LAYER
	resistance_flags = FLAMMABLE
	pass_flags_self = PASSFENCE
	smooth = SMOOTH_BITMASK
	base_icon_state = "fence"
	smoothing_groups = SMOOTH_GROUP_MESH_FENCE
	canSmoothWith = SMOOTH_GROUP_MESH_FENCE

/obj/structure/fence/meshfence/update_cut_status()
	if(!cuttable)
		return
	switch(hole_size)
		if(NO_HOLE)
			base_icon_state = "fence"
			RemoveElement(/datum/element/climbable)
		if(MEDIUM_HOLE)
			base_icon_state = "brokenfence"
			AddElement(/datum/element/climbable)
		if(LARGE_HOLE)
			base_icon_state = "brokenfence"
			RemoveElement(/datum/element/climbable)
	set_density(hole_size != LARGE_HOLE)
	QUEUE_SMOOTH(src)

/obj/structure/fence/meshfence/wirecutter_act(mob/living/user, obj/item/W)
	. = TRUE
	if(shock(user, 100))
		return
	if(invulnerable)
		to_chat(user, span_warning("Эта сетка слишком прочна, чтобы её перекусить!"))
		return

	var/current_stage = hole_size
	user.visible_message(
		span_warning("[user] начина[PLUR_ET_UT(user)] прорезать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)]."),
		span_warning("Вы начинаете прорезать [declent_ru(ACCUSATIVE)] с помощью [W.declent_ru(GENITIVE)].")
	)
	if(!W.use_tool(src, user, MESH_CUT_TIME, volume = W.tool_volume))
		return
	if(current_stage != hole_size)
		return

	switch(hole_size)
		if(NO_HOLE)
			hole_size = MEDIUM_HOLE
			update_cut_status()
		if(MEDIUM_HOLE)
			qdel(src)

/obj/structure/fence/meshfence/bullet_act(obj/projectile/P, def_zone)
	playsound(src, 'sound/effects/fencehit.ogg', 35, TRUE)
	return TRUE

/obj/structure/fence/meshfence/set_smoothed_icon_state(new_junction)
	icon_state = "[base_icon_state][new_junction]"

/obj/structure/fence/meshfence/Destroy()
	. = ..()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return

	for(var/direction in GLOB.cardinal)
		var/turf/check_turf = get_step(our_turf, direction)
		for(var/obj/structure/fence/F in check_turf)
			if(istype(F, /obj/structure/fence/meshfence) || istype(F, /obj/structure/fence/door/mesh))
				QUEUE_SMOOTH(F)

/// Slim fence - electric_fence_alt.dmi
/obj/structure/fence/meshfence/slim
	icon = 'icons/obj/electric_fence_alt.dmi'

/obj/structure/fence/meshfence/dark
	icon = 'icons/obj/dark_fence.dmi'

/obj/structure/fence/meshfence/dark_slim
	icon = 'icons/obj/dark_fence_alt.dmi'

/obj/structure/fence/door/mesh
	desc = "Прочная сетчатая дверь между двумя металлическими столбами. Дешёвый способ отделить зоны, сохраняя обзор."
	icon = 'icons/obj/electric_fence_alt_door.dmi'
	base_icon_state = "door_closed"
	smoothing_groups = SMOOTH_GROUP_MESH_FENCE

/obj/structure/fence/door/mesh/Initialize(mapload)
	. = ..()
	QUEUE_SMOOTH(src)

/obj/structure/fence/door/mesh/Destroy()
	var/turf/our_turf = get_turf(src)
	. = ..()
	if(our_turf)
		for(var/direction in GLOB.cardinal)
			var/turf/check_turf = get_step(our_turf, direction)
			for(var/obj/structure/fence/F in check_turf)
				if(istype(F, /obj/structure/fence/meshfence) || istype(F, /obj/structure/fence/door/mesh))
					QUEUE_SMOOTH(F)

/obj/structure/fence/door/mesh/toggle(mob/user)
	flick(open ? "door_closing" : "door_opening", src)
	..()
	QUEUE_SMOOTH_NEIGHBORS(src)

/obj/structure/fence/door/mesh/update_door_status()
	set_density(!open)
	icon_state = open ? "door_open" : "door_closed"

/// Slim door
/obj/structure/fence/door/mesh/slim
	icon = 'icons/obj/dark_fence_alt_door.dmi'

#undef CUT_TIME
#undef MESH_CUT_TIME
#undef FULL_CUT_TIME

#undef NO_HOLE
#undef MEDIUM_HOLE
#undef LARGE_HOLE
