#define DANCE_MAX_LINK_DISTANCE 3
#define DANCE_MAX_PARTY_SIZE 4
#define DANCE_SPAWN_PIXEL_Y 144
#define DANCE_RECEPTOR_PIXEL_Y 46
#define DANCE_SICK_WINDOW 0.8
#define DANCE_GOOD_WINDOW 1.5
#define DANCE_BAD_WINDOW 2.0
#define DANCE_POOR_WINDOW 2.5
#define DANCE_REVERSE_RECEPTOR_PIXEL_Y 70
#define DANCE_REVERSE_SPAWN_PIXEL_Y -28


GLOBAL_LIST_EMPTY(dance_arcade_registered_players)
GLOBAL_LIST_EMPTY(dance_arcade_machines)
GLOBAL_LIST_EMPTY(dance_arcade_pending_invites)
GLOBAL_LIST_EMPTY(dance_arcade_parties)
GLOBAL_VAR_INIT(next_dance_audio_channel, 77)
GLOBAL_LIST_EMPTY(dance_arcade_tracks)

/obj/machinery/dance_arcade
	name = "dance arcade machine"
	desc = "Игровой музыкальный автомат с поддержкой подключения танцевальной платформы, сетевого лобби и общей таблицы рекордов."
	icon = 'icons/obj/machines/dance_arcade.dmi'
	icon_state = "arcade_idle"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 150
	active_power_usage = 1000
	var/obj/machinery/dance_pad/linked_pad = null
	var/list/active_sessions = list()
	var/list/scheduled_timers = list()
	var/list/active_listeners = list()
	var/audio_sync_timer = null
	var/datum/dance_track/selected_track = null
	var/session_running = FALSE
	var/current_party_id = null
	var/active_profile_name = null
	var/datum/weakref/active_operator_ref = null
	var/music_volume = 35
	var/sfx_volume = 35
	var/last_miss_sound_time = 0
	var/track_start_time = 0
	var/next_note_index = 1
	var/is_audio_preloading = FALSE
	var/music_channel = null
	var/player_voice_channel = null
	var/opponent_voice_channel = null
	var/miss_sfx_channel = null
	var/hit_sfx_channel = null
	var/reverse_scroll = FALSE

/obj/machinery/dance_arcade/get_ru_names()
	return alist(
		NOMINATIVE = "танцевальный игровой автомат",
		GENITIVE = "танцевального игрового автомата",
		DATIVE = "танцевальному игровому автомату",
		ACCUSATIVE = "танцевальный игровой автомат",
		INSTRUMENTAL = "танцевальным игровым автоматом",
		PREPOSITIONAL = "танцевальном игровом автомате",
	)

/obj/machinery/dance_arcade/Initialize(mapload)
	. = ..()
	GLOB.dance_arcade_machines += src
	component_parts = list()
	component_parts += new /obj/item/circuitboard/dance_arcade(null)
	component_parts += new /obj/item/stack/sheet/glass(null, 1)
	component_parts += new /obj/item/stock_parts/micro_laser(null)
	component_parts += new /obj/item/stock_parts/micro_laser(null)
	component_parts += new /obj/item/stack/cable_coil(null, 5)
	music_channel = SSsounds.reserve_sound_channel()
	player_voice_channel = SSsounds.reserve_sound_channel()
	opponent_voice_channel = SSsounds.reserve_sound_channel()
	miss_sfx_channel = SSsounds.reserve_sound_channel()
	hit_sfx_channel = SSsounds.reserve_sound_channel()
	RefreshParts()
	if(!length(GLOB.dance_arcade_tracks))
		initialize_tracks()
	selected_track = GLOB.dance_arcade_tracks[1]

/obj/machinery/dance_arcade/proc/initialize_tracks()
	GLOB.dance_arcade_tracks = list(
		new /datum/dance_track/tutorial_easy(),
		new /datum/dance_track/tutorial_normal(),
		new /datum/dance_track/tutorial_hard(),
		new /datum/dance_track/tutorial_extreme(),
		new /datum/dance_track/bopeebo_easy(),
		new /datum/dance_track/bopeebo_normal(),
		new /datum/dance_track/bopeebo_hard(),
		new /datum/dance_track/bopeebo_extreme(),
		new /datum/dance_track/fresh_easy(),
		new /datum/dance_track/fresh_normal(),
		new /datum/dance_track/fresh_hard(),
		new /datum/dance_track/fresh_extreme(),
		new /datum/dance_track/dadbattle_easy(),
		new /datum/dance_track/dadbattle_normal(),
		new /datum/dance_track/dadbattle_hard(),
		new /datum/dance_track/dadbattle_extreme(),
		new /datum/dance_track/spookeez_easy(),
		new /datum/dance_track/spookeez_normal(),
		new /datum/dance_track/spookeez_hard(),
		new /datum/dance_track/spookeez_extreme(),
		new /datum/dance_track/south_easy(),
		new /datum/dance_track/south_normal(),
		new /datum/dance_track/south_hard(),
		new /datum/dance_track/south_extreme(),
		new /datum/dance_track/monster_easy(),
		new /datum/dance_track/monster_normal(),
		new /datum/dance_track/monster_hard(),
		new /datum/dance_track/monster_extreme(),
		new /datum/dance_track/pico_easy(),
		new /datum/dance_track/pico_normal(),
		new /datum/dance_track/pico_hard(),
		new /datum/dance_track/pico_extreme(),
		new /datum/dance_track/philly_nice_easy(),
		new /datum/dance_track/philly_nice_normal(),
		new /datum/dance_track/philly_nice_hard(),
		new /datum/dance_track/philly_nice_extreme(),
		new /datum/dance_track/blammed_easy(),
		new /datum/dance_track/blammed_normal(),
		new /datum/dance_track/blammed_hard(),
		new /datum/dance_track/blammed_extreme(),
		new /datum/dance_track/satin_panties_easy(),
		new /datum/dance_track/satin_panties_normal(),
		new /datum/dance_track/satin_panties_hard(),
		new /datum/dance_track/satin_panties_extreme(),
		new /datum/dance_track/high_easy(),
		new /datum/dance_track/high_normal(),
		new /datum/dance_track/high_hard(),
		new /datum/dance_track/high_extreme(),
		new /datum/dance_track/milf_easy(),
		new /datum/dance_track/milf_normal(),
		new /datum/dance_track/milf_hard(),
		new /datum/dance_track/milf_extreme(),
		new /datum/dance_track/cocoa_easy(),
		new /datum/dance_track/cocoa_normal(),
		new /datum/dance_track/cocoa_hard(),
		new /datum/dance_track/cocoa_extreme(),
		new /datum/dance_track/eggnog_easy(),
		new /datum/dance_track/eggnog_normal(),
		new /datum/dance_track/eggnog_hard(),
		new /datum/dance_track/eggnog_extreme(),
		new /datum/dance_track/winter_horrorland_easy(),
		new /datum/dance_track/winter_horrorland_normal(),
		new /datum/dance_track/winter_horrorland_hard(),
		new /datum/dance_track/winter_horrorland_extreme(),
		new /datum/dance_track/senpai_easy(),
		new /datum/dance_track/senpai_normal(),
		new /datum/dance_track/senpai_hard(),
		new /datum/dance_track/senpai_extreme(),
		new /datum/dance_track/roses_easy(),
		new /datum/dance_track/roses_normal(),
		new /datum/dance_track/roses_hard(),
		new /datum/dance_track/roses_extreme(),
		new /datum/dance_track/thorns_easy(),
		new /datum/dance_track/thorns_normal(),
		new /datum/dance_track/thorns_hard(),
		new /datum/dance_track/thorns_extreme(),
		new /datum/dance_track/ugh_easy(),
		new /datum/dance_track/ugh_normal(),
		new /datum/dance_track/ugh_hard(),
		new /datum/dance_track/ugh_extreme(),
		new /datum/dance_track/guns_easy(),
		new /datum/dance_track/guns_normal(),
		new /datum/dance_track/guns_hard(),
		new /datum/dance_track/guns_extreme(),
		new /datum/dance_track/stress_easy(),
		new /datum/dance_track/stress_normal(),
		new /datum/dance_track/stress_hard(),
		new /datum/dance_track/stress_extreme(),
	)

