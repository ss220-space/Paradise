/turf/simulated/floor/vault
	icon_state = "rockvault"

/turf/simulated/floor/vault/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/wall/vault
	icon = 'icons/turf/walls.dmi'
	icon_state = "rockvault"
	smooth = NONE

/turf/simulated/floor/bluegrid
	icon_state = "bcircuit"

/turf/simulated/floor/bluegrid/telecomms
	initial_gas_mix = TCOMMS_ATMOS

/turf/simulated/floor/bluegrid/telecomms/server
	name = "server base"

/turf/simulated/floor/bluegrid/telecomms/server/get_ru_names()
	return alist(
		NOMINATIVE = "основание сервера",
		GENITIVE = "основания сервера",
		DATIVE = "основанию сервера",
		ACCUSATIVE = "основание сервера",
		INSTRUMENTAL = "основанием сервера",
		PREPOSITIONAL = "основании сервера",
	)

/turf/simulated/floor/greengrid
	icon_state = "gcircuit"

/turf/simulated/floor/bluegrid/telecomms/mainframe
	name = "Mainframe Floor"
	icon_state = "dark"

/turf/simulated/floor/bluegrid/telecomms/mainframe/get_ru_names()
	return alist(
		NOMINATIVE = "пол мейнфрейма",
		GENITIVE = "пола мейнфрейма",
		DATIVE = "полу мейнфрейма",
		ACCUSATIVE = "пол мейнфрейма",
		INSTRUMENTAL = "полом мейнфрейма",
		PREPOSITIONAL = "поле мейнфрейма",
	)

/turf/simulated/floor/bluegrid/telecomms/mainframe/gcircuit
	icon_state = "gcircuit"

/turf/simulated/floor/greengrid/airless
	name = "airless floor"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/greengrid/airless/Initialize(mapload)
	. = ..()
	name = "floor"

/turf/simulated/floor/redgrid
	icon_state = "rcircuit"

/turf/simulated/floor/beach
	name = "beach"
	icon = 'icons/misc/beach.dmi'
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND

/turf/simulated/floor/beach/get_ru_names()
	return alist(
		NOMINATIVE = "пляж",
		GENITIVE = "пляжа",
		DATIVE = "пляжу",
		ACCUSATIVE = "пляж",
		INSTRUMENTAL = "пляжем",
		PREPOSITIONAL = "пляже",
	)

/turf/simulated/floor/beach/pry_tile(obj/item/C, mob/user, silent = FALSE)
	return

/turf/simulated/floor/beach/can_have_cabling()
	return FALSE

/turf/simulated/floor/beach/sand
	name = "sand"
	icon_state = "sand"
	baseturf = /turf/simulated/floor/beach/sand
	var/dug = FALSE

/turf/simulated/floor/beach/sand/get_ru_names()
	return alist(
		NOMINATIVE = "песок",
		GENITIVE = "песка",
		DATIVE = "песку",
		ACCUSATIVE = "песок",
		INSTRUMENTAL = "песком",
		PREPOSITIONAL = "песке",
	)

/turf/simulated/floor/beach/sand/proc/can_dig(mob/user) //just copied from asteroid with corrections
	if(!dug)
		return TRUE
	if(user)
		to_chat(user, span_notice("Похоже, здесь уже кто-то копал."))

/turf/simulated/floor/beach/sand/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if((istype(I, /obj/item/shovel) || istype(I, /obj/item/pickaxe)))
		if(!can_dig(user))
			return .
		I.play_tool_sound()
		to_chat(user, span_notice("Вы начинаете копать..."))
		if(!do_after(user, 4 SECONDS * I.toolspeed, src, category = DA_CAT_TOOL) || !can_dig(user))
			return .
		I.play_tool_sound()
		to_chat(user, span_notice("Вы выкопали яму."))
		new /obj/structure/pit(src)
		new /obj/item/stack/ore/glass(src, 5)
		dug = TRUE
		return .|ATTACK_CHAIN_SUCCESS

/turf/simulated/floor/beach/coastline
	name = "coastline"
	icon = 'icons/misc/beach2.dmi'
	icon_state = "sandwater"
	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER
	baseturf = /turf/simulated/floor/beach/coastline

