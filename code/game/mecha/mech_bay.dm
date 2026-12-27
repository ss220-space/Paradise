/turf/simulated/floor/mech_bay_recharge_floor
	name = "Mech Bay Recharge Station"
	gender = FEMALE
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
	var/obj/mecha/recharging_mecha
	var/obj/machinery/computer/mech_bay_power_console/recharge_console
	var/max_charge = 50
	var/on = 0
	var/turf/recharging_turf = null

/obj/machinery/mech_bay_recharge_port/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/mech_recharger(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	component_parts += new /obj/item/stack/cable_coil(null, 1)
	RefreshParts()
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

/obj/machinery/mech_bay_recharge_port/upgraded/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/mech_recharger(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stock_parts/capacitor/super(null)
	component_parts += new /obj/item/stack/cable_coil(null, 1)
	RefreshParts()
	update_recharge_turf()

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

/obj/machinery/mech_bay_recharge_port/upgraded/unsimulated/process()
	if(!recharging_mecha)
		update_recharging_mecha()
	if(recharging_mecha?.cell)
		if(recharging_mecha.cell.charge < recharging_mecha.cell.maxcharge)
			var/delta = min(max_charge, recharging_mecha.cell.maxcharge - recharging_mecha.cell.charge)
			recharging_mecha.give_power(delta)
		if(recharging_mecha.loc != recharging_turf)
			recharging_mecha = null

/obj/machinery/mech_bay_recharge_port/RefreshParts()
	var/MC
	for(var/obj/item/stock_parts/capacitor/C in component_parts)
		MC += C.rating
	max_charge = MC * 50

/obj/machinery/mech_bay_recharge_port/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(exchange_parts(user, I))
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/machinery/mech_bay_recharge_port/screwdriver_act(mob/user, obj/item/I)
	if(default_deconstruction_screwdriver(user, "recharge_port-o", "recharge_port", I))
		return TRUE

/obj/machinery/mech_bay_recharge_port/wrench_act(mob/user, obj/item/I)
	if(default_change_direction_wrench(user, I))
		recharging_turf = get_step(loc, dir)
		return TRUE

/obj/machinery/mech_bay_recharge_port/crowbar_act(mob/user, obj/item/I)
	if(default_deconstruction_crowbar(user, I))
		return TRUE

/obj/machinery/mech_bay_recharge_port/process()
	if(stat & NOPOWER || !recharge_console)
		return
	if(!recharging_mecha)
		update_recharging_mecha()
		if(recharging_mecha)
			recharge_console.update_icon()
	if(recharging_mecha?.cell)
		if(recharging_mecha.cell.charge < recharging_mecha.cell.maxcharge)
			var/delta = min(max_charge, recharging_mecha.cell.maxcharge - recharging_mecha.cell.charge)
			recharging_mecha.give_power(delta)
			use_power(delta*150)
		else
			recharge_console.update_icon()
		if(recharging_mecha.loc != recharging_turf)
			recharging_mecha = null
			recharge_console.update_icon()

/obj/machinery/computer/mech_bay_power_console
	name = "mech bay power control console"
	gender = FEMALE
	icon_keyboard = "tech_key"
	icon_screen = "recharge_comp"
	light_color = LIGHT_COLOR_LAVENDER
	circuit = /obj/item/circuitboard/mech_bay_power_console
	var/obj/machinery/mech_bay_recharge_port/recharge_port

/obj/machinery/computer/mech_bay_power_console/update_overlays()
	if(stat & (NOPOWER|BROKEN))
		icon_screen = "recharge_comp" // off
	else
		var/obj/item/stock_parts/cell/cell = recharge_port?.recharging_mecha?.cell
		if(!cell || cell.charge >= cell.maxcharge)
			icon_screen = "recharge_comp" // don't have a reachable cell to charge or fully charged
		else
			icon_screen = "recharge_comp_on" // now we working!
	. = ..()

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
		ui = new(user, src, "MechBayConsole", DECLENT_RU_CAP(src, NOMINATIVE))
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

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/turf/simulated/floor/mech_bay_recharge_floor/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/turf/simulated/floor/mech_bay_recharge_floor/get_ru_names()
	if(initial(name) != /turf/simulated/floor/mech_bay_recharge_floor::name)
		return ..()
	return alist(
		NOMINATIVE = "зарядная площадка экзоскелетов",
		GENITIVE = "зарядной площадки экзоскелетов",
		DATIVE = "зарядной площадке экзоскелетов",
		ACCUSATIVE = "зарядную площадку экзоскелетов",
		INSTRUMENTAL = "зарядной площадкой экзоскелетов",
		PREPOSITIONAL = "зарядной площадке экзоскелетов",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/machinery/mech_bay_recharge_port/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/machinery/mech_bay_recharge_port/get_ru_names()
	if(initial(name) != /obj/machinery/mech_bay_recharge_port::name)
		return ..()
	return alist(
		NOMINATIVE = "порт питания экзоскелетов",
		GENITIVE = "порта питания экзоскелетов",
		DATIVE = "порту питания экзоскелетов",
		ACCUSATIVE = "порт питания экзоскелетов",
		INSTRUMENTAL = "портом питания экзоскелетов",
		PREPOSITIONAL = "порте питания экзоскелетов",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/machinery/computer/mech_bay_power_console/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/machinery/computer/mech_bay_power_console/get_ru_names()
	if(initial(name) != /obj/machinery/computer/mech_bay_power_console::name)
		return ..()
	return alist(
		NOMINATIVE = "консоль управления зарядкой экзоскелетов",
		GENITIVE = "консоли управления зарядкой экзоскелетов",
		DATIVE = "консоли управления зарядкой экзоскелетов",
		ACCUSATIVE = "консоль управления зарядкой экзоскелетов",
		INSTRUMENTAL = "консолью управления зарядкой экзоскелетов",
		PREPOSITIONAL = "консоли управления зарядкой экзоскелетов",
	)
