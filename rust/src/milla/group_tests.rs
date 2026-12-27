//! Tests of air between linked levels: the groups of `vertical::level_groups`, ticked by
//! `tick::tick_level_group`, as `tick::tick` runs them.
use crate::milla::constants::*;
use crate::milla::flux::{AirScales, AirSettings};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::tick::tick_level_group;
use crate::milla::vertical::{level_groups, LevelLinks};
use scc::Bag;
use std::time::Instant;

const VERTICAL: AirtightDirections =
    AirtightDirections::OPEN_UP.union(AirtightDirections::OPEN_DOWN);

fn index(x: i32, y: i32) -> usize {
    ZLevel::maybe_get_index(x, y).unwrap()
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

fn air() -> Tile {
    gas_tile(AtmosMode::Sealed, &[(GAS_O2, 21.83), (GAS_N2, 82.12)], T20C)
}

fn vacuum() -> Tile {
    gas_tile(AtmosMode::Sealed, &[], T20C)
}

fn wall() -> Tile {
    let mut tile = vacuum();
    tile.airtight_directions = AirtightDirections::NORTH
        | AirtightDirections::EAST
        | AirtightDirections::SOUTH
        | AirtightDirections::WEST;
    tile
}

/// What one tick reported: (BYOND coordinates, reasons), sorted.
type Report = Vec<((i16, i16, i16), u16)>;

/// A stack of levels, all space except what a test puts there, ticked as `tick::tick` does with
/// `links`.
struct Stack {
    buffers: Buffers,
    settings: AirSettings,
    links: Vec<LevelLinks>,
}

impl Stack {
    fn new(levels: usize, settings: AirSettings) -> Self {
        let buffers = Buffers::new();
        buffers.init_to(levels as i32 - 1);
        Stack {
            buffers,
            settings,
            links: vec![LevelLinks::default(); levels],
        }
    }

    /// Links level `lower` to the one above it from both ends.
    fn link(&mut self, lower: usize) {
        self.links[lower].above = Some(lower + 1);
        self.links[lower + 1].below = Some(lower);
    }

    fn unlink_all(&mut self) {
        self.links.fill(LevelLinks::default());
    }

    fn with_level<R>(&self, z: usize, f: impl FnOnce(&mut ZLevel) -> R) -> R {
        let active = self.buffers.get_active().read().unwrap();
        let mut level = active.0[z].write().unwrap();
        f(&mut level)
    }

    fn set(&self, x: i32, y: i32, z: usize, tile: &Tile) {
        self.with_level(z, |level| level.get_tile_mut(index(x, y)).copy_from(tile));
    }

    fn get(&self, x: i32, y: i32, z: usize) -> Tile {
        self.with_level(z, |level| level.get_tile(index(x, y)).clone())
    }

    fn set_bit(&self, x: i32, y: i32, z: usize, bit: AirtightDirections, on: bool) {
        self.with_level(z, |level| {
            level
                .get_tile_mut(index(x, y))
                .airtight_directions
                .set(bit, on)
        });
    }

    /// Adds `moles` of `gas` at T20C to a tile, leaving its other fields as they are.
    fn add_gas(&self, x: i32, y: i32, z: usize, gas: usize, moles: f32) {
        self.with_level(z, |level| {
            let tile = level.get_tile_mut(index(x, y));
            let before = tile.heat_capacity();
            tile.gases.values[gas] += moles;
            tile.gases.set_dirty();
            tile.thermal_energy += (tile.heat_capacity() - before) * T20C;
        });
    }

    /// Opens the pair at (x, y) between level `lower` and the one above, both bits.
    fn open(&self, x: i32, y: i32, lower: usize) {
        self.set_bit(x, y, lower, AirtightDirections::OPEN_UP, true);
        self.set_bit(x, y, lower + 1, AirtightDirections::OPEN_DOWN, true);
    }

    /// Interior [x0, x0 + w) x [y0, y0 + h) on level z filled with `fill`, a ring of walls
    /// around it; returns the interior.
    fn room(&self, (x0, y0): (i32, i32), (w, h): (i32, i32), z: usize, fill: &Tile) -> Vec<usize> {
        let mut cells = Vec::new();
        for x in x0 - 1..=x0 + w {
            for y in y0 - 1..=y0 + h {
                if x >= x0 && x < x0 + w && y >= y0 && y < y0 + h {
                    self.set(x, y, z, fill);
                    cells.push(index(x, y));
                } else {
                    self.set(x, y, z, &wall());
                }
            }
        }
        cells
    }

    /// One tick of every group, then the flip; what was reported.
    fn tick(&self) -> Report {
        let interesting: Bag<InterestingTile> = Bag::default();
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
                    &self.settings,
                )
                .unwrap();
            }
        }
        self.buffers.flip();
        let mut report: Report = interesting
            .into_iter()
            .map(|t| (t.coords.into(), t.reasons.bits()))
            .collect();
        report.sort();
        report
    }

    fn mean_pressure(&self, z: usize, cells: &[usize]) -> f64 {
        self.with_level(z, |level| {
            cells
                .iter()
                .map(|&i| level.get_tile(i).pressure() as f64)
                .sum::<f64>()
                / cells.len() as f64
        })
    }

    fn moles(&self, z: usize, cells: &[usize]) -> f64 {
        self.with_level(z, |level| {
            cells
                .iter()
                .map(|&i| level.get_tile(i).gases.moles() as f64)
                .sum()
        })
    }

    /// Moles of each gas and the thermal energy on every tile that is not space, on every level;
    /// panics on a negative or non-finite value.
    fn totals(&self) -> ([f64; GAS_COUNT], f64) {
        let mut gases = [0.0f64; GAS_COUNT];
        let mut energy = 0.0f64;
        for z in 0..self.links.len() {
            self.with_level(z, |level| {
                for i in 0..MAP_SIZE * MAP_SIZE {
                    let tile = level.get_tile(i);
                    if tile.mode == AtmosMode::Space {
                        continue;
                    }
                    for gas in 0..GAS_COUNT {
                        let v = tile.gases.values[gas];
                        assert!(v.is_finite() && v >= 0.0, "gas {gas} = {v} at {z}:{i}");
                        gases[gas] += v as f64;
                    }
                    assert!(tile.thermal_energy.is_finite() && tile.thermal_energy >= 0.0);
                    energy += tile.thermal_energy as f64;
                }
            });
        }
        (gases, energy)
    }
}

