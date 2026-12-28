/// Checks that `enqueue()` keeps queued ticker subsystems ahead of normal ones and orders tickers by priority.
/datum/unit_test/subsystem_queue_order

/datum/unit_test/subsystem_queue_order/Run()
	// No sleep between swapping the queue out and restoring it, so the MC can't fire on the test queue.
	var/datum/controller/subsystem/old_head = Master.queue_head
	var/datum/controller/subsystem/old_tail = Master.queue_tail
	var/old_count = Master.queue_priority_count
	var/old_count_bg = Master.queue_priority_count_bg
	Master.queue_head = null
	Master.queue_tail = null

	var/datum/controller/subsystem/ticker_low = new()
	ticker_low.name = "ticker_low"
	ticker_low.ss_flags = SS_TICKER
	ticker_low.priority = 10
	var/datum/controller/subsystem/normal_high = new()
	normal_high.name = "normal_high"
	normal_high.ss_flags = NONE
	normal_high.priority = 100
	var/datum/controller/subsystem/ticker_high = new()
	ticker_high.name = "ticker_high"
	ticker_high.ss_flags = SS_TICKER
	ticker_high.priority = 50
	var/datum/controller/subsystem/bg_ticker = new()
	bg_ticker.name = "bg_ticker"
	bg_ticker.ss_flags = SS_TICKER|SS_BACKGROUND
	bg_ticker.priority = 300
	var/datum/controller/subsystem/background = new()
	background.name = "background"
	background.ss_flags = SS_BACKGROUND
	background.priority = 200

	var/list/order = list()
	var/tail_name
	var/caught_error
	// A runtime here must not skip the restore below, or the live queue would stay swapped out.
	try
		ticker_low.enqueue()
		bg_ticker.enqueue()
		normal_high.enqueue()
		background.enqueue()
		ticker_high.enqueue()
		for(var/datum/controller/subsystem/queue_node = Master.queue_head; queue_node; queue_node = queue_node.queue_next)
			order += queue_node.name
			if(length(order) > 5)
				break
		tail_name = Master.queue_tail?.name
	catch(var/exception/caught)
		caught_error = "[caught]"

	var/list/test_subsystems = list(ticker_low, normal_high, ticker_high, bg_ticker, background)
	// dequeue() leaves the removed node's own links, and the fakes would keep each other from being collected.
	for(var/datum/controller/subsystem/test_subsystem as anything in test_subsystems)
		test_subsystem.queue_next = null
		test_subsystem.queue_prev = null
	QDEL_LIST_CONTENTS(test_subsystems)
	Master.queue_head = old_head
	Master.queue_tail = old_tail
	Master.queue_priority_count = old_count
	Master.queue_priority_count_bg = old_count_bg

	if(caught_error)
		TEST_FAIL("enqueue raised: [caught_error]")
		return
	TEST_ASSERT_EQUAL(jointext(order, ", "), "ticker_high, ticker_low, normal_high, bg_ticker, background", "wrong subsystem queue order")
	TEST_ASSERT_EQUAL(tail_name, "background", "wrong subsystem at the queue tail")
