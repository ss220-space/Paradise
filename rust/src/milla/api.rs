use crate::logging;
use crate::milla::constants::*;
use crate::milla::conversion;
use crate::milla::flux::{self, AirModel, AirScales};
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::*;
use crate::milla::tick;
use crate::milla::vertical;
use meowtonin::ToByond;
use meowtonin::{
    byond, byond_fn, call_global, misc::block, strid::lookup_string_id, sys::u4c, ByondError,
    ByondResult, ByondValue, ByondValueType, ByondXYZ, FromByond,
};
use std::env;
use std::error::Error;
use std::mem::MaybeUninit;
use std::sync::{Mutex, PoisonError};
use std::thread;
use std::time::{Duration, Instant};

/// BYOND API for ensuring the buffers are usable.
#[byond_fn]
fn milla_initialize(byond_z: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    #[expect(
        clippy::disallowed_methods,
        reason = "std locks the environment for its own readers, and this crate has no others"
    )]
    env::set_var("RUST_BACKTRACE", "1");
    let z = f32::from_byond(byond_z)? as i32 - 1;
    internal_initialize(z)?;
    Ok(ByondValue::NULL)
}

/// Ensure that buffers are available.
pub(crate) fn internal_initialize(z: i32) -> ByondResult<ByondValue> {
    if z >= MAX_Z_LEVELS {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            format!(
            "Suspiciously high Z level {} initialized, update MAX_Z_LEVELS if this is intentional.",
            z
        ),
        )));
    }
    let buffers = BUFFERS.get_or_init(Buffers::new);
    buffers.init_to(z);
    Ok(ByondValue::NULL)
}

/// The model, once milla_initialize has made it.
fn initialized_buffers() -> ByondResult<&'static Buffers> {
    BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))
}

/// BYOND API for defining an environment that a tile can be exposed to.
#[byond_fn]
fn milla_create_environment(
    o2: ByondValue,
    co2: ByondValue,
    n2: ByondValue,
    plasma: ByondValue,
    n2o: ByondValue,
    agent_b: ByondValue,
    hydrogen: ByondValue,
    water_vapor: ByondValue,
    tritium: ByondValue,
    bz: ByondValue,
    pluoxium: ByondValue,
    miasma: ByondValue,
    freon: ByondValue,
    nitrium: ByondValue,
    healium: ByondValue,
    proto_nitrate: ByondValue,
    zauker: ByondValue,
    halon: ByondValue,
    helium: ByondValue,
    antinoblium: ByondValue,
    hypernoblium: ByondValue,
    temperature: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    internal_create_environment(
        conversion::byond_to_option_f32(&o2)?,
        conversion::byond_to_option_f32(&co2)?,
        conversion::byond_to_option_f32(&n2)?,
        conversion::byond_to_option_f32(&plasma)?,
        conversion::byond_to_option_f32(&n2o)?,
        conversion::byond_to_option_f32(&agent_b)?,
        conversion::byond_to_option_f32(&hydrogen)?,
        conversion::byond_to_option_f32(&water_vapor)?,
        conversion::byond_to_option_f32(&tritium)?,
        conversion::byond_to_option_f32(&bz)?,
        conversion::byond_to_option_f32(&pluoxium)?,
        conversion::byond_to_option_f32(&miasma)?,
        conversion::byond_to_option_f32(&freon)?,
        conversion::byond_to_option_f32(&nitrium)?,
        conversion::byond_to_option_f32(&healium)?,
        conversion::byond_to_option_f32(&proto_nitrate)?,
        conversion::byond_to_option_f32(&zauker)?,
        conversion::byond_to_option_f32(&halon)?,
        conversion::byond_to_option_f32(&helium)?,
        conversion::byond_to_option_f32(&antinoblium)?,
        conversion::byond_to_option_f32(&hypernoblium)?,
        conversion::byond_to_option_f32(&temperature)?,
    )
    .to_byond()
}

/// Define an environment that a tile can be exposed to.
pub(crate) fn internal_create_environment(
    o2: Option<f32>,
    co2: Option<f32>,
    n2: Option<f32>,
    plasma: Option<f32>,
    n2o: Option<f32>,
    agent_b: Option<f32>,
    hydrogen: Option<f32>,
    water_vapor: Option<f32>,
    tritium: Option<f32>,
    bz: Option<f32>,
    pluoxium: Option<f32>,
    miasma: Option<f32>,
    freon: Option<f32>,
    nitrium: Option<f32>,
    healium: Option<f32>,
    proto_nitrate: Option<f32>,
    zauker: Option<f32>,
    halon: Option<f32>,
    helium: Option<f32>,
    antinoblium: Option<f32>,
    hypernoblium: Option<f32>,
    temperature: Option<f32>,
) -> u8 {
    let mut tile = Tile::new();
    if let Some(value) = o2 {
        tile.gases.set_o2(value);
    }
    if let Some(value) = co2 {
        tile.gases.set_co2(value);
    }
    if let Some(value) = n2 {
        tile.gases.set_n2(value);
    }
    if let Some(value) = plasma {
        tile.gases.set_plasma(value);
    }
    if let Some(value) = n2o {
        tile.gases.set_n2o(value);
    }
    if let Some(value) = agent_b {
        tile.gases.set_agent_b(value);
    }
    if let Some(value) = hydrogen {
        tile.gases.set_hydrogen(value);
    }
    if let Some(value) = water_vapor {
        tile.gases.set_water_vapor(value);
    }
    if let Some(value) = tritium {
        tile.gases.set_tritium(value);
    }
    if let Some(value) = bz {
        tile.gases.set_bz(value);
    }
    if let Some(value) = pluoxium {
        tile.gases.set_pluoxium(value);
    }
    if let Some(value) = miasma {
        tile.gases.set_miasma(value);
    }
    if let Some(value) = freon {
        tile.gases.set_freon(value);
    }
    if let Some(value) = nitrium {
        tile.gases.set_nitrium(value);
    }
    if let Some(value) = healium {
        tile.gases.set_healium(value);
    }
    if let Some(value) = proto_nitrate {
        tile.gases.set_proto_nitrate(value);
    }
    if let Some(value) = zauker {
        tile.gases.set_zauker(value);
    }
    if let Some(value) = halon {
        tile.gases.set_halon(value);
    }
    if let Some(value) = helium {
        tile.gases.set_helium(value);
    }
    if let Some(value) = antinoblium {
        tile.gases.set_antinoblium(value);
    }
    if let Some(value) = hypernoblium {
        tile.gases.set_hypernoblium(value);
    }
    if let Some(value) = temperature {
        tile.thermal_energy = value * tile.heat_capacity();
    }

    let buffers = BUFFERS.get_or_init(Buffers::new);
    buffers.create_environment(tile)
}

trait ByondValueExt {
    fn xyz(&self) -> Option<ByondXYZ>;
    fn read_var_unsafe<Name, Return>(&self, name: Name) -> ByondResult<Return>
    where
        Name: AsRef<str>,
        Return: FromByond;
}

macro_rules! map_byond_error {
    ($x:expr) => {
        unsafe {
            let result = $x;
            if result {
                Ok(())
            } else {
                Err(meowtonin::ByondError::get_last_byond_error())
            }
        }
    };
}

impl ByondValueExt for ByondValue {
    fn xyz(&self) -> Option<ByondXYZ> {
        let mut pixloc = MaybeUninit::uninit();
        if unsafe { byond().Byond_XYZ(&self.0, pixloc.as_mut_ptr()) } {
            Some(ByondXYZ(unsafe { pixloc.assume_init() }))
        } else {
            None
        }
    }
    /// Read a variable through the ref. Fails if this isn't a ref type.
    fn read_var_unsafe<Name, Return>(&self, name: Name) -> ByondResult<Return>
    where
        Name: AsRef<str>,
        Return: FromByond,
    {
        let name_id = lookup_string_id(name).ok_or(ByondError::InvalidVariable)?;
        let mut result = MaybeUninit::uninit();
        map_byond_error!(byond().Byond_ReadVarByStrId(&self.0, name_id, result.as_mut_ptr()))?;
        Return::from_byond(Self(unsafe { result.assume_init() }))
    }
}

