/// SSair runs atmos machines from the last in its list to the first, each once per pass, and a pass that pauses
/// mid-list resumes at the next machine. Null entries and machines that return PROCESS_KILL leave the list.
/datum/unit_test/air_machinery_order
	/// Machine ids in the order process_atmos() reached them.
	var/list/calls

/datum/unit_test/air_machinery_order/Run()
	var/list/machines = list()
	var/list/expected = list()
	for(var/id in 1 to 30)
		machines += new /datum/air_machinery_order_logger(src, id, id == 11)
		if(id == 20)
			machines.len++
	for(var/id in 30 to 1 step -1)
		expected += id
	var/datum/air_machinery_order_logger/killed = machines[11]

	for(var/forced_pause in list(FALSE, TRUE))
		var/label = forced_pause ? "with a pause at every tick check" : "without a pause"
		var/list/machinery = machines.Copy()
		calls = list()
		var/list/run_result = run_pass(machinery, forced_pause)
		var/fires = run_result[1]
		var/first_fire_calls = run_result[2]
		var/left_in_currentrun = run_result[3]

		TEST_ASSERT_EQUAL(jointext(calls, ","), jointext(expected, ","), "machine call order [label]")
		TEST_ASSERT_EQUAL(left_in_currentrun, 0, "SSair.currentrun length after the pass [label]")
		TEST_ASSERT(!(null in machinery), "a null entry stayed in atmos_machinery [label]")
		TEST_ASSERT(!(killed in machinery), "a machine that returned PROCESS_KILL stayed in atmos_machinery [label]")
		TEST_ASSERT_EQUAL(length(machinery), 29, "atmos_machinery length after the pass [label]")
		if(forced_pause)
			// 31 entries, a tick check after every 8th from the end and one after the last: pauses after entries 24, 16 and 8
			// and at the end, then one more fire finds the list empty.
			TEST_ASSERT_EQUAL(first_fire_calls, 8, "machines run before the first pause")
			TEST_ASSERT_EQUAL(fires, 5, "fires for a pass with a pause at every tick check")
		else
			TEST_ASSERT_EQUAL(fires, 1, "fires for a pass without a pause")

/// Runs one machinery pass over `machinery` on SSair, fired again while it pauses, with nothing else of SSair touched.
/// Returns list(fires, machines run in the first fire, length of SSair.currentrun afterwards).
/datum/unit_test/air_machinery_order/proc/run_pass(list/machinery, forced_pause)
	var/list/old_machinery = SSair.atmos_machinery
	var/list/old_currentrun = SSair.currentrun
	var/old_state = SSair.state
	var/old_was_paused = SSair.was_paused
	var/old_ticklimit = Master.current_ticklimit

	SSair.atmos_machinery = machinery
	Master.current_ticklimit = forced_pause ? -1 : INFINITY
	SSair.state = SS_RUNNING
	SSair.process_atmos_machinery(FALSE)
	var/fires = 1
	var/first_fire_calls = length(calls)
	while(SSair.state == SS_PAUSED && fires < 100)
		SSair.state = SS_RUNNING
		SSair.process_atmos_machinery(TRUE)
		fires++
	var/left_in_currentrun = length(SSair.currentrun)

	SSair.atmos_machinery = old_machinery
	SSair.currentrun = old_currentrun
	SSair.state = old_state
	SSair.was_paused = old_was_paused
	Master.current_ticklimit = old_ticklimit
	return list(fires, first_fire_calls, left_in_currentrun)

/// Stands in for an atmos machine and logs its id into the test's call list.
/datum/air_machinery_order_logger
	/// The test whose `calls` list process_atmos() appends to
	var/datum/unit_test/air_machinery_order/test
	/// This logger's number, 1 to 30, in the order the test built the list
	var/id
	/// TRUE when process_atmos() returns PROCESS_KILL
	var/kill

/datum/air_machinery_order_logger/New(datum/unit_test/air_machinery_order/test, id, kill)
	src.test = test
	src.id = id
	src.kill = kill

/// Logs its id in the test's list of calls; asks to be removed when `kill` is set.
/datum/air_machinery_order_logger/proc/process_atmos(seconds)
	test.calls += id
	if(kill)
		return PROCESS_KILL
