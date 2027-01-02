// Organ defines.
#define ORGAN_BROKEN (1<<0)
#define ORGAN_ROBOT (1<<1)
#define ORGAN_SPLINTED (1<<2)
#define ORGAN_DEAD (1<<3)
#define ORGAN_MUTATED (1<<4)
#define ORGAN_INT_BLEED (1<<5)
#define ORGAN_DISFIGURED (1<<6)

#define PROCESS_ACCURACY 10

#define DROPLIMB_SHARP 0
#define DROPLIMB_BLUNT 1
#define DROPLIMB_BURN 2

#define TOXIN_TO_INTERNAL_DAMAGE_MULTIPLIER 2 // coefficient wich defines ratio of toxin into internal organs damage transfer

#define LEFT 1
#define RIGHT 2

#define SPLINT_LIFE 2000 //number of steps splints stay on

//Pulse levels, very simplified
#define PULSE_NONE 0 //so !M.pulse checks would be possible
#define PULSE_SLOW 1 //<60 bpm
#define PULSE_NORM 2 //60-90 bpm
#define PULSE_FAST 3 //90-120 bpm
#define PULSE_2FAST 4 //>120 bpm
#define PULSE_THREADY 5 //occurs during hypovolemic shock
//feel free to add shit to lists below

//proc/get_pulse methods
#define GETPULSE_HAND 0 //less accurate (hand)
#define GETPULSE_TOOL 1 //more accurate (med scanner, sleeper, etc)

#define HUMAN_STRIP_DELAY 40 //takes 40ds = 4s to strip someone.
#define ALIEN_SELECT_AFK_BUFFER 1 // How many minutes that a person can be AFK before not being allowed to be an alien.
#define SHOES_SLOWDOWN 0 // How much shoes slow you down by default. Negative values speed you up

#define DISGUST_LEVEL_MAXEDOUT 150 STATUS_EFFECT_CONSTANT
#define DISGUST_LEVEL_DISGUSTED 75 STATUS_EFFECT_CONSTANT
#define DISGUST_LEVEL_VERYGROSS 50 STATUS_EFFECT_CONSTANT
#define DISGUST_LEVEL_GROSS 25 STATUS_EFFECT_CONSTANT

//Mob attribute defaults.
#define DEFAULT_MARKING_STYLES list("head" = "None", "body" = "None", "tail" = "None") //Marking styles. Use instead of initial() for m_styles.
#define DEFAULT_MARKING_COLOURS list("head" = "#000000", "body" = "#000000", "tail" = "#000000") //Marking colours. Use instead of initial() for m_colours.

#define OXYCONCEN_PLASMEN_IGNITION 0.5 //Moles of oxygen in the air needed to light up a poorly clothed Plasmaman. Same as LINDA requirements for plasma burning.

////////REAGENT STUFF////////
// How many units of reagent are consumed per tick, by default.
#define  REAGENTS_METABOLISM 0.4
#define REAGENTS_EFFECT_MULTIPLIER (REAGENTS_METABOLISM / 0.4) // By defining the effect multiplier this way, it'll exactly adjust all effects according to how they originally were with the 0.4 metabolism
#define REM REAGENTS_EFFECT_MULTIPLIER //! Shorthand for the above define for ease of use in equations and the like

// Factor of how fast mob nutrition decreases
#define HUNGER_FACTOR 0.1

// Factor of how fast vampire nutrition decreases
#define HUNGER_FACTOR_VAMPIRE 0.1

// Taste sensitivity - lower is more sensitive
// Represents the minimum portion of total taste the mob can sense
#define TASTE_SENSITIVITY_NORMAL 15
#define TASTE_SENSITIVITY_SHARP 10
#define TASTE_SENSITIVITY_DULL 25
#define TASTE_SENSITIVITY_NO_TASTE 101

// Reagent type flags, defines the types of mobs this reagent will affect and the types of reagents this mob will metabolize
#define ORGANIC (1<<0)
#define SYNTHETIC (1<<1)

// Reagent tag flags, define reagent behaviour (now use only for anti-stun reagents)
#define REAGENT_TAG_ANTI_STUN (1<<0)

