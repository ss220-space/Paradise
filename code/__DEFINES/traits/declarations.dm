// This file contains all of the "static" define strings that tie to a trait.
// Remember to update _globalvars/traits.dm if you're adding/removing/renaming traits.

// MARK: atom traits
/// Trait used to prevent an atom from component radiation emission (see radioactivity.dm)
#define TRAIT_BLOCK_RADIATION "block_radiation"
/// Is this atom being actively shocked? Used to prevent repeated shocks.
#define TRAIT_BEING_SHOCKED "being_shocked" // Used together with WAS_SHOCKED instead of flag SHOCKED_2 from the Official Paradise.
/// Trait that determines, if object under floor.
#define TRAIT_UNDERFLOOR "underfloor"
/// Machinery can accept a logistics interface board when its panel is open.
#define TRAIT_LOGISTICS_COMPATIBLE "logistics_compatible"

/// Weather immunities, also protect mobs inside them.
#define TRAIT_LAVA_IMMUNE "lava_immune" //Used by lava turfs and The Floor Is Lava.
#define TRAIT_ASHSTORM_IMMUNE "ashstorm_immune"
#define TRAIT_SNOWSTORM_IMMUNE "snowstorm_immune"
#define TRAIT_RADSTORM_IMMUNE "radstorm_immune"
#define TRAIT_SOLARFLARE_IMMUNE "solarflare_immune"
#define TRAIT_BLOBSTORM_IMMUNE "blobstorm_immune"
#define TRAIT_WEATHER_IMMUNE "weather_immune" //Immune to ALL weather effects.

// MARK: atom/movable traits
/// Buckling yourself to objects with this trait won't immobilize you
#define TRAIT_NO_IMMOBILIZE "no_immobilize"
///Chasms will be safe to cross if there is something with this trait on it
#define TRAIT_CHASM_STOPPER "chasm_stopper"
/// `do_teleport` will not allow this atom to teleport
#define TRAIT_NO_TELEPORT "no-teleport"

/// This atom is a secluded location, which is counted as out of bounds.
/// Anything that enters this atom's contents should react if it wants to stay in bounds.
#define TRAIT_SECLUDED_LOCATION "secluded_loc"

#define TRAIT_SILENT_FOOTSTEPS "silent_footsteps"

// MARK: turf traits
/// Prevent mobs on the turf from being affected by anything below that turf, such as a pulse demon going under it. Added by a /obj/structure with creates_cover set to TRUE
#define TRAIT_TURF_COVERED "turf_covered"
///Turf slowdown will be ignored when this trait is added to a turf.
#define TRAIT_TURF_IGNORE_SLOWDOWN "turf_ignore_slowdown"
///Mobs won't slip on a wet turf while it has this trait
#define TRAIT_TURF_IGNORE_SLIPPERY "turf_ignore_slippery"
///Chasms will be safe to cross while they've this trait.
#define TRAIT_CHASM_STOPPED "chasm_stopped"
///The effects of the immerse element will be halted while this trait is present.
#define TRAIT_IMMERSE_STOPPED "immerse_stopped"
///Lava will be safe to cross while it has this trait.
#define TRAIT_LAVA_STOPPED "lava_stopped"

// MARK: mob traits
#define TRAIT_UDDER_FULL "udder_full"
#define TRAIT_GODMODE "godmode"
#define TRAIT_PACIFISM "pacifism"
#define TRAIT_NO_DEATH "nodeath"
#define TRAIT_WATERBREATH "waterbreathing"
#define TRAIT_BLOODCRAWL "bloodcrawl"
#define TRAIT_BLOODCRAWL_EAT "bloodcrawl_eat"
#define TRAIT_JESTER "jester"
#define TRAIT_ELITE_CHALLENGER "elite_challenger"
#define TRAIT_MUTE "mute"
#define TRAIT_DEAF "deaf"
#define TRAIT_SECDEATH "secdeath"
/// Immune to hallucinations entirely.
#define TRAIT_HALLUCINATION_IMMUNE "hallucination_immune"
/// Immune to madness-based hallucinations (used by hallucination_pulse / visible_hallucination_pulse).
#define TRAIT_MADNESS_IMMUNE "madness_immune"
#define TRAIT_AI_UNTRACKABLE "AI_untrackable"
#define TRAIT_NINJA_INVISIBILITY "ninja_invisibility"
/// Does nothing on its own, applied via status effect.
#define TRAIT_STASIS "in_stasis"
/// Makes the owner appear as dead to most forms of medical examination
#define TRAIT_FAKEDEATH "fakedeath"
#define TRAIT_XENO_HOST "xeno_host"	//Tracks whether we're gonna be a baby alien's mummy.
#define TRAIT_LEGION_TUMOUR "legion_tumour" //used in huds for special icon
#define TRAIT_NO_SPELLS "no_spells"	// Used to prevent cast or use any spells
/// Are we immune to shocks?
#define TRAIT_SHOCKIMMUNE "shock_immunity"
#define TRAIT_BATON_RESISTANCE "baton_resistance"
/// Are we immune to specifically tesla / SM shocks?
#define TRAIT_TESLA_SHOCKIMMUNE "tesla_shock_immunity"
/// Are we immune to wet effect
#define TRAIT_WET_IMMUNITY "wet_immunity"
/// This just means that the carbon will always have functional liverless metabolism
#define TRAIT_LIVERLESS_METABOLISM "liverless_metabolism"


