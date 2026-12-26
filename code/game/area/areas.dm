/**
 * # area
 *
 * A grouping of tiles into a logical space, mostly used by map editors
 */
/area
	abstract_type = /area
	level = null
	name = "Space"
	icon = 'icons/area/areas.dmi'
	icon_state = "unknown"
	layer = AREA_LAYER
	plane = AREA_PLANE //Keeping this on the default plane, GAME_PLANE, will make area overlays fail to render on FLOOR_PLANE.
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	invisibility = INVISIBILITY_LIGHTING

	var/fire = null
	var/area_emergency_mode = FALSE // When true, fire alarms cannot unset emergency lighting. Not to be confused with emergency_mode var on light objects.
	var/atmosalm = ATMOS_ALARM_NONE
	var/poweralm = TRUE
	var/report_alerts = TRUE // Should atmos alerts notify the AI/computers

	/// List of all turfs currently inside this area as nested lists indexed by zlevel.
	/// Acts as a filtered bersion of area.contents For faster lookup
	/// (area.contents is actually a filtered loop over world)
	/// Semi fragile, but it prevents stupid so I think it's worth it
	var/list/list/turf/turfs_by_zlevel = list()
	/// turfs_by_z_level can become MASSIVE lists, so rather then adding/removing from it each time we have a problem turf
	/// We should instead store a list of turfs to REMOVE from it, then hook into a getter for it
	/// There is a risk of this and contained_turfs leaking, so a subsystem will run it down to 0 incrementally if it gets too large
	/// This uses the same nested list format as turfs_by_zlevel
	var/list/list/turf/turfs_to_uncontain_by_zlevel = list()

	var/valid_territory = TRUE //used for cult summoning areas on station zlevel
	var/map_name // Set in New(); preserves the name set by the map maker, even if renamed by the Blueprints.
	var/lightswitch = TRUE

	var/debug = FALSE
	var/requires_power = TRUE
	var/always_unpowered = FALSE	//this gets overriden to 1 for space in area/New()

	var/power_equip = TRUE
	var/power_light = TRUE
	var/power_environ = TRUE
	var/used_equip = 0
	var/used_light = 0
	var/used_environ = 0
	var/static_equip = 0
	var/static_light = 0
	var/static_environ = 0

	/// Whether this area has a gravity by default.
	var/has_gravity = FALSE
	/// If `TRUE` this area will skip gravity generator's effect in its Z-level.
	var/ignore_gravgen = FALSE

	var/list/apc = list()
	var/no_air = null
	/// Whether the area's sealed turfs keep heat above T20C, which other sealed turfs lose for free. Change it in a round with set_keeps_heat().
	var/keeps_heat = FALSE
	/// What makes the area keep its heat for now, see add_heat_keeper()
	var/list/datum/heat_keepers
	/// Whether the area kept its heat before the first of its heat keepers came
	var/kept_heat_before = FALSE

	var/air_doors_activated = FALSE

	var/tele_proof = FALSE
	var/no_teleportlocs = FALSE

	var/outdoors = FALSE //For space, the asteroid, lavaland, etc. Used with blueprints to determine if we are adding a new area (vs editing a station room)
	var/xenobiology_compatible = FALSE //Can the Xenobio management console transverse this area by default?
	var/nad_allowed = FALSE //is the station NAD allowed on this area?

	var/global/global_uid = 0
	var/uid

	var/list/firedoors
	var/list/cameras
	var/list/firealarms

	///Used for performance in light manipulation operations
	var/list/lights_cache

	///Used for perfomance in machinery manipulation operations
	var/list/machinery_cache

	var/firedoors_last_closed_on = 0

	var/fast_despawn = FALSE
	var/can_get_auto_cryod = TRUE
	var/hide_attacklogs = FALSE // For areas such as thunderdome, lavaland syndiebase, etc which generate a lot of spammy attacklogs. Reduces log priority.

	///Used by shuttle to move space visually. It is set by docking_port/mobile.preferred_direction
	var/parallax_movedir = 0
	///Sets if area/shuttle is in move or not
	var/moving = FALSE
	/// "Haunted" areas such as the morgue and chapel are easier to boo. Because flavor.
	var/is_haunted = FALSE

	///Used to decide what kind of reverb the area makes sound have
	var/sound_environment = SOUND_ENVIRONMENT_NONE

	var/ambience_index = AMBIENCE_GENERIC
	///A list of sounds to pick from every so often to play to clients.
	var/list/ambientsounds
	///Does this area immediately play an ambience track upon enter?
	var/forced_ambience = FALSE
	///The background droning loop that plays 24/7
	var/ambient_buzz = 'sound/ambience/general/shipambience.ogg'
	///The volume of the ambient buzz
	var/ambient_buzz_vol = 35
	///Used to decide what the minimum time between ambience is
	var/min_ambience_cooldown = 4 SECONDS
	///Used to decide what the maximum time between ambience is
	var/max_ambience_cooldown = 10 SECONDS

	///This datum, if set, allows terrain generation behavior to be ran on Initialize() // This is unfinished, used in Lavaland
	var/datum/map_generator/cave_generator/map_generator

	var/area_flags = BLOBS_ALLOWED

	/// Color of this area on holomaps.
	var/holomap_color = null
	/// Whether the turfs in the area should be drawn onto the "base" holomap.
	var/holomap_should_draw = TRUE

	/// The air alarms present in this area.
	var/list/air_alarms = list()
	var/list/air_vents = list()
	var/list/air_scrubs = list()

	/// Turrets use this list to see if individual power/lethal settings are allowed
	var/list/obj/machinery/turretid/turret_controls = list()

	luminosity = TRUE
	///List of mutable appearances we underlay to show light
	///In the form plane offset + 1 -> appearance to use
	var/list/mutable_appearance/lighting_effects = null
	///Whether this area has a currently active base lighting, bool
	var/area_has_base_lighting = FALSE
	///alpha 0-255 of lighting_effect and thus baselighting intensity
	var/base_lighting_alpha = 0
	///The colour of the light acting on this area
	var/base_lighting_color = COLOR_WHITE
	///Whether this area allows static lighting and thus loads the lighting objects
	var/static_lighting = TRUE