/obj/machinery/dance_arcade/Destroy()
	GLOB.dance_arcade_machines -= src
	stop_current_session(interrupted = TRUE)
	if(linked_pad)
		linked_pad.linked_arcade_machine = null
		linked_pad = null
	active_operator_ref = null
	if(music_channel)
		SSsounds.free_sound_channel(music_channel)
		music_channel = null
	if(player_voice_channel)
		SSsounds.free_sound_channel(player_voice_channel)
		player_voice_channel = null
	if(opponent_voice_channel)
		SSsounds.free_sound_channel(opponent_voice_channel)
		opponent_voice_channel = null
	if(miss_sfx_channel)
		SSsounds.free_sound_channel(miss_sfx_channel)
		miss_sfx_channel = null
	if(hit_sfx_channel)
		SSsounds.free_sound_channel(hit_sfx_channel)
		hit_sfx_channel = null
	hit_sfx_channel = null
	return ..()

/obj/machinery/dance_arcade/proc/is_session_active()
	return session_running

/obj/machinery/dance_arcade/proc/unregister_dance_pad(obj/machinery/dance_pad/pad)
	if(linked_pad == pad)
		linked_pad = null
		pad?.update_icon(UPDATE_ICON_STATE)
		if(session_running)
			stop_current_session(interrupted = TRUE)

/obj/machinery/dance_arcade/multitool_act(mob/living/user, obj/item/multitool/tool)
	. = TRUE
	if(!tool.use_tool(src, user, 0, volume = tool.tool_volume))
		return
	if(!tool.multitool_check_buffer(user))
		return
	if(!panel_open)
		to_chat(user, span_warning("Сначала откройте техническую панель автомата отвёрткой."))
		return
	if(session_running)
		to_chat(user, span_warning("Нельзя переподключать танцевальную платформу во время активного сеанса!"))
		return

	var/obj/machinery/dance_pad/buffered_pad = tool.buffer
	if(!istype(buffered_pad) || QDELETED(buffered_pad))
		tool.set_multitool_buffer(user, null)
		to_chat(user, span_warning("В буфере мультитула нет танцевальной платформы."))
		return
	if(get_dist(src, buffered_pad) > DANCE_MAX_LINK_DISTANCE)
		to_chat(user, span_warning("Танцевальная платформа расположена слишком далеко от автомата."))
		return
	if(buffered_pad == linked_pad)
		unregister_dance_pad(buffered_pad)
		buffered_pad.linked_arcade_machine = null
		buffered_pad.update_icon(UPDATE_ICON_STATE)
		to_chat(user, span_notice("Вы отключили танцевальную платформу от автомата."))
		return

	if(linked_pad)
		var/obj/machinery/dance_pad/old_pad = linked_pad
		old_pad.linked_arcade_machine = null
		old_pad.update_icon(UPDATE_ICON_STATE)
	if(buffered_pad.linked_arcade_machine)
		buffered_pad.unlink_from_arcade()

	buffered_pad.linked_arcade_machine = src
	linked_pad = buffered_pad
	linked_pad.update_icon(UPDATE_ICON_STATE)
	to_chat(user, span_notice("Вы привязали танцевальную платформу к автомату."))

