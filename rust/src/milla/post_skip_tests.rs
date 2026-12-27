//! Tests of the chunk skip: `post_process` skips the chunks that provably cannot change this tick
//! (`simulate::SkipPlan`). Each test ticks a model as `tick::tick` does and a twin of it with the
//! skip off (`tick::NO_SKIP`), with the same writes, and after every tick checks that every tile of
//! both buffers of every level (the per-buffer fields included), the frozen and settled flags and
//! every interesting tile match bit for bit, and that the skip happened where the scenario puts
//! it. Each scenario is built so that one rule of the skip matters.
use crate::milla::constants::*;
use crate::milla::flux::{self, AirScales, AirSettings, GroupLink};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::tick::{tick_level_group, MARKS_ASSERT, NO_SKIP};
use crate::milla::vertical::{level_groups, LevelLinks};
use scc::Bag;

fn index(x: i32, y: i32) -> usize {
    ZLevel::maybe_get_index(x, y).unwrap()
}

fn chunk(x: i32, y: i32) -> usize {
    ChunkSet::chunk_of(index(x, y))
}

const ALL_SIDES: AirtightDirections = AirtightDirections::NORTH
    .union(AirtightDirections::EAST)
    .union(AirtightDirections::SOUTH)
    .union(AirtightDirections::WEST);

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

/// Nitrogen that neither cools nor heats on its own.
fn air(temperature: f32) -> Tile {
    gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 100.0)], temperature)
}

/// An airtight tile without gas or heat capacity: conducts nothing.
fn wall() -> Tile {
    let mut tile = gas_tile(AtmosMode::Sealed, &[], T20C);
    tile.airtight_directions = ALL_SIDES;
    tile
}

/// An airtight tile with heat capacity and a little gas (`sanitize` zeroes the heat of a tile
/// without gas), which keeps its heat: a row of them superconducts heat along itself, through
/// any number of chunks in one tick.
fn rod(temperature: f32) -> Tile {
    let mut tile = gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 1.0)], temperature);
    tile.airtight_directions = ALL_SIDES;
    tile.innate_heat_capacity = 1000.0;
    tile.thermal_energy = temperature * tile.heat_capacity();
    tile
}

/// What one tick reported, sorted by place: (x, y, z), reasons, wind_x, wind_y and the tile.
type Report = Vec<((i16, i16, i16), u16, u32, u32, Tile, f32)>;

/// One model of a twin, all space but what a test puts there.
struct Model {
    buffers: Buffers,
    links: Vec<LevelLinks>,
}

impl Model {
    fn new(levels: usize, store: Option<StoreKind>, environments: &[Tile]) -> Self {
        let buffers = Buffers::new();
        for environment in environments {
            buffers.create_environment(environment.clone());
        }
        buffers.init_to(levels as i32 - 1);
        if let Some(kind) = store {
            for model in [buffers.get_active(), buffers.get_inactive()] {
                for level in model.read().unwrap().0.iter() {
                    let mut level = level.write().unwrap();
                    level.convert_to(kind);
                    level.set_pinned(true);
                }
            }
        }
        Model {
            buffers,
            links: vec![LevelLinks::default(); levels],
        }
    }

    fn with_level<R>(&self, z: usize, f: impl FnOnce(&mut ZLevel) -> R) -> R {
        let active = self.buffers.get_active().read().unwrap();
        let mut level = active.0[z].write().unwrap();
        f(&mut level)
    }

    /// Writes a tile through BYOND's write path, which marks its chunk and leaves the walls to
    /// `find_walls`.
    fn set(&self, x: i32, y: i32, z: usize, tile: &Tile) {
        self.with_level(z, |level| {
            let mut write = level.write_tile(index(x, y));
            let wall = write.wall;
            write.copy_from(tile);
            write.wall = wall;
        });
    }

    /// Writes a tile the way a writer that marks no chunk does.
    fn set_unmarked(&self, x: i32, y: i32, z: usize, tile: &Tile) {
        self.with_level(z, |level| {
            let write = level.get_tile_mut(index(x, y));
            let wall = write.wall;
            write.copy_from(tile);
            write.wall = wall;
        });
    }

    fn get(&self, x: i32, y: i32, z: usize) -> Tile {
        self.with_level(z, |level| level.get_tile(index(x, y)).clone())
    }

    /// `fill` inside [x0, x1] x [y0, y1] on level z, with a ring of walls around it.
    fn room(&self, (x0, y0): (i32, i32), (x1, y1): (i32, i32), z: usize, fill: &Tile) {
        for x in x0 - 1..=x1 + 1 {
            for y in y0 - 1..=y1 + 1 {
                if x >= x0 && x <= x1 && y >= y0 && y <= y1 {
                    self.set(x, y, z, fill);
                } else {
                    self.set(x, y, z, &wall());
                }
            }
        }
    }

    /// One tick of every group with `tick_seconds`, then the flip; what was reported.
    fn tick(&self, tick_seconds: f32, skip: bool) -> Report {
        let settings = AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds);
        let interesting: Bag<InterestingTile> = Bag::default();
        NO_SKIP.set(!skip);
        {
            let prev = self.buffers.get_active().read().unwrap();
            let next = self.buffers.get_inactive().read().unwrap();
            for group in level_groups(&self.links, prev.0.len()) {
                tick_level_group(
                    &self.buffers,
                    &prev.0,
                    &next.0,
                    &group,
                    &interesting,
                    &settings,
                )
                .unwrap();
            }
        }
        NO_SKIP.set(false);
        self.buffers.flip();
        let mut report: Report = interesting
            .into_iter()
            .map(|t| {
                (
                    t.coords.into(),
                    t.reasons.bits(),
                    t.wind_x.to_bits(),
                    t.wind_y.to_bits(),
                    t.tile,
                    t.condensed_moles,
                )
            })
            .collect();
        report.sort_by_key(|r| r.0);
        report
    }
}