/**
 * A list of teleport locations
 *
 * Adding a wizard area teleport list because motherfucking lag -- Urist
 * I am far too lazy to make it a proper list of areas so I'll just make it run the usual teleport routine at the start of the game
 */
GLOBAL_LIST_EMPTY(teleportlocs)

/**
 * Generate a list of turfs you can teleport to from the areas list
 *
 * Includes areas if they're not a shuttle or not not teleport or have no contents
 *
 * The chosen turf is the first item in the areas contents that is a station level
 *
 * The returned list of turfs is sorted by name
 */
/proc/process_teleport_locs()
	for(var/area/teleport_area as anything in get_sorted_areas())
		if(is_area_shuttle(teleport_area) || teleport_area.tele_proof)
			continue
		if(GLOB.teleportlocs[teleport_area.name])
			continue
		if(!teleport_area.has_contained_turfs())
			continue
		if(is_station_level(teleport_area.z))
			GLOB.teleportlocs[teleport_area.name] = teleport_area

/**
 * Called when an area loads
 *
 *  Adds the item to the GLOB.areas_by_type list based on area type
 */
/area/New(loc, ...)
	// This interacts with the map loader, so it needs to be set immediately
	// rather than waiting for atoms to initialize.
	if(area_flags & UNIQUE_AREA)
		GLOB.areas_by_type[type] = src
	GLOB.areas += src
	return ..()

/*
 * Initialize this area
 *
 * initializes the dynamic area lighting and also registers the area with the z level via
 * reg_in_areas_in_z
 *
 * returns INITIALIZE_HINT_LATELOAD
 */
