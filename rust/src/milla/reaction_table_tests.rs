//! Every reaction scenario's gases and temperature after one game second, pinned in a
//! table that names what moved. The scenarios are flux.rs's `reaction_scenarios()` plus the
//! three `every_reaction_scales_in_one_tick` adds and four of its own, each alone in a walled 1x1 room, run at 0.1 s ticks (the
//! live air cycle) and at 0.25 s ticks (the reference tick), under the flux and the legacy air
//! model. Both models must give the pinned row: a sealed 1x1 room has no flow, so only the
//! reactions and the sealed-tile cooling move anything.
//!
//! The test prints every row it measured as `PINNED_ROW\t<row>`, in the table's own syntax, before
//! it compares (`--nocapture` shows them), so an intended change regenerates the whole table from
//! one run. The pinned values come from that print, never typed by hand.
use crate::milla::constants::*;
use crate::milla::flux::{AirModel, AirScales, AirSettings};
use crate::milla::model::*;
use crate::milla::tick::tick_z_level;
use scc::Bag;

/// The tick lengths each scenario is pinned at: the live air cycle and the reference tick.
const TICKS: [f32; 2] = [0.1, 0.25];

/// Game time each scenario runs for, in seconds.
const RUN_SECONDS: f32 = 1.0;

/// Largest relative difference from a pinned value that still passes.
const RELATIVE_TOLERANCE: f64 = 1e-5;

/// Smallest tolerance, in moles or kelvin, so a gas pinned at 0 may hold float dust.
const ABSOLUTE_TOLERANCE: f64 = 1e-6;

/// The names the table uses for the gases, by gas index.
const GAS_NAMES: [&str; GAS_COUNT] = [
    "o2",
    "co2",
    "n2",
    "plasma",
    "n2o",
    "agent_b",
    "hydrogen",
    "water_vapor",
    "tritium",
    "bz",
    "pluoxium",
    "miasma",
    "freon",
    "nitrium",
    "healium",
    "proto_nitrate",
    "zauker",
    "halon",
    "helium",
    "antinoblium",
    "hyper_noblium",
];

/// The quantity name of a tile's temperature in the table.
const TEMPERATURE: &str = "temperature";

