/// Advances smooth pixel movement of every active spacepod once per tick.
SUBSYSTEM_DEF(spacepods)
	name = "Spacepods"
	ss_flags = SS_TICKER | SS_NO_INIT | SS_HIBERNATE
	wait = 1
	priority = FIRE_PRIORITY_NPC_MOVEMENT
	/// Spacepods that currently need movement or engine RPM ticks, keyed by pod for O(1) membership checks.
	var/list/active_pods = list()
	/// Spacepods being iterated over this run, kept so a run can resume after MC_TICK_CHECK.
	var/list/currentrun = list()

/datum/controller/subsystem/spacepods/PreInit()
	. = ..()
	hibernate_checks = list(NAMEOF(src, active_pods), NAMEOF(src, currentrun))

/datum/controller/subsystem/spacepods/get_stat_details()
	return "P:[length(active_pods)]"

/datum/controller/subsystem/spacepods/fire(resumed = FALSE)
	if(!resumed)
		currentrun = list()
		for(var/obj/spacepod/pod as anything in active_pods)
			currentrun += pod

	var/processed = 0
	while(processed < length(currentrun))
		processed++
		var/obj/spacepod/pod = currentrun[processed]
		if(QDELETED(pod) || !active_pods[pod])
			active_pods -= pod
			continue
		pod.spacepod_step(1)
		if(QDELETED(pod) || !pod.should_tick_spacepod() || !active_pods[pod])
			active_pods -= pod
		if(MC_TICK_CHECK)
			break
	currentrun.Cut(1, processed + 1)
