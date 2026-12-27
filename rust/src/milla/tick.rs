use crate::milla::flux::{self, AirModel, AirSettings};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::*;
use crate::milla::vertical::{self, LevelLinks};
use meowtonin::ByondError;
use meowtonin::ByondResult;
use meowtonin::ByondXYZ;
use rayon::prelude::*;
use scc::Bag;
use std::cell::Cell;
use std::collections::HashMap;
use std::error::Error;
use std::sync::{RwLock, RwLockReadGuard, RwLockWriteGuard};
use thread_priority;

const TARGET_CAPACITY_FACTOR: usize = 2;

/// Runs a single tick of the atmospherics model, multi-threaded by Z level. `tick_seconds` is the
/// game time the tick covers; the flux model's speeds scale with it (clamped, see
/// `flux::clamp_tick_seconds`).
pub(crate) fn tick(buffers: &Buffers, tick_seconds: f32) -> ByondResult<()> {
    let links = vertical::LEVEL_LINKS.read().unwrap().clone();
    tick_with_links(buffers, tick_seconds, &links)
}

/// `tick` with the level links given: levels linked from both ends are solved together
/// (`vertical::level_groups`), every other level on its own as before.
pub(crate) fn tick_with_links(
    buffers: &Buffers,
    tick_seconds: f32,
    links: &[LevelLinks],
) -> ByondResult<()> {
    assert!(thread_priority::ThreadPriority::Min
        .set_for_current()
        .is_ok());

    let prev = buffers.get_active().read().unwrap();
    let next = buffers.get_inactive().read().unwrap();

    let new_interesting_tiles: Bag<InterestingTile> = Bag::default();
    let settings = AirSettings::current(tick_seconds);
    TICK_SECONDS.store(
        flux::clamp_tick_seconds(tick_seconds),
        std::sync::atomic::Ordering::Relaxed,
    );

    let groups = vertical::level_groups(links, prev.0.len());
    let result = THREAD_POOL.install(|| {
        groups.par_iter().try_for_each(|group| {
            tick_level_group(
                buffers,
                &prev.0,
                &next.0,
                group,
                &new_interesting_tiles,
                &settings,
            )
        })
    });

    if let Err(err) = result {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            format!("MILLA worker thread failed: {:#?}", err),
        )));
    }

    buffers.flip();

    let mut interesting_tiles = INTERESTING_TILES.lock().unwrap();
    let new_items_count = new_interesting_tiles.len();

    if interesting_tiles.capacity() > new_items_count * TARGET_CAPACITY_FACTOR {
        interesting_tiles.shrink_to(new_items_count);
    }

    let untaken = take_condensation(&mut interesting_tiles);
    interesting_tiles.clear();
    interesting_tiles.extend(new_interesting_tiles);
    add_condensation(&mut interesting_tiles, untaken);

    Ok(())
}

/// Takes the condensed moles out of the records of `tiles`: a record for each tile that had some,
/// with no other reason to be interesting.
pub(crate) fn take_condensation(tiles: &mut [InterestingTile]) -> Vec<InterestingTile> {
    tiles
        .iter_mut()
        .filter(|record| record.condensed_moles > 0.0)
        .map(|record| InterestingTile {
            tile: record.tile.clone(),
            coords: record.coords,
            reasons: ReasonFlags::CONDENSATION,
            wind_x: 0.0,
            wind_y: 0.0,
            condensed_moles: std::mem::take(&mut record.condensed_moles),
        })
        .collect()
}

/// Adds the condensed moles of `records`, one for each tile, to the records that `tiles` has of the
/// same tiles, or the whole record where it has none.
pub(crate) fn add_condensation(tiles: &mut Vec<InterestingTile>, records: Vec<InterestingTile>) {
    if records.is_empty() {
        return;
    }
    let key = |coords: &ByondXYZ| (coords.x(), coords.y(), coords.z());
    let mut waiting: HashMap<_, _> = records
        .into_iter()
        .map(|record| (key(&record.coords), record))
        .collect();
    for tile in tiles.iter_mut() {
        if let Some(record) = waiting.remove(&key(&tile.coords)) {
            tile.condensed_moles += record.condensed_moles;
            tile.reasons |= ReasonFlags::CONDENSATION;
        }
    }
    tiles.extend(waiting.into_values());
}

/// Runs a single tick of one Z level's atmospherics model.
pub(crate) fn tick_z_level(
    buffers: &Buffers,
    prev_atmos_lock: &RwLock<ZLevel>,
    next_atmos_lock: &RwLock<ZLevel>,
    z: i32,
    new_interesting_tiles: &Bag<InterestingTile>,
    settings: &AirSettings,
) -> ByondResult<()> {
    let environments;
    {
        let global_environments = buffers.environments.read().unwrap();
        environments = global_environments.clone().into_boxed_slice();
    }
    let prev = prev_atmos_lock.read().unwrap();
    let mut next = next_atmos_lock.write().unwrap();

    // Both buffers settled: the tick that made `prev` read `next`, and nothing has written to
    // either since (a write clears the flag). `next` was already a level that a tick leaves as it
    // is, so `prev` came out the same, and this tick would copy it back unchanged.
    if prev.is_settled() && next.is_settled() {
        next.mark_computed_from(&prev);
        next.post_record.valid = false;
        // A level that became all space and settled while dense still turns sparse.
        next.choose_store();
        return Ok(());
    }

    // Initialize the new frame as a copy of the old one: only the chunks that may differ when
    // they are known, the whole level otherwise.
    let copied = next.chunks_to_copy_from(&prev);
    match copied {
        Some(chunks) => {
            next.copy_chunks_from(&prev, &chunks);
            #[cfg(test)]
            assert_copy_matches(&prev, &next);
        }
        None => next.copy_from(&prev),
    }
    next.start_change_record();
    // This buffer's own record, from the tick before last; a tick that stops part way leaves
    // none.
    let own_record = std::mem::take(&mut next.post_record);

    if !prev.is_frozen() {
        next.start_flow_marks();
        if !next.walls_valid() {
            simulate::find_walls(&mut next);
        }
        let stats = flux::flow(&prev, &mut next, settings)?;
        let all_flowed = settings.model == AirModel::Legacy || stats.fell_back;
        let flowed = flow_touched(&prev, &next, all_flowed);
        let plan = plan_post(&prev, &own_record, copied.as_ref(), &flowed, settings);
        let mut marks = simulate::PostMarks::default();
        let all_space = simulate::post_process_with(
            &prev,
            &mut next,
            &environments,
            new_interesting_tiles,
            z,
            settings.reaction_scale,
            settings.model,
            plan.as_ref(),
            &mut marks,
        )?;
        record_post(&mut next, &flowed, plan.as_ref(), &marks, settings);

        next.active_pressure_chunks.clear();
        next.mark_ticked(all_space);
    }
    // Space chunks the tick left uniform go back to one tile each; then the level takes the store
    // its chunks call for. The copy at the other buffer's next tick makes it follow.
    next.collapse_touched();
    next.choose_store();
    next.finish_change_record(&prev);

    Ok(())
}

/// Runs a single tick of one group of `vertical::level_groups`: a level on its own as before
/// (`tick_z_level`), linked levels together (`tick_group`).
pub(crate) fn tick_level_group(
    buffers: &Buffers,
    prev_levels: &[RwLock<ZLevel>],
    next_levels: &[RwLock<ZLevel>],
    group: &[usize],
    new_interesting_tiles: &Bag<InterestingTile>,
    settings: &AirSettings,
) -> ByondResult<()> {
    match group[..] {
        [z] => tick_z_level(
            buffers,
            &prev_levels[z],
            &next_levels[z],
            z as i32,
            new_interesting_tiles,
            settings,
        ),
        _ => tick_group(
            buffers,
            prev_levels,
            next_levels,
            group,
            new_interesting_tiles,
            settings,
        ),
    }
}

