/// Stands in for a `/client`, which unit tests cannot create.
/datum/callback_client_standin
	/// How many HTTP responses this stand-in has received.
	var/responses = 0

/// Receives the response of the test's fake HTTP request.
/datum/callback_client_standin/proc/on_response(datum/http_response/response)
	responses++

/// The geoip lookup's HTTP callback must not hold the client: ip-api can take up to the request timeout to answer.
/datum/unit_test/geoip_callback_client_ref/Run()
	var/datum/callback_client_standin/owner = allocate(/datum/callback_client_standin)
	var/baseline = refcount(owner)
	var/datum/geoip_data/geoip = allocate(/datum/geoip_data)

	var/datum/callback/callback = geoip.make_response_callback(owner)
	TEST_ASSERT_EQUAL(refcount(owner), baseline, "the geoip callback holds a reference to the client")
	var/datum/weakref/client_ref = callback.arguments[1]
	TEST_ASSERT(istype(client_ref), "the geoip callback's first argument is not a weakref")
	TEST_ASSERT_EQUAL(client_ref.resolve(), owner, "the geoip callback's weakref does not resolve to the client")

/// A response for a client that left must fill the record and stop before the per-client part.
/datum/unit_test/geoip_response_client_gone/Run()
	var/datum/callback_client_standin/owner = allocate(/datum/callback_client_standin)
	var/datum/geoip_data/geoip = allocate(/datum/geoip_data)
	var/datum/weakref/client_ref = WEAKREF(owner)
	qdel(owner)
	var/datum/http_response/response = allocate(/datum/http_response)
	response.status_code = 200
	response.body = json_encode(list("status" = "success", "country" = "Testland", "isp" = "Test ISP", "query" = "192.0.2.1"))

	geoip.on_geoip_response(client_ref, response)
	TEST_ASSERT_EQUAL(geoip.status, "updated", "the response for a client that left was not recorded")
	TEST_ASSERT_EQUAL(geoip.country, "Testland", "the response's fields were not read")

/datum/unit_test/http_finished_request_dropped
	/// SShttp's request list before the test, put back in `Destroy()` because a failed assert returns early.
	var/list/saved_requests
	/// SShttp's logging switch before the test.
	var/saved_logging
	/// SShttp's current run before the test, which a pass paused by the MC resumes from.
	var/list/saved_run
	/// SShttp's index into `saved_run` before the test.
	var/saved_index

/datum/unit_test/http_finished_request_dropped/Destroy()
	if(saved_requests)
		SShttp.active_async_requests = saved_requests
		SShttp.logging_enabled = saved_logging
		SShttp.current_run = saved_run
		SShttp.current_index = saved_index
	return ..()

/// SShttp must not keep a finished request in its current run, whose callback holds its arguments,
/// and a paused pass must still answer every request once.
/// Outside the MC the subsystem is not running, so `fire()` pauses after each logged-off request.
/datum/unit_test/http_finished_request_dropped/Run()
	var/datum/callback_client_standin/owner = allocate(/datum/callback_client_standin)
	var/datum/callback_client_standin/other = allocate(/datum/callback_client_standin)
	var/datum/http_request/request = allocate(/datum/http_request)
	request.cb = CALLBACK(owner, TYPE_PROC_REF(/datum/callback_client_standin, on_response))
	var/datum/http_request/other_request = allocate(/datum/http_request)
	other_request.cb = CALLBACK(other, TYPE_PROC_REF(/datum/callback_client_standin, on_response))

	saved_requests = SShttp.active_async_requests
	saved_logging = SShttp.logging_enabled
	saved_run = SShttp.current_run
	saved_index = SShttp.current_index
	SShttp.logging_enabled = FALSE
	SShttp.active_async_requests = list(request, other_request)
	SShttp.fire(FALSE)
	TEST_ASSERT_EQUAL(owner.responses, 1, "the first request was not answered once")
	TEST_ASSERT(!(request in SShttp.current_run), "SShttp's current run keeps the finished request")
	SShttp.fire(TRUE)
	TEST_ASSERT_EQUAL(owner.responses, 1, "the resumed pass answered the first request again")
	TEST_ASSERT_EQUAL(other.responses, 1, "the resumed pass did not answer the second request once")
	TEST_ASSERT(!length(SShttp.active_async_requests), "a finished request is still in SShttp's request list")
	TEST_ASSERT(!(other_request in SShttp.current_run), "SShttp's current run keeps the second finished request")

/// The asset preload timer must belong to the client, so deleting the client removes it.
/datum/unit_test/asset_preload_timer_owner/Run()
	var/datum/callback_client_standin/owner = allocate(/datum/callback_client_standin)
	var/timer_id = queue_asset_preload(owner, 1 MINUTES)
	TEST_ASSERT_NOTNULL(timeleft(timer_id), "the asset preload timer was not queued")
	qdel(owner)
	var/time_left = timeleft(timer_id)
	if(!isnull(time_left))
		deltimer(timer_id)
	TEST_ASSERT_NULL(time_left, "the asset preload timer outlives the deleted client")
