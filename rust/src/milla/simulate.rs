use crate::milla::constants::*;
use crate::milla::flux::AirModel;
use crate::milla::model::*;
use core::f32;
use meowtonin::{ByondError, ByondResult, ByondXYZ};
use rand::RngExt;
use scc::Bag;
use std::collections::HashSet;
use std::error::Error;
use std::f32::consts::E;

pub(crate) fn find_walls(next: &mut ZLevel) {
    if next.is_dense() {
        find_walls_in(&mut next.dense_mut().unwrap());
    } else {
        next.mark_tiles_changing();
        find_walls_in(next);
    }
}

fn find_walls_in<N: LevelTilesMut>(next: &mut N) {
    for my_index in 0..MAP_SIZE * MAP_SIZE {
        let x = (my_index / MAP_SIZE) as i32;
        let y = (my_index % MAP_SIZE) as i32;

        for (axis, (dx, dy)) in AXES.iter().enumerate() {
            let wall = match ZLevel::maybe_get_index(x + dx, y + dy) {
                // Edge of the map, acts like a wall.
                None => true,
                Some(their_index) => {
                    let my_tile = next.get_tile(my_index);
                    let their_tile = next.get_tile(their_index);
                    // Something's blocking airflow.
                    (*dx > 0
                        && (my_tile
                            .airtight_directions
                            .contains(AirtightDirections::EAST)
                            || their_tile
                                .airtight_directions
                                .contains(AirtightDirections::WEST)))
                        || (*dy > 0
                            && (my_tile
                                .airtight_directions
                                .contains(AirtightDirections::NORTH)
                                || their_tile
                                    .airtight_directions
                                    .contains(AirtightDirections::SOUTH)))
                }
            };
            // Written only when it changes, so a uniform chunk keeps its one tile.
            if next.get_tile(my_index).wall[axis] != wall {
                mark(next, my_index, MarkSite::FindWalls);
                next.get_tile_mut(my_index).wall[axis] = wall;
            }
        }
    }
}

/// Calculate the new wind at each boundary.
pub(crate) fn update_wind(prev: &ZLevel, next: &mut ZLevel) {
    next.mark_tiles_changing();
    for my_index in 0..MAP_SIZE * MAP_SIZE {
        let x = (my_index / MAP_SIZE) as i32;
        let y = (my_index % MAP_SIZE) as i32;
        let my_tile = prev.get_tile(my_index);
        let i_am_space = my_tile.mode == AtmosMode::Space;
        let my_new_tile = next.get_tile(my_index);
        let mut wind = my_new_tile.wind;

        for (axis, (dx, dy)) in AXES.iter().enumerate() {
            let neighbor_index = match ZLevel::maybe_get_index(x + dx, y + dy) {
                Some(index) => index,
                None => {
                    wind[axis] = 0.0;
                    continue;
                }
            };

            let neighbor = prev.get_tile(neighbor_index);

            // No wind across walls.
            if my_new_tile.wall[axis] {
                wind[axis] = 0.0;
                continue;
            }

            // Space pulls air out through every open border, whichever side of it the space
            // tile is on. The wind lives on the border, so a space tile owns the border to its
            // +X/+Y neighbour and must point it back at itself.
            let neighbor_is_space = neighbor.mode == AtmosMode::Space;
            if i_am_space || neighbor_is_space {
                wind[axis] = match (i_am_space, neighbor_is_space) {
                    (true, false) => -WIND_STRENGTH,
                    (false, true) => WIND_STRENGTH,
                    _ => 0.0,
                };
                continue;
            }

            let my_pressure = my_tile.pressure();

            let combined_pressure = my_pressure + neighbor.pressure();

            // If there's no air, there's no wind.
            if combined_pressure <= 0.0 {
                wind[axis] = 0.0;
                continue;
            }

            // A bias from [-1.0, 1.0] representing how much air is flowing
            let pressure_bias = 2.0 * (my_pressure / combined_pressure) - 1.0;

            // New wind mixes the pressure bias with the old wind. The old wind may be a flux
            // tick's (moles per second, `flux::tile_wind`), far outside this model's range, on a
            // tick that falls back or after a switch of the model: `flow_air` would move gas by
            // 1.5^|wind|. Legacy's own wind never leaves +/-WIND_STRENGTH (each tick eases it
            // towards at most that), so the clamp changes nothing for it.
            let last = my_tile.wind[axis].clamp(-WIND_STRENGTH, WIND_STRENGTH);
            wind[axis] = (last + WIND_ACCELERATION * (pressure_bias * WIND_STRENGTH - last))
                .clamp(-MAX_WIND, MAX_WIND);
        }
        // Written only when it changes, so a uniform chunk keeps its one tile.
        if wind.map(f32::to_bits) != my_new_tile.wind.map(f32::to_bits) {
            next.get_tile_mut(my_index).wind = wind;
        }
    }
}

/// Tiles still changing after a flow pass. Later passes visit them in the set's order, which is
/// random per set.
#[cfg(not(test))]
type ActiveTiles = HashSet<usize>;
#[cfg(test)]
type ActiveTiles = HashSet<usize, flow_order::State>;

/// Lets a test fix the order flow passes visit tiles in, so two runs can be compared bit for bit.
#[cfg(test)]
pub(crate) mod flow_order {
    use std::cell::Cell;
    use std::hash::{BuildHasher, DefaultHasher, RandomState};

    thread_local! {
        /// Sets made on this thread hash with fixed keys instead of random ones.
        pub(crate) static FIXED: Cell<bool> = const { Cell::new(false) };
    }

    #[derive(Clone)]
    pub(crate) struct State(Option<RandomState>);

    impl Default for State {
        fn default() -> Self {
            State(if FIXED.get() {
                None
            } else {
                Some(RandomState::new())
            })
        }
    }

    impl BuildHasher for State {
        type Hasher = DefaultHasher;
        fn build_hasher(&self) -> DefaultHasher {
            match &self.0 {
                Some(random) => random.build_hasher(),
                None => DefaultHasher::new(),
            }
        }
    }
}

pub(crate) struct AirflowOutcome {
    active_tiles: ActiveTiles,
    max_gas_delta: f32,
    max_thermal_energy_delta: f32,
}

impl AirflowOutcome {
    fn new() -> Self {
        AirflowOutcome {
            active_tiles: ActiveTiles::with_capacity_and_hasher(1024, Default::default()),
            max_gas_delta: 0.0,
            max_thermal_energy_delta: 0.0,
        }
    }
}

/// Let the air flow until it stabilizes for this tick or we run out of patience.
pub(crate) fn flow_air(prev: &ZLevel, next: &mut ZLevel) -> ByondResult<AirflowOutcome> {
    let mut outcome = flow_air_once(prev, next, None)?;

    for _iter in 1..MAX_ITERATIONS {
        let new_outcome = flow_air_once(prev, next, Some(&outcome))?;

        // Check for significant changes.
        if new_outcome.max_gas_delta < GAS_CHANGE_SIGNIFICANCE
            && new_outcome.max_thermal_energy_delta < THERMAL_CHANGE_SIGNIFICANCE
        {
            return Ok(new_outcome);
        }

        outcome = new_outcome;
    }

    Ok(outcome)
}

/// Let the air flow at every active tile by one step.
pub(crate) fn flow_air_once(
    prev: &ZLevel,
    next: &mut ZLevel,
    maybe_old_outcome: Option<&AirflowOutcome>,
) -> ByondResult<AirflowOutcome> {
    let mut new_outcome = AirflowOutcome::new();

    if let Some(old_outcome) = maybe_old_outcome {
        for &my_index in &old_outcome.active_tiles {
            flow_air_once_at_index(prev, next, my_index, &mut new_outcome)?;
        }
    } else {
        for my_index in 0..MAP_SIZE * MAP_SIZE {
            flow_air_once_at_index(prev, next, my_index, &mut new_outcome)?;
        }
    }

    Ok(new_outcome)
}

pub(crate) fn flow_air_once_at_index(
    prev: &ZLevel,
    next: &mut ZLevel,
    my_index: usize,
    outcome: &mut AirflowOutcome,
) -> ByondResult<()> {
    let x = (my_index / MAP_SIZE) as i32;
    let y = (my_index % MAP_SIZE) as i32;
    let my_tile = prev.get_tile(my_index);

    // Skip tiles that can't change.
    match my_tile.mode {
        AtmosMode::Space | AtmosMode::ExposedTo { .. } => return Ok(()),
        _ => (),
    }

    // Save the values from the prior iteration
    let prev_iter = next.get_tile(my_index).clone();

    // Reset to original values (Gauss-Seidel step)
    {
        let my_new_tile = next.get_tile_mut(my_index);
        my_new_tile.gases.copy_from(&my_tile.gases);
        my_new_tile.thermal_energy = my_tile.thermal_energy;
    }

    let mut total_weighted_temperature = my_tile.temperature() * my_tile.heat_capacity();
    let mut total_temperature_weights: f32 = my_tile.heat_capacity();

    let mut outgoing_gas_mult = [0.0f32; GAS_COUNT];
    let mut new_gas_values = [0.0f32; GAS_COUNT];

    for i in 0..GAS_COUNT {
        new_gas_values[i] = my_tile.gases.values[i];
    }

    for (dir, (dx, dy)) in DIRECTIONS.iter().enumerate() {
        let axis = DIRECTION_AXIS[dir];

        let my_new_tile = next.get_tile(my_index);

        let neighbor_index = match ZLevel::maybe_get_index(x + dx, y + dy) {
            Some(value) => value,
            None => continue,
        };

        let neighbor_tile = next.get_tile(neighbor_index);

        // Don't do anything across walls.
        if dx + dy > 0 {
            if my_new_tile.wall[axis] {
                continue;
            }
        } else {
            if neighbor_tile.wall[axis] {
                continue;
            }
        }

        let (my_new_tile, new_neighbor) = next.get_pair_mut(my_index, neighbor_index);

        let wind = if dx + dy > 0 {
            my_new_tile.wind[axis]
        } else {
            -new_neighbor.wind[axis]
        };

        let (inflow, outflow) = calculate_flow_coefficients(wind);

        for i in 0..GAS_COUNT {
            let incoming = inflow * new_neighbor.gases.values[i];

            new_gas_values[i] += incoming;
            outgoing_gas_mult[i] += outflow;

            let temperature_weight = incoming * SPECIFIC_HEATS[i];
            total_weighted_temperature +=
                new_neighbor.temperature() * temperature_weight * TEMPERATURE_FLOW_RATE;
            total_temperature_weights += temperature_weight * TEMPERATURE_FLOW_RATE;
        }
    }

    let mut max_gas_delta = 0.0f32;
    let my_new_tile = next.get_tile_mut(my_index);

    for i in 0..GAS_COUNT {
        let divisor = 1.0 + outgoing_gas_mult[i];
        let new_value = if divisor > 0.0 {
            new_gas_values[i] / divisor
        } else {
            new_gas_values[i]
        };

        let old_value = prev_iter.gases.values[i];
        my_new_tile.gases.values[i] = new_value;

        if (old_value - new_value).abs() >= GAS_CHANGE_SIGNIFICANCE {
            let new_gas_delta = if old_value + new_value > 0.0 {
                (2.0 * old_value / (old_value + new_value) - 1.0).abs()
            } else {
                0.0
            };
            max_gas_delta = max_gas_delta.max(new_gas_delta);
        }
    }
    my_new_tile.gases.set_dirty();

    if total_temperature_weights > 0.0 {
        let new_temperature = total_weighted_temperature / total_temperature_weights;
        my_new_tile.thermal_energy = new_temperature * my_new_tile.heat_capacity();
    }

    let thermal_diff = (prev_iter.thermal_energy - my_new_tile.thermal_energy).abs();
    let new_thermal_energy_delta = if thermal_diff >= THERMAL_CHANGE_SIGNIFICANCE
        && prev_iter.thermal_energy + my_new_tile.thermal_energy > 0.0
    {
        (2.0 * prev_iter.thermal_energy / (prev_iter.thermal_energy + my_new_tile.thermal_energy)
            - 1.0)
            .abs()
    } else {
        0.0
    };

    outcome.max_gas_delta = outcome.max_gas_delta.max(max_gas_delta);
    outcome.max_thermal_energy_delta = outcome
        .max_thermal_energy_delta
        .max(new_thermal_energy_delta);

    if max_gas_delta >= GAS_CHANGE_SIGNIFICANCE_FRACTION
        || new_thermal_energy_delta >= THERMAL_CHANGE_SIGNIFICANCE_FRACTION
    {
        outcome.active_tiles.insert(my_index);
        for (dx, dy) in DIRECTIONS {
            if let Some(neighbor_index) = ZLevel::maybe_get_index(x + dx, y + dy) {
                outcome.active_tiles.insert(neighbor_index);
            }
        }
    }

    Ok(())
}

fn calculate_flow_coefficients(wind: f32) -> (f32, f32) {
    let mut inflow = DIFFUSION_SPEED;
    let mut outflow = DIFFUSION_SPEED;

    if wind != 0.0 {
        let wind_flow = (1.0 + WIND_SPEED).powf(wind.abs()) - 1.0;

        if wind > 0.0 {
            outflow += wind_flow;
        } else {
            inflow += wind_flow;
        }
    }

    (inflow, outflow)
}

/// Applies effects that happen after the main airflow routine:
/// * Tile modes
/// * Superconductivity
/// * Reactions
/// * Hotspot cleanup
/// * Sanitization
/// * Looking for interesting tiles.
///
/// `reaction_scale` is the tick's length over REACTION_REFERENCE_TICK_SECONDS: the tile modes,
/// superconduction and reactions scale their per-tick amounts by it (see `reaction_scale`).
///
/// Returns whether every tile was space. Test only: the ticks call `post_process_with`.
#[cfg(test)]
pub(crate) fn post_process(
    prev: &ZLevel,
    next: &mut ZLevel,
    environments: &Box<[Tile]>,
    new_interesting_tiles: &Bag<InterestingTile>,
    z: i32,
    reaction_scale: f32,
    model: AirModel,
) -> ByondResult<bool> {
    post_process_with(
        prev,
        next,
        environments,
        new_interesting_tiles,
        z,
        reaction_scale,
        model,
        None,
        &mut PostMarks::default(),
    )
}

/// The chunks a tick's `post_process` skips, from the `PostRecord`s of both buffers and
/// what the flow changed (`tick::plan_post`). A chunk is in `skip` when it and its four neighbour
/// chunks were quiet in the last tick's `post_process` (`PostRecord::quiet`), neither the flow
/// nor a write changed them since, and the reaction scale is the same: every input its tiles
/// read is then what it was in the last tick, where `post_process` changed nothing, so it would
/// change nothing now. Superconduction from a tile that runs can still change a tile of such a
/// chunk this tick; that tile, and the tile to its south, then run as usual (`Pokes`).
pub(crate) struct SkipPlan {
    pub(crate) skip: ChunkSet,
    /// Chunks of `skip` where this buffer may still hold per-buffer fields from an older tick:
    /// its tiles that are not space get them zeroed, as their `post_process_cell` would.
    pub(crate) zero: ChunkSet,
    /// Chunks of `skip` holding a tile that is not space, from the last tick's record.
    pub(crate) nonspace: ChunkSet,
}

/// What a `post_process` did per chunk, for the level's `PostRecord`.
#[derive(Default)]
pub(crate) struct PostMarks {
    /// Superconduction changed a bit of a tile in the chunk.
    pub(crate) conducted: ChunkSet,
    /// A tile of the chunk was reported as interesting.
    pub(crate) interesting: ChunkSet,
    /// A tile of the chunk that is not space was left with fuel burnt or a per-buffer field set.
    pub(crate) left_set: ChunkSet,
    /// A tile of the chunk that ran is not space.
    pub(crate) nonspace: ChunkSet,
    /// Test only: a tile of the chunk was skipped.
    #[cfg(test)]
    pub(crate) skipped: ChunkSet,
    #[cfg(test)]
    pub(crate) skipped_tiles: usize,
}

const POKED_WORDS: usize = (MAP_SIZE * MAP_SIZE).div_ceil(64);

thread_local! {
    /// The bits of `Pokes::tiles`, kept per thread so that a tick allocates them once.
    static POKED: std::cell::RefCell<Vec<u64>> = const { std::cell::RefCell::new(Vec::new()) };
}

