//ATMOS
//stuff you should probably leave well alone!
/// kPa*L/(K*mol)
#define R_IDEAL_GAS_EQUATION 8.31
/// kPa
#define ONE_ATMOSPHERE 101.325
/// -270.3degC
#define TCMB 2.7
/// -48.15degC
#define TCRYO 265
/// 0degC
#define T0C 273.15
/// 20degC
#define T20C 293.15
/// 80degC
#define T80C 353.15
/// 100degC
#define T100C 373.15

#define T1000K 1000
#define T1500K 1500
#define T999K 999
#define T2500K 2500
#define T500K 500
#define T3500K 3500
#define T3800K 3800

#define T300K 300

#define PLASMA_HEAT_TEMP T20C + 1000

///This is a number I got by quickly searching up the temperature to melt iron/glass, though not really realistic.
///This is used for places where lighters should not be hot enough to be used as a welding tool on.
#define HIGH_TEMPERATURE_REQUIRED T1500K

///Minimum temperature for items on fire
#define BURNING_ITEM_MINIMUM_TEMPERATURE (150 + T0C)

/// -14C - Temperature used for kitchen cold room, medical freezer, etc.
#define COLD_ROOM_TEMP 259.15
/// -193C - Temperature used for server rooms
#define SERVER_ROOM_TEMP 80

#define MOLES_CELLSTANDARD (ONE_ATMOSPHERE*CELL_VOLUME/(T20C*R_IDEAL_GAS_EQUATION)) //moles in a 2.5 m^3 cell at 101.325 Pa and 20 degC
#define M_CELL_WITH_RATIO (MOLES_CELLSTANDARD * 0.005) //compared against for superconductivity
#define O2STANDARD 0.21 //percentage of oxygen in a normal mixture of air
#define N2STANDARD 0.79 //same but for nitrogen
#define MOLES_O2STANDARD (MOLES_CELLSTANDARD*O2STANDARD) // O2 standard value (21%)
#define MOLES_N2STANDARD (MOLES_CELLSTANDARD*N2STANDARD) // N2 standard value (79%)
#define CELL_VOLUME 2500 //liters in a cell
//liters in a normal breath
#define BREATH_VOLUME 1
#define BREATH_PERCENTAGE (BREATH_VOLUME/CELL_VOLUME) //Amount of air to take a from a tile

//EXCITED GROUPS
#define MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER 0.5 //Minimum temperature difference before the gas temperatures are just set to be equal

// Body temperature warning icons
/// The temperature the red icon is displayed.
#define HEAT_WARNING_3 (BODYTEMP_HEAT_DAMAGE_LIMIT + 360) //+700k
/// The temperature the orange icon is displayed.
#define HEAT_WARNING_2 (BODYTEMP_HEAT_DAMAGE_LIMIT + 120) //460K
/// The temperature the yellow icon is displayed.
#define HEAT_WARNING_1 (BODYTEMP_HEAT_DAMAGE_LIMIT) //340K
/// The temperature the light green icon is displayed.
#define COLD_WARNING_1 (BODYTEMP_COLD_DAMAGE_LIMIT) //270k
/// The temperature the cyan icon is displayed.
#define COLD_WARNING_2 (BODYTEMP_COLD_DAMAGE_LIMIT - 70) //200k
/// The temperature the blue icon is displayed.
#define COLD_WARNING_3 (BODYTEMP_COLD_DAMAGE_LIMIT - 150) //120k

//HEAT TRANSFER COEFFICIENTS
//The share of the temperature gap between two tiles that closes in 0.25 seconds, the same at every temperature.
//Must be between 0 and 1. Values closer to 1 equalize temperature faster
//Capped at OPEN_HEAT_TRANSFER_COEFFICIENT, both here and in Rust.

#define WALL_HEAT_TRANSFER_COEFFICIENT 0.0
#define DOOR_HEAT_TRANSFER_COEFFICIENT 0.005
#define OPEN_HEAT_TRANSFER_COEFFICIENT 0.4
#define WINDOW_HEAT_TRANSFER_COEFFICIENT 0.005
#define REINFORCED_WINDOW_HEAT_TRANSFER_COEFFICIENT 0.002
/// The most that anything that blocks air passes, whatever value it names.
#define SEALED_HEAT_TRANSFER_COEFFICIENT 0.005
// This looks silly, but it's for clarity when reading elsewhere.
#define ZERO_HEAT_TRANSFER_COEFFICIENT 0.0

