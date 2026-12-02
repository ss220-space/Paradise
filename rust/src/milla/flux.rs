//! The pressure-flux air model.
//!
//! Per tick and level:
//! 1. Solve one scalar, the total moles per tile, implicitly: `(1 + sum c) n_i - sum c n_j = n_old_i`,
//!    with conductance `c` = FLUX_CONDUCTANCE between open neighbours and the vent conductance
//!    (the speed knob) towards space, both per game second times the game time the tick covers, by red-black SOR over the tiles that need it, to convergence.
//! 2. Mix the gases between open neighbours at today's diffusion rate, as an exchange of equal
//!    moles, so composition and heat spread in still air and total moles stay as solved. A tick
//!    solved in substeps mixes once per substep.
//! 3. Move every gas and its heat along the fluxes `c * (n_i - n_j)` the solve implies. Flow only
//!    goes from a higher to a lower `n`, so tiles taken in order of `n` form a DAG: one pass in that
//!    order moves gas exactly, many tile volumes per tick, conserving every gas and the energy.
//!
//! When the solve does not converge within the pass cap, the level falls back to the legacy solver
//! for that tick, and the fallback is counted.

use crate::milla::constants::*;
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::{AIR_MODEL, FLUX_FALLBACKS, FLUX_VENT_CONDUCTANCE};
use meowtonin::ByondResult;
use std::cell::RefCell;
use std::sync::atomic::Ordering::Relaxed;

/// Which solver moves the air.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum AirModel {
    /// Per-gas diffusion with wind, the model MILLA was ported with.
    Legacy,
    /// The pressure-flux model in this file.
    Flux,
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
    /// Conductance from a tile to space, for one substep: the vent speed knob times its length.
    pub(crate) vent_conductance: f64,
    /// Share of the smaller side's moles two open neighbours swap to mix, per substep: the mixing
    /// rate per game second times the substep's length.
    pub(crate) mixing_share: f32,
    /// Most SOR passes before the level falls back to the legacy solver for the tick.
    pub(crate) max_passes: usize,
}

impl AirSettings {
    /// The flux model with the given vent conductance per game second, for a tick of
    /// FLUX_TUNING_TICK_SECONDS.
    pub(crate) fn flux(vent_conductance: f32) -> Self {
        Self::flux_for(vent_conductance, FLUX_TUNING_TICK_SECONDS)
    }

    /// The flux model with the given vent conductance per game second, for a tick that covers
    /// `tick_seconds` of game time. Both are clamped to their allowed ranges.
    pub(crate) fn flux_for(vent_conductance: f32, tick_seconds: f32) -> Self {
        let dt = clamp_tick_seconds(tick_seconds);
        // The small margin keeps a tick of exactly FLUX_SUBSTEP_SECONDS_MAX, give or take float
        // error, at one substep.
        let substeps = ((dt / FLUX_SUBSTEP_SECONDS_MAX - 1e-4).ceil() as usize).max(1);
        let substep = dt as f64 / substeps as f64;
        AirSettings {
            model: AirModel::Flux,
            substeps,
            conductance: FLUX_CONDUCTANCE as f64 * substep,
            vent_conductance: clamp_vent_conductance(vent_conductance) as f64 * substep,
            mixing_share: FLUX_MIXING_RATE * substep as f32,
            max_passes: FLUX_MAX_PASSES,
        }
    }

    pub(crate) fn legacy() -> Self {
        AirSettings {
            model: AirModel::Legacy,
            ..Self::flux(FLUX_VENT_CONDUCTANCE_DEFAULT)
        }
    }

    /// What BYOND last set, read once per tick, for a tick that covers `tick_seconds`.
    pub(crate) fn current(tick_seconds: f32) -> Self {
        let settings = Self::flux_for(FLUX_VENT_CONDUCTANCE.load(Relaxed), tick_seconds);
        match AIR_MODEL.load(Relaxed) {
            AIR_MODEL_LEGACY => AirSettings {
                model: AirModel::Legacy,
                ..settings
            },
            _ => settings,
        }
    }
}

