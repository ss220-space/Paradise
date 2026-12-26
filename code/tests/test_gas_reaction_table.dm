/// Largest relative difference from a pinned value that still passes.
#define GAS_REACTION_TABLE_TOLERANCE 1e-5
/// Smallest tolerance, in moles or kelvin, so a gas pinned at 0 may hold float dust.
#define GAS_REACTION_TABLE_FLOOR 1e-6
/// The quantity name of the temperature in the table.
#define GAS_REACTION_TABLE_TEMPERATURE "temperature"

/**
 * Every gas reaction that can fire in canister or tank air, pinned: canister air (`/datum/gas_mixture`
 * of a canister's volume, no holder) reacts once and ten times, and its moles and temperature must
 * match `pinned_rows()` within a relative 1e-5. Each scenario names the reaction it is there for,
 * which must react on the first call. A failure lists each value that moved as
 * "scenario (reaction), calls: gas expected got".
 *
 * With `GAS_REACTION_TABLE_PRINT` defined, the test logs every row it measured as
 * `PINNED_ROW\tgas_reaction_table\t<row>`, in the table's own syntax: the pinned values come from
 * that print, never typed by hand. Steam condensation is left out: its react() changes nothing.
 */
/datum/unit_test/gas_reaction_table

/datum/unit_test/gas_reaction_table/Run()
	var/list/pinned = pinned_rows()
	var/list/failures = list()
	var/list/seen = list()
	for(var/name, scenario in scenarios())
		var/reaction_type = scenario[1]
		var/datum/gas_mixture/air = new(1000)
		for(var/gas_id, amount in scenario[3])
			air.moles[gas_id] = amount
		air.private_temperature = scenario[2]
#ifdef GAS_REACTION_TABLE_PRINT
		var/list/start_gases = air.moles.Copy()
#endif
		for(var/calls in 1 to 10)
			air.react()
			if(calls == 1 && !air.reaction_results?[reaction_type])
				failures += "[name]: [reaction_type] did not react on the first call"
			if(calls != 1 && calls != 10)
				continue
			var/key = "[name] [calls]"
			seen[key] = TRUE
#ifdef GAS_REACTION_TABLE_PRINT
			log_world("PINNED_ROW\tgas_reaction_table\t[table_row(key, air, start_gases)]")
#endif
			if(!(key in pinned))
				failures += "[key]: no pinned row"
				continue
			compare(pinned[key], air, "[name] ([reaction_type]), [calls] call(s)", failures)
	for(var/key in pinned)
		if(!seen[key])
			failures += "[key]: pinned, but no such scenario"
	if(length(failures))
		TEST_FAIL("[length(failures)] pinned reaction values moved:\n[jointext(failures, "\n")]")

/// The table row for `air`, in the table's syntax: every gas the mix held at the start or holds now, then the temperature.
/datum/unit_test/gas_reaction_table/proc/table_row(key, datum/gas_mixture/air, list/start_gases)
	var/list/parts = list()
	for(var/gas_id in GLOB.meta_gas_info[META_GAS_ID])
		if(start_gases[gas_id] || air.moles[gas_id])
			parts += "[gas_id] = [num2text(air.moles[gas_id] || 0, 9)]"
	parts += "\"[GAS_REACTION_TABLE_TEMPERATURE]\" = [num2text(air.private_temperature, 9)]"
	return "\"[key]\" = list([jointext(parts, ", ")]),"

/// Adds a line to `failures` for each gas or the temperature of `air` that is not the value in `row`; a gas `row` leaves out is pinned at 0.
/datum/unit_test/gas_reaction_table/proc/compare(list/row, datum/gas_mixture/air, what, list/failures)
	for(var/gas_id in GLOB.meta_gas_info[META_GAS_ID])
		check(what, "[gas_id]", row[gas_id] || 0, air.moles[gas_id] || 0, failures)
	check(what, GAS_REACTION_TABLE_TEMPERATURE, row[GAS_REACTION_TABLE_TEMPERATURE], air.private_temperature, failures)
	for(var/quantity in row)
		if(quantity != GAS_REACTION_TABLE_TEMPERATURE && !(quantity in GLOB.meta_gas_info[META_GAS_ID]))
			failures += "[what]: unknown quantity [quantity]"

