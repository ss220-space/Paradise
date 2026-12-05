/// Checks that every mobile docking port is in `SSshuttle.mobile` only once.
/datum/unit_test/shuttle_mobile_once

/datum/unit_test/shuttle_mobile_once/Run()
	TEST_ASSERT(length(SSshuttle.mobile), "SSshuttle has no mobile docking ports")
	var/list/counts = list()
	for(var/obj/docking_port/mobile/port as anything in SSshuttle.mobile)
		if(port)
			counts[port] += 1
	for(var/obj/docking_port/mobile/port as anything in counts)
		if(counts[port] > 1)
			TEST_FAIL("[port.type] \"[port.id]\" is in SSshuttle.mobile [counts[port]] times")