/// A model that skips and its twin that does not, ticked side by side.
struct Twin {
    cut: Model,
    uncut: Model,
    ticks: usize,
    /// Per level: the chunks where a tick skipped a tile, over every tick so far.
    skipped: Vec<ChunkSet>,
    /// Per level: the chunks where the last tick skipped a tile.
    last_skipped: Vec<ChunkSet>,
    /// The reports of the last tick.
    report: Report,
}

impl Twin {
    fn new(levels: usize, store: Option<StoreKind>) -> Self {
        Twin::with_environments(levels, store, &[])
    }

    fn with_environments(levels: usize, store: Option<StoreKind>, environments: &[Tile]) -> Self {
        Twin {
            cut: Model::new(levels, store, environments),
            uncut: Model::new(levels, store, environments),
            ticks: 0,
            skipped: vec![ChunkSet::default(); levels],
            last_skipped: vec![ChunkSet::default(); levels],
            report: Report::new(),
        }
    }

    /// Links level `lower` to the one above it from both ends, in both models.
    fn link(&mut self, lower: usize) {
        for model in [&mut self.cut, &mut self.uncut] {
            model.links[lower].above = Some(lower + 1);
            model.links[lower + 1].below = Some(lower);
        }
    }

    /// The same writes to both models.
    fn each(&self, f: impl Fn(&Model)) {
        f(&self.cut);
        f(&self.uncut);
    }

    fn tick(&mut self, tick_seconds: f32) {
        let cut = self.cut.tick(tick_seconds, true);
        let uncut = self.uncut.tick(tick_seconds, false);
        let when = format!("tick {} ({tick_seconds} s)", self.ticks);
        assert_same(&self.cut, &self.uncut, &when);
        assert_eq!(cut.len(), uncut.len(), "{when}: interesting tile count");
        for (a, b) in cut.iter().zip(uncut.iter()) {
            assert_eq!(
                (a.0, a.1, a.2, a.3),
                (b.0, b.1, b.2, b.3),
                "{when}: interesting tile"
            );
            assert!(a.4.same_bits(&b.4), "{when}: interesting tile at {:?}", a.0);
            assert_eq!(a.5, b.5, "{when}: moles condensed at {:?}", a.0);
        }
        let active = self.cut.buffers.get_active().read().unwrap();
        for (z, level) in active.0.iter().enumerate() {
            let level = level.read().unwrap();
            self.last_skipped[z] = level.skipped_chunks;
            self.skipped[z] = self.skipped[z].union(&level.skipped_chunks);
        }
        self.report = cut;
        self.ticks += 1;
    }
}

/// Every tile of both buffers of every level matches bit for bit, per-buffer fields included, and
/// so do the frozen and settled flags.
fn assert_same(cut: &Model, uncut: &Model, when: &str) {
    for (name, a, b) in [
        (
            "active",
            cut.buffers.get_active(),
            uncut.buffers.get_active(),
        ),
        (
            "inactive",
            cut.buffers.get_inactive(),
            uncut.buffers.get_inactive(),
        ),
    ] {
        let a = a.read().unwrap();
        let b = b.read().unwrap();
        for z in 0..a.0.len() {
            let la = a.0[z].read().unwrap();
            let lb = b.0[z].read().unwrap();
            assert_eq!(la.is_frozen(), lb.is_frozen(), "{when}: {name} z{z} frozen");
            assert_eq!(
                la.is_settled(),
                lb.is_settled(),
                "{when}: {name} z{z} settled"
            );
            for i in 0..MAP_SIZE * MAP_SIZE {
                let (ta, tb) = (la.get_tile(i), lb.get_tile(i));
                assert!(
                    ta.same_bits(tb),
                    "{when}: {name} z{z} ({}, {}) differs:\n{ta:?}\n{tb:?}",
                    i / MAP_SIZE,
                    i % MAP_SIZE
                );
            }
        }
    }
}

const STORES: [StoreKind; 2] = [StoreKind::Dense, StoreKind::Sparse];

/// A row of rods at y from x = 20 to 120, at 270 K: quiet, each chunk of it skipped.
fn rods(twin: &Twin, y: i32) {
    twin.each(|m| {
        for x in 20..=120 {
            m.set(x, y, 0, &rod(270.0));
        }
    });
}

/// Rods at 270 K from the north-east corner tile (31, 31) of chunk (1, 1) east into chunk (2, 1),
/// north into chunk (2, 2) and east along y = 34; with `pendants`, a rod below every other tile
/// of that last run, linked to nothing else. Chunk (2, 2) is diagonal to chunk (1, 1), so a write
/// at (31, 31) leaves it in the skip set, two steps of heat away.
fn corner_rods(twin: &Twin, pendants: bool) {
    twin.each(|m| {
        m.set(31, 31, 0, &rod(270.0));
        for y in 31..=34 {
            m.set(32, y, 0, &rod(270.0));
        }
        for x in 33..=45 {
            m.set(x, 34, 0, &rod(270.0));
        }
        if pendants {
            for x in (35..=45).step_by(2) {
                m.set(x, 33, 0, &rod(270.0));
            }
        }
    });
}

