/// The window is never recorded: it shows account data, tokens or messages between staff and players
#define REPLAY_WINDOWS_NEVER 1
/// The window is recorded, also when an admin's tool opened it
#define REPLAY_WINDOWS_ALWAYS 2
/// The window is recorded unless its viewer is staff: staff tools use it too, and then it can show account data
#define REPLAY_WINDOWS_NOT_FOR_STAFF 3
/// The most windows sent again in one tick
#define REPLAY_WINDOWS_PER_TICK 8
/// The length of texts sent again after which the other windows wait for the next tick
#define REPLAY_WINDOW_TEXT_PER_TICK (64 * 1024)
/// The most HTML windows kept for one client: a viewer can close one in a way the game never hears of
#define REPLAY_BROWSERS_KEPT 32
/// The key of the whole data in a window's kept texts of data, where a partial update has its joined keys
#define REPLAY_WHOLE_DATA "whole data"
/// The window id and the interface name of the MC tab
#define REPLAY_MC_WINDOW "mc"
/// The window id and the interface name of the status tab
#define REPLAY_STATUS_WINDOW "status"
/// The window id and the interface name of the list of ranks
#define REPLAY_RANKS_WINDOW "ranks"
/// The pattern of a tag after its name, with any `>` in its quoted values and any `<` that opens no tag. It takes a tag that never closes too: a pattern that can't fail never searches a text twice
#define REPLAY_REST_OF_TAG @{"[^<>=]*(?:(?:=[ \t\r\n]*(?:"[^"]*"|'[^']*')?|<(?![a-z/!]))[^<>=]*)*>?"}

/**
 * Returns whether a window may be recorded. Recorded windows are only for staff, so the rules keep out what not even all staff may see.
 *
 * `tools/ci/check_recorded_windows.py` fails when a window of an admin tool has no rule here.
 *
 * Arguments:
 * * name - the interface of a TGUI window, or the window id of an HTML window
 * * admin_tool - whether the window is known to need admin rights. Without a rule such a window is not recorded
 * * staff_viewer - whether the viewer is staff
 */
