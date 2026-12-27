use super::{blending, icon_operations, image_cache::resolve_path};
use dashmap::DashMap;
use dmi::icon::{DmiVersion, Icon, IconState};
use image::RgbaImage;
use meowtonin::{ByondError, ByondResult};
use once_cell::sync::Lazy;
use rayon::iter::{IntoParallelRefIterator, ParallelIterator};
use serde::{Deserialize, Serialize};
use std::error::Error;
use std::{
    collections::{HashMap, HashSet},
    fs::File,
    io::BufReader,
    str::FromStr,
    sync::{Arc, Condvar, Mutex},
};
use tracy_full::zone;

type GAGSConfigEntry = Vec<GAGSLayerGroupOption>;

#[derive(Serialize, Deserialize, Clone)]
#[serde(untagged)]
enum GAGSLayerGroupOption {
    GAGSLayer(GAGSLayer),
    GAGSLayerGroup(Vec<GAGSLayerGroupOption>),
}

#[derive(Serialize, Deserialize, Clone)]
#[serde(untagged)]
enum GAGSColorID {
    GAGSColorStatic(String),
    GAGSColorIndex(u8),
}

#[derive(Serialize, Deserialize, Clone)]
#[serde(tag = "type", rename_all = "snake_case")]
enum GAGSLayer {
    IconState {
        icon_state: String,
        blend_mode: String,
        #[serde(default)]
        color_ids: Vec<GAGSColorID>,
    },
    Reference {
        reference_type: String,
        #[serde(default)]
        icon_state: String,
        blend_mode: String,
        #[serde(default)]
        color_ids: Vec<GAGSColorID>,
    },
    ColorMatrix {
        blend_mode: String,
        color_matrix: [[f32; 4]; 5],
    },
}

impl GAGSLayer {
    fn get_blendmode_str(&self) -> &String {
        match self {
            GAGSLayer::IconState {
                icon_state: _,
                blend_mode,
                color_ids: _,
            } => blend_mode,
            GAGSLayer::Reference {
                reference_type: _,
                icon_state: _,
                blend_mode,
                color_ids: _,
            } => blend_mode,
            GAGSLayer::ColorMatrix {
                blend_mode,
                color_matrix: _,
            } => blend_mode,
        }
    }

    fn get_blendmode(&self) -> ByondResult<blending::BlendMode> {
        blending::BlendMode::from_str(self.get_blendmode_str().as_str())
    }
}

type GAGSConfig = HashMap<String, GAGSConfigEntry>;

struct GAGSData {
    config: GAGSConfig,
    config_path: String,
    /// Width and height of the config's DMI, for the output DMI.
    icon_width: u32,
    icon_height: u32,
    /// The DMI states that the config's icon_state layers name; the rest of the DMI is dropped after the load.
    icon_states: Vec<IconState>,
}

static GAGS_CACHE: Lazy<DashMap<String, GAGSData>> = Lazy::new(DashMap::new);

/// How many GAGS DMIs may be decoded at once. DM starts every config load as its own job thread at init,
/// and each decode holds a whole sheet until its used states are cut out.
const GAGS_DECODES_AT_ONCE: usize = 4;
static GAGS_DECODES_BUSY: Mutex<usize> = Mutex::new(0);
static GAGS_DECODE_FREED: Condvar = Condvar::new();

struct GAGSDecodeSlot;

impl GAGSDecodeSlot {
    fn take() -> Self {
        let mut busy = GAGS_DECODES_BUSY
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        while *busy >= GAGS_DECODES_AT_ONCE {
            busy = GAGS_DECODE_FREED
                .wait(busy)
                .unwrap_or_else(|poisoned| poisoned.into_inner());
        }
        *busy += 1;
        GAGSDecodeSlot
    }
}

impl Drop for GAGSDecodeSlot {
    fn drop(&mut self) {
        *GAGS_DECODES_BUSY
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) -= 1;
        GAGS_DECODE_FREED.notify_one();
    }
}

/// Names of the DMI states that a config's icon_state layers use. A reference layer's icon_state names a state
/// of another config, not of this DMI.
fn used_icon_states(config: &GAGSConfig) -> HashSet<&str> {
    let mut used = HashSet::new();
    for layer_groups in config.values() {
        collect_icon_states(layer_groups, &mut used);
    }
    used
}