/// The first tile where two stacks' active buffers differ, ignoring the two vertical bits, as
/// "z (x, y)"; None when every level matches bit for bit.
fn first_difference(a: &Stack, b: &Stack) -> Option<String> {
    let active_a = a.buffers.get_active().read().unwrap();
    let active_b = b.buffers.get_active().read().unwrap();
    for z in 0..a.links.len() {
        let la = active_a.0[z].read().unwrap();
        let lb = active_b.0[z].read().unwrap();
        if la.is_frozen() != lb.is_frozen() {
            return Some(format!("z{z} frozen"));
        }
        for i in 0..MAP_SIZE * MAP_SIZE {
            let (mut ta, mut tb) = (la.get_tile(i).clone(), lb.get_tile(i).clone());
            ta.airtight_directions.remove(VERTICAL);
            tb.airtight_directions.remove(VERTICAL);
            if !ta.same_bits(&tb) {
                return Some(format!("z{z} ({}, {})", i / MAP_SIZE, i % MAP_SIZE));
            }
        }
    }
    None
}

/// Game seconds until `left()` (a share of its start, falling) is at `level`, ticking `stack`,
/// interpolated between ticks on the log (the decay is about exponential), so ticks of different
/// lengths compare.
fn seconds_to(stack: &Stack, tick_seconds: f32, level: f64, left: impl Fn(&Stack) -> f64) -> f64 {
    let start = left(stack);
    let mut last = 1.0f64;
    for tick in 1..=3000 {
        stack.tick();
        let now = left(stack) / start;
        if now <= level {
            let part = (last / level).ln() / (last / now).ln();
            return (tick as f64 - 1.0 + part) * tick_seconds as f64;
        }
        last = now;
    }
    panic!("never reached {level} of the start");
}

// Links count only when both ends name each other, on the map and not the level itself; loops
// are unlinked; every level is in one group, chains bottom to top.
#[test]
fn level_groups_take_links_agreed_from_both_ends() {
    let l = |above: Option<usize>, below: Option<usize>| LevelLinks { above, below };
    // 0-1-2 a chain; 3 says 4 is above but 4 does not agree; 5 names itself; 6 and 7 form a
    // loop; 8 names 30, off the map; 9 has none.
    let links = vec![
        l(Some(1), None),
        l(Some(2), Some(0)),
        l(None, Some(1)),
        l(Some(4), None),
        l(None, None),
        l(Some(5), Some(5)),
        l(Some(7), Some(7)),
        l(Some(6), Some(6)),
        l(Some(30), None),
    ];
    let mut groups = level_groups(&links, 10);
    groups.sort();
    let expected: Vec<Vec<usize>> = vec![
        vec![0, 1, 2],
        vec![3],
        vec![4],
        vec![5],
        vec![6],
        vec![7],
        vec![8],
        vec![9],
    ];
    assert_eq!(groups, expected);
    // A table shorter or longer than the model: links past the levels are ignored.
    assert_eq!(level_groups(&links, 2), vec![vec![0, 1]]);
    assert_eq!(level_groups(&[], 2), vec![vec![0], vec![1]]);
    // Upside down: 1 is below 0.
    let flipped = vec![l(None, Some(1)), l(Some(0), None)];
    assert_eq!(level_groups(&flipped, 2), vec![vec![1, 0]]);
}

/// A 10x10 room of air on level 0 and an empty one above it, joined by a one-tile stairwell at
/// (x, y): game seconds until the two rooms' pressures differ by 10 % of the start.
fn stairwell_seconds(tick_seconds: f32, (x, y): (i32, i32)) -> f64 {
    let mut stack = Stack::new(
        2,
        AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds),
    );
    stack.link(0);
    let low = stack.room((10, 10), (10, 10), 0, &air());
    let high = stack.room((10, 10), (10, 10), 1, &vacuum());
    stack.open(x, y, 0);
    seconds_to(&stack, tick_seconds, 0.1, |s| {
        (s.mean_pressure(0, &low) - s.mean_pressure(1, &high)).abs()
    })
}