/datum/controller/subsystem/replays/proc/is_recorded_window(name, admin_tool, staff_viewer)
	var/static/list/rules = list(
		// TGUI interfaces
		"Achievements" = REPLAY_WINDOWS_NEVER,
		"AchievementsAdminPanel" = REPLAY_WINDOWS_NEVER,
		"AdminAntagMenu" = REPLAY_WINDOWS_NEVER,
		"AdminGeoIP" = REPLAY_WINDOWS_NEVER,
		"AdminVerbPanel" = REPLAY_WINDOWS_NEVER,
		"CircuitAdminPanel" = REPLAY_WINDOWS_NEVER,
		"DeathmatchLobby" = REPLAY_WINDOWS_NEVER,
		"DeathmatchPanel" = REPLAY_WINDOWS_NEVER,
		"DropLightningBolt" = REPLAY_WINDOWS_NEVER,
		"PaintingAdminPanel" = REPLAY_WINDOWS_NEVER,
		"PermissionsEdit" = REPLAY_WINDOWS_NEVER,
		"PlayerPanel" = REPLAY_WINDOWS_NEVER,
		"PollListPanel" = REPLAY_WINDOWS_NEVER,
		"PollManagement" = REPLAY_WINDOWS_NEVER,
		"PollOptionPanel" = REPLAY_WINDOWS_NEVER,
		"RequestManager" = REPLAY_WINDOWS_NEVER,
		"VethPlayerPanel" = REPLAY_WINDOWS_NEVER,
		"VotePanel" = REPLAY_WINDOWS_NEVER,
		"AlertModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"CheckboxListInputModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"ColorPickerModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"KeyComboModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"ListInputWindow" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"Newscaster" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"NumberInputModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"RankedListInputModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"RequestInputModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"TextInputModal" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"AbandonedCrate" = REPLAY_WINDOWS_ALWAYS,
		"AppearanceChanger" = REPLAY_WINDOWS_ALWAYS,
		"AppearanceDebug" = REPLAY_WINDOWS_ALWAYS,
		"AtmosBuildMode" = REPLAY_WINDOWS_ALWAYS,
		"BeakerPanel" = REPLAY_WINDOWS_ALWAYS,
		"BorgPanel" = REPLAY_WINDOWS_ALWAYS,
		"CentcomPodLauncher" = REPLAY_WINDOWS_ALWAYS,
		"Chameleon" = REPLAY_WINDOWS_ALWAYS,
		"ColorMatrixEditor" = REPLAY_WINDOWS_ALWAYS,
		"CommandReport" = REPLAY_WINDOWS_ALWAYS,
		"CommunicationsComputer" = REPLAY_WINDOWS_ALWAYS,
		"ControllerOverview" = REPLAY_WINDOWS_ALWAYS,
		"CustomOutfit" = REPLAY_WINDOWS_ALWAYS,
		"CustomOutfitID" = REPLAY_WINDOWS_ALWAYS,
		"CustomOutfitMod" = REPLAY_WINDOWS_ALWAYS,
		"ERTManager" = REPLAY_WINDOWS_ALWAYS,
		"EventLogger" = REPLAY_WINDOWS_ALWAYS,
		"FaxMachine" = REPLAY_WINDOWS_ALWAYS,
		"Filterrific" = REPLAY_WINDOWS_ALWAYS,
		"GhostHudPanel" = REPLAY_WINDOWS_ALWAYS,
		"GreyscaleModifyMenu" = REPLAY_WINDOWS_ALWAYS,
		"IntegratedCircuit" = REPLAY_WINDOWS_ALWAYS,
		"KeycardAuth" = REPLAY_WINDOWS_ALWAYS,
		"LawManager" = REPLAY_WINDOWS_ALWAYS,
		"MatrixMathTester" = REPLAY_WINDOWS_ALWAYS,
		"MCDependencyDebug" = REPLAY_WINDOWS_ALWAYS,
		"NuclearBomb" = REPLAY_WINDOWS_ALWAYS,
		"ParticleEdit" = REPLAY_WINDOWS_ALWAYS,
		"PlaneMasterDebug" = REPLAY_WINDOWS_ALWAYS,
		"ReagentsEditor" = REPLAY_WINDOWS_ALWAYS,
		"RndConsole" = REPLAY_WINDOWS_ALWAYS,
		"ShuttleManipulator" = REPLAY_WINDOWS_ALWAYS,
		"SmiteMenu" = REPLAY_WINDOWS_ALWAYS,
		"SpawnPanel" = REPLAY_WINDOWS_ALWAYS,
		"SpawnSearch" = REPLAY_WINDOWS_ALWAYS,
		"StationTraitsPanel" = REPLAY_WINDOWS_ALWAYS,
		"SyndicateComputerSimple" = REPLAY_WINDOWS_ALWAYS,
		"SyndieCargoConsole" = REPLAY_WINDOWS_ALWAYS,
		// HTML windows
		ADMINHELP_SYSTEM_NAME = REPLAY_WINDOWS_NEVER,
		MENTORHELP_SYSTEM_NAME = REPLAY_WINDOWS_NEVER,
		"admin_log" = REPLAY_WINDOWS_NEVER,
		"admin_view_book" = REPLAY_WINDOWS_NEVER,
		"admin_view_flagged_books" = REPLAY_WINDOWS_NEVER,
		"adminplayeropts" = REPLAY_WINDOWS_NEVER,
		"airreport" = REPLAY_WINDOWS_NEVER,
		"asay" = REPLAY_WINDOWS_NEVER,
		"atvis" = REPLAY_WINDOWS_NEVER,
		"ban_panel" = REPLAY_WINDOWS_NEVER,
		"c_mode" = REPLAY_WINDOWS_NEVER,
		"capturekeypress" = REPLAY_WINDOWS_NEVER,
		"change_weights" = REPLAY_WINDOWS_NEVER,
		"dellog" = REPLAY_WINDOWS_NEVER,
		"devsay" = REPLAY_WINDOWS_NEVER,
		"disabil" = REPLAY_WINDOWS_NEVER,
		"DNA" = REPLAY_WINDOWS_NEVER,
		"dressup" = REPLAY_WINDOWS_NEVER,
		"editrights" = REPLAY_WINDOWS_NEVER,
		"emitter" = REPLAY_WINDOWS_NEVER,
		"error_viewer" = REPLAY_WINDOWS_NEVER,
		"event_manager" = REPLAY_WINDOWS_NEVER,
		"f_secret" = REPLAY_WINDOWS_NEVER,
		"fax_panel" = REPLAY_WINDOWS_NEVER,
		"fingerprints" = REPLAY_WINDOWS_NEVER,
		"game_panel" = REPLAY_WINDOWS_NEVER,
		"goals" = REPLAY_WINDOWS_NEVER,
		"initdebug" = REPLAY_WINDOWS_NEVER,
		"jobban" = REPLAY_WINDOWS_NEVER,
		"jobban2" = REPLAY_WINDOWS_NEVER,
		"jobdebug" = REPLAY_WINDOWS_NEVER,
		"lastsignalers" = REPLAY_WINDOWS_NEVER,
		"lawchanges" = REPLAY_WINDOWS_NEVER,
		"Log Viewer" = REPLAY_WINDOWS_NEVER,
		"memoeditlist" = REPLAY_WINDOWS_NEVER,
		"mob_occupation" = REPLAY_WINDOWS_NEVER,
		"msay" = REPLAY_WINDOWS_NEVER,
		"oneclickantag" = REPLAY_WINDOWS_NEVER,
		"outfitmanager" = REPLAY_WINDOWS_NEVER,
		"player_age_check" = REPLAY_WINDOWS_NEVER,
		"player_playtime_check" = REPLAY_WINDOWS_NEVER,
		"player_ssd_afk_check" = REPLAY_WINDOWS_NEVER,
		"playerpoll" = REPLAY_WINDOWS_NEVER,
		"playerpolllist" = REPLAY_WINDOWS_NEVER,
		"pms_window" = REPLAY_WINDOWS_NEVER,
		"preferences" = REPLAY_WINDOWS_NEVER,
		"radioreport" = REPLAY_WINDOWS_NEVER,
		"records" = REPLAY_WINDOWS_NEVER,
		"robotdebug" = REPLAY_WINDOWS_NEVER,
		"roundstatus" = REPLAY_WINDOWS_NEVER,
		"saves" = REPLAY_WINDOWS_NEVER,
		"secrets" = REPLAY_WINDOWS_NEVER,
		"secstatus" = REPLAY_WINDOWS_NEVER,
		"show_details" = REPLAY_WINDOWS_NEVER,
		"show_dna" = REPLAY_WINDOWS_NEVER,
		"show_notes" = REPLAY_WINDOWS_NEVER,
		"simpledellog" = REPLAY_WINDOWS_NEVER,
		"stickybans" = REPLAY_WINDOWS_NEVER,
		"tag" = REPLAY_WINDOWS_NEVER,
		"teams" = REPLAY_WINDOWS_NEVER,
		"testareas" = REPLAY_WINDOWS_NEVER,
		"timerdebug" = REPLAY_WINDOWS_NEVER,
		"timerlog" = REPLAY_WINDOWS_NEVER,
		"uidlog" = REPLAY_WINDOWS_NEVER,
		"unbanp" = REPLAY_WINDOWS_NEVER,
		"watchedits" = REPLAY_WINDOWS_NEVER,
		"watchwin" = REPLAY_WINDOWS_NEVER,
		"ai_slipper" = REPLAY_WINDOWS_ALWAYS,
		"aialerts" = REPLAY_WINDOWS_ALWAYS,
		"announce_help" = REPLAY_WINDOWS_ALWAYS,
		"anomalyscanner" = REPLAY_WINDOWS_ALWAYS,
		"arcade" = REPLAY_WINDOWS_ALWAYS,
		"blueprints" = REPLAY_WINDOWS_ALWAYS,
		"book" = REPLAY_WINDOWS_ALWAYS,
		"bottler" = REPLAY_WINDOWS_ALWAYS,
		"ccmsg" = REPLAY_WINDOWS_ALWAYS,
		"checklanguage" = REPLAY_WINDOWS_ALWAYS,
		"Claw Game" = REPLAY_WINDOWS_ALWAYS,
		"clipboard" = REPLAY_WINDOWS_ALWAYS,
		"computer" = REPLAY_WINDOWS_ALWAYS,
		"console_stacking_machine" = REPLAY_WINDOWS_ALWAYS,
		"crayon" = REPLAY_WINDOWS_ALWAYS,
		"dartgun" = REPLAY_WINDOWS_ALWAYS,
		"engicart" = REPLAY_WINDOWS_ALWAYS,
		"experiment" = REPLAY_WINDOWS_ALWAYS,
		"filingcabinet" = REPLAY_WINDOWS_ALWAYS,
		"findPai" = REPLAY_WINDOWS_ALWAYS,
		"folder" = REPLAY_WINDOWS_ALWAYS,
		"holodeck_computer" = REPLAY_WINDOWS_ALWAYS,
		"holopad" = REPLAY_WINDOWS_ALWAYS,
		"honkputer" = REPLAY_WINDOWS_ALWAYS,
		"hscan" = REPLAY_WINDOWS_ALWAYS,
		"idcard" = REPLAY_WINDOWS_ALWAYS,
		"implant" = REPLAY_WINDOWS_ALWAYS,
		"infra" = REPLAY_WINDOWS_ALWAYS,
		"juicer" = REPLAY_WINDOWS_ALWAYS,
		"latechoices" = REPLAY_WINDOWS_ALWAYS,
		"library" = REPLAY_WINDOWS_NOT_FOR_STAFF,
		"libraryscanner" = REPLAY_WINDOWS_ALWAYS,
		"log" = REPLAY_WINDOWS_ALWAYS,
		"magnet" = REPLAY_WINDOWS_ALWAYS,
		"manifest" = REPLAY_WINDOWS_ALWAYS,
		"memory" = REPLAY_WINDOWS_ALWAYS,
		"merch" = REPLAY_WINDOWS_ALWAYS,
		"message" = REPLAY_WINDOWS_ALWAYS,
		"modpicker" = REPLAY_WINDOWS_ALWAYS,
		"navbeacon" = REPLAY_WINDOWS_ALWAYS,
		"noticeboard" = REPLAY_WINDOWS_ALWAYS,
		"orebox" = REPLAY_WINDOWS_ALWAYS,
		"paicard" = REPLAY_WINDOWS_ALWAYS,
		"paiRecruit" = REPLAY_WINDOWS_ALWAYS,
		"paper_help" = REPLAY_WINDOWS_ALWAYS,
		"pipedispenser" = REPLAY_WINDOWS_ALWAYS,
		"pod_computer" = REPLAY_WINDOWS_ALWAYS,
		"privacy_consent" = REPLAY_WINDOWS_ALWAYS,
		"prize_counter" = REPLAY_WINDOWS_ALWAYS,
		"processing" = REPLAY_WINDOWS_ALWAYS,
		"prox" = REPLAY_WINDOWS_ALWAYS,
		"radio" = REPLAY_WINDOWS_ALWAYS,
		"radlaser" = REPLAY_WINDOWS_ALWAYS,
		"reagentgrinder" = REPLAY_WINDOWS_ALWAYS,
		"robotalerts" = REPLAY_WINDOWS_ALWAYS,
		"robotmod" = REPLAY_WINDOWS_ALWAYS,
		"roundstats" = REPLAY_WINDOWS_NEVER,
		"save_nttc" = REPLAY_WINDOWS_ALWAYS,
		"scroll" = REPLAY_WINDOWS_ALWAYS,
		"show_paper" = REPLAY_WINDOWS_ALWAYS,
		"spaceheater" = REPLAY_WINDOWS_ALWAYS,
		"SpessChess" = REPLAY_WINDOWS_ALWAYS,
		"syndbeacon" = REPLAY_WINDOWS_ALWAYS,
		"telesci" = REPLAY_WINDOWS_ALWAYS,
		"tempgun" = REPLAY_WINDOWS_ALWAYS,
		"timer" = REPLAY_WINDOWS_ALWAYS,
		"warning_popup" = REPLAY_WINDOWS_ALWAYS,
	)
	var/static/list/prefix_rules = list(
		ADMINHELP_SYSTEM_NAME = REPLAY_WINDOWS_NEVER,
		MENTORHELP_SYSTEM_NAME = REPLAY_WINDOWS_NEVER,
		"ccbdblookup-" = REPLAY_WINDOWS_NEVER,
		"edit_memory" = REPLAY_WINDOWS_NEVER,
		"investigate" = REPLAY_WINDOWS_NEVER,
		"playerplaytime" = REPLAY_WINDOWS_NEVER,
		"redirect_" = REPLAY_WINDOWS_NEVER,
		"related_" = REPLAY_WINDOWS_NEVER,
		"SDQL-result-" = REPLAY_WINDOWS_NEVER,
		"stats" = REPLAY_WINDOWS_NEVER,
		"viewfile." = REPLAY_WINDOWS_NEVER,
		"Paper" = REPLAY_WINDOWS_ALWAYS,
		"Photo" = REPLAY_WINDOWS_ALWAYS,
		"viewBorer" = REPLAY_WINDOWS_ALWAYS,
	)
	var/rule = rules[name]
	if(!rule)
		for(var/prefix, prefix_rule in prefix_rules)
			if(findtextEx(name, prefix) == 1)
				rule = prefix_rule
				break
	switch(rule)
		if(REPLAY_WINDOWS_NEVER)
			return FALSE
		if(REPLAY_WINDOWS_ALWAYS)
			return TRUE
		if(REPLAY_WINDOWS_NOT_FOR_STAFF)
			return !staff_viewer
	return !admin_tool

