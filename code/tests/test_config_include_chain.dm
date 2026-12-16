#define CONFIG_CHAIN_TEST_DIR "data/unit_test_config_chain/"

/**
 * A config folder written for one test and loaded by its own configuration controller, never the global `config`.
 */
/datum/config_chain_fixture
	/// Folder holding this fixture, with a trailing slash. The config directory is its `conf` subfolder.
	var/root
	/// The configuration controller that loads the fixture
	var/datum/controller/configuration/loader
	/// Length of the static config error list before the fixture loaded, trimmed back to it on deletion
	var/error_baseline = 0

/datum/config_chain_fixture/New(name)
	root = "[CONFIG_CHAIN_TEST_DIR][name]/"
	fdel(root)

/datum/config_chain_fixture/Destroy()
	fdel(CONFIG_CHAIN_TEST_DIR)
	if(loader)
		var/list/errors = loader.configuration_errors
		if(length(errors) > error_baseline)
			errors.Cut(error_baseline + 1)
		QDEL_NULL(loader)
	return ..()

/// Writes each file of `files`, an assoc list of path relative to `root` to its list of lines. Returns TRUE if every file exists afterwards.
/datum/config_chain_fixture/proc/write(list/files)
	for(var/path in files)
		var/list/lines = files[path]
		rustlib_file_write(jointext(lines, "\n"), "[root][path]")
		if(!fexists("[root][path]"))
			return FALSE
	return TRUE

/// Writes a chain rooted in `conf/config.txt`: an include, a nested include with `..`, a loop, a missing file, paths out of the folder, an `$include` without a path and `overrides.txt` included last. `emojis.txt` sits in the folder but nothing includes it. Returns TRUE if every file was written.
/datum/config_chain_fixture/proc/write_chain()
	return write(list(
		"conf/config.txt" = list(
			"# Root of the chain",
			"$include game_options.txt",
			"$include ./sub/nested.txt",
			"$include missing.txt",
			"$include ../escape.txt",
			"$include /escape.txt",
			"$include C:/escape.txt",
			"$include",
			"$include overrides.txt",
		),
		"conf/game_options.txt" = list("WIKIURL game_options"),
		"conf/sub/nested.txt" = list("$include ../shared.txt", "$include deeper/deep.txt"),
		"conf/shared.txt" = list("FORUMURL first", "FORUMURL shared"),
		"conf/sub/deeper/deep.txt" = list("RULESURL deep", "$include ../../config.txt", "DONATIONSURL after_loop"),
		"conf/emojis.txt" = list("DISCORDURL emojis"),
		"conf/overrides.txt" = list("WIKIURL overrides"),
		"escape.txt" = list("GITHUBURL escaped"),
	))

/// Loads `conf/config.txt` and its chain with a new controller, without Load()'s side effects (game modes, whitelists, `Master.OnConfigLoad()`).
/datum/config_chain_fixture/proc/load()
	loader = new
	loader.configuration_errors ||= list()
	error_baseline = length(loader.configuration_errors)
	loader.directory = "[root]conf"
	loader.InitEntries()
	loader.load_config_files()

/// Returns the loaded entry of `entry_type`
/datum/config_chain_fixture/proc/entry(entry_type)
	return loader.entries_by_type[entry_type]

/// Returns TRUE if a config error logged by this load contains every text in `parts`
/datum/config_chain_fixture/proc/has_error(list/parts)
	var/list/errors = loader.configuration_errors
	for(var/i in error_baseline + 1 to length(errors))
		var/found = TRUE
		for(var/part in parts)
			if(!findtext(errors[i], part))
				found = FALSE
				break
		if(found)
			return TRUE
	return FALSE

/// Base for the tests that load a fixture folder; not a test itself.
/datum/unit_test/config_include_chain
	abstract_type = /datum/unit_test/config_include_chain
	/// The fixture this test writes and loads
	var/datum/config_chain_fixture/fixture

/datum/unit_test/config_include_chain/Destroy()
	QDEL_NULL(fixture)
	return ..()

/// Includes resolve against the including file's folder, `..` included, and `resident_file` holds the path relative to the config folder.
/datum/unit_test/config_include_chain/relative