/turf/simulated/floor/beach/coastline/get_ru_names()
	return alist(
		NOMINATIVE = "береговая линия",
		GENITIVE = "береговой линии",
		DATIVE = "береговой линии",
		ACCUSATIVE = "береговую линию",
		INSTRUMENTAL = "береговой линией",
		PREPOSITIONAL = "береговой линии",
	)

/turf/simulated/floor/beach/coastline_t
	name = "coastline"
	desc = "Сегодня высокий прилив. Зарядите дубинки."
	icon_state = "sandwater_t"
	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER

/turf/simulated/floor/beach/coastline_t/get_ru_names()
	return alist(
		NOMINATIVE = "береговая линия",
		GENITIVE = "береговой линии",
		DATIVE = "береговой линии",
		ACCUSATIVE = "береговую линию",
		INSTRUMENTAL = "береговой линией",
		PREPOSITIONAL = "береговой линии",
	)

/turf/simulated/floor/beach/coastline_b
	name = "coastline"
	icon_state = "sandwater_b"
	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER
	baseturf = /turf/simulated/floor/beach/coastline_t

/turf/simulated/floor/beach/coastline_b/get_ru_names()
	return alist(
		NOMINATIVE = "береговая линия",
		GENITIVE = "береговой линии",
		DATIVE = "береговой линии",
		ACCUSATIVE = "береговую линию",
		INSTRUMENTAL = "береговой линией",
		PREPOSITIONAL = "береговой линии",
	)

/turf/simulated/floor/beach/water // TODO - Refactor water so they share the same parent type - Or alternatively component something like that
	name = "water"
	icon_state = "water"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/obj/machinery/poolcontroller/linkedcontroller = null
	baseturf = /turf/simulated/floor/beach/water
	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER

/turf/simulated/floor/beach/water/get_ru_names()
	return alist(
		NOMINATIVE = "вода",
		GENITIVE = "воды",
		DATIVE = "воде",
		ACCUSATIVE = "воду",
		INSTRUMENTAL = "водой",
		PREPOSITIONAL = "воде",
	)

/turf/simulated/floor/beach/water/Initialize(mapload)
	. = ..()
	var/image/overlay_image = image('icons/misc/beach.dmi', icon_state = "water5", layer = ABOVE_MOB_LAYER)
	overlay_image.plane = GAME_PLANE
	add_overlay(overlay_image)
	RegisterSignal(src, COMSIG_ATOM_INITIALIZED_ON, PROC_REF(initialized_on))

/turf/simulated/floor/beach/water/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(!linkedcontroller || !ismob(arrived))
		return .
	if(isliving(arrived))
		var/mob/living/creature = arrived
		creature.ExtinguishMob()
	linkedcontroller.mobinpool += arrived

/turf/simulated/floor/beach/water/Exited(atom/movable/gone, direction)
	. = ..()
	if(!linkedcontroller || !ismob(gone))
		return .
	linkedcontroller.mobinpool -= gone

/turf/simulated/floor/beach/water/proc/initialized_on(atom/target)
	if(!linkedcontroller)
		return
	if(istype(target, /obj/effect/decal/cleanable)) // Better a typecheck than looping through thousands of turfs everyday
		linkedcontroller.decalinpool += target

/turf/simulated/floor/noslip
	name = "high-traction floor"
	icon_state = "noslip"
	floor_tile = /obj/item/stack/tile/noslip
	slowdown = -0.3

/turf/simulated/floor/noslip/get_ru_names()
	return alist(
		NOMINATIVE = "пол с высоким сцеплением",
		GENITIVE = "пола с высоким сцеплением",
		DATIVE = "полу с высоким сцеплением",
		ACCUSATIVE = "пол с высоким сцеплением",
		INSTRUMENTAL = "полом с высоким сцеплением",
		PREPOSITIONAL = "поле с высоким сцеплением",
	)

/turf/simulated/floor/noslip/broken_states()
	return list("noslip-damaged1","noslip-damaged2","noslip-damaged3")

/turf/simulated/floor/noslip/burnt_states()
	return list("noslip-scorched1","noslip-scorched2")

