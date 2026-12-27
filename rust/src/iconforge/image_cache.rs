use super::universal_icon::{UniversalIcon, UniversalIconData};
use dashmap::DashMap;
use dmi::{
    dirs::{Dirs, ALL_DIRS, CARDINAL_DIRS},
    icon::{dir_to_dmi_index, Icon, IconState},
};
use image::RgbaImage;
use once_cell::sync::Lazy;
use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Mutex, PoisonError};
use std::{hash::BuildHasherDefault, io::Cursor, path::PathBuf, sync::Arc};
use tracy_full::zone;
use twox_hash::XxHash64;

use meowtonin::{ByondError, ByondResult};
use std::error::Error;

pub static CACHE_ACTIVE: AtomicUsize = AtomicUsize::new(0);

struct CacheGuard;

impl CacheGuard {
    fn new() -> Self {
        CACHE_ACTIVE.fetch_add(1, Ordering::SeqCst);
        CacheGuard
    }
}

impl Drop for CacheGuard {
    fn drop(&mut self) {
        CACHE_ACTIVE.fetch_sub(1, Ordering::SeqCst);
    }
}

/// A cache of UniversalIcon to UniversalIconData. In order for something to exist in this cache, it must have had any transforms applied to the images.
static ICON_STATES: Lazy<
    DashMap<UniversalIcon, Arc<UniversalIconData>, BuildHasherDefault<XxHash64>>,
> = Lazy::new(|| DashMap::with_hasher(BuildHasherDefault::<XxHash64>::default()));

pub fn image_cache_contains(icon: &UniversalIcon) -> bool {
    let _guard = CacheGuard::new();
    ICON_STATES.contains_key(icon)
}

pub fn image_cache_clear() {
    let _guard = CacheGuard::new();
    ICON_STATES.clear();
}

impl UniversalIcon {
    /// Gets this icon's associated DMI, then picks out a UniversalIconData for the IconState.
    /// If flatten is true, will output only one dir and frame (defaulting to SOUTH/1 if unscoped) regardless of the input uni_icon
    /// Returns with True if the UniversalIconData is pre-cached (and shouldn't have new transforms applied)
    pub fn get_image_data(
        &self,
        sprite_name: &String,
        cached: bool,
        must_be_cached: bool,
        flatten: bool,
    ) -> ByondResult<(Arc<UniversalIconData>, bool)> {
        zone!("universal_icon_to_image_data");
        let _guard = CacheGuard::new();
        if cached {
            zone!("check_image_cache");
            if let Some(entry) = ICON_STATES.get(self) {
                return Ok((entry.value().to_owned(), true));
            }
            if must_be_cached {
                return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Image was requested but does not exist in the cache. It's likely that the icon state doesn't exist: {self} - while generating '{sprite_name}'"))));
            }
        }
        let state = match get_dmi_state(&self.icon_file, &self.icon_state)? {
            Some(state) => state,
            None => {
                return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                    format!(
                        "Could not find associated icon state {} for {sprite_name}",
                        self.icon_state
                    ),
                )));
            }
        };

        let mut dirs = state.dirs as usize;
        let mut dir_index = 0;

        if let Some(dir_bits) = self.dir {
            // Consider 0 to be "unscoped"
            if dir_bits > 0 {
                dirs = 1;
                dir_index = match Dirs::from_bits(dir_bits) {
                    Some(dir) => {
                        if (state.dirs == 1 && dir != Dirs::SOUTH)
                            || (state.dirs == 4 && !CARDINAL_DIRS.contains(&dir))
                            || (state.dirs == 8 && !ALL_DIRS.contains(&dir))
                        {
                            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!(
                                "Dir specified {dir} is not in the set of valid dirs ({} dirs) for icon_state \"{}\" for {sprite_name}", state.dirs, state.name
                            ))));
                        }
                        match dir_to_dmi_index(&dir) {
                            Some(index) => index,
                            None => {
                                return Err(ByondError::Boxed(
                                    Box::<dyn Error + Send + Sync>::from(format!(
                                        "Invalid dir in dir ordering {dir} for {sprite_name}"
                                    )),
                                ));
                            }
                        }
                    }
                    None => {
                        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                            format!("Invalid dir number {dir_bits} for {sprite_name}"),
                        )));
                    }
                };
            } else if flatten {
                dirs = 1;
                dir_index = 0;
            }
        } else if flatten {
            dirs = 1;
            dir_index = 0;
        }

        let mut frames = state.frames as usize;
        let mut frame_offset: usize = 0;

        if let Some(frame) = self.frame {
            // Consider 0 to be "unscoped"
            // Also no underflow please
            if frame > 0 {
                frames = 1;
                frame_offset = frame as usize - 1;
                if state.frames < frame {
                    return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!(
                        "Specified frame \"{frame}\" is larger than the number of frames ({}) for icon_state \"{}\" in sprite \"{sprite_name}\"",
                        state.frames, state.name
                    ))));
                }
            } else if flatten {
                frames = 1;
                frame_offset = 0;
            }
        } else if flatten {
            frames = 1;
            frame_offset = 0;
        }

        let mut images: Vec<RgbaImage> = Vec::new();

        for frame_index in frame_offset..(frame_offset + frames) {
            for dir_offset in dir_index..(dir_index + dirs) {
                match state
                    .images
                    .get((frame_index * state.dirs as usize) + dir_offset)
                {
                    Some(image) => images.push(image.clone()),
                    None => {
                        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Somehow got out of bounds image for dir {dir_index} and frame {frame_offset} on {sprite_name}!"))));
                    }
                }
            }
        }

        let result = Arc::new(UniversalIconData {
            images,
            frames: frames as u32,
            dirs: dirs as u8,
            delay: if frames > 1 {
                state.delay.to_owned()
            } else {
                None
            },
            loop_flag: state.loop_flag,
            rewind: state.rewind,
        });

        // Don't insert into the cache here, because the cache should only contain transformed images.
        Ok((result, false))
    }
}

pub fn cache_transformed_images(uni_icon: &UniversalIcon, image_data: Arc<UniversalIconData>) {
    zone!("cache_transformed_images");
    let _guard = CacheGuard::new();
    ICON_STATES.insert(uni_icon.to_owned(), image_data.to_owned());
}

/* ---- DMI STATE CACHING ---- */
type StateKey = (String, String);
type StateMap = DashMap<StateKey, Option<Arc<IconState>>, BuildHasherDefault<XxHash64>>;
type FoundStates = HashMap<String, Option<Arc<IconState>>>;

/// Decoded icon states by (DMI path, state name); `None` when the DMI has no such state.
/// Only the states asked for are kept: no whole DMI outlives its decode, so a state not asked for yet decodes
/// its DMI again.
static DMI_STATES: Lazy<StateMap> =
    Lazy::new(|| DashMap::with_hasher(BuildHasherDefault::<XxHash64>::default()));

