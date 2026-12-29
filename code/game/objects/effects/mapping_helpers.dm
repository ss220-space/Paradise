/// Set the baseturfs of every turf in the /area/ it is placed.
/obj/effect/baseturf_helper
	name = "baseturf editor"
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "standart"
	layer = POINT_LAYER

	var/baseturf

/obj/effect/baseturf_helper/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/baseturf_helper/LateInitialize()
	initialize_replacements()

/obj/effect/baseturf_helper/proc/initialize_replacements()
	var/area/thearea = get_area(src)
	for(var/turf/T in get_area_turfs(thearea, z))
		replace_baseturf(T)
	qdel(src)

/obj/effect/baseturf_helper/proc/replace_baseturf(turf/thing)
	if(thing.baseturf != thing.type)
		thing.baseturf = baseturf

/obj/effect/baseturf_helper/space
	name = "space baseturf editor"
	baseturf = /turf/space

/obj/effect/baseturf_helper/plating
	name = "plating baseturf editor"
	baseturf = /turf/simulated/floor/plating

/obj/effect/baseturf_helper/asteroid
	name = "asteroid baseturf editor"
	baseturf = /turf/simulated/floor/plating/asteroid

/obj/effect/baseturf_helper/asteroid/airless
	name = "asteroid airless baseturf editor"
	baseturf = /turf/simulated/floor/plating/asteroid/airless

/obj/effect/baseturf_helper/asteroid/basalt
	name = "asteroid basalt baseturf editor"
	baseturf = /turf/simulated/floor/plating/asteroid/basalt

/obj/effect/baseturf_helper/asteroid/snow
	name = "asteroid snow baseturf editor"
	baseturf = /turf/simulated/floor/plating/asteroid/snow

/obj/effect/baseturf_helper/beach/sand
	name = "beach sand baseturf editor"
	baseturf = /turf/simulated/floor/beach/sand

/obj/effect/baseturf_helper/beach/water
	name = "water baseturf editor"
	baseturf = /turf/simulated/floor/beach/water

/obj/effect/baseturf_helper/lava
	name = "lava baseturf editor"
	baseturf = /turf/simulated/floor/lava

/obj/effect/baseturf_helper/lava_land/surface
	name = "lavaland baseturf editor"
	baseturf = /turf/simulated/floor/lava/mapping_lava

/obj/effect/baseturf_helper/lava_land/surface/basalt
	name = "lavaland basalt baseturf editor"
	baseturf = /turf/simulated/floor/plating/asteroid/basalt/lava_land_surface

/obj/effect/mapping_helpers
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "standart"
	layer = 10
	var/late = FALSE

/obj/effect/mapping_helpers/Initialize(mapload)
	. = ..()
	return late ? INITIALIZE_HINT_LATELOAD : INITIALIZE_HINT_QDEL

//mapping helper to set the base_lighting_alpha and base_lighting_color of an area
/obj/effect/area_lighting_helper
	name = "area lighting helper"
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = ""
	plane = POINT_PLANE
	///What do we want to set lighting level to
	var/set_alpha = 200
	///What do we want to set the color to
	var/set_color = COLOR_WHITE

/obj/effect/area_lighting_helper/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/area_lighting_helper/LateInitialize()
	var/area/our_area = get_area(src)
	our_area?.set_base_lighting(set_color, set_alpha)
	qdel(src)

/obj/effect/area_lighting_helper/max_alpha
	set_alpha = 255

/obj/effect/area_lighting_helper/max_alpha_blue
	set_color = COLOR_BLUE_LIGHT
	set_alpha = 255

/obj/effect/mapping_helpers/airlock
	layer = DOOR_HELPER_LAYER
	late = TRUE
	var/list/blacklist = list(/obj/machinery/door/firedoor, /obj/machinery/door/poddoor, /obj/machinery/door/morgue)

/obj/effect/mapping_helpers/airlock/Initialize(mapload)
	. = ..()

	if(!mapload)
		log_world("[src] spawned outside of mapload!")
		return INITIALIZE_HINT_QDEL

/obj/effect/mapping_helpers/airlock/LateInitialize()
	. = ..()

	var/list/valid_airlocks = list()
	for(var/obj/machinery/door/door in get_turf(src))
		if(!is_type_in_list(door, blacklist))
			valid_airlocks += door

	if(length(valid_airlocks))
		for(var/obj/machinery/door/door as anything in valid_airlocks)
			payload(door)
	else
		log_world("[src] failed to find any valid airlocks at [AREACOORD(src)]")

	qdel(src)

/obj/effect/mapping_helpers/airlock/proc/payload(obj/machinery/door/airlock/airlock)
	return

/obj/effect/mapping_helpers/airlock/unres
	name = "airlock unresctricted side helper"
	icon_state = "airlock_unres_helper"

/obj/effect/mapping_helpers/airlock/unres/payload(obj/machinery/door/airlock/airlock)
	airlock.unres_sides ^= dir
	return ..()

/obj/effect/mapping_helpers/airlock/locked
	name = "airlock lock helper"
	icon_state = "airlock_locked_helper"

