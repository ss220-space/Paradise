//"immutable" gas mixture used for immutable calculations
//it can be changed, but any changes will ultimately be undone before they can have any effect

/datum/gas_mixture/immutable
	var/initial_temperature
	gc_share = TRUE

/datum/gas_mixture/immutable/New()
	..()
	garbage_collect()
	copy_type = type

/datum/gas_mixture/immutable/garbage_collect()
	private_temperature = initial_temperature
	moles.Cut()

/datum/gas_mixture/immutable/merge()
	return FALSE //we're immutable.

/datum/gas_mixture/immutable/react()
	return FALSE //we're immutable.

/datum/gas_mixture/immutable/copy()
	return new type //we're immutable, so we can just return a new instance.

/datum/gas_mixture/immutable/copy_from()
	return FALSE //we're immutable.

/datum/gas_mixture/immutable/copy_from_ratio()
	return FALSE //we're immutable.

/datum/gas_mixture/immutable/set_gas(gas_specie, amount)
	return

//used by space tiles
/datum/gas_mixture/immutable/space
	initial_temperature = TCMB

/datum/gas_mixture/immutable/space/heat_capacity()
	return HEAT_CAPACITY_VACUUM

/datum/gas_mixture/immutable/space/remove()
	return copy() //we're always empty, so we can just return a copy.

/datum/gas_mixture/immutable/space/remove_ratio()
	return copy() //we're always empty, so we can just return a copy.

//planet side stuff
/datum/gas_mixture/immutable/planetary
	var/list/initial_gas = list()

// Intentionally duplicate code to save microseconds on a call to parent
/datum/gas_mixture/immutable/planetary/garbage_collect()
	private_temperature = initial_temperature
	moles = initial_gas.Copy()

/datum/gas_mixture/immutable/planetary/proc/parse_string_immutable(gas_string) //I know I know, I need this tho
	gas_string = SSair.preprocess_gas_string(gas_string)

	var/list/mix = initial_gas
	var/list/gas = params2list(gas_string)
	if(gas["TEMP"])
		initial_temperature = text2num(gas["TEMP"])
		private_temperature = initial_temperature
		gas -= "TEMP"
	mix.Cut()
	for(var/id, value in gas)
		var/path = id
		if(!ispath(path))
			path = gas_id2path(path) //a lot of these strings can't have embedded expressions (especially for mappers), so support for IDs needs to stick around
		mix[path] = text2num(value)
	var/list/cached_moles = moles
	for(var/gas_id, value in mix)
		cached_moles[gas_id] = value
