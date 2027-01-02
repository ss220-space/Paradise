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

/// Runs a single tick of the atmospherics model, multi-threaded by Z level.
pub(crate) fn tick(buffers: &Buffers) -> ByondResult<()> {
    assert!(thread_priority::ThreadPriority::Min
        .set_for_current()
        .is_ok());

    let (prev, next) = buffers.read_both();

    let new_interesting_tiles: Bag<InterestingTile> = Bag::default();

    let result = THREAD_POOL.install(|| {
        (0..prev.0.len()).into_par_iter().try_for_each(|z| {
            tick_z_level(
                buffers,
                &prev.0[z],
                &next.0[z],
                z as i32,
                &new_interesting_tiles,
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
) -> ByondResult<()> {
    let environments;
    {
        let global_environments = buffers.environments.read().unwrap();
        environments = global_environments.clone().into_boxed_slice();
    }
    let prev = prev_atmos_lock.read().unwrap();
    let mut next = next_atmos_lock.write().unwrap();

    // Initialize the new frame as a copy of the old one.
    next.copy_from(&prev);

    if !prev.frozen {
        simulate::find_walls(&mut next);
        simulate::update_wind(&prev, &mut next);
        simulate::flow_air(&prev, &mut next)?;
        simulate::post_process(&prev, &mut next, &environments, new_interesting_tiles, z)?;

        next.active_pressure_chunks.clear();
    }

    Ok(())
}

// Yay, tests!
#[cfg(test)]
mod tests {
    use super::*;
    use crate::milla::constants::*;
    use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
    use std::sync::mpsc;
    use std::time::Duration;

    /// BYOND can add a level while a tick runs, and waits for the locks then.
    #[test]
    fn a_new_level_and_a_tick_never_wait_for_each_other() {
        let buffers: &'static Buffers = Box::leak(Box::new(Buffers::new()));
        let is_over: &'static AtomicBool = Box::leak(Box::new(AtomicBool::new(false)));
        buffers.init_to(0);
        let (done, all_done) = mpsc::channel();
        let ticks = done.clone();
        std::thread::spawn(move || {
            for _ in 0..200 {
                tick(buffers).unwrap();
            }
            is_over.store(true, Relaxed);
            ticks.send(()).unwrap();
        });
        std::thread::spawn(move || {
            while !is_over.load(Relaxed) {
                buffers.init_to(0);
            }
            done.send(()).unwrap();
        });
        for _ in 0..2 {
            let is_done = all_done.recv_timeout(Duration::from_secs(60));
            is_done.expect("both threads come to their end");
        }
    }

    /// The tick reads the active buffer and writes the other one, whichever of them is active.
    #[test]
    fn a_tick_goes_from_the_active_buffer_to_the_other() {
        let buffers = Buffers::new();
        buffers.init_to(0);
        for energy in [1.0, 2.0] {
            {
                let active = buffers.get_active().read().unwrap();
                let mut z_level = active.0[0].write().unwrap();
                z_level.frozen = true;
                z_level.get_tile_mut(0).thermal_energy = energy;
            }
            let other = buffers.get_inactive();
            tick(&buffers).unwrap();
            assert!(std::ptr::eq(buffers.get_active(), other));
            let active = other.read().unwrap();
            let z_level = active.0[0].read().unwrap();
            assert_eq!(z_level.get_tile(0).thermal_energy, energy);
        }
    }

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
}