/// The same two rooms side by side on one level, joined by a one-tile door in their shared wall.
fn door_seconds(tick_seconds: f32) -> f64 {
    let stack = Stack::new(
        1,
        AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds),
    );
    let a = stack.room((10, 10), (10, 10), 0, &air());
    let b = stack.room((21, 10), (10, 10), 0, &vacuum());
    stack.set(20, 15, 0, &vacuum());
    seconds_to(&stack, tick_seconds, 0.1, |s| {
        (s.mean_pressure(0, &a) - s.mean_pressure(0, &b)).abs()
    })
}

/// The same two rooms side by side with no wall between them, closed off from each other by
/// one-sided airtight sides except at one border: the horizontal twin of the stairwell's one
/// vertical border.
fn border_seconds(tick_seconds: f32) -> f64 {
    let stack = Stack::new(
        1,
        AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds),
    );
    let both = stack.room((10, 10), (20, 10), 0, &vacuum());
    let (a, b): (Vec<usize>, Vec<usize>) = both.into_iter().partition(|&i| i / MAP_SIZE < 20);
    for &i in &a {
        stack.set((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32, 0, &air());
    }
    for y in 10..20 {
        if y != 15 {
            stack.with_level(0, |level| {
                level
                    .get_tile_mut(index(19, y))
                    .airtight_directions
                    .insert(AirtightDirections::EAST)
            });
        }
    }
    seconds_to(&stack, tick_seconds, 0.1, |s| {
        (s.mean_pressure(0, &a) - s.mean_pressure(0, &b)).abs()
    })
}

// A stairwell equalises two rooms about as fast as a door between them, and in the same game
// seconds at every tick length (within 11 %, 12 % for the middle one). A
// stairwell at the rooms' edge is the vertical twin of one open border in a wall between two
// rooms: about as fast. One in the rooms' middle is faster (four tiles feed it, not three) and is
// held to the door's bound one way only: at most 1.5x slower, and it may be faster.
#[test]
fn stairwell_equalises_like_a_door() {
    let ticks = [0.1f32, 0.15, 0.25];
    let middle: Vec<f64> = ticks
        .iter()
        .map(|&t| stairwell_seconds(t, (15, 15)))
        .collect();
    let edge: Vec<f64> = ticks
        .iter()
        .map(|&t| stairwell_seconds(t, (19, 15)))
        .collect();
    let border: Vec<f64> = ticks.iter().map(|&t| border_seconds(t)).collect();
    let door: Vec<f64> = ticks.iter().map(|&t| door_seconds(t)).collect();
    let spread = |v: &[f64]| {
        let (lo, hi) = v.iter().fold((f64::INFINITY, 0.0f64), |(lo, hi), &s| {
            (lo.min(s), hi.max(s))
        });
        hi / lo - 1.0
    };
    for (name, v) in [
        ("stairwell, middle", &middle),
        ("stairwell, edge", &edge),
        ("border", &border),
        ("door", &door),
    ] {
        println!(
            "STAIRS\t{name}\t0.1/0.15/0.25 s: {v:.3?}\tspread {:.1} %",
            100.0 * spread(v)
        );
    }
    assert!(
        middle[1] <= 1.5 * door[1],
        "stairwell {:.3} s against a door's {:.3} s",
        middle[1],
        door[1]
    );
    let ratio = edge[1] / border[1];
    assert!(
        (1.0 / 1.5..=1.5).contains(&ratio),
        "stairwell at the edge {:.3} s against one open border's {:.3} s",
        edge[1],
        border[1]
    );
    assert!(
        spread(&edge) <= 0.11,
        "edge stairwell seconds across tick lengths: {edge:?}"
    );
    assert!(
        spread(&middle) <= 0.12,
        "middle stairwell seconds across tick lengths: {middle:?}"
    );
}

// Venting up into space through one open pair is about as fast as through a one-tile hole in
// the hull, and the space level above stays all space and settled.
#[test]
fn vent_up_to_space_like_a_hull_hole() {
    let tick = 0.15f32;
    let settings = AirSettings::flux_for(AirScales::FASTEST_BREACH, tick);

    let hull = Stack::new(1, settings);
    let room = hull.room((10, 10), (10, 10), 0, &air());
    hull.set(20, 15, 0, &Tile::new());
    let hole = seconds_to(&hull, tick, 0.1, |s| s.moles(0, &room));

    let mut up = Stack::new(2, settings);
    up.link(0);
    let room = up.room((10, 10), (10, 10), 0, &air());
    up.open(15, 15, 0);
    let start = up.moles(0, &room);
    let mut last = 1.0f64;
    let mut seconds = None;
    for t in 1..=3000 {
        up.tick();
        up.with_level(1, |level| {
            assert!(
                level.is_settled(),
                "tick {t}: the space level is not settled"
            );
            for i in 0..MAP_SIZE * MAP_SIZE {
                let tile = level.get_tile(i);
                assert!(tile.mode == AtmosMode::Space && tile.gases.moles() == 0.0);
            }
        });
        let now = up.moles(0, &room) / start;
        if now <= 0.1 {
            let part = (last / 0.1).ln() / (last / now).ln();
            seconds = Some((t as f64 - 1.0 + part) * tick as f64);
            break;
        }
        last = now;
    }
    let seconds = seconds.expect("never vented to 10 %");
    println!("VENT\thull hole {hole:.3} s\tup through a pair {seconds:.3} s");
    let ratio = seconds / hole;
    assert!(
        (1.0 / 1.5..=1.5).contains(&ratio),
        "venting up {seconds:.3} s against a hull hole's {hole:.3} s"
    );
}