// Appearance change flags
#define APPEARANCE_UPDATE_DNA (1<<0)
#define APPEARANCE_RACE (1<<1|APPEARANCE_UPDATE_DNA)
#define APPEARANCE_GENDER (1<<2|APPEARANCE_UPDATE_DNA)
#define APPEARANCE_SKIN (1<<3)
#define APPEARANCE_HAIR (1<<4)
#define APPEARANCE_HAIR_COLOR (1<<5)
#define APPEARANCE_SECONDARY_HAIR_COLOR (1<<6)
#define APPEARANCE_FACIAL_HAIR (1<<7)
#define APPEARANCE_FACIAL_HAIR_COLOR (1<<8)
#define APPEARANCE_SECONDARY_FACIAL_HAIR_COLOR (1<<9)
#define APPEARANCE_EYE_COLOR (1<<10)
#define APPEARANCE_ALL_HAIR APPEARANCE_HAIR|APPEARANCE_HAIR_COLOR|APPEARANCE_SECONDARY_HAIR_COLOR|APPEARANCE_FACIAL_HAIR|APPEARANCE_FACIAL_HAIR_COLOR|APPEARANCE_SECONDARY_FACIAL_HAIR_COLOR
#define APPEARANCE_HEAD_ACCESSORY (1<<11)
#define APPEARANCE_MARKINGS (1<<12)
#define APPEARANCE_BODY_ACCESSORY (1<<13)
#define APPEARANCE_ALT_HEAD (1<<14)
#define APPEARANCE_ALL_BODY APPEARANCE_ALL_HAIR|APPEARANCE_HEAD_ACCESSORY|APPEARANCE_MARKINGS|APPEARANCE_BODY_ACCESSORY|APPEARANCE_ALT_HEAD
#define APPEARANCE_ALL APPEARANCE_RACE|APPEARANCE_GENDER|APPEARANCE_SKIN|APPEARANCE_EYE_COLOR|APPEARANCE_ALL_HAIR|APPEARANCE_ALL_BODY

#define STAMINA_REGEN_BLOCK_TIME (10 SECONDS)

//Slime evolution threshold. Controls how fast slimes can split/grow
#define SLIME_EVOLUTION_THRESHOLD 10
#define SLIME_EVOLUTION_THRESHOLD_OLD 30
#define SLIME_EVOLUTION_THRESHOLD_EVOLVE 50
#define SLIME_EVOLUTION_THRESHOLD_EVOLVE_SLIMEMAN 100

#define SLIME_BABY "baby"
#define SLIME_ADULT "adult"
#define SLIME_OLD "old"
#define SLIME_ELDER "elder"
#define SLIME_SLIMEMAN "slimeman"

//Slime extract crossing. Controls how many extracts is required to feed to a slime to core-cross.
#define SLIME_EXTRACT_CROSSING_REQUIRED 10

//Slime commands defines
#define SLIME_FRIENDSHIP_FOLLOW 3 //Min friendship to order it to follow
#define SLIME_FRIENDSHIP_STOPEAT 5 //Min friendship to order it to stop eating someone
#define SLIME_FRIENDSHIP_STOPEAT_NOANGRY 7 //Min friendship to order it to stop eating someone without it losing friendship
#define SLIME_FRIENDSHIP_STOPCHASE 4 //Min friendship to order it to stop chasing someone (their target)
#define SLIME_FRIENDSHIP_STOPCHASE_NOANGRY 6 //Min friendship to order it to stop chasing someone (their target) without it losing friendship
#define SLIME_FRIENDSHIP_STAY 3 //Min friendship to order it to stay
#define SLIME_FRIENDSHIP_ATTACK 8 //Min friendship to order it to attack

//Spiders ai states
#define SPINNING_WEB 1
#define LAYING_EGGS 2
#define MOVING_TO_TARGET 3
#define SPINNING_COCOON 4

//Hostile simple animals
//If you add a new status, be sure to add a list for it to the simple_animals global in _globalvars/lists/mobs.dm
#define AI_ON 1
#define AI_IDLE 2
#define AI_OFF 3
#define AI_Z_OFF 4

//The range at which a mob should wake up if you spawn into the z level near it
#define MAX_SIMPLEMOB_WAKEUP_RANGE 5

// Intents
#define INTENT_HELP "help"
#define INTENT_DISARM "disarm"
#define INTENT_GRAB "grab"
#define INTENT_HARM "harm"

// Movement Intents
#define MOVE_INTENT_WALK "walk"
#define MOVE_INTENT_RUN "run"

// AI wire/radio settings
#define AI_CHECK_WIRELESS 1
#define AI_CHECK_RADIO 2

// Robot notify AI type
#define ROBOT_NOTIFY_AI_CONNECTED 1 //New Cyborg
#define ROBOT_NOTIFY_AI_MODULE 2 //New Module
#define ROBOT_NOTIFY_AI_NAME 3 //New Name
#define AI_NOTIFICATION_AI_SHELL 4 //New AI shell

//'evacuate_ai()' proc danger levels
#define DANGER_LVL_NONE "danger_level_none" //0% kill chance
#define DANGER_LVL_MAY_DIE "danger_level_may_die" //50% kill chance
#define DANGER_LVL_INSTA_DEATH "danger_level_insta_death" //100% kill chance

//'robot.attack_ai()' proc tgui_input desicsions
#define AISHELL_CONNECT_POSITIVE "Подключиться"
#define AISHELL_CONNECT_NEGATIVE "Отмена"

//determines if a mob can smash through it
#define ENVIRONMENT_SMASH_NONE 0
#define ENVIRONMENT_SMASH_STRUCTURES 1 //crates, lockers, ect
#define ENVIRONMENT_SMASH_WALLS 2 //walls
#define ENVIRONMENT_SMASH_RWALLS 4 //rwalls