/// Turns the space chunks of a chunk column that `milla_load_turfs` has written back into one
/// tile each, so loading a level never holds more than one chunk column of written space.
fn collapse_loaded_column(z: i32, chunk_y: usize) -> ByondResult<()> {
    let active = initialized_buffers()?.get_active().read().unwrap();
    if let Some(Ok(mut level)) = active.0.get(z as usize).map(|level| level.try_write()) {
        level.collapse_chunk_column(chunk_y);
    }
    Ok(())
}

/// The chunk column `milla_load_turfs` is loading. BYOND's block() walks x first, so once the
/// loader leaves a chunk column, its chunks are written and the space ones can go back to one
/// tile.
#[derive(Default)]
pub(crate) struct LoadColumns(Option<(i32, usize)>);

impl LoadColumns {
    /// The loader reached the turf at BYOND's (1-based) `y` and `z`. Returns the level and chunk
    /// column it left, if it left one.
    pub(crate) fn enter(&mut self, y: i16, z: i16) -> Option<(i32, usize)> {
        let here = (
            z as i32 - 1,
            (y as usize).saturating_sub(1) / COPY_CHUNK_SIZE,
        );
        if self.0 == Some(here) {
            return None;
        }
        self.0.replace(here)
    }

    /// The level and chunk column the loader ended in.
    pub(crate) fn finish(self) -> Option<(i32, usize)> {
        self.0
    }
}

/// BYOND API for loading a block of turfs into MILLA with their default air.
#[byond_fn]
fn milla_load_turfs(
    data_property: ByondValue,
    low_corner: ByondValue,
    high_corner: ByondValue,
) -> ByondResult<ByondValue> {
    let property_ref = data_property.get_string()?;
    let mut columns = LoadColumns::default();
    for turf in block(
        low_corner
            .xyz()
            .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                "bad coordinates",
            )))?,
        high_corner
            .xyz()
            .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                "bad coordinates",
            )))?,
    )? {
        let (x, y, z): (i16, i16, i16) = turf
            .xyz()
            .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                "bad coordinates",
            )))?
            .into();
        if let Some((z, chunk_y)) = columns.enter(y, z) {
            collapse_loaded_column(z, chunk_y)?;
        }
        let property: ByondValue = turf.read_var_unsafe(&property_ref)?;
        let data = property.read_list()?;

        if data.len() != LOADED_TILE_DATA_LEN && data.len() != LOADED_TILE_DATA_LEN_VERTICAL {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!(
                    "data property has the wrong length: {} vs {} or {}",
                    data.len(),
                    LOADED_TILE_DATA_LEN,
                    LOADED_TILE_DATA_LEN_VERTICAL
                ),
            )));
        }

        internal_set_tile(
            initialized_buffers()?,
            x as i32 - 1,
            y as i32 - 1,
            z as i32 - 1,
            // airtight directions (4) - data[0-3]
            conversion::byond_to_option_f32(&data[0])?,
            conversion::byond_to_option_f32(&data[1])?,
            conversion::byond_to_option_f32(&data[2])?,
            conversion::byond_to_option_f32(&data[3])?,
            // atmos_mode, environment (2) - data[4-5]
            conversion::byond_to_option_f32(&data[4])?,
            conversion::byond_to_option_f32(&data[5])?,
            // gases (21) - data[6-26]
            conversion::bounded_byond_to_option_f32(&data[6], 0.0, f32::INFINITY)?, // oxygen
            conversion::bounded_byond_to_option_f32(&data[7], 0.0, f32::INFINITY)?, // carbon_dioxide
            conversion::bounded_byond_to_option_f32(&data[8], 0.0, f32::INFINITY)?, // nitrogen
            conversion::bounded_byond_to_option_f32(&data[9], 0.0, f32::INFINITY)?, // toxins
            conversion::bounded_byond_to_option_f32(&data[10], 0.0, f32::INFINITY)?, // sleeping_agent
            conversion::bounded_byond_to_option_f32(&data[11], 0.0, f32::INFINITY)?, // agent_b
            conversion::bounded_byond_to_option_f32(&data[12], 0.0, f32::INFINITY)?, // hydrogen
            conversion::bounded_byond_to_option_f32(&data[13], 0.0, f32::INFINITY)?, // water_vapor
            conversion::bounded_byond_to_option_f32(&data[14], 0.0, f32::INFINITY)?, // tritium
            conversion::bounded_byond_to_option_f32(&data[15], 0.0, f32::INFINITY)?, // bz
            conversion::bounded_byond_to_option_f32(&data[16], 0.0, f32::INFINITY)?, // pluoxium
            conversion::bounded_byond_to_option_f32(&data[17], 0.0, f32::INFINITY)?, // miasma
            conversion::bounded_byond_to_option_f32(&data[18], 0.0, f32::INFINITY)?, // freon
            conversion::bounded_byond_to_option_f32(&data[19], 0.0, f32::INFINITY)?, // nitrium
            conversion::bounded_byond_to_option_f32(&data[20], 0.0, f32::INFINITY)?, // healium
            conversion::bounded_byond_to_option_f32(&data[21], 0.0, f32::INFINITY)?, // proto_nitrate
            conversion::bounded_byond_to_option_f32(&data[22], 0.0, f32::INFINITY)?, // zauker
            conversion::bounded_byond_to_option_f32(&data[23], 0.0, f32::INFINITY)?, // halon
            conversion::bounded_byond_to_option_f32(&data[24], 0.0, f32::INFINITY)?, // helium
            conversion::bounded_byond_to_option_f32(&data[25], 0.0, f32::INFINITY)?, // antinoblium
            conversion::bounded_byond_to_option_f32(&data[26], 0.0, f32::INFINITY)?, // hypernoblium
            // temperature - data[27]
            conversion::bounded_byond_to_option_f32(&data[27], 0.0, f32::INFINITY)?,
            // thermal_energy
            None,
            Some(0.0),
            Some(0.0),
            Some(0.0),
        )?;

        internal_reset_superconductivity(
            initialized_buffers()?,
            x as i32 - 1,
            y as i32 - 1,
            z as i32 - 1,
        )?;
        internal_reduce_superconductivity(
            initialized_buffers()?,
            x as i32 - 1,
            y as i32 - 1,
            z as i32 - 1,
            // superconductivity values - data[28-31]
            conversion::bounded_byond_to_option_f32(&data[28], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[29], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[30], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[31], 0.0, 1.0)?,
        )?;
        if data.len() == LOADED_TILE_DATA_LEN_VERTICAL {
            // open up, open down - data[32-33]
            vertical::internal_set_tile_vertical(
                initialized_buffers()?,
                x as i32 - 1,
                y as i32 - 1,
                z as i32 - 1,
                conversion::byond_to_option_f32(&data[32])?,
                conversion::byond_to_option_f32(&data[33])?,
            )?;
        }
    }
    if let Some((z, chunk_y)) = columns.finish() {
        collapse_loaded_column(z, chunk_y)?;
    }
    Ok(ByondValue::NULL)
}

