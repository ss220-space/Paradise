// Implements https://github.com/mafemergency/byond-tracy
// Client https://github.com/wolfpld/tracy
// As of now, only 0.8.2 is supported as a client, this might change in the future however

// In case you need to start the capture as soon as the server boots, uncomment the following lines and recompile:

// /world/New()
// prof_init()
// . = ..()

#ifndef PROF
// Default automatic PROF detection.
// On Windows, looks in the standard places for `prof.dll`.
// On Linux, looks in `.`, `$LD_LIBRARY_PATH`, and `~/.byond/bin` for either of
// `libprof.so` (preferred) or `prof` (old).

/* This comment bypasses grep checks */ /var/__prof

/proc/__detect_prof()
	if(world.system_type == UNIX)
		if(fexists("./libprof.so"))
			// No need for LD_LIBRARY_PATH badness.
			return __prof = "./libprof.so"
		else if(fexists("./prof"))
			// Old dumb filename.
			return __prof = "./prof"
		else if(fexists("[world.GetConfig("env", "HOME")]/.byond/bin/prof"))
			// Old dumb filename in `~/.byond/bin`.
			return __prof = "prof"
		else
			// It's not in the current directory, so try others
			return __prof = "libprof.so"
	else
		return __prof = "prof"

#define PROF (__prof || __detect_prof())
#endif

// Handle 515 call() -> call_ext() changes
#if DM_VERSION >= 515
#define PROF_CALL call_ext
#else
#define PROF_CALL call
#endif

GLOBAL_VAR_INIT(profiler_enabled, FALSE)

ADMIN_VERB_VISIBILITY(profiler_start, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(profiler_start, R_HOST, "Tracy Profiler Start", "Starts the tracy profiler and writes the data to the server's data directory.", ADMIN_CATEGORY_DEBUG)
	switch(alert(user, "Are you sure? Tracy will remain active until the server restarts.", "Tracy Init", "No", "Yes"))
		if("Yes")
			prof_init()

ADMIN_VERB_VISIBILITY(profiler_stop, ADMIN_VERB_VISIBLITY_FLAG_HOST)
ADMIN_VERB(profiler_stop, R_HOST, "Tracy Profiler Stop", "Stop the tracy profiler.", ADMIN_CATEGORY_DEBUG)
	switch(alert(user, "Are you sure?", "Tracy Stop", "No", "Yes"))
		if("Yes")
			prof_stop()

/**
 * Starts Tracy
 */
/proc/prof_init()
	var/init = PROF_CALL(PROF, "init")()
	if(!prof_init_succeeded(init))
		CRASH("[PROF] init error: [init]")
	prof_mark_started(init)

/**
 * Stops Tracy
 */
/proc/prof_stop()
	if(!GLOB.profiler_enabled)
		return

	var/destroy = PROF_CALL(PROF, "destroy")()
	if(!prof_destroy_succeeded(destroy))
		CRASH("[PROF] destroy error: [destroy]")
	prof_mark_stopped()
	if("0" != destroy)
		var/message = "The byond-tracy capture had ended by itself before the stop, its file may be cut short: [destroy]"
		message_admins(message)
		log_admin(message)

/// Returns TRUE when `init`, the library's answer to its init call, means that a capture runs: "0" or, from the Rust library (auxtools/byond-runtime), the path of the capture file, which starts with "./".
/proc/prof_init_succeeded(init)
	return init == "0" || findtext(init, "./", 1, 3) == 1

/// Returns TRUE when `destroy`, the library's answer to its destroy call, means that no capture runs any more: "0" or, from the Rust library, that none was running. That library ends a capture by itself when it can't write the file, for example on a full disk.
/proc/prof_destroy_succeeded(destroy)
	return destroy == "0" || destroy == "no capture is running"

/// Records that the library started a capture and answered `init`. A library that answers "0" cannot start a second one in this process, so that answer also sets `GLOB.tracy_capture_used`.
/proc/prof_mark_started(init)
	GLOB.profiler_enabled = TRUE
	if(init == "0")
		GLOB.tracy_capture_used = TRUE

/// Records that the library stopped the capture, and drops the tracy world topic's stop timer and times, whoever started the capture.
/proc/prof_mark_stopped()
	GLOB.profiler_enabled = FALSE
	deltimer(GLOB.tracy_topic_stop_timer)
	GLOB.tracy_topic_stop_timer = null
	GLOB.tracy_topic_started_at = null
	GLOB.tracy_topic_stop_at = null
