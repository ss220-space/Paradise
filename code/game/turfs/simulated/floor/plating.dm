/turf/simulated/floor/plating
	name = "plating"
	icon_state = "plating"
	icon = 'icons/turf/floors/plating.dmi'
	intact = FALSE
	underfloor_accessibility = UNDERFLOOR_INTERACTABLE
	floor_tile = null

	var/unfastened = FALSE

	footstep = FOOTSTEP_PLATING
	real_layer = PLATING_LAYER

/turf/simulated/floor/plating/get_ru_names()
	return alist(
		NOMINATIVE = "обшивка",
		GENITIVE = "обшивки",
		DATIVE = "обшивке",
		ACCUSATIVE = "обшивку",
		INSTRUMENTAL = "обшивкой",
		PREPOSITIONAL = "обшивке",
	)

/turf/simulated/floor/plating/Initialize(mapload)
	. = ..()
	icon_plating = icon_state
	update_icon()

/turf/simulated/floor/plating/broken_states()
	return list("damaged1", "damaged2", "damaged3", "damaged4", "damaged5")

/turf/simulated/floor/plating/burnt_states()
	return list("floorscorched1", "floorscorched2")

/turf/simulated/floor/plating/damaged/Initialize(mapload)
	. = ..()
	break_tile()

/turf/simulated/floor/plating/burnt/Initialize(mapload)
	. = ..()
	burn_tile()

/turf/simulated/floor/plating/update_icon_state()
	if(!broken && !burnt)
		icon_state = icon_plating //Because asteroids are 'platings' too.

/turf/simulated/floor/plating/examine(mob/user)
	. = ..()

	if(unfastened)
		. += span_warning("Обшивка не закреплена.")

/turf/simulated/floor/plating/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(I, /obj/item/stack/rods))
		add_fingerprint(user)
		var/obj/item/stack/rods/rods = I
		if(broken || burnt)
			to_chat(user, span_warning("Сначала почините обшивку!"))
			return .
		if(rods.get_amount() < 2)
			to_chat(user, span_warning("Вам нужно как минимум два стержня, чтобы сделать укреплённый пол!"))
			return .
		to_chat(user, span_notice("Вы начинаете укреплять пол..."))
		var/cached_use_sound = rods.usesound
		if(!do_after(user, 3 SECONDS * I.toolspeed, src, category = DA_CAT_TOOL) || broken || burnt || istype(src, /turf/simulated/floor/engine) || QDELETED(rods) || !rods.use(2))
			return .
		ChangeTurf(/turf/simulated/floor/engine)
		playsound(src, cached_use_sound, 80, TRUE)
		to_chat(user, span_notice("Вы укрепили пол."))
		return .|ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/stack/tile))
		add_fingerprint(user)
		var/obj/item/stack/tile/tile = I
		if(broken || burnt)
			to_chat(user, span_warning("Этот участок слишком повреждён для укладки плитки! Используйте сварочный аппарат, чтобы устранить повреждения."))
			return .
		var/cached_type = tile.turf_type
		if(!tile.use(1))
			to_chat(user, span_warning("Вам нужен как минимум один лист [tile.declent_ru(GENITIVE)] для укладки плитки."))
			return .
		to_chat(user, span_notice("Вы уложили новую плитку."))
		ChangeTurf(cached_type)
		playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
		return .|ATTACK_CHAIN_BLOCKED_ALL

	if(is_glass_sheet(I))
		add_fingerprint(user)
		var/obj/item/stack/sheet/glass = I
		if(broken || burnt)
			to_chat(user, span_warning("Сначала почините обшивку!"))
			return .
		if(glass.get_amount() < 2)
			to_chat(user, span_warning("Вам нужно как минимум два листа, чтобы сделать прозрачный пол!"))
			return .
		to_chat(user, span_notice("Вы начинаете заменять обшивку на прозрачную..."))
		var/cached_type = glass.type
		var/cached_sound = glass.usesound
		if(!do_after(user, 3 SECONDS * glass.toolspeed, src, category = DA_CAT_TOOL) || broken || burnt || transparent_floor || QDELETED(glass) || !glass.use(2))
			return .
		if(ispath(cached_type, /obj/item/stack/sheet/plasmaglass)) //So, what type of glass floor do we want today?
			ChangeTurf(/turf/simulated/floor/glass/plasma)
		else if(ispath(cached_type, /obj/item/stack/sheet/plasmarglass))
			ChangeTurf(/turf/simulated/floor/glass/reinforced/plasma)
		else if(ispath(cached_type, /obj/item/stack/sheet/glass))
			ChangeTurf(/turf/simulated/floor/glass)
		else if(ispath(cached_type, /obj/item/stack/sheet/rglass))
			ChangeTurf(/turf/simulated/floor/glass/reinforced)
		else if(ispath(cached_type, /obj/item/stack/sheet/titaniumglass))
			ChangeTurf(/turf/simulated/floor/glass/titanium)
		else if(ispath(cached_type, /obj/item/stack/sheet/plastitaniumglass))
			ChangeTurf(/turf/simulated/floor/glass/titanium/plasma)
		playsound(src, cached_sound, 80, TRUE)
		to_chat(user, span_notice("Вы заменили обшивку на прозрачную."))
		new /obj/item/stack/sheet/metal(src, 2)
		return .|ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/plating/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	to_chat(user, span_notice("Вы начинаете [unfastened ? "закреплять" : "откреплять"] [declent_ru(ACCUSATIVE)]."))
	. = TRUE
	if(!I.use_tool(src, user, 20, volume = I.tool_volume))
		return
	to_chat(user, span_notice("Вы [unfastened ? "закрепили" : "открепили"] [declent_ru(ACCUSATIVE)]."))
	unfastened = !unfastened