/obj/machinery/dance_arcade/attackby(obj/item/weapon, mob/living/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	var/obj/item/card/id/id_card = weapon.GetID()
	if(id_card)
		register_player_card(user, id_card)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(exchange_parts(user, weapon))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/dance_arcade/proc/register_player_card(mob/living/user, obj/item/card/id/id_card)
	if(stat & (NOPOWER|BROKEN))
		to_chat(user, span_warning("Автомат обесточен или неисправен."))
		return

	var/player_name = id_card.registered_name
	if(!player_name)
		to_chat(user, span_warning("На ID-карте не указано имя владельца."))
		return

	if(!GLOB.dance_arcade_registered_players[player_name])
		var/list/initial_scores = list()
		for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
			initial_scores[track.track_id] = 0
		GLOB.dance_arcade_registered_players[player_name] = list(
			"name" = player_name,
			"assignment" = id_card.assignment || "Гражданский",
			"track_scores" = initial_scores,
			"total_score" = 0,
		)
		to_chat(user, span_notice("Профиль игрока [player_name] зарегистрирован в общей сети игровых автоматов."))
	else
		GLOB.dance_arcade_registered_players[player_name]["assignment"] = id_card.assignment || GLOB.dance_arcade_registered_players[player_name]["assignment"]
		to_chat(user, span_notice("Профиль игрока [player_name] успешно авторизован."))

	active_profile_name = player_name
	if(ishuman(user))
		active_operator_ref = WEAKREF(user)
	playsound(src, 'sound/machines/ping.ogg', 30, TRUE)
	SStgui.update_uis(src)
/obj/machinery/dance_arcade/proc/resolve_registered_player(mob/living/carbon/human/candidate)
	if(!ishuman(candidate))
		return null
	var/obj/item/card/id/id_card = candidate.get_id_card()
	if(id_card?.registered_name && GLOB.dance_arcade_registered_players[id_card.registered_name])
		return id_card.registered_name
	return null

/obj/machinery/dance_arcade/proc/sync_operator(mob/living/user)
	if(!ishuman(user))
		return active_profile_name

	var/resolved_name = resolve_registered_player(user)
	if(resolved_name)
		if(!session_running)
			active_profile_name = resolved_name
			active_operator_ref = WEAKREF(user)
		return resolved_name

	var/mob/living/carbon/human/current_operator = active_operator_ref?.resolve()
	if(current_operator && !QDELETED(current_operator))
		var/near_machine = get_dist(src, current_operator) <= DANCE_MAX_LINK_DISTANCE
		var/near_pad = linked_pad && get_dist(linked_pad, current_operator) <= DANCE_MAX_LINK_DISTANCE
		if(near_machine || near_pad)
			var/still_valid = resolve_registered_player(current_operator)
			if(still_valid)
				active_profile_name = still_valid
				return (user == current_operator) ? still_valid : null

	active_profile_name = null
	active_operator_ref = null
	return null

/obj/machinery/dance_arcade/proc/get_network_operators()
	var/list/operators = list()
	for(var/obj/machinery/dance_arcade/machine as anything in GLOB.dance_arcade_machines)
		if(QDELETED(machine) || (machine.stat & (NOPOWER|BROKEN)))
			continue
		var/mob/living/carbon/human/operator_mob = machine.active_operator_ref?.resolve()
		if(!machine.active_profile_name || !operator_mob || !operator_mob.client || QDELETED(operator_mob))
			machine.active_profile_name = null
			machine.active_operator_ref = null
			continue
		var/near_machine = get_dist(machine, operator_mob) <= DANCE_MAX_LINK_DISTANCE
		var/near_pad = machine.linked_pad && get_dist(machine.linked_pad, operator_mob) <= DANCE_MAX_LINK_DISTANCE
		if(!near_machine && !near_pad)
			machine.active_profile_name = null
			machine.active_operator_ref = null
			continue
		var/verified_name = machine.resolve_registered_player(operator_mob)
		if(!verified_name)
			machine.active_profile_name = null
			machine.active_operator_ref = null
			continue
		if(!(verified_name in operators))
			operators[verified_name] = list(
				"name" = verified_name,
				"mob" = operator_mob,
				"machine" = machine,
				"pad" = machine.linked_pad,
			)
	return operators

/obj/machinery/dance_arcade/proc/find_player_party_id(player_name)
	if(!player_name)
		return null
	for(var/party_id in GLOB.dance_arcade_parties)
		var/list/party = GLOB.dance_arcade_parties[party_id]
		if(player_name in party["members"])
			return party_id
	return null

/obj/machinery/dance_arcade/proc/cleanup_network_parties(list/operators)
	for(var/party_id in GLOB.dance_arcade_parties.Copy())
		var/list/party = GLOB.dance_arcade_parties[party_id]
		var/list/members = party["members"]
		for(var/member_name in members.Copy())
			if(!(member_name in operators))
				members -= member_name
				party["ready"] -= member_name
		if(length(members) < 2)
			GLOB.dance_arcade_parties -= party_id

/obj/machinery/dance_arcade/proc/remove_player_from_network_party(player_name)
	var/party_id = find_player_party_id(player_name)
	if(!party_id)
		return
	var/list/party = GLOB.dance_arcade_parties[party_id]
	party["members"] -= player_name
	party["ready"] -= player_name
	if(length(party["members"]) < 2)
		GLOB.dance_arcade_parties -= party_id

/obj/machinery/dance_arcade/attack_hand(mob/living/user)
	if(..())
		return
	if(panel_open)
		to_chat(user, span_warning("Сначала закройте техническую панель автомата."))
		return
	sync_operator(user)
	ui_interact(user)

/obj/machinery/dance_arcade/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DanceArcade", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/dance_arcade/ui_close(mob/user)
	. = ..()
	if(!session_running && user?.client)
		for(var/ch in list(music_channel, player_voice_channel, opponent_voice_channel))
			SEND_SOUND(user, sound(null, channel = ch))

/obj/machinery/dance_arcade/ui_data(mob/user)
	var/list/data = list()
	var/current_user_name = sync_operator(user)
	var/list/operators = get_network_operators()
	cleanup_network_parties(operators)

	var/user_party_id = find_player_party_id(current_user_name)
	var/list/user_party = user_party_id ? GLOB.dance_arcade_parties[user_party_id] : null
	var/active_track_id = user_party ? user_party["track_id"] : selected_track?.track_id

	data["current_user_name"] = current_user_name
	data["has_linked_pad"] = !QDELETED(linked_pad)
	data["session_running"] = session_running
	data["selected_track_id"] = active_track_id
	data["music_volume"] = music_volume
	data["sfx_volume"] = sfx_volume
	data["reverse_scroll"] = reverse_scroll
	data["is_emagged"] = !!(obj_flags & EMAGGED)
	data["in_party"] = !!user_party
	data["is_user_ready"] = user_party ? !!user_party["ready"][current_user_name] : FALSE
	data["party_max_size"] = DANCE_MAX_PARTY_SIZE

	var/list/party_members_data = list()
	if(user_party)
		for(var/member_name in user_party["members"])
			var/list/profile = GLOB.dance_arcade_registered_players[member_name]
			party_members_data += list(list(
				"name" = member_name,
				"assignment" = profile?["assignment"] || "Гражданский",
				"is_ready" = !!user_party["ready"][member_name],
			))
	data["party_members"] = party_members_data

	var/list/connected_list = list()
	for(var/player_name in operators)
		var/list/profile = GLOB.dance_arcade_registered_players[player_name]
		var/target_party_id = find_player_party_id(player_name)
		var/sent_to_target = (GLOB.dance_arcade_pending_invites[player_name] == current_user_name)
		var/received_from_target = (current_user_name && GLOB.dance_arcade_pending_invites[current_user_name] == player_name)
		connected_list += list(list(
			"name" = player_name,
			"assignment" = profile?["assignment"] || "Гражданский",
			"in_my_party" = !!(user_party_id && target_party_id == user_party_id),
			"in_other_party" = !!(target_party_id && target_party_id != user_party_id),
			"invited_by_me" = !!sent_to_target,
			"invited_me" = !!received_from_target,
		))
	data["connected_players"] = connected_list

	var/list/leaderboard = list()
	for(var/player_key in GLOB.dance_arcade_registered_players)
		leaderboard += list(GLOB.dance_arcade_registered_players[player_key])
	data["leaderboard"] = leaderboard
	return data

/obj/machinery/dance_arcade/ui_static_data(mob/user)
	var/list/data = list()
	var/list/tracks_data = list()
	for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
		tracks_data += list(list(
			"id" = track.track_id,
			"song_key" = lowertext(track.track_name),
			"name" = track.track_name,
			"difficulty" = track.difficulty_label,
		))
	data["tracks"] = tracks_data
	return data

/obj/machinery/dance_arcade/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/actor_name = sync_operator(usr)
	var/list/operators = get_network_operators()
	cleanup_network_parties(operators)

	switch(action)
		if("select_track")
			if(session_running)
				return FALSE
			var/target_id = params["track_id"]
			for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
				if(track.track_id == target_id)
					if((obj_flags & EMAGGED) && (track.difficulty_label in list("Легкий", "Средний")))
						return FALSE
					selected_track = track
					if(usr?.client)
						var/turf/T = get_turf(src)
						var/rel_x = T ? (T.x - usr.x) : 0
						var/rel_y = T ? (T.y - usr.y) : 0
						if(track.music_file)
							var/sound/preview_music = sound(track.music_file, repeat = FALSE, wait = FALSE, volume = 1, channel = music_channel)
							preview_music.x = rel_x
							preview_music.y = rel_y
							preview_music.falloff = 2
							SEND_SOUND(usr, preview_music)
						if(track.player_voice_file)
							var/sound/preview_player = sound(track.player_voice_file, repeat = FALSE, wait = FALSE, volume = 1, channel = player_voice_channel)
							preview_player.x = rel_x
							preview_player.y = rel_y
							preview_player.falloff = 2
							SEND_SOUND(usr, preview_player)
						if(track.opponent_voice_file)
							var/sound/preview_opp = sound(track.opponent_voice_file, repeat = FALSE, wait = FALSE, volume = 1, channel = opponent_voice_channel)
							preview_opp.x = rel_x
							preview_opp.y = rel_y
							preview_opp.falloff = 2
							SEND_SOUND(usr, preview_opp)
					break
			var/party_id = find_player_party_id(actor_name)
			if(party_id)
				var/list/party = GLOB.dance_arcade_parties[party_id]
				party["track_id"] = target_id
				party["ready"] = list()
			update_all_arcade_uis()
			return TRUE

		if("set_music_volume")
			music_volume = clamp(text2num(params["volume"]), 0, 100)
			if(session_running && active_sessions[linked_pad])
				var/list/session_data = active_sessions[linked_pad]
				update_music_state(session_data["dancer"], session_data["combo"], is_ducked = FALSE)
			return TRUE

		if("set_sfx_volume")
			sfx_volume = clamp(text2num(params["volume"]), 0, 100)
			return TRUE

		if("toggle_reverse_scroll")
			if(session_running)
				return FALSE
			reverse_scroll = !reverse_scroll
			return TRUE

		if("send_duel_invite")
			if(session_running || !actor_name || !(actor_name in operators))
				return FALSE
			var/target_name = params["target_name"]
			if(!target_name || target_name == actor_name || !(target_name in operators))
				return FALSE
			if(find_player_party_id(target_name))
				return FALSE

			var/actor_party_id = find_player_party_id(actor_name)
			if(actor_party_id)
				var/list/party = GLOB.dance_arcade_parties[actor_party_id]
				if(length(party["members"]) >= DANCE_MAX_PARTY_SIZE)
					to_chat(usr, span_warning("В пати уже набрано максимум игроков ([DANCE_MAX_PARTY_SIZE])."))
					return TRUE

			GLOB.dance_arcade_pending_invites[target_name] = actor_name
			var/mob/living/target_mob = operators[target_name]["mob"]
			if(target_mob)
				to_chat(target_mob, span_boldnotice("Игрок [actor_name] приглашает вас в танцевальное пати! Откройте танцевальный автомат, чтобы принять приглашение."))
			update_all_arcade_uis()
			return TRUE

		if("accept_duel_invite")
			if(session_running || !actor_name || !(actor_name in operators))
				return FALSE
			var/inviter_name = params["inviter_name"] || GLOB.dance_arcade_pending_invites[actor_name]
			if(!inviter_name || GLOB.dance_arcade_pending_invites[actor_name] != inviter_name)
				return FALSE
			GLOB.dance_arcade_pending_invites -= actor_name

			if(!(inviter_name in operators))
				to_chat(usr, span_warning("Игрок, отправивший приглашение, отошел от автомата."))
				update_all_arcade_uis()
				return TRUE

			remove_player_from_network_party(actor_name)
			var/party_id = find_player_party_id(inviter_name)
			if(!party_id)
				party_id = "party_[world.time]_[rand(100, 999)]"
				GLOB.dance_arcade_parties[party_id] = list(
					"members" = list(inviter_name),
					"ready" = list(),
					"track_id" = selected_track?.track_id || "tutorial_easy",
				)

			var/list/party = GLOB.dance_arcade_parties[party_id]
			if(length(party["members"]) >= DANCE_MAX_PARTY_SIZE)
				to_chat(usr, span_warning("Пати уже заполнено (максимум [DANCE_MAX_PARTY_SIZE] игрок[DECL_0_A_OV(DANCE_MAX_PARTY_SIZE)])."))
				update_all_arcade_uis()
				return TRUE

			if(!(actor_name in party["members"]))
				party["members"] += actor_name
			party["ready"] = list()
			update_all_arcade_uis()
			return TRUE

		if("decline_duel_invite")
			if(!actor_name)
				return FALSE
			GLOB.dance_arcade_pending_invites -= actor_name
			update_all_arcade_uis()
			return TRUE

		if("cancel_duel_invite")
			if(!actor_name)
				return FALSE
			var/target_name = params["target_name"]
			if(!target_name || GLOB.dance_arcade_pending_invites[target_name] != actor_name)
				return FALSE
			GLOB.dance_arcade_pending_invites -= target_name
			var/mob/living/target_mob = operators[target_name]?["mob"]
			if(target_mob)
				to_chat(target_mob, span_notice("Игрок [actor_name] отозвал приглашение в танцевальное пати."))
			update_all_arcade_uis()
			return TRUE

		if("leave_party")
			if(session_running || !actor_name)
				return FALSE
			remove_player_from_network_party(actor_name)
			update_all_arcade_uis()
			return TRUE

		if("toggle_ready")
			if(session_running || !actor_name)
				return FALSE
			var/party_id = find_player_party_id(actor_name)
			if(!party_id)
				return FALSE
			var/list/party = GLOB.dance_arcade_parties[party_id]
			if(party["ready"][actor_name])
				party["ready"] -= actor_name
			else
				party["ready"][actor_name] = TRUE

			var/everyone_ready = length(party["members"]) >= 2
			for(var/member_name in party["members"])
				if(!party["ready"][member_name])
					everyone_ready = FALSE
					break

			if(everyone_ready)
				launch_party_session(party_id, operators)
			else
				update_all_arcade_uis()
			return TRUE

		if("start_solo")
			if(session_running || !actor_name || find_player_party_id(actor_name))
				return FALSE
			start_single_machine_session(usr, actor_name, selected_track?.track_id, party_id = null, all_party_pads = null)
			return TRUE

		if("stop_game")
			if(!session_running)
				return FALSE
			if(obj_flags & EMAGGED)
				return FALSE
			if(usr != linked_pad?.current_dancer && usr != active_operator_ref?.resolve())
				return FALSE
			stop_current_session(interrupted = TRUE)
			return TRUE

/obj/machinery/dance_arcade/proc/update_all_arcade_uis()
	for(var/obj/machinery/dance_arcade/machine as anything in GLOB.dance_arcade_machines)
		if(!QDELETED(machine))
			SStgui.update_uis(machine)

/obj/machinery/dance_arcade/proc/compute_lane_layout(list/all_party_pads)
	if(length(all_party_pads) <= 1 || QDELETED(linked_pad))
		return list("offset_x" = 0, "offset_y" = 0, "scale" = 1.1)

	var/shift_x = 0
	var/shift_y = 0

	for(var/obj/machinery/dance_pad/other_pad as anything in all_party_pads)
		if(QDELETED(other_pad) || other_pad == linked_pad)
			continue
		var/dx = other_pad.x - linked_pad.x
		var/dy = other_pad.y - linked_pad.y

		if(abs(dx) <= 2 && abs(dy) <= 1)
			if(dx > 0)
				shift_x -= 22
			else if(dx < 0)
				shift_x += 22

		if(abs(dx) <= 1 && abs(dy) <= 3 && dy != 0)
			if(dy > 0)
				shift_y -= 18
			else if(dy < 0)
				shift_y += 22

	shift_x = clamp(shift_x, -26, 26)
	shift_y = clamp(shift_y, -20, 24)
	return list("offset_x" = shift_x, "offset_y" = shift_y, "scale" = 1.1)

/obj/machinery/dance_arcade/proc/launch_party_session(party_id, list/operators)
	var/list/party = GLOB.dance_arcade_parties[party_id]
	if(!party)
		return
	var/track_id = party["track_id"]
	party["ready"] = list()
	party["scores"] = list()
	party["finished_count"] = 0
	party["expected_count"] = 0

	var/list/launch_plan = list()
	var/list/party_pads = list()
	for(var/member_name in party["members"])
		var/list/entry = operators[member_name]
		if(!entry)
			continue
		var/obj/machinery/dance_arcade/machine = entry["machine"]
		var/mob/living/dancer = entry["mob"]
		if(QDELETED(machine) || QDELETED(dancer) || QDELETED(machine.linked_pad))
			continue
		if(machine.session_running || (machine.stat & (NOPOWER|BROKEN)))
			continue
		if((machine.linked_pad.stat & (NOPOWER|BROKEN)) || machine.linked_pad.panel_open)
			continue
		party_pads += machine.linked_pad
		launch_plan += list(list(
			"machine" = machine,
			"dancer" = dancer,
			"name" = member_name,
		))

	if(length(launch_plan) < 2)
		update_all_arcade_uis()
		return

	var/started_count = 0
	for(var/list/slot in launch_plan)
		var/obj/machinery/dance_arcade/machine = slot["machine"]
		var/slot_track_id = track_id
		if(machine.obj_flags & EMAGGED)
			for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
				if(track.track_id == track_id && (track.difficulty_label in list("Легкий", "Средний")))
					for(var/datum/dance_track/hard_track as anything in GLOB.dance_arcade_tracks)
						if(hard_track.track_name == track.track_name && hard_track.difficulty_label == "Сложный")
							slot_track_id = hard_track.track_id
							break
					break
		if(machine.start_single_machine_session(slot["dancer"], slot["name"], slot_track_id, party_id, party_pads))
			started_count++

	if(started_count <= 0)
		GLOB.dance_arcade_parties -= party_id
		update_all_arcade_uis()
		return
	party["expected_count"] = started_count
	update_all_arcade_uis()

/obj/machinery/dance_arcade/proc/start_single_machine_session(mob/living/dancer, profile_name, track_id, party_id = null, list/all_party_pads = null)
	if(session_running)
		return FALSE
	if(QDELETED(linked_pad) || linked_pad.stat & (NOPOWER|BROKEN) || linked_pad.panel_open)
		to_chat(dancer, span_warning("К автомату не привязана исправная танцевальная платформа."))
		return FALSE
	if(QDELETED(dancer) || get_dist(linked_pad, dancer) > DANCE_MAX_LINK_DISTANCE)
		to_chat(dancer, span_warning("Подойдите ближе к танцевальной платформе для старта."))
		return FALSE

	for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
		if(track.track_id == track_id)
			selected_track = track
			break
	if(!selected_track)
		return FALSE
	escalate_emag_track(restart_if_active = FALSE)

	if(!linked_pad.bind_dancer(dancer))
		return FALSE

	current_party_id = party_id
	session_running = TRUE
	use_power = ACTIVE_POWER_USE
	update_icon(UPDATE_ICON_STATE)
	active_sessions.Cut()

	var/list/lane_layout = compute_lane_layout(all_party_pads)
	var/lane_offset_x = lane_layout["offset_x"]
	var/lane_offset_y = lane_layout["offset_y"]
	var/lane_scale = lane_layout["scale"]

	var/receptor_base_y = reverse_scroll ? DANCE_REVERSE_RECEPTOR_PIXEL_Y : DANCE_RECEPTOR_PIXEL_Y
	var/list/receptors = list()
	for(var/dir_key in list("left", "down", "up", "right"))
		var/obj/effect/dance_receptor/receptor = new(linked_pad, dir_key, lane_offset_x, lane_offset_y, lane_scale)
		receptor.pixel_y = receptor_base_y + lane_offset_y
		receptor.alpha = 0
		linked_pad.vis_contents += receptor
		animate(receptor, alpha = 255, time = 0.25 SECONDS, easing = LINEAR_EASING)
		receptors[dir_key] = receptor

	var/obj/effect/dance_rating_popup/rating_popup = new(linked_pad, lane_offset_x, lane_offset_y, reverse_scroll)
	linked_pad.vis_contents += rating_popup

	active_sessions[linked_pad] = list(
		"dancer" = dancer,
		"player_name" = profile_name,
		"score" = 0,
		"combo" = 0,
		"receptors" = receptors,
		"active_notes" = list(),
		"active_holds" = list(),
		"layout" = lane_layout,
		"popup" = rating_popup,
		"health" = 50,
		"miss_streak" = 0,
	)

	var/max_end_offset = 0
	for(var/list/note_entry in selected_track.note_sequence)
		var/end_offset = note_entry["hit_offset"] + note_entry["hold"]
		if(end_offset > max_end_offset)
			max_end_offset = end_offset

	var/preload_lead_time = 1.5 SECONDS
	var/finish_delay = preload_lead_time + max_end_offset + 1.0 SECONDS
	var/finish_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_dance_session)), finish_delay, TIMER_STOPPABLE)
	scheduled_timers += finish_timer_id

	var/mode_label = party_id ? "Матч в пати" : "Одиночный заезд"
	audible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] запуска[PLUR_ET_YUT(src)] уровень \"[selected_track.track_name]\" ([mode_label])!"))

	active_sessions[linked_pad]["voice_muted"] = FALSE
	next_note_index = 1
	track_start_time = world.time + preload_lead_time
	is_audio_preloading = TRUE
	preload_synced_audio(dancer)
	tick_note_spawner()

	var/start_timer_id = addtimer(CALLBACK(src, PROC_REF(begin_synced_playback), dancer), preload_lead_time, TIMER_STOPPABLE)
	scheduled_timers += start_timer_id

	SStgui.close_uis(src)
	return TRUE

