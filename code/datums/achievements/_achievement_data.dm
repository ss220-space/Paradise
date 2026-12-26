///Datum that handles
/datum/achievement_data
	///Ckey of this achievement data's owner
	var/owner_ckey
	///Up to date list of all achievements and their info.
	var/data = list()
	/// Values written before the award data finished loading, applied once load_all_achievements() finishes
	var/list/pending_values
	///Original status of achievement.
	var/original_cached_data = list()
	///All icons for the UI of achievements
	var/list/AchievementIcons = null
	///Have we done our set-up yet?
	var/initialized = FALSE

/datum/achievement_data/New(ckey)
	owner_ckey = ckey
	if(SSachievements.initialized && !initialized)
		InitializeData()

/datum/achievement_data/proc/InitializeData()
	initialized = TRUE
	load_all_achievements() //So we know which achievements we have unlocked so far.

///Gets list of changed rows in MassInsert format
/datum/achievement_data/proc/get_changed_data()
	apply_pending_values()
	. = list()
	for(var/key in data)
		var/datum/award/award = SSachievements.awards[key]
		if(!award)
			continue

		//A missing original value means the record was written before loading and still has to be saved.
		if(!isnull(original_cached_data[key]) && data[key] == original_cached_data[key])//If our data from before is not the same as now, save it to db.
			continue

		var/deets = award.get_changed_rows(src)

		if(!deets)
			continue

		. += list(deets)

/datum/achievement_data/proc/load_all_achievements()
	set waitfor = FALSE

	var/list/key_value = list()
	var/datum/db_query/query = SSdbcore.NewQuery(
		"SELECT achievement_key,value FROM [format_table_name("achievements")] WHERE ckey = :ckey",
		list("ckey" = owner_ckey)
	)

	if(!query.Execute())
		qdel(query)
		return

	while(query.NextRow())
		var/key = query.item[1]
		var/value = text2num(query.item[2])
		key_value[key] = value

	qdel(query)

	for(var/award_type in subtypesof(/datum/award))
		var/datum/award/award = SSachievements.awards[award_type]
		if(!award || !award.name) //Skip abstract achievements types
			continue
		if(!isnull(data[award_type])) //Keep values written before loading
			continue
		award.on_achievement_data_init(src, key_value[award.database_id])

	apply_pending_values()
	refresh_owner_survival_skill_points()

///Returns the cached award value, preferring values written before loading.
/datum/achievement_data/proc/get_award_value(award_type)
	if(pending_values && !isnull(pending_values[award_type]))
		return pending_values[award_type]
	return data[award_type]

///Stores an award value, deferring it until the award data finishes loading if needed.
/datum/achievement_data/proc/set_award_value(award_type, value)
	if(isnull(data[award_type]))
		if(!pending_values)
			pending_values = list()
		pending_values[award_type] = value
		return
	if(pending_values)
		pending_values[award_type] = null
	data[award_type] = value

///Applies the values written before loading to the loaded award data.
/datum/achievement_data/proc/apply_pending_values()
	if(!length(pending_values))
		return
	var/list/unapplied = null
	for(var/award_type in pending_values)
		var/value = pending_values[award_type]
		if(isnull(value))
			continue
		if(!SSachievements.awards[award_type])
			if(!unapplied)
				unapplied = list()
			unapplied[award_type] = value
			continue
		data[award_type] = value
	pending_values = unapplied

///Refreshes the owner's survival skill points once the achievement data finishes loading
/datum/achievement_data/proc/refresh_owner_survival_skill_points()
	var/datum/persistent_client/persistent_client = GLOB.persistent_clients_by_ckey[owner_ckey]
	if(persistent_client?.achievements != src)
		return
	var/datum/mind/mind = persistent_client.mob?.mind
	mind?.refresh_survival_skill_points()

///Updates local cache with db data for the given achievement type if it wasn't loaded yet.
/datum/achievement_data/proc/get_data(achievement_type)
	var/datum/award/award = SSachievements.awards[achievement_type]

	if(!award || !award.name)
		return FALSE

	if(!isnull(data[achievement_type]))
		return

	award.load(src)

///Unlocks an achievement of a specific type.
/datum/achievement_data/proc/unlock(achievement_type, mob/user, value = 1)
	set waitfor = FALSE

	if(!SSachievements.achievements_enabled)
		return

	var/datum/award/award = SSachievements.awards[achievement_type]
	get_data(achievement_type) //Get the current status first if necessary
	award.unlock(user, src, value)

///Getter for the status/score of an achievement
/datum/achievement_data/proc/get_achievement_status(achievement_type)
	return get_award_value(achievement_type)

/datum/achievement_data/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/spritesheet_batched/achievements),
	)

/datum/achievement_data/ui_state(mob/user)
	return GLOB.always_state

/datum/achievement_data/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Achievements")
		ui.open()

/datum/achievement_data/ui_static_data(mob/user)
	. = ..()
	.["categories"] = GLOB.achievement_categories
	.["achievements"] = list()
	.["highscores"] = list()
	.["progresses"] = list()
	.["user_key"] = owner_ckey

	var/datum/asset/spritesheet_batched/assets = get_asset_datum(/datum/asset/spritesheet_batched/achievements)
	for(var/achievement_type in SSachievements.awards)
		var/datum/award/award = SSachievements.awards[achievement_type]

		if(!award.name) //No name? we a subtype.
			continue

		var/current_value = get_award_value(achievement_type)
		if(isnull(current_value)) //We're still loading
			continue

		var/list/award_data = list(
			"name" = award.name,
			"desc" = award.desc,
			"category" = award.category,
			"icon_class" = assets.icon_class_name("achievement-[award.icon_state]"),
			"value" = current_value,
			)

		award_data += award.get_ui_data(award_data, src)
		.["achievements"] += list(award_data)

	for(var/score_type in SSachievements.scores)
		var/datum/award/score/score = SSachievements.scores[score_type]

		if(!score.name)
			continue

		if(istype(score, /datum/award/score/progress))
			var/datum/award/score/progress/prog = score
			var/list/prog_data = prog.get_progress(src)
			if(length(prog_data))
				.["progresses"] += list(prog_data)

		if(!score.track_high_scores || !length(score.high_scores))
			continue

		.["highscores"] += list(list("name" = score.name, "scores" = score.high_scores))

GAME_VERB_DESC(/client, checkachievements, "Проверить достижения", "Просмотрите все свои достижения!", VERB_CATEGORY_OOC)
	persistent_client.achievements.ui_interact(usr)
