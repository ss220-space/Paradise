//categories
#define DA_CAT_TOOL (1<<0)
#define DA_CAT_SURGERY (1<<1)
#define DA_CAT_ALL (DA_CAT_TOOL|DA_CAT_SURGERY)

/// Returns `scaled`, an action delay after its speed multipliers, but at least one tick when `requested` was positive.
/// A multiplier of 0 would otherwise make the action instant, and a loop that waits on it would never yield.
#define ACTION_DELAY_FLOOR(requested, scaled) ((requested) > 0 ? max((scaled), world.tick_lag) : (scaled))

GLOBAL_LIST_INIT(actionspeed_categories, list(
	"[DA_CAT_TOOL]" = 0,
	"[DA_CAT_SURGERY]" = 0,
	"[DA_CAT_ALL]" = 0,
))
