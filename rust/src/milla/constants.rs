/// How many Z levels we allow before being suspicious that the wrong number was sent.
pub(crate) const MAX_Z_LEVELS: i32 = 20;

/// How big is the map? Assumed square.
pub(crate) const MAP_SIZE: usize = 255;

/// One atmosphere, in kPa.
pub(crate) const ONE_ATMOSPHERE: f32 = 101.325;

/// The temperature of space, in Kelvin
pub(crate) const TCMB: f32 = 2.725;

/// 0 degrees Celsius, in Kelvin
pub(crate) const T0C: f32 = 273.15;

/// 20 degrees Celsius, in Kelvin
pub(crate) const T20C: f32 = T0C + 20.0;

/// How well does heat transfer in ideal circumstances?
pub(crate) const OPEN_HEAT_TRANSFER_COEFFICIENT: f32 = 0.4;

/// The constant R from the ideal gas equation.
pub(crate) const R_IDEAL_GAS_EQUATION: f32 = 8.31;

/// How big a tile is, in liters.
pub(crate) const TILE_VOLUME: f32 = 2500.0;

/// How many moles of toxins are needed for a fire to exist. For reasons, this is also how hany
pub(crate) const TOXINS_MIN_VISIBILITY_MOLES: f32 = 0.5;
pub(crate) const SLEEPING_GAS_VISIBILITY_MOLES: f32 = 1.0;
pub(crate) const WATER_VAPOR_VISIBILITY_MOLES: f32 = 2.0;
/// The amounts of water vapor, in moles, at which its haze gets thicker. The first makes it visible.
pub(crate) const WATER_VAPOR_HAZE_MOLES: [f32; 4] = [WATER_VAPOR_VISIBILITY_MOLES, 5.0, 10.0, 20.0];
pub(crate) const TRITIUM_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const FREON_VISIBILITY_MOLES: f32 = 7.5;
pub(crate) const MIASMA_VISIBILITY_MOLES: f32 = 15.0;
pub(crate) const PROTO_NITRATE_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const ZAUKER_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const NITRIUM_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const HEALIUM_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const HALON_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const HYPER_NOBLIUM_VISIBILITY_MOLES: f32 = 0.25;
pub(crate) const ANTINOBLIUM_VISIBILITY_MOLES: f32 = 0.25;

/// How much stuff needs to react before we think hotspots and BYOND care.
pub(crate) const REACTION_SIGNIFICANCE_MOLES: f32 = 0.1;

/// How hot does it need to be for Agent B to work?
pub(crate) const AGENT_B_CONVERSION_TEMP: f32 = 900.0;

/// How hot does it need to be for sleeping gass to break down?
pub(crate) const SLEEPING_GAS_BREAKDOWN_TEMP: f32 = 1400.0;

/// How much water vapor is produced per plasma burnt.
pub(crate) const WATER_VAPOR_PER_PLASMA_BURNT: f32 = 6.0;

pub(crate) const GAS_O2: usize = 0;
pub(crate) const GAS_CO2: usize = 1;
pub(crate) const GAS_N2: usize = 2;
pub(crate) const GAS_PLASMA: usize = 3;
pub(crate) const GAS_N2O: usize = 4;
pub(crate) const GAS_AGENT_B: usize = 5;
pub(crate) const GAS_HYDROGEN: usize = 6;
pub(crate) const GAS_WATER_VAPOR: usize = 7;
pub(crate) const GAS_TRITIUM: usize = 8;
pub(crate) const GAS_BZ: usize = 9;
pub(crate) const GAS_PLUOXIUM: usize = 10;
pub(crate) const GAS_MIASMA: usize = 11;
pub(crate) const GAS_FREON: usize = 12;
pub(crate) const GAS_NITRIUM: usize = 13;
pub(crate) const GAS_HEALIUM: usize = 14;
pub(crate) const GAS_PROTO_NITRATE: usize = 15;
pub(crate) const GAS_ZAUKER: usize = 16;
pub(crate) const GAS_HALON: usize = 17;
pub(crate) const GAS_HELIUM: usize = 18;
pub(crate) const GAS_ANTINOBLIUM: usize = 19;
pub(crate) const GAS_HYPER_NOBLIUM: usize = 20;