/// BYOND API for setting the atmos details of a tile.
#[byond_fn]
fn milla_set_tile(
    turf: ByondValue,
    airtight_north: ByondValue,
    airtight_east: ByondValue,
    airtight_south: ByondValue,
    airtight_west: ByondValue,
    atmos_mode: ByondValue,
    environment: ByondValue,
    oxygen: ByondValue,
    carbon_dioxide: ByondValue,
    nitrogen: ByondValue,
    toxins: ByondValue,
    sleeping_agent: ByondValue,
    agent_b: ByondValue,
    hydrogen: ByondValue,
    water_vapor: ByondValue,
    tritium: ByondValue,
    bz: ByondValue,
    pluoxium: ByondValue,
    miasma: ByondValue,
    freon: ByondValue,
    nitrium: ByondValue,
    healium: ByondValue,
    proto_nitrate: ByondValue,
    zauker: ByondValue,
    halon: ByondValue,
    helium: ByondValue,
    antinoblium: ByondValue,
    hypernoblium: ByondValue,
    temperature: ByondValue,
    _innate_heat_capacity: ByondValue,
    hotspot_temperature: ByondValue,
    hotspot_volume: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    internal_set_tile(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
        conversion::byond_to_option_f32(&airtight_north)?,
        conversion::byond_to_option_f32(&airtight_east)?,
        conversion::byond_to_option_f32(&airtight_south)?,
        conversion::byond_to_option_f32(&airtight_west)?,
        conversion::byond_to_option_f32(&atmos_mode)?,
        conversion::byond_to_option_f32(&environment)?,
        conversion::bounded_byond_to_option_f32(&oxygen, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&carbon_dioxide, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&nitrogen, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&toxins, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&sleeping_agent, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&agent_b, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&hydrogen, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&water_vapor, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&tritium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&bz, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&pluoxium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&miasma, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&freon, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&nitrium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&healium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&proto_nitrate, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&zauker, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&halon, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&helium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&antinoblium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&hypernoblium, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&temperature, 0.0, f32::INFINITY)?,
        None,
        // Temporarily disabled to better match the existing system.
        //bounded_byond_to_option_f32(innate_heat_capacity, 0.0, f32::INFINITY)?,
        Some(0.0),
        conversion::bounded_byond_to_option_f32(&hotspot_temperature, 0.0, f32::INFINITY)?,
        conversion::bounded_byond_to_option_f32(&hotspot_volume, 0.0, 1.0)?,
    )?;
    Ok(ByondValue::NULL)
}

/// BYOND API for setting the directions a tile is airtight in.
/// Like set_tile, just with a smaller set of fields.
/// open_up and open_down come last and may be left out, which leaves them as they are.
#[byond_fn]
fn milla_set_tile_airtight(
    turf: ByondValue,
    airtight_north: ByondValue,
    airtight_east: ByondValue,
    airtight_south: ByondValue,
    airtight_west: ByondValue,
    open_up: ByondValue,
    open_down: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    internal_set_tile(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
        conversion::byond_to_option_f32(&airtight_north)?,
        conversion::byond_to_option_f32(&airtight_east)?,
        conversion::byond_to_option_f32(&airtight_south)?,
        conversion::byond_to_option_f32(&airtight_west)?,
        None, // atmos_mode
        None, // environment
        None, // oxygen
        None, // carbon_dioxide
        None, // nitrogen
        None, // toxins
        None, // sleeping_agent
        None, // agent_b
        None, // hydrogen
        None, // water_vapor
        None, // tritium
        None, // bz
        None, // pluoxium
        None, // miasma
        None, // freon
        None, // nitrium
        None, // healium
        None, // proto_nitrate
        None, // zauker
        None, // halon
        None, // helium
        None, // antinoblium
        None, // hypernoblium
        None, // temperature
        None, // thermal_energy
        None, // innate_heat_capacity
        None, // hotspot_temperature
        None, // hotspot_volume
    )?;
    vertical::internal_set_tile_vertical(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
        conversion::byond_to_option_f32(&open_up)?,
        conversion::byond_to_option_f32(&open_down)?,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of setting the atmos details of a tile.
#[allow(clippy::too_many_arguments)]
pub(crate) fn internal_set_tile(
    buffers: &Buffers,
    x: i32,
    y: i32,
    z: i32,
    airtight_north: Option<f32>,
    airtight_east: Option<f32>,
    airtight_south: Option<f32>,
    airtight_west: Option<f32>,
    atmos_mode: Option<f32>,
    environment: Option<f32>,
    o2: Option<f32>,
    co2: Option<f32>,
    n2: Option<f32>,
    plasma: Option<f32>,
    n2o: Option<f32>,
    agent_b: Option<f32>,
    hydrogen: Option<f32>,
    water_vapor: Option<f32>,
    tritium: Option<f32>,
    bz: Option<f32>,
    pluoxium: Option<f32>,
    miasma: Option<f32>,
    freon: Option<f32>,
    nitrium: Option<f32>,
    healium: Option<f32>,
    proto_nitrate: Option<f32>,
    zauker: Option<f32>,
    halon: Option<f32>,
    helium: Option<f32>,
    antinoblium: Option<f32>,
    hypernoblium: Option<f32>,
    temperature: Option<f32>,
    thermal_energy: Option<f32>,
    innate_heat_capacity: Option<f32>,
    hotspot_temperature: Option<f32>,
    hotspot_volume: Option<f32>,
) -> ByondResult<()> {
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let mut tile =
        z_level.write_tile(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
            dyn Error + Send + Sync,
        >::from(
            format!(
            "Bad coordinates ({}, {}, {})",
            x + 1,
            y + 1,
            z + 1
        )
        )))?);
    if let Some(value) = airtight_north {
        tile.airtight_directions
            .set(AirtightDirections::NORTH, value > 0.0);
    }
    if let Some(value) = airtight_east {
        tile.airtight_directions
            .set(AirtightDirections::EAST, value > 0.0);
    }
    if let Some(value) = airtight_south {
        tile.airtight_directions
            .set(AirtightDirections::SOUTH, value > 0.0);
    }
    if let Some(value) = airtight_west {
        tile.airtight_directions
            .set(AirtightDirections::WEST, value > 0.0);
    }
    if let Some(value) = atmos_mode {
        match value as i32 {
            0 => tile.mode = AtmosMode::Space,
            1 => tile.mode = AtmosMode::Sealed,
            2 => {
                if let Some(env) = environment {
                    tile.mode = AtmosMode::ExposedTo {
                        environment_id: env as u8,
                    };
                }
            }
            3 => tile.mode = AtmosMode::NoDecay,
            _ => {
                return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                    format!("Invalid atmos_mode: {}", value),
                )))
            }
        }
    }
    if let Some(value) = o2 {
        tile.gases.set_o2(value);
    }
    if let Some(value) = co2 {
        tile.gases.set_co2(value);
    }
    if let Some(value) = n2 {
        tile.gases.set_n2(value);
    }
    if let Some(value) = plasma {
        tile.gases.set_plasma(value);
    }
    if let Some(value) = n2o {
        tile.gases.set_n2o(value);
    }
    if let Some(value) = agent_b {
        tile.gases.set_agent_b(value);
    }
    if let Some(value) = hydrogen {
        tile.gases.set_hydrogen(value);
    }
    if let Some(value) = water_vapor {
        tile.gases.set_water_vapor(value);
    }
    if let Some(value) = tritium {
        tile.gases.set_tritium(value);
    }
    if let Some(value) = bz {
        tile.gases.set_bz(value);
    }
    if let Some(value) = pluoxium {
        tile.gases.set_pluoxium(value);
    }
    if let Some(value) = miasma {
        tile.gases.set_miasma(value);
    }
    if let Some(value) = freon {
        tile.gases.set_freon(value);
    }
    if let Some(value) = nitrium {
        tile.gases.set_nitrium(value);
    }
    if let Some(value) = healium {
        tile.gases.set_healium(value);
    }
    if let Some(value) = proto_nitrate {
        tile.gases.set_proto_nitrate(value);
    }
    if let Some(value) = zauker {
        tile.gases.set_zauker(value);
    }
    if let Some(value) = halon {
        tile.gases.set_halon(value);
    }
    if let Some(value) = helium {
        tile.gases.set_helium(value);
    }
    if let Some(value) = antinoblium {
        tile.gases.set_antinoblium(value);
    }
    if let Some(value) = hypernoblium {
        tile.gases.set_hypernoblium(value);
    }
    if let Some(value) = environment {
        let environments;
        {
            let global_environments = buffers.environments.read().unwrap();
            environments = global_environments.clone().into_boxed_slice();
        }
        let environment = &environments[value as usize];
        tile.gases.copy_from(&environment.gases);
    }
    // Done sooner because we need innate heat capacity to calculate thermal energy from
    // temperature.
    if let Some(value) = innate_heat_capacity {
        tile.innate_heat_capacity = value;
    }
    if let Some(value) = temperature {
        tile.thermal_energy = value * tile.heat_capacity();
    }
    if let Some(value) = thermal_energy {
        tile.thermal_energy = value;
    }
    if let Some(value) = hotspot_temperature {
        tile.hotspot_temperature = value;
    }
    if let Some(value) = hotspot_volume {
        tile.hotspot_volume = value;
    }

    Ok(())
}