/obj/effect/mapping_helpers/airlock/locked/payload(obj/machinery/door/airlock/airlock)
	if(airlock.locked)
		log_world("### MAP WARNING, [src] at [AREACOORD(src)] tried to bolt [airlock] but it's already locked!")
		return

	airlock.locked = TRUE
	airlock.update_appearance(UPDATE_ICON)
	return ..()

/obj/effect/mapping_helpers/airlock/disable
	name = "airlock disable ai helper"
	icon_state = "airlock_ai_disable_helper"

/obj/effect/mapping_helpers/airlock/disable/payload(obj/machinery/door/airlock/airlock)
	if(airlock.aiDisabledIdScanner || !istype(airlock))
		log_world("### MAP WARNING, [src] at [AREACOORD(src)] tried to disable id [airlock] but it's already disabled!")
		return

	airlock.aiDisabledIdScanner = TRUE
	return ..()

/obj/effect/mapping_helpers/airlock/welded
	name = "airlock welded helper"
	icon_state = "airlock_welded_helper"

/obj/effect/mapping_helpers/airlock/welded/payload(obj/machinery/door/airlock/airlock)
	if(airlock.welded)
		log_world("### MAP WARNING, [src] at [AREACOORD(src)] tried to make [airlock] welded but it's already welded closed!")
		return

	airlock.welded = TRUE
	airlock.update_appearance(UPDATE_ICON)
	return ..()

/obj/effect/mapping_helpers/no_lava
	icon_state = "no_lava"

/obj/effect/mapping_helpers/no_lava/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	T.turf_flags |= NO_LAVA_GEN

/// Marks its tile as an atmos build spot, such as a circulator spot of a TEG build kit, so the pipe and unary device connection map tests skip it.
/obj/effect/mapping_helpers/atmos_build_spot
	name = "atmos build spot"
	icon_state = "blocker"

/obj/effect/mapping_helpers/atmos_build_spot/Initialize(mapload)
	. = ..()
	var/turf/spot = get_turf(src)
	if(spot)
		spot.turf_flags |= ATMOS_BUILD_SPOT

/obj/effect/mapping_helpers/light
	icon_state = "sunlight_helper"
	light_color = null
	light_range = 10

/obj/effect/mapping_helpers/light/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	T.light_color = light_color
	T.light_power = light_power
	T.light_range = light_range

/obj/effect/mapping_helpers/table_flip //used to flip tables. That's all.
	name = "Table flip"
	icon_state = "table_flip"
	late = TRUE //initialize table and loot first

/obj/effect/mapping_helpers/table_flip/LateInitialize()
	. = ..()
	var/obj/structure/table/to_flip = locate(/obj/structure/table) in get_turf(src)
	if(to_flip)
		if(to_flip.flipped)
			log_world("### MAP WARNING, [src] flip at [AREACOORD(src)] failed to apply (already flipped!)")
			qdel(src)
			return

		to_flip.flip(dir, throw_around = FALSE) //subsytems aren't ready for things go flying
	qdel(src)

// Used by mapmerge2 to denote the existence of a merge conflict (or when it has to complete a "best intent" merge where it dumps the movable contents of an old key and a new key on the same tile).
// We define it explicitly here to ensure that it shows up on the highest possible plane (while giving off a verbose icon) to aide mappers in resolving these conflicts.
// DO NOT USE THIS IN NORMAL MAPPING!!! Linters WILL fail.

/obj/merge_conflict_marker
	name = "Merge Conflict Marker - DO NOT USE"
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "merge_conflict_marker"
	desc = "If you are seeing this in-game: someone REALLY, REALLY, REALLY fucked up. Please make an issue report on GitHub or contact a coder as soon as possible."
	plane = POINT_LAYER

///We REALLY do not want un-addressed merge conflicts in maps for an inexhaustible list of reasons. This should help ensure that this will not be missed in case linters fail to catch it for any reason what-so-ever.
/obj/merge_conflict_marker/Initialize(mapload)
	. = ..()
	var/msg = "HEY, LISTEN!!! Merge Conflict Marker detected at [AREACOORD(src)]! Please manually address all potential merge conflicts!!!"
	warning(msg)
	to_chat(world, span_boldannounceooc("[msg]"))

// MARK: DAMAGE TURFS
/obj/effect/mapping_helpers/turfs

/obj/effect/mapping_helpers/turfs/Initialize(mapload)
	. = ..()
	var/turf/selected_turf = get_turf(src)
	if(!istype(selected_turf))
		return
	payload(selected_turf)

/obj/effect/mapping_helpers/turfs/proc/payload(turf/simulated/selected_turf)
	SHOULD_CALL_PARENT(FALSE)
	CRASH("root turf mapping_helper payload called")

/obj/effect/mapping_helpers/turfs/damage
	icon_state = "damaged"

/obj/effect/mapping_helpers/turfs/damage/payload(turf/simulated/selected_turf)
	selected_turf.break_tile()

/obj/effect/mapping_helpers/turfs/burn
	icon_state = "burned"

/obj/effect/mapping_helpers/turfs/burn/payload(turf/simulated/selected_turf)
	selected_turf.burn_tile()