/// Makes the user handcuff others faster
#define TRAIT_FAST_CUFFING "fast_cuffing"
/// We place people into a fireman carry quicker than standard
#define TRAIT_QUICK_CARRY "quick-carry"
/// We place people into a fireman carry especially quickly compared to quick_carry
#define TRAIT_QUICKER_CARRY "quicker-carry"
/// Make some build actions quicker
#define TRAIT_QUICK_BUILD "quick-build"
/// Prevents mob from riding mobs when buckled onto something
#define TRAIT_CANT_RIDE "cant_ride"
#define TRAIT_CHUNKYFINGERS "chunkyfingers"	//means that you can't use weapons with normal trigger guards.

/// Means that you can't use weapons with normal trigger guards.
#define TRAIT_NO_GUNS "no_guns"
#define TRAIT_FORCE_DOORS "force_doors"
#define TRAIT_EMOTE_MUTE "emote_mute"
#define TRAIT_IGNORESLOWDOWN "ignoreslow"
#define TRAIT_IGNOREDAMAGESLOWDOWN "ignoredamageslowdown"
#define TRAIT_STRONG_GRABBER "strong_grabber"
#define TRAIT_PUSHIMMUNE "push_immunity"
#define TRAIT_AI_PAUSED "TRAIT_AI_PAUSED"
#define TRAIT_FLATTENED "flattened"

/// Not a genetic obesity but just a mob who overate
#define	TRAIT_FAT "trait_fat"
#define TRAIT_HUSK "husk"
#define TRAIT_SKELETON "skeleton"
#define TRAIT_NO_CLONE "no_clone"
/// Isn't attacked harmfully by blob structures
#define TRAIT_BLOB_ALLY "blob_ally"
/// Objects with this trait are deleted if they fall into chasms, rather than entering abstract storage
#define TRAIT_CHASM_DESTROYED "chasm_destroyed"
/// Objects with this trait can cross chasm safe/
#define TRAIT_CHASM_IGNORED "chasm_ignored"
/// This mob has red glowing eyes with special text upon examination
#define TRAIT_RED_EYES "red_eyes"
/// This mob's hands will glow amber with special text upon examination
#define TRAIT_CLOCK_HANDS "clock_hands"

/// "Magic" trait that blocks the mob from moving or interacting with anything. Used for transient stuff like mob transformations or incorporality in special cases.
/// Will block movement, `Life()` (!!!), and other stuff based on the mob.
#define TRAIT_NO_TRANSFORM "block_transformations"

/// This mob heals from ash tendril
#define TRAIT_HEALS_FROM_ASH_TENDRIL "heals_from_ash_tendril"
/// This mob heals from carp rifts.
#define TRAIT_HEALS_FROM_CARP_RIFTS "heals_from_carp_rifts"
/// This mob heals from hell rifts.
#define TRAIT_HEALS_FROM_HELL_RIFTS "heals_from_hell_rifts"
/// This mob heals from cult pylons.
#define TRAIT_HEALS_FROM_CULT_PYLONS "heals_from_cult_pylons"
/// This mob heals from holy pylons.
#define TRAIT_HEALS_FROM_HOLY_PYLONS "heals_from_holy_pylons"
/// This mob heals from bingle holes.
#define TRAIT_HEALS_FROM_BINGLE_HOLES "heals_from_bingle_holes"
#define TRAIT_CULT_VEIL_SIGHT "cult_veil_sight"
#define TRAIT_CULT_CONCEALED "cult_concealed"
/// This mob heals from swarmer cores.
#define TRAIT_HEALS_FROM_SWARMER_CORES "heals_from_swarmer_cores"

#define TRAIT_LASEREYES "laser_eyes"	//traits that should be properly converted to genetic mutations one day
/// Forces the user to stay unconscious.
#define TRAIT_KNOCKEDOUT "knockedout"
/// Prevents almost all actions, formely know as Stunned.
#define TRAIT_INCAPACITATED "incapacitated"
/// Prevents voluntary movement.
#define TRAIT_IMMOBILIZED "immobilized"
/// Prevents voluntary standing or staying up on its own.
#define TRAIT_FLOORED "floored"
/// Forces user to stay standing
#define TRAIT_FORCED_STANDING "forcedstanding"
/// Prevents usage of manipulation appendages (picking, holding or using items, manipulating storage).
#define TRAIT_HANDS_BLOCKED "handsblocked"
/// Inability to access UI hud elements. Turned into a trait from [MOBILITY_UI] to be able to track sources.
#define TRAIT_UI_BLOCKED "uiblocked"
/// Inability to pull things. Turned into a trait from [MOBILITY_PULL] to be able to track sources.
#define TRAIT_PULL_BLOCKED "pullblocked"
/// This mob is currently looking through a scope, such as binoculars. Prevents other scopes from taking over the view.
#define TRAIT_USER_SCOPED "user_scoped"
/// Abstract condition that prevents movement if being pulled and might be resisted against. Handcuffs and straight jackets, basically.
#define TRAIT_RESTRAINED "restrained"

/// Anti Dual-baton cooldown bypass exploit.
#define TRAIT_IWASBATONED "iwasbatoned"