pub(crate) const GAS_COUNT: usize = GAS_HYPER_NOBLIUM + 1;

/// The two axes, Y and X. The order is arbitrary, but may break things if changed.
pub(crate) const AXES: [(i32, i32); 2] = [(1, 0), (0, 1)];

/// The index of the X axis in AXES.
pub(crate) const AXIS_X: usize = 0;
/// The index of the Y axis in AXES.
pub(crate) const AXIS_Y: usize = 1;

/// The four directions: up, down, right, and left. The order is arbitrary, but may break things if changed.
pub(crate) const DIRECTIONS: [(i32, i32); 4] = [(1, 0), (-1, 0), (0, -1), (0, 1)];

/// Gives the axis for each direction.
pub(crate) const DIRECTION_AXIS: [usize; 4] = [0, 0, 1, 1];

// The numbers here are completely wrong for actual gases, but they're what LINDA used, so we'll
// keep them for now.

pub(crate) const SPECIFIC_HEAT_OXYGEN: f32 = 20.0;
pub(crate) const SPECIFIC_HEAT_CARBON_DIOXIDE: f32 = 30.0;
pub(crate) const SPECIFIC_HEAT_NITROGEN: f32 = 20.0;
pub(crate) const SPECIFIC_HEAT_TOXINS: f32 = 200.0;
pub(crate) const SPECIFIC_HEAT_SLEEPING_AGENT: f32 = 40.0;
pub(crate) const SPECIFIC_HEAT_AGENT_B: f32 = 300.0;
pub(crate) const SPECIFIC_HEAT_HYDROGEN: f32 = 15.0;
pub(crate) const SPECIFIC_HEAT_WATER_VAPOR: f32 = 33.0;
pub(crate) const SPECIFIC_HEAT_TRITIUM: f32 = 10.0;
pub(crate) const SPECIFIC_HEAT_BZ: f32 = 20.0;
pub(crate) const SPECIFIC_HEAT_PLUOXIUM: f32 = 80.0;
pub(crate) const SPECIFIC_HEAT_MIASMA: f32 = 20.0;
pub(crate) const SPECIFIC_HEAT_FREON: f32 = 600.0;
pub(crate) const SPECIFIC_HEAT_NITRIUM: f32 = 10.0;
pub(crate) const SPECIFIC_HEAT_HEALIUM: f32 = 10.0;
pub(crate) const SPECIFIC_HEAT_PROTO_NITRATE: f32 = 30.0;
pub(crate) const SPECIFIC_HEAT_ZAUKER: f32 = 350.0;
pub(crate) const SPECIFIC_HEAT_HALON: f32 = 175.0;
pub(crate) const SPECIFIC_HEAT_HELIUM: f32 = 15.0;
pub(crate) const SPECIFIC_HEAT_ANTINOBLIUM: f32 = 1.0;
pub(crate) const SPECIFIC_HEAT_HYPER_NOBLIUM: f32 = 2000.0;

// Convenience array, so we can add loop through gases and calculate heat capacity.
pub(crate) const SPECIFIC_HEATS: [f32; GAS_COUNT] = [
    SPECIFIC_HEAT_OXYGEN,
    SPECIFIC_HEAT_CARBON_DIOXIDE,
    SPECIFIC_HEAT_NITROGEN,
    SPECIFIC_HEAT_TOXINS,
    SPECIFIC_HEAT_SLEEPING_AGENT,
    SPECIFIC_HEAT_AGENT_B,
    SPECIFIC_HEAT_HYDROGEN,
    SPECIFIC_HEAT_WATER_VAPOR,
    SPECIFIC_HEAT_TRITIUM,
    SPECIFIC_HEAT_BZ,
    SPECIFIC_HEAT_PLUOXIUM,
    SPECIFIC_HEAT_MIASMA,
    SPECIFIC_HEAT_FREON,
    SPECIFIC_HEAT_NITRIUM,
    SPECIFIC_HEAT_HEALIUM,
    SPECIFIC_HEAT_PROTO_NITRATE,
    SPECIFIC_HEAT_ZAUKER,
    SPECIFIC_HEAT_HALON,
    SPECIFIC_HEAT_HELIUM,
    SPECIFIC_HEAT_ANTINOBLIUM,
    SPECIFIC_HEAT_HYPER_NOBLIUM,
];

