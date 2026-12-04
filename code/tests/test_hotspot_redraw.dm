/// A hotspot redraws for a temperature change of 1 % or more, or another flame size, and skips smaller changes.
/datum/unit_test/hotspot_redraw_threshold

/datum/unit_test/hotspot_redraw_threshold/Run()
	var/obj/effect/hotspot/hotspot = allocate(/obj/effect/hotspot)
	hotspot.temperature = 1000
	hotspot.update_visuals(0.5)
	TEST_ASSERT_EQUAL(hotspot.last_temperature, 1000, "the first draw did not happen")
	TEST_ASSERT_EQUAL(hotspot.icon_state, "2", "the flame size for 0.5 fuel burnt")

	hotspot.temperature = 1005
	hotspot.update_visuals(0.6)
	TEST_ASSERT_EQUAL(hotspot.last_temperature, 1000, "a 0.5 % temperature change with the same flame size redrew")

	hotspot.temperature = 1020
	hotspot.update_visuals(0.6)
	TEST_ASSERT_EQUAL(hotspot.last_temperature, 1020, "a 2 % temperature change did not redraw")

	hotspot.update_visuals(2)
	TEST_ASSERT_EQUAL(hotspot.icon_state, "3", "a larger flame at the same temperature did not redraw")
	TEST_ASSERT_EQUAL(hotspot.temperature, 1020, "a redraw changed the hotspot's temperature")
