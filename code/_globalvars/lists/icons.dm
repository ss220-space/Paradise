/// Cache of the width and height of icon files, to avoid repeating the same expensive operation
GLOBAL_LIST_EMPTY(icon_dimensions)
/// Cache of the states of icon files
GLOBAL_LIST_EMPTY(icon_states_cache)
/// Cache of the states of icon files: file to an associative list of state name to its direction count, or -1 until `icon_state_dir_count()` reads it with BYOND
GLOBAL_LIST_EMPTY(icon_states_cache_lookup)
