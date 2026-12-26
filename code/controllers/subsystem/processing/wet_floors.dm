PROCESSING_SUBSYSTEM_DEF(wet_floors)
	name = "Wet floors"
	priority = FIRE_PRIORITY_WET_FLOORS
	wait = 1 SECONDS
	ss_flags = SS_BACKGROUND|SS_POST_FIRE_TIMING|SS_NO_INIT|SS_HIBERNATE
	stat_tag = "WFP" //Used for logging
	var/temperature_coeff = 2
	var/time_ratio = 1.5 SECONDS
	/// Wet floors that trade with their air in the next MILLA task
	var/list/datum/component/wet_floor/due = list()
	/// Whether that task waits for MILLA already
	var/task_waits = FALSE

/datum/controller/subsystem/processing/wet_floors/fire(resumed = FALSE)
	..()
	if(length(currentrun) || !length(due) || task_waits)
		return
	task_waits = TRUE
	var/datum/milla_safe/wet_floor_pass/milla = new()
	milla.invoke_async()

/// One exchange of all the wet floors that are due with the air over them
/datum/milla_safe/wet_floor_pass

/datum/milla_safe/wet_floor_pass/on_run()
	var/list/floors = SSwet_floors.due
	SSwet_floors.due = list()
	SSwet_floors.task_waits = FALSE
	for(var/datum/component/wet_floor/wet_floor as anything in floors)
		wet_floor.is_due = FALSE
		var/turf/simulated/tile = wet_floor.parent
		wet_floor.exchange_until_now(tile.blocks_air ? null : get_turf_air(tile))

