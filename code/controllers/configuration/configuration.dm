/// The config entry point: every other config file loads only through its `$include` chain
#define CONFIG_ROOT_FILE "config.txt"

GLOBAL_LIST(twitch_censor_list)
GLOBAL_LIST_EMPTY(overflow_whitelist)

/**
 * Returns the path to read the config file `filename` from: its per-server copy `<name>.local.<ext>` beside it
 * when that file exists, even empty, else the tracked file. Git ignores the `.local` copies.
 *
 * Arguments:
 * * filename - the tracked file's name inside the config folder, such as `"motd.txt"`
 * * directory - the config folder; defaults to `config.directory`
 */
/proc/config_file_path(filename, directory)
	if(isnull(directory))
		directory = global.config.directory
	var/dot = findlasttext(filename, ".")
	var/local_name = dot ? "[copytext(filename, 1, dot)].local[copytext(filename, dot)]" : "[filename].local"
	var/local_path = "[directory]/[local_name]"
	if(fexists(local_path))
		return local_path
	return "[directory]/[filename]"

/datum/controller/configuration
	name = "Configuration"

	var/directory = "config"

	var/warned_deprecated_configs = FALSE
	var/hiding_entries_by_type = TRUE //Set for readability, admins can set this to FALSE if they want to debug it
	var/list/entries
	var/list/entries_by_type

	var/list/maplist
	var/datum/map_config/defaultmap

	var/list/modes // allowed modes
	var/list/gamemode_cache
	var/list/votable_modes // votable modes
	var/list/mode_names
	var/list/mode_reports
	var/list/mode_false_report_weight
	var/list/mode_required_players
	var/list/probabilities

	var/motd
	var/policy

	/// If the configuration is loaded
	var/loaded = FALSE

	/// A list of configuration errors that occurred during load
	var/static/list/configuration_errors

	/// TRUE while reload() runs; another reload is refused until it ends
	var/reload_in_progress = FALSE
	/// Runtime errors raised during the last reload(), stack traces of invalid values included
	var/reload_runtimes = 0
	/// Names of the entries with `restart_to_unset` that the file or VV set before the last reload(), or that the reload before reported, and that the file doesn't set now; their old effect stays until a restart
	var/list/reload_stale_settings
	/// During load_config_files(), names of the entries with `restart_to_unset` that a `$reset` cleared after the load had set them, to the file of the `$reset`
	var/list/reset_with_side_effects
	/// During reload(), the values of the entries with `restart_only` from before the wipe, by name; Load() puts them back
	var/list/reload_kept_values
	/// Names of the entries with `restart_only` whose file value differed from the running value at the last reload(); the file value applies after a restart
	var/list/reload_restart_pending

ADMIN_VERB(reload_configuration, R_DEBUG, "Reload Configuration", "Перечитать конфигурацию с диска. Правки конфигурации через VV пропадут.", ADMIN_CATEGORY_DEBUG)
	if(alert(user, "Перечитать конфигурацию с диска? Все правки конфигурации через VV пропадут. Настройки базы данных, банов и списка админов, тикрейт, доставка ассетов, озвучка (вкл/выкл, адрес и токен), видимость в хабе и команда выключения применятся только после рестарта.", "Перезагрузка конфигурации", "Перечитать", "Отмена") != "Перечитать")
		return
	if(QDELETED(user) || !check_rights_for(user, R_DEBUG))
		return
	config.admin_reload(user)
	BLACKBOX_LOG_ADMIN_VERB("Reload Configuration")

