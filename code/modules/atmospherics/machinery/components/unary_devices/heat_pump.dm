/// Heat moved per second with the worst parts, in watts
#define HEAT_PUMP_MIN_RATE 10000
/// Heat moved per second with the best parts, in watts
#define HEAT_PUMP_MAX_RATE 60000
/// Rating of the best stock parts research gives; better ones add nothing
#define HEAT_PUMP_BEST_PART_RATING 4
/// Joules moved per joule of electricity while the hot side is no warmer than the cold one
#define HEAT_PUMP_BEST_COEFFICIENT 4
/// Joules moved per joule of electricity once the hot side is HEAT_PUMP_COEFFICIENT_SPAN warmer than the cold one
#define HEAT_PUMP_WORST_COEFFICIENT 1
/// How much warmer than the cold side the hot one has to be for the worst coefficient, in kelvin
#define HEAT_PUMP_COEFFICIENT_SPAN 100
/// Lowest and highest room temperature that can be set, in kelvin: the same range as an air alarm's thermostat
#define HEAT_PUMP_MIN_TARGET (T0C - 40)
#define HEAT_PUMP_MAX_TARGET (T0C + 90)
/// The pump doesn't heat its pipe past this, in kelvin
#define HEAT_PUMP_MAX_PIPE_TEMPERATURE 1000
/// The pump rests while the room is this close to the target, in kelvin. Without it rounding alone would keep the tile changing and MILLA busy.
#define HEAT_PUMP_TOLERANCE 0.05

/// Moves heat between the air of its tile and the pipe it faces, against the temperature difference, and adds the electricity it uses to the hot side.
/obj/machinery/atmospherics/unary/heat_pump
	name = "heat pump"
	desc = "Перекачивает тепло между воздухом помещения и подключённой трубой. Чем горячее нагреваемая сторона, тем больше энергии он тратит."
	icon = 'icons/map_icons/objects.dmi'
	icon_state = "/obj/machinery/atmospherics/unary/thermomachine/freezer"
	post_init_icon_state = "thermo_base"
	density = TRUE
	max_integrity = 300
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 80, ACID = 30)
	layer = OBJ_LAYER
	greyscale_config = /datum/greyscale_config/thermomachine
	greyscale_colors = COLOR_PINK
	flags = parent_type::flags | NO_NEW_GAGS_PREVIEW
	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND | INTERACT_ATOM_UI_INTERACT
	idle_power_usage = 50
	active_power_usage = 50
	/// TRUE to cool the room into the pipe, FALSE to warm the room from the pipe
	var/cooling = TRUE
	/// Room temperature to work towards, in kelvin
	var/target_temperature = T20C
	/// Heat taken from the cold side per second at full power, in watts. Set by RefreshParts().
	var/rated_heat = HEAT_PUMP_MIN_RATE
	/// Heat taken from the cold side in the last pass, in watts
	var/heat_rate = 0
	/// Electricity turned into heat in the last pass, in watts, without the idle power
	var/electric_rate = 0
	/// world.time up to which the pump's work is done
	var/last_pass = 0

/obj/machinery/atmospherics/unary/heat_pump/get_ru_names()
	return alist(
		NOMINATIVE = "тепловой насос",
		GENITIVE = "теплового насоса",
		DATIVE = "тепловому насосу",
		ACCUSATIVE = "тепловой насос",
		INSTRUMENTAL = "тепловым насосом",
		PREPOSITIONAL = "тепловом насосе",
	)

