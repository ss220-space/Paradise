/turf/simulated/floor/plasteel
	icon_state = "floor"
	floor_tile = /obj/item/stack/tile/plasteel

/turf/simulated/floor/plasteel/broken_states()
	return list("damaged1", "damaged2", "damaged3", "damaged4", "damaged5")

/turf/simulated/floor/plasteel/burnt_states()
	return list("floorscorched1", "floorscorched2")

/turf/simulated/floor/plasteel/update_icon_state()
	if(!broken && !burnt)
		icon_state = icon_regular_floor
		dir = floor_regular_dir

/turf/simulated/floor/plasteel/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/plasteel/pressure_debug

/turf/simulated/floor/plasteel/pressure_debug/airless
	name = "airless floor"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/plasteel/pressure_debug/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(update_color)), 1, TIMER_LOOP)

/turf/simulated/floor/plasteel/pressure_debug/proc/update_color()
	var/datum/gas_mixture/air = get_air()
	var/ratio = min(1, air.return_pressure() / ONE_ATMOSPHERE)
	color = rgb(255 * (1 - ratio), 0, 255 * ratio)

/turf/simulated/floor/plasteel/airless
	name = "airless floor"
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/plasteel/airless/Initialize(mapload)
	. = ..()
	name = "floor"

/turf/simulated/floor/plasteel/airless/indestructible // For bomb testing range

/turf/simulated/floor/plasteel/airless/indestructible/ex_act(severity, target)
	return

/turf/simulated/floor/plasteel/goonplaque
	icon_state = "plaque"
	name = "Commemorative Plaque"
	desc = "\"Эта мемориальная доска установлена ​​в честь наших товарищей со станций G4407. Надеемся, что модель TG4407 сумеет соответствовать вашей славе и успеху.\"\nНиже, словно нацарапанные, виднеются грубые изображения метеора и космонавта. Космонавт смеется. Метеор взрывается."

/turf/simulated/floor/plasteel/goonplaque/get_ru_names()
	return alist(
		NOMINATIVE = "памятная доска",
		GENITIVE = "памятной доски",
		DATIVE = "памятной доске",
		ACCUSATIVE = "памятную доску",
		INSTRUMENTAL = "памятной доской",
		PREPOSITIONAL = "памятной доске",
	)

/turf/simulated/floor/plasteel/goonplaque

//TODO: Make subtypes for all normal turf icons
/turf/simulated/floor/plasteel/white
	icon_state = "white"
/turf/simulated/floor/plasteel/white/side
	icon_state = "whitehall"
/turf/simulated/floor/plasteel/white/corner
	icon_state = "whitecorner"

/turf/simulated/floor/plasteel/dark
	icon_state = "darkfull"

/turf/simulated/floor/plasteel/dark/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/plasteel/dark/nitrogen
	initial_gas_mix = NITROGEN_ATMOS

/turf/simulated/floor/plasteel/dark/telecomms
	initial_gas_mix = TCOMMS_ATMOS

/turf/simulated/floor/plasteel/dark/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/plasteel/freezer
	icon_state = "freezerfloor"

/turf/simulated/floor/plasteel/stairs
	icon_state = "stairs"
/turf/simulated/floor/plasteel/stairs/left
	icon_state = "stairs-l"
/turf/simulated/floor/plasteel/stairs/medium
	icon_state = "stairs-m"
/turf/simulated/floor/plasteel/stairs/right
	icon_state = "stairs-r"
/turf/simulated/floor/plasteel/stairs/old
	icon_state = "stairs-old"

/turf/simulated/floor/plasteel/stairs/wood
	icon_state = "stairs_wood"

/turf/simulated/floor/plasteel/stairs/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/plasteel/grimy
	icon_state = "grimy"

/turf/simulated/floor/plasteel/grimy/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/plasteel/hight_cap
	heat_capacity = 1e+006

/turf/simulated/floor/plasteel/low_cap
	heat_capacity = 1

/turf/simulated/floor/plasteel/t0c
	temperature = T0C

/turf/simulated/floor/plasteel/cold
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS
