/** A simple rudimentary gasmix to information list converter. Can be used for UIs.
 * Args:
 * * gasmix: [/datum/gas_mixture]
 * * name: String used to name the list, optional.
 * Returns: A list parsed_gasmixes with the following structure:
 * - parsed_gasmixes Value: Assoc List     Desc: The thing we return
 * -- Key: name Value: String         Desc: Gasmix Name
 * -- Key: temperature Value: Number         Desc: Temperature in kelvins
 * -- Key: volume Value: Number         Desc: Volume in liters
 * -- Key: pressure Value: Number         Desc: Pressure in kPa
 * -- Key: oxygen Value: Number   Desc: Amount of mols of O2
 * -- Key: carbon_dioxide Value: Number   Desc: Amount of mols of CO2
 * -- Key: nitrogen Value: Number   Desc: Amount of mols of N2
 * -- Key: toxins Value: Number   Desc: Amount of mols of plasma
 * -- Key: sleeping_agent Value: Number   Desc: Amount of mols of N2O
 * -- Key: agent_b Value: Number   Desc: Amount of mols of agent B
 * -- Key: total_moles Value: Number   Desc: Total amount of mols in the mixture
 * Returned list should always be filled with keys even if value are nulls.
 */

// TODO: Port gas_mixture_parser from TG
/proc/gas_mixture_parser(datum/gas_mixture/gasmix, name)
	. = list(
		"gases" = list(),
		"reactions" = list(),
		"name" = format_text(name),
		TLV_TOTAL_MOLES = null,
		TLV_TEMPERATURE = null,
		"volume" = null,
		TLV_PRESSURE = null,
		"reference" = null,
	)
	if(!gasmix)
		return

	if(!gasmix)
		return
	var/list/cached_gas_id = GAS_META[META_GAS_ID]
	var/list/cached_gas_name = GAS_META[META_GAS_NAME]
	for(var/gas_path, amount in gasmix.moles)
		.["gases"] += list(list(
			cached_gas_id[gas_path],
			cached_gas_name[gas_path],
			amount,
		))
	for(var/datum/gas_reaction/standard/reaction_result as anything in gasmix.reaction_results)
		.["reactions"] += list(list(
			initial(reaction_result.id),
			initial(reaction_result.name),
			gasmix.reaction_results[reaction_result],
		))
	.[TLV_TOTAL_MOLES] = gasmix.total_moles()
	.[TLV_TEMPERATURE] = gasmix.temperature()
	.["volume"] = gasmix.volume
	.[TLV_PRESSURE] = gasmix.return_pressure()
	.["reference"] = gasmix.UID()

/proc/register_id(id_tag, atom/object, list/register_in)
	var/datum/weakref/ref = WEAKREF(object)
	/* use this to debug only
	if(id_tag in register_in)
		if(register_in[id_tag] == ref)
			return
		CRASH("Object of type [object.type] with id ([id_tag]) already exist in register list")
	*/
	register_in[id_tag] = ref

/**
 * A simple helper proc that checks if the contents of a list of gases are within acceptable terms.
 *
 * Arguments:
 * * gases: The list of gases which contents are being checked
 * * acceptable_gas_bounds: An associated list of gas types and acceptable boundaries in moles. e.g. /datum/gas/oxygen = list(16, 30)
 * * * if the assoc list is null, then it'll be considered a safe gas and won't return FALSE.
 * * extraneous_gas_limit: If a gas not in gases is found, this is the limit above which the proc will return FALSE.
 *
 * Returns TRUE if the list of gases is acceptable, FALSE otherwise.
 */
/proc/check_gases(list/gases, list/acceptable_gas_bounds, extraneous_gas_limit = 0.1)
	SHOULD_BE_PURE(TRUE)

	var/list/gases_to_check = acceptable_gas_bounds.Copy() // thank you spaceman
	for(var/id, gas_moles in gases)
		if(!(id in gases_to_check))
			if(gas_moles > extraneous_gas_limit)
				return FALSE
			continue
		var/list/boundaries = gases_to_check[id]
		if(boundaries && !ISINRANGE(gas_moles, boundaries[1], boundaries[2]))
			return FALSE
		gases_to_check -= id
	///Check that gases absent from the turf have a lower boundary of zero or none at all, otherwise return FALSE
	for(var/id, value in gases_to_check)
		var/list/boundaries = value
		if(boundaries && boundaries[1] > 0)
			return FALSE
	return TRUE