fn collect_icon_states<'a>(options: &'a [GAGSLayerGroupOption], used: &mut HashSet<&'a str>) {
    for option in options {
        match option {
            GAGSLayerGroupOption::GAGSLayer(GAGSLayer::IconState { icon_state, .. }) => {
                used.insert(icon_state.as_str());
            }
            GAGSLayerGroupOption::GAGSLayer(_) => {}
            GAGSLayerGroupOption::GAGSLayerGroup(group) => collect_icon_states(group, used),
        }
    }
}

/// Keeps the first state of each used name, the one a layer finds by name, and drops the others.
fn keep_used_states(states: Vec<IconState>, used: &HashSet<&str>) -> Vec<IconState> {
    let mut kept = HashSet::new();
    states
        .into_iter()
        .filter(|state| used.contains(state.name.as_str()) && kept.insert(state.name.clone()))
        .collect()
}

/// Decodes a DMI (uncached) and returns its width, height and the used states.
fn load_used_states(
    icon_path: &str,
    used: &HashSet<&str>,
) -> ByondResult<(u32, u32, Vec<IconState>)> {
    zone!("gags_load_used_states");
    let _slot = GAGSDecodeSlot::take();
    let full_path = resolve_path(icon_path);
    let icon_file = File::open(&full_path).map_err(|err| {
        ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
            "Failed to open DMI '{}' (resolved to '{}') - {}",
            icon_path,
            full_path.display(),
            err
        )))
    })?;
    let icon = Icon::load(BufReader::new(icon_file)).map_err(|err| {
        ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
            "DMI '{}' failed to parse - {}",
            icon_path, err
        )))
    })?;
    Ok((icon.width, icon.height, keep_used_states(icon.states, used)))
}

/// Loads a GAGS config and the requested DMIs into memory for use by iconforge_gags()
pub fn load_gags_config(
    config_path: &str,
    config_json: &str,
    config_icon_path: &str,
) -> ByondResult<String> {
    zone!("load_gags_config");
    let gags_config: GAGSConfig;
    {
        zone!("gags_from_json");
        gags_config = serde_json::from_str::<GAGSConfig>(config_json).map_err(ByondError::boxed)?;
    }
    let (icon_width, icon_height, icon_states) =
        load_used_states(config_icon_path, &used_icon_states(&gags_config))?;
    {
        zone!("gags_insert_config");
        GAGS_CACHE.insert(
            config_path.to_owned(),
            GAGSData {
                config: gags_config,
                config_path: config_path.to_owned(),
                icon_width,
                icon_height,
                icon_states,
            },
        );
    }
    Ok(String::from("OK"))
}

/// Given an config path and a list of color_ids, outputs a dmi at output_dmi_path with the config's states.
pub fn gags(config_path: &str, colors: &str, output_dmi_path: &str) -> ByondResult<String> {
    zone!("gags");
    let gags_data = match GAGS_CACHE.get(config_path) {
        Some(config) => config,
        None => {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(format!(
                "Provided config_path {config_path} has not been loaded by iconforge_load_gags_config!")))
            );
        }
    };

    let colors_vec = colors
        .split('#')
        .map(|x| String::from("#") + x)
        .filter(|x| x != "#")
        .collect::<Vec<String>>();
    let errors = Arc::new(Mutex::new(Vec::<String>::new()));

    let output_states = Arc::new(Mutex::new(Vec::<IconState>::new()));
    gags_data.config.par_iter().for_each(|(icon_state_name, layer_groups)| {
        zone!("gags_create_icon_state");
        let mut first_matched_state: Option<IconState> = None;
        let mut last_matched_state: Option<IconState> = None;
        let transformed_images = match generate_layer_groups_for_iconstate(icon_state_name, &colors_vec, layer_groups, &gags_data, None, &mut first_matched_state, &mut last_matched_state) {
            Ok(images) => images,
            Err(err) => {
                errors.lock().unwrap().push(err.to_string());
                return;
            }
        };
        let icon_state = match first_matched_state {
            Some(state) => state,
            None => {
                errors.lock().unwrap().push(format!("GAGS state {icon_state_name} for GAGS config {config_path} had no matching icon_states in any layers!"));
                return;
            }
        };

        {
            zone!("gags_insert_icon_state");
            output_states.lock().unwrap().push(IconState {
                name: icon_state_name.to_owned(),
                dirs: icon_state.dirs,
                frames: icon_state.frames,
                delay: icon_state.delay.to_owned(),
                loop_flag: icon_state.loop_flag,
                rewind: icon_state.rewind,
                movement: icon_state.movement,
                unknown_settings: icon_state.unknown_settings.to_owned(),
                hotspot: icon_state.hotspot,
                images: transformed_images,
            });
        }
    });

    let errors_unlocked = errors.lock().unwrap();
    if !errors_unlocked.is_empty() {
        return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            errors_unlocked.join("\n"),
        )));
    }

    {
        zone!("gags_sort_states");
        // This is important, because it allows GAGS icons to be included inside of caches - they will output in the same order between runs.
        output_states
            .lock()
            .unwrap()
            .sort_unstable_by(|state1, state2| state1.name.cmp(&state2.name))
    }

    {
        zone!("gags_write_dmi");
        let path = super::image_cache::resolve_path(output_dmi_path);
        std::fs::create_dir_all(path.parent().unwrap()).map_err(ByondError::boxed)?;
        let mut output_file = File::create(&path).map_err(ByondError::boxed)?;

        if let Err(err) = (Icon {
            version: DmiVersion::default(),
            width: gags_data.icon_width,
            height: gags_data.icon_height,
            states: output_states.lock().unwrap().to_owned(),
        }
        .save(&mut output_file))
        {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Error during icon saving: {err}"),
            )));
        }
    }

    Ok(String::from("OK"))
}

