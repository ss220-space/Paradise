/turf/simulated/floor/mech_bay_recharge_floor
	name = "Mech Bay Recharge Station"
	icon = 'icons/obj/mecha/mech_bay.dmi'
	icon_state = "recharge_floor"

/turf/simulated/floor/mech_bay_recharge_floor/airless
	icon_state = "recharge_floor_asteroid"
	initial_gas_mix = AIRLESS_ATMOS

/obj/machinery/mech_bay_recharge_port
	name = "Mech Bay Power Port"
	density = TRUE
	anchored = TRUE
	dir = EAST
	icon = 'icons/obj/mecha/mech_bay.dmi'
	icon_state = "recharge_port"
	circuit = /obj/item/circuitboard/mech_recharger
	var/obj/mecha/recharging_mecha
	var/obj/machinery/computer/mech_bay_power_console/recharge_console
	///Power unit per second to charge by
	var/recharge_power = 0.025 * STANDARD_CELL_RATE
	var/on = 0
	var/turf/recharging_turf = null

/obj/machinery/mech_bay_recharge_port/Initialize(mapload)
	. = ..()
	update_recharge_turf()

/obj/machinery/mech_bay_recharge_port/Destroy()
	if(recharge_console)
		recharge_console.recharge_port = null
		recharge_console.update_icon()
	recharge_console = null
	recharging_mecha = null
	recharging_turf = null
	return ..()

/obj/machinery/mech_bay_recharge_port/proc/update_recharge_turf()
	recharging_turf = get_step(loc, dir)

/obj/machinery/mech_bay_recharge_port/upgraded
	circuit = /obj/item/circuitboard/mech_recharger/up

/obj/machinery/mech_bay_recharge_port/proc/update_recharging_mecha()
	if(recharging_mecha)
		if(recharging_mecha.loc == recharging_turf)
			return

		UnregisterSignal(recharging_mecha, COMSIG_QDELETING)
		recharging_mecha = null
	recharging_mecha = locate(/obj/mecha) in recharging_turf
	if(recharging_mecha)
		RegisterSignal(recharging_mecha, COMSIG_QDELETING, PROC_REF(on_mecha_qdel))

/obj/machinery/mech_bay_recharge_port/proc/on_mecha_qdel()
	SIGNAL_HANDLER
	recharging_mecha = null

/obj/machinery/mech_bay_recharge_port/RefreshParts()
	. = ..()
	var/total_rating = 0
	for(var/obj/item/stock_parts/capacitor/capacitor in component_parts)
		total_rating += capacitor.rating
	recharge_power = total_rating * 0.0125 * STANDARD_CELL_RATE

/obj/machinery/mech_bay_recharge_port/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(exchange_parts(user, I))
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/machinery/mech_bay_recharge_port/screwdriver_act(mob/user, obj/item/I)
	. = default_deconstruction_screwdriver(user, I)
	if(!.)
		return
	update_appearance(UPDATE_ICON_STATE)

/obj/machinery/mech_bay_recharge_port/update_icon_state()
	if(panel_open)
		icon_state = "recharge_port-o"
		return
	icon_state = "recharge_port"

/obj/machinery/mech_bay_recharge_port/wrench_act(mob/user, obj/item/I)
	if(default_change_direction_wrench(user, I))
		recharging_turf = get_step(loc, dir)
		return TRUE

/obj/machinery/mech_bay_recharge_port/crowbar_act(mob/user, obj/item/I)
	if(default_deconstruction_crowbar(user, I))
		return TRUE

/obj/machinery/mech_bay_recharge_port/upgraded/unsimulated/process(seconds_per_tick)
	var/obj/mecha/recharging_mech = recharging_mecha
	if(!recharging_mech)
		recharging_mech = locate(/obj/mecha) in recharging_turf
		if(recharging_mech)
			src.recharging_mecha = recharging_mech
	if(!recharging_mech?.cell)
		return
	if(recharging_mech.cell.used_charge())
		charge_cell(recharge_power * seconds_per_tick, recharging_mech.cell, grid_only = FALSE)
	if(recharging_mech.loc != recharging_turf)
		src.recharging_mecha = null

