/datum/minigames_explorer
	var/mob/dead/observer/owner

/datum/minigames_explorer/New(mob/dead/observer/new_owner)
	if(!istype(new_owner))
		qdel(src)
		return
	owner = new_owner
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(on_owner_deleted))

/datum/minigames_explorer/Destroy(force)
	SStgui.close_uis(src)
	if(owner)
		UnregisterSignal(owner, COMSIG_QDELETING)
		if(owner.minigames_explorer == src)
			owner.minigames_explorer = null
		owner = null
	return ..()

/// The explorer's window can outlive its ghost (it moves with the client to the spawned mob), so the explorer goes with the ghost.
/datum/minigames_explorer/proc/on_owner_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/minigames_explorer/ui_state(mob/user)
	return GLOB.observer_state

/datum/minigames_explorer/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MiniGamesMenu", "Mini Games")
		ui.open()

/datum/minigames_explorer/ui_data(mob/user)
	var/list/data = list()
	data["spawners"] = list()
	data["thunderdome_eligible"] = (ROLE_THUNDERDOME in owner.client?.prefs?.be_special)
	data["notifications_enabled"] = owner.client?.prefs?.minigames_notifications
	for(var/mini_game in GLOB.mini_games)
		var/list/this = list()
		this["name"] = mini_game
		this["desc"] = ""
		this["important_info"] = ""
		this["fluff"] = ""
		this["uids"] = list()
		for(var/minigame_obj in GLOB.mini_games[mini_game]) //each mini_game can contain multiple actual spawners, we use only one desc/info
			this["uids"] += UID_of(minigame_obj)
			if(!this["desc"])	//haven't set descriptions yet
				var/obj/O = minigame_obj
				this["desc"] = O.desc
		this["amount_left"] = LAZYLEN(GLOB.mini_games[mini_game])
		data["spawners"] += list(this)
	return data

/datum/minigames_explorer/ui_act(action, params, datum/tgui/ui)
	if(..())
		return
	switch(action)
		if("toggle_minigames")
			if(jobban_isbanned(owner, ROLE_THUNDERDOME))
				return
			if(ROLE_THUNDERDOME in GLOB.special_roles)
				owner.client?.prefs?.be_special ^= ROLE_THUNDERDOME
				if(CONFIG_GET(flag/sql_enabled))
					owner.client?.prefs?.save_preferences(owner.client)
				return

		if("toggle_notifications")
			owner.client?.prefs?.minigames_notifications = !owner.client?.prefs?.minigames_notifications
			return

	switch(action)
		if("deathmatch")
			to_chat(owner, span_warning("Дезматч временно отключён до дальнейшего оповещения."))
			return

	var/list/possible_spawners = params["ID"]
	var/obj/MS = locateUID(pick(possible_spawners))
	if(!MS || !MS.is_mob_spawnable())
		CRASH("A ghost tried to interact with an invalid mini_game, or the mini_game didn't exist.")
	switch(action)
		if("jump")
			owner.forceMove(get_turf(MS))
			. = TRUE
		if("spawn")
			MS.attack_ghost(owner)
			. = TRUE

/datum/minigames_explorer/proc/deathmatch()
	if(isnull(GLOB.deathmatch_game))
		GLOB.deathmatch_game = new
	GLOB.deathmatch_game.ui_interact(usr)
