/**
 * The supermassive ash storm that Lavaland answers Vazz's death with.
 *
 * It is a regular ash storm (same areas and audio playlist) with a long warning, its own soundtrack and an isolation
 * effect while it rages: the mining and labor shuttles are locked and bluespace teleports from or to the level fail.
 * Unlike a regular storm it has no immunities: only the complete H.E.C.K. set protects, and megafauna endure it by nature.
 * While it rages it also pushes people around with wind, melts survival shelters and batters the outpost walls.
 * It is never picked at random (probability = 0) and is started from the outside, see Vazz's drop_loot().
 *
 * Everything this storm changes lives in the instance and is undone in end(), which Destroy() also calls. The damage to
 * the shelters and walls is deliberately permanent: it is the aftermath that players repair.
 */
/datum/weather/ash_storm/supermassive
	name = "supermassive ash storm"
	desc = "Исполинская пепельная буря, накрывающая весь Лаваленд. Шаттлы блокируются, блюспейс-связь нестабильна."

	telegraph_message = span_boldwarning_alt("Небо над Лавалендом чернеет. Из-за горизонта надвигается стена пепла невиданных размеров, и земля гудит под её тяжестью. Немедленно покидайте поверхность!")
	telegraph_duration = 2 MINUTES

	weather_message = span_userdanger_alt("<i>Исполинская буря обрушивается на Лаваленд! Пепел сжигает всё живое, а блюспейс-связь рассыпается в помехах. Выхода нет — прячьтесь в убежище!</i>")
	weather_duration_lower = 3 MINUTES
	weather_duration_upper = 4 MINUTES
	weather_color = "#d8b4a4"

	end_message = span_boldannounceic_alt("Исполинская буря утихает, оставляя Лаваленд под толстым слоем пепла. Блюспейс-помехи ослабевают.")

	probability = 0
	barometer_predictable = FALSE
	lightning_chance = 2

	/// The soundtrack. Started with the main stage, never during the warning.
	var/static/music = 'sound/ambience/weather/ash_and_a_faint_thread.ogg'
	/// Volume of the soundtrack before the player's boss music setting is applied.
	var/music_volume = 100
	/// Extra time the storm must outlast the soundtrack by, so that its last notes are not cut off.
	var/music_margin = 2 SECONDS
	/// The private sound channel of the soundtrack, reserved in start() and freed in end(). Not CHANNEL_BOSS_MUSIC, so other boss music is never stopped.
	var/music_channel
	/// IDs of the shuttles that fly between the station and Lavaland.
	var/static/list/restricted_shuttle_ids = list("mining", "laborcamp")
	/// The shuttle ports locked by this storm: port = its locked_move before the storm.
	var/list/locked_shuttles
	/// Z-levels where this storm added BLUESPACE_INTERFERENCE.
	var/list/interfered_levels

	/// Burn damage per second to an unprotected human. Armor, fire resistance and species modifiers are skipped on purpose.
	var/human_burn_damage = 8
	/// Burn damage per second to any other living thing that is not a megafauna.
	var/creature_burn_damage = 10
	/// The exact types of the only suit and helmet that protect. Exact on purpose: no subtype, no other armor qualifies.
	var/static/list/heck_suit_types = list(/obj/item/clothing/suit/space/hostile_environment/mk2)
	var/static/list/heck_helmet_types = list(/obj/item/clothing/head/helmet/space/hostile_environment/mk2)

	/// Direction of the wind, rerolled now and then by fire().
	var/wind_dir
	var/next_wind_change = 0
	/// Strength given to air_push(): the slowdown against the wind is strength * 5, capped at 10.
	var/wind_strength = 2

	/// Areas of the mining outpost whose exterior walls get battered. The labor camp is not part of it.
	var/static/list/outpost_area_types = list(/area/mine/production, /area/mine/living_quarters, /area/mine/eva, /area/mine/maintenance)
	/// Exterior outpost walls, found once when the storm is announced.
	var/list/exposed_walls
	/// Walls picked to be hit harder than the rest: they end the storm close to collapse. wall = TRUE.
	var/list/weak_walls
	/// Share of the exposed walls that are weak.
	var/weak_wall_share = 20
	/// Highest share of its damage_cap a wall can be brought to at the end of the storm. Below 1: the storm itself never collapses a wall.
	var/weak_wall_ceiling = 0.92
	var/normal_wall_ceiling = 0.55
	var/walls_per_tick = 8
	var/structure_tick_delay = 5 SECONDS
	var/next_structure_tick = 0
	var/main_started_at = 0

	/// Number of times each shelter has been melted: area = count.
	var/list/shelter_melts
	/// When each shelter may be hit again: area = world.time.
	var/list/shelter_next_melt
	var/shelter_melt_chance = 20
	var/shelter_melt_gap = 25 SECONDS
	var/static/list/shelter_fixture_types = list(/obj/machinery/sleeper/survival_pod, /obj/machinery/door/airlock/survival_pod, /obj/machinery/door/window/survival_pod, /obj/structure/window/shuttle/survival_pod, /obj/structure/window/reinforced/survival_pod)

