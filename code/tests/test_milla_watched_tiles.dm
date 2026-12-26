// Idle vents and scrubbers skip reading their tile's air when MILLA's watched-tile summary shows they would do nothing.
// These tests guard watched_tile_value(), the vent and scrubber skips, update_filter_gas_bits() and the slot bookkeeping,
// and check the summary against a real MILLA tile.

/// Must match VENT_MIN_PRESSURE_DELTA - VENT_WATCHED_PRESSURE_MARGIN in vent_pump.dm, which undefines both.
#define TEST_VENT_SKIP_LIMIT (0.5 - 0.05)
/// Must match VENT_WATCHED_PRESSURE_MARGIN in vent_pump.dm.
#define TEST_VENT_PRESSURE_MARGIN 0.05
/// Must match WATCHED_GAS_PRESENT_MOLES in rust/src/milla/constants.rs.
#define TEST_WATCHED_GAS_PRESENT_MOLES 0.0004
/// A pressure no tile in these tests has, put in every slot of a hand-built list but ours.
#define TEST_OTHER_SLOT_VALUE 12345
/// Must match SCRUBBER_WATCHED_MOLES_LIMIT in vent_scrubber.dm, which undefines it.
#define TEST_SCRUB_MOLES_LIMIT (MINIMUM_MOLE_COUNT * 0.9999)
/// Scrubbed moles that never let a scrubber skip, for hand-built lists that test something else.
#define TEST_MANY_SCRUB_MOLES 1000

/// Each gas's bit in MILLA_WATCHED_GASES, written out from GAS_O2..GAS_HYPER_NOBLIUM in rust/src/milla/constants.rs.
/proc/milla_watched_test_gas_bits()
	return list(
		/datum/gas/oxygen = 0,
		/datum/gas/carbon_dioxide = 1,
		/datum/gas/nitrogen = 2,
		/datum/gas/plasma = 3,
		/datum/gas/nitrous_oxide = 4,
		/datum/gas/agent_b = 5,
		/datum/gas/hydrogen = 6,
		/datum/gas/water_vapor = 7,
		/datum/gas/tritium = 8,
		/datum/gas/bz = 9,
		/datum/gas/pluoxium = 10,
		/datum/gas/miasma = 11,
		/datum/gas/freon = 12,
		/datum/gas/nitrium = 13,
		/datum/gas/healium = 14,
		/datum/gas/proto_nitrate = 15,
		/datum/gas/zauker = 16,
		/datum/gas/halon = 17,
		/datum/gas/helium = 18,
		/datum/gas/antinoblium = 19,
		/datum/gas/hypernoblium = 20,
	)

/// A stand-in for SSair.watched_tiles with our slot at `offset` and another slot after it.
/proc/milla_watched_test_list(offset, pressure, gases, scrub_moles = TEST_MANY_SCRUB_MOLES)
	var/list/watched = new /list(offset + MILLA_WATCHED_TILE_SIZE * 2)
	for(var/i in 1 to length(watched))
		watched[i] = TEST_OTHER_SLOT_VALUE
	watched[offset + MILLA_WATCHED_PRESSURE] = pressure
	watched[offset + MILLA_WATCHED_GASES] = gases
	watched[offset + MILLA_WATCHED_SCRUB_MOLES] = scrub_moles
	return watched

/// update_filter_gas_bits() gives each of the 21 MILLA gases the bit MILLA uses for it, and every bit for a gas MILLA doesn't know.
/datum/unit_test/milla_watched_filter_gas_bits

/datum/unit_test/milla_watched_filter_gas_bits/Run()
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber)
	var/list/gas_bits = milla_watched_test_gas_bits()
	TEST_ASSERT_EQUAL(MILLA_WATCHED_ALL_GASES, 2 ** 21 - 1, "MILLA_WATCHED_ALL_GASES is not the 21 gas bits")
	for(var/gas_path in subtypesof(/datum/gas))
		if(!(gas_path in gas_bits))
			TEST_FAIL("[gas_path] has no bit in the test table, add it from rust/src/milla/constants.rs")

	var/all_bits = 0
	for(var/gas_path in gas_bits)
		scrubber.filter_types = list()
		scrubber.filter_types[gas_path] = TRUE
		var/bits = scrubber.update_filter_gas_bits()
		if(bits != 2 ** gas_bits[gas_path])
			TEST_FAIL("[gas_path] gives bits [bits], MILLA uses [2 ** gas_bits[gas_path]]")
		all_bits |= bits

	scrubber.filter_types = list(/datum/gas/hypernoblium = TRUE)
	TEST_ASSERT_EQUAL(scrubber.update_filter_gas_bits(), 1048576, "hyper-noblium is not the top bit, 1 << 20")

	scrubber.filter_types = list()
	for(var/gas_path in gas_bits)
		scrubber.filter_types[gas_path] = TRUE
	TEST_ASSERT_EQUAL(scrubber.update_filter_gas_bits(), 2 ** 21 - 1, "scrubbing every gas does not give every bit")
	TEST_ASSERT_EQUAL(all_bits, 2 ** 21 - 1, "two gases share a bit")

	scrubber.filter_types = list()
	TEST_ASSERT_EQUAL(scrubber.update_filter_gas_bits(), 0, "scrubbing nothing gives bits")

	// /datum/gas itself has no MILLA index.
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas = TRUE)
	TEST_ASSERT_EQUAL(scrubber.update_filter_gas_bits(), 2 ** 21 - 1, "a gas MILLA doesn't know does not give every bit")

	// filter_gas_bits follows every change to filter_types.
	var/obj/machinery/atmospherics/unary/vent_scrubber/fresh = allocate(/obj/machinery/atmospherics/unary/vent_scrubber)
	var/co2_bit = 2 ** gas_bits[/datum/gas/carbon_dioxide]
	var/plasma_bit = 2 ** gas_bits[/datum/gas/plasma]
	TEST_ASSERT_EQUAL(fresh.filter_gas_bits, co2_bit, "a new scrubber does not have the bit of the carbon dioxide it scrubs")
	// update_params() does nothing on an unpowered or broken vent.
	fresh.stat &= ~(NOPOWER|BROKEN)
	fresh.update_params(list("scrub" = "[/datum/gas/plasma]"))
	TEST_ASSERT_EQUAL(fresh.filter_gas_bits, co2_bit | plasma_bit, "turning plasma on did not add its bit")
	fresh.update_params(list("scrub" = "[/datum/gas/carbon_dioxide]"))
	TEST_ASSERT_EQUAL(fresh.filter_gas_bits, plasma_bit, "turning carbon dioxide off did not drop its bit")
	fresh.update_params(list("scrub_list" = list("[/datum/gas/oxygen]" = TRUE)))
	TEST_ASSERT_EQUAL(fresh.filter_gas_bits, 2 ** gas_bits[/datum/gas/oxygen], "a scrub_list did not set the bits")
	fresh.vv_edit_var(NAMEOF(fresh, filter_types), list(/datum/gas/carbon_dioxide = TRUE))
	TEST_ASSERT_EQUAL(fresh.filter_gas_bits, co2_bit, "editing filter_types in VV did not set the bits")