/// Reloads the configuration for `user` from the folder the server booted with, then re-applies the values the world copies at startup. Reports the outcome to admins.
/datum/controller/configuration/proc/admin_reload(client/user)
	if(IsAdminAdvancedProcCall())
		return
	if(reload_in_progress)
		to_chat(user, span_warning("Конфигурация уже перезагружается."), confidential = TRUE)
		return
	var/target_directory = world.params[OVERRIDE_CONFIG_DIRECTORY_PARAMETER] || directory
	if(!fexists("[target_directory]/[CONFIG_ROOT_FILE]"))
		to_chat(user, span_warning("Перезагрузка отменена: нет файла [target_directory]/[CONFIG_ROOT_FILE]. Текущие настройки сохранены."), confidential = TRUE)
		return
	log_admin("[key_name(user)] is reloading the configuration from [target_directory].")
	message_admins("[key_name_admin(user)] перезагружает конфигурацию с диска.")
	var/loaded_fully = reload(target_directory)
	if(isnull(loaded_fully))
		to_chat(user, span_warning("Перезагрузка отменена, текущие настройки сохранены."), confidential = TRUE)
		return
	apply_config_to_world()
	update_world_name()
	world.update_status()
	if(loaded_fully && length(reload_restart_pending))
		message_admins(span_warning("Эти настройки изменены в файле, но применятся только после рестарта: [english_list(reload_restart_pending)]."))
	if(length(reload_stale_settings))
		message_admins(span_warning("Эти настройки больше не заданы в файле, но их прежнее действие сохранится до рестарта: [english_list(reload_stale_settings)]."))
	if(loaded_fully && !reload_runtimes)
		message_admins("Конфигурация перезагружена. Ошибок конфигурации: [length(configuration_errors)].")
		return
	log_admin("The configuration reload by [key_name(user)] raised [reload_runtimes] runtime error(s)[loaded_fully ? "" : " and stopped early"]; settings it did not reach keep their defaults.")
	message_admins(span_danger("Перезагрузка конфигурации завершилась с ошибками выполнения: [reload_runtimes][loaded_fully ? "" : ", загрузка прервана"]. Настройки, до которых она не дошла, имеют значения по умолчанию; подробности в runtime-логе."))

/**
 * Wipes every setting and loads them again from `_directory`.
 *
 * Refused, with the current settings kept, during another reload or if `_directory` has no `config.txt`.
 * If the load stops on a runtime error after the wipe, every setting it had not reached keeps its default, except the `restart_only` ones, which keep their running values.
 * Runtime errors raised meanwhile are counted in `reload_runtimes`; the proc can't sleep, so all of them are the reload's.
 * Returns TRUE if the load finished, FALSE if it stopped early, or null if it was refused.
 */
/datum/controller/configuration/proc/reload(_directory)
	SHOULD_NOT_SLEEP(TRUE)
	if(IsAdminAdvancedProcCall())
		return null
	if(reload_in_progress || !fexists("[_directory]/[CONFIG_ROOT_FILE]"))
		return null
	reload_in_progress = TRUE
	var/list/set_with_side_effects = reload_stale_settings ? reload_stale_settings.Copy() : list()
	for(var/name, entry_value in entries)
		var/datum/config_entry/old_entry = entry_value
		if(old_entry.restart_to_unset && (old_entry.modified || (old_entry.datum_flags & DF_VAR_EDITED)))
			set_with_side_effects |= name
	reload_kept_values = list()
	for(var/name, entry_value in entries)
		var/datum/config_entry/old_entry = entry_value
		if(old_entry.restart_only)
			var/value = old_entry.config_entry_value
			reload_kept_values[name] = islist(value) ? deep_copy_list(value) : value
	reload_restart_pending = list()
	var/runtimes_before = GLOB.total_runtimes
	. = wipe_and_load(_directory)
	reload_runtimes = GLOB.total_runtimes - runtimes_before
	if(!length(entries_by_type))
		entries = null
		InitEntries()
	if(reload_kept_values)
		keep_restart_only_values()
	reload_stale_settings = list()
	for(var/name in set_with_side_effects)
		var/datum/config_entry/new_entry = entries[name]
		if(!new_entry?.modified)
			reload_stale_settings += name
	reload_in_progress = FALSE
	return . ? TRUE : FALSE

/// Wipes every setting and loads `_directory`. A separate proc so that a runtime error inside ends only this call, and reload() still releases its lock. Returns TRUE if the load finished.
/datum/controller/configuration/proc/wipe_and_load(_directory)
	PRIVATE_PROC(TRUE)
	if(IsAdminAdvancedProcCall())
		return FALSE
	full_wipe()
	return Load(_directory)

/// During reload(), puts back the running values of the entries with `restart_only`, lists in `reload_restart_pending` those whose file value differs and clears `reload_kept_values`. Does nothing outside a reload.
/datum/controller/configuration/proc/keep_restart_only_values()
	PRIVATE_PROC(TRUE)
	for(var/name, kept in reload_kept_values)
		var/datum/config_entry/entry = entries[name]
		if(!entry)
			continue
		var/loaded = entry.config_entry_value
		if(islist(kept) && islist(loaded) ? (kept ~= loaded) : (kept == loaded))
			continue
		reload_restart_pending += name
		entry.config_entry_value = kept
	reload_kept_values = null

