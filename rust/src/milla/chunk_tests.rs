//! The level stores against a level pinned to the dense store:
//! the same writes and ticks must leave every tile, flag and interesting tile bit for bit the
//! same, in either store and across a switch between them.
use crate::milla::api::LoadColumns;
use crate::milla::constants::*;
use crate::milla::flux::{AirScales, AirSettings};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::tick;
use scc::Bag;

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
    tile.superconductivity = Superconductivity {
        north: 0.0,
        east: 0.0,
        south: 0.0,
        west: 0.0,
    };
    tile.innate_heat_capacity = 10000.0;
    tile
}

/// Space as BYOND writes it: not `Tile::new()`, so the first write changes every tile.
fn dm_space() -> Tile {
    let mut tile = Tile::new();
    tile.superconductivity.north = 0.2;
    tile.superconductivity.south = 0.2;
    tile.innate_heat_capacity = 700000.0;
    tile.thermal_energy = 0.0;
    tile
}

fn fire() -> Tile {
    let mut tile = Tile::new();
    tile.mode = AtmosMode::Sealed;
    tile.gases.set_o2(60.0);
    tile.gases.set_plasma(40.0);
    tile.thermal_energy = 900.0 * tile.heat_capacity();
    tile.hotspot_temperature = 1200.0;
    tile.hotspot_volume = 0.5;
    tile
}

fn index(x: usize, y: usize) -> usize {
    x * MAP_SIZE + y
}

/// Field by field, so a field the store loses shows by name; floats by their bits.
fn tile_diff(a: &Tile, b: &Tile) -> Option<&'static str> {
    let same = |a: f32, b: f32| a.to_bits() == b.to_bits();
    let (sa, sb) = (a.superconductivity, b.superconductivity);
    let fields = [
        (
            "airtight_directions",
            a.airtight_directions == b.airtight_directions,
        ),
        ("mode", a.mode == b.mode),
        ("wall", a.wall == b.wall),
        (
            "gases",
            (0..GAS_COUNT).all(|i| same(a.gases.values[i], b.gases.values[i])),
        ),
        ("moles", same(a.gases.moles(), b.gases.moles())),
        (
            "heat capacity",
            same(a.gases.heat_capacity(), b.gases.heat_capacity()),
        ),
        ("thermal_energy", same(a.thermal_energy, b.thermal_energy)),
        (
            "wind",
            same(a.wind[0], b.wind[0]) && same(a.wind[1], b.wind[1]),
        ),
        (
            "superconductivity",
            same(sa.north, sb.north)
                && same(sa.east, sb.east)
                && same(sa.south, sb.south)
                && same(sa.west, sb.west),
        ),
        (
            "innate_heat_capacity",
            same(a.innate_heat_capacity, b.innate_heat_capacity),
        ),
        (
            "hotspot",
            same(a.hotspot_temperature, b.hotspot_temperature)
                && same(a.hotspot_volume, b.hotspot_volume),
        ),
        ("fuel_burnt", same(a.fuel_burnt, b.fuel_burnt)),
        ("updates", a.updates == b.updates),
        (
            "condensation_record_wait",
            a.condensation_record_wait == b.condensation_record_wait,
        ),
        ("radiation", same(a.radiation_energy, b.radiation_energy)),
        (
            "hallucination",
            same(a.hallucination_strength, b.hallucination_strength),
        ),
        ("nuclear", same(a.nuclear_particles, b.nuclear_particles)),
    ];
    fields.iter().find(|(_, ok)| !ok).map(|(name, _)| *name)
}

/// The interesting tiles of one tick, in a fixed order, as comparable bits.
fn interesting(bag: Bag<InterestingTile>) -> Vec<(i16, i16, u32, u32, u32, u32)> {
    let mut tiles: Vec<_> = bag
        .into_iter()
        .map(|t| {
            (
                t.coords.x(),
                t.coords.y(),
                t.reasons.bits() as u32,
                t.wind_x.to_bits(),
                t.wind_y.to_bits(),
                t.tile.thermal_energy.to_bits(),
            )
        })
        .collect();
    tiles.sort();
    tiles
}

/// A level that chooses its store and one pinned dense, fed the same writes and ticks.
struct Pair {
    sparse: Buffers,
    dense: Buffers,
    settings: AirSettings,
    ticks: usize,
}

impl Pair {
    fn new() -> Self {
        let pair = Pair {
            sparse: Buffers::new(),
            dense: Buffers::new(),
            settings: AirSettings::flux(AirScales::FASTEST_BREACH),
            ticks: 0,
        };
        pair.sparse.init_to(0);
        pair.dense.init_dense_to(0);
        pair
    }

    /// A write from BYOND to the active buffer of both stores.
    fn edit(&self, x: usize, y: usize, change: impl Fn(&mut Tile)) {
        for buffers in [&self.sparse, &self.dense] {
            let active = buffers.get_active().read().unwrap();
            let mut level = active.0[0].write().unwrap();
            change(&mut level.write_tile(index(x, y)));
        }
    }