#define HEAT_CAPACITY_VACUUM 700000 //!a hack to help make vacuums "cold", sacrificing realism for gameplay

//FIRE
#define FIRE_MINIMUM_TEMPERATURE_TO_EXIST (100 + T0C)
#define FIRE_SPREAD_RADIOSITY_SCALE 0.85


//GASES
#define MIN_TOXIC_GAS_DAMAGE 1
#define MAX_TOXIC_GAS_DAMAGE 10

// Pressure limits.
#define HAZARD_HIGH_PRESSURE 550 //This determins at what pressure the ultra-high pressure red icon is displayed. (This one is set as a constant)
#define WARNING_HIGH_PRESSURE 325 //This determins when the orange pressure icon is displayed (it is 0.7 * HAZARD_HIGH_PRESSURE)
#define WARNING_LOW_PRESSURE 50 //This is when the gray low pressure icon is displayed. (it is 2.5 * HAZARD_LOW_PRESSURE)
#define HAZARD_LOW_PRESSURE 20 //This is when the black ultra-low pressure icon is displayed. (This one is set as a constant)

#define TEMPERATURE_DAMAGE_COEFFICIENT 1.5 //This is used in handle_temperature_damage() for humans, and in reagents that affect body temperature. Temperature damage is multiplied by this amount.

#define BODYTEMP_NORMAL 310.15 //The natural temperature for a body
#define BODYTEMP_AUTORECOVERY_DIVISOR 12 //This is the divisor which handles how much of the temperature difference between the current body temperature and 310.15K (optimal temperature) humans auto-regenerate each tick. The higher the number, the slower the recovery. This is applied each tick, so long as the mob is alive.
#define BODYTEMP_AUTORECOVERY_MINIMUM 10 //Minimum amount of kelvin moved toward 310.15K per tick. So long as abs(310.15 - bodytemp) is more than 50.
#define BODYTEMP_COLD_DIVISOR 6 //Similar to the BODYTEMP_AUTORECOVERY_DIVISOR, but this is the divisor which is applied at the stage that follows autorecovery. This is the divisor which comes into play when the human's loc temperature is lower than their body temperature. Make it lower to lose bodytemp faster.
#define BODYTEMP_HEAT_DIVISOR 6 //Similar to the BODYTEMP_AUTORECOVERY_DIVISOR, but this is the divisor which is applied at the stage that follows autorecovery. This is the divisor which comes into play when the human's loc temperature is higher than their body temperature. Make it lower to gain bodytemp faster.
#define BODYTEMP_COOLING_MAX -30 //The maximum number of degrees that your body can cool in 1 tick, when in a cold area.
#define BODYTEMP_HEATING_MAX 30 //The maximum number of degrees that your body can heat up in 1 tick, when in a hot area.

#define BODYTEMP_HEAT_DAMAGE_LIMIT (BODYTEMP_NORMAL + 50) // The limit the human body can take before it starts taking damage from heat.
#define BODYTEMP_COLD_DAMAGE_LIMIT (BODYTEMP_NORMAL - 50) // The limit the human body can take before it starts taking damage from coldness.

#define SPACE_HELM_MIN_TEMP_PROTECT 2.0 //what min_cold_protection_temperature is set to for space-helmet quality headwear. MUST NOT BE 0.
#define SPACE_HELM_MAX_TEMP_PROTECT 1500 //Thermal insulation works both ways /Malkevin
#define SPACE_SUIT_MIN_TEMP_PROTECT 2.0 //what min_cold_protection_temperature is set to for space-suit quality jumpsuits or suits. MUST NOT BE 0.
#define SPACE_SUIT_MAX_TEMP_PROTECT 1500

#define FIRE_SUIT_MIN_TEMP_PROTECT 60 //Cold protection for firesuits
#define FIRE_SUIT_MAX_TEMP_PROTECT 30000 //what max_heat_protection_temperature is set to for firesuit quality suits. MUST NOT BE 0.
#define FIRE_HELM_MIN_TEMP_PROTECT 60 //Cold protection for fire helmets
#define FIRE_HELM_MAX_TEMP_PROTECT 30000 //for fire helmet quality items (red and white hardhats)

#define COAT_MIN_TEMP_PROTECT (T0C - 60) //Cold protection for coats
#define COAT_HOOD_MIN_TEMP_PROTECT (T0C - 60) //Cold protection for coat hoods

