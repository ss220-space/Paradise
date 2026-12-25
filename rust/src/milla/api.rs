use crate::logging;
use crate::milla::constants::*;
use crate::milla::conversion;
use crate::milla::model::*;
use crate::milla::simulate;
use crate::milla::statics::*;
use crate::milla::tick;
use meowtonin::ToByond;
use meowtonin::{
    byond, byond_fn, call_global, misc::block, strid::lookup_string_id, ByondError, ByondResult,
    ByondValue, ByondValueType, ByondXYZ, FromByond,
};
use std::env;
use std::error::Error;
use std::mem::MaybeUninit;
use std::thread;
use std::time::Instant;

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

/// BYOND API for loading a block of turfs into MILLA with their default air.
#[byond_fn]
fn milla_load_turfs(
    data_property: ByondValue,
    low_corner: ByondValue,
    high_corner: ByondValue,
) -> ByondResult<ByondValue> {
    let property_ref = data_property.get_string()?;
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
        let property: ByondValue = turf.read_var_unsafe(&property_ref)?;
        let data = property.read_list()?;

        if data.len() != 32 {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!(
                    "data property has the wrong length: {} vs {}",
                    data.len(),
                    35
                ),
            )));
        }

        internal_set_tile(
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

        internal_reset_superconductivity(x as i32 - 1, y as i32 - 1, z as i32 - 1)?;
        internal_reduce_superconductivity(
            x as i32 - 1,
            y as i32 - 1,
            z as i32 - 1,
            // superconductivity values - data[28-31]
            conversion::bounded_byond_to_option_f32(&data[28], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[29], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[30], 0.0, 1.0)?,
            conversion::bounded_byond_to_option_f32(&data[31], 0.0, 1.0)?,
        )?;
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
#[byond_fn]
fn milla_set_tile_airtight(
    turf: ByondValue,
    airtight_north: ByondValue,
    airtight_east: ByondValue,
    airtight_south: ByondValue,
    airtight_west: ByondValue,
) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();
    internal_set_tile(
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
    Ok(ByondValue::NULL)
}

/// Rust version of setting the atmos details of a tile.
#[allow(clippy::too_many_arguments)]
pub(crate) fn internal_set_tile(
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
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let tile =
        z_level.get_tile_mut(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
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

/// BYOND API for fetching the atmos details of a tile.
#[byond_fn]
fn milla_get_tile(turf: ByondValue, mut list: ByondValue) -> ByondResult<ByondValue> {
    logging::setup_panic_handler();
    let (x, y, z): (i16, i16, i16) = turf
        .xyz()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "bad coordinates",
        )))?
        .into();

    let tile =
        std::panic::catch_unwind(|| internal_get_tile(x as i32 - 1, y as i32 - 1, z as i32 - 1))
            .ok()
            .and_then(|r| r.ok())
            .unwrap_or_else(|| {
                let mut air = Tile::new();
                air.gases.set_o2(20.0);
                air.gases.set_n2(80.0);
                air.thermal_energy = air.heat_capacity() * T20C;
                air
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
    let z_level = active.0[z as usize].read().unwrap();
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
    x: i32,
    y: i32,
    z: i32,
    north: Option<f32>,
    east: Option<f32>,
    south: Option<f32>,
    west: Option<f32>,
) -> ByondResult<()> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let tile =
        z_level.get_tile_mut(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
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
    internal_reset_superconductivity(x as i32 - 1, y as i32 - 1, z as i32 - 1)?;
    Ok(ByondValue::NULL)
}

/// Rust version of resetting the superconductivity of a tile.
pub(crate) fn internal_reset_superconductivity(x: i32, y: i32, z: i32) -> ByondResult<()> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let tile =
        z_level.get_tile_mut(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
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
    x: i32,
    y: i32,
    z: i32,
    temperature: f32,
    volume: f32,
) -> ByondResult<()> {
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to write during asynchronous, read-only atmos. Use a /datum/milla_safe/...",
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    let tile =
        z_level.get_tile_mut(ZLevel::maybe_get_index(x, y).ok_or(ByondError::Boxed(Box::<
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
        simulate::adjust_hotspot(tile, excess_thermal_energy);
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

/// BYOND API for starting an atmos tick.
#[byond_fn]
fn milla_spawn_tick_thread() -> ByondResult<ByondValue> {
    #[expect(
        clippy::disallowed_methods,
        reason = "one tick thread at a time, started by SSair"
    )]
    thread::spawn(|| -> Result<(), ByondError> {
        let now = Instant::now();
        let buffers = BUFFERS.get_or_init(Buffers::new);
        let result = tick::tick(buffers);
        TICK_TIME.store(
            now.elapsed().as_millis() as usize,
            std::sync::atomic::Ordering::Relaxed,
        );
        if result.is_ok() {
            let _: () = call_global("milla_tick_finished", ByondValue::new_list())?;
        } else {
            let err = format!("MILLA tick error:\n----\n{:#?}\n----", result);
            let _: () = call_global("milla_tick_error", &[ByondValue::new_string(err)])?;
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
    let buffers = BUFFERS
        .get()
        .ok_or(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "BUFFERS not initialized.",
        )))?;
    let active = buffers.get_active().read().unwrap();
    let maybe_z_level = active.0[z as usize].try_write();
    if maybe_z_level.is_err() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            "Tried to freeze or unfreeze during asynchronous, read-only atmos. Use a /datum/milla_safe/..."
        )));
    }
    let mut z_level = maybe_z_level.unwrap();
    z_level.frozen = frozen;
    Ok(ByondValue::NULL)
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

    // The data set by internal_set_tile() should be retrieved by internal_get_tile().
    #[test]
    fn set_get_loop() {
        let test_z = 0;
        internal_initialize(test_z).unwrap();

        // Set some arbitrary data.
        internal_set_tile(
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
}