/// Loads every setting from `_directory`, or from `directory` if it is empty, then the files and lists that depend on them. Returns TRUE when done.
/datum/controller/configuration/proc/Load(_directory)
	if(IsAdminAdvancedProcCall()) //If admin proccall is detected down the line it will horribly break everything.
		return
	if(_directory)
		directory = _directory
	if(entries)
		CRASH("/datum/controller/configuration/Load() called more than once!")
	configuration_errors ||= list()
	InitEntries()
	load_config_files()
	keep_restart_only_values()

	LoadModes()

	load_overflow_whitelist()

	load_twitch_censor_list()

	load_isp_lists(directory)

	load_away_mission_list(directory)

	loaded = TRUE

	if(Master)
		Master.OnConfigLoad()
	process_config_errors()
	return TRUE

/// Loads `config.txt` from `directory` and its `$include` chain, the only way other config files load. A later line wins over an earlier one.
/datum/controller/configuration/proc/load_config_files()
	if(IsAdminAdvancedProcCall())
		return
	if(!fexists("[directory]/[CONFIG_ROOT_FILE]"))
		log_config_error("Error: [directory]/[CONFIG_ROOT_FILE] does not exist, every setting keeps its default!")
		return
	reset_with_side_effects = list()
	LoadEntries(CONFIG_ROOT_FILE)
	for(var/name, reset_file in reset_with_side_effects)
		var/datum/config_entry/resetee = entries[name]
		if(!resetee.modified)
			log_config_error("Warning: $reset of [name] in [reset_file] leaves it unset, but the value set before the $reset stays in effect until a restart")
	reset_with_side_effects = null

/**
 * Resolves an `$include` path against the folder of the file that includes it.
 *
 * Both `path` and `includer` are relative to `directory`, a backslash counts as `/`, and `.` and `..` segments are folded.
 * Returns the resolved path relative to `directory`, or null if `path` is absolute or leaves `directory`.
 */
/datum/controller/configuration/proc/resolve_include_path(path, includer)
	path = replacetext(path, "\\", "/")
	if(findtext(path, ":") || path[1] == "/")
		return null
	var/list/segments = splittext(includer, "/")
	segments.len--
	for(var/segment in splittext(path, "/"))
		if(!segment || segment == ".")
			continue
		if(segment != "..")
			segments += segment
			continue
		if(!length(segments))
			return null
		segments.len--
	if(!length(segments))
		return null
	return jointext(segments, "/")

/// Replaces the overflow whitelist with the ckeys in `ofwhitelist.txt`; empties it if the file is gone.
/datum/controller/configuration/proc/load_overflow_whitelist()
	GLOB.overflow_whitelist.Cut()
	var/whitelist_path = config_file_path("ofwhitelist.txt", directory)
	if(fexists(whitelist_path))
		var/list/Lines = world.file2list(whitelist_path)
		for(var/t in Lines)
			if(!t)
				continue
			t = trim(t)
			if(length(t) == 0)
				continue
			else if(copytext(t, 1, 2) == "#")
				continue

			GLOB.overflow_whitelist += t

/datum/controller/configuration/proc/full_wipe()
	if(IsAdminAdvancedProcCall())
		return
	entries_by_type?.Cut()
	QDEL_LIST_ASSOC_VAL(entries)
	entries = null
	configuration_errors?.Cut()
	warned_deprecated_configs = FALSE

/datum/controller/configuration/Destroy()
	if(config == src)
		full_wipe()
		config = null
		return ..()
	// The error list is static, shared with the global config, so another instance leaves it alone
	QDEL_LIST_ASSOC_VAL(entries)
	entries = null
	entries_by_type = null
	return ..()

/datum/controller/configuration/proc/log_config_error(error_message)
	configuration_errors += error_message
	log_config(error_message)

/datum/controller/configuration/proc/process_config_errors()
	if(!CONFIG_GET(flag/config_errors_runtime))
		return
	for(var/error_message in configuration_errors)
		stack_trace(error_message)