/datum/unit_test/config_include_chain/relative/Run()
	fixture = new("relative")
	TEST_ASSERT(fixture.write_chain(), "Could not write the fixture under [fixture.root]")
	fixture.load()

	var/datum/config_entry/forum = fixture.entry(/datum/config_entry/string/forumurl)
	TEST_ASSERT_EQUAL(forum.config_entry_value, "shared", "../shared.txt, included from sub/nested.txt, was not loaded")
	TEST_ASSERT_EQUAL(forum.resident_file, "shared.txt", "resident_file of a key reached through .. is not relative to the config folder")
	TEST_ASSERT(fixture.has_error(list("Duplicate setting for forumurl", "shared.txt")), "A key set twice in one included file was not reported as a duplicate")
	var/datum/config_entry/rules = fixture.entry(/datum/config_entry/string/rulesurl)
	TEST_ASSERT_EQUAL(rules.config_entry_value, "deep", "deeper/deep.txt, included from sub/nested.txt, was not loaded")
	TEST_ASSERT_EQUAL(rules.resident_file, "sub/deeper/deep.txt", "resident_file of a nested include is not relative to the config folder")
	var/datum/config_entry/discord = fixture.entry(/datum/config_entry/string/discordurl)
	TEST_ASSERT(!discord.modified, "emojis.txt was loaded although nothing includes it")

/// An include loop is reported and broken, and the file that closed it goes on loading.
/datum/unit_test/config_include_chain/loop

/datum/unit_test/config_include_chain/loop/Run()
	fixture = new("loop")
	TEST_ASSERT(fixture.write_chain(), "Could not write the fixture under [fixture.root]")
	fixture.load()

	TEST_ASSERT(fixture.has_error(list("Config recursion detected", "sub/deeper/deep.txt")), "The include of ../../config.txt from sub/deeper/deep.txt was not reported as a loop")
	var/datum/config_entry/donations = fixture.entry(/datum/config_entry/string/donationsurl)
	TEST_ASSERT_EQUAL(donations.config_entry_value, "after_loop", "The rest of sub/deeper/deep.txt was not loaded after the loop was broken")

/// A missing include target is reported with its includer.
/datum/unit_test/config_include_chain/missing

/datum/unit_test/config_include_chain/missing/Run()
	fixture = new("missing")
	TEST_ASSERT(fixture.write_chain(), "Could not write the fixture under [fixture.root]")
	var/list/missing_lines = world.file2list("[fixture.root]conf/missing.txt")
	TEST_ASSERT_EQUAL(length(missing_lines), 0, "world.file2list() of a missing file returned [json_encode(missing_lines)]")
	fixture.load()

	TEST_ASSERT(fixture.has_error(list("missing.txt", "included from config.txt", "does not exist")), "The include of missing.txt from config.txt was not reported")

/// An include that leaves the config folder is refused and reported.
/datum/unit_test/config_include_chain/escape

/datum/unit_test/config_include_chain/escape/Run()
	fixture = new("escape")
	TEST_ASSERT(fixture.write_chain(), "Could not write the fixture under [fixture.root]")
	fixture.load()

	var/datum/config_entry/github = fixture.entry(/datum/config_entry/string/githuburl)
	TEST_ASSERT(!github.modified, "../escape.txt, outside the config folder, was loaded")
	TEST_ASSERT(fixture.has_error(list("../escape.txt", "config.txt", "leaves the config directory")), "The include of ../escape.txt from config.txt was not reported")
	TEST_ASSERT(fixture.has_error(list("of /escape.txt in config.txt", "leaves the config directory")), "The absolute include of /escape.txt from config.txt was not reported")
	TEST_ASSERT(fixture.has_error(list("of C:/escape.txt in config.txt", "leaves the config directory")), "The include of C:/escape.txt, a path with a drive, from config.txt was not reported")
	TEST_ASSERT(fixture.has_error(list("Invalid $include directive")), "An $include line without a path was not reported")

/// overrides.txt, included last, wins over a key from an earlier included file, without counting as a duplicate.
/datum/unit_test/config_include_chain/overrides