/// filter_in_scrub_moles is TRUE only for filters of carbon dioxide, nitrous oxide and plasma, each weighted at most 1.
/datum/unit_test/milla_watched_filter_in_scrub_moles

/datum/unit_test/milla_watched_filter_in_scrub_moles/Run()
	var/list/gas_bits = milla_watched_test_gas_bits()
	TEST_ASSERT_EQUAL(MILLA_WATCHED_SCRUB_GAS_BITS, 2 ** gas_bits[/datum/gas/carbon_dioxide] | 2 ** gas_bits[/datum/gas/plasma] | 2 ** gas_bits[/datum/gas/nitrous_oxide], "MILLA_WATCHED_SCRUB_GAS_BITS is not carbon dioxide, plasma and nitrous oxide")
	TEST_ASSERT(!(/obj/machinery/atmospherics/unary/vent_scrubber::filter_in_scrub_moles), "a scrubber skips on the sum before its filter is checked")

	var/obj/machinery/atmospherics/unary/vent_scrubber/mapped = allocate(/obj/machinery/atmospherics/unary/vent_scrubber/on)
	TEST_ASSERT(mapped.filter_in_scrub_moles, "the mapped scrubber's filter is not covered by the sum")
	var/obj/machinery/atmospherics/unary/vent_scrubber/tox = allocate(/obj/machinery/atmospherics/unary/vent_scrubber/on_tox)
	TEST_ASSERT(tox.filter_in_scrub_moles, "the on_tox scrubber's filter is not covered by the sum")

	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber)
	TEST_ASSERT(scrubber.filter_in_scrub_moles, "a carbon dioxide scrubber is not covered by the sum")
	for(var/gas_path in gas_bits)
		scrubber.filter_types = list()
		scrubber.filter_types[gas_path] = TRUE
		scrubber.update_filter_gas_bits()
		var/expected = (gas_path == /datum/gas/carbon_dioxide || gas_path == /datum/gas/plasma || gas_path == /datum/gas/nitrous_oxide)
		if(scrubber.filter_in_scrub_moles != expected)
			TEST_FAIL("filtering only [gas_path] gives filter_in_scrub_moles [scrubber.filter_in_scrub_moles]")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/oxygen = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(!scrubber.filter_in_scrub_moles, "carbon dioxide and oxygen are covered by the sum")
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(!scrubber.filter_in_scrub_moles, "a gas MILLA doesn't know is covered by the sum")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = 0.5, /datum/gas/plasma = 1)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(scrubber.filter_in_scrub_moles, "weights of 0.5 and 1 are not covered by the sum")
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/plasma = 2)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(!scrubber.filter_in_scrub_moles, "a weight of 2 is covered by the sum")
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = "yes")
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(!scrubber.filter_in_scrub_moles, "a weight that is not a number is covered by the sum")

	// update_params() does nothing on an unpowered or broken vent.
	scrubber.stat &= ~(NOPOWER|BROKEN)
	scrubber.update_params(list("scrub_list" = list("[/datum/gas/oxygen]" = TRUE)))
	TEST_ASSERT(!scrubber.filter_in_scrub_moles, "an oxygen scrub_list is covered by the sum")
	scrubber.update_params(list("scrub_list" = list("[/datum/gas/nitrous_oxide]" = TRUE)))
	TEST_ASSERT(scrubber.filter_in_scrub_moles, "a nitrous oxide scrub_list is not covered by the sum")