/// One lock per DMI path, held while that DMI is decoded and its states are stored in `DMI_STATES`, so threads
/// that miss states of the same DMI at once wait for one decode instead of each decoding it.
static DMI_DECODING: Lazy<DashMap<String, Arc<Mutex<()>>, BuildHasherDefault<XxHash64>>> =
    Lazy::new(|| DashMap::with_hasher(BuildHasherDefault::<XxHash64>::default()));

/// Switches inside the decode path, so tests can line threads up in a race instead of hoping for one.
#[cfg(test)]
mod hooks {
    use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
    use std::time::{Duration, Instant};

    /// Calls of `cut_states`, counted before it takes the DMI's lock.
    pub static ARRIVALS: AtomicUsize = AtomicUsize::new(0);
    pub static DECODES_STARTED: AtomicUsize = AtomicUsize::new(0);
    /// When not 0, a decode waits until this many `cut_states` calls have arrived.
    pub static HOLD_FOR_ARRIVALS: AtomicUsize = AtomicUsize::new(0);
    /// When not 0, a decode waits until this many decodes have started.
    pub static HOLD_FOR_DECODES: AtomicUsize = AtomicUsize::new(0);
    /// Decodes that waited and saw their condition met before `HOLD_LIMIT`.
    pub static HOLDS_MET: AtomicUsize = AtomicUsize::new(0);
    pub static PANIC_IN_DECODE: AtomicBool = AtomicBool::new(false);
    /// A hold gives up after this, so a mutant that blocks the other thread fails the test instead of hanging it.
    const HOLD_LIMIT: Duration = Duration::from_secs(5);

    pub fn reset() {
        for counter in [
            &ARRIVALS,
            &DECODES_STARTED,
            &HOLD_FOR_ARRIVALS,
            &HOLD_FOR_DECODES,
            &HOLDS_MET,
        ] {
            counter.store(0, Ordering::SeqCst);
        }
        PANIC_IN_DECODE.store(false, Ordering::SeqCst);
    }

    pub fn on_decode() {
        DECODES_STARTED.fetch_add(1, Ordering::SeqCst);
        if PANIC_IN_DECODE.load(Ordering::SeqCst) {
            panic!("test decode panic");
        }
        let arrivals = HOLD_FOR_ARRIVALS.load(Ordering::SeqCst);
        let decodes = HOLD_FOR_DECODES.load(Ordering::SeqCst);
        if arrivals == 0 && decodes == 0 {
            return;
        }
        let deadline = Instant::now() + HOLD_LIMIT;
        while ARRIVALS.load(Ordering::SeqCst) < arrivals
            || DECODES_STARTED.load(Ordering::SeqCst) < decodes
        {
            if Instant::now() > deadline {
                return;
            }
            std::thread::sleep(Duration::from_millis(1));
        }
        HOLDS_MET.fetch_add(1, Ordering::SeqCst);
    }
}

#[cfg(test)]
static DECODES_BY_PATH: Lazy<DashMap<String, usize>> = Lazy::new(DashMap::new);
#[cfg(test)]
static FALLBACKS_BY_PATH: Lazy<DashMap<String, usize>> = Lazy::new(DashMap::new);
/// Bands copied by the last band decode, and the capacity of its band buffer in bytes.
#[cfg(test)]
static LAST_KEPT_BANDS: AtomicUsize = AtomicUsize::new(0);
#[cfg(test)]
static LAST_BAND_CAPACITY: AtomicUsize = AtomicUsize::new(0);

pub fn icon_cache_clear() {
    let _guard = CacheGuard::new();
    DMI_STATES.clear();
    DMI_DECODING.clear();
}

#[expect(clippy::disallowed_methods, reason = "read once, on the BYOND thread")]
pub static ICON_ROOT: Lazy<PathBuf> = Lazy::new(|| std::env::current_dir().unwrap());

/// Reads the world directory into `ICON_ROOT`. Call it on the BYOND thread (from a `byond_fn`)
/// before starting jobs: BYOND changes the process working directory for a moment inside its
/// own file procs, so a job thread must never be the first to read it.
pub fn pin_icon_root() {
    Lazy::force(&ICON_ROOT);
}

/// Resolves a path given by DM (relative to the world directory) against `ICON_ROOT`, so job
/// threads never open a path relative to the moving working directory.
pub fn resolve_path(path: &str) -> PathBuf {
    ICON_ROOT.join(path)
}

fn boxed_error(message: String) -> ByondError {
    ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(message))
}

fn parse_error(icon_path: &str, err: impl std::fmt::Display) -> ByondError {
    boxed_error(format!("DMI '{icon_path}' failed to parse - {err}"))
}

fn read_dmi_bytes(icon_path: &str) -> ByondResult<Vec<u8>> {
    zone!("open_dmi_file");
    let full_path = resolve_path(icon_path);
    std::fs::read(&full_path).map_err(|err| {
        boxed_error(format!(
            "Failed to open DMI '{}' (resolved to '{}') - {}",
            icon_path,
            full_path.display(),
            err
        ))
    })
}

fn tile_count(state: &IconState) -> usize {
    state.dirs as usize * state.frames as usize
}

/// The wanted states of a DMI with the index of their first tile in the sheet. Only the first state of a name
/// counts, as BYOND picks it.
fn chosen_states<'a>(meta: &'a Icon, wanted: &HashSet<&str>) -> Vec<(usize, &'a IconState)> {
    let mut chosen = Vec::with_capacity(wanted.len());
    let mut seen: HashSet<&str> = HashSet::with_capacity(wanted.len());
    let mut start = 0;
    for state in &meta.states {
        if wanted.contains(state.name.as_str()) && seen.insert(state.name.as_str()) {
            chosen.push((start, state));
        }
        start += tile_count(state);
    }
    chosen
}

/// One tile out of `band`, a buffer of whole 8-bit RGBA sheet rows one tile high.
fn crop_tile(
    band: &[u8],
    stride: usize,
    width: u32,
    height: u32,
    column: usize,
) -> Result<RgbaImage, String> {
    let row_bytes = width as usize * 4;
    let x = column * row_bytes;
    let mut pixels = Vec::with_capacity(row_bytes * height as usize);
    for row in 0..height as usize {
        let start = row * stride + x;
        let line = band
            .get(start..start + row_bytes)
            .ok_or_else(|| String::from("tile out of its band"))?;
        pixels.extend_from_slice(line);
    }
    RgbaImage::from_raw(width, height, pixels)
        .ok_or_else(|| String::from("tile buffer of the wrong size"))
}