pub(crate) const FIRE_MINIMUM_TEMPERATURE_TO_EXIST: f32 = 100.0 + T0C;

/// How hot does it need to be for a plasma fire to start?
pub(crate) const PLASMA_BURN_MIN_TEMP: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST;

/// How hot does it need to be for a plasma fire to work as well as possible?
pub(crate) const PLASMA_BURN_OPTIMAL_TEMP: f32 = 1370.0 + T0C;

/// How much of the plasma are we willing to burn each tick?
pub(crate) const PLASMA_BURN_MAX_RATIO: f32 = 0.02;

/// How much of the plasma do we burn anyway if the ratio would make it really small?
pub(crate) const PLASMA_BURN_MIN_MOLES: f32 = 0.001;

/// How much of a boost to burn ratio do we give to hotspots?
pub(crate) const PLASMA_BURN_HOTSPOT_RATIO_BOOST: f32 = 10.0;

/// How much oxygen do we use per plasma?
pub(crate) const PLASMA_BURN_OXYGEN_PER_PLASMA: f32 = 0.4;

/// How hot does hydrogen need to be for it to ignite?
pub(crate) const HYDROGEN_MIN_IGNITE_TEMP: f32 = 500.0 + T0C;

/// How hot does hydrogen need to be for it to burn as well as possible?
pub(crate) const HYDROGEN_OPTIMAL_BURN_TEMP: f32 = 2500.0 + T0C;

/// How much of the hydrogen are we willing to burn each tick?
pub(crate) const HYDROGEN_BURN_MAX_RATIO: f32 = 0.07;

/// How much oxygen do we consume for every hydrogen?
pub(crate) const HYDROGEN_BURN_OXYGEN_PER_HYDROGEN: f32 = 0.5;

/// How much thermal energy is produced, in joules per mole of agent b.
pub(crate) const AGENT_B_CONVERSION_ENERGY: f32 = 20_000.0;

/// How much thermal energy is produced, in joules per mole of sleeping agent.
pub(crate) const NITROUS_BREAKDOWN_ENERGY: f32 = 200_000.0;

/// A tile with no more water vapor than this, in moles, condenses nothing: the trace stays in the
/// air, so that no water is lost and no floor gets wet from it.
pub(crate) const WATER_VAPOR_MIN_SATURATION_MOLES: f32 = 0.001;

/// The heat water gives off when it condenses, in joules per mole.
pub(crate) const WATER_CONDENSATION_HEAT: f32 = 44_000.0;

/// The share of WATER_CONDENSATION_HEAT that goes into the tile's air, from 0 (condensing leaves
/// the temperature alone) to 1 (all of it).
pub(crate) const CONDENSATION_HEAT_SHARE: f32 = 0.25;

/// Water has no heat of condensation from this temperature up, in kelvin. Below it, the vapor a
/// tile can hold only grows with the temperature, so a condensing tile has one balance point.
pub(crate) const WATER_CRITICAL_TEMPERATURE: f64 = 647.1;

/// Condensing with heat aims at this share of vapor above what the tile can hold, and leaves a tile
/// with up to twice this share alone. Wide enough for the rounding of a tile's f32 values, so a
/// tile in balance stays as it is.
pub(crate) const CONDENSATION_BALANCE_MARGIN: f64 = 2e-5;

/// The balance point is known well enough once it is bracketed this closely, in kelvin.
pub(crate) const CONDENSATION_BALANCE_WIDTH: f64 = 1e-6;

/// The most steps the search for the balance point takes. Halving a bracket of
/// WATER_CRITICAL_TEMPERATURE down to CONDENSATION_BALANCE_WIDTH takes 30.
pub(crate) const CONDENSATION_BALANCE_STEPS: usize = 64;

/// How long a tile that condensed keeps its vapor in the air before it condenses and is reported to
/// DM again, in hundredths of a second of game time.
pub(crate) const CONDENSATION_RECORD_WAIT: u8 = 100;

// How much thermal energy is produced, in joules per mole of water vapor.
pub(crate) const WATER_VAPOR_BREAKDOWN_ENERGY: f32 = 200.0;

/// How much thermal energy is produced, in joules per mole of sleeping toxins.
pub(crate) const PLASMA_BURN_ENERGY: f32 = 3_000_000.0;

