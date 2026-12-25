/turf/simulated/wall/shuttle
	desc = "Лёгкая титановая перегородка, используемая в космических челноках."
	icon = 'icons/turf/walls/shuttle/shuttle_wall.dmi'
	icon_state = "shuttle-0"
	base_icon_state = "shuttle"
	explosion_block = 3
	explosion_vertical_block = 2
	smooth = SMOOTH_BITMASK | SMOOTH_DIAGONAL_CORNERS
	smoothing_groups = SMOOTH_GROUP_SHUTTLE_PARTS + SMOOTH_GROUP_TITANIUM_WALLS + SMOOTH_GROUP_PLASTITANIUM_WALLS
	canSmoothWith = SMOOTH_GROUP_SHUTTLE_PARTS + SMOOTH_GROUP_AIRLOCK + SMOOTH_GROUP_WINDOW_FULLTILE_SHUTTLE + SMOOTH_GROUP_FILLER + SMOOTH_GROUP_TITANIUM_WALLS + SMOOTH_GROUP_PLASTITANIUM_WALLS + SMOOTH_GROUP_TRANSPARENT_FLOOR
	heat_capacity = 0

/turf/simulated/wall/shuttle/add_debris_element()
	generate_debris_handler(DEBRIS_SPARKS, -40, 8, 1)

/turf/simulated/wall/shuttle/dismantle_wall(devastated = 0, explode = 0)
	return

/turf/simulated/wall/shuttle/take_damage(dam)
	return

/turf/simulated/wall/shuttle/welder_act()
	return

/turf/simulated/wall/shuttle/ex_act(severity, target)
	return

/turf/simulated/wall/shuttle/blob_act(obj/structure/blob/B)
	return

/turf/simulated/wall/shuttle/singularity_act()
	return

/turf/simulated/wall/shuttle/singularity_pull(atom/singularity, current_size)
	return

/turf/simulated/wall/shuttle/burn_down()
	return

/turf/simulated/wall/shuttle/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/wall/shuttle/attack_hand(mob/user)
	return

/turf/simulated/wall/shuttle/attack_animal(mob/living/simple_animal/M)
	return

/turf/simulated/wall/shuttle/mech_melee_attack(obj/mecha/mech, obj/item/mecha_parts/mecha_equipment/selected_module = null)
	return

/turf/simulated/wall/shuttle/rpd_act(mob/user, obj/item/rpd/our_rpd, mode)
	return

/turf/simulated/wall/shuttle/rcd_act()
	return RCD_NO_ACT

/turf/simulated/wall/shuttle/acid_act(acidpwr, acid_volume, acid_id)
	return

/turf/simulated/wall/shuttle/try_decon(obj/item/I, mob/user, params)
	return

/turf/simulated/wall/shuttle/thermitemelt(mob/user, time)
	return

/turf/simulated/wall/shuttle/nodiagonal
	icon_state = "shuttle-15"

/turf/simulated/wall/shuttle/nodiagonal/Initialize(mapload)
	. = ..()
	icon_state = "shuttle"

/turf/simulated/wall/shuttle/nosmooth
	icon_state = "shuttle_ns"
	smooth = NONE

/turf/simulated/wall/shuttle/nosmooth/Initialize(mapload)
	. = ..()
	icon_state = "shuttle"

/turf/simulated/wall/shuttle/onlyselfsmooth
	canSmoothWith = SMOOTH_GROUP_SHUTTLE_PARTS

/turf/simulated/wall/shuttle/onlyselfsmooth/Initialize(mapload)
	. = ..()
	icon_state = "shuttle"

/turf/simulated/wall/shuttle/onlyselfsmooth/nodiagonal
	icon_state = "shuttle-15"

/turf/simulated/wall/shuttle/overspace
	icon_state = "overspace"
	fixed_underlay = list("space"=1)

/turf/simulated/wall/shuttle/overspace/Initialize(mapload)
	. = ..()
	icon_state = "shuttle"

/turf/simulated/wall/shuttle/copyTurf(turf/T, after_flags = NONE)
	. = ..()
	T.transform = transform

/turf/simulated/wall/shuttle/rpd_act(mob/user, obj/item/rpd/our_rpd, mode)
	if(mode == RPD_DELETE_MODE)//No pipes on shuttles
		our_rpd.delete_all_pipes(user, src)

