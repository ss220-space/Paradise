/obj/machinery/atmospherics/unary
	initialize_directions = SOUTH
	layer = TURF_LAYER+0.1
	/// The current air contents of this device
	var/datum/gas_mixture/air_contents
	/// Our one pipe node (we're unary)
	var/obj/machinery/atmospherics/node
	/// The pipenet we are plugged into
	var/datum/pipeline/parent
	/// The tile MILLA is watching for us, see watched_tile_value()
	var/turf/watched_turf
	/// Where that tile's values start in SSair.watched_tiles, minus one
	var/watched_offset

/obj/machinery/atmospherics/unary/Initialize(mapload)
	. = ..()
	initialize_directions = dir
	air_contents = new
	air_contents.volume = 200

/obj/machinery/atmospherics/unary/Destroy()
	if(node)
		node.disconnect(src)
		node = null
		nullifyPipenet(parent)
	if(!isnull(watched_offset))
		SSair.unwatch_tile(watched_offset)
		watched_offset = null
	watched_turf = null
	return ..()

/// One of our tile's values from SSair.watched_tiles, like MILLA_WATCHED_PRESSURE. Null when it can't stand in for reading the tile's air.
/obj/machinery/atmospherics/unary/proc/watched_tile_value(turf/T, index)
	// Space keeps its own air, it doesn't read it from MILLA.
	if(!isturf(T) || isspaceturf(T))
		return null
	if(watched_turf != T)
		// First time here, or we got moved (shuttles, z-level moves)
		if(!isnull(watched_offset))
			SSair.unwatch_tile(watched_offset)
			watched_offset = null
		watched_turf = T
		watched_offset = SSair.watch_tile(T)
		return null
	// Something already read or changed this tile's air since the last MILLA tick finished, so a normal read would give its copy and not MILLA's.
	var/datum/gas_mixture/bound_to_turf/air = T.bound_air
	if(air && air.lastread >= SSair.milla_tick)
		return null
	// Only fetched while atmos machinery is processing
	var/list/watched_tiles = SSair.watched_tiles
	if(isnull(watched_tiles))
		return null
	// MILLA doesn't have this tile, so only a normal read knows what it holds.
	if(watched_tiles[watched_offset + MILLA_WATCHED_PRESSURE] < 0)
		return null
	return watched_tiles[watched_offset + index]

/obj/machinery/atmospherics/unary/atmos_init()
	..()
	for(var/obj/machinery/atmospherics/target in get_step(src, dir))
		if(target.initialize_directions & get_dir(target, src))
			var/c = check_connect_types(target,src)
			if(c)
				target.connected_to = c
				src.connected_to = c
				node = target
				break

	update_icon()
	update_underlays()

/obj/machinery/atmospherics/unary/default_change_direction_wrench(mob/user, obj/item/wrench/W)
	if(..())
		initialize_directions = dir
		if(node)
			node.disconnect(src)
		node = null
		nullifyPipenet(parent)
		atmos_init()
		if(node)
			node.atmos_init()
			node.addMember(src)
		build_network()
		. = 1

/obj/machinery/atmospherics/unary/build_network()
	if(!parent && node)
		parent = new /datum/pipeline()
		parent.build_pipeline(src)
	..()

/obj/machinery/atmospherics/unary/disconnect(obj/machinery/atmospherics/reference)
	if(reference == node)
		node = null
		if(istype(reference, /obj/machinery/atmospherics/pipe))
			// The pipe we were on is gone, the pipenet it was on keeps going without us
			nullifyPipenet(parent)
			if(!QDELETED(src))
				build_network()
	update_icon()

/obj/machinery/atmospherics/unary/nullifyPipenet(datum/pipeline/P)
	..()
	if(!P)
		return
	if(P == parent)
		parent.other_airs -= air_contents
		parent = null

/obj/machinery/atmospherics/unary/returnPipenetAir()
	return air_contents

/obj/machinery/atmospherics/unary/pipeline_expansion()
	return list(node)

/obj/machinery/atmospherics/unary/setPipenet(datum/pipeline/P)
	parent = P

/obj/machinery/atmospherics/unary/returnPipenet()
	return parent

/obj/machinery/atmospherics/unary/return_pipenets()
	return list(parent)

/obj/machinery/atmospherics/unary/replacePipenet(datum/pipeline/Old, datum/pipeline/New)
	if(Old == parent)
		parent = New

/obj/machinery/atmospherics/unary/unsafe_pressure_release(mob/user, pressure)
	. = ..()

	var/turf/T = get_turf(src)
	if(!T)
		return

	var/lost = pressure * CELL_VOLUME / (air_contents.temperature() * R_IDEAL_GAS_EQUATION)

	var/datum/gas_mixture/to_release = air_contents.remove(lost)
	T.blind_release_air(to_release)

/**
 * Handles machinery deconstruction and unsafe pressure release
 */
/obj/machinery/atmospherics/unary/proc/crowbar_deconstruction_act(mob/living/user, obj/item/tool, internal_pressure = 0)
	if(!panel_open)
		balloon_alert(user, "open panel!")
		return ITEM_INTERACT_SUCCESS

	var/unsafe_wrenching = FALSE
	var/filled_pipe = FALSE
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/environment_air = location.get_air()

	var/datum/gas_mixture/inside_air = air_contents
	if(inside_air.total_moles() > 0 || internal_pressure)
		filled_pipe = TRUE
	if(!node || (istype(node, /obj/machinery/atmospherics/unary/portables_connector)))
		internal_pressure = internal_pressure > air_contents.return_pressure() ? internal_pressure : air_contents.return_pressure()

	if(!filled_pipe)
		return default_deconstruction_crowbar(user, tool)

	to_chat(user, span_notice("You begin to unfasten \the [src]..."))

	internal_pressure -= environment_air.return_pressure()

	if(internal_pressure > 2 * ONE_ATMOSPHERE)
		to_chat(user, span_warning("As you begin deconstructing \the [src] a gush of air blows in your face... maybe you should reconsider?"))
		unsafe_wrenching = TRUE

	if(!do_after(user, 2 SECONDS, src))
		return
	if(unsafe_wrenching)
		unsafe_pressure_release(user, internal_pressure)
	tool.play_tool_sound(src, 50)
	deconstruct(TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/atmospherics/unary/return_analyzable_air()
	return air_contents