/obj/machinery/dance_arcade/proc/preload_synced_audio(mob/living/dancer)
	if(!session_running || !selected_track)
		return
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/ch_music = music_channel
	var/ch_player = player_voice_channel
	var/ch_opp = opponent_voice_channel
	for(var/mob/listener as anything in GLOB.player_list)
		if(!listener.client || listener.z != T.z || get_dist(T, listener) > 8)
			continue
		if(listener != dancer && istype(listener.buckled, /obj/machinery/dance_pad))
			continue
		active_listeners |= listener
		var/rel_x = (listener == dancer) ? 0 : (T.x - listener.x)
		var/rel_y = (listener == dancer) ? 0 : (T.y - listener.y)
		if(selected_track.music_file)
			var/sound/S = sound(selected_track.music_file, repeat = FALSE, wait = FALSE, volume = 1, channel = ch_music)
			S.x = rel_x
			S.y = rel_y
			S.falloff = 4
			SEND_SOUND(listener, S)
		if(selected_track.player_voice_file)
			var/sound/S = sound(selected_track.player_voice_file, repeat = FALSE, wait = FALSE, volume = 1, channel = ch_player)
			S.x = rel_x
			S.y = rel_y
			S.falloff = 4
			SEND_SOUND(listener, S)
		if(selected_track.opponent_voice_file)
			var/sound/S = sound(selected_track.opponent_voice_file, repeat = FALSE, wait = FALSE, volume = 1, channel = ch_opp)
			S.x = rel_x
			S.y = rel_y
			S.falloff = 4
			SEND_SOUND(listener, S)

