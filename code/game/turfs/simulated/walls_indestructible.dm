/turf/simulated/wall/indestructible
	desc = "Практически неуязвима для традиционных методов уничтожения."
	explosion_block = 50
	explosion_vertical_block = 50
	icon = 'icons/turf/walls.dmi'
	icon_state = "riveted"
	smooth = NONE

/turf/simulated/wall/indestructible/dismantle_wall(devastated = 0, explode = 0)
	return

/turf/simulated/wall/indestructible/take_damage(dam)
	return

/turf/simulated/wall/indestructible/welder_act()
	return

/turf/simulated/wall/indestructible/ex_act(severity, target)
	return

/turf/simulated/wall/indestructible/blob_act(obj/structure/blob/B)
	return

/turf/simulated/wall/indestructible/singularity_act()
	return

/turf/simulated/wall/indestructible/singularity_pull(atom/singularity, current_size)
	return

/turf/simulated/wall/indestructible/narsie_act()
	return

/turf/simulated/wall/indestructible/ratvar_act()
	return

/turf/simulated/wall/indestructible/burn_down()
	return

/turf/simulated/wall/indestructible/attackby(obj/item/I, mob/user, params)
	return ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/wall/indestructible/attack_hand(mob/user)
	return

/turf/simulated/wall/indestructible/attack_animal(mob/living/simple_animal/M)
	return

/turf/simulated/wall/indestructible/mech_melee_attack(obj/mecha/mech, obj/item/mecha_parts/mecha_equipment/selected_module = null)
	return

/turf/simulated/wall/indestructible/rpd_act(mob/user, obj/item/rpd/our_rpd, mode)
	return

/turf/simulated/wall/indestructible/acid_act(acidpwr, acid_volume, acid_id)
	return

/turf/simulated/wall/indestructible/try_decon(obj/item/I, mob/user, params)
	return

/turf/simulated/wall/indestructible/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	balloon_alert(user, "нельзя деконструировать!")
	return RCD_NO_ACT

/turf/simulated/wall/indestructible/thermitemelt(mob/user, time)
	return

/turf/simulated/wall/indestructible/fakeglass
	name = "window"
	icon = 'icons/turf/walls/fake_glass.dmi'
	icon_state = "fake_glass"
	base_icon_state = "fake_glass"
	opacity = FALSE
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_WINDOW_FULLTILE
	smoothing_groups = SMOOTH_GROUP_WINDOW_FULLTILE

/turf/simulated/wall/indestructible/fakeglass/get_ru_names()
	return alist(
		NOMINATIVE = "окно",
		GENITIVE = "окна",
		DATIVE = "окну",
		ACCUSATIVE = "окно",
		INSTRUMENTAL = "окном",
		PREPOSITIONAL = "окне",
	)

/turf/simulated/wall/indestructible/fakeglass/brass
	icon = 'icons/obj/smooth_structures/clockwork_window.dmi'
	icon_state = "clockwork_window-0"
	base_icon_state = "clockwork_window"
	canSmoothWith = SMOOTH_GROUP_WINDOW_FULLTILE_BRONZE
	smoothing_groups = SMOOTH_GROUP_WINDOW_FULLTILE_BRONZE

/turf/simulated/wall/indestructible/fakeglass/brass/showcase
	color = "#ff00fb"

/turf/simulated/wall/indestructible/fakeglass/brass/showcase/get_ru_names()
	return alist(
		NOMINATIVE = "витрина",
		GENITIVE = "витрины",
		DATIVE = "витрине",
		ACCUSATIVE = "витрину",
		INSTRUMENTAL = "витриной",
		PREPOSITIONAL = "витрине",
	)

/turf/simulated/wall/indestructible/reinforced
	name = "reinforced wall"
	desc = "Огромный кусок укреплённого металла, используемый для разделения помещений."
	icon = 'icons/turf/walls/reinforced_wall.dmi'
	icon_state = "r_wall-0"
	base_icon_state = "r_wall"
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/indestructible/reinforced/get_ru_names()
	return alist(
		NOMINATIVE = "укреплённая стена",
		GENITIVE = "укреплённой стены",
		DATIVE = "укреплённой стене",
		ACCUSATIVE = "укреплённую стену",
		INSTRUMENTAL = "укреплённой стеной",
		PREPOSITIONAL = "укреплённой стене",
	)

