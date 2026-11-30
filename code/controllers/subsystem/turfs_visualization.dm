SUBSYSTEM_DEF(turfs_visualization)
	name = "Turfs visualization"
	priority = FIRE_PRIORITY_TURFS_VISUALIZATION
	wait = 0.5 SECONDS
	ss_flags = SS_BACKGROUND | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	var/list/turfs_visualisation = list()
	var/list/currentrun

/datum/controller/subsystem/turfs_visualization/Recover()
	turfs_visualisation = SSturfs_visualization.turfs_visualisation

/datum/controller/subsystem/turfs_visualization/fire(resumed)
	if(!resumed)
		src.currentrun = turfs_visualisation.Copy()
	var/list/currentrun = src.currentrun

	if(!length(currentrun))
		return

	for(var/i in length(currentrun) to 1 step -1)
		var/turf/simulated/tile = currentrun[i]
		tile.update_visuals()
		if(MC_TICK_CHECK)
			currentrun.Cut(i)
			return

	currentrun.Cut()
