use crate::milla::constants::*;
use atomic_float::AtomicF32;
use bitflags::bitflags;
use meowtonin::ToByond;
use meowtonin::{misc::locate_xyz, ByondError, ByondResult, ByondValue, ByondXYZ};
use std::collections::HashSet;
use std::ops::{Add, Deref, DerefMut};
use std::sync::{atomic::AtomicBool, atomic::Ordering::Relaxed, RwLock};

/// Represents a collection of gases, with amounts in moles.
#[derive(Debug)]
pub(crate) struct GasSet {
    pub(crate) values: [f32; GAS_COUNT],
    moles_cache: AtomicF32,
    heat_capacity_cache: AtomicF32,
    dirty: AtomicBool,
}

#[allow(dead_code)]
impl GasSet {
    pub(crate) fn new() -> Self {
        GasSet {
            values: [0.0; GAS_COUNT],
            moles_cache: 0.0.into(),
            heat_capacity_cache: 0.0.into(),
            dirty: true.into(),
        }
    }
    pub(crate) fn o2(&self) -> f32 {
        self.values[GAS_O2]
    }
    pub(crate) fn set_o2(&mut self, value: f32) {
        self.values[GAS_O2] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn co2(&self) -> f32 {
        self.values[GAS_CO2]
    }
    pub(crate) fn set_co2(&mut self, value: f32) {
        self.values[GAS_CO2] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn n2(&self) -> f32 {
        self.values[GAS_N2]
    }
    pub(crate) fn set_n2(&mut self, value: f32) {
        self.values[GAS_N2] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn plasma(&self) -> f32 {
        self.values[GAS_PLASMA]
    }
    pub(crate) fn set_plasma(&mut self, value: f32) {
        self.values[GAS_PLASMA] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn n2o(&self) -> f32 {
        self.values[GAS_N2O]
    }
    pub(crate) fn set_n2o(&mut self, value: f32) {
        self.values[GAS_N2O] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn agent_b(&self) -> f32 {
        self.values[GAS_AGENT_B]
    }
    pub(crate) fn set_agent_b(&mut self, value: f32) {
        self.values[GAS_AGENT_B] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn hydrogen(&self) -> f32 {
        self.values[GAS_HYDROGEN]
    }
    pub(crate) fn set_hydrogen(&mut self, value: f32) {
        self.values[GAS_HYDROGEN] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn water_vapor(&self) -> f32 {
        self.values[GAS_WATER_VAPOR]
    }
    pub(crate) fn set_water_vapor(&mut self, value: f32) {
        self.values[GAS_WATER_VAPOR] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn tritium(&self) -> f32 {
        self.values[GAS_TRITIUM]
    }
    pub(crate) fn set_tritium(&mut self, value: f32) {
        self.values[GAS_TRITIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn bz(&self) -> f32 {
        self.values[GAS_BZ]
    }
    pub(crate) fn set_bz(&mut self, value: f32) {
        self.values[GAS_BZ] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn pluoxium(&self) -> f32 {
        self.values[GAS_PLUOXIUM]
    }
    pub(crate) fn set_pluoxium(&mut self, value: f32) {
        self.values[GAS_PLUOXIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn miasma(&self) -> f32 {
        self.values[GAS_MIASMA]
    }
    pub(crate) fn set_miasma(&mut self, value: f32) {
        self.values[GAS_MIASMA] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn freon(&self) -> f32 {
        self.values[GAS_FREON]
    }
    pub(crate) fn set_freon(&mut self, value: f32) {
        self.values[GAS_FREON] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn nitrium(&self) -> f32 {
        self.values[GAS_NITRIUM]
    }
    pub(crate) fn set_nitrium(&mut self, value: f32) {
        self.values[GAS_NITRIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn healium(&self) -> f32 {
        self.values[GAS_HEALIUM]
    }
    pub(crate) fn set_healium(&mut self, value: f32) {
        self.values[GAS_HEALIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn proto_nitrate(&self) -> f32 {
        self.values[GAS_PROTO_NITRATE]
    }
    pub(crate) fn set_proto_nitrate(&mut self, value: f32) {
        self.values[GAS_PROTO_NITRATE] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn zauker(&self) -> f32 {
        self.values[GAS_ZAUKER]
    }
    pub(crate) fn set_zauker(&mut self, value: f32) {
        self.values[GAS_ZAUKER] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn halon(&self) -> f32 {
        self.values[GAS_HALON]
    }
    pub(crate) fn set_halon(&mut self, value: f32) {
        self.values[GAS_HALON] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn helium(&self) -> f32 {
        self.values[GAS_HELIUM]
    }
    pub(crate) fn set_helium(&mut self, value: f32) {
        self.values[GAS_HELIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn antinoblium(&self) -> f32 {
        self.values[GAS_ANTINOBLIUM]
    }
    pub(crate) fn set_antinoblium(&mut self, value: f32) {
        self.values[GAS_ANTINOBLIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn hypernoblium(&self) -> f32 {
        self.values[GAS_HYPER_NOBLIUM]
    }
    pub(crate) fn set_hypernoblium(&mut self, value: f32) {
        self.values[GAS_HYPER_NOBLIUM] = value;
        self.dirty.store(true, Relaxed);
    }
    pub(crate) fn set_dirty(&mut self) {
        self.dirty.store(true, Relaxed);
    }
    /// Whether the totals are to be added up again at the next read.
    #[cfg(test)]
    pub(crate) fn is_dirty(&self) -> bool {
        self.dirty.load(Relaxed)
    }
    pub(crate) fn recalculate(&self) {
        let mut moles = 0.0;
        let mut heat_capacity = 0.0;
        for i in 0..GAS_COUNT {
            moles += self.values[i];
            heat_capacity += self.values[i] * SPECIFIC_HEATS[i];
        }
        self.moles_cache.store(moles, Relaxed);
        self.heat_capacity_cache.store(heat_capacity, Relaxed);
        self.dirty.store(false, Relaxed);
    }
    /// The heat capacity of this set of gases, in joules per kelvin.
    #[allow(clippy::needless_range_loop)]
    pub(crate) fn heat_capacity(&self) -> f32 {
        if self.dirty.load(Relaxed) {
            self.recalculate();
        }
        self.heat_capacity_cache.load(Relaxed)
    }
    /// The total number of moles of gas.
    #[allow(clippy::needless_range_loop)]
    pub(crate) fn moles(&self) -> f32 {
        if self.dirty.load(Relaxed) {
            self.recalculate();
        }
        self.moles_cache.load(Relaxed)
    }
    pub(crate) fn copy_from(&mut self, other: &GasSet) {
        for i in 0..GAS_COUNT {
            self.values[i] = other.values[i];
            let dirty = other.dirty.load(Relaxed);
            if dirty {
                self.dirty.store(true, Relaxed);
            } else {
                self.heat_capacity_cache
                    .store(other.heat_capacity_cache.load(Relaxed), Relaxed);
                self.moles_cache
                    .store(other.moles_cache.load(Relaxed), Relaxed);
                self.dirty.store(false, Relaxed);
            }
        }
    }
    pub(crate) fn add_gases(&mut self, other: &Self) {
        for i in 0..GAS_COUNT {
            self.values[i] += other.values[i];
        }
    }
    #[allow(dead_code)]
    pub(crate) fn clear(&mut self) {
        for i in 0..GAS_COUNT {
            self.values[i] = 0.0;
        }
    }
}

impl Clone for GasSet {
    fn clone(&self) -> Self {
        let mut clone = GasSet::new();
        clone.copy_from(self);
        clone
    }
}

impl Add for GasSet {
    type Output = Self;

    fn add(self, other: Self) -> Self {
        let mut result = self.clone();
        result.add_gases(&other);
        result
    }
}

/// Determines the general behavior of a tile.
#[derive(Debug, Copy, Clone, PartialEq)]
pub(crate) enum AtmosMode {
    /// Tile is exposed to space, and will lose all of its air every tick.
    Space,
    /// Tile has no special behavior.
    Sealed,
    /// Tile is exposed to the given environment.
    ExposedTo { environment_id: u8 },
    /// Prevents hot tiles from automatically decaying towards T20C
    NoDecay,
}

impl TryFrom<AtmosMode> for ByondValue {
    type Error = ByondError;
    fn try_from(value: AtmosMode) -> ByondResult<Self> {
        Ok(match value {
            AtmosMode::Space => (0.0).to_byond()?,
            AtmosMode::Sealed => (1.0).to_byond()?,
            AtmosMode::ExposedTo { .. } => (2.0).to_byond()?,
            AtmosMode::NoDecay => (3.0).to_byond()?,
        })
    }
}

/// How well a tile conducts heat in each direction.
/// Valid values are 0.0 to 0.4, inclusive.
#[derive(Debug, Copy, Clone)]
pub(crate) struct Superconductivity {
    pub(crate) north: f32,
    pub(crate) east: f32,
    pub(crate) south: f32,
    pub(crate) west: f32,
}

impl Superconductivity {
    pub(crate) fn new() -> Self {
        Superconductivity {
            north: OPEN_HEAT_TRANSFER_COEFFICIENT,
            east: OPEN_HEAT_TRANSFER_COEFFICIENT,
            south: OPEN_HEAT_TRANSFER_COEFFICIENT,
            west: OPEN_HEAT_TRANSFER_COEFFICIENT,
        }
    }
    pub(crate) fn copy_from(&mut self, other: &Superconductivity) {
        self.north = other.north;
        self.east = other.east;
        self.south = other.south;
        self.west = other.west;
    }
}

bitflags! {
    #[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
    pub(crate) struct AirtightDirections: u8 {
        const NORTH = 1 << 0;
        const EAST = 1 << 1;
        const SOUTH = 1 << 2;
        const WEST = 1 << 3;
        /// Unlike the four sides, set means open: air may pass to the tile directly above, as
        /// DM decides it. A tile never told stays closed. The solver does not read it yet.
        const OPEN_UP = 1 << 4;
        /// Set means open to the tile directly below. The solver does not read it yet.
        const OPEN_DOWN = 1 << 5;
    }
}

/// A single tile in the atmos model.
#[derive(Debug, Clone)]
pub(crate) struct Tile {
    /// The gases this tile holds.
    pub(crate) gases: GasSet,
    /// How well this tile conducts heat in each direction
    pub(crate) superconductivity: Superconductivity,
    /// How much thermal energy this tile has, in joules.
    pub(crate) thermal_energy: f32,
    /// How strongly the air in this tile is flowing towards +axis, across its +axis border.
    /// Legacy model: within +/-WIND_STRENGTH. Flux model: the moles that crossed it in the last
    /// tick, per game second (`flux::tile_wind`).
    pub(crate) wind: [f32; AXES.len()],
    /// How much heat capacity the tile itself has, in joules per kelvin.
    pub(crate) innate_heat_capacity: f32,
    /// How hot the tile's hotspot is. A hotspot is a sub-tile reagion that's caught fire.
    pub(crate) hotspot_temperature: f32,
    /// How much of the tile the hotspot covers. 1.0 would be the entire tile.
    pub(crate) hotspot_volume: f32,
    /// How much fuel was burnt this tick?
    pub(crate) fuel_burnt: f32,
    /// The general behavior of this tile.
    pub(crate) mode: AtmosMode,
    /// Which directions this tile cannot transmit gases in.
    pub(crate) airtight_directions: AirtightDirections,
    /// Is there a wall in this direction?
    pub(crate) wall: [bool; AXES.len()],
    pub(crate) updates: ReasonFlags,
    /// Hundredths of a second of game time until this tile may condense, and be reported to DM for
    /// it, again. Not ticks: their length changes with the server's load.
    pub(crate) condensation_record_wait: u8,
    pub(crate) radiation_energy: f32,
    pub(crate) hallucination_strength: f32,
    pub(crate) nuclear_particles: f32,
}

impl Tile {
    pub(crate) fn new() -> Self {
        Tile {
            airtight_directions: AirtightDirections::empty(),
            gases: GasSet::new(),
            thermal_energy: 0.0,
            mode: AtmosMode::Space,
            superconductivity: Superconductivity::new(),
            innate_heat_capacity: 0.0,
            hotspot_temperature: 0.0,
            hotspot_volume: 0.0,
            wind: [0.0, 0.0],
            wall: [false, false],
            fuel_burnt: 0.0,
            updates: ReasonFlags::NONE,
            condensation_record_wait: 0,
            radiation_energy: 0.0,
            hallucination_strength: 0.0,
            nuclear_particles: 0.0,
        }
    }
    /// The total heat capacity of this tile and its gases, in joules per kelvin.
    pub(crate) fn heat_capacity(&self) -> f32 {
        self.gases.heat_capacity() + self.innate_heat_capacity
    }
    /// The temperature of this tile, in kelvin.
    pub(crate) fn temperature(&self) -> f32 {
        let heat_capacity = self.heat_capacity();
        if heat_capacity <= 0.0 {
            0.0
        } else {
            self.thermal_energy / heat_capacity
        }
    }
    /// Calculates the pressure of a tile.
    pub(crate) fn pressure(&self) -> f32 {
        if let AtmosMode::Space = self.mode {
            return 0.0;
        }
        let mut heat_capacity = self.gases.heat_capacity();
        heat_capacity += self.innate_heat_capacity;
        if heat_capacity <= 0.0 {
            return 0.0;
        }
        let temperature = self.thermal_energy / heat_capacity;
        self.gases.moles()
            * temperature.max(MINIMUM_TEMPERATURE_FOR_PRESSURE)
            * R_IDEAL_GAS_EQUATION
            / TILE_VOLUME
    }
    /// Calculates the partial pressure of a gas in a tile.
    pub(crate) fn partial_pressure(&self, gas: usize) -> f32 {
        if self.gases.values[gas] <= 0.0 {
            return 0.0;
        }

        self.gases.values[gas]
            * self.temperature().max(MINIMUM_TEMPERATURE_FOR_PRESSURE)
            * R_IDEAL_GAS_EQUATION
            / TILE_VOLUME
    }

    #[allow(clippy::needless_range_loop)]
    pub(crate) fn copy_from(&mut self, other: &Tile) {
        self.airtight_directions = other.airtight_directions;
        self.gases.copy_from(&other.gases);
        self.thermal_energy = other.thermal_energy;
        self.mode = other.mode;
        self.superconductivity.copy_from(&other.superconductivity);
        self.innate_heat_capacity = other.innate_heat_capacity;
        self.hotspot_temperature = other.hotspot_temperature;
        self.hotspot_volume = other.hotspot_volume;
        for axis in 0..AXES.len() {
            self.wind[axis] = other.wind[axis];
            self.wall[axis] = other.wall[axis];
        }
        self.fuel_burnt = other.fuel_burnt;
    }

    /// Whether this tile matches `other` bit for bit on every field `copy_from` copies,
    /// including the moles and heat capacity its gases report: `copy_from` carries those cached
    /// totals over, so a stale cache counts as a difference.
    pub(crate) fn same_copied_fields(&self, other: &Tile) -> bool {
        let same = |a: f32, b: f32| a.to_bits() == b.to_bits();
        let (sa, sb) = (&self.superconductivity, &other.superconductivity);
        self.gases
            .values
            .iter()
            .zip(other.gases.values.iter())
            .all(|(&a, &b)| same(a, b))
            && same(self.thermal_energy, other.thermal_energy)
            && same(self.wind[0], other.wind[0])
            && same(self.wind[1], other.wind[1])
            && self.airtight_directions == other.airtight_directions
            && self.mode == other.mode
            && self.wall == other.wall
            && same(sa.north, sb.north)
            && same(sa.east, sb.east)
            && same(sa.south, sb.south)
            && same(sa.west, sb.west)
            && same(self.innate_heat_capacity, other.innate_heat_capacity)
            && same(self.hotspot_temperature, other.hotspot_temperature)
            && same(self.hotspot_volume, other.hotspot_volume)
            && same(self.fuel_burnt, other.fuel_burnt)
            && same(self.gases.moles(), other.gases.moles())
            && same(self.gases.heat_capacity(), other.gases.heat_capacity())
    }

    /// Whether this tile matches `other` bit for bit on every field, the per-buffer ones that
    /// `copy_from` leaves alone included, with the moles and heat capacity its gases report. Two
    /// such tiles read the same in every way; only whether their gases' cached totals are
    /// computed yet may differ, and a read computes them to the same bits.
    pub(crate) fn same_bits(&self, other: &Tile) -> bool {
        let same = |a: f32, b: f32| a.to_bits() == b.to_bits();
        self.same_copied_fields(other)
            && same(self.radiation_energy, other.radiation_energy)
            && same(self.hallucination_strength, other.hallucination_strength)
            && same(self.nuclear_particles, other.nuclear_particles)
            && self.updates == other.updates
            && self.condensation_record_wait == other.condensation_record_wait
    }
}

/// Converts a tile into BYOND values.
/// Must match the order in code/__DEFINES/milla.dm
impl TryFrom<&Tile> for Vec<ByondValue> {
    type Error = ByondError;
    fn try_from(value: &Tile) -> ByondResult<Self> {
        let mut environment_id: u8 = 0;
        if let AtmosMode::ExposedTo {
            environment_id: env,
        } = value.mode
        {
            environment_id = env;
        }
        Ok(vec![
            value.airtight_directions.bits().to_byond()?,
            value.gases.o2().to_byond()?,
            value.gases.co2().to_byond()?,
            value.gases.n2().to_byond()?,
            value.gases.plasma().to_byond()?,
            value.gases.n2o().to_byond()?,
            value.gases.agent_b().to_byond()?,
            value.gases.hydrogen().to_byond()?,
            value.gases.water_vapor().to_byond()?,
            value.gases.tritium().to_byond()?,
            value.gases.bz().to_byond()?,
            value.gases.pluoxium().to_byond()?,
            value.gases.miasma().to_byond()?,
            value.gases.freon().to_byond()?,
            value.gases.nitrium().to_byond()?,
            value.gases.healium().to_byond()?,
            value.gases.proto_nitrate().to_byond()?,
            value.gases.zauker().to_byond()?,
            value.gases.halon().to_byond()?,
            value.gases.helium().to_byond()?,
            value.gases.antinoblium().to_byond()?,
            value.gases.hypernoblium().to_byond()?,
            value.mode.try_into()?,
            environment_id.to_byond()?,
            value.superconductivity.north.to_byond()?,
            value.superconductivity.east.to_byond()?,
            value.superconductivity.south.to_byond()?,
            value.superconductivity.west.to_byond()?,
            value.innate_heat_capacity.to_byond()?,
            value.temperature().to_byond()?,
            value.hotspot_temperature.to_byond()?,
            value.hotspot_volume.to_byond()?,
            value.wind[AXIS_X].to_byond()?,
            value.wind[AXIS_Y].to_byond()?,
            value.fuel_burnt.to_byond()?,
        ])
    }
}

bitflags! {
    #[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
    pub(crate) struct ReasonFlags: u16 {
        const NONE = 0;
        const DISPLAY = 1 << 0;
        const HOT = 1 << 1;
        const WIND = 1 << 2;
        const CONDENSATION = 1 << 3;
        const RADIATION_PULSE = 1 << 4;
        const CREATE_HOT_ICE = 1 << 5;
        const CREATE_RESIN = 1 << 6;
        const HALLUCINATION = 1 << 7;
        const NUCLEAR_PARTICLES = 1 << 8;
    }
}

/// A tile that we consider interesting for some reason.
#[derive(Clone)]
pub(crate) struct InterestingTile {
    /// The tile itself.
    pub(crate) tile: Tile,
    /// Where the tile is.
    pub(crate) coords: ByondXYZ,
    /// A bitmask of reasons this tile is interesting, values are REASON_*.
    pub(crate) reasons: ReasonFlags,
    /// These represent the net air winding out of the tile along each axis.
    /// For a tile losing air equally in all directions, they will be zero.
    /// Legacy model: for a tile losing air towards positive X only, wind_x will be the air
    /// pressure moved. Flux model: the air flowing out, in tiles of standard air per second
    /// (`simulate::flux_wind_report`).
    pub(crate) wind_x: f32,
    /// See wind_x.
    pub(crate) wind_y: f32,
    /// The moles of water vapor that condensed on the tile and that DM has not taken yet.
    pub(crate) condensed_moles: f32,
}

/// Convert an InterestingTile into a flat vector of ByondValues.
/// This will be assembled into one long list in BYOND.
///
/// It'd be friendlier to make these BYOND lists or even datums, but this way is faster than lists,
/// and datums isn't possible.
///
/// Must match the order in code/__DEFINES/milla.dm
impl TryFrom<&InterestingTile> for Vec<ByondValue> {
    type Error = ByondError;
    fn try_from(value: &InterestingTile) -> ByondResult<Self> {
        let mut ret: Vec<ByondValue> = (&value.tile).try_into()?;
        ret.extend(vec![
            locate_xyz(value.coords).unwrap(),
            value.reasons.bits().to_byond()?,
            value.wind_x.to_byond()?,
            value.wind_y.to_byond()?,
            value.tile.radiation_energy.to_byond()?,
            value.tile.hallucination_strength.to_byond()?,
            value.tile.nuclear_particles.to_byond()?,
            value.condensed_moles.to_byond()?,
        ]);

        Ok(ret)
    }
}

/// The side of a square chunk of tiles that the partial copy works in.
pub(crate) const COPY_CHUNK_SIZE: usize = 16;
/// Chunks along each side of a level; the last row and column of chunks are one tile short.
pub(crate) const COPY_CHUNKS_PER_SIDE: usize = MAP_SIZE.div_ceil(COPY_CHUNK_SIZE);
const COPY_CHUNK_WORDS: usize = (COPY_CHUNKS_PER_SIDE * COPY_CHUNKS_PER_SIDE).div_ceil(64);

/// A fixed-size set of a level's copy chunks.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub(crate) struct ChunkSet([u64; COPY_CHUNK_WORDS]);

impl ChunkSet {
    /// The chunk that holds the tile at `index`.
    pub(crate) fn chunk_of(index: usize) -> usize {
        let x = index / MAP_SIZE;
        let y = index % MAP_SIZE;
        (x / COPY_CHUNK_SIZE) * COPY_CHUNKS_PER_SIDE + y / COPY_CHUNK_SIZE
    }
    pub(crate) fn contains(&self, chunk: usize) -> bool {
        self.0[chunk / 64] & (1 << (chunk % 64)) != 0
    }
    pub(crate) fn insert(&mut self, chunk: usize) {
        self.0[chunk / 64] |= 1 << (chunk % 64);
    }
    pub(crate) fn union(&self, other: &ChunkSet) -> ChunkSet {
        let mut words = self.0;
        for (word, other_word) in words.iter_mut().zip(other.0.iter()) {
            *word |= other_word;
        }
        ChunkSet(words)
    }
    #[cfg(test)]
    pub(crate) fn len(&self) -> usize {
        self.0.iter().map(|word| word.count_ones() as usize).sum()
    }
    /// The chunks in the set, in increasing order.
    pub(crate) fn iter(&self) -> impl Iterator<Item = usize> + '_ {
        (0..COPY_CHUNKS_PER_SIDE * COPY_CHUNKS_PER_SIDE).filter(|&chunk| self.contains(chunk))
    }
    /// Every chunk of a level.
    pub(crate) fn all() -> ChunkSet {
        ChunkSet([u64::MAX; COPY_CHUNK_WORDS])
    }
    /// The chunks of a level that are not in the set.
    pub(crate) fn complement(&self) -> ChunkSet {
        ChunkSet(self.0.map(|word| !word))
    }
    pub(crate) fn intersection(&self, other: &ChunkSet) -> ChunkSet {
        let mut words = self.0;
        for (word, other_word) in words.iter_mut().zip(other.0.iter()) {
            *word &= other_word;
        }
        ChunkSet(words)
    }
    pub(crate) fn is_empty(&self) -> bool {
        self.0.iter().all(|&word| word == 0)
    }
}

// `ChunkSet::all` and `complement` use whole words.
const _: () = assert!(COPY_CHUNKS_PER_SIDE * COPY_CHUNKS_PER_SIDE == COPY_CHUNK_WORDS * 64);

/// What the `post_process` of the tick that computed a level left, for a later tick's skip set
/// (`simulate::SkipPlan`): the chunks where it provably did nothing (no copied field changed by
/// the flow or by it, every per-buffer field of a tile that is not space 0, no fuel burnt, no
/// interesting tile, no superconduction that changed a bit), the chunks holding a tile that is not
/// space, and the tick's reaction scale. Only a tick that ran `post_process` makes it valid; a
/// store switch, a settled or a frozen tick leaves it invalid.
#[derive(Clone, Copy, Debug, Default)]
pub(crate) struct PostRecord {
    pub(crate) valid: bool,
    pub(crate) quiet: ChunkSet,
    pub(crate) nonspace: ChunkSet,
    pub(crate) scale: u32,
}

/// Tile slots in one chunk: `COPY_CHUNK_SIZE` rows (x) of `COPY_CHUNK_SIZE` tiles (y). Chunks in
/// the last row and column of the level have slots past the map edge, which nothing reads.
pub(crate) const CHUNK_TILES: usize = COPY_CHUNK_SIZE * COPY_CHUNK_SIZE;
/// Chunks in a level.
pub(crate) const CHUNKS: usize = COPY_CHUNKS_PER_SIDE * COPY_CHUNKS_PER_SIDE;

/// The chunk and the slot in it that hold the tile at `index`.
#[inline]
fn chunk_slot(index: usize) -> (usize, usize) {
    let x = index / MAP_SIZE;
    let y = index % MAP_SIZE;
    (
        (x / COPY_CHUNK_SIZE) * COPY_CHUNKS_PER_SIDE + y / COPY_CHUNK_SIZE,
        (x % COPY_CHUNK_SIZE) * COPY_CHUNK_SIZE + y % COPY_CHUNK_SIZE,
    )
}

/// The edge class of the tile at (x, y): bit 0 when it is on the last column of the map (the
/// highest x), bit 1 on the last row (the highest y). `simulate::find_walls` gives these tiles a
/// wall towards the edge, so a uniform chunk keeps one tile per class.
#[inline]
pub(crate) fn edge_class(x: usize, y: usize) -> usize {
    (x == MAP_SIZE - 1) as usize | ((y == MAP_SIZE - 1) as usize) << 1
}

/// The map coordinates of a slot of a chunk, which may lie past the map edge.
#[inline]
fn slot_coords(chunk: usize, slot: usize) -> (usize, usize) {
    (
        (chunk / COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE + slot / COPY_CHUNK_SIZE,
        (chunk % COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE + slot % COPY_CHUNK_SIZE,
    )
}

/// The edge classes that tiles of `chunk` have: 0 always, the others only on the map's last row
/// and column of chunks.
pub(crate) fn chunk_classes(chunk: usize) -> impl Iterator<Item = usize> {
    let last_x = chunk / COPY_CHUNKS_PER_SIDE == COPY_CHUNKS_PER_SIDE - 1;
    let last_y = chunk % COPY_CHUNKS_PER_SIDE == COPY_CHUNKS_PER_SIDE - 1;
    (0..4).filter(move |class| (class & 1 == 0 || last_x) && (class & 2 == 0 || last_y))
}

/// The slots of a chunk that are on the map, with their tile's edge class.
fn map_slots(chunk: usize) -> impl Iterator<Item = (usize, usize)> {
    (0..CHUNK_TILES).filter_map(move |slot| {
        let (x, y) = slot_coords(chunk, slot);
        (x < MAP_SIZE && y < MAP_SIZE).then(|| (slot, edge_class(x, y)))
    })
}

/// How a chunk holds its tiles.
#[derive(Clone)]
enum Chunk {
    /// Every tile equals the level's palette tile for its edge class: index `edge_class` of the
    /// array.
    Uniform([u16; 4]),
    /// Each tile on its own, by slot.
    Owned(Box<[Tile; CHUNK_TILES]>),
}

/// One run of up to COPY_CHUNK_SIZE tiles of one map row (x) inside one chunk, for loops that walk
/// the level in index order without looking every tile up.
#[derive(Clone, Copy)]
pub(crate) enum RowRun<'a> {
    /// The run's tiles, by y offset from the start of the chunk.
    Tiles(&'a [Tile]),
    /// A uniform chunk: `tile` everywhere, `last` at y offset COPY_CHUNK_SIZE - 2, which is the
    /// last row of the map in the last column of chunks (the same tile elsewhere).
    Same { tile: &'a Tile, last: &'a Tile },
}

impl<'a> RowRun<'a> {
    /// The tile at y offset `dy` from the start of the chunk.
    #[inline]
    pub(crate) fn get(&self, dy: usize) -> &'a Tile {
        match *self {
            RowRun::Tiles(tiles) => &tiles[dy],
            RowRun::Same { tile, last } => {
                if dy == COPY_CHUNK_SIZE - 2 {
                    last
                } else {
                    tile
                }
            }
        }
    }
}

const _: () = assert!(MAP_SIZE % COPY_CHUNK_SIZE == COPY_CHUNK_SIZE - 1);

/// Tiles in a level.
pub(crate) const TILES: usize = MAP_SIZE * MAP_SIZE;

/// A sparse level turns dense when more than this many of its chunks own their tiles after
/// a tick's collapse. Busy levels (a station, Lavaland) pass it; ruin, empty and transit levels
/// stay well under it.
pub(crate) const DENSE_ABOVE: usize = 96;
/// A dense level turns sparse when fewer than this many of its chunks would own their tiles as a
/// sparse level. Below DENSE_ABOVE, so a level near either count does not switch every tick.
pub(crate) const SPARSE_BELOW: usize = 80;
/// A dense level checks whether to turn sparse once every this many of its ticks: the check reads
/// its space chunks.
pub(crate) const SPARSE_CHECK_TICKS: u32 = 32;

/// How a level stores its tiles.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum StoreKind {
    /// One array of every tile, by index.
    Dense,
    /// Chunks; uniform ones share palette tiles.
    Sparse,
}

/// The store a level of `kind` should switch to, given `kept`: the chunks that own their tiles
/// (sparse) or would own them as a sparse level (dense).
pub(crate) fn store_for(kind: StoreKind, kept: usize) -> StoreKind {
    match kind {
        StoreKind::Sparse if kept > DENSE_ABOVE => StoreKind::Dense,
        StoreKind::Dense if kept < SPARSE_BELOW => StoreKind::Sparse,
        _ => kind,
    }
}

/// Test only: the store new levels get and keep, None for the normal choice. A scratch patch can
/// set it to run the whole suite on one store.
#[cfg(test)]
const TEST_STORE: Option<StoreKind> = None;

/// For each edge class of `chunk`, the first slot of that class, when every tile of the chunk is
/// space and equal to the others of its class: the chunk could be uniform. Classes the chunk does
/// not have point at its first interior slot. `tile` reads a slot.
fn collapsible_slots<'a>(chunk: usize, tile: impl Fn(usize) -> &'a Tile) -> Option<[usize; 4]> {
    // Modes first: a chunk with any station tile fails here, cheaply.
    if map_slots(chunk).any(|(slot, _)| tile(slot).mode != AtmosMode::Space) {
        return None;
    }
    let mut first: [Option<usize>; 4] = [None; 4];
    for (slot, class) in map_slots(chunk) {
        match first[class] {
            None => first[class] = Some(slot),
            Some(other) => {
                if !tile(slot).same_bits(tile(other)) {
                    return None;
                }
            }
        }
    }
    // Every chunk has interior tiles, class 0; a class it lacks points at that tile.
    Some(first.map(|slot| slot.unwrap_or(first[0].unwrap())))
}

/// The index in a dense level of a chunk's slot, which must be on the map.
#[inline]
fn slot_index(chunk: usize, slot: usize) -> usize {
    let (x, y) = slot_coords(chunk, slot);
    x * MAP_SIZE + y
}

/// A sparse level's tiles: COPY_CHUNK_SIZE x COPY_CHUNK_SIZE chunks. A chunk whose tiles are all
/// the same holds one shared tile per edge class (`palette`); the first write that makes one tile
/// differ gives the chunk its own tiles.
pub(crate) struct Sparse {
    chunks: Vec<Chunk>,
    /// The tiles uniform chunks point to. Entries no chunk uses are dropped by `compact_palette`.
    palette: Vec<Tile>,
    /// Owned chunks written since the last `collapse_touched`, which may have become uniform.
    touched: ChunkSet,
}

impl Sparse {
    fn new() -> Self {
        Sparse {
            chunks: vec![Chunk::Uniform([0; 4]); CHUNKS],
            palette: vec![Tile::new()],
            touched: ChunkSet::default(),
        }
    }

    /// The same tiles, bit for bit with the per-buffer fields, from a dense level. Chunks of space
    /// that are equal per edge class become uniform.
    fn from_dense(mut tiles: Box<[Tile; TILES]>) -> Self {
        let mut sparse = Sparse {
            chunks: Vec::with_capacity(CHUNKS),
            palette: Vec::new(),
            touched: ChunkSet::default(),
        };
        for chunk in 0..CHUNKS {
            if let Some(first) = collapsible_slots(chunk, |slot| &tiles[slot_index(chunk, slot)]) {
                let ids = first.map(|slot| sparse.intern(tiles[slot_index(chunk, slot)].clone()));
                sparse.chunks.push(Chunk::Uniform(ids));
                continue;
            }
            // Built on the heap: MILLA's workers have small stacks. Slots past the map edge are
            // never read.
            let mut owned: Vec<Tile> = Vec::with_capacity(CHUNK_TILES);
            for slot in 0..CHUNK_TILES {
                let (x, y) = slot_coords(chunk, slot);
                owned.push(if x < MAP_SIZE && y < MAP_SIZE {
                    std::mem::replace(&mut tiles[x * MAP_SIZE + y], Tile::new())
                } else {
                    Tile::new()
                });
            }
            sparse
                .chunks
                .push(Chunk::Owned(owned.into_boxed_slice().try_into().unwrap()));
        }
        sparse
    }

    /// The same tiles, bit for bit with the per-buffer fields, as one dense array.
    fn into_dense(mut self) -> Box<[Tile; TILES]> {
        let mut tiles: Vec<Tile> = Vec::with_capacity(TILES);
        for index in 0..TILES {
            let (chunk, slot) = chunk_slot(index);
            tiles.push(match &mut self.chunks[chunk] {
                Chunk::Owned(owned) => std::mem::replace(&mut owned[slot], Tile::new()),
                Chunk::Uniform(ids) => self.palette
                    [ids[edge_class(index / MAP_SIZE, index % MAP_SIZE)] as usize]
                    .clone(),
            });
        }
        tiles.into_boxed_slice().try_into().unwrap()
    }

    #[inline]
    fn get_tile(&self, index: usize) -> &Tile {
        let (chunk, slot) = chunk_slot(index);
        match &self.chunks[chunk] {
            Chunk::Owned(tiles) => &tiles[slot],
            Chunk::Uniform(ids) => {
                &self.palette[ids[edge_class(index / MAP_SIZE, index % MAP_SIZE)] as usize]
            }
        }
    }

    #[inline]
    fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_> {
        let chunk = (x / COPY_CHUNK_SIZE) * COPY_CHUNKS_PER_SIDE + chunk_y;
        match &self.chunks[chunk] {
            Chunk::Owned(tiles) => {
                let start = (x % COPY_CHUNK_SIZE) * COPY_CHUNK_SIZE;
                RowRun::Tiles(&tiles[start..start + COPY_CHUNK_SIZE])
            }
            Chunk::Uniform(ids) => {
                let class = edge_class(x, 0);
                RowRun::Same {
                    tile: &self.palette[ids[class] as usize],
                    last: &self.palette
                        [ids[class | (chunk_y + 1 == COPY_CHUNKS_PER_SIDE) as usize * 2] as usize],
                }
            }
        }
    }

    /// The tiles of a chunk, given their own storage first if the chunk is uniform. Marks the chunk
    /// as touched.
    fn owned_chunk(&mut self, chunk: usize) -> &mut [Tile; CHUNK_TILES] {
        self.touched.insert(chunk);
        if let Chunk::Uniform(ids) = self.chunks[chunk] {
            // Built on the heap: MILLA's workers have small stacks.
            let mut tiles: Vec<Tile> = Vec::with_capacity(CHUNK_TILES);
            for slot in 0..CHUNK_TILES {
                let (x, y) = slot_coords(chunk, slot);
                tiles.push(self.palette[ids[edge_class(x, y)] as usize].clone());
            }
            self.chunks[chunk] = Chunk::Owned(tiles.into_boxed_slice().try_into().unwrap());
        }
        match &mut self.chunks[chunk] {
            Chunk::Owned(tiles) => tiles,
            Chunk::Uniform(_) => unreachable!(),
        }
    }

    fn get_pair_mut(&mut self, index1: usize, index2: usize) -> (&mut Tile, &mut Tile) {
        assert!(index1 != index2);
        let (chunk1, slot1) = chunk_slot(index1);
        let (chunk2, slot2) = chunk_slot(index2);
        self.owned_chunk(chunk1);
        self.owned_chunk(chunk2);
        // Split borrows without unsafe code: two slots of one chunk, or slots of two chunks.
        if chunk1 == chunk2 {
            let Chunk::Owned(tiles) = &mut self.chunks[chunk1] else {
                unreachable!()
            };
            let [tile1, tile2] = tiles.get_disjoint_mut([slot1, slot2]).unwrap();
            return (tile1, tile2);
        }
        let [Chunk::Owned(tiles1), Chunk::Owned(tiles2)] =
            self.chunks.get_disjoint_mut([chunk1, chunk2]).unwrap()
        else {
            unreachable!()
        };
        (&mut tiles1[slot1], &mut tiles2[slot2])
    }

    /// Copies one chunk's tiles from `other` with `Tile::copy_from`, which leaves this buffer's
    /// own per-buffer fields alone. Two uniform chunks stay uniform.
    fn copy_chunk_from(&mut self, other: &Sparse, chunk: usize) {
        match (&self.chunks[chunk], &other.chunks[chunk]) {
            (Chunk::Uniform(mine), Chunk::Uniform(theirs)) => {
                let (mine, theirs) = (*mine, *theirs);
                let mut ids = mine;
                for class in 0..4 {
                    // Interior chunks point every class at one tile: merge it once.
                    if let Some(done) =
                        (0..class).find(|&c| mine[c] == mine[class] && theirs[c] == theirs[class])
                    {
                        ids[class] = ids[done];
                        continue;
                    }
                    let mut tile = self.palette[mine[class] as usize].clone();
                    tile.copy_from(&other.palette[theirs[class] as usize]);
                    ids[class] = self.intern(tile);
                }
                self.chunks[chunk] = Chunk::Uniform(ids);
            }
            (_, Chunk::Owned(theirs)) => {
                let mine = self.owned_chunk(chunk);
                for slot in 0..CHUNK_TILES {
                    mine[slot].copy_from(&theirs[slot]);
                }
            }
            (Chunk::Owned(_), Chunk::Uniform(theirs)) => {
                let theirs = *theirs;
                let mine = self.owned_chunk(chunk);
                for (slot, class) in map_slots(chunk) {
                    mine[slot].copy_from(&other.palette[theirs[class] as usize]);
                }
            }
        }
    }

    /// The palette index of a tile equal to `tile`, added if there is none.
    fn intern(&mut self, tile: Tile) -> u16 {
        if let Some(id) = self.palette.iter().position(|known| known.same_bits(&tile)) {
            return id as u16;
        }
        self.palette.push(tile);
        u16::try_from(self.palette.len() - 1).expect("MILLA chunk palette overflow")
    }

    /// Makes `chunk` uniform if all its tiles are space and equal per edge class.
    fn try_collapse(&mut self, chunk: usize) -> bool {
        let Chunk::Owned(tiles) = &self.chunks[chunk] else {
            return false;
        };
        let Some(first) = collapsible_slots(chunk, |slot| &tiles[slot]) else {
            return false;
        };
        let Chunk::Owned(tiles) =
            std::mem::replace(&mut self.chunks[chunk], Chunk::Uniform([0; 4]))
        else {
            unreachable!()
        };
        let ids = first.map(|slot| self.intern(tiles[slot].clone()));
        self.chunks[chunk] = Chunk::Uniform(ids);
        true
    }

    /// Drops palette tiles no chunk uses, once they are more than half of it.
    fn compact_palette(&mut self) {
        let mut used = vec![false; self.palette.len()];
        for chunk in &self.chunks {
            if let Chunk::Uniform(ids) = chunk {
                for &id in ids {
                    used[id as usize] = true;
                }
            }
        }
        let live = used.iter().filter(|&&u| u).count();
        if self.palette.len() <= 2 * live + 16 {
            return;
        }
        let mut remap = vec![0u16; self.palette.len()];
        let mut palette = Vec::with_capacity(live);
        for (id, tile) in std::mem::take(&mut self.palette).into_iter().enumerate() {
            if used[id] {
                remap[id] = palette.len() as u16;
                palette.push(tile);
            }
        }
        self.palette = palette;
        for chunk in self.chunks.iter_mut() {
            if let Chunk::Uniform(ids) = chunk {
                *ids = ids.map(|id| remap[id as usize]);
            }
        }
    }

    fn owned_count(&self) -> usize {
        self.chunks
            .iter()
            .filter(|chunk| matches!(chunk, Chunk::Owned(_)))
            .count()
    }
}

/// How a level holds its tiles.
enum Store {
    /// Every tile in one array, by index: the tick's loops index it directly.
    Dense(Box<[Tile; TILES]>),
    /// Chunks, uniform ones sharing tiles.
    Sparse(Sparse),
}

/// A dense level's chunks that would own their tiles as a sparse level, counted up to `limit`.
fn dense_kept_chunks(tiles: &[Tile; TILES], limit: usize) -> usize {
    let mut kept = 0;
    let mut space = Vec::with_capacity(CHUNKS);
    // Modes first: a station chunk fails on its first station tile.
    for chunk in 0..CHUNKS {
        if map_slots(chunk).any(|(slot, _)| tiles[slot_index(chunk, slot)].mode != AtmosMode::Space)
        {
            kept += 1;
            if kept >= limit {
                return kept;
            }
        } else {
            space.push(chunk);
        }
    }
    for chunk in space {
        if collapsible_slots(chunk, |slot| &tiles[slot_index(chunk, slot)]).is_none() {
            kept += 1;
            if kept >= limit {
                return kept;
            }
        }
    }
    kept
}

/// Tile access for the tick's hot loops. They are written against it so that they compile once
/// for a dense level, as plain indexing into its array (`DenseRef`, `DenseMut`), and once for any
/// level (`ZLevel`, which looks each tile up in its store).
pub(crate) trait LevelTiles {
    /// True when the tiles are one dense array: loops that walk a sparse level chunk by chunk walk
    /// this one by index.
    const DENSE: bool;
    fn get_tile(&self, index: usize) -> &Tile;
    /// The tiles of row `x` that lie in chunk column `chunk_y`.
    fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_>;
}

/// Mutable tile access for the tick's hot loops; see `LevelTiles`.
pub(crate) trait LevelTilesMut: LevelTiles {
    fn get_tile_mut(&mut self, index: usize) -> &mut Tile;
    fn get_pair_mut(&mut self, index1: usize, index2: usize) -> (&mut Tile, &mut Tile);
    /// See `ZLevel::record_change`.
    fn record_change(&mut self, index: usize, prev_tile: &Tile);
    /// Marks the chunk of the tile at `index` as written by the flow phase (`ZLevel::flow_marks`).
    /// Every write of `simulate::find_walls` and `flux::flow` calls it, through `mark`.
    fn touch(&mut self, index: usize);
}

/// The write sites of the flow phase that mark a chunk (`LevelTilesMut::touch`), one per call of
/// `mark`. A test turns one of them off (`DROPPED_MARK`) to show that a test needs it; each has
/// a scenario in `post_skip_tests` in which it alone writes a chunk.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum MarkSite {
    /// `simulate::find_walls`: a wall bit.
    FindWalls,
    /// `flux::flow_flux`, a later substep's mixing, summed per cell.
    MixApply,
    /// `flux::flow_flux`, the wind of a dense level.
    WindDense,
    /// `flux::flow_flux`, the wind of a sparse level.
    WindSparse,
    /// `flux::mix`, the first tile (west or south) of a border.
    MixFirst,
    /// `flux::mix`, the second tile (east or north) of a border.
    MixSecond,
    /// `flux::pass_on`, a cell that air flows into.
    PassOnTarget,
    /// `flux::pass_on`, the cell that passes air on.
    PassOnSource,
    /// `flux::emit_environment`, a cell an environment's air flows into.
    EmitTarget,
    /// `flux::flow_group_flux`, the first substep's mixing across a vertical border.
    GroupVerticalMix,
    /// `flux::flow_group_flux`, a later substep's mixing, summed per cell.
    GroupMixApply,
    /// `flux::flow_group_flux`, a member's wind.
    GroupWind,
    /// `flux::pass_on_group`, a cell that air flows into, on any member.
    GroupPassOnTarget,
    /// `flux::pass_on_group`, the cell that passes air on.
    GroupPassOnSource,
    /// `flux::emit_environment_group`, a cell an environment's air flows into, on any member.
    GroupEmitTarget,
}

#[cfg(test)]
thread_local! {
    /// Test only: the write site whose `mark` marks nothing on this thread.
    pub(crate) static DROPPED_MARK: std::cell::Cell<Option<MarkSite>> =
        const { std::cell::Cell::new(None) };
}

/// Marks the chunk of the tile at `index`, written at `site` (`LevelTilesMut::touch`).
#[inline(always)]
pub(crate) fn mark<L: LevelTilesMut>(level: &mut L, index: usize, site: MarkSite) {
    #[cfg(test)]
    if DROPPED_MARK.get() == Some(site) {
        return;
    }
    #[cfg(not(test))]
    let _ = site;
    level.touch(index);
}

/// The run of `tiles`, a dense level's array, for row `x` in chunk column `chunk_y`.
#[inline]
fn dense_row_run(tiles: &[Tile; TILES], x: usize, chunk_y: usize) -> RowRun<'_> {
    let start = x * MAP_SIZE + chunk_y * COPY_CHUNK_SIZE;
    let end = x * MAP_SIZE + ((chunk_y + 1) * COPY_CHUNK_SIZE).min(MAP_SIZE);
    RowRun::Tiles(&tiles[start..end])
}

/// Read access to a dense level's tiles.
pub(crate) struct DenseRef<'a> {
    tiles: &'a [Tile; TILES],
}

impl LevelTiles for DenseRef<'_> {
    const DENSE: bool = true;
    #[inline]
    fn get_tile(&self, index: usize) -> &Tile {
        &self.tiles[index]
    }
    #[inline]
    fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_> {
        dense_row_run(self.tiles, x, chunk_y)
    }
}

/// Write access to a dense level's tiles for a tick, which has marked the level's tiles as
/// changing already.
pub(crate) struct DenseMut<'a> {
    tiles: &'a mut [Tile; TILES],
    changed_chunks: &'a mut ChunkSet,
    flow_marks: &'a mut ChunkSet,
}

impl LevelTiles for DenseMut<'_> {
    const DENSE: bool = true;
    #[inline]
    fn get_tile(&self, index: usize) -> &Tile {
        &self.tiles[index]
    }
    #[inline]
    fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_> {
        dense_row_run(self.tiles, x, chunk_y)
    }
}

impl LevelTilesMut for DenseMut<'_> {
    #[inline]
    fn get_tile_mut(&mut self, index: usize) -> &mut Tile {
        &mut self.tiles[index]
    }
    #[inline]
    fn get_pair_mut(&mut self, index1: usize, index2: usize) -> (&mut Tile, &mut Tile) {
        // Split borrow without unsafe code; panics if the indices are equal.
        let [tile1, tile2] = self.tiles.get_disjoint_mut([index1, index2]).unwrap();
        (tile1, tile2)
    }
    #[inline]
    fn record_change(&mut self, index: usize, prev_tile: &Tile) {
        let chunk = ChunkSet::chunk_of(index);
        if !self.changed_chunks.contains(chunk) && !self.tiles[index].same_copied_fields(prev_tile)
        {
            self.changed_chunks.insert(chunk);
        }
    }
    #[inline]
    fn touch(&mut self, index: usize) {
        self.flow_marks.insert(ChunkSet::chunk_of(index));
    }
}

impl LevelTiles for ZLevel {
    const DENSE: bool = false;
    #[inline]
    fn get_tile(&self, index: usize) -> &Tile {
        ZLevel::get_tile(self, index)
    }
    #[inline]
    fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_> {
        ZLevel::row_run(self, x, chunk_y)
    }
}

impl LevelTilesMut for ZLevel {
    #[inline]
    fn get_tile_mut(&mut self, index: usize) -> &mut Tile {
        ZLevel::get_tile_mut(self, index)
    }
    #[inline]
    fn get_pair_mut(&mut self, index1: usize, index2: usize) -> (&mut Tile, &mut Tile) {
        ZLevel::get_pair_mut(self, index1, index2)
    }
    #[inline]
    fn record_change(&mut self, index: usize, prev_tile: &Tile) {
        ZLevel::record_change(self, index, prev_tile)
    }
    #[inline]
    fn touch(&mut self, index: usize) {
        self.flow_marks.insert(ChunkSet::chunk_of(index));
    }
}

/// A single Z level in the atmos model. Its tiles are dense or sparse (`Store`), whichever the
/// level's layout suits; a switch keeps every tile bit for bit.
pub(crate) struct ZLevel {
    store: Store,
    /// Ticks left until a dense level next checks whether to turn sparse.
    sparse_check_in: u32,
    /// Test only: the store this level keeps, never switching.
    #[cfg(test)]
    pinned: Option<StoreKind>,
    pub(crate) active_pressure_chunks: HashSet<(u8, u8)>,
    frozen: bool,
    /// Every tile's `wall` matches the `airtight_directions` of it and its neighbours, as
    /// `simulate::find_walls` would set it.
    walls_valid: bool,
    /// The level is all space and not frozen, and a tick leaves it as it is. Only a tick sets it;
    /// any write clears it.
    settled: bool,
    /// Chunks where the tick that computed this level left a tile different from the level it
    /// read. Set in `simulate::post_process`.
    changed_chunks: ChunkSet,
    /// Chunks written since the tick that computed this level, by BYOND or any other writer that
    /// marks them.
    written_chunks: ChunkSet,
    /// `changed_chunks` and `written_chunks` hold every tile where this level may differ from the
    /// other buffer's copy of it. False for a new level until a tick computes it, and after any
    /// write that does not mark its chunk.
    chunks_known: bool,
    /// One more than the `generation` of the level the last tick computed this one from. A level
    /// newer than the `prev` it is about to be computed from was computed from that `prev`
    /// already, with no flip since (another level's tick failed), so its chunks do not say where
    /// it differs from `prev`.
    generation: u64,
    /// What the `post_process` of the tick that computed this level left (`PostRecord`).
    pub(crate) post_record: PostRecord,
    /// Chunks the running tick's `find_walls` and flow wrote, from `start_flow_marks`.
    flow_marks: ChunkSet,
    /// Test only: tiles `post_process` skipped on this level, over every tick.
    #[cfg(test)]
    pub(crate) skipped_tiles: usize,
    /// Test only: the chunks where the last tick's `post_process` skipped a tile.
    #[cfg(test)]
    pub(crate) skipped_chunks: ChunkSet,
}

/// Write access to one tile for writes from BYOND. Changing the tile's airtight directions or
/// mode marks the level's walls as stale when the access ends.
pub(crate) enum TileWrite<'a> {
    /// A dense level's tile, written in place.
    Direct {
        tile: &'a mut Tile,
        walls_valid: &'a mut bool,
        airtight_directions: AirtightDirections,
        mode: AtmosMode,
    },
    /// A sparse level's tile: the write lands on a copy, which goes back into the level when the
    /// access ends; a write that leaves the tile as it was does not give a uniform chunk its own
    /// tiles.
    Staged {
        sparse: &'a mut Sparse,
        walls_valid: &'a mut bool,
        index: usize,
        tile: Tile,
    },
}

impl Deref for TileWrite<'_> {
    type Target = Tile;
    fn deref(&self) -> &Tile {
        match self {
            TileWrite::Direct { tile, .. } => tile,
            TileWrite::Staged { tile, .. } => tile,
        }
    }
}

impl DerefMut for TileWrite<'_> {
    fn deref_mut(&mut self) -> &mut Tile {
        match self {
            TileWrite::Direct { tile, .. } => tile,
            TileWrite::Staged { tile, .. } => tile,
        }
    }
}

impl Drop for TileWrite<'_> {
    fn drop(&mut self) {
        match self {
            TileWrite::Direct {
                tile,
                walls_valid,
                airtight_directions,
                mode,
            } => {
                if tile.airtight_directions != *airtight_directions || tile.mode != *mode {
                    **walls_valid = false;
                }
            }
            TileWrite::Staged {
                sparse,
                walls_valid,
                index,
                tile,
            } => {
                let (chunk, slot) = chunk_slot(*index);
                let old = sparse.get_tile(*index);
                if tile.airtight_directions != old.airtight_directions || tile.mode != old.mode {
                    **walls_valid = false;
                }
                if matches!(sparse.chunks[chunk], Chunk::Uniform(_)) && old.same_bits(tile) {
                    return;
                }
                sparse.owned_chunk(chunk)[slot] = std::mem::replace(tile, Tile::new());
            }
        }
    }
}

impl ZLevel {
    pub(crate) fn new() -> Self {
        #[cfg(test)]
        if let Some(kind) = TEST_STORE {
            return ZLevel::new_pinned(kind);
        }
        ZLevel {
            store: Store::Sparse(Sparse::new()),
            sparse_check_in: SPARSE_CHECK_TICKS,
            #[cfg(test)]
            pinned: None,
            active_pressure_chunks: HashSet::new(),
            frozen: false,
            walls_valid: false,
            settled: false,
            changed_chunks: ChunkSet::default(),
            written_chunks: ChunkSet::default(),
            chunks_known: false,
            generation: 0,
            post_record: PostRecord::default(),
            flow_marks: ChunkSet::default(),
            #[cfg(test)]
            skipped_tiles: 0,
            #[cfg(test)]
            skipped_chunks: ChunkSet::default(),
        }
    }

    /// Test only: a new level that keeps the given store and never switches.
    #[cfg(test)]
    pub(crate) fn new_pinned(kind: StoreKind) -> Self {
        let mut level = ZLevel {
            store: Store::Sparse(Sparse::new()),
            sparse_check_in: SPARSE_CHECK_TICKS,
            pinned: None,
            active_pressure_chunks: HashSet::new(),
            frozen: false,
            walls_valid: false,
            settled: false,
            changed_chunks: ChunkSet::default(),
            written_chunks: ChunkSet::default(),
            chunks_known: false,
            generation: 0,
            post_record: PostRecord::default(),
            flow_marks: ChunkSet::default(),
            skipped_tiles: 0,
            skipped_chunks: ChunkSet::default(),
        };
        level.convert_to(kind);
        level.pinned = Some(kind);
        level
    }

    /// Test only: a level that keeps every tile in one array.
    #[cfg(test)]
    pub(crate) fn new_dense() -> Self {
        ZLevel::new_pinned(StoreKind::Dense)
    }

    /// Test only: whether the level may switch stores.
    #[cfg(test)]
    pub(crate) fn set_pinned(&mut self, pinned: bool) {
        self.pinned = pinned.then(|| self.store_kind());
    }

    #[cfg(test)]
    fn is_pinned(&self) -> bool {
        self.pinned.is_some()
    }

    #[cfg(not(test))]
    #[inline]
    fn is_pinned(&self) -> bool {
        false
    }

    pub(crate) fn store_kind(&self) -> StoreKind {
        match self.store {
            Store::Dense(_) => StoreKind::Dense,
            Store::Sparse(_) => StoreKind::Sparse,
        }
    }

    /// Moves the tiles into the given store, bit for bit with the per-buffer fields. Nothing else
    /// about the level changes: its flags and chunk records hold for the same tiles. The old
    /// store's memory is freed.
    pub(crate) fn convert_to(&mut self, kind: StoreKind) {
        if self.store_kind() == kind {
            return;
        }
        let old = std::mem::replace(&mut self.store, Store::Sparse(Sparse::new()));
        self.store = match old {
            Store::Dense(tiles) => Store::Sparse(Sparse::from_dense(tiles)),
            Store::Sparse(sparse) => Store::Dense(sparse.into_dense()),
        };
        self.sparse_check_in = SPARSE_CHECK_TICKS;
        self.post_record.valid = false;
    }

    /// Before a copy from `other`: takes `other`'s store, so the copy and the tick that follows
    /// run on one store for both buffers. A pinned level keeps its own.
    fn follow_store(&mut self, other: &ZLevel) {
        if !self.is_pinned() {
            self.convert_to(other.store_kind());
        }
    }

    /// After a tick computed this level and collapsed what it could: switches the store when the
    /// level's chunks call for it (`store_for`). A dense level checks every SPARSE_CHECK_TICKS
    /// calls; the other buffer follows at its next tick (`follow_store`).
    pub(crate) fn choose_store(&mut self) {
        if self.is_pinned() {
            return;
        }
        match &self.store {
            Store::Sparse(_) => self.apply_store_choice(),
            Store::Dense(_) => {
                self.sparse_check_in = self.sparse_check_in.saturating_sub(1);
                if self.sparse_check_in == 0 {
                    self.sparse_check_in = SPARSE_CHECK_TICKS;
                    self.apply_store_choice();
                }
            }
        }
    }

    /// In place of `choose_store` for a level linked to another one: the level turns dense
    /// and stays so, whatever its chunks call for, since the joint solve runs on dense levels only.
    pub(crate) fn keep_dense(&mut self) {
        if !self.is_pinned() {
            self.convert_to(StoreKind::Dense);
        }
    }

    /// Switches the store now if `store_for` says so.
    pub(crate) fn apply_store_choice(&mut self) {
        let kind = self.store_kind();
        let kept = match &self.store {
            Store::Sparse(sparse) => sparse.owned_count(),
            Store::Dense(tiles) => dense_kept_chunks(tiles, SPARSE_BELOW),
        };
        self.convert_to(store_for(kind, kept));
    }

    pub(crate) fn maybe_get_index(x: i32, y: i32) -> Option<usize> {
        if x < 0 || x >= MAP_SIZE as i32 || y < 0 || y >= MAP_SIZE as i32 {
            None
        } else {
            Some(x as usize * MAP_SIZE + y as usize)
        }
    }

    #[inline]
    pub(crate) fn get_tile(&self, index: usize) -> &Tile {
        match &self.store {
            Store::Dense(tiles) => &tiles[index],
            Store::Sparse(sparse) => sparse.get_tile(index),
        }
    }

    /// The tiles of row `x` that lie in chunk column `chunk_y`.
    #[inline]
    pub(crate) fn row_run(&self, x: usize, chunk_y: usize) -> RowRun<'_> {
        match &self.store {
            Store::Dense(tiles) => dense_row_run(tiles, x, chunk_y),
            Store::Sparse(sparse) => sparse.row_run(x, chunk_y),
        }
    }

    pub(crate) fn is_dense(&self) -> bool {
        matches!(self.store, Store::Dense(_))
    }

    /// A dense level's tiles for the tick's loops, None for a sparse level.
    pub(crate) fn dense(&self) -> Option<DenseRef<'_>> {
        match &self.store {
            Store::Dense(tiles) => Some(DenseRef { tiles }),
            Store::Sparse(_) => None,
        }
    }

    /// A dense level's tiles for the tick's loops to write, None for a sparse level. Marks the
    /// tiles as changing, as every mutable access does.
    pub(crate) fn dense_mut(&mut self) -> Option<DenseMut<'_>> {
        if !self.is_dense() {
            return None;
        }
        self.mark_tiles_changing();
        match &mut self.store {
            Store::Dense(tiles) => Some(DenseMut {
                tiles,
                changed_chunks: &mut self.changed_chunks,
                flow_marks: &mut self.flow_marks,
            }),
            Store::Sparse(_) => None,
        }
    }

    /// A sparse level's uniform chunk's tile for each edge class; None when the chunk owns its
    /// tiles or the level is dense.
    pub(crate) fn uniform_tiles(&self, chunk: usize) -> Option<[&Tile; 4]> {
        match &self.store {
            Store::Sparse(sparse) => match &sparse.chunks[chunk] {
                Chunk::Owned(_) => None,
                Chunk::Uniform(ids) => Some(ids.map(|id| &sparse.palette[id as usize])),
            },
            Store::Dense(_) => None,
        }
    }

    /// Whether every tile of the chunk is space.
    pub(crate) fn chunk_is_space(&self, chunk: usize) -> bool {
        match self.uniform_tiles(chunk) {
            Some(tiles) => chunk_classes(chunk).all(|class| tiles[class].mode == AtmosMode::Space),
            None => map_slots(chunk)
                .all(|(slot, _)| self.get_tile(slot_index(chunk, slot)).mode == AtmosMode::Space),
        }
    }

    /// Gives a sparse level's uniform chunk new tiles, one per edge class.
    pub(crate) fn set_uniform_tiles(&mut self, chunk: usize, tiles: [Tile; 4]) {
        let Store::Sparse(sparse) = &mut self.store else {
            unreachable!("set_uniform_tiles on a dense level")
        };
        debug_assert!(matches!(sparse.chunks[chunk], Chunk::Uniform(_)));
        let ids = tiles.map(|tile| sparse.intern(tile));
        sparse.chunks[chunk] = Chunk::Uniform(ids);
    }

    #[allow(dead_code)]
    pub(crate) fn maybe_get_tile(&self, x: i32, y: i32) -> Option<&Tile> {
        Some(self.get_tile(ZLevel::maybe_get_index(x, y)?))
    }

    /// Records that the level's tiles may change, as every mutable access does.
    pub(crate) fn mark_tiles_changing(&mut self) {
        self.walls_valid = false;
        self.settled = false;
        self.chunks_known = false;
    }

    /// Mutable access to a tile for anything that may change any of its fields. Outside a tick,
    /// the next tick on this level copies it whole.
    #[inline]
    pub(crate) fn get_tile_mut(&mut self, index: usize) -> &mut Tile {
        self.mark_tiles_changing();
        match &mut self.store {
            Store::Dense(tiles) => &mut tiles[index],
            Store::Sparse(sparse) => {
                let (chunk, slot) = chunk_slot(index);
                &mut sparse.owned_chunk(chunk)[slot]
            }
        }
    }

    /// Mutable access to a tile for writes from BYOND. Keeps the walls valid unless the write
    /// changes the tile's airtight directions or mode.
    pub(crate) fn write_tile(&mut self, index: usize) -> TileWrite<'_> {
        self.settled = false;
        self.written_chunks.insert(ChunkSet::chunk_of(index));
        match &mut self.store {
            Store::Dense(tiles) => {
                let tile = &mut tiles[index];
                TileWrite::Direct {
                    airtight_directions: tile.airtight_directions,
                    mode: tile.mode,
                    tile,
                    walls_valid: &mut self.walls_valid,
                }
            }
            Store::Sparse(sparse) => TileWrite::Staged {
                tile: sparse.get_tile(index).clone(),
                sparse,
                walls_valid: &mut self.walls_valid,
                index,
            },
        }
    }

    pub(crate) fn is_frozen(&self) -> bool {
        self.frozen
    }

    pub(crate) fn set_frozen(&mut self, frozen: bool) {
        self.settled = false;
        self.frozen = frozen;
    }

    pub(crate) fn walls_valid(&self) -> bool {
        self.walls_valid
    }

    pub(crate) fn is_settled(&self) -> bool {
        self.settled
    }

    /// Records a finished tick that computed this level: `find_walls` ran or the walls were
    /// already valid, and `all_space` says whether every tile is space.
    pub(crate) fn mark_ticked(&mut self, all_space: bool) {
        self.walls_valid = true;
        self.settled = all_space && !self.frozen;
    }

    pub(crate) fn get_pair_mut(&mut self, index1: usize, index2: usize) -> (&mut Tile, &mut Tile) {
        assert!(index1 != index2);
        self.mark_tiles_changing();
        match &mut self.store {
            Store::Dense(tiles) => {
                // Split borrow without unsafe code.
                let [tile1, tile2] = tiles.get_disjoint_mut([index1, index2]).unwrap();
                (tile1, tile2)
            }
            Store::Sparse(sparse) => sparse.get_pair_mut(index1, index2),
        }
    }

    pub(crate) fn copy_from(&mut self, other: &ZLevel) {
        self.follow_store(other);
        match (&mut self.store, &other.store) {
            (Store::Dense(mine), Store::Dense(theirs)) => {
                for i in 0..mine.len() {
                    mine[i].copy_from(&theirs[i]);
                }
            }
            _ => {
                for chunk in 0..CHUNKS {
                    self.copy_chunk_from(other, chunk);
                }
            }
        }
        self.copy_level_fields_from(other);
    }

    /// Copies one chunk's tiles from `other` with `Tile::copy_from`, which leaves this buffer's
    /// own per-buffer fields alone. Handles every pair of stores; two sparse levels' uniform
    /// chunks stay uniform.
    fn copy_chunk_from(&mut self, other: &ZLevel, chunk: usize) {
        match (&mut self.store, &other.store) {
            (Store::Sparse(mine), Store::Sparse(theirs)) => mine.copy_chunk_from(theirs, chunk),
            (Store::Dense(mine), _) => {
                for (slot, _) in map_slots(chunk) {
                    let index = slot_index(chunk, slot);
                    mine[index].copy_from(other.get_tile(index));
                }
            }
            (Store::Sparse(mine), Store::Dense(theirs)) => {
                let owned = mine.owned_chunk(chunk);
                for (slot, _) in map_slots(chunk) {
                    owned[slot].copy_from(&theirs[slot_index(chunk, slot)]);
                }
            }
        }
    }

    /// Turns every chunk of a sparse level written since the last call whose tiles are all space
    /// and equal per edge class back into a uniform chunk. Chunks with other tiles stay owned: the
    /// next tick writes every one of their tiles again.
    pub(crate) fn collapse_touched(&mut self) {
        let Store::Sparse(sparse) = &mut self.store else {
            return;
        };
        let touched = std::mem::take(&mut sparse.touched);
        for chunk in touched.iter() {
            sparse.try_collapse(chunk);
        }
        sparse.compact_palette();
    }

    /// Chunks that own their tiles, and tiles in the palette: what the level holds. A dense level
    /// counts as every chunk owned.
    #[allow(dead_code)]
    pub(crate) fn storage_counts(&self) -> (usize, usize) {
        match &self.store {
            Store::Sparse(sparse) => (sparse.owned_count(), sparse.palette.len()),
            Store::Dense(_) => (CHUNKS, 0),
        }
    }

    /// Collapses the touched chunks of chunk column `chunk_y` of a sparse level, for a loader that
    /// has written every row of it.
    pub(crate) fn collapse_chunk_column(&mut self, chunk_y: usize) {
        let Store::Sparse(sparse) = &mut self.store else {
            return;
        };
        for chunk_x in 0..COPY_CHUNKS_PER_SIDE {
            let chunk = chunk_x * COPY_CHUNKS_PER_SIDE + chunk_y;
            if sparse.touched.contains(chunk) {
                sparse.try_collapse(chunk);
            }
        }
        sparse.compact_palette();
    }

    /// The chunks a tick must copy from `prev` into this level so that every tile matches, or
    /// None when they are not known and the whole level must be copied. This level is the other
    /// buffer's copy of `prev`, so it differs from `prev` only where `prev`'s last tick changed
    /// it, where `prev` was written since, and where this level was written since its own tick.
    pub(crate) fn chunks_to_copy_from(&self, prev: &ZLevel) -> Option<ChunkSet> {
        if !self.chunks_known || !prev.chunks_known || self.generation > prev.generation {
            return None;
        }
        Some(
            prev.changed_chunks
                .union(&prev.written_chunks)
                .union(&self.written_chunks),
        )
    }

    /// Copies the tiles of the given chunks from `other`, and everything else `copy_from` copies
    /// for the whole level.
    pub(crate) fn copy_chunks_from(&mut self, other: &ZLevel, chunks: &ChunkSet) {
        self.follow_store(other);
        match (&mut self.store, &other.store) {
            (Store::Dense(mine), Store::Dense(theirs)) => {
                for chunk in chunks.iter() {
                    let x0 = (chunk / COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
                    let y0 = (chunk % COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
                    let y1 = (y0 + COPY_CHUNK_SIZE).min(MAP_SIZE);
                    for x in x0..(x0 + COPY_CHUNK_SIZE).min(MAP_SIZE) {
                        let row = x * MAP_SIZE;
                        for i in row + y0..row + y1 {
                            mine[i].copy_from(&theirs[i]);
                        }
                    }
                }
            }
            _ => {
                for chunk in chunks.iter() {
                    self.copy_chunk_from(other, chunk);
                }
            }
        }
        self.copy_level_fields_from(other);
    }

    fn copy_level_fields_from(&mut self, other: &ZLevel) {
        self.active_pressure_chunks = other.active_pressure_chunks.clone();
        self.frozen = other.frozen;
        self.walls_valid = other.walls_valid;
        self.settled = other.settled;
    }

    /// Starts a tick's record of the chunks it changes in this level. Until the tick finishes,
    /// the record is incomplete: a tick that fails part way leaves the chunks unknown.
    pub(crate) fn start_change_record(&mut self) {
        self.changed_chunks = ChunkSet::default();
        self.chunks_known = false;
    }

    /// Marks the chunk of the tile at `index` as changed by this tick when the tile no longer
    /// matches `prev_tile`, the tile the tick read. Call after the tick's last write to the tile.
    pub(crate) fn record_change(&mut self, index: usize, prev_tile: &Tile) {
        let chunk = ChunkSet::chunk_of(index);
        if !self.changed_chunks.contains(chunk)
            && !self.get_tile(index).same_copied_fields(prev_tile)
        {
            self.changed_chunks.insert(chunk);
        }
    }

    /// `record_change` for every tile of a chunk at once.
    pub(crate) fn record_chunk_change(&mut self, chunk: usize, prev: &ZLevel) {
        if !self.changed_chunks.contains(chunk) && self.chunk_differs(prev, chunk) {
            self.changed_chunks.insert(chunk);
        }
    }

    /// Whether a tile of `chunk` differs from `prev` on a field `Tile::copy_from` copies.
    pub(crate) fn chunk_differs(&self, prev: &ZLevel, chunk: usize) -> bool {
        match (self.uniform_tiles(chunk), prev.uniform_tiles(chunk)) {
            (Some(mine), Some(theirs)) => {
                chunk_classes(chunk).any(|class| !mine[class].same_copied_fields(theirs[class]))
            }
            _ => map_slots(chunk).any(|(slot, _)| {
                let index = slot_index(chunk, slot);
                !self
                    .get_tile(index)
                    .same_copied_fields(prev.get_tile(index))
            }),
        }
    }

    /// The chunks the tick that computed this level recorded as changed.
    pub(crate) fn changed_chunks(&self) -> ChunkSet {
        self.changed_chunks
    }

    /// Starts the running tick's record of the chunks its `find_walls` and flow write.
    pub(crate) fn start_flow_marks(&mut self) {
        self.flow_marks = ChunkSet::default();
    }

    /// The chunks the running tick's `find_walls` and flow wrote since `start_flow_marks`.
    pub(crate) fn flow_marks(&self) -> ChunkSet {
        self.flow_marks
    }

    /// Ends a tick that computed this level: what the tick changed is recorded, so the chunks
    /// are known again, and no write has happened since.
    pub(crate) fn finish_change_record(&mut self, prev: &ZLevel) {
        self.written_chunks = ChunkSet::default();
        self.chunks_known = true;
        self.mark_computed_from(prev);
    }

    /// Records that this level now holds a tick of `prev`.
    pub(crate) fn mark_computed_from(&mut self, prev: &ZLevel) {
        self.generation = prev.generation + 1;
    }
}

/// A complete atmos model, including all Z levels.
pub(crate) struct Model(pub(crate) Vec<RwLock<ZLevel>>);

impl Model {
    pub(crate) fn new() -> Self {
        Model(Vec::new())
    }
}

/// The main buffers that hold the active and inactive versions of the model.
/// Whichever buffer is active represents the current tick, and is the only thing BYOND can see.
/// Normally, the active buffer is read-write.
///
/// During tick(), things change:
/// * The active buffer is now read-only, as it represents the values from the previous tick.
/// * The inactive buffer is now available read-write, as it represents the values of the next tick,
///   the ones we're currently computing.
/// Note that we do read some values from the inactive buffer here, as they are intermediate results
/// during computation.
pub(crate) struct Buffers {
    buffer_a: RwLock<Model>,
    buffer_b: RwLock<Model>,
    /// The atomic boolean that's used to determine which buffer is active.
    flipper: AtomicBool,
    pub(crate) environments: RwLock<Vec<Tile>>,
}

/// Readability constant for flipper's value.
const A_IS_ACTIVE: bool = false;

impl Buffers {
    pub(crate) fn new() -> Self {
        Buffers {
            buffer_a: RwLock::new(Model::new()),
            buffer_b: RwLock::new(Model::new()),
            flipper: AtomicBool::new(true),
            environments: RwLock::new(Vec::new()),
        }
    }

    /// Ensures that all buffers up to ZLevel `z` exist.
    pub(crate) fn init_to(&self, z: i32) {
        let mut a_levels = self.buffer_a.write().unwrap();
        while z >= a_levels.0.len() as i32 {
            a_levels.0.push(RwLock::new(ZLevel::new()));
        }
        let mut b_levels = self.buffer_b.write().unwrap();
        while z >= b_levels.0.len() as i32 {
            b_levels.0.push(RwLock::new(ZLevel::new()));
        }
    }

    /// Test only: `init_to` with levels that keep every chunk owned, like the dense store.
    #[cfg(test)]
    pub(crate) fn init_dense_to(&self, z: i32) {
        for buffer in [&self.buffer_a, &self.buffer_b] {
            let mut levels = buffer.write().unwrap();
            while z >= levels.0.len() as i32 {
                levels.0.push(RwLock::new(ZLevel::new_dense()));
            }
        }
    }

    /// Fetches the active buffer map, which could be either buffer_a or buffer_b.
    pub(crate) fn get_active(&self) -> &RwLock<Model> {
        match self.flipper.load(std::sync::atomic::Ordering::Relaxed) {
            A_IS_ACTIVE => &self.buffer_a,
            _ => &self.buffer_b,
        }
    }

    /// Fetches the inactive buffer map, which could be either buffer_a or buffer_b.
    pub(crate) fn get_inactive(&self) -> &RwLock<Model> {
        match self.flipper.load(std::sync::atomic::Ordering::Relaxed) {
            A_IS_ACTIVE => &self.buffer_b,
            _ => &self.buffer_a,
        }
    }

    /// Flips wether buffer_a or buffer_b is active.
    pub(crate) fn flip(&self) {
        self.flipper
            .fetch_xor(true, std::sync::atomic::Ordering::Relaxed);
    }

    /// Create an environment for ExposedTo.
    pub(crate) fn create_environment(&self, mut tile: Tile) -> u8 {
        let mut environments = self.environments.write().unwrap();
        let id = environments.len() as u8;
        tile.mode = AtmosMode::ExposedTo { environment_id: id };
        tile.gases.recalculate();
        environments.push(tile);
        id
    }

    pub(crate) fn clear_and_free_z_levels(&self) {
        let mut active = self.buffer_a.write().unwrap();
        let mut inactive = self.buffer_b.write().unwrap();

        active.0.clear();
        inactive.0.clear();

        active.0.shrink_to_fit();
        inactive.0.shrink_to_fit();
    }
}

// Yay, tests!
#[cfg(test)]
mod tests {
    use super::*;

    // The model should start empty.
    #[test]
    fn initial_zero() {
        let buffers = Buffers::new();
        buffers.init_to(0);

        let active = buffers.get_active().read().unwrap();
        let z_level = active.0[0].read().unwrap();
        let tile = z_level.get_tile(ZLevel::maybe_get_index(0, 0).unwrap());
        assert_eq!(tile.airtight_directions, AirtightDirections::empty());
        for i in 0..GAS_COUNT {
            assert_eq!(tile.gases.values[i], 0.0, "{}", i);
        }
        assert_eq!(tile.thermal_energy, 0.0);
        assert_eq!(tile.mode, AtmosMode::Space);
        assert_eq!(tile.superconductivity.north, OPEN_HEAT_TRANSFER_COEFFICIENT);
        assert_eq!(tile.superconductivity.east, OPEN_HEAT_TRANSFER_COEFFICIENT);
        assert_eq!(tile.superconductivity.south, OPEN_HEAT_TRANSFER_COEFFICIENT);
        assert_eq!(tile.superconductivity.west, OPEN_HEAT_TRANSFER_COEFFICIENT);
        assert_eq!(tile.innate_heat_capacity, 0.0);
    }

    /// flip_buffers() should alternate us betweeen two buffers, and changes should be preserved
    /// when we switch back to the original one.
    #[test]
    fn flip_works() {
        let buffers = Buffers::new();
        buffers.init_to(0);

        // Write some arbitrary data to the first buffer.
        {
            let active = buffers.get_active().read().unwrap();
            let mut z_level = active.0[0].write().unwrap();
            let tile = z_level.get_tile_mut(ZLevel::maybe_get_index(0, 0).unwrap());
            tile.gases.values[0] = 1.0;
        }

        buffers.flip();

        // Verify that the second buffer is still empty.
        {
            let active = buffers.get_active().read().unwrap();
            let z_level = active.0[0].write().unwrap();
            let tile = z_level.get_tile(ZLevel::maybe_get_index(0, 0).unwrap());
            assert_eq!(tile.gases.values[0], 0.0);
        }

        // Write a different set of arbitrary data to the second buffer.
        {
            let active = buffers.get_active().read().unwrap();
            let mut z_level = active.0[0].write().unwrap();
            let tile = z_level.get_tile_mut(ZLevel::maybe_get_index(0, 0).unwrap());
            tile.gases.values[0] = 2.0;
        }

        buffers.flip();

        // Verify that what we wrote to the first buffer is still there.
        {
            let active = buffers.get_active().read().unwrap();
            let z_level = active.0[0].write().unwrap();
            let tile = z_level.get_tile(ZLevel::maybe_get_index(0, 0).unwrap());
            assert_eq!(tile.gases.values[0], 1.0);
        }

        buffers.flip();

        // Verify that what we wrote to the second buffer is still there.
        {
            let active = buffers.get_active().read().unwrap();
            let z_level = active.0[0].write().unwrap();
            let tile = z_level.get_tile(ZLevel::maybe_get_index(0, 0).unwrap());
            assert_eq!(tile.gases.values[0], 2.0);
        }
    }
}