/turf/simulated/wall/indestructible/reinforced/rusted
	name = "rusted reinforced wall"
	desc = "Огромный кусок ржавого укреплённого металла."
	icon = 'icons/turf/walls/rusty_reinforced_wall.dmi'
	icon_state = "rusty_reinforced_wall-0"
	base_icon_state = "rusty_reinforced_wall"

/turf/simulated/wall/indestructible/reinforced/rusted/get_ru_names()
	return alist(
		NOMINATIVE = "ржавая укреплённая стена",
		GENITIVE = "ржавой укреплённой стены",
		DATIVE = "ржавой укреплённой стене",
		ACCUSATIVE = "ржавую укреплённую стену",
		INSTRUMENTAL = "ржавой укреплённой стеной",
		PREPOSITIONAL = "ржавой укреплённой стене",
	)

/turf/simulated/wall/indestructible/wood
	name = "wooden wall"
	desc = "Стена с деревянной обшивкой, защищающая от любых способов разрушения. Отличается высокой жёсткостью."
	icon = 'icons/turf/walls/wood_wall.dmi'
	icon_state = "wood_wall-0"
	base_icon_state = "wood_wall"
	canSmoothWith = SMOOTH_GROUP_WOOD_WALLS
	smoothing_groups = SMOOTH_GROUP_WOOD_WALLS
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/indestructible/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянная стена",
		GENITIVE = "деревянной стены",
		DATIVE = "деревянной стене",
		ACCUSATIVE = "деревянную стену",
		INSTRUMENTAL = "деревянной стеной",
		PREPOSITIONAL = "деревянной стене",
	)

/turf/simulated/wall/indestructible/fakedoor
	name = "airlock"
	icon = 'icons/obj/doors/airlocks/hatch/maintenance.dmi'
	icon_state = "closed"

/turf/simulated/wall/indestructible/fakedoor/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз",
		GENITIVE = "шлюза",
		DATIVE = "шлюзу",
		ACCUSATIVE = "шлюз",
		INSTRUMENTAL = "шлюзом",
		PREPOSITIONAL = "шлюзе",
	)

/turf/simulated/wall/indestructible/fakedoor/hatch
	icon = 'icons/obj/doors/airlocks/hatch/centcom.dmi'

/turf/simulated/wall/indestructible/necropolis
	name = "necropolis wall"
	desc = "На вид непреодолимая стена."
	icon_state = "necro"
	baseturf = /turf/simulated/wall/indestructible/necropolis

/turf/simulated/wall/indestructible/necropolis/get_ru_names()
	return alist(
		NOMINATIVE = "стена некрополя",
		GENITIVE = "стены некрополя",
		DATIVE = "стене некрополя",
		ACCUSATIVE = "стену некрополя",
		INSTRUMENTAL = "стеной некрополя",
		PREPOSITIONAL = "стене некрополя",
	)

/turf/simulated/wall/indestructible/boss
	desc = "Толстая, на вид неразрушимая каменная стена."
	icon = 'icons/turf/walls/boss_wall.dmi'
	icon_state = "wall"
	canSmoothWith = SMOOTH_GROUP_BOSS_WALLS
	baseturf = /turf/simulated/floor/plating/asteroid/basalt
	smooth = SMOOTH_BITMASK
	base_icon_state = "boss_wall"
	smoothing_groups = SMOOTH_GROUP_BOSS_WALLS

/turf/simulated/wall/indestructible/boss/see_through
	opacity = FALSE

/turf/simulated/wall/indestructible/hierophant
	desc = "Стена из странного металла. Квадраты на ней пульсируют в предсказуемом ритме."
	icon = 'icons/turf/walls/hierophant_wall.dmi'
	icon_state = "wall"
	base_icon_state = "hierophant_wall"
	smooth = SMOOTH_BITMASK
	smoothing_groups = SMOOTH_GROUP_HIERO_WALL
	canSmoothWith = SMOOTH_GROUP_HIERO_WALL

/turf/simulated/wall/indestructible/uranium
	name = "uranium wall"
	desc = "Стена с урановым покрытием. Вероятно, это плохая идея."
	icon = 'icons/turf/walls/uranium_wall.dmi'
	icon_state = "uranium"
	base_icon_state = "uranium_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_URANIUM_WALLS
	smoothing_groups = SMOOTH_GROUP_URANIUM_WALLS