/obj/machinery/dance_arcade/proc/begin_synced_playback(mob/living/dancer)
	if(!session_running || !dancer || !selected_track)
		return
	is_audio_preloading = FALSE
	play_synced_audio(dancer)

/obj/machinery/dance_arcade/proc/tick_note_spawner()
	if(!session_running || !selected_track || track_start_time <= 0)
		return
	var/list/sequence = selected_track.note_sequence
	var/total_notes = length(sequence)
	if(next_note_index > total_notes)
		return

	var/elapsed_time = world.time - track_start_time
	while(next_note_index <= total_notes)
		var/list/note_entry = sequence[next_note_index]
		if(note_entry["delay"] > elapsed_time)
			break
		spawn_note_for_all(note_entry["dir"], note_entry["pitch"], note_entry["hold"], note_entry["hit_offset"])
		next_note_index += 1

	if(next_note_index <= total_notes)
		var/next_note = sequence[next_note_index]
		var/wait_time = max(world.tick_lag, next_note["delay"] - elapsed_time)
		var/timer_id = addtimer(CALLBACK(src, PROC_REF(tick_note_spawner)), wait_time, TIMER_STOPPABLE)
		scheduled_timers += timer_id

/obj/machinery/dance_arcade/proc/play_synced_audio(mob/living/dancer)
	if(!session_running || !selected_track)
		return
	active_listeners.Cut()
	sync_world_audio()

/obj/machinery/dance_arcade/proc/sync_world_audio()
	if(!session_running || !selected_track)
		return
	var/turf/T = get_turf(src)
	if(!T)
		return

	var/elapsed_sec = max(0, (world.time - track_start_time) / 10)
	var/list/current_viewers = list()
	var/is_muted = is_player_voice_muted()
	var/is_extreme = (selected_track.difficulty_label == "Экстрим")
	var/ch_music = music_channel
	var/ch_player = player_voice_channel
	var/ch_opp = opponent_voice_channel

	for(var/mob/listener as anything in GLOB.player_list)
		if(!listener.client || listener.z != T.z || get_dist(T, listener) > 8)
			continue
		var/is_my_dancer = (listener == linked_pad?.current_dancer)
		if(!is_my_dancer && istype(listener.buckled, /obj/machinery/dance_pad))
			continue

		current_viewers += listener
		var/rel_x = is_my_dancer ? 0 : (T.x - listener.x)
		var/rel_y = is_my_dancer ? 0 : (T.y - listener.y)
		var/rel_z = is_my_dancer ? 0 : (T.z - listener.z)

		var/is_new = !(listener in active_listeners)
		if(is_new)
			active_listeners += listener
			if(selected_track.music_file)
				var/sound/S = sound(selected_track.music_file, repeat = FALSE, wait = FALSE, volume = music_volume, channel = ch_music)
				S.offset = elapsed_sec
				S.x = rel_x
				S.y = rel_y
				S.z = rel_z
				S.falloff = 4
				SEND_SOUND(listener, S)
			if(selected_track.player_voice_file)
				var/sound/S = sound(selected_track.player_voice_file, repeat = FALSE, wait = FALSE, volume = is_muted ? 1 : music_volume, channel = ch_player)
				S.offset = elapsed_sec
				S.x = rel_x
				S.y = rel_y
				S.z = rel_z
				S.falloff = 4
				SEND_SOUND(listener, S)
			if(selected_track.opponent_voice_file)
				var/opp_vol = (is_extreme && is_muted) ? 1 : music_volume
				var/sound/S = sound(selected_track.opponent_voice_file, repeat = FALSE, wait = FALSE, volume = opp_vol, channel = ch_opp)
				S.offset = elapsed_sec
				S.x = rel_x
				S.y = rel_y
				S.z = rel_z
				S.falloff = 4
				SEND_SOUND(listener, S)
		else if(!is_my_dancer)
			for(var/ch in list(ch_music, ch_player, ch_opp))
				var/sound/S = sound(null, channel = ch)
				S.status = SOUND_UPDATE
				S.x = rel_x
				S.y = rel_y
				S.z = rel_z
				S.falloff = 4
				if(ch == ch_player)
					S.volume = is_muted ? 1 : music_volume
				else if(ch == ch_opp)
					S.volume = (is_extreme && is_muted) ? 1 : music_volume
				else
					S.volume = music_volume
				SEND_SOUND(listener, S)


	for(var/mob/old_listener as anything in active_listeners)
		if(!(old_listener in current_viewers) || QDELETED(old_listener))
			active_listeners -= old_listener
			if(old_listener?.client)
				for(var/ch in list(ch_music, ch_player, ch_opp))
					SEND_SOUND(old_listener, sound(null, channel = ch))

	audio_sync_timer = addtimer(CALLBACK(src, PROC_REF(sync_world_audio)), 2.5 SECONDS, TIMER_STOPPABLE)

/obj/machinery/dance_arcade/proc/is_player_voice_muted()
	var/list/session_data = active_sessions[linked_pad]
	return session_data ? session_data["voice_muted"] : FALSE

/obj/machinery/dance_arcade/proc/spawn_note_for_all(direction_key, custom_pitch = 1.0, custom_hold = 0, hit_offset = 0)
	if(!session_running || !selected_track)
		return

	var/hit_time = track_start_time + hit_offset
	var/remaining_travel = max(world.tick_lag, hit_time - world.time)
	var/spawn_base_y = reverse_scroll ? DANCE_REVERSE_SPAWN_PIXEL_Y : DANCE_SPAWN_PIXEL_Y
	var/target_base_y = reverse_scroll ? DANCE_REVERSE_RECEPTOR_PIXEL_Y : DANCE_RECEPTOR_PIXEL_Y

	for(var/obj/machinery/dance_pad/pad as anything in active_sessions)
		var/list/session_data = active_sessions[pad]
		var/list/lane_layout = session_data["layout"]
		var/lane_offset_x = lane_layout ? lane_layout["offset_x"] : 0
		var/lane_offset_y = lane_layout ? lane_layout["offset_y"] : 0
		var/lane_scale = lane_layout ? lane_layout["scale"] : 1.1

		var/obj/effect/dance_falling_note/note = new(pad, direction_key, spawn_base_y + lane_offset_y, hit_time, lane_offset_x, lane_scale, custom_pitch, custom_hold, reverse_scroll)
		note.alpha = 0
		pad.vis_contents += note
		session_data["active_notes"] += note

		var/fade_time = min(1.5, remaining_travel * 0.2)
		var/mid_y = spawn_base_y + lane_offset_y + ((target_base_y - spawn_base_y) * (fade_time / remaining_travel))
		animate(note, pixel_y = mid_y, alpha = 255, time = fade_time, easing = LINEAR_EASING)
		animate(pixel_y = target_base_y + lane_offset_y, time = max(world.tick_lag, remaining_travel - fade_time), easing = LINEAR_EASING)
		var/cleanup_timer = addtimer(CALLBACK(src, PROC_REF(cleanup_missed_note), pad, note), remaining_travel + DANCE_POOR_WINDOW + world.tick_lag, TIMER_STOPPABLE)
		scheduled_timers += cleanup_timer