/area/Initialize(mapload)
	if(!ambientsounds)
		ambientsounds = GLOB.ambience_assoc[ambience_index]

	if(is_station_level(z))
		RegisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED, PROC_REF(on_security_level_update))

	icon_state = ""
	layer = AREA_LAYER
	uid = ++global_uid

	map_name = name // Save the initial (the name set in the map) name of the area.

	if(requires_power)
		luminosity = 0
	else
		power_light = TRUE
		power_equip = TRUE
		power_environ = TRUE

		if(static_lighting)
			luminosity = 0

	. = ..()

	if(!static_lighting)
		blend_mode = BLEND_MULTIPLY

	reg_in_areas_in_z()

	update_base_lighting()

	return INITIALIZE_HINT_LATELOAD

/area/proc/on_security_level_update(datum/source, previous_level_number, new_level_number)
	SIGNAL_HANDLER

	area_emergency_mode = (new_level_number >= SEC_LEVEL_EPSILON)

/area/LateInitialize()
	. = ..()
	power_change()		// all machines set to current power level, also updates lighting icon

/**
 * Register this area as belonging to a z level
 *
 * Ensures the item is added to the SSmapping.areas_in_z list for this z
 */
/area/proc/reg_in_areas_in_z()
	if(!has_contained_turfs())
		return
	var/list/areas_in_z = SSmapping.areas_in_z
	if(!z)
		WARNING("No z found for [src]")
		return
	if(!areas_in_z["[z]"])
		areas_in_z["[z]"] = list()
	areas_in_z["[z]"] += src

/area/proc/get_cameras()
	var/list/cameras = list()
	for(var/obj/machinery/camera/C in machinery_cache)
		cameras += C
	return cameras

/// Generate turfs, including cool cave wall gen
/area/proc/RunTerrainGeneration()
	if(map_generator)
		map_generator = new map_generator()
		var/list/turfs = list()
		for(var/turf/T in contents)
			turfs += T
		map_generator.generate_terrain(turfs, src)

/// Populate the previously generated terrain with mobs and objects
/area/proc/RunTerrainPopulation()
	if(map_generator)
		var/list/turfs = list()
		for(var/turf/T in contents)
			turfs += T
		map_generator.populate_terrain(turfs, src)

/area/proc/test_gen()
	if(map_generator)
		var/list/turfs = list()
		for(var/turf/T in contents)
			turfs += T
		map_generator.generate_terrain(turfs, src)

/area/proc/air_doors_close()
	if(air_doors_activated)
		return
	air_doors_activated = TRUE
	for(var/obj/machinery/door/firedoor/firedoor as anything in firedoors)
		if(!firedoor.is_operational())
			continue
		firedoor.activate_alarm()
		if(firedoor.welded)
			continue
		if(firedoor.operating && firedoor.operating != DOOR_CLOSING)
			firedoor.nextstate = FD_CLOSED
		else if(!firedoor.density)
			INVOKE_ASYNC(firedoor, TYPE_PROC_REF(/obj/machinery/door/firedoor, close))

/area/proc/air_doors_open()
	if(!air_doors_activated)
		return
	air_doors_activated = FALSE
	for(var/obj/machinery/door/firedoor/firedoor as anything in firedoors)
		if(!firedoor.is_operational())
			continue
		firedoor.deactivate_alarm()
		if(firedoor.welded)
			continue
		if(firedoor.operating && firedoor.operating != DOOR_OPENING)
			firedoor.nextstate = FD_OPEN
		else if(firedoor.density)
			INVOKE_ASYNC(firedoor, TYPE_PROC_REF(/obj/machinery/door/firedoor, open))

/// Returns the highest zlevel that this area contains turfs for
/area/proc/get_highest_zlevel()
	for(var/area_zlevel in length(turfs_by_zlevel) to 1 step -1)
		if(length(turfs_to_uncontain_by_zlevel) >= area_zlevel)
			if(length(turfs_by_zlevel[area_zlevel]) - length(turfs_to_uncontain_by_zlevel[area_zlevel]) > 0)
				return area_zlevel
		else
			if(length(turfs_by_zlevel[area_zlevel]))
				return area_zlevel
	return 0

