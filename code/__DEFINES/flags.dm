#define ALL (~0) //For convenience.
#define NONE 0

/* Directions */
///All the cardinal direction bitflags.
#define ALL_CARDINALS (NORTH|SOUTH|EAST|WEST)

// Flags for the flags var on /atom
/// Conducts electricity (metal etc.)
#define CONDUCT (1<<0)
/// Atom has priority to check when entering or leaving turfs
#define ON_BORDER (1<<1)
/// Self explanatory, prevents any clicks through ourselves
#define PREVENT_CLICK_UNDER (1<<2)
/// Сould this item be suitable as a ricochet target?
#define CHECK_RICOCHET (1<<3)
/// Whether this atom prevents light from being attached
#define BLOCKS_LIGHT (1<<4)
/// Whether this atom is only a hologram object
#define HOLOGRAM (1<<5)
/// Was this spawned by an admin? used for stat tracking stuff.
#define ADMIN_SPAWNED (1<<6)
/// Whether /atom/Initialize() has already run for the object
#define INITIALIZED (1<<7)
/// Does the supermatter skip over this atom?
#define SUPERMATTER_IGNORES (1<<8)
/// This atom always returns its turf in get_turf_pixel instead of the turf from its offsets
#define IGNORE_TURF_PIXEL_OFFSET (1<<9)
/// If this atom has experienced a decal element "init finished" sourced appearance update
/// We use this to ensure stacked decals don't double up appearance updates for no reason
/// Flag as an optimization, don't make this a trait without profiling
/// Yes I know this is a stupid flag, no you can't take him from me
#define DECAL_INIT_UPDATE_EXPERIENCED (1<<10)
/// Whether or not this atom shows screentips when hovered over
#define NO_SCREENTIPS (1<<11)
/// This atom does not need to generate its own preview icon for GAGS
#define NO_NEW_GAGS_PREVIEW (1<<12)
/// Whether or not this atom has contextual screentips when hovered OVER
#define HAS_CONTEXTUAL_SCREENTIPS (1<<13)
/// Should this object be unpaintable?
#define UNPAINTABLE (1<<14)
/// Whether or not this atom is storing contents for a disassociated storage object
#define HAS_DISASSOCIATED_STORAGE_1 (1<<16)

// Update flags for [/atom/proc/update_appearance]
/// Update the atom's name
#define UPDATE_NAME (1<<0)
/// Update the atom's desc
#define UPDATE_DESC (1<<1)
/// Update the atom's icon state
#define UPDATE_ICON_STATE (1<<2)
/// Update the atom's overlays
#define UPDATE_OVERLAYS (1<<3)
/// Update the atom's greyscaling
#define UPDATE_GREYSCALE (1<<4)
/// Update the atom's icon
#define UPDATE_ICON (UPDATE_ICON_STATE|UPDATE_OVERLAYS)

/// If the thing can reflect light (lasers/energy)
#define RICOCHET_SHINY (1<<0)
/// If the thing can reflect matter (bullets/bomb shrapnel)
#define RICOCHET_HARD (1<<1)
/// If the thing can reflect ballistic bullets with low chance
#define RICOCHET_BALLISTIC (1<<2)
/// If the thing can reflect special weapons type
#define RICOCHET_SPECIAL (1<<3)

//Reagent flags
#define REAGENT_NOREACT (1<<0)

//Species clothing flags
#define HAS_UNDERWEAR 1
#define HAS_UNDERSHIRT 2
#define HAS_SOCKS 4