/// The tiles whose heat superconduction changed so far in this `post_process`, by tile index,
/// and their chunks.
struct Pokes<'a> {
    tiles: &'a mut [u64],
    chunks: ChunkSet,
}

impl Pokes<'_> {
    #[inline]
    fn poke(&mut self, index: usize) {
        self.tiles[index / 64] |= 1 << (index % 64);
        self.chunks.insert(ChunkSet::chunk_of(index));
    }
    #[inline]
    fn is_poked(&self, index: usize) -> bool {
        self.tiles[index / 64] & (1 << (index % 64)) != 0
    }
    /// Whether the tile at `index` (map y `y`) of a skipped chunk must run: superconduction
    /// changed it, or changed its north neighbour, which it conducts into. Its east neighbour
    /// cannot have changed yet: only it and the tile south of that one, which runs later, write
    /// there.
    #[inline]
    fn must_run(&self, index: usize, y: usize) -> bool {
        self.is_poked(index) || (y + 1 < MAP_SIZE && self.is_poked(index + 1))
    }
    /// Whether a run of chunk `chunk` (chunk column `chunk_y`) may hold a tile that must run.
    #[inline]
    fn may_run(&self, chunk: usize, chunk_y: usize) -> bool {
        self.chunks.contains(chunk)
            || (chunk_y + 1 < COPY_CHUNKS_PER_SIDE && self.chunks.contains(chunk + 1))
    }
}

/// Whether a tile holds a per-buffer field that is not zero: what `post_process_cell` resets.
#[inline]
fn has_per_buffer_fields(tile: &Tile) -> bool {
    tile.radiation_energy.to_bits() != 0
        || tile.hallucination_strength.to_bits() != 0
        || tile.nuclear_particles.to_bits() != 0
        || tile.updates != ReasonFlags::NONE
        || tile.condensation_record_wait != 0
}

