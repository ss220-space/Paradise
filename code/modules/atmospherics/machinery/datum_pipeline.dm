/datum/pipeline
	var/datum/gas_mixture/air
	var/list/datum/gas_mixture/other_airs = list()

	var/list/obj/machinery/atmospherics/pipe/members = list()
	var/list/obj/machinery/atmospherics/other_atmosmch = list()
	/// The valves and connectors in other_atmosmch, the only machinery reconcile_air() needs to look at
	var/list/obj/machinery/atmospherics/reconcile_machinery = list()

	var/update = TRUE

	var/alert_pressure = 0

/datum/pipeline/New()
	SSair.pipenets += src

/datum/pipeline/Destroy()
	SSair.pipenets -= src
	if(air?.volume)
		temporarily_store_air()
	for(var/obj/machinery/atmospherics/pipe/P in members)
		P.parent = null
	for(var/obj/machinery/atmospherics/A in other_atmosmch)
		A.nullifyPipenet(src)

	LAZYCLEARLIST(members)
	LAZYCLEARLIST(other_atmosmch)
	LAZYCLEARLIST(reconcile_machinery)
	LAZYCLEARLIST(other_airs)
	return ..()

/datum/pipeline/process()//This use to be called called from the pipe networks
	if(update)
		update = FALSE
		reconcile_air()
	return

GLOBAL_VAR_INIT(pipenetwarnings, 10)

/datum/pipeline/proc/build_pipeline(obj/machinery/atmospherics/base)
	var/volume = 0
	if(istype(base, /obj/machinery/atmospherics/pipe))
		var/obj/machinery/atmospherics/pipe/E = base
		volume = E.volume
		alert_pressure = E.alert_pressure
		E.clear_parent()
		E.parent = src
		members += E
		if(E.air_temporary)
			air = E.air_temporary
			E.air_temporary = null
	else
		addMachineryMember(base)
	if(!air)
		air = new
	var/list/possible_expansions = list(base)
	var/datum/gas_mixture/pipeline_air = air
	var/list/pipeline_members = members
	while(length(possible_expansions) > 0)
		for(var/obj/machinery/atmospherics/borderline as anything in possible_expansions)

			var/list/result = borderline.pipeline_expansion(src)

			if(length(result) > 0)
				for(var/obj/machinery/atmospherics/P as anything in result)
					if(istype(P, /obj/machinery/atmospherics/pipe))
						var/obj/machinery/atmospherics/pipe/item = P
						var/datum/pipeline/other = item.parent
						if(other && other != src && !QDELETED(other) && !(item in pipeline_members))
							// Taking its pipes over one by one would leave its gas behind in a pipenet with no pipes, so it joins whole
							for(var/obj/machinery/atmospherics/pipe/joined as anything in other.members)
								volume += joined.volume
								alert_pressure = min(alert_pressure, joined.alert_pressure)
							merge(other)
						if(!(item in pipeline_members))

							if(item.parent)
								stack_trace("[item.type] \[\ref[item]] added to a pipenet while still having one ([item.parent]) (pipes leading to the same spot stacking in one turf). Starts from:[base.type]([base]). Nearby: [item.x], [item.y], [item.z].")
							pipeline_members += item
							possible_expansions += item

							volume += item.volume
							item.clear_parent()
							item.parent = src

							alert_pressure = min(alert_pressure, item.alert_pressure)

							if(item.air_temporary)
								pipeline_air.merge(item.air_temporary)
								item.air_temporary = null
					else if(P)
						P.setPipenet(src, borderline)
						addMachineryMember(P)

			possible_expansions -= borderline

	air.volume = volume

/datum/pipeline/proc/addMachineryMember(obj/machinery/atmospherics/A)
	other_atmosmch |= A
	if(A.reconciles_air)
		reconcile_machinery |= A
	var/datum/gas_mixture/G = A.returnPipenetAir(src)
	other_airs |= G

/datum/pipeline/proc/addMember(obj/machinery/atmospherics/A, obj/machinery/atmospherics/N)
	update = TRUE
	if(istype(A, /obj/machinery/atmospherics/pipe))
		var/obj/machinery/atmospherics/pipe/P = A
		P.parent = src
		var/list/adjacent = P.pipeline_expansion()
		for(var/obj/machinery/atmospherics/pipe/I in adjacent)
			// A pipe with no pipenet yet is taken in below
			if(I.parent == src || !I.parent)
				continue
			var/datum/pipeline/E = I.parent
			merge(E)
		if(!members.Find(P))
			members += P
			air.volume += P.volume
		take_in_unowned(P)
	else
		A.setPipenet(src, N)
		addMachineryMember(A)