//Species Body Flags
#define HAS_HEAD_ACCESSORY (1<<0)
#define HAS_TAIL (1<<1)
#define TAIL_OVERLAPPED (1<<2)
#define HAS_SKIN_TONE (1<<3)
#define HAS_ICON_SKIN_TONE (1<<4)
#define HAS_SKIN_COLOR (1<<5)
#define HAS_HEAD_MARKINGS (1<<6)
#define HAS_BODY_MARKINGS (1<<7)
#define HAS_TAIL_MARKINGS (1<<8)
#define TAIL_WAGGING (1<<9)
#define NO_EYES (1<<10)
#define HAS_ALT_HEADS (1<<11)
#define HAS_WING (1<<12)
#define HAS_BODYACC_COLOR (1<<13)
#define BALD (1<<14)
#define ALL_RPARTS (1<<15)
#define HAS_HAIR (1<<16)

//Pre-baked combinations of the above body flags
#define HAS_BODY_ACCESSORY (HAS_TAIL|HAS_WING)
#define HAS_MARKINGS (HAS_HEAD_MARKINGS|HAS_BODY_MARKINGS|HAS_TAIL_MARKINGS)

//Species Diet Flags
#define DIET_CARN 1
#define DIET_OMNI 2
#define DIET_HERB 4

//bitflags for door switches.
#define OPEN (1<<0)
#define IDSCAN (1<<1)
#define BOLTS (1<<2)
#define SHOCK (1<<3)
#define SAFE (1<<4)

/**
 * These defines are used specifically with the atom/pass_flags bitmask
 * the atom/checkpass() proc uses them (tables will call movable atom checkpass(PASSTABLE) for example)
 */
// flags for pass_flags
/// Allows you to pass over tables.
#define PASSTABLE (1<<0)
/// Allows you to pass over glass(this generally includes anything see-through that's glass-adjacent, ie. windows, windoors, airlocks with glass, etc.)
#define PASSGLASS (1<<1)
/// Allows you to pass over grilles.
#define PASSGRILLE (1<<2)
/// Allows you to pass over blob tiles.
#define PASSBLOB (1<<3)
/// Allows you to pass over mobs.
#define PASSMOB (1<<4)
/// Let thrown things past us. **ONLY MEANINGFUL ON pass_flags_self!**
#define LETPASSTHROW (1<<5)
/// Allows you to pass over machinery, ie. vending machines, computers, protolathes, etc.
#define PASSMACHINE (1<<6)
/// Allows you to pass over structures, ie. racks, tables(if you don't already have PASSTABLE), etc.
#define PASSSTRUCTURE (1<<7)
/// Allows you to pass over plastic flaps, often found at cargo or MULE dropoffs.
#define PASSFLAPS (1<<8)
/// Allows you to pass over fences.
#define PASSFENCE (1<<9)
/// Allows you to pass over airlocks and mineral doors.
#define PASSDOOR (1<<10)
/// Allows you to pass over vehicles, ie. mecha, secways, the pimpin' ride, etc.
#define PASSVEHICLE (1<<11)
/// Allows you to pass over dense items.
#define PASSITEM (1<<12)
/// Do not intercept click attempts during Adjacent() checks. See [turf/proc/ClickCross]. **ONLY MEANINGFUL ON pass_flags_self!**
#define LETPASSCLICKS (1<<13)
/// Allows projectiles to pass through.
#define PASSPROJECTILE (1<<14)

#define PASSEVERYTHING (PASSTABLE|PASSGLASS|PASSGRILLE|PASSBLOB|PASSMOB|LETPASSTHROW|PASSMACHINE|PASSSTRUCTURE|PASSFLAPS|PASSFENCE|PASSDOOR|PASSVEHICLE|PASSITEM|LETPASSCLICKS|PASSPROJECTILE)

//Movement Types
#define GROUND (1<<0)
#define FLYING (1<<1)
#define VENTCRAWLING (1<<2)
#define FLOATING (1<<3)
/// When moving, will Cross() everything, but won't stop or Bump() anything.
#define PHASING (1<<4)
/// The mob is walking on the ceiling. Or is generally just, upside down.
#define UPSIDE_DOWN (1<<5)