#define POCKET_STRIP_DELAY 4 SECONDS //time taken to search somebody's pockets

#define DEFAULT_ITEM_STRIP_DELAY 4 SECONDS  //time taken to strip somebody
#define DEFAULT_ITEM_PUTON_DELAY 2 SECONDS  //time taken to reverse-strip somebody

#define IGNORE_ACCESS -1

//gold slime core spawning
#define NO_SPAWN 0
#define HOSTILE_SPAWN 1
#define FRIENDLY_SPAWN 2

///Max amount of living Xenobio mobs allowed at any given time (excluding slimes).
#define MAX_GOLD_CORE_MOBS 45

#define TINT_IMPAIR 2 //Threshold of tint level to apply weld mask overlay
#define TINT_BLIND 3 //Threshold of tint level to obscure vision fully
#define EYE_SHINE_THRESHOLD 6 //dark_view threshold past which a humanoid's eyes will 'shine' in the dark.

#define STATUS_UPDATE_HEALTH (1<<0)
#define STATUS_UPDATE_STAT (1<<1)
#define STATUS_UPDATE_STAMINA (1<<2)
#define STATUS_UPDATE_BLIND (1<<3)
#define STATUS_UPDATE_NEARSIGHTED (1<<4)

#define STATUS_UPDATE_NONE 0
#define STATUS_UPDATE_ALL ALL

// Incorporeal movement
#define INCORPOREAL_NONE 0
#define INCORPOREAL_NORMAL 1
#define INCORPOREAL_NINJA 2
#define INCORPOREAL_REVENANT 3

//Human sub-species names
#define SPECIES_ABDUCTOR "Abductor"
#define SPECIES_DIONA "Diona"
#define SPECIES_DRASK "Drask"

#define SPECIES_GOLEM_BASIC "Голем" //basic-golem used in gamemodes, but not subtypes? whoever find this comment - take a closer look at this
#define SPECIES_GOLEM_RANDOM "Случайный Голем"
#define SPECIES_GOLEM_ADAMANTINE "Адамантиновый Голем"
#define SPECIES_GOLEM_PLASMA "Плазменный Голем"
#define SPECIES_GOLEM_DIAMOND "Алмазный Голем"
#define SPECIES_GOLEM_GOLD "Золотой Голем"
#define SPECIES_GOLEM_SILVER "Серебряный Голем"
#define SPECIES_GOLEM_PLASTEEL "Пласталевый Голем"
#define SPECIES_GOLEM_TITANIUM "Титановый Голем"
#define SPECIES_GOLEM_PLASTITANIUM "Пластитановый Голем"
#define SPECIES_GOLEM_ALLOY "Голем из инопланетных сплавов"
#define SPECIES_GOLEM_WOOD "Деревянный Голем"
#define SPECIES_GOLEM_URANIUM "Урановый Голем"
#define SPECIES_GOLEM_PLASTIC "Пластиковый Голем"
#define SPECIES_GOLEM_SAND "Песчаный Голем"
#define SPECIES_GOLEM_GLASS "Стеклянный Голем"
#define SPECIES_GOLEM_BLUESPACE "Блюспейс-Голем"
#define SPECIES_GOLEM_BANANIUM "Бананиевый Голем"
#define SPECIES_GOLEM_TRANQUILLITITE "Транквилитовый Голем"
#define SPECIES_GOLEM_CLOCKWORK "Латунный Голем"

#define SPECIES_GREY "Grey"
#define SPECIES_HUMAN "Human"
#define SPECIES_KIDAN "Kidan"
#define SPECIES_MACHINEPERSON "Machine"
#define SPECIES_MONKEY "Monkey"
#define SPECIES_FARWA "Farwa"
#define SPECIES_WOLPIN "Wolpin"
#define SPECIES_NEARA "Neara"
#define SPECIES_STOK "Stok"
#define SPECIES_MOTH "Nian"
#define SPECIES_NUCLEATION "Nucleation"
#define SPECIES_PLASMAMAN "Plasmaman"

#define SPECIES_SHADOW_BASIC "Shadow"
#define SPECIES_SHADOWLING "Shadowling"
#define SPECIES_LESSER_SHADOWLING "Lesser Shadowling"

#define SPECIES_RESOMI "Resomi"
#define SPECIES_SKELETON "Skeleton"
#define SPECIES_SKRELL "Skrell"
#define SPECIES_SLIMEPERSON "Slime People"
#define SPECIES_TAJARAN "Tajaran"

#define SPECIES_UNATHI "Unathi"
#define SPECIES_ASHWALKER_BASIC "Ash Walker"
#define SPECIES_ASHWALKER_SHAMAN "Ash Walker Shaman"
#define SPECIES_DRACONOID "Draconid"

