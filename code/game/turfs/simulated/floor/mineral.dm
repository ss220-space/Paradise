/* In this file:
 *
 * Plasma floor
 * Gold floor
 * Silver floor
 * Bananium floor
 * Diamond floor
 * Uranium floor
 * Shuttle floor (Titanium)
 */

/turf/simulated/floor/mineral
	name = "mineral floor"
	icon_state = ""
	var/list/icons = list()

/turf/simulated/floor/mineral/get_ru_names()
	return alist(
		NOMINATIVE = "минеральный пол",
		GENITIVE = "минерального пола",
		DATIVE = "минеральному полу",
		ACCUSATIVE = "минеральный пол",
		INSTRUMENTAL = "минеральным полом",
		PREPOSITIONAL = "минеральном поле",
	)

/turf/simulated/floor/mineral/broken_states()
	return list("[initial(icon_state)]_dam")

/turf/simulated/floor/mineral/update_icon_state()
	if(!broken && !burnt && !(icon_state in icons))
		icon_state = initial(icon_state)

//PLASMA
/turf/simulated/floor/mineral/plasma
	name = "plasma floor"
	icon_state = "plasma"
	floor_tile = /obj/item/stack/tile/mineral/plasma
	icons = list("plasma","plasma_dam")

/turf/simulated/floor/mineral/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "пол из плазмы",
		GENITIVE = "пола из плазмы",
		DATIVE = "полу из плазмы",
		ACCUSATIVE = "пол из плазмы",
		INSTRUMENTAL = "полом из плазмы",
		PREPOSITIONAL = "поле из плазмы",
	)

/turf/simulated/floor/mineral/plasma/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(temperature > 300)
		PlasmaBurn()

/turf/simulated/floor/mineral/plasma/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(I.get_temperature() > 300)//If the temperature of the object is over 300, then ignite
		add_attack_logs(user, src, "Ignited using [I]", ATKLOG_FEW)
		investigate_log("was [span_warning("ignited")] by [key_name_log(user)]",INVESTIGATE_ATMOS)
		ignite(I.get_temperature())
		return .|ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/mineral/plasma/welder_act(mob/user, obj/item/I)
	if(I.use_tool(src, user, volume = I.tool_volume))
		user.visible_message(
			span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] поджига[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]!"),\
			span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] распадается в облако плазмы!")
		)
		ignite(2500) //Big enough to ignite
		add_attack_logs(user, src, "Ignited using [I]", ATKLOG_FEW)
		investigate_log("was [span_warning("ignited")] by [key_name_log(user)]",INVESTIGATE_ATMOS)

/turf/simulated/floor/mineral/plasma/proc/PlasmaBurn()
	make_plating(FALSE)
	atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, 20, PLASMA_HEAT_TEMP))

/turf/simulated/floor/mineral/plasma/proc/ignite(exposed_temperature)
	if(exposed_temperature > 300)
		PlasmaBurn()

//GOLD
/turf/simulated/floor/mineral/gold
	name = "gold floor"
	icon_state = "gold"
	floor_tile = /obj/item/stack/tile/mineral/gold
	icons = list("gold","gold_dam")

/turf/simulated/floor/mineral/gold/get_ru_names()
	return alist(
		NOMINATIVE = "пол из золота",
		GENITIVE = "пола из золота",
		DATIVE = "полу из золота",
		ACCUSATIVE = "пол из золота",
		INSTRUMENTAL = "полом из золота",
		PREPOSITIONAL = "поле из золота",
	)

/turf/simulated/floor/mineral/gold/fancy
	icon_state = "goldfancy"
	floor_tile = /obj/item/stack/tile/mineral/gold/fancy
	icons = list("goldfancy","goldfancy_dam")

//SILVER
/turf/simulated/floor/mineral/silver
	name = "silver floor"
	icon_state = "silver"
	floor_tile = /obj/item/stack/tile/mineral/silver
	icons = list("silver","silver_dam")