/// Combination flag for movetypes which, for all intents and purposes, mean the mob is not touching the ground
#define MOVETYPES_NOT_TOUCHING_GROUND (FLYING|FLOATING|UPSIDE_DOWN)
/// Trait source for stuff movetypes applies
#define SOURCE_MOVETYPES "movetypes"

// for /datum/var/datum_flags
#define DF_USE_TAG (1<<0)
#define DF_VAR_EDITED (1<<1)
#define DF_ISPROCESSING (1<<2)
#define DF_UID_INVALID (1<<3)
/// Set on datums that should be tracked by the event logger.
#define DF_EVLOGGING (1<<4)

//TURF FLAGS
/// If a turf cant be jaunted through.
#define NOJAUNT (1<<0)
/// If a turf is an usused reservation turf awaiting assignment
#define UNUSED_RESERVATION_TURF (1<<1)
/// If a turf is a reserved turf
#define RESERVATION_TURF (1<<2)
/// Blocks lava rivers being generated on the turf.
#define NO_LAVA_GEN (1<<3)
/// Blocks ruins spawning on the turf.
#define NO_RUINS (1<<4)

//AREA FLAGS
/// If false, loading multiple maps with this area type will create multiple instances.
#define UNIQUE_AREA (1<<0)
/// If mining tunnel generation is allowed in this area
#define CAVES_ALLOWED (1<<1)
/// If flora are allowed to spawn in this area randomly through tunnel generation
#define FLORA_ALLOWED (1<<2)
/// If mobs can be spawned by natural random generation
#define MOB_SPAWN_ALLOWED (1<<3)
/// If megafauna can be spawned by natural random generation
#define MEGAFAUNA_SPAWN_ALLOWED (1<<4)
/// If blobs can spawn there and if it counts towards their score.
#define BLOBS_ALLOWED (1<<5)
/// If blobs can spawn there and if it counts towards their score.
#define MORTAR_ALLOWED (1<<6)
// Is the zone suitable for an objective? Take a look at /datum/objective/proc/select_area_for_spawn()
#define OBJECTIVE_SPAWN_ALLOWED (1<<7)

//ORGAN TYPE FLAGS
#define AFFECT_ROBOTIC_ORGAN (1<<0)
#define AFFECT_ORGANIC_ORGAN (1<<1)
#define AFFECT_ALL_ORGANS (AFFECT_ROBOTIC_ORGAN | AFFECT_ORGANIC_ORGAN)
#define AFFECT_EXTERNAL_ORGANS (1<<2)
#define AFFECT_INTERNAL_ORGANS (1<<3)
#define AFFECT_BOTH_ORGANS (AFFECT_EXTERNAL_ORGANS | AFFECT_INTERNAL_ORGANS)

//Combinations of flags for proc get_damaged_organs()
#define AFFECT_ROBOTIC_EXTERNAL_PARTS (AFFECT_ROBOTIC_ORGAN | AFFECT_EXTERNAL_ORGANS)
#define AFFECT_ORGANIC_EXTERNAL_PARTS (AFFECT_ORGANIC_ORGAN | AFFECT_EXTERNAL_ORGANS)
#define AFFECT_ROBOTIC_INTERNAL_PARTS (AFFECT_ROBOTIC_ORGAN | AFFECT_INTERNAL_ORGANS)
#define AFFECT_ORGANIC_INTERNAL_PARTS (AFFECT_ORGANIC_ORGAN | AFFECT_INTERNAL_ORGANS)
#define AFFECT_ALL_EXTERNAL_PARTS (AFFECT_ALL_ORGANS | AFFECT_EXTERNAL_ORGANS)
#define AFFECT_ALL_INTERNAL_PARTS (AFFECT_ALL_ORGANS | AFFECT_INTERNAL_ORGANS)
#define AFFECT_ALL_PARTS (AFFECT_ALL_ORGANS | AFFECT_BOTH_ORGANS)
#define AFFECT_ALL_ROBOTIC_PARTS (AFFECT_ROBOTIC_ORGAN | AFFECT_BOTH_ORGANS)
#define AFFECT_ALL_ORGANIC_PARTS (AFFECT_ORGANIC_ORGAN | AFFECT_BOTH_ORGANS)