/obj/machinery/atmospherics/unary/heat_pump/Initialize(mapload)
	. = ..()
	last_pass = world.time
	component_parts = list(
		new /obj/item/circuitboard/heat_pump(null),
		new /obj/item/stock_parts/matter_bin(null),
		new /obj/item/stock_parts/matter_bin(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stack/sheet/glass(null),
		new /obj/item/stack/cable_coil(null, 1),
	)
	RefreshParts()
	use_power = on ? ACTIVE_POWER_USE : IDLE_POWER_USE
	update_icon()

/obj/machinery/atmospherics/unary/heat_pump/Destroy()
	// Our own air holds part of the heat we moved.
	if(parent?.air)
		parent.air.merge(air_contents.remove_ratio(1))
		parent.update = TRUE
	return ..()

/obj/machinery/atmospherics/unary/heat_pump/RefreshParts()
	var/ratings = 0
	var/parts = 0
	for(var/obj/item/stock_parts/part in component_parts)
		ratings += part.rating
		parts++
	if(!parts)
		return
	var/quality = clamp((ratings / parts - 1) / (HEAT_PUMP_BEST_PART_RATING - 1), 0, 1)
	rated_heat = LERP(HEAT_PUMP_MIN_RATE, HEAT_PUMP_MAX_RATE, quality)

/obj/machinery/atmospherics/unary/heat_pump/examine(mob/user)
	. = ..()
	. += span_notice("Режим: <b>[cooling ? "охлаждение" : "обогрев"] помещения</b>. Термостат выставлен на <b>[round(target_temperature - T0C, 0.1)] °C</b>.")
	if(in_range(user, src) || isobserver(user))
		. += span_notice("Дисплей показывает номинальную мощность: <b>[round(rated_heat / 1000, 0.1)] кВт</b> тепла.")

/obj/machinery/atmospherics/unary/heat_pump/set_on(active)
	. = ..()
	use_power = on ? ACTIVE_POWER_USE : IDLE_POWER_USE
	rest()

/// Records that the pump moves no heat up to now, so that the time it rests isn't made up for later
/obj/machinery/atmospherics/unary/heat_pump/proc/rest()
	last_pass = world.time
	heat_rate = 0
	electric_rate = 0
	active_power_usage = idle_power_usage

/// Whether the pump is on and nothing about the machine itself stops it
/obj/machinery/atmospherics/unary/heat_pump/proc/can_pump()
	return on && !panel_open && !(stat & (NOPOWER|BROKEN))

/obj/machinery/atmospherics/unary/heat_pump/update_icon_state()
	if(panel_open)
		icon_state = "thermo-open"
	else if(can_pump())
		icon_state = "thermo_1"
	else
		icon_state = "thermo_base"
	return ..()

/obj/machinery/atmospherics/unary/heat_pump/update_underlays()
	if(!..())
		return
	underlays.Cut()
	var/turf/tile = get_turf(src)
	if(!istype(tile))
		return
	add_underlay(tile, node, dir)

/obj/machinery/atmospherics/unary/heat_pump/update_pipe_image()
	pipe_vision_img = image('icons/obj/pipes_and_stuff/atmospherics/thermomachine.dmi', "pipe", loc = src.loc, layer = ABOVE_HUD_LAYER + src.layer, dir = src.dir)
	var/turf/tile = get_turf(src)
	SET_PLANE_EXPLICIT(pipe_vision_img, PIPECRAWL_IMAGES_PLANE, tile)

/obj/machinery/atmospherics/unary/heat_pump/power_change(forced = FALSE)
	. = ..()
	if(.)
		update_icon()

/obj/machinery/atmospherics/unary/heat_pump/obj_break(damage_flag)
	. = ..()
	update_icon()

/// Stays with SSmachines, which charges the room for our power; the heat is moved in process_atmos()
/obj/machinery/atmospherics/unary/heat_pump/process(seconds)
	return

/obj/machinery/atmospherics/unary/heat_pump/process_atmos(seconds)
	if(!can_pump())
		rest()
		return
	var/datum/milla_safe/heat_pump_pass/milla = new()
	milla.invoke_async(src)

/// One pass of a heat pump: the tile's air and the pipe's change together
/datum/milla_safe/heat_pump_pass

/datum/milla_safe/heat_pump_pass/on_run(obj/machinery/atmospherics/unary/heat_pump/pump)
	if(QDELETED(pump))
		return
	var/turf/location = get_turf(pump)
	if(location)
		pump.pump_heat(get_turf_air(location))

/**
 * Moves the heat for the game time since the last pass between `room_air` and the gas of our pipenet.
 *
 * The heat taken from the cold side plus the electricity used goes to the hot side.
 * Never takes the room past the target, a pipe under TCMB or over HEAT_PUMP_MAX_PIPE_TEMPERATURE, however long the step.
 */
/obj/machinery/atmospherics/unary/heat_pump/proc/pump_heat(datum/gas_mixture/room_air)
	var/elapsed = (world.time - last_pass) / (1 SECONDS)
	if(elapsed <= 0)
		return
	rest()
	if(!parent || !can_pump() || room_air.total_moles() < MINIMUM_MOLE_COUNT)
		return
	var/room_temperature = room_air.temperature()
	var/room_excess = cooling ? room_temperature - target_temperature : target_temperature - room_temperature
	if(room_excess < HEAT_PUMP_TOLERANCE)
		return

	// All of the pipenet's gas counts, not only the little in the pump: that would heat up and cost more the longer the pipenet takes to even out.
	var/pipe_capacity = 0
	var/pipe_energy = 0
	var/coldest_pipe = INFINITY
	var/hottest_pipe = 0
	for(var/i in 0 to length(parent.other_airs))
		var/datum/gas_mixture/pipe_air = i ? parent.other_airs[i] : parent.air
		if(!pipe_air || pipe_air.total_moles() < MINIMUM_MOLE_COUNT)
			continue
		var/capacity = pipe_air.heat_capacity()
		var/temperature = pipe_air.temperature()
		pipe_capacity += capacity
		pipe_energy += capacity * temperature
		coldest_pipe = min(coldest_pipe, temperature)
		hottest_pipe = max(hottest_pipe, temperature)
	if(!pipe_capacity)
		return

	var/room_capacity = room_air.heat_capacity()
	var/cold_capacity = cooling ? room_capacity : pipe_capacity
	var/hot_capacity = cooling ? pipe_capacity : room_capacity
	var/most_taken = min(rated_heat * elapsed, cold_capacity * (cooling ? room_excess : coldest_pipe - TCMB))
	var/most_given = hot_capacity * (cooling ? HEAT_PUMP_MAX_PIPE_TEMPERATURE - hottest_pipe : room_excess)
	if(most_taken <= 0 || most_given <= 0)
		return

	// The step widens the gap it is priced by, so it is priced by the gap halfway: one long step then costs about what many short ones do.
	var/gap = pipe_energy / pipe_capacity - room_temperature
	if(!cooling)
		gap = -gap
	var/coefficient = coefficient_at(gap)
	var/heat = min(most_taken, most_given / (1 + 1 / coefficient))
	gap += (heat / cold_capacity + heat * (1 + 1 / coefficient) / hot_capacity) / 2
	coefficient = coefficient_at(gap)
	heat = min(most_taken, most_given / (1 + 1 / coefficient))
	var/electricity = heat / coefficient

	// The bounds only catch rounding: `heat` already keeps within them.
	if(cooling)
		room_air.set_temperature(max(room_temperature - heat / room_capacity, target_temperature))
		warm_pipenet((heat + electricity) / pipe_capacity)
	else
		room_air.set_temperature(min(room_temperature + (heat + electricity) / room_capacity, target_temperature))
		warm_pipenet(-heat / pipe_capacity)

	heat_rate = heat / elapsed
	electric_rate = electricity / elapsed
	active_power_usage = idle_power_usage + electric_rate
	parent.update = TRUE

/// Changes the temperature of all the gas pump_heat() counted by `change` kelvin
/obj/machinery/atmospherics/unary/heat_pump/proc/warm_pipenet(change)
	for(var/i in 0 to length(parent.other_airs))
		var/datum/gas_mixture/pipe_air = i ? parent.other_airs[i] : parent.air
		if(!pipe_air || pipe_air.total_moles() < MINIMUM_MOLE_COUNT)
			continue
		var/temperature = pipe_air.temperature() + change
		pipe_air.set_temperature(change > 0 ? min(temperature, HEAT_PUMP_MAX_PIPE_TEMPERATURE) : max(temperature, TCMB))

/// Joules of heat moved per joule of electricity when the hot side is `gap` kelvin warmer than the cold one
/obj/machinery/atmospherics/unary/heat_pump/proc/coefficient_at(gap)
	return LERP(HEAT_PUMP_BEST_COEFFICIENT, HEAT_PUMP_WORST_COEFFICIENT, clamp(gap / HEAT_PUMP_COEFFICIENT_SPAN, 0, 1))

/obj/machinery/atmospherics/unary/heat_pump/crowbar_act(mob/user, obj/item/item)
	if(default_deconstruction_crowbar(user, item))
		return TRUE

/obj/machinery/atmospherics/unary/heat_pump/screwdriver_act(mob/user, obj/item/item)
	if(default_deconstruction_screwdriver(user, "thermo-open", "thermo_base", item))
		set_on(FALSE)
		update_icon()
		return TRUE

/obj/machinery/atmospherics/unary/heat_pump/wrench_act(mob/user, obj/item/item)
	. = TRUE
	if(!panel_open)
		balloon_alert(user, "откройте панель!")
		return
	if(!item.use_tool(src, user, 0, volume = item.tool_volume))
		return
	var/list/choices = list("Запад" = WEST, "Восток" = EAST, "Юг" = SOUTH, "Север" = NORTH)
	var/selected = tgui_input_list(user, "Выберите направление патрубка.", "Направление патрубка", choices)
	if(!selected)
		return
	// The dialog sleeps: the machine may be gone, its panel closed or the user away by the time they answer.
	if(QDELETED(src) || !panel_open || user.incapacitated || !IsReachableBy(user))
		return
	turn_connector(choices[selected])

/// Points the connector at `new_dir` and moves the machine from the pipe it faced onto the pipe there, if any
/obj/machinery/atmospherics/unary/heat_pump/proc/turn_connector(new_dir)
	if(new_dir != dir)
		// Leave the old pipe and its pipenet first, or the old line would keep sharing gas with us.
		if(node)
			node.disconnect(src)
		node = null
		nullifyPipenet(parent)
	dir = new_dir
	initialize_directions = dir
	initialize_atmos_network()
	update_icon()

/obj/machinery/atmospherics/unary/heat_pump/attack_ai(mob/user)
	attack_hand(user)

/obj/machinery/atmospherics/unary/heat_pump/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/heat_pump/attack_hand(mob/user)
	if(panel_open)
		balloon_alert(user, "закройте панель!")
		return
	ui_interact(user)

/obj/machinery/atmospherics/unary/heat_pump/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/atmospherics/unary/heat_pump/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "HeatPump", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/atmospherics/unary/heat_pump/ui_static_data(mob/user)
	return list(
		"minTarget" = HEAT_PUMP_MIN_TARGET - T0C,
		"maxTarget" = HEAT_PUMP_MAX_TARGET - T0C,
	)

/obj/machinery/atmospherics/unary/heat_pump/ui_data(mob/user)
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/room_air = location?.get_air()
	return list(
		"on" = on,
		"cooling" = cooling,
		"connected" = !!parent,
		"target" = round(target_temperature - T0C, 0.1),
		"roomTemperature" = room_air ? round(room_air.temperature() - T0C, 0.1) : null,
		"pipeTemperature" = round(air_contents.temperature() - T0C, 0.1),
		"pipePressure" = round(air_contents.return_pressure(), 0.1),
		"heatRate" = round(heat_rate),
		"ratedHeat" = round(rated_heat),
		"powerUsage" = round(on ? active_power_usage : idle_power_usage),
	)

/obj/machinery/atmospherics/unary/heat_pump/ui_act(action, params)
	if(..())
		return TRUE
	if(panel_open)
		return
	add_fingerprint(usr)
	switch(action)
		if("power")
			set_on(!on)
			investigate_log("was turned [on ? "on" : "off"] by [key_name(usr)]", INVESTIGATE_ATMOS)
			return TRUE
		if("mode")
			cooling = !cooling
			rest()
			investigate_log("was changed to [cooling ? "cooling" : "heating"] by [key_name(usr)]", INVESTIGATE_ATMOS)
			return TRUE
		if("target")
			if(!set_target(params["target"]))
				return
			investigate_log("was set to [target_temperature] K by [key_name(usr)]", INVESTIGATE_ATMOS)
			return TRUE

/// Sets the target from a temperature in Celsius that a client sent, as text or a number. Returns FALSE and changes nothing if it isn't a number.
/obj/machinery/atmospherics/unary/heat_pump/proc/set_target(celsius)
	if(istext(celsius))
		celsius = text2num(celsius)
	if(!isnum(celsius) || isnan(celsius))
		return FALSE
	target_temperature = clamp(celsius + T0C, HEAT_PUMP_MIN_TARGET, HEAT_PUMP_MAX_TARGET)
	return TRUE

#undef HEAT_PUMP_MIN_RATE
#undef HEAT_PUMP_MAX_RATE
#undef HEAT_PUMP_BEST_PART_RATING
#undef HEAT_PUMP_BEST_COEFFICIENT
#undef HEAT_PUMP_WORST_COEFFICIENT
#undef HEAT_PUMP_COEFFICIENT_SPAN
#undef HEAT_PUMP_MIN_TARGET
#undef HEAT_PUMP_MAX_TARGET
#undef HEAT_PUMP_MAX_PIPE_TEMPERATURE
#undef HEAT_PUMP_TOLERANCE
