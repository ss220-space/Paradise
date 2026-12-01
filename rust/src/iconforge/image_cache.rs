use super::universal_icon::{UniversalIcon, UniversalIconData};
use dashmap::DashMap;
use dmi::{
    dirs::{Dirs, ALL_DIRS, CARDINAL_DIRS},
    icon::{dir_to_dmi_index, Icon, IconState},
};
use image::RgbaImage;
use once_cell::sync::{Lazy, OnceCell};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::{fs::File, hash::BuildHasherDefault, io::BufReader, path::PathBuf, sync::Arc};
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
        let dmi = filepath_to_dmi(&self.icon_file)?;
        let mut matched_state: Option<&IconState> = None;
        {
            zone!("match_icon_state");
            for icon_state in &dmi.states {
                if icon_state.name == self.icon_state {
                    matched_state = Some(icon_state);
                    break;
                }
            }
        }
        let state = match matched_state {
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

/* ---- DMI CACHING ---- */
type IconMap = DashMap<String, OnceCell<Arc<Icon>>, BuildHasherDefault<XxHash64>>;

/// A cache of DMI filepath -> Icon objects.
static ICON_FILES: Lazy<IconMap> =
    Lazy::new(|| DashMap::with_hasher(BuildHasherDefault::<XxHash64>::default()));

pub fn icon_cache_clear() {
    let _guard = CacheGuard::new();
    ICON_FILES.clear();
}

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

/// Given a DMI filepath, returns a DMI Icon structure and caches it.
pub fn filepath_to_dmi(icon_path: &str) -> ByondResult<Arc<Icon>> {
    zone!("filepath_to_dmi");

    let full_path = resolve_path(icon_path);

    let cell = ICON_FILES.entry(icon_path.to_owned()).or_default();

    cell.get_or_try_init(|| {
        zone!("open_dmi_file");
        let icon_file = match File::open(&full_path) {
            Ok(icon_file) => icon_file,
            Err(err) => {
                return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                    format!(
                        "Failed to open DMI '{}' (resolved to '{}') - {}",
                        icon_path,
                        full_path.display(),
                        err
                    ),
                )));
            }
        };

        let reader = BufReader::new(icon_file);

        zone!("parse_dmi");
        Ok(Arc::new(Icon::load(reader).map_err(|err| {
            ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
                "DMI '{}' failed to parse - {}",
                icon_path, err
            )))
        })?))
    })
    .cloned()
}

#[cfg(test)]
mod tests {
    use super::*;

    // Job threads must open DM paths under the world root read once on the BYOND thread, never relative to
    // the working directory, which BYOND moves for a moment inside its own file procs.
    #[test]
    fn resolve_path_is_under_icon_root() {
        pin_icon_root();
        let path = resolve_path("icons/x.dmi");
        assert!(path.is_absolute(), "{} is relative", path.display());
        assert_eq!(path, ICON_ROOT.join("icons/x.dmi"));
    }
}
