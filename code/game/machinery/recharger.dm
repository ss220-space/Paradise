#define RECHARGER_POWER_USAGE_GUN 250
#define RECHARGER_POWER_USAGE_MISC 200

/obj/machinery/recharger
	name = "recharger"
	gender = NEUTER
	icon_state = "recharger0"
	base_icon_state = "recharger"
	desc = "Устройство для зарядки оружия и приборов, работающих от энергоячеек."
	anchored = TRUE
	idle_power_usage = 4
	active_power_usage = 200
	pass_flags = PASSTABLE
	/// Allowed item to recharge
	var/static/list/allowed_devices = list(
		/obj/item/gun/energy,
		/obj/item/melee/baton/security,
		/obj/item/rcs,
		/obj/item/bodyanalyzer,
		/obj/item/handheld_chem_dispenser,
		/obj/item/weapon_cell,
		/obj/item/twohanded/spear/secspear,
	)
	/// Rechargin multiplier
	var/recharge_coeff = 1
	/// The item that is being charged
	var/obj/item/charging = null
	// Whether the recharger is actually transferring power or not, used for icon
	var/using_power = FALSE
	pixel_y = 3

/obj/machinery/recharger/get_ru_names()
	return alist(
		NOMINATIVE = "зарядное устройство",
		GENITIVE = "зарядного устройства",
		DATIVE = "зарядному устройству",
		ACCUSATIVE = "зарядное устройство",
		INSTRUMENTAL = "зарядным устройством",
		PREPOSITIONAL = "зарядном устройстве",
	)

/obj/machinery/recharger/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/recharger(null)
	component_parts += new /obj/item/stock_parts/capacitor(null)
	RefreshParts()
	update_icon()

/obj/machinery/recharger/RefreshParts()
	for(var/obj/item/stock_parts/capacitor/capacitor in component_parts)
		recharge_coeff = capacitor.rating

/obj/machinery/recharger/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM || !is_type_in_list(I, allowed_devices))
		return ..()

	add_fingerprint(user)
	. = ATTACK_CHAIN_PROCEED

	if(!anchored)
		to_chat(user, span_warning("Устройство ни к чему не подключено!"))
		return .
	if(panel_open)
		to_chat(user, span_warning("Сначала закройте техпанель!"))
		return .
	if(charging)
		to_chat(user, span_warning("В зарядном устройстве уже есть [charging.declent_ru(NOMINATIVE)]!"))
		return .

	//Checks to make sure he's not in space doing it, and that the area got proper power.
	var/area/our_area = get_area(src)
	if(!istype(our_area) || !our_area.power_equip)
		to_chat(user, span_warning("При попытке вставить [I.declent_ru(ACCUSATIVE)] зарядное устройство мигает красным."))
		return .

	if(isenergygun(I))
		var/obj/item/gun/energy/e_gun = I
		if(!e_gun.can_charge)
			to_chat(user, span_warning("У оружия нет разъёма для внешнего питания."))
			return .

	if(!user.drop_transfer_item_to_loc(I, src))
		return ..()

	charging = I
	use_power = ACTIVE_POWER_USE
	using_power = check_cell_needs_recharging(I.get_cell())
	update_icon()
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/machinery/recharger/crowbar_act(mob/user, obj/item/I)
	if(panel_open || charging)
		return FALSE
	. = TRUE
	default_deconstruction_crowbar(user, I)

/obj/machinery/recharger/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!anchored)
		to_chat(user, span_warning("Сначала закрепите зарядное устройство!"))
		return
	if(charging)
		to_chat(user, span_warning("Сначала извлеките заряжаемый предмет!"))
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	panel_open = !panel_open
	if(panel_open)
		SCREWDRIVER_OPEN_PANEL_MESSAGE
	else
		SCREWDRIVER_CLOSE_PANEL_MESSAGE
	update_icon()

/obj/machinery/recharger/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(panel_open)
		to_chat(user, span_warning("Сначала закройте техпанель!"))
		return
	if(charging)
		to_chat(user, span_warning("Сначала извлеките заряжаемый предмет!"))
		return
	default_unfasten_wrench(user, I, 0)

/obj/machinery/recharger/attack_hand(mob/user)
	if(issilicon(user))
		return

	add_fingerprint(user)
	if(charging)
		charging.update_icon()
		charging.forceMove_turf()
		user.put_in_hands(charging, ignore_anim = FALSE)
		charging = null
		use_power = IDLE_POWER_USE
		update_icon()

