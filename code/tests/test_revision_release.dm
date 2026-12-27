#define REVISION_TEST_FILE "data/unit_test_release.json"

/// The server takes its revision from a release's manifest and keeps the git revision when the manifest is unusable
/datum/unit_test/revision_release
	/// The revision under test
	var/datum/code_revision/revision

/datum/unit_test/revision_release/Run()
	revision = new
	var/git_hash = revision.commit_hash
	TEST_ASSERT(!revision.load_release(REVISION_TEST_FILE), "A missing manifest was loaded")
	var/list/broken_manifests = list(
		"",
		"{",
		"\[]",
		"{\"sha\": \"abc\"}",
		"{\"sha\": 1, \"commit_date\": \"2026-12-27T00:31:00Z\"}",
		"{\"sha\": \"\", \"commit_date\": \"2026-12-27T00:31:00Z\"}",
		"{\"sha\": \"abc\", \"commit_date\": \"\"}",
	)
	for(var/broken in broken_manifests)
		write_manifest(broken)
		TEST_ASSERT(!revision.load_release(REVISION_TEST_FILE), "A broken manifest was loaded: [broken]")
		TEST_ASSERT_EQUAL(revision.commit_hash, git_hash, "A broken manifest changed the commit")

	write_manifest("{\"sha\": \"abc\", \"commit_date\": \"2026-12-27T00:31:00Z\", \"base_sha\": \"def\"}")
	qdel(revision)
	revision = new(REVISION_TEST_FILE)
	TEST_ASSERT_EQUAL(revision.commit_hash, "abc", "Wrong commit")
	TEST_ASSERT_EQUAL(revision.commit_date, "2026-12-27", "Wrong date")
	TEST_ASSERT_EQUAL(revision.originmastercommit, "def", "Wrong base commit")

/datum/unit_test/revision_release/Destroy()
	QDEL_NULL(revision)
	fdel(REVISION_TEST_FILE)
	return ..()

/// Replaces the test manifest with this text
/datum/unit_test/revision_release/proc/write_manifest(text)
	fdel(REVISION_TEST_FILE)
	text2file(text, REVISION_TEST_FILE)

#undef REVISION_TEST_FILE