/// Two stacked sealed rooms with different gases and temperatures, joined by four pairs.
fn mixed_stack(tick_seconds: f32) -> Stack {
    let mut stack = Stack::new(
        2,
        AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds),
    );
    stack.link(0);
    let nd = AtmosMode::NoDecay;
    // No fuel anywhere, so no reaction takes a share.
    stack.room(
        (10, 10),
        (10, 10),
        0,
        &gas_tile(nd, &[(GAS_N2, 80.0), (GAS_O2, 5.0)], 320.0),
    );
    stack.room(
        (10, 10),
        (10, 10),
        1,
        &gas_tile(nd, &[(GAS_CO2, 60.0), (GAS_O2, 10.0)], 250.0),
    );
    // A hot corner upstairs, so heat has to cross too.
    stack.set(18, 18, 1, &gas_tile(nd, &[(GAS_CO2, 30.0)], 600.0));
    for (x, y) in [(11, 11), (15, 15), (18, 12), (12, 18)] {
        stack.open(x, y, 0);
    }
    stack
}

// Every gas and the energy are conserved across the levels, at one substep per tick and at two.
#[test]
fn two_levels_conserve_every_gas_and_energy() {
    for tick in [0.15f32, 0.25] {
        let stack = mixed_stack(tick);
        let (gases0, energy0) = stack.totals();
        for _ in 0..300 {
            stack.tick();
        }
        let (gases, energy) = stack.totals();
        for gas in 0..GAS_COUNT {
            let drift = (gases[gas] - gases0[gas]).abs() / gases0[gas].max(1.0);
            assert!(drift <= 1e-5, "{tick} s: gas {gas} drifted {drift:e}");
        }
        let drift = (energy - energy0).abs() / energy0;
        assert!(drift <= 1e-5, "{tick} s: energy drifted {drift:e}");
        // And it did mix: CO2 came down, N2 went up.
        let co2_down = stack.with_level(0, |l| l.get_tile(index(13, 13)).gases.co2());
        let n2_up = stack.with_level(1, |l| l.get_tile(index(13, 13)).gases.n2());
        assert!(
            co2_down > 1.0 && n2_up > 1.0,
            "{tick} s: {co2_down} CO2 down, {n2_up} N2 up"
        );
    }
}

/// A room of air below and an empty room above, joined by two pairs, ticked until air crossed.
fn crossing_stack() -> (Stack, Vec<usize>) {
    let mut stack = Stack::new(2, AirSettings::flux(AirScales::FASTEST_BREACH));
    stack.link(0);
    stack.room((10, 10), (10, 10), 0, &air());
    let high = stack.room((10, 10), (10, 10), 1, &vacuum());
    stack.open(12, 12, 0);
    stack.open(17, 17, 0);
    for _ in 0..5 {
        stack.tick();
    }
    assert!(
        stack.moles(1, &high) > 100.0,
        "no air crossed before the pair closed"
    );
    (stack, high)
}

