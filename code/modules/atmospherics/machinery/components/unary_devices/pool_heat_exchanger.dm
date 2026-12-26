/// Heat traded per second and kelvin of difference with the worst parts, in watts per kelvin
#define POOL_EXCHANGER_MIN_CONDUCTANCE 2000
/// Heat traded per second and kelvin of difference with the best parts, in watts per kelvin
#define POOL_EXCHANGER_MAX_CONDUCTANCE 6000
/// Rating of the best stock parts research gives; better ones add nothing
#define POOL_EXCHANGER_BEST_PART_RATING 4
/// How far away the pool may be, in tiles
#define POOL_EXCHANGER_RANGE 1
/// Pipe and water rest while their temperatures are this close, in kelvin
#define POOL_EXCHANGER_REST_TEMPERATURE 0.01

/// Lets heat flow between the pipe it faces and the water of the nearest pool, from the warmer to the colder. Uses no electricity.
/obj/machinery/atmospherics/unary/pool_heat_exchanger
	name = "pool heat exchanger"
	desc = "Передаёт тепло между газом подключённой трубы и водой бассейна рядом. Электричество не нужно: тепло само идёт от горячего к холодному."
	icon = 'icons/map_icons/objects.dmi'
	icon_state = "/obj/machinery/atmospherics/unary/thermomachine/freezer"
	post_init_icon_state = "thermo_base"
	density = TRUE
	max_integrity = 300
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 80, ACID = 30)
	layer = OBJ_LAYER
	greyscale_config = /datum/greyscale_config/thermomachine
	greyscale_colors = COLOR_DARK_CYAN
	flags = parent_type::flags | NO_NEW_GAGS_PREVIEW
	use_power = NO_POWER_USE
	/// Heat traded per second and kelvin of difference, in watts per kelvin. Set by RefreshParts().
	var/conductance = POOL_EXCHANGER_MIN_CONDUCTANCE
	/// Heat the water got in the last pass, in watts, negative if it lost heat
	var/heat_rate = 0
	/// world.time up to which the heat is traded, null until the first pass: a round may start long after its machines are made
	var/last_pass

/obj/machinery/atmospherics/unary/pool_heat_exchanger/get_ru_names()
	return alist(
		NOMINATIVE = "теплообменник бассейна",
		GENITIVE = "теплообменника бассейна",
		DATIVE = "теплообменнику бассейна",
		ACCUSATIVE = "теплообменник бассейна",
		INSTRUMENTAL = "теплообменником бассейна",
		PREPOSITIONAL = "теплообменнике бассейна",
	)

