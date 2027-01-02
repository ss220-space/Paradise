/turf/simulated/wall/mineral
	name = "mineral wall"
	desc = "Этого не должно существовать"
	icon_state = ""
	canSmoothWith = null
	smooth = SMOOTH_TRUE
	abstract_type = /turf/simulated/wall/mineral

/turf/simulated/wall/mineral/add_debris_element()
	generate_debris_handler(DEBRIS_ROCK, -40, 5, 1)

/turf/simulated/wall/mineral/shuttleRotate(rotation)
	return // This override is needed to properly rotate the object when on a shuttle that is rotated.

/turf/simulated/wall/mineral/gold
	name = "gold wall"
	desc = "Стена с золотым покрытием. Шик!"
	icon = 'icons/turf/walls/gold_wall.dmi'
	icon_state = "gold"
	sheet_type = /obj/item/stack/sheet/mineral/gold
	explosion_block = 0 //gold is a soft metal you dingus.
	base_icon_state = "gold_wall"
	canSmoothWith = SMOOTH_GROUP_GOLD_WALLS
	smoothing_groups = SMOOTH_GROUP_GOLD_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/gold/get_ru_names()
	return alist(
		NOMINATIVE = "золотая стена",
		GENITIVE = "золотой стены",
		DATIVE = "золотой стене",
		ACCUSATIVE = "золотую стену",
		INSTRUMENTAL = "золотой стеной",
		PREPOSITIONAL = "золотой стене",
	)

/turf/simulated/wall/mineral/silver
	name = "silver wall"
	desc = "Стена с серебряным покрытием. Блестит!"
	icon = 'icons/turf/walls/silver_wall.dmi'
	icon_state = "silver"
	sheet_type = /obj/item/stack/sheet/mineral/silver
	base_icon_state = "silver_wall"
	canSmoothWith = SMOOTH_GROUP_SILVER_WALLS
	smoothing_groups = SMOOTH_GROUP_SILVER_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/silver/get_ru_names()
	return alist(
		NOMINATIVE = "серебряная стена",
		GENITIVE = "серебряной стены",
		DATIVE = "серебряной стене",
		ACCUSATIVE = "серебряную стену",
		INSTRUMENTAL = "серебряной стеной",
		PREPOSITIONAL = "серебряной стене",
	)

/turf/simulated/wall/mineral/diamond
	name = "diamond wall"
	desc = "Стена с алмазным покрытием. Ты чудовище."
	icon = 'icons/turf/walls/diamond_wall.dmi'
	icon_state = "diamond"
	sheet_type = /obj/item/stack/sheet/mineral/diamond
	explosion_block = 3
	base_icon_state = "diamond_wall"
	canSmoothWith = SMOOTH_GROUP_DIAMOND_WALLS
	smoothing_groups = SMOOTH_GROUP_DIAMOND_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/diamond/get_ru_names()
	return alist(
		NOMINATIVE = "алмазная стена",
		GENITIVE = "алмазной стены",
		DATIVE = "алмазной стене",
		ACCUSATIVE = "алмазную стену",
		INSTRUMENTAL = "алмазной стеной",
		PREPOSITIONAL = "алмазной стене",
	)

/turf/simulated/wall/mineral/bananium
	name = "bananium wall"
	desc = "Стена с покрытием из бананиума. Хонк!"
	icon = 'icons/turf/walls/bananium_wall.dmi'
	icon_state = "bananium_wall-0"
	base_icon_state = "bananium_wall"
	sheet_type = /obj/item/stack/sheet/mineral/bananium
	canSmoothWith = SMOOTH_GROUP_BANANIUM_WALLS
	smoothing_groups = SMOOTH_GROUP_BANANIUM_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/bananium/get_ru_names()
	return alist(
		NOMINATIVE = "бананиумная стена",
		GENITIVE = "бананиумной стены",
		DATIVE = "бананиумной стене",
		ACCUSATIVE = "бананиумную стену",
		INSTRUMENTAL = "бананиумной стеной",
		PREPOSITIONAL = "бананиумной стене",
	)