/// Keeps the vent conductance per game second inside the tested range; anything not finite gets
/// the default. The one place the knob's range is enforced.
pub(crate) fn clamp_vent_conductance(value: f32) -> f32 {
    if value.is_finite() {
        value.clamp(FLUX_VENT_CONDUCTANCE_MIN, FLUX_VENT_CONDUCTANCE_MAX)
    } else {
        FLUX_VENT_CONDUCTANCE_DEFAULT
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
            let stats =
                SCRATCH.with(|scratch| flow_flux(prev, next, settings, &mut scratch.borrow_mut()));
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

/// Per-thread working memory, on the heap: MILLA's workers have small stacks.
struct Scratch {
    kind: Vec<u8>,
    /// `wall` of each tile, AXIS_X in bit 0 and AXIS_Y in bit 1.
    walls: Vec<u8>,
    /// Open borders of each cell or exposed tile, bit d for DIRECTIONS[d].
    open: Vec<u8>,
    flags: Vec<u8>,
    /// Moles at the start of the tick, as the tile holds them (f32, so f64 adds nothing).
    n_old: Vec<f32>,
    /// The solve's moles; slot TILES is always 0.
    n: Vec<f64>,
    /// The moles each substep's solve starts from: `n_old`, then the last substep's `n`.
    rhs: Vec<f64>,
    /// With more than one substep, the sum of every substep's `n`: the fluxes of the whole tick are
    /// the per-substep conductances times its differences. Empty until a tick has substeps.
    potential: Vec<f64>,
    /// For each cell, its open neighbours that are not space, in DIRECTIONS order, and slot TILES
    /// for the others, so a relaxation step reads four amounts without branching.
    neighbours: Vec<[u16; 4]>,
    /// For each cell, 1 / (1 + the sum of its border conductances).
    inv_diagonal: Vec<f64>,
    /// Pressures after this tick's move of map column x (slot 0) and x + 1 (slot 1), for the wind.
    pressure: [Vec<f32>; 2],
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
}

impl Scratch {
    fn new() -> Self {
        Scratch {
            kind: vec![BLOCKED; TILES],
            walls: vec![0; TILES],
            open: vec![0; TILES],
            flags: vec![0; TILES],
            n_old: vec![0.0; TILES],
            n: vec![0.0; TILES + 1],
            rhs: vec![0.0; TILES],
            potential: Vec::new(),
            neighbours: vec![[NO_NEIGHBOUR; 4]; TILES],
            inv_diagonal: vec![0.0; TILES],
            pressure: [vec![0.0; MAP_SIZE], vec![0.0; MAP_SIZE]],
            solve: [Vec::new(), Vec::new()],
            order: Vec::new(),
            mix_gases: Vec::new(),
            mix_energy: Vec::new(),
            mixed: Vec::new(),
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
            + vec(self.n.capacity(), size_of_val(&0.0f64))
            + vec(self.rhs.capacity(), size_of_val(&0.0f64))
            + vec(self.potential.capacity(), size_of_val(&0.0f64))
            + vec(self.neighbours.capacity(), size_of_val(&[0u16; 4]))
            + vec(self.inv_diagonal.capacity(), size_of_val(&0.0f64))
            + vec(self.pressure[0].capacity() + self.pressure[1].capacity(), 4)
            + vec(self.solve[0].capacity() + self.solve[1].capacity(), 4)
            + vec(self.order.capacity(), 4)
            + vec(self.mix_gases.capacity(), size_of_val(&[0.0f32; GAS_COUNT]))
            + vec(self.mix_energy.capacity(), 4)
            + vec(self.mixed.capacity(), 4)
    }
}

/// The `neighbours` slot of a border with no amount to read: slot TILES of `n`, always 0.
const NO_NEIGHBOUR: u16 = TILES as u16;
const _: () = assert!(TILES < u16::MAX as usize);

thread_local! {
    static SCRATCH: RefCell<Scratch> = RefCell::new(Scratch::new());
}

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

#[inline]
fn tolerance(n_old: f64) -> f64 {
    FLUX_TOLERANCE + FLUX_TOLERANCE_RELATIVE * n_old
}

fn flow_flux(
    prev: &ZLevel,
    next: &mut ZLevel,
    settings: &AirSettings,
    s: &mut Scratch,
) -> FlowStats {
    let mut stats = FlowStats::default();
    let k = settings.conductance;
    let ks = settings.vent_conductance;

    // 1. What each tile is, its walls and its moles.
    for i in 0..TILES {
        let tile = prev.get_tile(i);
        let wall = next.get_tile(i).wall;
        s.walls[i] = wall[AXIS_X] as u8 | (wall[AXIS_Y] as u8) << 1;
        s.flags[i] = 0;
        let (kind, moles) = match tile.mode {
            AtmosMode::Space => (SPACE, 0.0),
            AtmosMode::ExposedTo { .. } => (EXPOSED, tile.gases.moles()),
            _ => (CELL, tile.gases.moles()),
        };
        if moles.is_finite() && moles >= 0.0 && tile.thermal_energy.is_finite() {
            s.kind[i] = kind;
            s.n_old[i] = moles;
        } else {
            // Left alone this tick; sanitize() repairs it after.
            s.kind[i] = BLOCKED;
            s.n_old[i] = 0.0;
        }
    }
    for i in 0..TILES {
        s.n[i] = s.n_old[i] as f64;
        s.rhs[i] = s.n[i];
    }
    s.solve[0].clear();
    s.solve[1].clear();

    // 2. Open borders, and the cells whose amount would change by more than the tolerance.
    for i in 0..TILES {
        let kind = s.kind[i];
        if kind != CELL && kind != EXPOSED {
            s.open[i] = 0;
            continue;
        }
        let mut open = 0u8;
        let mut num = 0.0f64;
        let mut den = 1.0f64;
        let mut neighbours = [NO_NEIGHBOUR; 4];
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
            if s.kind[j] != SPACE {
                neighbours[dir] = j as u16;
            }
            let c = if s.kind[j] == SPACE { ks } else { k };
            den += c;
            num += c * (s.n_old[j] as f64 - s.n_old[i] as f64);
        }
        s.open[i] = open;
        s.neighbours[i] = neighbours;
        s.inv_diagonal[i] = 1.0 / den;
        if kind == CELL && (num / den).abs() > tolerance(s.n_old[i] as f64) {
            s.flags[i] |= IN_SOLVE;
            s.solve[(i / MAP_SIZE + i % MAP_SIZE) % 2].push(i as u32);
        }
    }

    // 3. Red-black SOR on the cells that need it. A cell joins once a neighbour's amount moved by
    // more than the tolerance, so a cell left out would never change by more than that. A long
    // tick is solved in substeps, each from the last one's amounts.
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
                    s.rhs[i] = s.n[i];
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
                    let sum = s.n[nb[0] as usize]
                        + s.n[nb[1] as usize]
                        + s.n[nb[2] as usize]
                        + s.n[nb[3] as usize];
                    let target = (s.rhs[i] + k * sum) * s.inv_diagonal[i];
                    let open = s.open[i];
                    let old = s.n[i];
                    let new = (old + FLUX_OMEGA * (target - old)).max(0.0);
                    s.n[i] = new;
                    let tol = tolerance(s.n_old[i] as f64);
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
                s.potential[i] += s.n[i];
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

    // 5. Transfer along the fluxes, from the highest amount down.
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
    // The fluxes of the whole tick follow the potential: the amount itself with one substep, the
    // sum of the substeps' amounts with more. Either way they run from high to low potential only.
    let potential = if substeps > 1 { &s.potential } else { &s.n };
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
            flux[dir] = if s.kind[j] == SPACE {
                ks * potential[i]
            } else if potential[i] > potential[j] {
                k * (potential[i] - potential[j])
            } else {
                0.0
            };
            out += flux[dir];
        }
        if out <= 0.0 {
            continue;
        }
        if s.kind[i] == EXPOSED {
            emit_environment(prev, next, i, &flux, &s.kind);
        } else {
            let phi = (out / (s.n[i] + out)).clamp(0.0, 1.0);
            pass_on(next, i, &flux, out, phi, &s.kind, &mut stats);
        }
    }

    // 6. Wind for BYOND, today's formula (simulate::update_wind): +/-WIND_STRENGTH towards space
    // across open space borders, none across walls, elsewhere eased from the last tick's wind
    // towards the pressure bias. The pressures are the ones this tick's move left in `next`, each
    // tile's computed once: column x + 1 is filled while column x is walked.
    for y in 0..MAP_SIZE {
        s.pressure[1][y] = wind_pressure(next, &s.kind, y);
    }
    for x in 0..MAP_SIZE {
        s.pressure.swap(0, 1);
        if x + 1 < MAP_SIZE {
            for y in 0..MAP_SIZE {
                s.pressure[1][y] = wind_pressure(next, &s.kind, (x + 1) * MAP_SIZE + y);
            }
        }
        for y in 0..MAP_SIZE {
            let i = x * MAP_SIZE + y;
            let last = prev.get_tile(i).wind;
            let mut wind = [0.0f32; 2];
            for (axis, dir) in [(AXIS_X, 0usize), (AXIS_Y, 3usize)] {
                let Some(j) = neighbour(i, dir) else {
                    continue;
                };
                if s.walls[i] & (1 << axis) != 0 {
                    continue;
                }
                let (space_i, space_j) = (s.kind[i] == SPACE, s.kind[j] == SPACE);
                if space_i || space_j {
                    wind[axis] = match (space_i, space_j) {
                        (true, false) => -WIND_STRENGTH,
                        (false, true) => WIND_STRENGTH,
                        _ => 0.0,
                    };
                    continue;
                }
                if s.kind[i] == BLOCKED || s.kind[j] == BLOCKED {
                    continue;
                }
                let my_pressure = s.pressure[0][y];
                let their_pressure = if axis == AXIS_X {
                    s.pressure[1][y]
                } else {
                    s.pressure[0][y + 1]
                };
                let combined = my_pressure + their_pressure;
                if !(combined > 0.0) {
                    continue;
                }
                let bias = 2.0 * (my_pressure / combined) - 1.0;
                let eased = last[axis] + WIND_ACCELERATION * (bias * WIND_STRENGTH - last[axis]);
                if eased.is_finite() {
                    wind[axis] = eased.clamp(-MAX_WIND, MAX_WIND);
                }
            }
            if next.get_tile(i).wind != wind {
                next.get_tile_mut(i).wind = wind;
            }
        }
    }

    stats
}