/// Decodes a DMI's PNG row by row as `Icon::load` does (EXPAND and ALPHA, grey+alpha expanded to RGBA) and cuts
/// the tiles in `needed` (by index in the sheet) out of each band, a row of tiles. Bands without a needed tile
/// are inflated but not copied, so the most decoded pixels alive at once is one band.
/// Returns `None` for a PNG this does not decode (interlaced, or not 8-bit RGBA or grey+alpha after the
/// transformations); `Icon::load` decodes those. A 16-bit RGB or RGBA PNG is an error: `Icon::load` panics on it.
fn crop_tiles(
    bytes: &[u8],
    meta: &Icon,
    needed: &[bool],
) -> Result<Option<HashMap<usize, RgbaImage>>, String> {
    zone!("crop_tiles");
    let png_error = |err: png::DecodingError| format!("PNG decode failed - {err}");
    let mut decoder = png::Decoder::new(Cursor::new(bytes));
    decoder.set_transformations(png::Transformations::EXPAND | png::Transformations::ALPHA);
    let mut reader = decoder.read_info().map_err(png_error)?;
    let (img_width, img_height, interlaced) = {
        let info = reader.info();
        (info.width, info.height, info.interlaced)
    };
    let grey = match reader.output_color_type() {
        (png::ColorType::Rgba, png::BitDepth::Eight) => false,
        (png::ColorType::GrayscaleAlpha, png::BitDepth::Eight) => true,
        // 16-bit RGB arrives here as RGBA (ALPHA). dmi 0.5.0's `Icon::load` panics on 16-bit RGBA (its buffer
        // length check), so it must not get one.
        (png::ColorType::Rgba, png::BitDepth::Sixteen) => {
            return Err(String::from("16-bit RGB and RGBA PNGs are not supported"))
        }
        _ => return Ok(None),
    };
    let (width, height) = (meta.width, meta.height);
    // `Icon::load_meta` already refuses these sizes; checked again so a bad one can't divide by zero here.
    if interlaced || width == 0 || height == 0 || img_width < width || img_height % height != 0 {
        return Ok(None);
    }
    let per_row = (img_width / width) as usize;
    let stride = img_width as usize * 4;
    let band_wanted: Vec<bool> = (0..(img_height / height) as usize)
        .map(|band| {
            needed
                .iter()
                .skip(band * per_row)
                .take(per_row)
                .any(|tile| *tile)
        })
        .collect();
    let mut tiles = HashMap::new();
    let mut band = Vec::with_capacity(stride * height as usize);
    #[cfg(test)]
    let mut kept_bands = 0;
    for y in 0..img_height {
        let row = reader
            .next_row()
            .map_err(png_error)?
            .ok_or_else(|| String::from("PNG ended before its last row"))?;
        let band_index = (y / height) as usize;
        if !band_wanted.get(band_index).is_some_and(|wanted| *wanted) {
            continue;
        }
        if grey {
            for pixel in row.data().chunks_exact(2) {
                if let [value, alpha] = pixel {
                    band.extend_from_slice(&[*value, *value, *value, *alpha]);
                }
            }
        } else {
            band.extend_from_slice(row.data());
        }
        if (y + 1) % height != 0 {
            continue;
        }
        let first = band_index * per_row;
        for (column, tile) in (first..first + per_row).enumerate() {
            if needed.get(tile).is_some_and(|needed| *needed) {
                tiles.insert(tile, crop_tile(&band, stride, width, height, column)?);
            }
        }
        band.clear();
        #[cfg(test)]
        {
            kept_bands += 1;
        }
    }
    // Reads the rest of the stream: the last IDAT's CRC, zlib's checksum and IEND, which `Icon::load` checks too.
    reader.finish().map_err(png_error)?;
    #[cfg(test)]
    {
        LAST_KEPT_BANDS.store(kept_bands, Ordering::SeqCst);
        LAST_BAND_CAPACITY.store(band.capacity(), Ordering::SeqCst);
    }
    Ok(Some(tiles))
}

/// Decodes the whole DMI with `Icon::load` and moves the wanted states out of it, for the PNGs `crop_tiles`
/// does not decode.
fn load_states(icon_path: &str, bytes: &[u8], wanted: &HashSet<&str>) -> ByondResult<FoundStates> {
    zone!("load_states");
    #[cfg(test)]
    {
        *FALLBACKS_BY_PATH.entry(icon_path.to_owned()).or_default() += 1;
    }
    let icon = Icon::load(Cursor::new(bytes)).map_err(|err| parse_error(icon_path, err))?;
    let mut found = FoundStates::with_capacity(wanted.len());
    for state in icon.states {
        if wanted.contains(state.name.as_str()) && !found.contains_key(&state.name) {
            found.insert(state.name.clone(), Some(Arc::new(state)));
        }
    }
    Ok(found)
}

/// Decodes one DMI for the `wanted` states and returns those it has. Only their tiles are copied.
fn decode_states(icon_path: &str, wanted: &HashSet<&str>) -> ByondResult<FoundStates> {
    zone!("decode_states");
    let bytes = read_dmi_bytes(icon_path)?;
    #[cfg(test)]
    {
        *DECODES_BY_PATH.entry(icon_path.to_owned()).or_default() += 1;
        hooks::on_decode();
    }
    let meta =
        Icon::load_meta(Cursor::new(&bytes[..])).map_err(|err| parse_error(icon_path, err))?;
    let chosen = chosen_states(&meta, wanted);
    let total_tiles: usize = meta.states.iter().map(tile_count).sum();
    let mut needed = vec![false; total_tiles];
    for (start, state) in &chosen {
        if let Some(tiles) = needed.get_mut(*start..*start + tile_count(state)) {
            tiles.fill(true);
        }
    }
    let Some(mut tiles) =
        crop_tiles(&bytes, &meta, &needed).map_err(|err| parse_error(icon_path, err))?
    else {
        return load_states(icon_path, &bytes, wanted);
    };
    let mut found = FoundStates::with_capacity(chosen.len());
    for (start, state) in chosen {
        let images = (start..start + tile_count(state))
            .map(|tile| {
                tiles.remove(&tile).ok_or_else(|| {
                    parse_error(
                        icon_path,
                        format!("state '{}' lies outside the image", state.name),
                    )
                })
            })
            .collect::<ByondResult<Vec<RgbaImage>>>()?;
        let mut state = state.clone();
        state.images = images;
        found.insert(state.name.clone(), Some(Arc::new(state)));
    }
    Ok(found)
}

