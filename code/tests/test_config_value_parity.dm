#define CONFIG_DEFAULT_PREFIX "## Default:"
#define CONFIG_DEFAULT_EMPTY "empty"
#define CONFIG_DEFAULT_ON "on"
#define CONFIG_DEFAULT_OFF "off"
#define CONFIG_DEFAULT_DIFFERS "the ## Default lines differ from the code default"

/**
 * The tracked config shows every setting's code default and sets only values that differ from it.
 * Every key in the files the `$include` chain from `config.txt` reaches has `## Default: <value>` lines in the comment
 * lines directly above its first line, active or commented, and they must equal the code default: one line for a
 * scalar (`on` or `off` for a flag), `empty` for an empty value or list, else one line per list item in the default's
 * order (a number list is one line, as an active line writes it). An active `KEY value` line must not set the default;
 * a commented `#KEY value` line must hold a value the entry accepts. Secret entries get their Default checked, but
 * not their lines (the config key linter checks those).
 * Each value is applied to a fresh entry, so the running config is not touched. For `side_effect_types` and
 * `restart_to_unset` entries, whose ValidateAndSet() writes globals or other entries, `apply_value()` repeats the
 * parsing without calling it: `text2num()` and the clamp for numbers, the text for strings, `parse_key_and_value()`
 * for keyed lists. Failures name the file, line and key, never a value.
 */
/datum/unit_test/config_value_parity
	/// Entries whose ValidateAndSet() changes other entries or globals, or ignores its value once the config is loaded
	var/static/list/side_effect_types = list(
		/datum/config_entry/number/fps,
		/datum/config_entry/number/ticklag,
		/datum/config_entry/string/shutdown_shell_command,
	)

/datum/unit_test/config_value_parity/Run()
	check_apply_value_string()
	check_apply_value_ticklag()
	check_collect_locked_include()
	var/list/failures = list()
	var/checked = 0
	var/list/default_checked = list()
	var/list/files = list()
	collect_files("config.txt", files)
	TEST_ASSERT(length(files) > 1, "Found [length(files)] tracked config files from config.txt; the include chain was not followed")
	for(var/filename in files)
		var/lineno = 0
		var/list/pending = list()
		var/pending_line = 0
		for(var/raw_line in world.file2list("[config.directory]/[filename]"))
			lineno++
			var/line = trim(raw_line)
			if(findtext(line, CONFIG_DEFAULT_PREFIX) == 1)
				pending += trim(copytext(line, length(CONFIG_DEFAULT_PREFIX) + 1))
				pending_line ||= lineno
				continue
			var/list/setting = line ? parse_setting(line) : null
			if(!setting && line && line[1] == "#")
				continue
			var/datum/config_entry/entry = setting ? config.entries[lowertext(setting[1])] : null
			if(!entry)
				if(length(pending))
					failures += "[filename]:[pending_line]: a ## Default line has no setting directly below it"
				pending.Cut()
				pending_line = 0
				continue
			var/key = uppertext(setting[1])
			if(!default_checked[entry.name])
				default_checked[entry.name] = TRUE
				var/default_result = length(pending) ? check_default(entry, pending) : "no ## Default line directly above the key's first line"
				if(default_result)
					failures += "[filename]:[lineno]: [key]: [default_result]"
			else if(length(pending))
				failures += "[filename]:[pending_line]: [key]: ## Default lines go above the key's first line only"
			pending.Cut()
			pending_line = 0
			var/result = check_line(entry, setting[2], setting[3])
			if(isnull(result))
				continue
			checked++
			if(result)
				failures += "[filename]:[lineno]: [key]: [result]"
		if(length(pending))
			failures += "[filename]:[pending_line]: a ## Default line has no setting directly below it"
	TEST_ASSERT(checked > 100, "Checked only [checked] config lines")
	TEST_ASSERT(length(default_checked) > 200, "Checked the defaults of only [length(default_checked)] keys")
	if(length(failures))
		TEST_FAIL("[length(failures)] tracked config line(s) break the default rule:\n[jointext(failures, "\n")]")

