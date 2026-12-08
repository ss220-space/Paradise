/// Advances the flight physics of every piloted FPV drone once per tick.
SUBSYSTEM_DEF(fpv_drones)
	name = "FPV Drones"
	ss_flags = SS_TICKER | SS_NO_INIT
	wait = 0.1 SECONDS
	priority = FIRE_PRIORITY_NPC_MOVEMENT
	/// Drones that currently have a pilot and need their physics advanced.
	var/list/active_drones = list()
	/// Drones being iterated over this run, kept so a run can resume after MC_TICK_CHECK.
	var/list/currentrun = list()

/datum/controller/subsystem/fpv_drones/get_stat_details()
	return "D:[length(active_drones)]"

/datum/controller/subsystem/fpv_drones/fire(resumed = FALSE)
	if(!resumed)
		currentrun = active_drones.Copy()

	while(length(currentrun))
		var/mob/fpv_drone/drone = currentrun[length(currentrun)]
		currentrun.len--
		if(QDELETED(drone))
			active_drones -= drone
			continue
		drone.physics_tick()
		if(MC_TICK_CHECK)
			return
