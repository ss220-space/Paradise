#define GASMINER_POWER_NONE 0
#define GASMINER_POWER_STATIC 1
#define GASMINER_POWER_MOLES 2 //Scaled from here on down.
#define GASMINER_POWER_KPA 3
#define GASMINER_POWER_FULLSCALE 4

/obj/machinery/atmospherics/miner
	name = "gas miner"
	desc = "Gasses mined from the gas giant below (above?) flow out through this massive vent."
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/miners.dmi'
	icon_state = "miner"
	resistance_flags = ACID_PROOF|FIRE_PROOF
	idle_power_usage = 150
	active_power_usage = 2000
	var/spawn_temp = T20C
	/// Moles of gas to spawn per second
	var/spawn_mol = MOLES_CELLSTANDARD
	var/max_ext_mol = INFINITY
	var/max_ext_kpa = 6500
	var/overlay_color = COLOR_WHITE
	var/active = FALSE
	var/power_draw = 0
	var/power_draw_static = 2000
	var/power_draw_dynamic_mol_coeff = 5 //DO NOT USE DYNAMIC SETTINGS UNTIL SOMEONE MAKES A USER INTERFACE/CONTROLLER FOR THIS!
	var/power_draw_dynamic_kpa_coeff = 0.5
	var/broken = FALSE
	var/broken_message = "ERROR"
	var/gas_type

/obj/machinery/atmospherics/miner/examine(mob/user)
	. = ..()
	if(broken)
		. += {"Its debug output is printing "[broken_message]"."}

/obj/machinery/atmospherics/miner/proc/check_operation()
	if(!active)
		return FALSE

	var/turf/tile = get_turf(src)
	if(!anchored)
		broken_message = span_boldnotice("DEVICE NOT ANCHORED")
		set_broken(TRUE)
		return FALSE

	if(isspaceturf(tile))
		broken_message = span_boldnotice("AIR VENTING TO SPACE")
		set_broken(TRUE)
		return FALSE

	if(!issimulatedturf(tile) || tile.blocks_air)
		broken_message = span_boldnotice("VENT BLOCKED")
		set_broken(TRUE)
		return FALSE

	var/turf/simulated/simulated_tile = tile
	if(simulated_tile.atmos_mode != ATMOS_MODE_SEALED)
		broken_message = span_boldwarning("DEVICE NOT ENCLOSED IN A PRESSURIZED ENVIRONMENT")
		set_broken(TRUE)
		return FALSE

	var/datum/gas_mixture/air = simulated_tile.get_air()
	if(air.return_pressure() > (max_ext_kpa - ((spawn_mol * spawn_temp * R_IDEAL_GAS_EQUATION) / (CELL_VOLUME))))
		broken_message = span_boldwarning("EXTERNAL PRESSURE OVER THRESHOLD")
		set_broken(TRUE)
		return FALSE

	if(air.total_moles() > max_ext_mol)
		broken_message = span_boldwarning("EXTERNAL AIR CONCENTRATION OVER THRESHOLD")
		set_broken(TRUE)
		return FALSE

	if(broken)
		set_broken(FALSE)
		broken_message = ""

	return TRUE

/obj/machinery/atmospherics/miner/proc/set_active(setting)
	if(active != setting)
		active = setting
		update_icon(UPDATE_OVERLAYS)

/obj/machinery/atmospherics/miner/proc/set_broken(setting)
	if(broken != setting)
		broken = setting
		update_icon(UPDATE_OVERLAYS)

/obj/machinery/atmospherics/miner/attack_hand(mob/user)
	. = ..()
	if(.)
		return

	set_active(!active)
	balloon_alert(user, active? "включено": "выключено")

/obj/machinery/atmospherics/miner/wrench_act(mob/living/user, obj/item/I)
	. = default_unfasten_wrench(user, I)

/obj/machinery/atmospherics/miner/proc/update_power()
	if(!active)
		update_mode_power_usage(ACTIVE_POWER_USE, idle_power_usage)

	var/turf/tile = get_turf(src)
	var/datum/gas_mixture/air = tile.get_air()
	var/pressure = air.return_pressure()
	switch(power_draw)
		if(GASMINER_POWER_NONE)
			update_mode_power_usage(ACTIVE_POWER_USE, 0)
		if(GASMINER_POWER_STATIC)
			update_mode_power_usage(ACTIVE_POWER_USE, power_draw_static)
		if(GASMINER_POWER_MOLES)
			update_mode_power_usage(ACTIVE_POWER_USE, spawn_mol * power_draw_dynamic_mol_coeff)
		if(GASMINER_POWER_KPA)
			update_mode_power_usage(ACTIVE_POWER_USE, pressure * power_draw_dynamic_kpa_coeff)
		if(GASMINER_POWER_FULLSCALE)
			update_mode_power_usage(ACTIVE_POWER_USE, (spawn_mol * power_draw_dynamic_mol_coeff) + (pressure * power_draw_dynamic_kpa_coeff))

/obj/machinery/atmospherics/miner/proc/do_use_energy(amount)
	var/turf/tile = get_turf(src)
	if(tile && istype(tile))
		var/obj/structure/cable/cable = tile.get_cable_node() //check if we have a node cable on the machine turf, the first found is picked
		if(cable && cable.powernet && (cable.powernet.avail > amount))
			cable.powernet.load += amount
			return TRUE

	if(powered())
		use_energy(amount)
		return TRUE

	return FALSE

