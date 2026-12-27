//! The pressure-flux air model.
//!
//! Per tick and level:
//! 1. Solve one scalar, the pressure per tile `p_i = n_i * T_i` (moles times the tile's temperature,
//!    read at the start of the tick and held; every tile has the same volume), implicitly. A border
//!    moves `g_ij * (p_i - p_j)` moles, with the mole conductance `g_ij = c / ((T_i + T_j) / 2)`
//!    (`border_conductance`): `c` = FLUX_CONDUCTANCE times the spread scale between open
//!    neighbours and FLUX_VENT_CONDUCTANCE times the breach scale towards space, both per game
//!    second times the game time the tick covers. The gas that crosses carries the temperature of the side it flows from
//!    (`upwind_temperature`, `T_up`), so each cell's pressure balances as
//!    `p_i + sum g_ij T_up (p_i - p_j) = p_old_i`, a symmetric system. A border with a side
//!    without gas has `g_ij T_up = c`: the gas that crosses it is the other side's. At uniform
//!    temperature it is the mole solve `(1 + sum c) n_i - sum c n_j = n_old_i` times T; at mixed
//!    temperatures gas flows from high to low pressure, so a hot room pushes air into a cold one.
//!    Red-black SOR over the tiles that need it, to convergence.
//! 2. Mix the gases between open neighbours at today's diffusion rate, as an exchange of equal
//!    moles, so composition and heat spread in still air and total moles stay as solved. A tick
//!    solved in substeps mixes once per substep.
//! 3. Move every gas and its heat along the fluxes the solve implies: each tile passes on the share
//!    of its gas that carries the pressure the solve sends on, at the temperature the gas has once
//!    everything flowing in has arrived. Flow only goes from a higher to a lower `p`, so tiles
//!    taken in order of `p` form a DAG: one pass in that order moves gas exactly, many tile volumes
//!    per tick, conserving every gas and the energy. The gas that moves carries its source tile's
//!    temperature.
//!
//! When the solve does not converge within the pass cap, the level falls back to the legacy solver
//! for that tick, and the fallback is counted.

use crate::milla::constants::*;
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::{AIR_CONTROL, FLUX_FALLBACKS};
use meowtonin::ByondResult;
use std::sync::atomic::Ordering::Relaxed;
use std::sync::{Mutex, MutexGuard, PoisonError};

/// Which solver moves the air.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum AirModel {
    /// Per-gas diffusion with wind, the model MILLA was ported with.
    Legacy,
    /// The pressure-flux model in this file.
    Flux,
}

/// The flux model's live settings, each a multiple of its constant. They are independent: a spread
/// other than 1 doesn't move the vent.
#[derive(Debug, Clone, Copy, PartialEq)]
pub(crate) struct AirScales {
    /// How fast a hole empties its room: multiplies FLUX_VENT_CONDUCTANCE.
    pub(crate) breach: f32,
    /// How fast air moves between tiles: multiplies FLUX_CONDUCTANCE.
    pub(crate) spread: f32,
    /// How fast gases mix in still air: multiplies FLUX_MIXING_RATE.
    pub(crate) mixing: f32,
}

impl AirScales {
    /// What the air runs with until BYOND sets something.
    pub(crate) const DEFAULT: AirScales = AirScales {
        breach: 1.0,
        spread: 1.0,
        mixing: 1.0,
    };

    /// The fastest breach, the rest at 1.
    #[cfg(test)]
    pub(crate) const FASTEST_BREACH: AirScales = AirScales {
        breach: AIR_BREACH_MAX,
        ..AirScales::DEFAULT
    };

    /// Keeps each scale inside its range; one that is not finite gets the default. The one place
    /// the ranges are enforced.
    pub(crate) fn clamped(self) -> Self {
        let keep = |value: f32, min: f32, max: f32, default: f32| {
            if value.is_finite() {
                value.clamp(min, max)
            } else {
                default
            }
        };
        let default = Self::DEFAULT;
        AirScales {
            breach: keep(self.breach, AIR_BREACH_MIN, AIR_BREACH_MAX, default.breach),
            spread: keep(self.spread, AIR_SPREAD_MIN, AIR_SPREAD_MAX, default.spread),
            mixing: keep(self.mixing, AIR_MIXING_MIN, AIR_MIXING_MAX, default.mixing),
        }
    }
}

/// The model and scales BYOND last set. A panic can't leave them half written, so a poisoned lock is
/// used as it is.
pub(crate) fn air_control() -> MutexGuard<'static, (AirModel, AirScales)> {
    AIR_CONTROL.lock().unwrap_or_else(PoisonError::into_inner)
}

/// The air model settings one tick runs with. Speeds are set per game second; these are the
/// per-tick values for the game time the tick covers.
#[derive(Debug, Clone, Copy)]
pub(crate) struct AirSettings {
    pub(crate) model: AirModel,
    /// Solves per tick: a tick longer than FLUX_SUBSTEP_SECONDS_MAX is solved in equal substeps.
    pub(crate) substeps: usize,
    /// Conductance between two open neighbouring tiles, for one substep.
    pub(crate) conductance: f64,
    /// Conductance from a tile to space, for one substep.
    pub(crate) vent_conductance: f64,
    /// Share of the smaller side's moles two open neighbours swap to mix, per substep: the mixing
    /// rate per game second times the substep's length, at most FLUX_MIXING_SHARE_MAX.
    pub(crate) mixing_share: f32,
    /// Most SOR passes before the level falls back to the legacy solver for the tick.
    pub(crate) max_passes: usize,
    /// The tick's length over REACTION_REFERENCE_TICK_SECONDS, in (0, 1]: what the per-tick rules
    /// after the flow (reactions, wall conduction, sealed-tile cooling) scale their amounts by,
    /// under both models.
    pub(crate) reaction_scale: f32,
    /// The game time the tick covers, in seconds (`clamp_tick_seconds`): the flux model's wind is
    /// the moles each border moved this tick per game second.
    pub(crate) tick_seconds: f32,
}

impl AirSettings {
    /// The flux model with the given scales, for a tick of FLUX_TUNING_TICK_SECONDS.
    pub(crate) fn flux(scales: AirScales) -> Self {
        Self::flux_for(scales, FLUX_TUNING_TICK_SECONDS)
    }

    /// The flux model with the given scales, for a tick that covers `tick_seconds` of game time.
    /// All are clamped to their allowed ranges.
    pub(crate) fn flux_for(scales: AirScales, tick_seconds: f32) -> Self {
        let scales = scales.clamped();
        let dt = clamp_tick_seconds(tick_seconds);
        // The small margin keeps a tick of exactly FLUX_SUBSTEP_SECONDS_MAX, give or take float
        // error, at one substep.
        let substeps = ((dt / FLUX_SUBSTEP_SECONDS_MAX - 1e-4).ceil() as usize).max(1);
        let substep = dt as f64 / substeps as f64;
        AirSettings {
            model: AirModel::Flux,
            substeps,
            conductance: FLUX_CONDUCTANCE as f64 * scales.spread as f64 * substep,
            vent_conductance: FLUX_VENT_CONDUCTANCE as f64 * scales.breach as f64 * substep,
            // A tick a little past FLUX_SUBSTEP_SECONDS_MAX still runs as one substep, so even at
            // mixing 1 the share needs the cap.
            mixing_share: (FLUX_MIXING_RATE * scales.mixing * substep as f32)
                .min(FLUX_MIXING_SHARE_MAX),
            max_passes: FLUX_MAX_PASSES,
            reaction_scale: dt / REACTION_REFERENCE_TICK_SECONDS,
            tick_seconds: dt,
        }
    }

    pub(crate) fn legacy() -> Self {
        AirSettings {
            model: AirModel::Legacy,
            ..Self::flux(AirScales::DEFAULT)
        }
    }

    /// What BYOND last set, read once per tick, for a tick that covers `tick_seconds`.
    pub(crate) fn current(tick_seconds: f32) -> Self {
        let (model, scales) = *air_control();
        AirSettings {
            model,
            ..Self::flux_for(scales, tick_seconds)
        }
    }
}

/// Keeps the game time one tick covers inside [FLUX_TICK_SECONDS_MIN, FLUX_TICK_SECONDS_MAX].
/// A time that is not finite or not positive is refused: the tick runs as one of
/// FLUX_TUNING_TICK_SECONDS.
pub(crate) fn clamp_tick_seconds(value: f32) -> f32 {
    if value.is_finite() && value > 0.0 {
        value.clamp(FLUX_TICK_SECONDS_MIN, FLUX_TICK_SECONDS_MAX)
    } else {
        FLUX_TUNING_TICK_SECONDS
    }
}

/// What the flow phase of one level did in one tick.
#[derive(Debug, Clone, Default)]
pub(crate) struct FlowStats {
    /// SOR passes run.
    pub(crate) passes: usize,
    /// Tiles the solve relaxed.
    pub(crate) solved_tiles: usize,
    /// The solve hit the pass cap and the legacy solver moved the air instead.
    pub(crate) fell_back: bool,
    /// Moles of each gas that left into space.
    pub(crate) vented: [f64; GAS_COUNT],
    /// Thermal energy that left into space.
    pub(crate) vented_energy: f64,
}

/// Moves the air of one level for one tick with the model in `settings`. `next` is a copy of
/// `prev` with valid walls.
pub(crate) fn flow(
    prev: &ZLevel,
    next: &mut ZLevel,
    settings: &AirSettings,
) -> ByondResult<FlowStats> {
    match settings.model {
        AirModel::Legacy => {
            simulate::update_wind(prev, next);
            simulate::flow_air(prev, next)?;
            Ok(FlowStats::default())
        }
        AirModel::Flux => {
            // Once per level: a dense level's loops index its array directly.
            let stats = SCRATCHES.with(1, |scratches| {
                let s = &mut scratches[0];
                if prev.is_dense() && next.is_dense() {
                    flow_flux(
                        &prev.dense().unwrap(),
                        &mut next.dense_mut().unwrap(),
                        settings,
                        &ChunkSet::default(),
                        s,
                    )
                } else {
                    let space = empty_space_chunks(prev, next);
                    flow_flux(prev, next, settings, &space, s)
                }
            });
            if stats.fell_back {
                FLUX_FALLBACKS.fetch_add(1, Relaxed);
                simulate::update_wind(prev, next);
                simulate::flow_air(prev, next)?;
            }
            Ok(stats)
        }
    }
}

const TILES: usize = MAP_SIZE * MAP_SIZE;

/// The chunks of a sparse level that `flow_flux` fills its scratch for without reading their
/// tiles: uniform in both levels, every tile of `prev` space with a finite thermal energy (so it
/// scans as SPACE, not BLOCKED) and every tile of `next` without wind. Such a chunk has no gas and
/// no open border, and only its tiles next to another chunk can get wind. Read before the flow
/// writes anything.
fn empty_space_chunks(prev: &ZLevel, next: &ZLevel) -> ChunkSet {
    let mut set = ChunkSet::default();
    for chunk in 0..CHUNKS {
        let (Some(old), Some(new)) = (prev.uniform_tiles(chunk), next.uniform_tiles(chunk)) else {
            continue;
        };
        if chunk_classes(chunk).all(|class| {
            old[class].mode == AtmosMode::Space
                && old[class].thermal_energy.is_finite()
                && new[class].wind == [0.0, 0.0]
        }) {
            set.insert(chunk);
        }
    }
    set
}

/// The chunk that holds row x's tiles in chunk column `chunk_y`.
#[inline]
fn chunk_at(x: usize, chunk_y: usize) -> usize {
    (x / COPY_CHUNK_SIZE) * COPY_CHUNKS_PER_SIDE + chunk_y
}

/// The tile indices of row x in chunk column `chunk_y`.
#[inline]
fn run_at(x: usize, chunk_y: usize) -> std::ops::Range<usize> {
    let y0 = chunk_y * COPY_CHUNK_SIZE;
    x * MAP_SIZE + y0..x * MAP_SIZE + (y0 + COPY_CHUNK_SIZE).min(MAP_SIZE)
}

#[cfg(test)]
thread_local! {
    /// Test only: step 6 of the flux flows on this thread writes no wind (`wind_moves_no_gas`).
    pub(crate) static NO_WIND: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Whether step 6 writes the wind: always, but in a test that turns it off (`NO_WIND`).
#[inline(always)]
fn writes_wind() -> bool {
    #[cfg(test)]
    return !NO_WIND.get();
    #[cfg(not(test))]
    true
}

#[cfg(test)]
thread_local! {
    /// Test only: the chunks the last sparse `flow_flux` on this thread filled as empty space.
    pub(crate) static EMPTY_SPACE_FILLED: std::cell::Cell<ChunkSet> =
        std::cell::Cell::new(ChunkSet::default());
}

/// Tile kinds in the solve.
const BLOCKED: u8 = 0;
const CELL: u8 = 1;
const SPACE: u8 = 2;
const EXPOSED: u8 = 3;

/// Bits in `Scratch::flags`.
const IN_SOLVE: u8 = 1;
const LISTED: u8 = 2;
/// The cell's solved neighbours have been added; it need not look again.
const SPREAD: u8 = 4;
/// The tile has a mixing change waiting in `Scratch::mix_gases` and `Scratch::mix_energy`.
const MIXED: u8 = 8;

/// A solve's working memory, on the heap: MILLA's workers have small stacks. Taken from
/// `SCRATCHES` for one solve; every solve rewrites what it reads before reading it.
struct Scratch {
    kind: Vec<u8>,
    /// `wall` of each tile, AXIS_X in bit 0 and AXIS_Y in bit 1.
    walls: Vec<u8>,
    /// Open borders of each cell or exposed tile, bit d for DIRECTIONS[d].
    open: Vec<u8>,
    flags: Vec<u8>,
    /// Moles at the start of the tick, as the tile holds them (f32, so f64 adds nothing).
    n_old: Vec<f32>,
    /// The temperature each cell or exposed tile is held at for the tick (`held_temperature`).
    temperature: Vec<f64>,
    /// The solve's pressures, moles times the held temperature; slot TILES is always 0.
    p: Vec<f64>,
    /// The pressures each substep's solve starts from: the start of the tick's, then the last
    /// substep's.
    rhs: Vec<f64>,
    /// With more than one substep, the sum of every substep's `p`: the fluxes of the whole tick are
    /// the per-substep conductances times its differences. Empty until a tick has substeps.
    potential: Vec<f64>,
    /// For each cell, its open neighbours that are not space, in DIRECTIONS order, and slot TILES
    /// for the others, so a relaxation step reads four pressures without branching.
    neighbours: Vec<[u16; 4]>,
    /// For each cell or exposed tile, the solve's conductance of each border, in DIRECTIONS order:
    /// `border_conductance` times `upwind_temperature` (`c` when a side has no gas); 0 for a
    /// closed border. The transfer moves pressure along the same conductances.
    conductance: Vec<[f64; 4]>,
    /// For each cell, 1 / (1 + the sum of its border conductances).
    inv_diagonal: Vec<f64>,
    /// For each cell, how far its pressure may be off and still count as solved.
    tolerance: Vec<f64>,
    /// The moles each tile's +X and +Y border moved in this tick's transfer, signed (positive
    /// towards +X or +Y): the wind (`tile_wind`). Zero outside a tick's steps 5 and 6.
    edge: Vec<[f32; 2]>,
    /// `edge` may hold a value: set from step 5 until step 6 has cleared what it wrote, so a
    /// panic in between leaves the next tick a whole clear to do.
    edge_dirty: bool,
    /// The cells being solved, by colour ((x + y) % 2).
    solve: [Vec<u32>; 2],
    /// Every tile with a flux on one of its borders, in transfer order.
    order: Vec<u32>,
    /// A later substep's mixing, summed per cell before it is applied: the gases and the thermal
    /// energy each cell gains. Empty until a tick has substeps; zero outside the `mixed` cells.
    mix_gases: Vec<[f32; GAS_COUNT]>,
    mix_energy: Vec<f32>,
    /// The cells with a change in `mix_gases` and `mix_energy`.
    mixed: Vec<u32>,
    /// A group's joint solve only: the vertical partners (member, index) this member's cells pulled
    /// into the solve during the current colour.
    join: Vec<(u32, u32)>,
    /// A group's joint solve only, on its first member: the transfer order over every member.
    group_order: Vec<u64>,
}

impl Scratch {
    fn new() -> Self {
        Scratch {
            kind: vec![BLOCKED; TILES],
            walls: vec![0; TILES],
            open: vec![0; TILES],
            flags: vec![0; TILES],
            n_old: vec![0.0; TILES],
            temperature: vec![0.0; TILES],
            p: vec![0.0; TILES + 1],
            rhs: vec![0.0; TILES],
            potential: Vec::new(),
            neighbours: vec![[NO_NEIGHBOUR; 4]; TILES],
            conductance: vec![[0.0; 4]; TILES],
            inv_diagonal: vec![0.0; TILES],
            tolerance: vec![0.0; TILES],
            edge: vec![[0.0; 2]; TILES],
            edge_dirty: false,
            solve: [Vec::new(), Vec::new()],
            order: Vec::new(),
            mix_gases: Vec::new(),
            mix_energy: Vec::new(),
            mixed: Vec::new(),
            join: Vec::new(),
            group_order: Vec::new(),
        }
    }

    /// Adds `sign` times one mixing swap's change to cell `i`'s waiting change.
    #[inline]
    fn add_mix(&mut self, i: usize, delta: &[f32; GAS_COUNT], energy: f32, sign: f32) {
        if self.flags[i] & MIXED == 0 {
            self.flags[i] |= MIXED;
            self.mixed.push(i as u32);
        }
        let gases = &mut self.mix_gases[i];
        for gas in 0..GAS_COUNT {
            gases[gas] += sign * delta[gas];
        }
        self.mix_energy[i] += sign * energy;
    }

    /// Before step 5's transfer: `edge` is all zero, cleared whole only after a tick that did not
    /// get to clear what it wrote.
    fn start_edges(&mut self) {
        if self.edge_dirty {
            self.edge.fill([0.0; 2]);
        }
        self.edge_dirty = true;
    }

    /// After step 6, for each tile in the transfer order: clears the borders its transfer can have
    /// written, its own and those of its -X and -Y neighbours (`record_edge`).
    #[inline]
    fn clear_edges_of(&mut self, i: usize) {
        self.edge[i] = [0.0; 2];
        for dir in [1usize, 2] {
            if let Some(j) = neighbour(i, dir) {
                self.edge[j] = [0.0; 2];
            }
        }
    }

    /// Frees the buffers only a tick with substeps uses (`potential`, `mix_gases`, `mix_energy`,
    /// about half the scratch), and forgets the mixing a panic may have left waiting. A tick with
    /// substeps makes them again, zeroed.
    fn free_substep_buffers(&mut self) {
        self.potential = Vec::new();
        self.mix_gases = Vec::new();
        self.mix_energy = Vec::new();
        self.mixed.clear();
    }
}

/// The scratches no solve is using, shared by MILLA's workers: a level's solve takes one, a
/// group's joint solve one per member, and both give them back after, so the list never holds more
/// than the most solves that ran at once. The lock is held only to take or give back.
struct ScratchPool(Mutex<Vec<Scratch>>);

static SCRATCHES: ScratchPool = ScratchPool::new();

impl ScratchPool {
    const fn new() -> Self {
        ScratchPool(Mutex::new(Vec::new()))
    }

    /// The free list. A panic while it was locked cannot leave it half changed, so a poisoned lock
    /// is used as it is.
    fn free(&self) -> MutexGuard<'_, Vec<Scratch>> {
        self.0.lock().unwrap_or_else(PoisonError::into_inner)
    }

    /// Runs `f` with `count` scratches, from the list or made new, and gives them back after,
    /// also when `f` panics.
    fn with<R>(&self, count: usize, f: impl FnOnce(&mut [Scratch]) -> R) -> R {
        let taken = {
            let mut free = self.free();
            let from = free.len().saturating_sub(count);
            free.split_off(from)
        };
        let mut taken = Taken {
            pool: self,
            scratches: taken,
        };
        while taken.scratches.len() < count {
            taken.scratches.push(Scratch::new());
        }
        f(&mut taken.scratches)
    }
}

/// Scratches out of a `ScratchPool`, given back when dropped.
struct Taken<'a> {
    pool: &'a ScratchPool,
    scratches: Vec<Scratch>,
}

impl Drop for Taken<'_> {
    fn drop(&mut self) {
        for s in &mut self.scratches {
            s.free_substep_buffers();
        }
        self.pool.free().append(&mut self.scratches);
    }
}

impl Scratch {
    /// Heap bytes this scratch holds now.
    #[cfg(test)]
    fn heap_bytes(&self) -> usize {
        use std::mem::size_of_val;
        let vec = |len: usize, item: usize| len * item;
        vec(self.kind.capacity(), 1)
            + vec(self.walls.capacity(), 1)
            + vec(self.open.capacity(), 1)
            + vec(self.flags.capacity(), 1)
            + vec(self.n_old.capacity(), size_of_val(&0.0f32))
            + vec(self.temperature.capacity(), size_of_val(&0.0f64))
            + vec(self.p.capacity(), size_of_val(&0.0f64))
            + vec(self.rhs.capacity(), size_of_val(&0.0f64))
            + vec(self.potential.capacity(), size_of_val(&0.0f64))
            + vec(self.neighbours.capacity(), size_of_val(&[0u16; 4]))
            + vec(self.conductance.capacity(), size_of_val(&[0.0f64; 4]))
            + vec(self.inv_diagonal.capacity(), size_of_val(&0.0f64))
            + vec(self.tolerance.capacity(), size_of_val(&0.0f64))
            + vec(self.edge.capacity(), size_of_val(&[0.0f32; 2]))
            + vec(self.solve[0].capacity() + self.solve[1].capacity(), 4)
            + vec(self.order.capacity(), 4)
            + vec(self.mix_gases.capacity(), size_of_val(&[0.0f32; GAS_COUNT]))
            + vec(self.mix_energy.capacity(), 4)
            + vec(self.mixed.capacity(), 4)
            + vec(self.join.capacity(), 8)
            + vec(self.group_order.capacity(), 8)
    }
}

/// The `neighbours` slot of a border with no pressure to read: slot TILES of `p`, always 0.
const NO_NEIGHBOUR: u16 = TILES as u16;
const _: () = assert!(TILES < u16::MAX as usize);

/// The neighbour of `index` in direction `dir` (DIRECTIONS order), if it is on the map.
#[inline]
fn neighbour(index: usize, dir: usize) -> Option<usize> {
    let x = index / MAP_SIZE;
    let y = index % MAP_SIZE;
    match dir {
        0 if x + 1 < MAP_SIZE => Some(index + MAP_SIZE),
        1 if x > 0 => Some(index - MAP_SIZE),
        2 if y > 0 => Some(index - 1),
        3 if y + 1 < MAP_SIZE => Some(index + 1),
        _ => None,
    }
}

/// How far a tile's moles may be off and still count as solved.
#[inline]
fn tolerance(n_old: f64) -> f64 {
    FLUX_TOLERANCE + FLUX_TOLERANCE_RELATIVE * n_old
}

/// The conductance of one open border, in moles per unit of pressure: `c`, the border's
/// conductance in moles per mole of difference (FLUX_CONDUCTANCE, or the vent conductance towards
/// space), over the mean of the two sides' held temperatures. The same both ways, and exactly
/// `c / T` when both sides are at T, so the pressure solve is the mole solve at uniform
/// temperature. A border to space passes the tile's own temperature for both sides: its flux is
/// `c` times the tile's moles, as in the mole solve. Every border of the solve with gas on both
/// sides takes its conductance from here; one with an empty side is `c` in pressure.
#[inline]
fn border_conductance(c: f64, t_i: f64, t_j: f64) -> f64 {
    2.0 * c / (t_i + t_j)
}

/// The temperature the gas crossing a border carries in the solve: the one of the side with the
/// higher pressure at the start of the tick (the side it flows from), the hotter one on a tie. The
/// same both ways, so the solve's border conductance is too.
#[inline]
fn upwind_temperature(p_i: f64, t_i: f64, p_j: f64, t_j: f64) -> f64 {
    if p_i > p_j {
        t_i
    } else if p_j > p_i {
        t_j
    } else {
        t_i.max(t_j)
    }
}

/// The temperature a tile with gas is held at for the tick, None when it has none: its own, at
/// least MINIMUM_TEMPERATURE_FOR_PRESSURE (the floor `Tile::pressure` uses, so a tile whose gas
/// has no positive temperature still has a pressure). A temperature that is not a number stays one,
/// for the caller to leave the tile alone.
#[inline]
fn held_temperature(tile: &Tile, moles: f32) -> Option<f32> {
    if moles <= 0.0 {
        return None;
    }
    let temperature = tile.temperature();
    Some(if temperature < MINIMUM_TEMPERATURE_FOR_PRESSURE {
        MINIMUM_TEMPERATURE_FOR_PRESSURE
    } else {
        temperature
    })
}