/// Version of gags() for use by the reference layer type that acts in memory
fn gags_internal(
    config_path: &str,
    colors_vec: &Vec<String>,
    icon_state: &String,
    last_external_images: Option<Vec<RgbaImage>>,
    first_matched_state: &mut Option<IconState>,
    last_matched_state: &mut Option<IconState>,
) -> ByondResult<Vec<RgbaImage>> {
    zone!("gags_internal");
    let gags_data = match GAGS_CACHE.get(config_path) {
        Some(config) => config,
        None => {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Provided config_path {config_path} has not been loaded by iconforge_load_gags_config (from gags_internal)!"))));
        }
    };

    let layer_groups = match gags_data.config.get(icon_state) {
        Some(data) => data,
        None => {
            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Provided config_path {config_path} did not contain requested icon_state {icon_state} for reference type."))));
        }
    };
    {
        zone!("gags_create_icon_state");
        let mut first_matched_state_internal: Option<IconState> = None;
        let mut last_matched_state_internal: Option<IconState> = None;
        let transformed_images = generate_layer_groups_for_iconstate(
            icon_state,
            colors_vec,
            layer_groups,
            &gags_data,
            last_external_images,
            &mut first_matched_state_internal,
            &mut last_matched_state_internal,
        )
        .map_err(ByondError::boxed)?;
        {
            zone!("update_first_matched_state");
            if first_matched_state.is_none() && first_matched_state_internal.is_some() {
                *first_matched_state = first_matched_state_internal;
            }
            *last_matched_state = last_matched_state_internal;
        }
        Ok(transformed_images)
    }
}

/// Recursive function that parses out GAGS configs into layer groups.
fn generate_layer_groups_for_iconstate(
    state_name: &str,
    colors: &Vec<String>,
    layer_groups: &Vec<GAGSLayerGroupOption>,
    gags_data: &GAGSData,
    last_external_images: Option<Vec<RgbaImage>>,
    first_matched_state: &mut Option<IconState>,
    last_matched_state: &mut Option<IconState>,
) -> ByondResult<Vec<RgbaImage>> {
    zone!("generate_layer_groups_for_iconstate");
    let mut new_images: Option<Vec<RgbaImage>> = None;
    for option in layer_groups {
        zone!("process_gags_layergroup_option");
        let (layer_images, blend_mode_result) = match option {
            GAGSLayerGroupOption::GAGSLayer(layer) => (
                generate_layer_for_iconstate(
                    state_name,
                    colors,
                    layer,
                    gags_data,
                    new_images.clone().or(last_external_images.clone()),
                    first_matched_state,
                    last_matched_state,
                )?,
                layer.get_blendmode(),
            ),
            GAGSLayerGroupOption::GAGSLayerGroup(layers) => {
                if layers.is_empty() {
                    return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!(
                        "Empty layer group provided to GAGS state {state_name} for GAGS config {} !",
                        gags_data.config_path
                    ))));
                }
                (
                    generate_layer_groups_for_iconstate(
                        state_name,
                        colors,
                        layers,
                        gags_data,
                        new_images.clone().or(last_external_images.clone()),
                        first_matched_state,
                        last_matched_state,
                    )?,
                    match layers.first().unwrap() {
                        GAGSLayerGroupOption::GAGSLayer(layer) => layer.get_blendmode(),
                        GAGSLayerGroupOption::GAGSLayerGroup(_) => {
                            return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                format!("Layer group began with another layer group in GAGS state {state_name} for GAGS config {} !", gags_data.config_path))));
                        }
                    },
                )
            }
        };

        let blend_mode = blend_mode_result?;
        new_images = match new_images {
            Some(images) => Some(icon_operations::blend_images_other(
                images,
                layer_images,
                &blend_mode,
                first_matched_state,
                last_matched_state,
            )?),
            None => Some(layer_images),
        }
    }
    match new_images {
        Some(images) => Ok(images),
        None => Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            format!("No image found for GAGS state {state_name}"),
        ))),
    }
}