#define SPECIES_VOX "Vox"
#define SPECIES_VOX_ARMALIS "Vox Armalis"
#define SPECIES_VULPKANIN "Vulpkanin"
#define SPECIES_WRYN "Wryn"

// not race
#define SPECIES_OTHER "Other"

GLOBAL_LIST_INIT(pickupable_humanoid_bulky_exceptions, typecacheof(list(
	/obj/item/storage/backpack,
	/obj/item/storage/belt,
)))

GLOBAL_LIST_INIT(ru_species, list(
	SPECIES_ABDUCTOR = "абдуктор",
	SPECIES_DIONA = "диона",
	SPECIES_DRASK = "драск",
	SPECIES_GOLEM_BASIC = "голем",
	SPECIES_GOLEM_RANDOM = "случайный голем",
	SPECIES_GOLEM_ADAMANTINE = "адамантиновый голем",
	SPECIES_GOLEM_PLASMA = "плазменный голем",
	SPECIES_GOLEM_DIAMOND = "алмазный голем",
	SPECIES_GOLEM_GOLD = "золотой голем",
	SPECIES_GOLEM_SILVER = "серебряный голем",
	SPECIES_GOLEM_PLASTEEL = "пласталевый голем",
	SPECIES_GOLEM_TITANIUM = "титановый голем",
	SPECIES_GOLEM_PLASTITANIUM = "пластитановый голем",
	SPECIES_GOLEM_ALLOY = "голем из инопланетных сплавов",
	SPECIES_GOLEM_WOOD = "деревянный голем",
	SPECIES_GOLEM_URANIUM = "урановый голем",
	SPECIES_GOLEM_PLASTIC = "пластиковый голем",
	SPECIES_GOLEM_SAND = "песчаный голем",
	SPECIES_GOLEM_GLASS = "стеклянный голем",
	SPECIES_GOLEM_BLUESPACE = "блюспейс-голем",
	SPECIES_GOLEM_BANANIUM = "бананиевый голем",
	SPECIES_GOLEM_TRANQUILLITITE = "транквилитовый голем",
	SPECIES_GOLEM_CLOCKWORK = "латунный голем",
	SPECIES_GREY = "серый",
	SPECIES_HUMAN = "человек",
	SPECIES_KIDAN = "кидан",
	SPECIES_MACHINEPERSON = "КПБ",
	SPECIES_MONKEY = "шимпанзе",
	SPECIES_FARWA = "фарва",
	SPECIES_WOLPIN = "вульпин",
	SPECIES_NEARA = "неара",
	SPECIES_STOK = "сток",
	SPECIES_MOTH = "ниан",
	SPECIES_NUCLEATION = "нуклеация",
	SPECIES_PLASMAMAN = "плазмолюд",
	SPECIES_SHADOW_BASIC = "тень",
	SPECIES_SHADOWLING = "тенеморф",
	SPECIES_LESSER_SHADOWLING = "низший тенеморф",
	SPECIES_RESOMI = "резоми",
	SPECIES_SKELETON = "скелет",
	SPECIES_SKRELL = "скрелл",
	SPECIES_SLIMEPERSON = "слаймолюд",
	SPECIES_TAJARAN = "таяран",
	SPECIES_UNATHI = "унати",
	SPECIES_ASHWALKER_BASIC = "пеплоходец",
	SPECIES_ASHWALKER_SHAMAN = "шаман пеплоходец",
	SPECIES_DRACONOID = "драконид",
	SPECIES_VOX = "вокс",
	SPECIES_VOX_ARMALIS = "вокс армалис",
	SPECIES_VULPKANIN = "вульпканин",
	SPECIES_WRYN = "врин"
))

#define GET_RU_SPECIES_NAME(species) (GLOB.ru_species[species] || (species))

#define SLEEP_CHECK_DEATH(A, X) \
	sleep(X); \
	if(QDELETED(A)) return; \
	if(ismob(A)) { \
		var/mob/sleep_check_death_mob = A; \
		if(sleep_check_death_mob.stat == DEAD) return; \
	}

/// Until a condition is true, sleep. If target is qdeleted or dead, return.
#define UNTIL_DEATH_CHECK(target, expression) \
	while(!(expression)) { \
		stoplag(); \
		if(QDELETED(target)) return; \
		if(ismob(target)) { \
			var/mob/sleep_check_death_mob = target; \
			if(sleep_check_death_mob.stat == DEAD) return; \
		}; \
	};

// Hearing protection
#define HEARING_PROTECTION_NONE 0
#define HEARING_PROTECTION_MINOR 1
#define HEARING_PROTECTION_MAJOR 2
#define HEARING_PROTECTION_TOTAL 3

// Eye protection
#define FLASH_PROTECTION_VERYVUNERABLE -4
#define FLASH_PROTECTION_EXTRA_SENSITIVE -2
#define FLASH_PROTECTION_SENSITIVE -1
#define FLASH_PROTECTION_NONE 0
#define FLASH_PROTECTION_FLASH 1
#define FLASH_PROTECTION_WELDER 2

