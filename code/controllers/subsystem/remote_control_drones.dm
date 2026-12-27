/// Advances the flight physics of every piloted remote-controlled drone once per tick.
SUBSYSTEM_DEF(remote_control_drones)
	name = "Remote Control Drones"
	ss_flags = SS_TICKER | SS_NO_INIT | SS_HIBERNATE
	wait = 1
	priority = FIRE_PRIORITY_NPC_MOVEMENT
	/// Drones that currently have a pilot and need their physics advanced.
	var/list/active_drones = list()
	/// Drones being iterated over this run, kept so a run can resume after MC_TICK_CHECK.
	var/list/currentrun = list()

/datum/controller/subsystem/remote_control_drones/PreInit()
	. = ..()
	hibernate_checks = list(NAMEOF(src, active_drones))

/datum/controller/subsystem/remote_control_drones/get_stat_details()
	return "D:[length(active_drones)]"

/datum/controller/subsystem/remote_control_drones/fire(resumed = FALSE)
	if(!resumed)
		currentrun = active_drones.Copy()

	var/seconds_per_tick = wait * 0.1
	var/processed = 0
	while(processed < length(currentrun))
		var/mob/fpv_drone/drone = currentrun[processed + 1]
		processed++
		if(QDELETED(drone))
			active_drones -= drone
			continue
		drone.physics_tick(seconds_per_tick)
		if(MC_TICK_CHECK)
			break

	currentrun.Cut(1, processed + 1)