/// Records that a TGUI window opened, unless a rule keeps it out. Comes before the window's assets and data.
/datum/controller/subsystem/replays/proc/record_tgui_open(datum/tgui/ui)
	var/datum/tgui_window/window = ui.window
	if(!window?.client)
		return
	if(window.recorded_parts)
		record_tgui_end(window, REPLAY_WINDOW_CLOSED)
	var/admin_tool = istype(ui.state, /datum/ui_state/admin_state)
	if(!is_recorded_window(ui.interface, admin_tool, !!window.client.holder))
		return
	window.recorded_parts = list()
	window.recorded_for_players_only = !is_recorded_window(ui.interface, admin_tool, TRUE)
	send_tgui_open(window, ui)

/// Tells the library that a TGUI window is open. It has no data then. The theme is chosen by the interface, so the server doesn't know it.
/datum/controller/subsystem/replays/proc/send_tgui_open(datum/tgui_window/window, datum/tgui/ui)
	PRIVATE_PROC(TRUE)
	var/list/size = ui.window_size
	library?.add_window(window.client, window.id, REPLAY_WINDOW_OPEN, ui.interface, length(size) == 2 ? "[size[1]]x[size[2]]" : null, null)

/**
 * Records an update of an open TGUI window: each part whose text changed, without the viewer's account data and the window's secret.
 * Encodes each part once and puts the texts together, so the client gets the bytes `TGUI_CREATE_MESSAGE()` makes of the payload.
 *
 * Returns the message for the client, or null when the window is no longer recorded, as its viewer became staff.
 *
 * Arguments:
 * * window - the window
 * * list/payload - what `/datum/tgui/proc/get_payload()` returned
 * * is_partial - whether the data has only some keys, which the client lays over the data it has
 */