/// Heat written into (31, 31) on tick 10 runs along the rods in the same tick into chunk
/// (2, 2), which the tick skips otherwise: the tiles it changes run (`Pokes`).
#[test]
fn heat_chain_reaches_skipped_chunks() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        corner_rods(&twin, false);
        for t in 0..24 {
            if t == 10 {
                twin.each(|m| m.set(31, 31, 0, &rod(1.0e9)));
            }
            twin.tick(0.15);
            if t == 10 {
                assert!(twin.last_skipped[0].contains(chunk(40, 40)), "{store:?}");
                let warmed = twin.uncut.get(40, 34, 0);
                assert!(
                    warmed.temperature() > 270.0,
                    "{store:?}: heat stopped short"
                );
            }
        }
    }
}

/// A rod south of the warmed run, linked to nothing else, runs when the heat reaches its
/// north neighbour first: that neighbour changed before its turn, and it conducts into it.
#[test]
fn tile_below_a_warmed_tile_runs() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        corner_rods(&twin, true);
        for t in 0..20 {
            if t == 10 {
                twin.each(|m| m.set(31, 31, 0, &rod(1.0e9)));
            }
            twin.tick(0.15);
            if t == 10 {
                assert!(twin.last_skipped[0].contains(chunk(41, 33)), "{store:?}");
                assert!(twin.uncut.get(41, 33, 0).temperature() > 270.0, "{store:?}");
            }
        }
    }
}

/// The same rod case across a chunk border: rods at 270 K along y = 48 (chunk row 3) from (31, 48) in chunk
/// (1, 3) east to x = 45, and a rod below every other one of them at y = 47, in chunk (2, 2),
/// linked to nothing else. Heat written into (31, 48), diagonal to chunk (2, 2), reaches the rods
/// above the pendants before their turn; nothing pokes chunk (2, 2) itself, so its rows run only
/// because the chunk north of it was poked.
#[test]
fn tile_below_a_warmed_chunk_runs() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        twin.each(|m| {
            for x in 31..=45 {
                m.set(x, 48, 0, &rod(270.0));
            }
            for x in (33..=45).step_by(2) {
                m.set(x, 47, 0, &rod(270.0));
            }
        });
        for t in 0..20 {
            if t == 10 {
                twin.each(|m| m.set(31, 48, 0, &rod(1.0e9)));
            }
            twin.tick(0.15);
            if t == 10 {
                assert!(twin.last_skipped[0].contains(chunk(33, 47)), "{store:?}");
                assert!(twin.uncut.get(33, 47, 0).temperature() > 270.0, "{store:?}");
            }
        }
    }
}

/// A write in a quiet chunk keeps that chunk and its neighbours out of the skip set.
#[test]
fn written_chunk_runs() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        rods(&twin, 72);
        for t in 0..20 {
            if t == 10 {
                twin.each(|m| m.set(60, 72, 0, &rod(1000.0)));
            }
            twin.tick(0.15);
        }
        assert!(twin.skipped[0].contains(chunk(60, 72)), "{store:?}");
        assert!(twin.uncut.get(61, 72, 0).temperature() > 270.0, "{store:?}");
    }
}

/// Dense nitrogen, as the environment and the air of `wind_from_a_neighbour_chunk`: enough that a
/// vacuum tile beside it fills fast enough for a WIND report from the environment's tile.
fn dense_n2() -> Tile {
    gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 2000.0)], 270.0)
}

/// `check_interesting` reads the wind of the tile west (`axis` X) or south (`axis` Y) of a tile:
/// the wind on the border between the two. A pair of tiles open to each other across a chunk
/// border, the second exposed to an environment of `dense_n2` and the first holding the same air,
/// quiet and skipped; on tick 10 the first tile is emptied. The environment blows into it, which
/// writes only the first tile (an environment is never depleted), so the second tile's chunk is
/// neither written nor flowed, but its tile is now interesting through the first tile's wind: the
/// chunk runs because its neighbour chunk was written.
fn wind_from_a_neighbour_chunk(axis: usize) {
    let (first, second) = if axis == AXIS_X {
        ((47, 80), (48, 80))
    } else {
        ((80, 47), (80, 48))
    };
    let mut source = dense_n2();
    source.mode = AtmosMode::ExposedTo { environment_id: 0 };
    for store in STORES {
        let mut twin = Twin::with_environments(1, Some(store), &[dense_n2()]);
        twin.each(|m| pocket(m, 0, &[(first, dense_n2()), (second, source.clone())]));
        for t in 0..20 {
            if t == 10 {
                twin.each(|m| m.set(first.0, first.1, 0, &vacuum()));
            }
            twin.tick(0.15);
            if t == 9 {
                assert!(
                    twin.last_skipped[0].contains(chunk(second.0, second.1)),
                    "{store:?}"
                );
            }
            if t == 10 {
                let at = (second.0 as i16 + 1, second.1 as i16 + 1, 1);
                assert!(
                    twin.report
                        .iter()
                        .any(|r| r.0 == at && r.1 & ReasonFlags::WIND.bits() != 0),
                    "{store:?}: {:?}",
                    twin.report
                );
            }
        }
    }
}

/// The west neighbour chunk's wind (the border wind of the tile west of a chunk's west edge).
#[test]
fn wind_from_the_west_chunk_runs() {
    wind_from_a_neighbour_chunk(AXIS_X);
}

/// The south neighbour chunk's wind (the border wind of the tile south of a chunk's south edge).
#[test]
fn wind_from_the_south_chunk_runs() {
    wind_from_a_neighbour_chunk(AXIS_Y);
}

/// A walled room of air from (40, 40) to (120, 120): quiet once settled.
fn air_room(twin: &Twin, z: usize, fill: &Tile) {
    twin.each(|m| m.room((40, 40), (120, 120), z, fill));
}