/// How much thermal energy is produced, in joules per mole of hydrogen.
pub(crate) const HYDROGEN_BURN_ENERGY: f32 = 2_500_000.0;

/// We allow small deviations in tests as our spring chain solution is not exact.
#[cfg(test)]
pub(crate) const TEST_TOLERANCE: f32 = 0.1;

/// When space cooling starts, in Kelvin.
pub(crate) const SPACE_COOLING_THRESHOLD: f32 = T20C;

/// Lose this amount of heat energy per tick if above SPACE_COOLING_THRESHOLD.
pub(crate) const SPACE_COOLING_FLAT: f32 = 200.0;

/// Lose this ratio of heat energy per Kelvin per tick if above SPACE_COOLING_THRESHOLD.
pub(crate) const SPACE_COOLING_TEMPERATURE_RATIO: f32 = 0.4;

/// Tiles with less than this much gas will become empty.
pub(crate) const MINIMUM_NONZERO_MOLES: f32 = 0.1;

/// How many iterations of gas flow are we willing to run per tick?
pub(crate) const MAX_ITERATIONS: usize = 100;

/// When we stop caring about gas changes and end iteration, in moles on a single tile.
pub(crate) const GAS_CHANGE_SIGNIFICANCE: f32 = 0.01;

/// When we stop caring about gas changes and end iteration, roughly as a fraction of the gas.
pub(crate) const GAS_CHANGE_SIGNIFICANCE_FRACTION: f32 = 0.001;

/// When we stop caring about thermal energy changes and end iteration, in thermal energy on a
/// single tile.
pub(crate) const THERMAL_CHANGE_SIGNIFICANCE: f32 = 0.1;

/// When we stop caring about thermal energy changes and end iteration, roughly as a fraction of
/// the thermal energy.
pub(crate) const THERMAL_CHANGE_SIGNIFICANCE_FRACTION: f32 = 0.001;

/// Controls how strongly each type of gas moves towards an even spread, ignoring wind.
/// [0.0, f32::INFINITY]
pub(crate) const DIFFUSION_SPEED: f32 = 0.2;

/// Controls how quickly the wind moves air.
/// (0.0, f32::INFINITY]
pub(crate) const WIND_STRENGTH: f32 = 8.0;

/// Controls how fast the wind changes towards what the current pressur gradient wants.
/// (0.0, 1.0], a value of 0.25 means getting 25% closer every tick.
pub(crate) const WIND_ACCELERATION: f32 = 0.05;

/// Controls how quickly the wind spreads from tile to tile.
/// [0.0, f32::INFINITY]
pub(crate) const WIND_SPEED: f32 = 0.5;

/// A hard cap on how strong wind can become.
/// [0.0, f32::INFINITY]
pub(crate) const MAX_WIND: f32 = f32::INFINITY;

/// How fast should temperature flow?
/// [0.0, f32::INFINITY]
pub(crate) const TEMPERATURE_FLOW_RATE: f32 = 0.2;

/// Pressure-flux model: the tick length the per-tick speeds below were tuned at, in seconds. Speeds
/// are set per game second; a tick of this length runs exactly the tuned per-tick values.
pub(crate) const FLUX_TUNING_TICK_SECONDS: f32 = 0.15;

/// Pressure-flux model: the shortest and longest game time one tick may cover, in seconds. Longer
/// ticks (lag, a paused subsystem) are cut to the longest, so the air never takes one huge step.
pub(crate) const FLUX_TICK_SECONDS_MIN: f32 = 0.05;
pub(crate) const FLUX_TICK_SECONDS_MAX: f32 = 0.25;

/// The tick length MILLA's per-tick rules besides air flow (reactions, hotspot growth, wall heat
/// conduction, sealed-tile cooling) were written for, in seconds: a tick this long runs each rule's
/// amount as it is, a shorter one scales it down to keep the amount per game second
/// (`simulate::reaction_scale`). Not FLUX_TUNING_TICK_SECONDS.
pub(crate) const REACTION_REFERENCE_TICK_SECONDS: f32 = 0.25;

/// Below this share of a stock, a per-tick amount scales linearly with the tick length: the exact
/// scale differs from it by less than a millionth of itself.
pub(crate) const REACTION_SCALE_LINEAR_SHARE: f32 = 1e-6;

