/// Largest difference allowed between a corner's light and the value expected for it
#define LIGHTING_SHEET_TEST_TOLERANCE 0.0001
/// Light impact cap the explosion flash test sets, below any bomb range it uses
#define EXPLOSION_FLASH_TEST_CAP 7

/obj/effect/lighting_sheet_test_lamp
	name = "lighting sheet test lamp"

/datum/unit_test/room_test/lighting_sheet
	abstract_type = /datum/unit_test/room_test/lighting_sheet
	/// GLOB.lighting_sheets as it was before the test, put back afterwards
	var/list/saved_sheets
	/// The light the test works with
	var/obj/effect/lighting_sheet_test_lamp/lamp

/datum/unit_test/room_test/lighting_sheet/Destroy()
	if(saved_sheets)
		GLOB.lighting_sheets = saved_sheets
		saved_sheets = null
	lamp = null
	return ..()

/// Saves the sheet cache and places a lamp at the room's bottom left floor, shifted by the given pixels
/datum/unit_test/room_test/lighting_sheet/proc/setup_lamp(shift_x = 0, shift_y = 0)
	saved_sheets = GLOB.lighting_sheets.Copy()
	lamp = allocate(/obj/effect/lighting_sheet_test_lamp, run_loc_floor_bottom_left)
	lamp.pixel_x = shift_x
	lamp.pixel_y = shift_y

/// Sets the lamp's light, applies it at once and returns its light source
/datum/unit_test/room_test/lighting_sheet/proc/light_lamp(range, power, angle, dir)
	lamp.set_light(range, power, l_angle = angle, l_dir = dir, l_on = TRUE)
	var/datum/light_source/source = lamp.light
	source?.update_corners()
	return source

/datum/unit_test/room_test/lighting_sheet/far_light/Run()
	setup_lamp()
	var/datum/light_source/source = light_lamp(504, 3)
	TEST_ASSERT_NOTNULL(source, "set_light made no light source")
	TEST_ASSERT_EQUAL(source.visual_offset, 0, "the lamp's visual offset")
	TEST_ASSERT(length(source.effect_str), "a range-504 light lit no corners")
	for(var/key in GLOB.lighting_sheets)
		var/list/sheet = GLOB.lighting_sheets[key]
		TEST_ASSERT(length(sheet) <= 2 * LIGHTING_SHEET_MAX_RANGE + 2, "a range-504 light cached the [length(sheet)]-row sheet [key]")
	TEST_ASSERT_NULL(source.get_sheet(), "a range-504 light got a sheet")
	TEST_ASSERT_NULL(source.get_sheet(multiz = TRUE), "a range-504 light got a multiz sheet")
	for(var/datum/lighting_corner/corner as anything in source.effect_str)
		var/expected = source.falloff_at_coord(corner.x - lamp.x, corner.y - lamp.y, 0, 504, source.light_dir, source.light_angle, source.light_height) * 3
		var/actual = source.effect_str[corner]
		TEST_ASSERT(abs(actual - expected) < LIGHTING_SHEET_TEST_TOLERANCE, "corner ([corner.x], [corner.y]) got [actual], expected [expected]")

/datum/unit_test/room_test/lighting_sheet/light_at_limit/Run()
	setup_lamp()
	var/datum/light_source/source = light_lamp(LIGHTING_SHEET_MAX_RANGE, 1)
	TEST_ASSERT_NOTNULL(source, "set_light made no light source")
	TEST_ASSERT_EQUAL(source.visual_offset, 0, "the lamp's visual offset")
	var/list/sheet = source.get_sheet()
	TEST_ASSERT_NOTNULL(sheet, "a light reaching exactly [LIGHTING_SHEET_MAX_RANGE] tiles got no sheet")
	TEST_ASSERT_EQUAL(length(sheet), 2 * LIGHTING_SHEET_MAX_RANGE + 2, "rows in the sheet of a light at the limit")

/datum/unit_test/room_test/lighting_sheet/offset_light_at_limit/Run()
	setup_lamp(16, -8)
	var/datum/light_source/source = light_lamp(LIGHTING_SHEET_MAX_RANGE, 1)
	TEST_ASSERT_NOTNULL(source, "set_light made no light source")
	TEST_ASSERT_EQUAL(source.visual_offset, 1, "the lamp's visual offset")
	TEST_ASSERT_NULL(source.get_sheet(), "a range-[LIGHTING_SHEET_MAX_RANGE] light shifted by a pixel offset got a sheet")