/// Failed tile reads since the last report. Only touched from BYOND's thread.
static FAILED_READS: Mutex<FailedReads> = Mutex::new(FailedReads {
    last_report: None,
    unreported: 0,
});

/// Keeps the reports of failed tile reads apart: a broken level can fail thousands of reads per second.
struct FailedReads {
    last_report: Option<Instant>,
    unreported: u32,
}

impl FailedReads {
    const REPORT_INTERVAL: Duration = Duration::from_mins(1);

    /// Counts a failed read. Returns how many there were since the last report when the next one is due.
    fn count(&mut self, now: Instant) -> Option<u32> {
        self.unreported = self.unreported.saturating_add(1);
        if self
            .last_report
            .is_some_and(|last| now.duration_since(last) < Self::REPORT_INTERVAL)
        {
            return None;
        }
        self.last_report = Some(now);
        Some(std::mem::take(&mut self.unreported))
    }
}

/// Tells DM about a failed tile read, when a report is due.
fn report_failed_read(turf: ByondValue, error: String) {
    // A thread that panicked with this lock can't have left the counter half changed.
    let due = FAILED_READS
        .lock()
        .unwrap_or_else(PoisonError::into_inner)
        .count(Instant::now());
    let Some(count) = due else {
        return;
    };
    // The read still has its stand-in air when the report fails.
    let _: ByondResult<()> = call_global(
        "milla_read_failed",
        &[
            turf,
            ByondValue::new_string(error),
            ByondValue::new_num(count as f32),
        ],
    );
}

/// What a tile reads as when MILLA can't read it: breathable air at 20 C.
fn stand_in_tile() -> Tile {
    let mut air = Tile::new();
    air.gases.set_o2(20.0);
    air.gases.set_n2(80.0);
    air.thermal_energy = air.heat_capacity() * T20C;
    air
}

/// BYOND API for fetching the atmos details of a tile. A failed read is reported and gives `stand_in_tile()`.
#[byond_fn]
fn milla_get_tile(turf: ByondValue, mut list: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();

    let read =
        std::panic::catch_unwind(|| internal_get_tile(x as i32 - 1, y as i32 - 1, z as i32 - 1))
            .unwrap_or_else(|_| {
                Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                    "the read panicked, see the rustlibs_panic file",
                )))
            });
    let tile = read.unwrap_or_else(|error| {
        report_failed_read(turf, error.to_string());
        stand_in_tile()
    });

    let vec: Vec<ByondValue> = (&tile).try_into()?;
    list.write_list(vec)?;

    Ok(ByondValue::NULL)
}

/// Rust version of fetching the atmos details of a tile.
pub(crate) fn internal_get_tile(x: i32, y: i32, z: i32) -> ByondResult<Tile> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let maybe_active = buffers.get_active().read();
    if maybe_active.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "MILLA buffers have been poisoned.",
        )));
    }
    let active = maybe_active.unwrap();
    let z_level = usize::try_from(z)
        .ok()
        .and_then(|level| active.0.get(level))
        .ok_or_else(|| {
            ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
                "MILLA has no level {}",
                z + 1
            )))
        })?
        .read()
        .map_err(|_| {
            ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
                "MILLA level {} has been poisoned.",
                z + 1
            )))
        })?;
    Ok(z_level
        .get_tile(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
            dyn Error + Send + Sync,
        >::from(
            format!(
            "Bad coordinates ({}, {}, {})",
            x + 1,
            y + 1,
            z + 1
        )
        )))?)
        .clone())
}

/// BYOND API for getting a list of interesting tiles this tick.
#[byond_fn]
fn milla_get_interesting_tiles() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let interesting_tiles = INTERESTING_TILES.lock().unwrap();
    let byond_interesting_tiles = interesting_tiles
        .iter()
        .filter_map(|v| Vec::try_from(v).ok())
        .flatten()
        .collect::<Vec<ByondValue>>();
    byond_interesting_tiles.as_slice().to_byond()
}

/// BYOND API for getting a single random interesting tile.
#[byond_fn]
fn milla_get_random_interesting_tile() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let interesting_tiles = INTERESTING_TILES.lock().unwrap();
    let length = interesting_tiles.len() as f32;
    if length <= 0.0 {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "No interesting tiles.",
        )));
    }
    let random: f32 = rand::random();
    let chosen = (random * length) as usize;
    Vec::try_from(&interesting_tiles[chosen])?
        .as_slice()
        .to_byond()
}

/// BYOND API for capping the superconductivity of a tile.
#[byond_fn]
fn milla_reduce_superconductivity(
    turf: ByondValue,
    north: ByondValue,
    east: ByondValue,
    south: ByondValue,
    west: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    let rust_north = conversion::bounded_byond_to_option_f32(&north, 0.0, 1.0)?;
    let rust_east = conversion::bounded_byond_to_option_f32(&east, 0.0, 1.0)?;
    let rust_south = conversion::bounded_byond_to_option_f32(&south, 0.0, 1.0)?;
    let rust_west = conversion::bounded_byond_to_option_f32(&west, 0.0, 1.0)?;
    internal_reduce_superconductivity(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
        rust_north,
        rust_east,
        rust_south,
        rust_west,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of capping the superconductivity of a tile.
/// We never increase superconductivity, only reduce it, because it represents how much heat flow has
/// been restricted by the tiles and objects on them.
pub(crate) fn internal_reduce_superconductivity(
    buffers: &Buffers,
    x: i32,
    y: i32,
    z: i32,
    north: Option<f32>,
    east: Option<f32>,
    south: Option<f32>,
    west: Option<f32>,
) -> ByondResult<()> {
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let mut tile =
        z_level.write_tile(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
            dyn Error + Send + Sync,
        >::from(
            format!(
            "Bad coordinates ({}, {}, {})",
            x + 1,
            y + 1,
            z + 1
        )
        )))?);
    if let Some(value) = north {
        tile.superconductivity.north = tile.superconductivity.north.min(value);
    }
    if let Some(value) = east {
        tile.superconductivity.east = tile.superconductivity.east.min(value);
    }
    if let Some(value) = south {
        tile.superconductivity.south = tile.superconductivity.south.min(value);
    }
    if let Some(value) = west {
        tile.superconductivity.west = tile.superconductivity.west.min(value);
    }
    Ok(())
}

/// BYOND API for resetting the superconductivity of a tile.
#[byond_fn]
fn milla_reset_superconductivity(turf: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    internal_reset_superconductivity(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of resetting the superconductivity of a tile.
pub(crate) fn internal_reset_superconductivity(
    buffers: &Buffers,
    x: i32,
    y: i32,
    z: i32,
) -> ByondResult<()> {
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let mut tile =
        z_level.write_tile(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
            dyn Error + Send + Sync,
        >::from(
            format!(
            "Bad coordinates ({}, {}, {})",
            x + 1,
            y + 1,
            z + 1,
        )
        )))?);
    tile.superconductivity.north = OPEN_HEAT_TRANSFER_COEFFICIENT;
    tile.superconductivity.east = OPEN_HEAT_TRANSFER_COEFFICIENT;
    tile.superconductivity.south = OPEN_HEAT_TRANSFER_COEFFICIENT;
    tile.superconductivity.west = OPEN_HEAT_TRANSFER_COEFFICIENT;
    Ok(())
}