/// Takes in what's joined to `start` and has no pipenet yet: a pipe laid on its own and the pipes past it,
/// and a machine side that had nothing on it before
/datum/pipeline/proc/take_in_unowned(obj/machinery/atmospherics/pipe/start)
	var/list/to_visit = list(start)
	while(length(to_visit))
		var/obj/machinery/atmospherics/pipe/current = to_visit[length(to_visit)]
		to_visit.len--
		for(var/obj/machinery/atmospherics/next as anything in current.pipeline_expansion())
			if(!next)
				continue
			if(istype(next, /obj/machinery/atmospherics/pipe))
				var/obj/machinery/atmospherics/pipe/item = next
				if(item.parent)
					continue
				item.parent = src
				members += item
				air.volume += item.volume
				alert_pressure = min(alert_pressure, item.alert_pressure)
				if(item.air_temporary)
					air.merge(item.air_temporary)
					item.air_temporary = null
				to_visit += item
			else if(!next.returnPipenet(current) && (current in next.pipeline_expansion()))
				next.setPipenet(src, current)
				addMachineryMember(next)

/datum/pipeline/proc/merge(datum/pipeline/E)
	air.volume += E.air.volume
	members.Add(E.members)
	for(var/obj/machinery/atmospherics/pipe/S in E.members)
		S.clear_parent()
		S.parent = src
	air.merge(E.air)
	for(var/obj/machinery/atmospherics/A in E.other_atmosmch)
		A.replacePipenet(E, src)
	other_atmosmch |= (E.other_atmosmch)
	reconcile_machinery |= E.reconcile_machinery
	other_airs |= (E.other_airs)
	E.members.Cut()
	E.other_atmosmch.Cut()
	E.reconcile_machinery.Cut()
	E.other_airs.Cut()
	update = TRUE
	qdel(E)

/// Takes a pipe that's going away out of this pipenet and splits off the pieces it cut off, so the rest keeps its pipenet.
/// Returns the pipe's share of the gas, for the caller to release. Machines joined to it leave when it lets go of them.
/datum/pipeline/proc/remove_pipe(obj/machinery/atmospherics/pipe/gone)
	members -= gone
	gone.parent = null
	if(air.volume > 0)
		. = air.remove_ratio(gone.volume / air.volume)
	air.volume -= gone.volume
	update = TRUE
	if(!length(members))
		qdel(src)
		return
	var/list/joined = list()
	for(var/obj/machinery/atmospherics/pipe/neighbour in gone.pipeline_expansion())
		if(neighbour.parent == src)
			joined |= neighbour
	// With one pipe or less next to it nothing can be cut off
	if(length(joined) > 1)
		split_off_pieces(joined)

/// Walks out from each pipe the gone one was joined to, one pipe from each walk at a time.
/// Walks that meet are on the same piece. A walk that runs out of pipes found a piece that's cut off.
/// Stops when one walk is left going, that one is the piece we keep. So it only walks about as far as the smaller pieces.
/// pipeline_expansion() gives multi-z pipes' links up and down too, so the walk follows them.
/datum/pipeline/proc/split_off_pieces(list/starts)
	var/walks = length(starts)
	/// Which walk found each pipe
	var/list/found_by = list()
	/// Pipes each walk still has to look past
	var/list/to_visit = list()
	/// Pipes each walk found
	var/list/found = list()
	/// The walk each walk got joined into, or itself
	var/list/joined_into = list()
	for(var/walk in 1 to walks)
		found_by[starts[walk]] = walk
		to_visit += list(list(starts[walk]))
		found += list(list(starts[walk]))
		joined_into += walk
	/// The walks that ran out of pipes
	var/list/cut_off = list()
	var/going = walks
	while(going > 1)
		for(var/walk in 1 to walks)
			if(joined_into[walk] != walk)
				continue
			var/list/visit = to_visit[walk]
			if(!length(visit))
				continue
			var/list/mine = found[walk]
			var/obj/machinery/atmospherics/pipe/current = visit[length(visit)]
			visit.len--
			for(var/obj/machinery/atmospherics/pipe/next in current.pipeline_expansion())
				if(next.parent != src)
					continue
				var/other = found_by[next]
				if(!other)
					found_by[next] = walk
					visit += next
					mine += next
					continue
				while(joined_into[other] != other)
					other = joined_into[other]
				if(other == walk)
					continue
				// Met another walk, so it's all one piece
				joined_into[other] = walk
				mine += found[other]
				var/list/other_visit = to_visit[other]
				if(length(other_visit))
					visit += other_visit
					going--
				else
					// That walk had already run out, a link only one side lists led back to it
					cut_off -= other
			if(!length(visit))
				cut_off += walk
				going--
			if(going <= 1)
				break
	for(var/cut_walk in cut_off)
		make_piece(found[cut_walk])