/turf/simulated/wall/indestructible/uranium/get_ru_names()
	return alist(
		NOMINATIVE = "урановая стена",
		GENITIVE = "урановой стены",
		DATIVE = "урановой стене",
		ACCUSATIVE = "урановую стену",
		INSTRUMENTAL = "урановой стеной",
		PREPOSITIONAL = "урановой стене",
	)

/turf/simulated/wall/indestructible/metal
	desc = "Огромный кусок металла, используемый для разделения помещений."
	icon = 'icons/turf/walls/wall.dmi'
	icon_state = "wall"
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/indestructible/abductor
	name = "alien wall"
	desc = "Стена с покрытием из инопланетного сплава."
	icon_state = "alien1"

/turf/simulated/wall/indestructible/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетная стена",
		GENITIVE = "инопланетной стены",
		DATIVE = "инопланетной стене",
		ACCUSATIVE = "инопланетную стену",
		INSTRUMENTAL = "инопланетной стеной",
		PREPOSITIONAL = "инопланетной стене",
	)

/turf/simulated/wall/indestructible/abductor/normal
	icon_state = "abductor"
	icon = 'icons/turf/walls/abductor_wall.dmi'

/turf/simulated/wall/indestructible/titanium
	icon_state = "shuttle"
	icon = 'icons/turf/walls/shuttle/shuttle_wall.dmi'

/turf/simulated/wall/indestructible/splashscreen
	name = "Splash Screen"
	icon = 'config/title_screens/images/blank.png'
	icon_state = ""
	plane = SPLASHSCREEN_PLANE
	layer = SPLASHSCREEN_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	/// Pixel shifts below are needed to centrally position the black icon within the start area at compile-time. This icon used as a background for title screens with smaller resolutions than required.
	pixel_x = -288
	pixel_y = -224
	/// Currently used screen. Defined in SStitle.
	var/obj/effect/abstract/current_screen

/turf/simulated/wall/indestructible/snow
	name = "snow wall"
	icon = 'icons/turf/walls/snow_wall.dmi'
	icon_state = "snow"
	base_icon_state = "snow_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_WALLS_SNOW
	smoothing_groups = SMOOTH_GROUP_WALLS_SNOW

/turf/simulated/wall/indestructible/snow/get_ru_names()
	return alist(
		NOMINATIVE = "стена из снега",
		GENITIVE = "стены из снега",
		DATIVE = "стене из снега",
		ACCUSATIVE = "стену из снега",
		INSTRUMENTAL = "стеной из снега",
		PREPOSITIONAL = "стене из снега",
	)

/turf/simulated/wall/indestructible/gingerbread
	name = "gingerbread wall"
	icon = 'icons/turf/walls/gingerbread_wall.dmi'
	icon_state = "gingerbread"
	base_icon_state = "gingerbread_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_WALL_GINGERBREAD
	smoothing_groups = SMOOTH_GROUP_WALL_GINGERBREAD

/turf/simulated/wall/indestructible/gingerbread/get_ru_names()
	return alist(
		NOMINATIVE = "пряничная стена",
		GENITIVE = "пряничной стены",
		DATIVE = "пряничной стене",
		ACCUSATIVE = "пряничную стену",
		INSTRUMENTAL = "пряничной стеной",
		PREPOSITIONAL = "пряничной стене",
	)

/turf/simulated/wall/indestructible/rock
	name = "rock"
	icon_state = "rock"

/turf/simulated/wall/indestructible/rock/get_ru_names()
	return alist(
		NOMINATIVE = "камень",
		GENITIVE = "камня",
		DATIVE = "камню",
		ACCUSATIVE = "камень",
		INSTRUMENTAL = "камнем",
		PREPOSITIONAL = "камне",
	)

/turf/simulated/wall/indestructible/rock/dark
	color = "#91857C"

/turf/simulated/wall/indestructible/reinforced_rock
	name = "reinforced rock wall"
	desc = "Плотное скопление вулканических булыжников. Очень твёрдое."
	icon = 'icons/turf/walls/reinforced_rock.dmi'
	icon_state = "porous_rock"
	base_icon_state = "porous_rock"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_REINFORCED_ROCK_WALLS
	smoothing_groups = SMOOTH_GROUP_REINFORCED_ROCK_WALLS