/// Stops the mob from slipping on water, or banana peels, or pretty much anything that doesn't have [SLIP_IGNORE_NO_SLIP_WATER] set
#define TRAIT_NO_SLIP_WATER "noslip_water"
/// Stops the mob from slipping on permafrost ice (not any other ice) (but anything with [SLIDE_ICE] set)
#define TRAIT_NO_SLIP_ICE "noslip_ice"
/// Stop the mob from sliding around from being slipped, but not the slip part.
/// DOES NOT include ice slips.
#define TRAIT_NO_SLIP_SLIDE "noslip_slide"
/// Stops all slipping and sliding from ocurring
#define TRAIT_NO_SLIP_ALL "noslip_all"
/// Give us unsafe_unwrenching protection
#define TRAIT_GUSTPROTECTION "gustprotection"
/// This mob can strip other mobs.
#define TRAIT_CAN_STRIP "can_strip"
/// Immunity to loss of consciousness (UNCONSCIOUS stat). Applied by the Terminator form effect.
#define TRAIT_UNCONSCIOUS_IMMUNE "unconscious_immune"

/// Unlinks gliding from movement speed, meaning that there will be a delay between movements rather than a single move movement between tiles
#define TRAIT_NO_GLIDE "no_glide"

/// Apply this to make a mob not dense, and remove it when you want it to no longer make them undense, other sorces of undesity will still apply. Always define a unique source when adding a new instance of this!
#define TRAIT_UNDENSE "undense"
/// Holocigar trait to make a mob BADASS
#define TRAIT_BADASS "trait_badass"
/// Mantis blades trait for lunging
#define TRAIT_CANT_LUNGE "cant_lunge"
/// Magmite trait for blast
#define TRAIT_CANT_BLAST "cant_blast"
/// Trait for Mindshield HUD in sec HUDs
#define TRAIT_MINDSHIELD_HUD "mindshield_hud"

/**
 * Traits for ventcrawling.
 * Both give access to ventcrawling, but *_NUDE requires the user to be
 * wearing no clothes and holding no items. If both present, *_ALWAYS
 * takes precedence.
 */
#define TRAIT_VENTCRAWLER_ALWAYS "ventcrawler_always"
#define TRAIT_VENTCRAWLER_NUDE "ventcrawler_nude"
/// Overrides above traits to allow aliens to use their pockets
#define TRAIT_VENTCRAWLER_ALIEN "ventcrawler_alien"
/// If this trait is present all equipped items will be checked for ventcrawling possibilities.
/// Takes precedence over all traits above
#define TRAIT_VENTCRAWLER_ITEM_BASED "ventcrawler_item"

#define TRAIT_VENTCRAWLING_EXIT "ventcrawler_exit"

/// Trait applied when the MMI component is added to an [/obj/item/integrated_circuit]
#define TRAIT_COMPONENT_MMI "component_mmi"

/// Trait applied when an integrated circuit/module becomes undupable
#define TRAIT_CIRCUIT_UNDUPABLE "circuit_undupable"

/// Trait applied when an integrated circuit opens a UI on a player (see list pick component)
#define TRAIT_CIRCUIT_UI_OPEN "circuit_ui_open"

/// Trait applied when the wire bundle component is added to an [/obj/item/integrated_circuit]
#define TRAIT_COMPONENT_WIRE_BUNDLE "component_wire_bundle"

/// Negates our gravity, letting us move normally on floors in 0-g
#define TRAIT_NEGATES_GRAVITY "negates_gravity"
/// We are ignoring gravity
#define TRAIT_IGNORING_GRAVITY "ignores_gravity"
/// We have some form of forced gravity acting on us
#define TRAIT_FORCED_GRAVITY "forced_gravity"
/// Reflection of projectiles like carp
#define TRAIT_DEFLECTS_PROJECTILES "deflects_projectiles"

#define TRAIT_EMP_RESIST "emp_resist"
#define TRAIT_EMP_IMMUNE "emp_immune"
#define TRAIT_IPC_JOINTS_SEALED "ipc_joints_sealed"

// MARK: item traits
/// Trait to toggle Inugami Gloves built-in defibrillator mode
#define TRAIT_DEFIB_BLOCKED "defib_blocked"
/// The items needs two hands to be carried
#define TRAIT_NEEDS_TWO_HANDS "needstwohands"
/// Properly wielded two handed item
#define TRAIT_WIELDED "wielded"
/// This item is currently performing a cleaving attack
#define TRAIT_CLEAVING "cleaving"
/// A transforming item that is actively extended / transformed
#define TRAIT_TRANSFORM_ACTIVE "active_transform"
/// A surgical tool; when in hand in help intent (and with a surgery in progress) won't attack the user
#define TRAIT_SURGICAL "surgical_tool"
/// A surgical tool; when in hand in help intent (and with a surgery in progress) won't attack the user
#define TRAIT_SURGERY_INITIATOR "surgery_initiator"
/// An advanced surgical tool. If a surgical tool has this flag, it will be able to automatically repeat steps until they succeed.
#define TRAIT_ADVANCED_SURGICAL "advanced_surgical"
/// This trait makes it so that an item literally cannot be removed at all, or at least that's how it should be. Only deleted.
#define TRAIT_NODROP "nodrop"
/// cannot be inserted in a storage.
#define TRAIT_NO_STORAGE_INSERT "no_storage_insert"
/// Applied with attachment to the cyberimplant when it is inserted in mob with TRAIT_ADVANCED_CYBERIMPLANTS
#define TRAIT_CYBERIMP_IMPROVED "cyberimp_improved"
/// This item will not be cloned in the experimentator
#define TRAIT_NO_CLONE_IN_EXPERIMENTATOR "no_clone_in_experimentator"
/// Combat exoframe EMP nutrition shield flag
#define TRAIT_COMBAT_EXOFRAME_EMP_SHIELD "combat_exoframe_emp_shield"
/// Item still allows you to examine items while blind and actively held.
#define TRAIT_BLIND_TOOL "blind_tool"
/// A melee weapon, for this items work combat/melee skill damage mod
#define TRAIT_MELEE_WEAPON "melee_weapon"

