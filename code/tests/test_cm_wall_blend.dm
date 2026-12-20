/// A cm wall subtype with its own `blend_objects`, which also joins tables, and its own `noblend_turfs`, which refuses sandstone walls
/turf/simulated/wall/cm/indestructible/strata_ice/blend_override_test
	noblend_turfs = list(/turf/simulated/wall/cm/sandstone)
	blend_objects = list(/obj/machinery/door, /obj/structure/window/full, /obj/structure/table)

/// Checks which neighbours a lazarus (cm) wall joins with, that cm walls with the same blend lists share them, and that a subtype keeps its own.
/datum/unit_test/room_test/cm_wall_blend
	/// Turfs this test changed, each mapped to the type it had before
	var/list/changed_turfs = list()

/datum/unit_test/room_test/cm_wall_blend/Destroy()
	for(var/turf/changed as anything in changed_turfs)
		changed.ChangeTurf(changed_turfs[changed])
	changed_turfs.Cut()
	return ..()

/// Changes `target` to `new_type` and remembers its old type for Destroy()
/datum/unit_test/room_test/cm_wall_blend/proc/change_turf(turf/target, new_type)
	if(!changed_turfs[target])
		changed_turfs[target] = target.type
	return target.ChangeTurf(new_type)

/datum/unit_test/room_test/cm_wall_blend/Run()
	var/turf/origin = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/turf/simulated/wall/cm/wall = change_turf(origin, /turf/simulated/wall/cm/indestructible/strata_ice)
	var/turf/simulated/wall/cm/other_wall = change_turf(get_step(origin, NORTH), /turf/simulated/wall/cm/sandstone/runed)
	var/turf/simulated/wall/plain_wall = change_turf(get_step(origin, SOUTHWEST), /turf/simulated/wall)

	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, get_step(origin, EAST))
	var/obj/structure/window/basic/window = allocate(/obj/structure/window/basic, get_step(origin, SOUTH))
	var/obj/structure/table/table = allocate(/obj/structure/table, get_step(origin, SOUTH))
	var/obj/structure/window/full/basic/full_window = allocate(/obj/structure/window/full/basic, get_step(origin, WEST))

	if(wall.blend_turfs != other_wall.blend_turfs)
		TEST_FAIL("two cm wall types hold separate blend_turfs lists")
	if(!isnull(wall.noblend_turfs) || !isnull(other_wall.noblend_turfs))
		TEST_FAIL("a cm wall without its own noblend_turfs holds a list")
	if(wall.blend_objects != other_wall.blend_objects)
		TEST_FAIL("two cm wall types hold separate blend_objects lists")
	if(wall.noblend_objects != other_wall.noblend_objects)
		TEST_FAIL("two cm wall types hold separate noblend_objects lists")

	if(!wall.cm_can_join_with(other_wall))
		TEST_FAIL("a cm wall did not join a cm wall of another type")
	if(!wall.cm_can_join_with(plain_wall))
		TEST_FAIL("a cm wall did not accept a plain wall as a blend turf")
	if(!wall.cm_can_join_with_object(door))
		TEST_FAIL("a cm wall did not join an airlock")
	if(wall.cm_can_join_with_object(window))
		TEST_FAIL("a cm wall joined a directional window")
	if(wall.cm_can_join_with_object(full_window))
		TEST_FAIL("a cm wall joined a full window, which the window no-blend entry has always refused")
	if(wall.cm_can_join_with_object(table))
		TEST_FAIL("a cm wall joined a table, which no blend list holds")

	wall.cm_update_connections()
	TEST_ASSERT_EQUAL(wall.neighbors_bitfield, NORTH | EAST, "cm wall neighbours joined (NORTH | EAST is [NORTH | EAST])")

	// Placed after the neighbour check: a diagonal cm wall counts as a neighbour
	var/turf/simulated/wall/cm/table_wall = change_turf(get_step(origin, SOUTHEAST), /turf/simulated/wall/cm/indestructible/strata_ice/blend_override_test)
	if(table_wall.blend_objects == wall.blend_objects)
		TEST_FAIL("a cm wall subtype that redefines blend_objects holds its parent's list")
	if(!table_wall.cm_can_join_with_object(table))
		TEST_FAIL("a cm wall subtype did not join a table that its own blend_objects holds")
	if(wall.blend_turfs != table_wall.blend_turfs)
		TEST_FAIL("a cm wall subtype that keeps the parent's blend_turfs holds a separate list")
	if(table_wall.noblend_turfs != string_list(list(/turf/simulated/wall/cm/sandstone)))
		TEST_FAIL("a cm wall subtype's own noblend_turfs is not the shared string_list() copy")
	if(table_wall.cm_can_join_with(other_wall))
		TEST_FAIL("a cm wall subtype joined a sandstone wall that its own noblend_turfs refuses")
	if(!table_wall.cm_can_join_with(wall))
		TEST_FAIL("a cm wall subtype did not join a cm wall that its noblend_turfs does not refuse")