/// Returns a nested list of lists with all turfs split by zlevel.
/// only zlevels with turfs are returned. The order of the list is not guaranteed.
/area/proc/get_zlevel_turf_lists()
	if(length(turfs_to_uncontain_by_zlevel))
		cannonize_contained_turfs()

	var/list/zlevel_turf_lists = list()

	for(var/list/zlevel_turfs as anything in turfs_by_zlevel)
		if(length(zlevel_turfs))
			zlevel_turf_lists += list(zlevel_turfs)
	return zlevel_turf_lists

/// Returns a list with all turfs in this zlevel.
/area/proc/get_turfs_by_zlevel(zlevel)
	if(length(turfs_to_uncontain_by_zlevel) >= zlevel && length(turfs_to_uncontain_by_zlevel[zlevel]))
		cannonize_contained_turfs_by_zlevel(zlevel)

	if(length(turfs_by_zlevel) < zlevel)
		return list()

	return turfs_by_zlevel[zlevel]

/// Merges a list containing all of the turfs zlevel lists from get_zlevel_turf_lists inside one list. Use get_zlevel_turf_lists() or get_turfs_by_zlevel() unless you need all the turfs in one list to avoid generating large lists
/area/proc/get_turfs_from_all_zlevels()
	. = list()
	for(var/list/zlevel_turfs as anything in get_zlevel_turf_lists())
		. += zlevel_turfs

/// Sets whether the area's sealed turfs keep heat above T20C. Space and turfs open to a planet's air stay as they are.
/area/proc/set_keeps_heat(new_keeps_heat)
	new_keeps_heat = !!new_keeps_heat
	if(keeps_heat == new_keeps_heat)
		return
	keeps_heat = new_keeps_heat
	if(!SSair.turfs_loaded)
		return
	var/datum/milla_safe/update_atmos_modes/milla = new()
	milla.invoke_async(get_turfs_from_all_zlevels())

/// Makes the area keep its heat until remove_heat_keeper() is called for the same `keeper` and every other one
/area/proc/add_heat_keeper(datum/keeper)
	if(!length(heat_keepers))
		kept_heat_before = keeps_heat
	LAZYOR(heat_keepers, keeper)
	set_keeps_heat(TRUE)

/// Takes back what add_heat_keeper() did. With the last keeper gone, the area is as it was before the first.
/area/proc/remove_heat_keeper(datum/keeper)
	if(!(keeper in heat_keepers))
		return
	LAZYREMOVE(heat_keepers, keeper)
	if(!length(heat_keepers))
		set_keeps_heat(kept_heat_before)

/// Whether the area has no more than `most` turfs. Its lists can name a turf several times, so they are not simply counted.
/area/proc/has_at_most_turfs(most)
	var/list/seen = list()
	for(var/list/zlevel_turfs as anything in get_zlevel_turf_lists())
		for(var/turf/tile as anything in zlevel_turfs)
			seen[tile] = TRUE
			if(length(seen) > most)
				return FALSE
	return TRUE

