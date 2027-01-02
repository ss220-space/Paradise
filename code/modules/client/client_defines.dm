/**
 * Client datum
 *
 * A datum that is created whenever a user joins a BYOND world, one will exist for every active connected
 * player
 *
 * when they first connect, this client object is created and [/client/New] is called
 *
 * When they disconnect, this client object is deleted and [/client/Del] is called
 *
 * All client topic calls go through [/client/Topic] first, so a lot of our specialised
 * topic handling starts here
 */
/client
	/**
	 * This line makes clients parent type be a datum
	 *
	 * By default in byond if you define a proc on datums, that proc will exist on nearly every single type
	 * from icons to images to atoms to mobs to objs to turfs to areas, it won't however, appear on client
	 *
	 * instead by default they act like their own independent type so while you can do isdatum(icon)
	 * and have it return true, you can't do isdatum(client), it will always return false.
	 *
	 * This makes writing oo code hard, when you have to consider this extra special case
	 *
	 * This line prevents that, and has never appeared to cause any ill effects, while saving us an extra
	 * pain to think about
	 *
	 * This line is widely considered black fucking magic, and the fact it works is a puzzle to everyone
	 * involved, including the current engine developer, lummox
	 *
	 * If you are a future developer and the engine source is now available and you can explain why this
	 * is the way it is, please do update this comment
	 */
	parent_type = /datum
		////////////////
		//ADMIN THINGS//
		////////////////

	/// Hides the byond verb panel as we use our own custom version.
	show_verb_panel = FALSE
	/// Contains admin info. Null if client is not an admin.
	var/datum/admins/holder = null

	/// Contains the last message sent by this client - used to protect against copy-paste spamming.
	var/last_message = ""
	/// Contains a number of how many times a message identical to last_message was sent.
	var/last_message_count = 0
	/// Holds the last time (based on world.time) a message was sent.
	var/last_message_time = 0
	var/datum/pm_tracker/pm_tracker

		/////////
		//OTHER//
		/////////
	var/datum/preferences/prefs = null

	///Move delay of controlled mob, any keypresses inside this period will persist until the next proper move
	var/move_delay = 0
	///The visual delay to use for the current client.Move(), mostly used for making a client based move look like it came from some other slower source
	var/visual_delay = 0

	var/area			= null
	var/time_joined_as_mouse = null //when the client last spawned as a mouse

	var/typing = FALSE // Prevents typing window stacking

	var/adminhelped = 0

		///////////////
		//SOUND STUFF//
		///////////////

	/// Sound tokens currently playing for this client. Managed by [/datum/sound_token] and the soundtoken subsystem.
	var/list/datum/sound_token/sound_tokens = list()

		////////////
		//SECURITY//
		////////////

	///Used for limiting the rate of topic sends by the client to avoid abuse
	var/list/topiclimiter
	///Used for limiting the rate of clicks sends by the client to avoid abuse
	var/list/clicklimiter

	// comment out the line below when debugging locally to enable the options & messages menu
	control_freak = CONTROL_FREAK_ALL

	var/ssd_warning_acknowledged = FALSE

		////////////////////////////////////
		//things that require the database//
		////////////////////////////////////
	var/player_age = "--"	//So admins know why it isn't working - Used to determine how old the account is - in days.
	var/list/related_accounts_ip = list()	//So admins know why it isn't working - Used to determine what other accounts previously logged in from this ip
	var/list/related_accounts_cid = list()	//So admins know why it isn't working - Used to determine what other accounts previously logged in from this computer id

	preload_rsc = PRELOAD_RSC

	/**
	 * Assoc list with all the active maps - when a screen obj is added to
	 * a map, it's put in here as well.
	 *
	 * Format: list(<mapname> = list(/atom/movable/screen))
	 */
	var/list/screen_maps = list()

	var/atom/movable/screen/click_catcher/void

	var/karma = 0
	var/karma_spent = 0
	var/karma_tab = 0

	var/ip_intel = "Disabled"

	var/datum/click_intercept/click_intercept = null

	///Time when the click was intercepted
	var/click_intercept_time = 0

	/// Overlay for showing debug info
	var/atom/movable/screen/debugtextholder/debug_text_overlay

	/// GeoIPdata about a current client
	var/datum/geoip_data/geoip = null

	//datum that controls the displaying and hiding of tooltips
	var/datum/tooltip/tooltips

	// Donator stuff.
	var/donator_level = 0
	/// Hold flag about shown donate offer
	var/donate_offer_text_shown = FALSE

	// If set to true, this client can interact with atoms such as buttons and doors on top of regular machinery interaction
	var/advanced_admin_interaction = FALSE

	var/client_keysend_amount = 0
	var/next_keysend_reset = 0
	var/next_keysend_trip_reset = 0
	var/keysend_tripped = FALSE

	/// Messages currently seen by this client
	var/list/seen_messages

	/// list of tabs containing spells and abilities //TODO vakons actions: remove if not used
	var/list/spell_tabs = list()

	/// datum wrapper for client view
	var/datum/view_data/view_size

	/// The HTML windows the round recorder has open for this client, by window id: title, HTML and the UID the window reports its closing to
	var/list/recorded_browsers

	/// The names of the client's own rows of the status tab as the round recorder sent them last, a JSON text. Null while the log has none of this client that look current
	var/recorded_status_rows

	/// The false key that the round recorder was told for this client, `REPLAY_LEFT_OUT` or `REPLAY_UNNAMED` if its log doesn't have the client, null if it has the client as it is
	var/recorded_key

	/// Whether the round recorder's library refused `recorded_key`, so that it has to be told again
	var/recorded_key_refused = FALSE

	/// our current tab
	var/stat_tab

	/// List of all tabs
	var/list/panel_tabs = list()

	/// A lazy list of atoms we've examined in the last RECENT_EXAMINE_MAX_WINDOW (default 2) seconds, so that we will call [/atom/proc/examine_more] instead of [/atom/proc/examine] on them when examining
	var/list/recent_examines

	var/fullscreen = FALSE

	// Last world.time that the player tried to request their resources.
	var/last_ui_resource_send = 0

	/// If true, client cannot ready up, late join, or observe. Used for players with EXTREMELY old byond versions.
	var/version_blocked = FALSE

	/// Date the client registered their BYOND account on
	var/byondacc_date
	/// Days since the client's BYOND account was created
	var/byondacc_age = 0

	///Last ping of the client
	var/lastping = 0
	///Average ping of the client
	var/avgping = 0
	///world.time they connected
	var/connection_time
	///world.realtime they connected
	var/connection_realtime
	///world.timeofday they connected
	var/connection_timeofday

	// Do not attempt to merge these vars together. They are for different things
	/// Last world.time that a PM was send to discord by a player
	var/last_discord_pm_time = 0

	/// Last world/time that a PM was sent to the player by an admin
	var/received_discord_pm = -99999 // Yes this super low number is intentional

	/// Has the client accepted the TOS about data collection and other stuff
	var/tos_consent = FALSE

	var/url

	/// The client's active keybindings, depending on their active mob.
	var/list/active_keybindings = list()	// will be removed later

	/// A buffer of currently held keys.
	var/list/keys_held = list()
	/// A buffer for combinations such of modifiers + keys (ex: CtrlD, AltE, ShiftT). Format: `"key"` -> `"combo"` (ex: `"D"` -> `"CtrlD"`)
	var/list/key_combos_held = list()
	///custom movement keys for this client
	var/list/movement_keys = list()
	/// The direction we WANT to move, based off our keybinds
	/// Will be udpated to be the actual direction later on
	var/intended_direction = NONE
	///Are we locking our movement input?
	var/movement_locked = FALSE
	/*
	** These next two vars are to apply movement for keypresses and releases made while move delayed.
	** Because discarding that input makes the game less responsive.
	*/
	/// On next move, add this dir to the move that would otherwise be done
	var/next_move_dir_add
	/// On next move, subtract this dir from the move that would otherwise be done
	var/next_move_dir_sub

	/// When to next alert admins that mouse macro use was attempted
	var/next_mouse_macro_warning

	/// Assigned say modal of the client
	var/datum/tgui_say/tgui_say

	///used to make a special mouse cursor, this one for mouse up icon
	var/mouse_up_icon = null
	///used to make a special mouse cursor, this one for mouse up icon
	var/mouse_down_icon = null
	///used to override the mouse cursor so it doesnt get reset
	var/mouse_override_icon = null

	///Autoclick list of two elements, first being the clicked thing, second being the parameters.
	var/list/atom/selected_target[2]
	///Used in MouseDrag to preserve the original mouse click parameters
	var/mouseParams = ""
	///Used in MouseDrag to preserve the last mouse-entered location. Weakref
	var/datum/weakref/mouse_location_ref = null
	///Used in MouseDrag to preserve the last mouse-entered object. Weakref
	var/datum/weakref/mouse_object_ref
	//Middle-mouse-button click dragtime control for aimbot exploit detection.
	var/middragtime = 0
	//Middle-mouse-button clicked object control for aimbot exploit detection. Weakref
	var/datum/weakref/middle_drag_atom_ref
	//When we started the currently active drag
	var/drag_start = 0
	//The params we were passed at the start of the drag, in list form
	var/list/drag_details

	/// List of all asset filenames sent to this client by the asset cache, along with their assoicated md5s
	var/list/sent_assets = list()
	/// List of all completed blocking send jobs awaiting acknowledgement by send_asset
	var/list/completed_asset_jobs = list()

	/// If this client has any windows scaling applied
	var/window_scaling

	/*
	ASSET SENDING
	*/
	/// The ID of the last asset job
	var/last_asset_job = 0
	/// The ID of the last asset job that was properly finished
	var/last_completed_asset_job = 0

	/// Loot panel for the client
	var/datum/lootpanel/loot_panel

	var/tgui_panel_theme = "dark"

	var/atom/movable/screen/parallax_home/parallax_rock
	var/atom/movable/movingmob
	var/turf/previous_turf
	/// world.time of when we can state animate()ing parallax again
	var/dont_animate_parallax
	/// Direction our current area wants to move parallax
	var/parallax_movedir = 0
	/// Timers for the area directional animation, one for each layer
	var/list/parallax_animate_timers

	var/list/ViewMods = list()
	var/ViewModsActive = FALSE
	var/ViewPreferedIconSize = 0

	///these persist between logins/logouts during the same round.
	var/datum/persistent_client/persistent_client

	// This is needed to hold the selected player ckey for moving to and from pp/vuap
	/// This is used to hold the ckey of the selected player for moving to and from the player panel and vuap
	var/selectedPlayerCkey = ""
	/// Weak reference to the mob the admin last opened the player panel for, used when its ckey can't be found (mobs without a soul). Set by vuap_select_mob(), read by vuap_selected_mob().
	var/datum/weakref/vuap_selected_mob_ref

	///Which ambient sound this client is currently being provided.
	var/current_ambient_sound

	var/datum/ui_module/skills_select_win/skills_select_window

	var/commandbar_thinking = FALSE
	var/commandbar_typing = FALSE

	/// Whether or not this client has standard hotkeys enabled
	var/hotkeys = TRUE

	/// If this client has been fully initialized or not
	var/fully_created = FALSE

	/// TRUE while SStitle shows the title screen to this client
	var/title_screen_shown = FALSE

	var/datum/admin_verb_panel/admin_verb_panel

	var/datum/escape_menu/escape_menu
	var/datum/tgui_window/emote_panel

	/// Images of the path created by navigate().
	var/list/navigation_images = list()

/client/vv_edit_var(var_name, var_value)
	if(var_name == NAMEOF(src, tos_consent))
		// I know we will never be in a world where admins are editing client vars to let people bypass TOS
		// But guess what, if I have the ability to overengineer something, I am going to do it
		return FALSE
	switch(var_name)
		if(NAMEOF(src, holder))
			return FALSE
		if(NAMEOF(src, ckey))
			return FALSE
		if(NAMEOF(src, key))
			return FALSE
		if(NAMEOF(src, donator_level))
			return FALSE
	return ..()