#define TRAIT_SHRAPNEL "shrapnel"
/// Trait for items that can be attached to tripwire. Dont forget about on_tripwire_trigger(obj/item/tripwire/base, mob/user) proc for each item
#define TRAIT_CAN_ATTACH_TO_TRIPWIRE "tripwire_attachable"

///Movement type traits for movables. See elements/movetype_handler.dm
#define TRAIT_MOVE_GROUND "move_ground"
#define TRAIT_MOVE_FLYING "move_flying"
#define TRAIT_MOVE_VENTCRAWLING "move_ventcrawling"
#define TRAIT_MOVE_FLOATING "move_floating"
#define TRAIT_MOVE_PHASING "move_phasing"
#define TRAIT_MOVE_UPSIDE_DOWN "move_upside_down"
/// Disables the floating animation. See above.
#define TRAIT_NO_FLOATING_ANIM "no-floating-animation"

// MARK: old mutation traits
#define	TRAIT_TELEKINESIS "telekinesis"
#define TRAIT_RESIST_COLD "cold_resistance"
#define TRAIT_RESIST_HEAT "heat_resistance"
#define TRAIT_XRAY "xray"
#define TRAIT_HULK "hulk"
#define TRAIT_CLUMSY "clumsy"
#define TRAIT_OBESITY "obesity"
#define TRAIT_NO_BREATH "no_breath"
#define TRAIT_WINGDINGS "wingdings"
#define TRAIT_NO_FINGERPRINTS "no_fingerprints"
#define TRAIT_DWARF "dwarf"
#define TRAIT_STRONG_MUSCLES "gene_strong"
#define TRAIT_WEAK_MUSCULS "gene_weak"
#define TRAIT_SOBER "sober"
#define TRAIT_PSY_RESIST "psy_resist"	// block remoteview
#define TRAIT_OPEN_MIND "open_mind"	// allows to remote view this mob
#define TRAIT_EMPATHY "empathy"	// allows to see when someone reads your mind
#define TRAIT_COMIC "comic_sans"
#define TRAIT_NEARSIGHTED "nearsighted"
#define TRAIT_BLIND "blind"
#define TRAIT_COLORBLIND "colorblind"
#define TRAIT_WEAK_EARS "weak_ears"

// MARK: old species traits
/// This human mob doesn't bleed
#define TRAIT_NO_BLOOD "no_blood"
/// This human mob will only regenerate blood through the transfusion
#define TRAIT_NO_BLOOD_RESTORE "no_blood_restore"
/// This human mob has non-blood reagent in their veins
#define TRAIT_EXOTIC_BLOOD "exotic_blood"
/// This human mob has lips
#define TRAIT_HAS_LIPS "has_lips"
/// This human mob can passively regenerate small amount of brute and burn damage (0.1, 0.1)
#define TRAIT_HAS_REGENERATION "has_regeneration"
/// This carbon mob can passively regenerate small amount of brute and burn damage
#define TRAIT_HAS_CARBON_REGENERATION "has_carbon_regeneration"
/// This human mob acts like it has no DNA, but it actually has
/// Its dumb I know, we should switch to biotypes already
#define TRAIT_NO_DNA "no_dna"
/// This human cannot be scanned via cloning machine, also stops replica pod cloning
/// Actually it applies the same trait to the human's brain
#define TRAIT_NO_SCAN "no_scan"
/// This human mob will not visually and vocally react to the damage consequences
/// Also allows surgeries without anesthetics
#define TRAIT_NO_PAIN "no_pain"
/// This human mob will not feedback user about the damage done via HUD alerts
#define TRAIT_NO_PAIN_HUD "no_pain_hud"
/// Another biotype thing
#define TRAIT_PLANT_ORIGIN "plant_origin"
/// Another damn biotype
#define TRAIT_NO_INTORGANS "no_internal_organs"
/// This mob is completely immune to viruses and diseases, unless they ignore us
#define TRAIT_VIRUSIMMUNE "virus_immunity"
/// This mob is completely immune to viruses and diseases
#define TRAIT_ABSOLUTE_VIRUSIMMUNE "absolute_virus_immunity"
/// This human mob will not show its species on examine
#define TRAIT_NO_SPECIES_EXAMINE "no_examine"
/// This human mob will never become fat, does not affect genetic obesity
#define TRAIT_NO_FAT "no_fat"
/// This human mob's internal organs will not accumulate germs
#define TRAIT_NO_GERMS "no_germs"
/// This human mob's internal organs will not decay after death
#define TRAIT_NO_DECAY "no_decay"
/// This human mob will not be affected by piercing, such as caltrops, prickles, needles etc.
#define TRAIT_PIERCEIMMUNE "pierce_immunity"
/// This human mob will not be affected by embedding of the thrown items
#define TRAIT_EMBEDIMMUNE "embed_immunity"
/// This human mob will not be affected by fracture effects
#define TRAIT_IGNORE_FRACTURE "ignore_fracture"
/// This human mob will never suffer from the malnutrition
#define TRAIT_NO_HUNGER "no_hunger"
/// This human mob will not obtain additional bonuses/penalties from nutrition level (look at /datum/element/nutrition_effects)
/// Used by these who still has hunger unlike TRAIT_NO_HUNGER
#define TRAIT_NO_NUTRITION_EFFECTS "no_nutrition_effects"
/// This human mob can repats surgeris attempts indefinitely
#define TRAIT_MASTER_SURGEON "master_surgeon"
/// Prohibits the installation of robotic limbs, cybernetic organs, augments
#define TRAIT_NO_ROBOPARTS "no_roboparts"
/// Prohibits the injection of all the biochips, except mindslave and mindshield
#define TRAIT_NO_BIOCHIPS "no_biochips"
/// Prohibits the installation of cybernetic implants
#define TRAIT_NO_CYBERIMPLANTS "no_cyberimplants"
/// Prohibits the installation of the limbs, which do not belong to our species
#define TRAIT_SPECIES_LIMBS "only_species_limbs"
/// Phohibits using the "Book Of Babel"
#define TRAIT_NO_BABEL "cannot_use_babel"
/// Improves the function of some cyberimps for the Grey species
/// Rename and split into several if you want to make a different functionality to another species/etc
#define TRAIT_ADVANCED_CYBERIMPLANTS "advanced_cyberimplants"
/// Any movement of non-item objects or mobs expends stamina (10 run, 5 walk)
#define TRAIT_WEAK_PULLING "weak_pulling"
/// Makes species acid proof(not it's items), affects: acetic, sulfiric, fluorosulfuric acids
#define TRAIT_ACID_PROTECTED "acid_protected"
/// Species with no vocal cords can't speak without translator
#define TRAIT_NO_VOCAL_CORDS "no_vocal_cords"

