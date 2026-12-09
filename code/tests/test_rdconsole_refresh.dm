// rdconsole.dm undefines its menu defines at the end of the file.
#define RDCONSOLE_TEST_MENU_DISK 2
#define RDCONSOLE_TEST_SUBMENU_DISK_COPY 1

/// A research holder that counts its `RefreshResearch()` calls.
/datum/research/refresh_counter
	/// How many times `RefreshResearch()` ran.
	var/refresh_calls = 0

/datum/research/refresh_counter/RefreshResearch()
	refresh_calls++
	return ..()

/// `ui_data()` runs on every UI update, so it must not rebuild the research tree.
/datum/unit_test/rdconsole_refresh
	/// `SSblackbox.research_levels` before the test: `UpdateTech()` records every level it raises there
	var/list/old_research_levels

/datum/unit_test/rdconsole_refresh/New()
	. = ..()
	old_research_levels = SSblackbox.research_levels.Copy()

/datum/unit_test/rdconsole_refresh/Destroy()
	SSblackbox.research_levels = old_research_levels
	return ..()

/datum/unit_test/rdconsole_refresh/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/datum/research/refresh_counter/counter = use_counter(console)
	console.ui_data(null)
	ui_lists_design(console, null)
	TEST_ASSERT_EQUAL(counter.refresh_calls, 0, "ui_data() refreshed the research")

/// Gives the console a research holder that counts its refreshes, starting at 0, and returns it.
/datum/unit_test/rdconsole_refresh/proc/use_counter(obj/machinery/computer/rdconsole/console)
	qdel(console.files)
	var/datum/research/refresh_counter/counter = new(console)
	console.files = counter
	counter.refresh_calls = 0
	return counter

/// Returns a protolathe design `files` doesn't know yet that needs a single tech above its known level.
/datum/unit_test/rdconsole_refresh/proc/find_locked_design(datum/research/files)
	for(var/datum/design/design as anything in files.possible_designs)
		if(!(design.build_type & PROTOLATHE) || (design.id in files.known_designs) || length(design.req_tech) != 1)
			continue
		var/tech_id = design.req_tech[1]
		var/datum/tech/known = files.known_tech[tech_id]
		if(known && design.req_tech[tech_id] > known.level)
			return design

/// Returns how `files` differs from what `RefreshResearch()` makes of it, or null when it doesn't. Refreshes `files`.
/datum/unit_test/rdconsole_refresh/proc/stale_research(datum/research/files)
	var/designs_before = length(files.known_designs)
	var/list/levels_before = list()
	for(var/tech_id, tech in files.known_tech)
		var/datum/tech/known = tech
		levels_before[tech_id] = known.level
	files.RefreshResearch()
	if(length(files.known_designs) != designs_before)
		return "[length(files.known_designs) - designs_before] designs appear only after a refresh"
	if(length(files.known_tech) != length(levels_before))
		return "[length(files.known_tech) - length(levels_before)] techs appear only after a refresh"
	for(var/tech_id, tech in files.known_tech)
		var/datum/tech/known = tech
		if(levels_before[tech_id] != known.level)
			return "tech [tech_id] goes from level [levels_before[tech_id]] to [known.level] on a refresh"

/// Returns TRUE when the console's design copy screen in `ui_data()` lists the design with `design_id`.
/datum/unit_test/rdconsole_refresh/proc/ui_lists_design(obj/machinery/computer/rdconsole/console, design_id)
	var/obj/item/disk/tech_disk/held_tech_disk = console.t_disk
	console.t_disk = null
	if(!console.d_disk)
		console.d_disk = allocate(/obj/item/disk/design_disk)
	console.menu = RDCONSOLE_TEST_MENU_DISK
	console.submenu = RDCONSOLE_TEST_SUBMENU_DISK_COPY
	var/list/data = console.ui_data(null)
	console.t_disk = held_tech_disk
	for(var/list/item as anything in data["to_copy"])
		if(item["id"] == design_id)
			return TRUE
	return FALSE