/// One pinned result: scenario, tick length in seconds, then every gas the tile held at the start
/// or holds after `RUN_SECONDS` (0 when used up) and its temperature then. A gas left out is
/// pinned at 0.
type Row = (&'static str, f32, &'static [(&'static str, f32)]);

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

fn wall() -> Tile {
    let mut tile = Tile::new();
    tile.mode = AtmosMode::Sealed;
    tile.airtight_directions = AirtightDirections::NORTH
        | AirtightDirections::EAST
        | AirtightDirections::SOUTH
        | AirtightDirections::WEST;
    tile
}

fn index(x: i32, y: i32) -> usize {
    ZLevel::maybe_get_index(x, y).unwrap()
}

/// One Z level, all space except the rooms a test puts on it.
struct Map {
    buffers: Buffers,
    settings: AirSettings,
}

impl Map {
    fn new(settings: AirSettings) -> Self {
        let buffers = Buffers::new();
        buffers.init_to(0);
        Map { buffers, settings }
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
    fn room(&self, x0: i32, y0: i32, w: i32, h: i32, fill: &Tile) {
        for x in x0 - 1..=x0 + w {
            for y in y0 - 1..=y0 + h {
                if x >= x0 && x < x0 + w && y >= y0 && y < y0 + h {
                    self.set(x, y, fill);
                } else {
                    self.set(x, y, &wall());
                }
            }
        }
    }

    /// One full tick, as MILLA runs it.
    fn tick(&self) {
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
    }
}

/// The scenarios: flux.rs's `reaction_scenarios()`, in its order, then the adds of
/// `every_reaction_scales_in_one_tick` under their own names, then four that hold a rate cap or an
/// energy the others leave unchecked (their gas runs out within the second, or the term is 0 or
/// below the tolerance there).
fn scenarios() -> Vec<(&'static str, Tile)> {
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
        (
            "healium_bulk",
            gas_tile(nd, &[(GAS_BZ, 1000.0), (GAS_FREON, 1000.0)], 100.0),
        ),
        (
            "pn_formation_bulk",
            gas_tile(nd, &[(GAS_PLUOXIUM, 300.0), (GAS_HYDROGEN, 1000.0)], 6000.0),
        ),
        (
            "plasma_oxygen_lean",
            gas_tile(nd, &[(GAS_PLASMA, 1000.0), (GAS_O2, 10.0)], 1700.0),
        ),
        // Enough miasma that the sterilization rate cap, not the stock, limits every tick.
        (
            "miasma_bulk",
            gas_tile(nd, &[(GAS_MIASMA, 500.0), (GAS_N2, 50.0)], 500.0),
        ),
        // Enough zauker and nitrogen that the decomposition rate cap limits every tick.
        (
            "zauker_decomposition_bulk",
            gas_tile(nd, &[(GAS_ZAUKER, 500.0), (GAS_N2, 50.0)], 300.0),
        ),
        // Plasma over 3x the N2O, so part of the N2O decomposes and its energy counts.
        (
            "bz_formation_plasma_rich",
            gas_tile(nd, &[(GAS_N2O, 12.0), (GAS_PLASMA, 72.0)], 300.0),
        ),
        // One firing that uses up the hyper-noblium in a tile of little heat capacity, so the
        // energy it takes moves the temperature well past the tolerance.
        (
            "zauker_formation_lean",
            gas_tile(
                nd,
                &[(GAS_HYPER_NOBLIUM, 0.002), (GAS_NITRIUM, 0.3)],
                60000.0,
            ),
        ),
        // BZ slows noblium formation's tritium use and divides the energy it releases.
        (
            "noblium_bz",
            gas_tile(
                nd,
                &[(GAS_N2, 20.0), (GAS_TRITIUM, 10.0), (GAS_BZ, 5.0)],
                10.0,
            ),
        ),
        // Tritium and BZ equal beside 20 times the nitrogen: the rate cap limits noblium formation
        // just under the BZ-scaled tritium cap, and the tritium share, halved by BZ, sets the
        // tick's reaction scale.
        (
            "noblium_bz_tritium_lean",
            gas_tile(
                nd,
                &[(GAS_N2, 200.0), (GAS_TRITIUM, 10.0), (GAS_BZ, 10.0)],
                10.0,
            ),
        ),
        // Tritium under 1 % of the rate cap, the CO2 and twice the oxygen, so the tritium cap limits
        // pluoxium formation.
        (
            "pluoxium_tritium_lean",
            gas_tile(
                nd,
                &[(GAS_CO2, 20.0), (GAS_O2, 20.0), (GAS_TRITIUM, 0.02)],
                200.0,
            ),
        ),
        // Oxygen under 20x the halon and the temperature term, so the oxygen cap limits halon.
        (
            "halon_oxygen_lean",
            gas_tile(nd, &[(GAS_HALON, 10.0), (GAS_O2, 5.0)], 2000.0),
        ),
        // The BZ cap (20x the BZ, and BZ is at least 5) only limits nitrium formation above about
        // 300,000 K, with more than 100 moles each of tritium and nitrogen.
        (
            "nitrium_formation_bz_lean",
            gas_tile(
                nd,
                &[(GAS_TRITIUM, 200.0), (GAS_N2, 200.0), (GAS_BZ, 5.0)],
                400000.0,
            ),
        ),
    ]
}

/// Runs every scenario for `RUN_SECONDS` in ticks of `tick` s under `model`, each alone in a walled
/// 1x1 room, and returns each scenario's tile at the end.
fn run(model: AirModel, tick: f32, scenarios: &[(&str, Tile)]) -> Vec<Tile> {
    let settings = AirSettings {
        model,
        ..AirSettings::flux_for(AirScales::FASTEST_BREACH, tick)
    };
    let map = Map::new(settings);
    for (i, (_, tile)) in scenarios.iter().enumerate() {
        map.room(10 + 3 * i as i32, 10, 1, 1, tile);
    }
    for _ in 0..(RUN_SECONDS / tick).round() as usize {
        map.tick();
    }
    (0..scenarios.len())
        .map(|i| map.get(10 + 3 * i as i32, 10))
        .collect()
}

/// The table row for `end`, in the table's syntax: every gas `start` or `end` holds, then the
/// temperature.
fn table_row(name: &str, tick: f32, start: &Tile, end: &Tile) -> String {
    let mut values: Vec<String> = (0..GAS_COUNT)
        .filter(|&g| start.gases.values[g] != 0.0 || end.gases.values[g] != 0.0)
        .map(|g| format!("(\"{}\", {:?})", GAS_NAMES[g], end.gases.values[g]))
        .collect();
    values.push(format!("(\"{TEMPERATURE}\", {:?})", end.temperature()));
    format!("    (\"{name}\", {tick:?}, &[{}]),", values.join(", "))
}

/// Checks `end` against `row`; adds a line per value that moved to `failures`.
fn compare(row: &Row, model: &str, end: &Tile, failures: &mut Vec<String>) {
    let (name, tick, values) = *row;
    let pinned = |quantity: &str| {
        values
            .iter()
            .find(|(q, _)| *q == quantity)
            .map_or(0.0, |&(_, v)| v as f64)
    };
    let mut check = |quantity: &str, got: f64| {
        let expected = pinned(quantity);
        let tolerance = (RELATIVE_TOLERANCE * expected.abs()).max(ABSOLUTE_TOLERANCE);
        if !((got - expected).abs() <= tolerance) {
            failures.push(format!(
                "{name} at {tick} s ({model}): {quantity} expected {expected} got {got}"
            ));
        }
    };
    for (g, gas) in GAS_NAMES.iter().enumerate() {
        check(gas, end.gases.values[g] as f64);
    }
    check(TEMPERATURE, end.temperature() as f64);
    for (quantity, _) in values.iter() {
        if *quantity != TEMPERATURE && !GAS_NAMES.contains(quantity) {
            failures.push(format!("{name} at {tick} s: unknown quantity {quantity}"));
        }
    }
}

/// Every scenario's gases and temperature after one game second, at 0.1 s and 0.25 s ticks,
/// under both air models, match `PINNED` within a relative 1e-5. A failure lists each value that
/// moved as "scenario at tick (model): gas expected got".
#[test]
fn every_reaction_matches_its_pinned_table() {
    let scenarios = scenarios();
    let mut failures = Vec::new();
    for tick in TICKS {
        let flux = run(AirModel::Flux, tick, &scenarios);
        let legacy = run(AirModel::Legacy, tick, &scenarios);
        for (i, (name, start)) in scenarios.iter().enumerate() {
            println!("PINNED_ROW\t{}", table_row(name, tick, start, &flux[i]));
            let Some(row) = PINNED.iter().find(|r| r.0 == *name && r.1 == tick) else {
                failures.push(format!("{name} at {tick} s: no pinned row"));
                continue;
            };
            compare(row, "flux", &flux[i], &mut failures);
            compare(row, "legacy", &legacy[i], &mut failures);
        }
    }
    for (name, tick, _) in PINNED {
        if !TICKS.contains(tick) || !scenarios.iter().any(|(n, _)| n == name) {
            failures.push(format!("{name} at {tick} s: pinned, but no such scenario"));
        }
    }
    assert!(
        failures.is_empty(),
        "{} pinned reaction values moved:\n{}",
        failures.len(),
        failures.join("\n")
    );
}

/// What `every_reaction_matches_its_pinned_table` measured on `2d9426c800` (the rows of the scenarios
/// added after it on `eb1612d233`, with the same reaction code), from its own print. The two hydrogen rows hold the steam that waits
/// for its tile's next condensation report.
#[rustfmt::skip]
const PINNED: &[Row] = &[
    ("plasma", 0.1, &[("o2", 99.80476), ("co2", 0.3660538), ("plasma", 9.511928), ("water_vapor", 0.12201793), ("temperature", 1396.2518)]),
    ("plasma_hotspot", 0.1, &[("o2", 69.961174), ("co2", 0.07275724), ("n2", 300.0), ("plasma", 1.9029902), ("water_vapor", 0.024252417), ("temperature", 402.42593)]),
    ("plasma_supersaturated", 0.1, &[("o2", 99.97184), ("plasma", 0.46432447), ("water_vapor", 0.02185108), ("tritium", 0.013824476), ("temperature", 1585.2625)]),
    ("tritium", 0.1, &[("o2", 99.29687), ("water_vapor", 1.40625), ("tritium", 0.09375), ("temperature", 2432.0295)]),
    ("freon", 0.1, &[("o2", 19.908815), ("co2", 0.101317175), ("freon", 0.89868283), ("temperature", 18.175566)]),
    ("hydrogen", 0.1, &[("o2", 98.1265), ("hydrogen", 6.2530413), ("water_vapor", 2.2770362), ("temperature", 5315.246)]),
    ("n2o_breakdown", 0.1, &[("o2", 0.59457207), ("n2", 51.189156), ("n2o", 8.810857), ("temperature", 1684.1831)]),
    ("agent_b", 0.1, &[("o2", 1.9109305), ("co2", 48.164444), ("plasma", 4.7846355), ("agent_b", 9.9001465), ("water_vapor", 0.053841244), ("temperature", 1143.0432)]),
    ("nitrium_decomposition", 0.1, &[("n2", 50.40824), ("hydrogen", 0.40823644), ("nitrium", 9.5917635), ("temperature", 308.27347)]),
    ("halon", 0.1, &[("o2", 41.055893), ("pluoxium", 1.1180131), ("halon", 9.552794), ("temperature", 425.54425)]),
    ("pn_hydrogen", 0.1, &[("hydrogen", 179.8405), ("proto_nitrate", 20.079754), ("temperature", 284.72766)]),
    ("pn_tritium", 0.1, &[("hydrogen", 20.766312), ("tritium", 79.23369), ("proto_nitrate", 9.792336), ("temperature", 427.63486)]),
    ("pn_bz", 0.1, &[("n2", 1.9751289), ("plasma", 3.9502578), ("bz", 95.06218), ("proto_nitrate", 100.0), ("helium", 7.9005156), ("temperature", 281.44696)]),
    ("n2o_formation", 0.1, &[("o2", 0.0), ("n2", 0.0), ("n2o", 40.0), ("bz", 10.0), ("temperature", 393.33334)]),
    ("bz_formation", 0.1, &[("plasma", 19.600018), ("n2o", 19.800009), ("bz", 0.49997705), ("temperature", 313.4259)]),
    ("pluoxium", 0.1, &[("o2", 9.999997), ("co2", 0.0), ("hydrogen", 0.2), ("tritium", 0.79999995), ("pluoxium", 20.0), ("temperature", 114.301476)]),
    ("nitrium_formation", 0.1, &[("n2", 17.400122), ("tritium", 27.400122), ("bz", 9.870006), ("nitrium", 2.5998774), ("temperature", 1821.6318)]),
    ("freon_formation", 0.1, &[("co2", 9.399232), ("plasma", 8.798461), ("bz", 9.799743), ("freon", 2.0025644), ("temperature", 581.4718)]),
    ("noblium", 0.1, &[("n2", 18.741207), ("tritium", 9.370604), ("hyper_noblium", 0.12587926), ("temperature", 3502.1863)]),
    ("healium", 0.1, &[("bz", 9.090909), ("freon", 0.0), ("healium", 10.909091), ("temperature", 2243.75)]),
    ("zauker_formation", 0.1, &[("nitrium", 9.419015), ("zauker", 0.58098423), ("hyper_noblium", 0.9883804), ("temperature", 55399.22)]),
    ("pn_formation", 0.1, &[("hydrogen", 0.0), ("pluoxium", 9.0), ("proto_nitrate", 11.0), ("temperature", 5431.6665)]),
    ("antinoblium", 0.1, &[("n2", 99.77325), ("antinoblium", 5.2267594), ("temperature", 300.646)]),
    ("miasma", 0.1, &[("o2", 50.0), ("n2", 50.0), ("miasma", 0.0), ("temperature", 550.0)]),
    ("zauker_decomposition", 0.1, &[("o2", 15.0), ("n2", 85.0), ("zauker", 0.0), ("temperature", 2786.4998)]),
    ("sealed_cooling", 0.1, &[("o2", 50.0), ("temperature", 997.60114)]),
    ("healium_bulk", 0.1, &[("bz", 961.49414), ("freon", 576.4347), ("healium", 462.0712), ("temperature", 171.44781)]),
    ("pn_formation_bulk", 0.1, &[("hydrogen", 743.54456), ("pluoxium", 276.15756), ("proto_nitrate", 271.28217), ("temperature", 5655.1104)]),
    ("plasma_oxygen_lean", 0.1, &[("o2", 0.0), ("co2", 18.75), ("plasma", 975.0), ("water_vapor", 6.25), ("temperature", 2121.5847)]),
    ("miasma_bulk", 0.1, &[("o2", 94.36349), ("n2", 50.0), ("miasma", 405.63657), ("temperature", 517.157)]),
    ("zauker_decomposition_bulk", 0.1, &[("o2", 24.318855), ("n2", 106.744), ("zauker", 418.9371), ("temperature", 354.0205)]),
    ("bz_formation_plasma_rich", 0.1, &[("o2", 0.017015278), ("n2", 0.034030557), ("plasma", 71.90967), ("n2o", 11.920813), ("bz", 0.11289047), ("temperature", 302.115)]),
    ("zauker_formation_lean", 0.1, &[("nitrium", 0.2), ("zauker", 0.10000001), ("hyper_noblium", 0.0), ("temperature", 11324.323)]),
    ("noblium_bz", 0.1, &[("n2", 18.741207), ("tritium", 9.580402), ("bz", 5.0), ("hyper_noblium", 0.12587926), ("temperature", 619.55896)]),
    ("noblium_bz_tritium_lean", 0.1, &[("n2", 189.6987), ("tritium", 7.424675), ("bz", 10.0), ("hyper_noblium", 1.03013), ("temperature", 343.19434)]),
    ("pluoxium_tritium_lean", 0.1, &[("o2", 19.0), ("co2", 18.0), ("hydrogen", 0.02), ("tritium", 0.0), ("pluoxium", 2.0), ("temperature", 185.6336)]),
    ("halon_oxygen_lean", 0.1, &[("o2", 0.0), ("pluoxium", 0.625), ("halon", 9.75), ("temperature", 2106.4058)]),
    ("nitrium_formation_bz_lean", 0.1, &[("n2", 100.0), ("tritium", 100.0), ("bz", 0.0), ("nitrium", 100.0), ("temperature", 607500.06)]),
    ("plasma", 0.25, &[("o2", 99.81308), ("co2", 0.3504749), ("plasma", 9.5327), ("water_vapor", 0.11682496), ("temperature", 1379.0308)]),
    ("plasma_hotspot", 0.25, &[("o2", 69.96234), ("co2", 0.07063488), ("n2", 300.0), ("plasma", 1.90582), ("water_vapor", 0.02354496), ("temperature", 402.39966)]),
    ("plasma_supersaturated", 0.25, &[("o2", 99.97326), ("plasma", 0.46447703), ("water_vapor", 0.018856209), ("tritium", 0.016666772), ("temperature", 1581.0461)]),
    ("tritium", 0.25, &[("o2", 99.296875), ("water_vapor", 1.40625), ("tritium", 0.09375), ("temperature", 2432.0295)]),
    ("freon", 0.25, &[("o2", 19.8875), ("co2", 0.125), ("freon", 0.875), ("temperature", 9.525094)]),
    ("hydrogen", 0.25, &[("o2", 98.238556), ("hydrogen", 6.477106), ("water_vapor", 2.2953703), ("temperature", 5053.098)]),
    ("n2o_breakdown", 0.25, &[("o2", 0.58949083), ("n2", 51.178986), ("n2o", 8.821019), ("temperature", 1682.5955)]),
    ("agent_b", 0.25, &[("o2", 1.9079733), ("co2", 48.166004), ("plasma", 4.7886515), ("agent_b", 9.900375), ("water_vapor", 0.052837055), ("temperature", 1140.6259)]),
    ("nitrium_decomposition", 0.25, &[("n2", 50.40611), ("hydrogen", 0.40611145), ("nitrium", 9.593889), ("temperature", 308.23087)]),
    ("halon", 0.25, &[("o2", 41.230934), ("pluoxium", 1.0961335), ("halon", 9.561546), ("temperature", 425.0125)]),
    ("pn_hydrogen", 0.25, &[("hydrogen", 180.0), ("proto_nitrate", 20.0), ("temperature", 284.84848)]),
    ("pn_tritium", 0.25, &[("hydrogen", 44.117645), ("tritium", 55.882355), ("proto_nitrate", 9.558824), ("temperature", 551.4147)]),
    ("pn_bz", 0.25, &[("n2", 2.4107144), ("plasma", 4.821429), ("bz", 93.97321), ("proto_nitrate", 100.0), ("helium", 9.642858), ("temperature", 283.53793)]),
    ("n2o_formation", 0.25, &[("o2", 0.0), ("n2", 0.0), ("n2o", 40.0), ("bz", 10.0), ("temperature", 393.33334)]),
    ("bz_formation", 0.25, &[("plasma", 19.498596), ("n2o", 19.749298), ("bz", 0.6267548), ("temperature", 316.901)]),
    ("pluoxium", 0.25, &[("o2", 10.0), ("co2", 0.0), ("hydrogen", 0.19999999), ("tritium", 0.79999995), ("pluoxium", 20.0), ("temperature", 114.3015)]),
    ("nitrium_formation", 0.25, &[("n2", 17.408804), ("tritium", 27.408804), ("bz", 9.8704405), ("nitrium", 2.5911965), ("temperature", 1822.2654)]),
    ("freon_formation", 0.25, &[("co2", 9.371512), ("plasma", 8.743025), ("bz", 9.7905035), ("freon", 2.0949593), ("temperature", 574.2338)]),
    ("noblium", 0.25, &[("n2", 17.0), ("tritium", 8.5), ("hyper_noblium", 0.29999998), ("temperature", 5858.536)]),
    ("healium", 0.25, &[("bz", 9.090909), ("freon", 0.0), ("healium", 10.909091), ("temperature", 2243.75)]),
    ("zauker_formation", 0.25, &[("nitrium", 9.418144), ("zauker", 0.58185565), ("hyper_noblium", 0.98836285), ("temperature", 55392.855)]),
    ("pn_formation", 0.25, &[("hydrogen", 0.0), ("pluoxium", 9.0), ("proto_nitrate", 11.0), ("temperature", 5431.6665)]),
    ("antinoblium", 0.25, &[("n2", 99.77405), ("antinoblium", 5.225953), ("temperature", 300.64374)]),
    ("miasma", 0.25, &[("o2", 50.0), ("n2", 50.0), ("miasma", 0.0), ("temperature", 550.0)]),
    ("zauker_decomposition", 0.25, &[("o2", 15.0), ("n2", 85.0), ("zauker", 0.0), ("temperature", 2786.5)]),
    ("sealed_cooling", 0.25, &[("o2", 50.0), ("temperature", 997.6015)]),
    ("healium_bulk", 0.25, &[("bz", 964.9971), ("freon", 614.9678), ("healium", 420.03513), ("temperature", 161.18007)]),
    ("pn_formation_bulk", 0.25, &[("hydrogen", 750.28625), ("pluoxium", 276.52863), ("proto_nitrate", 265.68518), ("temperature", 5660.339)]),
    ("plasma_oxygen_lean", 0.25, &[("o2", 0.0), ("co2", 18.75), ("plasma", 975.0), ("water_vapor", 6.25), ("temperature", 2121.5847)]),
    ("miasma_bulk", 0.25, &[("o2", 92.623535), ("n2", 50.0), ("miasma", 407.37646), ("temperature", 516.8407)]),
    ("zauker_decomposition_bulk", 0.25, &[("o2", 24.0), ("n2", 106.0), ("zauker", 420.0), ("temperature", 353.18716)]),
    ("bz_formation_plasma_rich", 0.25, &[("o2", 0.017014764), ("n2", 0.03402953), ("plasma", 71.90962), ("n2o", 11.92078), ("bz", 0.11297749), ("temperature", 302.1156)]),
    ("zauker_formation_lean", 0.25, &[("nitrium", 0.2), ("zauker", 0.10000001), ("hyper_noblium", 0.0), ("temperature", 11324.323)]),
    ("noblium_bz", 0.25, &[("n2", 17.0), ("tritium", 9.0), ("bz", 5.0), ("hyper_noblium", 0.29999998), ("temperature", 1067.2565)]),
    ("noblium_bz_tritium_lean", 0.25, &[("n2", 179.0), ("tritium", 4.75), ("bz", 10.0), ("hyper_noblium", 2.1), ("temperature", 528.5581)]),
    ("pluoxium_tritium_lean", 0.25, &[("o2", 19.0), ("co2", 18.0), ("hydrogen", 0.02), ("tritium", 0.0), ("pluoxium", 2.0), ("temperature", 185.6336)]),
    ("halon_oxygen_lean", 0.25, &[("o2", 0.0), ("pluoxium", 0.625), ("halon", 9.75), ("temperature", 2106.4058)]),
    ("nitrium_formation_bz_lean", 0.25, &[("n2", 100.0), ("tritium", 100.0), ("bz", 0.0), ("nitrium", 100.0), ("temperature", 607500.06)]),
];