/// Pressure-flux model: the longest substep of the implicit solve, in seconds. The solve's error
/// grows with the step (the 10x10 room vents ~22 % slower at 0.25 s steps than at 0.1 s), so a
/// longer tick is solved in equal substeps; ticks up to this length take one solve. Mixing runs once
/// per substep too, with a share per border of at most FLUX_MIXING_SHARE_MAX.
pub(crate) const FLUX_SUBSTEP_SECONDS_MAX: f32 = FLUX_TUNING_TICK_SECONDS;

/// Pressure-flux model: conductance between two open neighbouring tiles at spread 1, per game second
/// (100 per 0.15 s tick). Large, so a room evens out its pressure within a tick or two, as sound
/// would.
pub(crate) const FLUX_CONDUCTANCE: f32 = 100.0 / FLUX_TUNING_TICK_SECONDS;

/// Pressure-flux model: conductance from a tile to space at breach 1, per game second. A 10x10 room
/// with a 1-tile hole reaches 10 % pressure in about 1.4 s, inside the real-life band of 1.2-1.9 s.
pub(crate) const FLUX_VENT_CONDUCTANCE: f32 = 230.0;

/// The range of the breach scale, which multiplies FLUX_VENT_CONDUCTANCE. The same room reaches
/// 10 % pressure in about 4.4 s at the slowest and 0.64 s at the fastest.
pub(crate) const AIR_BREACH_MIN: f32 = 0.25;
pub(crate) const AIR_BREACH_MAX: f32 = 3.65;

/// The range of the spread scale, which multiplies FLUX_CONDUCTANCE. The solver's passes grow with it.
pub(crate) const AIR_SPREAD_MIN: f32 = 0.25;
pub(crate) const AIR_SPREAD_MAX: f32 = 1.5;

/// The range of the mixing scale, which multiplies FLUX_MIXING_RATE.
pub(crate) const AIR_MIXING_MIN: f32 = 0.0;
pub(crate) const AIR_MIXING_MAX: f32 = 1.0;

/// Pressure-flux model: over-relaxation factor of the SOR solve.
pub(crate) const FLUX_OMEGA: f64 = 1.85;

/// Pressure-flux model: the solve stops when no tile's amount moves by more than this many moles in
/// a pass, plus FLUX_TOLERANCE_RELATIVE of the tile's amount.
pub(crate) const FLUX_TOLERANCE: f64 = 1e-3;
pub(crate) const FLUX_TOLERANCE_RELATIVE: f64 = 1e-6;

/// Pressure-flux model: most SOR passes per tick and level; beyond it the level falls back to the
/// legacy solver for that tick. The most a venting hall needs, at the top AIR_SPREAD, is a bit over 400.
pub(crate) const FLUX_MAX_PASSES: usize = 600;

/// Pressure-flux model: share of the smaller side's moles two open neighbours swap to mix their
/// gases at mixing 1, per game second: today's diffusion rate per 0.15 s tick.
pub(crate) const FLUX_MIXING_RATE: f32 = DIFFUSION_SPEED / FLUX_TUNING_TICK_SECONDS;

/// Pressure-flux model: the largest share one border swaps in one substep. The swap is explicit:
/// all of a tile's borders read the same air, so with a share past 0.25 a tile with four open
/// borders gives away more of a gas than it holds, and mixing makes gas. At a fifth a tile may also
/// have a vertical border (`MIXING_BORDERS_FULL`).
pub(crate) const FLUX_MIXING_SHARE_MAX: f32 = 0.2;

/// Pressure-flux model: share of the swapped gases' heat that crosses with them when two open
/// neighbours mix, so heat spreads in still air at today's rate (legacy weighs the heat that flows
/// in by TEMPERATURE_FLOW_RATE).
pub(crate) const FLUX_HEAT_MIXING_RATE: f32 = TEMPERATURE_FLOW_RATE;

/// Direct multiplier on strength of wind reported to BYOND (legacy model).
/// [0.0, f32::INFINITY]
pub(crate) const BYOND_WIND_MULTIPLIER: f32 = 0.5;