/// Gives some of our pipes a pipenet of their own, with their share of the gas and the machines on them
/datum/pipeline/proc/make_piece(list/pipes)
	var/datum/pipeline/piece = new()
	piece.alert_pressure = alert_pressure
	var/piece_volume = 0
	for(var/obj/machinery/atmospherics/pipe/pipe as anything in pipes)
		pipe.parent = piece
		piece_volume += pipe.volume
		// A pipe's pipeline_expansion() lists its node vars: atmospherics machinery, or null for an empty node
		for(var/obj/machinery/atmospherics/machine as anything in pipe.pipeline_expansion())
			if(!machine || istype(machine, /obj/machinery/atmospherics/pipe))
				continue
			machine.setPipenet(piece, pipe)
			piece.addMachineryMember(machine)
	piece.members = pipes
	members -= pipes
	piece.air = new
	piece.air.volume = piece_volume
	if(air.volume > 0)
		piece.air.merge(air.remove_ratio(piece_volume / air.volume))
	air.volume -= piece_volume
	for(var/obj/machinery/atmospherics/machine as anything in piece.other_atmosmch)
		if(!has_machine(machine))
			other_atmosmch -= machine
			reconcile_machinery -= machine
	// A machine can have more than one air here, so list them again the way building a pipenet does
	other_airs.Cut()
	for(var/obj/machinery/atmospherics/machine as anything in other_atmosmch)
		other_airs |= machine.returnPipenetAir(src)

/// One of a machine's sides moved off this pipenet. It stays on it if another of its sides is still here.
/datum/pipeline/proc/machine_side_left(obj/machinery/atmospherics/machine, datum/gas_mixture/side_air)
	update = TRUE
	other_airs -= side_air
	if(has_machine(machine))
		other_airs |= machine.returnPipenetAir(src)
	else
		other_atmosmch -= machine
		reconcile_machinery -= machine

/// If any side of this machine is on us
/datum/pipeline/proc/has_machine(obj/machinery/atmospherics/machine)
	return (src in machine.return_pipenets())

/// Adds A, just put down next to us, to our pipenet on that side.
/// A side that had nothing on it (a machine's open side, a pipe laid on its own) has no pipenet yet: then it joins the pipenet A
/// already has from another neighbour, or that pipenet takes us in later (take_in_unowned()), or A's build_network() builds one with us in it.
/obj/machinery/atmospherics/proc/addMember(obj/machinery/atmospherics/A)
	var/datum/pipeline/P = returnPipenet(A)
	if(P)
		P.addMember(A, src)
		return
	// A neighbour handled before us may have already put A on a pipenet; take_in_unowned() ran before our node pointed at A
	var/datum/pipeline/joined = A.returnPipenet(src)
	joined?.addMember(src, A)

/obj/machinery/atmospherics/pipe/addMember(obj/machinery/atmospherics/A)
	parent?.addMember(A, src)

/datum/pipeline/proc/temporarily_store_air()
	//Update individual gas_mixtures by volume ratio

	var/remaining_volume = air.volume
	for(var/obj/machinery/atmospherics/pipe/member as anything in members)
		if(remaining_volume <= 0)
			break
		var/member_volume = member.volume
		var/datum/gas_mixture/temp_air = air.remove_ratio(member_volume / remaining_volume)
		remaining_volume -= member_volume
		member.air_temporary = temp_air

/datum/pipeline/proc/temperature_interact(turf/target, share_volume, thermal_conductivity)
	var/datum/milla_safe/pipeline_temperature_interact/milla = new()
	milla.invoke_async(src, target, share_volume, thermal_conductivity)

