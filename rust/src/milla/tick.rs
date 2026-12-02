use crate::milla::flux::{self, AirSettings};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::*;
use meowtonin::ByondError;
use meowtonin::ByondResult;
use rayon::prelude::*;
use scc::Bag;
use std::error::Error;
use std::sync::RwLock;
use thread_priority;

const TARGET_CAPACITY_FACTOR: usize = 2;

/// Runs a single tick of the atmospherics model, multi-threaded by Z level. `tick_seconds` is the
/// game time the tick covers; the flux model's speeds scale with it (clamped, see
/// `flux::clamp_tick_seconds`).
pub(crate) fn tick(buffers: &Buffers, tick_seconds: f32) -> ByondResult<()> {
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

    let result = THREAD_POOL.install(|| {
        (0..prev.0.len()).into_par_iter().try_for_each(|z| {
            tick_z_level(
                buffers,
                &prev.0[z],
                &next.0[z],
                z as i32,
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

    interesting_tiles.clear();
    interesting_tiles.extend(new_interesting_tiles);

    Ok(())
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
        return Ok(());
    }

    // Initialize the new frame as a copy of the old one.
    next.copy_from(&prev);

    if !prev.is_frozen() {
        if !next.walls_valid() {
            simulate::find_walls(&mut next);
        }
        flux::flow(&prev, &mut next, settings)?;
        let all_space = simulate::post_process(
            &prev,
            &mut next,
            &environments,
            new_interesting_tiles,
            z,
            settings.reaction_scale,
        )?;

        next.active_pressure_chunks.clear();
        next.mark_ticked(all_space);
    }

    Ok(())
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
        buffers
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
        cut_ticks_match_uncut_ticks_with(&AirSettings::flux(FLUX_VENT_CONDUCTANCE_DEFAULT));
    }

    fn cut_ticks_match_uncut_ticks_with(settings: &AirSettings) {
        simulate::flow_order::FIXED.set(true);
        let cut = new_model();
        let uncut = new_model();
        let mut skipped = [0usize; 4];
        let mut walls_reused = 0;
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
    }
}