//Fire and Acid stuff, for resistance_flags
#define LAVA_PROOF (1<<0)
/// 100% immune to fire damage (but not necessarily to lava or heat)
#define FIRE_PROOF (1<<1)
/// atom is flammable and can have the burning component
#define FLAMMABLE (1<<2)
/// currently burning
#define ON_FIRE (1<<3)
/// acid can't even appear on it, let alone melt it.
#define UNACIDABLE (1<<4)
/// acid stuck on it doesn't melt it.
#define ACID_PROOF (1<<5)
/// doesn't take damage
#define INDESTRUCTIBLE (1<<6)
/// can't be frozen
#define FREEZE_PROOF (1<<7)
/// malf cannot blow certain things
#define NO_MALF_EFFECT (1<<8)
/// saves from super hairgrowium shenanigans
#define NO_MOUSTACHING (1<<9)

#define MEAT (1<<0)
#define VEGETABLES (1<<1)
#define RAW (1<<2)
#define JUNKFOOD (1<<3)
#define GRAIN (1<<4)
#define FRUIT (1<<5)
#define DAIRY (1<<6)
#define FRIED (1<<7)
#define ALCOHOL (1<<8)
#define SUGAR (1<<9)
#define EGG (1<<10)
#define GROSS (1<<11)
#define TOXIC (1<<12)

///Food preference enums
#define FOOD_LIKED 1
#define FOOD_DISLIKED 2
#define FOOD_TOXIC 3

GLOBAL_LIST_INIT(bitflags, list(1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768))
GLOBAL_LIST_INIT(more_bitflags, list(1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536, 131072, 262144, 524288))

//Mob mobility var flags
/// can move
#define MOBILITY_MOVE (1<<0)
/// can, and is, standing up
#define MOBILITY_STAND (1<<1)
/// can pickup items
#define MOBILITY_PICKUP (1<<2)
/// can hold and use items
#define MOBILITY_USE (1<<3)
/// can use interfaces like machinery
#define MOBILITY_UI (1<<4)
/// can use storage item
#define MOBILITY_STORAGE (1<<5)
/// can pull things
#define MOBILITY_PULL (1<<6)
/// can rest
#define MOBILITY_REST (1<<7)
/// can lie down
#define MOBILITY_LIEDOWN (1<<8)

#define MOBILITY_FLAGS_DEFAULT (MOBILITY_MOVE|MOBILITY_STAND|MOBILITY_PICKUP|MOBILITY_USE|MOBILITY_UI|MOBILITY_STORAGE|MOBILITY_PULL)
#define MOBILITY_FLAGS_CARBON_DEFAULT (MOBILITY_MOVE|MOBILITY_STAND|MOBILITY_PICKUP|MOBILITY_USE|MOBILITY_UI|MOBILITY_STORAGE|MOBILITY_PULL|MOBILITY_REST|MOBILITY_LIEDOWN)
#define MOBILITY_FLAGS_REST_CAPABLE_DEFAULT (MOBILITY_MOVE|MOBILITY_STAND|MOBILITY_PICKUP|MOBILITY_USE|MOBILITY_UI|MOBILITY_STORAGE|MOBILITY_PULL|MOBILITY_REST|MOBILITY_LIEDOWN)

///Object will protect itself.
#define EMP_PROTECT_SELF (1<<0)
///Object will protect its contents from being EMPed.
#define EMP_PROTECT_CONTENTS (1<<1)
///Object will protect its wiring from being EMPed.
#define EMP_PROTECT_WIRES (1<<2)
///Don't indicate EMP protection in object examine text.
#define EMP_NO_EXAMINE (1<<3)

///Protects against all EMP types.
#define EMP_PROTECT_ALL (EMP_PROTECT_SELF | EMP_PROTECT_CONTENTS | EMP_PROTECT_WIRES)

