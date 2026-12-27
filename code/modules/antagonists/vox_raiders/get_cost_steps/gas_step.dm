/datum/get_cost_step/gas_step/can_process_object(obj/process_object, obj/machinery/vox_trader/trader, list/temp_values)
	return process_object.return_obj_air()

/datum/get_cost_step/gas_step/process_object(obj/process_object, obj/machinery/vox_trader/trader, list/temp_values)
	var/datum/gas_mixture/canister_mix = process_object.return_obj_air()
	if(!canister_mix.total_moles())
		return

	var/list/canister_gas = canister_mix.moles

	var/worth = 0
	var/list/gas_values = GLOB.meta_gas_info[META_BASE_VALUE]
	for(var/gas_id, value in canister_gas)
		worth += ROUND_UP(gas_values[gas_id] * value)
		if(worth > MAX_GAS_CREDITS)
			worth = MAX_GAS_CREDITS
			break

	temp_values[TRAIDER_VALUE_TEMP_VALUES_SUM] += worth