/turf/simulated/wall/mineral/sandstone
	name = "sandstone wall"
	desc = "Стена с покрытием из песчаника."
	icon = 'icons/turf/walls/sandstone_wall.dmi'
	icon_state = "sandstone"
	sheet_type = /obj/item/stack/sheet/mineral/sandstone
	explosion_block = 0
	base_icon_state = "sandstone_wall"
	canSmoothWith = SMOOTH_GROUP_SANDSTONE_WALLS
	smoothing_groups = SMOOTH_GROUP_SANDSTONE_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/sandstone/get_ru_names()
	return alist(
		NOMINATIVE = "песчаниковая стена",
		GENITIVE = "песчаниковой стены",
		DATIVE = "песчаниковой стене",
		ACCUSATIVE = "песчаниковую стену",
		INSTRUMENTAL = "песчаниковой стеной",
		PREPOSITIONAL = "песчаниковой стене",
	)

/turf/simulated/wall/mineral/uranium
	name = "uranium wall"
	desc = "Стена с урановым покрытием. Вероятно, это плохая идея."
	icon = 'icons/turf/walls/uranium_wall.dmi'
	icon_state = "uranium"
	sheet_type = /obj/item/stack/sheet/mineral/uranium
	base_icon_state = "uranium_wall"
	canSmoothWith = SMOOTH_GROUP_URANIUM_WALLS
	smoothing_groups = SMOOTH_GROUP_URANIUM_WALLS
	smooth = SMOOTH_BITMASK
	/// Mutex to prevent infinite recursion when propagating radiation pulses
	var/active = null
	/// The last time a radiation pulse was performed
	var/last_event = 0

/turf/simulated/wall/mineral/uranium/get_ru_names()
	return alist(
		NOMINATIVE = "урановая стена",
		GENITIVE = "урановой стены",
		DATIVE = "урановой стене",
		ACCUSATIVE = "урановую стену",
		INSTRUMENTAL = "урановой стеной",
		PREPOSITIONAL = "урановой стене",
	)

/turf/simulated/wall/mineral/uranium/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_PROPAGATE_RAD_PULSE, PROC_REF(radiate))

/turf/simulated/wall/mineral/uranium/proc/radiate()
	SIGNAL_HANDLER

	if(active)
		return

	if(world.time <= last_event + 1.5 SECONDS)
		return

	active = TRUE
	radiation_pulse(
		src,
		max_range = 3,
		threshold = RAD_LIGHT_INSULATION,
		chance = URANIUM_IRRADIATION_CHANCE,
		minimum_exposure_time = URANIUM_RADIATION_MINIMUM_EXPOSURE_TIME,
	)
	propagate_radiation_pulse()
	last_event = world.time
	active = FALSE

/turf/simulated/wall/mineral/uranium/attack_hand(mob/user, list/modifiers)
	radiate()
	return ..()

/turf/simulated/wall/mineral/uranium/attackby(obj/item/W, mob/user, list/modifiers)
	radiate()
	return ..()

/turf/simulated/wall/mineral/uranium/Bumped(atom/movable/movable_atom)
	radiate()
	return ..()

/turf/simulated/wall/mineral/plasma
	name = "plasma wall"
	desc = "Стена с плазменным покрытием. Это определённо плохая идея."
	icon = 'icons/turf/walls/plasma_wall.dmi'
	icon_state = "plasma"
	sheet_type = /obj/item/stack/sheet/mineral/plasma
	base_icon_state = "plasma_wall"
	canSmoothWith = SMOOTH_GROUP_PLASMA_WALLS
	smoothing_groups = SMOOTH_GROUP_PLASMA_WALLS

/turf/simulated/wall/mineral/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "плазменная стена",
		GENITIVE = "плазменной стены",
		DATIVE = "плазменной стене",
		ACCUSATIVE = "плазменную стену",
		INSTRUMENTAL = "плазменной стеной",
		PREPOSITIONAL = "плазменной стене",
	)

