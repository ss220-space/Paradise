// RUSTG_OVERRIDE_BUILTINS is not used since the file APIs don't work well over Linux.
#define url_encode(text) rustg_url_encode("[text]")
#define url_decode(text) rustg_url_decode("[text]")

/// Whole-request time limit for game HTTP requests, in seconds. A request past it fails and frees its rust_g worker.
#define HTTP_REQUEST_TIMEOUT_SECONDS 30
