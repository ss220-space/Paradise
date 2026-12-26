//! What MILLA knows about air between z-levels: which tiles are open up and down, and which level
//! lies above and below which. DM computes both; MILLA stores them, and each tick solves the
//! levels linked from both ends as one group (`level_groups`, `flux::flow_group`): a tile open up
//! under a tile open down at the same x and y is one more border of the flux solve.
use crate::logging;
use crate::milla::constants::MAX_Z_LEVELS;
use crate::milla::conversion;
use crate::milla::model::*;
use meowtonin::{byond_fn, ByondError, ByondResult, ByondValue, FromByond, ToByond};
use std::error::Error;
use std::sync::RwLock;

/// The levels directly above and below one level, counted from 0, or None.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub(crate) struct LevelLinks {
    pub(crate) above: Option<usize>,
    pub(crate) below: Option<usize>,
}

/// The links of each level, indexed by level from 0; a level past the end has none.
/// Written from BYOND's thread whenever SSmapping links a level, so not tied to the buffers, and
/// kept by milla_reset: the links describe the map, not the air. A reader inside a tick should
/// copy what it needs once instead of holding the lock.
pub(crate) static LEVEL_LINKS: RwLock<Vec<LevelLinks>> = RwLock::new(Vec::new());

/// The levels one tick solves together: each chain of levels linked from both ends, bottom to top,
/// and every other level of the `levels` on its own. A link counts only when the level it names
/// is one of `levels`, is not the level itself, and names the level back; levels whose links form
/// a loop are each on their own. Every level is in exactly one group.
pub(crate) fn level_groups(links: &[LevelLinks], levels: usize) -> Vec<Vec<usize>> {
    let link = |z: usize| links.get(z).copied().unwrap_or_default();
    let above = |z: usize| {
        link(z)
            .above
            .filter(|&up| up < levels && up != z && link(up).below == Some(z))
    };
    let has_below = |z: usize| {
        link(z)
            .below
            .is_some_and(|down| down < levels && down != z && link(down).above == Some(z))
    };
    let mut grouped = vec![false; levels];
    let mut groups = Vec::new();
    for bottom in 0..levels {
        if has_below(bottom) {
            continue;
        }
        let mut chain = vec![bottom];
        grouped[bottom] = true;
        let mut top = bottom;
        while let Some(up) = above(top) {
            if grouped[up] {
                break;
            }
            grouped[up] = true;
            chain.push(up);
            top = up;
        }
        groups.push(chain);
    }
    // What is left has a level below it at every step down: a loop of links.
    for (z, &done) in grouped.iter().enumerate() {
        if !done {
            groups.push(vec![z]);
        }
    }
    groups
}

fn boxed_error(message: String) -> ByondError {
    ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(message))
}

/// A BYOND level number (from 1, with 0 or null for none) as a level counted from 0.
fn byond_to_level(value: &ByondValue) -> ByondResult<Option<i32>> {
    match conversion::byond_to_option_f32(value)? {
        None => Ok(None),
        Some(z) if z < 1.0 => Ok(None),
        Some(z) => Ok(Some(z as i32 - 1)),
    }
}

fn check_level(z: i32) -> ByondResult<usize> {
    if z < 0 || z >= MAX_Z_LEVELS {
        return Err(boxed_error(format!("Bad z-level {}", z + 1)));
    }
    Ok(z as usize)
}