/turf/simulated/wall/shuttle/narsie_act()
	if(prob(20))
		ChangeTurf(/turf/simulated/wall/cult)

// sub-type to be used for interior shuttle walls
// won't get an underlay of the destination turf on shuttle move
// it's underlay must be preadded by using underlay_floor variables
/turf/simulated/wall/shuttle/nosmooth/interior
	var/underlay_floor_icon = null
	var/underlay_floor_icon_state = null
	var/underlay_floor_dir = 2

/turf/simulated/wall/shuttle/nosmooth/interior/Initialize(mapload)
	. = ..()
	if(underlay_floor_icon && underlay_floor_icon_state)
		var/image/floor_underlay = image(icon = underlay_floor_icon, icon_state = underlay_floor_icon_state, dir = underlay_floor_dir)
		underlays.Cut()
		underlays.Add(floor_underlay)

/turf/simulated/wall/shuttle/nosmooth/interior/copyTurf(turf/T, after_flags = NONE)
	if(T.type != type)
		T.ChangeTurf(type, after_flags = after_flags)
		if(length(underlays))
			T.underlays = underlays
	if(T.icon_state != icon_state)
		T.icon_state = icon_state
	if(T.icon != icon)
		T.icon = icon
	if(T.color != color)
		T.color = color
	if(T.dir != dir)
		T.setDir(dir)
	T.transform = transform
	return T

//ПОЛЫ//

/turf/simulated/floor/shuttle
	icon = 'icons/turf/shuttle/floors.dmi'
	icon_state = "floor"

/turf/simulated/floor/shuttle/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/shuttle/tool_act(mob/living/user, obj/item/tool, list/modifiers)
	return FALSE

/turf/simulated/floor/shuttle/ratvar_act()
	if(prob(20))
		ChangeTurf(/turf/simulated/floor/clockwork)

/turf/simulated/floor/shuttle/rcd_act()
	return RCD_NO_ACT

/turf/simulated/floor/shuttle/syndicate //Used only by buildmode generators
	icon_state = "floor4"

/turf/simulated/floor/shuttle/plating
	name = "plating"
	icon = 'icons/turf/floors.dmi'
	icon_state = "plating"
	footstep = FOOTSTEP_PLATING

/turf/simulated/floor/shuttle/plating/get_ru_names()
	return alist(
		NOMINATIVE = "обшивка",
		GENITIVE = "обшивки",
		DATIVE = "обшивке",
		ACCUSATIVE = "обшивку",
		INSTRUMENTAL = "обшивкой",
		PREPOSITIONAL = "обшивке",
	)

/turf/simulated/floor/shuttle/plating/vox	//Vox skipjack plating
	initial_gas_mix = NITROGEN_ATMOS

/turf/simulated/floor/shuttle/transparent_floor
	icon_state = "transparent"
	transparent_floor = TURF_TRANSPARENT
	smoothing_groups = SMOOTH_GROUP_TRANSPARENT_FLOOR

/turf/simulated/floor/shuttle/transparent_floor/Initialize(mapload)
	. = ..()
	var/obj/O
	O = new()
	O.underlays.Add(src)
	underlays = O.underlays
	qdel(O)

/turf/simulated/floor/shuttle/transparent_floor/copyTurf(turf/T, after_flags = NONE)
	. = ..()
	T.transform = transform

//Оно даже не наследовалось от стандартного пола... Какой ужас...
/turf/simulated/floor/shuttle/objective_check		// Added this floor tile so that I have a seperate turf to check in the shuttle -- Polymorph
	name = "brig floor"       						// Also added it into the 2x3 brig area of the shuttle.
	icon_state = "floor4"

/turf/simulated/floor/shuttle/objective_check/get_ru_names()
	return alist(
		NOMINATIVE = "пол брига",
		GENITIVE = "пола брига",
		DATIVE = "полу брига",
		ACCUSATIVE = "пол брига",
		INSTRUMENTAL = "полом брига",
		PREPOSITIONAL = "поле брига",
	)

/turf/simulated/floor/shuttle/objective_check/vox	//Vox skipjack floors
	name = "skipjack floor"
	initial_gas_mix = NITROGEN_ATMOS

/turf/simulated/floor/shuttle/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/shuttle/almost_airless
	initial_gas_mix = ALMOST_AIRLESS_ATMOS