/// watched_tile_value(), the vent and scrubber skips and the slot bookkeeping, on a hand-built SSair.watched_tiles.
/// Nothing here sleeps, so SSair can't run in between; Destroy() puts back what the test changed.
/datum/unit_test/room_test/milla_watched_tile_skips
	/// SSair.watched_tiles as Run() found it; Destroy() puts it back.
	var/list/saved_watched_tiles
	/// TRUE once `saved_watched_tiles` holds the saved list, so Destroy() restores it only then
	var/saved_watched = FALSE
	/// The pipenet hook_up() gives the test machines; null until the first hook_up(), deleted in Destroy()
	var/datum/pipeline/fake_pipenet
	/// Machines hook_up() turned on; Destroy() clears their node and parent.
	var/list/hooked_up = list()

/datum/unit_test/room_test/milla_watched_tile_skips/Run()
	saved_watched_tiles = SSair.watched_tiles
	saved_watched = TRUE
	check_tile_value()
	check_vent_skip()
	check_scrubber_skip()
	check_scrubber_moles_skip()
	check_unwatch_on_destroy()

/datum/unit_test/room_test/milla_watched_tile_skips/Destroy()
	if(saved_watched)
		SSair.watched_tiles = saved_watched_tiles
	for(var/obj/machinery/atmospherics/unary/machine as anything in hooked_up)
		machine.node = null
		machine.parent = null
	hooked_up.Cut()
	QDEL_NULL(fake_pipenet)
	return ..()

/// Turns a test machine on without a real pipenet; Destroy() unhooks it again.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/hook_up(obj/machinery/atmospherics/unary/machine)
	if(isnull(fake_pipenet))
		fake_pipenet = new()
	machine.node = machine
	machine.parent = fake_pipenet
	machine.on = TRUE
	machine.stat &= ~(NOPOWER|BROKEN)
	hooked_up += machine

/// Makes the tile's next get_air() read MILLA, as at the start of a tick.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/mark_unread(turf/T)
	T.get_air()
	T.bound_air.lastread = SSair.milla_tick - 1

/// TRUE when the machine read its tile or queued MILLA work for it, the way it did before watched tiles.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/took_normal_path(turf/T, obj/machine, callback_type)
	// mark_unread() left milla_tick - 1; a read stamps milla_tick, or milla_tick - 0.5 while MILLA is busy.
	if(T.bound_air.lastread > SSair.milla_tick - 1)
		. = TRUE
	// With MILLA busy, a callback waits in this list; with MILLA idle it ran at once and read the tile.
	for(var/datum/milla_safe/callback as anything in SSair.waiting_for_sync)
		var/list/callback_args = callback.run_args
		if(istype(callback, callback_type) && length(callback_args) && callback_args[1] == machine)
			SSair.waiting_for_sync -= callback
			. = TRUE

/// Checks which tiles give a watched value and what the first and later reads return.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/check_tile_value()
	var/turf/T = run_loc_floor_bottom_left
	var/turf/other = run_loc_floor_top_right
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, T)

	// Not a tile, or space: no value and nothing watched.
	TEST_ASSERT(isnull(vent.watched_tile_value(null, MILLA_WATCHED_PRESSURE)), "null gave a value")
	TEST_ASSERT(isnull(vent.watched_tile_value(vent, MILLA_WATCHED_PRESSURE)), "a non-turf gave a value")
	var/turf/space/space_tile
	for(var/turf/space/S in Z_TURFS(T.z))
		space_tile = S
		break
	TEST_ASSERT(!isnull(space_tile), "no space tile on the test level")
	TEST_ASSERT(isnull(vent.watched_tile_value(space_tile, MILLA_WATCHED_PRESSURE)), "space gave a value")
	TEST_ASSERT(isnull(vent.watched_turf) && isnull(vent.watched_offset), "a non-turf or space got watched")

	// First visit: watches the tile, drops the fetched list, gives no value yet.
	SSair.watched_tiles = list("stale")
	TEST_ASSERT(isnull(vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)), "the first visit gave a value")
	TEST_ASSERT(isnull(SSair.watched_tiles), "watch_tile() kept the fetched list")
	TEST_ASSERT_EQUAL(vent.watched_turf, T, "the first visit did not remember the tile")
	var/offset = vent.watched_offset
	TEST_ASSERT(isnum(offset) && offset >= 0 && offset % MILLA_WATCHED_TILE_SIZE == 0, "bad offset [offset]")
	// The offset points at a live slot in what MILLA returns; milla_watched_tiles_match_air checks it is this tile's.
	// Its air isn't compared here: the room's own atmos setup may still be on its way to MILLA.
	var/list/real = get_watched_atmos_tiles()
	TEST_ASSERT(length(real) >= offset + MILLA_WATCHED_TILE_SIZE, "MILLA returned [length(real)] values, the offset is [offset]")
	TEST_ASSERT(real[offset + MILLA_WATCHED_PRESSURE] >= 0, "the watched slot reports an unknown tile")

	// Same tile, not read this tick: the value from the list, without reading the air.
	mark_unread(T)
	var/unread_tick = T.bound_air.lastread
	SSair.watched_tiles = milla_watched_test_list(offset, 87.5, 5)
	TEST_ASSERT_EQUAL(vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE), 87.5, "wrong pressure")
	TEST_ASSERT_EQUAL(vent.watched_tile_value(T, MILLA_WATCHED_GASES), 5, "wrong gases")
	TEST_ASSERT_EQUAL(T.bound_air.lastread, unread_tick, "reading the value read the tile's air")
	TEST_ASSERT(isnull(vent.watched_tile_value(space_tile, MILLA_WATCHED_PRESSURE)), "space gave a value while a tile is watched")
	TEST_ASSERT_EQUAL(vent.watched_turf, T, "a space read moved the watch")
	SSair.watched_tiles = milla_watched_test_list(offset, 0, 0)
	var/vacuum = vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)
	TEST_ASSERT(!isnull(vacuum) && vacuum == 0, "a vacuum tile gave [isnull(vacuum) ? "null" : vacuum], not 0")

	// Already read this tick: null.
	SSair.watched_tiles = milla_watched_test_list(offset, 87.5, 5)
	T.bound_air.lastread = SSair.milla_tick
	TEST_ASSERT(isnull(vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)), "a tile read this tick gave a value")
	T.bound_air.lastread = unread_tick

	// List not fetched: null.
	SSair.watched_tiles = null
	TEST_ASSERT(isnull(vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)), "no fetched list gave a value")

	// MILLA doesn't have the tile: null.
	SSair.watched_tiles = milla_watched_test_list(offset, -1, MILLA_WATCHED_ALL_GASES)
	TEST_ASSERT(isnull(vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)), "an unknown tile gave a pressure")
	TEST_ASSERT(isnull(vent.watched_tile_value(T, MILLA_WATCHED_GASES)), "an unknown tile gave gases")

	// Moved: the old slot is let go, the new tile watched, no value until the next fetch.
	SSair.watched_tiles = list("stale")
	TEST_ASSERT(isnull(vent.watched_tile_value(other, MILLA_WATCHED_PRESSURE)), "the move gave a value")
	TEST_ASSERT(isnull(SSair.watched_tiles), "the move kept the fetched list")
	TEST_ASSERT_EQUAL(vent.watched_turf, other, "the move did not remember the new tile")
	var/new_offset = vent.watched_offset
	real = get_watched_atmos_tiles()
	TEST_ASSERT(new_offset == offset || real[offset + MILLA_WATCHED_PRESSURE] < 0, "the old slot is still watched after the move")
	TEST_ASSERT(real[new_offset + MILLA_WATCHED_PRESSURE] >= 0, "the new slot is not watched")
	mark_unread(other)
	SSair.watched_tiles = milla_watched_test_list(new_offset, 55, 1)
	TEST_ASSERT_EQUAL(vent.watched_tile_value(other, MILLA_WATCHED_PRESSURE), 55, "wrong pressure after the move")

