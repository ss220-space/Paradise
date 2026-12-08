/datum/spawners_menu
	var/mob/dead/observer/owner

/datum/spawners_menu/New(mob/dead/observer/new_owner)
	if(!istype(new_owner))
		qdel(src)
		return
	owner = new_owner
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(on_owner_deleted))

/datum/spawners_menu/Destroy(force)
	SStgui.close_uis(src)
	if(owner)
		UnregisterSignal(owner, COMSIG_QDELETING)
		if(owner.spawners_menu == src)
			owner.spawners_menu = null
		owner = null
	return ..()

/// The menu's window can outlive its ghost (it moves with the client to the spawned mob), so the menu goes with the ghost.
/datum/spawners_menu/proc/on_owner_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/spawners_menu/ui_state(mob/user)
	return GLOB.observer_state

/datum/spawners_menu/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SpawnersMenu", "Роли призраков")
		ui.open()

/datum/spawners_menu/ui_data(mob/user)
	var/list/data = list()
	data["spawners"] = list()
	for(var/spawner in GLOB.mob_spawners)
		var/list/this = list()
		this["name"] = spawner
		this["desc"] = ""
		this["important_info"] = ""
		this["fluff"] = ""
		this["uids"] = list()
		for(var/spawner_obj in GLOB.mob_spawners[spawner])//each spawner can contain multiple actual spawners, we use only one desc/info
			if(isliving(spawner_obj))
				var/mob/living/mob = spawner_obj
				if(mob.stat == DEAD)
					continue
			this["uids"] += UID_of(spawner_obj)
			if(!this["desc"]) //haven't set descriptions yet
				if(istype(spawner_obj, /obj/effect/mob_spawn))
					var/obj/effect/mob_spawn/MS = spawner_obj
					this["desc"] = MS.description
					this["important_info"] = MS.important_info
					this["fluff"] = MS.flavour_text
				else
					var/obj/O = spawner_obj
					this["desc"] = O.desc
		this["amount_left"] = LAZYLEN(GLOB.mob_spawners[spawner])
		data["spawners"] += list(this)
	return data

/datum/spawners_menu/ui_act(action, params)
	if(..())
		return

	var/list/possible_spawners = params["ID"]
	if(!length(possible_spawners))
		return

	var/obj/effect/mob_spawn/MS = locateUID(pick(possible_spawners))
	if(!MS || (!istype(MS) && !(SEND_SIGNAL(MS, COMSIG_IS_GHOST_CONTROLABLE, usr) & COMPONENT_GHOST_CONTROLABLE)))
		CRASH("A ghost tried to interact with an invalid spawner, or the spawner didn't exist.")

	switch(action)
		if("jump")
			owner.forceMove(get_turf(MS))
			return TRUE
		if("spawn")
			MS.attack_ghost(owner)
			return TRUE