/obj/machinery/mech_bay_recharge_port/process(seconds_per_tick)
	if(machine_stat & NOPOWER || !recharge_console)
		return
	var/obj/mecha/recharging_mech = recharging_mecha
	if(!recharging_mech)
		recharging_mech = locate(/obj/mecha) in recharging_turf
		if(recharging_mech)
			recharging_mech = recharging_mech
			recharge_console.update_appearance()
	if(!recharging_mech?.cell)
		return
	if(recharging_mech.cell.used_charge())
		//charge cell, account for heat loss given from work done
		var/charge_given = charge_cell(recharge_power * seconds_per_tick, recharging_mech.cell, grid_only = TRUE)
		if(charge_given)
			use_energy((charge_given + active_power_usage) * 0.01)
			recharging_mech.update_cell()
	else
		recharge_console.update_appearance()
	if(recharging_mech.loc != recharging_turf)
		recharging_mech = null
		recharge_console.update_appearance()

/obj/machinery/computer/mech_bay_power_console
	name = "mech bay power control console"
	icon_keyboard = "tech_key"
	icon_screen = "recharge_comp"
	light_color = LIGHT_COLOR_LAVENDER
	circuit = /obj/item/circuitboard/mech_bay_power_console
	var/obj/machinery/mech_bay_recharge_port/recharge_port

/obj/machinery/computer/mech_bay_power_console/update_overlays()
	if(!is_operational)
		icon_screen = "recharge_comp" // off
	else
		var/obj/item/stock_parts/cell/cell = recharge_port?.recharging_mecha?.cell
		if(!cell || cell.charge >= cell.maxcharge)
			icon_screen = "recharge_comp" // don't have a reachable cell to charge or fully charged
		else
			icon_screen = "recharge_comp_on" // now we working!
	return ..()

/obj/machinery/computer/mech_bay_power_console/proc/reconnect()
	if(recharge_port)
		return
	recharge_port = locate(/obj/machinery/mech_bay_recharge_port) in range(1)
	if(!recharge_port)
		for(var/D in GLOB.cardinal)
			var/turf/A = get_step(src, D)
			A = get_step(A, D)
			recharge_port = locate(/obj/machinery/mech_bay_recharge_port) in A
			if(recharge_port)
				if(!recharge_port.recharge_console)
					break
				else
					recharge_port = null
	if(recharge_port)
		if(!recharge_port.recharge_console)
			recharge_port.recharge_console = src
		else
			recharge_port = null

/obj/machinery/computer/mech_bay_power_console/Destroy()
	if(recharge_port)
		recharge_port.recharge_console = null
	return ..()

/obj/machinery/computer/mech_bay_power_console/attack_hand(mob/user as mob)
	if(..())
		return
	ui_interact(user)

/obj/machinery/computer/mech_bay_power_console/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MechBayConsole", name)
		ui.open()

/obj/machinery/computer/mech_bay_power_console/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("reconnect")
			reconnect()
			. = TRUE
			update_icon()

/obj/machinery/computer/mech_bay_power_console/ui_data(mob/user)
	var/data = list()
	if(!recharge_port)
		reconnect()
	if(recharge_port && !QDELETED(recharge_port))
		data["recharge_port"] = list("mech" = null)
		if(recharge_port.recharging_mecha && !QDELETED(recharge_port.recharging_mecha))
			data["recharge_port"]["mech"] = list("health" = recharge_port.recharging_mecha.obj_integrity, "maxhealth" = recharge_port.recharging_mecha.max_integrity, "cell" = null, "name" = recharge_port.recharging_mecha.name)
			if(recharge_port.recharging_mecha.cell && !QDELETED(recharge_port.recharging_mecha.cell))
				data["recharge_port"]["mech"]["cell"] = list(
				"charge" = recharge_port.recharging_mecha.cell.charge,
				"maxcharge" = recharge_port.recharging_mecha.cell.maxcharge
				)
	return data

/obj/machinery/computer/mech_bay_power_console/Initialize(mapload)
	reconnect()
	update_icon()
	return ..()