/// The moles in a tile of standard air (101.325 kPa at 20 degrees C), as DM's MOLES_CELLSTANDARD.
pub(crate) const MOLES_CELLSTANDARD: f32 =
    ONE_ATMOSPHERE * TILE_VOLUME / (T20C * R_IDEAL_GAS_EQUATION);

/// Flux model: the dynamic pressure from which a tile's outgoing flow is reported as WIND,
/// q = |flow|^2 * MOLES_CELLSTANDARD / moles, with the flow in tiles of standard air per second.
/// Weaker wind than this is not drawn. DM pushes things only from a much stronger one.
pub(crate) const WIND_REPORT_Q: f32 = 50.0;

/// Flux model: the fewest moles the WIND report divides by, so a tile the flow emptied has a
/// finite dynamic pressure. DM's push uses the same floor.
pub(crate) const WIND_REPORT_MOLES_MIN: f32 = 1e-3;

/// The smallest temperature allowed for the purpose of caluclating pressure.
/// Prevents weirdness from absolute-zero gas having no pressure at all.
pub(crate) const MINIMUM_TEMPERATURE_FOR_PRESSURE: f32 = 1.0;

/// How many values a watched tile's summary takes up: the pressure, a bitmask of the gases, then
/// the moles of the gases in WATCHED_SCRUB_GASES.
pub(crate) const WATCHED_TILE_SIZE: usize = 3;

/// The gases whose moles a watched tile's summary adds up: what a mapped scrubber filters
/// (`vent_scrubber/on` in BYOND). A scrubber filtering only some of them can't find more than this
/// sum, so it skips reading the tile while the sum is under MINIMUM_MOLE_COUNT by more than a
/// rounding error (SCRUBBER_WATCHED_MOLES_LIMIT in BYOND).
pub(crate) const WATCHED_SCRUB_GASES: [usize; 3] = [GAS_CO2, GAS_PLASMA, GAS_N2O];

/// How many moles of a gas a watched tile needs for its bit to be set.
/// A scrubber scrubs when its gases add up to more than 0.01 moles (MINIMUM_MOLE_COUNT in BYOND).
/// With every gas at or under this, all GAS_COUNT gases together stay under that, so a scrubber
/// that sees none of its gases' bits would not have scrubbed anyway.
pub(crate) const WATCHED_GAS_PRESENT_MOLES: f32 = 0.0004;

/// What a watched tile reports when MILLA doesn't have it: a negative pressure, which BYOND reads
/// as "unknown, read the air the normal way", every gas bit set, and the largest scrubbed moles.
pub(crate) const WATCHED_TILE_UNKNOWN: (f32, u32, f32) = (-1.0, (1 << GAS_COUNT) - 1, f32::MAX);

/// Length of a turf's milla_data list that milla_load_turfs() reads: airtight sides (4), atmos mode
/// and environment (2), gases (GAS_COUNT), temperature (1), superconductivity (4).
pub(crate) const LOADED_TILE_DATA_LEN: usize = 4 + 2 + GAS_COUNT + 1 + 4;

/// The same list with the vertical links (open up, open down) at the end.
pub(crate) const LOADED_TILE_DATA_LEN_VERTICAL: usize = LOADED_TILE_DATA_LEN + 2;

pub(crate) const MINIMUM_MOLE_COUNT: f32 = 0.01;
pub(crate) const MOLES_GAS_VISIBLE: f32 = 0.25;

// Miasma Sterilization
pub(crate) const MIASTER_STERILIZATION_TEMP: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST + 70.0;
pub(crate) const MIASTER_STERILIZATION_MAX_HUMIDITY: f32 = 0.1;
pub(crate) const MIASTER_STERILIZATION_RATE_BASE: f32 = 20.0;
pub(crate) const MIASTER_STERILIZATION_RATE_SCALE: f32 = 20.0;
pub(crate) const MIASTER_STERILIZATION_ENERGY: f32 = 2e3;

// Plasma Fire
pub(crate) const OXYGEN_BURN_RATIO_BASE: f32 = 1.4;
pub(crate) const SUPER_SATURATION_THRESHOLD: f32 = 96.0;

// Hydrogen Fire
pub(crate) const FIRE_HYDROGEN_ENERGY_RELEASED: f32 = 2.8e6;