#define MAX_EYE_BLURRY_FILTER_SIZE 5
#define EYE_BLUR_TO_FILTER_SIZE_MULTIPLIER 0.1

#define FIRE_DMI(target) (is_monkeybasic(target) ? 'icons/mob/clothing/species/monkey/OnFire.dmi' : 'icons/mob/OnFire.dmi')

///Define for spawning megafauna instead of a mob for cave gen
#define SPAWN_MEGAFAUNA "bluh bluh huge boss"

// Body position defines.
/// Mob is standing up, usually associated with lying_angle value of 0.
#define STANDING_UP 0
/// Mob is lying down, usually associated with lying_angle values of 90 or 270.
#define LYING_DOWN 1

#define IS_HORIZONTAL(x) (x.body_position == LYING_DOWN)

/// How much a mob's sprite should be moved when they're lying down
#define PIXEL_Y_OFFSET_LYING -8

// Slip flags, also known as lube flags
/// The mob will not slip if they're walking intent
#define NO_SLIP_WHEN_WALKING (1<<0)
/// Slipping on this will send them sliding a few tiles down
#define SLIDE (1<<1)
/// Ice slides only go one tile and don't knock you over, they're intended to cause a "slip chain"
/// where you slip on ice until you reach a non-slippable tile (ice puzzles)
#define SLIDE_ICE (1<<2)
/// [TRAIT_NO_SLIP_WATER] does not work on this slip. ONLY [TRAIT_NO_SLIP_ALL] will
#define SLIP_IGNORE_NO_SLIP_WATER (1<<3)
/// Slip works even if you're already on the ground
#define SLIP_WHEN_LYING (1<<4)
/// the mob won't slip if the turf has the TRAIT_TURF_IGNORE_SLIPPERY trait.
#define SLIPPERY_TURF (1<<5)

/// Possible value of [/atom/movable/buckle_lying]. If set to a different (positive-or-zero) value than this, the buckling thing will force a lying angle on the buckled.
#define NO_BUCKLE_LYING -1

#define GRAB_PIXEL_SHIFT_PASSIVE 6
#define GRAB_PIXEL_SHIFT_AGGRESSIVE 12
#define GRAB_PIXEL_SHIFT_NECK 10
#define GRAB_PIXEL_SHIFT_KILL 16

#define PULL_LYING_MOB_SLOWDOWN 1.3
#define PUSH_STANDING_MOB_SLOWDOWN 1.3
#define HUMAN_CARRY_SLOWDOWN 1.18  // PULL_LYING_MOB_SLOWDOWN / 1.1 = 1.18(18) ~ 1.18

#define ACTIVE_HAND_RIGHT 0
#define ACTIVE_HAND_LEFT 1

#define PULL_WITHOUT_HANDS "pull_without_hands"
#define PULL_HAND_RIGHT 0
#define PULL_HAND_LEFT 1

/// Times it takes for a mob to be eaten by default.
#define DEVOUR_TIME_DEFAULT (10 SECONDS)
/// Time it takes for a simple mob to be eaten.
#define DEVOUR_TIME_ANIMAL (3 SECONDS)

// Flags used by the flags parameter of electrocute act.
/// Makes it so that the shock doesn't take gloves into account.
#define SHOCK_NOGLOVES (1<<0)
/// Used when the shock is from a tesla bolt.
#define SHOCK_TESLA (1<<1)
/// Used when an illusion shocks something. Makes the shock deal stamina damage and not trigger certain secondary effects.
#define SHOCK_ILLUSION (1<<2)
/// The shock doesn't stun.
#define SHOCK_NOSTUN (1<<3)
/// No default message is sent from the shock
#define SHOCK_SUPPRESS_MESSAGE (1<<4)
/// Ignores TRAIT_SHOCKIMMUNE / TRAIT_TESLA_SHOCKIMMUNE
#define SHOCK_IGNORE_IMMUNITY (1<<5)
/// Prevents the immediate stun, instead only gives the delay
#define SHOCK_DELAY_STUN (1<<6)
/// Makes the weaken into a knockdown
#define SHOCK_KNOCKDOWN (1<<7)
/// No skeleton animation if a human was shocked
#define SHOCK_NO_HUMAN_ANIM (1<<8)

// tesla_zap
#define ZAP_MACHINE_EXPLOSIVE (1<<0)
#define ZAP_ALLOW_DUPLICATES (1<<1)
#define ZAP_OBJ_DAMAGE (1<<2)
#define ZAP_MOB_DAMAGE (1<<3)
#define ZAP_MOB_STUN (1<<4)
#define ZAP_GENERATES_POWER (1<<5)
/// Zaps with this flag will generate less power through tesla coils
#define ZAP_LOW_POWER_GEN (1<<6)

