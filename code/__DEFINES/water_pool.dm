/// Water a tile of a pool holds when it is full, in litres
#define POOL_TILE_LITRES 1000
/// Water per tile from which the pool can be waded in, in litres
#define POOL_SHALLOW_LITRES 100
/// Water per tile from which the pool has to be swum in, in litres
#define POOL_DEEP_LITRES 600
/// A pool with no more water than this only has a wet bottom: the film stays and trades nothing with the air, in litres
#define POOL_FILM_LITRES 0.01

/// Steps of a pool's depth
#define POOL_DEPTH_DRY 0
#define POOL_DEPTH_SHALLOW 1
#define POOL_DEPTH_DEEP 2

/// Steps of how deep things in a pool look immersed: up to the ankles, the waist or the neck of a person
#define POOL_LOOK_DRY 0
#define POOL_LOOK_ANKLES 1
#define POOL_LOOK_WAIST 2
#define POOL_LOOK_NECK 3
/// Water per tile from which people look immersed up to the waist, in litres. The other steps begin with those of the depth.
#define POOL_WAIST_LITRES 300
/// The looks up to the ankles and the waist stay until the water is this far below the line they began at, so that water swaying around the line doesn't flicker, in litres per tile.
/// The one up to the neck ends where swimming does.
#define POOL_LOOK_MARGIN 5
/// Source of TRAIT_IMMERSED that keeps things immersed while the turf changes their mask
#define POOL_LOOK_TRAIT "pool_look"

/// Heat that warms a litre of pool water by a kelvin, in joules
#define POOL_SPECIFIC_HEAT 100
/// Moles of vapor a litre of water makes
#define POOL_MOLES_PER_LITRE 55.5
/// Heat a mole of water takes to evaporate and gives back when it condenses, in joules. Equal to WATER_CONDENSATION_HEAT times CONDENSATION_HEAT_SHARE of MILLA, so a cycle through the air makes no heat.
#define POOL_EVAPORATION_HEAT 11000
/// The water gets no hotter than this: heat beyond it turns water into vapor, in kelvin
#define POOL_BOILING_TEMPERATURE T100C
/// Heat that turns a mole of water at the boiling temperature into vapor as warm, in joules. Counted from 0 K, vapor holds more heat than water does.
#define POOL_BOILING_HEAT (POOL_EVAPORATION_HEAT + (SPECIFIC_HEAT_WATER_VAPOR - POOL_SPECIFIC_HEAT / POOL_MOLES_PER_LITRE) * POOL_BOILING_TEMPERATURE)
/// Heat a litre of water at 0 C gives off when it freezes and takes back when it melts, in joules: 80 K of its own heat, as with real water
#define POOL_FREEZING_HEAT (80 * POOL_SPECIFIC_HEAT)
/// The ice closes into a sheet from this share of the water on
#define POOL_SHEET_CLOSES 0.1
/// The sheet breaks up under this share of the water
#define POOL_SHEET_OPENS 0.05
/// How long a hole in the sheet stays open
#define POOL_HOLE_TIME (1 MINUTES)
/// Force of an object that can break the sheet
#define POOL_ICE_BREAKING_FORCE 10
/// How long it takes to break the sheet from above, and from under it
#define POOL_ICE_BREAKING_TIME (3 SECONDS)
#define POOL_ICE_ESCAPE_TIME (10 SECONDS)
/// Heat a tile of water and the air above it trade per second and kelvin of difference, in watts per kelvin
#define POOL_HEAT_TRANSFER 100
/// Seconds in which the vapor above a pool covers all but 1/e of the way to its aim
#define POOL_VAPOR_TIME 20
/// Vapor a pool aims at above it, as a share of what air at the water's temperature can hold
#define POOL_VAPOR_SHARE 0.4
/// Water and air rest while their temperatures are this close, in kelvin
#define POOL_REST_TEMPERATURE 0.5
/// Water and air rest while the vapor is this close to the aim, as a share of the aim
#define POOL_REST_VAPOR 0.05
/// How long a pool at rest waits before it looks at its air again
#define POOL_REST_TIME (6 SECONDS)

/// Moles of water vapor a tile of air can hold at `kelvins`, by the Arden Buck equation over water and over ice, as MILLA condenses by
#define WATER_SATURATION_MOLES(kelvins) (0.61121 * (NUM_E ** ((kelvins) > T0C \
	? (18.678 - ((kelvins) - T0C) / 234.5) * (((kelvins) - T0C) / (257.14 + (kelvins) - T0C)) \
	: (23.036 - ((kelvins) - T0C) / 333.7) * (((kelvins) - T0C) / (279.82 + (kelvins) - T0C)))) * CELL_VOLUME / (R_IDEAL_GAS_EQUATION * (kelvins)))

/// Most water and ice a tile of a wet floor holds together, in litres
#define WET_FLOOR_LITRES 10
/// Water or ice that a time given to MakeSlippery() or MakeDry() stands for, in litres per decisecond: 0.005 litres for 80 seconds
#define WET_FLOOR_LITRES_PER_TIME (0.005 / (80 SECONDS))
/// Water and ice up to this count as gone, in litres. More of it makes more vapor than the least that dries at once, MOLAR_ACCURACY * 2.
#define WET_FLOOR_TRACE_LITRES 0.000004
/// Water that covers the whole tile, in litres. Less of it dries as much slower as it covers less.
#define WET_FLOOR_COVER_LITRES 0.05
/// The least share of a tile that wet spots cover
#define WET_FLOOR_LEAST_COVER 0.07
/// Seconds in which the vapor over a floor covered with water covers all but 1/e of the way to its aim
#define WET_FLOOR_VAPOR_TIME 35
/// A floor with less water and ice than this is only damp, in litres
#define WET_FLOOR_DAMP_LITRES 0.1
/// A floor with at least this much liquid water has a puddle, in litres
#define WET_FLOOR_PUDDLE_LITRES 1
/// Water that a stroke of a mop leaves on the floor, in litres
#define WET_FLOOR_FILM_LITRES 0.005
/// The most water a stroke of a mop moves into a bucket, in litres
#define WET_FLOOR_MOP_LITRES 2
/// The most water a step of drying boots or an action of a cleanbot takes off a tile, in litres
#define WET_FLOOR_STEP_LITRES 1
/// Vapor a damp floor aims at, as a share of what the air can hold. One with more on it aims at POOL_VAPOR_SHARE.
#define WET_FLOOR_DAMP_VAPOR_SHARE 0.8
/// The most by which the vapor that air can hold falls per kelvin of cooling, from 0 C up, as a share of it
#define WET_FLOOR_VAPOR_SLOPE 0.0787
/// In air thinner than this water freezes and makes no vapor, in moles per tile. The pressure is about 1 kPa, near the least at which water stays liquid.
#define WET_FLOOR_LEAST_MOLES 1
/// Nothing freezes or melts while the air is this close to 0 C, in kelvin
#define WET_FLOOR_REST_TEMPERATURE 0.1
/// How long a wet floor waits before it looks at its air again. While it freezes or melts it doesn't wait.
#define WET_FLOOR_LOOK_TIME (6 SECONDS)

/// Litres in a unit of a reagent container
#define POOL_LITRES_PER_UNIT 0.1
/// A reagent container drops a reagent it has less of than this, in units, so one with no more room than this is full
#define POOL_LEAST_UNITS 0.1

/// Litres per second a pool panel lets in or out
#define POOL_FLOW_RATE 50
/// What the pipes of a pool panel do
#define POOL_FLOW_OFF "off"
#define POOL_FLOW_FILL "fill"
#define POOL_FLOW_DRAIN "drain"