/datum/unit_test/room_test/lighting_sheet/direct_matches_sheet/Run()
	setup_lamp(16, -8)
	var/range = LIGHTING_SHEET_MAX_RANGE + 1.5
	var/datum/light_source/source = light_lamp(range, 2, 120, NORTHEAST)
	TEST_ASSERT_NOTNULL(source, "set_light made no light source")
	TEST_ASSERT_EQUAL(source.offset_x, -0.5, "the lamp's x offset")
	TEST_ASSERT_EQUAL(source.offset_y, 0.25, "the lamp's y offset")
	TEST_ASSERT_EQUAL(source.visual_offset, 1, "the lamp's visual offset")
	TEST_ASSERT_NULL(source.get_sheet(), "a light past the limit got a sheet")
	TEST_ASSERT(length(source.effect_str), "the light lit no corners")
	var/list/sheet = source.generate_sheet(range, source.visual_offset, source.offset_x, source.offset_y, source.light_dir, source.light_angle, source.light_height)
	var/index_offset = ceil(range) + source.visual_offset + 1.5
	// update_corners() keeps no entry for a corner it left dark, so a corner wrongly computed as dark would be missing from effect_str
	for(var/datum/lighting_corner/corner as anything in source.impacted_corners())
		var/list/row = sheet[corner.x - lamp.x + index_offset]
		var/expected = row[corner.y - lamp.y + index_offset] * 2
		var/actual = source.effect_str[corner] || 0
		TEST_ASSERT(abs(actual - expected) < LIGHTING_SHEET_TEST_TOLERANCE, "corner ([corner.x], [corner.y]) got [actual] without a sheet, [expected] from one")
	var/datum/lighting_corner/first = source.effect_str[1]
	var/before = source.effect_str[first]
	source.recalc_corner(first)
	TEST_ASSERT(abs(source.effect_str[first] - before) < LIGHTING_SHEET_TEST_TOLERANCE, "recalc_corner changed corner ([first.x], [first.y]) from [before] to [source.effect_str[first]]")

/datum/unit_test/room_test/lighting_sheet/cache_bounded/Run()
	setup_lamp()
	var/datum/light_source/source = light_lamp(2, 1)
	TEST_ASSERT_NOTNULL(source, "set_light made no light source")
	TEST_ASSERT(length(GLOB.lighting_sheets), "the light cached no sheet")
	var/oldest_key = GLOB.lighting_sheets[1]
	var/list/oldest_sheet = GLOB.lighting_sheets[oldest_key]
	var/oldest_rows = length(oldest_sheet)
	var/list/oldest_first_row = oldest_sheet[1]
	var/oldest_cells = length(oldest_first_row)
	for(var/i in 1 to LIGHTING_SHEET_CACHE_MAX + 10)
		light_lamp(2 + i / 1000, 1)
	TEST_ASSERT(length(GLOB.lighting_sheets) <= LIGHTING_SHEET_CACHE_MAX, "[LIGHTING_SHEET_CACHE_MAX + 10] fractional ranges left [length(GLOB.lighting_sheets)] sheets cached")
	TEST_ASSERT(!(oldest_key in GLOB.lighting_sheets), "the oldest sheet [oldest_key] was not dropped")
	var/list/last_cached = GLOB.lighting_sheets[GLOB.lighting_sheets[length(GLOB.lighting_sheets)]]
	source = lamp.light
	TEST_ASSERT(source.get_sheet() == last_cached, "the newest sheet is not the last one cached")
	TEST_ASSERT_EQUAL(length(oldest_sheet), oldest_rows, "rows left in the dropped sheet")
	TEST_ASSERT_EQUAL(length(oldest_first_row), oldest_cells, "cells left in the dropped sheet's first row")

/datum/unit_test/room_test/explosion_flash_range/Run()
	var/turf/epicenter = run_loc_floor_bottom_left
	var/old_cap = GLOB.max_ex_light_range
	GLOB.max_ex_light_range = EXPLOSION_FLASH_TEST_CAP
	var/datum/explosion_data/data = new(epicenter, 0, 0, EXPLOSION_FLASH_TEST_CAP * 10, 0)
	data.create_effect(FALSE)
	GLOB.max_ex_light_range = old_cap
	var/obj/effect/temp_visual/explosion/flash = locate() in epicenter
	var/flash_range = flash?.light_range
	for(var/obj/effect/temp_visual/visual in epicenter)
		qdel(visual)
	qdel(data)
	TEST_ASSERT_NOTNULL(flash_range, "the explosion made no flash")
	TEST_ASSERT_EQUAL(flash_range, EXPLOSION_FLASH_TEST_CAP, "the flash of an explosion capped to light range [EXPLOSION_FLASH_TEST_CAP]")

#undef LIGHTING_SHEET_TEST_TOLERANCE
#undef EXPLOSION_FLASH_TEST_CAP
