use crate::milla::{
    constants::*,
    flux::{AirModel, AirScales},
    model::*,
};
use atomic_float::AtomicF32;
use rayon::{ThreadPool, ThreadPoolBuilder};
use std::sync::{atomic::AtomicUsize, LazyLock, Mutex, OnceLock};
/// The buffers that contain the atmos model.
/// OnceLock means we only ever set this once, and it's read-only after that.
/// (The RwLocks inside it are what let us modify the model anyway.)
pub(crate) static BUFFERS: OnceLock<Buffers> = OnceLock::new();

/// The current set of interesting tiles.
/// We only write this once per tick, and only read it on user input.
pub(crate) static INTERESTING_TILES: Mutex<Vec<InterestingTile>> = Mutex::new(Vec::new());

/// The current set of tiles BYOND wants the pressure of.
/// Written to via BYOND call.
/// Read from and cleared via BYOND call.
pub(crate) static TRACKED_PRESSURE_TILES: Mutex<Vec<(i16, i16, usize)>> = Mutex::new(Vec::new());

/// The tiles BYOND wants a quick summary of whenever it asks, by slot, as (x, y, z) from 0.
/// Freed slots are None, and get reused by the next tile watched.
/// Only touched from BYOND's thread, never by the tick.
pub(crate) static WATCHED_TILES: Mutex<Vec<Option<(i32, i32, i32)>>> = Mutex::new(Vec::new());

/// How long the last tick took, in milliseconds.
pub(crate) static TICK_TIME: AtomicUsize = AtomicUsize::new(0);

/// Which solver moves the air, and the flux model's scales. Read once per tick, under one lock, so a
/// tick runs with one whole setting. Holds only clamped scales.
pub(crate) static AIR_CONTROL: Mutex<(AirModel, AirScales)> =
    Mutex::new((AirModel::Flux, AirScales::DEFAULT));

/// The game time the last tick covered, in seconds, after the clamp.
pub(crate) static TICK_SECONDS: AtomicF32 = AtomicF32::new(FLUX_TUNING_TICK_SECONDS);

/// How many times a level's flux solve hit the pass cap and fell back to the legacy solver.
pub(crate) static FLUX_FALLBACKS: AtomicUsize = AtomicUsize::new(0);

pub(crate) static THREAD_POOL: LazyLock<ThreadPool> = LazyLock::new(|| {
    ThreadPoolBuilder::new()
        .num_threads(MAX_Z_LEVELS as usize)
        .stack_size(512 * 1024)
        .thread_name(|i| format!("milla-worker-{}", i))
        .start_handler(|_| {
            let _ = thread_priority::ThreadPriority::Min.set_for_current();
        })
        .build()
        .unwrap()
});