#define ZAP_DEFAULT_FLAGS ZAP_MOB_STUN | ZAP_MOB_DAMAGE | ZAP_OBJ_DAMAGE
#define ZAP_TESLA_FLAGS ZAP_DEFAULT_FLAGS | ZAP_MACHINE_EXPLOSIVE | ZAP_GENERATES_POWER
#define ZAP_FUSION_FLAGS ZAP_OBJ_DAMAGE | ZAP_MOB_DAMAGE | ZAP_MOB_STUN
#define ZAP_SUPERMATTER_FLAGS ZAP_GENERATES_POWER

/// Vomit defines
#define VOMIT_NUTRITION_LOSS 10
#define VOMIT_STUN_TIME (8 SECONDS)
#define VOMIT_DISTANCE 1
#define VOMIT_SAFE_NUTRITION 90
/// Vomit modes
#define VOMIT_BLOOD (1<<0)

/// When reached - we'll apply status effect which will force carbon to vomit
#define TOX_VOMIT_THRESHOLD_REACHED(mob, toxloss) (mob.getToxLoss() >= toxloss)
#define TOX_VOMIT_REQUIRED_TOXLOSS 45

/// For babylon fever disease.
#define DISEASE_MOB_LANGUAGE_PROCESSED (1<<0)

/// Eyes examine time mod
#define EXAMINE_INSTANT 0 // 0 seconds

// recent examine defines
/// How long it takes for an examined atom to be removed from recent_examines. Should be the max of the below time windows
#define RECENT_EXAMINE_MAX_WINDOW (2 SECONDS)
/// If you examine the same atom twice in this timeframe, we call examine_more() instead of examine()
#define EXAMINE_MORE_WINDOW (1 SECONDS)
/// If you yawn while someone nearby has examined you within this time frame, it will force them to yawn as well. Tradecraft!
#define YAWN_PROPAGATION_EXAMINE_WINDOW (2 SECONDS)

/// How far away you can be to make eye contact with someone while examining
#define EYE_CONTACT_RANGE 5

// Incapacitated status effect flags
/// If the mob is normal incapacitated. Should never need this, just avoids issues if we ever overexpand this
#define TRADITIONAL_INCAPACITATED (1<<0)
/// If the incapacitated status effect is being caused by restraints (handcuffs)
#define INCAPABLE_RESTRAINTS (1<<1)
/// If the incapacitated status effect is being caused by stasis (stasis beds)
#define INCAPABLE_STASIS (1<<2)
/// If the incapacitated status effect is being caused by being agressively grabbed
#define INCAPABLE_GRAB (1<<3)

/// Checks to see if a mob would be incapacitated even while ignoring some types
/// Does this by inverting the passed in flags and seeing if we're still incapacitated
#define INCAPACITATED_IGNORING(mob, flags) (mob.incapacitated & ~(flags))

/// If reading is required to perform action (can't read a book if you are illiterate)
#define NEED_LITERACY (1<<0)
/// If incapacitated doesn't needed to be checked.
#define BYPASS_INCAPACITATED (1<<1)
/// If other mobs (monkeys, aliens, etc) can perform action (can't use computers if you are a monkey)
#define NEED_DEXTERITY (1<<2)
/// If hands are required to perform action (can't use objects that require hands if you are a cyborg)
#define NEED_HANDS (1<<3)
/// If telekinesis is forbidden to perform action from a distance (ex. canisters are blacklisted from telekinesis manipulation)
#define FORBID_TELEKINESIS_REACH (1<<4)
/// If silicons are allowed to perform action from a distance (silicons can operate airlocks from far away)
#define ALLOW_SILICON_REACH (1<<5)
/// If resting on the floor is allowed to perform action (pAIs can play music while resting)
#define ALLOW_RESTING (1<<6)
/// If this is accessible to creatures with ventcrawl capabilities
#define NEED_VENTCRAWL (1<<7)
/// Skips adjacency checks
#define BYPASS_ADJACENCY (1<<8)
/// Skips recursive loc checks
#define NOT_INSIDE_TARGET (1<<9)
/// Checks for base adjacency, but silences the error
#define SILENT_ADJACENCY (1<<10)
/// Allows pAIs to perform an action
#define ALLOW_PAI (1<<11)

//Lying angles, which way your head points
#define LYING_ANGLE_EAST 90
#define LYING_ANGLE_WEST 270

///Squash flags. For squashable element

///Whether or not the squashing requires the squashed mob to be lying down
#define SQUASHED_SHOULD_BE_DOWN (1<<0)
///Whether or not to gib when the squashed mob is moved over
#define SQUASHED_SHOULD_BE_GIBBED (1<<0)

#define MINING_FACTIONS list("mining", "boss")

//Health hud screws for carbon mobs
#define SCREWYHUD_NONE 0
#define SCREWYHUD_CRIT 1
#define SCREWYHUD_DEAD 2
#define SCREWYHUD_HEALTHY 3

