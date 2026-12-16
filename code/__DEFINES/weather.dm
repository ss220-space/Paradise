#define STARTUP_STAGE 1
#define MAIN_STAGE 2
#define WIND_DOWN_STAGE 3
#define END_STAGE 4

#define MAXIMUM_WEATHER_SEVERITY 100
#define THUNDER_VOLUME 80

//WEATHER FLAGS
/// If weather will fill open reagent containers standing in its affected areas
#define WEATHER_TURFS (1<<0)
/// If weather will affect mobs
#define WEATHER_MOBS (1<<1)
/// If weather will apply thunder strikes to turfs
#define WEATHER_THUNDER (1<<2)
/// If weather will be allowed to affect indoor areas
#define WEATHER_INDOORS (1<<3)
/// If weather is endless and can only be stopped manually
#define WEATHER_ENDLESS (1<<4)
/// If weather will be detected by a barometer
#define WEATHER_BAROMETER (1<<5)
/// If weather temperature ignores clothing insulation when adjusting bodytemperature
#define WEATHER_TEMPERATURE_BYPASS_CLOTHING (1<<6)
/// Alerts are only sent to people within affected area rather than on affected z-levels
#define WEATHER_STRICT_ALERT (1<<7)

/// Does weather have any type of processing related to mobs, turfs, or thunder?
#define FUNCTIONAL_WEATHER (WEATHER_TURFS|WEATHER_MOBS|WEATHER_THUNDER)

// Subsystem task indexes for /datum/controller/subsystem/weather
#define SSWEATHER_MOBS 1
/// Fills open reagent containers standing in the affected areas.
#define SSWEATHER_REAGENTS 2
#define SSWEATHER_THUNDER 3

// Indexes for weather_data list to override behaviors
#define WEATHER_FORCED_AREAS "Areas"
#define WEATHER_FORCED_FLAGS "Flags"
#define WEATHER_FORCED_REAGENT "Reagent"
#define WEATHER_FORCED_THUNDER "Thunder Chance"
#define WEATHER_FORCED_TELEGRAPH "Telegraph Duration"
#define WEATHER_FORCED_END "End Duration"
#define WEATHER_FORCED_DURATION "Weather Duration"

/// Reagent units an open container collects per weather tick. Every eligible container gets this much,
/// so the rate no longer depends on a random turf landing on it.
#define WEATHER_REAGENT_VOLUME 5

/// 1 / 400 chance for a turf to get a thunder strike per tick (death and destruction to mobs/equipment in area)
#define THUNDER_CHANCE_INSANE 0.0025
/// 1 / 1,000 chance for a turf to get a thunder strike per tick (damage to mobs/equipment in area)
#define THUNDER_CHANCE_HIGH 0.001
/// 1 / 5,000 chance for a turf to get a thunder strike per tick (sporadic damage to mobs/equipment in area)
#define THUNDER_CHANCE_AVERAGE 0.0002
/// 1 / 20,000 chance for a turf to get a thunder strike per tick (rare damage to mobs/equipment in area)
#define THUNDER_CHANCE_RARE 0.00005
/// 1 / 50,000 chance for a turf to get a thunder strike per tick (almost no damage to mobs/equipment in area)
#define THUNDER_CHANCE_VERY_RARE 0.00002

#define MAX_TURFS_PER_TICK 1000