/turf/simulated/wall/mineral/plasma/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .
	if(I.get_temperature() <= 300)	//If the temperature of the object is over 300, then ignite
		return .
	. |= ATTACK_CHAIN_BLOCKED_ALL
	add_attack_logs(user, src, "Ignited using [I]", ATKLOG_FEW)
	investigate_log("was [span_warning("ignited")] by [key_name_log(user)]",INVESTIGATE_ATMOS)
	ignite(I.get_temperature())

/turf/simulated/wall/mineral/plasma/welder_act(mob/user, obj/item/I)
	if(I.tool_enabled)
		ignite(2500) //The number's big enough
		user.visible_message(span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] поджига[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]!"), \
							span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] распадается на облако плазмы!"))
		add_attack_logs(user, src, "Ignited using [I]", ATKLOG_FEW)
		investigate_log("was [span_warning("ignited")] by [key_name_log(user)]",INVESTIGATE_ATMOS)

/turf/simulated/wall/mineral/plasma/proc/PlasmaBurn(temperature)
	new girder_type(src)
	ChangeTurf(/turf/simulated/floor/plating)
	atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, 400, PLASMA_HEAT_TEMP))

/turf/simulated/wall/mineral/plasma/temperature_expose(exposed_temperature, exposed_volume)//Doesn't fucking work because walls don't interact with air :(
	..()
	if(temperature > 300)
		PlasmaBurn(temperature)

/turf/simulated/wall/mineral/plasma/proc/ignite(exposed_temperature)
	if(exposed_temperature > 300)
		PlasmaBurn(exposed_temperature)

/turf/simulated/wall/mineral/plasma/bullet_act(obj/projectile/Proj)
	if(Proj.damage == 0)//lasertag guns and so on don't set off plasma anymore. can't use nodamage here because lasertag guns actually don't have it.
		return
	if(istype(Proj,/obj/projectile/beam))
		PlasmaBurn(2500)
	else if(istype(Proj,/obj/projectile/ion))
		PlasmaBurn(500)
	..()

/turf/simulated/wall/mineral/alien
	name = "alien wall"
	desc = "Странно выглядящая инопланетная стена."
	icon = 'icons/turf/walls/plasma_wall.dmi'
	icon_state = "plasma_wall-0"
	base_icon_state = "plasma_wall"
	canSmoothWith = SMOOTH_GROUP_PLASMA_WALLS
	smoothing_groups = SMOOTH_GROUP_PLASMA_WALLS
	sheet_type = /obj/item/stack/sheet/mineral/abductor

/turf/simulated/wall/mineral/alien/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетная стена",
		GENITIVE = "инопланетной стены",
		DATIVE = "инопланетной стене",
		ACCUSATIVE = "инопланетную стену",
		INSTRUMENTAL = "инопланетной стеной",
		PREPOSITIONAL = "инопланетной стене",
	)

/turf/simulated/wall/mineral/wood
	name = "wooden wall"
	desc = "Стена с деревянным покрытием. Жёсткая."
	icon = 'icons/turf/walls/wood_wall.dmi'
	icon_state = "wood_wall-0"
	base_icon_state = "wood_wall"
	canSmoothWith = SMOOTH_GROUP_WOOD_WALLS
	smoothing_groups = SMOOTH_GROUP_WOOD_WALLS
	smooth = SMOOTH_BITMASK
	sheet_type = /obj/item/stack/sheet/wood
	hardness = 70
	explosion_block = 0

/turf/simulated/wall/mineral/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянная стена",
		GENITIVE = "деревянной стены",
		DATIVE = "деревянной стене",
		ACCUSATIVE = "деревянную стену",
		INSTRUMENTAL = "деревянной стеной",
		PREPOSITIONAL = "деревянной стене",
	)

/turf/simulated/wall/mineral/wood/add_debris_element()
	generate_debris_handler(DEBRIS_WOOD, -40, 5)