/// Checks when a vent reads the air of its tile and when the watched pressure is enough.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/check_vent_skip()
	var/turf/T = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, T)
	hook_up(vent)
	vent.welded = FALSE
	vent.releasing = TRUE
	vent.pressure_checks = ONLY_CHECK_EXT_PRESSURE
	// Below the room's pressure, so a normal read moves no air.
	var/bound = 50
	vent.external_pressure_bound = bound
	vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)
	var/offset = vent.watched_offset

	TEST_ASSERT(!vent_reads(vent, T, offset, bound - (TEST_VENT_SKIP_LIMIT - 0.01)), "a vent inside the margin read the air")
	TEST_ASSERT(!vent_reads(vent, T, offset, bound + 20), "a vent over its bound read the air")
	TEST_ASSERT(vent_reads(vent, T, offset, bound - (TEST_VENT_SKIP_LIMIT + 0.01)), "a vent outside the margin skipped")
	TEST_ASSERT(vent_reads(vent, T, offset, bound - 10), "a vent well under its bound skipped")
	TEST_ASSERT(vent_reads(vent, T, offset, -1), "a vent on a tile MILLA doesn't have skipped")

	vent.pressure_checks = ONLY_CHECK_INT_PRESSURE
	TEST_ASSERT(vent_reads(vent, T, offset, bound + 20), "a vent checking internal pressure skipped")
	vent.pressure_checks = ONLY_CHECK_EXT_PRESSURE

	vent.releasing = FALSE
	TEST_ASSERT(vent_reads(vent, T, offset, bound + 20), "a siphoning vent skipped")
	vent.releasing = TRUE

/// Runs one vent cycle with the given watched pressure; TRUE when it took the normal path.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/vent_reads(obj/machinery/atmospherics/unary/vent_pump/vent, turf/T, offset, pressure)
	mark_unread(T)
	SSair.watched_tiles = milla_watched_test_list(offset, pressure, 0)
	var/result = vent.process_atmos(SSair.wait * 0.1)
	. = took_normal_path(T, vent, /datum/milla_safe/vent_pump_siphon)
	SSair.watched_tiles = null
	if(!.)
		TEST_ASSERT_EQUAL(result, TRUE, "a vent that skipped did not return TRUE")