/// Runs a single tick of a group of linked levels, `group` bottom to top (`vertical::level_groups`):
/// each level as `tick_z_level` does, with one flow phase for all of them, so air crosses between
/// them in the same solve and is reported by each level's `post_process` in this tick. The levels
/// stay dense. A frozen level takes no part, and the levels on either side of it are not
/// linked through it.
pub(crate) fn tick_group(
    buffers: &Buffers,
    prev_levels: &[RwLock<ZLevel>],
    next_levels: &[RwLock<ZLevel>],
    group: &[usize],
    new_interesting_tiles: &Bag<InterestingTile>,
    settings: &AirSettings,
) -> ByondResult<()> {
    let environments;
    {
        let global_environments = buffers.environments.read().unwrap();
        environments = global_environments.clone().into_boxed_slice();
    }
    // A group's levels are distinct and no other task of the tick holds them.
    let prevs: Vec<RwLockReadGuard<ZLevel>> = group
        .iter()
        .map(|&z| prev_levels[z].read().unwrap())
        .collect();
    let mut nexts: Vec<RwLockWriteGuard<ZLevel>> = group
        .iter()
        .map(|&z| next_levels[z].write().unwrap())
        .collect();

    // Every level settled: as `tick_z_level`'s skip. One that is not keeps them all ticking, since
    // its air may cross into the others.
    if (0..group.len()).all(|m| prevs[m].is_settled() && nexts[m].is_settled()) {
        for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
            next.mark_computed_from(prev);
            next.post_record.valid = false;
            next.keep_dense();
        }
        return Ok(());
    }

    // Taken out of the thread's slot and put back at the end, so that a group ticked on this
    // thread while this one waits gets a buffer of its own.
    let mut members = GROUP_MEMBERS.take();
    members.clear();
    for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
        let copied = next.chunks_to_copy_from(prev);
        match copied {
            Some(chunks) => {
                next.copy_chunks_from(prev, &chunks);
                #[cfg(test)]
                assert_copy_matches(prev, next);
            }
            None => next.copy_from(prev),
        }
        // A level that was sparse until it was linked turns dense here; its `prev` stays sparse
        // until the next tick's copy, and the joint solve reads it as it is (it needs only the
        // `next`s dense), so the level is joined on this tick too.
        next.keep_dense();
        next.start_change_record();
        // This buffer's own record, from the tick before last (see `tick_z_level`).
        members.push((copied, std::mem::take(&mut next.post_record)));
    }

    // The levels that take part, and the links between neighbours in the chain that both do.
    let live: Vec<usize> = (0..group.len())
        .filter(|&m| !prevs[m].is_frozen())
        .collect();
    let mut links = Vec::new();
    for (at, pair) in live.windows(2).enumerate() {
        if pair[1] == pair[0] + 1 {
            links.push(flux::GroupLink {
                lower: at,
                upper: at + 1,
            });
        }
    }
    let parity: Vec<usize> = live.iter().map(|&m| m % 2).collect();
    let mut live_nexts: Vec<&mut ZLevel> = Vec::with_capacity(live.len());
    for (m, next) in nexts.iter_mut().enumerate() {
        if live.contains(&m) {
            next.start_flow_marks();
            if !next.walls_valid() {
                simulate::find_walls(next);
            }
            live_nexts.push(next);
        }
    }
    let live_prevs: Vec<&ZLevel> = live.iter().map(|&m| &*prevs[m]).collect();
    let stats = flux::flow_group(&live_prevs, &mut live_nexts, &links, &parity, settings)?;
    let all_flowed = settings.model == AirModel::Legacy || stats.fell_back;
    for (at, &m) in live.iter().enumerate() {
        let next = &mut *live_nexts[at];
        let prev = live_prevs[at];
        // The joint flow wrote each member through its own tiles, so the marks are per member.
        let flowed = flow_touched(prev, next, all_flowed);
        let (copied, own_record) = &members[m];
        let plan = plan_post(prev, own_record, copied.as_ref(), &flowed, settings);
        let mut marks = simulate::PostMarks::default();
        let all_space = simulate::post_process_with(
            prev,
            next,
            &environments,
            new_interesting_tiles,
            group[m] as i32,
            settings.reaction_scale,
            settings.model,
            plan.as_ref(),
            &mut marks,
        )?;
        record_post(next, &flowed, plan.as_ref(), &marks, settings);
        next.active_pressure_chunks.clear();
        next.mark_ticked(all_space);
    }
    drop(live_nexts);

    for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
        next.collapse_touched();
        next.keep_dense();
        next.finish_change_record(prev);
    }
    GROUP_MEMBERS.set(members);

    Ok(())
}

thread_local! {
    /// `tick_group`'s per-member state, by member: the chunks its copy took (None after a whole
    /// copy) and its buffer's own `PostRecord` from the tick before last. Kept per thread, so a
    /// tick allocates it only for a group larger than any this thread ticked before (or after a
    /// tick that failed part way, which drops it).
    static GROUP_MEMBERS: Cell<Vec<(Option<ChunkSet>, PostRecord)>> =
        const { Cell::new(Vec::new()) };
}

/// The chunks where the flow phase (`find_walls` and the flow) left a tile different from `prev`
/// on a copied field: the chunks it marked whose tiles differ, or every chunk when the legacy
/// model or a fallback moved the air (`all_flowed`), which mark nothing.
fn flow_touched(prev: &ZLevel, next: &ZLevel, all_flowed: bool) -> ChunkSet {
    if all_flowed {
        return ChunkSet::all();
    }
    #[cfg(test)]
    if MARKS_ASSERT.get() {
        assert_marks_cover(prev, next);
    }
    let mut flowed = ChunkSet::default();
    for chunk in next.flow_marks().iter() {
        if next.chunk_differs(prev, chunk) {
            flowed.insert(chunk);
        }
    }
    flowed
}

#[cfg(test)]
thread_local! {
    /// Test only: this thread's ticks skip nothing in `post_process`.
    pub(crate) static NO_SKIP: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    /// Test only: this thread's ticks check `assert_marks_cover` after every flow; off, a missing
    /// mark shows only in what the tick computes.
    pub(crate) static MARKS_ASSERT: std::cell::Cell<bool> = const { std::cell::Cell::new(true) };
}

/// The skip set of this tick's `post_process` (see `simulate::SkipPlan`), None when it is empty.
/// `own_record` is `next`'s record from the tick before last, `copied` the chunks this tick
/// copied (`prev`'s changed and written chunks and `next`'s written ones; None after a whole copy,
/// when nothing is known), `flowed` the chunks the flow phase changed.
fn plan_post(
    prev: &ZLevel,
    own_record: &PostRecord,
    copied: Option<&ChunkSet>,
    flowed: &ChunkSet,
    settings: &AirSettings,
) -> Option<simulate::SkipPlan> {
    #[cfg(test)]
    if NO_SKIP.get() {
        return None;
    }
    let last = &prev.post_record;
    let copied = copied?;
    if !last.valid || last.scale != settings.reaction_scale.to_bits() {
        return None;
    }
    let blocked = last.quiet.complement().union(flowed).union(copied);
    let n = COPY_CHUNKS_PER_SIDE;
    let mut skip = ChunkSet::default();
    for chunk in 0..CHUNKS {
        let (cx, cy) = (chunk / n, chunk % n);
        if blocked.contains(chunk)
            || (cx > 0 && blocked.contains(chunk - n))
            || (cx + 1 < n && blocked.contains(chunk + n))
            || (cy > 0 && blocked.contains(chunk - 1))
            || (cy + 1 < n && blocked.contains(chunk + 1))
        {
            continue;
        }
        skip.insert(chunk);
    }
    if skip.is_empty() {
        return None;
    }
    let own_quiet = if own_record.valid {
        own_record.quiet
    } else {
        ChunkSet::default()
    };
    Some(simulate::SkipPlan {
        zero: skip.intersection(&own_quiet.complement()),
        nonspace: skip.intersection(&last.nonspace),
        skip,
    })
}

/// Records what this tick's `post_process` left for the next tick's skip set (`PostRecord`).
fn record_post(
    next: &mut ZLevel,
    flowed: &ChunkSet,
    plan: Option<&simulate::SkipPlan>,
    marks: &simulate::PostMarks,
    settings: &AirSettings,
) {
    let busy = next
        .changed_chunks()
        .union(flowed)
        .union(&marks.conducted)
        .union(&marks.interesting)
        .union(&marks.left_set);
    let carried = plan.map_or(ChunkSet::default(), |plan| plan.nonspace);
    next.post_record = PostRecord {
        valid: true,
        quiet: busy.complement(),
        nonspace: marks.nonspace.union(&carried),
        scale: settings.reaction_scale.to_bits(),
    };
    #[cfg(test)]
    {
        next.skipped_tiles += marks.skipped_tiles;
        next.skipped_chunks = marks.skipped;
    }
}