/turf/simulated/floor/mineral/silver/get_ru_names()
	return alist(
		NOMINATIVE = "пол из серебра",
		GENITIVE = "пола из серебра",
		DATIVE = "полу из серебра",
		ACCUSATIVE = "пол из серебра",
		INSTRUMENTAL = "полом из серебра",
		PREPOSITIONAL = "поле из серебра",
	)

/turf/simulated/floor/mineral/silver/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/mineral/silver/fancy
	icon_state = "silverfancy"
	floor_tile = /obj/item/stack/tile/mineral/silver/fancy
	icons = list("silverfancy","silverfancy_dam")

//TITANIUM (shuttle)

/turf/simulated/floor/mineral/titanium
	name = "shuttle floor"
	icon_state = "titanium"
	floor_tile = /obj/item/stack/tile/mineral/titanium

/turf/simulated/floor/mineral/titanium/get_ru_names()
	return alist(
		NOMINATIVE = "пол шаттла",
		GENITIVE = "пола шаттла",
		DATIVE = "полу шаттла",
		ACCUSATIVE = "пол шаттла",
		INSTRUMENTAL = "полом шаттла",
		PREPOSITIONAL = "поле шаттла",
	)

/turf/simulated/floor/mineral/titanium/broken_states()
	return list("titanium_dam1","titanium_dam2","titanium_dam3","titanium_dam4","titanium_dam5")

/turf/simulated/floor/mineral/titanium/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/mineral/titanium/blue
	icon_state = "titanium_blue"

/turf/simulated/floor/mineral/titanium/blue/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/mineral/titanium/yellow
	icon_state = "titanium_yellow"

/turf/simulated/floor/mineral/titanium/yellow/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/mineral/titanium/purple
	icon_state = "titanium_purple"
	floor_tile = /obj/item/stack/tile/mineral/titanium/purple

/turf/simulated/floor/mineral/titanium/purple/airless
	initial_gas_mix = AIRLESS_ATMOS

//PLASTITANIUM (syndieshuttle)
/turf/simulated/floor/mineral/plastitanium
	name = "shuttle floor"
	icon_state = "plastitanium"
	floor_tile = /obj/item/stack/tile/mineral/plastitanium

/turf/simulated/floor/mineral/plastitanium/get_ru_names()
	return alist(
		NOMINATIVE = "пол шаттла",
		GENITIVE = "пола шаттла",
		DATIVE = "полу шаттла",
		ACCUSATIVE = "пол шаттла",
		INSTRUMENTAL = "полом шаттла",
		PREPOSITIONAL = "поле шаттла",
	)

/turf/simulated/floor/mineral/plastitanium/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/mineral/plastitanium/broken_states()
	return list("plastitanium_dam1","plastitanium_dam2","plastitanium_dam3","plastitanium_dam4","plastitanium_dam5")

/turf/simulated/floor/mineral/plastitanium/red
	icon_state = "plastitanium_red"

/turf/simulated/floor/mineral/plastitanium/red/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/mineral/plastitanium/red/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/mineral/plastitanium/red/nitrogen
	initial_gas_mix = NITROGEN_ATMOS

/turf/simulated/floor/mineral/plastitanium/red/brig
	name = "brig floor"

/turf/simulated/floor/mineral/plastitanium/red/brig/get_ru_names()
	return alist(
		NOMINATIVE = "пол брига",
		GENITIVE = "пола брига",
		DATIVE = "полу брига",
		ACCUSATIVE = "пол брига",
		INSTRUMENTAL = "полом брига",
		PREPOSITIONAL = "поле брига",
	)

/turf/simulated/floor/mineral/plastitanium/nitrogen
	initial_gas_mix = NITROGEN_ATMOS

/turf/simulated/floor/mineral/plastitanium/nitrogen/yellow
	color = "#fff894"

/turf/simulated/floor/mineral/plastitanium/nitrogen/orange
	color = "#ffae00"