// timed_action_flags parameter for [/proc/do_after()]
/// Can do the action even if mob moves location.
#define DA_IGNORE_USER_LOC_CHANGE (1<<0)
/// If we are checking for mob's loc change space drift will be ignored.
#define DA_IGNORE_SPACE_DRIFT (1<<1)
/// Can do the action even if the target moves location.
#define DA_IGNORE_TARGET_LOC_CHANGE (1<<2)
/// Can do the action even if the user is UNCONSCIOUS or DEAD.
#define DA_IGNORE_CONSCIOUSNESS (1<<3)
/// Can do the action even if the user is lying.
#define DA_IGNORE_LYING (1<<4)
/// Can do the action even if the user is restrained.
#define DA_IGNORE_RESTRAINED (1<<5)
/// Can do the action even if the user is incapacitated (weakened/stunned/stamcrited/paralyzed/sleeping).
#define DA_IGNORE_INCAPACITATED (1<<6)
/// Can do the action even if the item is no longer being held.
#define DA_IGNORE_HELD_ITEM (1<<7)
/// If actively held item is cyborg gripper we will not check whether its empty during the process.
#define DA_IGNORE_EMPTY_GRIPPER (1<<8)
/// Used to prevent important slowdowns to be modified by mob's actions slowdown
#define DA_IGNORE_SLOWDOWNS (1<<9)
/// Cancel the action if the user does another action (mainly via clicking)
#define DA_DO_AFTER_CHECK_NEXT_MOVE (1<<10)

/// All ignore flags considered as default old do_after behavior.
#define DEFAULT_DOAFTER_IGNORE (DA_IGNORE_LYING|DA_IGNORE_RESTRAINED)

#define MAX_BITFIELD_SIZE 24

//alternate appearance flags
#define AA_TARGET_SEE_APPEARANCE (1<<0)
#define AA_MATCH_TARGET_OVERLAYS (1<<1)

#define KEEP_TOGETHER_ORIGINAL "keep_together_original"

/// Setter for KEEP_TOGETHER to allow for multiple sources to set and unset it
#define ADD_KEEP_TOGETHER(x, source) \
	if((x.appearance_flags & KEEP_TOGETHER) && !HAS_TRAIT(x, TRAIT_KEEP_TOGETHER)) ADD_TRAIT(x, TRAIT_KEEP_TOGETHER, KEEP_TOGETHER_ORIGINAL); \
	ADD_TRAIT(x, TRAIT_KEEP_TOGETHER, source); \
	x.appearance_flags |= KEEP_TOGETHER

#define REMOVE_KEEP_TOGETHER(x, source)\
	REMOVE_TRAIT(x, TRAIT_KEEP_TOGETHER, source);\
	if(HAS_TRAIT_FROM_ONLY(x, TRAIT_KEEP_TOGETHER, KEEP_TOGETHER_ORIGINAL))\
		REMOVE_TRAIT(x, TRAIT_KEEP_TOGETHER, KEEP_TOGETHER_ORIGINAL);\
	else if(!HAS_TRAIT(x, TRAIT_KEEP_TOGETHER))\
		x.appearance_flags &= ~KEEP_TOGETHER

//gun flags
#define GUN_AMMO_COUNTER (1<<0)

//EMP flags
///Object will protect itself.
#define EMP_PROTECT_SELF (1<<0)
///Object will protect its contents from being EMPed.
#define EMP_PROTECT_CONTENTS (1<<1)
///Object will protect its wiring from being EMPed.
#define EMP_PROTECT_WIRES (1<<2)
///Don't indicate EMP protection in object examine text.
#define EMP_NO_EXAMINE (1<<3)

///Protects against all EMP types.
#define EMP_PROTECT_ALL (EMP_PROTECT_SELF | EMP_PROTECT_CONTENTS | EMP_PROTECT_WIRES)