// Carbon Overlays Indexes
#define TOTAL_LAYERS 48
#define MUTANTRACE_LAYER 46
#define WING_UNDERLIMBS_LAYER 45
#define TAIL_UNDERLIMBS_LAYER 44 //Tail split-rendering.
#define LIMBS_LAYER 43
#define INTORGAN_LAYER 42
#define MARKINGS_LAYER 41
#define UNDERWEAR_LAYER 40
#define MUTATIONS_LAYER 39
#define H_DAMAGE_LAYER 38
#define UNIFORM_LAYER 37
#define SHOES_LAYER 36
#define OVER_SHOES_LAYER 35
#define HAND_INTORGAN_LAYER 34
#define ID_LAYER 33
#define GLOVES_LAYER 32
#define EARS_LAYER 31
#define SUIT_LAYER 30
#define BELT_LAYER 29 //Possible make this an overlay of somethign required to wear a belt?
#define NECK_LAYER 28
#define BACK_LAYER 27
#define HEAD_ACCESSORY_LAYER 26
#define FHAIR_LAYER 25
#define GLASSES_LAYER 24
#define HAIR_LAYER 23 //TODO: make part of head layer?
#define HEAD_ACC_OVER_LAYER 22 //Select-layer rendering.
#define FHAIR_OVER_LAYER 21 //Select-layer rendering.
#define GLASSES_OVER_LAYER 20 //Select-layer rendering.
#define WING_LAYER 19
#define TAIL_LAYER 18 //bs12 specific. this hack is probably gonna come back to haunt me
#define FACEMASK_LAYER 17
#define OVER_MASK_LAYER 16 //Select-layer rendering.
#define HEAD_LAYER 15
#define SUIT_STORE_LAYER 14
#define OVER_HEAD_LAYER 13
#define MUTANT_EARS_LAYER 12
#define COLLAR_LAYER 11
#define HANDCUFF_LAYER 10
#define LEGCUFF_LAYER 9
#define HANDS_LAYER 8
#define TARGETED_LAYER 7 //BS12: Layer for the target overlay from weapon targeting system
#define HALO_LAYER 6 //blood cult ascended halo, because there's currently no better solution for adding/removing
#define FIRE_LAYER 5 //If you're on fire
#define MISC_LAYER 4
#define SLEEP_LAYER 3
#define FROZEN_LAYER 2
#define SSD_LAYER 1

/// Get the client from the var
#define CLIENT_FROM_VAR(I) (ismob(I) ? I:client : (isclient(I) ? I : (istype(I, /datum/mind) ? I:current?:client : null)))

/// The default mob sprite size (used for shrinking or enlarging the mob sprite to regular size)
#define RESIZE_DEFAULT_SIZE 1

#define DOING_INTERACTION(user, interaction_key) (LAZYACCESS(user.do_afters, interaction_key))
/// The interaction key a `do_after()` with `cancel_on_max` and no `interaction_key` of its own counts under.
#define DO_AFTER_CANCEL_KEY(target, max_interact_count) ("[UID_of(target)]+[max_interact_count]")
#define DOING_INTERACTION_LIMIT(user, interaction_key, max_interaction_count) ((LAZYACCESS(user.do_afters, interaction_key) || 0) >= max_interaction_count)
#define DOING_INTERACTION_WITH_TARGET(user, target) (LAZYACCESS(user.do_afters, target))
#define DOING_INTERACTION_WITH_TARGET_LIMIT(user, target, max_interaction_count) ((LAZYACCESS(user.do_afters, target) || 0) >= max_interaction_count)

//Mob AI Status
#define POWER_RESTORATION_OFF 0
#define POWER_RESTORATION_START 1
#define POWER_RESTORATION_SEARCH_APC 2
#define POWER_RESTORATION_APC_FOUND 3

#define PERSONAL_FACTION(src) "faction_[UID_of(src)]"

#define CARBON_MAX_RADIATION 200
#define NUCLEATION_MAX_RADIATION 800

// Flags for the mob_flags var on /mob
/// May override the names used in screentips of OTHER OBJECTS hovered over.
#define MOB_HAS_SCREENTIPS_NAME_OVERRIDE (1 << 0)

// Megafauna
#define MINER_DASH_RANGE 4

// Used in living mob offset list for determining pixel offsets
#define PIXEL_W_OFFSET "w"
#define PIXEL_X_OFFSET "x"
#define PIXEL_Y_OFFSET "y"
#define PIXEL_Z_OFFSET "z"

// /datum/sprite_accessory/gradient defines
#define GRADIENT_APPLIES_TO_HAIR (1<<0)
#define GRADIENT_APPLIES_TO_FACIAL_HAIR (1<<1)

/**
 * EMP protection
 * These values are additive to determine your overall emp protection
 */
#define EMP_PROTECTION_NONE 0
#define EMP_PROTECTION_MODERATE 1
#define EMP_PROTECTION_HIGH 2