/datum/controller/configuration/proc/InitEntries()
	var/list/_entries = list()
	entries = _entries
	var/list/_entries_by_type = list()
	entries_by_type = _entries_by_type

	for(var/datum/config_entry/entry_type as anything in valid_subtypesof(/datum/config_entry))
		var/datum/config_entry/entry = new entry_type
		var/entry_name = entry.name
		var/datum/config_entry/existing_entry = _entries[entry_name]
		if(existing_entry)
			log_config_error("Error: [existing_entry.type] has the same name as [entry.type]: [entry_name]! Not initializing [entry.type]!")
			qdel(entry)
			continue
		_entries[entry_name] = entry
		_entries_by_type[entry_type] = entry

/// Forgets `CE` if it is this controller's entry for its name and type. An entry of another controller, or a duplicate, leaves the entry stored under the same name alone.
/datum/controller/configuration/proc/RemoveEntry(datum/config_entry/CE)
	if(entries?[CE.name] == CE)
		entries -= CE.name
	if(entries_by_type?[CE.type] == CE)
		entries_by_type -= CE.type

/// Returns how to name an unknown key in the config log: the key itself, or only the name of the hidden entry it starts with, since the rest may be that entry's value typed with no space before it.
/datum/controller/configuration/proc/loggable_unknown_key(key)
	for(var/name, entry_value in entries)
		var/datum/config_entry/candidate = entry_value
		if((candidate.protection & CONFIG_ENTRY_HIDDEN) && length(key) > length(name) && findtext(key, name) == 1)
			return "[name]*hidden*"
	return key

/datum/controller/configuration/proc/LoadEntries(filename, list/stack = list())
	if(IsAdminAdvancedProcCall())
		return

	var/filename_to_test = world.system_type == MS_WINDOWS ? lowertext(filename) : filename
	if(filename_to_test in stack)
		log_config_error("Warning: Config recursion detected ([english_list(stack)]), breaking!")
		return
	stack = stack + filename_to_test

	log_config("Loading config file [filename]...")
	var/list/lines = world.file2list("[directory]/[filename]")
	var/list/_entries = entries
	for(var/L in lines)
		L = trim(L)
		if(!L)
			continue

		var/firstchar = L[1]
		if(firstchar == "#")
			continue

		var/lockthis = firstchar == "@"
		if(lockthis)
			L = copytext(L, length(firstchar) + 1)

		var/pos = findtext(L, " ")
		var/entry = null
		var/value = null

		if(pos)
			entry = lowertext(copytext(L, 1, pos))
			value = copytext(L, pos + length(L[pos]))
		else
			entry = lowertext(L)

		if(!entry)
			continue

		if(entry == "$include")
			value = trim(value)
			if(!value)
				log_config_error("Warning: Invalid $include directive: [value]")
				continue
			var/include_file = resolve_include_path(value, filename)
			if(!include_file)
				log_config_error("Warning: $include of [value] in [filename] leaves the config directory, skipping!")
			else if(!fexists("[directory]/[include_file]"))
				log_config_error("Warning: [include_file], included from [filename], does not exist!")
			else
				LoadEntries(include_file, stack)
				++.
			continue

		// Reset directive, used for setting a config value back to defaults. Useful for string list config types
		if(entry == "$reset")
			value = trim(value)
			var/datum/config_entry/resetee = _entries[lowertext(value)]
			if(!value || !resetee)
				log_config_error("Warning: invalid $reset directive: [value]")
				continue
			if(resetee.restart_to_unset && resetee.modified)
				reset_with_side_effects?[resetee.name] = filename
			resetee.set_default()
			log_config("Reset configured value for [value] to original defaults")
			continue

		var/datum/config_entry/E = _entries[entry]
		if(!E)
			log_config_error("Unknown setting in configuration: '[loggable_unknown_key(entry)]'")
			continue

		if(lockthis)
			E.protection |= CONFIG_ENTRY_LOCKED

		if(E.deprecated_by)
			var/datum/config_entry/new_ver = entries_by_type[E.deprecated_by]
			var/new_value = E.DeprecationUpdate(value)
			var/good_update = istext(new_value)
			log_config("Entry [entry] is deprecated and will be removed soon. Migrate to [new_ver.name]![good_update ? " Suggested new value is: [E.loggable(new_ver.loggable(new_value))]" : ""]")
			if(!warned_deprecated_configs)
				DelayedMessageAdmins("This server is using deprecated configuration settings. Please check the logs and update accordingly.")
				warned_deprecated_configs = TRUE
			if(good_update)
				value = new_value
				E = new_ver
			else
				warning("[new_ver.type] is deprecated but gave no proper return for DeprecationUpdate()")

		var/validated = E.ValidateAndSet(value)
		if(!validated)
			var/log_message = "Failed to validate setting \"[E.loggable(value)]\" for [entry]"
			log_config(log_message)
			stack_trace(log_message)
		else
			if(E.modified && !E.dupes_allowed && E.resident_file == filename)
				log_config_error("Duplicate setting for [entry] ([E.loggable(value)], [E.resident_file]) detected! Using latest.")

		E.resident_file = filename

		if(validated)
			E.modified = TRUE

	++.