#define TRAIT_BLOB_ZOMBIFIED "blob_zombified"

#define TRAIT_BLOB_WAS_BURSTED "blob_was_bursted"

#define TRAIT_BEING_OFFERED "offered"

#define TRAIT_TOXIC_FUEL_PROTECTED "toxic_fuel_protected"

#define TRAIT_SLEEPIMMUNE "sleep_immunity"

#define TRAIT_NO_FIRE "nonflammable"

/// Ignore Crew monitor Z levels
#define TRAIT_MULTIZ_SUIT_SENSORS "multiz_suit_sensors"
/// This atom can ignore the "is on a turf" check for simple AI datum attacks, allowing them to attack from bags or lockers as long as any other conditions are met
#define TRAIT_AI_BAGATTACK "bagattack"

#define TRAIT_SPACEWALK "spacewalk"

/// A trait gained by leaning against a wall
#define TRAIT_LEANING "leaning"

/// used for dead mobs that are observing, but should not be afforded all the same platitudes as full ghosts.
/// This is a mind trait because ghosts can be frequently deleted and we want to be sure this sticks.
#define TRAIT_OBSERVING_INVENTORY "observe_inventory"

/// When it's cold you go faster, when it's hotter - slower
#define TRAIT_TEMPERATURE_MOVEMENT "temperature_movement"
/// when pulling you keep your speed same
#define TRAIT_STRONG_PULLING "strong_pulling"

#define TRAIT_FAKE_FIRE "fake_fire"

/// Show what machine/door wires do when held.
#define TRAIT_SHOW_WIRE_INFO "show_wire_info"

#define TRAIT_WIRE_BLIND "wire_blind" // This doesn't block someone from seeing wires or recalling their position, but randomizes name / function to the user

#define TRAIT_DECOY_BRAIN "decoy_brain"

#define TRAIT_BAD_SOUL "bad_soul"

#define TRAIT_NOT_TURRET_GUN "not_turret_gun"

#define TRAIT_BALD "bald"


#define TRAIT_NOSELFIGNITION_HEAD_ONLY "no_selfignition_head_only"
#define TRAIT_XRAY_VISION "xray_vision"
#define TRAIT_THERMAL_VISION "thermal_vision"
#define TRAIT_MESON_VISION "meson_vision"
#define TRAIT_FLASH_PROTECTION "flash_protection"
#define TRAIT_NIGHT_VISION "night_vision"

/// Owner mob sometimes will headbutts airlocks as if it had 60+ braindamage.
#define TRAIT_AIRLOCK_HIT "airlock_hit"

/// If a mob is grasped with force grab
#define TRAIT_FORCE_GRASPED "force_grasped"

/// Anti stun reagent in blood
#define TRAIT_ANTI_STUN_REAGENT "anti_stun_reagent"

/// User will deflect every bola thrown at him
#define TRAIT_DEFLECT_BOLAS "deflect_bolas"

/// Temporally  trait when target tasered
#define TRAIT_TASERED "tasered"

///Immune to the SM / makes you immune to it when worn
#define TRAIT_SUPERMATTER_IMMUNE "supermatter_immune"

/// Used to play an alarm when the gun is out of ammo
#define TRAIT_AMMO_ALARMED "ammo_alarm"

/// Ignores darkness for hearing
#define TRAIT_HEAR_THROUGH_DARKNESS "hear_through_darkness"

/// Ignores darkness for hearing
#define TRAIT_HIJACK "hijack"