/// Generates a specific layer.
fn generate_layer_for_iconstate(
    state_name: &str,
    colors: &[String],
    layer: &GAGSLayer,
    gags_data: &GAGSData,
    new_images: Option<Vec<RgbaImage>>,
    first_matched_state: &mut Option<IconState>,
    last_matched_state: &mut Option<IconState>,
) -> ByondResult<Vec<RgbaImage>> {
    zone!("generate_layer_for_iconstate");
    let images_result: Option<Vec<RgbaImage>> = match layer {
        GAGSLayer::IconState {
            icon_state,
            blend_mode: _,
            color_ids,
        } => {
            zone!("gags_layer_type_icon_state");
            let icon_state: &IconState = match gags_data
                .icon_states
                .iter()
                .find(|state| state.name == *icon_state)
            {
                Some(state) => state,
                None => {
                    return Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
                        format!(
                            "Invalid icon_state {state_name} in layer provided for GAGS config {}",
                            gags_data.config_path
                        ),
                    )));
                }
            };

            if first_matched_state.is_none() {
                *first_matched_state = Some(icon_state.clone());
            }

            *last_matched_state = Some(icon_state.clone());

            let images = icon_state.images.clone();
            if !color_ids.is_empty() {
                // silly BYOND, indexes from 1! Also, for some reason this is an array despite only ever having one value. Thanks TG :)
                let actual_color = match color_ids.first().unwrap() {
                    GAGSColorID::GAGSColorIndex(idx) => colors.get(*idx as usize - 1).unwrap(),
                    GAGSColorID::GAGSColorStatic(color) => color,
                };
                let rgba = icon_operations::hex_to_rgba(actual_color)?;
                return Ok(map_cloned_images(&images, |image| {
                    icon_operations::blend_color(image, rgba, &blending::BlendMode::Multiply)
                }));
            } else {
                return Ok(images); // this will get blended by the layergroup.
            }
        }
        GAGSLayer::Reference {
            reference_type,
            icon_state,
            blend_mode: _,
            color_ids,
        } => {
            zone!("gags_layer_type_reference");
            let mut colors_in: Vec<String> = colors.to_owned();
            if !color_ids.is_empty() {
                colors_in = color_ids
                    .iter()
                    .map(|color| match color {
                        GAGSColorID::GAGSColorIndex(idx) => {
                            colors.get(*idx as usize - 1).unwrap().clone()
                        }
                        GAGSColorID::GAGSColorStatic(color) => color.clone(),
                    })
                    .collect();
            }
            Some(gags_internal(
                reference_type,
                &colors_in,
                icon_state,
                new_images,
                first_matched_state,
                last_matched_state,
            )?)
        }
        GAGSLayer::ColorMatrix {
            blend_mode: _,
            color_matrix,
        } => last_matched_state.as_ref().map(|o| {
            map_cloned_images(&o.images.clone(), |image| {
                icon_operations::map_colors(
                    image,
                    color_matrix[0][0],
                    color_matrix[0][1],
                    color_matrix[0][2],
                    Some(color_matrix[0][3]),
                    color_matrix[1][0],
                    color_matrix[1][1],
                    color_matrix[1][2],
                    Some(color_matrix[1][3]),
                    color_matrix[2][0],
                    color_matrix[2][1],
                    color_matrix[2][2],
                    Some(color_matrix[2][3]),
                    Some(color_matrix[3][0]),
                    Some(color_matrix[3][1]),
                    Some(color_matrix[3][2]),
                    Some(color_matrix[3][3]),
                    Some(color_matrix[4][0]),
                    Some(color_matrix[4][1]),
                    Some(color_matrix[4][2]),
                    Some(color_matrix[4][3]),
                )
            })
        }),
    };

    match images_result {
        Some(images) => Ok(images),
        None => Err(ByondError::Boxed(Box::<dyn Error + Send + Sync>::from(
            format!(
                "No images found for GAGS state {state_name} for GAGS config {} !",
                gags_data.config_path
            ),
        ))),
    }
}