/// Checks when a scrubber reads the air of its tile and when the watched gases are enough.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/check_scrubber_skip()
	var/turf/T = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber, T)
	hook_up(scrubber)
	scrubber.welded = FALSE
	scrubber.widenet = FALSE
	scrubber.scrubbing = TRUE
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	scrubber.update_filter_gas_bits()
	scrubber.watched_tile_value(T, MILLA_WATCHED_GASES)
	var/offset = scrubber.watched_offset
	// O2 and N2 only, the room's own air.
	var/no_co2 = 2 ** 0 | 2 ** 2
	var/with_co2 = no_co2 | 2 ** 1

	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, no_co2), "a scrubber with no filtered gas read the air")
	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, 0), "a scrubber on an empty tile read the air")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, with_co2), "a scrubber with its gas on the tile skipped")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, 2 ** 1), "a scrubber with only its gas on the tile skipped")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, MILLA_WATCHED_ALL_GASES, -1), "a scrubber on a tile MILLA doesn't have skipped")

	scrubber.filter_types = list(/datum/gas/hypernoblium = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, 2 ** 20), "a hyper-noblium scrubber skipped with hyper-noblium on the tile")
	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, 2 ** 20 - 1), "a hyper-noblium scrubber read the air with every other gas")
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	scrubber.update_filter_gas_bits()

	scrubber.widenet = TRUE
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, no_co2), "a widenet scrubber skipped")
	scrubber.widenet = FALSE

	scrubber.scrubbing = FALSE
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, no_co2), "a siphoning scrubber skipped")
	scrubber.scrubbing = TRUE

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, no_co2), "a scrubber filtering a gas MILLA doesn't know skipped")
	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	scrubber.update_filter_gas_bits()

/// The skip on MILLA_WATCHED_SCRUB_MOLES: a trace of every gas of the mapped filter, each with its bit set, skips the read;
/// over the limit, or with a filter the sum doesn't cover, the scrubber reads as before.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/check_scrubber_moles_skip()
	var/turf/T = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber/on, T)
	hook_up(scrubber)
	scrubber.welded = FALSE
	scrubber.watched_tile_value(T, MILLA_WATCHED_GASES)
	var/offset = scrubber.watched_offset
	var/list/gas_bits = milla_watched_test_gas_bits()
	// The room's oxygen and nitrogen, and over 0.0004 moles each of carbon dioxide, nitrous oxide and plasma.
	var/traces = 2 ** gas_bits[/datum/gas/oxygen] | 2 ** gas_bits[/datum/gas/nitrogen] | MILLA_WATCHED_SCRUB_GAS_BITS
	// 0.003 moles of each.
	var/trace_moles = 0.009

	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a mapped scrubber with traces of its gases read the air")
	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, traces, scrub_moles = TEST_SCRUB_MOLES_LIMIT), "a mapped scrubber at the limit read the air")
	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, traces, scrub_moles = 0), "a mapped scrubber with none of the sum read the air")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = MINIMUM_MOLE_COUNT), "a mapped scrubber at MINIMUM_MOLE_COUNT skipped, inside the rounding margin")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = 0.02), "a mapped scrubber with 0.02 moles of its gases skipped")
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, pressure = -1, scrub_moles = 0), "a mapped scrubber on a tile MILLA doesn't have skipped")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(!scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a carbon dioxide scrubber with traces read the air")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/oxygen = TRUE)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a scrubber filtering oxygen skipped on the sum")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = 2)
	scrubber.update_filter_gas_bits()
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a scrubber weighing carbon dioxide twice skipped on the sum")

	scrubber.filter_types = list(/datum/gas/carbon_dioxide = TRUE, /datum/gas/nitrous_oxide = TRUE, /datum/gas/plasma = TRUE)
	scrubber.update_filter_gas_bits()
	scrubber.widenet = TRUE
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a widenet scrubber skipped on the sum")
	scrubber.widenet = FALSE
	scrubber.scrubbing = FALSE
	TEST_ASSERT(scrubber_reads(scrubber, T, offset, traces, scrub_moles = trace_moles), "a siphoning scrubber skipped on the sum")
	scrubber.scrubbing = TRUE

/// Runs one scrubber cycle with the given watched gases; TRUE when it took the normal path.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/scrubber_reads(obj/machinery/atmospherics/unary/vent_scrubber/scrubber, turf/T, offset, gases, pressure = 100, scrub_moles = TEST_MANY_SCRUB_MOLES)
	mark_unread(T)
	SSair.watched_tiles = milla_watched_test_list(offset, pressure, gases, scrub_moles)
	scrubber.process_atmos(SSair.wait * 0.1)
	. = took_normal_path(T, scrubber, /datum/milla_safe/vent_scrubber_process)
	SSair.watched_tiles = null

/// Checks that a deleted machine stops watching its tile and drops the fetched list.
/datum/unit_test/room_test/milla_watched_tile_skips/proc/check_unwatch_on_destroy()
	var/turf/T = run_loc_floor_bottom_left
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber, T)
	scrubber.watched_tile_value(T, MILLA_WATCHED_GASES)
	var/offset = scrubber.watched_offset
	var/list/real = get_watched_atmos_tiles()
	TEST_ASSERT(real[offset + MILLA_WATCHED_PRESSURE] >= 0, "the scrubber's slot is not watched")

	SSair.watched_tiles = list("stale")
	qdel(scrubber)
	TEST_ASSERT(isnull(SSair.watched_tiles), "unwatch_tile() kept the fetched list")
	TEST_ASSERT(isnull(scrubber.watched_offset) && isnull(scrubber.watched_turf), "Destroy() kept the watch")
	real = get_watched_atmos_tiles()
	TEST_ASSERT(real[offset + MILLA_WATCHED_PRESSURE] < 0, "the slot is still watched after Destroy(): [real[offset + MILLA_WATCHED_PRESSURE]] kPa")
	TEST_ASSERT_EQUAL(real[offset + MILLA_WATCHED_GASES], MILLA_WATCHED_ALL_GASES, "a freed slot does not report every gas")

