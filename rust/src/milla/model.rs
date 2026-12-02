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
    /// How strongly the air in this tile is flowing towards +axis.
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
    /// including the moles and heat capacity its gases report: some writers zero the gas values
    /// without marking the cached totals dirty, and `copy_from` carries such a stale cache over.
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
    /// These represent the net force generated by air winding out of the tile along each axis.
    /// For a tile losing air equally in all directions, they will be zero.
    /// For a tile losing air towards positive X only, wind_x will be the air pressure moved.
    pub(crate) wind_x: f32,
    /// See wind_x.
    pub(crate) wind_y: f32,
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
}

/// A single Z level in the atmos model.
pub(crate) struct ZLevel {
    tiles: Box<[Tile; MAP_SIZE * MAP_SIZE]>,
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
}

/// Write access to one tile for writes from BYOND. Changing the tile's airtight directions or
/// mode marks the level's walls as stale when the access ends.
pub(crate) struct TileWrite<'a> {
    tile: &'a mut Tile,
    walls_valid: &'a mut bool,
    airtight_directions: AirtightDirections,
    mode: AtmosMode,
}

impl Deref for TileWrite<'_> {
    type Target = Tile;
    fn deref(&self) -> &Tile {
        self.tile
    }
}

impl DerefMut for TileWrite<'_> {
    fn deref_mut(&mut self) -> &mut Tile {
        self.tile
    }
}

impl Drop for TileWrite<'_> {
    fn drop(&mut self) {
        if self.tile.airtight_directions != self.airtight_directions || self.tile.mode != self.mode
        {
            *self.walls_valid = false;
        }
    }
}

impl ZLevel {
    pub(crate) fn new() -> Self {
        let mut unbuilt: Vec<Tile> = Vec::with_capacity(MAP_SIZE * MAP_SIZE);
        for _ in 0..MAP_SIZE * MAP_SIZE {
            unbuilt.push(Tile::new());
        }
        ZLevel {
            tiles: unbuilt.into_boxed_slice().try_into().unwrap(),
            active_pressure_chunks: HashSet::new(),
            frozen: false,
            walls_valid: false,
            settled: false,
            changed_chunks: ChunkSet::default(),
            written_chunks: ChunkSet::default(),
            chunks_known: false,
            generation: 0,
        }
    }

    pub(crate) fn maybe_get_index(x: i32, y: i32) -> Option<usize> {
        if x < 0 || x >= MAP_SIZE as i32 || y < 0 || y >= MAP_SIZE as i32 {
            None
        } else {
            Some(x as usize * MAP_SIZE + y as usize)
        }
    }

    pub(crate) fn get_tile(&self, index: usize) -> &Tile {
        &self.tiles[index]
    }

    #[allow(dead_code)]
    pub(crate) fn maybe_get_tile(&self, x: i32, y: i32) -> Option<&Tile> {
        Some(&self.tiles[ZLevel::maybe_get_index(x, y)?])
    }

    /// Mutable access to a tile for anything that may change any of its fields. Outside a tick,
    /// the next tick on this level copies it whole.
    pub(crate) fn get_tile_mut(&mut self, index: usize) -> &mut Tile {
        self.walls_valid = false;
        self.settled = false;
        self.chunks_known = false;
        &mut self.tiles[index]
    }

    /// Mutable access to a tile for writes from BYOND. Keeps the walls valid unless the write
    /// changes the tile's airtight directions or mode.
    pub(crate) fn write_tile(&mut self, index: usize) -> TileWrite<'_> {
        self.settled = false;
        self.written_chunks.insert(ChunkSet::chunk_of(index));
        let tile = &mut self.tiles[index];
        TileWrite {
            airtight_directions: tile.airtight_directions,
            mode: tile.mode,
            tile,
            walls_valid: &mut self.walls_valid,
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
        // Split borrow to get two mutable tiles at the same time.
        // Ref: https://doc.rust-lang.org/nomicon/borrow-splitting.html
        self.walls_valid = false;
        self.settled = false;
        self.chunks_known = false;
        let ptr = self.tiles.as_mut_ptr();
        unsafe {
            assert!(index1 != index2);

            (
                ptr.add(index1).as_mut().unwrap(),
                ptr.add(index2).as_mut().unwrap(),
            )
        }
    }

    pub(crate) fn copy_from(&mut self, other: &ZLevel) {
        for i in 0..self.tiles.len() {
            self.tiles[i].copy_from(&other.tiles[i]);
        }
        self.copy_level_fields_from(other);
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
        for chunk in chunks.iter() {
            let x0 = (chunk / COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
            let y0 = (chunk % COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
            let y1 = (y0 + COPY_CHUNK_SIZE).min(MAP_SIZE);
            for x in x0..(x0 + COPY_CHUNK_SIZE).min(MAP_SIZE) {
                let row = x * MAP_SIZE;
                for i in row + y0..row + y1 {
                    self.tiles[i].copy_from(&other.tiles[i]);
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
        if !self.changed_chunks.contains(chunk) && !self.tiles[index].same_copied_fields(prev_tile)
        {
            self.changed_chunks.insert(chunk);
        }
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