/turf/simulated/floor/noslip/MakeSlippery(wet_setting = TURF_WET_WATER, min_wet_time = 0, wet_time_to_add = 0, max_wet_time = MAXIMUM_WET_TIME, permanent = FALSE, should_display_overlay = TRUE)
	return

/turf/simulated/floor/noslip/lavaland
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/lubed
	name = "slippery floor"
	icon_state = "floor"

/turf/simulated/floor/lubed/get_ru_names()
	return alist(
		NOMINATIVE = "скользкий пол",
		GENITIVE = "скользкого пола",
		DATIVE = "скользкому полу",
		ACCUSATIVE = "скользкий пол",
		INSTRUMENTAL = "скользким полом",
		PREPOSITIONAL = "скользком поле",
	)

/turf/simulated/floor/lubed/Initialize(mapload)
	. = ..()
	MakeSlippery(TURF_WET_LUBE, INFINITY, 0, INFINITY, TRUE)

/turf/simulated/floor/lubed/pry_tile(obj/item/C, mob/user, silent = FALSE) //I want to get off Mr Honk's Wild Ride
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		to_chat(H, span_warning("Вы теряете равновесие, пытаясь поддеть плитку!"))
		H.slip(SLIPPERY_TIME_LUBE, src, TURF_WET_LUBE)
	return

/turf/simulated/floor/lubed/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

//Clockwork floor: Slowly heals toxin damage on nearby servants.
/turf/simulated/floor/clockwork
	name = "clockwork floor"
	desc = "Плотно спрессованные латунные плитки. Они издают едва заметную вибрацию."
	icon_state = "plating"
	baseturf = /turf/simulated/floor/clockwork
	var/dropped_brass
	var/uses_overlay = TRUE
	var/obj/effect/clockwork/overlay/floor/realappearence

/turf/simulated/floor/clockwork/get_ru_names()
	return alist(
		NOMINATIVE = "заводной пол",
		GENITIVE = "заводного пола",
		DATIVE = "заводному полу",
		ACCUSATIVE = "заводной пол",
		INSTRUMENTAL = "заводным полом",
		PREPOSITIONAL = "заводном поле",
	)

/turf/simulated/floor/clockwork/fake
	desc = "Плотно спрессованные латунные плитки. Они издают едва заметную вибрацию. Или это просто ваше воображение?"
	baseturf = /turf/simulated/floor/clockwork/fake

/turf/simulated/floor/clockwork/Initialize(mapload)
	. = ..()
	if(uses_overlay)
		new /obj/effect/temp_visual/ratvar/floor(src)
		new /obj/effect/temp_visual/ratvar/beam(src)
		realappearence = new /obj/effect/clockwork/overlay/floor(src)
		realappearence.linked = src

/turf/simulated/floor/clockwork/Destroy()
	if(uses_overlay && realappearence)
		QDEL_NULL(realappearence)
	return ..()

/turf/simulated/floor/clockwork/ReplaceWithLattice()
	. = ..()
	for(var/obj/structure/lattice/L in src)
		L.ratvar_act()

/turf/simulated/floor/clockwork/crowbar_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] медленно поддевать [declent_ru(ACCUSATIVE)]..."), span_notice("Вы начинаете с трудом поддевать [declent_ru(ACCUSATIVE)]..."))
	if(!I.use_tool(src, user, 70, volume = I.tool_volume))
		return
	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] поддева[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]!"), span_notice("Вы поддеваете [declent_ru(ACCUSATIVE)]!"))
	make_plating()

/turf/simulated/floor/clockwork/make_plating()
	if(!dropped_brass)
		new /obj/item/stack/sheet/brass(src)
		dropped_brass = TRUE
	if(baseturf == type)
		return
	return ..()

/turf/simulated/floor/clockwork/fake/make_plating()
	if(!dropped_brass)
		new /obj/item/stack/sheet/brass_fake(src)
		dropped_brass = TRUE
	if(baseturf == type)
		return
	return ..()

/turf/simulated/floor/clockwork/narsie_act()
	..()
	if(istype(src, /turf/simulated/floor/clockwork)) //if we haven't changed type
		var/previouscolor = color
		color = COLOR_CULT_RED
		animate(src, color = previouscolor, time = 8)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_atom_colour)), 8)

/turf/simulated/floor/clockwork/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null