/// An airtight write at a chunk edge changes the walls of the tile west of it, in the next
/// chunk (`find_walls` marks it, which the marks check after every flow enforces), and the air
/// around it moves.
#[test]
fn airtight_write_at_a_chunk_edge() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        air_room(&twin, 0, &air(270.0));
        for t in 0..24 {
            if t == 10 {
                twin.each(|m| m.set(48, 80, 0, &wall()));
            }
            if t == 16 {
                twin.each(|m| m.set(48, 80, 0, &air(270.0)));
            }
            twin.tick(0.15);
        }
        assert!(twin.skipped[0].contains(chunk(100, 100)), "{store:?}");
    }
}

/// The 0.15 s and 0.25 s reaction scales, and a gap between two rods' temperatures whose
/// conduction changes no bit at 0.15 s and does at 0.25 s.
fn gap_that_rounds_away() -> f32 {
    let x = |seconds: f32| AirSettings::flux_for(AirScales::FASTEST_BREACH, seconds).reaction_scale;
    let moves = |gap: f32, x: f32| {
        let (mut a, mut b) = (rod(270.0), rod(270.0 + gap));
        a.wall = [true, true];
        let before = (a.thermal_energy.to_bits(), b.thermal_energy.to_bits());
        simulate::superconduct(&mut a, &mut b, false, false, x);
        (a.thermal_energy.to_bits(), b.thermal_energy.to_bits()) != before
    };
    let mut gap = 1.0e-6f32;
    while gap < 1.0 {
        if !moves(gap, x(0.15)) && moves(gap, x(0.25)) {
            return gap;
        }
        gap *= 1.01;
    }
    panic!("no gap rounds away at 0.15 s only");
}

/// Two rods, one above the other, a gap apart that conducts at 0.25 s and not at 0.15 s: quiet
/// and skipped at 0.15 s, run on the first 0.25 s tick.
#[test]
fn tick_length_change_runs_quiet_chunks() {
    let gap = gap_that_rounds_away();
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        twin.each(|m| {
            m.set(60, 72, 0, &rod(270.0));
            m.set(60, 73, 0, &rod(270.0 + gap));
        });
        let before = twin.uncut.get(60, 72, 0).thermal_energy;
        for t in 0..20 {
            let seconds = if t == 12 { 0.25 } else { 0.15 };
            twin.tick(seconds);
            if t == 11 {
                assert!(twin.last_skipped[0].contains(chunk(60, 72)), "{store:?}");
            }
        }
        let after = twin.uncut.get(60, 72, 0).thermal_energy;
        assert_ne!(
            before.to_bits(),
            after.to_bits(),
            "{store:?}: never conducted"
        );
    }
}

/// Hot air in a room (above PLASMA_BURN_MIN_TEMP) is reported every tick, so its chunks are
/// never skipped though nothing in them changes.
#[test]
fn interesting_room_is_reported_every_tick() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        twin.each(|m| m.room((60, 60), (90, 90), 0, &air(500.0)));
        twin.each(|m| m.room((140, 140), (170, 170), 0, &air(270.0)));
        for _ in 0..20 {
            twin.tick(0.15);
            assert!(
                !twin.report.is_empty(),
                "{store:?}: the hot room is not reported"
            );
        }
        assert!(twin.skipped[0].contains(chunk(155, 155)), "{store:?}");
    }
}

/// A level whose only tiles that are not space sit in skipped chunks is not all space, so it
/// does not settle (the settled flags are compared).
#[test]
fn skipped_room_keeps_the_level_unsettled() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        twin.each(|m| m.room((70, 70), (74, 74), 0, &air(270.0)));
        for _ in 0..20 {
            twin.tick(0.15);
        }
        assert!(twin.last_skipped[0].contains(chunk(72, 72)), "{store:?}");
    }
}

/// Proto-nitrate and BZ react for a few ticks, leaving nuclear particles and radiation in the
/// buffer of the last tick they reacted in, then stop at 280 K; when the chunk is first skipped
/// in that buffer, its per-buffer fields are zeroed as the uncut tick would.
#[test]
fn per_buffer_fields_are_zeroed_when_first_skipped() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        let fill = gas_tile(
            AtmosMode::NoDecay,
            &[(GAS_N2, 1000.0), (GAS_BZ, 40.0), (GAS_PROTO_NITRATE, 40.0)],
            274.0,
        );
        twin.each(|m| m.room((60, 60), (60, 60), 0, &fill));
        let mut particles = false;
        for _ in 0..30 {
            twin.tick(0.15);
            particles |= twin.uncut.get(60, 60, 0).nuclear_particles > 0.0;
        }
        assert!(particles, "{store:?}: no reaction left nuclear particles");
        assert!(
            twin.last_skipped[0].contains(chunk(60, 60)),
            "{store:?}: {:?}",
            twin.uncut.get(60, 60, 0)
        );
    }
}

/// A tile that condensed once waits up to a second before it may be reported again. The chunk runs
/// until that wait is over in both buffers, and is skipped after.
#[test]
fn condensation_wait_runs_out_before_the_chunk_is_skipped() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        let fill = gas_tile(
            AtmosMode::NoDecay,
            &[(GAS_N2, 104.0), (GAS_WATER_VAPOR, 10.0)],
            T20C,
        );
        twin.each(|m| m.room((60, 60), (60, 60), 0, &fill));
        twin.tick(0.1);
        assert_eq!(twin.uncut.get(60, 60, 0).condensation_record_wait, 100);
        for _ in 0..9 {
            twin.tick(0.1);
        }
        assert_eq!(twin.uncut.get(60, 60, 0).condensation_record_wait, 10);
        for _ in 0..5 {
            twin.tick(0.1);
        }
        assert_eq!(twin.uncut.get(60, 60, 0).condensation_record_wait, 0);
        assert!(
            twin.last_skipped[0].contains(chunk(60, 60)),
            "{store:?}: {:?}",
            twin.uncut.get(60, 60, 0)
        );
    }
}