/obj/machinery/dance_arcade/proc/adjust_player_health(obj/machinery/dance_pad/pad, delta)
	if(!session_running || !pad)
		return
	var/list/session_data = active_sessions[pad]
	if(!session_data)
		return

	var/current_health = isnull(session_data["health"]) ? 50 : session_data["health"]
	current_health = clamp(current_health + delta, 0, 100)
	session_data["health"] = current_health

	if(current_health <= 0)
		var/mob/living/dancer = session_data["dancer"]
		var/loser_name = session_data["player_name"] || (dancer ? dancer.name : "Игрок")
		if(dancer && sfx_volume > 0)
			SEND_SOUND(dancer, sound('sound/machines/buzz-sigh.ogg', repeat = FALSE, wait = FALSE, volume = sfx_volume, channel = miss_sfx_channel))
		audible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)]: [loser_name] сбивается с ритма и проваливает уровень!"))
		handle_emag_miss(pad, failed_song = TRUE)
		stop_current_session(interrupted = TRUE)

/obj/machinery/dance_arcade/proc/cleanup_missed_note(obj/machinery/dance_pad/pad, obj/effect/dance_falling_note/note)
	if(QDELETED(note) || note.was_hit)
		return
	var/list/session_data = active_sessions[pad]
	if(session_data)
		session_data["active_notes"] -= note
		session_data["combo"] = 0
		spawn_rating_popup(pad, "MISS!", "#FF3B3B", 0)
		play_note_sound(note.direction_key, is_hit = FALSE)
		if(prob(65))
			pad.trigger_stumble_prone()
		adjust_player_health(pad, -6)
		handle_emag_miss(pad)
	if(!QDELETED(pad))
		pad.vis_contents -= note
	qdel(note)

/obj/machinery/dance_arcade/proc/receive_pad_key_down(obj/machinery/dance_pad/pad, mob/living/dancer, direction_key)
	if(!session_running)
		return
	var/list/session_data = active_sessions[pad]
	if(!session_data || session_data["dancer"] != dancer)
		return

	if(direction_key in session_data["active_holds"])
		return

	var/list/receptors = session_data["receptors"]
	var/obj/effect/dance_receptor/pressed_receptor = receptors?[direction_key]

	var/obj/effect/dance_falling_note/best_note = null
	var/best_delta = INFINITY

	for(var/obj/effect/dance_falling_note/note as anything in session_data["active_notes"])
		if(note.was_hit || note.direction_key != direction_key)
			continue
		var/time_delta = abs(world.time - note.target_hit_time)
		if(time_delta <= DANCE_POOR_WINDOW && time_delta < best_delta)
			best_delta = time_delta
			best_note = note

	if(!best_note)
		session_data["combo"] = 0
		if(pressed_receptor)
			pressed_receptor.icon_state = "receptor_press_[direction_key]"
		play_note_sound(direction_key, is_hit = FALSE)
		adjust_player_health(pad, -3)
		return

	var/hit_pitch = best_note.note_pitch
	var/hit_hold = best_note.hold_duration
	best_note.was_hit = TRUE
	best_note.hit_delta = best_delta
	best_note.hold_end_time = world.time + hit_hold
	session_data["active_notes"] -= best_note

	if(hit_hold > 0)
		var/list/lane_layout = session_data["layout"]
		var/lane_offset_y = lane_layout ? lane_layout["offset_y"] : 0
		var/target_base_y = reverse_scroll ? DANCE_REVERSE_RECEPTOR_PIXEL_Y : DANCE_RECEPTOR_PIXEL_Y
		best_note.icon_state = ""
		animate(best_note)
		best_note.pixel_y = target_base_y + lane_offset_y
		if(best_note.hold_tail_effect)
			var/matrix/collapsed_tail = matrix()
			collapsed_tail.Scale(1, 0.01)
			animate(
				best_note.hold_tail_effect,
				transform = collapsed_tail,
				pixel_y = reverse_scroll ? -6 : 6,
				time = hit_hold,
				easing = LINEAR_EASING,
			)
		if(pressed_receptor)
			pressed_receptor.icon_state = "receptor_glow_[direction_key]"
		session_data["active_holds"][direction_key] = best_note
		var/hold_timer = addtimer(CALLBACK(src, PROC_REF(finish_hold_note), pad, best_note, direction_key, TRUE), hit_hold, TIMER_STOPPABLE)
		scheduled_timers += hold_timer
	else
		pad.vis_contents -= best_note
		qdel(best_note)
		apply_hit_rating(pad, pressed_receptor, direction_key, best_delta, is_hold = FALSE)

	play_note_sound(direction_key, is_hit = TRUE, custom_pitch = hit_pitch)

/obj/machinery/dance_arcade/proc/receive_pad_key_up(obj/machinery/dance_pad/pad, mob/living/dancer, direction_key)
	if(!session_running)
		return
	var/list/session_data = active_sessions[pad]
	if(!session_data || session_data["dancer"] != dancer)
		return

	var/obj/effect/dance_receptor/receptor = session_data["receptors"]?[direction_key]
	receptor?.reset_icon()

	if(direction_key in session_data["active_holds"])
		var/obj/effect/dance_falling_note/hold_note = session_data["active_holds"][direction_key]
		var/remaining = hold_note ? (hold_note.hold_end_time - world.time) : 0
		finish_hold_note(pad, hold_note, direction_key, completed = (remaining <= 1.8))

/obj/machinery/dance_arcade/proc/finish_hold_note(obj/machinery/dance_pad/pad, obj/effect/dance_falling_note/hold_note, direction_key, completed = FALSE)
	var/list/session_data = active_sessions[linked_pad]
	if(session_data && session_data["active_holds"][direction_key] == hold_note)
		session_data["active_holds"] -= direction_key
		var/obj/effect/dance_receptor/receptor = session_data["receptors"]?[direction_key]
		receptor?.reset_icon()
		if(completed)
			apply_hit_rating(pad, receptor, direction_key, hold_note.hit_delta, is_hold = TRUE)
		else
			session_data["combo"] = 0
			play_note_sound(direction_key, is_hit = FALSE)
			spawn_rating_popup(pad, "MISS!", "#FF3B3B", 0)
			adjust_player_health(pad, -4)
			handle_emag_miss(pad)
	if(!QDELETED(pad) && !QDELETED(hold_note))
		pad.vis_contents -= hold_note
	if(!QDELETED(hold_note))
		qdel(hold_note)

/obj/machinery/dance_arcade/proc/apply_hit_rating(obj/machinery/dance_pad/pad, obj/effect/dance_receptor/receptor, direction_key, delta, is_hold = FALSE)
	var/list/session_data = active_sessions[pad]
	if(!session_data)
		return
	var/hold_bonus = is_hold ? 15 : 0
	if(delta <= DANCE_SICK_WINDOW)
		receptor?.flash_splash()
		session_data["combo"] += 1
		session_data["score"] += 35 + hold_bonus + min(session_data["combo"] * 2, 40)
		spawn_rating_popup(pad, "SICK!", "#00FFFF", session_data["combo"])
		adjust_player_health(pad, 3)
		session_data["miss_streak"] = 0
	else if(delta <= DANCE_GOOD_WINDOW)
		receptor?.flash_hit()
		session_data["combo"] += 1
		session_data["score"] += 25 + hold_bonus + min(session_data["combo"], 25)
		spawn_rating_popup(pad, "GOOD!", "#4CFF4C", session_data["combo"])
		adjust_player_health(pad, 2)
		session_data["miss_streak"] = 0
	else if(delta <= DANCE_BAD_WINDOW)
		if(!is_hold && receptor)
			receptor.icon_state = "receptor_press_[direction_key]"
		session_data["combo"] += 1
		session_data["score"] += 12 + (is_hold ? 13 : 0)
		spawn_rating_popup(pad, "BAD", "#FFD700", session_data["combo"])
		adjust_player_health(pad, 1)
	else
		if(!is_hold && receptor)
			receptor.icon_state = "receptor_press_[direction_key]"
		session_data["combo"] = 0
		session_data["score"] += 5 + (is_hold ? 5 : 0)
		spawn_rating_popup(pad, "POOR", "#FF8C00", 0)
		adjust_player_health(pad, -2)
		handle_emag_miss(pad)