/turf/simulated/wall/mineral/wood/try_decon(obj/item/I, mob/user, params)
	if(I.sharp && I.force)
		var/duration = (48 / I.force) * 2 //In seconds, for now.
		if(istype(I, /obj/item/hatchet) || istype(I, /obj/item/twohanded/fireaxe))
			duration /= 4 //Much better with hatchets and axes.
		if(do_after(user, duration * I.toolspeed, src, category = DA_CAT_TOOL))
			dismantle_wall(FALSE, FALSE)
			return TRUE
		return FALSE
	return ..()

/turf/simulated/wall/mineral/wood/nonmetal
	desc = "Цельная деревянная стена. Она немного слабее стены из металла."
	girder_type = /obj/structure/barricade/wooden
	hardness = 50

/turf/simulated/wall/mineral/iron
	name = "rough metal wall"
	desc = "Стена с грубым металлическим покрытием."
	icon = 'icons/turf/walls/iron_wall.dmi'
	icon_state = "iron"
	sheet_type = /obj/item/stack/rods
	sheet_amount = 5
	base_icon_state = "iron_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_IRON_WALLS
	smoothing_groups = SMOOTH_GROUP_IRON_WALLS

/turf/simulated/wall/mineral/iron/get_ru_names()
	return alist(
		NOMINATIVE = "грубая металлическая стена",
		GENITIVE = "грубой металлической стены",
		DATIVE = "грубой металлической стене",
		ACCUSATIVE = "грубую металлическую стену",
		INSTRUMENTAL = "грубой металлической стеной",
		PREPOSITIONAL = "грубой металлической стене",
	)

/turf/simulated/wall/mineral/abductor
	name = "alien wall"
	desc = "Стена с покрытием из инопланетного сплава."
	icon = 'icons/turf/walls/abductor_wall.dmi'
	icon_state = "abductor_wall-0"
	base_icon_state = "abductor_wall"
	smooth = SMOOTH_BITMASK | SMOOTH_DIAGONAL_CORNERS
	sheet_type = /obj/item/stack/sheet/mineral/abductor
	explosion_block = 3
	canSmoothWith = SMOOTH_GROUP_ABDUCTOR_WALLS
	smoothing_groups = SMOOTH_GROUP_ABDUCTOR_WALLS

/turf/simulated/wall/mineral/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетная стена",
		GENITIVE = "инопланетной стены",
		DATIVE = "инопланетной стене",
		ACCUSATIVE = "инопланетную стену",
		INSTRUMENTAL = "инопланетной стеной",
		PREPOSITIONAL = "инопланетной стене",
	)

/turf/simulated/wall/mineral/abductor/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/wall_regenerate)

/turf/simulated/wall/mineral/gingerbread
	name = "gingerbread wall"
	desc = "Даже не пытайтесь её укусить!"
	icon = 'icons/turf/walls/gingerbread_wall.dmi'
	icon_state = "gingerbread"
	sheet_amount = 5
	sheet_type = /obj/item/stack/sheet/gingerbread
	base_icon_state = "gingerbread_wall"
	canSmoothWith = SMOOTH_GROUP_WALL_GINGERBREAD
	smoothing_groups = SMOOTH_GROUP_WALL_GINGERBREAD

/turf/simulated/wall/mineral/gingerbread/get_ru_names()
	return alist(
		NOMINATIVE = "пряничная стена",
		GENITIVE = "пряничной стены",
		DATIVE = "пряничной стене",
		ACCUSATIVE = "пряничную стену",
		INSTRUMENTAL = "пряничной стеной",
		PREPOSITIONAL = "пряничной стене",
	)

/////////////////////Titanium walls/////////////////////