/// Steam let onto a tile until 0.1 s after a report leaves it waiting with more vapor than it can
/// hold. The chunk runs until the tile has condensed it and is skipped once that is done, with every
/// mole that left the air in a report.
#[test]
fn condensing_ends_before_the_chunk_is_skipped() {
    for store in STORES {
        let mut twin = Twin::new(1, Some(store));
        twin.each(|m| m.room((60, 60), (60, 60), 0, &air(T20C)));
        let (mut fed, mut reported) = (0.0f64, 0.0f64);
        let mut rested = None;
        for n in 0..60 {
            if n < 14 {
                let mut tile = twin.uncut.get(60, 60, 0);
                let vapor = tile.gases.water_vapor();
                tile.gases.set_water_vapor(vapor + 1.0);
                tile.thermal_energy = T20C * tile.heat_capacity();
                fed += (tile.gases.water_vapor() - vapor) as f64;
                twin.each(|m| m.set(60, 60, 0, &tile));
            }
            twin.tick(0.1);
            let condensed: f64 = twin.report.iter().map(|r| r.5 as f64).sum();
            reported += condensed;
            if n == 14 {
                assert_eq!(condensed, 0.0, "{store:?}: the tile does not wait");
            }
            if twin.last_skipped[0].contains(chunk(60, 60)) {
                rested = rested.or(Some((n, reported)));
            }
        }
        let (at, reported_at_rest) = rested.expect("the chunk is never skipped");
        // The last report comes at tick 22 and its wait ends at tick 32.
        assert!((32..=36).contains(&at), "{store:?}: skipped at tick {at}");
        assert_eq!(reported_at_rest, reported, "{store:?}: condensed later");
        let left = twin.uncut.get(60, 60, 0).gases.water_vapor() as f64;
        assert!(reported > 1.0 && (reported + left - fed).abs() < 1e-4 * fed);
    }
}

/// Tiles exposed to an environment reset to it every tick, the same every tick, so their
/// chunks are skipped.
#[test]
fn exposed_tiles_are_skipped() {
    for store in STORES {
        let mut twin = Twin::with_environments(1, Some(store), &[air(270.0)]);
        let mut exposed = air(270.0);
        exposed.mode = AtmosMode::ExposedTo { environment_id: 0 };
        air_room(&twin, 0, &exposed);
        for _ in 0..20 {
            twin.tick(0.15);
        }
        assert!(twin.last_skipped[0].contains(chunk(80, 80)), "{store:?}");
    }
}

/// Rule (d), superconduction keeps a chunk busy though no tile of it changes: a hot exposed rod
/// at (15, 40), in chunk (0, 2), conducts every tick into a rod at (16, 40), in chunk (1, 2),
/// which passes the heat on to a cold exposed rod at (17, 40). Once steady, the exposed rods reset
/// and the middle one ends each tick as it began, but only because the conduction from chunk
/// (0, 2) runs. A hot rod at (20, 52) is interesting every tick, so chunk (1, 2), next to it,
/// always runs.
#[test]
fn steady_conduction_into_a_running_chunk() {
    for store in STORES {
        let mut hot = rod(350.0);
        hot.mode = AtmosMode::ExposedTo { environment_id: 0 };
        let mut cold = rod(250.0);
        cold.mode = AtmosMode::ExposedTo { environment_id: 1 };
        let mut twin = Twin::with_environments(1, Some(store), &[rod(350.0), rod(250.0)]);
        twin.each(|m| {
            m.set(15, 40, 0, &hot);
            m.set(16, 40, 0, &rod(300.0));
            m.set(17, 40, 0, &cold);
            m.set(20, 52, 0, &rod(500.0));
        });
        let mut last = Vec::new();
        for t in 0..150 {
            twin.tick(0.15);
            if t >= 140 {
                last.push(twin.uncut.get(16, 40, 0).thermal_energy.to_bits());
            }
        }
        assert!(
            last.iter().all(|&bits| bits == last[0]),
            "{store:?}: not steady {last:?}"
        );
    }
}

/// A write that marks no chunk, then store switches of both buffers, among skipped chunks:
/// the tick after each knows no chunk record and skips nothing until the records are new again.
#[test]
fn unmarked_write_and_store_switch_skip_nothing_stale() {
    let mut twin = Twin::new(1, None);
    rods(&twin, 20);
    air_room(&twin, 0, &air(270.0));
    let switch = |m: &Model, kind: StoreKind| {
        for model in [m.buffers.get_active(), m.buffers.get_inactive()] {
            let model = model.read().unwrap();
            model.0[0].write().unwrap().convert_to(kind);
        }
    };
    for t in 0..36 {
        match t {
            10 => twin.each(|m| m.set_unmarked(60, 20, 0, &rod(1000.0))),
            16 => twin.each(|m| switch(m, StoreKind::Dense)),
            20 => twin.each(|m| m.set(100, 100, 0, &air(280.0))),
            26 => twin.each(|m| switch(m, StoreKind::Sparse)),
            30 => twin.each(|m| m.set(90, 90, 0, &air(280.0))),
            _ => {}
        }
        twin.tick(0.15);
    }
    assert!(twin.skipped[0].contains(chunk(60, 20)));
    assert!(twin.skipped[0].contains(chunk(80, 80)));
}

