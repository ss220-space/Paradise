SUBSYSTEM_DEF(turfs_visualization)
	name = "Turfs visualization"
	priority = FIRE_PRIORITY_TURFS_VISUALIZATION
	wait = 0.5 SECONDS
	ss_flags = SS_BACKGROUND | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	var/alist/turfs_visualisation = alist()
	var/alist/currentrun

/datum/controller/subsystem/turfs_visualization/Recover()
	turfs_visualisation = SSturfs_visualization.turfs_visualisation

/datum/controller/subsystem/turfs_visualization/fire(resumed)
	if(!resumed)
		src.currentrun = turfs_visualisation.Copy()
	var/alist/currentrun = src.currentrun

	if(!length(currentrun))
		return
	var/alist/used = alist()
	for(var/turf/simulated/tile as anything in currentrun)
		tile.update_visuals()
		used[tile] = TRUE
		if(MC_TICK_CHECK)
			currentrun -= used
			return
	currentrun.Cut()