/// Adds `filename` and the files its `$include` lines name (locked `@$include` too, as the loader reads it), in load order, to `files`.
/// `overrides.txt` is untracked and left out. `directory` defaults to `config.directory`.
/datum/unit_test/config_value_parity/proc/collect_files(filename, list/files, directory)
	if(isnull(directory))
		directory = config.directory
	if((filename in files) || filename == "overrides.txt")
		return
	files += filename
	for(var/line in world.file2list("[directory]/[filename]"))
		line = trim(line)
		if(length(line) && line[1] == "@")
			line = copytext(line, 2)
		if(lowertext(copytext(line, 1, 10)) != "$include ")
			continue
		var/include_file = config.resolve_include_path(trim(copytext(line, 10)), filename)
		if(include_file && fexists("[directory]/[include_file]"))
			collect_files(include_file, files, directory)

/// Fails unless `collect_files()` follows a locked `@$include` line and the include nested under it.
/datum/unit_test/config_value_parity/proc/check_collect_locked_include()
	var/fixture_dir = "data/unit_test_config_parity"
	fdel("[fixture_dir]/")
	rustlib_file_write("@$include b.txt", "[fixture_dir]/a.txt")
	rustlib_file_write("$include c.txt", "[fixture_dir]/b.txt")
	rustlib_file_write("", "[fixture_dir]/c.txt")
	var/list/files = list()
	collect_files("a.txt", files, fixture_dir)
	fdel("[fixture_dir]/")
	TEST_ASSERT_EQUAL(jointext(files, "|"), "a.txt|b.txt|c.txt", "A locked @$include line or a nested include was not followed")

/**
 * Splits a trimmed, non-empty config line the way the loader does.
 * Returns list(key, value or null, commented) for an active line or a `#KEY` line with an upper-case key, else null.
 */
/datum/unit_test/config_value_parity/proc/parse_setting(line)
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
	if(!key || (commented && key != uppertext(key)))
		return null
	return list(key, pos ? trim(copytext(line, pos + 1)) : null, commented)

/// Checks apply_value() on a string entry it must not call ValidateAndSet() for; no tracked active line reaches that branch.
/datum/unit_test/config_value_parity/proc/check_apply_value_string()
	var/datum/config_entry/fresh = new /datum/config_entry/string/shutdown_shell_command
	var/accepted = apply_value(fresh, " a command ")
	var/value = fresh.config_entry_value
	qdel(fresh)
	TEST_ASSERT(accepted, "apply_value() refused a string for an entry with side effects")
	TEST_ASSERT_EQUAL(value, "a command", "apply_value() did not set the trimmed string for an entry with side effects")

/// Checks that apply_value() refuses a TICKLAG that is not positive, as its ValidateAndSet() does, and accepts a positive one.
/datum/unit_test/config_value_parity/proc/check_apply_value_ticklag()
	var/datum/config_entry/fresh = new /datum/config_entry/number/ticklag
	var/negative = apply_value(fresh, "-1")
	var/zero = apply_value(fresh, "0")
	var/positive = apply_value(fresh, "0.4")
	var/value = fresh.config_entry_value
	qdel(fresh)
	TEST_ASSERT(!negative && !zero, "apply_value() accepted a TICKLAG that ValidateAndSet() refuses")
	TEST_ASSERT(positive, "apply_value() refused a positive TICKLAG")
	TEST_ASSERT_EQUAL(value, 0.4, "apply_value() did not set a positive TICKLAG")

/// Returns TRUE if `entry`'s ValidateAndSet() changes state outside the entry, so the test must not call it.
/datum/unit_test/config_value_parity/proc/has_side_effects(datum/config_entry/entry)
	return entry.restart_to_unset || (entry.type in side_effect_types)

/**
 * Applies one value to a fresh entry as the loader would, without side effects outside the entry.
 * Returns TRUE if the entry accepts the value.
 */