/turf/simulated/wall/mineral/titanium //has to use this path due to how building walls works
	name = "wall"
	desc = "Лёгкая титановая стена, используемая в шаттлах."
	icon = 'icons/turf/walls/shuttle/shuttle_wall.dmi'
	icon_state = "shuttle-0"
	base_icon_state = "shuttle"
	explosion_block = 3
	flags_ricochet = RICOCHET_SHINY | RICOCHET_HARD | RICOCHET_BALLISTIC | RICOCHET_SPECIAL
	sheet_type = /obj/item/stack/sheet/mineral/titanium
	smooth = SMOOTH_BITMASK | SMOOTH_DIAGONAL_CORNERS
	canSmoothWith = SMOOTH_GROUP_TITANIUM_WALLS + SMOOTH_GROUP_WINDOW_FULLTILE_SHUTTLE + SMOOTH_GROUP_AIRLOCK
	smoothing_groups = SMOOTH_GROUP_TITANIUM_WALLS

/turf/simulated/wall/mineral/titanium/get_ru_names()
	return alist(
		NOMINATIVE = "стена",
		GENITIVE = "стены",
		DATIVE = "стене",
		ACCUSATIVE = "стену",
		INSTRUMENTAL = "стеной",
		PREPOSITIONAL = "стене",
	)

/turf/simulated/wall/mineral/titanium/nodiagonal //currently broken, do not use
	smooth = SMOOTH_BITMASK
	icon_state = "shuttle_nd"

/turf/simulated/wall/mineral/titanium/nosmooth
	icon = 'icons/turf/shuttle/shuttle.dmi'
	icon_state = "wall"
	smooth = NONE

/turf/simulated/wall/mineral/titanium/overspace
	icon_state = "overspace"
	fixed_underlay = list("space"=1)

//sub-type to be used for interior shuttle walls
//won't get an underlay of the destination turf on shuttle move
/turf/simulated/wall/mineral/titanium/interior/copyTurf(turf/T, after_flags = NONE)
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
		T.dir = dir
	T.transform = transform
	return T

/turf/simulated/wall/mineral/titanium/copyTurf(turf/T, after_flags = NONE)
	. = ..()
	T.transform = transform

/turf/simulated/wall/mineral/titanium/survival
	name = "pod wall"
	desc = "Легко сжимаемая стена, используемая для временного укрытия."
	icon = 'icons/turf/walls/survival_pod_walls.dmi'
	icon_state = "smooth"
	base_icon_state = "survival_pod_walls"
	canSmoothWith = SMOOTH_GROUP_SURVIVAL_TITANIUM_WALLS + SMOOTH_GROUP_WINDOW_FULLTILE + SMOOTH_GROUP_WINDOW_FULLTILE_SHUTTLE + SMOOTH_GROUP_AIRLOCK
	smoothing_groups = SMOOTH_GROUP_SURVIVAL_TITANIUM_WALLS

/turf/simulated/wall/mineral/titanium/survival/get_ru_names()
	return alist(
		NOMINATIVE = "стена капсулы",
		GENITIVE = "стены капсулы",
		DATIVE = "стене капсулы",
		ACCUSATIVE = "стену капсулы",
		INSTRUMENTAL = "стеной капсулы",
		PREPOSITIONAL = "стене капсулы",
	)

/turf/simulated/wall/mineral/titanium/survival/nodiagonal
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/titanium/survival/pod

//undeconstructable type for derelict
//these walls are undeconstructable/unthermitable
/turf/simulated/wall/mineral/titanium/nodecon
	name = "russian wall"
	desc = "Как обычный титан, но способна отражать капиталистических агрессоров."

/turf/simulated/wall/mineral/titanium/nodecon/get_ru_names()
	return alist(
		NOMINATIVE = "русская стена",
		GENITIVE = "русской стены",
		DATIVE = "русской стене",
		ACCUSATIVE = "русскую стену",
		INSTRUMENTAL = "русской стеной",
		PREPOSITIONAL = "русской стене",
	)

/turf/simulated/wall/mineral/titanium/nodecon/tileblend
	fixed_underlay = list("icon"='icons/turf/floors.dmi', "icon_state"="darkredfull")

/turf/simulated/wall/mineral/titanium/nodecon/nodiagonal
	smooth = SMOOTH_BITMASK
	icon_state = "shuttle_nd"

/turf/simulated/wall/mineral/titanium/nodecon/nosmooth
	smooth = NONE
	icon_state = "shuttle_ns"