/// After real MILLA ticks, a watched tile's pressure, gas bits and scrubbed moles agree with what get_air() reads from MILLA,
/// so a skip never hides work a normal read would do.
/datum/unit_test/room_test/milla_watched_tiles_match_air
	/// The scrubber that watches the test tile; Destroy() unhooks it from `fake_pipenet`.
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber
	/// The pipenet Run() gives the scrubber before its process_atmos(); null until then, deleted in Destroy()
	var/datum/pipeline/fake_pipenet
	/// SSair.watched_tiles before Run() swapped in the read's list; Destroy() puts it back.
	var/list/saved_watched_tiles
	/// TRUE once `saved_watched_tiles` holds the saved list, so Destroy() restores it only then
	var/saved_watched = FALSE

/datum/unit_test/room_test/milla_watched_tiles_match_air/Destroy()
	if(saved_watched)
		SSair.watched_tiles = saved_watched_tiles
	if(scrubber)
		scrubber.node = null
		scrubber.parent = null
		scrubber = null
	QDEL_NULL(fake_pipenet)
	return ..()

/datum/unit_test/room_test/milla_watched_tiles_match_air/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would overwrite our write.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	// Unpowered and without a pipenet, so SSair never processes it; it only holds the watch.
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, T)
	vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)
	TEST_ASSERT(!isnull(vent.watched_offset), "the vent did not watch its tile")
	// Same for this one until it is hooked up below, after the read.
	scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber/on, T)
	scrubber.watched_tile_value(T, MILLA_WATCHED_GASES)
	TEST_ASSERT(!isnull(scrubber.watched_offset), "the scrubber did not watch its tile")

	var/datum/milla_safe/milla_watched_tiles_write/writer = new()
	writer.invoke_async(T)
	UNTIL(writer.done || world.time > deadline)
	TEST_ASSERT(writer.done, "the gas write did not run")

	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= start_tick + 2, "MILLA did not tick")

	var/datum/milla_safe/milla_watched_tiles_read/reader = new()
	reader.invoke_async(T, vent.watched_offset)
	UNTIL(reader.done || world.time > deadline)
	TEST_ASSERT(reader.done, "the read did not run")

	var/datum/gas_mixture/air = reader.air
	var/air_pressure = air.return_pressure()
	TEST_ASSERT(abs(reader.watched_pressure - air_pressure) <= TEST_VENT_PRESSURE_MARGIN, "watched pressure [reader.watched_pressure] kPa, get_air() [air_pressure] kPa")
	// MILLA spreads the gas to the neighbours, but some of our N2O stays on the tile.
	TEST_ASSERT(air.moles[/datum/gas/nitrous_oxide] > 1, "the write did not reach the tile: [air.moles[/datum/gas/nitrous_oxide]] mol N2O at [air_pressure] kPa")

	var/list/gas_bits = milla_watched_test_gas_bits()
	for(var/gas_path in gas_bits)
		var/bit = 2 ** gas_bits[gas_path]
		var/moles = air.moles[gas_path] || 0
		var/watched_has = !!(reader.watched_gases & bit)
		if(watched_has != (moles > TEST_WATCHED_GAS_PRESENT_MOLES))
			TEST_FAIL("[gas_path]: get_air() has [moles] mol, watched bit [watched_has]")
		// A scrubber only skips with the bit clear, so the bit must be set whenever should_scrub() could say yes.
		if(moles > MINIMUM_MOLE_COUNT && !watched_has)
			TEST_FAIL("[gas_path]: [moles] mol would be scrubbed, but the watched bit is clear")
	TEST_ASSERT(reader.watched_gases & 2 ** gas_bits[/datum/gas/nitrous_oxide], "the written N2O has no bit")
	TEST_ASSERT(reader.watched_gases & 2 ** gas_bits[/datum/gas/carbon_dioxide], "the written CO2 has no bit")
	TEST_ASSERT(reader.watched_gases & 2 ** gas_bits[/datum/gas/plasma], "the written plasma has no bit")

	// Added up in MILLA's order, the gases get_air() gives make the same float as MILLA's sum.
	var/list/moles = air.moles
	var/scrubbed = (moles[/datum/gas/carbon_dioxide] || 0) + (moles[/datum/gas/plasma] || 0)
	scrubbed += moles[/datum/gas/nitrous_oxide] || 0
	if(reader.watched_scrub_moles != scrubbed)
		TEST_FAIL("watched scrubbed moles [num2text(reader.watched_scrub_moles, 12)], get_air() has [num2text(scrubbed, 12)]")
	TEST_ASSERT(reader.watched_scrub_moles > MINIMUM_MOLE_COUNT, "the written gases add up to [reader.watched_scrub_moles] moles")

	// With that much of its gases on the tile, the mapped scrubber still reads the air and scrubs it.
	TEST_ASSERT(scrubber.filter_in_scrub_moles, "the mapped scrubber's filter is not covered by the sum")
	TEST_ASSERT(scrubber.should_scrub(air), "the mapped scrubber would not scrub [reader.watched_scrub_moles] moles")
	saved_watched_tiles = SSair.watched_tiles
	saved_watched = TRUE
	fake_pipenet = new()
	scrubber.node = scrubber
	scrubber.parent = fake_pipenet
	scrubber.on = TRUE
	scrubber.welded = FALSE
	scrubber.stat &= ~(NOPOWER|BROKEN)
	T.get_air()
	T.bound_air.lastread = SSair.milla_tick - 1
	SSair.watched_tiles = reader.watched
	scrubber.process_atmos(SSair.wait * 0.1)
	SSair.watched_tiles = saved_watched_tiles
	// With MILLA busy, the scrub waits in this list; with MILLA idle it ran at once and moved gas into the scrubber.
	var/scrubbed_now = scrubber.air_contents.total_moles() > 0
	for(var/datum/milla_safe/vent_scrubber_process/callback in SSair.waiting_for_sync)
		var/list/callback_args = callback.run_args
		if(length(callback_args) && callback_args[1] == scrubber)
			SSair.waiting_for_sync -= callback
			scrubbed_now = TRUE
	TEST_ASSERT(scrubbed_now, "the mapped scrubber did not scrub [reader.watched_scrub_moles] moles of its gases")