//important_recursive_contents traits
/*
 * Used for movables that need to be updated, via COMSIG_ENTER_AREA and COMSIG_EXIT_AREA, when transitioning areas.
 * Use [/atom/movable/proc/become_area_sensitive(trait_source)] to properly enable it. How you remove it isn't as important.
 */
#define TRAIT_AREA_SENSITIVE "area-sensitive"
///every hearing sensitive atom has this trait
#define TRAIT_HEARING_SENSITIVE "hearing_sensitive"
///every object that is currently the active storage of some client mob has this trait
#define TRAIT_ACTIVE_STORAGE "active_storage"

/// If any of the owner's robotic parts are being repaired right now
#define TRAIT_REPAIRING_LIMB "repairing_limb"

/// Mob with this trait will not suffer from radiation effects
#define TRAIT_NO_RADIATION_EFFECTS "no_radiation_effects"

/// Mob with this trait heals from radiation
#define TRAIT_RAD_HEAL "rad_heal"

#define TRAIT_TWOHANDED_BLOCKED "twohandec_blocked"

#define TRAIT_CLEAVE_BLOCKED "cleave_blocked"

/// Block any stamina regeneration for mob
#define TRAIT_BLOCK_STAMINA_REGEN "block_stamina_regen"

/// Block reagent metabolization for mob
#define TRAIT_BLOCK_METABOLIZE "block_metabolize"

#define TRAIT_PRESSURE_VISION "pressure_vision"

/// GLOB trait, applied whenever something in the world wants to use the distortion plane
/// Distortion is an expensive effect, so it's worthwhile to keep it off until we care
#define TRAIT_DISTORTION_IN_USE(z_layer) "distortion_in_use_#[z_layer]"

// MARK: Station Traits
#define STATION_TRAIT_CARP_INFESTATION "station_trait_carp_infestation"
#define STATION_TRAIT_LATE_ARRIVALS "station_trait_late_arrivals"
#define STATION_TRAIT_RANDOM_ARRIVALS "station_trait_random_arrivals"
#define STATION_TRAIT_HANGOVER "station_trait_hangover"
#define STATION_TRAIT_EMPTY_MAINT "station_trait_empty_maint"
#define STATION_TRAIT_BOTS_GLITCHED "station_trait_bot_glitch"
#define STATION_TRAIT_REVOLUTIONARY_TRASHING "station_trait_revolutionary_trashing"
#define STATION_TRAIT_POST_WAR_TRASH "station_trait_post_war_trash"
#define STATION_TRAIT_CRAMPED_INTERNALS "station_trait_cramped_internals"
#define STATION_TRAIT_LOOTED_ARMORY "station_trait_looted_armory"
#define STATION_TRAIT_HITSCAN_ARMORY "station_trait_hitscan_armory"
#define STATION_TRAIT_ACCUMULATOR_RIFLE_ARMORY "station_trait_accumulator_rifle_armory"
#define STATION_TRAIT_AUTOMATIC_LASER_ARMORY "station_trait_automatic_laser_armory"
#define STATION_TRAIT_SPIKED_DRINKS "station_trait_spiked_drinks"
#define STATION_TRAIT_BANANIUM_SHIPMENTS "station_trait_bananium_shipments"
#define STATION_TRAIT_MIMANIUM_SHIPMENTS "station_trait_mimanium_shipments"
#define STATION_TRAIT_UNIQUE_AI "station_trait_unique_ai"
#define STATION_TRAIT_PDA_GLITCHED "station_trait_pda_glitched"
#define STATION_TRAIT_CLASSIC_ASSISTANTS "station_trait_classic_assistants"
#define STATION_TRAIT_BIRTHDAY "station_trait_birthday"
#define STATION_TRAIT_PREMIUM_INTERNALS "station_trait_premium_internals"
#define STATION_TRAIT_FILLED_MAINT "station_trait_filled_maint"
#define STATION_TRAIT_CYBERNETIC_REVOLUTION "station_trait_cybernetic_revolution"
#define STATION_TRAIT_MEDBOT_MANIA "station_trait_medbot_mania"
#define STATION_TRAIT_UPGRADED_ARMORY "station_trait_upgraded_armory"
#define STATION_TRAIT_GREEN_ENERGY "station_trait_green_energy"
#define STATION_TRAIT_OUTDATED_HARDSUITS "station_trait_outdated_hardsuits"
#define STATION_TRAIT_UNNATURAL_ATMOSPHERE "station_trait_unnatural_atmosphere"

// MARK: Radiation
/// Marks that this object is irradiated
#define TRAIT_IRRADIATED "irradiated"
/// Immune to being irradiated
#define TRAIT_RADIMMUNE "rad_immunity"
/// Harmful radiation effects, the toxin damage and the burns, will not occur while this trait is active
#define TRAIT_HALT_RADIATION_EFFECTS "halt_radiation_effects"
/// This clothing protects the user from radiation.
/// This should not be used on clothing_traits, but should be applied to the clothing itself.
#define TRAIT_RADIATION_PROTECTED_CLOTHING "radiation_protected_clothing"
/// Whether or not this item will allow the radiation SS to go through standard
/// radiation processing as if this wasn't already irradiated.
/// Basically, without this, COMSIG_IN_RANGE_OF_IRRADIATION won't fire once the object is irradiated.
#define TRAIT_BYPASS_EARLY_IRRADIATED_CHECK "radiation_bypass_early_irradiated_check"