fn flow_flux<P: LevelTiles, N: LevelTilesMut>(
    prev: &P,
    next: &mut N,
    settings: &AirSettings,
    empty_space: &ChunkSet,
    s: &mut Scratch,
) -> FlowStats {
    let mut stats = FlowStats::default();
    let k = settings.conductance;
    let ks = settings.vent_conductance;

    // 1. What each tile is, its walls, its moles and the temperature it is held at. A tile without
    // gas is held at the mole-weighted temperature of the level's gas (the gas that flows in is
    // most likely at about that), which on a level at one temperature is exactly that one.
    // The level's sums: gas moles times temperature, gas moles, the coldest and hottest gas.
    let mut sums = (0.0f64, 0.0f64, f32::INFINITY, f32::NEG_INFINITY);
    if N::DENSE {
        for i in 0..TILES {
            scan_tile(s, i, prev.get_tile(i), next.get_tile(i).wall, &mut sums);
        }
    } else {
        // In index order (the level's sums depend on it), one chunk's run of each row at a time,
        // so a uniform chunk's tile is not looked up per tile. A run of an empty space chunk is
        // what `scan_tile` makes of space, filled: space adds nothing to the sums.
        #[cfg(test)]
        let mut filled = ChunkSet::default();
        for x in 0..MAP_SIZE {
            for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
                let next_run = next.row_run(x, chunk_y);
                if let (true, RowRun::Same { tile, last }) =
                    (empty_space.contains(chunk_at(x, chunk_y)), next_run)
                {
                    let run = run_at(x, chunk_y);
                    s.kind[run.clone()].fill(SPACE);
                    s.walls[run.clone()].fill(wall_bits(tile.wall));
                    // The tile `RowRun::get` gives `last` for: the map's last row in the last
                    // column of chunks.
                    s.walls[run.start + COPY_CHUNK_SIZE - 2] = wall_bits(last.wall);
                    s.flags[run.clone()].fill(0);
                    s.n_old[run.clone()].fill(0.0);
                    s.temperature[run].fill(0.0);
                    #[cfg(test)]
                    filled.insert(chunk_at(x, chunk_y));
                    continue;
                }
                let prev_run = prev.row_run(x, chunk_y);
                for (dy, i) in run_at(x, chunk_y).enumerate() {
                    scan_tile(s, i, prev_run.get(dy), next_run.get(dy).wall, &mut sums);
                }
            }
        }
        #[cfg(test)]
        EMPTY_SPACE_FILLED.set(filled);
    }
    let (weighted, gas_moles, coldest, hottest) = sums;
    let level_temperature = if coldest == hottest {
        coldest as f64
    } else if gas_moles > 0.0 && (weighted / gas_moles).is_finite() {
        weighted / gas_moles
    } else {
        T20C as f64
    };
    if N::DENSE {
        for i in 0..TILES {
            hold_pressure(s, i, level_temperature);
        }
    } else {
        // What `hold_pressure` gives a space tile: no moles at the level's temperature.
        let space_pressure = 0.0f32 as f64 * level_temperature;
        for x in 0..MAP_SIZE {
            for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
                let run = run_at(x, chunk_y);
                if empty_space.contains(chunk_at(x, chunk_y)) {
                    s.temperature[run.clone()].fill(level_temperature);
                    s.p[run.clone()].fill(space_pressure);
                    s.rhs[run].fill(space_pressure);
                } else {
                    for i in run {
                        hold_pressure(s, i, level_temperature);
                    }
                }
            }
        }
    }
    s.solve[0].clear();
    s.solve[1].clear();

    // 2. Open borders and their conductances, and the cells whose moles would change by more than
    // the tolerance. The solve balances each cell's pressure: what leaves takes the cell's
    // temperature with it, what comes in brings its source's, so a border's conductance for the
    // pressure is its mole conductance times the temperature of the side it flows from
    // (`upwind_temperature`), the same both ways.
    if N::DENSE {
        for i in 0..TILES {
            border_tile(s, i, k, ks);
        }
    } else {
        for x in 0..MAP_SIZE {
            for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
                let run = run_at(x, chunk_y);
                if empty_space.contains(chunk_at(x, chunk_y)) {
                    // What `border_tile` does for space.
                    s.open[run].fill(0);
                } else {
                    for i in run {
                        border_tile(s, i, k, ks);
                    }
                }
            }
        }
    }

    // 3. Red-black SOR on the pressures of the cells that need it. A cell joins once a neighbour's
    // pressure moved by more than the tolerance, so a cell left out would never change by more
    // than that. A long tick is solved in substeps, each from the last one's pressures.
    let substeps = settings.substeps.max(1);
    if substeps > 1 {
        s.potential.resize(TILES, 0.0);
        s.potential.fill(0.0);
    }
    for substep in 0..substeps {
        if substep > 0 {
            for colour in 0..2 {
                for at in 0..s.solve[colour].len() {
                    let i = s.solve[colour][at] as usize;
                    s.rhs[i] = s.p[i];
                }
            }
        }
        let mut converged = s.solve[0].is_empty() && s.solve[1].is_empty();
        let mut substep_passes = 0;
        while !converged {
            if substep_passes >= settings.max_passes {
                stats.solved_tiles = s.solve[0].len() + s.solve[1].len();
                stats.fell_back = true;
                return stats;
            }
            stats.passes += 1;
            substep_passes += 1;
            let mut moved = false;
            for colour in 0..2 {
                let (this, other) = if colour == 0 {
                    let (a, b) = s.solve.split_at_mut(1);
                    (&mut a[0], &mut b[0])
                } else {
                    let (a, b) = s.solve.split_at_mut(1);
                    (&mut b[0], &mut a[0])
                };
                let mut at = 0;
                while at < this.len() {
                    let i = this[at] as usize;
                    at += 1;
                    let nb = s.neighbours[i];
                    let g = &s.conductance[i];
                    let sum = g[0] * s.p[nb[0] as usize]
                        + g[1] * s.p[nb[1] as usize]
                        + g[2] * s.p[nb[2] as usize]
                        + g[3] * s.p[nb[3] as usize];
                    let target = (s.rhs[i] + sum) * s.inv_diagonal[i];
                    let open = s.open[i];
                    let old = s.p[i];
                    let new = (old + FLUX_OMEGA * (target - old)).max(0.0);
                    s.p[i] = new;
                    let tol = s.tolerance[i];
                    if (new - old).abs() > tol {
                        moved = true;
                    }
                    if s.flags[i] & SPREAD == 0 && (new - s.rhs[i]).abs() > tol {
                        s.flags[i] |= SPREAD;
                        for dir in 0..DIRECTIONS.len() {
                            if open & (1 << dir) == 0 {
                                continue;
                            }
                            let j = neighbour(i, dir).unwrap();
                            if s.kind[j] == CELL && s.flags[j] & IN_SOLVE == 0 {
                                s.flags[j] |= IN_SOLVE;
                                other.push(j as u32);
                                moved = true;
                            }
                        }
                    }
                }
            }
            converged = !moved;
        }
        if substeps > 1 {
            for i in 0..TILES {
                s.potential[i] += s.p[i];
            }
        }
    }
    stats.solved_tiles = s.solve[0].len() + s.solve[1].len();

    // 4. Mixing: every open border between two tiles with air swaps the same number of moles each
    // way, a share of the smaller side, so composition and heat spread and total moles stay put.
    // It runs once per substep, so it mixes at the same rate per game second at any tick length:
    // the first from the start-of-tick air in `prev`, each later one from the air the last one
    // left in `next`, summed per cell first so every border reads the same air.
    if substeps > 1 && s.mix_gases.is_empty() {
        s.mix_gases.resize(TILES, [0.0; GAS_COUNT]);
        s.mix_energy.resize(TILES, 0.0);
    }
    for substep in 0..substeps {
        for i in 0..TILES {
            let kind_i = s.kind[i];
            if kind_i != CELL && kind_i != EXPOSED {
                continue;
            }
            for dir in [0usize, 3] {
                if s.open[i] & (1 << dir) == 0 {
                    continue;
                }
                let j = neighbour(i, dir).unwrap();
                let kind_j = s.kind[j];
                if kind_j == SPACE || (kind_i == EXPOSED && kind_j == EXPOSED) {
                    continue;
                }
                if substep == 0 {
                    mix(
                        prev,
                        next,
                        i,
                        j,
                        kind_i == CELL,
                        kind_j == CELL,
                        settings.mixing_share,
                    );
                    continue;
                }
                let Some((delta, energy)) =
                    mix_delta(next.get_tile(i), next.get_tile(j), settings.mixing_share)
                else {
                    continue;
                };
                if kind_i == CELL {
                    s.add_mix(i, &delta, energy, 1.0);
                }
                if kind_j == CELL {
                    s.add_mix(j, &delta, energy, -1.0);
                }
            }
        }
        for at in 0..s.mixed.len() {
            let i = s.mixed[at] as usize;
            s.flags[i] &= !MIXED;
            mark(next, i, MarkSite::MixApply);
            let tile = next.get_tile_mut(i);
            for gas in 0..GAS_COUNT {
                tile.gases.values[gas] += s.mix_gases[i][gas];
            }
            tile.gases.set_dirty();
            tile.thermal_energy += s.mix_energy[i];
            s.mix_gases[i] = [0.0; GAS_COUNT];
            s.mix_energy[i] = 0.0;
        }
        s.mixed.clear();
    }

    // 5. Transfer along the fluxes, from the highest pressure down, recording the moles each border
    // moves for the wind.
    s.start_edges();
    s.order.clear();
    for colour in 0..2 {
        for at in 0..s.solve[colour].len() {
            let i = s.solve[colour][at] as usize;
            if s.flags[i] & LISTED == 0 {
                s.flags[i] |= LISTED;
                s.order.push(i as u32);
            }
            for dir in 0..DIRECTIONS.len() {
                if s.open[i] & (1 << dir) == 0 {
                    continue;
                }
                let j = neighbour(i, dir).unwrap();
                if s.kind[j] != SPACE && s.flags[j] & LISTED == 0 {
                    s.flags[j] |= LISTED;
                    s.order.push(j as u32);
                }
            }
        }
    }
    // The fluxes of the whole tick follow the potential: the pressure itself with one substep, the
    // sum of the substeps' pressures with more. Either way they run from high to low potential
    // only, in pressure: each border's conductance times its potential difference.
    let potential = if substeps > 1 { &s.potential } else { &s.p };
    s.order.sort_unstable_by(|a, b| {
        potential[*b as usize]
            .total_cmp(&potential[*a as usize])
            .then(a.cmp(b))
    });
    for at in 0..s.order.len() {
        let i = s.order[at] as usize;
        let mut flux = [0.0f64; 4];
        let mut out = 0.0f64;
        for dir in 0..DIRECTIONS.len() {
            if s.open[i] & (1 << dir) == 0 {
                continue;
            }
            let j = neighbour(i, dir).unwrap();
            if s.flags[i] & IN_SOLVE == 0 && s.flags[j] & IN_SOLVE == 0 {
                // Neither side was solved: no flux.
                continue;
            }
            // The pressure the solve moves across the border. The moles that carry it are
            // whatever the source holds at its temperature now, so the flux is kept in pressure.
            let g = s.conductance[i][dir];
            flux[dir] = if s.kind[j] == SPACE {
                g * potential[i]
            } else if potential[i] > potential[j] {
                g * (potential[i] - potential[j])
            } else {
                0.0
            };
            out += flux[dir];
        }
        if out <= 0.0 {
            continue;
        }
        if s.kind[i] == EXPOSED {
            // An environment's gas is at its own temperature, held for the tick: moles.
            for value in flux.iter_mut() {
                *value /= s.temperature[i];
            }
            emit_environment(prev, next, i, &flux, &s.kind, &mut s.edge);
        } else {
            // Everything that flows in has arrived, so the tile is at the temperature it keeps.
            // It keeps the solved pressure and passes on the pressure it sends, both at that
            // temperature, so the share it passes on is the pressures' ratio. Gas at another
            // temperature than the solve held the tile at (hot gas filling an empty tile) then
            // moves the pressure the solve balanced, not more.
            let tile = next.get_tile(i);
            let moles = tile.gases.moles();
            let keep = match held_temperature(tile, moles) {
                Some(t) if t.is_finite() => s.p[i],
                _ => 0.0,
            };
            let phi = (out / (keep + out)).clamp(0.0, 1.0);
            pass_on(
                next,
                i,
                moles,
                &flux,
                out,
                phi,
                &s.kind,
                &mut stats,
                &mut s.edge,
            );
        }
    }

    // 6. Wind for BYOND: the moles each border moved in step 5, per game second (`tile_wind`). It
    // has no memory, so where nothing moved it is exactly 0: across walls, in still air, and once
    // a flow stops. Mixing moves the same moles both ways and is not counted.
    // In an empty space chunk only the tiles next to another chunk can get wind: the chunk's last
    // row (+x) and the last tile of each of its row runs (+y), whose border a tile of the next
    // chunk vents across. Every other tile and its +x and +y neighbours are space, so its wind is
    // none, as its tile in `next` holds already (`empty_space_chunks`), also once a write to the
    // chunk's edge has given it its own tiles.
    let (dt, write) = (settings.tick_seconds, writes_wind());
    if N::DENSE {
        for i in 0..TILES {
            let wind = tile_wind(s.edge[i], dt);
            if write && next.get_tile(i).wind != wind {
                mark(next, i, MarkSite::WindDense);
                next.get_tile_mut(i).wind = wind;
            }
        }
    } else {
        for x in 0..MAP_SIZE {
            let chunk_edge = x % COPY_CHUNK_SIZE == COPY_CHUNK_SIZE - 1;
            for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
                let run = run_at(x, chunk_y);
                let first = if !chunk_edge && empty_space.contains(chunk_at(x, chunk_y)) {
                    run.end - 1
                } else {
                    run.start
                };
                for i in first..run.end {
                    let wind = tile_wind(s.edge[i], dt);
                    if write && next.get_tile(i).wind != wind {
                        mark(next, i, MarkSite::WindSparse);
                        next.get_tile_mut(i).wind = wind;
                    }
                }
            }
        }
    }
    for at in 0..s.order.len() {
        let i = s.order[at] as usize;
        s.clear_edges_of(i);
    }
    s.edge_dirty = false;

    stats
}

/// Whether a cell is solved from the start: one Jacobi step would change its pressure by more than
/// its tolerance, or it gives more than that to space. In a room that sinks evenly the step is
/// small everywhere, and a border between two cells left out carries nothing: without the second
/// rule the room stops draining with its hole open.
#[inline(always)]
fn starts_in_solve(step: f64, outflow: f64, tolerance: f64) -> bool {
    step.abs() > tolerance || outflow > tolerance
}

/// Step 2 of `flow_flux` for tile `i`: its open borders, their conductances and, for a cell
/// whose pressure is off by more than its tolerance, its place in the solve.
#[inline(always)]
fn border_tile(s: &mut Scratch, i: usize, k: f64, ks: f64) {
    let kind = s.kind[i];
    if kind != CELL && kind != EXPOSED {
        s.open[i] = 0;
        return;
    }
    let t_i = s.temperature[i];
    let mut coldest = t_i;
    let mut open = 0u8;
    let mut num = 0.0f64;
    let mut den = 1.0f64;
    let mut neighbours = [NO_NEIGHBOUR; 4];
    let mut conductance = [0.0f64; 4];
    let mut outflow = 0.0f64;
    for dir in 0..DIRECTIONS.len() {
        let Some(j) = neighbour(i, dir) else {
            continue;
        };
        let axis_bit = 1u8 << DIRECTION_AXIS[dir];
        let closed = if dir == 0 || dir == 3 {
            s.walls[i] & axis_bit != 0
        } else {
            s.walls[j] & axis_bit != 0
        };
        if closed || s.kind[j] == BLOCKED {
            continue;
        }
        open |= 1 << dir;
        let g = if s.kind[j] == SPACE {
            border_conductance(ks, t_i, t_i) * t_i
        } else {
            neighbours[dir] = j as u16;
            let t_j = s.temperature[j];
            coldest = coldest.min(t_j);
            if s.n_old[i] <= 0.0 || s.n_old[j] <= 0.0 {
                // A side without gas has no temperature of its own: the gas that crosses is
                // the other side's, at its temperature on both sides, so the border is `c`,
                // as in the mole solve, whatever the empty side is held at.
                k
            } else {
                border_conductance(k, t_i, t_j) * upwind_temperature(s.p[i], t_i, s.p[j], t_j)
            }
        };
        conductance[dir] = g;
        den += g;
        num += g * (s.p[j] - s.p[i]);
        if s.kind[j] == SPACE {
            outflow += g * s.p[i];
        }
    }
    s.open[i] = open;
    s.neighbours[i] = neighbours;
    s.conductance[i] = conductance;
    s.inv_diagonal[i] = 1.0 / den;
    // The tolerance in pressure: moles times the coldest temperature they can come at.
    s.tolerance[i] = tolerance(s.n_old[i] as f64) * coldest;
    if kind == CELL && starts_in_solve(num / den, outflow, s.tolerance[i]) {
        s.flags[i] |= IN_SOLVE;
        s.solve[(i / MAP_SIZE + i % MAP_SIZE) % 2].push(i as u32);
    }
}

/// Step 1 of `flow_flux` for tile `i`, once the level's temperature is known: a tile without gas
/// is held at it, and the solve starts from the tile's pressure.
#[inline(always)]
fn hold_pressure(s: &mut Scratch, i: usize, level_temperature: f64) {
    if s.temperature[i] == 0.0 {
        s.temperature[i] = level_temperature;
    }
    s.p[i] = s.n_old[i] as f64 * s.temperature[i];
    s.rhs[i] = s.p[i];
}

/// A tile's `wall` as `Scratch::walls` holds it.
#[inline(always)]
fn wall_bits(wall: [bool; AXES.len()]) -> u8 {
    wall[AXIS_X] as u8 | (wall[AXIS_Y] as u8) << 1
}

/// Step 1 of `flow_flux` for tile `i`: its kind, walls, moles and held temperature into the
/// scratch, and its gas into the level's `sums` (moles times temperature, moles, coldest,
/// hottest).
#[inline(always)]
fn scan_tile(
    s: &mut Scratch,
    i: usize,
    tile: &Tile,
    wall: [bool; AXES.len()],
    sums: &mut (f64, f64, f32, f32),
) {
    s.walls[i] = wall[AXIS_X] as u8 | (wall[AXIS_Y] as u8) << 1;
    s.flags[i] = 0;
    let (kind, moles) = match tile.mode {
        AtmosMode::Space => (SPACE, 0.0),
        AtmosMode::ExposedTo { .. } => (EXPOSED, tile.gases.moles()),
        _ => (CELL, tile.gases.moles()),
    };
    let temperature = if kind == SPACE {
        None
    } else {
        held_temperature(tile, moles)
    };
    if moles.is_finite()
        && moles >= 0.0
        && tile.thermal_energy.is_finite()
        && temperature.is_none_or(|t| t.is_finite())
    {
        s.kind[i] = kind;
        s.n_old[i] = moles;
        // 0 marks a tile without gas until the level's temperature is known.
        s.temperature[i] = temperature.unwrap_or(0.0) as f64;
        if let Some(t) = temperature {
            sums.0 += moles as f64 * t as f64;
            sums.1 += moles as f64;
            sums.2 = sums.2.min(t);
            sums.3 = sums.3.max(t);
        }
    } else {
        // Left alone this tick; sanitize() repairs it after.
        s.kind[i] = BLOCKED;
        s.n_old[i] = 0.0;
        s.temperature[i] = 0.0;
    }
}

/// Step 6 of `flow_flux` for a tile whose +X and +Y borders moved `edge` moles this tick of `dt`
/// game seconds: its wind, in moles per game second.
#[inline(always)]
fn tile_wind(edge: [f32; 2], dt: f32) -> [f32; 2] {
    [edge[0] / dt, edge[1] / dt]
}

/// Adds `moles` crossing from tile `i` towards DIRECTIONS[dir], into tile `j`, to the border's
/// signed record in `edge` (`Scratch::edge`): each tile owns its +X and +Y border, so a move
/// towards -X or -Y is written on `j`'s.
#[inline(always)]
fn record_edge(edge: &mut [[f32; 2]], i: usize, dir: usize, j: usize, moles: f32) {
    match dir {
        0 => edge[i][AXIS_X] += moles,
        1 => edge[j][AXIS_X] -= moles,
        2 => edge[j][AXIS_Y] -= moles,
        _ => edge[i][AXIS_Y] += moles,
    }
}

/// Swaps an equal number of moles between tiles `i` and `j`, from their start-of-tick contents in
/// `prev`; only the sides that are cells take the change.
fn mix<P: LevelTiles, N: LevelTilesMut>(
    prev: &P,
    next: &mut N,
    i: usize,
    j: usize,
    write_i: bool,
    write_j: bool,
    share: f32,
) {
    let Some((delta, energy)) = mix_delta(prev.get_tile(i), prev.get_tile(j), share) else {
        return;
    };
    if write_i {
        mark(next, i, MarkSite::MixFirst);
        let tile = next.get_tile_mut(i);
        for gas in 0..GAS_COUNT {
            tile.gases.values[gas] += delta[gas];
        }
        tile.gases.set_dirty();
        tile.thermal_energy += energy;
    }
    if write_j {
        mark(next, j, MarkSite::MixSecond);
        let tile = next.get_tile_mut(j);
        for gas in 0..GAS_COUNT {
            tile.gases.values[gas] -= delta[gas];
        }
        tile.gases.set_dirty();
        tile.thermal_energy -= energy;
    }
}

/// What one mixing swap of `share` of the smaller side's moles between tiles `a` and `b` changes:
/// the gases and the thermal energy `a` gains and `b` loses; None when nothing would change.
///
/// Heat moves at today's rate (TEMPERATURE_FLOW_RATE), not with the full heat of the gas that
/// crossed: the net heat capacity that changes sides carries the temperature of the side it left,
/// and FLUX_HEAT_MIXING_RATE of the rest of the swapped gases' heat crosses. Each side then stays
/// between the two start temperatures, and one value applied +/- keeps the energy exact.
#[inline]
fn mix_delta(a: &Tile, b: &Tile, share: f32) -> Option<([f32; GAS_COUNT], f32)> {
    let (na, nb) = (a.gases.moles(), b.gases.moles());
    if na <= 0.0 || nb <= 0.0 {
        return None;
    }
    let (ta, tb) = (a.temperature(), b.temperature());
    if a.gases.values == b.gases.values && ta == tb {
        return None;
    }
    let m = share * na.min(nb);
    let (fa, fb) = (m / na, m / nb);
    let (ca, cb) = (fa * a.gases.heat_capacity(), fb * b.gases.heat_capacity());
    let net_from = if cb > ca { tb } else { ta };
    let energy = (1.0 - FLUX_HEAT_MIXING_RATE) * (cb - ca) * net_from
        + FLUX_HEAT_MIXING_RATE * (tb * cb - ta * ca);
    let mut delta = [0.0f32; GAS_COUNT];
    for gas in 0..GAS_COUNT {
        delta[gas] = fb * b.gases.values[gas] - fa * a.gases.values[gas];
    }
    Some((delta, energy))
}

/// A tile with more mixing borders than this gives each a smaller share. No border's share exceeds
/// `1 / MIXING_BORDERS_FULL` (FLUX_MIXING_SHARE_MAX), so all of a tile's borders together, each
/// reading the same air, never move more of a gas than the tile holds. Only a tile open up and down as well as
/// on all four sides has more.
const MIXING_BORDERS_FULL: u8 = 5;

/// Whether two tiles with an open border between them mix: not into space, and not between two
/// environments.
fn mixes(kind_a: u8, kind_b: u8) -> bool {
    kind_a != SPACE && kind_b != SPACE && !(kind_a == EXPOSED && kind_b == EXPOSED)
}

/// The borders a group member's tile `i` mixes through, counted only when it has a vertical one
/// (`vertical[i]` of them); a tile without one has at most four, below `MIXING_BORDERS_FULL`, and
/// counts as 0.
fn mixing_borders(s: &Scratch, vertical: &[u8], i: usize) -> u8 {
    let mut n = vertical[i];
    if n == 0 {
        return 0;
    }
    for dir in 0..DIRECTIONS.len() {
        if s.open[i] & (1 << dir) == 0 {
            continue;
        }
        if let Some(j) = neighbour(i, dir) {
            if mixes(s.kind[i], s.kind[j]) {
                n += 1;
            }
        }
    }
    n
}

/// The share a border mixes with when its ends mix through `n_a` and `n_b` borders.
fn border_share(share: f32, n_a: u8, n_b: u8) -> f32 {
    let n = n_a.max(n_b);
    if n <= MIXING_BORDERS_FULL {
        share
    } else {
        share * MIXING_BORDERS_FULL as f32 / n as f32
    }
}

/// Cell `i` keeps `1 - phi` of what it holds (its own air plus what flowed in) and passes the rest
/// on along its outflows, with the gas's share of the heat. Air into space or an environment is gone.
/// The moles each border moves go into `edge` (`record_edge`). `moles` is the tile's total, which
/// the caller has just read from the same, unchanged tile.
#[allow(clippy::too_many_arguments)]
fn pass_on<N: LevelTilesMut>(
    next: &mut N,
    i: usize,
    moles: f32,
    flux: &[f64; 4],
    out: f64,
    phi: f64,
    kind: &[u8],
    stats: &mut FlowStats,
    edge: &mut [[f32; 2]],
) {
    let moles = moles as f64;
    let (gases, gas_heat_capacity, temperature) = {
        let tile = next.get_tile(i);
        (
            tile.gases.values,
            tile.gases.heat_capacity(),
            tile.temperature(),
        )
    };
    let gas_heat = (temperature * gas_heat_capacity) as f64;
    for dir in 0..DIRECTIONS.len() {
        if flux[dir] <= 0.0 {
            continue;
        }
        let share = phi * flux[dir] / out;
        let j = neighbour(i, dir).unwrap();
        record_edge(edge, i, dir, j, (moles * share) as f32);
        match kind[j] {
            CELL => {
                mark(next, j, MarkSite::PassOnTarget);
                let tile = next.get_tile_mut(j);
                for gas in 0..GAS_COUNT {
                    tile.gases.values[gas] += (gases[gas] as f64 * share) as f32;
                }
                tile.gases.set_dirty();
                tile.thermal_energy += (gas_heat * share) as f32;
            }
            SPACE => {
                for gas in 0..GAS_COUNT {
                    stats.vented[gas] += (gases[gas] as f64 * share) as f32 as f64;
                }
                stats.vented_energy += (gas_heat * share) as f32 as f64;
            }
            _ => {}
        }
    }
    mark(next, i, MarkSite::PassOnSource);
    let tile = next.get_tile_mut(i);
    for gas in 0..GAS_COUNT {
        tile.gases.values[gas] = (gases[gas] as f64 * (1.0 - phi)) as f32;
    }
    tile.gases.set_dirty();
    tile.thermal_energy = (tile.thermal_energy as f64 - gas_heat * phi).max(0.0) as f32;
}

/// Exposed tile `i` is a fixed environment: it sends its own air, at its own temperature, along its
/// outflows and is never depleted. The moles it sends into each cell go into `edge`.
fn emit_environment<P: LevelTiles, N: LevelTilesMut>(
    prev: &P,
    next: &mut N,
    i: usize,
    flux: &[f64; 4],
    kind: &[u8],
    edge: &mut [[f32; 2]],
) {
    let environment = prev.get_tile(i);
    let moles = environment.gases.moles() as f64;
    if moles <= 0.0 {
        return;
    }
    let gas_heat = (environment.temperature() * environment.gases.heat_capacity()) as f64;
    for dir in 0..DIRECTIONS.len() {
        if flux[dir] <= 0.0 {
            continue;
        }
        let j = neighbour(i, dir).unwrap();
        if kind[j] != CELL {
            continue;
        }
        let share = flux[dir] / moles;
        record_edge(edge, i, dir, j, flux[dir] as f32);
        mark(next, j, MarkSite::EmitTarget);
        let tile = next.get_tile_mut(j);
        for gas in 0..GAS_COUNT {
            tile.gases.values[gas] += (environment.gases.values[gas] as f64 * share) as f32;
        }
        tile.gases.set_dirty();
        tile.thermal_energy += (gas_heat * share) as f32;
    }
}

/// A link inside a group of levels solved together: member `upper` lies directly above member
/// `lower` (indices into the group's members).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct GroupLink {
    pub(crate) lower: usize,
    pub(crate) upper: usize,
}

/// `Scratch::open` bits of the two vertical borders, after the four of DIRECTIONS: the tile above
/// (the member the cell's level is `lower` of) and the tile below.
const OPEN_ABOVE: u8 = 1 << 4;
const OPEN_BELOW: u8 = 1 << 5;

/// Moves the air of a group of linked levels for one tick: `prevs` and `nexts` are its members,
/// as `flow` takes one level, `links` which member lies above which, and `parity` each member's
/// place in its chain mod 2. Under the flux model, a tile open up under a tile open down at the
/// same x and y is one more border of one joint solve, with the same conductance, mixing and
/// transfer as a border on a level; `nexts` are dense, and `prevs` too but on the tick a
/// level turns dense. Without such a pair, or under the legacy model, each member runs `flow` on
/// its own, as an unlinked level does. When the joint solve hits its pass cap, every member falls back to legacy
/// for the tick, and nothing crosses between them.
pub(crate) fn flow_group(
    prevs: &[&ZLevel],
    nexts: &mut [&mut ZLevel],
    links: &[GroupLink],
    parity: &[usize],
    settings: &AirSettings,
) -> ByondResult<FlowStats> {
    let joint = settings.model == AirModel::Flux && nexts.iter().all(|next| next.is_dense());
    let pairs = if joint {
        open_pairs(prevs, links)
    } else {
        Vec::new()
    };
    if pairs.iter().all(Vec::is_empty) {
        let mut stats = FlowStats::default();
        for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
            let one = flow(prev, next, settings)?;
            stats.add(&one);
        }
        return Ok(stats);
    }
    // One scratch per member.
    let stats = SCRATCHES.with(prevs.len(), |scratches| {
        // Every `next` is dense (checked above), so none of these is None.
        let mut dense_nexts: Vec<DenseMut> = nexts
            .iter_mut()
            .filter_map(|next| next.dense_mut())
            .collect();
        let dense_prevs: Vec<DenseRef> = prevs.iter().filter_map(|prev| prev.dense()).collect();
        if dense_prevs.len() == prevs.len() {
            let dense_prevs: Vec<&DenseRef> = dense_prevs.iter().collect();
            flow_group_flux(
                &dense_prevs,
                &mut dense_nexts,
                links,
                &pairs,
                parity,
                settings,
                scratches,
            )
        } else {
            flow_group_flux(
                prevs,
                &mut dense_nexts,
                links,
                &pairs,
                parity,
                settings,
                scratches,
            )
        }
    });
    if stats.fell_back {
        FLUX_FALLBACKS.fetch_add(1, Relaxed);
        for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
            simulate::update_wind(prev, next);
            simulate::flow_air(prev, next)?;
        }
    }
    Ok(stats)
}

impl FlowStats {
    /// Adds what another level's flow did.
    fn add(&mut self, other: &FlowStats) {
        self.passes += other.passes;
        self.solved_tiles += other.solved_tiles;
        self.fell_back |= other.fell_back;
        for gas in 0..GAS_COUNT {
            self.vented[gas] += other.vented[gas];
        }
        self.vented_energy += other.vented_energy;
    }
}

/// For each link, the tiles open between its two levels, in index order: the lower tile open up
/// and the upper tile open down. A bit on one side only leaves the pair closed, as a one-sided
/// airtight side does on a level.
fn open_pairs(prevs: &[&ZLevel], links: &[GroupLink]) -> Vec<Vec<u32>> {
    links
        .iter()
        .map(|link| {
            let (lower, upper) = (prevs[link.lower], prevs[link.upper]);
            (0..TILES)
                .filter(|&i| {
                    lower
                        .get_tile(i)
                        .airtight_directions
                        .contains(AirtightDirections::OPEN_UP)
                        && upper
                            .get_tile(i)
                            .airtight_directions
                            .contains(AirtightDirections::OPEN_DOWN)
                })
                .map(|i| i as u32)
                .collect()
        })
        .collect()
}

/// The conductance of each vertical border of a link, in the pair's index order: (index, g).
type Borders = Vec<(u32, f64)>;

/// A member's vertical border on `side` (0 above, 1 below) at tile `i`, whose `open` bits say
/// whether it has one: the member on the other side and the border's conductance.
#[inline]
fn vertical_border(
    borders: &[Borders],
    link_of: &[[Option<usize>; 2]],
    links: &[GroupLink],
    m: usize,
    side: usize,
    i: usize,
    open: u8,
) -> Option<(usize, f64)> {
    if open & [OPEN_ABOVE, OPEN_BELOW][side] == 0 {
        return None;
    }
    let l = link_of[m][side]?;
    let table = &borders[l];
    let at = table.binary_search_by_key(&(i as u32), |b| b.0).ok()?;
    let partner = if side == 0 {
        links[l].upper
    } else {
        links[l].lower
    };
    Some((partner, table[at].1))
}

/// The scratch of member `m` to write, and the others to read.
#[inline]
fn split_member(scratches: &mut [Scratch], m: usize) -> (&mut Scratch, Others<'_>) {
    let (before, rest) = scratches.split_at_mut(m);
    let (this, after) = rest.split_first_mut().unwrap();
    (this, Others { m, before, after })
}

/// Every scratch of a group but one.
struct Others<'a> {
    m: usize,
    before: &'a [Scratch],
    after: &'a [Scratch],
}

impl Others<'_> {
    #[inline]
    fn get(&self, q: usize) -> &Scratch {
        if q < self.m {
            &self.before[q]
        } else {
            &self.after[q - self.m - 1]
        }
    }
}

/// The solve's colour of tile `i` on a member of the given parity: neighbours on a level and the two
/// tiles of a vertical pair have different colours.
#[inline]
fn colour_of(i: usize, parity: usize) -> usize {
    (i / MAP_SIZE + i % MAP_SIZE + parity) % 2
}

/// Steps 1 and 2 of `flow_flux` for one member of a group, on a dense `next`, with the cells sorted
/// into colours by `parity` as well.
fn prepare_member<P: LevelTiles>(
    prev: &P,
    next: &DenseMut,
    settings: &AirSettings,
    s: &mut Scratch,
    parity: usize,
) {
    let k = settings.conductance;
    let ks = settings.vent_conductance;
    let mut sums = (0.0f64, 0.0f64, f32::INFINITY, f32::NEG_INFINITY);
    for i in 0..TILES {
        scan_tile(s, i, prev.get_tile(i), next.get_tile(i).wall, &mut sums);
    }
    let (weighted, gas_moles, coldest, hottest) = sums;
    let level_temperature = if coldest == hottest {
        coldest as f64
    } else if gas_moles > 0.0 && (weighted / gas_moles).is_finite() {
        weighted / gas_moles
    } else {
        T20C as f64
    };
    for i in 0..TILES {
        if s.temperature[i] == 0.0 {
            s.temperature[i] = level_temperature;
        }
        s.p[i] = s.n_old[i] as f64 * s.temperature[i];
        s.rhs[i] = s.p[i];
    }
    s.solve[0].clear();
    s.solve[1].clear();

    for i in 0..TILES {
        let kind = s.kind[i];
        if kind != CELL && kind != EXPOSED {
            s.open[i] = 0;
            continue;
        }
        let t_i = s.temperature[i];
        let mut coldest = t_i;
        let mut open = 0u8;
        let mut num = 0.0f64;
        let mut den = 1.0f64;
        let mut neighbours = [NO_NEIGHBOUR; 4];
        let mut conductance = [0.0f64; 4];
        let mut outflow = 0.0f64;
        for dir in 0..DIRECTIONS.len() {
            let Some(j) = neighbour(i, dir) else {
                continue;
            };
            let axis_bit = 1u8 << DIRECTION_AXIS[dir];
            let closed = if dir == 0 || dir == 3 {
                s.walls[i] & axis_bit != 0
            } else {
                s.walls[j] & axis_bit != 0
            };
            if closed || s.kind[j] == BLOCKED {
                continue;
            }
            open |= 1 << dir;
            let g = if s.kind[j] == SPACE {
                border_conductance(ks, t_i, t_i) * t_i
            } else {
                neighbours[dir] = j as u16;
                let t_j = s.temperature[j];
                coldest = coldest.min(t_j);
                if s.n_old[i] <= 0.0 || s.n_old[j] <= 0.0 {
                    k
                } else {
                    border_conductance(k, t_i, t_j) * upwind_temperature(s.p[i], t_i, s.p[j], t_j)
                }
            };
            conductance[dir] = g;
            den += g;
            num += g * (s.p[j] - s.p[i]);
            if s.kind[j] == SPACE {
                outflow += g * s.p[i];
            }
        }
        s.open[i] = open;
        s.neighbours[i] = neighbours;
        s.conductance[i] = conductance;
        s.inv_diagonal[i] = 1.0 / den;
        s.tolerance[i] = tolerance(s.n_old[i] as f64) * coldest;
        if kind == CELL && starts_in_solve(num / den, outflow, s.tolerance[i]) {
            s.flags[i] |= IN_SOLVE;
            s.solve[colour_of(i, parity)].push(i as u32);
        }
    }
}

/// The conductance of the vertical border between tile `i` of scratches `a` and `b`, None when
/// it carries nothing: a side is blocked, or neither side is a cell (two environments, an
/// environment and space, or space on both sides). Borders on a level are taken the same way.
#[inline]
fn vertical_conductance(a: &Scratch, b: &Scratch, i: usize, settings: &AirSettings) -> Option<f64> {
    let (ka, kb) = (a.kind[i], b.kind[i]);
    if ka == BLOCKED || kb == BLOCKED || (ka != CELL && kb != CELL) {
        return None;
    }
    let (ta, tb) = (a.temperature[i], b.temperature[i]);
    Some(if ka == SPACE {
        border_conductance(settings.vent_conductance, tb, tb) * tb
    } else if kb == SPACE {
        border_conductance(settings.vent_conductance, ta, ta) * ta
    } else if a.n_old[i] <= 0.0 || b.n_old[i] <= 0.0 {
        settings.conductance
    } else {
        border_conductance(settings.conductance, ta, tb)
            * upwind_temperature(a.p[i], ta, b.p[i], tb)
    })
}