/datum/unit_test/config_include_chain/overrides/Run()
	fixture = new("overrides")
	TEST_ASSERT(fixture.write_chain(), "Could not write the fixture under [fixture.root]")
	fixture.load()

	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT_EQUAL(wiki.config_entry_value, "overrides", "overrides.txt did not win over game_options.txt")
	TEST_ASSERT_EQUAL(wiki.resident_file, "overrides.txt", "resident_file of an overridden key does not name overrides.txt")
	TEST_ASSERT(!fixture.has_error(list("Duplicate setting for wikiurl")), "A key set once in game_options.txt and once in overrides.txt was reported as a duplicate")

/// A key set in the root after an include wins over the included file, and directives take a path or key after more than one space.
/datum/unit_test/config_include_chain/order

/datum/unit_test/config_include_chain/order/Run()
	fixture = new("order")
	TEST_ASSERT(fixture.write(list(
		"conf/config.txt" = list("$include  game_options.txt", "BANAPPEALS root"),
		"conf/game_options.txt" = list("BANAPPEALS game_options", "FORUMURL game_options", "WIKIURL game_options", "$reset  wikiurl"),
	)), "Could not write the fixture under [fixture.root]")
	fixture.load()

	var/datum/config_entry/appeals = fixture.entry(/datum/config_entry/string/banappeals)
	TEST_ASSERT_EQUAL(appeals.config_entry_value, "root", "A key set in config.txt after its include of game_options.txt did not win")
	TEST_ASSERT_EQUAL(appeals.resident_file, "config.txt", "resident_file of a key set last in config.txt does not name config.txt")
	var/datum/config_entry/forum = fixture.entry(/datum/config_entry/string/forumurl)
	TEST_ASSERT_EQUAL(forum.config_entry_value, "game_options", "game_options.txt, included with two spaces before its path, was not loaded")
	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT(!wiki.modified, "A $reset with two spaces before its key did not reset wikiurl")
	TEST_ASSERT(!fixture.has_error(list("invalid $reset directive")), "A $reset with two spaces before its key was reported as invalid")

/// A $reset that leaves a setting with a lasting effect unset is reported; one followed by a new value, one of a setting never set and one of a setting that undoes cleanly are not.
/datum/unit_test/config_include_chain/reset_restart_only
	/// The respawn delay from before the test, which RESPAWN_DELAY sets as it loads
	var/saved_respawn_delay
	/// Whether guests could join before the test, which GUEST_BAN sets as it loads
	var/saved_guests_allowed

/datum/unit_test/config_include_chain/reset_restart_only/New()
	. = ..()
	saved_respawn_delay = GLOB.respawn_delay
	saved_guests_allowed = GLOB.guests_allowed

/datum/unit_test/config_include_chain/reset_restart_only/Destroy()
	GLOB.respawn_delay = saved_respawn_delay
	GLOB.guests_allowed = saved_guests_allowed
	return ..()

/datum/unit_test/config_include_chain/reset_restart_only/Run()
	fixture = new("reset_restart_only")
	TEST_ASSERT(fixture.write(list("conf/config.txt" = list(
		"GUEST_BAN",
		"$reset guest_ban",
		"RESPAWN_DELAY 30",
		"$reset respawn_delay",
		"RESPAWN_DELAY 40",
		"$reset disable_respawn",
		"WIKIURL wiki",
		"$reset wikiurl",
	))), "Could not write the fixture under [fixture.root]")
	fixture.load()

	TEST_ASSERT(fixture.has_error(list("$reset of guest_ban in config.txt", "until a restart")), "A $reset that left guest_ban unset after setting it was not reported")
	TEST_ASSERT(!fixture.has_error(list("$reset of respawn_delay")), "A $reset of respawn_delay followed by a new value was reported")
	TEST_ASSERT(!fixture.has_error(list("$reset of disable_respawn")), "A $reset of disable_respawn, which nothing set, was reported")
	TEST_ASSERT(!fixture.has_error(list("$reset of wikiurl")), "A $reset of wikiurl, which undoes cleanly, was reported")