/// Adds a line to `failures` when `got` is further from `expected` than the tolerance; `what` and `quantity` name the value.
/datum/unit_test/gas_reaction_table/proc/check(what, quantity, expected, got, list/failures)
	var/tolerance = max(abs(expected) * GAS_REACTION_TABLE_TOLERANCE, GAS_REACTION_TABLE_FLOOR)
	if(!(abs(got - expected) <= tolerance))
		failures += "[what]: [quantity] expected [num2text(expected, 9)] got [num2text(got, 9)]"

/**
 * The scenarios, as name = list(reaction it is there for, temperature, gases in the order they go into the mix).
 * The same as the MILLA scenarios in rust/src/milla/reaction_table_tests.rs where MILLA's rule matches the DM one.
 */
/datum/unit_test/gas_reaction_table/proc/scenarios()
	return list(
		"plasma" = list(/datum/gas_reaction/standard/plasmafire, 1000, list(/datum/gas/plasma = 10, /datum/gas/oxygen = 100)),
		"plasma_supersaturated" = list(/datum/gas_reaction/standard/plasmafire, 1500, list(/datum/gas/plasma = 0.5, /datum/gas/oxygen = 100)),
		"plasma_oxygen_lean" = list(/datum/gas_reaction/standard/plasmafire, 1700, list(/datum/gas/plasma = 1000, /datum/gas/oxygen = 10)),
		"tritium" = list(/datum/gas_reaction/standard/tritfire, 500, list(/datum/gas/tritium = 1.5, /datum/gas/oxygen = 100)),
		"freon" = list(/datum/gas_reaction/standard/freonfire, 50, list(/datum/gas/freon = 1, /datum/gas/oxygen = 20)),
		"hydrogen" = list(/datum/gas_reaction/standard/h2fire, 1000, list(/datum/gas/hydrogen = 10, /datum/gas/oxygen = 100)),
		"n2o_breakdown" = list(/datum/gas_reaction/standard/nitrous_decomp, 1500, list(/datum/gas/nitrous_oxide = 10, /datum/gas/nitrogen = 50)),
		"agent_b" = list(/datum/gas_reaction/standard/agent_b_conversion, 1000, list(/datum/gas/agent_b = 10, /datum/gas/carbon_dioxide = 50, /datum/gas/plasma = 5)),
		"nitrium_decomposition" = list(/datum/gas_reaction/standard/nitrium_decomposition, 300, list(/datum/gas/nitrium = 10, /datum/gas/oxygen = 10, /datum/gas/nitrogen = 50)),
		"halon" = list(/datum/gas_reaction/standard/halon_o2removal, 400, list(/datum/gas/halon = 10, /datum/gas/oxygen = 50)),
		"pn_hydrogen" = list(/datum/gas_reaction/standard/proto_nitrate_hydrogen_response, 300, list(/datum/gas/hydrogen = 200, /datum/gas/proto_nitrate = 10)),
		"pn_tritium" = list(/datum/gas_reaction/standard/proto_nitrate_tritium_response, 300, list(/datum/gas/tritium = 100, /datum/gas/proto_nitrate = 10)),
		"pn_bz" = list(/datum/gas_reaction/standard/proto_nitrate_bz_response, 270, list(/datum/gas/bz = 100, /datum/gas/proto_nitrate = 100)),
		"n2o_formation" = list(/datum/gas_reaction/standard/nitrousformation, 220, list(/datum/gas/oxygen = 20, /datum/gas/nitrogen = 40, /datum/gas/bz = 10)),
		"bz_formation" = list(/datum/gas_reaction/standard/bzformation, 300, list(/datum/gas/nitrous_oxide = 20, /datum/gas/plasma = 20)),
		"pluoxium" = list(/datum/gas_reaction/standard/pluox_formation, 200, list(/datum/gas/carbon_dioxide = 20, /datum/gas/oxygen = 20, /datum/gas/tritium = 1)),
		"nitrium_formation" = list(/datum/gas_reaction/standard/nitrium_formation, 2000, list(/datum/gas/tritium = 30, /datum/gas/nitrogen = 20, /datum/gas/bz = 10)),
		"freon_formation" = list(/datum/gas_reaction/standard/freonformation, 800, list(/datum/gas/plasma = 10, /datum/gas/carbon_dioxide = 10, /datum/gas/bz = 10)),
		"noblium" = list(/datum/gas_reaction/standard/nobliumformation, 10, list(/datum/gas/nitrogen = 20, /datum/gas/tritium = 10)),
		"healium" = list(/datum/gas_reaction/standard/healium_formation, 100, list(/datum/gas/bz = 10, /datum/gas/freon = 10)),
		"healium_bulk" = list(/datum/gas_reaction/standard/healium_formation, 100, list(/datum/gas/bz = 1000, /datum/gas/freon = 1000)),
		"zauker_formation" = list(/datum/gas_reaction/standard/zauker_formation, 60000, list(/datum/gas/hypernoblium = 1, /datum/gas/nitrium = 10)),
		"pn_formation" = list(/datum/gas_reaction/standard/proto_nitrate_formation, 6000, list(/datum/gas/pluoxium = 10, /datum/gas/hydrogen = 10)),
		"pn_formation_bulk" = list(/datum/gas_reaction/standard/proto_nitrate_formation, 6000, list(/datum/gas/pluoxium = 300, /datum/gas/hydrogen = 1000)),
		"antinoblium" = list(/datum/gas_reaction/standard/antinoblium_replication, 300, list(/datum/gas/antinoblium = 5, /datum/gas/nitrogen = 100)),
		"miasma" = list(/datum/gas_reaction/standard/miaster, 500, list(/datum/gas/miasma = 50, /datum/gas/nitrogen = 50)),
		"zauker_decomposition" = list(/datum/gas_reaction/standard/zauker_decomp, 300, list(/datum/gas/zauker = 50, /datum/gas/nitrogen = 50)),
		// BZ slows noblium formation's tritium use and divides the energy it releases.
		"noblium_bz" = list(/datum/gas_reaction/standard/nobliumformation, 10, list(/datum/gas/nitrogen = 20, /datum/gas/tritium = 10, /datum/gas/bz = 5)),
		// Tritium and BZ equal beside 20 times the nitrogen: the rate cap limits noblium formation just under the BZ-scaled tritium cap.
		"noblium_bz_tritium_lean" = list(/datum/gas_reaction/standard/nobliumformation, 10, list(/datum/gas/nitrogen = 200, /datum/gas/tritium = 10, /datum/gas/bz = 10)),
		// Tritium under 1 % of the rate cap, the CO2 and twice the oxygen, so the tritium cap limits pluoxium formation.
		"pluoxium_tritium_lean" = list(/datum/gas_reaction/standard/pluox_formation, 200, list(/datum/gas/carbon_dioxide = 20, /datum/gas/oxygen = 20, /datum/gas/tritium = 0.02)),
		// Oxygen under 20x the halon and the temperature term, so the oxygen cap limits halon.
		"halon_oxygen_lean" = list(/datum/gas_reaction/standard/halon_o2removal, 2000, list(/datum/gas/halon = 10, /datum/gas/oxygen = 5)),
		// The BZ cap (20x the BZ, and BZ is at least 5) only limits nitrium formation above about 300,000 K, with more than 100 moles each of tritium and nitrogen.
		"nitrium_formation_bz_lean" = list(/datum/gas_reaction/standard/nitrium_formation, 400000, list(/datum/gas/tritium = 200, /datum/gas/nitrogen = 200, /datum/gas/bz = 5)),
	)