#define FIRE_IMMUNITY_MAX_TEMP_PROTECT 35000 //what max_heat_protection_temperature is set to for firesuit quality suits and helmets. MUST NOT BE 0.

#define HELMET_MIN_TEMP_PROTECT 160 //For normal helmets
#define HELMET_MAX_TEMP_PROTECT 600 //For normal helmets
#define ARMOR_MIN_TEMP_PROTECT 160 //For armor
#define ARMOR_MAX_TEMP_PROTECT 600 //For armor

#define GLOVES_MIN_TEMP_PROTECT 2.0 //For some gloves (black and)
#define GLOVES_MAX_TEMP_PROTECT 1500 //For some gloves
#define SHOES_MIN_TEMP_PROTECT 2.0 //For gloves
#define SHOES_MAX_TEMP_PROTECT 1500 //For gloves

#define PRESSURE_DAMAGE_COEFFICIENT 8 //The amount of pressure damage someone takes is equal to (pressure / HAZARD_HIGH_PRESSURE)*PRESSURE_DAMAGE_COEFFICIENT, with the maximum of MAX_PRESSURE_DAMAGE
#define MAX_HIGH_PRESSURE_DAMAGE 8
#define LOW_PRESSURE_DAMAGE 8 //The amounb of damage someone takes when in a low pressure area (The pressure threshold is so low that it doesn't make sense to do any calculations, so it just applies this flat value).

#define COLD_SLOWDOWN_FACTOR 20 //Humans are slowed by the difference between bodytemp and BODYTEMP_COLD_DAMAGE_LIMIT divided by this

//PIPES
// Atmos pipe limits
#define MAX_OUTPUT_PRESSURE 4500 // (kPa) What pressure pumps and powered equipment max out at.
#define MAX_TRANSFER_RATE 200 // (L/s) Maximum speed powered equipment can work at.

//TANKS
#define TANK_LEAK_PRESSURE (30.*ONE_ATMOSPHERE) //Tank starts leaking
#define TANK_RUPTURE_PRESSURE (40.*ONE_ATMOSPHERE) //Tank spills all contents into atmosphere
#define TANK_FRAGMENT_PRESSURE (50.*ONE_ATMOSPHERE) //Boom 3x3 base explosion
#define TANK_FRAGMENT_SCALE (10.*ONE_ATMOSPHERE) //+1 for each SCALE kPa aboe threshold
#define TANK_MAX_RELEASE_PRESSURE (ONE_ATMOSPHERE * 3)
#define TANK_MIN_RELEASE_PRESSURE 0
#define TANK_DEFAULT_RELEASE_PRESSURE 16

// Atmos alarm defines
#define ATMOS_ALARM_NONE 0
#define ATMOS_ALARM_WARNING 1
#define ATMOS_ALARM_DANGER 2


/// The minimum heat capacity of a gas
#define MINIMUM_HEAT_CAPACITY 0.0003
#define MINIMUM_MOLE_COUNT 0.01

// Ventcrawling bitflags, handled in var/vent_movement
///Allows for ventcrawling to occur. All atmospheric machines have this flag on by default. Cryo is the exception
#define VENTCRAWL_ALLOWED (1<<0)
///Allows mobs to enter or leave from atmospheric machines. On for passive, unary, and scrubber vents.
#define VENTCRAWL_ENTRANCE_ALLOWED (1<<1)
///Used to check if a machinery is visible. Called by update_pipe_vision(). On by default for all except cryo.
#define VENTCRAWL_CAN_SEE (1<<2)

GLOBAL_LIST_EMPTY(gas_sensors)

#define SENSOR_SCAN_PRESSURE (1<<0)
#define SENSOR_SCAN_TEMPERATURE (1<<1)

/// Maximum germ level you can reach by standing still
#define GERM_LEVEL_AMBIENT 110
/// Maximum germ level you can reach by running around
#define GERM_LEVEL_MOVE_CAP 200

//LAVALAND
#define LAVALAND_EQUIPMENT_EFFECT_PRESSURE 50 //what pressure you have to be under to increase the effect of equipment meant for lavaland
#define LAVALAND_TEMPERATURE 300
#define LAVALAND_OXYGEN 14
#define LAVALAND_NITROGEN 23

/// The maximum temperature of Lavaland
#define LAVALAND_MAX_TEMPERATURE 350
/// The minimum temperature of Icebox
#define ICEBOX_MIN_TEMPERATURE 180