    fn set(&self, x: usize, y: usize, tile: &Tile) {
        self.edit(x, y, |t| *t = tile.clone());
    }

    /// A walled room of `fill` with corners (x0, y0) and (x1, y1), walls included.
    fn room(&self, x0: usize, y0: usize, x1: usize, y1: usize, fill: &Tile) {
        let wall = wall();
        for x in x0..=x1 {
            for y in y0..=y1 {
                let edge = x == x0 || x == x1 || y == y0 || y == y1;
                self.set(x, y, if edge { &wall } else { fill });
            }
        }
    }

    fn tick(&mut self) {
        self.ticks += 1;
        let mut found = Vec::new();
        for buffers in [&self.sparse, &self.dense] {
            let bag: Bag<InterestingTile> = Bag::default();
            {
                let prev = buffers.get_active().read().unwrap();
                let next = buffers.get_inactive().read().unwrap();
                tick::tick_z_level(buffers, &prev.0[0], &next.0[0], 0, &bag, &self.settings)
                    .unwrap();
            }
            buffers.flip();
            found.push(interesting(bag));
        }
        assert_eq!(found[0], found[1], "interesting tiles, tick {}", self.ticks);
        self.check();
    }

    fn ticks(&mut self, n: usize) {
        for _ in 0..n {
            self.tick();
        }
    }

    /// Both buffers of both stores: every tile and the level flags.
    fn check(&self) {
        for (which, sparse, dense) in [
            ("active", self.sparse.get_active(), self.dense.get_active()),
            (
                "inactive",
                self.sparse.get_inactive(),
                self.dense.get_inactive(),
            ),
        ] {
            let (sparse, dense) = (sparse.read().unwrap(), dense.read().unwrap());
            let (a, b) = (sparse.0[0].read().unwrap(), dense.0[0].read().unwrap());
            assert_eq!(a.walls_valid(), b.walls_valid(), "{which} walls_valid");
            assert_eq!(a.is_settled(), b.is_settled(), "{which} settled");
            assert_eq!(a.is_frozen(), b.is_frozen(), "{which} frozen");
            for i in 0..MAP_SIZE * MAP_SIZE {
                if let Some(field) = tile_diff(a.get_tile(i), b.get_tile(i)) {
                    panic!(
                        "tick {}: {which} ({}, {}) differs in {field}",
                        self.ticks,
                        i / MAP_SIZE,
                        i % MAP_SIZE
                    );
                }
            }
        }
    }

    /// The stores of the choosing level's active and inactive buffers.
    fn kinds(&self) -> [StoreKind; 2] {
        [self.sparse.get_active(), self.sparse.get_inactive()]
            .map(|buffer| buffer.read().unwrap().0[0].read().unwrap().store_kind())
    }

    /// Chunks that own their tiles in the sparse store's two buffers.
    fn owned(&self) -> [usize; 2] {
        self.storage().map(|(owned, _)| owned)
    }

    /// Owned chunks and palette tiles of the sparse store's two buffers.
    fn storage(&self) -> [(usize, usize); 2] {
        [self.sparse.get_active(), self.sparse.get_inactive()]
            .map(|buffer| buffer.read().unwrap().0[0].read().unwrap().storage_counts())
    }
}

#[test]
fn sealed_room_matches_dense() {
    let mut pair = Pair::new();
    pair.room(20, 20, 40, 44, &air());
    let mut hot = air();
    hot.thermal_energy *= 3.0;
    pair.set(30, 30, &hot);
    pair.ticks(30);
}

/// A room across chunk borders (x 16 and 32, y 48) loses a wall to space; the air and wind cross
/// into uniform space chunks.
#[test]
fn breach_across_chunk_border_matches_dense() {
    let mut pair = Pair::new();
    pair.room(10, 40, 33, 60, &air());
    pair.ticks(5);
    pair.set(33, 50, &Tile::new());
    pair.set(20, 40, &dm_space());
    // Radiation on space is a per-buffer field that no tick clears; the second write lands in a
    // uniform chunk and changes nothing else.
    pair.edit(3, 50, |tile| tile.radiation_energy = 2.0);
    pair.edit(200, 200, |tile| tile.radiation_energy = 2.0);
    pair.ticks(40);
    assert!(pair.owned()[0] < CHUNKS / 4, "{:?}", pair.owned());
}

#[test]
fn fire_matches_dense() {
    let mut pair = Pair::new();
    pair.room(60, 60, 75, 75, &air());
    for (x, y) in [(64, 64), (65, 64), (64, 65)] {
        pair.set(x, y, &fire());
    }
    pair.edit(66, 66, |tile| tile.radiation_energy = 5.0);
    pair.ticks(30);
}

#[test]
fn wall_placed_and_removed_matches_dense() {
    let mut pair = Pair::new();
    pair.room(100, 100, 130, 110, &air());
    pair.ticks(5);
    for y in 101..110 {
        pair.set(115, y, &wall());
    }
    pair.set(105, 105, &Tile::new());
    pair.ticks(10);
    for y in 101..110 {
        pair.set(115, y, &air());
    }
    pair.ticks(10);
}