/turf/simulated/floor/mineral/plastitanium/nitrogen/pink

	color = "#ff78f4"

/turf/simulated/floor/mineral/plastitanium/nitrogen/blue
	color = "#00ffea"

//BANANIUM
/turf/simulated/floor/mineral/bananium
	name = "bananium floor"
	icon_state = "bananium"
	floor_tile = /obj/item/stack/tile/mineral/bananium
	icons = list("bananium","bananium_dam")
	var/sound_cooldown = 0

/turf/simulated/floor/mineral/bananium/get_ru_names()
	return alist(
		NOMINATIVE = "пол из бананиума",
		GENITIVE = "пола из бананиума",
		DATIVE = "полу из бананиума",
		ACCUSATIVE = "пол из бананиума",
		INSTRUMENTAL = "полом из бананиума",
		PREPOSITIONAL = "поле из бананиума",
	)

/turf/simulated/floor/mineral/bananium/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(isliving(arrived))
		squeek()

/turf/simulated/floor/mineral/bananium/attackby(obj/item/I, mob/user, params)
	. = ..()
	honk()

/turf/simulated/floor/mineral/bananium/attack_hand(mob/user)
	. = ..()
	if(!.)
		honk()

/turf/simulated/floor/mineral/bananium/proc/honk()
	if(sound_cooldown < world.time)
		playsound(src, 'sound/items/bikehorn.ogg', 50, TRUE)
		sound_cooldown = world.time + 20

/turf/simulated/floor/mineral/bananium/proc/squeek()
	if(sound_cooldown < world.time)
		playsound(src, SFX_CLOWN_STEP, 50, TRUE)
		sound_cooldown = world.time + 10

/turf/simulated/floor/mineral/bananium/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/mineral/bananium/lubed/Initialize(mapload)
	. = ..()
	MakeSlippery(TURF_WET_LUBE, INFINITY, 0, INFINITY, TRUE)

/turf/simulated/floor/mineral/bananium/lubed/pry_tile(obj/item/C, mob/user, silent = FALSE) //I want to get off Mr Honk's Wild Ride
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		to_chat(H, span_warning("Вы теряете равновесие, пытаясь поддеть плитку!"))
		H.slip(SLIPPERY_TIME_LUBE, src, TURF_WET_LUBE)
	return

/turf/simulated/floor/mineral/bananium/lubed/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

//TRANQUILLITE
/turf/simulated/floor/mineral/tranquillite
	name = "silent floor"
	icon_state = "tranquillite"
	floor_tile = /obj/item/stack/tile/mineral/tranquillite
	footstep = null
	barefootstep = null
	clawfootstep = null
	heavyfootstep = null

/turf/simulated/floor/mineral/tranquillite/get_ru_names()
	return alist(
		NOMINATIVE = "бесшумный пол",
		GENITIVE = "бесшумного пола",
		DATIVE = "бесшумному полу",
		ACCUSATIVE = "бесшумный пол",
		INSTRUMENTAL = "бесшумным полом",
		PREPOSITIONAL = "бесшумном поле",
	)

//DIAMOND
/turf/simulated/floor/mineral/diamond
	name = "diamond floor"
	icon_state = "diamond"
	floor_tile = /obj/item/stack/tile/mineral/diamond
	icons = list("diamond","diamond_dam")

/turf/simulated/floor/mineral/diamond/get_ru_names()
	return alist(
		NOMINATIVE = "пол из алмазов",
		GENITIVE = "пола из алмазов",
		DATIVE = "полу из алмазов",
		ACCUSATIVE = "пол из алмазов",
		INSTRUMENTAL = "полом из алмазов",
		PREPOSITIONAL = "поле из алмазов",
	)

//URANIUM
/turf/simulated/floor/mineral/uranium
	name = "uranium floor"
	icon_state = "uranium"
	floor_tile = /obj/item/stack/tile/mineral/uranium
	icons = list("uranium","uranium_dam")
	/// Mutex to prevent infinite recursion when propagating radiation pulses
	var/active = null
	/// Cooldown for radiation pulses
	COOLDOWN_DECLARE(radiation_cooldown)