/// The group version of a hole between levels: linked levels, quiet air on each, a hole opened into the level above
/// on tick 10 (and into the third on tick 14): the air that comes up spreads into chunks that were
/// skipped on the upper level, written through the joint flow into that member.
#[test]
fn air_from_below_reaches_skipped_chunks_above() {
    for levels in [2, 3] {
        let mut twin = Twin::new(levels, Some(StoreKind::Dense));
        for lower in 0..levels - 1 {
            twin.link(lower);
        }
        air_room(
            &twin,
            0,
            &gas_tile(AtmosMode::NoDecay, &[(GAS_N2, 300.0)], 270.0),
        );
        for z in 1..levels {
            air_room(&twin, z, &air(270.0));
        }
        let open = |m: &Model, lower: usize| {
            let (x, y) = (80, 80);
            m.with_level(lower, |level| {
                let mut tile = level.write_tile(index(x, y));
                tile.airtight_directions |= AirtightDirections::OPEN_UP;
            });
            m.with_level(lower + 1, |level| {
                let mut tile = level.write_tile(index(x, y));
                tile.airtight_directions |= AirtightDirections::OPEN_DOWN;
            });
        };
        let start = twin.uncut.get(100, 80, 1).gases.moles();
        for t in 0..30 {
            match t {
                10 => twin.each(|m| open(m, 0)),
                14 if levels == 3 => twin.each(|m| open(m, 1)),
                _ => {}
            }
            twin.tick(0.15);
        }
        for z in 0..levels {
            assert!(
                twin.skipped[z].contains(chunk(110, 110)),
                "{levels} levels: z{z}"
            );
        }
        let end = twin.uncut.get(100, 80, 1).gases.moles();
        assert!(end > start, "{levels} levels: no air came up");
    }
}

// Every write site of the flow phase marks its chunk (`model::mark`). The marks check after every
// flow (`tick::assert_marks_cover`) works per chunk, and a chunk one site writes is nearly always
// written by another site too, so it misses a single site that stops marking. Each site therefore
// has a scenario in which it alone writes a chunk; `site_scenarios` matches every `MarkSite`, so a
// new site does not build without one.

/// The test switches of this thread for one run, put back when dropped (also by a panic).
struct Switches;

impl Switches {
    fn set(dropped: Option<MarkSite>, marks_assert: bool) -> Self {
        DROPPED_MARK.set(dropped);
        MARKS_ASSERT.set(marks_assert);
        Switches
    }
}

impl Drop for Switches {
    fn drop(&mut self) {
        DROPPED_MARK.set(None);
        MARKS_ASSERT.set(true);
        NO_SKIP.set(false);
    }
}

fn n2() -> Tile {
    air(270.0)
}

/// As much oxygen as `n2` has nitrogen, at its temperature: the same heat capacity, so a swap
/// between the two moves no heat and leaves both at one pressure, bit for bit.
fn o2() -> Tile {
    gas_tile(AtmosMode::NoDecay, &[(GAS_O2, 100.0)], 270.0)
}

fn vacuum() -> Tile {
    gas_tile(AtmosMode::NoDecay, &[], 270.0)
}

/// `n2` exposed to environment 0, which is `n2` too (`site_model`).
fn exposed() -> Tile {
    let mut tile = n2();
    tile.mode = AtmosMode::ExposedTo { environment_id: 0 };
    tile
}

fn up(mut tile: Tile) -> Tile {
    tile.airtight_directions |= AirtightDirections::OPEN_UP;
    tile
}

fn down(mut tile: Tile) -> Tile {
    tile.airtight_directions |= AirtightDirections::OPEN_DOWN;
    tile
}

fn windy(mut tile: Tile) -> Tile {
    tile.wind = [0.5, 0.0];
    tile
}

/// `tiles` on level z, each closed off by a wall on every side that is not another of them.
fn pocket(m: &Model, z: usize, tiles: &[((i32, i32), Tile)]) {
    for (at, tile) in tiles {
        m.set(at.0, at.1, z, tile);
    }
    for ((x, y), _) in tiles {
        for side in [(x + 1, *y), (x - 1, *y), (*x, y + 1), (*x, y - 1)] {
            if !tiles.iter().any(|(at, _)| *at == side) {
                m.set(side.0, side.1, z, &wall());
            }
        }
    }
}

/// A pair of tiles open to each other across the border of chunk columns 2 and 3: (47, 80) west,
/// in chunk (2, 5), and (48, 80) east, in chunk (3, 5).
fn pair(m: &Model, west: Tile, east: Tile) {
    pocket(m, 0, &[((47, 80), west), ((48, 80), east)]);
}

/// A tile at (80, 80) on levels 0 and 1, open to each other and closed on every other side.
fn shaft(m: &Model, lower: Tile, upper: Tile) {
    pocket(m, 0, &[((80, 80), up(lower))]);
    pocket(m, 1, &[((80, 80), down(upper))]);
}

/// A scenario in which one write site alone writes a chunk: `setup` builds still air, a tick
/// settles it, and after `trigger` the flow phase writes the tile `at` of level `z` through that
/// site only (its other sides are walls, its wind does not change, and no other site writes its
/// chunk).
struct SiteScenario {
    store: StoreKind,
    levels: usize,
    seconds: f32,
    setup: fn(&Model),
    trigger: fn(&Model),
    z: usize,
    at: (i32, i32),
}

