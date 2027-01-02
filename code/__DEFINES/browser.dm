/// Closes the window `id` of a mob or a client
#define close_window(user, id) \
	do { \
		##user << browse(null, "window=[id]"); \
		if(REPLAY_RECORDING) { \
			SSreplays.record_window_closed(##user, "[id]"); \
		} \
	} while(FALSE)