/// What the test measured on 2d9426c800 (the rows of the scenarios added after it on eb1612d233, with the same reaction code), from its print mode: "scenario calls" = list(gas = moles, ..., "temperature" = kelvin).
/datum/unit_test/gas_reaction_table/proc/pinned_rows()
	return list(
		"plasma 1" = list(/datum/gas/oxygen = 99.960495, /datum/gas/carbon_dioxide = 0.0740374029, /datum/gas/plasma = 9.90129948, /datum/gas/water_vapor = 0.0246791337, "temperature" = 1078.75549),
		"plasma 10" = list(/datum/gas/oxygen = 99.3996964, /datum/gas/carbon_dioxide = 1.12564468, /datum/gas/plasma = 8.49909973, /datum/gas/water_vapor = 0.375214964, "temperature" = 2277.09131),
		"plasma_supersaturated 1" = list(/datum/gas/oxygen = 99.9954987, /datum/gas/plasma = 0.491099983, /datum/gas/tritium = 0.00887283403, "temperature" = 1513.95984),
		"plasma_supersaturated 10" = list(/datum/gas/oxygen = 99.9216156, /datum/gas/plasma = 0.412099987, /datum/gas/water_vapor = 0.079272747, /datum/gas/tritium = 0.00855588447, "temperature" = 1733.41711),
		"plasma_oxygen_lean 1" = list(/datum/gas/oxygen = 2, /datum/gas/carbon_dioxide = 15, /datum/gas/plasma = 980, /datum/gas/water_vapor = 5, "temperature" = 2035.74792),
		"plasma_oxygen_lean 10" = list(/datum/gas/oxygen = 0, /datum/gas/carbon_dioxide = 18.75, /datum/gas/plasma = 975, /datum/gas/water_vapor = 6.25, "temperature" = 2121.58472),
		"tritium 1" = list(/datum/gas/oxygen = 99.625, /datum/gas/water_vapor = 0.75, /datum/gas/tritium = 0.75, "temperature" = 1423.63257),
		"tritium 10" = list(/datum/gas/oxygen = 99.2529297, /datum/gas/water_vapor = 1.49414062, /datum/gas/tritium = 0.005859375, "temperature" = 2331.29956),
		"freon 1" = list(/datum/gas/oxygen = 19.8874989, /datum/gas/carbon_dioxide = 0.125, /datum/gas/freon = 0.875, "temperature" = 13.4916353),
		"freon 10" = list(/datum/gas/oxygen = 19.8874989, /datum/gas/carbon_dioxide = 0.125, /datum/gas/freon = 0.875, "temperature" = 13.4916353),
		"hydrogen 1" = list(/datum/gas/oxygen = 99.6500015, /datum/gas/water_vapor = 0.699999988, /datum/gas/hydrogen = 9.30000019, "temperature" = 1809.24097),
		"hydrogen 10" = list(/datum/gas/oxygen = 96.2730637, /datum/gas/water_vapor = 7.45389795, /datum/gas/hydrogen = 2.54610205, "temperature" = 9406.42969),
		"n2o_breakdown 1" = list(/datum/gas/oxygen = 0.14774999, /datum/gas/nitrogen = 50.2955017, /datum/gas/nitrous_oxide = 9.7045002, "temperature" = 1545.47632),
		"n2o_breakdown 10" = list(/datum/gas/oxygen = 1.44447553, /datum/gas/nitrogen = 52.888958, /datum/gas/nitrous_oxide = 7.11105061, "temperature" = 1953.00818),
		"agent_b 1" = list(/datum/gas/oxygen = 0.5, /datum/gas/carbon_dioxide = 49.5, /datum/gas/plasma = 5, /datum/gas/agent_b = 9.97500038, "temperature" = 1004.10022),
		"agent_b 10" = list(/datum/gas/oxygen = 4.73289967, /datum/gas/carbon_dioxide = 45.4519424, /datum/gas/plasma = 4.47189999, /datum/gas/water_vapor = 0.132019073, /datum/gas/agent_b = 9.75279522, "temperature" = 1359.71887),
		"nitrium_decomposition 1" = list(/datum/gas/oxygen = 10, /datum/gas/nitrogen = 50.1004944, /datum/gas/nitrium = 9.89950466, /datum/gas/hydrogen = 0.100495778, "temperature" = 301.736023),
		"nitrium_decomposition 10" = list(/datum/gas/oxygen = 10, /datum/gas/nitrogen = 51.0312538, /datum/gas/nitrium = 8.96874523, /datum/gas/hydrogen = 1.03125536, "temperature" = 317.501465),
		"halon 1" = list(/datum/gas/oxygen = 47.8560905, /datum/gas/pluoxium = 0.267988741, /datum/gas/halon = 9.89280415, "temperature" = 405.834839),
		"halon 10" = list(/datum/gas/oxygen = 26.9566097, /datum/gas/pluoxium = 2.88042378, /datum/gas/halon = 8.84782982, "temperature" = 473.317383),
		"pn_hydrogen 1" = list(/datum/gas/hydrogen = 195, /datum/gas/proto_nitrate = 12.5, "temperature" = 296.212128),
		"pn_hydrogen 10" = list(/datum/gas/hydrogen = 150, /datum/gas/proto_nitrate = 35, "temperature" = 262.121277),
		"pn_tritium 1" = list(/datum/gas/tritium = 55.8823547, /datum/gas/hydrogen = 44.1176453, /datum/gas/proto_nitrate = 9.55882359, "temperature" = 551.414612),
		"pn_tritium 10" = list(/datum/gas/tritium = 55.8823547, /datum/gas/hydrogen = 44.1176453, /datum/gas/proto_nitrate = 9.55882359, "temperature" = 551.414612),
		"pn_bz 1" = list(/datum/gas/nitrogen = 2.41071439, /datum/gas/plasma = 4.82142878, /datum/gas/bz = 93.9732132, /datum/gas/proto_nitrate = 100, /datum/gas/helium = 9.64285755, "temperature" = 283.537933),
		"pn_bz 10" = list(/datum/gas/nitrogen = 2.41071439, /datum/gas/plasma = 4.82142878, /datum/gas/bz = 93.9732132, /datum/gas/proto_nitrate = 100, /datum/gas/helium = 9.64285755, "temperature" = 283.537933),
		"n2o_formation 1" = list(/datum/gas/oxygen = 0, /datum/gas/nitrogen = 0, /datum/gas/nitrous_oxide = 40, /datum/gas/bz = 10, "temperature" = 393.333344),
		"n2o_formation 10" = list(/datum/gas/oxygen = 0, /datum/gas/nitrogen = 0, /datum/gas/nitrous_oxide = 40, /datum/gas/bz = 10, "temperature" = 393.333344),
		"bz_formation 1" = list(/datum/gas/plasma = 19.919775, /datum/gas/nitrous_oxide = 19.9598885, /datum/gas/bz = 0.100280777, "temperature" = 302.657745),
		"bz_formation 10" = list(/datum/gas/plasma = 19.6053982, /datum/gas/nitrous_oxide = 19.802702, /datum/gas/bz = 0.493250608, "temperature" = 313.24231),
		"pluoxium 1" = list(/datum/gas/oxygen = 17.5, /datum/gas/carbon_dioxide = 15, /datum/gas/tritium = 0.949999988, /datum/gas/pluoxium = 5, /datum/gas/hydrogen = 0.049999997, "temperature" = 167.940506),
		"pluoxium 10" = list(/datum/gas/oxygen = 10, /datum/gas/carbon_dioxide = 0, /datum/gas/tritium = 0.799999952, /datum/gas/pluoxium = 20, /datum/gas/hydrogen = 0.199999988, "temperature" = 114.301498),
		"nitrium_formation 1" = list(/datum/gas/nitrogen = 19.3300285, /datum/gas/nitrium = 0.669971883, /datum/gas/tritium = 29.3300285, /datum/gas/bz = 9.96650124, "temperature" = 1956.13831),
		"nitrium_formation 10" = list(/datum/gas/nitrogen = 13.9749279, /datum/gas/nitrium = 6.02507401, /datum/gas/tritium = 23.9749279, /datum/gas/bz = 9.69874573, "temperature" = 1548.20093),
		"freon_formation 1" = list(/datum/gas/carbon_dioxide = 9.7458849, /datum/gas/plasma = 9.49177074, /datum/gas/bz = 9.91529465, /datum/gas/freon = 0.847049057, "temperature" = 690.276611),
		"freon_formation 10" = list(/datum/gas/carbon_dioxide = 9.10440636, /datum/gas/plasma = 8.20881176, /datum/gas/bz = 9.70146751, /datum/gas/freon = 2.98531413, "temperature" = 512.729004),
		"noblium 1" = list(/datum/gas/nitrogen = 17, /datum/gas/hypernoblium = 0.299999982, /datum/gas/tritium = 8.5, "temperature" = 5858.53613),
		"noblium 10" = list(/datum/gas/nitrogen = 17, /datum/gas/hypernoblium = 0.299999982, /datum/gas/tritium = 8.5, "temperature" = 5858.53613),
		"healium 1" = list(/datum/gas/bz = 9.090909, /datum/gas/freon = 0, /datum/gas/healium = 10.909091, "temperature" = 2243.75),
		"healium 10" = list(/datum/gas/bz = 9.090909, /datum/gas/freon = 0, /datum/gas/healium = 10.909091, "temperature" = 2243.75),
		"healium_bulk 1" = list(/datum/gas/bz = 992.5, /datum/gas/freon = 917.5, /datum/gas/healium = 90.0000076, "temperature" = 109.006561),
		"healium_bulk 10" = list(/datum/gas/bz = 915.278259, /datum/gas/freon = 68.0610809, /datum/gas/healium = 1016.66052, "temperature" = 938.552673),
		"zauker_formation 1" = list(/datum/gas/hypernoblium = 0.996999979, /datum/gas/nitrium = 9.85000038, /datum/gas/zauker = 0.149999991, "temperature" = 58740.5625),
		"zauker_formation 10" = list(/datum/gas/hypernoblium = 0.972441852, /datum/gas/nitrium = 8.6220932, /datum/gas/zauker = 1.37790668, "temperature" = 50126.3789),
		"pn_formation 1" = list(/datum/gas/pluoxium = 9, /datum/gas/hydrogen = 0, /datum/gas/proto_nitrate = 11, "temperature" = 5431.6665),
		"pn_formation 10" = list(/datum/gas/pluoxium = 9, /datum/gas/hydrogen = 0, /datum/gas/proto_nitrate = 11, "temperature" = 5431.6665),
		"pn_formation_bulk 1" = list(/datum/gas/pluoxium = 294, /datum/gas/hydrogen = 940, /datum/gas/proto_nitrate = 66, "temperature" = 5909.5835),
		"pn_formation_bulk 10" = list(/datum/gas/pluoxium = 243.655273, /datum/gas/hydrogen = 391.552887, /datum/gas/proto_nitrate = 642.291931, "temperature" = 5244.16797),
		"antinoblium 1" = list(/datum/gas/nitrogen = 99.9444427, /datum/gas/antinoblium = 5.05555534, "temperature" = 300.15802),
		"antinoblium 10" = list(/datum/gas/nitrogen = 99.4158325, /datum/gas/antinoblium = 5.5841732, "temperature" = 301.669952),
		"miasma 1" = list(/datum/gas/oxygen = 22.8425007, /datum/gas/nitrogen = 50, /datum/gas/miasma = 27.1574993, "temperature" = 500.045685),
		"miasma 10" = list(/datum/gas/oxygen = 50, /datum/gas/nitrogen = 50, /datum/gas/miasma = 0, "temperature" = 500.100006),
		"zauker_decomposition 1" = list(/datum/gas/oxygen = 6, /datum/gas/nitrogen = 64, /datum/gas/zauker = 30, "temperature" = 467.159668),
		"zauker_decomposition 10" = list(/datum/gas/oxygen = 15, /datum/gas/nitrogen = 85, /datum/gas/zauker = 0, "temperature" = 2786.5),
		"noblium_bz 1" = list(/datum/gas/nitrogen = 17, /datum/gas/hypernoblium = 0.299999982, /datum/gas/tritium = 9, /datum/gas/bz = 5, "temperature" = 1067.25647),
		"noblium_bz 10" = list(/datum/gas/nitrogen = 17, /datum/gas/hypernoblium = 0.299999982, /datum/gas/tritium = 9, /datum/gas/bz = 5, "temperature" = 1067.25647),
		"noblium_bz_tritium_lean 1" = list(/datum/gas/nitrogen = 179, /datum/gas/hypernoblium = 2.0999999, /datum/gas/tritium = 4.75, /datum/gas/bz = 10, "temperature" = 528.558105),
		"noblium_bz_tritium_lean 10" = list(/datum/gas/nitrogen = 179, /datum/gas/hypernoblium = 2.0999999, /datum/gas/tritium = 4.75, /datum/gas/bz = 10, "temperature" = 528.558105),
		"pluoxium_tritium_lean 1" = list(/datum/gas/oxygen = 19, /datum/gas/carbon_dioxide = 18, /datum/gas/tritium = 0, /datum/gas/pluoxium = 2, /datum/gas/hydrogen = 0.0199999996, "temperature" = 185.633606),
		"pluoxium_tritium_lean 10" = list(/datum/gas/oxygen = 19, /datum/gas/carbon_dioxide = 18, /datum/gas/tritium = 0, /datum/gas/pluoxium = 2, /datum/gas/hydrogen = 0.0199999996, "temperature" = 185.633606),
		"halon_oxygen_lean 1" = list(/datum/gas/oxygen = 0, /datum/gas/pluoxium = 0.625, /datum/gas/halon = 9.75, "temperature" = 2106.40576),
		"halon_oxygen_lean 10" = list(/datum/gas/oxygen = 0, /datum/gas/pluoxium = 0.625, /datum/gas/halon = 9.75, "temperature" = 2106.40576),
		"nitrium_formation_bz_lean 1" = list(/datum/gas/nitrogen = 100, /datum/gas/nitrium = 100, /datum/gas/tritium = 100, /datum/gas/bz = 0, "temperature" = 607500.062),
		"nitrium_formation_bz_lean 10" = list(/datum/gas/nitrogen = 100, /datum/gas/nitrium = 100, /datum/gas/tritium = 100, /datum/gas/bz = 0, "temperature" = 607500.062),
	)

#undef GAS_REACTION_TABLE_TOLERANCE
#undef GAS_REACTION_TABLE_FLOOR
#undef GAS_REACTION_TABLE_TEMPERATURE