/datum/controller/configuration/can_vv_get(var_name)
	return (var_name != NAMEOF(src, entries_by_type) || !hiding_entries_by_type) && ..()

/datum/controller/configuration/vv_edit_var(var_name, var_value)
	var/list/banned_edits = list(NAMEOF(src, entries_by_type), NAMEOF(src, entries), NAMEOF(src, directory), NAMEOF(src, loaded), NAMEOF(src, reload_in_progress), NAMEOF(src, reload_runtimes), NAMEOF(src, reload_kept_values))
	return !(var_name in banned_edits) && ..()

/datum/controller/configuration/CanProcCall(procname)
	return FALSE

/datum/controller/configuration/stat_entry(msg)
	msg = "Edit"
	return ..()

/**
 * Returns `text` with the value of each entry in `entry_types`, and each text item of a list entry, replaced by `[KEY]`.
 * Matching ignores case: rust-g lowercases the scheme and host of a URL it quotes in an error. Longer values are
 * replaced first, so a value that contains another one is not left partly visible, and an inserted `[KEY]` is never
 * searched again, so a value that occurs in a key name doesn't show up as a mangled key.
 * Callers pass only entries whose values the text can carry: masking any other value would tell whoever can put text in
 * and read the result whether a guess is that value. For the same reason an admin proc call gets a constant.
 */