/turf/simulated/wall/indestructible/reinforced_rock/get_ru_names()
	return alist(
		NOMINATIVE = "укрепленная каменная стена",
		GENITIVE = "укрепленной каменной стены",
		DATIVE = "укрепленной каменной стене",
		ACCUSATIVE = "укрепленную каменную стену",
		INSTRUMENTAL = "укрепленной каменной стеной",
		PREPOSITIONAL = "укрепленной каменной стене",
	)

/turf/simulated/wall/indestructible/sandstone
	name = "sandstone wall"
	desc = "Стена с покрытием из песчаника"
	icon = 'icons/turf/walls/sandstone_wall.dmi'
	icon_state = "sandstone"
	base_icon_state = "sandstone_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_SANDSTONE_WALLS
	smoothing_groups = SMOOTH_GROUP_SANDSTONE_WALLS

/turf/simulated/wall/indestructible/sandstone/get_ru_names()
	return alist(
		NOMINATIVE = "песчаниковая стена",
		GENITIVE = "песчаниковой стены",
		DATIVE = "песчаниковой стене",
		ACCUSATIVE = "песчаниковую стену",
		INSTRUMENTAL = "песчаниковой стеной",
		PREPOSITIONAL = "песчаниковой стене",
	)

/turf/simulated/wall/indestructible/sandstone_wall_n
	name = "sandstone brick wall"
	desc = "Древняя стена, состоящая из аккуратно выложенных кирпичей."
	icon = 'icons/turf/walls/sandstone_wall_n.dmi'
	icon_state = "sandstone_n"
	base_icon_state = "sandstone_n"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_SANDSTONE_WALL_N
	smoothing_groups = SMOOTH_GROUP_SANDSTONE_WALL_N

/turf/simulated/wall/indestructible/sandstone_wall_n/get_ru_names()
	return alist(
		NOMINATIVE = "кирпичная стена из песчаника",
		GENITIVE = "кирпичной стены из песчаника",
		DATIVE = "кирпичной стене из песчаника",
		ACCUSATIVE = "кирпичную стену из песчаника",
		INSTRUMENTAL = "кирпичной стеной из песчаника",
		PREPOSITIONAL = "кирпичной стене из песчаника",
	)

/turf/simulated/wall/indestructible/iron
	name = "rough metal wall"
	desc = "Стена с грубым металлическим покрытием."
	icon = 'icons/turf/walls/iron_wall.dmi'
	icon_state = "iron"
	base_icon_state = "iron_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_IRON_WALLS
	smoothing_groups = SMOOTH_GROUP_IRON_WALLS

/turf/simulated/wall/indestructible/iron/get_ru_names()
	return alist(
		NOMINATIVE = "грубая металлическая стена",
		GENITIVE = "грубой металлической стены",
		DATIVE = "грубой металлической стене",
		ACCUSATIVE = "грубую металлическую стену",
		INSTRUMENTAL = "грубой металлической стеной",
		PREPOSITIONAL = "грубой металлической стене",
	)

/turf/simulated/wall/indestructible/bananium
	name = "bananium wall"
	desc = "Стена с покрытием из бананиума. Хонк!"
	icon = 'icons/turf/walls/bananium_wall.dmi'
	icon_state = "bananium"
	base_icon_state = "bananium_wall"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_BANANIUM_WALLS
	smoothing_groups = SMOOTH_GROUP_BANANIUM_WALLS

/turf/simulated/wall/indestructible/bananium/get_ru_names()
	return alist(
		NOMINATIVE = "бананиумная стена",
		GENITIVE = "бананиумной стены",
		DATIVE = "бананиумной стене",
		ACCUSATIVE = "бананиумную стену",
		INSTRUMENTAL = "бананиумной стеной",
		PREPOSITIONAL = "бананиумной стене",
	)

/turf/simulated/wall/indestructible/cult
	name = "runed metal wall"
	desc = "Холодная металлическая стена, усеянная неразборчивыми символами. Их изучение заставляет голову гудеть"
	icon = 'icons/turf/walls/cult_wall.dmi'
	icon_state = "cult"
	canSmoothWith = null
	smoothing_groups = null

/turf/simulated/wall/indestructible/cult/get_ru_names()
	return alist(
		NOMINATIVE = "рунная металлическая стена",
		GENITIVE = "рунной металлической стены",
		DATIVE = "рунной металлической стене",
		ACCUSATIVE = "рунную металлическую стену",
		INSTRUMENTAL = "рунной металлической стеной",
		PREPOSITIONAL = "рунной металлической стене",
	)