/// Fills `DMI_STATES` with the `wanted` states of one DMI (a state the DMI lacks as `None`), decoding the DMI
/// at most once: a thread that finds the DMI being decoded waits, then decodes only the states still missing.
/// Returns what the cache holds for each wanted state.
fn cut_states(icon_path: &str, wanted: &HashSet<&str>) -> ByondResult<FoundStates> {
    zone!("cut_states");
    #[cfg(test)]
    hooks::ARRIVALS.fetch_add(1, Ordering::SeqCst);
    // Cloned out of the map, so no shard of it stays locked while this thread waits for the DMI.
    let lock = DMI_DECODING
        .entry(icon_path.to_owned())
        .or_default()
        .value()
        .clone();
    // The lock guards no data, so a decode that panicked left nothing half-done behind it.
    let _decoding = lock.lock().unwrap_or_else(PoisonError::into_inner);
    let mut found = FoundStates::with_capacity(wanted.len());
    let mut missing = HashSet::with_capacity(wanted.len());
    for name in wanted {
        match DMI_STATES.get(&(icon_path.to_owned(), (*name).to_owned())) {
            Some(cached) => {
                found.insert((*name).to_owned(), cached.value().clone());
            }
            None => {
                missing.insert(*name);
            }
        }
    }
    if missing.is_empty() {
        return Ok(found);
    }
    let mut decoded = decode_states(icon_path, &missing)?;
    for name in missing {
        let state = decoded.remove(name).flatten();
        // `icon_cache_clear` drops the DMI's lock too, so a thread that took the new one may have cut the same
        // state meanwhile: keep the one already cached.
        let cached = DMI_STATES
            .entry((icon_path.to_owned(), name.to_owned()))
            .or_insert(state);
        found.insert(name.to_owned(), cached.value().clone());
    }
    Ok(found)
}

/// Makes sure `DMI_STATES` holds every wanted state of one DMI, decoding the DMI at most once.
pub fn cache_dmi_states(icon_path: &str, wanted: &HashSet<&str>) -> ByondResult<()> {
    zone!("cache_dmi_states");
    let _guard = CacheGuard::new();
    let missing: HashSet<&str> = wanted
        .iter()
        .copied()
        .filter(|name| !DMI_STATES.contains_key(&(icon_path.to_owned(), (*name).to_owned())))
        .collect();
    if missing.is_empty() {
        return Ok(());
    }
    cut_states(icon_path, &missing).map(|_| ())
}

/// One decoded state of a DMI, from `DMI_STATES` or by decoding the DMI; `None` when the DMI lacks it.
pub fn get_dmi_state(icon_path: &str, icon_state: &str) -> ByondResult<Option<Arc<IconState>>> {
    zone!("get_dmi_state");
    let _guard = CacheGuard::new();
    if let Some(entry) = DMI_STATES.get(&(icon_path.to_owned(), icon_state.to_owned())) {
        return Ok(entry.value().clone());
    }
    let wanted = HashSet::from([icon_state]);
    Ok(cut_states(icon_path, &wanted)?.remove(icon_state).flatten())
}

#[cfg(test)]
mod tests {
    use super::super::universal_icon::Transform;
    use super::*;
    use dmi::icon::DmiVersion;
    use image::Rgba;
    use std::fs::File;
    use std::io::BufReader;

    // Job threads must open DM paths under the world root read once on the BYOND thread, never relative to
    // the working directory, which BYOND moves for a moment inside its own file procs.
    #[test]
    fn resolve_path_is_under_icon_root() {
        pin_icon_root();
        let path = resolve_path("icons/x.dmi");
        assert!(path.is_absolute(), "{} is relative", path.display());
        assert_eq!(path, ICON_ROOT.join("icons/x.dmi"));
    }

    // The caches are global: tests that fill or clear them run one at a time.
    static CACHE_TESTS: Mutex<()> = Mutex::new(());