/// `flow_flux` for a group of levels with dense `nexts`, with the vertical borders of `pairs` (one list per
/// link) in the solve, the mixing and the transfer. Each step runs as in `flow_flux`; where they
/// differ, the comments say how.
fn flow_group_flux<P: LevelTiles>(
    prevs: &[&P],
    nexts: &mut [DenseMut],
    links: &[GroupLink],
    pairs: &[Vec<u32>],
    parity: &[usize],
    settings: &AirSettings,
    ss: &mut [Scratch],
) -> FlowStats {
    let mut stats = FlowStats::default();
    let members = prevs.len();

    // 1 and 2 on each member's own borders.
    for m in 0..members {
        prepare_member(prevs[m], &nexts[m], settings, &mut ss[m], parity[m]);
        ss[m].join.clear();
    }

    // 2, vertical borders: the link each member is the lower (slot 0) and upper (slot 1) level
    // of, and each open border's conductance, the same from both sides.
    let mut link_of = vec![[None; 2]; members];
    let mut borders: Vec<Borders> = Vec::with_capacity(links.len());
    for (l, link) in links.iter().enumerate() {
        link_of[link.lower][0] = Some(l);
        link_of[link.upper][1] = Some(l);
        let (a, b) = (&ss[link.lower], &ss[link.upper]);
        borders.push(
            pairs[l]
                .iter()
                .filter_map(|&i| vertical_conductance(a, b, i as usize, settings).map(|g| (i, g)))
                .collect(),
        );
    }
    for (l, link) in links.iter().enumerate() {
        for (m, bit) in [(link.lower, OPEN_ABOVE), (link.upper, OPEN_BELOW)] {
            let s = &mut ss[m];
            for &(i, g) in &borders[l] {
                let i = i as usize;
                if s.kind[i] == CELL || s.kind[i] == EXPOSED {
                    s.open[i] |= bit;
                    s.inv_diagonal[i] = 1.0 / (1.0 / s.inv_diagonal[i] + g);
                }
            }
        }
    }
    // The cells with a vertical border: their tolerance and whether they start in the solve, as
    // step 2 decides them, with the vertical borders counted.
    for (l, link) in links.iter().enumerate() {
        for m in [link.lower, link.upper] {
            for at in 0..borders[l].len() {
                let i = borders[l][at].0 as usize;
                let (s, others) = split_member(ss, m);
                if s.kind[i] != CELL && s.kind[i] != EXPOSED {
                    continue;
                }
                let mut coldest = s.temperature[i];
                let mut num = 0.0f64;
                let mut outflow = 0.0f64;
                for dir in 0..DIRECTIONS.len() {
                    let g = s.conductance[i][dir];
                    num += g * (s.p[s.neighbours[i][dir] as usize] - s.p[i]);
                    if s.neighbours[i][dir] != NO_NEIGHBOUR {
                        coldest = coldest.min(s.temperature[s.neighbours[i][dir] as usize]);
                    }
                }
                for side in 0..2 {
                    if let Some((q, g)) =
                        vertical_border(&borders, &link_of, links, m, side, i, s.open[i])
                    {
                        let other = others.get(q);
                        num += g * (other.p[i] - s.p[i]);
                        if other.kind[i] == SPACE {
                            outflow += g * s.p[i];
                        } else {
                            coldest = coldest.min(other.temperature[i]);
                        }
                    }
                }
                s.tolerance[i] = tolerance(s.n_old[i] as f64) * coldest;
                if s.kind[i] == CELL
                    && s.flags[i] & IN_SOLVE == 0
                    && starts_in_solve(num * s.inv_diagonal[i], outflow, s.tolerance[i])
                {
                    s.flags[i] |= IN_SOLVE;
                    s.solve[colour_of(i, parity[m])].push(i as u32);
                }
            }
        }
    }

    // 3. Red-black SOR over every member: each colour on every member, then the other colour.
    // A cell's vertical partner is read from the other member's pressures as they stand, and a
    // partner the cell pulls into the solve joins after the colour, in its own colour list.
    let substeps = settings.substeps.max(1);
    for s in ss.iter_mut() {
        if substeps > 1 {
            s.potential.resize(TILES, 0.0);
            s.potential.fill(0.0);
        }
    }
    for substep in 0..substeps {
        if substep > 0 {
            for s in ss.iter_mut() {
                for colour in 0..2 {
                    for at in 0..s.solve[colour].len() {
                        let i = s.solve[colour][at] as usize;
                        s.rhs[i] = s.p[i];
                    }
                }
            }
        }
        let mut converged = ss
            .iter()
            .all(|s| s.solve[0].is_empty() && s.solve[1].is_empty());
        let mut substep_passes = 0;
        while !converged {
            if substep_passes >= settings.max_passes {
                stats.solved_tiles = ss.iter().map(|s| s.solve[0].len() + s.solve[1].len()).sum();
                stats.fell_back = true;
                return stats;
            }
            stats.passes += 1;
            substep_passes += 1;
            let mut moved = false;
            for colour in 0..2 {
                for m in 0..members {
                    let (s, others) = split_member(ss, m);
                    let (this, other) = if colour == 0 {
                        let (a, b) = s.solve.split_at_mut(1);
                        (&mut a[0], &mut b[0])
                    } else {
                        let (a, b) = s.solve.split_at_mut(1);
                        (&mut b[0], &mut a[0])
                    };
                    let mut at = 0;
                    while at < this.len() {
                        let i = this[at] as usize;
                        at += 1;
                        let nb = s.neighbours[i];
                        let g = &s.conductance[i];
                        let mut sum = g[0] * s.p[nb[0] as usize]
                            + g[1] * s.p[nb[1] as usize]
                            + g[2] * s.p[nb[2] as usize]
                            + g[3] * s.p[nb[3] as usize];
                        let open = s.open[i];
                        if open & (OPEN_ABOVE | OPEN_BELOW) != 0 {
                            for side in 0..2 {
                                if let Some((q, g)) =
                                    vertical_border(&borders, &link_of, links, m, side, i, open)
                                {
                                    sum += g * others.get(q).p[i];
                                }
                            }
                        }
                        let target = (s.rhs[i] + sum) * s.inv_diagonal[i];
                        let old = s.p[i];
                        let new = (old + FLUX_OMEGA * (target - old)).max(0.0);
                        s.p[i] = new;
                        let tol = s.tolerance[i];
                        if (new - old).abs() > tol {
                            moved = true;
                        }
                        if s.flags[i] & SPREAD == 0 && (new - s.rhs[i]).abs() > tol {
                            s.flags[i] |= SPREAD;
                            for dir in 0..DIRECTIONS.len() {
                                if open & (1 << dir) == 0 {
                                    continue;
                                }
                                let j = neighbour(i, dir).unwrap();
                                if s.kind[j] == CELL && s.flags[j] & IN_SOLVE == 0 {
                                    s.flags[j] |= IN_SOLVE;
                                    other.push(j as u32);
                                    moved = true;
                                }
                            }
                            for side in 0..2 {
                                if let Some((q, _)) =
                                    vertical_border(&borders, &link_of, links, m, side, i, open)
                                {
                                    let partner = others.get(q);
                                    if partner.kind[i] == CELL && partner.flags[i] & IN_SOLVE == 0 {
                                        s.join.push((q as u32, i as u32));
                                        moved = true;
                                    }
                                }
                            }
                        }
                    }
                }
                for m in 0..members {
                    let join = std::mem::take(&mut ss[m].join);
                    for &(q, i) in &join {
                        let (q, i) = (q as usize, i as usize);
                        let partner = &mut ss[q];
                        if partner.flags[i] & IN_SOLVE == 0 {
                            partner.flags[i] |= IN_SOLVE;
                            partner.solve[colour_of(i, parity[q])].push(i as u32);
                        }
                    }
                    ss[m].join = join;
                    ss[m].join.clear();
                }
            }
            converged = !moved;
        }
        if substeps > 1 {
            for s in ss.iter_mut() {
                for i in 0..TILES {
                    s.potential[i] += s.p[i];
                }
            }
        }
    }
    stats.solved_tiles = ss.iter().map(|s| s.solve[0].len() + s.solve[1].len()).sum();

    // 4. Mixing, per substep: each member's own borders, then each vertical pair once, from its
    // lower tile; a later substep's changes of every member are summed before any is applied.
    for s in ss.iter_mut() {
        if substeps > 1 && s.mix_gases.is_empty() {
            s.mix_gases.resize(TILES, [0.0; GAS_COUNT]);
            s.mix_energy.resize(TILES, 0.0);
        }
    }
    // Each member's mixing pairs up and down per tile, for `border_share`.
    let mut vertical_borders: Vec<Vec<u8>> = (0..members).map(|_| vec![0u8; TILES]).collect();
    for (l, link) in links.iter().enumerate() {
        for &(i, _) in &borders[l] {
            let i = i as usize;
            if mixes(ss[link.lower].kind[i], ss[link.upper].kind[i]) {
                vertical_borders[link.lower][i] += 1;
                vertical_borders[link.upper][i] += 1;
            }
        }
    }
    for substep in 0..substeps {
        for m in 0..members {
            let (prev, next, s) = (prevs[m], &mut nexts[m], &mut ss[m]);
            for i in 0..TILES {
                let kind_i = s.kind[i];
                if kind_i != CELL && kind_i != EXPOSED {
                    continue;
                }
                for dir in [0usize, 3] {
                    if s.open[i] & (1 << dir) == 0 {
                        continue;
                    }
                    let j = neighbour(i, dir).unwrap();
                    let kind_j = s.kind[j];
                    if kind_j == SPACE || (kind_i == EXPOSED && kind_j == EXPOSED) {
                        continue;
                    }
                    let vertical = &vertical_borders[m];
                    let share = border_share(
                        settings.mixing_share,
                        mixing_borders(s, vertical, i),
                        mixing_borders(s, vertical, j),
                    );
                    if substep == 0 {
                        mix(prev, next, i, j, kind_i == CELL, kind_j == CELL, share);
                        continue;
                    }
                    let Some((delta, energy)) =
                        mix_delta(next.get_tile(i), next.get_tile(j), share)
                    else {
                        continue;
                    };
                    if kind_i == CELL {
                        s.add_mix(i, &delta, energy, 1.0);
                    }
                    if kind_j == CELL {
                        s.add_mix(j, &delta, energy, -1.0);
                    }
                }
            }
        }
        for (l, link) in links.iter().enumerate() {
            let (a, b) = (link.lower, link.upper);
            for &(i, _) in &borders[l] {
                let i = i as usize;
                let (kind_a, kind_b) = (ss[a].kind[i], ss[b].kind[i]);
                if kind_a == SPACE || kind_b == SPACE || (kind_a == EXPOSED && kind_b == EXPOSED) {
                    continue;
                }
                let share = border_share(
                    settings.mixing_share,
                    mixing_borders(&ss[a], &vertical_borders[a], i),
                    mixing_borders(&ss[b], &vertical_borders[b], i),
                );
                let found = if substep == 0 {
                    mix_delta(prevs[a].get_tile(i), prevs[b].get_tile(i), share)
                } else {
                    mix_delta(nexts[a].get_tile(i), nexts[b].get_tile(i), share)
                };
                let Some((delta, energy)) = found else {
                    continue;
                };
                for (m, kind, sign) in [(a, kind_a, 1.0f32), (b, kind_b, -1.0f32)] {
                    if kind != CELL {
                        continue;
                    }
                    if substep == 0 {
                        mark(&mut nexts[m], i, MarkSite::GroupVerticalMix);
                        let tile = nexts[m].get_tile_mut(i);
                        for gas in 0..GAS_COUNT {
                            tile.gases.values[gas] += sign * delta[gas];
                        }
                        tile.gases.set_dirty();
                        tile.thermal_energy += sign * energy;
                    } else {
                        ss[m].add_mix(i, &delta, energy, sign);
                    }
                }
            }
        }
        for m in 0..members {
            let (next, s) = (&mut nexts[m], &mut ss[m]);
            for at in 0..s.mixed.len() {
                let i = s.mixed[at] as usize;
                s.flags[i] &= !MIXED;
                mark(next, i, MarkSite::GroupMixApply);
                let tile = next.get_tile_mut(i);
                for gas in 0..GAS_COUNT {
                    tile.gases.values[gas] += s.mix_gases[i][gas];
                }
                tile.gases.set_dirty();
                tile.thermal_energy += s.mix_energy[i];
                s.mix_gases[i] = [0.0; GAS_COUNT];
                s.mix_energy[i] = 0.0;
            }
            s.mixed.clear();
        }
    }

    // 5. Transfer, from the highest potential down over every member's tiles: (member, index)
    // packed as member << 32 | index. Each member's horizontal borders record the moles they move
    // for its wind, as on a level.
    for s in ss.iter_mut() {
        s.start_edges();
    }
    let mut order = std::mem::take(&mut ss[0].group_order);
    order.clear();
    let pack = |m: usize, i: usize| ((m as u64) << 32) | i as u64;
    for m in 0..members {
        for colour in 0..2 {
            for at in 0..ss[m].solve[colour].len() {
                let i = ss[m].solve[colour][at] as usize;
                if ss[m].flags[i] & LISTED == 0 {
                    ss[m].flags[i] |= LISTED;
                    order.push(pack(m, i));
                }
                for dir in 0..DIRECTIONS.len() {
                    if ss[m].open[i] & (1 << dir) == 0 {
                        continue;
                    }
                    let j = neighbour(i, dir).unwrap();
                    if ss[m].kind[j] != SPACE && ss[m].flags[j] & LISTED == 0 {
                        ss[m].flags[j] |= LISTED;
                        order.push(pack(m, j));
                    }
                }
                for side in 0..2 {
                    if let Some((q, _)) =
                        vertical_border(&borders, &link_of, links, m, side, i, ss[m].open[i])
                    {
                        if ss[q].kind[i] != SPACE && ss[q].flags[i] & LISTED == 0 {
                            ss[q].flags[i] |= LISTED;
                            order.push(pack(q, i));
                        }
                    }
                }
            }
        }
    }
    let potential = |ss: &[Scratch], m: usize, i: usize| {
        if substeps > 1 {
            ss[m].potential[i]
        } else {
            ss[m].p[i]
        }
    };
    let unpack = |key: u64| ((key >> 32) as usize, (key & 0xffff_ffff) as usize);
    order.sort_unstable_by(|a, b| {
        let ((ma, ia), (mb, ib)) = (unpack(*a), unpack(*b));
        potential(ss, mb, ib)
            .total_cmp(&potential(ss, ma, ia))
            .then(a.cmp(b))
    });
    for &key in &order {
        let (m, i) = unpack(key);
        let s = &ss[m];
        let mut flux = [0.0f64; 6];
        // Where each border leads: (member, index, kind).
        let mut targets = [(m, i, BLOCKED); 6];
        let mut out = 0.0f64;
        let p_i = potential(ss, m, i);
        for dir in 0..DIRECTIONS.len() {
            if s.open[i] & (1 << dir) == 0 {
                continue;
            }
            let j = neighbour(i, dir).unwrap();
            targets[dir] = (m, j, s.kind[j]);
            if s.flags[i] & IN_SOLVE == 0 && s.flags[j] & IN_SOLVE == 0 {
                continue;
            }
            let g = s.conductance[i][dir];
            flux[dir] = if s.kind[j] == SPACE {
                g * p_i
            } else if p_i > potential(ss, m, j) {
                g * (p_i - potential(ss, m, j))
            } else {
                0.0
            };
            out += flux[dir];
        }
        for side in 0..2 {
            let Some((q, g)) = vertical_border(&borders, &link_of, links, m, side, i, s.open[i])
            else {
                continue;
            };
            let partner = &ss[q];
            let slot = DIRECTIONS.len() + side;
            targets[slot] = (q, i, partner.kind[i]);
            if s.flags[i] & IN_SOLVE == 0 && partner.flags[i] & IN_SOLVE == 0 {
                continue;
            }
            flux[slot] = if partner.kind[i] == SPACE {
                g * p_i
            } else if p_i > potential(ss, q, i) {
                g * (p_i - potential(ss, q, i))
            } else {
                0.0
            };
            out += flux[slot];
        }
        if out <= 0.0 {
            continue;
        }
        if s.kind[i] == EXPOSED {
            for value in flux.iter_mut() {
                *value /= s.temperature[i];
            }
            emit_environment_group(prevs[m], nexts, i, &flux, &targets, &mut ss[m].edge);
        } else {
            let tile = nexts[m].get_tile(i);
            let moles = tile.gases.moles();
            let keep = match held_temperature(tile, moles) {
                Some(t) if t.is_finite() => s.p[i],
                _ => 0.0,
            };
            let phi = (out / (keep + out)).clamp(0.0, 1.0);
            pass_on_group(
                nexts,
                m,
                i,
                moles,
                &flux,
                out,
                phi,
                &targets,
                &mut stats,
                &mut ss[m].edge,
            );
        }
    }

    // 6. Wind for BYOND on each member, as `flow_flux` on a dense level. Only the horizontal
    // borders have a wind: a tile that drains through a vertical border only (a hole in the
    // floor) has none, and the tiles flowing towards it show the wind.
    let (dt, write) = (settings.tick_seconds, writes_wind());
    for m in 0..members {
        let (next, s) = (&mut nexts[m], &ss[m]);
        for i in 0..TILES {
            let wind = tile_wind(s.edge[i], dt);
            if write && next.get_tile(i).wind != wind {
                mark(next, i, MarkSite::GroupWind);
                next.get_tile_mut(i).wind = wind;
            }
        }
    }
    for &key in &order {
        let (m, i) = unpack(key);
        ss[m].clear_edges_of(i);
    }
    for s in ss.iter_mut() {
        s.edge_dirty = false;
    }
    ss[0].group_order = order;

    stats
}

/// `pass_on` for a member of a group: tile `i` of member `m` keeps `1 - phi` of what it holds and
/// passes the rest along its outflows, which lead to `targets` (member, index, kind) in the slots
/// of `flux`, its four sides and then the tiles above and below. The moles each of its four sides
/// moves go into `edge`, member `m`'s `Scratch::edge`. `moles` is the tile's total, which the
/// caller has just read from the same, unchanged tile.
#[allow(clippy::too_many_arguments)]
fn pass_on_group(
    nexts: &mut [DenseMut],
    m: usize,
    i: usize,
    moles: f32,
    flux: &[f64; 6],
    out: f64,
    phi: f64,
    targets: &[(usize, usize, u8); 6],
    stats: &mut FlowStats,
    edge: &mut [[f32; 2]],
) {
    let moles = moles as f64;
    let (gases, gas_heat_capacity, temperature) = {
        let tile = nexts[m].get_tile(i);
        (
            tile.gases.values,
            tile.gases.heat_capacity(),
            tile.temperature(),
        )
    };
    let gas_heat = (temperature * gas_heat_capacity) as f64;
    for slot in 0..flux.len() {
        if flux[slot] <= 0.0 {
            continue;
        }
        let share = phi * flux[slot] / out;
        let (q, j, kind) = targets[slot];
        if slot < DIRECTIONS.len() {
            record_edge(edge, i, slot, j, (moles * share) as f32);
        }
        match kind {
            CELL => {
                mark(&mut nexts[q], j, MarkSite::GroupPassOnTarget);
                let tile = nexts[q].get_tile_mut(j);
                for gas in 0..GAS_COUNT {
                    tile.gases.values[gas] += (gases[gas] as f64 * share) as f32;
                }
                tile.gases.set_dirty();
                tile.thermal_energy += (gas_heat * share) as f32;
            }
            SPACE => {
                for gas in 0..GAS_COUNT {
                    stats.vented[gas] += (gases[gas] as f64 * share) as f32 as f64;
                }
                stats.vented_energy += (gas_heat * share) as f32 as f64;
            }
            _ => {}
        }
    }
    mark(&mut nexts[m], i, MarkSite::GroupPassOnSource);
    let tile = nexts[m].get_tile_mut(i);
    for gas in 0..GAS_COUNT {
        tile.gases.values[gas] = (gases[gas] as f64 * (1.0 - phi)) as f32;
    }
    tile.gases.set_dirty();
    tile.thermal_energy = (tile.thermal_energy as f64 - gas_heat * phi).max(0.0) as f32;
}