/datum/unit_test/config_value_parity/proc/apply_value(datum/config_entry/fresh, value)
	if(!has_side_effects(fresh))
		return fresh.ValidateAndSet(value)
	if(istype(fresh, /datum/config_entry/flag))
		fresh.config_entry_value = text2num(trim(value)) != 0
		return TRUE
	if(istype(fresh, /datum/config_entry/number))
		var/datum/config_entry/number/number_entry = fresh
		var/num = text2num(trim(value))
		// TICKLAG's ValidateAndSet() refuses a value that is not positive before it clamps
		if(isnull(num) || (istype(fresh, /datum/config_entry/number/ticklag) && num <= 0))
			return FALSE
		number_entry.config_entry_value = clamp(number_entry.integer ? round(num) : num, number_entry.min_val, number_entry.max_val)
		return TRUE
	if(istype(fresh, /datum/config_entry/string))
		fresh.config_entry_value = trim(value)
		return TRUE
	if(istype(fresh, /datum/config_entry/keyed_list))
		var/datum/config_entry/keyed_list/keyed_entry = fresh
		var/list/parsed = keyed_entry.parse_key_and_value(trim(value))
		var/parsed_key = parsed?["config_key"]
		var/parsed_value = parsed?["config_value"]
		if(isnull(parsed_key) || isnull(parsed_value) || !keyed_entry.ValidateListEntry(parsed_key, parsed_value))
			return FALSE
		keyed_entry.config_entry_value[parsed_key] = parsed_value
		return TRUE
	return FALSE

/**
 * Checks the `## Default:` values given for `entry` against its code default on a fresh entry.
 * Returns "" when they match, or the reason they don't.
 */
/datum/unit_test/config_value_parity/proc/check_default(datum/config_entry/entry, list/values)
	var/datum/config_entry/fresh = new entry.type
	. = default_mismatch(fresh, values)
	qdel(fresh)

/// Returns "" if `values` written as `## Default:` lines give `fresh`'s default, or the reason they don't. Changes `fresh`.
/datum/unit_test/config_value_parity/proc/default_mismatch(datum/config_entry/fresh, list/values)
	var/expected = fresh.default
	if(length(values) == 1 && values[1] == CONFIG_DEFAULT_EMPTY)
		if(isnull(expected) || expected == "" || (islist(expected) && !length(expected)))
			return ""
		return CONFIG_DEFAULT_DIFFERS
	if(istype(fresh, /datum/config_entry/flag))
		if(length(values) != 1 || !(values[1] in list(CONFIG_DEFAULT_ON, CONFIG_DEFAULT_OFF)))
			return "a flag takes one ## Default line, on or off"
		return (values[1] == CONFIG_DEFAULT_ON) == !!expected ? "" : CONFIG_DEFAULT_DIFFERS
	var/is_multiline = istype(fresh, /datum/config_entry/str_list) || istype(fresh, /datum/config_entry/keyed_list)
	if(length(values) != 1 && !is_multiline)
		return "this setting takes one ## Default line"
	if(is_multiline)
		fresh.config_entry_value = list()
	for(var/value in values)
		if(!apply_value(fresh, value))
			return "the entry refuses a ## Default value"
	return values_equal(fresh.config_entry_value, expected) ? "" : CONFIG_DEFAULT_DIFFERS

/**
 * Checks one config line's value against its entry.
 * Returns null when the line is not checked, "" when it is fine, or the reason it breaks the rule.
 */
/datum/unit_test/config_value_parity/proc/check_line(datum/config_entry/entry, value, commented)
	if(entry.deprecated_by || ((entry.protection & CONFIG_ENTRY_SECRET) == CONFIG_ENTRY_SECRET))
		return null
	if(istype(entry, /datum/config_entry/str_list))
		return null
	if(commented && isnull(value))
		return null
	var/datum/config_entry/fresh = new entry.type
	var/accepted = apply_value(fresh, value)
	var/is_default = values_equal(fresh.config_entry_value, fresh.default)
	qdel(fresh)
	if(!accepted)
		return "the entry refuses the line's value"
	if(!commented && is_default)
		return "an active line sets the code default; comment it out"
	return ""

/// Returns TRUE if two entry values are the same: equal scalars, null and "" alike, or lists with the same keys and values in the same order.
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

#undef CONFIG_DEFAULT_PREFIX
#undef CONFIG_DEFAULT_EMPTY
#undef CONFIG_DEFAULT_ON
#undef CONFIG_DEFAULT_OFF
#undef CONFIG_DEFAULT_DIFFERS