/obj/machinery/atmospherics/miner/update_overlays()
	. = ..()
	if(broken)
		. += "broken"
		return

	if(!active)
		return

	var/mutable_appearance/on_overlay = mutable_appearance(icon, "on")
	on_overlay.color = overlay_color
	. += on_overlay

/obj/machinery/atmospherics/miner/process(seconds_per_tick)
	if(!active || !powered())
		return

	update_power()
	check_operation()
	if(!broken)
		if(do_use_energy(active_power_usage))
			mine_gas(seconds_per_tick)

/obj/machinery/atmospherics/miner/proc/mine_gas(seconds_per_tick = 2)
	var/turf/simulated/tile = get_turf(src)

	if(!istype(tile) || tile.blocks_air)
		return FALSE

	var/datum/gas_mixture/merger = new
	merger.set_gas(gas_type, spawn_mol * seconds_per_tick)
	merger.set_temperature(spawn_temp)
	tile.blind_release_air(merger)

/obj/machinery/atmospherics/miner/attack_ai(mob/living/silicon/user)
	if(broken)
		to_chat(user, "[src] seems to be broken. Its debug interface outputs: [broken_message]")
	..()

/obj/machinery/atmospherics/miner/n2o
	name = "N2O Gas Miner"
	overlay_color = COLOR_GAS_MINER_N2O
	gas_type = /datum/gas/nitrous_oxide

/obj/machinery/atmospherics/miner/nitrogen
	name = "N2 Gas Miner"
	overlay_color = COLOR_GAS_MINER_N2
	gas_type = /datum/gas/nitrogen

/obj/machinery/atmospherics/miner/oxygen
	name = "O2 Gas Miner"
	overlay_color = COLOR_GAS_MINER_O2
	gas_type = /datum/gas/oxygen

/obj/machinery/atmospherics/miner/plasma
	name = "Plasma Gas Miner"
	overlay_color = COLOR_RED
	gas_type = /datum/gas/plasma

/obj/machinery/atmospherics/miner/carbon_dioxide
	name = "CO2 Gas Miner"
	overlay_color = COLOR_GAS_MINER_CO2
	gas_type = /datum/gas/carbon_dioxide

/obj/machinery/atmospherics/miner/bz
	name = "BZ Gas Miner"
	overlay_color = COLOR_GAS_MINER_BZ
	gas_type = /datum/gas/bz

/obj/machinery/atmospherics/miner/agent_b
	name = "Agent B Gas Miner"
	overlay_color = COLOR_GAS_MINER_AGENT_B
	gas_type = /datum/gas/agent_b

/obj/machinery/atmospherics/miner/freon
	name = "Freon Gas Miner"
	overlay_color = COLOR_GAS_MINER_FREON
	gas_type = /datum/gas/freon

/obj/machinery/atmospherics/miner/halon
	name = "Halon Gas Miner"
	overlay_color = COLOR_GAS_MINER_HALON
	gas_type = /datum/gas/halon

/obj/machinery/atmospherics/miner/healium
	name = "Healium Gas Miner"
	overlay_color = COLOR_GAS_MINER_HEALIUM
	gas_type = /datum/gas/healium

/obj/machinery/atmospherics/miner/hydrogen
	name = "H2 Gas Miner"
	gas_type = /datum/gas/hydrogen

/obj/machinery/atmospherics/miner/hypernoblium
	name = "Hypernoblium Gas Miner"
	overlay_color = COLOR_GAS_MINER_HYPERNOBLIUM
	gas_type = /datum/gas/hypernoblium

/obj/machinery/atmospherics/miner/miasma
	name = "Miasma Gas Miner"
	overlay_color = COLOR_GAS_MINER_MIASMA
	gas_type = /datum/gas/miasma

/obj/machinery/atmospherics/miner/nitrium
	name = "Nitrium Gas Miner"
	overlay_color = COLOR_GAS_MINER_NITRIUM
	gas_type = /datum/gas/nitrium

/obj/machinery/atmospherics/miner/pluoxium
	name = "Pluoxium Gas Miner"
	overlay_color = COLOR_GAS_MINER_PLUOXIUM
	gas_type = /datum/gas/pluoxium

/obj/machinery/atmospherics/miner/proto_nitrate
	name = "Proto-Nitrate Gas Miner"
	overlay_color = COLOR_GAS_MINER_PROTO_NITRATE
	gas_type = /datum/gas/proto_nitrate

/obj/machinery/atmospherics/miner/tritium
	name = "Tritium Gas Miner"
	overlay_color = COLOR_GAS_MINER_TRITIUM
	gas_type = /datum/gas/tritium

/obj/machinery/atmospherics/miner/zauker
	name = "Zauker Gas Miner"
	overlay_color = COLOR_GAS_MINER_ZAUKER
	gas_type = /datum/gas/zauker

/obj/machinery/atmospherics/miner/helium
	name = "Helium Gas Miner"
	overlay_color = COLOR_GAS_MINER_HELIUM
	gas_type = /datum/gas/helium

/obj/machinery/atmospherics/miner/antinoblium
	name = "Antinoblium Gas Miner"
	overlay_color = COLOR_GAS_MINER_ANTINOBLIUM
	gas_type = /datum/gas/antinoblium

/obj/machinery/atmospherics/miner/water_vapor
	name = "Water Vapor Gas Miner"
	overlay_color = COLOR_GAS_MINER_WATER_VAPOR
	gas_type = /datum/gas/water_vapor

#undef GASMINER_POWER_NONE
#undef GASMINER_POWER_STATIC
#undef GASMINER_POWER_MOLES
#undef GASMINER_POWER_KPA
#undef GASMINER_POWER_FULLSCALE