/// Without config.txt nothing loads, not even the other files in the folder, and the missing entry point is reported.
/datum/unit_test/config_include_chain/no_root

/datum/unit_test/config_include_chain/no_root/Run()
	fixture = new("no_root")
	TEST_ASSERT(fixture.write(list("conf/game_options.txt" = list("WIKIURL game_options"))), "Could not write the fixture under [fixture.root]")
	fixture.load()

	var/datum/config_entry/wiki = fixture.entry(/datum/config_entry/string/wikiurl)
	TEST_ASSERT(!wiki.modified, "game_options.txt was loaded without config.txt")
	TEST_ASSERT(fixture.has_error(list("config.txt", "does not exist")), "The missing config.txt was not reported")

/// Every entry file with settings in the config folder this run booted from was reached through the config.txt chain.
/datum/unit_test/config_entry_files_loaded

/datum/unit_test/config_entry_files_loaded/Run()
	var/list/entry_files = list("game_options.txt", "dbconfig.txt", "emojis.txt", "resources.txt", "music.txt", "donations.txt", "events.txt", "game_modes.txt", "logs.txt", "maps.txt", "votes.txt")
	var/list/loaded_files = list()
	for(var/entry_name in config.entries)
		var/datum/config_entry/entry = config.entries[entry_name]
		loaded_files[entry.resident_file] = TRUE
	for(var/entry_file in entry_files)
		if(!has_active_setting("[config.directory]/[entry_file]"))
			continue
		TEST_ASSERT(loaded_files[entry_file], "[config.directory]/[entry_file] has settings, but none was loaded from it: is it missing from the $include lines of config.txt?")

/// Returns TRUE if `path` exists and has a line that sets a key, the only lines that show whether the file loaded.
/datum/unit_test/config_entry_files_loaded/proc/has_active_setting(path)
	if(!fexists(path))
		return FALSE
	for(var/line in world.file2list(path))
		line = trim(line)
		var/first = copytext(line, 1, 2)
		if(first && first != "#" && first != "$")
			return TRUE
	return FALSE

#undef CONFIG_CHAIN_TEST_DIR

/// Deleting a configuration controller other than the global `config` deletes that controller's entries and leaves the global config, its entries and the shared error list alone.
/datum/unit_test/config_destroy_keeps_global

/datum/unit_test/config_destroy_keeps_global/Run()
	var/datum/controller/configuration/global_config = config
	var/datum/config_entry/global_wiki = config.entries_by_type[/datum/config_entry/string/wikiurl]
	var/datum/controller/configuration/other = new
	other.configuration_errors ||= list()
	other.InitEntries()
	var/datum/config_entry/other_wiki = other.entries_by_type[/datum/config_entry/string/wikiurl]
	var/has_own_entry = other_wiki && other_wiki != global_wiki
	// The list is empty after a clean load, so a sentinel shows whether Destroy() emptied it
	var/list/errors = config.configuration_errors
	var/sentinel = "config_destroy_keeps_global sentinel"
	errors += sentinel
	var/error_count = length(errors)

	qdel(other)
	var/errors_kept = config.configuration_errors == errors && length(errors) == error_count && errors[error_count] == sentinel
	errors -= sentinel
	TEST_ASSERT(has_own_entry, "The second controller did not create its own wikiurl entry")
	TEST_ASSERT(config == global_config, "Deleting another configuration controller changed the global config")
	TEST_ASSERT(config.entries_by_type[/datum/config_entry/string/wikiurl] == global_wiki, "Deleting another configuration controller removed the global wikiurl entry by type")
	TEST_ASSERT(config.entries["wikiurl"] == global_wiki, "Deleting another configuration controller removed the global wikiurl entry by name")
	TEST_ASSERT(!QDELETED(global_wiki), "Deleting another configuration controller deleted a global entry")
	TEST_ASSERT(errors_kept, "Deleting another configuration controller changed the shared config error list")
	TEST_ASSERT(QDELETED(other_wiki), "Deleting a configuration controller left its entries undeleted")
	TEST_ASSERT(isnull(other.entries_by_type), "Deleting a configuration controller kept its entries_by_type list")