/obj/machinery/dance_arcade/proc/update_music_state(mob/living/dancer, combo_count = 0, is_ducked = FALSE)
	if(!dancer || !selected_track || music_volume <= 0)
		return
	var/list/session_data = active_sessions[linked_pad]
	if(!session_data)
		return

	var/currently_muted = session_data["voice_muted"]
	if(currently_muted == is_ducked)
		return

	session_data["voice_muted"] = is_ducked
	var/target_voice_vol = is_ducked ? 1 : music_volume
	var/is_extreme = (selected_track.difficulty_label == "Экстрим")
	var/turf/T = get_turf(src)
	var/ch_player = player_voice_channel
	var/ch_opp = opponent_voice_channel

	for(var/mob/listener as anything in active_listeners)
		if(!listener?.client)
			continue
		var/rel_x = (T && listener != linked_pad?.current_dancer) ? (T.x - listener.x) : 0
		var/rel_y = (T && listener != linked_pad?.current_dancer) ? (T.y - listener.y) : 0
		if(selected_track.player_voice_file)
			var/sound/player_sound = sound(null, channel = ch_player)
			player_sound.volume = target_voice_vol
			player_sound.x = rel_x
			player_sound.y = rel_y
			player_sound.falloff = 2
			player_sound.status = SOUND_UPDATE
			SEND_SOUND(listener, player_sound)
		if(selected_track.opponent_voice_file && is_extreme)
			var/sound/opponent_sound = sound(null, channel = ch_opp)
			opponent_sound.volume = target_voice_vol
			opponent_sound.x = rel_x
			opponent_sound.y = rel_y
			opponent_sound.falloff = 2
			opponent_sound.status = SOUND_UPDATE
			SEND_SOUND(listener, opponent_sound)

/obj/machinery/dance_arcade/proc/play_note_sound(direction_key, is_hit = TRUE, custom_pitch = 1.0)
	var/list/session_data = active_sessions[linked_pad]
	var/mob/living/dancer = session_data?["dancer"]
	var/current_combo = session_data ? session_data["combo"] : 0
	if(!is_hit)
		if(dancer && sfx_volume > 0 && world.time - last_miss_sound_time >= 0.25 SECONDS)
			last_miss_sound_time = world.time
			var/miss_sound = pick(
				'sound/dance_arcade/missnote1.ogg',
				'sound/dance_arcade/missnote2.ogg',
				'sound/dance_arcade/missnote3.ogg',
			)
			SEND_SOUND(dancer, sound(miss_sound, repeat = FALSE, wait = FALSE, volume = sfx_volume, channel = miss_sfx_channel))
		update_music_state(dancer, 0, is_ducked = TRUE)
		return

	if(dancer && sfx_volume > 0)
		var/hit_sound = pick(
			'sound/dance_arcade/hitNoteOpponent.ogg',
			'sound/dance_arcade/hitNotePlayer.ogg',
		)
		var/sound/hit_sfx = sound(hit_sound, repeat = FALSE, wait = FALSE, volume = max(1, round(sfx_volume / 6)), channel = hit_sfx_channel)
		hit_sfx.frequency = custom_pitch
		SEND_SOUND(dancer, hit_sfx)
	update_music_state(dancer, current_combo, is_ducked = FALSE)

/obj/machinery/dance_arcade/proc/spawn_rating_popup(obj/machinery/dance_pad/pad, rating_text, text_color, combo_count)
	var/list/session_data = active_sessions[pad]
	var/obj/effect/dance_rating_popup/popup = session_data?["popup"]
	popup?.show_rating(rating_text, text_color, combo_count)

/obj/machinery/dance_arcade/proc/finish_dance_session()
	if(!session_running)
		return

	var/completed_party_id = current_party_id
	var/finished_player_name = null
	var/finished_score = 0

	for(var/obj/machinery/dance_pad/pad as anything in active_sessions)
		var/list/session_data = active_sessions[pad]
		var/mob/living/dancer = session_data["dancer"]
		finished_player_name = session_data["player_name"]
		finished_score = session_data["score"]
		update_player_leaderboard(finished_player_name, selected_track.track_id, finished_score, dancer)
	if(finished_score > 0)
		var/tickets_won = max(2, round(finished_score / 400))
		if(selected_track?.difficulty_label == "Экстрим")
			tickets_won *= 2
		if(obj_flags & EMAGGED)
			tickets_won = round(tickets_won * 2.5)
		new /obj/item/stack/tickets(get_turf(src), tickets_won)
		audible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] выдает [tickets_won] призовых билетиков!"))

	playsound(src, 'sound/machines/chime.ogg', 40, TRUE)
	stop_current_session(interrupted = FALSE)

	if(completed_party_id && GLOB.dance_arcade_parties[completed_party_id] && finished_player_name)
		report_party_player_result(completed_party_id, finished_player_name, finished_score)
	else if(finished_player_name)
		audible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)]: Игрок [finished_player_name] завершает уровень \"[selected_track.track_name]\" со счётом [finished_score] очк[DECL_O_A_OV(finished_score)]!"))

/obj/machinery/dance_arcade/proc/report_party_player_result(party_id, player_name, score)
	var/list/party = GLOB.dance_arcade_parties[party_id]
	if(!party)
		return
	party["scores"][player_name] = score
	party["finished_count"] += 1
	check_party_completion(party_id)

/obj/machinery/dance_arcade/proc/check_party_completion(party_id)
	var/list/party = GLOB.dance_arcade_parties[party_id]
	if(!party || party["finished_count"] < party["expected_count"])
		return

	var/list/scores_map = party["scores"]
	var/highest_score = -1
	for(var/name_key in scores_map)
		if(scores_map[name_key] > highest_score)
			highest_score = scores_map[name_key]

	var/list/winners = list()
	for(var/name_key in scores_map)
		if(scores_map[name_key] == highest_score)
			winners += name_key

	var/result_announcement = ""
	if(length(winners) > 1)
		result_announcement = "Матч в пати завершён ничьей! Победители: [english_list(winners)] со счётом [highest_score] очк[DECL_O_A_OV(highest_score)]!"
	else if(length(winners) == 1)
		result_announcement = "Матч в пати завершён! Победитель: [winners[1]] со счётом [highest_score] очк[DECL_O_A_OV(highest_score)]!"

	if(result_announcement)
		for(var/obj/machinery/dance_arcade/machine as anything in GLOB.dance_arcade_machines)
			if(!QDELETED(machine) && (machine.active_profile_name in scores_map))
				machine.audible_message(span_boldnotice("[DECLENT_RU_CAP(machine, NOMINATIVE)]: [result_announcement]"))

/obj/machinery/dance_arcade/proc/update_player_leaderboard(player_name, track_id, new_score, mob/living/dancer = null)
	var/list/player_record = GLOB.dance_arcade_registered_players[player_name]
	if(!player_record)
		return

	var/list/track_scores = player_record["track_scores"]
	if(new_score > track_scores[track_id])
		track_scores[track_id] = new_score

	player_record["total_score"] = values_sum(track_scores)

	if(!dancer?.client || new_score <= 0)
		return

	var/list/required_songs = list()
	var/list/cleared_any_songs = list()
	var/list/cleared_extreme_songs = list()

	for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
		if(!track.track_name)
			continue
		required_songs[track.track_name] = TRUE
		if(track_scores[track.track_id] > 0)
			cleared_any_songs[track.track_name] = TRUE
			if(track.difficulty_label == "Экстрим")
				cleared_extreme_songs[track.track_name] = TRUE

	if(length(required_songs) > 0)
		if(length(cleared_any_songs) >= length(required_songs))
			dancer.client.give_award(/datum/award/achievement/misc/dance_arcade_clear, dancer)
		if(length(cleared_extreme_songs) >= length(required_songs))
			dancer.client.give_award(/datum/award/achievement/misc/dance_arcade_extreme, dancer)