/// A tile's pressure for the wind, read from `next` after the move; 0 where the wind does not
/// read it (space, blocked).
#[inline]
fn wind_pressure(next: &ZLevel, kind: &[u8], i: usize) -> f32 {
    match kind[i] {
        CELL | EXPOSED => next.get_tile(i).pressure(),
        _ => 0.0,
    }
}

/// Swaps an equal number of moles between tiles `i` and `j`, from their start-of-tick contents in
/// `prev`; only the sides that are cells take the change.
fn mix(
    prev: &ZLevel,
    next: &mut ZLevel,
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
        let tile = next.get_tile_mut(i);
        for gas in 0..GAS_COUNT {
            tile.gases.values[gas] += delta[gas];
        }
        tile.gases.set_dirty();
        tile.thermal_energy += energy;
    }
    if write_j {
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

/// Cell `i` keeps `1 - phi` of what it holds (its own air plus what flowed in) and passes the rest
/// on along its outflows, with the gas's share of the heat. Air into space or an environment is gone.
fn pass_on(
    next: &mut ZLevel,
    i: usize,
    flux: &[f64; 4],
    out: f64,
    phi: f64,
    kind: &[u8],
    stats: &mut FlowStats,
) {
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
        match kind[j] {
            CELL => {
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
    let tile = next.get_tile_mut(i);
    for gas in 0..GAS_COUNT {
        tile.gases.values[gas] = (gases[gas] as f64 * (1.0 - phi)) as f32;
    }
    tile.gases.set_dirty();
    tile.thermal_energy = (tile.thermal_energy as f64 - gas_heat * phi).max(0.0) as f32;
}

/// Exposed tile `i` is a fixed environment: it sends its own air, at its own temperature, along its
/// outflows and is never depleted.
fn emit_environment(prev: &ZLevel, next: &mut ZLevel, i: usize, flux: &[f64; 4], kind: &[u8]) {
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
        let tile = next.get_tile_mut(j);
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
    use std::time::Instant;

    const FAST: f32 = FLUX_VENT_CONDUCTANCE_MAX;
    const SLOW: f32 = FLUX_VENT_CONDUCTANCE_MIN;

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
                let all_space =
                    simulate::post_process(&prev, &mut next, &envs, &interesting, 0).unwrap();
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
    /// research prototype.
    fn vent_map(scenario: &str, settings: AirSettings) -> (Map, (i32, i32)) {
        let mut map = Map::new(settings);
        let (w, h) = match scenario {
            "room10" => (10, 10),
            "hall30" => (30, 30),
            "corr100" => (100, 1),
            _ => unreachable!(),
        };
        map.room(100, 100, w, h, &air());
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

    /// Game seconds until the vented map's mean pressure is at 50 % and 10 %, full ticks of
    /// `tick_seconds` each, interpolated between ticks on the log of the pressure (a vent decays
    /// about exponentially), so ticks of different lengths compare.
    fn vent_seconds(scenario: &str, tick_seconds: f32, vent_conductance: f32) -> [f64; 2] {
        let settings = AirSettings::flux_for(vent_conductance, tick_seconds);
        let (map, _) = vent_map(scenario, settings);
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

    /// The knob's two ends, in game seconds: the fastest vents a 10x10 room to 10 % in at most
    /// 1.5 s (and at most 6 ticks of the tuning tick, D-009), the slowest lands in the real-life
    /// band of 1.2-1.9 s.
    #[test]
    fn vent_speed_knob_ends() {
        let fast = vent("room10", AirSettings::flux(FAST), 100);
        assert!(fast.t[1] != 0 && fast.t[1] <= 6, "fastest: {fast:?}");
        let fast_seconds = vent_seconds("room10", FLUX_TUNING_TICK_SECONDS, FAST)[1];
        assert!(fast_seconds <= 1.5, "fastest: {fast_seconds} s");
        let slow_seconds = vent_seconds("room10", FLUX_TUNING_TICK_SECONDS, SLOW)[1];
        assert!(
            (1.2..=1.9).contains(&slow_seconds),
            "slowest: {slow_seconds} s"
        );
        // The knob is clamped to its tested range, per game second, then scaled by the tick.
        let tick = FLUX_TUNING_TICK_SECONDS as f64;
        assert_eq!(AirSettings::flux(1e6).vent_conductance, FAST as f64 * tick);
        assert_eq!(AirSettings::flux(0.0).vent_conductance, SLOW as f64 * tick);
        assert_eq!(
            AirSettings::flux(f32::NAN).vent_conductance,
            FLUX_VENT_CONDUCTANCE_DEFAULT as f64 * tick
        );
        assert_eq!(
            AirSettings::flux_for(1e6, 0.25).vent_conductance,
            FAST as f64 * 0.125
        );
    }

    /// D-023: the speeds are per game second, so a room and a hall vent in the same game time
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
                        "VENTSECONDS {scenario} knob {knob} t{} at 0.1/0.15/0.25 s: {:.3} / {:.3} / {:.3} s, spread {:.1} %",
                        if slot == 0 { 50 } else { 10 },
                        column[0],
                        column[1],
                        column[2],
                        spread * 100.0
                    );
                    assert!(
                        spread <= 0.1,
                        "{scenario} knob {knob} slot {slot}: {column:?}, spread {spread}"
                    );
                }
            }
        }
    }

    /// The tick length's limits: a time that is not finite or not positive is refused (the tick
    /// runs as one of the tuning length), one outside the range is clamped, and the air comes out
    /// exactly as from the tick it was turned into. The substeps keep each solve and each mixing
    /// pass at most FLUX_SUBSTEP_SECONDS_MAX long, so the explicit mixing share stays at most 0.25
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
            assert!(settings.mixing_share <= 0.25, "{tick}: {settings:?}");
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

    /// D-026: gases and heat mix at the same rate per game second at any tick length. Two rooms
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
            // heat_spreads_at_todays_rate_in_still_air) and holds the other's gas.
            let (a, b) = (map.get(52, 52), map.get(68, 57));
            assert!(
                a.temperature() < 600.0 - 9.0 && b.temperature() > 150.0 + 9.0,
                "knob {knob}, {tick} s ticks: temperatures {} and {}",
                a.temperature(),
                b.temperature()
            );
            assert!(a.gases.plasma() > 1.0 && b.gases.o2() > 1.0);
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

    /// Still air under both models: a hot sealed tile cools, a hot no-decay tile does not, a
    /// uniform room on fire burns the same, and an exposed tile feeds its room with its own air.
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

        // Exposed to an environment of nitrogen: a vacuum room fills with it.
        let mut map = Map::new(AirSettings::flux(FAST));
        let environment = gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], T20C);
        let id = map.buffers.create_environment(environment);
        map.room(10, 10, 4, 4, &vacuum());
        let mut exposed = vacuum();
        exposed.mode = AtmosMode::ExposedTo { environment_id: id };
        map.set(14, 12, &exposed);
        for _ in 0..40 {
            map.tick();
        }
        for &(x, y) in &map.cells {
            let tile = map.get(x, y);
            assert!(
                (tile.gases.n2() - 100.0).abs() < 1.0,
                "({x}, {y}) {}",
                tile.gases.n2()
            );
            assert!((tile.temperature() - T20C).abs() < 1.0);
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

    /// The API sets the model and the knob for the next tick, clamps the knob and refuses nonsense.
    #[test]
    fn api_sets_air_model() {
        internal_set_air_model(0.0, Some(300.0)).unwrap();
        assert_eq!(internal_get_air_model()[..2], [0.0, 300.0]);
        assert_eq!(AirSettings::current(0.15).model, AirModel::Legacy);
        // Per game second, scaled by the tick length.
        assert_eq!(
            AirSettings::current(0.15).vent_conductance,
            300.0 * 0.15f32 as f64
        );
        internal_set_air_model(1.0, Some(1000.0)).unwrap();
        assert_eq!(internal_get_air_model()[..2], [1.0, FAST]);
        assert_eq!(AirSettings::current(0.15).model, AirModel::Flux);
        internal_set_air_model(1.0, None).unwrap();
        assert_eq!(internal_get_air_model()[1], FAST);
        assert!(internal_set_air_model(2.0, None).is_err());
        assert!(internal_set_air_model(1.0, Some(f32::NAN)).is_err());
        // A model that is not exactly 0 or 1 is refused and changes nothing, NaN included (a cast
        // would read it as 0, legacy).
        for bad in [f32::NAN, f32::INFINITY, f32::NEG_INFINITY, 0.5, 1.7] {
            assert!(internal_set_air_model(bad, Some(300.0)).is_err(), "{bad}");
            assert_eq!(internal_get_air_model()[..2], [1.0, FAST], "{bad}");
        }
        internal_set_air_model(1.0, Some(FLUX_VENT_CONDUCTANCE_DEFAULT)).unwrap();
    }

    /// The wind DM reads is today's (simulate::update_wind) on the pressures the move left: every
    /// border's wind is the last tick's eased towards the pressure bias, +/-WIND_STRENGTH at space
    /// borders, 0 across walls; inside a venting room it points down the gradient, at the hole.
    #[test]
    fn wind_follows_todays_formula() {
        for settings in [AirSettings::flux(FAST), AirSettings::flux(SLOW)] {
            let (map, hole) = vent_map("room10", settings);
            let region = |f: &mut dyn FnMut(i32, i32)| {
                for x in 97..113 {
                    for y in 97..113 {
                        f(x, y);
                    }
                }
            };
            let (mut walls_seen, mut interior_seen) = (0, 0);
            for tick in 1..=8 {
                let mut last = std::collections::HashMap::new();
                region(&mut |x, y| {
                    last.insert((x, y), map.get(x, y).wind);
                });
                map.flow();
                region(&mut |x, y| {
                    let tile = map.get(x, y);
                    for (axis, (dx, dy)) in AXES.iter().enumerate() {
                        let other = map.get(x + dx, y + dy);
                        let space = (
                            tile.mode == AtmosMode::Space,
                            other.mode == AtmosMode::Space,
                        );
                        let expected = if tile.wall[axis] {
                            walls_seen += 1;
                            0.0
                        } else if space.0 || space.1 {
                            match space {
                                (true, false) => -WIND_STRENGTH,
                                (false, true) => WIND_STRENGTH,
                                _ => 0.0,
                            }
                        } else {
                            let (mine, theirs) = (tile.pressure(), other.pressure());
                            if mine + theirs <= 0.0 {
                                0.0
                            } else {
                                let bias = 2.0 * (mine / (mine + theirs)) - 1.0;
                                let last = last[&(x, y)][axis];
                                last + WIND_ACCELERATION * (bias * WIND_STRENGTH - last)
                            }
                        };
                        let got = tile.wind[axis];
                        assert!(
                            (got - expected).abs() <= 1e-5 * expected.abs().max(1.0),
                            "tick {tick} ({x}, {y}) axis {axis}: wind {got}, today's formula {expected}"
                        );
                    }
                });
                // Near the hole, along its row, the air runs east, at the hole, and not at full
                // strength. (Far from it the gradient is within the solve's tolerance.)
                for x in hole.0 - 5..hole.0 - 1 {
                    let wind = map.get(x, hole.1).wind[AXIS_X];
                    assert!(
                        wind > 0.0 && wind < WIND_STRENGTH,
                        "tick {tick} ({x}, {}): wind {wind}",
                        hole.1
                    );
                    interior_seen += 1;
                }
            }
            assert!(walls_seen > 0 && interior_seen > 0);
        }
    }

    /// The tiles DM is told are WIND-interesting, and how hard they push, stay in today's range
    /// while a room vents: over the vent, the largest push away from the hole (the tile next to the
    /// hole has the space border's full wind) is at most what legacy reaches over its own first 300
    /// ticks, and no tick flags more than an eighth of the room (before step 9a's wind fix every
    /// tile was flagged). Prints both models' first 10 ticks and the maxima with `--nocapture`.
    #[test]
    fn wind_interesting_tiles_stay_in_todays_range() {
        println!(
            "WINDCMP\tscenario\tmodel\ttick\twind_tiles\tmax_interior_push\tpush_next_to_hole"
        );
        for scenario in ["room10", "hall30"] {
            let mut maxima = Vec::new();
            for (name, settings, ticks) in [
                ("legacy", AirSettings::legacy(), 300),
                ("flux-fast", AirSettings::flux(FAST), 100),
                ("flux-slow", AirSettings::flux(SLOW), 200),
            ] {
                let (map, hole) = vent_map(scenario, settings);
                let room_tiles = map.cells.len();
                let (mut most, mut hardest) = (0, 0.0f32);
                for tick in 1..=ticks {
                    let tiles = map.tick();
                    let (mut count, mut interior, mut at_hole) = (0, 0.0f32, 0.0f32);
                    for t in tiles
                        .iter()
                        .filter(|t| t.reasons.contains(ReasonFlags::WIND))
                    {
                        count += 1;
                        let push = (t.wind_x * t.wind_x + t.wind_y * t.wind_y).sqrt();
                        let at = (t.coords.x() as i32 - 1, t.coords.y() as i32 - 1);
                        if at == (hole.0 - 1, hole.1) {
                            at_hole = push;
                        } else if at != hole {
                            interior = interior.max(push);
                        }
                    }
                    if tick <= 10 {
                        println!(
                            "WINDCMP\t{scenario}\t{name}\t{tick}\t{count}\t{interior:.3}\t{at_hole:.3}"
                        );
                    }
                    most = most.max(count);
                    hardest = hardest.max(interior);
                }
                println!("WINDMAX\t{scenario}\t{name}\t{ticks} ticks\t{most}\t{hardest:.3}");
                maxima.push((name, most, hardest, room_tiles));
            }
            let (_, legacy_most, legacy_hardest, _) = maxima[0];
            for &(name, most, hardest, room_tiles) in &maxima[1..] {
                assert!(
                    most <= legacy_most && most <= room_tiles / 8 && hardest <= legacy_hardest,
                    "{scenario} {name}: {most} WIND tiles of {room_tiles}, push {hardest}; legacy {legacy_most}, {legacy_hardest}"
                );
            }
        }
    }

    /// Heat crosses between two still rooms at today's rate: a 10x10 room, its west half warmer than
    /// its east half at the same moles (so no bulk flow), flow phase only. Each tick the cold half's
    /// temperature rise (summed over its tiles) is within 10 % of legacy's, and the flux model keeps
    /// the energy exact. The energy each half gains is printed too: legacy's includes gas its
    /// pressure-bias wind pushes across, which the flux model does not move between equal moles.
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
                    map.set(x, y, &gas_tile(AtmosMode::Sealed, &[(GAS_N2, 100.0)], cool));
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
                SCRATCH.with(|scratch| scratch.borrow().heap_bytes())
            );
        }
    }
}