// From milla/src/lib.rs
#define ATMOS_MODE_SPACE 0
#define ATMOS_MODE_SEALED 1
#define ATMOS_MODE_EXPOSED_TO_ENVIRONMENT 2
/// Like ATMOS_MODE_SEALED, but the tile doesn't lose heat on its own above T20C. Only sent to MILLA: a turf's `atmos_mode` stays sealed, see /turf/proc/milla_atmos_mode().
#define ATMOS_MODE_NO_DECAY 3

/// How far away should we load the pressure HUD data from MILLA?
#define PRESSURE_HUD_LOAD_RADIUS 15

/// How far away should we send the pressure HUD to the player?
#define PRESSURE_HUD_RADIUS 12


#define DONT_PASS_EXTERNAL_PRESURE_BOUND (1<<0)
#define DONT_PASS_INPUT_PRESURE_MIN (1<<1)
#define DONT_PASS_OUTPUT_PRESURE_MAX (1<<2)


/// The threshold of the tritium combustion's radiation. Lower values means it will be able to penetrate through more structures.
#define ATMOS_RADIATION_THRESHOLD 0.3


// MILLA

// Indexes for Tiles and InterestingTiles
// Must match the order in milla/src/model.rs
#define MILLA_INDEX_AIRTIGHT_DIRECTIONS 1
#define MILLA_INDEX_OXYGEN 2
#define MILLA_INDEX_CARBON_DIOXIDE 3
#define MILLA_INDEX_NITROGEN 4
#define MILLA_INDEX_PLASMA 5
#define MILLA_INDEX_NITROUS_OXIDE 6
#define MILLA_INDEX_AGENT_B 7
#define MILLA_INDEX_HYDROGEN 8
#define MILLA_INDEX_WATER_VAPOR 9
#define MILLA_INDEX_TRITIUM 10
#define MILLA_INDEX_BZ 11
#define MILLA_INDEX_PLUOXIUM 12
#define MILLA_INDEX_MIASMA 13
#define MILLA_INDEX_FREON 14
#define MILLA_INDEX_NITRIUM 15
#define MILLA_INDEX_HEALIUM 16
#define MILLA_INDEX_PROTO_NITRATE 17
#define MILLA_INDEX_ZAUKER 18
#define MILLA_INDEX_HALON 19
#define MILLA_INDEX_HELIUM 20
#define MILLA_INDEX_ANTINOBLIUM 21
#define MILLA_INDEX_HYPER_NOBLIUM 22
#define MILLA_INDEX_ATMOS_MODE 23
#define MILLA_INDEX_ENVIRONMENT_ID 24
#define MILLA_INDEX_SUPERCONDUCTIVITY_NORTH 25
#define MILLA_INDEX_SUPERCONDUCTIVITY_EAST 26
#define MILLA_INDEX_SUPERCONDUCTIVITY_SOUTH 27
#define MILLA_INDEX_SUPERCONDUCTIVITY_WEST 28
#define MILLA_INDEX_INNATE_HEAT_CAPACITY 29
#define MILLA_INDEX_TEMPERATURE 30
#define MILLA_INDEX_HOTSPOT_TEMPERATURE 31
#define MILLA_INDEX_HOTSPOT_VOLUME 32
#define MILLA_INDEX_WIND_X 33
#define MILLA_INDEX_WIND_Y 34
#define MILLA_INDEX_FUEL_BURNT 35

/// The number of values per tile.
#define MILLA_TILE_SIZE MILLA_INDEX_FUEL_BURNT

// These are only for InterestingTiles.
#define MILLA_INDEX_TURF 36
#define MILLA_INDEX_INTERESTING_REASONS 37
#define MILLA_INDEX_AIRFLOW_X 38
#define MILLA_INDEX_AIRFLOW_Y 39
#define MILLA_INDEX_RADIATION_ENERGY 40
#define MILLA_INDEX_HALLUCINATION_STRENGTH 41
#define MILLA_INDEX_NUCLEAR_PARTICLES 42
/// Water vapor that condensed on the tile and that no earlier list had, in moles
#define MILLA_INDEX_CONDENSED_MOLES 43

/// The number of values per interesting tile.
#define MILLA_INTERESTING_TILE_SIZE MILLA_INDEX_CONDENSED_MOLES