/datum/controller/configuration/proc/redact_secrets(text, list/entry_types)
	if(!text)
		return text
	if(IsAdminAdvancedProcCall())
		log_admin_private("[key_name(usr)] attempted to mask secret config values through a proc call")
		return "\[REDACTED\]"
	var/list/value_lengths = list()
	var/list/value_keys = list()
	for(var/entry_type in entry_types)
		var/datum/config_entry/entry = entries_by_type[entry_type]
		var/value = entry?.config_entry_value
		var/list/values = islist(value) ? value : list(value)
		for(var/item in values)
			if(!istext(item) || !length(item))
				continue
			value_lengths[item] = length(item)
			value_keys[item] = uppertext(entry.name)
	if(!length(value_lengths))
		return text
	sortTim(value_lengths, GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	// Text pieces still to search, and masked pieces as list(KEY), which later values skip.
	var/list/parts = list(text)
	for(var/secret in value_lengths)
		var/secret_length = length(secret)
		var/list/next_parts = list()
		for(var/part in parts)
			if(!istext(part))
				next_parts += list(part)
				continue
			var/piece_start = 1
			var/found = findtext(part, secret)
			while(found)
				if(found > piece_start)
					next_parts += copytext(part, piece_start, found)
				next_parts += list(list(value_keys[secret]))
				piece_start = found + secret_length
				found = findtext(part, secret, piece_start)
			if(piece_start <= length(part))
				next_parts += copytext(part, piece_start)
		parts = next_parts
	var/list/masked = list()
	for(var/part in parts)
		if(istext(part))
			masked += part
		else
			var/list/key = part
			masked += "\[[key[1]]\]"
	return jointext(masked, "")

/datum/controller/configuration/proc/Get(entry_type)
	var/datum/config_entry/E = entry_type
	var/entry_is_abstract = initial(E.abstract_type) == entry_type
	if(entry_is_abstract)
		CRASH("Tried to retrieve an abstract config_entry: [entry_type]")
	E = entries_by_type[entry_type]
	if(!E)
		CRASH("Missing config entry for [entry_type]!")
	if((E.protection & CONFIG_ENTRY_HIDDEN) && IsAdminAdvancedProcCall())
		log_admin_private("Config access of [entry_type] attempted by [key_name(usr)]")
		return
	return E.config_entry_value

/datum/controller/configuration/proc/Set(entry_type, new_val)
	var/datum/config_entry/E = entry_type
	var/entry_is_abstract = initial(E.abstract_type) == entry_type
	if(entry_is_abstract)
		CRASH("Tried to set an abstract config_entry: [entry_type]")
	E = entries_by_type[entry_type]
	if(!E)
		CRASH("Missing config entry for [entry_type]!")
	if((E.protection & CONFIG_ENTRY_LOCKED) && IsAdminAdvancedProcCall() && GLOB.LastAdminCalledProc == "Set" && GLOB.LastAdminCalledTargetUID == "[UID()]")
		log_admin_private("Config rewrite of [entry_type] to [E.loggable(new_val)] attempted by [key_name(usr)]")
		return
	return E.ValidateAndSet("[new_val]")

/datum/controller/configuration/proc/pick_mode(mode_name)
	for(var/datum/game_mode/mode_type as anything in gamemode_cache)
		if(initial(mode_type.config_tag) && initial(mode_type.config_tag) == mode_name)
			return new mode_type()
	return new /datum/game_mode/extended()

/datum/controller/configuration/proc/get_runnable_modes()
	var/list/datum/game_mode/runnable_modes = new
	for(var/datum/game_mode/mode_type as anything in subtypesof(/datum/game_mode))
		var/datum/game_mode/mode = new mode_type()
		if(!(mode.config_tag in modes))
			qdel(mode)
			continue
		if(probabilities[mode.config_tag] <= 0)
			qdel(mode)
			continue
		if(mode.can_start())
			runnable_modes[mode] = probabilities[mode.config_tag]
	return runnable_modes

/datum/controller/configuration/proc/load_twitch_censor_list()
	var/list/twitch_censor_list = list()
	var/censor_path = config_file_path("twitch_censor.txt", directory)
	if(fexists(censor_path))
		var/list/lines = world.file2list(censor_path)
		for(var/L in lines)
			L = trim(L)
			if(!L)
				continue

			var/firstchar = L[1]
			if(firstchar == "#")
				continue
			var/pos = findtext(L, "=")
			var/entry = null
			var/value = null
			if(pos)
				entry = copytext(L, 1, pos)
				value = copytext(L, pos + length(L[pos]))
			else
				continue

			if(!entry)
				continue

			twitch_censor_list[entry] = value

		GLOB.twitch_censor_list = twitch_censor_list
		return TRUE

	GLOB.twitch_censor_list = null
	log_config("[censor_path] does not exist, twitch censoring disabled")
	return FALSE

//Message admins when you can.
/datum/controller/configuration/proc/DelayedMessageAdmins(text)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(message_admins), text), 0)

/// Returns TRUE if `mode` can be the round's master mode: a loaded mode's config tag, `secret` or `random`.
/datum/controller/configuration/proc/is_master_mode(mode)
	return mode == "secret" || mode == "random" || (mode in modes)

/datum/controller/configuration/proc/LoadModes()
	gamemode_cache = typecacheof(/datum/game_mode, TRUE)
	modes = list()
	mode_names = list()
	votable_modes = list()
	mode_required_players = list()
	probabilities = list()
	var/list/probabilities_conf = CONFIG_GET(keyed_list/probability)
	var/list/minplayers_conf = CONFIG_GET(keyed_list/minplayers)
	for(var/datum/game_mode/mode_type as anything in gamemode_cache)
		var/config_tag = initial(mode_type.config_tag)
		if(!config_tag)
			continue
		if(config_tag in modes) // ensure each mode is added only once
			continue

		modes += config_tag
		mode_names[config_tag] = initial(mode_type.name)
		probabilities[config_tag] = initial(mode_type.probability)
		mode_required_players[config_tag] = initial(mode_type.required_players)
		if(initial(mode_type.votable))
			votable_modes += config_tag

		if(config_tag in minplayers_conf)
			mode_required_players[config_tag] = minplayers_conf[config_tag]
		if(config_tag in probabilities_conf)
			probabilities[config_tag] = probabilities_conf[config_tag]

	votable_modes += "secret"

#undef CONFIG_ROOT_FILE