/datum/weather/ash_storm/supermassive/telegraph()
	if(stage != END_STAGE || is_suppressed()) // Already running, or another supermassive storm owns the level.
		return FALSE
	// Taken before anything is changed, so a failure here leaves the world as it was.
	var/music_length = SSsounds.get_sound_length(music)
	end_regular_ash_storms(impacted_z_levels)
	. = ..()
	if(!.)
		return
	find_exposed_walls()
	first_signs()
	// The soundtrack starts with the main stage and has to fit into the main and wind-down stages.
	weather_duration = max(weather_duration, music_length + music_margin - end_duration)
	announce_evacuation()

/datum/weather/ash_storm/supermassive/proc/announce_evacuation()
	var/minutes = round(telegraph_duration / (1 MINUTES))
	GLOB.major_announcement.announce(
		message = "Зафиксировано формирование пепельной бури беспрецедентных масштабов, угрожающей всему Лаваленду. Приказ Центрального командования: всему персоналу обязательна немедленная эвакуация с Лаваленда в течение [minutes] мин. С началом бури шаттлы шахтёрской базы и каторги не смогут ни взлетать, ни садиться, а блюспейс-телепортация на Лаваленд и с него станет невозможна из-за сильнейших помех сигнала. Оставшиеся на поверхности окажутся в изоляции до конца бури.",
		new_title = ANNOUNCE_CCMSG_RU,
		new_sound = SSstation.announcer.get_rand_report_sound(),
	)

/datum/weather/ash_storm/supermassive/start()
	if(QDELETED(src) || stage >= MAIN_STAGE)
		return
	. = ..() // First, so that the wind-down timer exists before anything is locked.
	main_started_at = world.time
	wind_dir = pick(GLOB.alldirs)
	next_wind_change = world.time + rand(10 SECONDS, 30 SECONDS)
	next_structure_tick = world.time + structure_tick_delay
	isolate_lavaland()
	start_music()

/datum/weather/ash_storm/supermassive/end()
	release_isolation()
	stop_music()
	// The damage stays, the processing does not.
	exposed_walls = null
	weak_walls = null
	shelter_melts = null
	shelter_next_melt = null
	. = ..()

/datum/weather/ash_storm/supermassive/Destroy()
	if(stage != END_STAGE)
		end()
	return ..()

/datum/weather/ash_storm/supermassive/proc/isolate_lavaland()
	LAZYINITLIST(locked_shuttles)
	for(var/obj/docking_port/mobile/port in SSshuttle.mobile)
		if(!(port.id in restricted_shuttle_ids) || (port in locked_shuttles))
			continue
		// locked_move makes canDock() fail, which stops takeoff, landing and transit for this shuttle.
		locked_shuttles[port] = port.locked_move
		port.locked_move = TRUE

	LAZYINITLIST(interfered_levels)
	for(var/z in impacted_z_levels)
		var/datum/space_level/level = GLOB.space_manager.get_zlev(z)
		if(BLUESPACE_INTERFERENCE in level.flags)
			continue
		level.flags += BLUESPACE_INTERFERENCE
		interfered_levels += z

/// Idempotent: safe to call from end(), from Destroy() and more than once.
/datum/weather/ash_storm/supermassive/proc/release_isolation()
	for(var/obj/docking_port/mobile/port as anything in locked_shuttles)
		if(!QDELETED(port))
			port.locked_move = locked_shuttles[port]
	locked_shuttles = null

	for(var/z in interfered_levels)
		var/datum/space_level/level = GLOB.space_manager.get_zlev(z)
		level.flags -= BLUESPACE_INTERFERENCE
	interfered_levels = null