/// After the flow phase, every tile that differs from `prev` on a copied field is in a chunk it
/// marked: a write site without `LevelTilesMut::touch` fails every test that ticks.
#[cfg(test)]
fn assert_marks_cover(prev: &ZLevel, next: &ZLevel) {
    use crate::milla::constants::MAP_SIZE;
    let marks = next.flow_marks();
    for index in 0..MAP_SIZE * MAP_SIZE {
        if !next
            .get_tile(index)
            .same_copied_fields(prev.get_tile(index))
        {
            assert!(
                marks.contains(ChunkSet::chunk_of(index)),
                "the flow changed ({}, {}) without marking its chunk",
                index / MAP_SIZE,
                index % MAP_SIZE
            );
        }
    }
}

/// After a partial copy, every tile of `next` matches `prev` bit for bit on what
/// `Tile::copy_from` copies, and its gases report the same moles and heat capacity. Written
/// field by field, apart from `Tile::same_copied_fields`, so that a field missing there shows.
#[cfg(test)]
fn assert_copy_matches(prev: &ZLevel, next: &ZLevel) {
    use crate::milla::constants::MAP_SIZE;
    let same = |a: f32, b: f32| a.to_bits() == b.to_bits();
    for index in 0..MAP_SIZE * MAP_SIZE {
        let (p, n) = (prev.get_tile(index), next.get_tile(index));
        let (sp, sn) = (p.superconductivity, n.superconductivity);
        let differs = [
            (
                "airtight_directions",
                p.airtight_directions != n.airtight_directions,
            ),
            ("mode", p.mode != n.mode),
            ("wall", p.wall != n.wall),
            (
                "gases",
                (0..p.gases.values.len()).any(|i| !same(p.gases.values[i], n.gases.values[i])),
            ),
            ("moles", !same(p.gases.moles(), n.gases.moles())),
            (
                "heat capacity",
                !same(p.gases.heat_capacity(), n.gases.heat_capacity()),
            ),
            ("thermal_energy", !same(p.thermal_energy, n.thermal_energy)),
            ("wind x", !same(p.wind[0], n.wind[0])),
            ("wind y", !same(p.wind[1], n.wind[1])),
            (
                "superconductivity",
                !same(sp.north, sn.north)
                    || !same(sp.east, sn.east)
                    || !same(sp.south, sn.south)
                    || !same(sp.west, sn.west),
            ),
            (
                "innate_heat_capacity",
                !same(p.innate_heat_capacity, n.innate_heat_capacity),
            ),
            (
                "hotspot",
                !same(p.hotspot_temperature, n.hotspot_temperature)
                    || !same(p.hotspot_volume, n.hotspot_volume),
            ),
            ("fuel_burnt", !same(p.fuel_burnt, n.fuel_burnt)),
        ];
        if let Some((field, _)) = differs.iter().find(|(_, d)| *d) {
            panic!(
                "partial copy left ({}, {}) different from prev in {field}",
                index / MAP_SIZE,
                index % MAP_SIZE
            );
        }
    }
}

// Yay, tests!
#[cfg(test)]
mod tests {
    use super::*;
    use crate::milla::api::{
        internal_create_hotspot, internal_reduce_superconductivity,
        internal_reset_superconductivity, internal_set_tile, internal_set_zlevel_frozen,
        summarize_watched_tile,
    };
    use crate::milla::constants::*;
    use crate::milla::flux::AirScales;
    use crate::milla::vertical::internal_set_tile_vertical;

    fn set_with_defaults<F>(legend: F) -> impl Fn(char) -> Tile
    where
        F: Fn(char) -> Option<Tile>,
    {
        move |c: char| {
            match legend(c) {
                Some(tile) => tile,
                None => {
                    match c {
                        // Sealed tile with simple air.
                        'X' => TileBuilder::sealed() //
                            .oxygen(100.0)
                            .thermal_energy(100.0)
                            .build(),
                        // Sealed vacuum.
                        '0' => TileBuilder::sealed().build(),
                        // Solid wall, non-superconducting.
                        '#' => TileBuilder::wall().build(),
                        // Space.
                        ' ' => TileBuilder::space().build(),
                        // ???
                        _ => {
                            assert!(false);
                            Tile::new()
                        }
                    }
                }
            }
        }
    }

    // Testing function for setting the initial state of the air in a region.
    fn set_pattern<F>(buffers: &Buffers, pattern: &[&str], legend: F, z: i32)
    where
        F: Fn(char) -> Tile,
    {
        let current = buffers.get_active().read().unwrap();
        let mut z_level = current.0[z as usize].write().unwrap();
        for inv_y in 0..pattern.len() {
            // Reverse the Y direction, so +Y is up, like in the game.
            let y = pattern.len() - inv_y - 1;
            for x in 0..pattern[inv_y].len() {
                z_level
                    .get_tile_mut(ZLevel::maybe_get_index(x as i32, y as i32).unwrap())
                    .copy_from(&legend(pattern[inv_y].chars().nth(x).unwrap()));
            }
        }
    }

    fn expect_with_defaults<F>(legend: F) -> impl Fn(char) -> TileChecker
    where
        F: Fn(char) -> Option<TileChecker>,
    {
        move |c: char| match legend(c) {
            Some(checker) => checker,
            None => match c {
                'X' => TileChecker::new() //
                    .oxygen(100.0)
                    .carbon_dioxide(0.0)
                    .nitrogen(0.0)
                    .plasma(0.0)
                    .n2o(0.0)
                    .agent_b(0.0)
                    .hydrogen(0.0)
                    .water_vapor(0.0)
                    .thermal_energy(100.0),
                '0' => TileChecker::new() //
                    .oxygen(0.0)
                    .carbon_dioxide(0.0)
                    .nitrogen(0.0)
                    .plasma(0.0)
                    .n2o(0.0)
                    .agent_b(0.0)
                    .hydrogen(0.0)
                    .water_vapor(0.0)
                    .thermal_energy(0.0),
                '#' => TileChecker::new(),
                ' ' => TileChecker::new(),
                _ => {
                    assert!(false);
                    TileChecker::new()
                }
            },
        }
    }

    // Testing function for cheking that the resulting air is what we expect.
    fn expect_pattern<F>(buffers: &Buffers, pattern: &[&str], legend: F, z: i32)
    where
        F: Fn(char) -> TileChecker,
    {
        let current = buffers.get_active().read().unwrap();
        let z_level = current.0[z as usize].read().unwrap();
        for inv_y in 0..pattern.len() {
            // Reverse the Y direction, so +Y is up, like in the game.
            let y = pattern.len() - inv_y - 1;
            for x in 0..pattern[inv_y].len() {
                let actual = z_level.get_tile(ZLevel::maybe_get_index(x as i32, y as i32).unwrap());
                let checker = legend(pattern[inv_y].chars().nth(x).unwrap());
                checker.check(actual, x as i32, y as i32);
            }
        }
    }

    struct TileBuilder(Tile);

