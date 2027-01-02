/// An element to make an /obj explode based on gas pressure when broken
/datum/element/volatile_gas_storage
	element_flags = ELEMENT_BESPOKE
	argument_hash_start_idx = 2

	/// The minimum pressure of the gas storage to consider an explosion when broken
	var/minimum_explosive_pressure
	/// The max pressure to stop scaling the explosion at, you can go higher but the explosion range will stay at max
	var/max_explosive_pressure
	/// The max explsion range at the max pressure
	var/max_explosive_force

/datum/element/volatile_gas_storage/Attach(datum/target, minimum_explosive_pressure = 5000, max_explosive_pressure = 100000, max_explosive_force = 9)
	. = ..()
	if(istype(target, /obj/machinery/atmospherics/components))
		RegisterSignal(target, COMSIG_OBJ_BREAK, PROC_REF(atmos_component_break))
	else if(isobj(target))
		RegisterSignal(target, COMSIG_OBJ_BREAK, PROC_REF(obj_break))
	else
		return ELEMENT_INCOMPATIBLE

	src.minimum_explosive_pressure = minimum_explosive_pressure
	src.max_explosive_pressure = max_explosive_pressure
	src.max_explosive_force = max_explosive_force

/datum/element/volatile_gas_storage/Detach(datum/source, ...)
	. = ..()
	UnregisterSignal(source, COMSIG_OBJ_BREAK)

/datum/element/volatile_gas_storage/proc/break_atom(atom/origin, datum/gas_mixture/released_gas)
	var/expelled_pressure = min(released_gas?.return_pressure(), max_explosive_pressure)

	if(expelled_pressure < minimum_explosive_pressure)
		return

	var/explosive_force = ceil((expelled_pressure / max_explosive_pressure) * max_explosive_force )
	// This is supposed to represent only shrapnel and no fire
	// Maybe one day we'll get something a bit better
	explosion(get_turf(origin), light_impact_range = explosive_force, smoke = FALSE)

/datum/element/volatile_gas_storage/proc/atmos_component_break(obj/machinery/atmospherics/components/owner)
	SIGNAL_HANDLER
	for(var/datum/gas_mixture/gas_contents as anything in owner.airs)
		if(!gas_contents)
			continue
		break_atom(owner, gas_contents)

/datum/element/volatile_gas_storage/proc/obj_break(obj/owner)
	SIGNAL_HANDLER
	break_atom(owner, owner.return_obj_air())
