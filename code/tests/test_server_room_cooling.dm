/// The vents behind a server room's freezer both blow air out and take it in. With only one of the two no air passes the freezer, and the room stays warm.
/// A vent that takes no air in at normal pressure doesn't count.
/// A freezer that cools the room through heat exchanging pipes needs no vents.
/datum/unit_test/server_room_cooling

/datum/unit_test/server_room_cooling/Run()
	for(var/obj/machinery/atmospherics/unary/thermomachine/freezer/on/server/freezer in SSmachines.get_by_type(/obj/machinery/atmospherics/unary/thermomachine/freezer/on/server))
		if(!is_station_level(freezer.z))
			continue
		var/place = "the server room freezer at [freezer.x],[freezer.y],[freezer.z]"
		if(!freezer.parent)
			TEST_FAIL("[place] has no pipe")
			continue
		var/blowing = 0
		var/taking = 0
		for(var/obj/machinery/atmospherics/unary/vent_pump/vent in freezer.parent.other_atmosmch)
			if(!vent.on)
				continue
			if(vent.releasing)
				blowing++
			else if(vent.pressure_checks != ONLY_CHECK_EXT_PRESSURE || vent.external_pressure_bound < ONE_ATMOSPHERE)
				taking++
		if(!blowing && !taking && (locate(/obj/machinery/atmospherics/pipe/simple/heat_exchanging) in freezer.parent.members))
			continue
		if(!blowing || !taking)
			TEST_FAIL("[place] has [blowing] vents that blow air out and [taking] that take it in at normal pressure")
