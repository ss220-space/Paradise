/proc/molar_cmp_less_than(a, b, epsilon = MAXIMUM_ERROR_GAS_REMOVAL)
	return (a < (b + epsilon))

/proc/molar_cmp_greater_than(a, b, epsilon = MAXIMUM_ERROR_GAS_REMOVAL)
	return ((a + epsilon) > b)

/proc/molar_cmp_equals(a, b, epsilon = MAXIMUM_ERROR_GAS_REMOVAL)
	return (((a + epsilon) > b) && ((a - epsilon) < b))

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

GLOBAL_LIST_EMPTY(reaction_handbook)
GLOBAL_LIST_EMPTY(gas_handbook)

/// Automatically populates gas_handbook and reaction_handbook. They are formatted lists containing information regarding gases and reactions they participate in.
/// Structure can be found in TS form at AtmosHandbook.tsx
/proc/atmos_handbooks_init()
	if(length(GLOB.reaction_handbook))
		GLOB.reaction_handbook = list()
	if(length(GLOB.gas_handbook))
		GLOB.gas_handbook = list()

	/// Final product is a numbered list, this one is assoc just so we can generate the "reactions" entry easily.
	var/list/momentary_gas_list = list()

	for(var/datum/gas/gas_path as anything in subtypesof(/datum/gas))
		var/list/gas_info = list()
		var/list/meta_information = GLOB.meta_gas_info
		if(!meta_information[META_GAS_ID])
			continue
		gas_info["id"] = meta_information[META_GAS_ID][gas_path]
		gas_info["name"] = meta_information[META_GAS_NAME][gas_path]
		gas_info["description"] = meta_information[META_GAS_DESC][gas_path]
		gas_info["specific_heat"] = meta_information[META_GAS_SPECIFIC_HEAT][gas_path]
		gas_info["export_value"] = (gas_path::cargo_flags & GAS_EXPORTABLE) ? gas_path::base_value : 0
		gas_info["reactions"] = list()
		momentary_gas_list[gas_path] = gas_info

	for(var/datum/gas_reaction/standard/reaction_path as anything in valid_subtypesof(/datum/gas_reaction))
		var/datum/gas_reaction/reaction = new reaction_path
		var/list/reaction_info = list()
		reaction_info["id"] = reaction.id
		reaction_info["name"] = reaction.name
		reaction_info["description"] = reaction.desc
		reaction_info["factors"] = list()
		for(var/factor in reaction.factor)
			var/list/factor_info = list()
			factor_info["desc"] = reaction.factor[factor]
			if(factor in momentary_gas_list)
				momentary_gas_list[factor]["reactions"] += list(reaction.id = reaction.name)
				factor_info["factor_id"] = momentary_gas_list[factor]["id"] //Gas id
				factor_info["factor_type"] = "gas"
				factor_info["factor_name"] = momentary_gas_list[factor]["name"] //Common name
			else
				factor_info["factor_name"] = factor
				factor_info["factor_type"] = "misc"
				if(factor == GAS_REACTION_FACTOR_TEMPERATURE || factor == GAS_REACTION_FACTOR_PRESSURE)
					factor_info["tooltip"] = "На реакцию влияет [LOWER_TEXT(factor)] места, где происходит реакция."
				else if(factor == GAS_REACTION_FACTOR_ENERGY)
					factor_info["tooltip"] = "Энергия, высвобождаемая реакцией. Может приводить или не приводить к линейному изменению температуры в зависимости от множества других факторов."
				else if(factor == GAS_REACTION_FACTOR_RADIATION)
					factor_info["tooltip"] = "Эта реакция испускает опасную радиацию — принимайте меры предосторожности."
				else if(factor == GAS_REACTION_FACTOR_HOT_LOCATION)
					factor_info["tooltip"] = "Эта реакция имеет особое поведение при возникновении в определённых местах."
				else if(factor == GAS_REACTION_FACTOR_HOT_ICE)
					factor_info["tooltip"] = "Горячий лёд — это затвердевшие стопки плазмы. Поджигание одной из них приведёт к бушующему пожару."
			reaction_info["factors"] += list(factor_info)
		GLOB.reaction_handbook += list(reaction_info)
		qdel(reaction)

	for(var/gas_info_index in momentary_gas_list)
		GLOB.gas_handbook += list(momentary_gas_list[gas_info_index])

/// Returns an assoc list of the gas handbook and the reaction handbook.
/// For UIs, simply do data += return_atmos_handbooks() to use.
/proc/return_atmos_handbooks()
	return list("gasInfo" = GLOB.gas_handbook, "reactionInfo" = GLOB.reaction_handbook, "moneySymbol" = MONEY_SYMBOL, "moneyName" = MONEY_NAME)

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