/// A level of BYOND's space, then a room at the map's far corner, where the edge tiles have walls
/// towards the edge.
#[test]
fn space_level_then_room_matches_dense() {
    let mut pair = Pair::new();
    for x in 0..MAP_SIZE {
        for y in 0..MAP_SIZE {
            pair.set(x, y, &dm_space());
        }
    }
    pair.ticks(4);
    // All space: no chunk owns its tiles, and a few palette tiles (one per edge class, and at most
    // 16 unused ones before they are dropped) are the whole level, a few KB per buffer.
    for (owned, palette) in pair.storage() {
        assert_eq!(owned, 0);
        assert!(palette <= 4 + 16, "{palette}");
    }
    pair.room(236, 236, 254, 254, &air());
    pair.room(120, 120, 140, 140, &air());
    pair.set(140, 130, &dm_space());
    pair.ticks(25);
}

/// A write that makes one tile differ gives the chunk its own tiles; once the tick makes them
/// equal again, the chunk goes back to one tile.
#[test]
fn chunk_collapses_when_tiles_are_equal_again() {
    let mut pair = Pair::new();
    let mut gassy = Tile::new();
    gassy.gases.set_o2(50.0);
    gassy.thermal_energy = 300.0 * gassy.heat_capacity();
    pair.set(5, 5, &gassy);
    assert_eq!(pair.owned(), [1, 0]);
    pair.tick();
    pair.tick();
    assert_eq!(pair.owned(), [0, 0]);
}

/// Reads of a uniform chunk, and a write that leaves its tile as it is, keep it uniform.
#[test]
fn reads_keep_uniform_chunks_uniform() {
    let mut level = ZLevel::new();
    let mut moles = 0.0;
    for i in 0..MAP_SIZE * MAP_SIZE {
        moles += level.get_tile(i).gases.moles();
    }
    for x in 0..MAP_SIZE {
        for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
            moles += level.row_run(x, chunk_y).get(0).gases.moles();
        }
    }
    let same = level.get_tile(index(7, 9)).clone();
    *level.write_tile(index(7, 9)) = same;
    level.write_tile(index(8, 9)).wind = [0.0, 0.0];
    assert_eq!(moles, 0.0);
    assert_eq!(level.storage_counts(), (0, 1));
}

/// A copy between two buffers whose palettes hold the same tiles at different indices: each
/// buffer's uniform chunks point into its own palette.
#[test]
fn copy_between_different_palettes() {
    let mut other_space = dm_space();
    other_space.superconductivity.east = 0.1;
    let fill = |level: &mut ZLevel, chunk_y: usize, tile: &Tile| {
        for x in 0..COPY_CHUNK_SIZE {
            for y in chunk_y * COPY_CHUNK_SIZE..(chunk_y + 1) * COPY_CHUNK_SIZE {
                *level.write_tile(index(x, y)) = tile.clone();
            }
        }
        level.collapse_chunk_column(chunk_y);
    };
    let (mut a, mut b) = (ZLevel::new(), ZLevel::new());
    fill(&mut a, 0, &dm_space());
    fill(&mut b, 1, &other_space);
    fill(&mut b, 0, &dm_space());
    fill(&mut a, 1, &other_space);
    assert_eq!(a.storage_counts().0 + b.storage_counts().0, 0);
    fill(&mut a, 2, &other_space);
    b.copy_from(&a);
    for i in 0..MAP_SIZE * MAP_SIZE {
        assert!(
            b.get_tile(i).same_copied_fields(a.get_tile(i)),
            "({}, {})",
            i / MAP_SIZE,
            i % MAP_SIZE
        );
    }
    assert_eq!(b.storage_counts().0, 0);
}

/// Space that holds gas, which the next tick clears.
fn gassy_space() -> Tile {
    let mut tile = Tile::new();
    tile.gases.set_o2(50.0);
    tile.thermal_energy = 300.0 * tile.heat_capacity();
    tile
}

/// A room big enough that more than DENSE_ABOVE chunks own their tiles.
const STATION: (usize, usize) = (20, 230);

/// A sparse level crosses DENSE_ABOVE when a station is built on it: the buffer the tick computed
/// turns dense at the end of that tick, the other at the start of its next tick, and the air stays
/// bit for bit the dense store's throughout.
#[test]
fn level_turns_dense_mid_run_matches_dense() {
    let mut pair = Pair::new();
    pair.room(40, 40, 60, 60, &air());
    pair.ticks(3);
    assert_eq!(pair.kinds(), [StoreKind::Sparse; 2]);
    let (lo, hi) = STATION;
    pair.room(lo, lo, hi, hi, &air());
    pair.set(100, 100, &fire());
    pair.tick();
    // Active is the buffer the tick just computed; inactive is the one BYOND wrote.
    assert_eq!(pair.kinds(), [StoreKind::Dense, StoreKind::Sparse]);
    pair.tick();
    assert_eq!(pair.kinds(), [StoreKind::Dense; 2]);
    // A breach on the dense level.
    pair.set(hi, 120, &Tile::new());
    pair.edit(150, 150, |tile| tile.radiation_energy = 3.0);
    pair.ticks(10);
    assert_eq!(pair.kinds(), [StoreKind::Dense; 2]);
}