/datum/controller/subsystem/replays/proc/record_tgui_update(datum/tgui_window/window, list/payload, is_partial = FALSE)
	if(window.recorded_for_players_only && window.client.holder)
		record_tgui_end(window, REPLAY_WINDOW_CLOSED)
		return
	// Joined once at the end: each text made on the way would be one more copy of a message that can have tens of kilobytes
	var/list/pieces = list()
	for(var/key, value in payload)
		var/text = json_encode(value)
		pieces += length(pieces) ? ",\"[key]\":" : "{\"[key]\":"
		pieces += text
		var/part
		switch(key)
			if("config")
				part = "config"
				text = json_encode(cut_config_secrets(value, window.client))
			if("data")
				part = "data"
				var/kept = cut_typed_texts(value)
				if(kept != value)
					text = json_encode(kept)
			if("static_data")
				part = "static"
			if("shared")
				part = "shared"
				var/kept = cut_typed_texts(value)
				if(kept != value)
					text = json_encode(kept)
		if(!part)
			continue
		if(part == "data")
			// The client lays whole data over what it has too, so a key that only a partial update sent stays
			var/list/data_texts = window.recorded_parts[part]
			if(!data_texts)
				data_texts = list()
				window.recorded_parts[part] = data_texts
			var/keys = is_partial ? jointext(value, ",") : REPLAY_WHOLE_DATA
			if(data_texts[keys] == text && data_texts[length(data_texts)] == keys)
				continue
			data_texts -= keys
			data_texts[keys] = text
		else if(window.recorded_parts[part] == text)
			continue
		else
			window.recorded_parts[part] = text
		library?.add_window(window.client, window.id, REPLAY_WINDOW_DATA, part, text, null)
	pieces += "}"
	return TGUI_CREATE_MESSAGE_FROM_JSON("update", pieces.Join())

/// Returns a copy of a TGUI window's config without the viewer's address, computer id and ckey and without the window's secret.
/datum/controller/subsystem/replays/proc/cut_config_secrets(list/config, client/viewer)
	. = config.Copy()
	. -= list("client", "secret")
	// In the lobby a player's mob is named after the account
	var/list/user = config["user"]
	if(user && (ckey(user["name"]) in list(viewer.ckey, get_recorded_ckey(viewer))))
		user = user.Copy()
		user["name"] = ""
		.["user"] = user

