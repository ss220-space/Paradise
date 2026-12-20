/**
 * The mob, usually meant to be a creature of some type
 *
 * Has a client attached that is a living person (most of the time), although I have to admit
 * sometimes it's hard to tell they're sentient
 *
 * Has a lot of the creature game world logic, such as health etc
 */
/mob
	abstract_type = /mob
	density = TRUE
	layer = MOB_LAYER
	animate_movement = SLIDE_STEPS
	pressure_resistance = 8
	throwforce = 10
	dont_save = TRUE // to avoid it messing up in buildmode saving
	pass_flags_self = PASSMOB
	blocks_emissive = EMISSIVE_BLOCK_GENERIC

	/// The current client inhabiting this mob. Managed by login/logout
	/// This exists so we can do cleanup in logout for occasions where a client was transfere rather then destroyed
	/// We need to do this because the mob on logout never actually has a reference to client
	/// We also need to clear this var/do other cleanup in client/Destroy, since that happens before logout
	/// HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH
	var/client/canon_client

	see_in_dark = DEFAULT_SEE_IN_DARK

	/// Backward compatibility var for determining nightvision like it used to be see_in_dark and see_through_darkness screen-overlay
	var/nightvision = 0

	/// On /mob so clientless mobs will throw alerts properly
	/// Contains /atom/movable/screen/alert only
	var/list/alerts

	var/bloody_hands = 0
	/// Basically a lazy list, copies the DNA of blood you step in
	var/list/feet_blood_DNA
	/// affects the blood color of your feet, color taken from the blood you step in
	var/feet_blood_color
	/// Weirdly named, effects how blood transfers onto objects
	var/blood_state = BLOOD_STATE_NOT_BLOODY
	/// Assoc list for tracking how "bloody" a mobs feet are, used for creating bloody foot/shoeprints on turfs when moving
	var/list/bloody_feet = list(BLOOD_STATE_HUMAN = 0, BLOOD_STATE_XENO = 0, BLOOD_STATE_NOT_BLOODY = 0, BLOOD_BASE_ALPHA = BLOODY_FOOTPRINT_BASE_ALPHA)

	/// Affects if you have a typing indicator
	var/typing
	/// Affects if you have a thinking indicator
	var/thinking
	/// Last thing we typed in to the typing indicator, probably does not need to exist
	var/last_typed
	/// Last time we typed something in to the typing popup
	var/last_typed_time

	/// Percentage of how much rgb to max the lighting plane at
	/// This lets us brighten it without washing out color
	/// Scale from 0-100, reset off update_sight()
	var/lighting_cutoff = LIGHTING_CUTOFF_VISIBLE
	// Individual color max for red, we can use this to color darkness without tinting the light
	var/lighting_cutoff_red = 0
	// Individual color max for green, we can use this to color darkness without tinting the light
	var/lighting_cutoff_green = 0
	// Individual color max for blue, we can use this to color darkness without tinting the light
	var/lighting_cutoff_blue = 0
	/// A list of red, green and blue cutoffs
	/// This is what actually gets applied to the mob, it's modified by things like glasses
	var/list/lighting_color_cutoffs = null

	var/datum/mind/mind

	/// Whether a mob is alive or dead. TODO: Move this to living - Nodrak
	var/stat = CONSCIOUS

	/**
	 * Whether and how a mob is incapacitated
	 *
	 * Normally being restrained, agressively grabbed, or in stasis counts as incapacitated
	 * unless there is a flag being used to check if it's ignored
	 *
	 * * bitflags: (see code/__DEFINES/status_effects.dm)
	 * * INCAPABLE_RESTRAINTS - if our mob is in a restraint (handcuffs)
	 * * INCAPABLE_GRAB - if our mob is being agressively grabbed
	 *
	**/
	VAR_FINAL/incapacitated = NONE

	/// The zone this mob is currently targeting
	var/zone_selected = BODY_ZONE_CHEST

	var/atom/movable/screen/hands = null
	var/atom/movable/screen/pullin = null
	var/atom/movable/screen/i_select = null
	var/atom/movable/screen/m_select = null
	var/atom/movable/screen/healths = null
	var/atom/movable/screen/throw_icon = null
	var/atom/movable/screen/stamina_bar = null
	var/atom/movable/screen/nutrition_bar = null

	/*A bunch of this stuff really needs to go under their own defines instead of being globally attached to mob.
	A variable should only be globally attached to turfs/objects/whatever, when it is in fact needed as such.
	The current method unnecessarily clusters up the variable list, especially for humans (although rearranging won't really clean it up a lot but the difference will be noticable for other mobs).
	I'll make some notes on where certain variable defines should probably go.
	Changing this around would probably require a good look-over the pre-existing code.   :resident_sleeper:
	*/
	var/atom/movable/screen/healthdoll/healthdoll = null

	/// Allows all mobs to use the me verb by default, will have to manually specify they cannot
	var/use_me = 1
	var/damageoverlaytemp = 0
	var/computer_id = null
	/// real name of the person  doing the attacking
	var/lastattacker = null
	/// their ckey
	var/lastattackerckey = null

	/// Admin attack log as timed records: a time, then the text. See [/proc/add_timed_record]
	var/list/attack_log_old

	var/last_known_ckey = null	// Used in logging

	var/obj/machinery/machine = null
	var/memory = ""
	var/next_move = null
	/// Currently active mob's hand.
	var/hand = ACTIVE_HAND_RIGHT
	var/real_name = null
	var/flavor_text = ""
	var/med_record = ""
	var/sec_record = ""
	var/gen_record = ""
	var/exploit_record = ""
	/// For speaking/listening.
	var/list/datum/language/languages
	/// For reagents that grant language knowlege.
	var/list/temporary_languages
	/// Verb used when speaking phrases (e.g. "states", "chirps", "beeps"). Appears before speak messages. Defaults to 'say' if speak_emote is null.
	var/list/speak_emote = list()
	var/verb_say = "говорит"
	var/verb_ask = "спрашивает"
	var/verb_exclaim = list("восклицает", "выкрикивает")
	var/verb_yell = "кричит"
	/// Define emote default type, EMOTE_VISIBLE for seen emotes, EMOTE_AUDIBLE for heard emotes.
	var/emote_type = EMOTE_VISIBLE
	var/gunshot_residue

	var/timeofdeath = 0 // Living

	var/bodytemperature = BODYTEMP_NORMAL	//98.7 F
	/// Our body temperatue as of the last process, prevents pointless work when handling alerts
	var/old_bodytemperature = 0
	var/nutrition = NUTRITION_LEVEL_FED // Carbon
	/// Current nutrition level of mob (look at /datum/nutrition_level for more info),
	/// default level would get overriden as soon as the nutrition of mob updated, just to be safe
	var/datum/nutrition_level/current_nutrition_level = /datum/nutrition_level/fed // Carbon
	var/satiety = 0 // Carbon

	/// How long this guy is overeating
	var/overeatduration = 0 // Carbon
	var/intent = null // Living
	var/a_intent = INTENT_HELP // Living
	var/m_intent = MOVE_INTENT_RUN // Living
	var/lastKnownIP = null
	/// movable atoms buckled to this mob
	var/atom/movable/buckled = null // Living
	/// movable atom we are buckled to
	var/atom/movable/buckling

	/// Living
	var/obj/item/l_hand = null
	/// Living
	var/obj/item/r_hand = null
	/// Human
	var/obj/item/back = null
	/// Human
	var/obj/item/tank/internal = null
	/// "External" air tank. Never set this manually. Not required to stay directly equipped on the mob (i.e. could be a machine or MOD suit module).
	var/obj/item/tank/external = null
	/// Carbon
	var/obj/item/storage/s_active = null
	/// Carbon
	var/obj/item/clothing/mask/wear_mask = null

	//HUD things

	/// Storage component (for mob inventory)
	var/datum/storage/active_storage

	var/datum/hud/hud_used = null
	/// Mob hud type
	var/hud_type = /datum/hud

	hud_possible = list(SPECIALROLE_HUD)

	/// For research scanner equipped mobs. Enable to show research data when examining.
	var/research_scanner = 0

	var/lighting_alpha = LIGHTING_PLANE_ALPHA_VISIBLE
	var/list/mapobjs

	var/in_throw_mode = FALSE

	var/can_strip = TRUE

	// See /datum/emote

	/// Cooldown on audio effects from emotes.
	var/audio_emote_cd_status = EMOTE_READY

	/// Cooldown on audio effects from unintentional emotes.
	var/audio_emote_unintentional_cd_status = EMOTE_READY

	/// Override for cooldowns on non-audio emotes. Should be a number in deciseconds.
	var/emote_cooldown_override = null

	/// Tracks last uses of emotes for cooldown purposes
	var/list/emotes_used

	var/job = null // Living

	var/datum/dna/dna = null // Carbon

	//see: setup.dm for list of mutations
	var/voice_name = "неизвестный голос"

	/// Used for checking whether hostile simple animals will attack you, possibly more stuff later
	var/list/faction = list("neutral")

	/// Can move on the shuttle.
	var/move_on_shuttle = 1

	/// Whether AntagHUD is active right now
	var/antagHUD = FALSE
	/// Just a handler for permanent/temporary THOUGHTS_HUD changing.
	var/thoughtsHUD = 0
	/// all mobs can change intents by default.
	var/can_change_intents = 1
	/// Override for sound_environments. If this is set the user will always hear a specific type of reverb (Instead of the area defined reverb)
	var/sound_environment_override = SOUND_ENVIRONMENT_NONE

	/// Weak reference to the last mob/living/carbon to push/drag/grab this mob (mostly used by slimes friend recognition)
	var/datum/weakref/LAssailant = null

	/// Construct spells and mime spells. Spells that do not transfer from one mob to another and can not be lost in mindswap.
	var/list/mob_spell_list

	/// List of active diseases in a mob
	var/list/diseases
	var/list/resistances

	mouse_drag_pointer = MOUSE_ACTIVE_POINTER

	/// Bitflags defining which status effects can be inflicted (replaces canweaken, canstun, etc)
	var/status_flags = CANSTUN|CANWEAKEN|CANKNOCKDOWN|CANPARALYSE|CANPUSH|CANUNCONSCIOUS

	var/area/lastarea = null

	/// Are they vulnerable to flashes?
	var/weakeyes = 0

	/// Can they interact with station electronics
	var/has_unlimited_silicon_privilege = 0

	/// Calls relaymove() to whatever it is
	var/atom/movable/remote_control

	//Whether or not mobs can understand other mobtypes. These stay in /mob so that ghosts can hear everything.
	/// Set to 1 to enable the mob to speak to everyone -- TLE
	var/universal_speak = 0
	/// Set to 1 to enable the mob to understand everyone, not necessarily speak
	var/universal_understand = 0

	/// Whether this mob have any limbs he can move with
	var/has_limbs = TRUE

	/// How many legs does this mob have by default. This shouldn't change at runtime.
	var/default_num_legs = 2
	/// How many legs does this mob currently have. Should only be changed through set_num_legs()
	var/num_legs = 2
	/// How many usable legs this mob currently has. Should only be changed through set_usable_legs()
	var/usable_legs = 2

	/// How many hands does this mob have by default. This shouldn't change at runtime.
	var/default_num_hands = 2
	/// How many hands hands does this mob currently have. Should only be changed through set_num_hands()
	var/num_hands = 2
	/// How many usable hands does this mob currently have. Should only be changed through set_usable_hands()
	var/usable_hands = 2

	/// SSD var. When mob has SSD status it contains num value (in deciseconds), since last mob logout. Always null otherwise.
	var/player_logged

	//Ghosted var, set only if a player has manually ghosted out of this mob.
	var/player_ghosted = 0

	var/list/active_genes

	/// Last world.time the mob actually moved of its own accord.
	var/last_movement = -100

	var/last_logout = 0

	/// Vision override datum.
	var/datum/vision_override/vision_type = null

	/// Counters for huds and icon types
	var/list/huds_counter = list("huds" = list(), "icons" = list())

	var/list/actions = list()

	/// List of progress bars this mob is currently seeing for actions
	var/list/progressbars = null // for stacking do_after bars

	/// For storing what do_after's someone has, key = string, value = amount of interactions of that type happening.
	var/list/do_afters

	/// Allows a datum to intercept all click calls this mob is the source of
	var/datum/click_intercept

	/// Assoc list of items to TK grabs
	var/list/tkgrabbed_objects = list()

	var/registered_z

	/// The datum receiving keyboard input. src by default
	var/datum/focus

	var/last_emote = null

	var/ghost_orbiting = 0
	var/list/inventory_observers = null

	/// List of movement speed modifiers applying to this mob
	/// Lazy list, see mob_movespeed.dm
	var/list/movespeed_modification
	/// List of movement speed modifiers ignored by this mob. List -> List (id) -> List (sources)
	/// Lazy list, see mob_movespeed.dm
	var/list/movespeed_mod_immunities
	/// The calculated mob speed slowdown based on the modifiers list
	var/cached_multiplicative_slowdown
	/// List of action speed modifiers applying to this mob
	var/list/actionspeed_modification
	/// List of action speed modifiers ignored by this mob. List -> List (id) -> List (sources)
	var/list/actionspeed_mod_immunities
	/// The calculated mob action speed slowdown based on the modifiers list, sorted by category in associvative list
	var/list/cached_multiplicative_actions_slowdown

	/// Unused, used to adjust our next move on a linar skill world.time + (how_many_deciseconds + Next move adjust) = Next move
	var/next_move_adjust = 0
	/// Value to multiply action delays by, actually used world.time + (how_many_deciseconds * Next move Adjust) = Next move
	var/next_move_modifier = 1
	// 1 decisecond click delay (above and beyond mob/next_move)
	/// This is mainly modified by click code, to modify click delays elsewhere, use next_move and changeNext_move(), Controls the click delay. Changed with
	var/next_click = 0

	var/list/screens = list()

	var/newPlayerType = /mob/new_player

	var/suiciding = FALSE

	/// It's like a client, but persists! Persistent clients will stick to a mob until the client in question is logged into a different mob.
	var/datum/persistent_client/persistent_client

	var/tts_effect_override = SOUND_EFFECT_NONE
	/// Item that set current tts_effect_override, used to avoid clobbering when(if) multiple sources exist
	var/obj/item/tts_effect_override_source = null

	/// Mob bitflags
	var/mob_flags = NONE

	/// A ref of the area we're taking our ambient loop from.
	var/area/ambience_tracked_area

	var/shift_to_open_context_menu = TRUE

	///Cursor icon used when holding shift over things
	var/examine_cursor_icon = 'icons/effects/mouse_pointers/examine_pointer.dmi'
	var/scope_pointer_icon