/// Checks that `design` is known, listed by `ui_data()`, and that no refresh is left for `ui_data()` to do.
/datum/unit_test/rdconsole_refresh/proc/assert_unlocked(obj/machinery/computer/rdconsole/console, datum/design/design)
	TEST_ASSERT(design.id in console.files.known_designs, "[design.id] is still unknown after its tech rose")
	var/stale = stale_research(console.files)
	TEST_ASSERT_NULL(stale, stale)
	TEST_ASSERT(ui_lists_design(console, design.id), "ui_data() doesn't list [design.id]")

/// Returns each CentCom server's techs, their levels and its designs: a tech disk load also backs research up there.
/datum/unit_test/rdconsole_refresh/proc/backup_centcom()
	. = list()
	for(var/obj/machinery/r_n_d/server/centcom/server in SSmachines.get_by_type(/obj/machinery/r_n_d/server/centcom))
		var/list/levels = list()
		for(var/tech_id, tech in server.files.known_tech)
			var/datum/tech/known = tech
			levels[tech_id] = known.level
		.[server] = list(server.files.known_tech.Copy(), levels, server.files.known_designs.Copy())

/// Puts back what `backup_centcom()` saved.
/datum/unit_test/rdconsole_refresh/proc/restore_centcom(list/backup)
	for(var/obj/machinery/r_n_d/server/centcom/server as anything in backup)
		var/list/state = backup[server]
		server.files.known_tech = state[1]
		var/list/levels = state[2]
		for(var/tech_id, level in levels)
			var/datum/tech/known = server.files.known_tech[tech_id]
			known.level = level
		server.files.known_designs = state[3]

/datum/unit_test/rdconsole_refresh/destructive_analyzer

/datum/unit_test/rdconsole_refresh/destructive_analyzer/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/obj/machinery/r_n_d/destructive_analyzer/analyzer = allocate(/obj/machinery/r_n_d/destructive_analyzer)
	console.linked_destroy = analyzer
	analyzer.linked_console = console
	var/datum/research/refresh_counter/counter = use_counter(console)
	var/datum/design/design = find_locked_design(console.files)
	TEST_ASSERT_NOTNULL(design, "no locked protolathe design needs a single tech")
	var/tech_id = design.req_tech[1]
	var/datum/tech/known = console.files.known_tech[tech_id]
	var/old_level = known.level
	var/obj/item/sample = allocate(/obj/item/screwdriver)
	sample.forceMove(analyzer)
	analyzer.loaded_item = sample
	var/list/temp_tech = list()
	temp_tech[tech_id] = old_level - 1
	console.finish_destroyer(temp_tech, null)
	TEST_ASSERT_EQUAL(known.level, old_level, "a sample below the known level raised the tech")
	TEST_ASSERT_EQUAL(counter.refresh_calls, 0, "the destructive analyzer refreshed the research without raising a tech")
	sample = allocate(/obj/item/screwdriver)
	sample.forceMove(analyzer)
	analyzer.loaded_item = sample
	temp_tech[tech_id] = design.req_tech[tech_id]
	TEST_ASSERT(console.finish_destroyer(temp_tech, null), "the destructive analyzer raised no tech")
	assert_unlocked(console, design)

/datum/unit_test/rdconsole_refresh/tech_disk

/datum/unit_test/rdconsole_refresh/tech_disk/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/datum/design/design = find_locked_design(console.files)
	TEST_ASSERT_NOTNULL(design, "no locked protolathe design needs a single tech")
	var/tech_id = design.req_tech[1]
	var/datum/tech/known = console.files.known_tech[tech_id]
	var/datum/tech/stored = known.copyTech()
	stored.level = design.req_tech[tech_id]
	var/obj/item/disk/tech_disk/disk = allocate(/obj/item/disk/tech_disk)
	disk.stored = stored
	console.t_disk = disk
	var/list/centcom_backup = backup_centcom()
	console.update_from_disk()
	restore_centcom(centcom_backup)
	assert_unlocked(console, design)

/datum/unit_test/rdconsole_refresh/experimentor