/// Zeroes the per-buffer fields of the tiles of `chunk` that are not space, as their
/// `post_process_cell` does first; writes only the tiles that need it.
fn zero_per_buffer_fields<N: LevelTilesMut>(next: &mut N, chunk: usize) {
    let x0 = (chunk / COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
    let y0 = (chunk % COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
    for x in x0..(x0 + COPY_CHUNK_SIZE).min(MAP_SIZE) {
        for y in y0..(y0 + COPY_CHUNK_SIZE).min(MAP_SIZE) {
            let index = x * MAP_SIZE + y;
            let tile = next.get_tile(index);
            if tile.mode != AtmosMode::Space && has_per_buffer_fields(tile) {
                let tile = next.get_tile_mut(index);
                tile.radiation_energy = 0.0;
                tile.hallucination_strength = 0.0;
                tile.updates = ReasonFlags::NONE;
                tile.condensation_record_wait = 0;
                tile.nuclear_particles = 0.0;
            }
        }
    }
}

/// `post_process`, skipping what `plan` allows, and recording in `marks` what it did.
#[allow(clippy::too_many_arguments)]
pub(crate) fn post_process_with(
    prev: &ZLevel,
    next: &mut ZLevel,
    environments: &Box<[Tile]>,
    new_interesting_tiles: &Bag<InterestingTile>,
    z: i32,
    reaction_scale: f32,
    model: AirModel,
    plan: Option<&SkipPlan>,
    marks: &mut PostMarks,
) -> ByondResult<bool> {
    POKED.with_borrow_mut(|tiles| {
        tiles.clear();
        tiles.resize(POKED_WORDS, 0);
        let mut pokes = Pokes {
            tiles,
            chunks: ChunkSet::default(),
        };
        let mut all_space = if prev.is_dense() && next.is_dense() {
            let mut next = next.dense_mut().unwrap();
            if let Some(plan) = plan {
                for chunk in plan.zero.iter() {
                    zero_per_buffer_fields(&mut next, chunk);
                }
            }
            post_process_runs(
                &prev.dense().unwrap(),
                &mut next,
                environments,
                new_interesting_tiles,
                z,
                reaction_scale,
                model,
                plan,
                marks,
                &mut pokes,
                &ChunkSet::default(),
            )?
        } else {
            next.mark_tiles_changing();
            if let Some(plan) = plan {
                for chunk in plan.zero.iter() {
                    if next.uniform_tiles(chunk).is_none() {
                        zero_per_buffer_fields(next, chunk);
                    }
                }
            }
            let space_chunks = post_process_space_chunks(prev, next, environments, reaction_scale)?;
            post_process_runs(
                prev,
                next,
                environments,
                new_interesting_tiles,
                z,
                reaction_scale,
                model,
                plan,
                marks,
                &mut pokes,
                &space_chunks,
            )?
        };
        // A skipped chunk keeps its tiles' modes: no write reached it since the last tick.
        if plan.is_some_and(|plan| !plan.nonspace.is_empty()) {
            all_space = false;
        }
        Ok(all_space)
    })
}

/// The tiles of `post_process` in index order, which superconduction depends on, one chunk's run
/// of each row at a time: a dense level's array as one, a sparse level's chunks without the
/// uniform space ones in `space_chunks`, which `post_process_space_chunks` did.
#[allow(clippy::too_many_arguments)]
fn post_process_runs<P: LevelTiles, N: LevelTilesMut>(
    prev: &P,
    next: &mut N,
    environments: &Box<[Tile]>,
    new_interesting_tiles: &Bag<InterestingTile>,
    z: i32,
    reaction_scale: f32,
    model: AirModel,
    plan: Option<&SkipPlan>,
    marks: &mut PostMarks,
    pokes: &mut Pokes,
    space_chunks: &ChunkSet,
) -> ByondResult<bool> {
    let mut all_space = true;
    for row in 0..MAP_SIZE {
        for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
            let chunk = (row / COPY_CHUNK_SIZE) * COPY_CHUNKS_PER_SIDE + chunk_y;
            if space_chunks.contains(chunk) {
                continue;
            }
            let y0 = chunk_y * COPY_CHUNK_SIZE;
            let len = COPY_CHUNK_SIZE.min(MAP_SIZE - y0);
            let skippable = plan.is_some_and(|plan| plan.skip.contains(chunk));
            if skippable && !pokes.may_run(chunk, chunk_y) {
                #[cfg(test)]
                {
                    marks.skipped.insert(chunk);
                    marks.skipped_tiles += len;
                }
                continue;
            }
            let prev_run = prev.row_run(row, chunk_y);
            let mut nonspace = false;
            for dy in 0..len {
                let my_index = row * MAP_SIZE + y0 + dy;
                if skippable && !pokes.must_run(my_index, y0 + dy) {
                    #[cfg(test)]
                    {
                        marks.skipped.insert(chunk);
                        marks.skipped_tiles += 1;
                    }
                    continue;
                }
                let x = row as i32;
                let y = (y0 + dy) as i32;
                let my_tile = prev_run.get(dy);

                // Space that is already empty stays as it is: no write, so a uniform chunk keeps
                // its one tile.
                if N::DENSE
                    || my_tile.mode != AtmosMode::Space
                    || !space_is_empty(next.get_tile(my_index))
                {
                    let my_next_tile = next.get_tile_mut(my_index);
                    apply_tile_mode(my_next_tile, environments, reaction_scale)?;
                }

                if let AtmosMode::Space = my_tile.mode {
                    // Space doesn't superconduct, has no reactions, doesn't need to be sanitized, and is never interesting. (Take that, astrophysicists and astronomers!)
                    // This was the tile's last write this tick: superconduction from earlier tiles
                    // skips space, and later tiles only write their east and north neighbours.
                    next.record_change(my_index, my_tile);
                    continue;
                }
                all_space = false;
                nonspace = true;
                post_process_cell(
                    x,
                    y,
                    z,
                    my_index,
                    chunk,
                    my_tile,
                    next,
                    new_interesting_tiles,
                    reaction_scale,
                    model,
                    marks,
                    pokes,
                )?;
            }
            if nonspace {
                marks.nonspace.insert(chunk);
            }
        }
    }
    Ok(all_space)
}

/// The bits superconduction changes in a tile.
#[inline]
fn heat_bits(tile: &Tile) -> [u32; 3] {
    [
        tile.thermal_energy.to_bits(),
        tile.hotspot_temperature.to_bits(),
        tile.hotspot_volume.to_bits(),
    ]
}

/// `superconduct` from the tile at `my_index` into its east or north neighbour, recording a
/// change of either tile in `marks` and of the neighbour in `pokes`.
#[allow(clippy::too_many_arguments)]
#[inline(always)]
fn conduct(
    my_next_tile: &mut Tile,
    their_next_tile: &mut Tile,
    my_index: usize,
    their_index: usize,
    is_east: bool,
    reaction_scale: f32,
    marks: &mut PostMarks,
    pokes: &mut Pokes,
) {
    let mine = heat_bits(my_next_tile);
    let theirs = heat_bits(their_next_tile);
    superconduct(
        my_next_tile,
        their_next_tile,
        is_east,
        false,
        reaction_scale,
    );
    let their_change = heat_bits(their_next_tile) != theirs;
    if their_change || heat_bits(my_next_tile) != mine {
        marks.conducted.insert(ChunkSet::chunk_of(my_index));
        marks.conducted.insert(ChunkSet::chunk_of(their_index));
    }
    if their_change {
        pokes.poke(their_index);
    }
}

/// `post_process` for one tile that is not space, after its mode is applied: superconduction
/// with its east and north neighbours, the tick's resets, reactions, sanitizing, the
/// interesting-tile check and the change record.
#[allow(clippy::too_many_arguments)]
#[inline(always)]
fn post_process_cell<N: LevelTilesMut>(
    x: i32,
    y: i32,
    z: i32,
    my_index: usize,
    chunk: usize,
    my_tile: &Tile,
    next: &mut N,
    new_interesting_tiles: &Bag<InterestingTile>,
    reaction_scale: f32,
    model: AirModel,
    marks: &mut PostMarks,
    pokes: &mut Pokes,
) -> ByondResult<()> {
    for (dx, dy) in AXES {
        let their_index = match ZLevel::maybe_get_index(x + dx, y + dy) {
            Some(index) => index,
            None => continue,
        };

        if N::DENSE {
            let (my_next_tile, their_next_tile) = next.get_pair_mut(my_index, their_index);
            if their_next_tile.mode != AtmosMode::Space {
                conduct(
                    my_next_tile,
                    their_next_tile,
                    my_index,
                    their_index,
                    dx > 0,
                    reaction_scale,
                    marks,
                    pokes,
                );
            }
        } else if next.get_tile(their_index).mode != AtmosMode::Space {
            // Read first: a pair access would give a uniform space chunk its own tiles.
            let (my_next_tile, their_next_tile) = next.get_pair_mut(my_index, their_index);
            conduct(
                my_next_tile,
                their_next_tile,
                my_index,
                their_index,
                dx > 0,
                reaction_scale,
                marks,
                pokes,
            );
        }
    }

    let mut condensed_moles = 0.0;
    {
        let my_next_tile = next.get_tile_mut(my_index);
        // New tick, reset the fuel tracker.
        my_next_tile.fuel_burnt = 0.0;

        my_next_tile.radiation_energy = 0.0;
        my_next_tile.hallucination_strength = 0.0;
        my_next_tile.updates = ReasonFlags::NONE;
        my_next_tile.condensation_record_wait = my_tile
            .condensation_record_wait
            .saturating_sub(tick_hundredths(reaction_scale));
        my_next_tile.nuclear_particles = 0.0;

        if my_next_tile.gases.hypernoblium() < REACTION_OPPRESSION_THRESHOLD
            || my_next_tile.temperature() <= REACTION_OPPRESSION_MIN_TEMP
        {
            react(my_next_tile, false, reaction_scale);
            if my_next_tile.hotspot_volume > 0.0 {
                react(my_next_tile, true, reaction_scale);
            }
            condensed_moles = do_turf_effects(my_next_tile);
        }

        // Sanitize the tile, to avoid negative/NaN/infinity spread.
        sanitize(my_next_tile, my_tile);

        // A burn (the only place `react` draws a random number) or a per-buffer field keeps the
        // chunk out of the next tick's skip set.
        if my_next_tile.fuel_burnt.to_bits() != 0 || has_per_buffer_fields(my_next_tile) {
            marks.left_set.insert(chunk);
        }
    }

    if check_interesting(
        x,
        y,
        z,
        next,
        my_tile,
        my_index,
        new_interesting_tiles,
        model,
        condensed_moles,
    )? {
        marks.interesting.insert(chunk);
    }
    // Superconduction only writes the east and north neighbours, which come later in this
    // loop, so nothing writes this tile again this tick.
    next.record_change(my_index, my_tile);
    Ok(())
}

/// Whether `apply_tile_mode` would leave this tile as it is: space with no gas and no thermal
/// energy, its gases reporting zero moles and heat capacity, all bit for bit.
#[inline]
fn space_is_empty(tile: &Tile) -> bool {
    tile.mode == AtmosMode::Space
        && tile.gases.values.iter().all(|value| value.to_bits() == 0)
        && tile.thermal_energy.to_bits() == 0
        && tile.gases.moles().to_bits() == 0
        && tile.gases.heat_capacity().to_bits() == 0
}

/// Runs `post_process` for the uniform chunks of `next` whose tiles are space in both levels: one
/// `apply_tile_mode` per edge class instead of one per tile. Space takes no superconduction, no
/// reactions and is never interesting, and nothing else writes it. Returns those chunks, for
/// `post_process` to skip.
fn post_process_space_chunks(
    prev: &ZLevel,
    next: &mut ZLevel,
    environments: &Box<[Tile]>,
    reaction_scale: f32,
) -> ByondResult<ChunkSet> {
    let mut done = ChunkSet::default();
    for chunk in 0..COPY_CHUNKS_PER_SIDE * COPY_CHUNKS_PER_SIDE {
        let Some(tiles) = next.uniform_tiles(chunk) else {
            continue;
        };
        if tiles.iter().any(|tile| tile.mode != AtmosMode::Space) || !prev.chunk_is_space(chunk) {
            continue;
        }
        if tiles.iter().any(|tile| !space_is_empty(tile)) {
            let mut tiles = tiles.map(|tile| tile.clone());
            for tile in tiles.iter_mut() {
                if !space_is_empty(tile) {
                    apply_tile_mode(tile, environments, reaction_scale)?;
                }
            }
            next.set_uniform_tiles(chunk, tiles);
        }
        next.record_chunk_change(chunk, prev);
        done.insert(chunk);
    }
    Ok(done)
}

pub(crate) fn sanitize(my_next_tile: &mut Tile, my_tile: &Tile) -> bool {
    let mut sanitized = false;
    for i in 0..GAS_COUNT {
        if !my_next_tile.gases.values[i].is_finite() {
            // Reset back to the last value, in the hopes that it's safe.
            my_next_tile.gases.values[i] = my_tile.gases.values[i];
            my_next_tile.gases.set_dirty();
            sanitized = true;
        } else if my_next_tile.gases.values[i] < 0.0 {
            // Zero out anything that becomes negative.
            my_next_tile.gases.values[i] = 0.0;
            my_next_tile.gases.set_dirty();
            sanitized = true;
        }
    }
    if !my_next_tile.thermal_energy.is_finite() {
        // Reset back to the last value, in the hopes that it's safe.
        my_next_tile.thermal_energy = my_tile.thermal_energy;
        sanitized = true;
    } else if my_next_tile.thermal_energy < 0.0 {
        // Zero out anything that becomes negative.
        my_next_tile.thermal_energy = 0.0;
        sanitized = true;
    }
    if !my_next_tile.wind[0].is_finite() {
        // Reset back to the last value, in the hopes that it's safe.
        my_next_tile.wind[0] = my_tile.wind[0];
        sanitized = true;
    }
    if !my_next_tile.wind[1].is_finite() {
        // Reset back to the last value, in the hopes that it's safe.
        my_next_tile.wind[1] = my_tile.wind[1];
        sanitized = true;
    }
    let moles = my_next_tile.gases.moles();
    if moles < MINIMUM_NONZERO_MOLES {
        // A tile that is empty already keeps its count of moles.
        if moles != 0.0 {
            my_next_tile.gases.values = [0.0; GAS_COUNT];
            my_next_tile.gases.set_dirty();
        }
        my_next_tile.thermal_energy = 0.0;
        // We don't count this as sanitized because it's expected.
    }

    sanitized
}

#[allow(clippy::if_same_then_else)]
/// Checks a tile to see if it's "interesting" and should be sent to BYOND. Returns whether it
/// was. `model` picks the wind report (`legacy_wind_report`, `flux_wind_report`), and
/// `condensed_moles` is the water vapor that condensed on the tile in this tick.
#[allow(clippy::too_many_arguments)]
pub(crate) fn check_interesting<N: LevelTilesMut>(
    x: i32,
    y: i32,
    z: i32,
    next: &mut N,
    my_tile: &Tile,
    my_index: usize,
    new_interesting_tiles: &Bag<InterestingTile>,
    model: AirModel,
    condensed_moles: f32,
) -> ByondResult<bool> {
    let mut reasons: ReasonFlags = ReasonFlags::empty();
    {
        let my_next_tile = next.get_tile_mut(my_index);

        if (my_next_tile.fuel_burnt > REACTION_SIGNIFICANCE_MOLES)
            != (my_tile.fuel_burnt > REACTION_SIGNIFICANCE_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.plasma() >= TOXINS_MIN_VISIBILITY_MOLES)
            != (my_tile.gases.plasma() >= TOXINS_MIN_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.n2o() >= SLEEPING_GAS_VISIBILITY_MOLES)
            != (my_tile.gases.n2o() >= SLEEPING_GAS_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if haze_step(my_next_tile.gases.water_vapor()) != haze_step(my_tile.gases.water_vapor()) {
            reasons |= ReasonFlags::DISPLAY;
        }
        if (my_next_tile.gases.tritium() >= TRITIUM_VISIBILITY_MOLES)
            != (my_tile.gases.tritium() >= TRITIUM_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.freon() >= FREON_VISIBILITY_MOLES)
            != (my_tile.gases.freon() >= FREON_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.miasma() >= MIASMA_VISIBILITY_MOLES)
            != (my_tile.gases.miasma() >= MIASMA_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.proto_nitrate() >= PROTO_NITRATE_VISIBILITY_MOLES)
            != (my_tile.gases.proto_nitrate() >= PROTO_NITRATE_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.zauker() >= ZAUKER_VISIBILITY_MOLES)
            != (my_tile.gases.zauker() >= ZAUKER_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.nitrium() >= NITRIUM_VISIBILITY_MOLES)
            != (my_tile.gases.nitrium() >= NITRIUM_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.healium() >= HEALIUM_VISIBILITY_MOLES)
            != (my_tile.gases.healium() >= HEALIUM_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.halon() >= HALON_VISIBILITY_MOLES)
            != (my_tile.gases.halon() >= HALON_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.hypernoblium() >= HYPER_NOBLIUM_VISIBILITY_MOLES)
            != (my_tile.gases.hypernoblium() >= HYPER_NOBLIUM_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        if (my_next_tile.gases.antinoblium() >= ANTINOBLIUM_VISIBILITY_MOLES)
            != (my_tile.gases.antinoblium() >= ANTINOBLIUM_VISIBILITY_MOLES)
        {
            reasons |= ReasonFlags::DISPLAY;
        }

        reasons |= my_next_tile.updates;

        if my_next_tile.temperature() > PLASMA_BURN_MIN_TEMP {
            if let AtmosMode::ExposedTo { .. } = my_next_tile.mode {
                // Since environments have fixed gases and temperatures, we only count them as
                // interesting (for heat) if there's an active fire.
                if my_next_tile.fuel_burnt > REACTION_SIGNIFICANCE_MOLES {
                    reasons |= ReasonFlags::HOT;
                }
            } else {
                // Anywhere else is interesting if it's hot enough to start a fire.
                reasons |= ReasonFlags::HOT;
            }
        }
    }
    let my_next_tile = next.get_tile(my_index);
    // The wind on the tile's +X and +Y borders, and on the borders its -X and -Y neighbours own.
    let their_wind = |dx: i32, dy: i32, axis: usize| {
        ZLevel::maybe_get_index(x + dx, y + dy).map_or(0.0, |index| next.get_tile(index).wind[axis])
    };
    let borders = [
        [my_next_tile.wind[AXIS_X], their_wind(-1, 0, AXIS_X)],
        [my_next_tile.wind[AXIS_Y], their_wind(0, -1, AXIS_Y)],
    ];
    // A fallback tick (`flux::flow`) leaves legacy's wind under the flux model. Read as a flow it
    // is at most WIND_STRENGTH / MOLES_CELLSTANDARD tiles of air per second, so the tick reports
    // WIND only on a nearly empty tile (under about 1.2e-2 moles).
    let (wind_x, wind_y, windy) = match model {
        AirModel::Legacy => legacy_wind_report(borders, my_next_tile.pressure()),
        AirModel::Flux => flux_wind_report(borders, my_next_tile),
    };
    if windy {
        // Pressure flowing out of this tile might move stuff.
        reasons |= ReasonFlags::WIND;
    }

    if !reasons.is_empty() {
        // :eyes:
        new_interesting_tiles.push(InterestingTile {
            tile: my_next_tile.clone(),
            // +1 here to convert from our 0-indexing to BYOND's 1-indexing.
            coords: ByondXYZ::new(x as i16 + 1, y as i16 + 1, z as i16 + 1),
            reasons,
            wind_x,
            wind_y,
            condensed_moles,
        });
    }

    Ok(!reasons.is_empty())
}

/// How thick the haze of `water_vapor` moles is: how many of WATER_VAPOR_HAZE_MOLES they reach.
#[inline(always)]
fn haze_step(water_vapor: f32) -> usize {
    WATER_VAPOR_HAZE_MOLES
        .iter()
        .filter(|&&line| water_vapor >= line)
        .count()
}

/// The outgoing wind on one axis from a tile's `borders` on it (`check_interesting`), each scaled
/// by `scale` first: its own + border's wind when it blows away from the tile, plus its -
/// neighbour's when that blows away from the tile (negative), so wind out on both sides cancels.
#[inline(always)]
fn outgoing([mine, theirs]: [f32; 2], scale: f32) -> f32 {
    let mut wind: f32 = 0.0;
    if mine > 0.0 {
        wind += mine * scale;
    }
    if theirs < 0.0 {
        // This is negative, but that's good, because we want it to fight against the wind
        // towards +X or +Y.
        wind += theirs * scale;
    }
    wind
}

/// The legacy model's wind report: the outgoing wind times BYOND_WIND_MULTIPLIER times the tile's
/// pressure on each axis, WIND when its length is over 1.
#[inline(always)]
fn legacy_wind_report(borders: [[f32; 2]; 2], pressure: f32) -> (f32, f32, bool) {
    let wind_x = outgoing(borders[AXIS_X], BYOND_WIND_MULTIPLIER) * pressure;
    let wind_y = outgoing(borders[AXIS_Y], BYOND_WIND_MULTIPLIER) * pressure;
    (wind_x, wind_y, wind_x * wind_x + wind_y * wind_y > 1.0)
}

/// The flux model's wind report: the tile's outgoing flow on each axis in tiles of standard air
/// per second (the moles per second over MOLES_CELLSTANDARD; at standard density, the air's speed
/// in tiles per second), WIND when its dynamic pressure, |flow|^2 * MOLES_CELLSTANDARD / moles, is
/// at least WIND_REPORT_Q.
#[inline(always)]
fn flux_wind_report(borders: [[f32; 2]; 2], tile: &Tile) -> (f32, f32, bool) {
    let flow_x = outgoing(borders[AXIS_X], 1.0) / MOLES_CELLSTANDARD;
    let flow_y = outgoing(borders[AXIS_Y], 1.0) / MOLES_CELLSTANDARD;
    let flow_squared = flow_x * flow_x + flow_y * flow_y;
    let windy = flow_squared > 0.0
        && flow_squared * MOLES_CELLSTANDARD
            >= WIND_REPORT_Q * tile.gases.moles().max(WIND_REPORT_MOLES_MIN);
    (flow_x, flow_y, windy)
}

/// The factor that scales one per-tick amount to a tick shorter than
/// REACTION_REFERENCE_TICK_SECONDS. `share` is the largest share of any stock the unscaled amount
/// would take, `x` the tick's length over the reference. The scaled amount takes
/// `1 - (1 - share)^x` of the stock, so 1/x short ticks leave a stock taken at a fixed share where
/// one reference tick leaves it; a small share scales linearly (a fixed amount per tick), a whole
/// share not at all (a rule that empties its stock in one tick). Exactly 1 at `x >= 1`, so a
/// reference tick runs today's arithmetic bit for bit.
pub(crate) fn reaction_scale(share: f32, x: f32) -> f32 {
    if !(x < 1.0) {
        return 1.0;
    }
    if !(share > REACTION_SCALE_LINEAR_SHARE) {
        // Also a NaN share.
        return x;
    }
    if share >= 1.0 {
        return 1.0;
    }
    // In f64: in f32, `1 - (1 - share)^x` keeps only a few digits of a small share.
    let share = share as f64;
    ((1.0 - (1.0 - share).powf(x as f64)) / share) as f32
}

/// The share of `stock` that `used` takes; all of it when the stock is empty.
fn share(used: f32, stock: f32) -> f32 {
    if stock > 0.0 {
        used / stock
    } else {
        1.0
    }
}

/// Perform chemical reactions on the tile. Each reaction's amount is computed for a tick of
/// REACTION_REFERENCE_TICK_SECONDS and scaled by `reaction_scale(share, x)` before it changes the
/// gases and the heat; `fuel_burnt`, the radiation, nuclear-particle and hallucination outputs and
/// every threshold on an amount read the unscaled amount, so they stay in per-reference-tick units.
pub(crate) fn react(my_next_tile: &mut Tile, hotspot_step: bool, x: f32) {
    let fraction: f32;
    let hotspot_boost: f32;
    let mut cached_heat_capacity: f32;
    let mut cached_temperature: f32;
    let mut thermal_energy: f32;
    let mut cached_radiation: f32 = 0.0;
    if hotspot_step {
        fraction = my_next_tile.hotspot_volume;
        hotspot_boost = PLASMA_BURN_HOTSPOT_RATIO_BOOST;
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        cached_temperature = my_next_tile.hotspot_temperature;
        thermal_energy = cached_temperature * cached_heat_capacity;
    } else {
        fraction = 1.0 - my_next_tile.hotspot_volume;
        hotspot_boost = 1.0;
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        thermal_energy = fraction * my_next_tile.thermal_energy;
        cached_temperature = thermal_energy / cached_heat_capacity;
    }
    let initial_thermal_energy = thermal_energy;

    // Agent B converting CO2 to O2
    if cached_temperature > AGENT_B_CONVERSION_TEMP
        && my_next_tile.gases.agent_b() > 0.0
        && my_next_tile.gases.co2() > 0.0
        && my_next_tile.gases.plasma() > 0.0
    {
        let co2_converted = fraction
            * (my_next_tile.gases.co2() * 0.75)
                .min(my_next_tile.gases.plasma() * 0.25)
                .min(my_next_tile.gases.agent_b() * 0.05);
        // Plasma is not consumed.
        let co2_scaled = co2_converted
            * reaction_scale(
                share(co2_converted, my_next_tile.gases.co2())
                    .max(share(co2_converted * 0.05, my_next_tile.gases.agent_b())),
                x,
            );

        my_next_tile
            .gases
            .set_co2(my_next_tile.gases.co2() - co2_scaled);
        my_next_tile
            .gases
            .set_o2(my_next_tile.gases.o2() + co2_scaled);
        my_next_tile
            .gases
            .set_agent_b(my_next_tile.gases.agent_b() - co2_scaled * 0.05);
        // Recalculate heat capacity.
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        // Add in the new thermal energy.
        thermal_energy += AGENT_B_CONVERSION_ENERGY * co2_scaled;
        // Recalculate temperature for any subsequent reactions.
        cached_temperature = thermal_energy / cached_heat_capacity;
        my_next_tile.fuel_burnt += co2_converted;
    }

    // NITRIUM DECOMPOSITION
    if cached_temperature <= NITRIUM_DECOMPOSITION_MAX_TEMP
        && my_next_tile.gases.o2() >= 0.0
        && my_next_tile.gases.nitrium() >= 0.0
    {
        let nitrium = my_next_tile.gases.nitrium();
        let heat_efficiency =
            (cached_temperature / NITRIUM_DECOMPOSITION_TEMP_DIVISOR).min(nitrium);

        if heat_efficiency > 0.0 && nitrium - heat_efficiency >= 0.0 {
            let heat_efficiency =
                heat_efficiency * reaction_scale(share(heat_efficiency, nitrium), x);
            let old_heat_capacity = cached_heat_capacity;

            my_next_tile.gases.set_nitrium(nitrium - heat_efficiency);
            my_next_tile
                .gases
                .set_hydrogen(my_next_tile.gases.hydrogen() + heat_efficiency);
            my_next_tile
                .gases
                .set_n2(my_next_tile.gases.n2() + heat_efficiency);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();

            let energy_released = NITRIUM_DECOMPOSITION_ENERGY * heat_efficiency;

            let new_temp = ((cached_temperature * old_heat_capacity + energy_released)
                / cached_heat_capacity)
                .max(TCMB);

            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // HALON COMBUSTION
    if cached_temperature >= HALON_COMBUSTION_MIN_TEMPERATURE
        && my_next_tile.gases.halon() >= 0.0
        && my_next_tile.gases.o2() >= 0.0
    {
        let halon = my_next_tile.gases.halon();
        let oxygen = my_next_tile.gases.o2();

        let heat_efficiency = (cached_temperature / HALON_COMBUSTION_TEMPERATURE_SCALE)
            .min(halon)
            .min(oxygen / 20.0);

        if heat_efficiency > 0.0 {
            let scaled = heat_efficiency
                * reaction_scale(
                    share(heat_efficiency, halon).max(share(heat_efficiency * 20.0, oxygen)),
                    x,
                );
            my_next_tile.gases.set_halon(halon - scaled);
            my_next_tile.gases.set_o2(oxygen - scaled * 20.0);
            my_next_tile
                .gases
                .set_pluoxium(my_next_tile.gases.pluoxium() + scaled * 2.5);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_used = HALON_COMBUSTION_ENERGY * scaled;
            thermal_energy = (thermal_energy - energy_used).max(0.0);
            cached_temperature = thermal_energy / cached_heat_capacity;

            if heat_efficiency > HALON_COMBUSTION_MINIMUM_RESIN_MOLES {
                my_next_tile.updates |= ReasonFlags::CREATE_RESIN;
            }
        }
    }

    // PROTO-NITRATE HYDROGEN CONVERSION
    if my_next_tile.gases.proto_nitrate() >= 0.0
        && my_next_tile.gases.hydrogen() >= PN_HYDROGEN_CONVERSION_THRESHOLD
    {
        let hydrogen = my_next_tile.gases.hydrogen();
        let proto_nitrate = my_next_tile.gases.proto_nitrate();

        let produced_amount = PN_HYDROGEN_CONVERSION_MAX_RATE
            .min(hydrogen)
            .min(proto_nitrate);

        if produced_amount > 0.0 {
            // Proto-nitrate grows; only hydrogen is consumed.
            let produced_amount =
                produced_amount * reaction_scale(share(produced_amount, hydrogen), x);
            my_next_tile.gases.set_hydrogen(hydrogen - produced_amount);
            my_next_tile
                .gases
                .set_proto_nitrate(proto_nitrate + produced_amount * 0.5);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_used = PN_HYDROGEN_CONVERSION_ENERGY * produced_amount;
            thermal_energy = (thermal_energy - energy_used).max(0.0);
            cached_temperature = thermal_energy / cached_heat_capacity;
        }
    }

    // PROTO-NITRATE TRITIUM CONVERSION
    if cached_temperature >= PN_TRITIUM_CONVERSION_MIN_TEMP
        && cached_temperature <= PN_TRITIUM_CONVERSION_MAX_TEMP
        && my_next_tile.gases.proto_nitrate() >= 0.0
        && my_next_tile.gases.tritium() >= 0.0
    {
        let proto_nitrate = my_next_tile.gases.proto_nitrate();
        let tritium = my_next_tile.gases.tritium();

        let produced_amount = (cached_temperature / 34.0 * (tritium * proto_nitrate)
            / (tritium + 10.0 * proto_nitrate))
            .min(tritium)
            .min(proto_nitrate / 0.01);

        if produced_amount > 0.0 {
            let scaled = produced_amount
                * reaction_scale(
                    share(produced_amount * 0.01, proto_nitrate)
                        .max(share(produced_amount, tritium)),
                    x,
                );
            my_next_tile
                .gases
                .set_proto_nitrate(proto_nitrate - scaled * 0.01);
            my_next_tile.gases.set_tritium(tritium - scaled);
            my_next_tile
                .gases
                .set_hydrogen(my_next_tile.gases.hydrogen() + scaled);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            thermal_energy += PN_TRITIUM_CONVERSION_ENERGY * scaled;
            cached_temperature = thermal_energy / cached_heat_capacity;

            let energy_released = PN_TRITIUM_CONVERSION_ENERGY * produced_amount;
            if energy_released > PN_TRITIUM_CONVERSION_RAD_RELEASE_THRESHOLD {
                my_next_tile.updates |= ReasonFlags::RADIATION_PULSE;
                cached_radiation =
                    cached_radiation.max(produced_amount.sqrt() / PN_TRITIUM_RAD_RANGE_DIVISOR);
            }
        }
    }

    // PROTO-NITRATE BZ RESPONSE
    if cached_temperature >= PN_BZASE_MIN_TEMP
        && cached_temperature <= PN_BZASE_MAX_TEMP
        && my_next_tile.gases.proto_nitrate() >= 0.0
        && my_next_tile.gases.bz() >= 0.0
    {
        let proto_nitrate = my_next_tile.gases.proto_nitrate();
        let bz = my_next_tile.gases.bz();

        let consumed_amount = (cached_temperature / 2240.0 * bz * proto_nitrate
            / (bz + proto_nitrate))
            .min(bz)
            .min(proto_nitrate);

        if consumed_amount > 0.0 {
            // Proto-nitrate is not consumed.
            let scaled = consumed_amount * reaction_scale(share(consumed_amount, bz), x);
            my_next_tile.gases.set_bz(bz - scaled);
            my_next_tile
                .gases
                .set_n2(my_next_tile.gases.n2() + scaled * 0.4);
            my_next_tile
                .gases
                .set_helium(my_next_tile.gases.helium() + scaled * 1.6);
            my_next_tile
                .gases
                .set_plasma(my_next_tile.gases.plasma() + scaled * 0.8);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            thermal_energy += PN_BZASE_ENERGY * scaled;
            cached_temperature = thermal_energy / cached_heat_capacity;

            let energy_released = PN_BZASE_ENERGY * consumed_amount;
            if energy_released > PN_BZASE_RAD_RELEASE_THRESHOLD {
                my_next_tile.updates |= ReasonFlags::RADIATION_PULSE;
                my_next_tile.updates |= ReasonFlags::HALLUCINATION;
                my_next_tile.updates |= ReasonFlags::NUCLEAR_PARTICLES;
                my_next_tile.nuclear_particles = (consumed_amount
                    / PN_BZASE_NUCLEAR_PARTICLE_DIVISOR)
                    .min(PN_BZASE_NUCLEAR_PARTICLE_MAXIMUM as f32);
                cached_radiation = cached_radiation.max(
                    (consumed_amount
                        - my_next_tile.nuclear_particles
                            * PN_BZASE_NUCLEAR_PARTICLE_RADIATION_ENERGY_CONVERSION)
                        .sqrt()
                        / PN_BZASE_RAD_RANGE_DIVISOR,
                );
                my_next_tile.hallucination_strength = consumed_amount * 20.0;
            }
        }
    }

    // N2O FORMATION
    if cached_temperature >= N2O_FORMATION_MIN_TEMPERATURE
        && cached_temperature <= N2O_FORMATION_MAX_TEMPERATURE
        && my_next_tile.gases.o2() >= 10.0
        && my_next_tile.gases.n2() >= 20.0
        && my_next_tile.gases.bz() >= 5.0
    {
        let oxygen = my_next_tile.gases.o2();
        let nitrogen = my_next_tile.gases.n2();

        let heat_efficiency = (oxygen * 2.0).min(nitrogen);

        if heat_efficiency > 0.0 {
            let old_heat_capacity = cached_heat_capacity;

            my_next_tile.gases.set_o2(oxygen - heat_efficiency * 0.5);
            my_next_tile.gases.set_n2(nitrogen - heat_efficiency);
            my_next_tile
                .gases
                .set_n2o(my_next_tile.gases.n2o() + heat_efficiency);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_released = N2O_FORMATION_ENERGY * heat_efficiency;

            let new_temp = ((cached_temperature * old_heat_capacity + energy_released)
                / cached_heat_capacity)
                .max(TCMB);
            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // BZ FORMATION
    if cached_temperature <= BZ_FORMATION_MAX_TEMPERATURE
        && my_next_tile.gases.n2o() >= 10.0
        && my_next_tile.gases.plasma() >= 10.0
    {
        let pressure = my_next_tile.pressure();
        let volume = TILE_VOLUME;

        let environment_efficiency = volume / pressure.max(1.0);
        let n2o = my_next_tile.gases.n2o();
        let plasma = my_next_tile.gases.plasma();
        let ratio_efficiency = (n2o / plasma).min(1.0);
        let n2o_decomposed_factor = (4.0 * (plasma / (n2o + plasma) - 0.75)).max(0.0);

        let plasma_limit = if n2o_decomposed_factor < 1.0 {
            let denominator = 0.8 * (1.0 - n2o_decomposed_factor);
            if denominator > 0.0 {
                plasma / denominator
            } else {
                plasma / 0.8
            }
        } else {
            plasma / 0.8
        };

        let bz_formed = (0.01 * ratio_efficiency * environment_efficiency)
            .min(n2o * 2.5)
            .min(plasma_limit);

        if bz_formed > 0.0 {
            let bz_formed = bz_formed
                * reaction_scale(
                    share(bz_formed * 0.4, n2o).max(share(
                        0.8 * bz_formed * (1.0 - n2o_decomposed_factor),
                        plasma,
                    )),
                    x,
                );
            let old_heat_capacity = cached_heat_capacity;

            if n2o_decomposed_factor > 0.0 {
                let amount_decomposed = 0.4 * bz_formed * n2o_decomposed_factor;
                my_next_tile
                    .gases
                    .set_n2(my_next_tile.gases.n2() + amount_decomposed);
                my_next_tile
                    .gases
                    .set_o2(my_next_tile.gases.o2() + amount_decomposed * 0.5);
            }

            my_next_tile
                .gases
                .set_bz(my_next_tile.gases.bz() + bz_formed * (1.0 - n2o_decomposed_factor));
            my_next_tile.gases.set_n2o(n2o - bz_formed * 0.4);
            my_next_tile
                .gases
                .set_plasma(plasma - 0.8 * bz_formed * (1.0 - n2o_decomposed_factor));

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();

            let energy_released = bz_formed
                * (BZ_FORMATION_ENERGY
                    + n2o_decomposed_factor * (N2O_DECOMPOSITION_ENERGY - BZ_FORMATION_ENERGY));

            let new_temp = ((cached_temperature * old_heat_capacity + energy_released)
                / cached_heat_capacity)
                .max(TCMB);
            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // PLUOXIUM FORMATION
    if cached_temperature >= PLUOXIUM_FORMATION_MIN_TEMP
        && cached_temperature <= PLUOXIUM_FORMATION_MAX_TEMP
        && my_next_tile.gases.co2() >= 0.0
        && my_next_tile.gases.o2() >= 0.0
        && my_next_tile.gases.tritium() >= 0.0
    {
        let co2 = my_next_tile.gases.co2();
        let oxygen = my_next_tile.gases.o2();
        let tritium = my_next_tile.gases.tritium();

        let produced_amount = PLUOXIUM_FORMATION_MAX_RATE
            .min(co2)
            .min(oxygen / 0.5)
            .min(tritium / 0.01);

        if produced_amount > 0.0 {
            let produced_amount = produced_amount
                * reaction_scale(
                    share(produced_amount, co2)
                        .max(share(produced_amount * 0.5, oxygen))
                        .max(share(produced_amount * 0.01, tritium)),
                    x,
                );
            let old_heat_capacity = cached_heat_capacity;

            my_next_tile.gases.set_co2(co2 - produced_amount);
            my_next_tile.gases.set_o2(oxygen - produced_amount * 0.5);
            my_next_tile
                .gases
                .set_tritium(tritium - produced_amount * 0.01);
            my_next_tile
                .gases
                .set_pluoxium(my_next_tile.gases.pluoxium() + produced_amount);
            my_next_tile
                .gases
                .set_hydrogen(my_next_tile.gases.hydrogen() + produced_amount * 0.01);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();

            let energy_released = PLUOXIUM_FORMATION_ENERGY * produced_amount;

            let new_temp = ((cached_temperature * old_heat_capacity + energy_released)
                / cached_heat_capacity)
                .max(TCMB);
            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // NITRIUM FORMATION
    if cached_temperature >= NITRIUM_FORMATION_MIN_TEMP
        && my_next_tile.gases.tritium() >= 20.0
        && my_next_tile.gases.n2() >= 10.0
        && my_next_tile.gases.bz() >= 5.0
    {
        let tritium = my_next_tile.gases.tritium();
        let nitrogen = my_next_tile.gases.n2();
        let bz = my_next_tile.gases.bz();

        let heat_efficiency = (cached_temperature / NITRIUM_FORMATION_TEMP_DIVISOR)
            .min(tritium)
            .min(nitrogen)
            .min(bz / 0.05);

        if heat_efficiency > 0.0
            && tritium - heat_efficiency >= 0.0
            && nitrogen - heat_efficiency >= 0.0
            && bz - heat_efficiency * 0.05 >= 0.0
        {
            let heat_efficiency = heat_efficiency
                * reaction_scale(
                    share(heat_efficiency, tritium)
                        .max(share(heat_efficiency, nitrogen))
                        .max(share(heat_efficiency * 0.05, bz)),
                    x,
                );
            let old_heat_capacity = cached_heat_capacity;

            my_next_tile.gases.set_tritium(tritium - heat_efficiency);
            my_next_tile.gases.set_n2(nitrogen - heat_efficiency);
            my_next_tile.gases.set_bz(bz - heat_efficiency * 0.05);
            my_next_tile
                .gases
                .set_nitrium(my_next_tile.gases.nitrium() + heat_efficiency);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();

            let energy_used = NITRIUM_FORMATION_ENERGY * heat_efficiency;

            let new_temp = ((cached_temperature * old_heat_capacity - energy_used)
                / cached_heat_capacity)
                .max(TCMB);
            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // FREON FORMATION
    if cached_temperature >= FREON_FORMATION_MIN_TEMPERATURE
        && my_next_tile.gases.plasma() >= 0.0 * 6.0
        && my_next_tile.gases.co2() >= 0.0 * 3.0
        && my_next_tile.gases.bz() >= 0.0
    {
        let plasma = my_next_tile.gases.plasma();
        let co2 = my_next_tile.gases.co2();
        let bz = my_next_tile.gases.bz();

        let minimal_mole_factor = (plasma / 0.6).min(bz / 0.1).min(co2 / 0.3);

        let equation_first_part = (-((cached_temperature - 800.0) / 200.0).powi(2)).exp();
        let equation_second_part = 3.0 / (1.0 + (-0.001 * (cached_temperature - 6000.0)).exp());
        let heat_factor = equation_first_part + equation_second_part;

        let freon_formed = (heat_factor * minimal_mole_factor * 0.05)
            .min(plasma / 0.6)
            .min(co2 / 0.3)
            .min(bz / 0.1);

        if freon_formed > 0.0
            && plasma - freon_formed * 0.6 >= 0.0
            && co2 - freon_formed * 0.3 >= 0.0
            && bz - freon_formed * 0.1 >= 0.0
        {
            let freon_formed = freon_formed
                * reaction_scale(
                    share(freon_formed * 0.6, plasma)
                        .max(share(freon_formed * 0.3, co2))
                        .max(share(freon_formed * 0.1, bz)),
                    x,
                );
            let old_heat_capacity = cached_heat_capacity;

            my_next_tile.gases.set_plasma(plasma - freon_formed * 0.6);
            my_next_tile.gases.set_co2(co2 - freon_formed * 0.3);
            my_next_tile.gases.set_bz(bz - freon_formed * 0.1);
            my_next_tile
                .gases
                .set_freon(my_next_tile.gases.freon() + freon_formed);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();

            let energy_consumed =
                (7000.0 / (1.0 + (-0.0015 * (cached_temperature - 6000.0)).exp()) + 1000.0)
                    * freon_formed
                    * 0.1;

            let new_temp = ((cached_temperature * old_heat_capacity - energy_consumed)
                / cached_heat_capacity)
                .max(TCMB);

            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
        }
    }

    // HYPER-NOBLIUM FORMATION
    if cached_temperature >= NOBLIUM_FORMATION_MIN_TEMP
        && cached_temperature <= NOBLIUM_FORMATION_MAX_TEMP
        && my_next_tile.gases.n2() >= 10.0
        && my_next_tile.gases.tritium() >= 5.0
    {
        let nitrogen = my_next_tile.gases.n2();
        let tritium = my_next_tile.gases.tritium();
        let bz = my_next_tile.gases.bz();

        let reduction_factor = (tritium / (tritium + bz)).clamp(0.001, 1.0);
        let nob_formed = ((nitrogen + tritium) * 0.01)
            .min(tritium / (5.0 * reduction_factor))
            .min(nitrogen / 10.0);

        if nob_formed > 0.0 {
            let nob_formed = nob_formed
                * reaction_scale(
                    share(5.0 * nob_formed * reduction_factor, tritium)
                        .max(share(10.0 * nob_formed, nitrogen)),
                    x,
                );
            my_next_tile
                .gases
                .set_tritium(tritium - 5.0 * nob_formed * reduction_factor);
            my_next_tile.gases.set_n2(nitrogen - 10.0 * nob_formed);
            my_next_tile
                .gases
                .set_hypernoblium(my_next_tile.gases.hypernoblium() + nob_formed);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_released = NOBLIUM_FORMATION_ENERGY * nob_formed / bz.max(1.0);
            thermal_energy += energy_released;
            cached_temperature = thermal_energy / cached_heat_capacity;
        }
    }

    // HEALIUM FORMATION
    if cached_temperature >= HEALIUM_FORMATION_MIN_TEMP
        && cached_temperature <= HEALIUM_FORMATION_MAX_TEMP
        && my_next_tile.gases.bz() >= 0.0
        && my_next_tile.gases.freon() >= 0.0
    {
        let bz = my_next_tile.gases.bz();
        let freon = my_next_tile.gases.freon();

        let heat_efficiency = (cached_temperature * 0.3).min(freon / 2.75).min(bz / 0.25);

        if heat_efficiency > 0.0 {
            let heat_efficiency = heat_efficiency
                * reaction_scale(
                    share(heat_efficiency * 2.75, freon).max(share(heat_efficiency * 0.25, bz)),
                    x,
                );
            my_next_tile.gases.set_freon(freon - heat_efficiency * 2.75);
            my_next_tile.gases.set_bz(bz - heat_efficiency * 0.25);
            my_next_tile
                .gases
                .set_healium(my_next_tile.gases.healium() + heat_efficiency * 3.0);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_released = HEALIUM_FORMATION_ENERGY * heat_efficiency;
            thermal_energy += energy_released;
            cached_temperature = thermal_energy / cached_heat_capacity;
        }
    }

    // ZAUKER FORMATION
    if cached_temperature >= ZAUKER_FORMATION_MIN_TEMPERATURE
        && cached_temperature <= ZAUKER_FORMATION_MAX_TEMPERATURE
        && my_next_tile.gases.hypernoblium() >= 0.0
        && my_next_tile.gases.nitrium() >= 0.0
    {
        let hypernoblium = my_next_tile.gases.hypernoblium();
        let nitrium = my_next_tile.gases.nitrium();

        let heat_efficiency = (cached_temperature * ZAUKER_FORMATION_TEMPERATURE_SCALE)
            .min(hypernoblium / 0.01)
            .min(nitrium / 0.5);

        if heat_efficiency > 0.0 {
            let heat_efficiency = heat_efficiency
                * reaction_scale(
                    share(heat_efficiency * 0.01, hypernoblium)
                        .max(share(heat_efficiency * 0.5, nitrium)),
                    x,
                );
            my_next_tile
                .gases
                .set_hypernoblium(hypernoblium - heat_efficiency * 0.01);
            my_next_tile
                .gases
                .set_nitrium(nitrium - heat_efficiency * 0.5);
            my_next_tile
                .gases
                .set_zauker(my_next_tile.gases.zauker() + heat_efficiency * 0.5);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_used = ZAUKER_FORMATION_ENERGY * heat_efficiency;
            thermal_energy = (thermal_energy - energy_used).max(0.0);
            cached_temperature = thermal_energy / cached_heat_capacity;
        }
    }

    // PROTO-NITRATE FORMATION
    if cached_temperature >= PN_FORMATION_MIN_TEMPERATURE
        && cached_temperature <= PN_FORMATION_MAX_TEMPERATURE
        && my_next_tile.gases.pluoxium() >= 0.0
        && my_next_tile.gases.hydrogen() >= 0.0
    {
        let pluoxium = my_next_tile.gases.pluoxium();
        let hydrogen = my_next_tile.gases.hydrogen();

        let heat_efficiency = (cached_temperature * PN_FORMATION_TEMPERATURE_SCALE)
            .min(pluoxium / 0.2)
            .min(hydrogen / 2.0);

        if heat_efficiency > 0.0 {
            let heat_efficiency = heat_efficiency
                * reaction_scale(
                    share(heat_efficiency * 2.0, hydrogen)
                        .max(share(heat_efficiency * 0.2, pluoxium)),
                    x,
                );
            my_next_tile
                .gases
                .set_hydrogen(hydrogen - heat_efficiency * 2.0);
            my_next_tile
                .gases
                .set_pluoxium(pluoxium - heat_efficiency * 0.2);
            my_next_tile
                .gases
                .set_proto_nitrate(my_next_tile.gases.proto_nitrate() + heat_efficiency * 2.2);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_released = PN_FORMATION_ENERGY * heat_efficiency;
            thermal_energy += energy_released;
            cached_temperature = thermal_energy / cached_heat_capacity;
        }
    }

    // ANTINOBLIUM REPLICATION
    if my_next_tile.gases.antinoblium() >= MOLES_GAS_VISIBLE
        && cached_temperature >= REACTION_OPPRESSION_MIN_TEMP
    {
        let antinoblium = my_next_tile.gases.antinoblium();
        let total_moles = my_next_tile.gases.moles();
        let total_not_antinoblium = total_moles - antinoblium;

        let old_heat_capacity = my_next_tile.heat_capacity();
        let thermal_energy_before = cached_temperature * old_heat_capacity;

        let mut reaction_rate =
            (antinoblium / ANTINOBLIUM_CONVERSION_DIVISOR).min(total_not_antinoblium);

        if total_not_antinoblium < MINIMUM_MOLE_COUNT && total_not_antinoblium > 0.0 {
            reaction_rate = total_not_antinoblium;
            for i in 0..GAS_COUNT {
                if i != GAS_ANTINOBLIUM {
                    my_next_tile.gases.values[i] = 0.0;
                }
            }
            my_next_tile
                .gases
                .set_antinoblium(antinoblium + reaction_rate);
        } else if reaction_rate > 0.0 && total_not_antinoblium > 0.0 {
            let reaction_rate =
                reaction_rate * reaction_scale(share(reaction_rate, total_not_antinoblium), x);
            for i in 0..GAS_COUNT {
                if i != GAS_ANTINOBLIUM {
                    let reduction =
                        reaction_rate * my_next_tile.gases.values[i] / total_not_antinoblium;
                    my_next_tile.gases.values[i] =
                        (my_next_tile.gases.values[i] - reduction).max(0.0);
                }
            }
            my_next_tile
                .gases
                .set_antinoblium(antinoblium + reaction_rate);
        } else {
            return;
        }

        let new_heat_capacity = my_next_tile.heat_capacity();
        if new_heat_capacity > MINIMUM_HEAT_CAPACITY {
            cached_temperature = (thermal_energy_before / new_heat_capacity).max(TCMB);
        } else {
            cached_temperature = TCMB;
        }

        cached_heat_capacity = fraction * new_heat_capacity;

        thermal_energy = cached_temperature * cached_heat_capacity;
    }

    // MIASMA STERILIZATION
    if cached_temperature >= MIASTER_STERILIZATION_TEMP && my_next_tile.gases.miasma() > 0.0 {
        let water_vapor = my_next_tile.gases.water_vapor();
        let total_moles = my_next_tile.gases.moles();

        if water_vapor / total_moles <= MIASTER_STERILIZATION_MAX_HUMIDITY {
            let miasma = my_next_tile.gases.miasma();
            let cleaned_air = miasma.min(
                MIASTER_STERILIZATION_RATE_BASE
                    + (cached_temperature - MIASTER_STERILIZATION_TEMP)
                        / MIASTER_STERILIZATION_RATE_SCALE,
            );

            if cleaned_air > 0.0 {
                let cleaned_air = cleaned_air * reaction_scale(share(cleaned_air, miasma), x);
                my_next_tile.gases.set_miasma(miasma - cleaned_air);
                my_next_tile
                    .gases
                    .set_o2(my_next_tile.gases.o2() + cleaned_air);

                cached_heat_capacity = fraction * my_next_tile.heat_capacity();
                let energy_released = MIASTER_STERILIZATION_ENERGY * cleaned_air;
                thermal_energy += energy_released;
                cached_temperature = thermal_energy / cached_heat_capacity;
            }
        }
    }

    // Nitrous Oxide breaking down into nitrogen and oxygen.
    if cached_temperature > SLEEPING_GAS_BREAKDOWN_TEMP && my_next_tile.gases.n2o() > 0.0 {
        let reaction_percent = (0.00002
            * (cached_temperature - (0.00001 * (cached_temperature.powi(2)))))
        .max(0.0)
        .min(1.0);
        let nitrous_decomposed = reaction_percent * fraction * my_next_tile.gases.n2o();
        let scaled = nitrous_decomposed
            * reaction_scale(share(nitrous_decomposed, my_next_tile.gases.n2o()), x);

        my_next_tile
            .gases
            .set_n2o(my_next_tile.gases.n2o() - scaled);
        my_next_tile.gases.set_n2(my_next_tile.gases.n2() + scaled);
        my_next_tile
            .gases
            .set_o2(my_next_tile.gases.o2() + scaled / 2.0);

        // Recalculate heat capacity.
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        // Add in the new thermal energy.
        thermal_energy += NITROUS_BREAKDOWN_ENERGY * scaled;
        // Recalculate temperature for any subsequent reactions.
        cached_temperature = thermal_energy / cached_heat_capacity;

        my_next_tile.fuel_burnt += nitrous_decomposed;
    }

    // ZAUKER DECOMPOSITION
    if my_next_tile.gases.n2() >= 0.0 && my_next_tile.gases.zauker() >= 0.0 {
        let nitrogen = my_next_tile.gases.n2();
        let zauker = my_next_tile.gases.zauker();

        let burned_fuel = ZAUKER_DECOMPOSITION_MAX_RATE.min(nitrogen).min(zauker);

        if burned_fuel > 0.0 {
            // Nitrogen grows; only zauker is consumed.
            let scaled = burned_fuel * reaction_scale(share(burned_fuel, zauker), x);
            my_next_tile.gases.set_zauker(zauker - scaled);
            my_next_tile
                .gases
                .set_o2(my_next_tile.gases.o2() + scaled * 0.3);
            my_next_tile.gases.set_n2(nitrogen + scaled * 0.7);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_released = ZAUKER_DECOMPOSITION_ENERGY * scaled;
            thermal_energy += energy_released;
            cached_temperature = thermal_energy / cached_heat_capacity;
            my_next_tile.fuel_burnt += burned_fuel;
        }
    }

    // TRITIUM COMBUSTION
    if cached_temperature > TRITIUM_MINIMUM_BURN_TEMPERATURE
        && my_next_tile.gases.tritium() > 0.0
        && my_next_tile.gases.o2() > 0.0
    {
        let tritium = my_next_tile.gases.tritium();
        let oxygen = my_next_tile.gases.o2();

        let tritium_burnt = fraction
            * (tritium / FIRE_TRITIUM_BURN_RATE_DELTA)
                .min(oxygen / (FIRE_TRITIUM_BURN_RATE_DELTA * TRITIUM_OXYGEN_FULLBURN))
                .min(tritium)
                .min(oxygen * 2.0);

        if tritium_burnt > 0.0 {
            let scaled = tritium_burnt
                * reaction_scale(
                    share(tritium_burnt, tritium).max(share(tritium_burnt * 0.5, oxygen)),
                    x,
                );
            my_next_tile.gases.set_tritium(tritium - scaled);
            my_next_tile.gases.set_o2(oxygen - scaled * 0.5);
            my_next_tile
                .gases
                .set_water_vapor(my_next_tile.gases.water_vapor() + scaled);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            thermal_energy += FIRE_TRITIUM_ENERGY_RELEASED * scaled;
            cached_temperature = thermal_energy / cached_heat_capacity;
            my_next_tile.fuel_burnt += tritium_burnt;

            let energy_released = FIRE_TRITIUM_ENERGY_RELEASED * tritium_burnt;
            if tritium_burnt > TRITIUM_RADIATION_MINIMUM_MOLES
                && energy_released > TRITIUM_RADIATION_RELEASE_THRESHOLD
            {
                let mut rng = rand::rng();
                let random: f32 = rng.random();
                if random < 0.1 {
                    my_next_tile.updates |= ReasonFlags::RADIATION_PULSE;
                    cached_radiation = cached_radiation
                        .max(tritium_burnt.sqrt() / TRITIUM_RADIATION_RANGE_DIVISOR);
                }
            }
        }
    }

    // Plasmafire!
    if cached_temperature > PLASMA_BURN_MIN_TEMP
        && my_next_tile.gases.plasma() > 0.0
        && my_next_tile.gases.o2() > 0.0
    {
        let plasma = my_next_tile.gases.plasma();
        let oxygen = my_next_tile.gases.o2();
        let is_super_saturated = (oxygen / plasma) >= SUPER_SATURATION_THRESHOLD;
        // How efficient is the burn?
        // Linear scaling fom 0 to 1 as temperatue goes from minimum to optimal.
        let efficiency = ((cached_temperature - PLASMA_BURN_MIN_TEMP)
            / (PLASMA_BURN_OPTIMAL_TEMP - PLASMA_BURN_MIN_TEMP))
            .max(0.0)
            .min(1.0);

        // How much plasma is available to burn?
        let burnable_plasma = fraction * plasma;
        let burnable_oxygen = fraction * oxygen;

        // Actual burn amount.
        let mut plasma_burnt = efficiency * PLASMA_BURN_MAX_RATIO * hotspot_boost * burnable_plasma;
        if plasma_burnt < PLASMA_BURN_MIN_MOLES {
            // Boost up to the minimum.
            plasma_burnt = PLASMA_BURN_MIN_MOLES.min(burnable_plasma);
        }

        let oxygen_burn_ratio = if is_super_saturated {
            OXYGEN_BURN_RATIO_BASE - efficiency
        } else {
            PLASMA_BURN_OXYGEN_PER_PLASMA
        };
        if plasma_burnt * oxygen_burn_ratio > burnable_oxygen {
            // Restrict based on available oxygen.
            plasma_burnt = burnable_oxygen / PLASMA_BURN_OXYGEN_PER_PLASMA;
        }
        let scaled = plasma_burnt
            * reaction_scale(
                share(plasma_burnt, plasma).max(share(plasma_burnt * oxygen_burn_ratio, oxygen)),
                x,
            );

        my_next_tile.gases.set_plasma(plasma - scaled);
        my_next_tile
            .gases
            .set_o2(oxygen - (scaled * oxygen_burn_ratio));

        if is_super_saturated {
            my_next_tile
                .gases
                .set_tritium(my_next_tile.gases.tritium() + scaled);
        } else {
            my_next_tile
                .gases
                .set_co2(my_next_tile.gases.co2() + scaled * 0.75);
            my_next_tile
                .gases
                .set_water_vapor(my_next_tile.gases.water_vapor() + scaled * 0.25);
        }

        // Recalculate heat capacity.
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        // THEN we can add in the new thermal energy.
        thermal_energy += PLASMA_BURN_ENERGY * scaled;

        // (or we would, but this is the last reaction)
        cached_temperature = thermal_energy / cached_heat_capacity;

        my_next_tile.fuel_burnt += plasma_burnt;
    }

    // Hydrogen BURNING, also know as Knallgas, which is Swedish. The more you know.
    if cached_temperature > HYDROGEN_MIN_IGNITE_TEMP
        && my_next_tile.gases.hydrogen() > 0.0
        && my_next_tile.gases.o2() > 0.0
    {
        // How efficient is the burn?
        // Linear scaling fom 0 to 1 as temperatue goes from minimum to optimal.
        let efficiency = ((cached_temperature - HYDROGEN_MIN_IGNITE_TEMP)
            / (HYDROGEN_OPTIMAL_BURN_TEMP - HYDROGEN_MIN_IGNITE_TEMP))
            .max(0.5)
            .min(1.0);

        // How much hydrogen is available to burn?
        let burnable_hydrogen = my_next_tile.gases.hydrogen();

        // Actual burn amount.
        let mut hydrogen_burnt =
            efficiency * 2.0 * HYDROGEN_BURN_MAX_RATIO * hotspot_boost * burnable_hydrogen;
        if hydrogen_burnt < PLASMA_BURN_MIN_MOLES {
            // Boost up to the minimum.
            hydrogen_burnt = PLASMA_BURN_MIN_MOLES.min(burnable_hydrogen);
        }
        // Never more than the tile holds. The hotspot pass's boost asks for up to 1.4 times
        // the tile's hydrogen.
        hydrogen_burnt = hydrogen_burnt.min(burnable_hydrogen);
        if hydrogen_burnt * HYDROGEN_BURN_OXYGEN_PER_HYDROGEN > fraction * my_next_tile.gases.o2() {
            // Restrict based on available oxygen.
            hydrogen_burnt = fraction * my_next_tile.gases.o2() / HYDROGEN_BURN_OXYGEN_PER_HYDROGEN;
        }
        let scaled = hydrogen_burnt
            * reaction_scale(
                share(hydrogen_burnt, burnable_hydrogen).max(share(
                    hydrogen_burnt * HYDROGEN_BURN_OXYGEN_PER_HYDROGEN,
                    my_next_tile.gases.o2(),
                )),
                x,
            );

        my_next_tile
            .gases
            .set_hydrogen(my_next_tile.gases.hydrogen() - scaled);
        my_next_tile
            .gases
            .set_o2(my_next_tile.gases.o2() - scaled * HYDROGEN_BURN_OXYGEN_PER_HYDROGEN);
        my_next_tile
            .gases
            .set_water_vapor(my_next_tile.gases.water_vapor() + scaled);

        // Recalculate heat capacity.
        cached_heat_capacity = fraction * my_next_tile.heat_capacity();
        // THEN we can add in the new thermal energy.
        thermal_energy += HYDROGEN_BURN_ENERGY * scaled;
        // Recalculate temperature for any subsequent reactions.
        // (or we would, but this is the last reaction)
        cached_temperature = thermal_energy / cached_heat_capacity;

        my_next_tile.fuel_burnt += hydrogen_burnt;
    }

    // FREON COMBUSTION
    if cached_temperature >= FREON_TERMINAL_TEMPERATURE
        && cached_temperature <= FREON_MAXIMUM_BURN_TEMPERATURE
        && my_next_tile.gases.freon() > MOLAR_ACCURACY
        && my_next_tile.gases.o2() > MOLAR_ACCURACY
    {
        let temp_scale = if cached_temperature < FREON_LOWER_TEMPERATURE {
            0.5
        } else {
            ((FREON_MAXIMUM_BURN_TEMPERATURE - cached_temperature)
                / (FREON_MAXIMUM_BURN_TEMPERATURE - FREON_TERMINAL_TEMPERATURE))
                .max(0.0)
                .min(1.0)
        };

        let oxygen_burn_ratio = OXYGEN_BURN_RATIO_BASE - temp_scale;
        let freon = fraction * my_next_tile.gases.freon();
        let oxygen = fraction * my_next_tile.gases.o2();

        let mut freon_burnt = if oxygen < freon * FREON_OXYGEN_FULLBURN {
            ((oxygen / FREON_OXYGEN_FULLBURN) / FREON_BURN_RATE_DELTA) * temp_scale
        } else {
            (freon / FREON_BURN_RATE_DELTA) * temp_scale
        };

        freon_burnt = freon_burnt.min(freon).min(oxygen / oxygen_burn_ratio);

        if freon_burnt > 0.0 {
            let scaled = freon_burnt
                * reaction_scale(
                    share(freon_burnt, my_next_tile.gases.freon()).max(share(
                        freon_burnt * oxygen_burn_ratio,
                        my_next_tile.gases.o2(),
                    )),
                    x,
                );
            my_next_tile
                .gases
                .set_freon(my_next_tile.gases.freon() - scaled);
            my_next_tile
                .gases
                .set_o2(my_next_tile.gases.o2() - scaled * oxygen_burn_ratio);
            my_next_tile
                .gases
                .set_co2(my_next_tile.gases.co2() + scaled);

            cached_heat_capacity = fraction * my_next_tile.heat_capacity();
            let energy_consumed = FIRE_FREON_ENERGY_CONSUMED * scaled;

            let old_temp = cached_temperature;
            let new_temp = ((old_temp * cached_heat_capacity - energy_consumed)
                / cached_heat_capacity)
                .max(TCMB);
            thermal_energy = new_temp * cached_heat_capacity;
            cached_temperature = new_temp;
            my_next_tile.fuel_burnt += freon_burnt;

            if cached_temperature < HOT_ICE_FORMATION_MAXIMUM_TEMPERATURE
                && cached_temperature > HOT_ICE_FORMATION_MINIMUM_TEMPERATURE
            {
                let mut rng = rand::rng();
                if rng.random::<f32>() < HOT_ICE_FORMATION_PROB {
                    my_next_tile.updates |= ReasonFlags::CREATE_HOT_ICE;
                }
            }
            my_next_tile.updates |= ReasonFlags::HOT;
        }
    }

    my_next_tile.radiation_energy += cached_radiation;

    if hotspot_step {
        adjust_hotspot(my_next_tile, thermal_energy - initial_thermal_energy);
    } else {
        my_next_tile.thermal_energy += thermal_energy - initial_thermal_energy;
    }
}

/// The constants of the Arden Buck equation over liquid water, in its own order.
const BUCK_WATER: [f32; 3] = [18.678, 234.5, 257.14];
/// The constants of the Arden Buck equation over ice.
const BUCK_ICE: [f32; 3] = [23.036, 333.7, 279.82];
/// The water saturation pressure at T0C, in kilopascals.
const BUCK_PRESSURE: f32 = 0.61121;

/// The Arden Buck constants that hold at `temperature`.
fn buck_constants(temperature: f32) -> [f32; 3] {
    if temperature > T0C {
        BUCK_WATER
    } else {
        BUCK_ICE
    }
}

/// The water saturation pressure at `temperature`, in kilopascals.
fn water_saturation_pressure(temperature: f32) -> f32 {
    let [a, b, c] = buck_constants(temperature);
    let temp_diff = temperature - T0C;
    BUCK_PRESSURE * E.powf((a - (temp_diff / b)) * (temp_diff / (temperature + c - T0C)))
}

/// The natural logarithm of the water saturation pressure over BUCK_PRESSURE at `temperature`, and
/// how fast it grows per kelvin.
fn log_water_saturation(temperature: f64) -> (f64, f64) {
    let [a, b, c] = buck_constants(temperature as f32).map(f64::from);
    let temp_diff = temperature - T0C as f64;
    let from_pole = temp_diff + c;
    (
        (a - temp_diff / b) * temp_diff / from_pole,
        (a * c - (2.0 * c + temp_diff) * temp_diff / b) / (from_pole * from_pole),
    )
}

/// Where a tile that holds more water vapor than it can comes into balance when each mole it
/// condenses gives off `heat_per_mole` joules (over 0): the moles of vapor left and the
/// temperature. None when the tile is in balance already. `temperature` is below
/// WATER_CRITICAL_TEMPERATURE.
///
/// The search runs over the warming. A tile that warms by `w` kelvin has condensed
/// `C * w / (heat_per_mole + c * w)` moles, with `C` the tile's heat capacity and `c` a mole of
/// vapor's: the condensed vapor takes the heat it had at `temperature` with it. The answer is always
/// from the side where the vapor left still fills the air, so condensing never warms a tile past
/// its balance.
fn condensation_balance(
    water_vapor: f64,
    heat_capacity: f64,
    temperature: f64,
    heat_per_mole: f64,
) -> Option<(f64, f64)> {
    let specific_heat = SPECIFIC_HEAT_WATER_VAPOR as f64;
    let vapor_left = |warming: f64| {
        water_vapor - heat_capacity * warming / (heat_per_mole + specific_heat * warming)
    };
    let moles_per_pressure = TILE_VOLUME as f64 / R_IDEAL_GAS_EQUATION as f64;
    // The logarithm of the vapor left over the vapor the tile aims for, and its slope.
    let log_excess = |warming: f64| {
        let left = vapor_left(warming);
        if left <= 0.0 {
            return (f64::NEG_INFINITY, 0.0);
        }
        let warmed = temperature + warming;
        let (saturation, saturation_slope) = log_water_saturation(warmed);
        let pressure = left * warmed / moles_per_pressure;
        let heat_taken = heat_per_mole + specific_heat * warming;
        (
            (pressure / BUCK_PRESSURE as f64).ln() - saturation - CONDENSATION_BALANCE_MARGIN,
            1.0 / warmed
                - saturation_slope
                - heat_capacity * heat_per_mole / (heat_taken * heat_taken * left),
        )
    };

    let (mut excess, mut slope) = log_excess(0.0);
    if excess <= CONDENSATION_BALANCE_MARGIN {
        return None;
    }
    let mut low = 0.0;
    let mut high = WATER_CRITICAL_TEMPERATURE - temperature;
    // How far condensing all the vapor would warm the other gases; no limit when there are none.
    let other_heat_capacity = heat_capacity - specific_heat * water_vapor;
    let all_condensed = heat_per_mole * water_vapor / other_heat_capacity;
    if other_heat_capacity > 0.0 && all_condensed < high {
        high = all_condensed;
    } else if log_excess(high).0 >= 0.0 {
        // Hot enough for the vapor to condense without heat: the rest of the excess just drops.
        let (saturation, _) = log_water_saturation(WATER_CRITICAL_TEMPERATURE);
        let pressure = BUCK_PRESSURE as f64 * saturation.exp();
        return Some((
            pressure * moles_per_pressure / WATER_CRITICAL_TEMPERATURE,
            WATER_CRITICAL_TEMPERATURE,
        ));
    }

    let mut warming = 0.0;
    for _ in 0..CONDENSATION_BALANCE_STEPS {
        let newton: f64 = warming - excess / slope;
        warming = if newton > low && newton < high {
            newton
        } else {
            (low + high) / 2.0
        };
        (excess, slope) = log_excess(warming);
        if excess.abs() <= CONDENSATION_BALANCE_MARGIN {
            low = warming;
            break;
        }
        if excess > 0.0 {
            low = warming;
        } else {
            high = warming;
        }
        if high - low <= CONDENSATION_BALANCE_WIDTH {
            // In deep cold the air holds next to nothing, and what the bracket still leaves would
            // shrink on every tick without ever being gone.
            let resolution = heat_capacity * CONDENSATION_BALANCE_WIDTH / heat_per_mole;
            if other_heat_capacity > 0.0 && vapor_left(low) <= resolution {
                return Some((0.0, temperature + all_condensed));
            }
            break;
        }
    }
    (low > 0.0).then(|| (vapor_left(low), temperature + low))
}

/// Condenses the water vapor the tile's air cannot hold, each mole giving `heat_per_mole` joules
/// to the tile, and returns the moles that condensed.
fn condense(my_next_tile: &mut Tile, heat_per_mole: f32) -> f32 {
    let water_vapor: f32 = my_next_tile.gases.water_vapor();

    if water_vapor <= 0.0 {
        return 0.0;
    }

    let heat_capacity = my_next_tile.heat_capacity();
    let cached_temperature = my_next_tile.thermal_energy / heat_capacity;
    let relative_humidity: f32 = (water_vapor * R_IDEAL_GAS_EQUATION * cached_temperature
        / TILE_VOLUME)
        / water_saturation_pressure(cached_temperature);
    if relative_humidity <= 1.0 || relative_humidity.is_nan() {
        return 0.0;
    }

    let releases_heat =
        heat_per_mole > 0.0 && (cached_temperature as f64) < WATER_CRITICAL_TEMPERATURE;
    let (vapor_left, new_temperature) = if releases_heat {
        let balance = condensation_balance(
            water_vapor as f64,
            heat_capacity as f64,
            my_next_tile.thermal_energy as f64 / heat_capacity as f64,
            heat_per_mole as f64,
        );
        let Some((vapor_left, new_temperature)) = balance else {
            return 0.0;
        };
        (vapor_left as f32, new_temperature)
    } else {
        // Condense all the water we cannot hold
        let condensed_water: f32 = water_vapor - water_vapor / relative_humidity;
        (water_vapor - condensed_water, cached_temperature as f64)
    };
    my_next_tile.gases.set_water_vapor(vapor_left);
    // The condensed water takes the thermal energy it had as vapor with it, and what is left is as
    // warm as the heat of condensing makes it.
    my_next_tile.thermal_energy = (new_temperature * my_next_tile.heat_capacity() as f64) as f32;
    water_vapor - vapor_left
}

/// The length of a tick in hundredths of a second. `x` is that length over
/// REACTION_REFERENCE_TICK_SECONDS.
fn tick_hundredths(x: f32) -> u8 {
    (x * REACTION_REFERENCE_TICK_SECONDS * 100.0).round() as u8
}

/// Apply the effects of the gas onto the turf itself. Returns the moles of water vapor that
/// condensed on it: a tile condenses only when it may be reported, so every mole is in a report.
pub(crate) fn do_turf_effects(my_next_tile: &mut Tile) -> f32 {
    if my_next_tile.condensation_record_wait != 0
        || my_next_tile.gases.water_vapor() <= WATER_VAPOR_MIN_SATURATION_MOLES
    {
        return 0.0;
    }
    let condensed_moles = condense(
        my_next_tile,
        CONDENSATION_HEAT_SHARE * WATER_CONDENSATION_HEAT,
    );
    if condensed_moles > 0.0 {
        my_next_tile.updates |= ReasonFlags::CONDENSATION;
        my_next_tile.condensation_record_wait = CONDENSATION_RECORD_WAIT;
    }
    condensed_moles
}

/// Apply effects caused by the tile's atmos mode. `x` is the tick's length over
/// REACTION_REFERENCE_TICK_SECONDS: sealed-tile cooling scales by it, the resets do not.
pub(crate) fn apply_tile_mode(
    my_next_tile: &mut Tile,
    environments: &Box<[Tile]>,
    x: f32,
) -> ByondResult<()> {
    match my_next_tile.mode {
        AtmosMode::Space => {
            // Space tiles lose all gas and thermal energy every tick.
            for gas in 0..GAS_COUNT {
                my_next_tile.gases.values[gas] = 0.0;
            }
            my_next_tile.gases.set_dirty();
            my_next_tile.thermal_energy = 0.0;
        }
        AtmosMode::ExposedTo { environment_id } => {
            // Exposed tiles reset back to the same state every tick.
            if environment_id as usize > environments.len() {
                return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                    format!("Invalid environment ID {}", environment_id),
                )));
            }

            let environment = &environments[environment_id as usize];
            my_next_tile.gases.copy_from(&environment.gases);
            my_next_tile.thermal_energy = environment.thermal_energy;
        }
        AtmosMode::Sealed => {
            if my_next_tile.temperature() > SPACE_COOLING_THRESHOLD {
                let excess_thermal_energy = my_next_tile.thermal_energy
                    - SPACE_COOLING_THRESHOLD * my_next_tile.heat_capacity();
                let cooling = (SPACE_COOLING_FLAT
                    + SPACE_COOLING_TEMPERATURE_RATIO * my_next_tile.temperature())
                .min(excess_thermal_energy);
                my_next_tile.thermal_energy -=
                    cooling * reaction_scale(share(cooling, excess_thermal_energy), x);
            }
        }
        AtmosMode::NoDecay => {} // No special interactions
    }
    Ok(())
}

// Performs superconduction between two superconductivity-connected tiles. `x` is the tick's length
// over REACTION_REFERENCE_TICK_SECONDS: the heat moved (both halves) scales by it, with the transfer
// coefficient as the share of the temperature gap one reference tick closes.
pub(crate) fn superconduct(
    my_tile: &mut Tile,
    their_tile: &mut Tile,
    is_east: bool,
    force: bool,
    x: f32,
) {
    // Superconduction is scaled to the smaller directional superconductivity setting of the two
    // tiles.
    let transfer_coefficient = if force {
        OPEN_HEAT_TRANSFER_COEFFICIENT
    } else if is_east {
        if !my_tile.wall[AXIS_X] {
            // Atmos flows freely here, no need to superconduct.
            return;
        }
        my_tile
            .superconductivity
            .east
            .min(their_tile.superconductivity.west)
    } else {
        if !my_tile.wall[AXIS_Y] {
            // Atmos flows freely here, no need to superconduct.
            return;
        }
        my_tile
            .superconductivity
            .north
            .min(their_tile.superconductivity.south)
    };

    let my_heat_capacity = my_tile.heat_capacity();
    let their_heat_capacity = their_tile.heat_capacity();
    let my_temperature = my_tile.temperature();
    let their_temperature = their_tile.temperature();
    if transfer_coefficient <= 0.0 || my_heat_capacity <= 0.0 || their_heat_capacity <= 0.0 {
        // Nothing to do.
        return;
    }

    // This is the formula from LINDA. I have no idea if it's a good one, I just copied it.
    // Positive means heat flow from us to them.
    // Negative means heat flow from them to us.
    let conduction = transfer_coefficient
        * (my_temperature - their_temperature)
        * my_heat_capacity
        * their_heat_capacity
        / (my_heat_capacity + their_heat_capacity)
        * reaction_scale(transfer_coefficient, x);

    let partial_conduction = conduction / 2.0;

    // Half of the conduction always goes to the overall heat of the tile
    my_tile.thermal_energy -= partial_conduction;
    their_tile.thermal_energy += partial_conduction;

    // The other half can spawn or expand hotspots.
    if conduction > 0.0
        && my_tile.temperature() > PLASMA_BURN_OPTIMAL_TEMP
        && their_tile.temperature() < PLASMA_BURN_OPTIMAL_TEMP
    {
        // Positive: Spawn or expand their hotspot.
        adjust_hotspot(their_tile, partial_conduction);
        my_tile.thermal_energy -= partial_conduction;
    } else if conduction < 0.0
        && my_tile.temperature() < PLASMA_BURN_OPTIMAL_TEMP
        && their_tile.temperature() > PLASMA_BURN_OPTIMAL_TEMP
    {
        // Negative: Spawn or expand my hotspot.
        adjust_hotspot(my_tile, -partial_conduction);
        their_tile.thermal_energy += partial_conduction;
    } else {
        // No need for hotspot adjustment.
        my_tile.thermal_energy -= partial_conduction;
        their_tile.thermal_energy += partial_conduction;
    }
}

pub(crate) fn normalise_hotspot(tile: &mut Tile) {
    if tile.hotspot_volume <= 0.0 || tile.hotspot_temperature <= tile.temperature() {
        tile.hotspot_temperature = 0.0;
        tile.hotspot_volume = 0.0;
        return;
    }

    if tile.hotspot_volume >= 1.0 {
        tile.thermal_energy = tile.hotspot_temperature * tile.heat_capacity();
        tile.hotspot_temperature = 0.0;
        tile.hotspot_volume = 0.0;
        return;
    }

    let optimal_temp = if tile.gases.freon() > 0.5 {
        FREON_OPTIMAL_TEMP
    } else {
        PLASMA_BURN_OPTIMAL_TEMP
    };

    let optimal_thermal_energy = optimal_temp * tile.heat_capacity();
    let hotspot_extra_thermal_energy = tile.hotspot_volume
        * (tile.hotspot_temperature - tile.temperature())
        * tile.heat_capacity();

    if tile.thermal_energy + hotspot_extra_thermal_energy >= optimal_thermal_energy {
        tile.thermal_energy += hotspot_extra_thermal_energy;
        tile.hotspot_temperature = 0.0;
        tile.hotspot_volume = 0.0;
        return;
    }

    let hotspot_thermal_energy =
        tile.hotspot_volume * tile.hotspot_temperature * tile.heat_capacity();

    if tile.hotspot_temperature > optimal_temp {
        tile.hotspot_volume = hotspot_thermal_energy / optimal_thermal_energy;
        tile.hotspot_temperature = optimal_temp;
        return;
    }

    let has_fuel = (tile.gases.plasma() > REACTION_SIGNIFICANCE_MOLES)
        || (tile.gases.tritium() > REACTION_SIGNIFICANCE_MOLES)
        || (tile.gases.hydrogen() > REACTION_SIGNIFICANCE_MOLES)
        || (tile.gases.freon() > REACTION_SIGNIFICANCE_MOLES);

    let min_temp = if tile.gases.freon() > REACTION_SIGNIFICANCE_MOLES {
        FREON_TERMINAL_TEMPERATURE
    } else {
        PLASMA_BURN_MIN_TEMP
    };

    if tile.hotspot_temperature < min_temp
        || !has_fuel
        || tile.gases.o2() <= REACTION_SIGNIFICANCE_MOLES
        || tile.temperature() < min_temp
    {
        tile.thermal_energy += hotspot_extra_thermal_energy;
        tile.hotspot_temperature = 0.0;
        tile.hotspot_volume = 0.0;
        return;
    }
}

// Adjusts the hotspot based on the given thermal energy delta.
// For positive values, the energy will first be used to reach PLASMA_BURN_OPTIMAL_TEMP, then
// to expand volume up to 1 (filled), and finally dumped into the tile's thermal energy.
// For negative values, only the hotspot's volume is affected.
pub(crate) fn adjust_hotspot(tile: &mut Tile, thermal_energy_delta: f32) {
    if thermal_energy_delta < 0.0 {
        if tile.hotspot_volume <= 0.0 {
            return;
        }
        let total_heat_needed = tile.heat_capacity() * tile.hotspot_temperature;
        let heat_available = tile.heat_capacity() * tile.hotspot_temperature * tile.hotspot_volume
            + thermal_energy_delta;
        tile.hotspot_volume = (heat_available / total_heat_needed).max(0.0);
    } else if tile.hotspot_volume > 0.0 {
        tile.hotspot_temperature +=
            thermal_energy_delta / (tile.heat_capacity() * tile.hotspot_volume);
    } else if tile.temperature() > PLASMA_BURN_OPTIMAL_TEMP {
        tile.thermal_energy += thermal_energy_delta;
    } else {
        let optimal_temp = if tile.gases.freon() > REACTION_SIGNIFICANCE_MOLES {
            FREON_OPTIMAL_TEMP
        } else {
            PLASMA_BURN_OPTIMAL_TEMP
        };

        let optimal_thermal_energy = optimal_temp * tile.heat_capacity();
        tile.hotspot_temperature = optimal_temp;
        tile.hotspot_volume = thermal_energy_delta / (optimal_thermal_energy - tile.thermal_energy);
    }

    normalise_hotspot(tile);
}
// Yay, tests!
#[cfg(test)]
mod tests {
    use super::*;
    use crate::milla::flux::{AirScales, AirSettings};
    use crate::milla::tick::tick_z_level;

    /// Lower-left interior corner of the test room.
    const OX: i32 = 20;
    const OY: i32 = 20;
    /// Interior width and height of the test room.
    const ROOM: i32 = 10;
    const SIDES: [char; 4] = ['E', 'W', 'N', 'S'];

    fn air() -> Tile {
        let mut tile = Tile::new();
        tile.mode = AtmosMode::Sealed;
        tile.gases.set_o2(21.83);
        tile.gases.set_n2(82.12);
        tile.thermal_energy = T20C * tile.heat_capacity();
        tile
    }

    fn wall() -> Tile {
        let mut tile = Tile::new();
        tile.mode = AtmosMode::Sealed;
        tile.airtight_directions = AirtightDirections::NORTH
            | AirtightDirections::EAST
            | AirtightDirections::SOUTH
            | AirtightDirections::WEST;
        tile
    }

    /// One Z level in space holding a walled ROOM x ROOM room of air, with the wall tile in the
    /// middle of `side` replaced by space.
    struct BreachedRoom {
        buffers: Buffers,
        settings: AirSettings,
        hole: (i32, i32),
        /// The room tile next to the hole.
        inner: (i32, i32),
    }

    impl BreachedRoom {
        fn new(side: char, settings: AirSettings) -> Self {
            let buffers = Buffers::new();
            buffers.init_to(0);
            let mid = ROOM / 2 - 1;
            let (hole, inner) = match side {
                'E' => ((OX + ROOM, OY + mid), (OX + ROOM - 1, OY + mid)),
                'W' => ((OX - 1, OY + mid), (OX, OY + mid)),
                'N' => ((OX + mid, OY + ROOM), (OX + mid, OY + ROOM - 1)),
                'S' => ((OX + mid, OY - 1), (OX + mid, OY)),
                _ => unreachable!(),
            };
            let room = Self {
                buffers,
                settings,
                hole,
                inner,
            };
            {
                let active = room.buffers.get_active().read().unwrap();
                let mut level = active.0[0].write().unwrap();
                for x in OX - 1..=OX + ROOM {
                    for y in OY - 1..=OY + ROOM {
                        let inside = x >= OX && x < OX + ROOM && y >= OY && y < OY + ROOM;
                        let tile = if (x, y) == hole {
                            Tile::new()
                        } else if inside {
                            air()
                        } else {
                            wall()
                        };
                        level
                            .get_tile_mut(ZLevel::maybe_get_index(x, y).unwrap())
                            .copy_from(&tile);
                    }
                }
            }
            room
        }

        /// Runs one tick and returns the interesting tiles it reported.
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

        /// Total moles left in the room.
        fn moles(&self) -> f32 {
            let active = self.buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            let mut total = 0.0;
            for x in OX..OX + ROOM {
                for y in OY..OY + ROOM {
                    total += level
                        .get_tile(ZLevel::maybe_get_index(x, y).unwrap())
                        .gases
                        .moles();
                }
            }
            total
        }
    }

    /// Ticks until the room holds 50 %, 10 % and 1 % of its air, or `limit` ticks pass (then 0).
    fn vent_ticks(side: char, limit: usize, settings: AirSettings) -> [usize; 3] {
        let room = BreachedRoom::new(side, settings);
        let start = room.moles();
        let mut reached = [0usize; 3];
        for tick in 1..=limit {
            room.tick();
            let left = room.moles() / start;
            for (slot, level) in [0.5, 0.1, 0.01].iter().enumerate() {
                if reached[slot] == 0 && left <= *level {
                    reached[slot] = tick;
                }
            }
            if reached[2] != 0 {
                break;
            }
        }
        reached
    }

    /// Both air models, the flux model at the fastest breach and at breach 1.
    fn all_models() -> [AirSettings; 3] {
        [
            AirSettings::legacy(),
            AirSettings::flux(AirScales::FASTEST_BREACH),
            AirSettings::flux(AirScales::DEFAULT),
        ]
    }

    #[test]
    fn breach_vents_at_the_same_speed_on_every_side() {
        for settings in all_models() {
            breach_vents_at_the_same_speed_on_every_side_with(settings);
        }
    }

    fn breach_vents_at_the_same_speed_on_every_side_with(settings: AirSettings) {
        let east = vent_ticks('E', 400, settings);
        assert!(east[2] != 0, "east breach never vented: {east:?}");
        for side in SIDES {
            let ticks = vent_ticks(side, 400, settings);
            for slot in 0..3 {
                assert!(
                    ticks[slot] != 0 && ticks[slot].abs_diff(east[slot]) <= 1,
                    "{:?}: {side} breach vents in {ticks:?} ticks, east in {east:?}",
                    settings.model
                );
            }
        }
    }

    #[test]
    fn breach_wind_points_at_the_hole_on_every_side() {
        for settings in all_models() {
            breach_wind_points_at_the_hole_on_every_side_with(settings);
        }
    }

    fn breach_wind_points_at_the_hole_on_every_side_with(settings: AirSettings) {
        let mut strengths = Vec::new();
        for side in SIDES {
            let room = BreachedRoom::new(side, settings);
            room.tick();
            let reported = room.tick();
            let inner = reported
                .iter()
                .find(|t| (t.coords.x() as i32 - 1, t.coords.y() as i32 - 1) == room.inner)
                .unwrap_or_else(|| panic!("{side}: tile next to the hole not reported"));
            assert!(
                inner.reasons.contains(ReasonFlags::WIND),
                "{side}: tile next to the hole has no WIND flag"
            );
            let to_hole = (
                (room.hole.0 - room.inner.0) as f32,
                (room.hole.1 - room.inner.1) as f32,
            );
            let along = inner.wind_x * to_hole.0 + inner.wind_y * to_hole.1;
            let across = inner.wind_x * to_hole.1 - inner.wind_y * to_hole.0;
            assert!(
                along > 1.0 && across.abs() < 0.1 * along,
                "{side}: wind ({}, {}) does not point at the hole",
                inner.wind_x,
                inner.wind_y
            );
            strengths.push((side, along));
        }
        let strongest = strengths.iter().map(|s| s.1).fold(0.0, f32::max);
        for (side, strength) in &strengths {
            assert!(
                *strength > 0.98 * strongest,
                "{side}: push wind {strength} is weaker than the strongest side's {strongest}: {strengths:?}"
            );
        }
    }

    #[test]
    fn space_border_wind_points_into_space() {
        let buffers = Buffers::new();
        buffers.init_to(0);
        let index = |x: i32, y: i32| ZLevel::maybe_get_index(x, y).unwrap();
        let active = buffers.get_active().read().unwrap();
        let inactive = buffers.get_inactive().read().unwrap();
        {
            // Everything else on the level is space.
            let mut prev = active.0[0].write().unwrap();
            prev.get_tile_mut(index(6, 5)).copy_from(&air());
            prev.get_tile_mut(index(20, 5)).copy_from(&air());
            let mut sealed_west = air();
            sealed_west.airtight_directions = AirtightDirections::WEST;
            prev.get_tile_mut(index(11, 5)).copy_from(&sealed_west);
        }
        let prev = active.0[0].read().unwrap();
        let mut next = inactive.0[0].write().unwrap();
        next.copy_from(&prev);
        find_walls(&mut next);
        update_wind(&prev, &mut next);
        let wind = |x: i32, y: i32, axis: usize| next.get_tile(index(x, y)).wind[axis];
        assert_eq!(wind(4, 5, AXIS_X), 0.0, "space to space");
        assert_eq!(wind(5, 5, AXIS_X), -WIND_STRENGTH, "space to air at +X");
        assert_eq!(wind(6, 5, AXIS_X), WIND_STRENGTH, "air to space at +X");
        assert_eq!(wind(10, 5, AXIS_X), 0.0, "space to air behind a wall");
        assert_eq!(wind(20, 4, AXIS_Y), -WIND_STRENGTH, "space to air at +Y");
    }

    /// Under the flux model a space border's wind is the moles vented across it per game
    /// second, pointing into space. (6, 5) and (20, 5) vent on all four sides, (11, 5) on all but
    /// its sealed west side; the borders' winds times the tick's length add up to the vented moles.
    #[test]
    fn flux_space_border_wind_is_the_vented_flow() {
        let dt = 0.15f32;
        let buffers = Buffers::new();
        buffers.init_to(0);
        let index = |x: i32, y: i32| ZLevel::maybe_get_index(x, y).unwrap();
        let active = buffers.get_active().read().unwrap();
        let inactive = buffers.get_inactive().read().unwrap();
        {
            let mut prev = active.0[0].write().unwrap();
            prev.get_tile_mut(index(6, 5)).copy_from(&air());
            prev.get_tile_mut(index(20, 5)).copy_from(&air());
            let mut sealed_west = air();
            sealed_west.airtight_directions = AirtightDirections::WEST;
            prev.get_tile_mut(index(11, 5)).copy_from(&sealed_west);
        }
        let prev = active.0[0].read().unwrap();
        let mut next = inactive.0[0].write().unwrap();
        next.copy_from(&prev);
        find_walls(&mut next);
        let settings = AirSettings::flux_for(AirScales::DEFAULT, dt);
        let stats = crate::milla::flux::flow(&prev, &mut next, &settings).unwrap();
        let wind = |x: i32, y: i32, axis: usize| next.get_tile(index(x, y)).wind[axis];
        assert_eq!(wind(4, 5, AXIS_X), 0.0, "space to space");
        assert_eq!(wind(10, 5, AXIS_X), 0.0, "space to air behind a wall");
        let mut out = 0.0f64;
        for (x, y, west) in [(6, 5, true), (20, 5, true), (11, 5, false)] {
            let mut sides = vec![
                wind(x, y, AXIS_X),
                wind(x, y, AXIS_Y),
                -wind(x, y - 1, AXIS_Y),
            ];
            if west {
                sides.push(-wind(x - 1, y, AXIS_X));
            }
            for side in sides {
                assert!(
                    side > 0.0,
                    "({x}, {y}): a side's wind {side} does not point out"
                );
                out += side as f64 * dt as f64;
            }
        }
        let vented: f64 = stats.vented.iter().sum();
        assert!(
            (out - vented).abs() <= 1e-4 * vented,
            "the winds carried {out}, {vented} vented"
        );
    }

    /// A nearly empty tile reports WIND only above the moles floor's dynamic pressure. An
    /// outgoing flow of 0.01 tiles of standard air per second gives flow^2 * MOLES_CELLSTANDARD of
    /// about 0.0104: under WIND_REPORT_Q * WIND_REPORT_MOLES_MIN (0.05), but over WIND_REPORT_Q times
    /// the tile's own 1e-5 moles (0.0005), so without the floor a vented room's last trickle is
    /// WIND. A flow 10 times stronger (about 1.04, over the floor's 0.05) is WIND, and so is a full
    /// tile at 20 tiles per second (q about 400).
    #[test]
    fn flux_wind_report_floors_the_moles() {
        let mut trickle = Tile::new();
        trickle.mode = AtmosMode::Sealed;
        trickle.gases.set_o2(1e-5);
        let flow = 0.01 * MOLES_CELLSTANDARD;
        let (wind_x, wind_y, windy) = flux_wind_report([[flow, 0.0], [0.0, 0.0]], &trickle);
        assert!(
            (wind_x - 0.01).abs() < 1e-6 && wind_y == 0.0,
            "({wind_x}, {wind_y})"
        );
        assert!(!windy, "a 1e-5 mole tile at 0.01 tiles per second is WIND");
        let (_, _, windy) = flux_wind_report([[0.0, 0.0], [0.0, -flow]], &trickle);
        assert!(
            !windy,
            "a 1e-5 mole tile at 0.01 tiles per second towards -Y is WIND"
        );
        let (_, _, windy) = flux_wind_report([[10.0 * flow, 0.0], [0.0, 0.0]], &trickle);
        assert!(
            windy,
            "a 1e-5 mole tile at 0.1 tiles per second is not WIND"
        );
        let full = air();
        let strong = 20.0 * MOLES_CELLSTANDARD;
        let (_, _, windy) = flux_wind_report([[strong, 0.0], [0.0, 0.0]], &full);
        assert!(windy, "a full tile at 20 tiles per second is not WIND");
    }

    /// A tile with next to nothing in it is emptied, and its counts of moles and heat with it.
    #[test]
    fn sanitizing_a_trace_empties_the_tile() {
        let mut tile = Tile::new();
        tile.gases.set_o2(0.5 * MINIMUM_NONZERO_MOLES);
        tile.thermal_energy = tile.heat_capacity() * T20C;
        assert!(tile.gases.moles() > 0.0);
        let before = tile.clone();

        assert!(!sanitize(&mut tile, &before));

        assert_eq!(tile.gases.o2(), 0.0);
        assert_eq!(tile.gases.moles(), 0.0);
        assert_eq!(tile.gases.heat_capacity(), 0.0);
        assert_eq!(tile.thermal_energy, 0.0);

        // An empty tile's counts are not added up again.
        assert!(!sanitize(&mut tile, &before));
        assert!(!tile.gases.is_dirty());
    }

    #[test]
    fn antinoblium_converts_the_last_traces_at_once() {
        // The usual rate would convert only 0.3 / ANTINOBLIUM_CONVERSION_DIVISOR of the 0.005 moles left.
        let mut tile = Tile::new();
        tile.gases.set_antinoblium(0.3);
        tile.gases.set_o2(0.005);
        tile.thermal_energy = tile.heat_capacity() * T20C;
        let energy_before = tile.thermal_energy;

        react(&mut tile, false, 1.0);

        assert_eq!(tile.gases.o2(), 0.0);
        assert!((tile.gases.antinoblium() - 0.305).abs() < 1e-6);
        assert!((tile.thermal_energy - energy_before).abs() < energy_before * 1e-5);
    }

    #[test]
    fn antinoblium_converts_larger_amounts_at_the_usual_rate() {
        let mut tile = Tile::new();
        tile.gases.set_antinoblium(0.3);
        tile.gases.set_o2(0.02);
        tile.thermal_energy = tile.heat_capacity() * T20C;

        react(&mut tile, false, 1.0);

        let converted = 0.3 / ANTINOBLIUM_CONVERSION_DIVISOR;
        assert!((tile.gases.o2() - (0.02 - converted)).abs() < 1e-6);
        assert!((tile.gases.antinoblium() - (0.3 + converted)).abs() < 1e-6);
    }

    /// Wind is reported, and so drawn, long before it is strong enough to push anything (q 240 in
    /// DM): a tile of standard air at 10 tiles per second (q about 100) is WIND, one at 6 (q about
    /// 36) is not.
    #[test]
    fn flux_wind_report_starts_at_a_draft() {
        let report = |speed: f32| {
            flux_wind_report([[speed * MOLES_CELLSTANDARD, 0.0], [0.0, 0.0]], &air()).2
        };
        assert!(report(10.0), "10 tiles per second is not WIND");
        assert!(!report(6.0), "6 tiles per second is WIND");
    }

    /// What condensing without heat does, written out in one piece: all vapor over the limit goes,
    /// with the thermal energy it had.
    fn cut_to_saturation(tile: &mut Tile) -> f32 {
        let water_vapor = tile.gases.water_vapor();
        let temperature = tile.thermal_energy / tile.heat_capacity();
        let diff = temperature - T0C;
        let exponent = if temperature > T0C {
            (18.678 - (diff / 234.5)) * (diff / (temperature + 257.14 - T0C))
        } else {
            (23.036 - (diff / 333.7)) * (diff / (temperature + 279.82 - T0C))
        };
        let humidity = (water_vapor * R_IDEAL_GAS_EQUATION * temperature / TILE_VOLUME)
            / (0.61121 * E.powf(exponent));
        if humidity <= 1.0 || humidity.is_nan() {
            return 0.0;
        }
        let condensed = water_vapor - water_vapor / humidity;
        tile.gases.set_water_vapor(water_vapor - condensed);
        tile.thermal_energy = temperature * tile.heat_capacity();
        water_vapor - tile.gases.water_vapor()
    }

    fn damp_tile(nitrogen: f32, water_vapor: f32, temperature: f32) -> Tile {
        let mut tile = Tile::new();
        tile.mode = AtmosMode::NoDecay;
        tile.gases.set_n2(nitrogen);
        tile.gases.set_water_vapor(water_vapor);
        tile.thermal_energy = temperature * tile.heat_capacity();
        tile
    }

    /// Damp tiles from vacuum to a full canister and from space cold to a fusion fire.
    fn damp_tiles() -> Vec<Tile> {
        let mut tiles = Vec::new();
        for nitrogen in [0.0f32, 1e-3, 1.0, 104.0, 5e3, 1e5] {
            for water_vapor in [1e-9f32, 1e-4, 0.01, 0.7, 2.41, 10.0, 300.0, 2e4, 1e5] {
                for temperature in [
                    0.0f32, 2.7, 20.0, 150.0, 233.15, 272.9, 273.15, 273.2, 293.15, 350.0, 373.2,
                    500.0, 640.0, 647.0999, 647.2, 900.0, 5000.0, 1e6,
                ] {
                    tiles.push(damp_tile(nitrogen, water_vapor, temperature));
                }
            }
        }
        tiles
    }

    /// The water vapor in a tile over the most it can hold, in f64.
    fn humidity(tile: &Tile) -> f64 {
        let temperature = tile.thermal_energy as f64 / tile.heat_capacity() as f64;
        let diff = temperature - 273.15;
        let exponent = if diff > 0.0 {
            (18.678 - diff / 234.5) * diff / (diff + 257.14)
        } else {
            (23.036 - diff / 333.7) * diff / (diff + 279.82)
        };
        tile.gases.water_vapor() as f64 * 8.31 * temperature / 2500.0 / (0.61121 * exponent.exp())
    }

    /// The amounts of condensing heat the tests use, in joules per mole: the one in play and all
    /// of it.
    const CONDENSING_HEATS: [f32; 2] = [
        CONDENSATION_HEAT_SHARE * WATER_CONDENSATION_HEAT,
        WATER_CONDENSATION_HEAT,
    ];

    #[test]
    fn condensing_without_heat_is_a_cut_to_saturation() {
        let mut condensed = 0;
        for tile in damp_tiles() {
            let (mut a, mut b) = (tile.clone(), tile.clone());
            assert_eq!(condense(&mut a, 0.0), cut_to_saturation(&mut b), "{tile:?}");
            assert!(a.same_bits(&b), "{tile:?}: {a:?} vs {b:?}");
            condensed += !a.same_bits(&tile) as usize;
        }
        assert!(condensed > 300, "{condensed}");
    }

    /// Water has no heat of condensation above its critical temperature.
    #[test]
    fn condensing_above_the_critical_temperature_gives_no_heat() {
        for tile in damp_tiles() {
            if tile.temperature() < 647.15 {
                continue;
            }
            let (mut a, mut b) = (tile.clone(), tile.clone());
            condense(&mut a, WATER_CONDENSATION_HEAT);
            cut_to_saturation(&mut b);
            assert!(a.same_bits(&b), "{tile:?}: {a:?} vs {b:?}");
        }
    }

    /// The heat capacity a tile's gases cache is computed on the first read after a gas is set.
    /// The oxygen is changed behind the cache's back, so the last read shows whether condensing
    /// read it.
    #[test]
    fn dry_tiles_return_before_any_temperature() {
        for water_vapor in [0.0f32, -1e-6] {
            let mut tile = Tile::new();
            tile.gases.set_o2(20.0);
            tile.gases.set_water_vapor(water_vapor);
            tile.thermal_energy = 1e5;
            assert_eq!(condense(&mut tile, WATER_CONDENSATION_HEAT), 0.0);
            assert_eq!(tile.gases.water_vapor().to_bits(), water_vapor.to_bits());
            assert_eq!(tile.thermal_energy, 1e5);
            tile.gases.values[GAS_O2] = 40.0;
            assert!(tile.heat_capacity() > 30.0 * SPECIFIC_HEAT_OXYGEN);
        }
    }

    /// `do_turf_effects` returns what left the air and reports it. A tile that waits for its next
    /// report, or holds no more than a trace of vapor, keeps all of it.
    #[test]
    fn a_tile_condenses_only_when_it_is_reported() {
        let start = damp_tile(104.0, 10.0, T20C);
        let mut tile = start.clone();
        let condensed = do_turf_effects(&mut tile);
        assert!(condensed > 1.0, "{condensed}");
        assert_eq!(condensed, 10.0 - tile.gases.water_vapor());
        assert_eq!(tile.updates, ReasonFlags::CONDENSATION);
        assert_eq!(tile.condensation_record_wait, 100);

        let mut waiting = start.clone();
        waiting.condensation_record_wait = 1;
        let before = waiting.clone();
        assert_eq!(do_turf_effects(&mut waiting), 0.0);
        assert!(waiting.same_bits(&before));

        for (water_vapor, condenses) in [(0.0009, false), (0.0011, true)] {
            let mut cold = damp_tile(104.0, water_vapor, 150.0);
            let before = cold.clone();
            let condensed = do_turf_effects(&mut cold);
            assert_eq!(condensed > 0.0, condenses, "{water_vapor}: {condensed}");
            assert_eq!(!cold.same_bits(&before), condenses, "{water_vapor}");
        }
    }

    /// The haze gets a step thicker at 2, 5, 10 and 20 moles.
    #[test]
    fn haze_has_four_steps() {
        for (water_vapor, step) in [
            (0.0, 0),
            (1.99, 0),
            (2.0, 1),
            (4.99, 1),
            (5.0, 2),
            (9.99, 2),
            (10.0, 3),
            (19.99, 3),
            (20.0, 4),
            (500.0, 4),
        ] {
            assert_eq!(haze_step(water_vapor), step, "{water_vapor}");
        }
    }

    /// A level holds 65025 tiles in each buffer, so a new field of a word costs half a megabyte.
    #[test]
    fn a_tile_stays_this_small() {
        assert_eq!(std::mem::size_of::<Tile>(), 160);
    }

    /// Condensing keeps the energy: the tile loses what the condensed vapor carried and gains the
    /// condensing heat of the same moles.
    #[test]
    fn condensing_accounts_for_its_heat() {
        let mut checked = 0;
        for heat in CONDENSING_HEATS {
            for tile in damp_tiles() {
                let mut end = tile.clone();
                condense(&mut end, heat);
                let moles = tile.gases.water_vapor() as f64 - end.gases.water_vapor() as f64;
                if moles == 0.0 || tile.temperature().max(end.temperature()) > 647.0 {
                    continue;
                }
                let temperature = tile.thermal_energy as f64 / tile.heat_capacity() as f64;
                let gained = heat as f64 * moles;
                let expected = tile.thermal_energy as f64
                    - SPECIFIC_HEAT_WATER_VAPOR as f64 * moles * temperature
                    + gained;
                // Rounding of the vapor, in moles, and of the energy.
                let tolerance = 1.2e-7
                    * (heat as f64 * tile.gases.water_vapor() as f64
                        + 4.0 * end.thermal_energy as f64);
                assert!(
                    (end.thermal_energy as f64 - expected).abs() <= tolerance,
                    "{heat} {tile:?}: {} vs {expected}, tolerance {tolerance}",
                    end.thermal_energy
                );
                checked += (gained > 100.0 * tolerance) as usize;
            }
        }
        assert!(checked > 200, "{checked}");
    }

    /// One step brings a tile into balance at its new temperature without warming it past that,
    /// and the next one leaves it as it is.
    #[test]
    fn condensing_ends_in_balance_and_stays_there() {
        let mut checked = 0;
        for heat in CONDENSING_HEATS {
            for tile in damp_tiles() {
                let mut end = tile.clone();
                condense(&mut end, heat);
                if end.same_bits(&tile) || !(200.0..647.0).contains(&end.temperature()) {
                    continue;
                }
                assert!(end.temperature() >= tile.temperature());
                let humidity = humidity(&end);
                assert!(
                    (1.0 - 2e-6..1.0 + 6e-5).contains(&humidity),
                    "{heat} {tile:?}: {humidity}"
                );
                let mut again = end.clone();
                assert_eq!(condense(&mut again, heat), 0.0, "{heat} {tile:?}");
                assert!(again.same_bits(&end), "{heat} {tile:?}");
                checked += 1;
            }
        }
        assert!(checked > 100, "{checked}");
    }

    /// Steam under so much pressure that its balance lies above the critical temperature stops
    /// there, and the vapor that temperature cannot hold drops in the same step.
    #[test]
    fn dense_steam_stops_at_the_critical_temperature() {
        for heat in CONDENSING_HEATS {
            let mut tile = damp_tile(104.0, 1e5, T20C);
            assert!(condense(&mut tile, heat) > 0.0);
            assert!((tile.temperature() - 647.1).abs() < 1e-3, "{tile:?}");
            let humidity = humidity(&tile);
            assert!((humidity - 1.0).abs() < 1e-4, "{humidity}");
            let end = tile.clone();
            condense(&mut tile, heat);
            assert!((tile.temperature() - end.temperature()).abs() < 1e-3);
            assert!((tile.gases.water_vapor() / end.gases.water_vapor() - 1.0).abs() < 1e-4);
        }
    }

    /// Near absolute zero the saturation curve is so steep that a slope says little about where the
    /// balance is. No vapor to speak of is left there.
    #[test]
    fn condensing_in_deep_cold_takes_all_the_vapor() {
        for heat in CONDENSING_HEATS {
            for (nitrogen, water_vapor, temperature) in [
                (207.954_65f32, 0.111_765_93f32, 11.062_566f32),
                (13.191_098, 4.129_287_2e-4, 15.192_271),
                (2021.566_5, 3.971_77e-3, 32.587_276),
            ] {
                let mut tile = damp_tile(nitrogen, water_vapor, temperature);
                condense(&mut tile, heat);
                let left = tile.gases.water_vapor() / water_vapor;
                assert!(left < 1e-3, "{heat} {temperature}: {left}");
            }
        }
    }

    /// Below 150 K a tile stops changing within two ticks too.
    #[test]
    fn condensing_in_deep_cold_settles() {
        for heat in CONDENSING_HEATS {
            for (nitrogen, water_vapor, temperature) in [
                (104.0f32, 0.5f32, 90.0f32),
                (104.0, 0.5, 40.0),
                (7767.7, 0.0281, 33.8),
                (104.0, 1e-4, 2.7),
            ] {
                let mut tile = damp_tile(nitrogen, water_vapor, temperature);
                condense(&mut tile, heat);
                condense(&mut tile, heat);
                let mut again = tile.clone();
                condense(&mut again, heat);
                assert!(again.same_bits(&tile), "{heat} {temperature}: {again:?}");
            }
        }
    }

    /// A tile so close to its balance that no warming is found for it is not condensing.
    #[test]
    fn a_tile_that_does_not_change_does_not_wet_the_floor() {
        let tile = damp_tile(59_874.1, 0.009_673_686, 228.22);
        let mut end = tile.clone();
        assert_eq!(condense(&mut end, CONDENSING_HEATS[0]), 0.0);
        assert!(end.same_bits(&tile), "{end:?}");
    }

    #[test]
    fn same_bits_sees_the_condensation_wait() {
        let tile = damp_tile(104.0, 1.0, T20C);
        let mut waiting = tile.clone();
        waiting.condensation_record_wait = 1;
        assert!(tile.same_bits(&tile.clone()));
        assert!(!tile.same_bits(&waiting));
    }

    #[test]
    fn condensing_stays_finite() {
        for heat in CONDENSING_HEATS {
            for tile in damp_tiles() {
                let mut end = tile.clone();
                condense(&mut end, heat);
                let vapor = end.gases.water_vapor();
                assert!(
                    vapor.is_finite() && vapor >= 0.0 && vapor <= tile.gases.water_vapor(),
                    "{heat} {tile:?}: {vapor}"
                );
                assert!(
                    end.thermal_energy.is_finite() && end.thermal_energy >= 0.0,
                    "{heat} {tile:?}: {}",
                    end.thermal_energy
                );
                if end.heat_capacity() == 0.0 {
                    // Nothing but vapor, and all of it condensed.
                    assert_eq!(end.thermal_energy, 0.0, "{heat} {tile:?}");
                    continue;
                }
                let (before, after) = (tile.temperature(), end.temperature());
                assert!(
                    after.is_finite()
                        && after >= before * (1.0 - 1e-6)
                        && after <= before.max(647.2) * (1.0 + 1e-6),
                    "{heat} {tile:?}: {before} K to {after} K"
                );
            }
            // Values no tick makes on purpose stay as they are, for `sanitize`.
            for (water_vapor, energy) in [
                (<f32>::NAN, 1e5f32),
                (<f32>::INFINITY, 1e5),
                (5.0, <f32>::NAN),
                (5.0, <f32>::INFINITY),
                (5.0, -1e5),
            ] {
                let mut tile = damp_tile(104.0, 0.0, T20C);
                tile.gases.set_water_vapor(water_vapor);
                tile.thermal_energy = energy;
                let start = tile.clone();
                assert_eq!(condense(&mut tile, heat), 0.0);
                assert!(tile.same_bits(&start), "{water_vapor} {energy}: {tile:?}");
            }
        }
    }
}
