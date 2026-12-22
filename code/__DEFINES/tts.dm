#define TTS_TRAIT_PITCH_WHISPER (1<<1)
#define TTS_TRAIT_RATE_FASTER (1<<2)
#define TTS_TRAIT_RATE_MEDIUM (1<<3)

/// How long SStts waits for the TTS effects service before falling back to the shell ffmpeg call.
#define TTS_EFFECTS_REQUEST_TIMEOUT (20 SECONDS)
/// Effects service failures in a row that trip SStts's breaker: from then on, until a success, a failed effect plays the voice without it instead of running ffmpeg through the shell.
#define TTS_EFFECTS_BREAKER_FAILURES 3
/// How long a tripped breaker sends no effect requests; afterwards the next request goes to the service again, and its failure trips the breaker at once.
#define TTS_EFFECTS_BREAKER_COOLDOWN (5 MINUTES)
/// Longest error text from the effects service or rust_g that SStts puts in the debug log.
#define TTS_EFFECTS_ERROR_LOG_LENGTH 200
/// Part of rust_g's error text for a 4xx or 5xx reply (from ureq), whose body rust_g drops.
#define TTS_RUST_G_STATUS_ERROR "status code"
/// How long a Silero TTS request may take, in seconds, before it fails as an errored response.
#define TTS_REQUEST_TIMEOUT_SECONDS 15