/// BYOND API for a heat source creating a hotspot on a tile.
#[byond_fn]
fn milla_create_hotspot(
    turf: ByondValue,
    temperature: ByondValue,
    volume: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    let rust_temperature =
        conversion::bounded_byond_to_option_f32(&temperature, 0.0, f32::INFINITY)?.ok_or(
            ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                "Hotspot temperature is required..",
            )),
        )?;
    let rust_volume = conversion::bounded_byond_to_option_f32(&volume, 0.0, TILE_VOLUME)?.ok_or(
        ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Hotspot volume is required..",
        )),
    )?;

    internal_create_hotspot(
        initialized_buffers()?,
        x as i32 - 1,
        y as i32 - 1,
        z as i32 - 1,
        rust_temperature,
        rust_volume / TILE_VOLUME,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of a heat source creating a hotspot.
pub(crate) fn internal_create_hotspot(
    buffers: &Buffers,
    x: i32,
    y: i32,
    z: i32,
    temperature: f32,
    volume: f32,
) -> ByondResult<()> {
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let mut tile =
        z_level.write_tile(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
            dyn Error + Send + Sync,
        >::from(
            format!(
            "Bad coordinates ({}, {}, {})",
            x + 1,
            y + 1,
            z + 1
        )
        )))?);

    if temperature <= tile.temperature() || volume == 0.0 {
        return Ok(());
    }

    if tile.hotspot_volume == 0.0 {
        tile.hotspot_temperature = temperature;
        tile.hotspot_volume = volume;
        return Ok(());
    }

    let excess_thermal_energy = (temperature - tile.temperature()) * tile.heat_capacity() * volume;
    if excess_thermal_energy > 0.0 {
        simulate::adjust_hotspot(&mut tile, excess_thermal_energy);
    }

    Ok(())
}

/// BYOND API for tracking the pressure of all nearby tiles next tick.
#[byond_fn]
fn milla_track_pressure_tiles(
    turf: ByondValue,
    byond_radius: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    let radius = conversion::bounded_byond_to_option_f32(&byond_radius, 0.0, MAP_SIZE as f32)?
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Invalid radius",
        )))? as i32;

    internal_track_pressure_tiles(x as i16 - 1, y as i16 - 1, z as i16 - 1, radius as i16)?;
    Ok(ByondValue::NULL)
}

/// Rust version of tracking the pressure of all nearby tiles next tick.
fn internal_track_pressure_tiles(x: i16, y: i16, z: i16, radius: i16) -> ByondResult<()> {
    let mut tracked_pressure_tiles = TRACKED_PRESSURE_TILES.lock().unwrap();
    for dx in -radius..=radius {
        if x + dx < 0 {
            continue;
        }
        if x + dx >= MAP_SIZE as i16 {
            break;
        }
        for dy in -radius..=radius {
            if y + dy < 0 {
                continue;
            }
            if y + dy >= MAP_SIZE as i16 {
                break;
            }
            tracked_pressure_tiles.push((x + dx, y + dy, z as usize));
        }
    }

    Ok(())
}

/// BYOND API for getting the tracked pressure tiles.
#[byond_fn]
fn milla_get_tracked_pressure_tiles() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let tracked_pressures: Vec<ByondValue> = internal_get_tracked_pressure_tiles()?
        .iter()
        .map(|v: &f32| (*v).to_byond())
        .collect::<Result<_, _>>()?;
    Ok(tracked_pressures.as_slice().to_byond()?)
}

/// Rust version of getting the tracked pressure tiles.
fn internal_get_tracked_pressure_tiles() -> ByondResult<Vec<f32>> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let inactive = buffers.get_inactive().read().unwrap();
    let mut tracked_pressure_tiles = TRACKED_PRESSURE_TILES.lock().unwrap();

    let mut tiles_by_zlevel: Vec<Vec<(i16, i16)>> = Vec::new();
    for _z in 0..inactive.0.len() {
        tiles_by_zlevel.push(Vec::new());
    }

    for (x, y, z) in tracked_pressure_tiles.drain(..) {
        if z < tiles_by_zlevel.len() {
            tiles_by_zlevel[z].push((x, y));
        }
    }

    // This is a bit gross, but the easiest way to return the coordinates and data is to cast the
    // coordinates to f32. It feels bad in Rust, but everything is an f32 in BYOND, so it's more or
    // less a no-op.
    let mut tracked_pressures: Vec<f32> = Vec::new();
    for z in 0..tiles_by_zlevel.len() {
        let z_level = inactive.0[z as usize].read().unwrap();
        for (x, y) in &tiles_by_zlevel[z] {
            if let Some(index) = ZLevel::maybe_get_index((*x).into(), (*y).into()) {
                tracked_pressures.push(*x as f32 + 1.0);
                tracked_pressures.push(*y as f32 + 1.0);
                tracked_pressures.push(z as f32 + 1.0);
                tracked_pressures.push(z_level.get_tile(index).pressure());
            }
        }
    }

    Ok(tracked_pressures)
}

/// BYOND API for watching a tile. Returns the slot its summary will be in, from 1.
#[byond_fn]
fn milla_watch_tile(turf: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    let slot = internal_watch_tile(x as i32 - 1, y as i32 - 1, z as i32 - 1);
    (slot as f32 + 1.0).to_byond()
}

/// Rust version of watching a tile. Returns the slot, from 0.
pub(crate) fn internal_watch_tile(x: i32, y: i32, z: i32) -> usize {
    let mut watched_tiles = WATCHED_TILES.lock().unwrap();
    if let Some(free) = watched_tiles.iter().position(|w| w.is_none()) {
        watched_tiles[free] = Some((x, y, z));
        return free;
    }
    watched_tiles.push(Some((x, y, z)));
    watched_tiles.len() - 1
}

/// BYOND API for no longer watching a tile. Takes the slot milla_watch_tile() gave.
#[byond_fn]
fn milla_unwatch_tile(byond_slot: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let slot = f32::from_byond(byond_slot)?;
    if slot >= 1.0 {
        internal_unwatch_tile(slot as usize - 1);
    }
    Ok(ByondValue::NULL)
}

/// Rust version of no longer watching a tile. Takes the slot, from 0.
pub(crate) fn internal_unwatch_tile(slot: usize) {
    let mut watched_tiles = WATCHED_TILES.lock().unwrap();
    if slot < watched_tiles.len() {
        watched_tiles[slot] = None;
    }
}

/// BYOND API for getting the summary of every watched tile.
/// Each slot gets WATCHED_TILE_SIZE values: the pressure, a bitmask of which gases are there, then
/// the moles of the gases in WATCHED_SCRUB_GASES.
#[byond_fn]
fn milla_get_watched_tiles() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let watched: Vec<ByondValue> = internal_get_watched_tiles()?
        .iter()
        .map(|v: &f32| (*v).to_byond())
        .collect::<Result<_, _>>()?;
    watched.as_slice().to_byond()
}

/// Rust version of getting the summary of every watched tile.
pub(crate) fn internal_get_watched_tiles() -> ByondResult<Vec<f32>> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let maybe_active = buffers.get_active().read();
    if maybe_active.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "MILLA buffers have been poisoned.",
        )));
    }
    let active = maybe_active.unwrap();
    let watched_tiles = WATCHED_TILES.lock().unwrap();

    let mut summaries: Vec<f32> = Vec::with_capacity(watched_tiles.len() * WATCHED_TILE_SIZE);
    for watched in watched_tiles.iter() {
        let (pressure, gases_present, scrub_moles) = watched
            .and_then(|(x, y, z)| {
                let z_lock = active.0.get(usize::try_from(z).ok()?)?;
                let index = ZLevel::maybe_get_index(x, y)?;
                let z_level = z_lock.read().ok()?;
                Some(summarize_watched_tile(z_level.get_tile(index)))
            })
            .unwrap_or(WATCHED_TILE_UNKNOWN);
        summaries.push(pressure);
        summaries.push(gases_present as f32);
        summaries.push(scrub_moles);
    }

    Ok(summaries)
}