/// Returns a TGUI window's data or shared states without the texts players type into its search fields: a copy, or the same list if it has none.
/datum/controller/subsystem/replays/proc/cut_typed_texts(list/values)
	. = values
	if(!islist(values))
		return
	for(var/key, value in values)
		if(!istext(value) || !findtext(key, "search") || findtext(key, "research"))
			continue
		if(. == values)
			. = values.Copy()
		. -= key

/// Records the text that was sent with a box for requests, as `entry` of its data. The box still has to be open. Ends the record of a box that is recorded for players only when its player has joined the staff.
/datum/controller/subsystem/replays/proc/record_request(datum/tgui_input_text/request/box, text)
	for(var/datum/tgui/ui as anything in box.open_uis)
		if(!ui.window?.recorded_parts)
			continue
		// The player may have joined the staff since the last update
		if(ui.window.recorded_for_players_only && ui.window.client.holder)
			record_tgui_end(ui.window, REPLAY_WINDOW_CLOSED)
			continue
		library?.add_window(ui.window.client, ui.window.id, REPLAY_WINDOW_DATA, "data", json_encode(list("entry" = text)), null)

/// Records the stylesheet and the addresses a TGUI window got with an asset.
/datum/controller/subsystem/replays/proc/record_tgui_asset(datum/tgui_window/window, datum/asset/asset)
	// Encoded address lists by the message made of them, which each asset keeps until its addresses change
	var/static/list/mappings_by_message = list()
	var/stylesheet
	if(istype(asset, /datum/asset/spritesheet))
		var/datum/asset/spritesheet/spritesheet = asset
		stylesheet = spritesheet.css_filename()
	else if(istype(asset, /datum/asset/spritesheet_batched))
		var/datum/asset/spritesheet_batched/spritesheet = asset
		stylesheet = spritesheet.css_filename()
	if(stylesheet)
		library?.add_window(window.client, window.id, REPLAY_WINDOW_OTHER, "asset/stylesheet", json_encode(stylesheet), null)
	var/message = asset.get_serialized_url_mappings()
	var/mappings = mappings_by_message[message] ||= json_encode(asset.get_url_mappings())
	library?.add_window(window.client, window.id, REPLAY_WINDOW_OTHER, "asset/mappings", mappings, null)
	LAZYSET(window.recorded_assets, asset, message)

/// Records that a TGUI window closed or was hidden, and forgets its data. `what` is `REPLAY_WINDOW_CLOSED` or `REPLAY_WINDOW_HIDDEN`.
/datum/controller/subsystem/replays/proc/record_tgui_end(datum/tgui_window/window, what)
	window.recorded_parts = null
	window.recorded_assets = null
	window.recorded_for_players_only = FALSE
	if(recording && window.client)
		library?.add_window(window.client, window.id, what, null, null, null)

/// Records a TGUI window that was open before the recording started.
/datum/controller/subsystem/replays/proc/record_open_tgui(datum/tgui/ui)
	PRIVATE_PROC(TRUE)
	record_tgui_open(ui)
	var/datum/tgui_window/window = ui.window
	if(!window?.recorded_parts)
		return
	for(var/asset in window.sent_assets)
		record_tgui_asset(window, asset)
	var/list/payload = ui.get_payload(with_data = ui.status >= UI_UPDATE, with_static_data = TRUE)
	if(recording && window.recorded_parts)
		record_tgui_update(window, payload)

/**
 * Records an HTML window as `/datum/browser` sent it, without its links and tokens. One that opens again unchanged is in the log already:
 * after a gap `resend_windows()` sends the kept copy.
 *
 * Arguments:
 * * popup - the window
 * * client/viewer - who sees it
 * * html - the page
 */
/datum/controller/subsystem/replays/proc/record_browser(datum/browser/popup, client/viewer, html)
	if(!viewer)
		return
	var/window_id = "[popup.window_id]"
	var/is_staff = !!viewer.holder
	if(!is_recorded_window(window_id, is_staff, is_staff))
		// It may be open in the log from when the viewer was no staff
		record_window_closed(viewer, window_id)
		return
	html = cut_html_secrets(html, viewer)
	var/datum/owner = popup.ref?.resolve()
	var/list/kept = viewer.recorded_browsers?[window_id]
	LAZYINITLIST(viewer.recorded_browsers)
	viewer.recorded_browsers -= window_id
	if(length(viewer.recorded_browsers) >= REPLAY_BROWSERS_KEPT)
		viewer.recorded_browsers.Cut(1, 2)
	viewer.recorded_browsers[window_id] = list(popup.title, html, owner ? owner.UID() : "null")
	if(kept && kept[1] == popup.title && kept[2] == html)
		return
	library?.add_window(viewer, window_id, REPLAY_WINDOW_HTML, popup.title, html, null)

/**
 * Returns the page without links other than stylesheets, hidden fields of forms, the tokens of admins and the viewer's address and computer id.
 * Text outside of tags and scripts stays: a player may have typed it.
 */
/datum/controller/subsystem/replays/proc/cut_html_secrets(html, client/viewer)
	var/static/regex/inputs = regex(@{"<input\b"} + REPLAY_REST_OF_TAG, "gi")
	// A script that never closes goes on to the end of the page. In BYOND [\s\S] matches no line feed
	var/static/regex/scripts = regex(@{"<script\b(?:[\s\S]|\n)*?(?:</script|$)"}, "gi")
	. = html
	if(findtext(., "<input"))
		. = inputs.Replace(., GLOBAL_PROC_REF(replay_cut_hidden_field))
	. = cut_tag_links(.)
	if(findtext(., "<script"))
		. = scripts.Replace(., GLOBAL_PROC_REF(replay_cut_links))
	for(var/secret in list(GLOB.href_token, viewer.holder?.href_token, viewer.address, viewer.computer_id))
		if(secret)
			. = replacetextEx(., "[secret]", "")