/datum/milla_safe/pipeline_temperature_interact

/datum/milla_safe/pipeline_temperature_interact/on_run(datum/pipeline/pipeline, turf/target, share_volume, thermal_conductivity)
	var/datum/gas_mixture/environment = get_turf_air(target)

	var/total_heat_capacity = pipeline.air.heat_capacity()
	var/partial_heat_capacity = total_heat_capacity * (share_volume / pipeline.air.volume)

	if(issimulatedturf(target))
		var/turf/simulated/modeled_location = target

		if(modeled_location.blocks_air)

			if((modeled_location.heat_capacity > 0) && (partial_heat_capacity > 0))
				var/delta_temperature = pipeline.air.temperature() - modeled_location.temperature

				var/heat = thermal_conductivity * delta_temperature * \
					(partial_heat_capacity * modeled_location.heat_capacity / (partial_heat_capacity + modeled_location.heat_capacity))

				if(!IS_IN_BOUNDS(heat, -1e10, 1e10))
					CRASH("Sharing [partial_heat_capacity] @ [pipeline.air.temperature()]K with solid-wall environment [modeled_location.heat_capacity] @ [modeled_location.temperature]K produced out-of-bounds heat transfer [heat]!")

				pipeline.air.set_temperature(pipeline.air.temperature() - heat / total_heat_capacity)
				modeled_location.temperature += heat/modeled_location.heat_capacity

		else
			var/delta_temperature = 0
			var/sharer_heat_capacity = 0

			delta_temperature = (pipeline.air.temperature() - environment.temperature())
			sharer_heat_capacity = environment.heat_capacity()

			var/self_temperature_delta = 0
			var/sharer_temperature_delta = 0

			if((sharer_heat_capacity > 0) && (partial_heat_capacity > 0))
				var/heat = thermal_conductivity * delta_temperature * \
					(partial_heat_capacity * sharer_heat_capacity / (partial_heat_capacity + sharer_heat_capacity))

				self_temperature_delta = -heat / total_heat_capacity
				sharer_temperature_delta = heat / sharer_heat_capacity

				if(!IS_IN_BOUNDS(heat, -1e10, 1e10))
					CRASH("Sharing [partial_heat_capacity] @ [pipeline.air.temperature()]K with environment [sharer_heat_capacity] @ [environment.temperature()]K produced out-of-bounds heat transfer [heat]!")

			else
				return TRUE


			pipeline.air.set_temperature(pipeline.air.temperature() + self_temperature_delta)

			environment.set_temperature(environment.temperature() + sharer_temperature_delta)

	else
		if((target.heat_capacity > 0) && (partial_heat_capacity > 0))
			var/delta_temperature = pipeline.air.temperature() - target.temperature

			var/heat = thermal_conductivity * delta_temperature * \
				(partial_heat_capacity * target.heat_capacity / (partial_heat_capacity + target.heat_capacity))

			if(!IS_IN_BOUNDS(heat, -1e10, 1e10))
				CRASH("Sharing [partial_heat_capacity] @ [pipeline.air.temperature()]K with static environment [target.heat_capacity] @ [target.temperature]K produced out-of-bounds heat transfer [heat]!")

			pipeline.air.set_temperature(pipeline.air.temperature() - heat / total_heat_capacity)
	pipeline.update = TRUE

/datum/pipeline/proc/reconcile_air()
	var/list/datum/gas_mixture/gas_mixtures = list()
	var/list/datum/pipeline/pipelines = list()
	pipelines += src

	for(var/i = 1; i <= length(pipelines); i++)
		var/datum/pipeline/pipeline = pipelines[i]

		if(QDELETED(pipeline) || isnull(pipeline.air))
			continue

		gas_mixtures += pipeline.air
		gas_mixtures += pipeline.other_airs

		for(var/obj/machinery/atmospherics/machine as anything in pipeline.reconcile_machinery)
			if(QDELETED(machine))
				continue
			machine.add_reconcile_air(src, pipelines, gas_mixtures)

	if(length(members))
		share_many_airs(gas_mixtures, members[1])
	else if(length(other_atmosmch))
		share_many_airs(gas_mixtures, other_atmosmch[1])
	// If neither has anything, GL will have no volumen, so nothing to share.