/obj/machinery/dance_arcade/proc/stop_current_session(interrupted = FALSE)
	session_running = FALSE
	is_audio_preloading = FALSE
	track_start_time = 0
	next_note_index = 1
	if(audio_sync_timer)
		deltimer(audio_sync_timer)
		audio_sync_timer = null
	for(var/timer_id in scheduled_timers)
		deltimer(timer_id)
	scheduled_timers.Cut()

	var/ch_music = music_channel
	var/ch_player = player_voice_channel
	var/ch_opp = opponent_voice_channel

	var/list/aborted_players = list()
	for(var/obj/machinery/dance_pad/pad as anything in active_sessions)
		var/list/session_data = active_sessions[pad]
		if(session_data["player_name"])
			aborted_players |= session_data["player_name"]
		var/mob/living/dancer = session_data["dancer"]
		if(dancer)
			for(var/ch in list(ch_music, ch_player, ch_opp))
				SEND_SOUND(dancer, sound(null, channel = ch))
			SEND_SOUND(dancer, sound(null, channel = miss_sfx_channel))
			SEND_SOUND(dancer, sound(null, channel = hit_sfx_channel))
		pad.release_dancer(step_off_pad = FALSE)
		var/obj/effect/dance_rating_popup/popup = session_data["popup"]
		if(popup)
			pad.vis_contents -= popup
			qdel(popup)
		var/list/receptors = session_data["receptors"]
		for(var/dir_key in receptors)
			var/obj/effect/dance_receptor/receptor = receptors[dir_key]
			if(receptor)
				pad.vis_contents -= receptor
				qdel(receptor)
		for(var/obj/effect/dance_falling_note/note as anything in session_data["active_notes"])
			pad.vis_contents -= note
			qdel(note)
		for(var/hold_dir in session_data["active_holds"])
			var/obj/effect/dance_falling_note/hold_note = session_data["active_holds"][hold_dir]
			if(!QDELETED(hold_note))
				pad.vis_contents -= hold_note
				qdel(hold_note)

	var/interrupted_party_id = current_party_id
	var/list/cleanup_targets = active_listeners.Copy()
	for(var/mob/nearby_mob in view(14, src))
		if(nearby_mob.client)
			cleanup_targets |= nearby_mob

	for(var/mob/listener as anything in cleanup_targets)
		if(listener?.client)
			for(var/ch in list(ch_music, ch_player, ch_opp))
				SEND_SOUND(listener, sound(null, channel = ch))
	active_listeners.Cut()
	active_sessions.Cut()
	current_party_id = null
	use_power = IDLE_POWER_USE
	update_icon(UPDATE_ICON_STATE)
	update_all_arcade_uis()

	if(interrupted && interrupted_party_id && GLOB.dance_arcade_parties[interrupted_party_id])
		var/list/party = GLOB.dance_arcade_parties[interrupted_party_id]
		var/list/scores_map = party["scores"]
		if(scores_map)
			for(var/aborted_name in aborted_players)
				scores_map -= aborted_name
		party["expected_count"] = max(0, party["expected_count"] - 1)
		if(party["expected_count"] <= 0)
			GLOB.dance_arcade_parties -= interrupted_party_id
		else if(party["finished_count"] >= party["expected_count"])
			check_party_completion(interrupted_party_id)

/obj/machinery/dance_arcade/screwdriver_act(mob/living/user, obj/item/tool)
	if(session_running)
		to_chat(user, span_warning("Нельзя открыть техническую панель во время работы автомата!"))
		return TRUE
	if(default_deconstruction_screwdriver(user, "arcade_open", "arcade_idle", tool))
		update_icon(UPDATE_ICON_STATE)
		return TRUE
	return ..()

/obj/machinery/dance_arcade/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(!tool.use_tool(src, user, 0))
		return
	default_deconstruction_crowbar(user, tool)

/obj/machinery/dance_arcade/power_change(forced = FALSE)
	. = ..()
	if(session_running && (stat & (NOPOWER | BROKEN)))
		audible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] с треском гаснет, прерывая танцевальную сессию!"))
		stop_current_session(interrupted = TRUE)
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_arcade/obj_break(damage_flag)
	. = ..()
	if(session_running)
		audible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] искрит и выходит из строя!"))
		stop_current_session(interrupted = TRUE)
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/dance_arcade/ex_act(severity, target)
	if(session_running)
		stop_current_session(interrupted = TRUE)
	return ..()

/obj/machinery/dance_arcade/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(obj_flags & EMAGGED)
		return
	var/emag_chance = (severity == EMP_HEAVY) ? 50 : 25
	if(prob(emag_chance))
		emag_act(null)

/obj/machinery/dance_arcade/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	obj_flags |= EMAGGED
	do_sparks(3, TRUE, src)
	update_icon(UPDATE_ICON_STATE)
	linked_pad?.update_icon(UPDATE_ICON_STATE)
	if(user)
		to_chat(user, span_warning("Вы закоротили предохранители приводов в [declent_ru(PREPOSITIONAL)]. Теперь промахи будут стоить игроку конечностей!"))
	escalate_emag_track(restart_if_active = TRUE)
	update_all_arcade_uis()
	return TRUE

/obj/machinery/dance_arcade/proc/escalate_emag_track(restart_if_active = FALSE)
	if(!(obj_flags & EMAGGED) || !selected_track)
		return
	var/target_diff = null
	if(selected_track.difficulty_label in list("Легкий", "Средний"))
		target_diff = "Сложный"
	else if(restart_if_active && selected_track.difficulty_label == "Сложный")
		target_diff = "Экстрим"

	if(target_diff)
		for(var/datum/dance_track/track as anything in GLOB.dance_arcade_tracks)
			if(track.track_name == selected_track.track_name && track.difficulty_label == target_diff)
				selected_track = track
				break

	if(restart_if_active && session_running)
		var/mob/living/victim = linked_pad?.current_dancer
		var/victim_profile = linked_pad ? active_sessions[linked_pad]?["player_name"] : active_profile_name
		var/saved_party_id = current_party_id
		audible_message(span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] перегружается красным свечением и перезапускает уровень на сложности \"[selected_track.difficulty_label]\"!"))
		stop_current_session(interrupted = TRUE)
		if(victim && !QDELETED(victim))
			addtimer(CALLBACK(src, PROC_REF(start_single_machine_session), victim, victim_profile, selected_track.track_id, saved_party_id), 0.2 SECONDS, TIMER_STOPPABLE)

/obj/machinery/dance_arcade/proc/handle_emag_miss(obj/machinery/dance_pad/pad, failed_song = FALSE)
	if(!(obj_flags & EMAGGED) || !pad)
		return
	var/list/session_data = active_sessions[pad]
	if(!session_data)
		return
	var/mob/living/carbon/human/victim = session_data["dancer"]
	if(!ishuman(victim) || QDELETED(victim))
		return

	if(failed_song)
		var/obj/item/organ/external/head = victim.get_bodypart(BODY_ZONE_HEAD)
		if(head)
			animate(victim)
			victim.transform = matrix()
			visible_message(span_userdanger("Лазерный барьер [declent_ru(GENITIVE)] с ревом сносит голову [victim]!"))
			head.cannot_amputate = FALSE
			head.droplimb(FALSE, FALSE, TRUE)
			if(victim.body_position == LYING_DOWN)
				victim.transform = turn(matrix(), victim.lying_angle || 90)
		return

	if(world.time < (session_data["next_emag_cut"] || 0))
		return

	session_data["miss_streak"] = (session_data["miss_streak"] || 0) + 1
	var/streak = session_data["miss_streak"]

	var/target_zone = null
	switch(streak)
		if(2)
			target_zone = BODY_ZONE_PRECISE_L_HAND
		if(3)
			target_zone = BODY_ZONE_PRECISE_R_HAND
		if(4)
			target_zone = BODY_ZONE_PRECISE_L_FOOT
		if(5)
			target_zone = BODY_ZONE_PRECISE_R_FOOT
		if(6)
			target_zone = BODY_ZONE_L_ARM
		if(7)
			target_zone = BODY_ZONE_R_ARM
		if(8)
			target_zone = BODY_ZONE_L_LEG
		if(9)
			target_zone = BODY_ZONE_R_LEG

	if(target_zone)
		var/obj/item/organ/external/limb = victim.get_bodypart(target_zone)
		if(limb)
			session_data["next_emag_cut"] = world.time + 1.5 SECONDS
			animate(victim)
			victim.transform = matrix()
			visible_message(span_userdanger("Скрытые лезвия [declent_ru(GENITIVE)] отсекают [limb.declent_ru_base(ACCUSATIVE)] [victim] за сбой ритма!"))
			limb.droplimb()
			if(victim.body_position == LYING_DOWN)
				victim.transform = turn(matrix(), victim.lying_angle || 90)

/obj/machinery/dance_arcade/update_icon_state()
	if(stat & BROKEN)
		icon_state = "arcade_broken"
		return
	if(stat & NOPOWER)
		icon_state = "arcade_off"
		return
	if(panel_open)
		icon_state = "arcade_open"
		return
	if(session_running)
		icon_state = "arcade_active"
		return
	icon_state = (obj_flags & EMAGGED) ? "arcade_idle_emag" : "arcade_idle"

#undef DANCE_MAX_LINK_DISTANCE
#undef DANCE_MAX_PARTY_SIZE
#undef DANCE_SPAWN_PIXEL_Y
#undef DANCE_RECEPTOR_PIXEL_Y
#undef DANCE_REVERSE_RECEPTOR_PIXEL_Y
#undef DANCE_REVERSE_SPAWN_PIXEL_Y
#undef DANCE_SICK_WINDOW
#undef DANCE_GOOD_WINDOW
#undef DANCE_BAD_WINDOW
#undef DANCE_POOR_WINDOW