// MARK: Metabolism
// Various jobs on the station have historically had better reactions
// to various drinks and foodstuffs. Security liking donuts is a classic
// example. Through years of training/abuse, their livers have taken
// a liking to those substances. Steal a sec officer's liver, eat donuts good.

// These traits are applied to /obj/item/organ/internal/liver
#define TRAIT_BALLMER_SCIENTIST "ballmer_scientist"
#define TRAIT_COMEDY_METABOLISM "comedy_metabolism"
#define TRAIT_CORONER_METABOLISM "coroner_metabolism"
#define TRAIT_CULINARY_METABOLISM "culinary_metabolism"
#define TRAIT_ENGINEER_METABOLISM "engineer_metabolism"
#define TRAIT_HUMAN_AI_METABOLISM "human_ai_metabolism"
#define TRAIT_LAW_ENFORCEMENT_METABOLISM "law_enforcement_metabolism"
#define TRAIT_MAINTENANCE_METABOLISM "maintenance_metabolism"
#define TRAIT_MEDICAL_METABOLISM "medical_metabolism"
#define TRAIT_PRETENDER_ROYAL_METABOLISM "pretender_royal_metabolism"
#define TRAIT_ROYAL_METABOLISM "royal_metabolism"

/// Trait used to ensure that things don't get animated as falling in multiple times
#define TRAIT_FALLING_INTO_BINGLE_HOLE "falling_into_bingle_pit"

/// Immune to being afflicted by time stop (spell)
#define TRAIT_TIME_STOP_IMMUNE "time_stop_immune"

#define TRAIT_LUNGE_HAS_ATTACKED "trait_lunge_has_attacked"

// prevents explosion implants from auto activating upon death
#define TRAIT_PREVENT_IMPLANT_AUTO_EXPLOSION "prevent_implant_auto_explosion"

/// Mob is an echolocator
#define TRAIT_ECHOLOCATOR "echolocator"

/// eignore blindness or blurriness or nearsightedness
#define TRAIT_SIGHT_BYPASS "perfect_sight"

// MARK: Hud traits
/// This hud is owned by a client with an open escape menu
#define TRAIT_ESCAPE_MENU_OPEN "escape_menu_open"
/// This hud has parallax displayed on it
#define TRAIT_PARALLAX_DISPLAYED "parallax_displayed"

/// If a human has a fracture in their legs or feet (for optimization)
#define TRAIT_FRACTURE_FALL "fracture_fall"
/// Suppression implant trait
#define TRAIT_MARTIAL_ARTS_SUPPRESSED "martial_arts_suppressed"

///Trait applied to turf blocked by a containment field
#define TRAIT_CONTAINMENT_FIELD "containment_field"

/// Prevents the projectile itself from ricocheting.
#define TRAIT_NO_RICOCHET "no_ricochet"

#define TRAIT_FACING_TO_MOUSE "facing_to_mouse"

/// An item is ALWAYS considered baseline reachable and will pipe into CanBeReached().
#define TRAIT_SKIP_BASIC_REACH_CHECK "skip_basic_reach_check"

/// The mob has an active mime vow of silence, and thus is unable to speak and has other mime things going on
#define TRAIT_MIMING "miming"

/// This atom can have spells cast from it if a mob is within it
/// This means the "caster" of the spell is changed to the mob's loc
/// Note this doesn't mean all spells are guaranteed to work or the mob is guaranteed to cast
#define TRAIT_CASTABLE_LOC "castable_loc"

/// Needs above trait to work.
/// This trait makes it so that any cast spells will attempt to transfer to the location's location.
/// For example, a heretic inside the haunted blade's spells would emanate from the mob wielding the sword.
#define TRAIT_SPELLS_TRANSFER_TO_LOC "spells_transfer_to_loc"

#define TRAIT_GUN_BURST_FIRING "burst_firing"

/// Does the mob ignore elevation? (e.g. xeno larvas on hiding)
#define TRAIT_IGNORE_ELEVATION "ignore_elevation"
/// Is the mob currently elevated? (eg standing on a table)
#define TRAIT_MOB_ELEVATED "mob_elevated"

/// From [/datum/element/elevation] for purpose of checking if the object causes things in its turf to become elevated
#define TRAIT_ELEVATING_OBJECT "elevating_object"
/// From [/datum/element/elevation_core] for purpose of checking if the turf has the trait from an instance of the element
#define TRAIT_ELEVATED_TURF "elevated_turf"

/// Climbable trait, given and taken by the climbable element when added or removed. Exists to be easily checked via HAS_TRAIT().
#define TRAIT_CLIMBABLE "trait_climbable"

/// Trait which lets you clamber over a barrier
#define TRAIT_FENCE_CLIMBER "can_climb_fences"

/// Trait that means you are capable of holding items in some form
#define TRAIT_CAN_HOLD_ITEMS "can_hold_items"

///Attached to objects currently on tables and such, allowing them to walk on other objects without the climbing delay
#define TRAIT_ON_CLIMBABLE "on_climbable"

#define TRAIT_DISK_VERIFIER "disk-verifier"

/// Trait which means whatever has this is dancing by a dance machine
#define TRAIT_DISCO_DANCER "disco_dancer"

#define TRAIT_MINE_TRIGGERER "mine_triggerer"

#define TRAIT_GIVE_READY "give_ready"

#define TRAIT_NO_WIZARD_CLOTHES "no_wizard_clothes"

