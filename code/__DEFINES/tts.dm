#define TTS_TRAIT_PITCH_WHISPER (1<<1)
#define TTS_TRAIT_RATE_FASTER (1<<2)
#define TTS_TRAIT_RATE_MEDIUM (1<<3)

/// How long SStts waits for the TTS effects service before falling back to the shell ffmpeg call.
#define TTS_EFFECTS_REQUEST_TIMEOUT (20 SECONDS)
/// How long a Silero TTS request may take, in seconds, before it fails as an errored response.
#define TTS_REQUEST_TIMEOUT_SECONDS 15