/turf/simulated/floor/plating/welder_act(mob/user, obj/item/I)
	if(!broken && !burnt && !unfastened)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(unfastened)
		to_chat(user, span_warning("Вы начинаете снимать [declent_ru(ACCUSATIVE)], после чего откроется космос!"))
		if(!I.use_tool(src, user, 50, volume = I.tool_volume * 2)) //extra loud to let people know something's going down
			return
		new /obj/item/stack/tile/plasteel(get_turf(src))
		remove_plating(user)
		return
	if(I.use_tool(src, user, volume = I.tool_volume)) //If we got this far, something needs fixing
		to_chat(user, span_notice("Вы устраняете вмятины на повреждённой обшивке."))
		cut_overlay(current_overlay)
		current_overlay = null
		burnt = FALSE
		broken = FALSE
		update_icon()

/turf/simulated/floor/plating/remove_plating(mob/user)
	if(baseturf == /turf/baseturf_bottom)
		ReplaceWithLattice()
	else
		ChangeTurf(baseturf)

/turf/simulated/floor/plating/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/plating/cold
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS

/turf/simulated/floor/plating/airless
	name = "airless plating"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/plating/airless/Initialize(mapload)
	. = ..()
	name = "plating"

/turf/simulated/floor/plating/ironsand
	name = "Iron Sand"
	icon = 'icons/turf/floors/ironsand.dmi'
	icon_state = "ironsand1"

/turf/simulated/floor/plating/ironsand/get_ru_names()
	return alist(
		NOMINATIVE = "железный песок",
		GENITIVE = "железного песка",
		DATIVE = "железному песку",
		ACCUSATIVE = "железный песок",
		INSTRUMENTAL = "железным песком",
		PREPOSITIONAL = "железном песке",
	)

/turf/simulated/floor/plating/ironsand/Initialize(mapload)
	. = ..()
	icon_state = "ironsand[rand(1,15)]"

/turf/simulated/floor/plating/ironsand/remove_plating()
	return

/turf/simulated/floor/plating/snow
	name = "snow"
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND

/turf/simulated/floor/plating/snow/get_ru_names()
	return alist(
		NOMINATIVE = "снег",
		GENITIVE = "снега",
		DATIVE = "снегу",
		ACCUSATIVE = "снег",
		INSTRUMENTAL = "снегом",
		PREPOSITIONAL = "снеге",
	)

/turf/simulated/floor/plating/snow/ex_act(severity, target)
	return

/turf/simulated/floor/plating/snow/remove_plating()
	return

/turf/simulated/floor/snow
	name = "snow"
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND

/turf/simulated/floor/snow/get_ru_names()
	return alist(
		NOMINATIVE = "снег",
		GENITIVE = "снега",
		DATIVE = "снегу",
		ACCUSATIVE = "снег",
		INSTRUMENTAL = "снегом",
		PREPOSITIONAL = "снеге",
	)

/turf/simulated/floor/snow/ex_act(severity, target)
	return

/turf/simulated/floor/snow/pry_tile(obj/item/C, mob/user, silent = FALSE)
	return

// Metal foam states
// teehee no one will find these here
#define MFOAM_ALUMINUM 1
#define MFOAM_IRON 2

/turf/simulated/floor/plating/metalfoam
	name = "foamed metal plating"
	icon_state = "metalfoam"
	var/metal = MFOAM_ALUMINUM

/turf/simulated/floor/plating/metalfoam/get_ru_names()
	return alist(
		NOMINATIVE = "вспененное металлическое покрытие",
		GENITIVE = "вспененного металлического покрытия",
		DATIVE = "вспененному металлическому покрытию",
		ACCUSATIVE = "вспененное металлическое покрытие",
		INSTRUMENTAL = "вспененным металлическим покрытием",
		PREPOSITIONAL = "вспененном металлическом покрытии",
	)

/turf/simulated/floor/plating/metalfoam/iron
	icon_state = "ironfoam"
	metal = MFOAM_IRON

