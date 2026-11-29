// from /client/proc/change_view() : (new_size)
#define COMSIG_VIEW_SET "view_set"
/// From /client/proc/pan_view(): (pixel offset x, pixel offset y, duration, animation flags)
#define COMSIG_CLIENT_VIEW_PANNED "client_view_panned"

// from /client/proc/handle_popup_close() : (window_id)
#define COMSIG_POPUP_CLEARED "popup_cleared"

/// Called after one or more verbs are added: (list of verbs added)
#define COMSIG_CLIENT_VERB_ADDED "client_verb_added"

/// Called after one or more verbs are added: (list of verbs added)
#define COMSIG_CLIENT_VERB_REMOVED "client_verb_removed"

/// Called after a client logs into a mob: (mob)
#define COMSIG_CLIENT_MOB_LOGIN "client_mob_changed"

#define COMSIG_TILE_MENU_OPEN "tile_menu_open"
	#define COMPONENT_BLOCK_OPEN (1<<0)