/// The pressure, gas bitmask and scrubbed moles of one watched tile. Bit N is gas N, in the order
/// of GAS_O2 and on. The scrubbed moles add up the WATCHED_SCRUB_GASES that BYOND would keep.
pub(crate) fn summarize_watched_tile(tile: &Tile) -> (f32, u32, f32) {
    // This is the pressure BYOND works out from milla_get_tile(), not Tile::pressure(), which
    // treats space and very cold tiles differently. BYOND drops each gas at or under
    // MOLAR_ACCURACY when it copies a tile's air, so those don't count here either.
    let mut moles = 0.0;
    let mut gases_present: u32 = 0;
    for gas in 0..GAS_COUNT {
        let amount = tile.gases.values[gas];
        if amount > MOLAR_ACCURACY {
            moles += amount;
        }
        if amount > WATCHED_GAS_PRESENT_MOLES {
            gases_present |= 1 << gas;
        }
    }
    let mut scrub_moles = 0.0;
    for gas in WATCHED_SCRUB_GASES {
        let amount = tile.gases.values[gas];
        if amount > MOLAR_ACCURACY {
            scrub_moles += amount;
        }
    }
    (
        moles * R_IDEAL_GAS_EQUATION * tile.temperature() / TILE_VOLUME,
        gases_present,
        scrub_moles,
    )
}

/// Calls a global proc by a string id looked up on BYOND's thread, or by name when there is no id.
fn call_global_by_id(id: Option<u4c>, name: &str, args: &[ByondValue]) -> ByondResult<()> {
    let Some(id) = id else {
        let _: () = call_global(name, args)?;
        return Ok(());
    };
    let mut result = MaybeUninit::uninit();
    map_byond_error!(byond().Byond_CallGlobalProcByStrId(
        id,
        args.as_ptr().cast(),
        args.len() as _,
        result.as_mut_ptr(),
    ))?;
    // Dropping it releases BYOND's reference, as call_global() does.
    drop(ByondValue(unsafe { result.assume_init() }));
    Ok(())
}

/// BYOND API for starting an atmos tick.
/// `tick_seconds`: the game time this tick covers, in seconds; the flux model's speeds scale with
/// it. Null, not a number, not finite or not positive runs the tick as one of
/// FLUX_TUNING_TICK_SECONDS; anything else is clamped to [FLUX_TICK_SECONDS_MIN,
/// FLUX_TICK_SECONDS_MAX]. Never an error, so a bad value cannot stop the air cycle.
#[byond_fn]
fn milla_spawn_tick_thread(byond_tick_seconds: ByondValue) -> ByondResult<ByondValue> {
    let tick_seconds = conversion::byond_to_option_f32(&byond_tick_seconds)
        .ok()
        .flatten()
        .unwrap_or(f32::NAN);
    // Looked up here, on BYOND's own thread. Looked up from the tick thread, it's one more wait for
    // BYOND's thread on top of the call itself. None means the proc name isn't known; the by-name
    // call then fails the same way as a call to any unknown proc.
    let tick_finished = lookup_string_id("milla_tick_finished");
    let tick_error = lookup_string_id("milla_tick_error");
    #[expect(
        clippy::disallowed_methods,
        reason = "one tick thread at a time, started by SSair"
    )]
    thread::spawn(move || -> Result<(), ByondError> {
        let now = Instant::now();
        let buffers = BUFFERS.get_or_init(Buffers::new);
        let result = tick::tick(buffers, tick_seconds);
        TICK_TIME.store(
            now.elapsed().as_millis() as usize,
            std::sync::atomic::Ordering::Relaxed,
        );
        if result.is_ok() {
            call_global_by_id(tick_finished, "milla_tick_finished", &[])?;
        } else {
            let err = format!("MILLA tick error:\n----\n{:#?}\n----", result);
            call_global_by_id(
                tick_error,
                "milla_tick_error",
                &[ByondValue::new_string(err)],
            )?;
        }

        Ok(())
    });
    Ok(ByondValue::NULL)
}

/// BYOND API for asking how long the prior tick took.
#[byond_fn]
fn milla_get_tick_time() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    TICK_TIME
        .load(std::sync::atomic::Ordering::Relaxed)
        .to_byond()
}

/// BYOND API for freezing a specific z-level.
#[byond_fn]
fn milla_set_zlevel_frozen(
    byond_z: ByondValue,
    byond_frozen: ByondValue,
) -> ByondResult<ByondValue> {
    let z = f32::from_byond(byond_z)? as i32 - 1;
    let frozen = byond_frozen.is_true();
    internal_set_zlevel_frozen(initialized_buffers()?, z, frozen)?;
    Ok(ByondValue::NULL)
}

/// Rust version of freezing or unfreezing a Z level.
pub(crate) fn internal_set_zlevel_frozen(
    buffers: &Buffers,
    z: i32,
    frozen: bool,
) -> ByondResult<()> {
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to freeze or unfreeze during asynchronous, read-only atmos. Use a /datum/milla_safe/..."
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    z_level.set_frozen(frozen);
    Ok(())
}

/// BYOND API for choosing the air model and its scales.
/// `model`: 1 for the pressure-flux model (the default), 0 for the legacy diffusion solver.
/// `breach`, `spread`, `mixing`: the flux model's scales (`AirScales`), each clamped to its range;
/// null or NaN keeps the current one. An infinite one is refused with an error, and nothing changes.
/// Takes effect as a whole from the next tick.
#[byond_fn]
fn milla_set_air_model(
    byond_model: ByondValue,
    byond_breach: ByondValue,
    byond_spread: ByondValue,
    byond_mixing: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    internal_set_air_model(
        f32::from_byond(byond_model)?,
        conversion::byond_to_option_f32(&byond_breach)?,
        conversion::byond_to_option_f32(&byond_spread)?,
        conversion::byond_to_option_f32(&byond_mixing)?,
    )?;
    Ok(ByondValue::NULL)
}

/// Rust version of choosing the air model and its scales.
pub(crate) fn internal_set_air_model(
    model: f32,
    breach: Option<f32>,
    spread: Option<f32>,
    mixing: Option<f32>,
) -> ByondResult<()> {
    // Only exact 0 and 1: a cast would read NaN as 0 (legacy) and 1.7 as 1.
    let model = if model == 0.0 {
        AirModel::Legacy
    } else if model == 1.0 {
        AirModel::Flux
    } else {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            format!("Unknown air model {}", model),
        )));
    };
    for (name, value) in [("breach", breach), ("spread", spread), ("mixing", mixing)] {
        if value.is_some_and(|value| !value.is_finite()) {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Bad air {} scale {:?}", name, value),
            )));
        }
    }
    let mut control = flux::air_control();
    let current = control.1;
    *control = (
        model,
        AirScales {
            breach: breach.unwrap_or(current.breach),
            spread: spread.unwrap_or(current.spread),
            mixing: mixing.unwrap_or(current.mixing),
        }
        .clamped(),
    );
    Ok(())
}

/// BYOND API for reading the air model settings: a list of the model (1 flux, 0 legacy), the breach,
/// spread and mixing scales in use, how many times a level's flux solve has fallen back to the
/// legacy solver since the server started, and the game time in seconds the last tick covered
/// (after the clamp).
#[byond_fn]
fn milla_get_air_model() -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let values: Vec<ByondValue> = internal_get_air_model()
        .iter()
        .map(|v: &f32| (*v).to_byond())
        .collect::<Result<_, _>>()?;
    values.as_slice().to_byond()
}

/// Rust version of reading the air model settings.
pub(crate) fn internal_get_air_model() -> [f32; 6] {
    let relaxed = std::sync::atomic::Ordering::Relaxed;
    let (model, scales) = *flux::air_control();
    [
        match model {
            AirModel::Legacy => 0.0,
            AirModel::Flux => 1.0,
        },
        scales.breach,
        scales.spread,
        scales.mixing,
        FLUX_FALLBACKS.load(relaxed) as f32,
        TICK_SECONDS.load(relaxed),
    ]
}