/obj/machinery/atmospherics/unary/pool_heat_exchanger/Initialize(mapload)
	. = ..()
	component_parts = list(
		new /obj/item/circuitboard/pool_heat_exchanger(null),
		new /obj/item/stock_parts/matter_bin(null),
		new /obj/item/stock_parts/matter_bin(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stack/sheet/metal(null, 2),
	)
	RefreshParts()
	update_icon()

/obj/machinery/atmospherics/unary/pool_heat_exchanger/Destroy()
	// Our own air holds part of the pipenet's heat.
	if(parent?.air)
		parent.air.merge(air_contents.remove_ratio(1))
		parent.update = TRUE
	return ..()

/obj/machinery/atmospherics/unary/pool_heat_exchanger/RefreshParts()
	var/ratings = 0
	var/parts = 0
	for(var/obj/item/stock_parts/part in component_parts)
		ratings += part.rating
		parts++
	if(!parts)
		return
	var/quality = clamp((ratings / parts - 1) / (POOL_EXCHANGER_BEST_PART_RATING - 1), 0, 1)
	conductance = LERP(POOL_EXCHANGER_MIN_CONDUCTANCE, POOL_EXCHANGER_MAX_CONDUCTANCE, quality)

/obj/machinery/atmospherics/unary/pool_heat_exchanger/examine(mob/user)
	. = ..()
	. += span_notice(parent ? "Патрубок подключён к трубе." : "Патрубок ни к чему не подключён.")
	var/datum/water_pool/pool = find_pool()
	if(!pool)
		. += span_notice("Рядом нет бассейна.")
	else if(pool.litres <= POOL_FILM_LITRES)
		. += span_notice("В бассейне рядом нет воды.")
	else
		. += span_notice("Вода в бассейне рядом: <b>[round(pool.temperature - T0C, 0.1)] °C</b>.")
	var/kilowatts = round(abs(heat_rate) / 1000, 0.1)
	if(!heat_rate)
		. += span_notice("Тепло сейчас не передаётся.")
	else if(heat_rate > 0)
		. += span_notice("Вода получает от трубы <b>[kilowatts] кВт</b> тепла.")
	else
		. += span_notice("Вода отдаёт трубе <b>[kilowatts] кВт</b> тепла.")

/obj/machinery/atmospherics/unary/pool_heat_exchanger/update_icon_state()
	icon_state = panel_open ? "thermo-open" : "thermo_base"
	return ..()

/obj/machinery/atmospherics/unary/pool_heat_exchanger/update_underlays()
	if(!..())
		return
	underlays.Cut()
	var/turf/tile = get_turf(src)
	if(!istype(tile))
		return
	add_underlay(tile, node, dir)

/obj/machinery/atmospherics/unary/pool_heat_exchanger/update_pipe_image()
	pipe_vision_img = image('icons/obj/pipes_and_stuff/atmospherics/thermomachine.dmi', "pipe", loc = src.loc, layer = ABOVE_HUD_LAYER + src.layer, dir = src.dir)
	var/turf/tile = get_turf(src)
	SET_PLANE_EXPLICIT(pipe_vision_img, PIPECRAWL_IMAGES_PLANE, tile)

/// The pool in reach. Looked up each time, as pools join, split and vanish.
/obj/machinery/atmospherics/unary/pool_heat_exchanger/proc/find_pool()
	RETURN_TYPE(/datum/water_pool)
	return nearest_water_pool(src, POOL_EXCHANGER_RANGE)

/// Whether nothing about the machine itself stops it
/obj/machinery/atmospherics/unary/pool_heat_exchanger/proc/can_trade()
	return !panel_open && !(stat & BROKEN)

/// Records that no heat flows up to now, so that the time the exchanger rests isn't made up for later
/obj/machinery/atmospherics/unary/pool_heat_exchanger/proc/rest()
	last_pass = world.time
	heat_rate = 0

/obj/machinery/atmospherics/unary/pool_heat_exchanger/process_atmos(seconds)
	if(!can_trade())
		rest()
		return
	var/datum/milla_safe/pool_heat_exchanger_pass/milla = new()
	milla.invoke_async(src)

/// One pass of a pool heat exchanger: the water and the pipe's gas change together
/datum/milla_safe/pool_heat_exchanger_pass

/datum/milla_safe/pool_heat_exchanger_pass/on_run(obj/machinery/atmospherics/unary/pool_heat_exchanger/exchanger)
	if(QDELETED(exchanger))
		return
	exchanger.trade_heat()

/**
 * Trades the heat for the game time since the last pass between the gas of our pipenet and the pool.
 *
 * All of the pipenet's gas counts, not only the little in the machine, and ends at one temperature.
 */
/obj/machinery/atmospherics/unary/pool_heat_exchanger/proc/trade_heat()
	if(isnull(last_pass))
		last_pass = world.time
		return
	var/elapsed = (world.time - last_pass) / (1 SECONDS)
	if(elapsed <= 0)
		return
	rest()
	if(!parent || !can_trade())
		return
	var/datum/water_pool/pool = find_pool()
	if(!pool || pool.litres <= POOL_FILM_LITRES)
		return

	var/list/datum/gas_mixture/pipe_airs = list()
	var/pipe_capacity = 0
	var/pipe_energy = 0
	for(var/i in 0 to length(parent.other_airs))
		var/datum/gas_mixture/pipe_air = i ? parent.other_airs[i] : parent.air
		if(!pipe_air || pipe_air.total_moles() < MINIMUM_MOLE_COUNT)
			continue
		var/capacity = pipe_air.heat_capacity()
		pipe_airs += pipe_air
		pipe_capacity += capacity
		pipe_energy += capacity * pipe_air.temperature()
	if(!pipe_capacity)
		return
	var/pipe_temperature = pipe_energy / pipe_capacity
	if(abs(pipe_temperature - pool.temperature) < POOL_EXCHANGER_REST_TEMPERATURE)
		return
	var/heat = min(heat_flow(elapsed, pipe_temperature, pipe_capacity, pool), pool.most_heat())
	if(!heat)
		return

	// The water gets what the gas really gave: temperatures round.
	var/heat_given = 0
	for(var/datum/gas_mixture/pipe_air as anything in pipe_airs)
		var/old_temperature = pipe_air.temperature()
		pipe_air.set_temperature(pipe_temperature - heat / pipe_capacity)
		heat_given += pipe_air.heat_capacity() * (old_temperature - pipe_air.temperature())
	pool.add_heat(heat_given)
	heat_rate = heat_given / elapsed
	parent.update = TRUE

/**
 * Heat that flows from the pipe to the water in `seconds`, in joules, negative if it flows the other way.
 *
 * The exact solution for two bodies that approach each other, so it never passes the balance point.
 * Water that boils, freezes or melts stays at its temperature, and then only the pipe approaches it. Each such stretch is worked off in turn.
 */
/obj/machinery/atmospherics/unary/pool_heat_exchanger/proc/heat_flow(seconds, pipe_temperature, pipe_capacity, datum/water_pool/pool)
	var/water_temperature = pool.temperature
	var/water_capacity = POOL_SPECIFIC_HEAT * pool.litres
	var/frozen_heat = pool.frozen_heat
	var/most_frozen = POOL_FREEZING_HEAT * pool.litres
	var/direction = pipe_temperature > water_temperature ? 1 : -1
	. = 0
	while(TRUE)
		/// Where the water's temperature goes in this stretch; it stays while the water changes its state
		var/next_temperature = water_temperature
		/// Joules this stretch takes to its end
		var/stretch_heat = INFINITY
		if(direction > 0)
			if(water_temperature < T0C)
				next_temperature = T0C
			else if(frozen_heat)
				stretch_heat = frozen_heat
				frozen_heat = 0
			else
				next_temperature = POOL_BOILING_TEMPERATURE
		else if(water_temperature > T0C)
			next_temperature = T0C
		else if(frozen_heat < most_frozen)
			stretch_heat = most_frozen - frozen_heat
			frozen_heat = most_frozen
		else
			next_temperature = TCMB
		/// Joules that close the gap by a kelvin
		var/shared_capacity = pipe_capacity
		if(next_temperature != water_temperature)
			shared_capacity = pipe_capacity * water_capacity / (pipe_capacity + water_capacity)
			stretch_heat = water_capacity * abs(next_temperature - water_temperature)
		var/gap = abs(pipe_temperature - water_temperature)
		var/heat = gap * shared_capacity * (1 - NUM_E ** (-conductance * seconds / shared_capacity))
		if(heat <= stretch_heat)
			return . + heat * direction
		seconds = max(seconds + log(1 - stretch_heat / (gap * shared_capacity)) * shared_capacity / conductance, 0)
		pipe_temperature -= stretch_heat * direction / pipe_capacity
		water_temperature = next_temperature
		. += stretch_heat * direction

/obj/machinery/atmospherics/unary/pool_heat_exchanger/crowbar_act(mob/user, obj/item/item)
	if(default_deconstruction_crowbar(user, item))
		return TRUE

/obj/machinery/atmospherics/unary/pool_heat_exchanger/screwdriver_act(mob/user, obj/item/item)
	if(default_deconstruction_screwdriver(user, "thermo-open", "thermo_base", item))
		update_icon()
		return TRUE

/obj/machinery/atmospherics/unary/pool_heat_exchanger/wrench_act(mob/user, obj/item/item)
	. = TRUE
	if(!panel_open)
		balloon_alert(user, "откройте панель!")
		return
	default_change_direction_wrench(user, item)

#undef POOL_EXCHANGER_MIN_CONDUCTANCE
#undef POOL_EXCHANGER_MAX_CONDUCTANCE
#undef POOL_EXCHANGER_BEST_PART_RATING
#undef POOL_EXCHANGER_RANGE
#undef POOL_EXCHANGER_REST_TEMPERATURE