/// `emit_environment` for a member of a group: exposed tile `i` of `prev` sends its own air along
/// its outflows to the cells among `targets`, and the moles it sends through its four sides into
/// `edge`, its member's `Scratch::edge`.
fn emit_environment_group<P: LevelTiles>(
    prev: &P,
    nexts: &mut [DenseMut],
    i: usize,
    flux: &[f64; 6],
    targets: &[(usize, usize, u8); 6],
    edge: &mut [[f32; 2]],
) {
    let environment = prev.get_tile(i);
    let moles = environment.gases.moles() as f64;
    if moles <= 0.0 {
        return;
    }
    let gas_heat = (environment.temperature() * environment.gases.heat_capacity()) as f64;
    for slot in 0..flux.len() {
        if flux[slot] <= 0.0 {
            continue;
        }
        let (q, j, kind) = targets[slot];
        if kind != CELL {
            continue;
        }
        let share = flux[slot] / moles;
        if slot < DIRECTIONS.len() {
            record_edge(edge, i, slot, j, flux[slot] as f32);
        }
        mark(&mut nexts[q], j, MarkSite::GroupEmitTarget);
        let tile = nexts[q].get_tile_mut(j);
        for gas in 0..GAS_COUNT {
            tile.gases.values[gas] += (environment.gases.values[gas] as f64 * share) as f32;
        }
        tile.gases.set_dirty();
        tile.thermal_energy += (gas_heat * share) as f32;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::milla::api::{internal_get_air_model, internal_set_air_model};
    use crate::milla::tick::tick_z_level;
    use scc::Bag;
    use std::panic::AssertUnwindSafe;
    use std::sync::Barrier;
    use std::time::Instant;

    const FAST: AirScales = AirScales::FASTEST_BREACH;
    /// The vent speed the tests below were written at.
    const SLOW: AirScales = AirScales::DEFAULT;

    fn air() -> Tile {
        let mut tile = Tile::new();
        tile.mode = AtmosMode::Sealed;
        tile.gases.set_o2(21.83);
        tile.gases.set_n2(82.12);
        tile.thermal_energy = T20C * tile.heat_capacity();
        tile
    }

    fn vacuum() -> Tile {
        let mut tile = Tile::new();
        tile.mode = AtmosMode::Sealed;
        tile
    }

    fn wall() -> Tile {
        let mut tile = vacuum();
        tile.airtight_directions = AirtightDirections::NORTH
            | AirtightDirections::EAST
            | AirtightDirections::SOUTH
            | AirtightDirections::WEST;
        tile
    }

    fn gas_tile(mode: AtmosMode, gases: &[(usize, f32)], temperature: f32) -> Tile {
        let mut tile = Tile::new();
        tile.mode = mode;
        for &(gas, moles) in gases {
            tile.gases.values[gas] = moles;
        }
        tile.gases.set_dirty();
        tile.thermal_energy = temperature * tile.heat_capacity();
        tile
    }

    fn index(x: i32, y: i32) -> usize {
        ZLevel::maybe_get_index(x, y).unwrap()
    }

    /// One Z level, all space except what a test puts on it.
    struct Map {
        buffers: Buffers,
        settings: AirSettings,
        /// The room tiles, for the vent metric.
        cells: Vec<(i32, i32)>,
    }

    impl Map {
        fn new(settings: AirSettings) -> Self {
            let buffers = Buffers::new();
            buffers.init_to(0);
            Map {
                buffers,
                settings,
                cells: Vec::new(),
            }
        }

        fn set(&self, x: i32, y: i32, tile: &Tile) {
            let active = self.buffers.get_active().read().unwrap();
            let mut level = active.0[0].write().unwrap();
            level.get_tile_mut(index(x, y)).copy_from(tile);
        }

        fn get(&self, x: i32, y: i32) -> Tile {
            let active = self.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            level.get_tile(index(x, y)).clone()
        }

        /// Interior [x0, x0 + w) x [y0, y0 + h) filled with `fill`, a ring of walls around it.
        fn room(&mut self, x0: i32, y0: i32, w: i32, h: i32, fill: &Tile) {
            for x in x0 - 1..=x0 + w {
                for y in y0 - 1..=y0 + h {
                    if x >= x0 && x < x0 + w && y >= y0 && y < y0 + h {
                        self.set(x, y, fill);
                        self.cells.push((x, y));
                    } else {
                        self.set(x, y, &wall());
                    }
                }
            }
        }

        fn set_frozen(&self, frozen: bool) {
            let active = self.buffers.get_active().read().unwrap();
            active.0[0].write().unwrap().set_frozen(frozen);
        }

        /// One full tick, as MILLA runs it.
        fn tick(&self) -> Vec<InterestingTile> {
            let interesting: Bag<InterestingTile> = Bag::default();
            {
                let prev = self.buffers.get_active().read().unwrap();
                let next = self.buffers.get_inactive().read().unwrap();
                tick_z_level(
                    &self.buffers,
                    &prev.0[0],
                    &next.0[0],
                    0,
                    &interesting,
                    &self.settings,
                )
                .unwrap();
            }
            self.buffers.flip();
            interesting.into_iter().collect()
        }

        /// One full tick with the flow phase timed; returns its milliseconds and what it did.
        fn tick_timed(&self) -> (f64, FlowStats) {
            let interesting: Bag<InterestingTile> = Bag::default();
            let (ms, stats);
            {
                let prev_m = self.buffers.get_active().read().unwrap();
                let next_m = self.buffers.get_inactive().read().unwrap();
                let prev = prev_m.0[0].read().unwrap();
                let mut next = next_m.0[0].write().unwrap();
                next.copy_from(&prev);
                if !next.walls_valid() {
                    simulate::find_walls(&mut next);
                }
                let start = Instant::now();
                stats = flow(&prev, &mut next, &self.settings).unwrap();
                ms = start.elapsed().as_secs_f64() * 1000.0;
                let envs: Box<[Tile]> = Vec::new().into_boxed_slice();
                let all_space = simulate::post_process(
                    &prev,
                    &mut next,
                    &envs,
                    &interesting,
                    0,
                    self.settings.reaction_scale,
                    self.settings.model,
                )
                .unwrap();
                next.active_pressure_chunks.clear();
                next.mark_ticked(all_space);
            }
            self.buffers.flip();
            (ms, stats)
        }

        /// Only the flow phase: no tile modes, reactions or sanitizing after it.
        fn flow(&self) -> FlowStats {
            let stats;
            {
                let prev_m = self.buffers.get_active().read().unwrap();
                let next_m = self.buffers.get_inactive().read().unwrap();
                let prev = prev_m.0[0].read().unwrap();
                let mut next = next_m.0[0].write().unwrap();
                next.copy_from(&prev);
                simulate::find_walls(&mut next);
                stats = flow(&prev, &mut next, &self.settings).unwrap();
                next.mark_ticked(false);
            }
            self.buffers.flip();
            stats
        }

        /// Moles of each gas and the thermal energy on every tile that is not space; panics on a
        /// negative or non-finite value.
        fn totals(&self) -> ([f64; GAS_COUNT], f64) {
            let active = self.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            let mut gases = [0.0f64; GAS_COUNT];
            let mut energy = 0.0f64;
            for i in 0..MAP_SIZE * MAP_SIZE {
                let tile = level.get_tile(i);
                if tile.mode == AtmosMode::Space {
                    continue;
                }
                for gas in 0..GAS_COUNT {
                    let v = tile.gases.values[gas];
                    assert!(v.is_finite() && v >= 0.0, "gas {gas} = {v} at {i}");
                    gases[gas] += v as f64;
                }
                assert!(tile.thermal_energy.is_finite() && tile.thermal_energy >= 0.0);
                energy += tile.thermal_energy as f64;
            }
            (gases, energy)
        }

        fn moles_of(&self, cells: &[(i32, i32)]) -> Vec<f32> {
            let active = self.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            cells
                .iter()
                .map(|c| level.get_tile(index(c.0, c.1)).gases.moles())
                .collect()
        }

        fn pressures(&self) -> Vec<f32> {
            let active = self.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            self.cells
                .iter()
                .map(|c| level.get_tile(index(c.0, c.1)).pressure())
                .collect()
        }
    }

    fn assert_close(a: f64, b: f64, scale: f64, what: &str) {
        assert!(
            (a - b).abs() <= 1e-4 * scale.max(1.0),
            "{what}: {a} != {b} (scale {scale})"
        );
    }

    /// A room venting into space through a 1-tile hole in the middle of its east wall, as in the
    /// research prototype. "dept" is room10 with a second 10x10 room west of it behind an open door
    /// tile; the second room's cells come first in `cells`.
    fn vent_map(scenario: &str, settings: AirSettings) -> (Map, (i32, i32)) {
        let mut map = Map::new(settings);
        let (w, h) = match scenario {
            "room10" => (10, 10),
            "hall30" => (30, 30),
            "hall36" => (36, 36),
            "corr100" => (100, 1),
            "dept" => (10, 10),
            _ => unreachable!(),
        };
        if scenario == "dept" {
            map.room(89, 100, w, h, &air());
        }
        map.room(100, 100, w, h, &air());
        if scenario == "dept" {
            map.set(99, 104, &air());
        }
        let hole = (100 + w, 100 + (h / 2 - 1).max(0));
        map.set(hole.0, hole.1, &Tile::new());
        (map, hole)
    }

    /// The propagation metric of the research runs: ticks until the room's mean pressure is at
    /// 50 / 10 / 1 % (0 = not within `limit`), how far from the hole a 1 % pressure drop has
    /// arrived after 1 / 2 / 4 / 8 ticks, the tick it arrives at the farthest tile, and the mean
    /// milliseconds of the flow phase per tick.
    #[derive(Debug)]
    struct Vent {
        t: [usize; 3],
        front: [i32; 4],
        far: usize,
        ticks: usize,
        flow_ms: f64,
    }

    fn vent(scenario: &str, settings: AirSettings, limit: usize) -> Vent {
        let (map, hole) = vent_map(scenario, settings);
        let p0 = map.pressures();
        let mean0: f32 = p0.iter().sum::<f32>() / p0.len() as f32;
        let dist: Vec<i32> = map
            .cells
            .iter()
            .map(|c| (c.0 - hole.0).abs() + (c.1 - hole.1).abs())
            .collect();
        let max_dist = *dist.iter().max().unwrap();
        let mut arrival = vec![0usize; p0.len()];
        let mut result = Vent {
            t: [0; 3],
            front: [0; 4],
            far: 0,
            ticks: 0,
            flow_ms: 0.0,
        };
        for tick in 1..=limit {
            result.flow_ms += map.tick_timed().0;
            result.ticks = tick;
            let p = map.pressures();
            for i in 0..p.len() {
                if arrival[i] == 0 && p[i] <= 0.99 * p0[i] {
                    arrival[i] = tick;
                    if dist[i] == max_dist && result.far == 0 {
                        result.far = tick;
                    }
                }
            }
            for (slot, at) in [1usize, 2, 4, 8].iter().enumerate() {
                if tick == *at {
                    result.front[slot] = (0..p.len())
                        .filter(|&i| arrival[i] != 0)
                        .map(|i| dist[i])
                        .max()
                        .unwrap_or(0);
                }
            }
            let left = p.iter().sum::<f32>() / p.len() as f32 / mean0;
            for (slot, level) in [0.5f32, 0.1, 0.01].iter().enumerate() {
                if result.t[slot] == 0 && left <= *level {
                    result.t[slot] = tick;
                }
            }
            if result.t[2] != 0 {
                break;
            }
        }
        result.flow_ms /= result.ticks as f64;
        result
    }

    /// Game seconds until the mean pressure of the vented map ("dept": of the room behind the door)
    /// is at 50 % and 10 %, full ticks of `tick_seconds` each, interpolated between ticks on the log
    /// of the pressure (a vent decays about exponentially), so ticks of different lengths compare.
    fn vent_seconds(scenario: &str, tick_seconds: f32, scales: AirScales) -> [f64; 2] {
        let settings = AirSettings::flux_for(scales, tick_seconds);
        let (mut map, _) = vent_map(scenario, settings);
        if scenario == "dept" {
            map.cells.truncate(100);
        }
        let mean = |p: Vec<f32>| p.iter().map(|&v| v as f64).sum::<f64>() / p.len() as f64;
        let mean0 = mean(map.pressures());
        let mut result = [0.0f64; 2];
        let mut last = 1.0f64;
        for tick in 1..=2000 {
            map.tick();
            let left = mean(map.pressures()) / mean0;
            for (slot, level) in [0.5f64, 0.1].iter().enumerate() {
                if result[slot] == 0.0 && left <= *level {
                    let part = (last / level).ln() / (last / left).ln();
                    result[slot] = (tick as f64 - 1.0 + part) * tick_seconds as f64;
                }
            }
            if result[1] != 0.0 {
                return result;
            }
            last = left;
        }
        panic!("{scenario} at {tick_seconds} s ticks did not vent to 10 %");
    }

    /// The fastest breach vents a 10x10 room to 10 % in at most 1.5 game seconds (and at most 6
    /// ticks of the tuning tick), breach 1 lands in the real-life band of 1.2-1.9 s.
    #[test]
    fn vent_speeds() {
        let fast = vent("room10", AirSettings::flux(FAST), 100);
        assert!(fast.t[1] != 0 && fast.t[1] <= 6, "fastest: {fast:?}");
        let fast_seconds = vent_seconds("room10", FLUX_TUNING_TICK_SECONDS, FAST)[1];
        assert!(fast_seconds <= 1.5, "fastest: {fast_seconds} s");
        let slow_seconds = vent_seconds("room10", FLUX_TUNING_TICK_SECONDS, SLOW)[1];
        assert!(
            (1.2..=1.9).contains(&slow_seconds),
            "breach 1: {slow_seconds} s"
        );
    }

    fn scales(breach: f32, spread: f32, mixing: f32) -> AirScales {
        AirScales {
            breach,
            spread,
            mixing,
        }
    }

    /// Each scale multiplies its own rate and no other, is clamped to its range, and falls back to 1
    /// when it is not finite.
    #[test]
    fn scales_are_independent_and_clamped() {
        for (tick, substep) in [(0.1f32, 0.1f32 as f64), (0.25, 0.125)] {
            let rates = |scales: AirScales| {
                let s = AirSettings::flux_for(scales, tick);
                [
                    s.vent_conductance / substep / 230.0,
                    s.conductance / substep / (100.0f32 / 0.15) as f64,
                    s.mixing_share as f64 / substep / (0.2 / 0.15),
                ]
            };
            let (nan, inf) = (f32::NAN, f32::INFINITY);
            for (given, expected) in [
                ((1.0, 1.0, 1.0), [1.0, 1.0, 1.0]),
                ((0.5, 1.0, 1.0), [0.5, 1.0, 1.0]),
                ((1.0, 0.5, 1.0), [1.0, 0.5, 1.0]),
                ((1.0, 1.0, 0.5), [1.0, 1.0, 0.5]),
                ((2.0, 0.75, 0.25), [2.0, 0.75, 0.25]),
                ((1e6, 1e6, 1e6), [3.65, 1.5, 1.0]),
                ((0.0, 0.0, 0.0), [0.25, 0.25, 0.0]),
                ((-1e6, -1e6, -1e6), [0.25, 0.25, 0.0]),
                ((nan, 0.5, 0.5), [1.0, 0.5, 0.5]),
                ((0.5, nan, 0.5), [0.5, 1.0, 0.5]),
                ((0.5, 0.5, nan), [0.5, 0.5, 1.0]),
                ((inf, -inf, inf), [1.0, 1.0, 1.0]),
            ] {
                let got = rates(scales(given.0, given.1, given.2));
                for i in 0..3 {
                    assert!(
                        (got[i] - expected[i]).abs() <= 1e-6,
                        "{given:?} at {tick} s: {got:?}, expected {expected:?}"
                    );
                }
            }
        }
    }

    /// Runs a breached room with a second room behind an open door, with CO2, N2O and hot gas in
    /// places, for 30 ticks and returns a digest of every tile after every tick.
    fn breach_digest(settings: AirSettings) -> u64 {
        let (map, _) = vent_map("dept", settings);
        let odd = gas_tile(
            AtmosMode::Sealed,
            &[(GAS_CO2, 60.0), (GAS_N2O, 10.0)],
            400.0,
        );
        let cold = gas_tile(AtmosMode::Sealed, &[(GAS_N2, 40.0)], 200.0);
        for x in 92..95 {
            for y in 102..106 {
                map.set(x, y, &odd);
                map.set(x + 10, y + 1, &cold);
            }
        }
        let mut digest = 0xcbf29ce484222325;
        for _ in 0..30 {
            map.tick();
            for &(x, y) in &map.cells {
                digest = fold_tile(digest, &map.get(x, y));
            }
        }
        digest
    }

    /// With every scale at 1 the air is bit for bit what it was before the scales, at vent
    /// conductance 230. The digests were taken with `flux_for(230.0, tick)` on that code
    /// (`be1936d368`).
    #[test]
    fn scales_at_one_are_the_air_before_them() {
        for (tick, expected) in [
            (0.05f32, 0xc3be65d4b164813d),
            (0.1, 0x30651665cd68f535),
            (0.15, 0x7df5707666d36487),
            (0.2, 0xd2fe4bb89bc1aca8),
            (0.25, 0x7dd49a45ed11410e),
        ] {
            let digest = breach_digest(AirSettings::flux_for(scales(1.0, 1.0, 1.0), tick));
            println!("SCALEDIGEST\t{tick}\t{digest:#018x}");
            assert_eq!(digest, expected, "{tick} s ticks: {digest:#018x}");
        }
    }

    /// The game seconds a breach takes at the ends of the scales and at the settings the config
    /// documents: to 50 % and 10 %, at 0.1 s ticks. The numbers are step 38's measured grid, which
    /// set the vent and tile conductances by hand.
    #[test]
    fn breach_times_match_the_measured_table() {
        for (scenario, breach, spread, t50, t10) in [
            ("room10", 0.25, 0.25, 1.55, 5.16),
            ("room10", 0.25, 1.0, 1.32, 4.38),
            ("room10", 0.375, 1.5, 0.89, 2.96),
            ("room10", 0.5, 0.25, 0.95, 3.16),
            ("room10", 0.5, 0.5, 0.79, 2.64),
            ("room10", 0.5, 1.0, 0.71, 2.38),
            ("room10", 1.0, 1.0, 0.41, 1.37),
            ("room10", 2.0, 1.0, 0.26, 0.87),
            ("room10", 3.0, 1.5, 0.18, 0.62),
            ("room10", 3.65, 1.0, 0.19, 0.64),
            ("hall30", 0.25, 0.25, 14.97, 49.83),
            ("hall30", 0.25, 1.0, 11.91, 39.56),
            ("hall30", 0.5, 1.0, 6.48, 21.55),
            ("hall30", 1.0, 1.0, 3.77, 12.54),
            ("hall30", 3.0, 1.5, 1.62, 5.40),
            ("hall30", 3.65, 1.0, 1.80, 6.01),
            ("dept", 0.25, 0.25, 5.08, 14.71),
            ("dept", 0.25, 1.0, 3.12, 9.73),
            ("dept", 0.5, 0.25, 3.82, 10.86),
            ("dept", 0.5, 0.5, 2.56, 7.42),
            ("dept", 0.5, 1.0, 1.91, 5.74),
            ("dept", 1.0, 1.0, 1.30, 3.77),
            ("dept", 3.0, 1.5, 0.67, 1.91),
            ("dept", 3.65, 1.0, 0.84, 2.39),
        ] {
            let got = vent_seconds(scenario, 0.1, scales(breach, spread, 1.0));
            println!(
                "BREACHTIMES\t{scenario}\t{breach}\t{spread}\t{:.3}\t{:.3}",
                got[0], got[1]
            );
            for (got, expected) in got.into_iter().zip([t50, t10]) {
                // The table is rounded to 0.01 s.
                assert!(
                    (got - expected).abs() <= 0.0051 + 0.001 * expected,
                    "{scenario} at breach {breach}, spread {spread}: {got} s, measured {expected} s"
                );
            }
        }
    }

    /// The solve converges at every corner of the breach and spread ranges, in a room, a hall and a
    /// department, at every tick length: no tick falls back to the legacy solver.
    #[test]
    fn no_fallback_at_the_scale_corners() {
        for scenario in ["room10", "hall30", "dept"] {
            for breach in [AIR_BREACH_MIN, AIR_BREACH_MAX] {
                for spread in [AIR_SPREAD_MIN, AIR_SPREAD_MAX] {
                    for tick in [0.05f32, 0.1, 0.15, 0.25] {
                        let settings = AirSettings::flux_for(scales(breach, spread, 1.0), tick);
                        let (map, _) = vent_map(scenario, settings);
                        let mut passes = 0;
                        for n in 1..=(20.0 / tick) as usize {
                            let (_, stats) = map.tick_timed();
                            assert!(
                                !stats.fell_back,
                                "{scenario}, breach {breach}, spread {spread}, {tick} s: tick {n} fell back"
                            );
                            passes = passes.max(stats.passes);
                        }
                        println!("CORNER\t{scenario}\t{breach}\t{spread}\t{tick}\t{passes}");
                    }
                }
            }
        }
    }

    /// A big hall takes few passes until it is empty, at the top spread in one long substep. Emptied
    /// tiles that still count their last moles take several times as many.
    #[test]
    fn no_fallback_in_a_nearly_empty_hall() {
        let tick = FLUX_TUNING_TICK_SECONDS;
        let settings = AirSettings::flux_for(scales(0.5, AIR_SPREAD_MAX, 1.0), tick);
        let (map, _) = vent_map("hall36", settings);
        let mut passes = 0;
        for n in 1..=(130.0 / tick) as usize {
            let (_, stats) = map.tick_timed();
            assert!(!stats.fell_back, "tick {n} fell back");
            passes = passes.max(stats.passes);
        }
        println!("HALL36\t{passes}");
        assert!(passes < 200, "{passes} passes");
    }

    /// A breached room drains to nothing, about as fast beside another breach on the level as on its
    /// own. The solve goes on until every room is done, so what it leaves undone in one room can't
    /// be what keeps that room draining.
    #[test]
    fn breached_room_drains_beside_a_breached_hall() {
        for (side, breach, tick_seconds) in [(10, 1.0, 0.25), (30, 0.5, 0.1)] {
            let ticks_to_drain = |hall: bool| {
                let settings = AirSettings::flux_for(scales(breach, 1.0, 1.0), tick_seconds);
                let mut map = Map::new(settings);
                if hall {
                    map.room(20, 60, 80, 3, &air());
                    map.set(19, 61, &Tile::new());
                    map.cells.clear();
                }
                map.room(20, 20, side, side, &air());
                map.set(19, 20 + side / 2, &Tile::new());
                for tick in 1..=800 {
                    map.tick();
                    if map.pressures().iter().all(|&p| p == 0.0) {
                        return tick;
                    }
                }
                let left: f32 = map.moles_of(&map.cells).iter().sum();
                panic!("{side}x{side} room, hall {hall}: {left} mol left");
            };
            let (alone, beside) = (ticks_to_drain(false), ticks_to_drain(true));
            println!("DRAINED\t{side}\t{alone}\t{beside}");
            assert!(
                i32::abs(alone - beside) <= 5 + alone / 20,
                "{side}x{side} room: {alone} ticks alone, {beside} beside the hall"
            );
        }
    }

    /// No tick length and no mixing scale puts the share of one border past 0.2 (0.150015 s still
    /// runs as one substep), and a tracer in one tile of a room keeps its amount and spreads. At
    /// mixing 0 the still air keeps every gas where it is, bit for bit.
    #[test]
    fn mixing_share_is_capped_and_makes_no_gas() {
        assert_eq!(FLUX_MIXING_SHARE_MAX, 1.0 / MIXING_BORDERS_FULL as f32);
        let ticks = (0..=2100).map(|step| 0.045 + step as f32 * 1e-4);
        for tick in ticks.chain([0.15, 0.150005, 0.15001, 0.150015, 1e6]) {
            for mixing in [0.0, 0.5, 1.0, 2.0, 1e6, f32::NAN, f32::INFINITY] {
                let share = AirSettings::flux_for(scales(1.0, 1.0, mixing), tick).mixing_share;
                assert!(
                    (0.0..=0.2).contains(&share),
                    "{mixing} at {tick} s: {share}"
                );
            }
        }
        for (mixing, tick) in [(1.0, 0.150015f32), (3.0, 0.15), (3.0, 0.25), (0.0, 0.1)] {
            let settings = AirSettings::flux_for(scales(1.0, 1.0, mixing), tick);
            let mut map = Map::new(settings);
            map.room(100, 100, 10, 10, &air());
            map.set(
                105,
                105,
                &gas_tile(AtmosMode::Sealed, &[(GAS_CO2, 103.95)], T20C),
            );
            if mixing == 0.0 {
                map.tick();
            }
            let start = map.totals().0;
            let tracer = map.get(105, 105).gases.values;
            for _ in 0..200 {
                map.tick();
            }
            let end = map.totals().0;
            for gas in 0..GAS_COUNT {
                assert!(
                    (end[gas] - start[gas]).abs() <= 1e-4 * start[gas].max(1.0),
                    "mixing {mixing}, {tick} s: gas {gas} {} -> {}",
                    start[gas],
                    end[gas]
                );
            }
            let left = map.get(105, 105).gases.values;
            if mixing == 0.0 {
                assert_eq!(left, tracer, "mixing 0 moved gas in still air");
            } else {
                assert!(left[GAS_CO2] < 5.0, "mixing {mixing}, {tick} s: {left:?}");
            }
        }
    }

    /// The speeds are per game second, so a room and a hall vent in the same game time
    /// at 0.1, 0.15 and 0.25 s ticks: t50 and t10 within 10 % of each other at either knob end.
    /// Ticks longer than FLUX_SUBSTEP_SECONDS_MAX are solved in substeps; without them the room
    /// would vent ~22 % slower at 0.25 s ticks than at 0.1 s.
    #[test]
    fn vent_seconds_hold_at_any_tick_length() {
        for scenario in ["room10", "hall30"] {
            for knob in [FAST, SLOW] {
                let times: Vec<[f64; 2]> = [0.1f32, 0.15, 0.25]
                    .iter()
                    .map(|&tick| vent_seconds(scenario, tick, knob))
                    .collect();
                for slot in 0..2 {
                    let column: Vec<f64> = times.iter().map(|t| t[slot]).collect();
                    let min = column.iter().cloned().fold(f64::INFINITY, f64::min);
                    let max = column.iter().cloned().fold(0.0, f64::max);
                    let spread = (max - min) / min;
                    println!(
                        "VENTSECONDS {scenario} knob {knob:?} t{} at 0.1/0.15/0.25 s: {:.3} / {:.3} / {:.3} s, spread {:.1} %",
                        if slot == 0 { 50 } else { 10 },
                        column[0],
                        column[1],
                        column[2],
                        spread * 100.0
                    );
                    assert!(
                        spread <= 0.1,
                        "{scenario} knob {knob:?} slot {slot}: {column:?}, spread {spread}"
                    );
                }
            }
        }
    }

    /// The tick length's limits: a time that is not finite or not positive is refused (the tick
    /// runs as one of the tuning length), one outside the range is clamped, and the air comes out
    /// exactly as from the tick it was turned into. The substeps keep each solve and each mixing
    /// pass at most FLUX_SUBSTEP_SECONDS_MAX long, so the explicit mixing share stays at most 0.2
    /// per border, and the tick mixes at FLUX_MIXING_RATE per game second at every allowed length.
    #[test]
    fn tick_length_is_bounded() {
        let tuning = FLUX_TUNING_TICK_SECONDS;
        for bad in [f32::NAN, f32::INFINITY, f32::NEG_INFINITY, 0.0, -0.0, -1.0] {
            assert_eq!(clamp_tick_seconds(bad), tuning, "{bad}");
        }
        assert_eq!(clamp_tick_seconds(1e6), FLUX_TICK_SECONDS_MAX);
        assert_eq!(clamp_tick_seconds(1e-6), FLUX_TICK_SECONDS_MIN);
        assert_eq!(clamp_tick_seconds(0.1), 0.1);
        for tick in [0.05f32, 0.1, 0.15, 0.1875, 0.2, 0.25, 1.0, 1e6] {
            let settings = AirSettings::flux_for(FAST, tick);
            assert!(settings.mixing_share <= 0.2, "{tick}: {settings:?}");
            let substep = clamp_tick_seconds(tick) as f64 / settings.substeps as f64;
            let rate = settings.mixing_share as f64 / substep;
            assert!(
                (rate / FLUX_MIXING_RATE as f64 - 1.0).abs() < 1e-5,
                "{tick}: mixing {rate} per second"
            );
            assert!(
                substep <= FLUX_SUBSTEP_SECONDS_MAX as f64 + 1e-6,
                "{tick}: {settings:?}"
            );
            assert_eq!(
                settings.conductance,
                FLUX_CONDUCTANCE as f64 * substep,
                "{tick}"
            );
            assert_eq!(
                settings.reaction_scale,
                clamp_tick_seconds(tick) / REACTION_REFERENCE_TICK_SECONDS,
                "{tick}"
            );
        }
        for bad in [f32::NAN, 0.0, -1.0] {
            assert_eq!(
                AirSettings::flux_for(FAST, bad).reaction_scale,
                tuning / REACTION_REFERENCE_TICK_SECONDS,
                "{bad}"
            );
        }
        assert_eq!(AirSettings::flux_for(FAST, 0.15).substeps, 1);
        assert_eq!(AirSettings::flux_for(FAST, 0.25).substeps, 2);
        assert!(
            (AirSettings::flux_for(FAST, 0.25).mixing_share - DIFFUSION_SPEED * 0.125 / 0.15).abs()
                < 1e-6
        );
        assert!((AirSettings::flux(FAST).mixing_share - DIFFUSION_SPEED).abs() < 1e-6);
        assert!(
            (AirSettings::flux_for(FAST, 0.1).mixing_share - DIFFUSION_SPEED / 1.5).abs() < 1e-6
        );
        // The air a refused or clamped tick makes is the air of the tick it was turned into.
        for (bad, good) in [
            (f32::NAN, tuning),
            (-1.0, tuning),
            (0.0, tuning),
            (1e6, 0.25),
        ] {
            let (a, _) = vent_map("room10", AirSettings::flux_for(FAST, bad));
            let (b, _) = vent_map("room10", AirSettings::flux_for(FAST, good));
            for _ in 0..3 {
                a.tick();
                b.tick();
            }
            for &(x, y) in &b.cells {
                let (ta, tb) = (a.get(x, y), b.get(x, y));
                assert_eq!(ta.gases.values, tb.gases.values, "{bad} at ({x}, {y})");
                assert_eq!(ta.thermal_energy.to_bits(), tb.thermal_energy.to_bits());
                assert!(ta.thermal_energy.is_finite());
            }
        }
    }

    /// Legacy ignores the tick length: the flow phase (the only reader of the settings) makes the
    /// same air, bit for bit, at any length. Legacy sums its flows in the order of a hash set of
    /// active tiles, so the maps hash with fixed keys: with random ones, two maps with the same
    /// settings differ in the last bits.
    #[test]
    fn legacy_ignores_tick_length() {
        simulate::flow_order::FIXED.set(true);
        let legacy_for = |tick: f32| AirSettings {
            model: AirModel::Legacy,
            ..AirSettings::flux_for(FAST, tick)
        };
        let (base, _) = vent_map("room10", AirSettings::legacy());
        let others: Vec<Map> = [0.1f32, 0.25, f32::NAN]
            .iter()
            .map(|&tick| vent_map("room10", legacy_for(tick)).0)
            .collect();
        for _ in 0..5 {
            base.flow();
            for map in &others {
                map.flow();
            }
        }
        for map in &others {
            for x in 98..114 {
                for y in 98..114 {
                    let (a, b) = (base.get(x, y), map.get(x, y));
                    assert_eq!(a.gases.values, b.gases.values, "({x}, {y})");
                    assert_eq!(a.thermal_energy.to_bits(), b.thermal_energy.to_bits());
                    assert_eq!(a.wind, b.wind, "({x}, {y})");
                }
            }
        }
        simulate::flow_order::FIXED.set(false);
    }

    /// Gases and heat mix at the same rate per game second at any tick length. Two rooms
    /// with the same moles on every tile (so no flux, only mixing) and different gases and
    /// temperatures, joined by a door: after 6 game seconds at 0.1, 0.15 and 0.25 s ticks, the
    /// warm room's energy change and the plasma that crossed into it are within 10 % of each other.
    /// Mixing runs in the solve's substeps; one share per tick capped at 0.25 moved 21 % less at
    /// 0.25 s ticks.
    #[test]
    fn mixing_seconds_hold_at_any_tick_length() {
        let ticks = [0.1f32, 0.15, 0.25];
        let mut crossed = Vec::new();
        for tick in ticks {
            let mut map = Map::new(AirSettings::flux_for(FAST, tick));
            let warm = gas_tile(AtmosMode::Sealed, &[(GAS_O2, 20.0), (GAS_N2, 80.0)], 400.0);
            let cool = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_PLASMA, 20.0), (GAS_N2, 80.0)],
                200.0,
            );
            map.room(50, 50, 10, 10, &warm);
            let warm_cells = map.cells.clone();
            map.room(61, 50, 10, 10, &cool);
            map.set(60, 54, &cool);
            for _ in 0..(6.0 / tick).round() as usize {
                map.flow();
            }
            let sum = |f: &dyn Fn(&Tile) -> f32| -> f64 {
                warm_cells
                    .iter()
                    .map(|c| f(&map.get(c.0, c.1)) as f64)
                    .sum()
            };
            // The plasma that comes in brings more heat capacity than the oxygen that leaves, so
            // the warm room's energy rises while it cools; the size of the change is the measure.
            let heat = (sum(&|t| t.thermal_energy)
                - warm.thermal_energy as f64 * warm_cells.len() as f64)
                .abs();
            crossed.push([heat, sum(&|t| t.gases.plasma())]);
        }
        for (slot, what) in ["energy change", "plasma"].iter().enumerate() {
            let column: Vec<f64> = crossed.iter().map(|c| c[slot]).collect();
            let min = column.iter().cloned().fold(f64::INFINITY, f64::min);
            let max = column.iter().cloned().fold(0.0, f64::max);
            let spread = (max - min) / min;
            println!(
                "MIXSECONDS {what} of the warm room in 6 s at 0.1/0.15/0.25 s: {:.4e} / {:.4e} / {:.4e}, spread {:.1} %",
                column[0],
                column[1],
                column[2],
                spread * 100.0
            );
            assert!(min > 0.0 && spread <= 0.1, "{what}: {column:?}");
        }
    }

    /// Vent times of the three research maps under both models; run with
    /// `-- --ignored --nocapture vent_report`.
    #[test]
    #[ignore]
    fn vent_report() {
        println!("VENT\tscenario\tmodel\tt50\tt10\tt01\tfront@1/2/4/8\tfar\tticks\tflow_ms");
        for scenario in ["room10", "hall30", "corr100"] {
            for (name, settings) in [
                ("flux-fast", AirSettings::flux(FAST)),
                ("flux-slow", AirSettings::flux(SLOW)),
                ("legacy", AirSettings::legacy()),
            ] {
                let v = vent(scenario, settings, 3000);
                println!(
                    "VENT\t{scenario}\t{name}\t{}\t{}\t{}\t{:?}\t{}\t{}\t{:.3}",
                    v.t[0], v.t[1], v.t[2], v.front, v.far, v.ticks, v.flow_ms
                );
            }
        }
    }

    /// Two rooms joined by a door, different gases, pressures and temperatures: over many ticks of
    /// the flow phase every gas and the thermal energy stay as they were, nothing goes negative,
    /// and the rooms even out.
    #[test]
    fn sealed_map_conserves_every_gas_and_energy() {
        for settings in [
            (FAST, FLUX_TUNING_TICK_SECONDS),
            (SLOW, FLUX_TUNING_TICK_SECONDS),
            (FAST, 0.1),
            (FAST, 0.25),
            (SLOW, 0.25),
        ] {
            let (knob, tick) = settings;
            let mut map = Map::new(AirSettings::flux_for(knob, tick));
            let hot = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_O2, 30.0), (GAS_N2, 90.0), (GAS_CO2, 5.0)],
                600.0,
            );
            let cold = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_PLASMA, 20.0), (GAS_N2O, 3.0), (GAS_N2, 10.0)],
                150.0,
            );
            map.room(50, 50, 10, 10, &hot);
            map.room(61, 50, 10, 10, &cold);
            map.set(60, 54, &cold);
            let (gases0, energy0) = map.totals();
            // 45 game seconds at every tick length.
            for _ in 0..(45.0 / tick).round() as usize {
                map.flow();
            }
            let (gases, energy) = map.totals();
            for gas in 0..GAS_COUNT {
                assert_close(gases[gas], gases0[gas], gases0[gas], "gas");
            }
            assert_close(energy, energy0, energy0, "energy");
            // Heat and gases spread through the door: each room has moved at least 2 % of the gap
            // towards the other's temperature (heat moves at today's rate,
            // heat_spreads_at_todays_rate_in_still_air) and holds the other's gas, at least 1 % of
            // its moles: a share, not a fixed amount, since at equal pressure the hot room holds
            // fewer moles.
            let (a, b) = (map.get(52, 52), map.get(68, 57));
            println!(
                "SEALED\tknob {knob:?}\t{tick} s\thot room {:.1} K {:.2} mol, plasma {:.3}\tcold room {:.1} K {:.2} mol, oxygen {:.3}",
                a.temperature(),
                a.gases.moles(),
                a.gases.plasma(),
                b.temperature(),
                b.gases.moles(),
                b.gases.o2()
            );
            assert!(
                a.temperature() < 600.0 - 9.0 && b.temperature() > 150.0 + 9.0,
                "knob {knob:?}, {tick} s ticks: temperatures {} and {}",
                a.temperature(),
                b.temperature()
            );
            assert!(
                a.gases.plasma() > 0.01 * a.gases.moles() && b.gases.o2() > 0.01 * b.gases.moles(),
                "knob {knob:?}, {tick} s ticks: plasma {} of {} in the hot room, oxygen {} of {} in the cold one",
                a.gases.plasma(),
                a.gases.moles(),
                b.gases.o2(),
                b.gases.moles()
            );
        }
    }

    /// The rooms of sealed_map_conserves_every_gas_and_energy at one temperature, 300 K, where the
    /// pressure solve is the mole solve: after 45 game seconds at every tick length and both knob
    /// ends, each room holds more than 1 mol of the other's gas,
    /// the two rooms hold the same moles per tile to 1 % (mixing alone leaves them at 125 and 33),
    /// and every gas and the energy are conserved.
    #[test]
    fn sealed_rooms_at_one_temperature_mix_as_before() {
        for (knob, tick) in [
            (FAST, FLUX_TUNING_TICK_SECONDS),
            (SLOW, FLUX_TUNING_TICK_SECONDS),
            (FAST, 0.1),
            (FAST, 0.25),
            (SLOW, 0.25),
        ] {
            let mut map = Map::new(AirSettings::flux_for(knob, tick));
            let rich = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_O2, 30.0), (GAS_N2, 90.0), (GAS_CO2, 5.0)],
                300.0,
            );
            let poor = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_PLASMA, 20.0), (GAS_N2O, 3.0), (GAS_N2, 10.0)],
                300.0,
            );
            map.room(50, 50, 10, 10, &rich);
            map.room(61, 50, 10, 10, &poor);
            map.set(60, 54, &poor);
            let (gases0, energy0) = map.totals();
            for _ in 0..(45.0 / tick).round() as usize {
                map.flow();
            }
            let (gases, energy) = map.totals();
            for gas in 0..GAS_COUNT {
                assert_close(gases[gas], gases0[gas], gases0[gas], "gas");
            }
            assert_close(energy, energy0, energy0, "energy");
            let (a, b) = (map.get(52, 52), map.get(68, 57));
            assert!(
                a.gases.plasma() > 1.0
                    && b.gases.o2() > 1.0
                    && b.gases.moles() > 0.99 * a.gases.moles()
                    && a.gases.moles() > 0.99 * b.gases.moles(),
                "knob {knob:?}, {tick} s ticks: plasma {} of {} in the west room, oxygen {} of {} in the east one",
                a.gases.plasma(),
                a.gases.moles(),
                b.gases.o2(),
                b.gases.moles()
            );
        }
    }

    /// A venting room: each tick, every gas and the energy that left the tiles is what the flow
    /// phase reports sent into space.
    #[test]
    fn venting_map_loses_gas_only_into_space() {
        for settings in [
            AirSettings::flux(FAST),
            AirSettings::flux(SLOW),
            AirSettings::flux_for(FAST, 0.1),
            AirSettings::flux_for(FAST, 0.25),
        ] {
            let mut map = Map::new(settings);
            let mixed = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_O2, 21.0), (GAS_N2, 80.0), (GAS_PLASMA, 7.0)],
                350.0,
            );
            map.room(30, 30, 12, 8, &mixed);
            map.set(42, 33, &Tile::new());
            let (start, start_energy) = map.totals();
            let mut vented_total = 0.0;
            for _ in 0..60 {
                let (before, before_energy) = map.totals();
                let stats = map.flow();
                let (after, after_energy) = map.totals();
                for gas in 0..GAS_COUNT {
                    assert_close(
                        before[gas] - after[gas],
                        stats.vented[gas],
                        start[gas],
                        "vented gas",
                    );
                    vented_total += stats.vented[gas];
                }
                assert_close(
                    before_energy - after_energy,
                    stats.vented_energy,
                    start_energy,
                    "vented energy",
                );
            }
            assert!(vented_total > 0.9 * start.iter().sum::<f64>());
        }
    }

    /// A tile airtight on one side only blocks that side: two rooms side by side, the air never
    /// reaches the vacuum room, for each of the four sides the flag can sit on.
    #[test]
    fn one_sided_airtight_blocks_flow() {
        // (flag, tile it sits on: true = the air room's edge tile, false = the vacuum room's), and
        // whether the rooms lie along X or Y.
        let cases = [
            (AirtightDirections::EAST, true, true),
            (AirtightDirections::WEST, false, true),
            (AirtightDirections::NORTH, true, false),
            (AirtightDirections::SOUTH, false, false),
        ];
        for settings in [AirSettings::flux(FAST), AirSettings::legacy()] {
            for (flag, on_air, along_x) in cases {
                let mut map = Map::new(settings);
                // Air room [10, 15) and vacuum room [15, 20) along one axis, 5 wide across it,
                // with no wall between them.
                let at = |a: i32, b: i32| if along_x { (a, b) } else { (b, a) };
                for a in 9..=20 {
                    for b in 9..=15 {
                        let (x, y) = at(a, b);
                        let tile = if a == 9 || a == 20 || b == 9 || b == 15 {
                            wall()
                        } else if a < 15 {
                            air()
                        } else {
                            vacuum()
                        };
                        map.set(x, y, &tile);
                    }
                }
                let edge = if on_air { 14 } else { 15 };
                for b in 10..15 {
                    let (x, y) = at(edge, b);
                    let mut tile = map.get(x, y);
                    tile.airtight_directions = flag;
                    map.set(x, y, &tile);
                }
                let vacuum_cells: Vec<(i32, i32)> = (15..20)
                    .flat_map(|a| (10..15).map(move |b| (a, b)))
                    .map(|(a, b)| at(a, b))
                    .collect();
                let air_cells: Vec<(i32, i32)> = (10..15)
                    .flat_map(|a| (10..15).map(move |b| (a, b)))
                    .map(|(a, b)| at(a, b))
                    .collect();
                let start: f32 = map.moles_of(&air_cells).iter().sum();
                for _ in 0..30 {
                    map.tick();
                }
                let leaked: f32 = map.moles_of(&vacuum_cells).iter().sum();
                assert_eq!(leaked, 0.0, "{:?} {flag:?} leaked {leaked}", settings.model);
                // A wall that leaks anywhere can empty both rooms, which the check above misses.
                let kept: f32 = map.moles_of(&air_cells).iter().sum();
                assert!(
                    (start - kept).abs() <= 1e-4 * start,
                    "{:?} {flag:?} kept {kept} of {start}",
                    settings.model
                );
            }
        }
    }

    /// Air in one room, vacuum in another, a door between: under the flow phase alone the two even
    /// out to under 1 % spread and stay there, with no gas piling up anywhere, and the total stays.
    #[test]
    fn two_rooms_equalise_without_pile_up() {
        for settings in [AirSettings::flux(FAST), AirSettings::flux(SLOW)] {
            let mut map = Map::new(settings);
            map.room(50, 50, 10, 10, &air());
            map.room(61, 50, 10, 10, &vacuum());
            map.set(60, 54, &vacuum());
            map.cells.push((60, 54));
            let total0: f32 = map.moles_of(&map.cells).iter().sum();
            let spread = |map: &Map| {
                let v = map.moles_of(&map.cells);
                let mean = v.iter().sum::<f32>() / v.len() as f32;
                let max = v.iter().cloned().fold(f32::MIN, f32::max);
                let min = v.iter().cloned().fold(f32::MAX, f32::min);
                (max - min) / mean
            };
            let mut even_at = 0;
            for tick in 1..=200 {
                map.flow();
                if even_at == 0 && spread(&map) < 0.01 {
                    even_at = tick;
                }
            }
            assert!(even_at != 0 && even_at <= 60, "even at tick {even_at}");
            for _ in 0..200 {
                map.flow();
                assert!(spread(&map) < 0.01, "spread {}", spread(&map));
            }
            let total: f32 = map.moles_of(&map.cells).iter().sum();
            assert!(
                (total - total0).abs() < 1e-4 * total0,
                "{total} != {total0}"
            );
        }
    }

    /// Two sealed 10x10 rooms with the same nitrogen on every tile, the west one at 300 K and the
    /// east one at 900 K, joined by a door tile at 600 K. Returns the map and the two rooms' tiles.
    fn hot_cold_pair(settings: AirSettings) -> (Map, Vec<(i32, i32)>, Vec<(i32, i32)>) {
        let mut map = Map::new(settings);
        map.room(
            50,
            50,
            10,
            10,
            &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 300.0),
        );
        let cold = std::mem::take(&mut map.cells);
        map.room(
            61,
            50,
            10,
            10,
            &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 900.0),
        );
        let hot = std::mem::take(&mut map.cells);
        map.set(
            60,
            54,
            &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 600.0),
        );
        (map, cold, hot)
    }

    /// The mean pressure and the total moles of `cells`.
    fn room_state(map: &Map, cells: &[(i32, i32)]) -> (f64, f64) {
        let pressure: f64 = cells
            .iter()
            .map(|c| map.get(c.0, c.1).pressure() as f64)
            .sum::<f64>()
            / cells.len() as f64;
        let moles: f64 = map.moles_of(cells).iter().map(|&n| n as f64).sum();
        (pressure, moles)
    }

    /// The solve equalises pressure, so a hot room pushes air into a cold one. In the hot/cold
    /// pair, flow phase only: the rooms' mean pressures come within 2 % of each other, the hot room
    /// ends with fewer moles than the cold one, and the game time that takes is the same at 0.1,
    /// 0.15 and 0.25 s ticks within 11 %. The knob sets only the conductance towards space,
    /// so both of its ends give the same time here. On the way the pressure gap only shrinks (no
    /// overshoot past the tolerance), and no tile goes negative, non-finite or above the starting
    /// total. Legacy still moves the air too.
    #[test]
    fn hot_room_pushes_air_into_cold_room() {
        println!("HOTCOLD\tknob\ttick_s\ttick\tcold_p\thot_p\tcold_n\thot_n\tgap");
        let mut times = Vec::new();
        for knob in [FAST, SLOW] {
            for tick in [0.1f32, 0.15, 0.25] {
                let (map, cold, hot) = hot_cold_pair(AirSettings::flux_for(knob, tick));
                let (_, cold_n0) = room_state(&map, &cold);
                let (_, hot_n0) = room_state(&map, &hot);
                let (gases0, _) = map.totals();
                let total0: f64 = gases0.iter().sum();
                let gap = |map: &Map| {
                    let (cp, _) = room_state(map, &cold);
                    let (hp, _) = room_state(map, &hot);
                    (hp - cp) / ((hp + cp) / 2.0)
                };
                let mut last = gap(&map);
                let mut equal_at = 0.0f64;
                for n in 1..=(60.0 / tick).round() as usize {
                    map.flow();
                    let now = gap(&map);
                    let (cp, cn) = room_state(&map, &cold);
                    let (hp, hn) = room_state(&map, &hot);
                    if n <= 20 || n % 20 == 0 {
                        println!(
                            "HOTCOLD\t{knob:?}\t{tick}\t{n}\t{cp:.3}\t{hp:.3}\t{cn:.1}\t{hn:.1}\t{now:.5}"
                        );
                    }
                    // The gap shrinks every tick and never turns over by more than the tolerance.
                    assert!(
                        now >= -1e-3 && now <= last + 1e-3,
                        "knob {knob:?}, {tick} s, tick {n}: gap {now} after {last}"
                    );
                    if equal_at == 0.0 && now <= 0.02 {
                        // Interpolated on the log of the gap, as vent_seconds does.
                        let part = (last / 0.02).ln() / (last / now.max(1e-9)).ln();
                        equal_at = (n as f64 - 1.0 + part) * tick as f64;
                    }
                    last = now;
                    let (gases, _) = map.totals();
                    for &(x, y) in cold.iter().chain(&hot) {
                        let moles = map.get(x, y).gases.moles() as f64;
                        assert!(moles <= total0, "({x}, {y}) holds {moles} of {total0}");
                    }
                    assert_close(gases.iter().sum(), total0, total0, "moles");
                }
                let (_, cold_n) = room_state(&map, &cold);
                let (_, hot_n) = room_state(&map, &hot);
                assert!(
                    equal_at > 0.0 && cold_n > 1.2 * cold_n0 && hot_n < 0.8 * hot_n0,
                    "knob {knob:?}, {tick} s: equal at {equal_at} s, cold {cold_n}, hot {hot_n}"
                );
                println!("HOTCOLDEQUAL\t{knob:?}\t{tick}\t{equal_at:.3} s");
                times.push(equal_at);
            }
        }
        let min = times.iter().cloned().fold(f64::INFINITY, f64::min);
        let max = times.iter().cloned().fold(0.0, f64::max);
        assert!((max - min) / min <= 0.11, "equal-pressure times {times:?}");
        assert_eq!(times[..3], times[3..], "the knob changed a sealed pair");

        // Legacy, unchanged: the hot room still loses gas to the cold one.
        let (map, cold, hot) = hot_cold_pair(AirSettings::legacy());
        let (_, hot_n0) = room_state(&map, &hot);
        for _ in 0..120 {
            map.flow();
        }
        let (_, cold_n) = room_state(&map, &cold);
        let (_, hot_n) = room_state(&map, &hot);
        println!("HOTCOLDLEGACY\t120 ticks\tcold_n {cold_n:.1}\thot_n {hot_n:.1}");
        assert!(
            hot_n < 0.9 * hot_n0 && cold_n > hot_n,
            "legacy: {cold_n} {hot_n}"
        );
    }

    /// At one temperature the pressure solve is the mole solve, which never read the temperature:
    /// a venting room and hall at T20C lose exactly the same moles on every tile, tick by tick, as
    /// the same maps at twice T20C (a power of two, so every product and quotient of the solve
    /// scales without rounding), at one substep and at two. At 500 K the rounding differs, so SOR
    /// stops at other passes: the room's moles then agree within 1e-4 and each tile's within ten
    /// times the solve's tolerance (the largest gap is printed).
    #[test]
    fn uniform_temperature_solves_moles_as_before() {
        for scenario in ["room10", "hall30"] {
            for tick in [0.15f32, 0.25] {
                let settings = AirSettings::flux_for(FAST, tick);
                let (warm, _) = vent_map(scenario, settings);
                let at = |temperature: f32| {
                    let (map, _) = vent_map(scenario, settings);
                    for &(x, y) in &map.cells {
                        let mut tile = map.get(x, y);
                        tile.thermal_energy = temperature * tile.heat_capacity();
                        map.set(x, y, &tile);
                    }
                    map
                };
                let (double, hot) = (at(2.0 * T20C), at(500.0));
                let mut widest = 0.0f32;
                for n in 1..=12 {
                    warm.flow();
                    double.flow();
                    hot.flow();
                    for &(x, y) in &warm.cells {
                        let a = warm.get(x, y).gases.values;
                        assert_eq!(
                            a,
                            double.get(x, y).gases.values,
                            "{scenario} {tick} s tick {n} ({x}, {y}) at 2 T20C"
                        );
                        let (a, b) = (warm.get(x, y).gases.moles(), hot.get(x, y).gases.moles());
                        widest = widest.max((a - b).abs());
                        assert!(
                            ((a - b).abs() as f64) <= 10.0 * tolerance(a as f64),
                            "{scenario} {tick} s tick {n} ({x}, {y}): {a} at T20C, {b} at 500 K"
                        );
                    }
                    let room = |map: &Map| {
                        map.moles_of(&map.cells)
                            .iter()
                            .map(|&v| v as f64)
                            .sum::<f64>()
                    };
                    assert_close(
                        room(&hot),
                        room(&warm),
                        room(&warm),
                        &format!("{scenario} {tick} s tick {n} room at 500 K"),
                    );
                }
                println!("UNIFORM\t{scenario}\t{tick} s\twidest tile gap at 500 K {widest:.5} mol");
            }
        }
    }

    /// A sealed map with mixed temperatures, flow phase only: a cold room, a hot one, a fire-hot
    /// one with plasma and oxygen and an empty one, joined by doors. Over 200 ticks at 0.1 and
    /// 0.25 s every gas and the thermal energy stay as they were, nothing goes negative or
    /// non-finite (`totals` checks each tile), and the solve converges every tick (no fallback to
    /// legacy, which would conserve too).
    #[test]
    fn mixed_temperature_map_conserves_every_gas_and_energy() {
        for tick in [0.1f32, 0.25] {
            let mut map = Map::new(AirSettings::flux_for(FAST, tick));
            map.room(
                20,
                20,
                6,
                6,
                &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 90.0), (GAS_O2, 20.0)], 150.0),
            );
            map.room(
                27,
                20,
                6,
                6,
                &gas_tile(AtmosMode::Sealed, &[(GAS_CO2, 60.0), (GAS_N2, 40.0)], 900.0),
            );
            map.room(
                20,
                27,
                6,
                6,
                &gas_tile(
                    AtmosMode::Sealed,
                    &[(GAS_PLASMA, 30.0), (GAS_O2, 70.0)],
                    2500.0,
                ),
            );
            map.room(27, 27, 6, 6, &vacuum());
            for (x, y) in [(26, 22), (22, 26), (30, 26), (26, 29)] {
                map.set(x, y, &vacuum());
            }
            let (gases0, energy0) = map.totals();
            for n in 0..200 {
                let stats = map.flow();
                assert!(!stats.fell_back, "{tick} s tick {n}: {stats:?}");
                let (gases, energy) = map.totals();
                for gas in 0..GAS_COUNT {
                    assert_close(
                        gases[gas],
                        gases0[gas],
                        gases0[gas],
                        &format!("{tick} s tick {n} gas {gas}"),
                    );
                }
                assert_close(
                    energy,
                    energy0,
                    energy0,
                    &format!("{tick} s tick {n} energy"),
                );
            }
            // The empty room filled.
            assert!(
                map.get(30, 30).gases.moles() > 10.0,
                "{tick} s: {:?}",
                map.get(30, 30)
            );
        }
    }

    /// A hot room opening into an empty dead end (review-s09c finding 1). A 5x5 room of nitrogen,
    /// 100 mol a tile, at 1000 K or 2500 K, its door into an empty 10x1 corridor, and a sealed
    /// 40x40 room elsewhere on the level, either at the hot room's temperature or colder (293.15 K
    /// and 150 K), at 0.1 and 0.25 s ticks, flow phase only. Along the line from the room's edge
    /// tile through the door to the dead end, after tick 1: the moles do not rise downstream by
    /// more than ten times the solve's tolerance, and no corridor tile holds more than the edge
    /// tile. Over the next 30 ticks no border's pressure difference turns over by more than 0.5 %
    /// of the room's starting pressure and the edge to dead end difference never grows by more
    /// than that (no ping-pong; 9ddbaae92a's own profile at 0.25 s wiggles by 0.2 % on tick 2).
    /// Tick 1 is the 9ddbaae92a mole solve's: within 1e-4 mol (float rounding) on the hot level,
    /// and within 0.1 mol on the colder ones (the corridor's gas comes from the hot room whatever
    /// the level's other gas is at; the solve stops at a tighter tolerance there, set by the colder
    /// temperature the empty tiles are held at).
    #[test]
    fn hot_room_fills_an_empty_dead_end_without_pile_up() {
        // 9ddbaae92a, tick 1, moles from the edge tile (24, 22) to the dead end (35, 22).
        let base: [(f32, [f32; 12]); 2] = [
            (
                0.1,
                [
                    75.61733, 67.9517, 61.3067, 55.585735, 50.70067, 46.56672, 43.14009, 40.3552,
                    38.176792, 36.576595, 35.496555, 34.99175,
                ],
            ),
            (
                0.25,
                [
                    71.400856, 69.64015, 67.898155, 66.22602, 64.654785, 63.218845, 61.940887,
                    60.859234, 59.95502, 59.29959, 58.787746, 58.60439,
                ],
            ),
        ];
        let line: Vec<(i32, i32)> = (24..=35).map(|x| (x, 22)).collect();
        println!("DEADEND\ttick_s\thot\tlevel\ttick 1 moles, edge to dead end");
        for (tick, base) in base {
            for (hot, level) in [
                (1000.0f32, 1000.0f32),
                (1000.0, T20C),
                (2500.0, 2500.0),
                (2500.0, 150.0),
            ] {
                let what = format!("{tick} s, {hot} K room, {level} K level");
                let mut map = Map::new(AirSettings::flux_for(FAST, tick));
                map.room(
                    20,
                    20,
                    5,
                    5,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], hot),
                );
                map.room(26, 22, 10, 1, &vacuum());
                map.set(25, 22, &vacuum());
                map.room(
                    60,
                    60,
                    40,
                    40,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], level),
                );
                let tolerance_p = 0.005 * map.get(24, 22).pressure() as f64;
                let pressures = |map: &Map| -> Vec<f64> {
                    line.iter()
                        .map(|c| map.get(c.0, c.1).pressure() as f64)
                        .collect()
                };

                let stats = map.flow();
                assert!(!stats.fell_back, "{what}: {stats:?}");
                let n = map.moles_of(&line);
                println!("DEADEND\t{tick}\t{hot}\t{level}\t{n:?}");
                for x in 1..n.len() {
                    assert!(
                        n[x] as f64 <= n[x - 1] as f64 + 10.0 * tolerance(n[x - 1] as f64),
                        "{what}: tick 1 moles rise downstream at x {}: {n:?}",
                        24 + x
                    );
                    assert!(
                        n[x] <= n[0],
                        "{what}: tick 1 x {} holds more than the room's edge: {n:?}",
                        24 + x
                    );
                }
                for x in 0..n.len() {
                    let within = if hot == level { 1e-4 } else { 0.1 };
                    assert!(
                        ((n[x] - base[x]).abs() as f64) <= within,
                        "{what}: tick 1 at x {}: {} mol, 9ddbaae92a {} mol",
                        24 + x,
                        n[x],
                        base[x]
                    );
                }

                let p = pressures(&map);
                let mut gap = p[0] - p[p.len() - 1];
                for t in 2..=31 {
                    let stats = map.flow();
                    assert!(!stats.fell_back, "{what} tick {t}: {stats:?}");
                    let p = pressures(&map);
                    for x in 1..p.len() {
                        assert!(
                            p[x] <= p[x - 1] + tolerance_p,
                            "{what} tick {t}: pressure rises downstream at x {}: {p:?}",
                            24 + x
                        );
                    }
                    let now = p[0] - p[p.len() - 1];
                    assert!(
                        now <= gap + tolerance_p,
                        "{what} tick {t}: edge to dead end gap {now} after {gap}"
                    );
                    gap = now;
                }
            }
        }
    }

    /// The solve's pressure balance counts the gas that crosses a border at the temperature of the
    /// side it flows from (`upwind_temperature`). Two walled-in nitrogen tiles, one at 900 K and
    /// one at 300 K, with mixing off: the tick then moves exactly the moles the balance implies,
    /// `g dp0 (a + a^2 + ...)` over the substeps with `a = 1 / (1 + 2 g T_up)`, `T_up` the
    /// temperature of the side with the higher pressure, and the pressures meet without turning
    /// over. Once with the hot tile at the higher pressure (equal moles) and once with the cold one
    /// (four times the moles), at 0.1, 0.15 and 0.25 s ticks.
    #[test]
    fn solve_counts_crossing_gas_at_its_source_temperature() {
        println!("UPWIND\tcold_n\ttick_s\tmoved\texpected\tgap_after/gap0\texpected");
        for cold_moles in [100.0f32, 400.0] {
            for tick in [0.1f32, 0.15, 0.25] {
                let mut settings = AirSettings::flux_for(FAST, tick);
                settings.mixing_share = 0.0;
                let mut map = Map::new(settings);
                map.room(
                    50,
                    50,
                    2,
                    1,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, cold_moles)], 300.0),
                );
                map.set(
                    51,
                    50,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 900.0),
                );
                let state = |map: &Map, x: i32| {
                    let tile = map.get(x, 50);
                    let moles = tile.gases.moles() as f64;
                    (moles, moles * tile.temperature() as f64)
                };
                let ((cold_n0, cold_p0), (hot_n0, hot_p0)) = (state(&map, 50), state(&map, 51));
                // The side with the higher pressure sends.
                let (high, low, t_up, high_n0) = if hot_p0 > cold_p0 {
                    (51, 50, 900.0f64, hot_n0)
                } else {
                    (50, 51, 300.0f64, cold_n0)
                };
                let gap0 = (hot_p0 - cold_p0).abs();
                let g = border_conductance(settings.conductance, 300.0, 900.0);
                let a = 1.0 / (1.0 + 2.0 * g * t_up);
                let expected = g
                    * gap0
                    * (1..=settings.substeps)
                        .map(|s| a.powi(s as i32))
                        .sum::<f64>();

                let stats = map.flow();
                assert!(!stats.fell_back, "{cold_moles} mol, {tick} s: {stats:?}");
                let (high_n, high_p) = state(&map, high);
                let (_, low_p) = state(&map, low);
                let moved = high_n0 - high_n;
                let gap = (high_p - low_p) / gap0;
                assert!(
                    (moved - expected).abs() <= 0.01 * expected,
                    "{cold_moles} mol, {tick} s: moved {moved} mol, the balance implies {expected}"
                );
                // The pressures the tick leaves are the solved ones: the gap shrinks by `a` per
                // substep and does not turn over. The solve's tolerance, amplified by
                // `2 g T_up`, leaves about 0.1 % of the start gap.
                let gap_expected = a.powi(settings.substeps as i32);
                println!(
                    "UPWIND\t{cold_moles}\t{tick}\t{moved:.4}\t{expected:.4}\t{gap:.5}\t{gap_expected:.5}"
                );
                assert!(
                    (gap - gap_expected).abs() <= 0.01,
                    "{cold_moles} mol, {tick} s: pressure gap {gap} of the start after one tick, the balance implies {gap_expected}"
                );
            }
        }
    }

    /// The solve's tolerance holds in moles at a hot/cold border: a cell's pressure may be off by
    /// its mole tolerance times the coldest temperature next to it, the coldest the moles can come
    /// at. A walled-in nitrogen tile at 150 K beside one at 2500 K, mixing off, one 0.1 s tick,
    /// the cold tile at the higher pressure (100 mol beside 1, 1000 beside 10, 2000 beside 100):
    /// each tile ends within ten times its mole tolerance of the balance's closed form
    /// `g dp0 / (1 + 2 g T_up)` (four times at most today; with the tolerance taken from the hotter
    /// side's temperature the cold tile is off by fifteen to forty-four times).
    #[test]
    fn hot_cold_border_solves_to_the_mole_tolerance() {
        for (n_cold, n_hot) in [(100.0f32, 1.0f32), (1000.0, 10.0), (2000.0, 100.0)] {
            let mut settings = AirSettings::flux_for(FAST, 0.1);
            settings.mixing_share = 0.0;
            assert_eq!(settings.substeps, 1);
            let mut map = Map::new(settings);
            map.room(
                50,
                50,
                2,
                1,
                &gas_tile(AtmosMode::Sealed, &[(GAS_N2, n_cold)], 150.0),
            );
            map.set(
                51,
                50,
                &gas_tile(AtmosMode::Sealed, &[(GAS_N2, n_hot)], 2500.0),
            );
            let state = |map: &Map, x: i32| {
                let tile = map.get(x, 50);
                let moles = tile.gases.moles() as f64;
                (moles, moles * tile.temperature() as f64)
            };
            let ((cold_n0, cold_p0), (hot_n0, hot_p0)) = (state(&map, 50), state(&map, 51));
            let t_up = if hot_p0 > cold_p0 { 2500.0 } else { 150.0 };
            let g = border_conductance(settings.conductance, 150.0, 2500.0);
            // Moles from the hot tile to the cold one; negative the other way.
            let moved = g * (hot_p0 - cold_p0) / (1.0 + 2.0 * g * t_up);

            let stats = map.flow();
            assert!(!stats.fell_back, "{n_cold}/{n_hot} mol: {stats:?}");
            let (cold_n, hot_n) = (state(&map, 50).0, state(&map, 51).0);
            for (what, n, expected, n0) in [
                ("cold", cold_n, cold_n0 + moved, cold_n0),
                ("hot", hot_n, hot_n0 - moved, hot_n0),
            ] {
                assert!(
                    (n - expected).abs() <= 10.0 * tolerance(n0),
                    "{n_cold}/{n_hot} mol: the {what} tile holds {n} mol, the balance {expected}"
                );
            }
        }
    }

    /// A tile with gas but no positive or no finite temperature goes through the solve without
    /// harm: one at 0 K and one at -50 K inside a room of air (sinks), and one at 0 K and one at
    /// -100 K each next to two empty tiles (sources) are held at MINIMUM_TEMPERATURE_FOR_PRESSURE,
    /// so the sinks take air in and the sources pass gas on; one with NaN energy and one whose
    /// finite energy over a tiny heat capacity is an infinite temperature are left alone. Over 30
    /// ticks at 0.1 and 0.25 s: the solve converges every tick, no tile goes negative or
    /// non-finite, every gas stays as it was, and the two left alone are unchanged. With the cold
    /// tiles at 0 K the energy stays as it was too. With negative energy it is only never lost:
    /// a tile that passes gas on keeps at least 0 J (`pass_on`, as in 9ddbaae92a), so the total
    /// may rise by at most the negative energy there was.
    #[test]
    fn tile_without_a_positive_temperature_goes_through_the_solve() {
        for (tick, sink_temperature, source_temperature) in [
            (0.1f32, 0.0f32, 0.0f32),
            (0.25, 0.0, 0.0),
            (0.1, -50.0, -100.0),
            (0.25, -50.0, -100.0),
        ] {
            let mut map = Map::new(AirSettings::flux_for(FAST, tick));
            map.room(20, 20, 8, 5, &air());
            let at_temperature = |mut tile: Tile, temperature: f32| {
                tile.thermal_energy = temperature * tile.heat_capacity();
                tile
            };
            let (zero_sink, negative_sink) = ((22, 22), (25, 22));
            map.set(zero_sink.0, zero_sink.1, &at_temperature(air(), 0.0));
            map.set(
                negative_sink.0,
                negative_sink.1,
                &at_temperature(air(), sink_temperature),
            );
            let mut nan = air();
            nan.thermal_energy = f32::NAN;
            map.set(23, 24, &nan);
            let mut infinite = gas_tile(AtmosMode::Sealed, &[(GAS_N2, 1e-30)], 0.0);
            infinite.thermal_energy = 1e10;
            assert!(infinite.temperature().is_infinite() && infinite.thermal_energy.is_finite());
            map.set(26, 24, &infinite);
            let left_alone = [((23, 24), nan), ((26, 24), infinite)];
            let (zero_source, negative_source) = ((20, 30), (20, 33));
            for ((x, y), temperature) in
                [(zero_source, 0.0f32), (negative_source, source_temperature)]
            {
                map.room(x, y, 3, 1, &vacuum());
                map.set(
                    x,
                    y,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], temperature),
                );
            }
            let moles = |map: &Map, at: (i32, i32)| map.get(at.0, at.1).gases.moles();
            let start: Vec<f32> = [zero_sink, negative_sink, zero_source, negative_source]
                .iter()
                .map(|&at| moles(&map, at))
                .collect();
            // Every gas and the energy over the tiles that take part; the energy may be negative.
            let totals = |map: &Map, tick_n: usize| {
                let mut gases = [0.0f64; GAS_COUNT];
                let (mut energy, mut scale) = (0.0f64, 0.0f64);
                for &(x, y) in &map.cells {
                    let tile = map.get(x, y);
                    if left_alone.iter().any(|(at, _)| *at == (x, y)) {
                        continue;
                    }
                    for gas in 0..GAS_COUNT {
                        let v = tile.gases.values[gas];
                        assert!(
                            v.is_finite() && v >= 0.0,
                            "{tick} s tick {tick_n} ({x}, {y}): gas {gas} = {v}"
                        );
                        gases[gas] += v as f64;
                    }
                    assert!(
                        tile.thermal_energy.is_finite(),
                        "{tick} s tick {tick_n} ({x}, {y}): {tile:?}"
                    );
                    energy += tile.thermal_energy as f64;
                    scale += tile.thermal_energy.abs() as f64;
                }
                (gases, energy, scale)
            };
            let (gases0, energy0, scale0) = totals(&map, 0);
            // The negative energy on the map at the start, as a positive number.
            let negative0 = (scale0 - energy0) / 2.0;
            for n in 1..=30 {
                let stats = map.flow();
                assert!(!stats.fell_back, "{tick} s tick {n}: {stats:?}");
                let (gases, energy, _) = totals(&map, n);
                for gas in 0..GAS_COUNT {
                    assert_close(
                        gases[gas],
                        gases0[gas],
                        gases0[gas],
                        &format!("{tick} s tick {n} gas {gas}"),
                    );
                }
                let what = format!("{sink_temperature} K {tick} s tick {n} energy");
                if negative0 > 0.0 {
                    assert!(
                        energy >= energy0 - 1e-4 * scale0
                            && energy <= energy0 + negative0 + 1e-4 * scale0,
                        "{what}: {energy}, started at {energy0} with {negative0} below 0"
                    );
                } else {
                    assert_close(energy, energy0, scale0, &what);
                }
                for ((x, y), tile) in &left_alone {
                    let now = map.get(*x, *y);
                    assert!(
                        now.gases.values == tile.gases.values
                            && now.thermal_energy.to_bits() == tile.thermal_energy.to_bits(),
                        "{tick} s tick {n} ({x}, {y}) changed: {now:?}"
                    );
                }
                if n == 1 {
                    let now: Vec<f32> = [zero_sink, negative_sink, zero_source, negative_source]
                        .iter()
                        .map(|&at| moles(&map, at))
                        .collect();
                    println!(
                        "FLOOR\t{sink_temperature} K\t{tick} s\tafter tick 1: {start:?} -> {now:?} mol"
                    );
                    assert!(
                        now[0] > start[0] + 1.0 && now[1] > start[1] + 1.0,
                        "{tick} s: the sinks took in no air: {start:?} -> {now:?}"
                    );
                    assert!(
                        now[2] < start[2] - 1.0 && now[3] < start[3] - 1.0,
                        "{tick} s: the sources passed on no gas: {start:?} -> {now:?}"
                    );
                }
            }
        }
    }

    /// Still air under both models: a hot sealed tile cools, a hot no-decay tile does not, a
    /// uniform room on fire burns the same, and an exposed tile feeds its room with its own air,
    /// never above the environment's moles on the way.
    #[test]
    fn modes_and_reactions_match_legacy_in_still_air() {
        let build = |settings: AirSettings| {
            let mut map = Map::new(settings);
            let hot = gas_tile(AtmosMode::Sealed, &[(GAS_O2, 50.0)], 1000.0);
            map.room(10, 10, 1, 1, &hot);
            let no_decay = gas_tile(AtmosMode::NoDecay, &[(GAS_O2, 50.0)], 1000.0);
            map.room(20, 10, 1, 1, &no_decay);
            let fire = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_O2, 40.0), (GAS_PLASMA, 20.0)],
                1000.0,
            );
            map.room(30, 10, 5, 5, &fire);
            map
        };
        let (flux, legacy) = (build(AirSettings::flux(FAST)), build(AirSettings::legacy()));
        flux.tick();
        legacy.tick();
        for &(x, y) in &flux.cells {
            let (a, b) = (flux.get(x, y), legacy.get(x, y));
            for gas in 0..GAS_COUNT {
                let (va, vb) = (a.gases.values[gas], b.gases.values[gas]);
                assert!(
                    (va - vb).abs() <= 1e-4 * vb.abs().max(1.0),
                    "({x}, {y}) gas {gas}"
                );
            }
            let (ea, eb) = (a.thermal_energy, b.thermal_energy);
            assert!(
                (ea - eb).abs() <= 1e-4 * eb.abs().max(1.0),
                "({x}, {y}) energy"
            );
            let (fa, fb) = (a.fuel_burnt, b.fuel_burnt);
            assert!(
                (fa - fb).abs() <= 1e-4 * fb.abs().max(1.0),
                "({x}, {y}) fuel"
            );
        }
        assert!(
            flux.get(10, 10).temperature() < flux.get(20, 10).temperature() - 0.1,
            "the sealed tile did not cool more than the no-decay one"
        );
        assert!(flux.get(32, 12).fuel_burnt > 0.0, "the fire did not burn");

        // Exposed to an environment of nitrogen: a vacuum room fills with it. A hot environment
        // checks that its flux is turned into moles at its own temperature.
        for environment_temperature in [T20C, 1000.0] {
            let mut map = Map::new(AirSettings::flux(FAST));
            let environment = gas_tile(
                AtmosMode::Sealed,
                &[(GAS_N2, 100.0)],
                environment_temperature,
            );
            let id = map.buffers.create_environment(environment);
            map.room(10, 10, 4, 4, &vacuum());
            let mut exposed = vacuum();
            exposed.mode = AtmosMode::ExposedTo { environment_id: id };
            map.set(14, 12, &exposed);
            for n in 0..40 {
                map.tick();
                // The environment sends moles, not its pressure: no tile it feeds holds more than it.
                for &(x, y) in &map.cells {
                    let moles = map.get(x, y).gases.moles();
                    assert!(
                        moles <= 101.0,
                        "{environment_temperature} K, tick {n} ({x}, {y}): {moles} mol"
                    );
                }
            }
            for &(x, y) in &map.cells {
                let tile = map.get(x, y);
                assert!(
                    (tile.gases.n2() - 100.0).abs() < 1.0,
                    "{environment_temperature} K ({x}, {y}) {}",
                    tile.gases.n2()
                );
                // Sealed tiles lose a little heat each tick, so a hot room ends just under its source.
                assert!(
                    (tile.temperature() - environment_temperature).abs()
                        < (0.01 * environment_temperature).max(1.0),
                    "{environment_temperature} K ({x}, {y}): {} K",
                    tile.temperature()
                );
            }
        }
    }

    /// A frozen level is left exactly as it is, and space tiles never hold air.
    #[test]
    fn frozen_level_and_space_tiles() {
        let (map, _) = vent_map("room10", AirSettings::flux(FAST));
        map.tick();
        map.set_frozen(true);
        let before: Vec<Tile> = (0..MAP_SIZE * MAP_SIZE)
            .map(|i| map.get((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32))
            .collect();
        for _ in 0..3 {
            map.tick();
        }
        for (i, tile) in before.iter().enumerate() {
            let now = map.get((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32);
            assert_eq!(
                now.gases.values, tile.gases.values,
                "frozen tile {i} changed"
            );
            assert_eq!(now.thermal_energy.to_bits(), tile.thermal_energy.to_bits());
            assert_eq!(now.wind, tile.wind);
        }
        map.set_frozen(false);
        for _ in 0..3 {
            map.tick();
            let active = map.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            for i in 0..MAP_SIZE * MAP_SIZE {
                let tile = level.get_tile(i);
                if tile.mode == AtmosMode::Space {
                    assert_eq!(tile.gases.moles(), 0.0, "space tile {i} holds air");
                }
            }
        }
    }

    /// With a pass cap the solve can't meet, the level falls back to the legacy solver for that
    /// tick: the result is exactly the legacy tick's, and the fallback is counted.
    #[test]
    fn capped_solve_falls_back_to_legacy() {
        simulate::flow_order::FIXED.set(true);
        let capped = AirSettings {
            max_passes: 2,
            ..AirSettings::flux(FAST)
        };
        let (flux, _) = vent_map("hall30", capped);
        let (legacy, _) = vent_map("hall30", AirSettings::legacy());
        for tick in 0..5 {
            let fallbacks = FLUX_FALLBACKS.load(Relaxed);
            let stats = flux.flow();
            legacy.flow();
            assert!(
                stats.fell_back && stats.passes == 2,
                "tick {tick}: {stats:?}"
            );
            assert!(
                FLUX_FALLBACKS.load(Relaxed) > fallbacks,
                "fallback not counted"
            );
            for i in 0..MAP_SIZE * MAP_SIZE {
                let (x, y) = ((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32);
                let (a, b) = (flux.get(x, y), legacy.get(x, y));
                assert_eq!(a.gases.values, b.gases.values, "tick {tick} ({x}, {y})");
                assert_eq!(a.thermal_energy.to_bits(), b.thermal_energy.to_bits());
                assert_eq!(a.wind, b.wind, "tick {tick} ({x}, {y}) wind");
            }
        }
        // The default cap leaves room: the same hall converges well under it.
        let (map, _) = vent_map("hall30", AirSettings::flux(FAST));
        let stats = map.flow();
        assert!(
            !stats.fell_back && stats.passes < FLUX_MAX_PASSES / 2,
            "{stats:?}"
        );
    }

    /// Switching the model between ticks, flux -> legacy -> flux, on a venting room: the air keeps
    /// venting and stays finite and non-negative.
    #[test]
    fn switching_models_mid_run() {
        let (mut map, _) = vent_map("hall30", AirSettings::flux(SLOW));
        let mut last = map.totals().0.iter().sum::<f64>();
        for settings in [
            AirSettings::flux(SLOW),
            AirSettings::legacy(),
            AirSettings::flux(FAST),
        ] {
            map.settings = settings;
            for _ in 0..5 {
                map.tick();
                let now = map.totals().0.iter().sum::<f64>();
                assert!(now < last, "{:?}: {now} not below {last}", settings.model);
                last = now;
            }
        }
    }

    /// Held by the tests that set the server's air settings.
    static AIR_CONTROL_TESTS: Mutex<()> = Mutex::new(());

    /// The API sets the model and the scales for the next tick, clamps them, keeps the ones it is not
    /// given and refuses nonsense whole.
    #[test]
    fn api_sets_air_model() {
        let _guard = AIR_CONTROL_TESTS
            .lock()
            .unwrap_or_else(PoisonError::into_inner);
        internal_set_air_model(0.0, Some(0.5), Some(0.75), Some(0.25)).unwrap();
        assert_eq!(internal_get_air_model()[..4], [0.0, 0.5, 0.75, 0.25]);
        let settings = AirSettings::current(0.15);
        assert_eq!(settings.model, AirModel::Legacy);
        // Per game second, scaled by the tick length.
        let expected = AirSettings::flux_for(scales(0.5, 0.75, 0.25), 0.15);
        assert_eq!(settings.vent_conductance, 115.0 * 0.15f32 as f64);
        assert_eq!(settings.conductance, expected.conductance);
        assert_eq!(settings.mixing_share, expected.mixing_share);
        internal_set_air_model(1.0, Some(1000.0), Some(1000.0), Some(1000.0)).unwrap();
        assert_eq!(internal_get_air_model()[..4], [1.0, 3.65, 1.5, 1.0]);
        assert_eq!(AirSettings::current(0.15).model, AirModel::Flux);
        internal_set_air_model(1.0, Some(-5.0), Some(-5.0), Some(-5.0)).unwrap();
        assert_eq!(internal_get_air_model()[..4], [1.0, 0.25, 0.25, 0.0]);
        // One not given keeps its value.
        internal_set_air_model(1.0, Some(2.0), None, None).unwrap();
        assert_eq!(internal_get_air_model()[..4], [1.0, 2.0, 0.25, 0.0]);
        internal_set_air_model(1.0, None, Some(1.25), None).unwrap();
        assert_eq!(internal_get_air_model()[..4], [1.0, 2.0, 1.25, 0.0]);
        internal_set_air_model(1.0, None, None, Some(0.5)).unwrap();
        assert_eq!(internal_get_air_model()[..4], [1.0, 2.0, 1.25, 0.5]);
        // A bad model or scale is refused and changes nothing, the good ones beside it included. A
        // cast would read a NaN model as 0, legacy.
        let good = Some(0.75);
        for bad in [f32::NAN, f32::INFINITY, f32::NEG_INFINITY] {
            for given in [
                (0.0, Some(bad), good, good),
                (0.0, good, Some(bad), good),
                (0.0, good, good, Some(bad)),
                (bad, good, good, good),
                (0.5, good, good, good),
                (1.7, good, good, good),
                (2.0, None, None, None),
            ] {
                assert!(
                    internal_set_air_model(given.0, given.1, given.2, given.3).is_err(),
                    "{given:?}"
                );
                assert_eq!(
                    internal_get_air_model()[..4],
                    [1.0, 2.0, 1.25, 0.5],
                    "{given:?}"
                );
            }
        }
        internal_set_air_model(1.0, Some(1.0), Some(1.0), Some(1.0)).unwrap();
    }

    /// A tick that starts while BYOND changes the settings gets the old ones or the new ones, never
    /// a mix.
    #[test]
    fn a_tick_gets_one_whole_setting() {
        let _guard = AIR_CONTROL_TESTS
            .lock()
            .unwrap_or_else(PoisonError::into_inner);
        let slow = [0.0, 0.25, 0.25, 0.0];
        let fast = [1.0, 3.65, 1.5, 1.0];
        let set =
            |v: [f32; 4]| internal_set_air_model(v[0], Some(v[1]), Some(v[2]), Some(v[3])).unwrap();
        let key = |s: AirSettings| {
            let legacy = s.model == AirModel::Legacy;
            (legacy, s.vent_conductance, s.conductance, s.mixing_share)
        };
        set(slow);
        let slow_key = key(AirSettings::current(0.1));
        set(fast);
        let fast_key = key(AirSettings::current(0.1));
        let done = std::sync::atomic::AtomicBool::new(false);
        let start = Barrier::new(2);
        let seen = std::thread::scope(|scope| {
            let reader = scope.spawn(|| {
                let mut seen = [0usize; 3];
                start.wait();
                // Reads until both settings came up, so a late thread can't fail the test.
                while seen.iter().sum::<usize>() < 200_000 || seen[0] == 0 || seen[1] == 0 {
                    let got = key(AirSettings::current(0.1));
                    seen[if got == slow_key {
                        0
                    } else if got == fast_key {
                        1
                    } else {
                        2
                    }] += 1;
                }
                done.store(true, Relaxed);
                seen
            });
            start.wait();
            while !done.load(Relaxed) {
                set(slow);
                set(fast);
            }
            reader.join().unwrap()
        });
        internal_set_air_model(1.0, Some(1.0), Some(1.0), Some(1.0)).unwrap();
        assert_eq!(seen[2], 0, "{} ticks mixed two settings", seen[2]);
    }

    /// The moles of a tile, f64.
    fn moles_at(map: &Map, x: i32, y: i32) -> f64 {
        map.get(x, y).gases.moles() as f64
    }

    /// The wind is the flow. Over one flow phase each tile's change in moles is what the winds
    /// on its four borders, times the tick's length, carried in (mixing swaps equal moles), and the
    /// border to the hole carries the moles `FlowStats::vented` counts. Rooms with the hole east
    /// and west, so the borders written for a move towards -X are checked too; one and two
    /// substeps.
    #[test]
    fn wind_is_the_flow_per_second() {
        for (scenario, vent, dt, west) in [
            ("room10", FAST, 0.15f32, false),
            ("hall30", SLOW, 0.1, true),
            ("room10", SLOW, 0.25, true),
            ("corr100", FAST, 0.2, false),
        ] {
            let settings = AirSettings::flux_for(vent, dt);
            let (map, mut hole) = vent_map(scenario, settings);
            if west {
                map.set(hole.0, hole.1, &wall());
                hole = (99, hole.1);
                map.set(hole.0, hole.1, &Tile::new());
            }
            let inner = if west {
                (100, hole.1)
            } else {
                (hole.0 - 1, hole.1)
            };
            let (x0, x1) = (98, map.cells.iter().map(|c| c.0).max().unwrap() + 2);
            let (y0, y1) = (98, map.cells.iter().map(|c| c.1).max().unwrap() + 2);
            for tick in 1..=6 {
                let mut before = std::collections::HashMap::new();
                for x in x0..=x1 {
                    for y in y0..=y1 {
                        before.insert((x, y), moles_at(&map, x, y));
                    }
                }
                let stats = map.flow();
                let wind = |x: i32, y: i32, axis: usize| map.get(x, y).wind[axis] as f64;
                for x in x0 + 1..x1 {
                    for y in y0 + 1..y1 {
                        if map.get(x, y).mode == AtmosMode::Space {
                            continue;
                        }
                        let came = (wind(x - 1, y, AXIS_X) - wind(x, y, AXIS_X)
                            + wind(x, y - 1, AXIS_Y)
                            - wind(x, y, AXIS_Y))
                            * dt as f64;
                        let changed = moles_at(&map, x, y) - before[&(x, y)];
                        assert!(
                            (changed - came).abs() <= 2e-3 + 1e-4 * changed.abs(),
                            "{scenario} {dt} s tick {tick} ({x}, {y}): moles changed by {changed}, the winds brought {came}"
                        );
                    }
                }
                let vented: f64 = stats.vented.iter().sum();
                let out = if west {
                    -wind(hole.0, hole.1, AXIS_X)
                } else {
                    wind(inner.0, inner.1, AXIS_X)
                } * dt as f64;
                assert!(
                    vented > 0.0 && (out - vented).abs() <= 1e-4 * vented,
                    "{scenario} {dt} s tick {tick}: the hole's wind carried {out}, {vented} vented"
                );
            }
        }
    }

    /// The wind is per game second. On a tick of one substep the hole's border carries the
    /// vent conductance per game second times the moles the tile beside it keeps (the implicit
    /// solve's flux), at any tick length; and the hole's wind after 1.2 game seconds is within
    /// 10 % at 0.1, 0.15 and 0.2 s ticks (two substeps).
    #[test]
    fn wind_is_per_game_second() {
        let mut at = Vec::new();
        for dt in [0.1f32, 0.15, 0.2] {
            let (map, hole) = vent_map("room10", AirSettings::flux_for(SLOW, dt));
            let ticks = (1.2 / dt).round() as usize;
            let mut wind = 0.0;
            for tick in 1..=ticks {
                map.flow();
                wind = map.get(hole.0 - 1, hole.1).wind[AXIS_X];
                if dt <= FLUX_SUBSTEP_SECONDS_MAX {
                    let kept = map.get(hole.0 - 1, hole.1).gases.moles();
                    let rate = wind / kept;
                    assert!(
                        (rate - FLUX_VENT_CONDUCTANCE).abs() <= 1e-3 * FLUX_VENT_CONDUCTANCE,
                        "{dt} s tick {tick}: the hole's wind is {rate} times the moles kept"
                    );
                }
            }
            println!("WINDSEC\t{dt}\t{wind}");
            at.push(wind);
        }
        let (low, high) = (
            at.iter().cloned().fold(f32::MAX, f32::min),
            at.iter().cloned().fold(0.0, f32::max),
        );
        assert!(
            low > 0.0 && high <= 1.1 * low,
            "hole wind after 1.2 s: {at:?}"
        );
    }

    /// Still air has no wind, exactly 0, so their chunks can go quiet in `post_process`. A sealed room of still
    /// air beside a room that vents through a hole in its west wall (the hole's own border carries
    /// the wind there) has none on any tile, tick after tick. Once the hole is walled, the border
    /// has none on the next tick. The vented room keeps a little wind for a long time: the vent
    /// leaves it a checkerboard of temperatures, and its gas keeps moving while the heat mixes.
    #[test]
    fn still_air_has_no_wind() {
        for dt in [0.15f32, 0.25] {
            let mut map = Map::new(AirSettings::flux_for(SLOW, dt));
            map.room(100, 100, 10, 10, &air());
            map.room(130, 100, 10, 10, &air());
            let hole = (99, 104);
            map.set(hole.0, hole.1, &Tile::new());
            let still_room = |map: &Map| {
                let active = map.buffers.get_active().read().unwrap();
                let level = active.0[0].read().unwrap();
                let mut windy = 0;
                for x in 129..=140 {
                    for y in 99..=110 {
                        let i = ZLevel::maybe_get_index(x, y).unwrap();
                        windy += (level.get_tile(i).wind != [0.0, 0.0]) as usize;
                    }
                }
                windy
            };
            for tick in 0..5 {
                map.tick();
                assert_eq!(still_room(&map), 0, "{dt} s tick {tick}");
            }
            let vent = map.get(hole.0, hole.1).wind[AXIS_X];
            assert!(vent < 0.0, "{dt} s");
            map.set(hole.0, hole.1, &wall());
            map.tick();
            assert_eq!(map.get(hole.0, hole.1).wind, [0.0, 0.0], "{dt} s");
            let mut peak = 0.0f32;
            for tick in 0..200 {
                map.tick();
                assert_eq!(still_room(&map), 0, "{dt} s tick {tick} after the wall");
                let active = map.buffers.get_active().read().unwrap();
                let level = active.0[0].read().unwrap();
                peak = (0..TILES)
                    .map(|i| level.get_tile(i).wind)
                    .fold(0.0, |m, w| m.max(w[0].abs()).max(w[1].abs()));
            }
            println!("STILL\t{dt}\tvent {vent}\tafter 200 ticks {peak}");
        }
    }

    /// The legacy model keeps today's wind, report and WIND flag. Its wind is eased from the
    /// start-of-tick pressures and wind, +/-WIND_STRENGTH at space borders, 0 across walls, bit
    /// for bit; each tile reports 0.5 times its outgoing wind times its pressure, WIND above 1.
    /// A flux tick that falls back to legacy with a flux wind of thousands on its tiles keeps every
    /// gas finite and the moles where they were (legacy eases from the wind clamped to its range).
    #[test]
    fn legacy_wind_unchanged() {
        simulate::flow_order::FIXED.set(true);
        let (map, _) = vent_map("room10", AirSettings::legacy());
        let region = |f: &mut dyn FnMut(i32, i32)| {
            for x in 97..113 {
                for y in 97..113 {
                    f(x, y);
                }
            }
        };
        for tick in 1..=8 {
            let mut start = std::collections::HashMap::new();
            region(&mut |x, y| {
                start.insert((x, y), map.get(x, y));
            });
            map.flow();
            region(&mut |x, y| {
                let tile = map.get(x, y);
                let me = &start[&(x, y)];
                for (axis, (dx, dy)) in AXES.iter().enumerate() {
                    let Some(other) = start.get(&(x + dx, y + dy)) else {
                        continue;
                    };
                    let space = (me.mode == AtmosMode::Space, other.mode == AtmosMode::Space);
                    let expected = if tile.wall[axis] {
                        0.0
                    } else if space.0 || space.1 {
                        match space {
                            (true, false) => -WIND_STRENGTH,
                            (false, true) => WIND_STRENGTH,
                            _ => 0.0,
                        }
                    } else {
                        let (mine, theirs) = (me.pressure(), other.pressure());
                        if mine + theirs <= 0.0 {
                            0.0
                        } else {
                            let bias = 2.0 * (mine / (mine + theirs)) - 1.0;
                            let last = me.wind[axis];
                            (last + WIND_ACCELERATION * (bias * WIND_STRENGTH - last))
                                .clamp(-MAX_WIND, MAX_WIND)
                        }
                    };
                    assert_eq!(
                        tile.wind[axis].to_bits(),
                        expected.to_bits(),
                        "tick {tick} ({x}, {y}) axis {axis}: wind {}, today's {expected}",
                        tile.wind[axis]
                    );
                }
            });
        }
        // The report, on full ticks.
        let (map, _) = vent_map("hall30", AirSettings::legacy());
        let mut flagged = 0;
        for tick in 1..=20 {
            let reported = map.tick();
            for x in 98..133 {
                for y in 98..133 {
                    let tile = map.get(x, y);
                    if tile.mode == AtmosMode::Space {
                        continue;
                    }
                    let out = |mine: f32, theirs: f32| {
                        let mut w: f32 = 0.0;
                        if mine > 0.0 {
                            w += mine * BYOND_WIND_MULTIPLIER;
                        }
                        if theirs < 0.0 {
                            w += theirs * BYOND_WIND_MULTIPLIER;
                        }
                        w
                    };
                    let p = tile.pressure();
                    let wx = out(tile.wind[AXIS_X], map.get(x - 1, y).wind[AXIS_X]) * p;
                    let wy = out(tile.wind[AXIS_Y], map.get(x, y - 1).wind[AXIS_Y]) * p;
                    let windy = wx * wx + wy * wy > 1.0;
                    let at = reported
                        .iter()
                        .find(|t| (t.coords.x() as i32 - 1, t.coords.y() as i32 - 1) == (x, y));
                    match at {
                        Some(t) => {
                            assert_eq!(
                                (t.wind_x.to_bits(), t.wind_y.to_bits()),
                                (wx.to_bits(), wy.to_bits()),
                                "tick {tick} ({x}, {y})"
                            );
                            assert_eq!(
                                t.reasons.contains(ReasonFlags::WIND),
                                windy,
                                "tick {tick} ({x}, {y})"
                            );
                        }
                        None => assert!(!windy, "tick {tick} ({x}, {y}) not reported"),
                    }
                    flagged += windy as usize;
                }
            }
        }
        assert!(flagged > 0);
        // A fallback with a flux wind on every tile: half a sealed room at twice the pressure.
        let capped = AirSettings {
            max_passes: 2,
            ..AirSettings::flux(FAST)
        };
        let mut map = Map::new(capped);
        map.room(100, 100, 20, 20, &air());
        let mut dense = air();
        for gas in 0..GAS_COUNT {
            dense.gases.values[gas] *= 2.0;
        }
        dense.gases.set_dirty();
        dense.thermal_energy *= 2.0;
        for x in 100..110 {
            for y in 100..120 {
                map.set(x, y, &dense);
            }
        }
        for x in 99..=120 {
            for y in 99..=120 {
                let mut tile = map.get(x, y);
                tile.wind = if (x + y) % 2 == 0 {
                    [1e4, -1e4]
                } else {
                    [-1e4, 1e4]
                };
                map.set(x, y, &tile);
            }
        }
        // The same room with legacy's own top wind: a fallback eases from that, bit for bit.
        let mut twin = Map::new(capped);
        twin.room(100, 100, 20, 20, &air());
        for x in 99..=120 {
            for y in 99..=120 {
                let mut tile = map.get(x, y);
                tile.wind = tile.wind.map(|w| w.signum() * WIND_STRENGTH);
                twin.set(x, y, &tile);
            }
        }
        let (gases, _) = map.totals();
        for tick in 0..3 {
            let stats = map.flow();
            assert!(stats.fell_back, "tick {tick}: {stats:?}");
            assert!(twin.flow().fell_back, "tick {tick}");
            for x in 99..=120 {
                for y in 99..=120 {
                    let (tile, theirs) = (map.get(x, y), twin.get(x, y));
                    for gas in 0..GAS_COUNT {
                        let value = tile.gases.values[gas];
                        assert!(
                            value.is_finite(),
                            "tick {tick} ({x}, {y}) gas {gas}: {value}"
                        );
                        assert_eq!(value.to_bits(), theirs.gases.values[gas].to_bits());
                    }
                    assert!(tile.thermal_energy.is_finite(), "tick {tick} ({x}, {y})");
                    assert_eq!(
                        tile.thermal_energy.to_bits(),
                        theirs.thermal_energy.to_bits()
                    );
                    assert_eq!(tile.wind.map(f32::to_bits), theirs.wind.map(f32::to_bits));
                }
            }
            // Legacy's relaxation is not exact at its top wind; the twin shows it is legacy's own.
            let (now, _) = map.totals();
            let drift: Vec<f64> = (0..GAS_COUNT)
                .map(|gas| (now[gas] - gases[gas]) / gases[gas].max(1.0))
                .collect();
            println!("FALLBACKDRIFT\t{tick}\t{drift:?}");
        }
        simulate::flow_order::FIXED.set(false);
    }

    /// The wind is output only. Full ticks of three venting rooms at three tick lengths, with
    /// the wind written and without (`NO_WIND`): every tile's gases and thermal energy match bit
    /// for bit, though the reports and the `post_process` chunk skip differ.
    #[test]
    fn wind_moves_no_gas() {
        struct Off;
        impl Drop for Off {
            fn drop(&mut self) {
                NO_WIND.set(false);
            }
        }
        for scenario in ["room10", "hall30", "corr100"] {
            for dt in [0.1f32, 0.15, 0.25] {
                let settings = AirSettings::flux_for(SLOW, dt);
                let (with, hole) = vent_map(scenario, settings);
                let (without, _) = vent_map(scenario, settings);
                for tick in 0..60 {
                    with.tick();
                    {
                        let _off = Off;
                        NO_WIND.set(true);
                        without.tick();
                    }
                    let a = with.buffers.get_active().read().unwrap();
                    let b = without.buffers.get_active().read().unwrap();
                    let (a, b) = (a.0[0].read().unwrap(), b.0[0].read().unwrap());
                    for i in 0..TILES {
                        let (ta, tb) = (a.get_tile(i), b.get_tile(i));
                        assert!(
                            ta.gases.values.map(f32::to_bits) == tb.gases.values.map(f32::to_bits)
                                && ta.thermal_energy.to_bits() == tb.thermal_energy.to_bits(),
                            "{scenario} {dt} s tick {tick} tile {i}"
                        );
                    }
                    if tick == 5 {
                        let inner = index(hole.0 - 1, hole.1);
                        assert!(a.get_tile(inner).wind != [0.0, 0.0]);
                        assert!(b.get_tile(inner).wind == [0.0, 0.0]);
                    }
                }
            }
        }
    }

    /// The WIND flag. A 30x30 hall venting at 230 per second through one tile, 8 game seconds
    /// at 0.1, 0.15 and 0.2 s ticks: each tile reports its outgoing flow in tiles of standard air
    /// per second and is WIND exactly when its dynamic pressure, flow^2 * MOLES_CELLSTANDARD /
    /// moles, is at least WIND_REPORT_Q; no tick flags more than 80 tiles (the peak measured when the threshold was
    /// set) plus 10 %. Prints the peak per tick length with `--nocapture`.
    #[test]
    fn wind_report_is_the_dynamic_pressure() {
        for dt in [0.1f32, 0.15, 0.2] {
            let (map, _) = vent_map("hall30", AirSettings::flux_for(SLOW, dt));
            let mut most = 0;
            for tick in 1..=(8.0 / dt).round() as usize {
                let reported = map.tick();
                let mut count = 0;
                for x in 99..=131 {
                    for y in 99..=131 {
                        let tile = map.get(x, y);
                        if tile.mode == AtmosMode::Space {
                            continue;
                        }
                        let out = |mine: f32, theirs: f32| mine.max(0.0) + theirs.min(0.0);
                        let fx = out(tile.wind[AXIS_X], map.get(x - 1, y).wind[AXIS_X])
                            / MOLES_CELLSTANDARD;
                        let fy = out(tile.wind[AXIS_Y], map.get(x, y - 1).wind[AXIS_Y])
                            / MOLES_CELLSTANDARD;
                        let q = (fx * fx + fy * fy) * MOLES_CELLSTANDARD
                            / tile.gases.moles().max(WIND_REPORT_MOLES_MIN);
                        let windy = q >= WIND_REPORT_Q;
                        let at = reported
                            .iter()
                            .find(|t| (t.coords.x() as i32 - 1, t.coords.y() as i32 - 1) == (x, y));
                        let flagged = at.is_some_and(|t| t.reasons.contains(ReasonFlags::WIND));
                        // Within float error of the floor either way is right.
                        if (q - WIND_REPORT_Q).abs() > 1e-3 * WIND_REPORT_Q {
                            assert_eq!(flagged, windy, "{dt} s tick {tick} ({x}, {y}): q {q}");
                        }
                        if let Some(t) = at.filter(|_| flagged) {
                            assert!(
                                (t.wind_x - fx).abs() <= 1e-5 * fx.abs().max(1.0)
                                    && (t.wind_y - fy).abs() <= 1e-5 * fy.abs().max(1.0),
                                "{dt} s tick {tick} ({x}, {y}): reported ({}, {}), flow ({fx}, {fy})",
                                t.wind_x,
                                t.wind_y
                            );
                        }
                        count += flagged as usize;
                    }
                }
                most = most.max(count);
            }
            println!("WINDQ\t{dt}\tpeak {most}");
            assert!(
                most > 0 && most <= 88,
                "{dt} s: {most} WIND tiles at the peak"
            );
        }
    }

    /// Heat crosses between two still rooms at today's rate: a 10x10 room, its west half warmer than
    /// its east half at the same pressure (so no bulk flow; the cold half holds more moles), flow
    /// phase only. Each tick the cold half's temperature rise (summed over its tiles) is within
    /// 10 % of legacy's, and the flux model keeps the energy exact. The energy each half gains is
    /// printed too.
    #[test]
    fn heat_spreads_at_todays_rate_in_still_air() {
        println!("HEAT\tcase\tmodel\ttick\tcold_rise_K\tcold_energy_gain\thot_energy_loss");
        // A small gap keeps legacy's wind (it grows with the pressure bias) out of the comparison;
        // the large one is printed only.
        for (case, warm, cool, check) in [
            ("310/290", 310.0, 290.0, true),
            ("1000/300", 1000.0, 300.0, false),
        ] {
            let mut rises = Vec::new();
            for settings in [AirSettings::legacy(), AirSettings::flux(FAST)] {
                let mut map = Map::new(settings);
                map.room(
                    60,
                    60,
                    10,
                    10,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], warm),
                );
                let cold: Vec<(i32, i32)> =
                    map.cells.iter().copied().filter(|c| c.0 >= 65).collect();
                for &(x, y) in &cold {
                    let moles = 100.0 * warm / cool;
                    map.set(x, y, &gas_tile(AtmosMode::Sealed, &[(GAS_N2, moles)], cool));
                }
                let hot: Vec<(i32, i32)> = map.cells.iter().copied().filter(|c| c.0 < 65).collect();
                let energy = |cells: &[(i32, i32)]| -> f64 {
                    cells
                        .iter()
                        .map(|c| map.get(c.0, c.1).thermal_energy as f64)
                        .sum()
                };
                let (cold0, hot0) = (energy(&cold), energy(&hot));
                let mut rise = Vec::new();
                for tick in 1..=5 {
                    map.flow();
                    let (c, h) = (energy(&cold) - cold0, hot0 - energy(&hot));
                    let r: f64 = cold
                        .iter()
                        .map(|c| (map.get(c.0, c.1).temperature() - cool) as f64)
                        .sum();
                    println!(
                        "HEAT\t{case}\t{:?}\t{tick}\t{r:.3}\t{c:.1}\t{h:.1}",
                        settings.model
                    );
                    if settings.model == AirModel::Flux {
                        assert_close(c, h, cold0 + hot0, "flux energy");
                    }
                    rise.push(r);
                }
                rises.push(rise);
            }
            if check {
                for tick in 0..5 {
                    let (legacy, flux) = (rises[0][tick], rises[1][tick]);
                    assert!(
                        legacy > 0.0 && (flux - legacy).abs() <= 0.1 * legacy,
                        "{case} tick {}: flux warmed the cold half by {flux} K, legacy {legacy} K",
                        tick + 1
                    );
                }
            }
        }
    }

    /// The room of heat_spreads_at_todays_rate_in_still_air with equal moles instead: both
    /// halves hold the same moles, so the 310 K half is at a 7 % higher pressure than the 290 K one
    /// and pushes gas into it. Flow phase only, at 0.1, 0.15 and 0.25 s ticks: the pressure gap is
    /// under 1 % within 0.25 game seconds and only shrinks until then; after that heat moving into
    /// the cool half, which now holds more gas, keeps it slightly negative (a slow drift back, at
    /// most 0.13 % at 0.25 s ticks), never below -0.2 % nor above 0.1 %. Every tile stays
    /// between the two starting temperatures, moles and energy stay exact, and the cool half ends
    /// with more moles than it started with.
    #[test]
    fn equal_moles_warm_half_pushes_gas_into_cool_half() {
        for tick in [0.1f32, 0.15, 0.25] {
            let mut map = Map::new(AirSettings::flux_for(FAST, tick));
            map.room(
                60,
                60,
                10,
                10,
                &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 310.0),
            );
            let cool: Vec<(i32, i32)> = map.cells.iter().copied().filter(|c| c.0 >= 65).collect();
            for &(x, y) in &cool {
                map.set(
                    x,
                    y,
                    &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], 290.0),
                );
            }
            let warm: Vec<(i32, i32)> = map.cells.iter().copied().filter(|c| c.0 < 65).collect();
            let gap = |map: &Map| {
                let (cp, _) = room_state(map, &cool);
                let (wp, _) = room_state(map, &warm);
                (wp - cp) / ((wp + cp) / 2.0)
            };
            let (_, cool_n0) = room_state(&map, &cool);
            let (gases0, energy0) = map.totals();
            let total0: f64 = gases0.iter().sum();
            let mut last = gap(&map);
            let mut equal_at = 0.0f64;
            for n in 1..=(10.0 / tick).round() as usize {
                map.flow();
                let now = gap(&map);
                let cap = if equal_at > 0.0 { 1e-3 } else { last + 1e-3 };
                assert!(
                    now >= -2e-3 && now <= cap,
                    "{tick} s, tick {n}: gap {now} after {last}"
                );
                if equal_at == 0.0 && now <= 0.01 {
                    equal_at = n as f64 * tick as f64;
                }
                last = now;
                for &(x, y) in warm.iter().chain(&cool) {
                    let t = map.get(x, y).temperature();
                    assert!(
                        (290.0 - 1e-3..=310.0 + 1e-3).contains(&t),
                        "{tick} s, tick {n}: ({x}, {y}) at {t} K"
                    );
                }
                let (gases, energy) = map.totals();
                assert_close(gases.iter().sum(), total0, total0, "moles");
                assert_close(energy, energy0, energy0, "energy");
            }
            let (_, cool_n) = room_state(&map, &cool);
            assert!(
                equal_at > 0.0 && equal_at <= 0.25 + 1e-6 && cool_n > cool_n0,
                "{tick} s: gap under 1 % at {equal_at} s, cool half {cool_n} mol from {cool_n0}"
            );
        }
    }

    /// Mixing never takes a tile past the other side's temperature, nor leaves it colder (or hotter)
    /// than both, even between gases of very different heat capacity, and keeps the energy.
    #[test]
    fn mixing_heat_stays_between_the_two_temperatures() {
        let mut map = Map::new(AirSettings::flux(FAST));
        let cold = gas_tile(AtmosMode::Sealed, &[(GAS_PLASMA, 100.0)], 100.0);
        let hot = gas_tile(AtmosMode::Sealed, &[(GAS_O2, 100.0)], 2000.0);
        map.room(40, 40, 2, 1, &cold);
        map.set(41, 40, &hot);
        let (_, energy0) = map.totals();
        for _ in 0..20 {
            map.flow();
            let (a, b) = (map.get(40, 40).temperature(), map.get(41, 40).temperature());
            assert!(
                a >= 100.0 - 1e-3 && a <= b + 1e-3 && b <= 2000.0 + 1e-3,
                "{a} {b}"
            );
        }
        let (_, energy) = map.totals();
        assert_close(energy, energy0, energy0, "energy");
    }

    /// A tile whose moles or energy are not finite is left alone: its neighbours stay finite and
    /// the room vents around it.
    #[test]
    fn non_finite_tile_does_not_spread() {
        for settings in [AirSettings::flux(FAST), AirSettings::flux(SLOW)] {
            let mut map = Map::new(settings);
            map.room(30, 30, 12, 8, &air());
            map.set(42, 33, &Tile::new());
            let mut bad_energy = air();
            bad_energy.thermal_energy = f32::NAN;
            map.set(35, 33, &bad_energy);
            let mut bad_gas = air();
            bad_gas.gases.values[GAS_N2] = f32::INFINITY;
            bad_gas.gases.set_dirty();
            map.set(38, 35, &bad_gas);
            for tick in 1..=5 {
                map.flow();
                for &(x, y) in &map.cells {
                    if (x, y) == (35, 33) || (x, y) == (38, 35) {
                        continue;
                    }
                    let tile = map.get(x, y);
                    assert!(
                        tile.gases.values.iter().all(|v| v.is_finite())
                            && tile.thermal_energy.is_finite()
                            && tile.wind.iter().all(|w| w.is_finite()),
                        "tick {tick} ({x}, {y}): {tile:?}"
                    );
                }
            }
            assert!(map.get(41, 33).gases.moles() < air().gases.moles());
        }
    }

    /// A station-sized level: a 220x220 block of 10x10 rooms with doors, all air. Prints the flow
    /// phase's milliseconds per tick idle and with six hull breaches, both models; run with
    /// `-- --ignored --nocapture station_cost`.
    #[test]
    #[ignore]
    fn station_cost() {
        println!("COST\tmodel\tidle_ms\tbreach_ms\tbreach_max_ms\tbreach_passes\tbreach_solved");
        for (name, settings) in [
            ("flux-fast", AirSettings::flux(FAST)),
            ("flux-slow", AirSettings::flux(SLOW)),
            ("legacy", AirSettings::legacy()),
        ] {
            let map = Map::new(settings);
            for x in 15..235 {
                for y in 15..235 {
                    let edge = x == 15 || x == 234 || y == 15 || y == 234;
                    let grid = (x - 15) % 11 == 0 || (y - 15) % 11 == 0;
                    let door = (x - 15) % 11 == 5 || (y - 15) % 11 == 5;
                    let tile = if edge || (grid && !door) {
                        wall()
                    } else {
                        air()
                    };
                    map.set(x, y, &tile);
                }
            }
            let mut idle = 0.0;
            for _ in 0..20 {
                map.tick_timed();
            }
            for _ in 0..50 {
                idle += map.tick_timed().0;
            }
            for (x, y) in [
                (15, 60),
                (234, 100),
                (120, 15),
                (120, 234),
                (15, 200),
                (234, 30),
            ] {
                map.set(x, y, &Tile::new());
            }
            let (mut breach, mut worst, mut passes, mut solved) = (0.0f64, 0.0f64, 0, 0);
            for _ in 0..50 {
                let (ms, stats) = map.tick_timed();
                breach += ms;
                worst = worst.max(ms);
                passes += stats.passes;
                solved += stats.solved_tiles;
            }
            println!(
                "COST\t{name}\t{:.3}\t{:.3}\t{:.3}\t{}\t{}",
                idle / 50.0,
                breach / 50.0,
                worst,
                passes / 50,
                solved / 50
            );
            println!(
                "SCRATCH\t{name}\theap_bytes\t{}",
                SCRATCHES
                    .free()
                    .iter()
                    .map(Scratch::heap_bytes)
                    .max()
                    .unwrap_or(0)
            );
        }
    }

    /// A level with a breached room of air and a sealed room of hot plasma, `shift` tiles along.
    fn scratch_map(settings: AirSettings, shift: i32) -> Map {
        let mut map = Map::new(settings);
        map.room(20 + shift, 20, 40, 25, &air());
        map.set(20 + shift - 1, 30, &Tile::new());
        let hot = gas_tile(AtmosMode::Sealed, &[(GAS_PLASMA, 80.0)], 600.0);
        map.room(80, 20 + shift, 15, 15, &hot);
        map
    }

    /// `map`'s next level after a flux flow with `s`, as text: Debug prints each f32 exactly.
    fn flow_with(map: &Map, s: &mut Scratch) -> String {
        let prev_m = map.buffers.get_active().read().unwrap();
        let next_m = map.buffers.get_inactive().read().unwrap();
        let prev = prev_m.0[0].read().unwrap();
        let mut next = next_m.0[0].write().unwrap();
        next.copy_from(&prev);
        if !next.walls_valid() {
            simulate::find_walls(&mut next);
        }
        let space = empty_space_chunks(&prev, &next);
        let stats = flow_flux(&*prev, &mut *next, &map.settings, &space, s);
        let tiles: Vec<&Tile> = (0..TILES).map(|i| next.get_tile(i)).collect();
        format!("{stats:?}{tiles:?}")
    }

    #[test]
    fn a_pooled_scratch_carries_nothing_between_solves() {
        let settings = AirSettings::flux_for(FAST, 0.25);
        assert!(settings.substeps > 1);
        // A new map each time: `next` keeps what the last flow left outside the chunks it copies.
        let expected = flow_with(&scratch_map(settings, 0), &mut Scratch::new());
        assert!(flow_with(&scratch_map(settings, 0), &mut Scratch::new()) == expected);
        let pool = ScratchPool::new();
        pool.with(1, |scratches| {
            // What another level's substepped solve and one that fell back leave, then what a
            // group member or a panic could: something else in every buffer.
            let s = &mut scratches[0];
            flow_with(&scratch_map(settings, 7), s);
            let mut capped = settings;
            capped.max_passes = 1;
            flow_with(&scratch_map(capped, 3), s);
            s.kind.fill(EXPOSED);
            s.walls.fill(3);
            s.open.fill(u8::MAX);
            s.flags.fill(u8::MAX);
            s.n_old.fill(7.0);
            s.temperature.fill(123.0);
            s.p[..TILES].fill(9.0);
            s.rhs.fill(5.0);
            s.potential = vec![1.0; TILES];
            s.neighbours.fill([0; 4]);
            s.conductance.fill([1.0; 4]);
            s.inv_diagonal.fill(2.0);
            s.tolerance.fill(1e9);
            // A panic between the transfer and the wind leaves recorded borders.
            s.edge.fill([4.0; 2]);
            s.edge_dirty = true;
            s.solve[0].push(5);
            s.solve[1].push(6);
            s.order.push(7);
            s.mix_gases = vec![[1.0; GAS_COUNT]; TILES];
            s.mix_energy = vec![1.0; TILES];
            s.mixed.push(index(30, 30) as u32);
            s.join.push((1, 1));
            s.group_order.push(3);
        });
        {
            let free = pool.free();
            assert_eq!(free.len(), 1);
            let s = &free[0];
            assert_eq!(
                s.potential.capacity() + s.mix_gases.capacity() + s.mix_energy.capacity(),
                0
            );
        }
        // One substep first: it runs the mixing apply loop over `mixed` without rebuilding
        // `mix_gases`, so an index left in `mixed` would read the freed buffer.
        let single = AirSettings::flux(FAST);
        assert_eq!(single.substeps, 1);
        let expected_single = flow_with(&scratch_map(single, 0), &mut Scratch::new());
        let level = scratch_map(single, 0);
        assert!(pool.with(1, |scratches| flow_with(&level, &mut scratches[0])) == expected_single);
        for _ in 0..2 {
            let level = scratch_map(settings, 0);
            assert!(pool.with(1, |scratches| flow_with(&level, &mut scratches[0])) == expected);
        }
    }

    /// A pooled scratch's flags, pressures and walls do not survive on the space tiles of
    /// empty space chunks, which stage 1 fills without `scan_tile`: stage 2 reads a space
    /// neighbour's pressure and walls, the transfer its IN_SOLVE.
    #[test]
    fn empty_space_chunks_leave_nothing_stale() {
        let space_state = |s: &Scratch| -> Vec<(usize, u8, u8, u64)> {
            (0..TILES)
                .filter(|&i| s.kind[i] == SPACE)
                .map(|i| (i, s.flags[i], s.walls[i], s.p[i].to_bits()))
                .collect()
        };
        let settings = AirSettings::flux(FAST);
        let mut fresh = Scratch::new();
        let expected = flow_with(&scratch_map(settings, 0), &mut fresh);
        let mut s = Scratch::new();
        s.flags.fill(u8::MAX);
        s.walls.fill(3);
        s.p[..TILES].fill(9.0);
        assert!(flow_with(&scratch_map(settings, 0), &mut s) == expected);
        assert!(space_state(&s) == space_state(&fresh));
    }

    #[test]
    fn scratch_pool_gives_back_after_a_panic_and_through_a_poisoned_lock() {
        let pool = ScratchPool::new();
        let solve =
            std::panic::catch_unwind(AssertUnwindSafe(|| pool.with(2, |_| panic!("solve"))));
        assert!(solve.is_err());
        assert_eq!(pool.free().len(), 2);
        let held = std::panic::catch_unwind(AssertUnwindSafe(|| {
            let _free = pool.0.lock();
            panic!("held");
        }));
        assert!(held.is_err() && pool.0.is_poisoned());
        pool.with(3, |scratches| assert_eq!(scratches.len(), 3));
        assert_eq!(pool.free().len(), 3);
    }

    #[test]
    fn scratch_pool_holds_no_more_than_ran_at_once() {
        let pool = ScratchPool::new();
        pool.with(2, |_| pool.with(1, |_| ()));
        assert_eq!(pool.free().len(), 3);
        for _ in 0..5 {
            pool.with(2, |_| ());
            pool.with(1, |_| ());
        }
        assert_eq!(pool.free().len(), 3);
        // Four at once, each waiting inside its solve for the others: the lock is not held there.
        let barrier = Barrier::new(4);
        std::thread::scope(|scope| {
            for _ in 0..4 {
                scope.spawn(|| pool.with(1, |_| barrier.wait()));
            }
        });
        assert_eq!(pool.free().len(), 4);
    }

    /// The tick lengths the reaction-scaling tests compare: 4, 6.7 and 10 cycles per second.
    const REACTION_TICKS: [f32; 3] = [0.25, 0.15, 0.1];

    /// A map of `tick` s ticks holding each tile alone in a walled 1x1 room, three tiles apart.
    fn reaction_map(tick: f32, tiles: &[Tile]) -> Map {
        let mut map = Map::new(AirSettings::flux_for(FAST, tick));
        for (i, tile) in tiles.iter().enumerate() {
            map.room(10 + 3 * i as i32, 10, 1, 1, tile);
        }
        map
    }

    /// The tile of `reaction_map`'s room `i`.
    fn reaction_tile(map: &Map, i: usize) -> Tile {
        map.get(10 + 3 * i as i32, 10)
    }

    /// Runs `seconds` of game time in ticks of `tick` s.
    fn run_seconds(map: &Map, tick: f32, seconds: f32) {
        for _ in 0..(seconds / tick).round() as usize {
            map.tick();
        }
    }

    fn assert_rel(a: f64, b: f64, tolerance: f64, what: &str) {
        assert!(
            (a - b).abs() <= tolerance * b.abs(),
            "{what}: {a} vs {b} (tolerance {tolerance})"
        );
    }

    /// `simulate::reaction_scale`: exactly 1 at a reference tick whatever the share, x for a share
    /// that is tiny, zero, negative or NaN, 1 for a whole share or more (no NaN past 1), and the
    /// compounded share in between.
    #[test]
    fn reaction_scale_ends() {
        use simulate::reaction_scale;
        for share in [0.0f32, 1e-9, 0.02, 0.3, 0.999, 1.0, 1.4, -0.5, f32::NAN] {
            assert_eq!(
                reaction_scale(share, 1.0).to_bits(),
                1.0f32.to_bits(),
                "{share}"
            );
        }
        for x in [0.2f32, 0.4, 0.6] {
            for share in [0.0f32, 1e-9, -0.5, f32::NAN] {
                assert_eq!(reaction_scale(share, x), x, "{share} {x}");
            }
            for share in [1.0f32, 1.4, 1e9] {
                assert_eq!(reaction_scale(share, x), 1.0, "{share} {x}");
            }
            for share in [1e-5f32, 0.02, 0.2, 0.5, 0.9] {
                let s = reaction_scale(share, x) as f64;
                let exact = (1.0 - (1.0 - share as f64).powf(x as f64)) / share as f64;
                assert_rel(s, exact, 1e-6, "scale");
                assert!(s >= x as f64 && s <= 1.0, "{share} {x}: {s}");
            }
        }
    }

    /// Each fire and the N2O breakdown burns the same per game second at 0.25, 0.15 and 0.1 s
    /// ticks. Each row holds its rate per tick fixed (efficiency at its cap, a large inert buffer),
    /// so the share compounds exactly: the fuel left and the heat gained after 1.5 s agree within
    /// `tolerance`. Unscaled, the fuel burnt grows 1/x with the tick rate.
    #[test]
    fn burns_hold_per_game_second() {
        let nd = AtmosMode::NoDecay;
        let rows: [(&str, usize, Tile, f64); 5] = [
            (
                "plasma",
                GAS_PLASMA,
                gas_tile(
                    nd,
                    &[(GAS_PLASMA, 10.0), (GAS_O2, 100.0), (GAS_N2, 500.0)],
                    2000.0,
                ),
                1e-3,
            ),
            (
                "tritium",
                GAS_TRITIUM,
                gas_tile(
                    nd,
                    &[(GAS_TRITIUM, 2.0), (GAS_O2, 100.0), (GAS_N2, 500.0)],
                    500.0,
                ),
                1e-3,
            ),
            (
                "freon",
                GAS_FREON,
                gas_tile(
                    nd,
                    &[(GAS_FREON, 1.0), (GAS_O2, 20.0), (GAS_N2, 5000.0)],
                    50.0,
                ),
                2e-3,
            ),
            (
                "n2o",
                GAS_N2O,
                gas_tile(nd, &[(GAS_N2O, 10.0), (GAS_N2, 2000.0)], 1500.0),
                5e-3,
            ),
            (
                "hydrogen",
                GAS_HYDROGEN,
                gas_tile(
                    nd,
                    &[(GAS_HYDROGEN, 10.0), (GAS_O2, 100.0), (GAS_N2, 500.0)],
                    3000.0,
                ),
                // How much of its steam waits to condense at the end depends on the tick.
                6e-3,
            ),
        ];
        let tiles: Vec<Tile> = rows.iter().map(|r| r.2.clone()).collect();
        let mut results: Vec<Vec<(f64, f64)>> = Vec::new();
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, &tiles);
            run_seconds(&map, tick, 1.5);
            results.push(
                rows.iter()
                    .enumerate()
                    .map(|(i, row)| {
                        let tile = reaction_tile(&map, i);
                        (
                            tile.gases.values[row.1] as f64,
                            (tile.thermal_energy - row.2.thermal_energy) as f64,
                        )
                    })
                    .collect(),
            );
        }
        for (i, row) in rows.iter().enumerate() {
            let (fuel0, heat0) = results[0][i];
            println!(
                "T1\t{}\t{:?}",
                row.0,
                results.iter().map(|r| r[i]).collect::<Vec<_>>()
            );
            assert!(
                fuel0 < 0.95 * row.2.gases.values[row.1] as f64,
                "{} did not burn",
                row.0
            );
            for (t, result) in results.iter().enumerate().skip(1) {
                let what = format!("{} at {} s", row.0, REACTION_TICKS[t]);
                assert_rel(result[i].0, fuel0, row.3, &format!("{what}: fuel left"));
                assert_rel(result[i].1, heat0, row.3, &format!("{what}: heat"));
            }
        }
    }

    /// A plasma hotspot grows at the same speed per game second. The hotspot gains heat at a
    /// share of its own per tick, so the growth compounds; within 10 % after 1.5 s (unscaled it
    /// grows about 1.1^15 vs 1.1^6 at 0.1 s ticks).
    #[test]
    fn hotspot_grows_per_game_second() {
        let mut tile = gas_tile(
            AtmosMode::NoDecay,
            &[(GAS_PLASMA, 2.0), (GAS_O2, 70.0), (GAS_N2, 300.0)],
            400.0,
        );
        tile.hotspot_volume = 0.05;
        tile.hotspot_temperature = PLASMA_BURN_OPTIMAL_TEMP;
        let mut results = Vec::new();
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, std::slice::from_ref(&tile));
            run_seconds(&map, tick, 1.5);
            let end = reaction_tile(&map, 0);
            println!(
                "T2\t{tick}\tvolume {}\tplasma {}\ttemperature {}",
                end.hotspot_volume,
                end.gases.plasma(),
                end.temperature()
            );
            results.push((
                end.hotspot_volume as f64,
                (tile.gases.plasma() - end.gases.plasma()) as f64,
            ));
        }
        assert!(results[0].0 > 0.06, "the hotspot did not grow: {results:?}");
        for (t, result) in results.iter().enumerate().skip(1) {
            let what = format!("{} s", REACTION_TICKS[t]);
            assert_rel(result.0, results[0].0, 0.1, &format!("{what}: volume"));
            assert_rel(
                result.1,
                results[0].1,
                0.1,
                &format!("{what}: plasma burnt"),
            );
        }
    }

    /// The hydrogen cap: a hydrogen fire in a hotspot whose boost asks for 1.4 times
    /// the tile's hydrogen burns at most what the tile holds, at every tick length: hydrogen plus
    /// water stays as it was (an overburn makes water from hydrogen that `sanitize` then zeroes
    /// from below 0), nothing is NaN, and the burn did happen (`sanitize` would restore a NaN
    /// tile to the last tick's hydrogen). The nitrogen keeps the burnt tile cool enough that no
    /// water condenses.
    #[test]
    fn hydrogen_hotspot_burns_at_most_the_tile() {
        let mut tile = gas_tile(
            AtmosMode::NoDecay,
            &[(GAS_HYDROGEN, 10.0), (GAS_O2, 200.0), (GAS_N2, 2000.0)],
            900.0,
        );
        tile.hotspot_volume = 0.3;
        tile.hotspot_temperature = 3000.0;
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, std::slice::from_ref(&tile));
            for n in 0..5 {
                map.tick();
                let end = reaction_tile(&map, 0);
                map.totals();
                let atoms = end.gases.hydrogen() + end.gases.water_vapor();
                assert!(
                    (atoms - 10.0).abs() < 1e-4,
                    "{tick} s tick {n}: hydrogen {} + water {} != 10",
                    end.gases.hydrogen(),
                    end.gases.water_vapor()
                );
                if n == 0 {
                    assert!(
                        end.gases.hydrogen() < 9.0 && end.fuel_burnt > 1.0,
                        "{tick} s: no burn, hydrogen {} fuel {}",
                        end.gases.hydrogen(),
                        end.fuel_burnt
                    );
                }
            }
        }
    }

    /// 20 moles of steam let go on one tile of a closed 2x2 room at +20 C end the same at every tick
    /// length. Without the free cooling the room stays warm, and how much condenses before the
    /// steam has spread depends a little on the tick: within 8 %. With it the room is back at
    /// +20 C and holds the vapor that air can hold: within 0.1 %.
    #[test]
    fn a_steam_burst_ends_the_same_at_every_tick_length() {
        for (mode, tolerance) in [(AtmosMode::NoDecay, 0.08), (AtmosMode::Sealed, 1e-3)] {
            let mut ends = Vec::new();
            for tick in REACTION_TICKS {
                let mut map = Map::new(AirSettings::flux_for(FAST, tick));
                let air = [(GAS_O2, 21.83), (GAS_N2, 82.12)];
                let mut steam = air.to_vec();
                steam.push((GAS_WATER_VAPOR, 20.0));
                map.room(60, 60, 2, 2, &gas_tile(mode, &air, T20C));
                map.set(60, 60, &gas_tile(mode, &steam, T20C));
                run_seconds(&map, tick, 60.0);
                let (gases, energy) = map.totals();
                let heat_capacity: f64 = map
                    .cells
                    .iter()
                    .map(|c| map.get(c.0, c.1).heat_capacity() as f64)
                    .sum();
                ends.push((gases[GAS_WATER_VAPOR], energy / heat_capacity));
            }
            println!("BURST\t{mode:?}\t{ends:?}");
            for (vapor, temperature) in &ends {
                assert_rel(*vapor, ends[0].0, tolerance, "vapor left");
                let (warming, first) = (temperature - T20C as f64, ends[0].1 - T20C as f64);
                if mode == AtmosMode::NoDecay {
                    assert!(warming > 1.0 && *vapor < 19.0, "{ends:?}");
                    assert_rel(warming, first, tolerance, "warming");
                } else {
                    assert!(warming.abs() < 0.05, "{ends:?}");
                    assert_rel(*vapor, 4.0 * 2.399, 5e-3, "vapor at +20 C");
                }
            }
        }
    }

    /// A tile just below 0 C that condenses its way over it, and one on the saturation line: the
    /// temperature never falls, and the tile stops changing after its first tick, so it is not
    /// reported again.
    #[test]
    fn condensing_tiles_settle() {
        let vapor_at_20_c = 2.399;
        let tiles = [
            (T0C - 0.5, 3.0),
            (T0C, 0.6702),
            (T20C, vapor_at_20_c),
            (T20C, 10.0),
        ]
        .map(|(temperature, vapor)| {
            gas_tile(
                AtmosMode::NoDecay,
                &[(GAS_N2, 104.0), (GAS_WATER_VAPOR, vapor)],
                temperature,
            )
        });
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, &tiles);
            let start = tiles.clone();
            map.tick();
            let first: Vec<Tile> = (0..tiles.len()).map(|i| reaction_tile(&map, i)).collect();
            assert!(first[0].temperature() > T0C + 1.0, "{:?}", first[0]);
            for (a, b) in start.iter().zip(&first) {
                assert!(b.temperature() >= a.temperature(), "{a:?} {b:?}");
            }
            for n in 0..40 {
                let reported = map.tick();
                assert!(
                    !reported
                        .iter()
                        .any(|t| t.reasons.contains(ReasonFlags::CONDENSATION)),
                    "{tick} s tick {n}"
                );
                for (i, tile) in first.iter().enumerate() {
                    let now = reaction_tile(&map, i);
                    assert!(
                        now.thermal_energy.to_bits() == tile.thermal_energy.to_bits()
                            && now.gases.water_vapor().to_bits()
                                == tile.gases.water_vapor().to_bits(),
                        "{tick} s tick {n}: {tile:?} to {now:?}"
                    );
                }
            }
        }
    }

    /// One tick of steam at +20 C condenses until the air it warmed holds the rest, with the
    /// share of the condensing heat that is in play. 5 moles of hyper-noblium stop it.
    #[test]
    fn a_tick_condenses_steam_unless_hypernoblium_stops_it() {
        let gases = [(GAS_N2, 104.0), (GAS_WATER_VAPOR, 10.0)];
        let mut stopped = gases.to_vec();
        stopped.push((GAS_HYPER_NOBLIUM, 5.0));
        let tiles = [
            gas_tile(AtmosMode::NoDecay, &gases, T20C),
            gas_tile(AtmosMode::NoDecay, &stopped, T20C),
        ];
        let map = reaction_map(0.1, &tiles);
        let reported = map.tick();
        let end = reaction_tile(&map, 0);
        let condensed = 10.0 - end.gases.water_vapor() as f64;
        let warming = (end.temperature() - T20C) as f64;
        println!("STEAM\t{condensed}\t{warming}");
        let expected = condensed * 0.25 * 44_000.0 / end.heat_capacity() as f64;
        assert_rel(warming, expected, 1e-4, "warming");
        assert!((3.0..4.5).contains(&condensed), "{condensed}");
        let kept = reaction_tile(&map, 1);
        assert_eq!(kept.gases.water_vapor(), 10.0);
        assert_eq!(kept.thermal_energy, tiles[1].thermal_energy);
        let wet: Vec<i16> = reported
            .iter()
            .filter(|t| t.reasons.contains(ReasonFlags::CONDENSATION))
            .map(|t| t.coords.x())
            .collect();
        assert_eq!(wet, [11]);
    }

    /// Fog that is fed for 6 s, on every tick or on every second one, is reported on its first
    /// tick and then about once a second at every tick length. Fog that comes back after 2 s
    /// without condensing is reported at once.
    #[test]
    fn steady_fog_is_reported_once_a_second() {
        for tick in REACTION_TICKS {
            for feed_every in [1, 2] {
                let tile = gas_tile(
                    AtmosMode::NoDecay,
                    &[(GAS_N2, 104.0), (GAS_WATER_VAPOR, 2.0)],
                    T20C,
                );
                let map = reaction_map(tick, std::slice::from_ref(&tile));
                let fed_tick = |fed: bool| {
                    if fed {
                        let mut tile = reaction_tile(&map, 0);
                        tile.gases.set_water_vapor(4.0);
                        tile.thermal_energy = T20C * tile.heat_capacity();
                        map.set(10, 10, &tile);
                    }
                    map.tick()
                        .iter()
                        .any(|t| t.reasons.contains(ReasonFlags::CONDENSATION))
                };
                let ticks = (6.0 / tick).round() as usize;
                let reports: Vec<f32> = (0..ticks)
                    .filter(|n| fed_tick(n % feed_every == 0))
                    .map(|n| n as f32 * tick)
                    .collect();
                assert_eq!(reports[0], 0.0, "{tick} s: {reports:?}");
                assert!((5..=6).contains(&reports.len()), "{tick} s: {reports:?}");
                for pair in reports.windows(2) {
                    let gap = pair[1] - pair[0];
                    assert!((0.94..=1.26).contains(&gap), "{tick} s: {reports:?}");
                }
                for _ in 0..(2.0 / tick).round() as usize {
                    fed_tick(false);
                }
                assert!(fed_tick(true), "{tick} s: the fog that came back");
            }
        }
    }

    /// The moles in the reports are the moles that left the air, for a tile fed at every tick and for
    /// steam that spreads through a room, and no tile is in two reports within a second. A tick of
    /// 0.5 s covers the most one can, FLUX_TICK_SECONDS_MAX.
    #[test]
    fn every_condensed_mole_is_reported() {
        for tick in [0.1f32, 0.5].map(clamp_tick_seconds) {
            for side in [1, 4] {
                let mut map = Map::new(AirSettings::flux_for(FAST, tick));
                let fill = gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 104.0)], T20C);
                map.room(60, 60, side, side, &fill);
                let (mut fed, mut reported) = (0.0f64, 0.0f64);
                let mut last_report = std::collections::HashMap::new();
                for n in 0..(12.0 / tick).round() as usize {
                    if (n as f32) * tick < 9.0 {
                        let mut tile = map.get(60, 60);
                        let vapor = tile.gases.water_vapor();
                        tile.gases.set_water_vapor(vapor + 6.0 * tick);
                        tile.thermal_energy = T20C * tile.heat_capacity();
                        fed += (tile.gases.water_vapor() - vapor) as f64;
                        map.set(60, 60, &tile);
                    }
                    for record in map.tick() {
                        let condensed = record.reasons.contains(ReasonFlags::CONDENSATION);
                        assert_eq!(condensed, record.condensed_moles > 0.0, "{tick} s");
                        if !condensed {
                            continue;
                        }
                        reported += record.condensed_moles as f64;
                        let at = (record.coords.x(), record.coords.y());
                        if let Some(last) = last_report.insert(at, n) {
                            let gap = (n - last) as f32 * tick;
                            assert!(gap > 0.99, "{tick} s: {gap} s between reports of {at:?}");
                        }
                    }
                }
                let left = map.totals().0[GAS_WATER_VAPOR];
                assert!(reported > 10.0, "{tick} s, {side}: {reported}");
                assert_rel(reported + left, fed, 1e-5, "vapor fed");
            }
        }
    }

    /// Hyper-noblium that comes while a tile waits for its next report keeps the vapor in the air
    /// past the wait, and the tile condenses on the first tick after it is gone.
    #[test]
    fn hypernoblium_holds_condensing_and_lets_it_go() {
        let gases = [(GAS_N2, 104.0), (GAS_WATER_VAPOR, 10.0)];
        let map = reaction_map(0.1, &[gas_tile(AtmosMode::NoDecay, &gases, T20C)]);
        let condensed = || map.tick().iter().map(|t| t.condensed_moles).sum::<f32>();
        assert!(condensed() > 1.0);
        let refill = |hypernoblium: f32| {
            let mut tile = reaction_tile(&map, 0);
            tile.gases.set_hypernoblium(hypernoblium);
            tile.gases.set_water_vapor(10.0);
            tile.thermal_energy = T20C * tile.heat_capacity();
            map.set(10, 10, &tile);
        };
        refill(5.0);
        for n in 0..30 {
            assert_eq!(condensed(), 0.0, "tick {n}");
        }
        assert_eq!(reaction_tile(&map, 0).gases.water_vapor(), 10.0);
        refill(0.0);
        assert!(condensed() > 1.0);
    }

    /// Water vapor that crosses 2, 5, 10 or 20 moles either way is reported for display, once; vapor
    /// that changes between two lines is not.
    #[test]
    fn haze_is_reported_at_each_step() {
        let hot = |water_vapor: f32| {
            gas_tile(
                AtmosMode::NoDecay,
                &[(GAS_N2, 104.0), (GAS_WATER_VAPOR, water_vapor)],
                360.0,
            )
        };
        for line in [2.0f32, 5.0, 10.0, 20.0] {
            for (from, to, shown) in [
                (line * 0.95, line * 1.05, true),
                (line * 1.05, line * 0.95, true),
                (line * 1.05, line * 1.15, false),
                (line * 0.95, line * 0.85, false),
            ] {
                // The writes go around the tick, so the second tile takes what the first gives off.
                let mut map = Map::new(AirSettings::flux_for(FAST, 0.25));
                map.room(60, 60, 2, 1, &hot(from));
                map.set(61, 60, &hot(2.0 * to - from));
                let mut reports = 0;
                for _ in 0..80 {
                    reports += map
                        .tick()
                        .iter()
                        .filter(|t| t.coords.x() == 61 && t.reasons.contains(ReasonFlags::DISPLAY))
                        .count();
                }
                let end = map.get(60, 60).gases.water_vapor();
                assert!((end / to - 1.0).abs() < 0.02, "{from} to {to}: {end}");
                assert_eq!(reports, shown as usize, "{from} to {to}");
            }
        }
    }

    /// The second between two reports is game time, also when the ticks grow after the first
    /// report, as they do on a server that falls behind.
    #[test]
    fn fog_reports_keep_their_second_when_ticks_change() {
        for (first, later) in [(0.05f32, 0.25f32), (0.1, 0.25), (0.25, 0.05)] {
            let tile = gas_tile(
                AtmosMode::NoDecay,
                &[(GAS_N2, 104.0), (GAS_WATER_VAPOR, 4.0)],
                T20C,
            );
            let mut map = reaction_map(first, std::slice::from_ref(&tile));
            let mut now = 0.0f32;
            let mut reports = Vec::new();
            while now < 3.5 {
                let tick = if now == 0.0 { first } else { later };
                map.settings = AirSettings::flux_for(FAST, tick);
                let mut tile = reaction_tile(&map, 0);
                tile.gases.set_water_vapor(4.0);
                tile.thermal_energy = T20C * tile.heat_capacity();
                map.set(10, 10, &tile);
                now += tick;
                let updates = map.tick();
                if updates
                    .iter()
                    .any(|t| t.reasons.contains(ReasonFlags::CONDENSATION))
                {
                    reports.push(now);
                }
            }
            assert!(reports.len() >= 3, "{first} then {later}: {reports:?}");
            for pair in reports.windows(2) {
                let gap = pair[1] - pair[0];
                assert!(
                    (0.94..=1.06).contains(&gap),
                    "{first} then {later}: {reports:?}"
                );
            }
        }
    }

    /// Reactions that make a fixed amount per tick make the same amount per game second, with
    /// stocks large enough to stay far from running out: product made in 1.5 s within 1 %
    /// (unscaled: 1.67 and 2.5 times as much).
    #[test]
    fn zero_order_reactions_hold_per_game_second() {
        let nd = AtmosMode::NoDecay;
        let rows: [(&str, usize, Tile); 8] = [
            (
                "pluoxium",
                GAS_PLUOXIUM,
                gas_tile(
                    nd,
                    &[(GAS_CO2, 1000.0), (GAS_O2, 1000.0), (GAS_TRITIUM, 100.0)],
                    200.0,
                ),
            ),
            (
                "pn_hydrogen",
                GAS_PROTO_NITRATE,
                gas_tile(
                    nd,
                    &[(GAS_HYDROGEN, 1000.0), (GAS_PROTO_NITRATE, 100.0)],
                    300.0,
                ),
            ),
            (
                "zauker_decomposition",
                GAS_O2,
                gas_tile(nd, &[(GAS_ZAUKER, 5000.0), (GAS_N2, 1000.0)], 300.0),
            ),
            (
                "miasma",
                GAS_O2,
                gas_tile(nd, &[(GAS_MIASMA, 5000.0), (GAS_N2, 1000.0)], 500.0),
            ),
            (
                "nitrium_decomposition",
                GAS_HYDROGEN,
                gas_tile(nd, &[(GAS_NITRIUM, 1000.0), (GAS_N2, 1000.0)], 300.0),
            ),
            (
                "agent_b",
                GAS_O2,
                gas_tile(
                    nd,
                    &[(GAS_CO2, 1000.0), (GAS_PLASMA, 1.0), (GAS_AGENT_B, 1000.0)],
                    1000.0,
                ),
            ),
            (
                "halon",
                GAS_PLUOXIUM,
                gas_tile(
                    nd,
                    &[(GAS_HALON, 1000.0), (GAS_O2, 2000.0), (GAS_N2, 1000.0)],
                    400.0,
                ),
            ),
            (
                "bz_formation",
                GAS_BZ,
                gas_tile(nd, &[(GAS_N2O, 1000.0), (GAS_PLASMA, 100.0)], 300.0),
            ),
        ];
        let tiles: Vec<Tile> = rows.iter().map(|r| r.2.clone()).collect();
        let mut made: Vec<Vec<f64>> = Vec::new();
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, &tiles);
            run_seconds(&map, tick, 1.5);
            made.push(
                rows.iter()
                    .enumerate()
                    .map(|(i, row)| {
                        (reaction_tile(&map, i).gases.values[row.1] - row.2.gases.values[row.1])
                            as f64
                    })
                    .collect(),
            );
        }
        for (i, row) in rows.iter().enumerate() {
            println!(
                "T4\t{}\t{:?}",
                row.0,
                made.iter().map(|m| m[i]).collect::<Vec<_>>()
            );
            assert!(made[0][i] > 0.0, "{}: nothing made", row.0);
            for (t, m) in made.iter().enumerate().skip(1) {
                let what = format!("{} at {} s", row.0, REACTION_TICKS[t]);
                assert_rel(m[i], made[0][i], 0.01, &what);
            }
        }
    }

    /// A hot sealed tile loses the same heat per game second: energy lost in 3 s within 1 %
    /// (the loss is a fixed amount per tick, so unscaled it is 1/x as much).
    #[test]
    fn sealed_tile_cools_per_game_second() {
        let tile = gas_tile(AtmosMode::Sealed, &[(GAS_O2, 50.0)], 1000.0);
        let mut lost = Vec::new();
        for tick in REACTION_TICKS {
            let map = reaction_map(tick, std::slice::from_ref(&tile));
            run_seconds(&map, tick, 3.0);
            lost.push((tile.thermal_energy - reaction_tile(&map, 0).thermal_energy) as f64);
        }
        println!("T5\t{lost:?}");
        assert!(lost[0] > 1000.0, "no cooling: {lost:?}");
        for (t, l) in lost.iter().enumerate().skip(1) {
            assert_rel(*l, lost[0], 0.01, &format!("{} s", REACTION_TICKS[t]));
        }
    }

    /// Heat crosses a conducting wall at the same rate per game second, cold, hot and hot enough
    /// that half of it goes through the hotspot path: the temperature gap after 1.5 s within 2 %.
    #[test]
    fn wall_conduction_holds_per_game_second() {
        for (name, west, east, conductivity) in WALL_CASES {
            let mut gaps = Vec::new();
            for tick in REACTION_TICKS {
                let mut map = Map::new(AirSettings::flux_for(FAST, tick));
                wall_pair(&mut map, 10, 10, west, east, conductivity);
                run_seconds(&map, tick, 1.5);
                let (a, b) = (map.get(10, 10), map.get(11, 10));
                gaps.push((a.temperature() - b.temperature()) as f64);
            }
            println!("T6\t{name}\t{gaps:?}");
            assert!(
                gaps[0] > 0.0 && gaps[0] < 0.97 * (west - east) as f64,
                "{name}: {gaps:?}"
            );
            for (t, gap) in gaps.iter().enumerate().skip(1) {
                assert_rel(
                    *gap,
                    gaps[0],
                    0.02,
                    &format!("{name} at {} s", REACTION_TICKS[t]),
                );
            }
        }
    }

    /// A closed door passes the same share of the temperature gap at every temperature: 0.5 % per
    /// 0.25 s, on both sides of T20C and far above it, at each tick length.
    #[test]
    fn wall_conduction_share_is_the_same_at_every_temperature() {
        let door = 0.005;
        for (west, east) in [
            (283.15, 263.15),
            (T20C, 273.15),
            (T20C + 0.1, 273.15),
            (313.15, T20C),
            (1273.15, T20C),
        ] {
            for tick in REACTION_TICKS {
                let mut map = Map::new(AirSettings::flux_for(FAST, tick));
                wall_pair(&mut map, 10, 10, west, east, door);
                run_seconds(&map, tick, 15.0);
                let (a, b) = (map.get(10, 10), map.get(11, 10));
                let left = (a.temperature() - b.temperature()) as f64 / (west - east) as f64;
                let passed = 1.0 - left;
                let expected = 1.0 - (1.0 - door as f64).powi(60);
                assert_rel(
                    passed,
                    expected,
                    0.02,
                    &format!("{west} K to {east} K at {tick} s"),
                );
            }
        }
    }

    /// Two 5x5 rooms with a closed door tile between them, the first at 1000 C: the second warms as
    /// fast as in a model where each room's air is one well-mixed body.
    #[test]
    fn a_closed_door_warms_the_next_room_slowly() {
        let door_share = 0.005f64;
        let gases = [(GAS_O2, 21.83), (GAS_N2, 82.12)];
        for tick in REACTION_TICKS {
            let mut map = Map::new(AirSettings::flux_for(FAST, tick));
            let nd = AtmosMode::NoDecay;
            map.room(10, 20, 5, 5, &gas_tile(nd, &gases, 1273.15));
            map.room(16, 20, 5, 5, &gas_tile(nd, &gases, T20C));
            let mut door = gas_tile(nd, &gases, T20C);
            door.airtight_directions = AirtightDirections::all();
            door.superconductivity.north = door_share as f32;
            door.superconductivity.east = door_share as f32;
            door.superconductivity.south = door_share as f32;
            door.superconductivity.west = door_share as f32;
            map.set(15, 22, &door);
            run_seconds(&map, tick, 60.0);

            let mean = |x0: i32| {
                let cells = (x0..x0 + 5).flat_map(|x| (20..25).map(move |y| (x, y)));
                cells
                    .map(|(x, y)| map.get(x, y).temperature() as f64)
                    .sum::<f64>()
                    / 25.0
            };
            let (mut hot, mut middle, mut cold) = (1273.15, T20C as f64, T20C as f64);
            for _ in 0..240 {
                let into_door = door_share * (hot - middle) / 2.0;
                hot -= into_door / 25.0;
                middle += into_door;
                let out_of_door = door_share * (middle - cold) / 2.0;
                middle -= out_of_door;
                cold += out_of_door / 25.0;
            }
            let (warmed, expected) = (mean(16) - T20C as f64, cold - T20C as f64);
            println!("rooms\t{tick}\t{warmed}\t{expected}");
            assert_rel(warmed, expected, 0.15, &format!("next room at {tick} s"));
        }
    }

    /// What MILLA hands DM stays in per-0.25 s units. One tick from the same state at 0.1 s and
    /// 0.25 s gives the same fuel_burnt, radiation, nuclear particles and hallucination strength,
    /// and the same DISPLAY, CREATE_RESIN and RADIATION_PULSE reasons, although the 0.1 s tick
    /// moves less than half the gas.
    #[test]
    fn dm_outputs_keep_todays_size() {
        let nd = AtmosMode::NoDecay;
        let tiles = [
            // Burns 0.2 mol per 0.25 s: DISPLAY at 0.1 mol either way.
            gas_tile(nd, &[(GAS_PLASMA, 10.0), (GAS_O2, 100.0)], 2000.0),
            // Halon just over the resin threshold.
            gas_tile(nd, &[(GAS_HALON, 10.0), (GAS_O2, 100.0)], 400.0),
            // Proto-nitrate and tritium: a radiation pulse.
            gas_tile(
                nd,
                &[(GAS_TRITIUM, 100.0), (GAS_PROTO_NITRATE, 10.0)],
                300.0,
            ),
            // Proto-nitrate and BZ: radiation, particles, hallucination.
            gas_tile(nd, &[(GAS_BZ, 100.0), (GAS_PROTO_NITRATE, 100.0)], 270.0),
        ];
        let expected = [
            ReasonFlags::DISPLAY,
            ReasonFlags::CREATE_RESIN,
            ReasonFlags::RADIATION_PULSE,
            ReasonFlags::RADIATION_PULSE
                | ReasonFlags::HALLUCINATION
                | ReasonFlags::NUCLEAR_PARTICLES,
        ];
        let fuel = [GAS_PLASMA, GAS_HALON, GAS_TRITIUM, GAS_BZ];
        let mut outputs = Vec::new();
        for tick in [0.25f32, 0.1] {
            let map = reaction_map(tick, &tiles);
            let interesting = map.tick();
            let mut row = Vec::new();
            for i in 0..tiles.len() {
                let tile = reaction_tile(&map, i);
                let place = (10 + 3 * i as i16 + 1, 11, 1);
                let reasons = interesting
                    .iter()
                    .find(|t| {
                        let coords: (i16, i16, i16) = t.coords.clone().into();
                        coords == place
                    })
                    .map(|t| t.reasons)
                    .unwrap_or(ReasonFlags::empty());
                assert!(
                    reasons.contains(expected[i]),
                    "{tick} s tile {i}: reasons {reasons:?}"
                );
                let used = tiles[i].gases.values[fuel[i]] - tile.gases.values[fuel[i]];
                row.push((
                    [
                        tile.fuel_burnt,
                        tile.radiation_energy,
                        tile.nuclear_particles,
                        tile.hallucination_strength,
                    ],
                    used,
                ));
            }
            outputs.push(row);
        }
        for i in 0..tiles.len() {
            println!("T8\t{i}\t{:?}\t{:?}", outputs[0][i], outputs[1][i]);
            assert!(outputs[1][i].1 > 0.0 && outputs[1][i].1 < 0.5 * outputs[0][i].1);
            for k in 0..4 {
                let (a, b) = (outputs[1][i].0[k] as f64, outputs[0][i].0[k] as f64);
                assert!(
                    (a - b).abs() <= 1e-6 * b.abs(),
                    "tile {i} output {k}: {a} vs {b}"
                );
            }
        }
        assert!(outputs[0][0].0[0] > 0.1 && outputs[0][2].0[1] > 0.0 && outputs[0][3].0[2] > 0.0);
    }

    /// A sealed room on fire at 0.1 s ticks loses and makes gas exactly as the plasma burnt says,
    /// and gains exactly its energy: every tick, plasma lost = CO2 made / 0.75 = water made / 0.25,
    /// O2 lost = 0.4 per plasma, energy gained = PLASMA_BURN_ENERGY per plasma, nothing negative
    /// or NaN.
    #[test]
    fn sealed_fire_conserves_at_short_ticks() {
        let mut map = Map::new(AirSettings::flux_for(FAST, 0.1));
        let fire = gas_tile(
            AtmosMode::NoDecay,
            &[(GAS_PLASMA, 10.0), (GAS_O2, 100.0), (GAS_N2, 100.0)],
            1700.0,
        );
        map.room(30, 30, 5, 5, &fire);
        map.set(
            32,
            32,
            &gas_tile(
                AtmosMode::NoDecay,
                &[(GAS_PLASMA, 30.0), (GAS_O2, 200.0), (GAS_N2, 100.0)],
                2500.0,
            ),
        );
        let (gases0, energy0) = map.totals();
        for n in 0..30 {
            map.tick();
            let (gases, energy) = map.totals();
            let burnt = gases0[GAS_PLASMA] - gases[GAS_PLASMA];
            let scale = gases0[GAS_PLASMA];
            let what = format!("tick {n}");
            assert!(burnt > 0.0, "{what}: no burn");
            assert_close(gases[GAS_CO2], 0.75 * burnt, scale, &format!("{what}: CO2"));
            assert_close(
                gases[GAS_WATER_VAPOR],
                0.25 * burnt,
                scale,
                &format!("{what}: water"),
            );
            assert_close(
                gases0[GAS_O2] - gases[GAS_O2],
                0.4 * burnt,
                scale,
                &format!("{what}: O2"),
            );
            assert_close(
                gases[GAS_N2],
                gases0[GAS_N2],
                gases0[GAS_N2],
                &format!("{what}: N2"),
            );
            assert_close(
                energy - energy0,
                PLASMA_BURN_ENERGY as f64 * burnt,
                energy0,
                &format!("{what}: energy"),
            );
        }
    }

    /// The reaction scenarios `quarter_second_tick_is_todays_reaction` runs: one 1x1 room each, every scaled rule firing in at least
    /// one. The hydrogen fire in a hotspot that asks for more than the tile holds is left out: it
    /// is the one change at 0.25 s ticks.
    fn reaction_scenarios() -> Vec<(&'static str, Tile)> {
        let nd = AtmosMode::NoDecay;
        let mut plasma_hotspot = gas_tile(
            nd,
            &[(GAS_PLASMA, 2.0), (GAS_O2, 70.0), (GAS_N2, 300.0)],
            400.0,
        );
        plasma_hotspot.hotspot_volume = 0.05;
        plasma_hotspot.hotspot_temperature = PLASMA_BURN_OPTIMAL_TEMP;
        vec![
            (
                "plasma",
                gas_tile(nd, &[(GAS_PLASMA, 10.0), (GAS_O2, 100.0)], 1000.0),
            ),
            ("plasma_hotspot", plasma_hotspot),
            (
                "plasma_supersaturated",
                gas_tile(nd, &[(GAS_PLASMA, 0.5), (GAS_O2, 100.0)], 1500.0),
            ),
            (
                "tritium",
                gas_tile(nd, &[(GAS_TRITIUM, 1.5), (GAS_O2, 100.0)], 500.0),
            ),
            (
                "freon",
                gas_tile(nd, &[(GAS_FREON, 1.0), (GAS_O2, 20.0)], 50.0),
            ),
            (
                "hydrogen",
                gas_tile(nd, &[(GAS_HYDROGEN, 10.0), (GAS_O2, 100.0)], 1000.0),
            ),
            (
                "n2o_breakdown",
                gas_tile(nd, &[(GAS_N2O, 10.0), (GAS_N2, 50.0)], 1500.0),
            ),
            (
                "agent_b",
                gas_tile(
                    nd,
                    &[(GAS_AGENT_B, 10.0), (GAS_CO2, 50.0), (GAS_PLASMA, 5.0)],
                    1000.0,
                ),
            ),
            (
                "nitrium_decomposition",
                gas_tile(nd, &[(GAS_NITRIUM, 10.0), (GAS_N2, 50.0)], 300.0),
            ),
            (
                "halon",
                gas_tile(nd, &[(GAS_HALON, 10.0), (GAS_O2, 50.0)], 400.0),
            ),
            (
                "pn_hydrogen",
                gas_tile(
                    nd,
                    &[(GAS_HYDROGEN, 200.0), (GAS_PROTO_NITRATE, 10.0)],
                    300.0,
                ),
            ),
            (
                "pn_tritium",
                gas_tile(
                    nd,
                    &[(GAS_TRITIUM, 100.0), (GAS_PROTO_NITRATE, 10.0)],
                    300.0,
                ),
            ),
            (
                "pn_bz",
                gas_tile(nd, &[(GAS_BZ, 100.0), (GAS_PROTO_NITRATE, 100.0)], 270.0),
            ),
            (
                "n2o_formation",
                gas_tile(nd, &[(GAS_O2, 20.0), (GAS_N2, 40.0), (GAS_BZ, 10.0)], 220.0),
            ),
            (
                "bz_formation",
                gas_tile(nd, &[(GAS_N2O, 20.0), (GAS_PLASMA, 20.0)], 300.0),
            ),
            (
                "pluoxium",
                gas_tile(
                    nd,
                    &[(GAS_CO2, 20.0), (GAS_O2, 20.0), (GAS_TRITIUM, 1.0)],
                    200.0,
                ),
            ),
            (
                "nitrium_formation",
                gas_tile(
                    nd,
                    &[(GAS_TRITIUM, 30.0), (GAS_N2, 20.0), (GAS_BZ, 10.0)],
                    2000.0,
                ),
            ),
            (
                "freon_formation",
                gas_tile(
                    nd,
                    &[(GAS_PLASMA, 10.0), (GAS_CO2, 10.0), (GAS_BZ, 10.0)],
                    800.0,
                ),
            ),
            (
                "noblium",
                gas_tile(nd, &[(GAS_N2, 20.0), (GAS_TRITIUM, 10.0)], 10.0),
            ),
            (
                "healium",
                gas_tile(nd, &[(GAS_BZ, 10.0), (GAS_FREON, 10.0)], 100.0),
            ),
            (
                "zauker_formation",
                gas_tile(
                    nd,
                    &[(GAS_HYPER_NOBLIUM, 1.0), (GAS_NITRIUM, 10.0)],
                    60000.0,
                ),
            ),
            (
                "pn_formation",
                gas_tile(nd, &[(GAS_PLUOXIUM, 10.0), (GAS_HYDROGEN, 10.0)], 6000.0),
            ),
            (
                "antinoblium",
                gas_tile(nd, &[(GAS_ANTINOBLIUM, 5.0), (GAS_N2, 100.0)], 300.0),
            ),
            (
                "miasma",
                gas_tile(nd, &[(GAS_MIASMA, 50.0), (GAS_N2, 50.0)], 500.0),
            ),
            (
                "zauker_decomposition",
                gas_tile(nd, &[(GAS_ZAUKER, 50.0), (GAS_N2, 50.0)], 300.0),
            ),
            (
                "sealed_cooling",
                gas_tile(AtmosMode::Sealed, &[(GAS_O2, 50.0)], 1000.0),
            ),
        ]
    }

    /// Two tiles side by side with a wall between them that conducts heat; the west one airtight
    /// to the east. `west` and `east` are their temperatures, `conductivity` both tiles' value.
    fn wall_pair(map: &mut Map, x0: i32, y0: i32, west: f32, east: f32, conductivity: f32) {
        let mut a = gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 100.0)], west);
        let mut b = gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 100.0)], east);
        for tile in [&mut a, &mut b] {
            tile.superconductivity.east = conductivity;
            tile.superconductivity.west = conductivity;
        }
        a.airtight_directions = AirtightDirections::EAST;
        map.room(x0, y0, 2, 1, &a);
        map.set(x0 + 1, y0, &b);
    }

    /// The wall-conduction cases: cold, hot, and hot enough for the hotspot half.
    const WALL_CASES: [(&str, f32, f32, f32); 3] = [
        ("cold", 200.0, 100.0, 0.01),
        ("hot", 1000.0, 300.0, 0.4),
        ("hotspot_half", 2000.0, 300.0, 0.4),
    ];

    /// FNV-1a over a tile's state that the reactions write (not `updates`: the hot-ice roll is
    /// random).
    fn fold_tile(mut hash: u64, tile: &Tile) -> u64 {
        let mut words: Vec<u32> = tile.gases.values.iter().map(|v| v.to_bits()).collect();
        for v in [
            tile.thermal_energy,
            tile.fuel_burnt,
            tile.radiation_energy,
            tile.nuclear_particles,
            tile.hallucination_strength,
            tile.hotspot_temperature,
            tile.hotspot_volume,
        ] {
            words.push(v.to_bits());
        }
        for word in words {
            for byte in word.to_le_bytes() {
                hash ^= byte as u64;
                hash = hash.wrapping_mul(0x100000001b3);
            }
        }
        hash
    }

    /// Runs every reaction scenario and wall case for 8 ticks of `tick` s and returns each one's
    /// digest of the tile states after every tick.
    fn reaction_digests(tick: f32) -> Vec<(String, u64)> {
        let scenarios = reaction_scenarios();
        let mut map = Map::new(AirSettings::flux_for(FAST, tick));
        let mut places: Vec<(String, Vec<(i32, i32)>)> = Vec::new();
        for (i, (name, tile)) in scenarios.iter().enumerate() {
            let x = 10 + 3 * i as i32;
            map.room(x, 10, 1, 1, tile);
            places.push((name.to_string(), vec![(x, 10)]));
        }
        for (i, &(name, west, east, conductivity)) in WALL_CASES.iter().enumerate() {
            let x = 10 + 4 * i as i32;
            wall_pair(&mut map, x, 20, west, east, conductivity);
            places.push((format!("wall_{name}"), vec![(x, 20), (x + 1, 20)]));
        }
        let mut digests: Vec<u64> = vec![0xcbf29ce484222325; places.len()];
        for _ in 0..8 {
            map.tick();
            for (digest, (_, cells)) in digests.iter_mut().zip(&places) {
                for &(x, y) in cells {
                    *digest = fold_tile(*digest, &map.get(x, y));
                }
            }
        }
        places
            .into_iter()
            .map(|(name, _)| name)
            .zip(digests)
            .collect()
    }

    /// At 0.25 s ticks every scaled rule does today's arithmetic bit for bit. The
    /// digests were taken from the same scenarios on the code before the scaling (`ad9f6da11f`),
    /// except that of hydrogen: its steam waits for the tile's next condensation report.
    #[test]
    fn quarter_second_tick_is_todays_reaction() {
        let digests = reaction_digests(0.25);
        let mut wrong = Vec::new();
        for (name, digest) in &digests {
            println!("T7DIGEST\t{name}\t{digest:#018x}");
            match TODAYS_REACTION_DIGESTS.iter().find(|(n, _)| n == name) {
                Some(&(_, expected)) if expected == *digest => {}
                _ => wrong.push(name.clone()),
            }
        }
        assert_eq!(digests.len(), TODAYS_REACTION_DIGESTS.len());
        assert!(wrong.is_empty(), "changed at 0.25 s ticks: {wrong:?}");
    }

    /// One tick of each reaction scenario at 0.1 s moves every gas, and the heat, by
    /// `reaction_scale(f, 0.4)` of what a 0.25 s tick moves, f being the largest share of a gas the
    /// 0.25 s tick uses up; unscaled, both ticks would move the same. Healium and proto-nitrate
    /// formation get the reactants of `reaction_scenarios()` in bulk here (those use one up whole, where the scale is 1
    /// either way), and an oxygen-lean plasma fire checks that the oxygen share counts. N2O
    /// formation is a one-tick rule and is not scaled.
    #[test]
    fn every_reaction_scales_in_one_tick() {
        let nd = AtmosMode::NoDecay;
        let mut scenarios: Vec<(&str, Tile)> = reaction_scenarios()
            .into_iter()
            .filter(|(name, _)| !matches!(*name, "n2o_formation" | "healium" | "pn_formation"))
            .collect();
        scenarios.extend([
            (
                "healium",
                gas_tile(nd, &[(GAS_BZ, 1000.0), (GAS_FREON, 1000.0)], 100.0),
            ),
            (
                "pn_formation",
                gas_tile(nd, &[(GAS_PLUOXIUM, 300.0), (GAS_HYDROGEN, 1000.0)], 6000.0),
            ),
            (
                "plasma_oxygen_lean",
                gas_tile(nd, &[(GAS_PLASMA, 1000.0), (GAS_O2, 10.0)], 1700.0),
            ),
        ]);
        for (name, tile) in scenarios {
            let start = reaction_tile(&reaction_map(0.25, std::slice::from_ref(&tile)), 0);
            let one_tick = |tick: f32| {
                let map = reaction_map(tick, std::slice::from_ref(&tile));
                map.tick();
                reaction_tile(&map, 0)
            };
            let (full, short) = (one_tick(0.25), one_tick(0.1));
            let mut share = 0.0f64;
            let mut ratios = Vec::new();
            for g in 0..start.gases.values.len() {
                let s0 = start.gases.values[g] as f64;
                let d25 = full.gases.values[g] as f64 - s0;
                let d10 = short.gases.values[g] as f64 - s0;
                if d25 < 0.0 && s0 > 0.0 {
                    share = share.max(-d25 / s0);
                }
                if d25.abs() > 1e-4 {
                    ratios.push(d10 / d25);
                }
            }
            let e0 = start.thermal_energy as f64;
            let heat_moved = full.thermal_energy as f64 - e0;
            if heat_moved.abs() > 1e-4 * e0.abs() {
                ratios.push((short.thermal_energy as f64 - e0) / heat_moved);
            }
            let expected = simulate::reaction_scale(share as f32, 0.4) as f64;
            assert!(
                expected < 0.9,
                "{name}: a whole reactant used up (share {share})"
            );
            assert!(!ratios.is_empty(), "{name}: nothing reacted");
            for ratio in ratios {
                assert!(
                    (ratio - expected).abs() <= 0.015,
                    "{name}: moved {ratio} of a 0.25 s tick, expected {expected} (share {share})"
                );
            }
        }
    }

    /// The digests of `reaction_digests(0.25)` on `ad9f6da11f`, before the scaling.
    const TODAYS_REACTION_DIGESTS: &[(&str, u64)] = &[
        ("plasma", 0x4a48e13932d14f77),
        ("plasma_hotspot", 0xc745f4153048864c),
        ("plasma_supersaturated", 0xc095ed4163d971d4),
        ("tritium", 0xd661bb5c697d024a),
        ("freon", 0x214fcd1623879fdb),
        ("hydrogen", 0x9cc771c457b764f7),
        ("n2o_breakdown", 0xcccb53f4798c2f75),
        ("agent_b", 0x57dbe68b5850bf42),
        ("nitrium_decomposition", 0x0aa839be711f3026),
        ("halon", 0xc861b1ad6194a6e2),
        ("pn_hydrogen", 0xe6d82e29806c8abd),
        ("pn_tritium", 0x94fd2debda9e0803),
        ("pn_bz", 0x2a4dce43f9c1b73e),
        ("n2o_formation", 0xa1509f5ea01f8925),
        ("bz_formation", 0x03f6df2d02e77a45),
        ("pluoxium", 0xd3e4fae1f1c64c0d),
        ("nitrium_formation", 0x225451f5b8aee5d8),
        ("freon_formation", 0xefd86e43694121e8),
        ("noblium", 0x413a76c2e56ae525),
        ("healium", 0x1ea804ca65276575),
        ("zauker_formation", 0x41d3d97f7011c21d),
        ("pn_formation", 0xd5f5372d1d9ff865),
        ("antinoblium", 0xe5e4753fcf0c8f16),
        ("miasma", 0xbd1a17e63aa738ce),
        ("zauker_decomposition", 0x5b177e53bbcefd5d),
        ("sealed_cooling", 0xfcd4e365bd887100),
        ("wall_cold", 0xd607598bed16bb92),
        ("wall_hot", 0xf4176cc84f3042e5),
        ("wall_hotspot_half", 0x454a38b7b7501daa),
    ];
    #[test]
    fn border_share_cuts_only_past_five_borders() {
        assert_eq!(border_share(0.2, 5, 4), 0.2);
        assert_eq!(border_share(0.2, 0, 5), 0.2);
        assert_eq!(border_share(0.1, 0, 0), 0.1);
        assert!((border_share(0.2, 6, 5) - 0.2 * 5.0 / 6.0).abs() < 1e-7);
        assert!((border_share(0.2, 4, 6) - 0.2 * 5.0 / 6.0).abs() < 1e-7);
    }

    #[test]
    fn mixing_borders_count_what_mixing_mixes() {
        let mut s = Scratch::new();
        let mut vertical = vec![0u8; TILES];
        let i = index(30, 30);
        let around: Vec<usize> = (0..DIRECTIONS.len())
            .map(|dir| neighbour(i, dir).unwrap())
            .collect();
        s.kind[i] = CELL;
        for &j in &around {
            s.kind[j] = CELL;
        }
        s.open[i] = 0b1111 | OPEN_ABOVE | OPEN_BELOW;
        assert_eq!(
            mixing_borders(&s, &vertical, i),
            0,
            "no vertical border, not counted"
        );
        vertical[i] = 2;
        assert_eq!(mixing_borders(&s, &vertical, i), 6);
        s.kind[around[0]] = SPACE;
        assert_eq!(mixing_borders(&s, &vertical, i), 5, "a border into space");
        s.open[i] &= !(1 << 1);
        assert_eq!(mixing_borders(&s, &vertical, i), 4, "a closed border");
        s.kind[i] = EXPOSED;
        s.kind[around[2]] = EXPOSED;
        assert_eq!(mixing_borders(&s, &vertical, i), 3, "two environments");
        assert!(mixes(CELL, CELL) && mixes(CELL, EXPOSED) && mixes(EXPOSED, CELL));
        assert!(!mixes(CELL, SPACE) && !mixes(SPACE, CELL) && !mixes(EXPOSED, EXPOSED));
    }
}