// Tritium Fire
pub(crate) const TRITIUM_MINIMUM_BURN_TEMPERATURE: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST;
pub(crate) const FIRE_TRITIUM_ENERGY_RELEASED: f32 = FIRE_HYDROGEN_ENERGY_RELEASED;
pub(crate) const TRITIUM_OXYGEN_FULLBURN: f32 = 10.0;
pub(crate) const FIRE_TRITIUM_BURN_RATE_DELTA: f32 = 2.0;
pub(crate) const TRITIUM_RADIATION_MINIMUM_MOLES: f32 = 0.1;
pub(crate) const TRITIUM_RADIATION_RELEASE_THRESHOLD: f32 = FIRE_TRITIUM_ENERGY_RELEASED;
pub(crate) const TRITIUM_RADIATION_RANGE_DIVISOR: f32 = 0.5;

// Freon Fire
pub(crate) const FREON_MAXIMUM_BURN_TEMPERATURE: f32 = 283.0;
pub(crate) const FREON_LOWER_TEMPERATURE: f32 = 60.0;
pub(crate) const FREON_TERMINAL_TEMPERATURE: f32 = 20.0;
pub(crate) const FREON_OXYGEN_FULLBURN: f32 = 10.0;
pub(crate) const FREON_BURN_RATE_DELTA: f32 = 4.0;
pub(crate) const FIRE_FREON_ENERGY_CONSUMED: f32 = 3e5;
pub(crate) const HOT_ICE_FORMATION_MAXIMUM_TEMPERATURE: f32 = 160.0;
pub(crate) const HOT_ICE_FORMATION_MINIMUM_TEMPERATURE: f32 = 120.0;
pub(crate) const HOT_ICE_FORMATION_PROB: f32 = 0.02;

// N2O Formation
pub(crate) const N2O_FORMATION_MIN_TEMPERATURE: f32 = 200.0;
pub(crate) const N2O_FORMATION_MAX_TEMPERATURE: f32 = 250.0;
pub(crate) const N2O_FORMATION_ENERGY: f32 = 10000.0;

// N2O Decomposition
pub(crate) const N2O_DECOMPOSITION_ENERGY: f32 = 200000.0;

// BZ Formation
pub(crate) const BZ_FORMATION_MAX_TEMPERATURE: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST - 60.0;
pub(crate) const BZ_FORMATION_ENERGY: f32 = 80000.0;

// Pluoxium Formation
pub(crate) const PLUOXIUM_FORMATION_MIN_TEMP: f32 = 50.0;
pub(crate) const PLUOXIUM_FORMATION_MAX_TEMP: f32 = T0C;
pub(crate) const PLUOXIUM_FORMATION_MAX_RATE: f32 = 5.0;
pub(crate) const PLUOXIUM_FORMATION_ENERGY: f32 = 250.0;

// Nitrium Formation
pub(crate) const NITRIUM_FORMATION_MIN_TEMP: f32 = 1500.0;
pub(crate) const NITRIUM_FORMATION_TEMP_DIVISOR: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST * 8.0;
pub(crate) const NITRIUM_FORMATION_ENERGY: f32 = 100000.0;

// Nitrium Decomposition
pub(crate) const NITRIUM_DECOMPOSITION_MAX_TEMP: f32 = T0C + 70.0;
pub(crate) const NITRIUM_DECOMPOSITION_TEMP_DIVISOR: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST * 8.0;
pub(crate) const NITRIUM_DECOMPOSITION_ENERGY: f32 = 30000.0;

// Freon Formation
pub(crate) const FREON_FORMATION_MIN_TEMPERATURE: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST + 100.0;

// Hyper-Noblium Formation
pub(crate) const NOBLIUM_FORMATION_MIN_TEMP: f32 = TCMB;
pub(crate) const NOBLIUM_FORMATION_MAX_TEMP: f32 = 15.0;
pub(crate) const NOBLIUM_FORMATION_ENERGY: f32 = 2e7;

// Halon
pub(crate) const HALON_COMBUSTION_ENERGY: f32 = 2500.0;
pub(crate) const HALON_COMBUSTION_MIN_TEMPERATURE: f32 = T0C + 70.0;
pub(crate) const HALON_COMBUSTION_TEMPERATURE_SCALE: f32 = FIRE_MINIMUM_TEMPERATURE_TO_EXIST * 10.0;
pub(crate) const HALON_COMBUSTION_MINIMUM_RESIN_MOLES: f32 =
    0.99 * HALON_COMBUSTION_MIN_TEMPERATURE / HALON_COMBUSTION_TEMPERATURE_SCALE;