/// BYOND API for telling MILLA which levels lie directly above and below a level.
/// Each is a z number, or 0 or null for none.
#[byond_fn]
fn milla_set_zlevel_links(
    byond_z: ByondValue,
    byond_above: ByondValue,
    byond_below: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let z = f32::from_byond(byond_z)? as i32 - 1;
    internal_set_zlevel_links(
        z,
        byond_to_level(&byond_above)?,
        byond_to_level(&byond_below)?,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of setting a level's links; levels count from 0.
pub(crate) fn internal_set_zlevel_links(
    z: i32,
    above: Option<i32>,
    below: Option<i32>,
) -> ByondResult<()> {
    let z = check_level(z)?;
    let links = LevelLinks {
        above: above.map(check_level).transpose()?,
        below: below.map(check_level).transpose()?,
    };
    let mut table = LEVEL_LINKS.write().unwrap();
    if table.len() <= z {
        table.resize(z + 1, LevelLinks::default());
    }
    table[z] = links;
    Ok(())
}

/// BYOND API for reading a level's links back: list(above, below), each a z number or 0.
#[byond_fn]
fn milla_get_zlevel_links(byond_z: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let z = f32::from_byond(byond_z)? as i32 - 1;
    let links = internal_get_zlevel_links(z)?;
    let as_byond = |level: Option<usize>| level.map_or(0.0, |l| (l + 1) as f32).to_byond();
    let list = [as_byond(links.above)?, as_byond(links.below)?];
    list.as_slice().to_byond()
}

/// Rust version of reading a level's links; levels count from 0.
pub(crate) fn internal_get_zlevel_links(z: i32) -> ByondResult<LevelLinks> {
    let z = check_level(z)?;
    Ok(LEVEL_LINKS
        .read()
        .unwrap()
        .get(z)
        .copied()
        .unwrap_or_default())
}

/// Sets whether a tile is open up and down. None leaves that bit as it is, so a caller that does
/// not know them (the four-sided airtight call) changes nothing here.
pub(crate) fn internal_set_tile_vertical(
    buffers: &Buffers,
    x: i32,
    y: i32,
    z: i32,
    open_up: Option<f32>,
    open_down: Option<f32>,
) -> ByondResult<()> {
    if open_up.is_none() && open_down.is_none() {
        return Ok(());
    }
    let active = buffers.get_active().read().unwrap();
    let level_lock = active
        .0
        .get(z as usize)
        .ok_or_else(|| boxed_error(format!("Bad z-level {}", z + 1)))?;
    let mut z_level = level_lock.try_write().map_err(|_| {
        boxed_error(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/..."
                .to_string(),
        )
    })?;
    let index = ZLevel::maybe_get_index(x, y)
        .ok_or_else(|| boxed_error(format!("Bad coordinates ({}, {}, {})", x + 1, y + 1, z + 1)))?;
    let mut tile = z_level.write_tile(index);
    if let Some(value) = open_up {
        tile.airtight_directions
            .set(AirtightDirections::OPEN_UP, value > 0.0);
    }
    if let Some(value) = open_down {
        tile.airtight_directions
            .set(AirtightDirections::OPEN_DOWN, value > 0.0);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::milla::api::internal_set_tile;
    use crate::milla::constants::*;
    use crate::milla::flux::{AirScales, AirSettings};
    use crate::milla::simulate;
    use crate::milla::tick::tick_level_group;
    use scc::Bag;

    const VERTICAL: AirtightDirections =
        AirtightDirections::OPEN_UP.union(AirtightDirections::OPEN_DOWN);

    /// Sets the four sides and the mode of a tile and its gases as (index, moles).
    fn set_tile(
        buffers: &Buffers,
        (x, y, z): (i32, i32, i32),
        airtight: Option<f32>,
        mode: Option<f32>,
        gases: &[(usize, f32)],
        temperature: Option<f32>,
    ) {
        let mut g = [None; GAS_COUNT];
        for &(i, v) in gases {
            g[i] = Some(v);
        }
        internal_set_tile(
            buffers,
            x,
            y,
            z,
            airtight,
            airtight,
            airtight,
            airtight,
            mode,
            None,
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

    fn vertical_bits(buffers: &Buffers, x: i32, y: i32, z: i32) -> AirtightDirections {
        let active = buffers.get_active().read().unwrap();
        let level = active.0[z as usize].read().unwrap();
        let index = ZLevel::maybe_get_index(x, y).unwrap();
        level.get_tile(index).airtight_directions
    }

    // The two bits round-trip through the API, None leaves them, and the four-sided writes
    // neither clear them nor are cleared by them.
    #[test]
    fn vertical_bits_round_trip() {
        let buffers = Buffers::new();
        buffers.init_to(1);
        let at = (3, 4, 1);
        assert_eq!(
            vertical_bits(&buffers, 3, 4, 1) & VERTICAL,
            AirtightDirections::empty()
        );

        internal_set_tile_vertical(&buffers, 3, 4, 1, Some(1.0), Some(0.0)).unwrap();
        assert_eq!(
            vertical_bits(&buffers, 3, 4, 1),
            AirtightDirections::OPEN_UP
        );

        set_tile(&buffers, at, Some(1.0), None, &[], None);
        let all_sides = AirtightDirections::NORTH
            | AirtightDirections::EAST
            | AirtightDirections::SOUTH
            | AirtightDirections::WEST;
        assert_eq!(
            vertical_bits(&buffers, 3, 4, 1),
            all_sides | AirtightDirections::OPEN_UP
        );

        internal_set_tile_vertical(&buffers, 3, 4, 1, None, Some(1.0)).unwrap();
        assert_eq!(vertical_bits(&buffers, 3, 4, 1), all_sides | VERTICAL);
        // milla_get_tile hands BYOND these bits as its first value: UP and DOWN are 16 and 32.
        assert_eq!(vertical_bits(&buffers, 3, 4, 1).bits(), 15 | 16 | 32);

        internal_set_tile_vertical(&buffers, 3, 4, 1, None, None).unwrap();
        assert_eq!(vertical_bits(&buffers, 3, 4, 1), all_sides | VERTICAL);

        internal_set_tile_vertical(&buffers, 3, 4, 1, Some(0.0), None).unwrap();
        set_tile(&buffers, at, Some(0.0), None, &[], None);
        assert_eq!(
            vertical_bits(&buffers, 3, 4, 1),
            AirtightDirections::OPEN_DOWN
        );

        assert!(
            internal_set_tile_vertical(&buffers, MAP_SIZE as i32, 0, 1, Some(1.0), None).is_err()
        );
        assert!(internal_set_tile_vertical(&buffers, 0, 0, 5, Some(1.0), None).is_err());
    }

    // Level links round-trip, a level never linked has none, and bad levels are refused.
    #[test]
    fn level_links_round_trip() {
        // Levels the other tests don't use; the table is global.
        internal_set_zlevel_links(11, Some(12), Some(10)).unwrap();
        internal_set_zlevel_links(12, None, Some(11)).unwrap();
        assert_eq!(
            internal_get_zlevel_links(11).unwrap(),
            LevelLinks {
                above: Some(12),
                below: Some(10)
            }
        );
        assert_eq!(
            internal_get_zlevel_links(12).unwrap(),
            LevelLinks {
                above: None,
                below: Some(11)
            }
        );
        assert_eq!(
            internal_get_zlevel_links(13).unwrap(),
            LevelLinks::default()
        );

        internal_set_zlevel_links(11, None, None).unwrap();
        assert_eq!(
            internal_get_zlevel_links(11).unwrap(),
            LevelLinks::default()
        );

        assert!(internal_set_zlevel_links(-1, None, None).is_err());
        assert!(internal_set_zlevel_links(MAX_Z_LEVELS, None, None).is_err());
        assert!(internal_set_zlevel_links(1, Some(MAX_Z_LEVELS), None).is_err());
        assert!(internal_get_zlevel_links(MAX_Z_LEVELS).is_err());
        internal_set_zlevel_links(12, None, None).unwrap();
    }

    /// A walled room of air with a fire and a breach to space on level 0, and a few air tiles in
    /// the open on level 1.
    fn build(buffers: &Buffers) {
        buffers.init_to(1);
        for x in 9..=20 {
            for y in 9..=20 {
                if x == 9 || x == 20 || y == 9 || y == 20 {
                    set_tile(buffers, (x, y, 0), Some(1.0), Some(1.0), &[], None);
                } else {
                    let air = [(GAS_O2, 21.83), (GAS_N2, 82.12)];
                    set_tile(buffers, (x, y, 0), Some(0.0), Some(1.0), &air, Some(T20C));
                }
            }
        }
        let fuel = [(GAS_O2, 40.0), (GAS_PLASMA, 20.0)];
        set_tile(buffers, (12, 12, 0), None, None, &fuel, Some(1000.0));
        // The breach: a hole in the east wall to space.
        set_tile(buffers, (20, 15, 0), Some(0.0), Some(0.0), &[], None);
        for x in 40..44 {
            set_tile(
                buffers,
                (x, 40, 1),
                Some(0.0),
                Some(1.0),
                &[(GAS_N2, 50.0)],
                Some(T20C),
            );
        }
    }

    /// Ticks both levels once in the groups `links` makes, as `tick` does, and flips; returns
    /// what was reported, sorted by place.
    fn tick_once(
        buffers: &Buffers,
        settings: &AirSettings,
        links: &[LevelLinks],
    ) -> Vec<((i16, i16, i16), u16, u32, u32)> {
        let interesting: Bag<InterestingTile> = Bag::default();
        {
            let prev = buffers.get_active().read().unwrap();
            let next = buffers.get_inactive().read().unwrap();
            for group in level_groups(links, prev.0.len()) {
                tick_level_group(buffers, &prev.0, &next.0, &group, &interesting, settings)
                    .unwrap();
            }
        }
        buffers.flip();
        let mut report: Vec<_> = interesting
            .into_iter()
            .map(|t| {
                (
                    t.coords.into(),
                    t.reasons.bits(),
                    t.wind_x.to_bits(),
                    t.wind_y.to_bits(),
                )
            })
            .collect();
        report.sort_by_key(|r| r.0);
        report
    }

    /// The first field where two tiles differ, ignoring the two vertical bits; floats must match
    /// bit for bit.
    fn tile_diff(a: &Tile, b: &Tile) -> Option<&'static str> {
        let bits = |v: f32| v.to_bits();
        if a.gases.values.map(bits) != b.gases.values.map(bits) {
            return Some("gases");
        }
        let floats = |t: &Tile| {
            [
                t.thermal_energy,
                t.wind[0],
                t.wind[1],
                t.innate_heat_capacity,
                t.hotspot_temperature,
                t.hotspot_volume,
                t.fuel_burnt,
                t.superconductivity.north,
                t.superconductivity.east,
                t.superconductivity.south,
                t.superconductivity.west,
                t.radiation_energy,
                t.hallucination_strength,
                t.nuclear_particles,
            ]
            .map(bits)
        };
        if floats(a) != floats(b) {
            return Some("heat, wind, hotspot or other floats");
        }
        if a.mode != b.mode {
            return Some("mode");
        }
        if a.wall != b.wall {
            return Some("wall");
        }
        if a.updates != b.updates {
            return Some("updates");
        }
        if a.condensation_record_wait != b.condensation_record_wait {
            return Some("condensation_record_wait");
        }
        if a.airtight_directions - VERTICAL != b.airtight_directions - VERTICAL {
            return Some("four sides");
        }
        None
    }

    // On levels that are not linked from both ends, setting the vertical bits on every 7th row of
    // a model, and flipping them on and off between ticks, leaves every tile's air, heat, wind
    // and interesting state bit for bit as in a model without them: the bits open nothing. With
    // no links, and with a link only level 0 gives. Under both air models.
    #[test]
    fn unlinked_levels_ignore_bits() {
        let one_sided = [
            LevelLinks {
                above: Some(1),
                below: None,
            },
            LevelLinks::default(),
        ];
        for links in [&[][..], &one_sided[..]] {
            unlinked_levels_ignore_bits_with(&AirSettings::legacy(), links);
            let flux = AirSettings::flux(AirScales::FASTEST_BREACH);
            unlinked_levels_ignore_bits_with(&flux, links);
        }
    }

    fn unlinked_levels_ignore_bits_with(settings: &AirSettings, links: &[LevelLinks]) {
        simulate::flow_order::FIXED.set(true);
        let plain = Buffers::new();
        let marked = Buffers::new();
        build(&plain);
        build(&marked);
        let mut reported = 0;
        for t in 0..40 {
            // Every tile open both ways on even ticks, closed again on odd ones, alternating up
            // and down by column.
            for z in 0..2 {
                for x in 0..MAP_SIZE as i32 {
                    for y in (0..MAP_SIZE as i32).step_by(7) {
                        let on = if (t + x) % 2 == 0 { 1.0 } else { 0.0 };
                        internal_set_tile_vertical(&marked, x, y, z, Some(on), Some(1.0 - on))
                            .unwrap();
                    }
                }
            }
            let plain_report = tick_once(&plain, settings, &[]);
            let marked_report = tick_once(&marked, settings, links);
            let when = format!("tick {t}");
            assert_eq!(plain_report, marked_report, "{when}: interesting tiles");
            reported += plain_report.len();
            for (a, b) in [
                (plain.get_active(), marked.get_active()),
                (plain.get_inactive(), marked.get_inactive()),
            ] {
                let a = a.read().unwrap();
                let b = b.read().unwrap();
                for z in 0..2 {
                    let la = a.0[z].read().unwrap();
                    let lb = b.0[z].read().unwrap();
                    assert_eq!(la.is_frozen(), lb.is_frozen(), "{when}: z{z} frozen");
                    for index in 0..MAP_SIZE * MAP_SIZE {
                        if let Some(field) = tile_diff(la.get_tile(index), lb.get_tile(index)) {
                            panic!(
                                "{when}: z{z} ({}, {}) differs in {field}",
                                index / MAP_SIZE,
                                index % MAP_SIZE
                            );
                        }
                    }
                }
            }
        }
        // The model did move air: the fire and the breach were reported.
        assert!(
            reported > 40,
            "only {reported} interesting tiles over the run"
        );
        // And the bits were really there on the last tick.
        let active = marked.get_active().read().unwrap();
        let level = active.0[0].read().unwrap();
        let index = ZLevel::maybe_get_index(0, 0).unwrap();
        assert!(level
            .get_tile(index)
            .airtight_directions
            .intersects(VERTICAL));
    }
}
