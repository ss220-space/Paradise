/mob/living/carbon/human
	/// Only the most recent trauma card tracks treatment actions.
	var/datum/trauma_doll_watch/trauma_watch
	name = UNKNOWN_NAME_RUS
	real_name = UNKNOWN_NAME_RUS
	voice_name = UNKNOWN_STATUS_RUS
	icon = 'icons/mob/human.dmi'
	icon_state = "body_m_s"
	appearance_flags = KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE|LONG_GLIDE
	deathgasp_on_death = TRUE
	hud_possible = list(HEALTH_HUD,STATUS_HUD,ID_HUD,WANTED_HUD,IMPMINDSHIELD_HUD,IMPCHEM_HUD,IMPTRACK_HUD,SPECIALROLE_HUD,GLAND_HUD,THOUGHT_HUD,DIAG_STAT_HUD,DIAG_HUD,PACIFISM_HUD,INSURANCE_HUD,DIABLERIE_AURA_HUD)
	pressure_resistance = 25
	blocks_emissive = EMISSIVE_BLOCK_UNIQUE
	max_grab = GRAB_KILL
	num_legs = 0 //Populated on init through list/bodyparts
	usable_legs = 0 //Populated on init through list/bodyparts
	num_hands = 0 //Populated on init through list/bodyparts
	usable_hands = 0 //Populated on init through list/bodyparts
	status_flags = parent_type::status_flags|CANSTAMCRIT
	hud_type = /datum/hud/human
	looting_icon_mode = LOOT_ICON_FLAT_ICON_TYPE_CACHABLE
	//Marking colour and style
	var/list/m_colours = DEFAULT_MARKING_COLOURS //All colours set to #000000.
	var/list/m_styles = DEFAULT_MARKING_STYLES //All markings set to None.

	var/s_tone = 0	//Skin tone

	//Skin colour
	var/skin_colour = "#000000"

	var/lip_style = null	//no lipstick by default- arguably misleading, as it could be used for general makeup
	var/lip_color = "white"

	var/age = 30		//Player's age (pure fluff)

	var/underwear = "Nude"	//Which underwear the player wants
	var/color_underwear = "#ffffff"
	var/undershirt = "Nude"	//Which undershirt the player wants
	var/color_undershirt = "#ffffff"
	var/socks = "Nude" //Which socks the player wants
	var/backbag = 2		//Which backpack type the player has chosen. Nothing, Satchel or Backpack.

	//Equipment slots
	var/obj/item/clothing/under/w_uniform = null
	var/obj/item/shoes = null
	var/obj/item/belt = null
	var/obj/item/gloves = null
	var/obj/item/neck = null
	var/obj/item/glasses = null
	var/obj/item/l_ear = null
	var/obj/item/r_ear = null
	var/obj/item/wear_id = null
	var/obj/item/wear_pda = null
	var/obj/item/r_store = null
	var/obj/item/l_store = null
	var/obj/item/s_store = null

	var/icon/stand_icon = null

	var/voice = ""	//Instead of new say code calling GetVoice() over and over and over, we're just going to ask this variable, which gets updated in Life()

	var/datum/personal_crafting/handcrafting

	var/special_voice = "" // For changing our voice. Used by a symptom.
	var/special_tts_voice = ""

	var/hand_blood_color

	var/name_override //For temporary visible name changes

	var/xylophone = 0 //For the spoooooooky xylophone cooldown

	var/mob/remoteview_target = null
	var/meatleft = 3 //For chef item
	var/decaylevel = 0 // For rotting bodies
	var/max_blood = BLOOD_VOLUME_NORMAL // For stuff in the vessel
	var/bleed_rate = 0

	var/heartbeat = 0
	var/receiving_cpr = FALSE

	var/datum/body_accessory/body_accessory = null
	/// Name of tail image in species effects icon file.
	var/tail
	/// Same as tail but wing
	var/wing
	/// Lazy list of all limbs we know are splinted.
	var/list/splinted_limbs
	var/original_eye_color = "#000000"

	/// Holder for the physiology datum
	var/datum/physiology/physiology

	/// What types of mobs are allowed to ride/buckle to this mob. Only human for now
	var/static/list/can_ride_typecache = typecacheof(list(/mob/living/carbon/human))

	/// All external organs in src.
	var/list/bodyparts = list()
	/// Map organ zones to external organs.
	var/list/bodyparts_by_name = list()

	var/datum/weakref/partner
	COOLDOWN_DECLARE(last_interract)

	/// Store what the body last looked like, so we only have to update it if something changed
	var/previous_damage_appearance

	/// Time required to repair cybernetic limbs
	var/robotic_limb_repair_time = 1 SECONDS
	/// EMP damage multiplier for internal organs
	var/emp_damage_multiplier_internal = 1
	/// EMP damage multiplier for external organs
	var/emp_damage_multiplier_external = 1

	/// Bleeding bodyparts (optimisation)
	var/list/bleeding_bodyparts = list()

	/// Combined width of our body sprite
	VAR_PRIVATE/cached_body_width = ICON_SIZE_X
	/// Combined height of our body sprite
	VAR_PRIVATE/cached_body_height = ICON_SIZE_Y

	/// Leftmost offset of our overlays
	var/cached_body_min_x_offset = 0
	/// Rightmost offset of our overlays
	var/cached_body_min_y_offset = 0

	var/coretemperature = BODYTEMP_NORMAL
	/// Tracks how long in seconds we've been in a low pressure environment
	VAR_FINAL/seconds_in_low_pressure = 0
	/// Exposure to damaging heat levels increases stacks, stacks clean over time when temperatures are lower. Stack is consumed to add a wound.
	var/heat_exposure_stacks = 0

	var/low_delivery_seconds = 0
	var/recovery_seconds = 0
	var/perfusion_unconscious = FALSE
	/// Portion of blood_volume contributed by fluid without an oxygen carrier.
	var/dilution_volume = 0
	/// Carry sub-precision volume changes between ticks, including slow seepage during arrest.
	var/blood_volume_remainder = 0
	var/last_compression = -1 MINUTES
	/// Mechanical flow is independent of the heart's own rhythm and pulse.
	var/obj/item/field_medical/cardiac_pump/cardiac_pump
	/// Set once per physiology step, regardless of the number of healing organs.
	var/recovering_organs = FALSE
	var/systemic_pain = 0
	var/pain_exposure = 0
	var/pain_blackout = 0
	var/pain_faint_recovery = 0
	/// Available endogenous reagent units. External injections do not refill the reserve.
	var/adrenaline_reserve = 8
	/// Accumulated cardiac oxygen deficit, in effective seconds of severe shock.
	var/cardiac_debt = 0
	/// Transient pulse increase from active hemorrhage, in beats per minute.
	var/hemorrhage_tachycardia = 0
	/// Highest warning shown during the current episode of decompensation.
	var/cardiac_warning_stage = 0
	/// Persistent systemic acid burden from underperfused tissue and impaired clearance.
	var/metabolic_acid_load = 0
	var/burn_shock = 0
	/// Recomputed from unhealed tissue at the start of each circulation step. Never a death threshold.
	var/traumatic_shock = 0
	var/field_arrest_visible = FALSE
	var/field_beat_timer

	var/inspired_breathable_gas = 1
	var/inspired_co2_excess = 0
	var/arterial_saturation = 1
	/// Deviation from normal CO2. Negative values indicate excessive washout.
	var/retained_co2 = 0
	var/respiratory_rate = 16
	var/respiratory_fatigue = 0
	var/last_assisted_breath = -1 MINUTES
	var/assisted_breath_rate = 12
	/// The operating table supplies the entire inhaled mixture until disconnected.
	var/ventilator_tank_active = FALSE
	var/assisted_breath_gas = 0
	var/assisted_co2_excess = 0

	var/presyncope_stage = 0
	var/last_weightbearing_step = -1
	COOLDOWN_DECLARE(load_pain_message)
	COOLDOWN_DECLARE(pain_stumble)
	COOLDOWN_DECLARE(concussion_dizziness)
	COOLDOWN_DECLARE(pain_voice)
	COOLDOWN_DECLARE(pain_scream)
	COOLDOWN_DECLARE(laboured_breath)
	/// Repeated stimulation temporarily increases the perceived pain of active wounds.
	var/pain_sensitization = 0

	/// True while the current body has limbs managed by the field wound model.
	var/using_field_wounds = FALSE