    /// Takes the cache lock and starts from empty caches, as `iconforge_cleanup` leaves them.
    fn fresh_caches() -> std::sync::MutexGuard<'static, ()> {
        let lock = CACHE_TESTS.lock().unwrap_or_else(|e| e.into_inner());
        icon_cache_clear();
        image_cache_clear();
        hooks::reset();
        lock
    }

    fn test_dir(test: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("iconforge-{test}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    fn write_states(test: &str, states: Vec<IconState>) -> (PathBuf, String) {
        let dir = test_dir(test);
        let icon = Icon {
            version: DmiVersion::default(),
            width: 32,
            height: 32,
            states,
        };
        let path = dir.join("sheet.dmi");
        icon.save(&mut File::create(&path).unwrap()).unwrap();
        let path_str = path.to_string_lossy().into_owned();
        (dir, path_str)
    }

    /// A DMI with one 32x32 single-dir state per (name, red value).
    fn write_dmi(test: &str, states: &[(&str, u8)]) -> (PathBuf, String) {
        write_states(
            test,
            states
                .iter()
                .map(|(name, red)| IconState {
                    name: (*name).to_owned(),
                    images: vec![RgbaImage::from_pixel(32, 32, Rgba([*red, 0, 0, 255]))],
                    ..Default::default()
                })
                .collect(),
        )
    }

    fn decodes(path: &str) -> usize {
        DECODES_BY_PATH.get(path).map(|count| *count).unwrap_or(0)
    }

    fn fallbacks(path: &str) -> usize {
        FALLBACKS_BY_PATH.get(path).map(|count| *count).unwrap_or(0)
    }

    fn red_of(state: &IconState) -> u8 {
        state.images[0].get_pixel(0, 0).0[0]
    }

    fn uni_icon(path: &str, state: &str) -> UniversalIcon {
        UniversalIcon {
            icon_file: path.to_owned(),
            icon_state: state.to_owned(),
            dir: None,
            frame: None,
            transform: Vec::new(),
        }
    }

    fn load_whole(path: &str) -> Icon {
        Icon::load(BufReader::new(File::open(path).unwrap())).unwrap()
    }

    fn assert_same_state(got: &IconState, want: &IconState) {
        assert_eq!(got.name, want.name);
        assert_eq!(
            (got.dirs, got.frames),
            (want.dirs, want.frames),
            "{}",
            want.name
        );
        assert_eq!(got.delay, want.delay, "{}", want.name);
        assert_eq!(got.images.len(), want.images.len(), "{}", want.name);
        for (index, (a, b)) in got.images.iter().zip(&want.images).enumerate() {
            assert!(
                a == b,
                "state {} tile {index} differs from Icon::load",
                want.name
            );
        }
    }

    /// Every state of the DMI, asked for one at a time from empty caches, equals what `Icon::load` gives for the
    /// first state of that name.
    fn assert_states_match_icon_load(path: &str) {
        let full = load_whole(path);
        let mut seen = HashSet::new();
        for want in &full.states {
            if !seen.insert(want.name.as_str()) {
                continue;
            }
            icon_cache_clear();
            let got = get_dmi_state(path, &want.name).unwrap().unwrap();
            assert_same_state(&got, want);
        }
    }

    // Only the states asked for outlive the decode: a state that was cut is served with the DMI gone, and one
    // that was not needs the DMI again, so the rest of it was not kept.
    #[test]
    fn state_is_served_after_its_sheet_is_dropped() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("served", &[("a", 10), ("b", 20)]);
        cache_dmi_states(&path, &HashSet::from(["a"])).unwrap();
        assert_eq!(decodes(&path), 1);
        std::fs::remove_dir_all(&dir).unwrap();

        let (data, cached) = uni_icon(&path, "a")
            .get_image_data(&String::from("test"), false, false, true)
            .unwrap();
        assert!(!cached);
        assert_eq!(data.images[0].get_pixel(0, 0).0[0], 10);
        assert!(
            get_dmi_state(&path, "b").is_err(),
            "state b was served without its DMI: the whole sheet was kept"
        );
        assert_eq!(decodes(&path), 1);
    }

    // No whole DMI is kept, so only the batch's preload stops each sprite from decoding its DMI again.
    #[test]
    fn second_state_in_one_batch_does_not_decode_again() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("batch", &[("a", 10), ("b", 20), ("c", 30)]);
        let mut sprites = serde_json::Map::new();
        for (name, state) in [("sa", "a"), ("sb", "b"), ("sx", "missing")] {
            sprites.insert(
                name.to_owned(),
                serde_json::to_value(uni_icon(&path, state)).unwrap(),
            );
        }
        let out_dir = dir.join("out");
        let result = super::super::spritesheet::generate_spritesheet(
            &format!("{}/", out_dir.to_string_lossy()),
            "test",
            &serde_json::Value::Object(sprites).to_string(),
            false,
            false,
            true,
        )
        .unwrap();
        assert!(
            result.contains("missing"),
            "no error for the missing state: {result}"
        );
        assert_eq!(decodes(&path), 1, "the DMI was decoded more than once");
        assert_eq!(red_of(&get_dmi_state(&path, "a").unwrap().unwrap()), 10);
        assert_eq!(red_of(&get_dmi_state(&path, "b").unwrap().unwrap()), 20);
        assert!(get_dmi_state(&path, "missing").unwrap().is_none());
        assert_eq!(decodes(&path), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    // The cleanup (`iconforge_cleanup`, `iconforge_cleanup_all`) empties the decoded states and the transformed
    // outputs; the next request decodes again.
    #[test]
    fn clear_empties_both_caches() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("clear", &[("a", 10)]);
        let icon = uni_icon(&path, "a");
        let (data, _) = icon
            .get_image_data(&String::from("test"), false, false, true)
            .unwrap();
        cache_transformed_images(&icon, data);
        assert!(image_cache_contains(&icon));
        assert!(DMI_STATES.contains_key(&(path.clone(), String::from("a"))));
        assert!(DMI_DECODING.contains_key(&path));

        icon_cache_clear();
        image_cache_clear();
        assert!(!image_cache_contains(&icon));
        assert!(!DMI_STATES.contains_key(&(path.clone(), String::from("a"))));
        assert!(
            DMI_DECODING.is_empty(),
            "the per-DMI locks outlive the cleanup"
        );
        get_dmi_state(&path, "a").unwrap().unwrap();
        assert_eq!(decodes(&path), 2);
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A state whose every tile has its own pixels: red is the tile's number in the sheet, green and blue the
    /// pixel's place, so a tile cut from the wrong place or row shows.
    fn tiled_state(name: &str, dirs: u8, frames: u32, first_tile: u8) -> IconState {
        IconState {
            name: name.to_owned(),
            dirs,
            frames,
            delay: (frames > 1).then(|| vec![1.0; frames as usize]),
            images: (0..dirs as u32 * frames)
                .map(|tile| {
                    RgbaImage::from_fn(32, 32, |x, y| {
                        Rgba([first_tile + tile as u8, x as u8 * 7, y as u8 * 7, 255])
                    })
                })
                .collect(),
            ..Default::default()
        }
    }

    /// 30 tiles in a 6x5 sheet: "a" (tile 0), "b" (4 dirs x 2 frames), "c" (3 frames), a second "a" that BYOND
    /// never picks, "e" (8 dirs), and fillers up to 30.
    fn mixed_sheet(test: &str) -> (PathBuf, String) {
        let mut states = vec![
            tiled_state("a", 1, 1, 0),
            tiled_state("b", 4, 2, 1),
            tiled_state("c", 1, 3, 9),
            tiled_state("a", 1, 1, 12),
            tiled_state("e", 8, 1, 13),
        ];
        for index in 21..30u8 {
            states.push(tiled_state(&format!("f{index}"), 1, 1, index));
        }
        write_states(test, states)
    }

    // The crop stands in for Icon::load on these DMIs: a tile cut from the wrong place changes the sprites players see.
    #[test]
    fn crop_cuts_the_same_tiles_as_icon_load() {
        let _lock = fresh_caches();
        let (dir, path) = mixed_sheet("cropsame");
        assert_states_match_icon_load(&path);
        assert_eq!(
            fallbacks(&path),
            0,
            "an 8-bit RGBA DMI fell back to Icon::load"
        );
        let _ = std::fs::remove_dir_all(&dir);
    }

    // A crop copies only the bands that hold wanted tiles, into one band-sized buffer: state "a" lies in the
    // first of five bands, "f29" in the last.
    #[test]
    fn band_crop_keeps_only_wanted_bands() {
        let _lock = fresh_caches();
        let (dir, path) = mixed_sheet("bands");
        let band_bytes = 6 * 32 * 4 * 32;
        for name in ["a", "f29"] {
            get_dmi_state(&path, name).unwrap().unwrap();
            assert_eq!(LAST_KEPT_BANDS.load(Ordering::SeqCst), 1, "{name}");
            assert_eq!(
                LAST_BAND_CAPACITY.load(Ordering::SeqCst),
                band_bytes,
                "{name}: the band buffer is not one band"
            );
        }
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// The zTXt text of a DMI with 32x32 single-dir, single-frame states.
    fn dmi_description(names: &[&str]) -> String {
        let mut text = String::from("# BEGIN DMI\nversion = 4.0\n\twidth = 32\n\theight = 32\n");
        for name in names {
            text.push_str(&format!("state = \"{name}\"\n\tdirs = 1\n\tframes = 1\n"));
        }
        text.push_str("# END DMI\n");
        text
    }

    /// The four states of a 64x64 sheet (2x2 tiles, two bands), written by `png` with the given format.
    const SHEET_STATES: [&str; 4] = ["s0", "s1", "s2", "s3"];

    fn write_png_dmi(
        test: &str,
        color: png::ColorType,
        depth: png::BitDepth,
        palette: Option<(Vec<u8>, Vec<u8>)>,
        data: &[u8],
    ) -> (PathBuf, String) {
        let dir = test_dir(test);
        let path = dir.join("sheet.dmi");
        let mut encoder = png::Encoder::new(File::create(&path).unwrap(), 64, 64);
        encoder.set_color(color);
        encoder.set_depth(depth);
        if let Some((rgb, alpha)) = palette {
            encoder.set_palette(rgb);
            encoder.set_trns(alpha);
        }
        encoder
            .add_ztxt_chunk(String::from("Description"), dmi_description(&SHEET_STATES))
            .unwrap();
        let mut writer = encoder.write_header().unwrap();
        writer.write_image_data(data).unwrap();
        writer.finish().unwrap();
        let path_str = path.to_string_lossy().into_owned();
        (dir, path_str)
    }

    /// A value per pixel of the 64x64 sheet that differs between tiles and across each tile.
    fn pattern(x: u32, y: u32) -> u32 {
        x / 4 + y / 8 + (x / 32) * 3 + (y / 32) * 5
    }

    // Paletted DMIs at 8, 4, 2 and 1 bits, with a tRNS chunk for alpha, are cropped (not handed to Icon::load)
    // into the tiles Icon::load gives.
    #[test]
    fn paletted_dmi_matches_icon_load() {
        let _lock = fresh_caches();
        for bits in [8u8, 4, 2, 1] {
            let colors = 1u32 << bits.min(4);
            let rgb: Vec<u8> = (0..colors)
                .flat_map(|i| [(i * 40) as u8, 255 - (i * 15) as u8, (i * 7) as u8])
                .collect();
            let alpha: Vec<u8> = (0..colors).map(|i| 255 - (i * 16) as u8).collect();
            let row_bytes = (64 * bits as usize).div_ceil(8);
            let mut data = vec![0u8; row_bytes * 64];
            for y in 0..64u32 {
                for x in 0..64u32 {
                    let index = (pattern(x, y) % colors) as u8;
                    let bit = x as usize * bits as usize;
                    data[y as usize * row_bytes + bit / 8] |=
                        index << (8 - bits as usize - bit % 8);
                }
            }
            let depth = png::BitDepth::from_u8(bits).unwrap();
            let (dir, path) = write_png_dmi(
                &format!("palette{bits}"),
                png::ColorType::Indexed,
                depth,
                Some((rgb, alpha)),
                &data,
            );
            assert_states_match_icon_load(&path);
            assert_eq!(
                fallbacks(&path),
                0,
                "{bits}-bit paletted DMI fell back to Icon::load"
            );
            let _ = std::fs::remove_dir_all(&dir);
        }
    }

    // A grey+alpha DMI is expanded to RGBA as Icon::load expands it.
    #[test]
    fn grey_alpha_dmi_matches_icon_load() {
        let _lock = fresh_caches();
        let mut data = Vec::with_capacity(64 * 64 * 2);
        for y in 0..64u32 {
            for x in 0..64u32 {
                data.extend_from_slice(&[(pattern(x, y) * 9) as u8, 255 - (y * 3) as u8]);
            }
        }
        let (dir, path) = write_png_dmi(
            "greyalpha",
            png::ColorType::GrayscaleAlpha,
            png::BitDepth::Eight,
            None,
            &data,
        );
        assert_states_match_icon_load(&path);
        assert_eq!(
            fallbacks(&path),
            0,
            "a grey+alpha DMI fell back to Icon::load"
        );
        let _ = std::fs::remove_dir_all(&dir);
    }

    // Adam7 delivers rows out of order, so bands can't be cut from them: Icon::load decodes the DMI instead.
    // The fixture is a 64x64 Adam7-interlaced 8-bit RGBA sheet of 4 states (`SHEET_STATES`).
    #[test]
    fn interlaced_dmi_falls_back_to_icon_load() {
        let _lock = fresh_caches();
        let path = concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/src/iconforge/testdata/interlaced.dmi"
        );
        let bytes = std::fs::read(path).unwrap();
        assert_eq!(bytes.get(28), Some(&1), "the fixture is not interlaced");
        assert_states_match_icon_load(path);
        assert_eq!(fallbacks(path), SHEET_STATES.len());
    }

    // The crop takes only 8-bit output, so a 16-bit grey+alpha DMI goes to Icon::load, which returns an error for it.
    #[test]
    fn sixteen_bit_dmi_falls_back_to_icon_load() {
        let _lock = fresh_caches();
        let data = vec![0x80u8; 64 * 64 * 4];
        let (dir, path) = write_png_dmi(
            "grey16",
            png::ColorType::GrayscaleAlpha,
            png::BitDepth::Sixteen,
            None,
            &data,
        );
        assert!(Icon::load(BufReader::new(File::open(&path).unwrap())).is_err());
        assert!(
            get_dmi_state(&path, "s0").is_err(),
            "a 16-bit DMI was cropped"
        );
        assert_eq!(fallbacks(&path), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    // A truncated DMI returns an error and caches nothing. Cut inside a chunk, dmi 0.5.0's own Icon::load
    // panics (RawDmi::load slices past the end), so it is compared only for the cut before IEND.
    #[test]
    fn truncated_dmi_is_an_error() {
        let _lock = fresh_caches();
        let (dir, path) = mixed_sheet("truncated");
        let bytes = std::fs::read(&path).unwrap();
        for (keep, compare) in [(bytes.len() * 2 / 3, false), (bytes.len() - 12, true)] {
            std::fs::write(&path, &bytes[..keep]).unwrap();
            if compare {
                assert!(Icon::load(BufReader::new(File::open(&path).unwrap())).is_err());
            }
            assert!(
                get_dmi_state(&path, "f29").is_err(),
                "cut at {keep} of {}",
                bytes.len()
            );
            assert!(!DMI_STATES.contains_key(&(path.clone(), String::from("f29"))));
        }
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// The offset of the first IDAT chunk's data in a PNG.
    fn idat_data_start(bytes: &[u8]) -> usize {
        let mut at = 8;
        loop {
            let len = u32::from_be_bytes(bytes[at..at + 4].try_into().unwrap()) as usize;
            if &bytes[at + 4..at + 8] == b"IDAT" {
                return at + 8;
            }
            at += 12 + len;
        }
    }

    // A DMI whose stream is damaged after its last row (IEND's CRC cut off) or inside IDAT (a flipped byte, which
    // only the chunk's CRC or zlib's checksum may catch) is an error that names the DMI, as Icon::load errs, and
    // nothing is cached.
    #[test]
    fn corrupt_dmi_is_an_error() {
        let _lock = fresh_caches();
        let (dir, path) = mixed_sheet("corrupt");
        let bytes = std::fs::read(&path).unwrap();
        let mut flipped = bytes.clone();
        // Without `finish()`, flipping this byte decodes Ok with wrong pixels: only the checksums after the last row
        // catch it.
        flipped[idat_data_start(&bytes) + 43] ^= 1;
        for (what, damaged) in [
            ("the last 4 bytes cut", bytes[..bytes.len() - 4].to_vec()),
            ("one IDAT byte flipped", flipped),
        ] {
            std::fs::write(&path, &damaged).unwrap();
            assert!(
                Icon::load(BufReader::new(File::open(&path).unwrap())).is_err(),
                "{what}: Icon::load decodes it"
            );
            icon_cache_clear();
            let err = get_dmi_state(&path, "f29")
                .err()
                .unwrap_or_else(|| panic!("{what}: decoded without an error"));
            assert!(
                err.to_string().contains(&path),
                "{what}: the error does not name the DMI: {err}"
            );
            assert!(!DMI_STATES.contains_key(&(path.clone(), String::from("f29"))));
        }
        let _ = std::fs::remove_dir_all(&dir);
    }

    // dmi 0.5.0's Icon::load panics on a 16-bit RGBA PNG, so such a DMI is an error that names it, never handed to
    // Icon::load.
    #[test]
    fn sixteen_bit_rgba_dmi_is_an_error() {
        let _lock = fresh_caches();
        let data = vec![0x80u8; 64 * 64 * 8];
        let (dir, path) = write_png_dmi(
            "rgba16",
            png::ColorType::Rgba,
            png::BitDepth::Sixteen,
            None,
            &data,
        );
        let err = get_dmi_state(&path, "s0")
            .err()
            .expect("a 16-bit RGBA DMI was decoded");
        assert!(
            err.to_string().contains(&path),
            "the error does not name the DMI: {err}"
        );
        assert_eq!(fallbacks(&path), 0, "a 16-bit RGBA DMI reached Icon::load");
        let _ = std::fs::remove_dir_all(&dir);
    }

    // States already cached are not decoded again: a second preload of the same states, and a request for one
    // of them, cost no decode.
    #[test]
    fn cached_states_do_not_decode_again() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("cachedagain", &[("a", 10), ("b", 20)]);
        let wanted = HashSet::from(["a", "b"]);
        cache_dmi_states(&path, &wanted).unwrap();
        cache_dmi_states(&path, &wanted).unwrap();
        assert_eq!(decodes(&path), 1, "cached states were decoded again");
        assert_eq!(red_of(&get_dmi_state(&path, "b").unwrap().unwrap()), 20);
        assert_eq!(decodes(&path), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// Runs `job` on its own thread and returns its result, failing the test when it doesn't finish in time or
    /// panics (a DMI lock left held or poisoned).
    fn within<T: Send + 'static>(job: impl FnOnce() -> T + Send + 'static) -> T {
        let (send, receive) = std::sync::mpsc::channel();
        std::thread::spawn(move || {
            let _ = send.send(job());
        });
        receive
            .recv_timeout(std::time::Duration::from_secs(20))
            .expect("the job panicked or waited on a DMI lock that was never released")
    }

    /// The red value `get_dmi_state` gives for a state, on its own thread.
    fn red_on_thread(path: &str, state: &'static str) -> std::thread::JoinHandle<Option<u8>> {
        let path = path.to_owned();
        std::thread::spawn(move || {
            get_dmi_state(&path, state)
                .ok()
                .flatten()
                .map(|state| red_of(&state))
        })
    }

    fn wait_for_decodes(count: usize) {
        let deadline = std::time::Instant::now() + std::time::Duration::from_secs(5);
        while hooks::DECODES_STARTED.load(Ordering::SeqCst) < count {
            assert!(std::time::Instant::now() < deadline, "no decode started");
            std::thread::sleep(std::time::Duration::from_millis(1));
        }
    }

    // Jobs of one batch run on several threads and often share a DMI; each decode of it costs the whole PNG's
    // inflate and a band of pixels.
    #[test]
    fn concurrent_misses_of_one_dmi_decode_it_once() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("samedmi", &[("a", 10), ("b", 20)]);
        hooks::HOLD_FOR_ARRIVALS.store(2, Ordering::SeqCst);
        let first = red_on_thread(&path, "a");
        let second = red_on_thread(&path, "a");
        assert_eq!(first.join().unwrap(), Some(10));
        assert_eq!(second.join().unwrap(), Some(10));
        assert_eq!(decodes(&path), 1, "both threads decoded the DMI");
        assert_eq!(
            hooks::HOLDS_MET.load(Ordering::SeqCst),
            1,
            "the two requests did not overlap"
        );
        let _ = std::fs::remove_dir_all(&dir);
    }

    // A waiter that decoded a state already cached would copy its band only to drop it at insert. "a" lies in
    // the first band, "f29" in the last.
    #[test]
    fn waiter_decodes_only_states_still_missing() {
        let _lock = fresh_caches();
        let (dir, path) = mixed_sheet("stillmissing");
        hooks::HOLD_FOR_ARRIVALS.store(2, Ordering::SeqCst);
        let first = red_on_thread(&path, "a");
        wait_for_decodes(1);
        let both = path.clone();
        let second = std::thread::spawn(move || {
            cache_dmi_states(&both, &HashSet::from(["a", "f29"])).is_ok()
        });
        assert_eq!(first.join().unwrap(), Some(0));
        assert!(second.join().unwrap());
        assert_eq!(hooks::HOLDS_MET.load(Ordering::SeqCst), 2);
        assert_eq!(decodes(&path), 2);
        assert_eq!(
            LAST_KEPT_BANDS.load(Ordering::SeqCst),
            1,
            "the waiter decoded \"a\" again"
        );
        assert_eq!(red_of(&get_dmi_state(&path, "f29").unwrap().unwrap()), 29);
        let _ = std::fs::remove_dir_all(&dir);
    }

    // The lock is per DMI: a batch that needs many DMIs decodes them on all its threads at once.
    #[test]
    fn different_dmis_decode_at_once() {
        let _lock = fresh_caches();
        let (dir_a, path_a) = write_dmi("parallel_a", &[("a", 10)]);
        let (dir_b, path_b) = write_dmi("parallel_b", &[("a", 20)]);
        hooks::HOLD_FOR_DECODES.store(2, Ordering::SeqCst);
        let first = red_on_thread(&path_a, "a");
        let second = red_on_thread(&path_b, "a");
        assert_eq!(first.join().unwrap(), Some(10));
        assert_eq!(second.join().unwrap(), Some(20));
        assert_eq!(
            hooks::HOLDS_MET.load(Ordering::SeqCst),
            2,
            "one decode waited for the other"
        );
        let _ = std::fs::remove_dir_all(&dir_a);
        let _ = std::fs::remove_dir_all(&dir_b);
    }

    // A decode that panics (dmi's Icon::load does on some PNGs) or fails must not leave its DMI locked: the
    // next request decodes it again.
    #[test]
    fn failed_decode_releases_its_dmi() {
        let _lock = fresh_caches();
        let (dir, path) = write_dmi("release", &[("a", 10)]);
        hooks::PANIC_IN_DECODE.store(true, Ordering::SeqCst);
        assert!(
            red_on_thread(&path, "a").join().is_err(),
            "the decode did not panic"
        );
        hooks::PANIC_IN_DECODE.store(false, Ordering::SeqCst);
        let bytes = std::fs::read(&path).unwrap();
        std::fs::write(&path, &bytes[..bytes.len() - 4]).unwrap();
        let cut = path.clone();
        assert!(within(move || get_dmi_state(&cut, "a").is_err()));
        std::fs::write(&path, &bytes).unwrap();
        let whole = path.clone();
        assert_eq!(
            within(move || red_on_thread(&whole, "a").join().unwrap()),
            Some(10)
        );
        assert_eq!(decodes(&path), 3);
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A batch of two sprites from `base` ("a", "b"), each blended with another state ("x", "y") of `blend`.
    /// Returns the batch's JSON result.
    fn blend_batch(dir: &std::path::Path, base: &str, blend: &str, hash_icons: bool) -> String {
        let mut sprites = serde_json::Map::new();
        for (name, state, other) in [("s1", "a", "x"), ("s2", "b", "y")] {
            let mut icon = uni_icon(base, state);
            icon.transform.push(Transform::BlendIcon {
                icon: uni_icon(blend, other),
                blend_mode: 0,
                x: None,
                y: None,
            });
            sprites.insert(name.to_owned(), serde_json::to_value(icon).unwrap());
        }
        let out_dir = dir.join("out");
        super::super::spritesheet::generate_spritesheet(
            &format!("{}/", out_dir.to_string_lossy()),
            "test",
            &serde_json::Value::Object(sprites).to_string(),
            hash_icons,
            false,
            true,
        )
        .unwrap()
    }

    fn blend_dmis(test: &str) -> (PathBuf, String, String) {
        let (dir, base) = write_dmi(test, &[("a", 10), ("b", 20)]);
        let (blend_dir, written) = write_dmi(&format!("{test}-blend"), &[("x", 1), ("y", 2)]);
        let blend = dir.join("blend.dmi");
        std::fs::copy(&written, &blend).unwrap();
        let _ = std::fs::remove_dir_all(&blend_dir);
        (dir, base, blend.to_string_lossy().into_owned())
    }

    // The batch preloads the DMIs its blends use too: the blend DMI is decoded once for both of its states, not
    // once per state as the sprites reach them.
    #[test]
    fn batch_preloads_blend_icon_dmis() {
        let _lock = fresh_caches();
        let (dir, base, blend) = blend_dmis("blendpreload");
        let result = blend_batch(&dir, &base, &blend, false);
        let parsed: serde_json::Value = serde_json::from_str(&result).unwrap();
        assert_eq!(parsed["error"], "", "{result}");
        assert_eq!(decodes(&base), 1);
        assert_eq!(decodes(&blend), 1, "the blend DMI was decoded per state");
        let _ = std::fs::remove_dir_all(&dir);
    }

    // With `hash_icons`, the result holds the hash of every DMI the batch uses, blend DMIs included, which
    // `iconforge_cache_valid` checks later.
    #[test]
    fn batch_hashes_every_dmi_it_uses() {
        let _lock = fresh_caches();
        let (dir, base, blend) = blend_dmis("blendhash");
        let result = blend_batch(&dir, &base, &blend, true);
        let parsed: serde_json::Value = serde_json::from_str(&result).unwrap();
        assert_eq!(parsed["error"], "", "{result}");
        let want: serde_json::Map<String, serde_json::Value> = [&base, &blend]
            .into_iter()
            .map(|path| {
                let hash = crate::hash::file_hash("xxh64_fixed", path).unwrap();
                (path.clone(), serde_json::Value::String(hash))
            })
            .collect();
        assert_eq!(parsed["dmi_hashes"], serde_json::Value::Object(want));
        let _ = std::fs::remove_dir_all(&dir);
    }

    // Box probe: every DMI under $ICONS_DIR, every state, cropped, equals Icon::load. Also times them.
    #[test]
    #[ignore]
    fn crop_matches_icon_load_on_every_dmi() {
        let _lock = fresh_caches();
        let root = PathBuf::from(std::env::var("ICONS_DIR").expect("ICONS_DIR"));
        let mut stack = vec![root];
        let mut files = Vec::new();
        while let Some(dir) = stack.pop() {
            for entry in std::fs::read_dir(&dir).unwrap() {
                let path = entry.unwrap().path();
                if path.is_dir() {
                    stack.push(path);
                } else if path.extension().is_some_and(|ext| ext == "dmi") {
                    files.push(path);
                }
            }
        }
        files.sort();
        let (mut checked, mut states_checked, mut load_failed, mut mismatched) = (0, 0, 0, 0);
        let (mut t_load, mut t_crop_all, mut t_crop_one) = (0.0, 0.0, 0.0);
        for file in &files {
            let path = file.to_string_lossy().into_owned();
            let started = std::time::Instant::now();
            let full = match Icon::load(BufReader::new(File::open(file).unwrap())) {
                Ok(icon) => icon,
                Err(_) => {
                    load_failed += 1;
                    assert!(
                        decode_states(&path, &HashSet::from(["x"])).is_err(),
                        "{path}: Icon::load fails but the crop decodes"
                    );
                    continue;
                }
            };
            t_load += started.elapsed().as_secs_f64();
            let names: HashSet<&str> = full
                .states
                .iter()
                .map(|state| state.name.as_str())
                .collect();
            let started = std::time::Instant::now();
            let found = decode_states(&path, &names).unwrap();
            t_crop_all += started.elapsed().as_secs_f64();
            if let Some(first) = full.states.first() {
                let started = std::time::Instant::now();
                decode_states(&path, &HashSet::from([first.name.as_str()])).unwrap();
                t_crop_one += started.elapsed().as_secs_f64();
            }
            for name in &names {
                let want = full
                    .states
                    .iter()
                    .find(|state| state.name == *name)
                    .unwrap();
                let got = found.get(*name).cloned().flatten().unwrap();
                if got.name != want.name
                    || got.images != want.images
                    || got.dirs != want.dirs
                    || got.frames != want.frames
                    || got.delay != want.delay
                    || got.loop_flag != want.loop_flag
                    || got.rewind != want.rewind
                {
                    mismatched += 1;
                    eprintln!("MISMATCH {path} state {name}");
                }
                states_checked += 1;
            }
            checked += 1;
        }
        let fallbacks: usize = FALLBACKS_BY_PATH.iter().map(|entry| *entry.value()).sum();
        eprintln!("PROBE dmis {checked} states {states_checked} load_failed {load_failed} mismatched {mismatched} fallbacks {fallbacks} seconds: icon_load {t_load:.2} crop_all {t_crop_all:.2} crop_first_state {t_crop_one:.2}");
        assert_eq!(mismatched, 0);
        assert!(checked > 1000, "only {checked} DMIs found");
    }
}
