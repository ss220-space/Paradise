/datum/ui_module/tts_seeds_explorer
	name = "Эксплорер TTS голосов"
	var/phrases = list(
		"Так звучит мой голос.",
		"Так я звучу.",
		"Я.",
		"Поставьте свою подпись.",
		"Пора за работу.",
		"Дело сделано.",
		"Слава \"Нанотрейзен\"!",
		"Офицер СБ.",
		"Капитан.",
		"Вульпканин.",
		"Съешь же ещё этих мягких французских булок, да выпей чаю.",
		"Клоун, прекрати разбрасывать банановые кожурки офицерам под ноги!",
		"Капитан, вы уверены, что хотите назначить клоуна на должность главы персонала?",
	)

/datum/ui_module/tts_seeds_explorer/ui_state(mob/user)
	return GLOB.always_state

/datum/ui_module/tts_seeds_explorer/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "TTSSeedsExplorer", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/ui_module/tts_seeds_explorer/ui_data(mob/user)
	var/list/data = list()

	data["selected_seed"] = user.client.prefs.tts_seed

	data["donator_level"] = user.client.donator_level

	return data

/datum/ui_module/tts_seeds_explorer/ui_static_data(mob/user)
	var/list/data = list()

	var/list/providers = list()
	for(var/_provider in SStts.tts_providers)
		var/datum/tts_provider/provider = SStts.tts_providers[_provider]
		providers += list(list(
			"name" = provider.name,
			"is_enabled" = provider.is_enabled,
		))
	data["providers"] = providers

	var/list/seeds = list()
	for(var/_seed in SStts.tts_seeds)
		var/datum/tts_seed/seed = SStts.tts_seeds[_seed]
		seeds += list(list(
			"name" = seed.name,
			"value" = seed.value,
			"category" = seed.category,
			"gender" = seed.gender,
			"provider" = initial(seed.provider.name),
			"donator_level" = seed.donator_level,
		))
	data["seeds"] = seeds

	data["phrases"] = phrases

	return data

/datum/ui_module/tts_seeds_explorer/ui_act(action, list/params)
	if(..())
		return
	. = TRUE

	switch(action)
		if("listen")
			var/phrase = params["phrase"]
			var/seed_name = params["seed"]

			if(!(phrase in phrases))
				return
			if(!(seed_name in SStts.tts_seeds))
				return

			INVOKE_ASYNC(GLOBAL_PROC, /proc/tts_cast, null, usr, phrase, seed_name, FALSE)
		if("select")
			var/seed_name = params["seed"]

			if(!(seed_name in SStts.tts_seeds))
				return
			var/datum/tts_seed/seed = SStts.tts_seeds[seed_name]
			if(usr.client.donator_level < seed.donator_level)
				return

			usr.client.prefs.tts_seed = seed_name
		else
			return FALSE


/// Opens the TTS voice explorer for `user`. All users share one explorer.
/proc/open_tts_seeds_explorer(mob/user)
	var/static/datum/ui_module/tts_seeds_explorer/explorer
	if(!explorer)
		explorer = new
	explorer.ui_interact(user)
