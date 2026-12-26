/// Real time a queued click or a movement step may take in SSinput before [/proc/input_watch_record_slow] logs it.
#define INPUT_WATCH_SLOW_DS (1 SECONDS)
/// Kind of the item SSinput is running: a queued map click.
#define INPUT_WATCH_CLICK "click"
/// Kind of the item SSinput is running: a mob's movement step from held keys.
#define INPUT_WATCH_MOVE "move"

/// Marks `_item` as the work SSinput is running now, so a freeze can be traced to it. A record left set means a `try` above SSinput caught the last item's runtime, as the unit test does: without one, a runtime ends only the proc it happened in.
#define INPUT_WATCH_BEGIN(_kind, _item) \
	if(!isnull(GLOB.input_watch_kind)) { \
		input_watch_end_leftover(); \
	} \
	GLOB.input_watch_kind = _kind; \
	GLOB.input_watch_item = _item; \
	GLOB.input_watch_started = REALTIMEOFDAY;

/// Ends the item [INPUT_WATCH_BEGIN] marked and logs it if it was slow.
#define INPUT_WATCH_END \
	if(REALTIMEOFDAY - GLOB.input_watch_started >= INPUT_WATCH_SLOW_DS) { \
		input_watch_record_slow(); \
	} \
	GLOB.input_watch_kind = null; \
	GLOB.input_watch_item = null; \
	GLOB.input_watch_started = null;