// Indexes for watched tiles, from get_watched_atmos_tiles(). How watched tiles work: SSair.watched_tiles
// Must match the order in rust/src/milla/api.rs
/// The tile's pressure in kPa, worked out like return_pressure(). Negative when MILLA doesn't have the tile.
#define MILLA_WATCHED_PRESSURE 1
/// Bitmask of the gases on the tile, see MILLA_WATCHED_GAS_BIT()
#define MILLA_WATCHED_GASES 2
/// The moles of the MILLA_WATCHED_SCRUB_GAS_BITS gases on the tile, each counted only above MOLAR_ACCURACY as get_air() keeps them.
#define MILLA_WATCHED_SCRUB_MOLES 3

/// The number of values per watched tile.
#define MILLA_WATCHED_TILE_SIZE MILLA_WATCHED_SCRUB_MOLES

/// The bit of MILLA_WATCHED_GASES for a MILLA index like MILLA_INDEX_OXYGEN.
/// MILLA sets it when the tile has more than 0.0004 moles of that gas, see WATCHED_GAS_PRESENT_MOLES in rust/src/milla/constants.rs
#define MILLA_WATCHED_GAS_BIT(milla_index) (1 << ((milla_index) - MILLA_INDEX_OXYGEN))
/// Every bit of MILLA_WATCHED_GASES
#define MILLA_WATCHED_ALL_GASES ((1 << GAS_TYPE_COUNT) - 1)
/// The gases MILLA_WATCHED_SCRUB_MOLES adds up, the filter of a mapped /obj/machinery/atmospherics/unary/vent_scrubber/on.
/// Must match WATCHED_SCRUB_GASES in rust/src/milla/constants.rs
#define MILLA_WATCHED_SCRUB_GAS_BITS (MILLA_WATCHED_GAS_BIT(MILLA_INDEX_CARBON_DIOXIDE) | MILLA_WATCHED_GAS_BIT(MILLA_INDEX_PLASMA) | MILLA_WATCHED_GAS_BIT(MILLA_INDEX_NITROUS_OXIDE))
/// Interesting because it needs a display update.
#define MILLA_INTERESTING_REASON_DISPLAY (1<<0)
/// Interesting because it's hot enough to start a fire. Excludes normal-temperature Lavaland tiles without an active fire.
#define MILLA_INTERESTING_REASON_HOT (1<<1)
/// Interesting because it has wind that is drawn, and pushes stuff around when it is strong. In the flux air model: the dynamic pressure of the reported flow is at least WIND_REPORT_Q in rust/src/milla/constants.rs.
#define MILLA_INTERESTING_REASON_WIND (1<<2)
/// Interesting because it has water vapor condensation
#define MILLA_INTERESTING_REASON_CONDENSATION (1<<3)
/// Interesting because it has radiation pulse
#define MILLA_INTERESTING_REASON_RADIATION_PULSE (1<<4)
/// Interesting because it can create hot ice
#define MILLA_INTERESTING_REASON_CREATE_HOT_ICE (1<<5)
/// Interesting because it can create resin
#define MILLA_INTERESTING_REASON_CREATE_RESIN (1<<6)
/// Interesting because it causes hallucinations
#define MILLA_INTERESTING_REASON_HALLUCINATION (1<<7)
/// Interesting because it has nuclear particles
#define MILLA_INTERESTING_REASON_NUCLEAR_PARTICLES (1<<8)

#define MILLA_NORTH (1 << 0)
#define MILLA_EAST (1 << 1)
#define MILLA_SOUTH (1 << 2)
#define MILLA_WEST (1 << 3)
/// MILLA's open-up and open-down bits in a tile's airtight directions, the same values as rust/src/milla/model.rs AirtightDirections.
#define MILLA_OPEN_UP (1 << 4)
#define MILLA_OPEN_DOWN (1 << 5)

// Vent pump modes
/// Don't go over the external pressure
#define ONLY_CHECK_EXT_PRESSURE 1
/// Only release until we reach this pressure
#define ONLY_CHECK_INT_PRESSURE 2

#define TLV_PRESSURE "pressure"
#define TLV_TEMPERATURE "temperature"
#define TLV_TOTAL_MOLES "total_moles"