/datum/weather/ash_storm/supermassive/proc/start_music()
	if(music_channel)
		return
	music_channel = SSsounds.reserve_sound_channel()
	if(!music_channel) // Out of channels: the storm goes on without music.
		return
	for(var/mob/player as anything in GLOB.player_list)
		var/turf/player_turf = get_turf(player)
		if(!player.client || !player_turf || !(player_turf.z in impacted_z_levels))
			continue
		// The private channel has no entry in the volume mixer, so the boss music setting is applied here.
		player.playsound_local(player, music, music_volume * USER_VOLUME(player, CHANNEL_BOSS_MUSIC), FALSE, channel = music_channel, pressure_affected = FALSE, use_reverb = FALSE)

/datum/weather/ash_storm/supermassive/proc/stop_music()
	if(!music_channel)
		return
	for(var/mob/player as anything in GLOB.player_list)
		player.stop_sound_channel(music_channel)
	SSsounds.free_sound_channel(music_channel)
	music_channel = null

/**
 * Ends every regular ash storm (and emberfall) running on the given Z-levels. They are not allowed to run beside the
 * supermassive one, and end() restores the excavated basalt. The supermassive storm itself is never touched.
 */
/proc/end_regular_ash_storms(list/z_levels)
	for(var/datum/weather/ash_storm/other in SSweather.processing.Copy())
		if(istype(other, /datum/weather/ash_storm/supermassive) || !length(other.impacted_z_levels & z_levels))
			continue
		// end() on its own leaves the main stage audio of that storm behind.
		other.update_audio(WIND_DOWN_STAGE)
		other.end()

// MARK: Protection and damage

/datum/weather/ash_storm/supermassive/can_weather_act(mob/living/mob_to_check)
	// Dead NPCs are ignored by weather_act() anyway; skip them before turf/area checks on every weather tick.
	if(!mob_to_check.mind && mob_to_check.stat == DEAD)
		return FALSE
	// Deliberately no ..(): the parents would honor ash storm, weather and thermal immunity, and this storm has none of them.
	var/turf/mob_turf = get_turf(mob_to_check)
	if(!mob_turf || !(mob_turf.z in impacted_z_levels))
		return FALSE
	if(!(get_area(mob_turf) in impacted_areas)) // Indoors, in shelters and in the outpost.
		return FALSE
	if(ismegafauna(mob_to_check)) // They are beings that endure anything. This is their nature, not equipment.
		return FALSE
	return !is_heck_protected(mob_to_check)

/// Only a human wearing both the H.E.C.K. suit and the H.E.C.K. helmet is protected.
/datum/weather/ash_storm/supermassive/proc/is_heck_protected(mob/living/mob_to_check)
	if(!ishuman(mob_to_check))
		return FALSE
	var/mob/living/carbon/human/human_mob = mob_to_check
	var/obj/item/suit = human_mob.wear_suit
	var/obj/item/helmet = human_mob.head
	return suit && helmet && (suit.type in heck_suit_types) && (helmet.type in heck_helmet_types)

/datum/weather/ash_storm/supermassive/weather_act(mob/living/target)
	if(!target.mind && target.stat == DEAD) // Same optimization as the regular storm.
		return
	// forced skips armor, resistances and damage modifiers.
	target.adjustFireLoss(ishuman(target) ? human_burn_damage : creature_burn_damage, forced = TRUE)
	// Only the living and standing on the ground: nobody pushes carcasses around.
	if(ishuman(target) && target.stat != DEAD && isturf(target.loc) && wind_dir)
		target.air_push(wind_dir, wind_strength)

/// Runs once a second while the main stage lasts (SSweather calls it before the mobs are processed).
/datum/weather/ash_storm/supermassive/fire()
	if(world.time >= next_wind_change)
		wind_dir = pick(GLOB.alldirs)
		next_wind_change = world.time + rand(10 SECONDS, 30 SECONDS)
	if(world.time < next_structure_tick)
		return
	next_structure_tick = world.time + structure_tick_delay
	batter_outpost()
	melt_shelters()

// MARK: Outpost

/// Whether a wall borders the open surface the storm rages on.
/datum/weather/ash_storm/supermassive/proc/is_exposed(turf/wall)
	for(var/direction in GLOB.cardinal)
		var/turf/neighbor = get_step(wall, direction)
		if(neighbor && (get_area(neighbor) in impacted_areas))
			return TRUE
	return FALSE

