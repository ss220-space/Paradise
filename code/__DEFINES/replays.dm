// Kinds of input the round recorder takes, numbered as its log format has them
#define REPLAY_INPUT_CLICK 1
#define REPLAY_INPUT_DOUBLE_CLICK 2
#define REPLAY_INPUT_DRAG 3
#define REPLAY_INPUT_KEY_DOWN 4
#define REPLAY_INPUT_KEY_UP 5
#define REPLAY_INPUT_UI_ACTION 6
#define REPLAY_INPUT_VERB 7

/// Whether the round is being recorded. Code outside the recorder checks this before it calls a `record_*` proc, or `recorded_parts` when a window ends
#define REPLAY_RECORDING (SSreplays?.recording)

/// Whether the recording takes lines of the game's logs now. Code that writes a log checks this before it makes the text for `record_log()`
#define REPLAY_TAKES_LOGS (REPLAY_RECORDING && !SSreplays.paused)

/// A value for the `confidential` of `to_chat()`: the round recorder leaves the message out, because it tells a player's address or computer id or the key of a staff member
#define CHAT_NOT_RECORDED 2

// Whom a recorded chat message is for, numbered as the round recorder's library has them
/// Players may read it in the recording
#define REPLAY_CHAT_PUBLIC 0
/// Only staff may read it
#define REPLAY_CHAT_STAFF 1
/// Nothing in its call says that it is public, so only staff may read it
#define REPLAY_CHAT_UNMARKED 2

// What the round recorder is told about a window, numbered as its log format has them
#define REPLAY_WINDOW_OPEN 0
#define REPLAY_WINDOW_DATA 1
#define REPLAY_WINDOW_HTML 2
#define REPLAY_WINDOW_OTHER 3
#define REPLAY_WINDOW_CLOSED 4
#define REPLAY_WINDOW_HIDDEN 5

// What the round recorder is told about a mob, numbered as its log format has them
/// Conscious, unconscious or dead, as in `stat`
#define REPLAY_VALUE_STATE 2
/// The damage of each kind
#define REPLAY_VALUE_DAMAGE 3

// The kinds of sound that a viewer of a recording has a volume for. Sounds on other channels are voices, if their file is one, or "others"
#define REPLAY_TRACK_VOICES "voices"
#define REPLAY_TRACK_RADIO "radio"
#define REPLAY_TRACK_ANNOUNCEMENTS "announcements"
#define REPLAY_TRACK_MUSIC "music"
#define REPLAY_TRACK_AMBIENCE "ambience"
#define REPLAY_TRACK_ITEMS "items"
#define REPLAY_TRACK_HEARTBEAT "heartbeat"

/// Shows a flick and tells the round recorder about it. Called as `flick()`, through the macro below.
/proc/replay_flick(value, target)
	flick(value, target)
	if(REPLAY_RECORDING)
		SSreplays.record_flick(target, value)

// Below `replay_flick()`, which needs the engine's own flick(): DreamMaker refuses a macro that uses its own name
#define flick(value, target) replay_flick(value, target)