/datum/unit_test/rdconsole_refresh/experimentor/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/obj/machinery/r_n_d/experimentor/experimentor = allocate(/obj/machinery/r_n_d/experimentor)
	var/datum/research/refresh_counter/counter = use_counter(console)
	var/datum/design/design = find_locked_design(console.files)
	TEST_ASSERT_NOTNULL(design, "no locked protolathe design needs a single tech")
	var/tech_id = design.req_tech[1]
	var/datum/tech/known = console.files.known_tech[tech_id]
	var/old_level = known.level
	TEST_ASSERT(old_level >= 1, "[tech_id] starts at level [old_level]; the no-gain step needs a tech at level 1 or more")
	var/obj/item/sample = allocate(/obj/item/screwdriver)
	experimentor.linked_console = console
	experimentor.loaded_item = sample
	// A value of 0 gives no bonus chance, so this sample can't raise the tech.
	sample.origin_tech = "[tech_id]=0"
	var/list/tech_log = experimentor.update_tech()
	TEST_ASSERT(!length(tech_log) && known.level == old_level, "a sample of value 0 raised the tech")
	TEST_ASSERT_EQUAL(counter.refresh_calls, 0, "the experimentor refreshed the research without raising a tech")
	sample.origin_tech = "[tech_id]=[design.req_tech[tech_id]]"
	tech_log = experimentor.update_tech()
	experimentor.loaded_item = null
	experimentor.linked_console = null
	TEST_ASSERT(length(tech_log), "the experimentor raised no tech")
	assert_unlocked(console, design)

/// The download half of a console sync: the server's `push_data()` into the console.
/datum/unit_test/rdconsole_refresh/server_push

/datum/unit_test/rdconsole_refresh/server_push/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/datum/design/design = find_locked_design(console.files)
	TEST_ASSERT_NOTNULL(design, "no locked protolathe design needs a single tech")
	var/tech_id = design.req_tech[1]
	var/datum/research/server_files = allocate(/datum/research)
	var/datum/tech/server_tech = server_files.known_tech[tech_id]
	server_tech.level = design.req_tech[tech_id]
	server_files.push_data(console.files)
	assert_unlocked(console, design)

/datum/unit_test/rdconsole_refresh/reset_and_maximize

/datum/unit_test/rdconsole_refresh/reset_and_maximize/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	console.reset_research()
	var/stale = stale_research(console.files)
	TEST_ASSERT_NULL(stale, "after a reset: [stale]")
	console.Maximize()
	stale = stale_research(console.files)
	TEST_ASSERT_NULL(stale, "after Maximize(): [stale]")

/// The ninja's R&D sabotage wipes a console's research in place, without a new holder.
/datum/unit_test/rdconsole_refresh/wipe

/datum/unit_test/rdconsole_refresh/wipe/Run()
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/datum/design/design = find_locked_design(console.files)
	TEST_ASSERT_NOTNULL(design, "no locked protolathe design needs a single tech")
	var/tech_id = design.req_tech[1]
	console.files.UpdateTech(tech_id, design.req_tech[tech_id])
	console.files.RefreshResearch()
	TEST_ASSERT(design.id in console.files.known_designs, "[design.id] is unknown after its tech rose")
	var/designs_at_start = length(console.files.known_designs)
	console.wipe_research()
	for(var/known_id, tech in console.files.known_tech)
		var/datum/tech/known = tech
		TEST_ASSERT_EQUAL(known.level, 1, "tech [known_id] is not at level 1 after a wipe")
	TEST_ASSERT(!(design.id in console.files.known_designs), "[design.id] is still known after a wipe")
	TEST_ASSERT(length(console.files.known_designs) && length(console.files.known_designs) < designs_at_start, "a wipe left [length(console.files.known_designs)] of [designs_at_start] designs")
	var/stale = stale_research(console.files)
	TEST_ASSERT_NULL(stale, "after a wipe: [stale]")

#undef RDCONSOLE_TEST_MENU_DISK
#undef RDCONSOLE_TEST_SUBMENU_DISK_COPY