/turf/simulated/floor/mineral/uranium/get_ru_names()
	return alist(
		NOMINATIVE = "пол из урана",
		GENITIVE = "пола из урана",
		DATIVE = "полу из урана",
		ACCUSATIVE = "пол из урана",
		INSTRUMENTAL = "полом из урана",
		PREPOSITIONAL = "поле из урана",
	)

/turf/simulated/floor/mineral/uranium/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(.)
		return
	if(isliving(arrived))
		radiate()

/turf/simulated/floor/mineral/uranium/attackby(obj/item/W, mob/user, list/modifiers)
	. = ..()
	if(!.)
		radiate()

/turf/simulated/floor/mineral/uranium/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(!.)
		radiate()

/turf/simulated/floor/mineral/uranium/proc/radiate()
	if(active)
		return

	if(!COOLDOWN_FINISHED(src, radiation_cooldown))
		return

	active = TRUE
	radiation_pulse(
		src,
		max_range = 1,
		threshold = RAD_VERY_LIGHT_INSULATION,
		chance = (URANIUM_IRRADIATION_CHANCE / 3),
		minimum_exposure_time = URANIUM_RADIATION_MINIMUM_EXPOSURE_TIME,
	)
	for(var/turf/simulated/floor/mineral/uranium/uranium_floor in orange(1, src))
		uranium_floor.radiate()
	COOLDOWN_START(src, radiation_cooldown, 15)
	active = FALSE

// ALIEN ALLOY
/turf/simulated/floor/mineral/abductor
	name = "alien floor"
	icon_state = "alienpod1"
	floor_tile = /obj/item/stack/tile/mineral/abductor
	icons = list("alienpod1", "alienpod2", "alienpod3", "alienpod4", "alienpod5", "alienpod6", "alienpod7", "alienpod8", "alienpod9")

/turf/simulated/floor/mineral/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный пол",
		GENITIVE = "инопланетного пола",
		DATIVE = "инопланетному полу",
		ACCUSATIVE = "инопланетный пол",
		INSTRUMENTAL = "инопланетным полом",
		PREPOSITIONAL = "инопланетном поле",
	)

/turf/simulated/floor/mineral/abductor/Initialize(mapload)
	. = ..()
	icon_state = "alienpod[rand(1,9)]"

/turf/simulated/floor/mineral/abductor/break_tile()
	return //unbreakable

/turf/simulated/floor/mineral/abductor/burn_tile()
	return //unburnable

/turf/simulated/floor/mineral/abductor/make_plating(make_floor_tile, mob/user)
	if(make_floor_tile && floor_tile && !broken && !burnt)
		var/obj/item/stack/stack_dropped = new floor_tile(src)
		if(istype(user))
			var/obj/item/stack/stack_offhand = user.get_inactive_hand()
			if(istype(stack_dropped) && istype(stack_offhand) && stack_offhand.can_merge(stack_dropped, inhand = TRUE))
				user.put_in_hands(stack_dropped, ignore_anim = FALSE)
	return ChangeTurf(/turf/simulated/floor/plating/abductor2)

/turf/simulated/floor/mineral/abductor/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/mineral/abductor/cold
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS

/turf/simulated/floor/plating/abductor2
	name = "alien plating"
	icon_state = "alienplating"

/turf/simulated/floor/plating/abductor2/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетная обшивка",
		GENITIVE = "инопланетной обшивки",
		DATIVE = "инопланетной обшивке",
		ACCUSATIVE = "инопланетную обшивку",
		INSTRUMENTAL = "инопланетной обшивкой",
		PREPOSITIONAL = "инопланетной обшивке",
	)

/turf/simulated/floor/plating/abductor2/break_tile()
	return //unbreakable

/turf/simulated/floor/plating/abductor2/burn_tile()
	return //unburnable