// Meta gas list indexes
///Gas specific heat per mole
#define META_GAS_SPECIFIC_HEAT 1
///Name of the gas
#define META_GAS_NAME 2
///Amount of moles required of the gas to be visible
#define META_GAS_MOLES_VISIBLE 3
///Overlay path of the gas, also setup the alpha based on the amount
#define META_GAS_OVERLAY 4
///Id of the gas for quick access
#define META_GAS_ID 5
///Power of the gas when used in the current iteration of fusion
#define META_GAS_FUSION_POWER 6
///Short description of the gas.
#define META_GAS_DESC 7
#define META_BASE_VALUE 8
#define META_GAS_PRIMARY_COLOR 9
#define META_GAS_DANGER 10
#define META_GAS_MILLA_INDEX 11
///Length of gas meta array
#define META_GAS_LENGTH 11

/// Moles in a standard cell after which gases are visible
#define MOLES_GAS_VISIBLE 0.25

/// moles_visible * FACTOR_GAS_VISIBLE_MAX = Moles after which gas is at maximum visibility
#define FACTOR_GAS_VISIBLE_MAX 20
/// Mole step for alpha updates. This means alpha can update at 0.25, 0.5, 0.75 and so on
#define MOLES_GAS_VISIBLE_STEP 0.25
/// The total visible states
#define TOTAL_VISIBLE_STATES (FACTOR_GAS_VISIBLE_MAX * (1 / MOLES_GAS_VISIBLE_STEP))

#define SPECIFIC_HEAT_TOXIN 200
#define SPECIFIC_HEAT_AIR 20
#define SPECIFIC_HEAT_CDO 30
#define SPECIFIC_HEAT_N2O 40
#define SPECIFIC_HEAT_AGENT_B 300
#define SPECIFIC_HEAT_HYDROGEN 15
#define SPECIFIC_HEAT_WATER_VAPOR 33
#define SPECIFIC_HEAT_HYPER_NOBLIUM 2000
#define SPECIFIC_HEAT_NITRIUM 10
#define SPECIFIC_HEAT_TRITIUM 10
#define SPECIFIC_HEAT_BZ 20
#define SPECIFIC_HEAT_PLUOXIUM 80
#define SPECIFIC_HEAT_MIASMA 20
#define SPECIFIC_HEAT_FREON 600
#define SPECIFIC_HEAT_HEALIUM 10
#define SPECIFIC_HEAT_PROTO_NITRATE 30
#define SPECIFIC_HEAT_ZAUKER 350
#define SPECIFIC_HEAT_HALON 175
#define SPECIFIC_HEAT_HELIUM 15
#define SPECIFIC_HEAT_ANTINOBLIUM 1

#define MAX_GAS_CREDITS 15000

//Fusion
///Maximum instability before the reaction goes endothermic
#define FUSION_INSTABILITY_ENDOTHERMALITY 4
///Maximum reachable fusion temperature
#define FUSION_MAXIMUM_TEMPERATURE 1e8

/// Molar accuracy to round to
#define MOLAR_ACCURACY	1E-4

/// Helper function for retrieving gas meta info for use in performace critical places
#define GAS_META /datum/gas_mixture::gas_meta

/// Types of gases (based on gaslist_cache)
#define GAS_TYPE_COUNT 21

// Flags for gas-cargo handling
/// Gas can be sold in canisters
#define GAS_EXPORTABLE (1 << 0)
/// Gas can be purchased in canisters
#define GAS_PURCHASABLE (1 << 1)
/// Gas is dangerous and may need additional access
#define GAS_DANGEROUS (1 << 2)

/// Minimum temperature difference before group processing is suspended
#define MINIMUM_TEMPERATURE_DELTA_TO_SUSPEND 4

/// We deal with big numbers and a lot of math, things are bound to get imprecise. Take this traveller.
#define ATMOS_PRESSURE_ERROR_TOLERANCE 0.01
/// How many maximum iterations do we allow the Newton-Raphson approximation for gas pressure to do.
#define ATMOS_PRESSURE_APPROXIMATION_ITERATIONS 20

//  REACTIONS
//  Return values for reactions (bitflags).
/// The gas mixture is not reacting. Not actually a bitflag.
#define NO_REACTION NONE
/// The gas mixture is reacting.
#define REACTING (1 << 0)
/// The gas mixture is able to stop all reactions.
#define STOP_REACTIONS (1 << 1)
/// The gas mixture has the requirements to start a volatile reaction.
#define VOLATILE_REACTION (1 << 2)

/// Maximum error caused by QUANTIZE when removing gas (roughly, in reality around 2 * MOLAR_ACCURACY less)
#define MAXIMUM_ERROR_GAS_REMOVAL (MOLAR_ACCURACY * GAS_TYPE_COUNT)
