GLOBAL_LIST_EMPTY(portals)												//for use by portals
GLOBAL_LIST(cable_list)													//Index for all cables, so that powernets don't have to look through the entire world all the time
GLOBAL_LIST_EMPTY(chemical_reactions_list)								//list of all /datum/chemical_reaction datums. Used during chemical reactions
GLOBAL_LIST_EMPTY(chemical_reagents_list)								//list of all /datum/reagent datums indexed by reagent id. Used by chemistry stuff
GLOBAL_LIST_EMPTY(surgery_steps)										//list of all surgery steps  |BS12
GLOBAL_LIST_EMPTY(side_effects)											//list of all medical sideeffects types by thier names |BS12
GLOBAL_LIST_EMPTY(mechas_list)											//list of all mechs. Used by hostile mobs target tracking.
GLOBAL_LIST_EMPTY(spacepods_list)										//list of all space pods. Used by hostile mobs target tracking.
GLOBAL_LIST_EMPTY(joblist)												//list of all jobstypes, minus borg and AI
GLOBAL_LIST_EMPTY(airlocks)												//list of all airlocks
GLOBAL_LIST_EMPTY_TYPED(singularities, /datum/component/singularity) //list of all singularities on the station
GLOBAL_LIST_EMPTY(janitorial_equipment)									//list of janitorial equipment
GLOBAL_LIST_EMPTY(crafting_recipes)										//list of all crafting recipes
GLOBAL_LIST_EMPTY(slime_potions)										//list of all slime potions
GLOBAL_LIST_EMPTY(prisoncomputer_list)
GLOBAL_LIST_EMPTY(celltimers_list)										// list of all cell timers
GLOBAL_LIST_EMPTY(cell_logs)
GLOBAL_LIST_EMPTY(navigation_computers)
GLOBAL_LIST_EMPTY(station_turfs)

GLOBAL_LIST_EMPTY(machines)
GLOBAL_LIST_EMPTY(syndiepads)											//list of all syndiepads
GLOBAL_LIST_EMPTY(syndie_cargo_consoles)								//list of all syndie cargo consoles
GLOBAL_LIST_EMPTY(rcd_list)												//list of Rapid Construction Devices.
GLOBAL_LIST_EMPTY(supplypod_loading_bays)

GLOBAL_LIST_EMPTY(apcs)
GLOBAL_LIST_EMPTY(air_alarms)
GLOBAL_LIST_EMPTY(power_monitors)
GLOBAL_LIST_EMPTY(all_vent_pumps)
GLOBAL_LIST_EMPTY(pumps_by_tag)
GLOBAL_LIST_EMPTY(sensors_by_tag)
GLOBAL_LIST_EMPTY(injectors_by_tag)

GLOBAL_LIST_EMPTY(navbeacons)											//list of all bot nagivation beacons, used for patrolling.
GLOBAL_LIST_EMPTY(deliverybeacons)										//list of all MULEbot delivery beacons.
GLOBAL_LIST_EMPTY(deliverybeacontags)									//list of all tags associated with delivery beacons.

GLOBAL_LIST_EMPTY(beacons)
GLOBAL_LIST_EMPTY(shuttle_caller_list)									//list of all communication consoles, comms consoles circuit and AIs, for automatic shuttle calls when there are none.
GLOBAL_LIST_EMPTY(tracked_implants)										//list of all current implants that are tracked to work out what sort of trek everyone is on. Sadly not on lavaworld not implemented...
GLOBAL_LIST_EMPTY(pinpointer_list)										//list of all pinpointers. Used to change stuff they are pointing to all at once.
GLOBAL_LIST_EMPTY(nuclear_uplink_list)									//list of all existing nuke ops uplinks
GLOBAL_LIST_EMPTY(abductor_equipment)									//list of all abductor equipment
GLOBAL_LIST_EMPTY(global_intercoms)										//list of all intercomms, across all z-levels
GLOBAL_LIST_EMPTY(global_radios)										//list of all radios, across all z-levels
GLOBAL_LIST_EMPTY(ioncallers_list)										// For ioncaller mass icon updating.

GLOBAL_LIST_EMPTY(meteor_list)											//list of all meteors
GLOBAL_LIST_EMPTY(poi_list)												//list of points of interest for observe/follow
GLOBAL_LIST_EMPTY(active_jammers)										// List of active radio jammers
GLOBAL_LIST_EMPTY(ladders)
GLOBAL_LIST_EMPTY(stairs)
GLOBAL_LIST_EMPTY(mirrors)												//list of all mirrors and mirror shields.
GLOBAL_LIST_EMPTY(lavaland_points_of_interest)							//for use in founding world anvil and other stuff

GLOBAL_LIST_EMPTY(active_diseases)										//List of Active disease in all mobs; purely for quick referencing.

GLOBAL_LIST_EMPTY(mob_spawners)											// All mob_spawn objects
GLOBAL_LIST_EMPTY(alert_consoles)										// Station alert consoles, /obj/machinery/computer/station_alert
GLOBAL_LIST_EMPTY(explosive_walls)

GLOBAL_LIST_EMPTY(mini_games)											//Mini games pollers

GLOBAL_LIST_EMPTY(engine_beacon_list)
GLOBAL_LIST_EMPTY(particle_accelerator_list)

/// List of wire colors for each object type of that round. One for airlocks, one for vendors, etc.
GLOBAL_LIST_EMPTY(wire_color_directory)									// This is an associative list with the `holder_type` as the key, and a list of colors as the value.
GLOBAL_LIST_EMPTY(wire_name_directory)

GLOBAL_LIST_EMPTY(visual_portals)
GLOBAL_LIST_EMPTY(pod_styles_by_type)

GLOBAL_LIST_EMPTY(loot_tiers)

GLOBAL_LIST_EMPTY(design_names_cached)
/// One instance of every design, shared by every `/datum/research` (see `get_rnd_designs()`). Never change these designs.
GLOBAL_LIST_EMPTY(rnd_designs)
GLOBAL_LIST_EMPTY(design_descs_cached)