/// Ensures that the contained_turfs list properly represents the turfs actually inside us
/area/proc/cannonize_contained_turfs_by_zlevel(zlevel_to_clean, _autoclean = TRUE)
	if(zlevel_to_clean <= length(turfs_by_zlevel) && zlevel_to_clean <= length(turfs_to_uncontain_by_zlevel))
		var/list/turf/contained = turfs_by_zlevel[zlevel_to_clean]
		var/list/turf/to_remove = turfs_to_uncontain_by_zlevel[zlevel_to_clean]
		if(length(to_remove) > CANNONIZE_ONE_PASS_MIN_REMOVALS && length(contained))
			// Same result as `contained -= to_remove`, which removes the last remaining copy of each removed turf.
			// Edited in place, since callers and shuttle docking can hold this list.
			var/alist/remove_counts = alist()
			for(var/turf/removed as anything in to_remove)
				remove_counts[removed] += 1
			var/write_index = length(contained)
			for(var/read_index in length(contained) to 1 step -1)
				var/turf/kept = contained[read_index]
				if(remove_counts[kept])
					remove_counts[kept] -= 1
					continue
				contained[write_index] = kept
				write_index--
			contained.Cut(1, write_index + 1)
		else
			turfs_by_zlevel[zlevel_to_clean] -= to_remove

	if(!_autoclean) // Removes empty lists from the end of this list
		turfs_to_uncontain_by_zlevel[zlevel_to_clean] = list()
		return

	var/new_length = length(turfs_to_uncontain_by_zlevel)
	// Walk backwards thru the list
	for(var/i in length(turfs_to_uncontain_by_zlevel) to 0 step -1)
		if(i && length(turfs_to_uncontain_by_zlevel[i]))
			break // Stop the moment we find a useful list
		new_length = i

	if(new_length < length(turfs_to_uncontain_by_zlevel))
		turfs_to_uncontain_by_zlevel.len = new_length

	if(new_length >= zlevel_to_clean)
		turfs_to_uncontain_by_zlevel[zlevel_to_clean] = list()

/// Ensures that the contained_turfs list properly represents the turfs actually inside us
/area/proc/cannonize_contained_turfs()
	for(var/area_zlevel in 1 to length(turfs_to_uncontain_by_zlevel))
		cannonize_contained_turfs_by_zlevel(area_zlevel, _autoclean = FALSE)

	turfs_to_uncontain_by_zlevel = list()

/// Returns TRUE if we have contained turfs, FALSE otherwise
/area/proc/has_contained_turfs()
	for(var/area_zlevel in 1 to length(turfs_by_zlevel))
		if(length(turfs_to_uncontain_by_zlevel) >= area_zlevel)
			if(length(turfs_by_zlevel[area_zlevel]) - length(turfs_to_uncontain_by_zlevel[area_zlevel]) > 0)
				return TRUE
		else
			if(length(turfs_by_zlevel[area_zlevel]))
				return TRUE
	return FALSE

/area/Destroy()
	if(GLOB.areas_by_type[type] == src)
		GLOB.areas_by_type[type] = null
	//this is not initialized until get_sorted_areas() is called so we have to do a null check
	if(!isnull(GLOB.sortedAreas))
		GLOB.sortedAreas -= src
	//just for sanity sake cause why not
	if(!isnull(GLOB.areas))
		GLOB.areas -= src
	//machinery cleanup
	STOP_PROCESSING(SSobj, src)
	firedoors = null
	//atmos cleanup
	firealarms = null
	air_vents = null
	air_scrubs = null
	heat_keepers = null
	//turf cleanup
	turfs_by_zlevel = null
	turfs_to_uncontain_by_zlevel = null
	//parent cleanup
	return ..()

/**
 * Generate a power alert for this area
 *
 * Sends to all ai players, alert consoles, drones and alarm monitor programs in the world
 */
/area/proc/poweralert(state, obj/source)
	if(state != poweralm)
		poweralm = state
		if(istype(source))	//Only report power alarms on the z-level where the source is located.
			for(var/thing in cameras)
				var/obj/machinery/camera/C = locateUID(thing)
				if(!QDELETED(C) && is_station_level(C.z))
					if(state)
						C.network -= "Power Alarms"
					else
						C.network |= "Power Alarms"

			if(state)
				GLOB.alarm_manager.cancel_alarm("Power", src, source)
			else
				GLOB.alarm_manager.trigger_alarm("Power", src, cameras, source)

/**
 * Generate an atmospheric alert for this area
 *
 * Sends to all ai players, alert consoles, drones and alarm monitor programs in the world
 */