//NOTE: Breathing happens once EVERY OTHER TICK.
#define HUMAN_MAX_OXYLOSS 5 //Defines how much oxyloss humans can get per tick. A tile with no air at all (such as space) applies this value, otherwise it's a percentage of it.

#define HEAT_DAMAGE_LEVEL_1 2 //Amount of damage applied when your body temperature just passes the 360.15k safety point
#define HEAT_DAMAGE_LEVEL_2 3 //Amount of damage applied when your body temperature passes the 400K point
#define HEAT_DAMAGE_LEVEL_3 5 //Amount of damage applied when your body temperature passes the 1000K point

#define COLD_DAMAGE_LEVEL_1 0.5 //Amount of damage applied when your body temperature just passes the 260.15k safety point
#define COLD_DAMAGE_LEVEL_2 1.5 //Amount of damage applied when your body temperature passes the 200K point
#define COLD_DAMAGE_LEVEL_3 3 //Amount of damage applied when your body temperature passes the 120K point

//Note that gas heat damage is only applied once every FOUR ticks.
#define HEAT_GAS_DAMAGE_LEVEL_1 2 //Amount of damage applied when the current breath's temperature just passes the 360.15k safety point
#define HEAT_GAS_DAMAGE_LEVEL_2 4 //Amount of damage applied when the current breath's temperature passes the 400K point
#define HEAT_GAS_DAMAGE_LEVEL_3 8 //Amount of damage applied when the current breath's temperature passes the 1000K point

#define COLD_GAS_DAMAGE_LEVEL_1 0.5 //Amount of damage applied when the current breath's temperature just passes the 260.15k safety point
#define COLD_GAS_DAMAGE_LEVEL_2 1.5 //Amount of damage applied when the current breath's temperature passes the 200K point
#define COLD_GAS_DAMAGE_LEVEL_3 3 //Amount of damage applied when the current breath's temperature passes the 120K point

/// These are for the default lungs
#define COLD_LEVEL_1_THRESHOLD 260
#define COLD_LEVEL_2_THRESHOLD 200
#define COLD_LEVEL_3_THRESHOLD 120
#define HEAT_LEVEL_1_THRESHOLD 360
#define HEAT_LEVEL_2_THRESHOLD 400
#define HEAT_LEVEL_3_THRESHOLD 460

// Various flags for carbon mob vomiting
/// Flag which makes a message send about the vomiting.
#define MOB_VOMIT_MESSAGE (1<<0)
/// Flag which makes the mob get stunned upon vomiting.
#define MOB_VOMIT_STUN (1<<1)
/// Flag which makes the mob incur damage upon vomiting.
#define MOB_VOMIT_HARM (1<<2)
/// Flag which makes the mob vomit blood
#define MOB_VOMIT_BLOOD (1<<3)
/// Flag which will cause the mob to fall over when vomiting.
#define MOB_VOMIT_KNOCKDOWN (1<<4)
/// Flag which will make the proc skip certain checks when it comes to forcing a vomit.
#define MOB_VOMIT_FORCE (1<<5)

/// The default. Gives you might typically expect to happen when you vomit.
#define VOMIT_CATEGORY_DEFAULT (MOB_VOMIT_MESSAGE | MOB_VOMIT_HARM | MOB_VOMIT_STUN)
/// The vomit you've all come to know and love, but with a little extra "spice" (blood)
#define VOMIT_CATEGORY_BLOOD (VOMIT_CATEGORY_DEFAULT | MOB_VOMIT_BLOOD)
/// The bloody vomit, but without the stunning
#define VOMIT_CATEGORY_BLOOD_STUNLESS (VOMIT_CATEGORY_BLOOD & ~MOB_VOMIT_STUN)
/// Another vomit variant that causes you to get knocked down instead of just only getting a stun. Standard otherwise.
#define VOMIT_CATEGORY_KNOCKDOWN (MOB_VOMIT_MESSAGE | MOB_VOMIT_HARM | MOB_VOMIT_KNOCKDOWN)


#define IS_DEAD_OR_FAKING(mob) (mob.stat == DEAD || HAS_TRAIT(mob, TRAIT_FAKEDEATH))

#define TEMPERATURE_LUNG_DAMAGE 3 //Amount of damage applied when lungs are breathing air (LEVEL_3) that is too hot or cold

/// Damage dealt every life tick on suffocation
#define SUFFOCATION_OXYLOSS 3
/// Modifier to damage dealt every life tick on suffocation when the suffocator is in crit
#define SUFFOCATION_OXYLOSS_CRIT_MODIFIER 0.22

/// Checking flags for [/mob/proc/can_read()]
#define READING_CHECK_LITERACY (1<<0)
#define READING_CHECK_LIGHT (1<<1)

/// Default minimum body temperature mobs can exist in before taking damage
#define NPC_DEFAULT_MIN_TEMP 250
/// Default maximum body temperature mobs can exist in before taking damage
#define NPC_DEFAULT_MAX_TEMP 350