fn site_scenarios(site: MarkSite) -> Vec<SiteScenario> {
    let one =
        |store: StoreKind, seconds: f32, setup: fn(&Model), trigger: fn(&Model), at: (i32, i32)| {
            SiteScenario {
                store,
                levels: 1,
                seconds,
                setup,
                trigger,
                z: 0,
                at,
            }
        };
    let both = |seconds: f32, setup: fn(&Model), trigger: fn(&Model), at: (i32, i32)| {
        STORES
            .iter()
            .map(|&store| one(store, seconds, setup, trigger, at))
            .collect::<Vec<_>>()
    };
    let group = |seconds: f32, setup: fn(&Model), trigger: fn(&Model), z: usize, at: (i32, i32)| {
        vec![SiteScenario {
            store: StoreKind::Dense,
            levels: 2,
            seconds,
            setup,
            trigger,
            z,
            at,
        }]
    };
    match site {
        // An airtight tile east of an empty one changes the empty one's wall bit; no air anywhere.
        MarkSite::FindWalls => both(
            0.15,
            |m| pair(m, vacuum(), vacuum()),
            |m| m.set(48, 80, 0, &wall()),
            (47, 80),
        ),
        // Oxygen west of nitrogen: the swap writes both, each in its own chunk, and the two
        // pressures stay equal, so no wind.
        MarkSite::MixFirst => both(
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(47, 80, 0, &o2()),
            (47, 80),
        ),
        MarkSite::MixSecond => both(
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(47, 80, 0, &o2()),
            (48, 80),
        ),
        // Two substeps: (48, 80) matches its west neighbour at the start, so the first substep
        // does not mix it; the second mixes the oxygen that reached (47, 80) into it.
        MarkSite::MixApply => both(
            0.25,
            |m| {
                pocket(
                    m,
                    0,
                    &[((46, 80), n2()), ((47, 80), n2()), ((48, 80), n2())],
                )
            },
            |m| m.set(46, 80, 0, &o2()),
            (48, 80),
        ),
        // The same air on both sides: only the wind written into (47, 80) eases towards none.
        MarkSite::WindDense => vec![one(
            StoreKind::Dense,
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(47, 80, 0, &windy(n2())),
            (47, 80),
        )],
        MarkSite::WindSparse => vec![one(
            StoreKind::Sparse,
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(47, 80, 0, &windy(n2())),
            (47, 80),
        )],
        // Air flows east into an empty tile, which does not mix (it has no gas) and whose wind
        // is walled off; the wind between the two is the west tile's.
        MarkSite::PassOnTarget => both(
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(48, 80, 0, &vacuum()),
            (48, 80),
        ),
        // The same, flowing west: the tile that passes air on is the walled-off one.
        MarkSite::PassOnSource => both(
            0.15,
            |m| pair(m, n2(), n2()),
            |m| m.set(47, 80, 0, &vacuum()),
            (48, 80),
        ),
        MarkSite::EmitTarget => both(
            0.15,
            |m| pair(m, exposed(), n2()),
            |m| m.set(48, 80, 0, &vacuum()),
            (48, 80),
        ),
        // The group's own sites, with each write on the level the trigger does not write, so
        // that `skip_needs_mark` can use them too.
        MarkSite::GroupVerticalMix => group(
            0.15,
            |m| shaft(m, n2(), n2()),
            |m| m.set(80, 80, 0, &up(o2())),
            1,
            (80, 80),
        ),
        // Two substeps: the first mixes oxygen into the shaft's lower tile from the west, the
        // second carries it up.
        MarkSite::GroupMixApply => group(
            0.25,
            |m| {
                pocket(m, 0, &[((79, 80), n2()), ((80, 80), up(n2()))]);
                pocket(m, 1, &[((80, 80), down(n2()))]);
            },
            |m| m.set(79, 80, 0, &o2()),
            1,
            (80, 80),
        ),
        MarkSite::GroupWind => group(
            0.15,
            |m| {
                pair(m, n2(), n2());
                shaft(m, n2(), n2());
            },
            |m| m.set(47, 80, 0, &windy(n2())),
            0,
            (47, 80),
        ),
        MarkSite::GroupPassOnTarget => group(
            0.15,
            |m| shaft(m, vacuum(), vacuum()),
            |m| m.set(80, 80, 0, &up(n2())),
            1,
            (80, 80),
        ),
        MarkSite::GroupPassOnSource => group(
            0.15,
            |m| shaft(m, n2(), n2()),
            |m| m.set(80, 80, 1, &down(vacuum())),
            0,
            (80, 80),
        ),
        MarkSite::GroupEmitTarget => group(
            0.15,
            |m| shaft(m, vacuum(), vacuum()),
            |m| m.set(80, 80, 0, &up(exposed())),
            1,
            (80, 80),
        ),
    }
}

/// A model of `scenario`, set up and ticked once, before its trigger.
fn site_model(scenario: &SiteScenario) -> Model {
    let mut model = Model::new(scenario.levels, Some(scenario.store), &[n2()]);
    for lower in 0..scenario.levels - 1 {
        model.links[lower].above = Some(lower + 1);
        model.links[lower + 1].below = Some(lower);
    }
    (scenario.setup)(&model);
    model.tick(scenario.seconds, true);
    model
}

