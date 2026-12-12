/obj/machinery/atmospherics/components/unary/tank
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/tank.dmi'
	icon_state = MAP_SWITCH("air", "air_map")
	layer = GAS_PIPE_VISIBLE_LAYER
	name = "pressure tank"
	desc = "A large vessel containing pressurized gas."

	max_integrity = 800
	density = TRUE
	var/volume = 10000 //in liters, 1 meters by 1 meters by 2 meters ~tweaked it a little to simulate a pressure tank without needing to recode them yet
	/// The typepath of the gas this tank should be filled with.
	var/gas_type = null
	var/gas_amount = 25

/obj/machinery/atmospherics/components/unary/tank/Initialize(mapload)
	. = ..()
	air_contents = new
	air_contents.set_temperature(T20C)
	air_contents.volume = volume
	fill_tank(gas_type)

/obj/machinery/atmospherics/components/unary/tank/update_underlays()
	if(..())
		underlays.Cut()
		var/turf/T = get_turf(src)
		if(!istype(T))
			return
		add_underlay(T, node, dir)

/// Fills the tank to the maximum safe pressure.
/// Safety margin is a multiplier for the cap for the purpose of this proc so it doesn't have to be filled completely.
/obj/machinery/atmospherics/components/unary/tank/proc/fill_tank(gastype)
	if(!gastype)
		return
	air_contents.set_gas(gastype, (gas_amount * ONE_ATMOSPHERE) * (air_contents.volume) / (R_IDEAL_GAS_EQUATION * air_contents.temperature()))

/obj/machinery/atmospherics/components/unary/tank/air
	name = "Pressure Tank (Air)"

/obj/machinery/atmospherics/components/unary/tank/air/fill_tank(gastype)
	air_contents.set_gas(/datum/gas/oxygen, (25 * ONE_ATMOSPHERE * O2STANDARD) * (air_contents.volume) / (R_IDEAL_GAS_EQUATION * air_contents.temperature()))
	air_contents.set_gas(/datum/gas/nitrogen, (25 * ONE_ATMOSPHERE * N2STANDARD) * (air_contents.volume) / (R_IDEAL_GAS_EQUATION * air_contents.temperature()))

/obj/machinery/atmospherics/components/unary/tank/oxygen
	name = "Pressure Tank (Oxygen)"
	icon_state = MAP_SWITCH("o2", "o2_map")
	gas_type = /datum/gas/oxygen

/obj/machinery/atmospherics/components/unary/tank/nitrogen
	name = "Pressure Tank (Nitrogen)"
	icon_state = MAP_SWITCH("n2", "n2_map")
	gas_type = /datum/gas/nitrogen

/obj/machinery/atmospherics/components/unary/tank/carbon_dioxide
	name = "Pressure Tank (Carbon Dioxide)"
	icon_state = MAP_SWITCH("co2", "co2_map")
	gas_type = /datum/gas/carbon_dioxide

/obj/machinery/atmospherics/components/unary/tank/toxins
	name = "Pressure Tank (Toxins)"
	icon_state = MAP_SWITCH("toxins", "toxins_map")
	gas_type = /datum/gas/plasma

/obj/machinery/atmospherics/components/unary/tank/nitrous_oxide
	name = "Pressure Tank (Nitrous Oxide)"
	icon_state = MAP_SWITCH("n2o", "n2o_map")
	gas_type = /datum/gas/nitrous_oxide

/obj/machinery/atmospherics/components/unary/tank/oxygen_agent_b
	name = "Unidentified Gas Tank"
	desc = "A large vessel containing an unknown pressurized gas."
	icon_state = "agent_b_map"
	icon_state = MAP_SWITCH("agent_b", "agent_b_map")
	gas_type = /datum/gas/agent_b
	gas_amount = 50

/obj/machinery/atmospherics/components/unary/tank/air/ninja
	desc = "Despite looking like CO2 vessel this one definetly contains breathable air. It's even written on it. By something sharp..."
	icon_state = MAP_SWITCH("co2", "co2_map")
