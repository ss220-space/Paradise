///Checks whether NTNet is available by ensuring at least one relay exists and is operational.
/proc/find_functional_ntnet_relay()
	// Check all relays. If we have at least one working relay, ntos is up.
	for(var/obj/machinery/ntnet_relay/relays as anything in SSmodular_computers.relays)
		if(!relays.is_operational())
			continue
		return TRUE
	return FALSE

// Relays don't handle any actual communication. Global NTNet datum does that, relays only tell the datum if it should or shouldn't work.
/obj/machinery/ntnet_relay
	name = "квантовое реле NTNet"
	desc = "Соединяет устройства с беспроводной сетью NTNet."
	use_power = ACTIVE_POWER_USE
	active_power_usage = 10000
	icon = 'icons/obj/machines/ntnet_relay.dmi'
	icon_state = "bus"
	density = TRUE

	///On / off status for the relay machine, toggleable by the user.
	var/relay_enabled = TRUE
	///(D)DoS-attack-related failure causing it not to be operational any longer.
	var/dos_failure = FALSE
	// Denial of Service attack variables
	var/dos_overload = 0 // Amount of DoS "packets" in this relay's buffer
	var/dos_capacity = 500 // Amount of DoS "packets" in buffer required to crash the relay
	var/dos_dissipate = 0.5 // Amount of DoS "packets" dissipated over time.

/obj/machinery/ntnet_relay/Initialize(mapload)
	. = ..()
	component_parts = list(
		new /obj/item/circuitboard/ntnet_relay(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stock_parts/manipulator(null),
		new /obj/item/stack/cable_coil(null, 2),
	)
	SSmodular_computers.relays += src
	SSmodular_computers.add_log("Реле подключено. Всего реле — [length(SSmodular_computers.relays)].")

/obj/machinery/ntnet_relay/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	default_deconstruction_screwdriver(user, icon_state, icon_state, I)

/obj/machinery/ntnet_relay/crowbar_act(mob/user, obj/item/I)
	. = TRUE
	default_deconstruction_crowbar(user, I)

/obj/machinery/ntnet_relay/Destroy()
	SSmodular_computers.relays -= src
	SSmodular_computers.add_log("Реле отключено. Осталось реле — [length(SSmodular_computers.relays)].")
	return ..()

/obj/machinery/ntnet_relay/is_operational()
	return relay_enabled && !dos_failure && ..()

/obj/machinery/ntnet_relay/update_icon_state()
	icon_state = "bus[is_operational() ? null : "_off"]"
	return ..()

/obj/machinery/ntnet_relay/process(seconds_per_tick)
	if(!dos_overload && !dos_failure)
		return
	if(dos_overload > 0)
		dos_overload = max(0, dos_overload - dos_dissipate * seconds_per_tick)

	// If DoS traffic exceeded capacity, crash.
	if((dos_overload > dos_capacity) && !dos_failure)
		dos_failure = TRUE
		update_icon()
		SSmodular_computers.add_log("Реле перегружено. Начато восстановление.")
	// If the DoS buffer reaches 0 again, restart.
	if((dos_overload == 0) && dos_failure)
		dos_failure = FALSE
		update_icon()
		SSmodular_computers.add_log("Реле восстановлено.")
	return TRUE

/obj/machinery/ntnet_relay/attack_hand(mob/user)
	if(..())
		return
	ui_interact(user)

/obj/machinery/ntnet_relay/power_change(forced = FALSE)
	. = ..()
	if(.)
		update_icon()

/obj/machinery/ntnet_relay/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NtnetRelay")
		ui.open()

/obj/machinery/ntnet_relay/ui_data(mob/user)
	var/list/data = list()
	data["enabled"] = relay_enabled
	data["dos_capacity"] = dos_capacity
	data["dos_overload"] = dos_overload
	data["dos_crashed"] = dos_failure
	return data

/obj/machinery/ntnet_relay/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return TRUE
	if(ui_status(ui.user, state) != UI_INTERACTIVE || !Adjacent(ui.user))
		return FALSE
	switch(action)
		if("restart")
			dos_overload = 0
			dos_failure = FALSE
			update_icon()
			SSmodular_computers.add_log("Реле перезапущено вручную.")
			return TRUE
		if("toggle")
			relay_enabled = !relay_enabled
			update_use_power(relay_enabled ? ACTIVE_POWER_USE : IDLE_POWER_USE)
			SSmodular_computers.add_log("Реле [relay_enabled ? "включено" : "выключено"] вручную.")
			update_icon()
			return TRUE