/// The flow phase of one tick of all of `model`'s levels as one group, as `tick_z_level` and
/// `tick_group` run it (after a whole copy): per level, the chunks it marked and the chunks where
/// it left a tile that differs from `prev`. Leaves the inactive buffer half ticked.
fn flow_phase(model: &Model, seconds: f32) -> Vec<(ChunkSet, ChunkSet)> {
    let settings = AirSettings::flux_for(AirScales::FASTEST_BREACH, seconds);
    let prev_model = model.buffers.get_active().read().unwrap();
    let next_model = model.buffers.get_inactive().read().unwrap();
    let prevs: Vec<_> = prev_model.0.iter().map(|l| l.read().unwrap()).collect();
    let mut nexts: Vec<_> = next_model.0.iter().map(|l| l.write().unwrap()).collect();
    for (prev, next) in prevs.iter().zip(nexts.iter_mut()) {
        next.copy_from(prev);
        next.start_flow_marks();
        if !next.walls_valid() {
            simulate::find_walls(next);
        }
    }
    let levels = prevs.len();
    if levels == 1 {
        flux::flow(&prevs[0], &mut nexts[0], &settings).unwrap();
    } else {
        let links: Vec<GroupLink> = (0..levels - 1)
            .map(|m| GroupLink {
                lower: m,
                upper: m + 1,
            })
            .collect();
        let parity: Vec<usize> = (0..levels).map(|m| m % 2).collect();
        let prev_refs: Vec<&ZLevel> = prevs.iter().map(|p| &**p).collect();
        let mut next_refs: Vec<&mut ZLevel> = nexts.iter_mut().map(|n| &mut **n).collect();
        flux::flow_group(&prev_refs, &mut next_refs, &links, &parity, &settings).unwrap();
    }
    prevs
        .iter()
        .zip(nexts.iter())
        .map(|(prev, next)| {
            let mut differs = ChunkSet::default();
            for chunk in 0..CHUNKS {
                if next.chunk_differs(prev, chunk) {
                    differs.insert(chunk);
                }
            }
            (next.flow_marks(), differs)
        })
        .collect()
}

/// `site` marks the chunk it writes in each of its scenarios, and with `site` turned off nothing
/// else marks it: the scenario needs that one site.
fn check_site(site: MarkSite) {
    for scenario in site_scenarios(site) {
        let target = chunk(scenario.at.0, scenario.at.1);
        let what = format!("{site:?}, {:?}", scenario.store);
        for dropped in [None, Some(site)] {
            let model = site_model(&scenario);
            (scenario.trigger)(&model);
            let _switches = Switches::set(dropped, true);
            let (marks, differs) = flow_phase(&model, scenario.seconds)[scenario.z];
            assert!(
                differs.contains(target),
                "{what}: the flow changed nothing in the chunk of {:?}",
                scenario.at
            );
            if dropped.is_none() {
                assert!(
                    marks.contains(target),
                    "{what}: the flow changed the chunk of {:?} without marking it",
                    scenario.at
                );
            } else {
                assert!(
                    !marks.contains(target),
                    "{what}: another site marks the chunk of {:?} too",
                    scenario.at
                );
            }
        }
    }
}

macro_rules! site_tests {
    ($($name:ident: $site:ident,)*) => {
        $(
            #[test]
            fn $name() {
                check_site(MarkSite::$site);
            }
        )*
    };
}

site_tests! {
    find_walls_marks_the_wall_it_sets: FindWalls,
    mix_marks_the_first_tile: MixFirst,
    mix_marks_the_second_tile: MixSecond,
    later_substep_mix_marks_its_tiles: MixApply,
    dense_wind_marks_its_tile: WindDense,
    sparse_wind_marks_its_tile: WindSparse,
    pass_on_marks_the_tile_it_fills: PassOnTarget,
    pass_on_marks_the_tile_it_empties: PassOnSource,
    environment_marks_the_tile_it_fills: EmitTarget,
    group_vertical_mix_marks_both_levels: GroupVerticalMix,
    group_later_substep_mix_marks_its_tiles: GroupMixApply,
    group_wind_marks_its_tile: GroupWind,
    group_pass_on_marks_the_tile_it_fills: GroupPassOnTarget,
    group_pass_on_marks_the_tile_it_empties: GroupPassOnSource,
    group_environment_marks_the_tile_it_fills: GroupEmitTarget,
}

/// Twin ticks of `scenario`: 10 still ticks, the trigger, 4 more. Returns the chunks of level `z`
/// that the tick before the trigger skipped.
fn run_site_twin(scenario: &SiteScenario) -> ChunkSet {
    let mut twin = Twin::with_environments(scenario.levels, Some(scenario.store), &[n2()]);
    for lower in 0..scenario.levels - 1 {
        twin.link(lower);
    }
    twin.each(scenario.setup);
    let mut before = ChunkSet::default();
    for t in 0..15 {
        if t == 10 {
            before = twin.last_skipped[scenario.z];
            twin.each(scenario.trigger);
        }
        twin.tick(scenario.seconds);
    }
    before
}

/// End to end, for a site whose write reaches a chunk that the skip set holds: the vertical
/// border carries air into a level that nothing wrote. The chunk is skipped until the trigger and
/// the cut model matches the uncut one; with `site` turned off, and the marks check too, the cut
/// model skips the chunk the flow changed and goes wrong.
fn skip_needs_mark(site: MarkSite) {
    for scenario in site_scenarios(site) {
        let target = chunk(scenario.at.0, scenario.at.1);
        let before = run_site_twin(&scenario);
        assert!(before.contains(target), "{site:?}: never skipped");
        let switches = Switches::set(Some(site), false);
        let run = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            run_site_twin(&scenario);
        }));
        drop(switches);
        assert!(
            run.is_err(),
            "{site:?}: without its mark, the cut model still matches"
        );
    }
}

macro_rules! skip_tests {
    ($($name:ident: $site:ident,)*) => {
        $(
            #[test]
            fn $name() {
                skip_needs_mark(MarkSite::$site);
            }
        )*
    };
}

skip_tests! {
    vertical_mix_mark_keeps_the_chunk_running: GroupVerticalMix,
    later_substep_mark_keeps_the_chunk_running: GroupMixApply,
    air_coming_up_keeps_the_chunk_running: GroupPassOnTarget,
    air_going_up_keeps_the_chunk_running: GroupPassOnSource,
    environment_coming_up_keeps_the_chunk_running: GroupEmitTarget,
}