/// A labelled way to close a pair.
type Case = (&'static str, fn(&mut Stack));

// A pair closed from either side (a hatch built over the stairwell, or one bit cleared), or a
// link taken back from either end, carries nothing: from then on both levels tick bit for bit
// as levels without any bits or links.
#[test]
fn closed_pair_carries_nothing() {
    let pairs = [(12, 12), (17, 17)];
    let cases: [Case; 5] = [
        ("hatch: both bits cleared", |s| {
            for (x, y) in [(12, 12), (17, 17)] {
                s.set_bit(x, y, 0, AirtightDirections::OPEN_UP, false);
                s.set_bit(x, y, 1, AirtightDirections::OPEN_DOWN, false);
            }
        }),
        ("lower tile no longer open up", |s| {
            for (x, y) in [(12, 12), (17, 17)] {
                s.set_bit(x, y, 0, AirtightDirections::OPEN_UP, false);
            }
        }),
        ("upper tile no longer open down", |s| {
            for (x, y) in [(12, 12), (17, 17)] {
                s.set_bit(x, y, 1, AirtightDirections::OPEN_DOWN, false);
            }
        }),
        ("link taken back from the lower end", |s| {
            s.links[0].above = None
        }),
        ("link taken back from the upper end", |s| {
            s.links[1].below = None
        }),
    ];
    for (name, close) in cases {
        let (mut closed, high) = crossing_stack();
        close(&mut closed);
        let (mut plain, _) = crossing_stack();
        plain.unlink_all();
        for (x, y) in pairs {
            plain.set_bit(x, y, 0, VERTICAL, false);
            plain.set_bit(x, y, 1, VERTICAL, false);
        }
        // More air below, so a leak would show.
        for stack in [&closed, &plain] {
            for (x, y) in pairs {
                stack.add_gas(x, y, 0, GAS_N2, 500.0);
            }
        }
        let high_before = closed.moles(1, &high);
        for t in 0..20 {
            let (a, b) = (closed.tick(), plain.tick());
            assert_eq!(a, b, "{name}, tick {t}: reports");
            if let Some(at) = first_difference(&closed, &plain) {
                panic!("{name}, tick {t}: differs at {at}");
            }
        }
        // The upper room still mixes inside itself, but holds what it had.
        let high_after = closed.moles(1, &high);
        assert!(
            (high_after - high_before).abs() <= 1e-3 * high_before,
            "{name}: upper room {high_before} -> {high_after}"
        );
    }
}

// A frozen level takes no part: its partner below ticks bit for bit as an unlinked level next to
// a frozen one.
#[test]
fn frozen_level_blocks_vertical_flow() {
    let build = |linked: bool| {
        let mut stack = Stack::new(2, AirSettings::flux(AirScales::FASTEST_BREACH));
        stack.room((10, 10), (10, 10), 0, &air());
        stack.room((10, 10), (10, 10), 1, &vacuum());
        if linked {
            stack.link(0);
            stack.open(15, 15, 0);
        }
        stack.with_level(1, |level| level.set_frozen(true));
        stack
    };
    let (linked, plain) = (build(true), build(false));
    for t in 0..20 {
        assert_eq!(linked.tick(), plain.tick(), "tick {t}: reports");
        if let Some(at) = first_difference(&linked, &plain) {
            panic!("tick {t}: differs at {at}");
        }
    }
    assert_eq!(linked.get(15, 15, 1).gases.moles(), 0.0);
}

// Plasma that crosses the visibility threshold on the upper tile only by coming up through the
// pair is reported in the tick it crossed: the joint flow runs before each level's post-process.
#[test]
fn vertical_flow_is_reported_in_the_same_tick() {
    let mut stack = Stack::new(2, AirSettings::flux(AirScales::FASTEST_BREACH));
    stack.link(0);
    stack.room((10, 10), (10, 10), 0, &air());
    stack.room((10, 10), (10, 10), 1, &air());
    stack.set(
        15,
        15,
        0,
        &gas_tile(AtmosMode::Sealed, &[(GAS_PLASMA, 300.0)], T20C),
    );
    stack.open(15, 15, 0);
    let upper = (16i16, 16i16, 2i16);
    for t in 0..30 {
        let before = stack.get(15, 15, 1).gases.plasma();
        let report = stack.tick();
        let after = stack.get(15, 15, 1).gases.plasma();
        let crossed =
            (before >= TOXINS_MIN_VISIBILITY_MOLES) != (after >= TOXINS_MIN_VISIBILITY_MOLES);
        if crossed {
            let reasons = report
                .iter()
                .find(|r| r.0 == upper)
                .map(|r| r.1)
                .unwrap_or(0);
            assert!(
                reasons & ReasonFlags::DISPLAY.bits() != 0,
                "tick {t}: plasma {before} -> {after} upstairs, reported {reasons:#x}"
            );
            return;
        }
    }
    panic!("plasma never became visible upstairs");
}

// A room with a hole drains to nothing on a linked level too, while the solve goes on for a
// breached hall below: a shaft elsewhere links the levels, so both are solved as one group.
#[test]
fn breached_room_drains_on_linked_levels() {
    let breach = AirScales {
        breach: 0.5,
        ..AirScales::DEFAULT
    };
    let mut stack = Stack::new(2, AirSettings::flux_for(breach, 0.1));
    stack.link(0);
    stack.room((20, 60), (80, 3), 0, &air());
    stack.set(19, 61, 0, &Tile::new());
    for z in 0..2 {
        stack.room((80, 80), (2, 2), z, &air());
    }
    stack.open(80, 80, 0);
    let room = stack.room((20, 20), (20, 20), 1, &air());
    stack.set(19, 30, 1, &Tile::new());

    for tick in 1..=350 {
        stack.tick();
        if stack.moles(1, &room) == 0.0 {
            println!("GROUPDRAINED\t{tick}");
            return;
        }
    }
    panic!("{} mol left", stack.moles(1, &room));
}

// Three levels stacked, two stairwells at different places: the air of the bottom room reaches
// the top one through the middle, all three end within 10 % of each other, and nothing is lost.
#[test]
fn three_level_group() {
    let mut stack = Stack::new(3, AirSettings::flux(AirScales::FASTEST_BREACH));
    stack.link(0);
    stack.link(1);
    let rooms: Vec<Vec<usize>> = (0..3)
        .map(|z| {
            let fill = if z == 0 { air() } else { vacuum() };
            stack.room((10, 10), (8, 8), z, &fill)
        })
        .collect();
    stack.open(11, 11, 0);
    stack.open(16, 16, 1);
    let (gases0, energy0) = stack.totals();
    let mut done = None;
    for t in 1..=600 {
        stack.tick();
        let p: Vec<f64> = (0..3).map(|z| stack.mean_pressure(z, &rooms[z])).collect();
        let mean = p.iter().sum::<f64>() / 3.0;
        if p.iter().all(|&v| (v - mean).abs() <= 0.1 * mean) {
            done = Some(t);
            break;
        }
    }
    let t = done.expect("the three rooms never came within 10 %");
    println!("THREE\twithin 10 % after {t} ticks");
    let (gases, energy) = stack.totals();
    for gas in 0..GAS_COUNT {
        assert!(
            (gases[gas] - gases0[gas]).abs() <= 1e-5 * gases0[gas].max(1.0),
            "gas {gas}"
        );
    }
    assert!((energy - energy0).abs() <= 1e-5 * energy0, "energy");
}

// A linked level is dense on both buffers and stays dense after it settles; unlinked
// again, it takes its store by its chunks, as the unlinked level beside it does.
#[test]
fn linked_level_stays_dense() {
    let mut stack = Stack::new(3, AirSettings::flux(AirScales::FASTEST_BREACH));
    stack.link(0);
    let kinds = |stack: &Stack| {
        let mut kinds = Vec::new();
        for buffer in [stack.buffers.get_active(), stack.buffers.get_inactive()] {
            let levels = buffer.read().unwrap();
            kinds.push(
                (0..3)
                    .map(|z| levels.0[z].read().unwrap().store_kind())
                    .collect::<Vec<_>>(),
            );
        }
        kinds
    };
    let (dense, sparse) = (StoreKind::Dense, StoreKind::Sparse);
    for _ in 0..3 * SPARSE_CHECK_TICKS {
        stack.tick();
    }
    stack.with_level(0, |level| assert!(level.is_settled()));
    assert_eq!(kinds(&stack), vec![vec![dense, dense, sparse]; 2]);
    stack.unlink_all();
    for _ in 0..3 * SPARSE_CHECK_TICKS {
        stack.tick();
    }
    assert_eq!(kinds(&stack), vec![vec![sparse; 3]; 2]);
}

// Cost of a linked group against the same levels unlinked, on this layout: two full
// levels, air below and CO2 above, 630 open pairs in a 30x21 block. Prints the median tick of the
// group (one thread) and of the two levels ticked one after the other (unlinked; `tick` would run
// them on two threads, so its wall is about the slower one), each over 35 ticks after 5 warm-up.
#[test]
#[ignore]
fn group_cost() {
    let build = |linked: bool, breach: bool| {
        let mut stack = Stack::new(2, AirSettings::flux(AirScales::FASTEST_BREACH));
        stack.room(
            (1, 1),
            (MAP_SIZE as i32 - 2, MAP_SIZE as i32 - 2),
            0,
            &air(),
        );
        stack.room(
            (1, 1),
            (MAP_SIZE as i32 - 2, MAP_SIZE as i32 - 2),
            1,
            &gas_tile(AtmosMode::Sealed, &[(GAS_CO2, 103.95)], T20C),
        );
        if linked {
            stack.link(0);
            for x in 100..130 {
                for y in 100..121 {
                    stack.open(x, y, 0);
                }
            }
        }
        if breach {
            for z in 0..2 {
                stack.set(0, 60, z, &Tile::new());
                stack.set(MAP_SIZE as i32 - 1, 190, z, &Tile::new());
                stack.set(60, 0, z, &Tile::new());
            }
        }
        stack
    };
    for breach in [false, true] {
        for linked in [false, true] {
            let stack = build(linked, breach);
            let mut ms = Vec::new();
            for t in 0..40 {
                let start = Instant::now();
                stack.tick();
                if t >= 5 {
                    ms.push(start.elapsed().as_secs_f64() * 1000.0);
                }
            }
            ms.sort_by(f64::total_cmp);
            println!(
                "GROUP_COST\tbreach={breach}\tlinked={linked}\tmedian {:.2} ms\tmin {:.2}\tmax {:.2}",
                ms[ms.len() / 2],
                ms[0],
                ms[ms.len() - 1]
            );
        }
    }
}

// Under the legacy model a linked group runs each level on its own, as unlinked levels do: a
// linked stack with open pairs ticks bit for bit like the same stack unlinked, and nothing
// crosses.
#[test]
fn legacy_model_ignores_links() {
    simulate::flow_order::FIXED.set(true);
    let build = |linked: bool| {
        let mut stack = Stack::new(2, AirSettings::legacy());
        if linked {
            stack.link(0);
        }
        stack.room((10, 10), (10, 10), 0, &air());
        let high = stack.room((10, 10), (10, 10), 1, &vacuum());
        stack.open(15, 15, 0);
        stack.open(19, 12, 0);
        (stack, high)
    };
    let ((linked, high), (plain, _)) = (build(true), build(false));
    for t in 0..20 {
        assert_eq!(linked.tick(), plain.tick(), "tick {t}: reports");
        if let Some(at) = first_difference(&linked, &plain) {
            panic!("tick {t}: differs at {at}");
        }
    }
    assert_eq!(linked.moles(1, &high), 0.0, "air crossed under legacy");
}

/// Two 10x10 rooms at the same pressure and temperature, N2 in `a` and CO2 in `b`, that touch at
/// one tile pair: stacked with a stairwell at (19, 15) when `vertical`, else side by side with one
/// open border between (19, 15) and (20, 15), the stairwell's horizontal twin (`b` mirrored, so
/// every tile keeps its colour). Returns the stack and each room's level and cells.
fn mixing_twin(vertical: bool, tick_seconds: f32) -> (Stack, Room, Room) {
    let settings = AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds);
    let nd = AtmosMode::NoDecay;
    let n2 = gas_tile(nd, &[(GAS_N2, 100.0)], T20C);
    let co2 = gas_tile(nd, &[(GAS_CO2, 100.0)], T20C);
    if vertical {
        let mut stack = Stack::new(2, settings);
        stack.link(0);
        let a = stack.room((10, 10), (10, 10), 0, &n2);
        let b = stack.room((10, 10), (10, 10), 1, &co2);
        stack.open(19, 15, 0);
        return (stack, (0, a), (1, b));
    }
    let stack = Stack::new(1, settings);
    let both = stack.room((10, 10), (20, 10), 0, &n2);
    let (a, b): (Vec<usize>, Vec<usize>) = both.into_iter().partition(|&i| i / MAP_SIZE < 20);
    for &i in &b {
        stack.set((i / MAP_SIZE) as i32, (i % MAP_SIZE) as i32, 0, &co2);
    }
    for y in 10..20 {
        if y != 15 {
            stack.with_level(0, |level| {
                level
                    .get_tile_mut(index(19, y))
                    .airtight_directions
                    .insert(AirtightDirections::EAST)
            });
        }
    }
    (stack, (0, a), (0, b))
}