/turf/simulated/floor/plating/metalfoam/update_icon_state()
	switch(metal)
		if(MFOAM_ALUMINUM)
			icon_state = "metalfoam"
		if(MFOAM_IRON)
			icon_state = "ironfoam"

#undef MFOAM_ALUMINUM
#undef MFOAM_IRON

/turf/simulated/floor/plating/metalfoam/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(I, /obj/item/stack/sheet/metal))
		add_fingerprint(user)
		var/obj/item/stack/sheet/metal/metal = I
		if(metal.get_amount() < 2)
			to_chat(user, span_warning("Вам нужно как минимум два листа металла, чтобы заменить пену!"))
			return .
		to_chat(user, span_notice("Вы начинаете заменять пену листами металла..."))
		var/cached_sound = metal.usesound
		if(!do_after(user, 3 SECONDS * metal.toolspeed, src, category = DA_CAT_TOOL) || !istype(src, /turf/simulated/floor/plating/metalfoam) || QDELETED(metal) || !metal.use(1))
			return .
		ChangeTurf(/turf/simulated/floor/plating, FALSE, FALSE)
		add_fingerprint(user)
		playsound(src, cached_sound, 80, TRUE)
		to_chat(user, span_notice("Вы заменили пену металлической обшивкой."))
		return .|ATTACK_CHAIN_BLOCKED_ALL

	if(I.force)
		user.do_attack_animation(src)
		var/smash_prob = max(0, I.force * 17 - metal * 25) // A crowbar will have a 60% chance of a breakthrough on alum, 35% on iron
		if(!prob(smash_prob))
			user.visible_message(
				span_warning("[user.declent_ru(NOMINATIVE)] ударяет [I.declent_ru(INSTRUMENTAL)] по [declent_ru(DATIVE)] — [I.declent_ru(NOMINATIVE)] отскакивает!"),
				span_warning("Вы ударяете [I.declent_ru(INSTRUMENTAL)] по [declent_ru(DATIVE)] — [I.declent_ru(NOMINATIVE)] отскакивает!"),
			)
			return .
		// YAR BE CAUSIN A HULL BREACH
		user.visible_message(
			span_warning("[user.declent_ru(NOMINATIVE)] проламывает [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]!"),
			span_warning("Вы проломили [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]!"),
		)
		smash()
		add_fingerprint(user)
		return .|ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/plating/metalfoam/attack_animal(mob/living/simple_animal/M)
	M.do_attack_animation(src)
	if(M.melee_damage_upper == 0)
		M.visible_message(span_notice("[M.declent_ru(NOMINATIVE)] слегка толкает [declent_ru(ACCUSATIVE)]."))
	else
		if(M.attack_sound)
			playsound(loc, M.attack_sound, 50, TRUE, 1)
		M.visible_message(span_danger("[DECLENT_RU_CAP(M, NOMINATIVE)] [M.attacktext] [declent_ru(ACCUSATIVE)]!"))
		smash(src)

/turf/simulated/floor/plating/metalfoam/attack_alien(mob/living/carbon/alien/humanoid/M)
	M.visible_message(span_danger("[M.declent_ru(NOMINATIVE)] разрывает [declent_ru(ACCUSATIVE)] на части!"))
	smash(src)

/turf/simulated/floor/plating/metalfoam/burn_tile()
	smash()

/turf/simulated/floor/plating/metalfoam/proc/smash()
	ChangeTurf(baseturf)

/turf/simulated/floor/plating/ice
	name = "ice sheet"
	desc = "Лист твёрдого льда. Выглядит скользким."
	icon = 'icons/turf/floors/ice_turfs.dmi'
	base_icon_state = "ice_turfs"
	icon_state = "unsmooth"
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	baseturf = /turf/simulated/floor/plating/ice
	slowdown = 1
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_FLOOR_ICE
	smoothing_groups = SMOOTH_GROUP_FLOOR_ICE

/turf/simulated/floor/plating/ice/get_ru_names()
	return alist(
		NOMINATIVE = "ледяной покров",
		GENITIVE = "ледяного покрова",
		DATIVE = "ледяному покрову",
		ACCUSATIVE = "ледяной покров",
		INSTRUMENTAL = "ледяным покровом",
		PREPOSITIONAL = "ледяном покрове",
	)

/turf/simulated/floor/plating/ice/Initialize(mapload)
	. = ..()
	MakeSlippery(TURF_WET_PERMAFROST, INFINITY, 0, INFINITY, TRUE)

/turf/simulated/floor/plating/ice/try_replace_tile(obj/item/stack/tile/T, mob/user, params)
	return

/turf/simulated/floor/plating/ice/icemoon_atmosphere
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS
	atmos_environment = null

/turf/simulated/floor/plating/ice/smooth
	icon_state = "smooth"

/turf/simulated/floor/plating/nitrogen
	initial_gas_mix = NITROGEN_ATMOS