pub fn map_cloned_images<F>(images: &Vec<RgbaImage>, do_fn: F) -> Vec<RgbaImage>
where
    F: Fn(&mut RgbaImage) + Send + Sync,
{
    images
        .par_iter()
        .map(|image| {
            let mut new_image = image.clone();
            do_fn(&mut new_image);
            new_image
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use image::Rgba;
    use std::path::PathBuf;
    use std::time::Duration;

    /// Writes a DMI with one 32x32 single-dir state per (name, red value) into a fresh temp dir.
    fn write_dmi(test: &str, states: &[(&str, u8)]) -> (PathBuf, String) {
        write_dmi_sized(test, 32, 32, states)
    }

    /// Writes a DMI with one width x height single-dir state per (name, red value) into a fresh temp dir.
    fn write_dmi_sized(
        test: &str,
        width: u32,
        height: u32,
        states: &[(&str, u8)],
    ) -> (PathBuf, String) {
        let dir = std::env::temp_dir().join(format!("gags-{test}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let icon = Icon {
            version: DmiVersion::default(),
            width,
            height,
            states: states
                .iter()
                .map(|(name, red)| IconState {
                    name: (*name).to_owned(),
                    images: vec![RgbaImage::from_pixel(
                        width,
                        height,
                        Rgba([*red, 0, 0, 255]),
                    )],
                    ..Default::default()
                })
                .collect(),
        };
        let path = dir.join("sheet.dmi");
        icon.save(&mut File::create(&path).unwrap()).unwrap();
        let path_str = path.to_string_lossy().into_owned();
        (dir, path_str)
    }

    fn kept_names(config_path: &str) -> Vec<String> {
        let data = GAGS_CACHE.get(config_path).unwrap();
        let mut names: Vec<String> = data.icon_states.iter().map(|s| s.name.clone()).collect();
        names.sort();
        names
    }

    fn red_of(state: &IconState) -> u8 {
        state.images[0].get_pixel(0, 0).0[0]
    }

    // A config keeps the states its icon_state layers name, nested groups included, and nothing else of its DMI.
    #[test]
    fn only_named_states_are_kept() {
        let (dir, dmi) = write_dmi("kept", &[("a", 10), ("b", 30), ("c", 40)]);
        let config = r#"{
            "out": [
                {"type": "icon_state", "icon_state": "a", "blend_mode": "overlay"},
                [
                    {"type": "icon_state", "icon_state": "b", "blend_mode": "overlay", "color_ids": [1]}
                ]
            ]
        }"#;
        load_gags_config("/test/gags59d/kept", config, &dmi).unwrap();
        assert_eq!(kept_names("/test/gags59d/kept"), vec!["a", "b"]);
        let _ = std::fs::remove_dir_all(dir);
    }

    // A reference layer's icon_state is a state of the referenced config, so it keeps nothing of this DMI.
    #[test]
    fn reference_state_is_not_kept_from_own_dmi() {
        let (dir_a, dmi_a) = write_dmi("ref-a", &[("x", 50), ("y", 60)]);
        let (dir_b, dmi_b) = write_dmi("ref-b", &[("x", 70), ("z", 80)]);
        load_gags_config(
            "/test/gags59d/ref_a",
            r#"{"x": [{"type": "icon_state", "icon_state": "x", "blend_mode": "overlay"}]}"#,
            &dmi_a,
        )
        .unwrap();
        load_gags_config(
            "/test/gags59d/ref_b",
            r#"{"z": [
                {"type": "reference", "reference_type": "/test/gags59d/ref_a", "icon_state": "x", "blend_mode": "overlay"},
                {"type": "icon_state", "icon_state": "z", "blend_mode": "overlay"}
            ]}"#,
            &dmi_b,
        )
        .unwrap();
        assert_eq!(kept_names("/test/gags59d/ref_a"), vec!["x"]);
        assert_eq!(kept_names("/test/gags59d/ref_b"), vec!["z"]);
        let _ = std::fs::remove_dir_all(dir_a);
        let _ = std::fs::remove_dir_all(dir_b);
    }

    // The render reads only the kept states (the DMI is deleted before it) and, with two states of one name,
    // uses the first, as a lookup by name in the whole DMI did. The sheet is not square, so the output's width and
    // height are seen to come from the source in the right order.
    #[test]
    fn render_uses_first_state_of_a_name_without_the_dmi() {
        let (dir, dmi) = write_dmi_sized(
            "render",
            32,
            64,
            &[("a", 10), ("a", 20), ("b", 30), ("c", 40)],
        );
        let config = r#"{
            "plain": [{"type": "icon_state", "icon_state": "a", "blend_mode": "overlay"}],
            "grouped": [
                [{"type": "icon_state", "icon_state": "b", "blend_mode": "overlay", "color_ids": [1]}]
            ]
        }"#;
        load_gags_config("/test/gags59d/render", config, &dmi).unwrap();
        std::fs::remove_file(&dmi).unwrap();
        let out = dir.join("out.dmi");
        let result = gags("/test/gags59d/render", "#ffffff", &out.to_string_lossy()).unwrap();
        assert_eq!(result, "OK");
        let rendered = Icon::load(BufReader::new(File::open(&out).unwrap())).unwrap();
        assert_eq!((rendered.width, rendered.height), (32, 64));
        let names: Vec<&str> = rendered.states.iter().map(|s| s.name.as_str()).collect();
        assert_eq!(names, vec!["grouped", "plain"]);
        assert_eq!(red_of(&rendered.states[0]), 30);
        assert_eq!(red_of(&rendered.states[1]), 10);
        let _ = std::fs::remove_dir_all(dir);
    }

    // Each load returns its decode slot: more loads than slots, one after another, all finish.
    #[test]
    fn decode_slots_are_returned() {
        let (dir, dmi) = write_dmi("slots", &[("a", 10)]);
        let (done_tx, done_rx) = std::sync::mpsc::channel();
        std::thread::spawn(move || {
            let all_loaded = (0..GAGS_DECODES_AT_ONCE * 2 + 1).all(|index| {
                load_gags_config(
                    &format!("/test/gags59d/slots_{index}"),
                    r#"{"a": [{"type": "icon_state", "icon_state": "a", "blend_mode": "overlay"}]}"#,
                    &dmi,
                )
                .is_ok()
            });
            done_tx.send(all_loaded).unwrap();
        });
        match done_rx.recv_timeout(Duration::from_secs(60)) {
            Ok(all_loaded) => assert!(all_loaded, "a GAGS load failed"),
            Err(_) => panic!("a GAGS load waited for a decode slot that was never returned"),
        }
        let _ = std::fs::remove_dir_all(dir);
    }

    // Many loads at once: never more than GAGS_DECODES_AT_ONCE hold a slot, and every waiting one is woken.
    #[test]
    fn decode_slots_limit_and_wake() {
        use std::sync::atomic::{AtomicUsize, Ordering};
        static INSIDE: AtomicUsize = AtomicUsize::new(0);
        static MAX_INSIDE: AtomicUsize = AtomicUsize::new(0);
        let threads = GAGS_DECODES_AT_ONCE * 2 + 1;
        let (done_tx, done_rx) = std::sync::mpsc::channel();
        for _ in 0..threads {
            let done_tx = done_tx.clone();
            std::thread::spawn(move || {
                let slot = GAGSDecodeSlot::take();
                let now = INSIDE.fetch_add(1, Ordering::SeqCst) + 1;
                MAX_INSIDE.fetch_max(now, Ordering::SeqCst);
                std::thread::sleep(Duration::from_millis(100));
                INSIDE.fetch_sub(1, Ordering::SeqCst);
                drop(slot);
                done_tx.send(()).unwrap();
            });
        }
        for _ in 0..threads {
            assert!(
                done_rx.recv_timeout(Duration::from_secs(20)).is_ok(),
                "a thread waiting for a decode slot was never woken"
            );
        }
        let max = MAX_INSIDE.load(Ordering::SeqCst);
        assert!(
            max <= GAGS_DECODES_AT_ONCE,
            "{max} decodes held a slot at once"
        );
    }
}
