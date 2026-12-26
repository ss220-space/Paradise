use meowtonin::{byond_fn, call_global, sync::thread_sync, ByondResult, ByondValue, ToByond};
use std::panic::PanicHookInfo;
use std::sync::{mpsc, Arc, Mutex, Once, TryLockError};
use std::thread;
use std::time::{Duration, Instant};
use uuid::Uuid;

/// Raises a runtime with `message` in the game's log. `file` and `line` are the place in our code.
fn dm_report_panic(message: String, file: String, line: u32) -> ByondResult<()> {
    // A proc called by name: nothing checks at build time that it exists.
    let _: () = call_global(
        "rustlib_report_panic",
        &[
            ByondValue::new_string(message),
            ByondValue::new_string(file),
            ByondValue::new_num(line as f32),
        ],
    )?;

    Ok(())
}

/// Installs our panic hook on the first call. The hook writes the panic to a text file and has BYOND's thread raise a runtime with it.
pub(crate) fn setup_panic_handler() {
    static INSTALLED: Once = Once::new();
    INSTALLED.call_once(|| {
        #[expect(
            clippy::disallowed_methods,
            reason = "the one place that installs our hook"
        )]
        std::panic::set_hook(Box::new(report_panic));
    });
}

/// The panic hook. It runs before the unwinding, so the thread that panicked still holds its locks: nothing here may wait for another thread.
/// A panic in here ends the process, and catch_unwind can't stop that.
fn report_panic(info: &PanicHookInfo) {
    let message = format!("Panic! {info}");
    write_log_file("rustlibs_panic", &message);

    let (file, line) = info.location().map_or_else(
        || ("unknown".to_string(), 0),
        |location| (location.file().to_string(), location.line()),
    );
    // Not blocking: BYOND's thread can be waiting for a lock that we hold.
    thread_sync(
        move || -> ByondValue {
            let _ = std::panic::catch_unwind(|| {
                if let Err(error) = dm_report_panic(message, file, line) {
                    write_log_file(
                        "rustlibs_dm_trace_failed",
                        &format!("BYOND error \n {error:#?}"),
                    );
                }
            });
            ByondValue::default()
        },
        false,
    );
}

/// Writes `text` to a new file in the day's log folder.
fn write_log_file(name: &str, text: &str) {
    // The id tells apart two files of the same second.
    let path = create_dated_log_path().map(|folder| {
        format!(
            "{folder}/{name}_{}_{}.txt",
            get_safe_timestamp(),
            get_safe_uuid()
        )
    });
    if let Ok(path) = path {
        let _ = std::fs::write(path, text);
    }
}

/// For the unit test of the panic hook: a worker panics with `message` while it holds a lock, and BYOND's thread waits for that lock.
/// Returns TRUE when it got the lock within 5 seconds.
#[byond_fn]
fn panic_hook_test(message: ByondValue) -> ByondResult<ByondValue> {
    setup_panic_handler();
    let message = message.get_string()?;
    let lock = Arc::new(Mutex::new(()));
    let (send_locked, locked) = mpsc::channel();
    let worker_lock = Arc::clone(&lock);
    #[expect(
        clippy::disallowed_methods,
        reason = "one short thread, only in the unit test"
    )]
    thread::spawn(move || {
        let _guard = worker_lock.lock();
        let _ = send_locked.send(());
        panic!("{message}");
    });
    // An error means the worker is already gone, and the lock with it.
    let _ = locked.recv();
    let give_up_at = Instant::now() + Duration::from_secs(5);
    while matches!(lock.try_lock(), Err(TryLockError::WouldBlock)) {
        if Instant::now() >= give_up_at {
            return false.to_byond();
        }
        thread::sleep(Duration::from_millis(1));
    }
    true.to_byond()
}

/// For the unit test of the panic hook: panics with `message` on BYOND's thread.
#[byond_fn]
fn panic_hook_test_byond_thread(message: ByondValue) -> ByondResult<ByondValue> {
    setup_panic_handler();
    let message = message.get_string()?;
    panic!("{message}");
}

fn create_dated_log_path() -> std::io::Result<String> {
    let now = chrono::Utc::now();
    let year = now.format("%Y").to_string();
    let month = now.format("%m-%B").to_string();
    let day = now.format("%d-%A").to_string();
    let log_path = format!("data/logs/{}/{}/{}", year, month, day);
    std::fs::create_dir_all(&log_path)?;
    Ok(log_path)
}

fn get_safe_timestamp() -> String {
    match std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH) {
        Ok(duration) => duration.as_secs().to_string(),
        Err(_) => "unknown_time".to_string(),
    }
}

fn get_safe_uuid() -> String {
    match std::panic::catch_unwind(|| Uuid::new_v4().to_string()) {
        Ok(uuid) => uuid,
        Err(_) => format!("rand_{}", rand::random::<u64>()),
    }
}