/area/proc/atmosalert(danger_level, obj/source)
	if(danger_level != atmosalm)
		if(danger_level == ATMOS_ALARM_DANGER)

			for(var/thing in cameras)
				var/obj/machinery/camera/C = locateUID(thing)
				if(!QDELETED(C) && is_station_level(C.z))
					C.network |= "Atmosphere Alarms"

			GLOB.alarm_manager.trigger_alarm("Atmosphere", src, cameras, source)

		else if(atmosalm == ATMOS_ALARM_DANGER)
			for(var/thing in cameras)
				var/obj/machinery/camera/C = locateUID(thing)
				if(!QDELETED(C) && is_station_level(C.z))
					C.network -= "Atmosphere Alarms"

			GLOB.alarm_manager.cancel_alarm("Atmosphere", src, source)

		atmosalm = danger_level
		return TRUE
	return FALSE

/**
 * Try to close all the firedoors in the area
 */
/area/proc/ModifyFiredoors(opening)
	if(!firedoors)
		return
	firedoors_last_closed_on = world.time
	for(var/obj/machinery/door/firedoor/firedoor as anything in firedoors)
		if(!firedoor.is_operational())
			continue
		var/valid = TRUE
		if(opening)	//don't open if adjacent area is on fire
			for(var/area/check as anything in firedoor.affecting_areas)
				if(check.fire)
					valid = FALSE
					break
		if(!valid)
			continue

		// At this point, the area is safe and the door is technically functional.

		INVOKE_ASYNC(firedoor, (opening ? TYPE_PROC_REF(/obj/machinery/door/firedoor, deactivate_alarm) : TYPE_PROC_REF(/obj/machinery/door/firedoor, activate_alarm)))
		if(firedoor.welded)
			continue // Alarm is toggled, but door stuck
		if(firedoor.operating)
			if((firedoor.operating == DOOR_OPENING && opening) || (firedoor.operating == DOOR_CLOSING && !opening))
				continue
			else
				firedoor.nextstate = opening ? FD_OPEN : FD_CLOSED
		else if(firedoor.density == opening)
			INVOKE_ASYNC(firedoor, (opening ? TYPE_PROC_REF(/obj/machinery/door/firedoor, open) : TYPE_PROC_REF(/obj/machinery/door/firedoor, close)))

/**
 * Generate a firealarm alert for this area
 *
 * Sends to all ai players, alert consoles, drones and alarm monitor programs in the world
 *
 * Also starts the area processing on SSobj
 */
/area/proc/firealert(obj/source)
	if(always_unpowered) //no fire alarms in space/asteroid
		return

	if(!fire)
		set_fire_alarm_effect()
		ModifyFiredoors(FALSE)

	for(var/thing in cameras)
		var/obj/machinery/camera/C = locateUID(thing)
		if(!QDELETED(C) && is_station_level(C.z))
			C.network |= "Fire Alarms"

	GLOB.alarm_manager.trigger_alarm("Fire", src, cameras, source)

	START_PROCESSING(SSobj, src)

/**
 * Reset the firealarm alert for this area
 *
 * resets the alert sent to all ai players, alert consoles, drones and alarm monitor programs
 * in the world
 *
 * Also cycles the icons of all firealarms and deregisters the area from processing on SSOBJ
 */
/area/proc/firereset(obj/source)
	if(fire)
		unset_fire_alarm_effects()
		ModifyFiredoors(TRUE)

	for(var/thing in cameras)
		var/obj/machinery/camera/C = locateUID(thing)
		if(!QDELETED(C) && is_station_level(C.z))
			C.network -= "Fire Alarms"

	GLOB.alarm_manager.cancel_alarm("Fire", src, source)

	STOP_PROCESSING(SSobj, src)

/**
 * If 100 ticks has elapsed, toggle all the firedoors closed again
 */
/area/process()
	if(firedoors_last_closed_on + 100 < world.time)	//every 10 seconds
		ModifyFiredoors(FALSE)

/**
 * Close and lock a door passed into this proc
 *
 * Does this need to exist on area? probably not
 */
/area/proc/close_and_lock_door(obj/machinery/door/DOOR)
	set waitfor = FALSE
	DOOR.close()
	if(DOOR.density)
		DOOR.lock()

/**
 * Raise a burglar alert for this area
 *
 * Close and locks all doors in the area and alerts silicon mobs of a break in
 *
 * Alarm auto resets after 600 ticks
 */
