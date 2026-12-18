/datum/config_entry/flag/tts_enabled
	restart_only = TRUE
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_HIDDEN

/datum/config_entry/flag/tts_cache
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_HIDDEN

/datum/config_entry/string/tts_token_silero
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_SECRET
	restart_only = TRUE

/datum/config_entry/string/tts_url_silero
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_HIDDEN
	restart_only = TRUE

/// URL of the local TTS effects service (tools/tts_effects). Empty: effects run through a synchronous ffmpeg shell call.
/datum/config_entry/string/tts_effects_url
	protection = CONFIG_ENTRY_LOCKED | CONFIG_ENTRY_HIDDEN