/datum/weather/ash_storm/supermassive/proc/find_exposed_walls()
	exposed_walls = list()
	weak_walls = list()
	for(var/area_type in outpost_area_types)
		for(var/area/outpost_area as anything in get_areas(area_type))
			for(var/turf/simulated/wall/wall in outpost_area.get_turfs_from_all_zlevels())
				if(istype(wall, /turf/simulated/wall/indestructible) || !(wall.z in impacted_z_levels) || !is_exposed(wall))
					continue
				exposed_walls += wall
				if(prob(weak_wall_share))
					weak_walls[wall] = TRUE
			CHECK_TICK

/// The first signs: a handful of walls get scratched while the warning lasts.
/datum/weather/ash_storm/supermassive/proc/first_signs()
	for(var/turf/simulated/wall/wall as anything in exposed_walls)
		if(prob(10))
			wall.take_damage(wall.damage_cap * rand(8, 15) / 100)

/// Gradually wears the exposed walls down. A wall is never brought to its damage_cap here: the last blow is left to whoever or whatever comes next.
/datum/weather/ash_storm/supermassive/proc/batter_outpost()
	if(!length(exposed_walls))
		return
	var/progress = clamp((world.time - main_started_at) / max(weather_duration, 1), 0, 1)
	var/weak_limit = 0.35 + (weak_wall_ceiling - 0.35) * progress
	var/normal_limit = 0.2 + (normal_wall_ceiling - 0.2) * progress
	for(var/i in 1 to walls_per_tick)
		// Half of the hits go to the weak walls, so that they are the ones to end up near collapse.
		var/turf/simulated/wall/wall = (length(weak_walls) && prob(50)) ? pick(weak_walls) : pick(exposed_walls)
		if(!istype(wall) || QDELETED(wall)) // Dismantled or replaced meanwhile.
			exposed_walls -= wall
			weak_walls -= wall
			continue
		var/limit = round(wall.damage_cap * (weak_walls[wall] ? weak_limit : normal_limit))
		if(wall.damage >= limit)
			continue
		wall.take_damage(min(limit - wall.damage, wall.damage_cap * rand(6, 14) / 100))
		if(prob(10))
			playsound(wall, pick('sound/effects/creak1.ogg', 'sound/effects/creak2.ogg', 'sound/effects/creak3.ogg'), 60, TRUE)

// MARK: Shelters

/// Survival shelters cannot withstand this storm: each is melted in steps, a quarter, a half, and then everything that is left.
/datum/weather/ash_storm/supermassive/proc/melt_shelters()
	var/area/outdoors
	for(var/area/surface as anything in impacted_areas)
		if(surface.type == /area/lavaland/surface/outdoors)
			outdoors = surface
			break
	if(!outdoors)
		return
	LAZYINITLIST(shelter_melts)
	LAZYINITLIST(shelter_next_melt)
	for(var/area/survivalpod/shelter in get_areas(/area/survivalpod))
		if(!(shelter.z in impacted_z_levels) || world.time < shelter_next_melt[shelter] || !prob(shelter_melt_chance))
			continue
		var/stage = ++shelter_melts[shelter]
		shelter_next_melt[shelter] = world.time + shelter_melt_gap
		melt_shelter(shelter, outdoors, stage >= 3 ? 100 : stage * 25)

/datum/weather/ash_storm/supermassive/proc/melt_shelter(area/shelter, area/outdoors, share)
	var/announced = FALSE
	for(var/turf/simulated/shelter_turf in shelter.get_turfs_from_all_zlevels())
		if(!prob(share))
			continue
		if(!announced)
			announced = TRUE
			shelter_turf.visible_message(span_danger("Потолок капсулы начинает протекать: едкий пепел проедает обшивку!"), span_danger("Вы слышите, как что-то рядом оседает под натиском бури!"))
		// Replacing a wall replaces the turf itself, so it is looked up again by its coordinates afterwards.
		var/turf_x = shelter_turf.x
		var/turf_y = shelter_turf.y
		var/turf_z = shelter_turf.z
		if(iswallturf(shelter_turf))
			var/turf/simulated/wall/wall = shelter_turf
			wall.dismantle_wall()
		else if(isfloorturf(shelter_turf))
			shelter_turf.break_tile()
		var/turf/melted_turf = locate(turf_x, turf_y, turf_z)
		for(var/obj/fixture in melted_turf)
			if(fixture.type in shelter_fixture_types)
				qdel(fixture)
		// What is left of the shelter is open to the storm, so people cannot wait it out inside the ruins.
		melted_turf.change_area(shelter, outdoors)