//properties for derelict sub-type to prevent said deconstruction/thermiting
/turf/simulated/wall/mineral/titanium/nodecon/try_decon(obj/item/I, mob/user, params)
	return

/turf/simulated/wall/mineral/titanium/nodecon/thermitemelt(mob/user, time)
	return

/turf/simulated/wall/mineral/titanium/nodecon/burn_down()
	return

/turf/simulated/wall/mineral/titanium/nodecon/welder_act()
	return

/turf/simulated/wall/mineral/titanium/nodecon/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	balloon_alert(user, "нельзя деконструировать!")
	return RCD_NO_ACT

/////////////////////Plastitanium walls/////////////////////

/turf/simulated/wall/mineral/plastitanium
	name = "wall"
	desc = "Злая стена из плазмы и титана."
	icon = 'icons/turf/walls/plastitanium_wall.dmi'
	icon_state = "plastitanium_wall-0"
	base_icon_state = "plastitanium_wall"
	explosion_block = 4
	sheet_type = /obj/item/stack/sheet/mineral/plastitanium
	smooth = SMOOTH_BITMASK | SMOOTH_DIAGONAL_CORNERS
	smoothing_groups = SMOOTH_GROUP_PLASTITANIUM_WALLS
	canSmoothWith = SMOOTH_GROUP_PLASTITANIUM_WALLS

/turf/simulated/wall/mineral/plastitanium/get_ru_names()
	return alist(
		NOMINATIVE = "стена",
		GENITIVE = "стены",
		DATIVE = "стене",
		ACCUSATIVE = "стену",
		INSTRUMENTAL = "стеной",
		PREPOSITIONAL = "стене",
	)

/turf/simulated/wall/mineral/plastitanium/nodiagonal
	smooth = SMOOTH_BITMASK
	icon_state = "shuttle_nd"

/turf/simulated/wall/mineral/plastitanium/nosmooth
	icon = 'icons/turf/shuttle/shuttle.dmi'
	icon_state = "wall"
	smooth = NONE

/turf/simulated/wall/mineral/plastitanium/overspace
	icon_state = "overspace"
	fixed_underlay = list("space"=1)

/turf/simulated/wall/mineral/plastitanium/coated
	name = "coated wall"
	max_temperature = INFINITY
	icon_state = "shuttle_nd"
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/plastitanium/coated/get_ru_names()
	return alist(
		NOMINATIVE = "покрытая стена",
		GENITIVE = "покрытой стены",
		DATIVE = "покрытой стене",
		ACCUSATIVE = "покрытую стену",
		INSTRUMENTAL = "покрытой стеной",
		PREPOSITIONAL = "покрытой стене",
	)

/turf/simulated/wall/mineral/plastitanium/coated/Initialize(mapload)
	. = ..()
	desc += " Похоже, у неё есть дополнительная обшивка для защиты от жара."

/turf/simulated/wall/mineral/plastitanium/explosive
	var/explosive_wall_group = EXPLOSIVE_WALL_GROUP_SYNDICATE_BASE
	icon_state = "shuttle_nd"
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/mineral/plastitanium/explosive/Initialize(mapload)
	. = ..()
	GLOB.explosive_walls += src

/turf/simulated/wall/mineral/plastitanium/explosive/Destroy()
	GLOB.explosive_walls -= src
	return ..()

/turf/simulated/wall/mineral/plastitanium/explosive/proc/self_destruct()
	var/obj/item/bombcore/large/explosive_wall/bombcore = new(get_turf(src))
	bombcore.detonate()

/turf/simulated/wall/mineral/plastitanium/explosive/ex_act(severity, target)
	return

//have to copypaste this code
/turf/simulated/wall/mineral/plastitanium/interior/copyTurf(turf/T, after_flags = NONE)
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
		T.dir = dir
	T.transform = transform
	return T

/turf/simulated/wall/mineral/plastitanium/copyTurf(turf/T, after_flags = NONE)
	. = ..()
	T.transform = transform