/obj/machinery/recharger/attack_tk(mob/user)
	if(charging)
		charging.update_icon()
		charging.forceMove(loc)
		charging = null
		use_power = IDLE_POWER_USE
		update_icon()

/obj/machinery/recharger/process()
	if(stat & (NOPOWER|BROKEN) || !anchored || panel_open)
		return
	if(!charging)
		return
	var/old_power_state = using_power
	using_power = try_recharging_if_possible()
	if(using_power != old_power_state)
		update_icon()

/obj/machinery/recharger/emp_act(severity)
	if(stat & (NOPOWER|BROKEN) || !anchored)
		..(severity)
		return

	if(isenergygun(charging))
		var/obj/item/gun/energy/E = charging
		if(E.cell)
			E.cell.emp_act(severity)

	else if(istype(charging, /obj/item/melee/baton/security))
		var/obj/item/melee/baton/security/B = charging
		if(B.cell)
			B.cell.charge = 0
			B.update_icon()
	..(severity)

/obj/machinery/recharger/power_change(forced = FALSE)
	. = ..()
	if(.)
		update_icon()

/obj/machinery/recharger/update_icon_state()
	if(panel_open)
		icon_state = "[base_icon_state]open"
		return
	if(stat & (NOPOWER|BROKEN) || !anchored)
		icon_state = "[base_icon_state]off"
		return
	if(charging)
		if(using_power)
			icon_state = "[base_icon_state]1"
		else
			icon_state = "[base_icon_state]2"
		return
	icon_state = initial(icon_state)

/obj/machinery/recharger/update_overlays()
	. = ..()
	underlays.Cut()

	if((stat & NOPOWER) || panel_open)
		return

	underlays += emissive_appearance(icon, "[icon_state]_lightmask", src)

/obj/machinery/recharger/proc/check_cell_needs_recharging(obj/item/stock_parts/cell/C)
	if(!C || C.charge >= C.maxcharge)
		return FALSE
	return TRUE

/obj/machinery/recharger/proc/recharge_cell(obj/item/stock_parts/cell/C, power_usage)
	C.give(C.chargerate * recharge_coeff)
	use_power(power_usage)

/obj/machinery/recharger/proc/try_recharging_if_possible()
	var/obj/item/stock_parts/cell/C = charging.get_cell()
	if(!check_cell_needs_recharging(C))
		return FALSE

	if(isenergygun(charging))
		recharge_cell(C, RECHARGER_POWER_USAGE_GUN)

		var/obj/item/gun/energy/E = charging
		E.on_recharge()
	else
		recharge_cell(C, RECHARGER_POWER_USAGE_MISC)

	return TRUE

/obj/machinery/recharger/examine(mob/user)
	. = ..()
	if(charging && (!in_range(user, src) && !issilicon(user) && !isobserver(user)))
		. += span_warning("Вы слишком далеко, чтобы осмотреть содержимое устройства и дисплей!")
		return

	if(charging)
		. += span_notice("Внутри зарядного устройства:")
		. += span_notice("- [DECLENT_RU_CAP(charging, NOMINATIVE)].")
		if(!(stat & (NOPOWER|BROKEN)))
			var/obj/item/stock_parts/cell/C = charging.get_cell()
			. += span_notice("На дисплее:")
			if(using_power)
				. += span_notice("- Зарядка: <b>[round(((C.chargerate * recharge_coeff)/C.maxcharge)*100)]%</b> за цикл.")
			if(charging)
				. += span_notice("- Заряд энергоячейки: <b>[C.percent()]%</b>.")

// Atlantis: No need for that copy-pasta code, just use var to store icon_states instead.
/obj/machinery/recharger/wallcharger
	name = "wall recharger"
	icon_state = "wrecharger0"
	base_icon_state = "wrecharger"

#undef RECHARGER_POWER_USAGE_GUN
#undef RECHARGER_POWER_USAGE_MISC

/obj/machinery/recharger/wallcharger/get_ru_names()
	return alist(
		NOMINATIVE = "настенное зарядное устройство",
		GENITIVE = "настенного зарядного устройства",
		DATIVE = "настенному зарядному устройству",
		ACCUSATIVE = "настенное зарядное устройство",
		INSTRUMENTAL = "настенным зарядным устройством",
		PREPOSITIONAL = "настенном зарядном устройстве",
	)