/datum/milla_safe/milla_watched_tiles_write
	/// TRUE once on_run() has written the gases
	var/done = FALSE

/datum/milla_safe/milla_watched_tiles_write/on_run(turf/T)
	var/datum/gas_mixture/air = get_turf_air(T)
	air.set_gas(/datum/gas/nitrous_oxide, 30)
	air.set_gas(/datum/gas/carbon_dioxide, 5)
	air.set_gas(/datum/gas/plasma, 0.7)
	// Counted in the pressure but under the bit's line.
	air.set_gas(/datum/gas/bz, 0.0003)
	done = TRUE

/datum/milla_safe/milla_watched_tiles_read
	/// TRUE once on_run() has read the watched list and the tile
	var/done = FALSE
	/// The tile's pressure in kPa from the watched list
	var/watched_pressure
	/// The tile's MILLA_WATCHED_* gas bits from the watched list
	var/watched_gases
	/// The tile's summed moles of scrubbed gases from the watched list
	var/watched_scrub_moles
	/// The whole list get_watched_atmos_tiles() returned
	var/list/watched
	/// A fresh mixture of the tile's air, copied from MILLA in the same callback as the watched list
	var/datum/gas_mixture/air

/datum/milla_safe/milla_watched_tiles_read/on_run(turf/T, offset)
	// MILLA is idle here, so both reads see the same tick.
	watched = get_watched_atmos_tiles()
	watched_pressure = watched[offset + MILLA_WATCHED_PRESSURE]
	watched_gases = watched[offset + MILLA_WATCHED_GASES]
	watched_scrub_moles = watched[offset + MILLA_WATCHED_SCRUB_MOLES]
	// What get_air() does when the tile wasn't read this tick, on a fresh mixture so no earlier copy leaks in.
	var/list/milla_tile = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(T, milla_tile)
	air = new()
	air.copy_from_milla(milla_tile)
	done = TRUE

/// A trace of every gas the mapped scrubber filters, written to a real MILLA room: each gas has its watched bit,
/// so only the summed moles let the scrubber skip, and it skips without reading the tile.
/datum/unit_test/room_test/milla_watched_trace_skips_scrubber
	/// The scrubber that watches the test tile; Destroy() unhooks it from `fake_pipenet`.
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber
	/// The pipenet Run() gives the scrubber before its process_atmos(); null until then, deleted in Destroy()
	var/datum/pipeline/fake_pipenet
	/// SSair.watched_tiles before Run() swapped in the read's list; Destroy() puts it back.
	var/list/saved_watched_tiles
	/// TRUE once `saved_watched_tiles` holds the saved list, so Destroy() restores it only then
	var/saved_watched = FALSE

/datum/unit_test/room_test/milla_watched_trace_skips_scrubber/Destroy()
	if(saved_watched)
		SSair.watched_tiles = saved_watched_tiles
	if(scrubber)
		scrubber.node = null
		scrubber.parent = null
		scrubber = null
	QDEL_NULL(fake_pipenet)
	return ..()

/datum/unit_test/room_test/milla_watched_trace_skips_scrubber/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/deadline = world.time + 30 SECONDS
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	scrubber = allocate(/obj/machinery/atmospherics/unary/vent_scrubber/on, T)
	scrubber.watched_tile_value(T, MILLA_WATCHED_GASES)
	TEST_ASSERT(!isnull(scrubber.watched_offset), "the scrubber did not watch its tile")

	// The same trace on every floor of the room, so MILLA has nowhere to spread it.
	var/datum/milla_safe/milla_watched_trace_write/writer = new()
	writer.invoke_async(block(run_loc_floor_bottom_left, run_loc_floor_top_right))
	UNTIL(writer.done || world.time > deadline)
	TEST_ASSERT(writer.done, "the trace write did not run")

	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= start_tick + 2, "MILLA did not tick")

	var/datum/milla_safe/milla_watched_tiles_read/reader = new()
	reader.invoke_async(T, scrubber.watched_offset)
	UNTIL(reader.done || world.time > deadline)
	TEST_ASSERT(reader.done, "the read did not run")

	TEST_ASSERT_EQUAL(reader.watched_gases & MILLA_WATCHED_SCRUB_GAS_BITS, MILLA_WATCHED_SCRUB_GAS_BITS, "the trace did not set every scrubbed gas's bit, so the bitmask skip would hide the sum")
	TEST_ASSERT(reader.watched_scrub_moles > 0 && reader.watched_scrub_moles <= TEST_SCRUB_MOLES_LIMIT, "the trace adds up to [num2text(reader.watched_scrub_moles, 12)] moles")
	TEST_ASSERT(!scrubber.should_scrub(reader.air), "the mapped scrubber would scrub the trace: [num2text(reader.watched_scrub_moles, 12)] moles")

	saved_watched_tiles = SSair.watched_tiles
	saved_watched = TRUE
	fake_pipenet = new()
	scrubber.node = scrubber
	scrubber.parent = fake_pipenet
	scrubber.on = TRUE
	scrubber.welded = FALSE
	scrubber.stat &= ~(NOPOWER|BROKEN)
	T.get_air()
	T.bound_air.lastread = SSair.milla_tick - 1
	SSair.watched_tiles = reader.watched
	scrubber.process_atmos(SSair.wait * 0.1)
	SSair.watched_tiles = saved_watched_tiles
	// A read while MILLA is busy stamps milla_tick - 0.5, so any change from the value set above is a read.
	TEST_ASSERT(T.bound_air.lastread == SSair.milla_tick - 1, "the scrubber read its tile")
	for(var/datum/milla_safe/vent_scrubber_process/callback in SSair.waiting_for_sync)
		var/list/callback_args = callback.run_args
		if(length(callback_args) && callback_args[1] == scrubber)
			SSair.waiting_for_sync -= callback
			TEST_FAIL("the scrubber queued a scrub of the trace")
	TEST_ASSERT(!scrubber.air_contents.total_moles(), "the scrubber took gas from the trace")

