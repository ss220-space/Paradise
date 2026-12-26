/proc/milla_init_z(z)
	return RUSTLIB_CALL(milla_initialize, z)

/proc/set_tile_atmos(turf/turf, airtight_north, airtight_east, airtight_south, airtight_west, atmos_mode, environment_id, o2, co2, n2, plasma, n2o, agent_b, hydrogen, water_vapor, tritium, bz, pluoxium, miasma, freon, nitrium, healium, proto_nitrate, zauker, halon, helium, antinoblium, hypernoblium, temperature, innate_heat_capacity, hotspot_temperature, hotspot_volume)
	return RUSTLIB_CALL(milla_set_tile, turf, airtight_north, airtight_east, airtight_south, airtight_west, atmos_mode, environment_id, o2, co2, n2, plasma, n2o, agent_b, hydrogen, water_vapor, tritium, bz, pluoxium, miasma, freon, nitrium, healium, proto_nitrate, zauker, halon, helium, antinoblium, hypernoblium, temperature, innate_heat_capacity, hotspot_temperature, hotspot_volume)

#define get_tile_atmos(T, L) RUSTLIB_CALL(milla_get_tile, T, L)

/// Starts a MILLA tick that covers `tick_seconds` of game time; the flux air model's speeds scale with it.
#define spawn_milla_tick_thread(tick_seconds) RUSTLIB_CALL(milla_spawn_tick_thread, tick_seconds)

/// MILLA's air model settings, a list with the MILLA_AIR_* indexes.
#define get_milla_air_model(...) RUSTLIB_CALL(milla_get_air_model)
/// 1 for the flux air model, 0 for the legacy one.
#define MILLA_AIR_MODEL 1
#define MILLA_AIR_BREACH 2
#define MILLA_AIR_SPREAD 3
#define MILLA_AIR_MIXING 4
/// How many times a level's flux solve fell back to the legacy solver since the server started.
#define MILLA_AIR_FALLBACKS 5
/// The game time the last tick covered, in seconds.
#define MILLA_AIR_TICK_SECONDS 6

/// Sets the flux air model's breach, spread and mixing scales, all together from the next MILLA tick on. MILLA clamps each to its range and keeps the current one for a null. The air model stays as it is.
#define set_milla_air_scales(breach, spread, mixing) RUSTLIB_CALL(milla_set_air_model, get_milla_air_model()[MILLA_AIR_MODEL], breach, spread, mixing)

#define get_milla_tick_time(...) RUSTLIB_CALL(milla_get_tick_time)

/// A look at the interesting tiles of the last MILLA tick
#define get_interesting_atmos_tiles(...) RUSTLIB_CALL(milla_get_interesting_tiles)

/// The same list for SSair, which has to put the condensed water of it on the floors: MILLA hands every mole out once, and keeps what nobody took for the list of its next tick.
#define take_interesting_atmos_tiles(...) RUSTLIB_CALL(milla_take_interesting_tiles)


#define get_tracked_pressure_tiles(...) RUSTLIB_CALL(milla_get_tracked_pressure_tiles)

/proc/reduce_superconductivity(turf/T, list/superconductivity)
	var/north = superconductivity[1]
	var/east = superconductivity[2]
	var/south = superconductivity[3]
	var/west = superconductivity[4]

	return RUSTLIB_CALL(milla_reduce_superconductivity, T, north, east, south, west)

/proc/reset_superconductivity(turf/T)
	return RUSTLIB_CALL(milla_reset_superconductivity, T)

/proc/create_hotspot(turf/turf, hotspot_temperature, hotspot_volume)
	return RUSTLIB_CALL(milla_create_hotspot, turf, hotspot_temperature, hotspot_volume)

/proc/track_pressure_tiles(atom/A, radius)
	var/turf/T = get_turf(A)
	if(istype(T))
		return RUSTLIB_CALL(milla_track_pressure_tiles, T, radius)

#define get_random_interesting_tile(...) RUSTLIB_CALL(milla_get_random_interesting_tile)

/proc/create_environment(o2, co2, n2, plasma, n2o, agent_b, hydrogen, water_vapor, tritium, bz, pluoxium, miasma, freon, nitrium, healium, proto_nitrate, zauker, halon, helium, antinoblium, hypernoblium, temperature)
	return RUSTLIB_CALL(milla_create_environment, o2, co2, n2, plasma, n2o, agent_b, hydrogen, water_vapor, tritium, bz, pluoxium, miasma, freon, nitrium, healium, proto_nitrate, zauker, halon, helium, antinoblium, hypernoblium, temperature)

/proc/milla_load_turfs(turf/low_corner, turf/high_corner)
	ASSERT(istype(low_corner))
	ASSERT(istype(high_corner))
	return RUSTLIB_CALL(milla_load_turfs, "milla_data", low_corner, high_corner)

/proc/set_zlevel_freeze(z, bool_frozen)
	return RUSTLIB_CALL(milla_set_zlevel_frozen, z, bool_frozen)

#define milla_reset(...) RUSTLIB_CALL(milla_reset)

#define milla_watch_tile(T) RUSTLIB_CALL(milla_watch_tile, T)

#define milla_unwatch_tile(slot) RUSTLIB_CALL(milla_unwatch_tile, slot)

#define get_watched_atmos_tiles(...) RUSTLIB_CALL(milla_get_watched_tiles)