/area/proc/burglaralert(obj/trigger)
	if(always_unpowered) //no burglar alarms in space/asteroid
		return

	//Trigger alarm effect
	set_fire_alarm_effect()
	//Lockdown airlocks
	for(var/obj/machinery/door/DOOR in machinery_cache)
		close_and_lock_door(DOOR)

	if(GLOB.alarm_manager.trigger_alarm("Burglar", src, cameras, trigger))
		//Cancel silicon alert after 1 minute
		addtimer(CALLBACK(GLOB.alarm_manager, TYPE_PROC_REF(/datum/alarm_manager, cancel_alarm), "Burglar", src, trigger), 1 MINUTES)

/**
 * Trigger the fire alarm visual affects in an area
 *
 * Updates the fire light on fire alarms in the area and sets all lights to emergency mode
 */
/area/proc/set_fire_alarm_effect()
	fire = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	for(var/obj/machinery/firealarm/alarm as anything in firealarms)
		alarm.update_fire_light()
		alarm.update_icon()
	if(area_emergency_mode) //Fires are not legally allowed if the power is off
		return
	for(var/obj/machinery/light/light as anything in lights_cache)
		light.fire_mode = TRUE
		light.update()

///unset the fire alarm visual affects in an area
/area/proc/unset_fire_alarm_effects()
	fire = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	for(var/obj/machinery/firealarm/alarm as anything in firealarms)
		alarm.update_fire_light()
		alarm.update_icon()
	if(area_emergency_mode) //The lights stay red until the crisis is resolved
		return
	for(var/obj/machinery/light/light as anything in lights_cache)
		light.fire_mode = FALSE
		light.update()

/area/update_icon_state()
	var/weather_icon = FALSE
	for(var/datum/weather/weather as anything in SSweather.processing)
		if(weather.stage != END_STAGE && (src in weather.impacted_areas))
			weather.update_areas()
			weather_icon = TRUE
	if(!weather_icon)
		icon_state = null

/area/space/update_icon_state()
	icon_state = null

/area/proc/powered(chan)		// return true if the area has power to given channel
	if(!requires_power)
		return TRUE
	if(always_unpowered)
		return FALSE
	switch(chan)
		if(EQUIP)
			return power_equip
		if(LIGHT)
			return power_light
		if(ENVIRON)
			return power_environ
	return FALSE

/area/space/powered(chan) //Nope.avi
	return FALSE

/**
 * Called when the area power status changes
 *
 * Updates the area icon, calls power change on all machines in the area, and sends the `COMSIG_AREA_POWER_CHANGE` signal.
 */
/area/proc/power_change()
	for(var/obj/machinery/machine as anything in machinery_cache)	// for each machine in the area
		machine.power_change()										// reverify power status (to update icons etc.)
	update_icon(UPDATE_ICON_STATE)
	SEND_SIGNAL(src, COMSIG_AREA_POWER_CHANGE)

/area/proc/usage(chan)
	var/used = 0
	switch(chan)
		if(LIGHT)
			used += used_light
		if(EQUIP)
			used += used_equip
		if(ENVIRON)
			used += used_environ
		if(TOTAL)
			used += used_light + used_equip + used_environ
		if(CHANNEL_STATIC_EQUIP)
			used += static_equip
		if(CHANNEL_STATIC_LIGHT)
			used += static_light
		if(CHANNEL_STATIC_ENVIRON)
			used += static_environ
	return used

/area/proc/addStaticPower(value, powerchannel)
	switch(powerchannel)
		if(CHANNEL_STATIC_EQUIP)
			static_equip += value
		if(CHANNEL_STATIC_LIGHT)
			static_light += value
		if(CHANNEL_STATIC_ENVIRON)
			static_environ += value

/area/proc/clear_usage()

	used_equip = 0
	used_light = 0
	used_environ = 0

/area/proc/use_power(amount, chan)
	switch(chan)
		if(EQUIP)
			used_equip += amount
		if(LIGHT)
			used_light += amount
		if(ENVIRON)
			used_environ += amount