    #[allow(dead_code)]
    impl TileBuilder {
        fn new(mode: AtmosMode) -> Self {
            let mut tile = Tile::new();
            tile.mode = mode;
            Self(tile)
        }
        fn space() -> Self {
            Self::new(AtmosMode::Space)
        }
        fn sealed() -> Self {
            Self::new(AtmosMode::Sealed)
        }
        fn exposed_to(environment_id: u8) -> Self {
            Self::new(AtmosMode::ExposedTo { environment_id })
        }
        fn wall() -> Self {
            let mut builder = Self::sealed();
            builder
                .0
                .airtight_directions
                .set(AirtightDirections::NORTH, true);
            builder
                .0
                .airtight_directions
                .set(AirtightDirections::EAST, true);
            builder
                .0
                .airtight_directions
                .set(AirtightDirections::SOUTH, true);
            builder
                .0
                .airtight_directions
                .set(AirtightDirections::WEST, true);
            builder
        }
        fn superconducts(mut self, value: f32) -> Self {
            self.0.superconductivity.north = value;
            self.0.superconductivity.east = value;
            self.0.superconductivity.south = value;
            self.0.superconductivity.west = value;
            self
        }
        fn oxygen(mut self, value: f32) -> Self {
            self.0.gases.set_o2(value);
            self
        }
        fn carbon_dioxide(mut self, value: f32) -> Self {
            self.0.gases.set_co2(value);
            self
        }
        fn nitrogen(mut self, value: f32) -> Self {
            self.0.gases.set_n2(value);
            self
        }
        fn plasma(mut self, value: f32) -> Self {
            self.0.gases.set_plasma(value);
            self
        }
        fn n2o(mut self, value: f32) -> Self {
            self.0.gases.set_n2o(value);
            self
        }
        fn agent_b(mut self, value: f32) -> Self {
            self.0.gases.set_agent_b(value);
            self
        }
        fn hydrogen(mut self, value: f32) -> Self {
            self.0.gases.set_hydrogen(value);
            self
        }
        fn water_vapor(mut self, value: f32) -> Self {
            self.0.gases.set_water_vapor(value);
            self
        }
        fn thermal_energy(mut self, value: f32) -> Self {
            self.0.thermal_energy = value;
            self
        }
        fn innate_heat_capacity(mut self, value: f32) -> Self {
            self.0.innate_heat_capacity = value;
            self
        }
        fn temperature(mut self, value: f32) -> Self {
            self.0.thermal_energy = value * self.0.heat_capacity();
            self
        }
        fn build(self) -> Tile {
            self.0
        }
    }

    struct TileChecker {
        oxygen_: Option<f32>,
        carbon_dioxide_: Option<f32>,
        nitrogen_: Option<f32>,
        plasma_: Option<f32>,
        n2o_: Option<f32>,
        agent_b_: Option<f32>,
        hydrogen_: Option<f32>,
        water_vapor_: Option<f32>,
        thermal_energy_: Option<f32>,
        temperature_: Option<f32>,
    }