/datum/milla_safe/milla_watched_trace_write
	/// TRUE once on_run() has written the trace to every tile
	var/done = FALSE

/datum/milla_safe/milla_watched_trace_write/on_run(list/turfs)
	for(var/turf/simulated/T in turfs)
		var/datum/gas_mixture/air = get_turf_air(T)
		air.set_gas(/datum/gas/carbon_dioxide, 0.003)
		air.set_gas(/datum/gas/plasma, 0.003)
		air.set_gas(/datum/gas/nitrous_oxide, 0.003)
	done = TRUE

/// SSair fetches the watched tiles for its machinery pass and drops them after it, so nothing skips on an old list.
/datum/unit_test/room_test/milla_watched_tiles_fetched_by_ssair

/datum/unit_test/room_test/milla_watched_tiles_fetched_by_ssair/Run()
	var/turf/T = run_loc_floor_bottom_left
	// Unpowered and without a pipenet, so SSair never processes it; it only holds the watch.
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, T)
	vent.watched_tile_value(T, MILLA_WATCHED_PRESSURE)
	TEST_ASSERT(!isnull(vent.watched_offset), "the vent did not watch its tile")

	var/datum/milla_watched_tiles_probe/probe = new()
	probe.offset = vent.watched_offset
	SSair.atmos_machinery += probe
	var/deadline = world.time + 30 SECONDS
	UNTIL(probe.calls >= 2 || world.time > deadline)
	SSair.atmos_machinery -= probe
	TEST_ASSERT(probe.calls >= 2, "SSair's machinery pass did not run")
	TEST_ASSERT_EQUAL(probe.fetched, probe.calls, "SSair's machinery pass ran without a watched list holding the vent's slot")
	// The test runs between SSair's passes, so the list must be gone.
	TEST_ASSERT(isnull(SSair.watched_tiles), "SSair kept the watched tiles after its machinery pass")

/// Stands in for an atmos machine in SSair.atmos_machinery and records whether the watched list was there.
/datum/milla_watched_tiles_probe
	/// The vent's slot offset in the watched list, set by the test
	var/offset
	/// process_atmos() calls counted
	var/calls = 0
	/// The counted calls that found SSair.watched_tiles long enough to hold the slot at `offset`
	var/fetched = 0

/// Counts the call, and whether SSair's fetched list covers the probe's slot during it.
/datum/milla_watched_tiles_probe/proc/process_atmos(seconds)
	calls++
	var/list/watched = SSair.watched_tiles
	if(islist(watched) && length(watched) >= offset + MILLA_WATCHED_TILE_SIZE)
		fetched++

/// A turf re-initialized in MILLA drops the watched list, since what was fetched before may be out of date.
/datum/unit_test/room_test/milla_watched_tiles_reset_on_turf_init

/datum/unit_test/room_test/milla_watched_tiles_reset_on_turf_init/Run()
	var/datum/milla_safe/initialize_turf/milla_watched_test/init = new()
	init.invoke_async(run_loc_floor_bottom_left)
	var/deadline = world.time + 30 SECONDS
	UNTIL(init.done || world.time > deadline)
	TEST_ASSERT(init.done, "the turf init did not run")
	TEST_ASSERT(init.dropped, "initialize_turf kept the watched list")

/datum/milla_safe/initialize_turf/milla_watched_test
	/// TRUE once on_run() has run the turf init
	var/done = FALSE
	/// TRUE when SSair.watched_tiles was null after the turf init
	var/dropped = FALSE

/datum/milla_safe/initialize_turf/milla_watched_test/on_run(turf/T)
	// Set here, not before invoke_async(): a machinery pass in between would drop it on its own.
	var/list/saved = SSair.watched_tiles
	SSair.watched_tiles = list()
	..()
	dropped = isnull(SSair.watched_tiles)
	SSair.watched_tiles = saved
	done = TRUE

#undef TEST_VENT_SKIP_LIMIT
#undef TEST_VENT_PRESSURE_MARGIN
#undef TEST_WATCHED_GAS_PRESENT_MOLES
#undef TEST_OTHER_SLOT_VALUE
#undef TEST_SCRUB_MOLES_LIMIT
#undef TEST_MANY_SCRUB_MOLES