/area/proc/use_battery_power(amount, chan)
	switch(chan)
		if(EQUIP)
			used_equip += amount
		if(LIGHT)
			used_light += amount
		if(ENVIRON)
			used_environ += amount

/**
 * Call back when an atom enters an area
 *
 * Sends signals COMSIG_AREA_ENTERED and COMSIG_ENTER_AREA (to a list of atoms)
 *
 * If the area has ambience, then it plays some ambience music to the ambience channel
 */
/area/Entered(atom/movable/arrived, area/old_area)
	set waitfor = FALSE
	SEND_SIGNAL(src, COMSIG_AREA_ENTERED, arrived, old_area)
	SEND_SIGNAL(arrived, COMSIG_ATOM_ENTERED_AREA, src, old_area)

	if(ismob(arrived))
		var/mob/arrived_mob = arrived
		arrived_mob.update_ambience_area(src)
		if(!arrived_mob.lastarea || old_area != src)
			arrived_mob.lastarea = src

	if(!LAZYACCESS(arrived.important_recursive_contents, RECURSIVE_CONTENTS_AREA_SENSITIVE))
		return
	for(var/atom/movable/recipient as anything in arrived.important_recursive_contents[RECURSIVE_CONTENTS_AREA_SENSITIVE])
		SEND_SIGNAL(recipient, COMSIG_ENTER_AREA, src)

/area/Exited(atom/movable/gone, direction)
	SEND_SIGNAL(src, COMSIG_AREA_EXITED, gone, direction)
	SEND_SIGNAL(gone, COMSIG_MOVABLE_EXITED_AREA, src, direction)
	if(!LAZYACCESS(gone.important_recursive_contents, RECURSIVE_CONTENTS_AREA_SENSITIVE))
		return
	for(var/atom/movable/recipient as anything in gone.important_recursive_contents[RECURSIVE_CONTENTS_AREA_SENSITIVE])
		SEND_SIGNAL(recipient, COMSIG_EXIT_AREA, src)

/area/proc/gravitychange()
	for(var/mob/living/carbon/human/user in src)
		var/prev_gravity = user.gravity_state
		user.refresh_gravity()
		if(!prev_gravity && user.gravity_state)
			user.thunk()

/area/proc/prison_break()
	for(var/obj/machinery/power/apc/temp_apc in machinery_cache)
		INVOKE_ASYNC(temp_apc, TYPE_PROC_REF(/obj/machinery/power/apc, overload_lighting), 70)
	for(var/obj/machinery/door/airlock/temp_airlock in machinery_cache)
		INVOKE_ASYNC(temp_airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, prison_open))
	for(var/obj/machinery/door/window/temp_windoor in machinery_cache)
		INVOKE_ASYNC(temp_windoor, TYPE_PROC_REF(/obj/machinery/door, open))

/area/AllowDrop()
	CRASH("Bad op: area/AllowDrop() called")

/area/drop_location()
	CRASH("Bad op: area/drop_location() called")

// Calculate area center turf, center = (x=minx+(maxx - minx), y=miny+(maxy-miny), z = firstz)
// Warning: for multi-z area can be return random z
/area/proc/get_center_turf()
	var/list/area_turfs = get_area_turfs(src)
	var/min_x = 1000
	var/max_x = -1
	var/min_y = 1000
	var/max_y = -1
	var/center_z = -1
	for(var/turf/area_turf in area_turfs)
		if(center_z == -1)
			center_z = area_turf.z
		if(area_turf.x < min_x)
			min_x = area_turf.x
		if(area_turf.y < min_y)
			min_y = area_turf.y
		if(area_turf.x > max_x)
			max_x = area_turf.x
		if(area_turf.y > max_y)
			max_y = area_turf.y
	var/center_x = min_x + round((max_x - min_x) / 2)
	var/center_y = min_y + round((max_y - min_y) / 2)
	return locate(center_x, center_y, center_z)