/// A room: its level and cells.
type Room = (usize, Vec<usize>);

/// Moles of `gas` in a room.
fn gas_in(stack: &Stack, (z, cells): &Room, gas: usize) -> f64 {
    stack.with_level(*z, |level| {
        cells
            .iter()
            .map(|&i| level.get_tile(i).gases.values[gas] as f64)
            .sum()
    })
}

// In a tick of two substeps, a stairwell's second mixing starts from the air the first one left on
// both tiles, as a border on a level does: two rooms of one pressure and different gases mix
// through a stairwell tick for tick like through its horizontal twin.
#[test]
fn stairwell_mixes_like_a_border_in_later_substeps() {
    let tick = 0.25f32;
    let substeps = AirSettings::flux_for(AirScales::FASTEST_BREACH, tick).substeps;
    assert!(substeps >= 2, "{tick} s runs {substeps} substep(s)");
    let (up, up_a, up_b) = mixing_twin(true, tick);
    let (side, side_a, side_b) = mixing_twin(false, tick);
    let mut worst = 0.0f64;
    for t in 1..=10 {
        up.tick();
        side.tick();
        for (gas, (u, s)) in [(GAS_CO2, (&up_a, &side_a)), (GAS_N2, (&up_b, &side_b))] {
            let (vertical, horizontal) = (gas_in(&up, u, gas), gas_in(&side, s, gas));
            assert!(
                horizontal > 0.1,
                "tick {t}: only {horizontal} mol of gas {gas} crossed"
            );
            let off = (vertical / horizontal - 1.0).abs();
            println!("MIXTWIN\ttick {t}\tgas {gas}\tvertical {vertical:.6}\thorizontal {horizontal:.6}\toff {off:e}");
            worst = worst.max(off);
        }
    }
    assert!(
        worst <= 1e-3,
        "vertical mixing off its horizontal twin by {worst:e}"
    );
}

