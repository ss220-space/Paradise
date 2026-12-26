/// Every pool a map starts with is full and has a panel, and every pool panel has a pool
/datum/unit_test/water_pool_maps

/datum/unit_test/water_pool_maps/Run()
	for(var/obj/machinery/pool_panel/panel in SSmachines.get_by_type(/obj/machinery/pool_panel))
		if(!panel.find_pool())
			TEST_FAIL("the pool panel at [COORD(panel)] has no pool")

	var/list/checked = list()
	for(var/turf/simulated/floor/pool/filled/tile in world)
		var/datum/water_pool/pool = tile.pool
		if(!pool)
			TEST_FAIL("the pool turf at [COORD(tile)] belongs to no pool")
			continue
		if(checked[pool])
			continue
		checked[pool] = TRUE
		if(pool.depth != POOL_DEPTH_DEEP || pool.litres < pool.capacity() * 0.95)
			TEST_FAIL("the pool at [COORD(tile)] has [pool.litres] l of [pool.capacity()] l")
		if(!length(pool.panels))
			TEST_FAIL("the pool at [COORD(tile)] has no panel in range")