/turf/simulated/wall/indestructible/mineral_rock
	name = "rock"
	icon = 'icons/turf/smoothrocks.dmi'
	icon_state = "smoothrocks-0"
	base_icon_state = "smoothrocks"
	smooth = SMOOTH_BITMASK
	canSmoothWith = SMOOTH_GROUP_MINERAL_WALLS
	smoothing_groups = SMOOTH_GROUP_MINERAL_WALLS

/turf/simulated/wall/indestructible/mineral_rock/get_ru_names()
	return alist(
		NOMINATIVE = "камень",
		GENITIVE = "камня",
		DATIVE = "камню",
		ACCUSATIVE = "камень",
		INSTRUMENTAL = "камнем",
		PREPOSITIONAL = "камне",
	)

/turf/simulated/wall/indestructible/mineral_rock/Initialize(mapload)
	var/matrix/M = new
	//M.Translate(-4, -4)
	transform = M
	. = ..()

/turf/simulated/wall/indestructible/invisible
	name = "Deep space"
	desc = "Deep space nothing"
	icon = null
	icon_state = null

// used with /effect/view_portal in order to get rid of dynamic lighting.
/turf/simulated/wall/indestructible/invisible/view_portal
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/turf/simulated/wall/indestructible/bingle
	name = "Bingle Pit wall"
	desc = "Оно... синее. Это всё, что приходит вам в голову. Вы не уверены, что это вообще можно разрушить."
	icon = 'icons/turf/walls/bingle.dmi'
	icon_state = "wall-0"
	smooth = SMOOTH_BITMASK

/turf/simulated/wall/indestructible/bingle/get_ru_names()
	return alist(
		NOMINATIVE = "яма Бинглов",
		GENITIVE = "ямы Бинглов",
		DATIVE = "яме Бинглов",
		ACCUSATIVE = "яму Бинглов",
		INSTRUMENTAL = "ямой Бинглов",
		PREPOSITIONAL = "яме Бинглов",
	)

/turf/simulated/wall/indestructible/opsglass
	name = "window"
	icon = 'icons/obj/smooth_structures/plastitanium_window.dmi'
	icon_state = "plastitanium_window-0"
	base_icon_state = "plastitanium_window"
	opacity = FALSE
	smoothing_groups = SMOOTH_GROUP_SHUTTLE_PARTS + SMOOTH_GROUP_WINDOW_FULLTILE_PLASTITANIUM + SMOOTH_GROUP_PLASTITANIUM_WALLS
	canSmoothWith = SMOOTH_GROUP_WINDOW_FULLTILE_PLASTITANIUM + SMOOTH_GROUP_SYNDICATE_WALLS + SMOOTH_GROUP_PLASTITANIUM_WALLS

/turf/simulated/wall/indestructible/opsglass/get_ru_names()
	return alist(
		NOMINATIVE = "окно",
		GENITIVE = "окна",
		DATIVE = "окну",
		ACCUSATIVE = "окно",
		INSTRUMENTAL = "окном",
		PREPOSITIONAL = "окне",
	)

/turf/simulated/wall/indestructible/opsglass/Initialize(mapload)
	. = ..()
	icon_state = null
	underlays += mutable_appearance('icons/obj/structures.dmi', "grille")
	underlays += mutable_appearance('icons/turf/floors.dmi', "plating")

/turf/simulated/wall/indestructible/opsglass/limited_smooth
	smoothing_groups = SMOOTH_GROUP_WINDOW_FULLTILE_PLASTITANIUM
	canSmoothWith = SMOOTH_GROUP_WINDOW_FULLTILE_PLASTITANIUM

/turf/simulated/wall/indestructible/syndicate
	icon = 'icons/turf/walls/plastitanium_wall.dmi'
	icon_state = "plastitanium_wall-0"
	base_icon_state = "plastitanium_wall"
	smooth = SMOOTH_BITMASK | SMOOTH_DIAGONAL_CORNERS
	canSmoothWith = SMOOTH_GROUP_PLASTITANIUM_WALLS + SMOOTH_GROUP_AIRLOCK
	smoothing_groups = SMOOTH_GROUP_PLASTITANIUM_WALLS