/// A dense level whose station is gone turns sparse again at its next check, both buffers, with
/// the air bit for bit the dense store's; each buffer's switch frees its array.
#[test]
fn level_turns_sparse_again_matches_dense() {
    let mut pair = Pair::new();
    let (lo, hi) = STATION;
    pair.room(lo, lo, hi, hi, &air());
    pair.ticks(2);
    assert_eq!(pair.kinds(), [StoreKind::Dense; 2]);
    for x in lo..=hi {
        for y in lo..=hi {
            pair.set(x, y, &Tile::new());
        }
    }
    pair.room(40, 40, 60, 60, &air());
    // Each buffer checks once every SPARSE_CHECK_TICKS of its own ticks, every other tick.
    let mut ticks = 0;
    while pair.kinds() != [StoreKind::Sparse; 2] {
        assert!(
            ticks <= 2 * SPARSE_CHECK_TICKS as usize + 2,
            "{:?}",
            pair.kinds()
        );
        pair.tick();
        ticks += 1;
    }
    assert!(ticks > 2, "turned sparse before its check: {ticks}");
    // The room's chunks (x and y 32..63) own their tiles; the rest is uniform again.
    assert_eq!(pair.owned(), [4, 4]);
    pair.ticks(4);
    assert_eq!(pair.kinds(), [StoreKind::Sparse; 2]);
}