// A hot room upstairs fills an empty corridor on the colder level below through one stairwell
// with no pile-up: no corridor tile ever holds more than 1.05x the moles x temperature of the
// upper room's fullest tile, at every tick length; the corridor ends level with the room, and the
// gases and the energy are conserved (NoDecay tiles, so nothing cools on its own).
#[test]
fn hot_upper_room_fills_a_cold_corridor() {
    let nd = AtmosMode::NoDecay;
    for tick_seconds in [0.1f32, 0.15, 0.25] {
        let mut stack = Stack::new(
            2,
            AirSettings::flux_for(AirScales::FASTEST_BREACH, tick_seconds),
        );
        stack.link(0);
        let warm = gas_tile(nd, &[(GAS_N2, 80.0), (GAS_O2, 20.0)], 600.0);
        let upper = stack.room((10, 10), (5, 5), 1, &warm);
        let corridor = stack.room((10, 10), (30, 2), 0, &gas_tile(nd, &[], T20C));
        // A cold room elsewhere on the lower level, sealed off from the corridor.
        let cold = gas_tile(nd, &[(GAS_N2, 80.0), (GAS_O2, 20.0)], 150.0);
        stack.room((10, 40), (10, 10), 0, &cold);
        stack.open(11, 11, 0);
        let (gases0, energy0) = stack.totals();
        let fill = |z: usize, i: usize| {
            stack.with_level(z, |level| {
                let tile = level.get_tile(i);
                tile.gases.moles() as f64 * tile.temperature() as f64
            })
        };
        let mut worst = 0.0f64;
        for _ in 0..400 {
            stack.tick();
            let top = upper.iter().map(|&i| fill(1, i)).fold(0.0f64, f64::max);
            for &i in &corridor {
                worst = worst.max(fill(0, i) / top);
            }
        }
        let (gases, energy) = stack.totals();
        let gas_drift = (0..GAS_COUNT)
            .map(|gas| (gases[gas] - gases0[gas]).abs() / gases0[gas].max(1.0))
            .fold(0.0f64, f64::max);
        let energy_drift = (energy - energy0).abs() / energy0;
        let (high, low) = (
            stack.mean_pressure(1, &upper),
            stack.mean_pressure(0, &corridor),
        );
        println!(
            "CORRIDOR\t{tick_seconds} s\tworst {worst:.4}\tupper {high:.2} corridor {low:.2} kPa\tgas drift {gas_drift:e}\tenergy drift {energy_drift:e}"
        );
        assert!(
            worst <= 1.05,
            "{tick_seconds} s: a corridor tile piled up to {worst:.3}x the room"
        );
        assert!(
            (high - low).abs() <= 0.05 * high,
            "{tick_seconds} s: upper room {high:.2} kPa, corridor {low:.2} kPa"
        );
        assert!(
            gas_drift <= 1e-5,
            "{tick_seconds} s: gas drifted {gas_drift:e}"
        );
        assert!(
            energy_drift <= 1e-5,
            "{tick_seconds} s: energy drifted {energy_drift:e}"
        );
    }
}

