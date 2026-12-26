/// Heat the burning wood of a sauna stove gives its stones, in watts
#define SAUNA_FIRE_POWER 30000
/// Heat a plank gives off as it burns, in joules
#define SAUNA_PLANK_HEAT 900000
/// Most planks a sauna stove holds
#define SAUNA_MAX_PLANKS 20
/// Heat that warms the stones by a kelvin, in joules
#define SAUNA_STONES_CAPACITY 20000
/// The stones get no hotter than this, in kelvin
#define SAUNA_STONES_LIMIT (T0C + 400)
/// Stones above this count as hot: the stove can't be moved or taken apart, and a small area keeps its heat, in kelvin
#define SAUNA_HOT_STONES (T0C + 40)
/// Heat the stones give the air per second and kelvin of difference, in watts per kelvin
#define SAUNA_HEAT_TRANSFER 100
/// The stones don't warm air from this temperature on, in kelvin
#define SAUNA_AIR_LIMIT (T0C + 80)
/// Stones no more than this much warmer than the air give it no heat, in kelvin
#define SAUNA_REST_TEMPERATURE 1
/// Seconds in which the stones without a fire under them lose all but 1/e of their heat by themselves, whatever air is around
#define SAUNA_STONES_COOLING_TIME 200
/// Longest step in which the heat of a pass is worked out, in seconds
#define SAUNA_HEAT_STEP 0.5
/// An area with more turfs than this doesn't keep the heat of a stove
#define SAUNA_MAX_TURFS 50

/// Air over this temperature with this many moles of vapor on a tile makes a sauna, in kelvin and moles
#define SAUNA_PERSON_TEMPERATURE (T0C + 45)
#define SAUNA_PERSON_VAPOR 1
/// Air that strains a person at the rate of 1, so that the times below pass as fast as the clock, in kelvin and moles of vapor on a tile.
/// The strain grows from nothing at SAUNA_PERSON_TEMPERATURE. SAUNA_STRAIN_DOUBLING_VAPOR moles over SAUNA_STRAIN_VAPOR double it.
#define SAUNA_STRAIN_TEMPERATURE (T0C + 80)
#define SAUNA_STRAIN_VAPOR 2
#define SAUNA_STRAIN_DOUBLING_VAPOR 10
/// The body copes with less strain than this: the time in the sauna doesn't get past SAUNA_MILD_TIME, and comes back to it
#define SAUNA_MILD_STRAIN 0.5
#define SAUNA_MILD_TIME 240
/// Clothes that keep out this share of the heat keep the sauna out
#define SAUNA_CLOTHES_PROTECTION 0.5
/// How long after the last time a stove reached them a person still counts as being in the sauna
#define SAUNA_LEAVE_TIME (5 SECONDS)
/// Seconds in the sauna, at a strain of 1, after which a person is warned, tires, gets burned and faints
#define SAUNA_WARNING_TIME 270
#define SAUNA_TIRING_TIME 300
#define SAUNA_BURNING_TIME 480
#define SAUNA_FAINTING_TIME 600
/// How many times faster the time in the sauna runs back outside of it
#define SAUNA_RECOVERY_RATE 2
/// Stamina loss a second in the sauna takes away while it relaxes
#define SAUNA_RELAXING_RATE 2
/// Stamina loss a second in the sauna adds once it tires, and the most it brings a person to
#define SAUNA_TIRING_RATE 1
#define SAUNA_TIRING_LIMIT 40
/// Burn damage per second in the sauna once it burns, at a strain of 1
#define SAUNA_BURN_RATE 0.5
