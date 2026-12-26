/// Shows the water of the nearest pool and fills it from the station's water supply or drains it
/obj/machinery/pool_panel
	name = "pool panel"
	desc = "Панель управления бассейном: показывает количество и температуру воды, открывает подачу и слив."
	icon = 'icons/obj/machines/airlock_machines.dmi'
	icon_state = "airlock_control_standby"
	anchored = TRUE
	idle_power_usage = 10
	/// The pool under control
	var/datum/water_pool/pool
	/// How far away a pool may be, in tiles
	var/search_range = 7
	/// What the pipes do, one of the POOL_FLOW_ modes
	var/flow = POOL_FLOW_OFF
	/// world.time up to which the flow is worked off
	var/last_flow = 0

MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/pool_panel, 25, 25)

/obj/machinery/pool_panel/get_ru_names()
	return alist(
		NOMINATIVE = "панель бассейна",
		GENITIVE = "панели бассейна",
		DATIVE = "панели бассейна",
		ACCUSATIVE = "панель бассейна",
		INSTRUMENTAL = "панелью бассейна",
		PREPOSITIONAL = "панели бассейна",
	)

/obj/machinery/pool_panel/Destroy()
	if(pool)
		pool.panels -= src
		pool = null
	return ..()

/// The pool under control, or the nearest one in range if there is none yet
/obj/machinery/pool_panel/proc/find_pool()
	RETURN_TYPE(/datum/water_pool)
	if(pool)
		return pool
	var/nearest = INFINITY
	for(var/turf/simulated/floor/pool/tile in range(search_range, src))
		var/distance = get_dist(src, tile)
		if(tile.pool && distance < nearest)
			nearest = distance
			pool = tile.pool
	pool?.panels += src
	return pool

/// Switches the pipes to one of the POOL_FLOW_ modes
/obj/machinery/pool_panel/proc/set_flow(new_flow)
	flow = new_flow
	last_flow = world.time

/obj/machinery/pool_panel/process()
	var/elapsed = (world.time - last_flow) / (1 SECONDS)
	last_flow = world.time
	if(flow == POOL_FLOW_OFF || elapsed <= 0 || (stat & (NOPOWER|BROKEN)) || !find_pool())
		return
	var/most = POOL_FLOW_RATE * elapsed
	var/moved = flow == POOL_FLOW_FILL ? pool.add_water(most, T20C) : pool.take_water(most)
	if(moved < most)
		set_flow(POOL_FLOW_OFF)

/obj/machinery/pool_panel/attack_ai(mob/user)
	attack_hand(user)

/obj/machinery/pool_panel/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/pool_panel/attack_hand(mob/user)
	if(..())
		return TRUE
	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/pool_panel/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/pool_panel/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PoolPanel", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/pool_panel/ui_static_data(mob/user)
	return list("flowRate" = POOL_FLOW_RATE)

/obj/machinery/pool_panel/ui_data(mob/user)
	find_pool()
	return list(
		"connected" = !!pool,
		"flow" = flow,
		"litres" = round(pool?.litres),
		"capacity" = pool?.capacity(),
		"depth" = pool?.depth,
		"temperature" = pool ? round(pool.temperature - T0C, 0.1) : null,
	)

/obj/machinery/pool_panel/ui_act(action, params)
	if(..())
		return TRUE
	if(action != "flow")
		return
	var/new_flow = params["flow"]
	if(!(new_flow in list(POOL_FLOW_OFF, POOL_FLOW_FILL, POOL_FLOW_DRAIN)))
		return
	add_fingerprint(usr)
	set_flow(new_flow)
	investigate_log("was set to [flow] by [key_name(usr)]", INVESTIGATE_ATMOS)
	return TRUE