// The middle tile of a three-level shaft mixes through six borders, four on its level and one up
// and one down, all from the same start-of-substep air. N2 there among O2 tiles of the same
// pressure and temperature must not leave faster than it is there: each gas and the energy are
// conserved over a tick, and the N2 did spread. 0.150015 s still runs one substep, with the share
// capped at 0.2; 0.25 s runs two smaller ones.
#[test]
fn shaft_middle_mixes_through_six_borders_without_making_gas() {
    let nd = AtmosMode::NoDecay;
    let o2 = gas_tile(nd, &[(GAS_O2, 100.0)], T20C);
    let n2 = gas_tile(nd, &[(GAS_N2, 100.0)], T20C);
    let margin = AirSettings::flux_for(AirScales::FASTEST_BREACH, 0.150015);
    assert!(margin.substeps == 1 && margin.mixing_share == 0.2);
    for tick in [0.15f32, 0.150015, 0.25] {
        let settings = AirSettings::flux_for(AirScales::FASTEST_BREACH, tick);
        let mut stack = Stack::new(3, settings);
        stack.link(0);
        stack.link(1);
        for z in 0..3 {
            stack.room((10, 10), (3, 3), z, &o2);
        }
        stack.set(11, 11, 1, &n2);
        stack.open(11, 11, 0);
        stack.open(11, 11, 1);
        let (gases0, energy0) = stack.totals();
        stack.tick();
        let (gases, energy) = stack.totals();
        for gas in 0..GAS_COUNT {
            let drift = (gases[gas] - gases0[gas]).abs() / gases0[gas].max(1.0);
            assert!(
                drift <= 1e-5,
                "{tick} s: gas {gas} {} -> {} ({drift:e})",
                gases0[gas],
                gases[gas]
            );
        }
        let drift = (energy - energy0).abs() / energy0;
        assert!(drift <= 1e-5, "{tick} s: energy drifted {drift:e}");
        let n2_left = stack.get(11, 11, 1).gases.values[GAS_N2];
        assert!(
            n2_left < 50.0,
            "{tick} s: {n2_left} N2 still in the middle tile"
        );
    }
}

/// A linked pair's joint solve records the wind of the horizontal borders as a level does.
/// A room on the lower level vents through its east wall; the room above drains down through one
/// open pair. On the upper level the tiles beside the pair blow towards it from both sides, and on
/// the lower level the tile beside the hole blows into it.
#[test]
fn linked_levels_report_horizontal_wind() {
    let mut stack = Stack::new(
        2,
        AirSettings::flux_for(AirScales::DEFAULT, FLUX_TUNING_TICK_SECONDS),
    );
    stack.link(0);
    stack.room((10, 10), (10, 10), 0, &air());
    stack.room((10, 10), (10, 10), 1, &air());
    stack.set(20, 15, 0, &Tile::new());
    stack.open(14, 15, 0);
    for tick in 1..=8 {
        stack.tick();
        for z in 0..2 {
            stack.with_level(z, |level| assert!(level.is_dense(), "tick {tick} z{z}"));
        }
        // The drop in pressure reaches the pair first.
        if tick < 3 {
            continue;
        }
        let wind = |x: i32, y: i32, z: usize| stack.get(x, y, z).wind;
        assert!(
            wind(13, 15, 1)[AXIS_X] > 0.0,
            "tick {tick}: west of the pair"
        );
        assert!(
            wind(14, 15, 1)[AXIS_X] < 0.0,
            "tick {tick}: east of the pair"
        );
        assert!(
            wind(14, 15, 1)[AXIS_Y] < 0.0,
            "tick {tick}: north of the pair"
        );
        assert!(
            wind(19, 15, 0)[AXIS_X] > 0.0,
            "tick {tick}: beside the hole"
        );
    }
}

/// An environment in a linked pair's joint solve records the wind it blows, as on a level. A
/// vacuum room on the lower level, linked to a vacuum room above through one open pair, with an
/// exposed tile of air at its west wall: the environment blows into the cell east of it, so its +X
/// border has a wind into the room.
#[test]
fn linked_levels_report_environment_wind() {
    let mut stack = Stack::new(
        2,
        AirSettings::flux_for(AirScales::DEFAULT, FLUX_TUNING_TICK_SECONDS),
    );
    stack.link(0);
    stack.room((10, 10), (10, 10), 0, &vacuum());
    stack.room((10, 10), (10, 10), 1, &vacuum());
    stack.open(14, 15, 0);
    let id = stack.buffers.create_environment(air());
    let mut exposed = air();
    exposed.mode = AtmosMode::ExposedTo { environment_id: id };
    stack.set(10, 15, 0, &exposed);
    for tick in 1..=3 {
        stack.tick();
        for z in 0..2 {
            stack.with_level(z, |level| assert!(level.is_dense(), "tick {tick} z{z}"));
        }
        let wind = stack.get(10, 15, 0).wind;
        assert!(
            wind[AXIS_X] > 0.0,
            "tick {tick}: the environment's wind into the room is {wind:?}"
        );
    }
}