#[byond_fn]
fn milla_reset() -> ByondResult<ByondValue> {
    if let Some(buffers) = BUFFERS.get() {
        buffers.clear_and_free_z_levels();
    }
    {
        let mut interesting = INTERESTING_TILES.lock().unwrap();
        interesting.clear();
        interesting.shrink_to_fit();
    }

    {
        let mut tracked = TRACKED_PRESSURE_TILES.lock().unwrap();
        tracked.clear();
        tracked.shrink_to_fit();
    }

    Ok(ByondValue::NULL)
}

// Yay, tests!
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_read_outside_the_model_is_an_error() {
        // Not z 0: set_get_loop panics there for lack of BYOND and may poison that level's lock.
        let level = 5;
        BUFFERS.get_or_init(Buffers::new).init_to(level);
        for (x, y, z) in [
            (0, 0, -1),
            (0, 0, i16::MAX as i32),
            (-1, 0, level),
            (0, MAP_SIZE as i32, level),
        ] {
            assert!(internal_get_tile(x, y, z).is_err(), "({x}, {y}, {z})");
        }
        assert!(internal_get_tile(0, 0, level).is_ok());
    }

    #[test]
    fn failed_reads_are_reported_once_a_minute() {
        let mut reads = FailedReads {
            last_report: None,
            unreported: 0,
        };
        let start = Instant::now();
        assert_eq!(reads.count(start), Some(1));
        assert_eq!(reads.count(start), None);
        assert_eq!(reads.count(start + Duration::from_secs(59)), None);
        assert_eq!(reads.count(start + Duration::from_secs(60)), Some(3));
        assert_eq!(reads.count(start + Duration::from_secs(61)), None);
    }

    // The data set by internal_set_tile() should be retrieved by internal_get_tile().
    #[test]
    fn set_get_loop() {
        let test_z = 0;
        internal_initialize(test_z).unwrap();

        // Set some arbitrary data.
        internal_set_tile(
            BUFFERS.get().unwrap(),
            1,
            2,
            test_z,
            // airtight directions
            None,
            None,
            None,
            None,
            // atmos_mode, environment
            None,
            None,
            // gases - четные индексы 0, остальные 1
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            // temperature
            None,
            // thermal_energy
            None,
            // innate_heat_capacity
            Some(1.0),
            // hotspot_temperature, hotspot_volume
            None,
            Some(1.0),
        )
        .unwrap();

        // Check that we got the same data back.
        {
            let tile = internal_get_tile(1, 2, test_z).unwrap();
            for gas in 0..GAS_COUNT {
                if gas % 2 == 0 {
                    assert_eq!(tile.gases.values[gas], 0.0, "{}", gas);
                } else {
                    assert_eq!(tile.gases.values[gas], 1.0, "{}", gas);
                }
            }
            assert_eq!(tile.thermal_energy, 0.0);
            assert_eq!(tile.innate_heat_capacity, 1.0);
            assert_eq!(tile.hotspot_temperature, 0.0);
            assert_eq!(tile.hotspot_volume, 1.0);
        }

        // Set a different set of arbitrary data.
        internal_set_tile(
            BUFFERS.get().unwrap(),
            1,
            1,
            test_z,
            // airtight directions
            None,
            None,
            None,
            None,
            // atmos_mode, environment
            None,
            None,
            // gases - нечетные индексы 1, остальные 0
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            None,
            Some(1.0),
            // temperature
            None,
            // thermal_energy
            Some(1.0),
            // innate_heat_capacity
            None,
            // hotspot_temperature, hotspot_volume
            Some(1.0),
            None,
        )
        .unwrap();

        // Check that we got the same data back.
        {
            let tile = internal_get_tile(1, 1, test_z).unwrap();
            for gas in 0..GAS_COUNT {
                if gas % 2 == 0 {
                    assert_eq!(tile.gases.values[gas], 1.0, "{}", gas);
                } else {
                    assert_eq!(tile.gases.values[gas], 0.0, "{}", gas);
                }
            }
            assert_eq!(tile.thermal_energy, 1.0);
            assert_eq!(tile.innate_heat_capacity, 0.0);
            assert_eq!(tile.hotspot_temperature, 1.0);
            assert_eq!(tile.hotspot_volume, 0.0);
        }
    }

    // Every gas gets its own bit in a watched tile's summary, in the order BYOND's MILLA_INDEX_*
    // puts them, so BYOND can find a gas's bit as 1 << (MILLA_INDEX_<gas> - MILLA_INDEX_OXYGEN).
    #[test]
    fn watched_tile_gas_bits() {
        type Setter = fn(&mut GasSet, f32);
        // (name, setter, BYOND's MILLA_INDEX_<gas>)
        let gases: [(&str, Setter, u32); GAS_COUNT] = [
            ("oxygen", GasSet::set_o2, 2),
            ("carbon dioxide", GasSet::set_co2, 3),
            ("nitrogen", GasSet::set_n2, 4),
            ("plasma", GasSet::set_plasma, 5),
            ("nitrous oxide", GasSet::set_n2o, 6),
            ("agent b", GasSet::set_agent_b, 7),
            ("hydrogen", GasSet::set_hydrogen, 8),
            ("water vapor", GasSet::set_water_vapor, 9),
            ("tritium", GasSet::set_tritium, 10),
            ("bz", GasSet::set_bz, 11),
            ("pluoxium", GasSet::set_pluoxium, 12),
            ("miasma", GasSet::set_miasma, 13),
            ("freon", GasSet::set_freon, 14),
            ("nitrium", GasSet::set_nitrium, 15),
            ("healium", GasSet::set_healium, 16),
            ("proto nitrate", GasSet::set_proto_nitrate, 17),
            ("zauker", GasSet::set_zauker, 18),
            ("halon", GasSet::set_halon, 19),
            ("helium", GasSet::set_helium, 20),
            ("antinoblium", GasSet::set_antinoblium, 21),
            ("hypernoblium", GasSet::set_hypernoblium, 22),
        ];
        assert_eq!(GAS_COUNT, 21);
        // BYOND does bit math on 24-bit integers.
        assert!(GAS_COUNT <= 24);

        let mut all_bits: u32 = 0;
        for (name, set, byond_index) in gases {
            let expected = 1u32 << (byond_index - 2);

            let mut tile = Tile::new();
            set(&mut tile.gases, 1.0);
            let (_, bits, _) = summarize_watched_tile(&tile);
            assert_eq!(bits, expected, "{} has the wrong bit", name);

            // Just under the line is not there, just over it is.
            set(&mut tile.gases, WATCHED_GAS_PRESENT_MOLES);
            assert_eq!(summarize_watched_tile(&tile).1, 0, "{} at the line", name);
            set(&mut tile.gases, WATCHED_GAS_PRESENT_MOLES * 1.01);
            assert_eq!(summarize_watched_tile(&tile).1, expected, "{} over", name);

            all_bits |= expected;
        }
        assert_eq!(all_bits, (1 << GAS_COUNT) - 1);
        assert_eq!(WATCHED_TILE_UNKNOWN.1, all_bits);
        assert!(WATCHED_TILE_UNKNOWN.0 < 0.0);
        // Never at or under MINIMUM_MOLE_COUNT, so no scrubber skips on a tile MILLA doesn't have.
        assert_eq!(WATCHED_TILE_UNKNOWN.2, f32::MAX);

        // Every gas just at the line still adds up to less than BYOND's MINIMUM_MOLE_COUNT, so a
        // scrubber that sees none of its gases' bits would not have scrubbed.
        let mut tile = Tile::new();
        for (_, set, _) in gases {
            set(&mut tile.gases, WATCHED_GAS_PRESENT_MOLES);
        }
        assert_eq!(summarize_watched_tile(&tile).1, 0);
        assert!(tile.gases.moles() < 0.01 * 0.9);
    }

    // The pressure is the one BYOND works out from milla_get_tile().
    #[test]
    fn watched_tile_pressure() {
        let mut tile = Tile::new();
        tile.gases.set_o2(20.0);
        tile.gases.set_n2(80.0);
        tile.gases.set_water_vapor(1.0);
        tile.thermal_energy = tile.heat_capacity() * T20C;
        let (pressure, bits, _) = summarize_watched_tile(&tile);
        let expected = 101.0 * R_IDEAL_GAS_EQUATION * tile.temperature() / TILE_VOLUME;
        assert!(
            (pressure - expected).abs() < 0.001,
            "{} vs {}",
            pressure,
            expected
        );
        assert_eq!(bits, (1 << GAS_O2) | (1 << GAS_N2) | (1 << GAS_WATER_VAPOR));
        assert_eq!(summarize_watched_tile(&Tile::new()), (0.0, 0, 0.0));
    }

    // Gases BYOND would drop when it copies the tile (at or under MOLAR_ACCURACY) add no pressure.
    #[test]
    fn watched_tile_pressure_skips_traces() {
        let mut tile = Tile::new();
        tile.gases.set_n2(100.0);
        tile.gases.set_o2(MOLAR_ACCURACY);
        tile.gases.set_plasma(MOLAR_ACCURACY * 0.5);
        tile.thermal_energy = tile.heat_capacity() * 8000.0;
        let (pressure, _, _) = summarize_watched_tile(&tile);
        let expected = 100.0 * R_IDEAL_GAS_EQUATION * tile.temperature() / TILE_VOLUME;
        assert!(
            (pressure - expected).abs() < 0.001,
            "{} vs {}",
            pressure,
            expected
        );
    }

    // The scrubbed moles are the f32 sum of CO2, plasma and N2O that BYOND keeps when it copies the
    // tile (each over MOLAR_ACCURACY), and no other gas adds to them.
    #[test]
    fn watched_tile_scrub_moles() {
        type Setter = fn(&mut GasSet, f32);
        let scrubbed: [(&str, Setter); 3] = [
            ("carbon dioxide", GasSet::set_co2),
            ("plasma", GasSet::set_plasma),
            ("nitrous oxide", GasSet::set_n2o),
        ];
        // BYOND's vent_scrubber/on filter, as gas indexes.
        assert_eq!(WATCHED_SCRUB_GASES, [GAS_CO2, GAS_PLASMA, GAS_N2O]);

        // Every other gas counts for nothing.
        let mut tile = Tile::new();
        for gas in 0..GAS_COUNT {
            if !WATCHED_SCRUB_GASES.contains(&gas) {
                tile.gases.values[gas] = 1.0;
            }
        }
        tile.gases.set_dirty();
        assert_eq!(summarize_watched_tile(&tile).2, 0.0);

        for (name, set) in scrubbed {
            let mut tile = Tile::new();
            set(&mut tile.gases, 0.005);
            assert_eq!(summarize_watched_tile(&tile).2, 0.005, "{} alone", name);
            // What BYOND drops when it copies the tile is not counted; just over it is.
            set(&mut tile.gases, MOLAR_ACCURACY);
            assert_eq!(
                summarize_watched_tile(&tile).2,
                0.0,
                "{} at MOLAR_ACCURACY",
                name
            );
            set(&mut tile.gases, MOLAR_ACCURACY * 1.01);
            assert_eq!(
                summarize_watched_tile(&tile).2,
                MOLAR_ACCURACY * 1.01,
                "{} over MOLAR_ACCURACY",
                name
            );
        }

        // Traces of all three, between the gas bit's line and MINIMUM_MOLE_COUNT, bit for bit.
        let (co2, plasma, n2o) = (0.0031f32, 0.0047f32, 0.0019f32);
        let mut tile = Tile::new();
        tile.gases.set_o2(20.0);
        tile.gases.set_n2(80.0);
        tile.gases.set_co2(co2);
        tile.gases.set_plasma(plasma);
        tile.gases.set_n2o(n2o);
        tile.gases.set_bz(MOLAR_ACCURACY * 0.5);
        let (_, bits, scrub_moles) = summarize_watched_tile(&tile);
        assert_eq!(scrub_moles.to_bits(), (co2 + plasma + n2o).to_bits());
        assert!(
            scrub_moles > 0.0096 && scrub_moles < 0.0098,
            "{}",
            scrub_moles
        );
        let scrub_bits = (1 << GAS_CO2) | (1 << GAS_PLASMA) | (1 << GAS_N2O);
        assert_eq!(bits & scrub_bits, scrub_bits);
    }

    // Each slot gives its tile's pressure and gas bits; a tile MILLA doesn't have (no such
    // z-level, coordinates off the map) and a freed slot give WATCHED_TILE_UNKNOWN.
    #[test]
    fn watched_tiles_report_unknown_tiles() {
        // Not z 0: set_get_loop panics there for lack of BYOND and may poison that level's lock.
        let z = 5;
        let buffers = BUFFERS.get_or_init(Buffers::new);
        buffers.init_to(z);
        let index = ZLevel::maybe_get_index(4, 7).unwrap();
        {
            let active = buffers.get_active().read().unwrap();
            let mut level = active.0[z as usize].write().unwrap();
            let tile = level.get_tile_mut(index);
            tile.gases.set_n2(50.0);
            tile.gases.set_co2(0.003);
            tile.gases.set_plasma(0.002);
            tile.gases.set_n2o(0.004);
            tile.thermal_energy = tile.heat_capacity() * T20C;
        }
        let known = internal_watch_tile(4, 7, z);
        let no_level = internal_watch_tile(4, 7, MAX_Z_LEVELS + 1);
        let off_map = internal_watch_tile(-1, 7, z);
        let freed = internal_watch_tile(5, 7, z);
        internal_unwatch_tile(freed);
        let summaries = internal_get_watched_tiles().unwrap();
        let slot = |s: usize| {
            (
                summaries[s * WATCHED_TILE_SIZE],
                summaries[s * WATCHED_TILE_SIZE + 1],
                summaries[s * WATCHED_TILE_SIZE + 2],
            )
        };
        let expected = 50.009 * R_IDEAL_GAS_EQUATION * T20C / TILE_VOLUME;
        assert!(
            (slot(known).0 - expected).abs() < 0.01,
            "{:?} vs {}",
            slot(known),
            expected
        );
        assert_eq!(
            slot(known).1,
            ((1 << GAS_N2) | (1 << GAS_CO2) | (1 << GAS_PLASMA) | (1 << GAS_N2O)) as f32
        );
        // The third value of the slot, as BYOND reads it at MILLA_WATCHED_SCRUB_MOLES.
        assert_eq!(
            slot(known).2.to_bits(),
            (0.003f32 + 0.002 + 0.004).to_bits()
        );
        let unknown = (
            WATCHED_TILE_UNKNOWN.0,
            WATCHED_TILE_UNKNOWN.1 as f32,
            WATCHED_TILE_UNKNOWN.2,
        );
        assert_eq!(slot(no_level), unknown);
        assert_eq!(slot(off_map), unknown);
        // Another test may have taken the freed slot again in the meantime.
        if WATCHED_TILES
            .lock()
            .unwrap()
            .get(freed)
            .copied()
            .flatten()
            .is_none()
        {
            assert_eq!(slot(freed), unknown);
        }
        internal_unwatch_tile(known);
        internal_unwatch_tile(no_level);
        internal_unwatch_tile(off_map);
    }

    // Freed slots get reused, and unwatching a slot that isn't there does nothing.
    #[test]
    fn watched_tile_slots() {
        let a = internal_watch_tile(1, 1, 0);
        let b = internal_watch_tile(2, 2, 0);
        assert_ne!(a, b);
        internal_unwatch_tile(a);
        let c = internal_watch_tile(3, 3, 0);
        assert_eq!(a, c);
        internal_unwatch_tile(usize::MAX);
        {
            let watched_tiles = WATCHED_TILES.lock().unwrap();
            assert_eq!(watched_tiles[b], Some((2, 2, 0)));
            assert_eq!(watched_tiles[c], Some((3, 3, 0)));
        }
        internal_unwatch_tile(b);
        internal_unwatch_tile(c);
    }
}
