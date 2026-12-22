/// Checks the gas lines of `atmos_scan()` for normal air with a trace gas:
/// oxygen is shown at about 21 %, not 2100 %, and a gas under 1 % is not listed.
/// Guards the percentage math and the 1 % cut-off in `atmos_scan()`.
/// There is no client in a unit test, so the scan is read from the SSchat queue of a stand-in client.
/datum/unit_test/room_test/gas_analyzer_scan_percentages
	/// A mind whose `current` holds the stand-in client; `to_chat()` accepts minds.
	var/datum/mind/reader
	var/datum/gas_analyzer_test_chat_client/chat_client

/datum/unit_test/room_test/gas_analyzer_scan_percentages/Destroy()
	if(chat_client)
		SSchat.client_to_payloads -= chat_client.ckey
		SSchat.client_to_reliability_history -= chat_client.ckey
		SSchat.client_to_sequence_number -= chat_client.ckey
		chat_client = null
	if(reader)
		reader.current = null
		QDEL_NULL(reader)
	return ..()

/datum/unit_test/room_test/gas_analyzer_scan_percentages/Run()
	TEST_ASSERT(SSchat?.initialized && MC_RUNNING(SSchat.init_stage), "SSchat is not running, so to_chat() would not queue the scan")

	var/obj/item/tank/internals/oxygen/sample = allocate(/obj/item/tank/internals/oxygen)
	var/datum/gas_mixture/air = sample.air_contents
	for(var/gas_path in subtypesof(/datum/gas))
		air.set_gas(gas_path, 0)
	air.set_gas(/datum/gas/oxygen, 21)
	air.set_gas(/datum/gas/nitrogen, 78.5)
	air.set_gas(/datum/gas/carbon_dioxide, 0.5)

	chat_client = new()
	var/datum/gas_analyzer_test_chat_holder/holder = new()
	holder.client = chat_client
	reader = new /datum/mind(chat_client.ckey)
	reader.current = holder

	atmos_scan(reader, sample, silent = TRUE)

	var/list/payloads = SSchat.client_to_payloads[chat_client.ckey]
	TEST_ASSERT(length(payloads), "atmos_scan() sent nothing to the chat queue")
	var/datum/chat_payload/payload = payloads[length(payloads)]
	var/list/lines = splittext("[payload.content["html"]]", "<br>")

	var/list/gas_names = GAS_META[META_GAS_NAME]
	var/carbon_dioxide_line = find_gas_line(lines, gas_names[/datum/gas/carbon_dioxide])
	if(carbon_dioxide_line)
		TEST_FAIL("carbon dioxide at 0.5 % is listed: [carbon_dioxide_line]")

	var/oxygen_line = find_gas_line(lines, gas_names[/datum/gas/oxygen])
	TEST_ASSERT(oxygen_line, "the scan has no oxygen line")
	var/regex/percentage = regex(@"\(([0-9.]+) %\)")
	TEST_ASSERT(percentage.Find(oxygen_line), "the oxygen line has no percentage: [oxygen_line]")
	var/oxygen_percent = text2num(percentage.group[1])
	TEST_ASSERT(abs(oxygen_percent - 21) < 0.1, "oxygen is shown at [oxygen_percent] % instead of about 21 %")

/datum/unit_test/room_test/gas_analyzer_scan_percentages/proc/find_gas_line(list/lines, gas_name)
	for(var/line in lines)
		if(findtextEx(line, "[gas_name]: "))
			return line
	return null

/// Stands in for `mob.client` so that `CLIENT_FROM_VAR()` resolves a mind to a chat queue key.
/datum/gas_analyzer_test_chat_holder
	var/datum/gas_analyzer_test_chat_client/client

/// The only client var SSchat reads when it queues a message.
/datum/gas_analyzer_test_chat_client
	var/ckey = "unittestgasanalyzerscan"

/// With full MILLA details, a gas under 1 % keeps its percentage, and percentages are rounded to 0.01, as on master220.
/// Guards the rounding and the percentage condition in `atmos_scan()`.
/datum/unit_test/room_test/gas_analyzer_scan_percentages/full_details

/datum/unit_test/room_test/gas_analyzer_scan_percentages/full_details/Run()
	var/obj/item/tank/internals/oxygen/sample = allocate(/obj/item/tank/internals/oxygen)
	var/datum/gas_mixture/air = sample.air_contents
	for(var/gas_path in subtypesof(/datum/gas))
		air.set_gas(gas_path, 0)
	air.set_gas(/datum/gas/oxygen, 1)
	air.set_gas(/datum/gas/nitrogen, 2)
	air.set_gas(/datum/gas/carbon_dioxide, 0.006)

	chat_client = new()
	chat_client.ckey = "unittestgasanalyzerdetails"
	var/datum/gas_analyzer_test_chat_holder/holder = new()
	holder.client = chat_client
	reader = new /datum/mind(chat_client.ckey)
	reader.current = holder

	atmos_scan(reader, sample, silent = TRUE, milla_turf_details = TRUE)

	var/list/payloads = SSchat.client_to_payloads[chat_client.ckey]
	TEST_ASSERT(length(payloads), "atmos_scan() sent nothing to the chat queue")
	var/datum/chat_payload/payload = payloads[length(payloads)]
	var/list/lines = splittext("[payload.content["html"]]", "<br>")
	var/list/gas_names = GAS_META[META_GAS_NAME]
	var/regex/percentage = regex(@"\(([0-9.]+) %\)")

	var/carbon_dioxide_line = find_gas_line(lines, gas_names[/datum/gas/carbon_dioxide])
	TEST_ASSERT(carbon_dioxide_line, "no carbon dioxide line with full details")
	TEST_ASSERT(percentage.Find(carbon_dioxide_line), "carbon dioxide at 0.2 % has no percentage: [carbon_dioxide_line]")

	var/oxygen_line = find_gas_line(lines, gas_names[/datum/gas/oxygen])
	TEST_ASSERT(oxygen_line && percentage.Find(oxygen_line), "no oxygen percentage: [oxygen_line]")
	TEST_ASSERT_EQUAL(percentage.group[1], "33.27", "oxygen percentage is not rounded to 0.01: [oxygen_line]")