    impl TileChecker {
        fn new() -> Self {
            TileChecker {
                oxygen_: None,
                carbon_dioxide_: None,
                nitrogen_: None,
                plasma_: None,
                n2o_: None,
                agent_b_: None,
                hydrogen_: None,
                water_vapor_: None,
                thermal_energy_: None,
                temperature_: None,
            }
        }
        fn check(self, tile: &Tile, x: i32, y: i32) {
            if let Some(value) = self.oxygen_ {
                assert!(
                    (tile.gases.o2() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.o2(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.carbon_dioxide_ {
                assert!(
                    (tile.gases.co2() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.co2(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.nitrogen_ {
                assert!(
                    (tile.gases.n2() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.n2(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.plasma_ {
                assert!(
                    (tile.gases.plasma() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.plasma(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.n2o_ {
                assert!(
                    (tile.gases.n2o() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.n2o(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.agent_b_ {
                assert!(
                    (tile.gases.agent_b() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.agent_b(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.hydrogen_ {
                assert!(
                    (tile.gases.hydrogen() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.hydrogen(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.water_vapor_ {
                assert!(
                    (tile.gases.water_vapor() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.gases.water_vapor(),
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.thermal_energy_ {
                assert!(
                    (tile.thermal_energy - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.thermal_energy,
                    value,
                    x,
                    y
                );
            }
            if let Some(value) = self.temperature_ {
                assert!(
                    (tile.temperature() - value).abs() < TEST_TOLERANCE,
                    "{} != {} @ ({}, {})",
                    tile.temperature(),
                    value,
                    x,
                    y
                );
            }
        }
        fn oxygen(mut self, value: f32) -> Self {
            self.oxygen_ = Some(value);
            self
        }
        fn carbon_dioxide(mut self, value: f32) -> Self {
            self.carbon_dioxide_ = Some(value);
            self
        }
        fn nitrogen(mut self, value: f32) -> Self {
            self.nitrogen_ = Some(value);
            self
        }
        fn plasma(mut self, value: f32) -> Self {
            self.plasma_ = Some(value);
            self
        }
        fn n2o(mut self, value: f32) -> Self {
            self.n2o_ = Some(value);
            self
        }
        fn agent_b(mut self, value: f32) -> Self {
            self.agent_b_ = Some(value);
            self
        }
        fn hydrogen(mut self, value: f32) -> Self {
            self.hydrogen_ = Some(value);
            self
        }
        fn water_vapor(mut self, value: f32) -> Self {
            self.water_vapor_ = Some(value);
            self
        }
        fn thermal_energy(mut self, value: f32) -> Self {
            self.thermal_energy_ = Some(value);
            self
        }
        fn temperature(mut self, value: f32) -> Self {
            self.temperature_ = Some(value);
            self
        }
    }

    // The empty comments from here on out are to force rustfmt to preserve
    // line breaks, rather than compressing things into a single line.
    // This is especially important for the pattern, which should visually
    // look like a grid.
    //
    // rustfmt provides a #[rustfmt::skip] directive that we could use,
    // unfortunately, the compiler won't let it be applied in the middle of
    // the code right now. It formats right, it just won't compile.

    // TODO

    /// The tick as it was before the cuts: every phase on every level, every tick.
    fn tick_z_level_uncut(
        buffers: &Buffers,
        prev_atmos_lock: &RwLock<ZLevel>,
        next_atmos_lock: &RwLock<ZLevel>,
        z: i32,
        new_interesting_tiles: &Bag<InterestingTile>,
        settings: &AirSettings,
    ) -> ByondResult<()> {
        let environments = buffers
            .environments
            .read()
            .unwrap()
            .clone()
            .into_boxed_slice();
        let prev = prev_atmos_lock.read().unwrap();
        let mut next = next_atmos_lock.write().unwrap();
        next.copy_from(&prev);
        if !prev.is_frozen() {
            simulate::find_walls(&mut next);
            flux::flow(&prev, &mut next, settings)?;
            simulate::post_process(
                &prev,
                &mut next,
                &environments,
                new_interesting_tiles,
                z,
                settings.reaction_scale,
                settings.model,
            )?;
            next.active_pressure_chunks.clear();
        }
        Ok(())
    }

    /// What one tick reported as interesting, sorted by place: (x, y, z), reasons, wind_x, wind_y,
    /// and the tile.
    type Report = Vec<((i16, i16, i16), u16, u32, u32, Tile)>;

    /// Ticks every level once, the cut way or the uncut way, and flips the buffers.
    fn tick_levels(buffers: &Buffers, cut: bool, settings: &AirSettings) -> Report {
        let interesting: Bag<InterestingTile> = Bag::default();
        {
            let prev = buffers.get_active().read().unwrap();
            let next = buffers.get_inactive().read().unwrap();
            for z in 0..prev.0.len() {
                let tick_one = if cut {
                    tick_z_level
                } else {
                    tick_z_level_uncut
                };
                tick_one(
                    buffers,
                    &prev.0[z],
                    &next.0[z],
                    z as i32,
                    &interesting,
                    settings,
                )
                .unwrap();
            }
        }
        buffers.flip();
        let mut report: Report = interesting
            .into_iter()
            .map(|t| {
                (
                    t.coords.into(),
                    t.reasons.bits(),
                    t.wind_x.to_bits(),
                    t.wind_y.to_bits(),
                    t.tile,
                )
            })
            .collect();
        report.sort_by_key(|r| r.0);
        report
    }

    /// The first field where two tiles differ, if any. Floats must match bit for bit.
    fn tile_diff(a: &Tile, b: &Tile) -> Option<&'static str> {
        let same = |x: f32, y: f32| x.to_bits() == y.to_bits();
        if a.airtight_directions != b.airtight_directions {
            return Some("airtight_directions");
        }
        for i in 0..GAS_COUNT {
            if !same(a.gases.values[i], b.gases.values[i]) {
                return Some("gases");
            }
        }
        if !same(a.gases.moles(), b.gases.moles()) {
            return Some("moles");
        }
        if !same(a.gases.heat_capacity(), b.gases.heat_capacity()) {
            return Some("heat_capacity");
        }
        if !same(a.thermal_energy, b.thermal_energy) {
            return Some("thermal_energy");
        }
        if a.mode != b.mode {
            return Some("mode");
        }
        let (sa, sb) = (a.superconductivity, b.superconductivity);
        if !same(sa.north, sb.north)
            || !same(sa.east, sb.east)
            || !same(sa.south, sb.south)
            || !same(sa.west, sb.west)
        {
            return Some("superconductivity");
        }
        if !same(a.innate_heat_capacity, b.innate_heat_capacity) {
            return Some("innate_heat_capacity");
        }
        if !same(a.hotspot_temperature, b.hotspot_temperature)
            || !same(a.hotspot_volume, b.hotspot_volume)
        {
            return Some("hotspot");
        }
        if !same(a.wind[0], b.wind[0]) || !same(a.wind[1], b.wind[1]) {
            return Some("wind");
        }
        if a.wall != b.wall {
            return Some("wall");
        }
        if !same(a.fuel_burnt, b.fuel_burnt) {
            return Some("fuel_burnt");
        }
        if a.updates != b.updates {
            return Some("updates");
        }
        if a.condensation_record_wait != b.condensation_record_wait {
            return Some("condensation_record_wait");
        }
        if !same(a.radiation_energy, b.radiation_energy)
            || !same(a.hallucination_strength, b.hallucination_strength)
            || !same(a.nuclear_particles, b.nuclear_particles)
        {
            return Some("radiation, hallucination or nuclear particles");
        }
        let (wa, wb) = (summarize_watched_tile(a), summarize_watched_tile(b));
        if !same(wa.0, wb.0) || wa.1 != wb.1 {
            return Some("watched tile summary");
        }
        None
    }

    /// Both buffers of every level match tile for tile, and so does what the tick reported.
    fn assert_same(
        cut: &Buffers,
        uncut: &Buffers,
        cut_report: &Report,
        uncut_report: &Report,
        when: &str,
    ) {
        for (name, a, b) in [
            ("active", cut.get_active(), uncut.get_active()),
            ("inactive", cut.get_inactive(), uncut.get_inactive()),
        ] {
            let a = a.read().unwrap();
            let b = b.read().unwrap();
            assert_eq!(a.0.len(), b.0.len(), "{when}: level count");
            for z in 0..a.0.len() {
                let la = a.0[z].read().unwrap();
                let lb = b.0[z].read().unwrap();
                assert_eq!(la.is_frozen(), lb.is_frozen(), "{when}: {name} z{z} frozen");
                assert_eq!(
                    la.active_pressure_chunks, lb.active_pressure_chunks,
                    "{when}: {name} z{z} active_pressure_chunks"
                );
                for index in 0..MAP_SIZE * MAP_SIZE {
                    if let Some(field) = tile_diff(la.get_tile(index), lb.get_tile(index)) {
                        panic!(
                            "{when}: {name} z{z} ({}, {}) differs in {field}",
                            index / MAP_SIZE,
                            index % MAP_SIZE
                        );
                    }
                }
            }
        }
        assert_eq!(
            cut_report.len(),
            uncut_report.len(),
            "{when}: interesting tile count"
        );
        for (a, b) in cut_report.iter().zip(uncut_report) {
            assert_eq!(
                (a.0, a.1, a.2, a.3),
                (b.0, b.1, b.2, b.3),
                "{when}: interesting tile"
            );
            assert_eq!(
                tile_diff(&a.4, &b.4),
                None,
                "{when}: interesting tile at {:?}",
                a.0
            );
        }
    }

    /// Sets a tile through the API's write path; gases are (index, moles).
    fn set_tile(
        buffers: &Buffers,
        (x, y, z): (i32, i32, i32),
        airtight: Option<[f32; 4]>,
        mode: Option<f32>,
        environment: Option<f32>,
        gases: &[(usize, f32)],
        temperature: Option<f32>,
    ) {
        let mut g = [None; GAS_COUNT];
        for &(i, v) in gases {
            g[i] = Some(v);
        }
        let a = airtight.map_or([None; 4], |a| a.map(Some));
        internal_set_tile(
            buffers,
            x,
            y,
            z,
            a[0],
            a[1],
            a[2],
            a[3],
            mode,
            environment,
            g[0],
            g[1],
            g[2],
            g[3],
            g[4],
            g[5],
            g[6],
            g[7],
            g[8],
            g[9],
            g[10],
            g[11],
            g[12],
            g[13],
            g[14],
            g[15],
            g[16],
            g[17],
            g[18],
            g[19],
            g[20],
            temperature,
            None,
            None,
            None,
            None,
        )
        .unwrap();
    }

    const OPEN: [f32; 4] = [0.0; 4];
    const SOLID: [f32; 4] = [1.0; 4];
    const SPACE: f32 = 0.0;
    const SEALED: f32 = 1.0;
    const EXPOSED: f32 = 2.0;

    /// A walled 10x10 room of air with a fire in it at (20..30, 20..30), and one tile exposed to
    /// environment 0.
    fn build_station(buffers: &Buffers, z: i32) {
        for x in 19..=30 {
            for y in 19..=30 {
                if x == 19 || x == 30 || y == 19 || y == 30 {
                    set_tile(
                        buffers,
                        (x, y, z),
                        Some(SOLID),
                        Some(SEALED),
                        None,
                        &[],
                        None,
                    );
                } else {
                    let air = [(GAS_O2, 21.83), (GAS_N2, 82.12)];
                    let open = Some(OPEN);
                    set_tile(
                        buffers,
                        (x, y, z),
                        open,
                        Some(SEALED),
                        None,
                        &air,
                        Some(T20C),
                    );
                }
            }
        }
        let fuel = [(GAS_O2, 40.0), (GAS_PLASMA, 20.0)];
        set_tile(buffers, (22, 22, z), None, None, None, &fuel, Some(1000.0));
        let open = Some(OPEN);
        set_tile(
            buffers,
            (40, 40, z),
            open,
            Some(EXPOSED),
            Some(0.0),
            &[],
            None,
        );
    }

    fn new_model() -> Buffers {
        let buffers = Buffers::new();
        let mut environment = Tile::new();
        environment.gases.set_n2(100.0);
        environment.thermal_energy = T20C * environment.heat_capacity();
        buffers.create_environment(environment);
        buffers.init_to(2);
        build_station(&buffers, 0);
        build_quiet_room(&buffers, 0);
        buffers
    }

    /// A walled room of still nitrogen that neither cools nor heats, at (100..=140, 100..=140):
    /// once settled, `post_process` skips its chunks.
    fn build_quiet_room(buffers: &Buffers, z: i32) {
        const NO_DECAY: f32 = 3.0;
        for x in 99..=141 {
            for y in 99..=141 {
                if x == 99 || x == 141 || y == 99 || y == 141 {
                    set_tile(
                        buffers,
                        (x, y, z),
                        Some(SOLID),
                        Some(SEALED),
                        None,
                        &[],
                        None,
                    );
                } else {
                    let n2 = [(GAS_N2, 100.0)];
                    let at = (x, y, z);
                    set_tile(
                        buffers,
                        at,
                        Some(OPEN),
                        Some(NO_DECAY),
                        None,
                        &n2,
                        Some(270.0),
                    );
                }
            }
        }
    }

    /// Writes to one model before tick `t`, the same for the cut and the uncut one.
    fn write_before_tick(buffers: &Buffers, t: usize) {
        // A gas change on the station every tick keeps its walls.
        let n2 = [(GAS_N2, 82.12 + t as f32)];
        set_tile(buffers, (25, 25, 0), None, None, None, &n2, None);
        match t {
            // Writes to the idle all-space level 2.
            5 => set_tile(
                buffers,
                (50, 50, 2),
                None,
                None,
                None,
                &[(GAS_O2, 50.0)],
                None,
            ),
            8 => {
                let north_east = Some([1.0, 1.0, 0.0, 0.0]);
                set_tile(buffers, (60, 60, 2), north_east, None, None, &[], None)
            }
            14 => {
                let r = Some(0.1);
                internal_reduce_superconductivity(buffers, 70, 70, 2, r, r, r, r).unwrap()
            }
            15 => internal_reset_superconductivity(buffers, 70, 70, 2).unwrap(),
            16 => internal_create_hotspot(buffers, 80, 80, 2, 1000.0, 0.5).unwrap(),
            18 => {
                let air = [(GAS_O2, 50.0)];
                let at = (100, 100, 2);
                set_tile(buffers, at, None, Some(SEALED), None, &air, Some(T20C))
            }
            26 => set_tile(buffers, (100, 100, 2), None, Some(SPACE), None, &[], None),
            30 => internal_set_zlevel_frozen(buffers, 2, true).unwrap(),
            33 => internal_set_zlevel_frozen(buffers, 2, false).unwrap(),
            // Any other writer, straight to the tile.
            37 => {
                let active = buffers.get_active().read().unwrap();
                let mut level = active.0[2].write().unwrap();
                let index = ZLevel::maybe_get_index(90, 90).unwrap();
                level.get_tile_mut(index).airtight_directions = AirtightDirections::WEST;
            }
            // Open and close a hole in the station's east wall.
            12 => set_tile(
                buffers,
                (30, 24, 0),
                Some(OPEN),
                Some(SPACE),
                None,
                &[],
                None,
            ),
            24 => {
                let at = (30, 24, 0);
                set_tile(buffers, at, Some(SOLID), Some(SEALED), None, &[], None)
            }
            // A new all-space level.
            20 => buffers.init_to(3),
            // Start over.
            44 => {
                buffers.clear_and_free_z_levels();
                buffers.init_to(1);
                build_station(buffers, 0);
                build_quiet_room(buffers, 0);
            }
            _ => {}
        }
    }

    /// With the cuts (idle all-space levels skipped, walls reused), every tile of both buffers of
    /// every level and every interesting tile match the uncut tick on every tick, through writes
    /// to an idle level, airtight changes, a new level, freezing and a reset. Under both air models.
    #[test]
    fn cut_ticks_match_uncut_ticks() {
        cut_ticks_match_uncut_ticks_with(&AirSettings::legacy());
        cut_ticks_match_uncut_ticks_with(&AirSettings::flux(AirScales::FASTEST_BREACH));
    }

    fn cut_ticks_match_uncut_ticks_with(settings: &AirSettings) {
        simulate::flow_order::FIXED.set(true);
        let cut = new_model();
        let uncut = new_model();
        let mut skipped = [0usize; 4];
        let mut walls_reused = 0;
        let mut quiet_room_skipped = 0;
        for t in 0..56 {
            write_before_tick(&cut, t);
            write_before_tick(&uncut, t);
            {
                let prev = cut.get_active().read().unwrap();
                let next = cut.get_inactive().read().unwrap();
                for z in 0..prev.0.len() {
                    let p = prev.0[z].read().unwrap();
                    if p.is_settled() && next.0[z].read().unwrap().is_settled() {
                        skipped[z] += 1;
                    }
                    if z == 0 && p.walls_valid() {
                        walls_reused += 1;
                    }
                }
            }
            let cut_report = tick_levels(&cut, true, settings);
            let uncut_report = tick_levels(&uncut, false, settings);
            let when = format!("{:?} tick {t}", settings.model);
            assert_same(&cut, &uncut, &cut_report, &uncut_report, &when);
            {
                let active = cut.get_active().read().unwrap();
                let station = active.0[0].read().unwrap();
                if station
                    .skipped_chunks
                    .contains(ChunkSet::chunk_of(120 * MAP_SIZE + 120))
                {
                    quiet_room_skipped += 1;
                }
            }
            if t < 12 {
                assert!(!uncut_report.is_empty(), "{when}: the fire is not reported");
            }
        }
        // The cuts did happen: idle space levels were skipped, the station never was, and its
        // walls were reused through the gas writes.
        assert_eq!(skipped[0], 0, "station skipped");
        assert!(
            skipped[1] >= 45,
            "idle level 1 skipped {} times",
            skipped[1]
        );
        assert!(
            skipped[2] >= 12,
            "written level 2 skipped {} times",
            skipped[2]
        );
        assert!(skipped[3] >= 15, "new level 3 skipped {} times", skipped[3]);
        assert!(
            walls_reused >= 45,
            "station walls reused {walls_reused} times"
        );
        // The quiet room's middle chunk was skipped on most ticks, under the flux model only:
        // the legacy model marks every chunk as flowed.
        if settings.model == AirModel::Flux {
            assert!(
                quiet_room_skipped >= 30,
                "quiet room skipped {quiet_room_skipped} times"
            );
        } else {
            assert_eq!(quiet_room_skipped, 0);
        }
    }

    /// What the next tick on level `z` copies: the chunks, or None for the whole level.
    fn copy_plan(buffers: &Buffers, z: usize) -> Option<ChunkSet> {
        let prev = buffers.get_active().read().unwrap();
        let next = buffers.get_inactive().read().unwrap();
        let prev_level = prev.0[z].read().unwrap();
        let next_level = next.0[z].read().unwrap();
        let plan = next_level.chunks_to_copy_from(&prev_level);
        plan
    }

    /// Whether the next tick skips level `z` as settled.
    fn skips(buffers: &Buffers, z: usize) -> bool {
        let prev = buffers.get_active().read().unwrap();
        let next = buffers.get_inactive().read().unwrap();
        let skip = prev.0[z].read().unwrap().is_settled() && next.0[z].read().unwrap().is_settled();
        skip
    }

    fn tile_at(buffers: &Buffers, active: bool, (x, y, z): (i32, i32, i32)) -> Tile {
        let model = if active {
            buffers.get_active()
        } else {
            buffers.get_inactive()
        };
        let model = model.read().unwrap();
        let level = model.0[z as usize].read().unwrap();
        let tile = level
            .get_tile(ZLevel::maybe_get_index(x, y).unwrap())
            .clone();
        tile
    }

    /// Ticks the chunk-copy model and the full-copy model once and checks they match.
    fn tick_both(cut: &Buffers, uncut: &Buffers, settings: &AirSettings, when: &str) {
        let cut_report = tick_levels(cut, true, settings);
        let uncut_report = tick_levels(uncut, false, settings);
        assert_same(cut, uncut, &cut_report, &uncut_report, when);
    }

    /// Station on z0 (from `new_model`), all space on z1, a frozen station on z2 and a station
    /// on z3 that is breached later.
    fn four_level_model() -> Buffers {
        let buffers = new_model();
        buffers.init_to(3);
        build_station(&buffers, 2);
        internal_set_zlevel_frozen(&buffers, 2, true).unwrap();
        build_station(&buffers, 3);
        buffers
    }

    fn four_level_writes(buffers: &Buffers, t: usize) {
        let n2 = [(GAS_N2, 82.12 + t as f32)];
        set_tile(buffers, (25, 25, 0), None, None, None, &n2, None);
        if t % 7 == 3 {
            // Writes to the frozen station.
            let plasma = [(GAS_PLASMA, t as f32)];
            set_tile(buffers, (24, 24, 2), None, None, None, &plasma, Some(500.0));
        }
        match t {
            // Breach the east wall at x = 30 and the north wall at y = 30; the air vents out
            // across the chunk edge at 32.
            10 => set_tile(
                buffers,
                (30, 25, 3),
                Some(OPEN),
                Some(SPACE),
                None,
                &[],
                None,
            ),
            12 => set_tile(
                buffers,
                (25, 30, 3),
                Some(OPEN),
                Some(SPACE),
                None,
                &[],
                None,
            ),
            14 => internal_create_hotspot(buffers, 27, 27, 3, 2000.0, 1.0).unwrap(),
            40 => internal_set_zlevel_frozen(buffers, 2, false).unwrap(),
            50 => set_tile(
                buffers,
                (30, 25, 3),
                Some(SOLID),
                Some(SEALED),
                None,
                &[],
                None,
            ),
            _ => {}
        }
    }

    /// The chunk copy gives what the full copy gives, bit for bit, on every tile of both
    /// buffers and every interesting tile, over 64 ticks with BYOND writes before each: a station
    /// with a fire, an idle all-space level, a station frozen and written to until tick 40, and a
    /// station breached to space with a hotspot. Under both air models.
    #[test]
    fn chunk_copy_matches_full_copy() {
        chunk_copy_matches_full_copy_with(&AirSettings::legacy());
        chunk_copy_matches_full_copy_with(&AirSettings::flux(AirScales::FASTEST_BREACH));
    }

    fn chunk_copy_matches_full_copy_with(settings: &AirSettings) {
        simulate::flow_order::FIXED.set(true);
        let cut = four_level_model();
        let uncut = four_level_model();
        let mut partial = [0usize; 4];
        let mut largest = [0usize; 4];
        for t in 0..64 {
            four_level_writes(&cut, t);
            four_level_writes(&uncut, t);
            for (z, count) in partial.iter_mut().enumerate() {
                if let Some(chunks) = copy_plan(&cut, z) {
                    if !skips(&cut, z) {
                        *count += 1;
                        largest[z] = largest[z].max(chunks.len());
                    }
                }
            }
            tick_both(
                &cut,
                &uncut,
                settings,
                &format!("{:?} tick {t}", settings.model),
            );
        }
        // Every level but the skipped all-space one copied chunks on all ticks after its first
        // two, and the copies were partial.
        for z in [0, 2, 3] {
            assert_eq!(partial[z], 62, "z{z} partial copies");
            assert!(largest[z] < 64, "z{z} copied up to {} chunks", largest[z]);
        }
    }

    /// Each writer between ticks reaches the next tick. BYOND's writers keep the copy
    /// partial; the raw mutable accessors make the next tick copy the whole level.
    #[test]
    fn writes_between_ticks_reach_the_chunk_copy() {
        let settings = AirSettings::flux(AirScales::FASTEST_BREACH);
        let o2 = [(GAS_O2, 10.0)];
        type Writer = Box<dyn Fn(&Buffers)>;
        let writers: Vec<(&str, Option<(i32, i32, i32)>, bool, Writer)> = vec![
            (
                "set_tile gas on space",
                Some((200, 200, 0)),
                true,
                Box::new(move |b| set_tile(b, (200, 200, 0), None, None, None, &o2, None)),
            ),
            (
                "set_tile sealed air",
                Some((200, 201, 0)),
                true,
                Box::new(move |b| {
                    let at = (200, 201, 0);
                    set_tile(b, at, Some(OPEN), Some(SEALED), None, &o2, Some(T20C))
                }),
            ),
            (
                "set_tile airtight",
                Some((25, 26, 0)),
                true,
                Box::new(|b| set_tile(b, (25, 26, 0), Some(SOLID), None, None, &[], None)),
            ),
            (
                "set_zlevel_frozen",
                None,
                true,
                Box::new(|b| internal_set_zlevel_frozen(b, 0, true).unwrap()),
            ),
            (
                "create_hotspot",
                Some((200, 202, 0)),
                true,
                Box::new(|b| internal_create_hotspot(b, 200, 202, 0, 1000.0, 0.5).unwrap()),
            ),
            (
                "reduce_superconductivity",
                Some((200, 203, 0)),
                true,
                Box::new(|b| {
                    let r = Some(0.1);
                    internal_reduce_superconductivity(b, 200, 203, 0, r, r, r, r).unwrap()
                }),
            ),
            (
                "reset_superconductivity",
                Some((210, 210, 0)),
                true,
                Box::new(|b| internal_reset_superconductivity(b, 210, 210, 0).unwrap()),
            ),
            (
                "set_tile_vertical",
                Some((200, 204, 0)),
                true,
                Box::new(|b| {
                    internal_set_tile_vertical(b, 200, 204, 0, Some(1.0), Some(1.0)).unwrap()
                }),
            ),
            (
                "get_tile_mut",
                Some((200, 205, 0)),
                false,
                Box::new(|b| {
                    let active = b.get_active().read().unwrap();
                    let mut level = active.0[0].write().unwrap();
                    let index = ZLevel::maybe_get_index(200, 205).unwrap();
                    level.get_tile_mut(index).gases.set_o2(10.0);
                }),
            ),
            (
                "get_pair_mut",
                Some((200, 206, 0)),
                false,
                Box::new(|b| {
                    let active = b.get_active().read().unwrap();
                    let mut level = active.0[0].write().unwrap();
                    let i = ZLevel::maybe_get_index(200, 206).unwrap();
                    let j = ZLevel::maybe_get_index(201, 206).unwrap();
                    let (a, c) = level.get_pair_mut(i, j);
                    a.thermal_energy = 5.0;
                    c.thermal_energy = 5.0;
                }),
            ),
            (
                "write_tile on the inactive buffer",
                None,
                true,
                Box::new(|b| {
                    let inactive = b.get_inactive().read().unwrap();
                    let mut level = inactive.0[0].write().unwrap();
                    let index = ZLevel::maybe_get_index(200, 207).unwrap();
                    level.write_tile(index).gases.set_o2(10.0);
                }),
            ),
        ];
        simulate::flow_order::FIXED.set(true);
        for (name, at, stays_partial, write) in &writers {
            let setup = || {
                let buffers = new_model();
                let r = Some(0.1);
                internal_reduce_superconductivity(&buffers, 210, 210, 0, r, r, r, r).unwrap();
                buffers
            };
            let (cut, uncut) = (setup(), setup());
            for t in 0..3 {
                tick_both(&cut, &uncut, &settings, &format!("{name}: warm-up {t}"));
            }
            write(&cut);
            write(&uncut);
            if let Some(at) = at {
                let (written, other) = (tile_at(&cut, true, *at), tile_at(&cut, false, *at));
                assert!(
                    tile_diff(&written, &other).is_some(),
                    "{name}: wrote nothing"
                );
            }
            assert_eq!(
                copy_plan(&cut, 0).is_some(),
                *stays_partial,
                "{name}: partial copy"
            );
            for t in 0..4 {
                tick_both(&cut, &uncut, &settings, &format!("{name}: tick {t}"));
            }
        }
    }

    /// Writes and the air they let loose at chunk edges (x or y = 15, 16, 239, 240, 254),
    /// including tiles such as (16, 15) and (240, 239) whose row a width of 256 would get wrong.
    #[test]
    fn chunk_edges_reach_the_chunk_copy() {
        simulate::flow_order::FIXED.set(true);
        for settings in [
            AirSettings::legacy(),
            AirSettings::flux(AirScales::FASTEST_BREACH),
        ] {
            let (cut, uncut) = (new_model(), new_model());
            for t in 0..3 {
                tick_both(&cut, &uncut, &settings, &format!("warm-up {t}"));
            }
            let edges = [15, 16, 239, 240, 254];
            for x in edges {
                for y in edges {
                    for b in [&cut, &uncut] {
                        let air = [(GAS_O2, 50.0 + x as f32), (GAS_N2, y as f32)];
                        let at = (x, y, 1);
                        set_tile(b, at, Some(OPEN), Some(SEALED), None, &air, Some(T20C));
                    }
                }
            }
            assert!(copy_plan(&cut, 1).is_some(), "partial copy");
            for t in 0..8 {
                let when = format!("{:?} edge tick {t}", settings.model);
                tick_both(&cut, &uncut, &settings, &when);
            }
        }
    }

    /// A write is copied, and then it and the changes it caused leave the copy set once the air
    /// is still again.
    #[test]
    fn copy_set_forgets_old_writes() {
        simulate::flow_order::FIXED.set(true);
        let settings = AirSettings::flux(AirScales::FASTEST_BREACH);
        let buffers = new_model();
        for _ in 0..4 {
            tick_levels(&buffers, true, &settings);
        }
        let chunk = ChunkSet::chunk_of(ZLevel::maybe_get_index(200, 200).unwrap());
        let o2 = [(GAS_O2, 10.0)];
        set_tile(&buffers, (200, 200, 0), None, None, None, &o2, None);
        assert!(copy_plan(&buffers, 0).unwrap().contains(chunk), "write");
        tick_levels(&buffers, true, &settings);
        // Space lost the gas: the tick changed the chunk, and the other buffer still has the
        // written tile.
        assert!(copy_plan(&buffers, 0).unwrap().contains(chunk), "change");
        tick_levels(&buffers, true, &settings);
        assert!(
            !copy_plan(&buffers, 0).unwrap().contains(chunk),
            "write kept"
        );
        tick_levels(&buffers, true, &settings);
        assert!(
            !copy_plan(&buffers, 0).unwrap().contains(chunk),
            "change kept"
        );
    }

    fn condensation_record(x: i16, condensed_moles: f32, reasons: ReasonFlags) -> InterestingTile {
        InterestingTile {
            tile: Tile::new(),
            coords: ByondXYZ::new(x, 7, 1),
            reasons,
            wind_x: 3.0,
            wind_y: 0.0,
            condensed_moles,
        }
    }

    /// Condensed moles that DM has not taken join the new record of their tile, or get one of their
    /// own that gives no other reason; moles it took do not come back.
    #[test]
    fn untaken_condensation_is_carried_over() {
        let wet = ReasonFlags::CONDENSATION;
        let mut old = vec![
            condensation_record(1, 0.5, wet),
            condensation_record(2, 0.25, wet | ReasonFlags::DISPLAY),
            condensation_record(3, 0.0, wet),
        ];
        let untaken = take_condensation(&mut old);
        assert!(old.iter().all(|record| record.condensed_moles == 0.0));
        let mut new = vec![
            condensation_record(1, 2.0, wet),
            condensation_record(3, 0.0, ReasonFlags::WIND),
        ];
        add_condensation(&mut new, untaken);
        let got: Vec<_> = new
            .iter()
            .map(|r| (r.coords.x(), r.condensed_moles, r.reasons, r.wind_x))
            .collect();
        assert_eq!(
            got,
            [
                (1, 2.5, wet, 3.0),
                (3, 0.0, ReasonFlags::WIND, 3.0),
                (2, 0.25, wet, 0.0)
            ]
        );
    }

    /// Whole ticks that DM reads nothing between: the list holds every mole that left the air. Its
    /// tile is one no other test uses, as they may tick the same list at the same time.
    #[test]
    fn ticks_keep_what_nobody_took() {
        let buffers = Buffers::new();
        buffers.init_to(0);
        let (x, y) = (233, 211);
        let index = ZLevel::maybe_get_index(x, y).unwrap();
        let feed = || {
            let active = buffers.get_active().read().unwrap();
            let mut level = active.0[0].write().unwrap();
            let mut tile = level.write_tile(index);
            tile.mode = AtmosMode::NoDecay;
            tile.airtight_directions = AirtightDirections::NORTH
                | AirtightDirections::EAST
                | AirtightDirections::SOUTH
                | AirtightDirections::WEST;
            tile.gases.set_n2(104.0);
            tile.gases.set_water_vapor(10.0);
            tile.thermal_energy = T20C * tile.heat_capacity();
        };
        let mut condensed = 0.0;
        for n in 0..12 {
            if n == 0 || n == 5 {
                feed();
            }
            let vapor = |buffers: &Buffers| {
                let active = buffers.get_active().read().unwrap();
                let level = active.0[0].read().unwrap();
                let vapor = level.get_tile(index).gases.water_vapor();
                vapor
            };
            let before = vapor(&buffers);
            tick_with_links(&buffers, 0.25, &[]).unwrap();
            condensed += before - vapor(&buffers);
        }
        let listed: f32 = INTERESTING_TILES
            .lock()
            .unwrap()
            .iter()
            .filter(|t| t.coords.x() == x as i16 + 1 && t.coords.y() == y as i16 + 1)
            .map(|t| t.condensed_moles)
            .sum();
        assert!(condensed > 5.0, "{condensed}");
        assert!((listed - condensed).abs() < 1e-4, "{listed} of {condensed}");
    }

    /// A tick that fails part way leaves its level unknown, so the next tick copies it whole:
    /// here the failed tick moved the station's air after two frozen ticks that changed nothing.
    #[test]
    fn failed_tick_copies_whole() {
        simulate::flow_order::FIXED.set(true);
        let settings = AirSettings::flux(AirScales::FASTEST_BREACH);
        let buffers = new_model();
        for _ in 0..3 {
            tick_levels(&buffers, true, &settings);
        }
        internal_set_zlevel_frozen(&buffers, 0, true).unwrap();
        for _ in 0..3 {
            tick_levels(&buffers, true, &settings);
        }
        internal_set_zlevel_frozen(&buffers, 0, false).unwrap();
        let index = ZLevel::maybe_get_index(200, 200).unwrap();
        let set_mode = |mode: AtmosMode| {
            let active = buffers.get_active().read().unwrap();
            let mut level = active.0[0].write().unwrap();
            level.write_tile(index).mode = mode;
        };
        // An environment that does not exist fails the tick in post_process, after flow.
        set_mode(AtmosMode::ExposedTo { environment_id: 5 });
        {
            let prev = buffers.get_active().read().unwrap();
            let next = buffers.get_inactive().read().unwrap();
            let interesting: Bag<InterestingTile> = Bag::default();
            let result = tick_z_level(&buffers, &prev.0[0], &next.0[0], 0, &interesting, &settings);
            assert!(result.is_err(), "the tick did not fail");
        }
        set_mode(AtmosMode::Space);
        assert!(
            copy_plan(&buffers, 0).is_none(),
            "partial copy after a failed tick"
        );
        tick_levels(&buffers, true, &settings);
    }

    /// A new level, and every level after a reset, is copied whole until a tick has computed both
    /// of its buffers.
    #[test]
    fn new_levels_copy_whole() {
        let settings = AirSettings::flux(AirScales::FASTEST_BREACH);
        let buffers = new_model();
        for round in 0..2 {
            assert!(
                copy_plan(&buffers, 0).is_none(),
                "round {round}: first tick"
            );
            tick_levels(&buffers, true, &settings);
            assert!(
                copy_plan(&buffers, 0).is_none(),
                "round {round}: second tick"
            );
            tick_levels(&buffers, true, &settings);
            assert!(
                copy_plan(&buffers, 0).is_some(),
                "round {round}: third tick"
            );
            buffers.clear_and_free_z_levels();
            buffers.init_to(0);
            build_station(&buffers, 0);
        }
    }

    /// A level whose tick finished while another level's failed (so `tick()` skipped the flip)
    /// is copied whole when the tick is run again: a write at x = 15 lets gas into the quiet
    /// sealed tile at x = 16, in the next chunk, which no record of the next tick names.
    #[test]
    fn failed_sibling_level_copies_whole() {
        simulate::flow_order::FIXED.set(true);
        for settings in [
            AirSettings::legacy(),
            AirSettings::flux(AirScales::FASTEST_BREACH),
        ] {
            let (cut, uncut) = (new_model(), new_model());
            for b in [&cut, &uncut] {
                for x in 14..=17 {
                    set_tile(
                        b,
                        (x, 100, 0),
                        Some(OPEN),
                        Some(SEALED),
                        None,
                        &[],
                        Some(T20C),
                    );
                }
            }
            for t in 0..5 {
                tick_both(&cut, &uncut, &settings, &format!("warm-up {t}"));
            }
            let set_mode = |b: &Buffers, mode: AtmosMode| {
                let active = b.get_active().read().unwrap();
                let mut level = active.0[1].write().unwrap();
                let index = ZLevel::maybe_get_index(200, 200).unwrap();
                level.write_tile(index).mode = mode;
            };
            for b in [&cut, &uncut] {
                set_tile(
                    b,
                    (15, 100, 0),
                    None,
                    None,
                    None,
                    &[(GAS_N2, 1000.0)],
                    Some(T20C),
                );
                set_mode(b, AtmosMode::ExposedTo { environment_id: 5 });
            }
            for (b, is_cut) in [(&cut, true), (&uncut, false)] {
                let prev = b.get_active().read().unwrap();
                let next = b.get_inactive().read().unwrap();
                let interesting: Bag<InterestingTile> = Bag::default();
                let one = if is_cut {
                    tick_z_level
                } else {
                    tick_z_level_uncut
                };
                one(b, &prev.0[0], &next.0[0], 0, &interesting, &settings).unwrap();
                assert!(one(b, &prev.0[1], &next.0[1], 1, &interesting, &settings).is_err());
            }
            for b in [&cut, &uncut] {
                set_mode(b, AtmosMode::Space);
            }
            for t in 0..3 {
                tick_both(
                    &cut,
                    &uncut,
                    &settings,
                    &format!("{:?} retry {t}", settings.model),
                );
            }
        }
    }
}