/// Mob has fov applied to it
#define TRAIT_FOV_APPLIED "fov_applied"

/// Used for managing KEEP_TOGETHER in [/atom/var/appearance_flags]
#define TRAIT_KEEP_TOGETHER "keep-together"

///Trait given to a mob with a ckey currently in a temporary body, allowing people to know someone will re-enter the round later.
#define TRAIT_MIND_TEMPORARILY_GONE "temporarily_gone"

/// Similar trait given to temporary bodies inhabited by players
#define TRAIT_TEMPORARY_BODY "temporary_body"

///Deathmatch traits
#define TRAIT_DEATHMATCH_EXPLOSIVE_IMPLANTS "deathmath_explosive_implants"

/// Marks an atom when the cleaning of it is first started, so that the cleaning overlay doesn't get removed prematurely
#define TRAIT_CURRENTLY_CLEANING "currently_cleaning"

/// Apply to movables to say "hey, this movable is technically flat on the floor, so it'd be mopped up by a mop"
#define TRAIT_MOPABLE "mopable"

#define TRAIT_EVIL "evil"

/// Mobs with this trait do care about a few grisly things, such as digging up graves. They also really do not like bringing people back to life or tending wounds, but love autopsies and amputations.
#define TRAIT_MORBID "morbid"

/// Mobs that hate showers, being sprayed with water etc.
#define TRAIT_WATER_HATER "water_hater"
/// Improved boons from showers and some features centered around water, should also suppress TRAIT_WATER_HATER
#define TRAIT_WATER_ADAPTATION "water_adaptation"

/// If this movable is currently treading in a turf with the immerse element.
#define TRAIT_IMMERSED "immersed"
/// Mob doesn't take stamina damage from deep water and doesn't get slowdown from swimming
#define TRAIT_SWIMMER "swimmer"

/// Mob doesn't take oxygen damage in deep water
#define TRAIT_NODROWN "amphibious"

/// Trait given to objects with the wallmounted component
#define TRAIT_WALLMOUNTED "wallmounted"

/// Makes an item active, this is generally used by energy based weapons or toggle based items.
#define TRAIT_ITEM_ACTIVE "item_active"

#define TRAIT_HAS_ANTAG_SKILLS "has_antag_skills"

/// A general trait for tracking whether a zombie owned the organ or limb
#define TRAIT_I_WANT_BRAINS_ORGAN "zombie_organ"

#define TRAIT_PLAGUE_ZOMBIE "plague_zombie" // For checking if this is a wizard plague zombie

#define TRAIT_ATTACK_ON_THROW_IMPACT "attack_on_throw_impact"

#define TRAIT_NECROMANT_CURSED "necromant_cursed"

#define TRAIT_I_WANT_BRAINS "mob_zombie" // A general trait for tracking if the mob is a zombie.
#define TRAIT_NON_INFECTIOUS_ZOMBIE "non_infectious_zombie" // A trait for checking if a zombie shouldn't be able to infect other people
#define TRAIT_NPC_ZOMBIE "npc_zombie" // A trait for checking if a zombie should act like an NPC and attack
#define TRAIT_ABSTRACT_HANDS "abstract_hands" // Mobs with this trait can only pick up abstract items.
#define TRAIT_LANGUAGE_LOCKED "language_locked" // cant add/remove languages until removed (excludes babel because fuck everything i guess)
/// The mob is holy and resistance to cult magic
#define TRAIT_HOLY "holy"
/// This mob is antimagic, and immune to spells / cannot cast spells
#define TRAIT_ANTIMAGIC "anti_magic"
/// This allows a person who has antimagic to cast spells without getting blocked
#define TRAIT_ANTIMAGIC_NO_SELFBLOCK "anti_magic_no_selfblock"
/// This mob recently blocked magic with some form of antimagic
#define TRAIT_RECENTLY_BLOCKED_MAGIC "recently_blocked_magic"

/// Trait that allows an item to perform holy rites akin to a nullrod
#define TRAIT_NULLROD_ITEM "nullrod_item"

/// Trait that allows mob use lootpanel without checks
#define TRAIT_LOOTPANEL_ACTIVE "lootpanel_active"

#define TRAIT_ANOSMIA "anosmia"

#define TRAIT_NO_BREATHLESS_DAMAGE "spacebreathing"

#define TRAIT_KEEN_NOSE "keen_nose"

#define TRAIT_TOXINLOVER "toxinlover"

/// Mob is immune to toxin damage
#define TRAIT_TOXIMMUNE "toxin_immune"

#define TRAIT_STRONG_STOMACH "strong_stomach"

/// Trait for when you can no longer gain body heat
#define TRAIT_HYPOTHERMIC "body_hypothermic"

/// Mob does not regulate core temperature
#define TRAIT_COLD_BLOODED "cold_blooded"

#define TRAIT_MEPHEDRONE_ADAPTED "mephedrone_adapted" // Trait that changes the ending effects of twitch leaving your system
#define TRAIT_NOKNOCKDOWNSLOWDOWN "noknockdownslowdown" //If this person has this trait, they are not slowed via knockdown, but they can be hit by bullets like a self knockdown

#define TRAIT_ASH_WALKER "ashwalker"
#define TRAIT_BURNT_WINGS "burnt_wings"

/// Moth wings are currently spread. Added/removed only by toggle_wings().
#define TRAIT_WINGS_OPEN "wings_open"