/// Returns the HTML without the links inside of its tags, other than stylesheets.
/datum/controller/subsystem/replays/proc/cut_tag_links(html)
	var/static/regex/tags = regex(@{"<[a-z]"} + REPLAY_REST_OF_TAG, "gi")
	return tags.Replace(html, GLOBAL_PROC_REF(replay_cut_links))

/// Returns an `<input>` tag, or an empty text if the field is hidden. For `Replace()` of a regex.
/proc/replay_cut_hidden_field(tag)
	var/static/regex/hidden = regex(@{"\btype[ \t\r\n]*=[ \t\r\n]*["']?hidden\b"}, "i")
	return findtext(tag, "hidden") && hidden.Find(tag) ? "" : tag

/// Returns the code of a tag or a script without its links, other than stylesheets. For `Replace()` of a regex.
/proc/replay_cut_links(code)
	var/static/regex/links = regex(@{"\b(?:href|action)[ \t\r\n]*=[ \t\r\n]*(?!"[^"?]*\.css"|'[^'?]*\.css')("[^"]*"|'[^']*'|[^ \t\r\n>]*)"}, "gi")
	var/static/regex/calls = regex(@{"byond://[^"'<> \t\r\n]*"}, "gi")
	. = code
	if(findtext(., "href") || findtext(., "action"))
		. = links.Replace(., "")
	if(findtext(., "byond://"))
		. = calls.Replace(., "")

/// Records that the game closed a window of a mob or a client. TGUI windows report their end by themselves.
/datum/controller/subsystem/replays/proc/record_window_closed(mob/user, window_id)
	var/client/viewer = isclient(user) ? user : user?.client
	if(!viewer?.recorded_browsers?[window_id])
		return
	viewer.recorded_browsers -= window_id
	UNSETEMPTY(viewer.recorded_browsers)
	library?.add_window(viewer, window_id, REPLAY_WINDOW_CLOSED, null, null, null)

/**
 * Records that the viewer closed an HTML window. The client names only the object the window belongs to,
 * so when several open windows fit, none is taken for closed.
 *
 * Arguments:
 * * client/viewer - who closed it
 * * owner - the UID given to `onclose()`, or "null"
 */
/datum/controller/subsystem/replays/proc/record_browser_closed_by_viewer(client/viewer, owner)
	var/closed_id
	for(var/window_id, value in viewer.recorded_browsers)
		var/list/browser = value
		if(browser[3] != owner)
			continue
		if(closed_id)
			return
		closed_id = window_id
	if(closed_id)
		record_window_closed(viewer, closed_id)

/**
 * Records the MC tab for nobody in particular. Its rows are those of `/datum/controller/subsystem/statpanels/proc/generate_mc_data()`
 * without the ids of their objects, as asking an object for its id makes one. A subsystem's row has its state letter apart from its name.
 */
/datum/controller/subsystem/replays/proc/record_mc()
	var/static/list/first_names = list(
		"CPU:",
		"Map CPU:",
		"Memory:",
		"Virtual Memory:",
		"Instances:",
		"World Time:",
		"Server Time:",
		"Globals:",
		"Byond:",
		"Master Controller:",
		"Failsafe Controller:",
		"Configuration Controller:",
	)
	var/list/names = first_names.Copy()
	var/list/rows = list(
		"CPU:" = "[Master.formatcpu(world.cpu)]",
		"Map CPU:" = "[Master.formatcpu(world.map_cpu)]",
		"Memory:" = "[Master.format_memory(SSserver_maint.memory)]",
		"Virtual Memory:" = "[Master.format_memory(SSserver_maint.virtual_memory)]",
		"Instances:" = num2text(length(world.contents), 10),
		"World Time:" = "[world.time]",
		"Server Time:" = time_stamp(),
		"Globals:" = "[GLOB.stat_entry()]",
		"Byond:" = "(FPS:[world.fps]) (TickCount:[world.time / world.tick_lag]) (TickDrift:[round(Master.tickdrift, 1)]([round((Master.tickdrift / (world.time / world.tick_lag)) * 100, 0.1)]%)) (Internal Tick Usage: [round(MAPTICK_LAST_INTERNAL_TICK_USAGE, 0.1)]%)",
		"Master Controller:" = "[Master.stat_entry()]",
		"Failsafe Controller:" = "[Failsafe.stat_entry()]",
		"Configuration Controller:" = "[config.stat_entry()]",
	)
	for(var/datum/controller/subsystem/sub_system as anything in Master.subsystems)
		var/name = sub_system.name
		while(!isnull(rows[name]))
			name += " "
		names += name
		rows[name] = list("[sub_system.state_letter()]", "[sub_system.stat_entry()]")
	names += "Camera Net"
	rows["Camera Net"] = "Cameras: [length(GLOB.cameranet.cameras)] | Chunks: [length(GLOB.cameranet.chunks)]"
	recorded_mc_rows = send_tab(REPLAY_NOBODY, REPLAY_MC_WINDOW, names, rows, recorded_mc_rows)

/**
 * Records for every connected player the job, its department, the role of an antagonist and the rank among the staff, each an empty text if
 * there is none. Who is in Stealth Mode stands there with the false key and without a rank, who is in Big Brother Mode not at all.
 * The list belongs to nobody in particular. One that didn't change is not sent again.
 */
/datum/controller/subsystem/replays/proc/record_ranks()
	var/static/list/departments
	departments ||= get_job_departments()
	var/list/ranks = list()
	for(var/client/player as anything in GLOB.clients)
		update_hiding(player)
		var/ckey = get_recorded_ckey(player)
		if(!ckey)
			continue
		var/datum/mind/mind = player.mob?.mind
		var/job = "[mind?.assigned_role]"
		ranks[ckey] = list(job, "[departments[job]]", "[mind?.special_role]", isnull(get_recorded_key(player)) ? "[player.holder?.rank]" : "")
	note_big_brothers()
	note_failed_hiding()
	record_hidden()
	var/text = length(ranks) ? json_encode(ranks) : "{}"
	if(text == recorded_ranks)
		return
	if(!recorded_ranks)
		library?.add_window(REPLAY_NOBODY, REPLAY_RANKS_WINDOW, REPLAY_WINDOW_OPEN, REPLAY_RANKS_WINDOW, null, null)
	recorded_ranks = text
	library?.add_window(REPLAY_NOBODY, REPLAY_RANKS_WINDOW, REPLAY_WINDOW_DATA, "data", text, null)

/// Records the ranks after somebody's rights changed. The tick must not fail because of it.
/datum/controller/subsystem/replays/proc/record_changed_ranks()
	PRIVATE_PROC(TRUE)
	ranks_changed = FALSE
	if(paused)
		return
	try
		record_ranks()
	catch(var/exception/error)
		log_world("The round recorder's library didn't take the ranks: [error]")

/// Returns the department of each job by the job's title. A job of several departments gets the one that comes last here.
/datum/controller/subsystem/replays/proc/get_job_departments()
	PRIVATE_PROC(TRUE)
	. = list()
	var/list/positions = list(
		"command" = GLOB.command_positions,
		"civilian" = GLOB.civilian_positions,
		"silicon" = GLOB.nonhuman_positions,
		"service" = GLOB.service_positions,
		"supply" = GLOB.supply_positions,
		"science" = GLOB.science_positions,
		"engineering" = GLOB.engineering_positions,
		"medical" = GLOB.medical_positions,
		"security" = GLOB.security_positions,
	)
	for(var/department, titles in positions)
		for(var/title in titles)
			.[title] = department
	for(var/title in list(JOB_TITLE_CAPTAIN, JOB_TITLE_HOP, JOB_TITLE_REPRESENTATIVE, JOB_TITLE_BLUESHIELD))
		.[title] = "command"

/// Records the rows of the status tab that everybody has, given as the stat panel gets them.
/datum/controller/subsystem/replays/proc/record_shared_status(list/items)
	recorded_shared_status_rows = send_status(REPLAY_NOBODY, items, recorded_shared_status_rows)

/**
 * Records the rows of the status tab that belong to the viewer's character. In the lobby an admin's rows list the key of every player there,
 * so a lobby tab is not recorded, and the rows of the character before are marked as old.
 *
 * Arguments:
 * * client/viewer - whose tab it is
 * * list/items - what `get_status_tab_items()` returned for the viewer's mob, or null
 */
/datum/controller/subsystem/replays/proc/record_status(client/viewer, list/items)
	if(isnewplayer(viewer.mob))
		record_status_hidden(viewer)
		return
	viewer.recorded_status_rows = send_status(viewer, items, viewer.recorded_status_rows)

/**
 * Records that the viewer's rows of the status tab are old from now on, if the log has any that look current. The next rows open the window
 * anew: the library drops rows whose text didn't change, so with the same rows as before it would stay hidden.
 */
/datum/controller/subsystem/replays/proc/record_status_hidden(client/viewer)
	if(!viewer.recorded_status_rows)
		return
	viewer.recorded_status_rows = null
	library?.add_window(viewer, REPLAY_STATUS_WINDOW, REPLAY_WINDOW_HIDDEN, null, null, null)

/**
 * Sends rows of the status tab, without those that are empty. Returns what `send_tab()` does.
 *
 * Arguments:
 * * client/viewer - whose rows they are, or `REPLAY_NOBODY` for those that everybody has
 * * list/items - the rows as the stat panel gets them, each null or a list of a name and a value
 * * sent_names - what this proc returned for the same window before, or null
 */
/datum/controller/subsystem/replays/proc/send_status(client/viewer, list/items, sent_names)
	PRIVATE_PROC(TRUE)
	var/list/names = list()
	var/list/rows = list()
	for(var/list/item as anything in items)
		var/item_length = length(item)
		if(!item_length)
			continue
		var/name = "[item[1]]"
		// Some rows have only a name
		var/value = item_length > 1 ? item[2] : null
		if(!istext(value))
			value = "[value]"
		if(!name && !value)
			continue
		while(!isnull(rows[name]))
			name += " "
		names += name
		rows[name] = value
	return send_tab(viewer, REPLAY_STATUS_WINDOW, names, rows, sent_names)

/**
 * Sends the rows of a tab to the library, which writes those that changed. The window is opened first if the log doesn't have it.
 * Returns the names as JSON, to be kept and given back the next time.
 *
 * Arguments:
 * * client/viewer - whose tab it is, or `REPLAY_NOBODY`
 * * window_id - the window
 * * list/names - the names of the rows in their order
 * * list/rows - the values by the names
 * * sent_names - what this proc returned for the same window before, or null
 */
/datum/controller/subsystem/replays/proc/send_tab(client/viewer, window_id, list/names, list/rows, sent_names)
	PRIVATE_PROC(TRUE)
	. = json_encode(list("rows" = names))
	if(!sent_names)
		library?.add_window(viewer, window_id, REPLAY_WINDOW_OPEN, window_id, null, null)
	if(. != sent_names)
		library?.add_window(viewer, window_id, REPLAY_WINDOW_DATA, "static", ., null)
	// An empty list becomes a JSON array
	library?.add_window(viewer, window_id, REPLAY_WINDOW_DATA, "data", length(rows) ? json_encode(rows) : "{}", null)

/// Forgets that the log has the tabs of the stat panel, so the next rows of each are sent with their window.
/datum/controller/subsystem/replays/proc/forget_tabs()
	PRIVATE_PROC(TRUE)
	recorded_mc_rows = null
	recorded_ranks = null
	recorded_hidden = null
	recorded_shared_status_rows = null
	for(var/client/viewer as anything in GLOB.clients)
		viewer.recorded_status_rows = null

/// Lists every open window to be sent again after the log lost them. The tabs of the stat panel come with their next rows instead. The clients' map controls are few and small, so they go at once.
/datum/controller/subsystem/replays/proc/queue_open_windows()
	PRIVATE_PROC(TRUE)
	windows_to_resend = list()
	forget_tabs()
	for(var/client/viewer as anything in GLOB.clients)
		if(REPLAY_HAS_NO_NAME(viewer.recorded_key))
			continue
		// The library asks for all windows when it had no room for one message too, and then the log still has the old rows
		library?.add_window(viewer, REPLAY_STATUS_WINDOW, REPLAY_WINDOW_HIDDEN, null, null, null)
		record_map_control(viewer, viewer.view_size?.zoom)
		queue_windows_of(viewer)

/// Lists the open windows of one client to be sent again, but for the status tab.
/datum/controller/subsystem/replays/proc/queue_windows_of(client/viewer)
	PRIVATE_PROC(TRUE)
	for(var/window_id in viewer.recorded_browsers)
		windows_to_resend += list(list(viewer.ckey, window_id))
	for(var/window_id, value in viewer.tgui_windows)
		var/datum/tgui_window/window = value
		if(window?.recorded_parts)
			windows_to_resend += list(list(viewer.ckey, window_id))

/// Lists all windows of a client whom the log has under a new name from this tick on. The library drops what this tick told of their windows before the new name, rows of the status tab too.
/datum/controller/subsystem/replays/proc/queue_renamed_client(client/viewer)
	PRIVATE_PROC(TRUE)
	LAZYINITLIST(windows_to_resend)
	queue_windows_of(viewer)
	windows_to_resend += list(list(viewer.ckey, REPLAY_STATUS_WINDOW))

/// Sends listed windows again until the limits of one tick are reached.
/datum/controller/subsystem/replays/proc/resend_windows()
	PRIVATE_PROC(TRUE)
	var/sent_length = 0
	for(var/i in 1 to REPLAY_WINDOWS_PER_TICK)
		if(!length(windows_to_resend))
			windows_to_resend = null
			return
		var/list/entry = windows_to_resend[length(windows_to_resend)]
		windows_to_resend.len--
		sent_length += resend_window(GLOB.directory[entry[1]], entry[2])
		if(sent_length >= REPLAY_WINDOW_TEXT_PER_TICK)
			return

/// Sends one window whole, from the texts kept of it, if it is still open. Returns the length of its texts.
/datum/controller/subsystem/replays/proc/resend_window(client/viewer, window_id)
	. = 0
	if(!viewer)
		return
	if(window_id == REPLAY_STATUS_WINDOW)
		viewer.recorded_status_rows = null
		return
	var/list/browser = viewer.recorded_browsers?[window_id]
	if(browser)
		library?.add_window(viewer, window_id, REPLAY_WINDOW_HTML, browser[1], browser[2], null)
		return length(browser[2])
	var/datum/tgui_window/window = viewer.tgui_windows[window_id]
	if(!window?.recorded_parts || !window.locked_by)
		return
	send_tgui_open(window, window.locked_by)
	for(var/asset in window.sent_assets)
		record_tgui_asset(window, asset)
	for(var/part, value in window.recorded_parts)
		if(!islist(value))
			library?.add_window(viewer, window_id, REPLAY_WINDOW_DATA, part, value, null)
			. += length(value)
			continue
		for(var/keys, text in value)
			library?.add_window(viewer, window_id, REPLAY_WINDOW_DATA, part, text, null)
			. += length(text)

/// Drops the texts kept of open windows and who hides, when the recording is over or could not start.
/datum/controller/subsystem/replays/proc/forget_windows()
	PRIVATE_PROC(TRUE)
	windows_to_resend = null
	forget_tabs()
	for(var/client/viewer as anything in GLOB.clients)
		var/old_key = viewer.recorded_key
		viewer.recorded_key = null
		viewer.recorded_key_refused = FALSE
		cover_mob(viewer, old_key)
		viewer.recorded_browsers = null
		for(var/window_id, value in viewer.tgui_windows)
			var/datum/tgui_window/window = value
			window?.recorded_parts = null
			window?.recorded_assets = null

#undef REPLAY_WINDOWS_NEVER
#undef REPLAY_WINDOWS_ALWAYS
#undef REPLAY_WINDOWS_NOT_FOR_STAFF
#undef REPLAY_WINDOWS_PER_TICK
#undef REPLAY_WINDOW_TEXT_PER_TICK
#undef REPLAY_BROWSERS_KEPT
#undef REPLAY_MC_WINDOW
#undef REPLAY_STATUS_WINDOW
#undef REPLAY_RANKS_WINDOW
#undef REPLAY_REST_OF_TAG
#undef REPLAY_WHOLE_DATA
