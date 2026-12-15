# Unit tests

Applies to `code/tests/`. The repo-wide rules are in the root [`AGENTS.md`](../../AGENTS.md).

## Layout

- One topic per file, `code/tests/test_<name>.dm`, flat in this folder. A file may hold several related tests.
- By default, add `#include "test_<name>.dm"` to [`unit_tests.dm`](unit_tests.dm) inside `#ifdef UNIT_TESTS`, keeping the list roughly alphabetical. CI (`tools/ci/unticked_files.py`) fails a test file that isn't included.
- The exception: a test that must also check every station map goes in a `#if defined(UNIT_TESTS) || defined(MAP_TESTS)` block instead, at the end of `unit_tests.dm`, with a comment saying why. Map tests boot each station with all its z-levels, so the test then runs once per station.
- A test is `/datum/unit_test/<name>/Run()`. Assert with the macros from [`_unit_test.dm`](_unit_test.dm): `TEST_ASSERT`, `TEST_ASSERT_EQUAL`, `TEST_ASSERT_NULL`, `TEST_FAIL` and the rest.
- A base type that holds shared setup for several tests and is not a test itself sets `abstract_type` to its own path; the runner skips abstract types (`valid_subtypesof()`).

## Writing a test

- Create atoms with `allocate(type, ...)`: it places them in the test area and deletes them when the test ends. It refuses to run after the create-and-destroy test (`TEST_CREATE_AND_DESTROY` priority).
- Leave no state behind: delete what you made with `new` yourself, restore any global, config or subsystem value you changed, and don't depend on another test's leftovers.
- A test that makes SQL queries or connections fail on purpose sets `causes_sql_errors = TRUE`: the runner's `sql_version` test fails CI on any SQL error since startup, and the var puts the database error counters back when the test is deleted, even after a failed assert. Before SQL work whose errors should count, such as reloading the state the test changed, call `end_sql_errors()`: it puts the counters back early, and errors after it stay. msk has no database, so only CI shows a missed one.
- Unit tests can't create a `/client`, and there is no mock client. To test code that holds client references, use stand-in datums with the same vars; see [`test_hard_delete_client_refs.dm`](test_hard_delete_client_refs.dm).
- Stand-in datums have no `Destroy()` that clears their links, so test objects linked to one another (a stand-in mob's `client`, a stand-in tgui's `user`) stay linked after `qdel()`. Set those links to `null` before the `qdel()` calls, or the `gc_failures` test reports them as failing to garbage collect.
- To prove no reference is left, compare `refcount(thing)` against a baseline taken before the code under test runs (same file).
- A bug fix should come with a test that fails without the fix.

## Running

- CI [builds with `-DUNIT_TESTS -DCIBUILDING`](../../.github/workflows/setup_build_artifact_unit_tests.yml), [starts MySQL and validates the migrations](../../.github/workflows/run_unit_tests.yml), then boots `test_tiny` against a fresh schema. [The CI runner](../../tools/ci/run_server.sh) checks `data/clean_run.lk`.
- For a local run, build from the repo root with `BUILD.cmd -DLOCAL_UNIT_TESTS` on Windows or `tools/build/build.sh -DLOCAL_UNIT_TESTS` on Linux. That flag enables both unit and map tests. Run the resulting `paradise.dmb` with DreamDaemon from the repo root in trusted mode using your local server configuration. The regular server target depends on the build and can replace a test build if launched without its defines.
- Read the fresh `data/test_run-*.log` for the outcome and runtime failures. A marker from an earlier run can still exist. The `dm-test` target used by `bin/test.cmd` omits `UNIT_TESTS` by default and checks a different marker path.
- CI builds map tests separately with [`-DMAP_TESTS`](../../.github/workflows/setup_build_artifact_station_tests.yml).
