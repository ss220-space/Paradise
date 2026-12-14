/**
 * The tracked config shows the code defaults: an active `KEY value` line sets a value other than the entry's default,
 * and a commented `#KEY value` line shows the default, so uncommenting it changes nothing. A bare `#FLAG` line, `##`
 * lines and lines in other forms are not checked; nor are secrets, string and number lists, and the entries in
 * `skipped_types`. Each line is applied to a fresh entry, so the running config is not touched.
 * Failures name the file, line and key, never a value.
 */
/datum/unit_test/config_value_parity
	/// Entries whose ValidateAndSet() changes other entries or globals, or ignores its value once the config is loaded
	var/static/list/skipped_types = list(
		/datum/config_entry/number/fps,
		/datum/config_entry/number/ticklag,
		/datum/config_entry/string/shutdown_shell_command,
	)

/datum/unit_test/config_value_parity/Run()
	var/list/failures = list()
	var/checked = 0
	var/list/files = list()
	collect_files("config.txt", files)
	TEST_ASSERT(length(files) > 1, "Found [length(files)] tracked config files from config.txt; the include chain was not followed")
	for(var/filename in files)
		var/lineno = 0
		for(var/line in world.file2list("[config.directory]/[filename]"))
			lineno++
			var/result = check_line(trim(line))
			if(isnull(result))
				continue
			checked++
			if(result)
				failures += "[filename]:[lineno]: [result]"
	TEST_ASSERT(checked > 100, "Checked only [checked] config lines")
	if(length(failures))
		TEST_FAIL("[length(failures)] tracked config line(s) break the default rule:\n[jointext(failures, "\n")]")

/// Adds `filename` and the files its `$include` lines name, in load order, to `files`. `overrides.txt` is untracked and left out.
/datum/unit_test/config_value_parity/proc/collect_files(filename, list/files)
	if((filename in files) || filename == "overrides.txt")
		return
	files += filename
	for(var/line in world.file2list("[config.directory]/[filename]"))
		line = trim(line)
		if(lowertext(copytext(line, 1, 10)) != "$include ")
			continue
		var/include_file = config.resolve_include_path(trim(copytext(line, 10)), filename)
		if(include_file && fexists("[config.directory]/[include_file]"))
			collect_files(include_file, files)

/**
 * Checks one trimmed config line against its entry's default.
 * Returns null when the line is not checked, "" when it follows the rule, or the reason it breaks it.
 */
/datum/unit_test/config_value_parity/proc/check_line(line)
	if(!line)
		return null
	var/commented = FALSE
	if(line[1] == "#")
		if(length(line) < 2 || line[2] == "#" || line[2] == " ")
			return null
		commented = TRUE
		line = copytext(line, 2)
	if(line[1] == "@")
		line = copytext(line, 2)
	var/pos = findtext(line, " ")
	var/key = pos ? copytext(line, 1, pos) : line
	var/value = pos ? trim(copytext(line, pos + 1)) : null
	if(commented && key != uppertext(key))
		return null
	var/datum/config_entry/entry = config.entries[lowertext(key)]
	if(!entry || entry.deprecated_by || entry.restart_to_unset || (entry.type in skipped_types))
		return null
	if((entry.protection & CONFIG_ENTRY_SECRET) == CONFIG_ENTRY_SECRET)
		return null
	if(istype(entry, /datum/config_entry/str_list) || istype(entry, /datum/config_entry/number_list))
		return null
	if(commented && isnull(value))
		return null

	var/datum/config_entry/fresh = new entry.type
	var/accepted = fresh.ValidateAndSet(value)
	var/is_default = values_equal(fresh.config_entry_value, fresh.default)
	qdel(fresh)
	if(!accepted)
		return "[key]: the entry refuses the line's value"
	if(commented && !is_default)
		return "[key]: a commented line shows a value other than the code default; uncomment it, set it to the default, or make it a ## example"
	if(!commented && is_default)
		return "[key]: an active line sets the code default; comment it out"
	return ""

/// Returns TRUE if two entry values are the same: equal scalars, null and "" alike, or lists with the same keys and values.
/datum/unit_test/config_value_parity/proc/values_equal(a, b)
	if(islist(a) && islist(b))
		var/list/list_a = a
		var/list/list_b = b
		if(length(list_a) != length(list_b))
			return FALSE
		for(var/i in 1 to length(list_a))
			var/key_a = list_a[i]
			if(key_a != list_b[i])
				return FALSE
			if(!isnum(key_a) && list_a[key_a] != list_b[key_a])
				return FALSE
		return TRUE
	if(isnull(a) || a == "")
		return isnull(b) || b == ""
	return a == b