/// Where a level switches: `store_for` at each threshold and one past it, then the same through a
/// level's own count of its chunks, and a dense level's check cadence.
#[test]
fn store_switch_points() {
    assert_eq!(store_for(StoreKind::Sparse, DENSE_ABOVE), StoreKind::Sparse);
    assert_eq!(
        store_for(StoreKind::Sparse, DENSE_ABOVE + 1),
        StoreKind::Dense
    );
    assert_eq!(store_for(StoreKind::Dense, SPARSE_BELOW), StoreKind::Dense);
    assert_eq!(
        store_for(StoreKind::Dense, SPARSE_BELOW - 1),
        StoreKind::Sparse
    );
    // Between the two, a level keeps the store it has.
    assert_eq!(
        store_for(StoreKind::Sparse, SPARSE_BELOW),
        StoreKind::Sparse
    );
    assert_eq!(store_for(StoreKind::Dense, DENSE_ABOVE), StoreKind::Dense);

    // One air tile in chunk n, by chunk order.
    let mark = |level: &mut ZLevel, n: usize| {
        let x = (n / COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
        let y = (n % COPY_CHUNKS_PER_SIDE) * COPY_CHUNK_SIZE;
        *level.write_tile(index(x, y)) = air();
    };
    let mut level = ZLevel::new();
    for n in 0..DENSE_ABOVE {
        mark(&mut level, n);
    }
    level.apply_store_choice();
    assert_eq!(level.store_kind(), StoreKind::Sparse);
    mark(&mut level, DENSE_ABOVE);
    level.apply_store_choice();
    assert_eq!(level.store_kind(), StoreKind::Dense);
    assert_eq!(level.storage_counts(), (CHUNKS, 0));

    // Dense, with SPARSE_BELOW chunks that would own their tiles: SPARSE_BELOW - 1 with air, and
    // one of space that is not uniform. Its other chunks are space.
    let mut level = ZLevel::new();
    level.convert_to(StoreKind::Dense);
    for n in 0..SPARSE_BELOW - 1 {
        mark(&mut level, n);
    }
    *level.write_tile(index(250, 3)) = gassy_space();
    level.apply_store_choice();
    assert_eq!(level.store_kind(), StoreKind::Dense);
    *level.write_tile(index(250, 3)) = Tile::new();
    level.apply_store_choice();
    assert_eq!(level.store_kind(), StoreKind::Sparse);
    assert_eq!(level.storage_counts().0, SPARSE_BELOW - 1);

    // A dense level that could be sparse waits for its check.
    let mut level = ZLevel::new();
    level.convert_to(StoreKind::Dense);
    for _ in 1..SPARSE_CHECK_TICKS {
        level.choose_store();
        assert_eq!(level.store_kind(), StoreKind::Dense);
    }
    level.choose_store();
    assert_eq!(level.store_kind(), StoreKind::Sparse);
    // A sparse level checks at every tick.
    for n in 0..=DENSE_ABOVE {
        mark(&mut level, n);
    }
    level.choose_store();
    assert_eq!(level.store_kind(), StoreKind::Dense);
}

/// Every read of a uniform chunk, through the level and through the tick's tile access, leaves it
/// uniform.
#[test]
fn reads_of_every_kind_keep_uniform_chunks_uniform() {
    let level = ZLevel::new();
    let mut moles = 0.0;
    for chunk in 0..CHUNKS {
        assert!(level.chunk_is_space(chunk));
        assert!(level.uniform_tiles(chunk).is_some());
    }
    for i in 0..MAP_SIZE * MAP_SIZE {
        moles += LevelTiles::get_tile(&level, i).gases.moles();
        moles += level
            .maybe_get_tile((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32)
            .unwrap()
            .pressure();
    }
    for x in 0..MAP_SIZE {
        for chunk_y in 0..COPY_CHUNKS_PER_SIDE {
            moles += LevelTiles::row_run(&level, x, chunk_y).get(1).gases.moles();
        }
    }
    let mut other = ZLevel::new();
    other.copy_from(&level);
    other.record_chunk_change(5, &level);
    assert_eq!(moles, 0.0);
    assert_eq!(level.storage_counts(), (0, 1));
    assert_eq!(other.storage_counts(), (0, 1));
}

/// The chunks a tick records as changed are exactly those where it left a tile different from the
/// level it read: none missing (the copy relies on it) and none extra (the copy's cost). A uniform
/// chunk of space holding gas changes only through the space pre-pass; the other space chunks do
/// not change at all.
#[test]
fn changed_chunks_are_the_chunks_that_differ() {
    for kind in [StoreKind::Sparse, StoreKind::Dense] {
        let buffers = Buffers::new();
        buffers.init_to(0);
        {
            let active = buffers.get_active().read().unwrap();
            let mut level = active.0[0].write().unwrap();
            level.convert_to(kind);
            level.set_pinned(true);
            // Chunk column 2 (y 32..47) of the first chunk row: space with gas, then uniform.
            for x in 0..COPY_CHUNK_SIZE {
                for y in 32..48 {
                    *level.write_tile(index(x, y)) = gassy_space();
                }
            }
            level.collapse_chunk_column(2);
            for x in 100..110 {
                for y in 100..110 {
                    let edge = x == 100 || x == 109 || y == 100 || y == 109;
                    *level.write_tile(index(x, y)) = if edge { wall() } else { air() };
                }
            }
            let mut hot = air();
            hot.thermal_energy *= 4.0;
            *level.write_tile(index(104, 104)) = hot;
        }
        {
            let inactive = buffers.get_inactive().read().unwrap();
            let mut level = inactive.0[0].write().unwrap();
            level.convert_to(kind);
            level.set_pinned(true);
        }
        if kind == StoreKind::Sparse {
            let active = buffers.get_active().read().unwrap();
            let level = active.0[0].read().unwrap();
            assert!(level.uniform_tiles(2).is_some());
        }
        let settings = AirSettings::flux(AirScales::FASTEST_BREACH);
        for tick in 0..6 {
            {
                let prev = buffers.get_active().read().unwrap();
                let next = buffers.get_inactive().read().unwrap();
                tick::tick_z_level(
                    &buffers,
                    &prev.0[0],
                    &next.0[0],
                    0,
                    &Bag::default(),
                    &settings,
                )
                .unwrap();
                let (prev, next) = (prev.0[0].read().unwrap(), next.0[0].read().unwrap());
                let mut differ = ChunkSet::default();
                for i in 0..MAP_SIZE * MAP_SIZE {
                    if !next.get_tile(i).same_copied_fields(prev.get_tile(i)) {
                        differ.insert(ChunkSet::chunk_of(i));
                    }
                }
                assert_eq!(next.changed_chunks(), differ, "{kind:?} tick {tick}");
                if tick == 0 {
                    assert!(
                        differ.contains(2),
                        "{kind:?}: the gas in chunk 2 is not cleared"
                    );
                }
            }
            buffers.flip();
        }
    }
}

/// `milla_load_turfs`' order (BYOND's block(): x first, 1-based) with its chunk column tracking:
/// the loader collapses each chunk column it leaves and the last one at the end, so a level of
/// space never holds more than one column of owned chunks beside its rooms, and the tiles are what
/// was written.
#[test]
fn loader_collapses_each_chunk_column_it_leaves() {
    let mut level = ZLevel::new();
    let mut reference = ZLevel::new_dense();
    let room = |x: usize, y: usize| (100..120).contains(&x) && (100..120).contains(&y);
    let mut columns = LoadColumns::default();
    let mut most_owned = 0;
    for y in 1..=MAP_SIZE as i16 {
        for x in 1..=MAP_SIZE as i16 {
            if let Some((z, chunk_y)) = columns.enter(y, 1) {
                assert_eq!(z, 0);
                level.collapse_chunk_column(chunk_y);
            }
            let (x, y) = (x as usize - 1, y as usize - 1);
            let tile = if room(x, y) { air() } else { dm_space() };
            *level.write_tile(index(x, y)) = tile.clone();
            *reference.write_tile(index(x, y)) = tile;
            most_owned = most_owned.max(level.storage_counts().0);
        }
    }
    if let Some((_, chunk_y)) = columns.finish() {
        level.collapse_chunk_column(chunk_y);
    }
    // The room is in chunks 6 and 7 of both axes.
    assert_eq!(level.storage_counts().0, 4);
    assert!(most_owned <= COPY_CHUNKS_PER_SIDE + 4, "{most_owned}");
    for i in 0..MAP_SIZE * MAP_SIZE {
        assert!(level.get_tile(i).same_bits(reference.get_tile(i)), "{i}");
    }
}

/// A copy between buffers in different stores, both ways, whole and by chunks: the copied fields
/// match, and the per-buffer fields of the level copied into stay its own.
#[test]
fn copy_between_stores() {
    let build = |kind: StoreKind, room: (usize, usize), rad: (usize, usize)| {
        let mut level = ZLevel::new_pinned(kind);
        for x in room.0..room.0 + 20 {
            for y in room.1..room.1 + 20 {
                *level.write_tile(index(x, y)) = air();
            }
        }
        *level.write_tile(index(5, 5)) = gassy_space();
        level.write_tile(index(rad.0, rad.1)).radiation_energy = 7.0;
        level
    };
    for (into, from) in [
        (StoreKind::Sparse, StoreKind::Dense),
        (StoreKind::Dense, StoreKind::Sparse),
    ] {
        let source = build(from, (30, 30), (1, 1));
        let mut target = build(into, (150, 150), (200, 200));
        let mut partial = build(into, (150, 150), (200, 200));
        let mut chunks = ChunkSet::default();
        for i in [index(30, 30), index(49, 49), index(150, 150), index(5, 5)] {
            chunks.insert(ChunkSet::chunk_of(i));
        }
        target.copy_from(&source);
        partial.copy_chunks_from(&source, &chunks);
        assert_eq!(target.store_kind(), into, "pinned levels keep their store");
        for i in 0..MAP_SIZE * MAP_SIZE {
            let (x, y) = (i / MAP_SIZE, i % MAP_SIZE);
            assert!(
                target.get_tile(i).same_copied_fields(source.get_tile(i)),
                "({x}, {y})"
            );
            if chunks.contains(ChunkSet::chunk_of(i)) {
                assert!(
                    partial.get_tile(i).same_copied_fields(source.get_tile(i)),
                    "({x}, {y})"
                );
            }
            let rad = if (x, y) == (200, 200) { 7.0 } else { 0.0 };
            assert_eq!(target.get_tile(i).radiation_energy, rad, "({x}, {y})");
        }
    }
}

/// A level that may switch takes the store of the level it copies from, keeping its own tiles
/// bit for bit until the copy, per-buffer fields included; a switch frees the old store.
#[test]
fn switching_store_keeps_every_tile() {
    let write = |level: &mut ZLevel| {
        for x in 60..90 {
            for y in 60..90 {
                *level.write_tile(index(x, y)) = if x % 7 == 0 { wall() } else { air() };
            }
        }
        *level.write_tile(index(5, 5)) = gassy_space();
        level.write_tile(index(200, 200)).radiation_energy = 7.0;
        level.write_tile(index(254, 254)).hallucination_strength = 2.0;
        level.write_tile(index(254, 3)).nuclear_particles = 1.0;
        level.write_tile(index(7, 254)).updates = ReasonFlags::HOT;
    };
    let mut level = ZLevel::new();
    let mut reference = ZLevel::new_dense();
    write(&mut level);
    write(&mut reference);
    let same = |level: &ZLevel| {
        (0..MAP_SIZE * MAP_SIZE).all(|i| level.get_tile(i).same_bits(reference.get_tile(i)))
    };
    // Every write gave its chunk its own tiles: the room's 9, and one each for the gas and the
    // four per-buffer fields.
    assert_eq!(level.storage_counts().0, 9 + 5);
    level.convert_to(StoreKind::Dense);
    assert!(same(&level));
    assert_eq!(level.storage_counts(), (CHUNKS, 0));
    level.convert_to(StoreKind::Sparse);
    assert!(same(&level));
    // The map's corner (254, 254) is the only tile of its edge class, so its chunk is uniform
    // with the hallucination in that class's tile.
    assert_eq!(level.storage_counts().0, 9 + 4);
    assert!(level.uniform_tiles(CHUNKS - 1).is_some());
    // Copying from a dense level makes this one dense first; its per-buffer fields stay.
    let dense = ZLevel::new_dense();
    level.copy_from(&dense);
    assert_eq!(level.store_kind(), StoreKind::Dense);
    assert_eq!(level.get_tile(index(200, 200)).radiation_energy, 7.0);
    assert_eq!(level.get_tile(index(60, 60)).mode, AtmosMode::Space);
}

/// A dense level stripped to empty space settles at once, so it never reaches the dense check's
/// tick count: the settled path's check must still turn both buffers sparse.
#[test]
fn settled_dense_level_turns_sparse() {
    let mut pair = Pair::new();
    let (lo, hi) = STATION;
    pair.room(lo, lo, hi, hi, &air());
    pair.ticks(2);
    assert_eq!(pair.kinds(), [StoreKind::Dense; 2]);
    for x in lo..=hi {
        for y in lo..=hi {
            pair.set(x, y, &Tile::new());
        }
    }
    pair.ticks(4 * SPARSE_CHECK_TICKS as usize);
    assert_eq!(pair.kinds(), [StoreKind::Sparse; 2]);
}

/// Space with heat but no gas is not empty: the tick clears it as the dense store does, on one tile
/// of an owned chunk and on a whole uniform chunk.
#[test]
fn hot_empty_space_is_cleared_like_dense() {
    let mut pair = Pair::new();
    let mut hot = Tile::new();
    hot.thermal_energy = 1000.0;
    pair.set(100, 100, &hot);
    for x in 2 * COPY_CHUNK_SIZE..3 * COPY_CHUNK_SIZE {
        for y in 2 * COPY_CHUNK_SIZE..3 * COPY_CHUNK_SIZE {
            pair.set(x, y, &hot);
        }
    }
    pair.ticks(2);
}

/// A chunk of space whose tile changes every round: each collapse adds a palette tile, and the
/// ones no chunk uses any more must be dropped, or the palette grows by one every other tick.
#[test]
fn palette_stays_small_under_churn() {
    let mut pair = Pair::new();
    for round in 0..100 {
        let mut tile = Tile::new();
        tile.innate_heat_capacity = 1000.0 + round as f32;
        for x in 3 * COPY_CHUNK_SIZE..4 * COPY_CHUNK_SIZE {
            for y in 3 * COPY_CHUNK_SIZE..4 * COPY_CHUNK_SIZE {
                pair.set(x, y, &tile);
            }
        }
        pair.tick();
    }
    // The last write is in the inactive buffer until a tick copies over it.
    pair.tick();
    // In use: one tile per edge class and the churned chunk's; `compact_palette` keeps at most
    // twice that plus 16.
    for (owned, palette) in pair.storage() {
        assert_eq!(owned, 0);
        assert!(palette <= 2 * 5 + 16, "{palette}");
    }
}

/// A uniform chunk on the map's last row of chunks (x 16..=31) whose top-row tiles have a wall
/// towards the east, so its top-row palette tile differs from its inner one in `wall`. The flux
/// must read the top-row tile, or the sealed air at (32, 254) leaks west into (31, 254).
#[test]
fn top_row_tile_of_uniform_edge_chunk_matches_dense() {
    let mut pair = Pair::new();
    let mut walled = Tile::new();
    walled.airtight_directions = AirtightDirections::EAST;
    for x in COPY_CHUNK_SIZE..2 * COPY_CHUNK_SIZE {
        pair.set(x, MAP_SIZE - 1, &walled);
    }
    let mut sealed = air();
    sealed.airtight_directions = AirtightDirections::EAST | AirtightDirections::SOUTH;
    pair.set(2 * COPY_CHUNK_SIZE, MAP_SIZE - 1, &sealed);
    pair.ticks(2);
    // Only the air's chunk owns its tiles: the walled chunk is uniform in both buffers.
    assert_eq!(pair.owned(), [1, 1]);
    pair.ticks(4);
}

/// `dense_mut` marks the level as changing, as every mutable access does.
#[test]
fn dense_mut_marks_tiles_changing() {
    let mut pair = Pair::new();
    pair.ticks(2);
    let inactive = pair.dense.get_inactive().read().unwrap();
    let mut level = inactive.0[0].write().unwrap();
    assert!(level.walls_valid() && level.is_settled(), "precondition");
    assert!(level.dense_mut().is_some());
    assert!(!level.walls_valid(), "walls_valid");
    assert!(!level.is_settled(), "settled");
}

/// `post_process` takes a uniform space chunk of `next` as done only when the chunk is space in
/// `prev` too. No tick gets here with them differing (`next` starts as a copy of `prev`), so the
/// call is direct: a fire written to `prev` alone is post-processed tile by tile, as dense does.
#[test]
fn post_process_reads_prev_for_space_chunks() {
    let mut pair = Pair::new();
    pair.ticks(2);
    pair.set(64, 64, &fire());
    let environments: Box<[Tile]> = Box::default();
    let mut results = Vec::new();
    for buffers in [&pair.sparse, &pair.dense] {
        let bag: Bag<InterestingTile> = Bag::default();
        let prev = buffers.get_active().read().unwrap();
        let next = buffers.get_inactive().read().unwrap();
        let all_space = simulate::post_process(
            &prev.0[0].read().unwrap(),
            &mut next.0[0].write().unwrap(),
            &environments,
            &bag,
            0,
            pair.settings.reaction_scale,
            pair.settings.model,
        )
        .unwrap();
        results.push((all_space, interesting(bag)));
    }
    assert!(!results[0].0, "the fire's chunk was taken as space");
    assert_eq!(results[0], results[1]);
    pair.check();
}

/// The chunk of the tile at (x, y).
fn chunk(x: usize, y: usize) -> usize {
    ChunkSet::chunk_of(index(x, y))
}

/// Ticks `pair` once; the chunks the sparse level's flow filled as empty space.
fn tick_filled(pair: &mut Pair) -> ChunkSet {
    crate::milla::flux::EMPTY_SPACE_FILLED.set(ChunkSet::default());
    pair.tick();
    crate::milla::flux::EMPTY_SPACE_FILLED.get()
}

/// Collapses chunk column `chunk_y` of the sparse store's active level, as the loader does,
/// so chunks BYOND wrote whole are uniform in `prev` on the next tick.
fn collapse_column(pair: &Pair, chunk_y: usize) {
    let active = pair.sparse.get_active().read().unwrap();
    active.0[0].write().unwrap().collapse_chunk_column(chunk_y);
}

/// The tuning tick and the longest tick, which is solved in substeps.
fn tick_lengths() -> [AirSettings; 2] {
    let long = AirSettings::flux_for(AirScales::FASTEST_BREACH, FLUX_TICK_SECONDS_MAX);
    assert!(long.substeps > 1);
    [AirSettings::flux(AirScales::FASTEST_BREACH), long]
}

/// Unwalled air written at the first row or column of a chunk, beside untouched empty space
/// chunks (two in the map's last row and column of chunks): the space tile next to the air, on
/// its chunk's last row or at the end of its row run, gets the wind towards space on the tick its
/// chunk is still empty space, as on a dense level. The rest of the empty level takes the fast
/// path too.
#[test]
fn wind_at_empty_space_chunk_edges_matches_dense() {
    for settings in tick_lengths() {
        let mut pair = Pair::new();
        pair.settings = settings;
        pair.ticks(1);
        // The air, and the space tile beside it in another chunk.
        let sites = [
            ((32, 100), (31, 100)),
            ((60, 48), (60, 47)),
            ((240, 250), (239, 250)),
            ((250, 240), (250, 239)),
        ];
        for ((x, y), _) in sites {
            pair.set(x, y, &air());
        }
        let filled = tick_filled(&mut pair);
        assert!(filled.len() >= 200, "{} chunks filled", filled.len());
        {
            let active = pair.dense.get_active().read().unwrap();
            let dense = active.0[0].read().unwrap();
            for (_, (x, y)) in sites {
                assert!(filled.contains(chunk(x, y)), "({x}, {y}) not filled");
                assert_ne!(dense.get_tile(index(x, y)).wind, [0.0, 0.0], "({x}, {y})");
            }
        }
        pair.ticks(5);
    }
}

/// Rooms with their walls on chunk borders, a fire in the map's corner chunk, then breaches
/// on both axes, over many ticks: the empty space chunks around them take the fast path every
/// tick and every tile matches the dense level.
#[test]
fn empty_space_chunks_beside_rooms_through_a_breach_match_dense() {
    for settings in tick_lengths() {
        let mut pair = Pair::new();
        pair.settings = settings;
        pair.room(32, 32, 47, 63, &air());
        let mut hot = air();
        hot.thermal_energy *= 3.0;
        pair.room(80, 16, 111, 31, &hot);
        pair.room(224, 224, MAP_SIZE - 1, MAP_SIZE - 1, &air());
        pair.set(230, 230, &fire());
        for _ in 0..10 {
            assert!(tick_filled(&mut pair).len() >= 150);
        }
        pair.set(32, 40, &Tile::new());
        pair.set(40, 63, &Tile::new());
        pair.set(95, 31, &air());
        pair.set(224, 240, &Tile::new());
        for _ in 0..40 {
            assert!(tick_filled(&mut pair).len() >= 150);
        }
    }
}

/// A uniform space chunk whose tiles hold a thermal energy that is not a number (BYOND wrote
/// it, the loader collapsed the chunk) is left alone as blocked, as on a dense level: the air
/// beside it does not vent into it.
#[test]
fn uniform_space_chunk_with_bad_energy_matches_dense() {
    let mut pair = Pair::new();
    pair.ticks(1);
    let mut bad = Tile::new();
    bad.thermal_energy = f32::NAN;
    for x in 16..32 {
        for y in 96..112 {
            pair.set(x, y, &bad);
        }
    }
    collapse_column(&pair, 6);
    pair.set(32, 100, &air());
    let filled = tick_filled(&mut pair);
    assert!(!filled.contains(chunk(31, 100)));
    assert!(filled.contains(chunk(31, 120)));
    pair.ticks(3);
}

/// A uniform space chunk whose tiles hold a wind (BYOND wrote it, the loader collapsed the
/// chunk) gets its wind cleared, as on a dense level.
#[test]
fn uniform_space_chunk_with_wind_matches_dense() {
    let mut pair = Pair::new();
    pair.ticks(1);
    let mut windy = Tile::new();
    windy.wind = [0.5, -0.25];
    for x in 16..32 {
        for y in 96..112 {
            pair.set(x, y, &windy);
        }
    }
    collapse_column(&pair, 6);
    let filled = tick_filled(&mut pair);
    assert!(!filled.contains(chunk(31, 100)));
    pair.ticks(2);
}

/// An airtight write beside an untouched empty space chunk gives one of its tiles a wall in
/// `next` only (`find_walls`), so the chunk is not empty space for that tick: the air does not
/// vent through the wall.
#[test]
fn wall_written_beside_empty_space_chunk_matches_dense() {
    let mut pair = Pair::new();
    pair.ticks(1);
    let mut sealed = air();
    sealed.airtight_directions = AirtightDirections::WEST;
    pair.set(32, 100, &sealed);
    let filled = tick_filled(&mut pair);
    assert!(!filled.contains(chunk(31, 100)));
    pair.ticks(3);
}
