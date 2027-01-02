/**
 * Maximum pressure a canister can withstand is 9.2e13 kPa at a minimum of 2.7K which would contain a horrifying 4,098,150,709.4 moles.
 * We don't want players making that much credits so we limit the total amount earned to MAX_GAS_CREDITS
*/
/datum/export/gas_canister
	cost = CARGO_CRATE_VALUE * 0.05 //Base cost of canister. You get more for nice gases inside.
	receipt_label = "Газовые канистры, шт."
	export_types = list(/obj/machinery/portable_atmospherics/canister)

/datum/export/gas_canister/get_base_cost(obj/machinery/portable_atmospherics/canister/canister)
	var/datum/gas_mixture/canister_mix = canister.return_obj_air()
	if(!canister_mix.total_moles())
		return 0

	var/static/list/gases_to_check = list(
		TLV_BZ = 1,
		TLV_NITRIUM = 1,
		TLV_HYPERNOBLIUM = 1,
		TLV_MIASMA = 1,
		TLV_TRITIUM = 1,
		TLV_PLUOXIUM = 1,
		TLV_FREON = 1,
		TLV_H2 = 1,
		TLV_HELIUM = 1,
		TLV_PROTO_NITRATE = 1,
		TLV_ZAUKER = 1,
		TLV_HEALIUM = 1,
		TLV_ANTINOBLIUM = 1,
		TLV_HALON = 1,
	)

	var/worth = cost
	var/list/gas_base_values = GAS_META[META_BASE_VALUE]
	for(var/gas_type, amount in canister_mix.moles)
		var/datum/gas/gas = gas_type
		if(!(gas.cargo_flags & GAS_EXPORTABLE))
			continue
		worth += ROUND_UP(gas_base_values[gas_type] * amount)
		if(worth > MAX_GAS_CREDITS)
			worth = MAX_GAS_CREDITS
			break

	return worth

//Crates
//Gives one crate value
/datum/export/crate
	unit_name = "crate"
	cost = 5 //CARGO_CRATE_VALUE world is not ready for crate cost one crate
	sales_market = EXPORT_NONE
	k_elasticity = 0
	export_types = list(/obj/structure/closet/crate)