pub(crate) const HALON_COMBUSTION_RESIN_VOLUME: f32 = 1.0;

// Healium Formation
pub(crate) const HEALIUM_FORMATION_MIN_TEMP: f32 = 25.0;
pub(crate) const HEALIUM_FORMATION_MAX_TEMP: f32 = 300.0;
pub(crate) const HEALIUM_FORMATION_ENERGY: f32 = 9000.0;

// Zauker Formation
pub(crate) const ZAUKER_FORMATION_MIN_TEMPERATURE: f32 = 50000.0;
pub(crate) const ZAUKER_FORMATION_MAX_TEMPERATURE: f32 = 75000.0;
pub(crate) const ZAUKER_FORMATION_TEMPERATURE_SCALE: f32 = 5e-6;
pub(crate) const ZAUKER_FORMATION_ENERGY: f32 = 5000.0;

// Zauker Decomposition
pub(crate) const ZAUKER_DECOMPOSITION_MAX_RATE: f32 = 20.0;
pub(crate) const ZAUKER_DECOMPOSITION_ENERGY: f32 = 460.0;

// Proto-Nitrate Formation
pub(crate) const PN_FORMATION_MIN_TEMPERATURE: f32 = 5000.0;
pub(crate) const PN_FORMATION_MAX_TEMPERATURE: f32 = 10000.0;
pub(crate) const PN_FORMATION_TEMPERATURE_SCALE: f32 = 5e-3;
pub(crate) const PN_FORMATION_ENERGY: f32 = 650.0;

// Proto-Nitrate Hydrogen Conversion
pub(crate) const PN_HYDROGEN_CONVERSION_THRESHOLD: f32 = 150.0;
pub(crate) const PN_HYDROGEN_CONVERSION_MAX_RATE: f32 = 5.0;
pub(crate) const PN_HYDROGEN_CONVERSION_ENERGY: f32 = 2500.0;

// Proto-Nitrate Tritium Conversion
pub(crate) const PN_TRITIUM_CONVERSION_MIN_TEMP: f32 = 150.0;
pub(crate) const PN_TRITIUM_CONVERSION_MAX_TEMP: f32 = 340.0;
pub(crate) const PN_TRITIUM_CONVERSION_ENERGY: f32 = 10000.0;
pub(crate) const PN_TRITIUM_CONVERSION_RAD_RELEASE_THRESHOLD: f32 = 10000.0;
pub(crate) const PN_TRITIUM_RAD_RANGE_DIVISOR: f32 = 0.5;

// Proto-Nitrate BZ Response
pub(crate) const PN_BZASE_MIN_TEMP: f32 = 260.0;
pub(crate) const PN_BZASE_MAX_TEMP: f32 = 280.0;
pub(crate) const PN_BZASE_ENERGY: f32 = 60000.0;
pub(crate) const PN_BZASE_RAD_RELEASE_THRESHOLD: f32 = 60000.0;
pub(crate) const PN_BZASE_RAD_RANGE_DIVISOR: f32 = 1.5;
pub(crate) const PN_BZASE_NUCLEAR_PARTICLE_DIVISOR: f32 = 5.0;
pub(crate) const PN_BZASE_NUCLEAR_PARTICLE_MAXIMUM: i32 = 6;
pub(crate) const PN_BZASE_NUCLEAR_PARTICLE_RADIATION_ENERGY_CONVERSION: f32 = 2.5;

// Antinoblium
pub(crate) const ANTINOBLIUM_CONVERSION_DIVISOR: f32 = 90.0;
pub(crate) const REACTION_OPPRESSION_MIN_TEMP: f32 = 20.0;

pub(crate) const MOLAR_ACCURACY: f32 = 0.0001;

pub(crate) const FREON_OPTIMAL_TEMP: f32 = 283.0;

pub(crate) const MINIMUM_HEAT_CAPACITY: f32 = 0.0003;

pub(crate) const REACTION_OPPRESSION_THRESHOLD: f32 = 5.0;
