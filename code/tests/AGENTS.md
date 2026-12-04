# Unit tests

Applies to `code/tests/`. The repo-wide rules are in the root [`AGENTS.md`](../../AGENTS.md).

## Layout

- One topic per file, `code/tests/test_<name>.dm`, flat in this folder. A file may hold several related tests.
- Add `#include "test_<name>.dm"` to [`unit_tests.dm`](unit_tests.dm) inside `#ifdef UNIT_TESTS`, keeping the list roughly alphabetical. CI (`tools/ci/unticked_files.py`) fails a test file that isn't included.
- A test is `/datum/unit_test/<name>/Run()`. Assert with the macros from [`_unit_test.dm`](_unit_test.dm): `TEST_ASSERT`, `TEST_ASSERT_EQUAL`, `TEST_ASSERT_NULL`, `TEST_FAIL` and the rest.

## Writing a test

- Create atoms with `allocate(type, ...)`: it places them in the test area and deletes them when the test ends. It refuses to run after the create-and-destroy test (`TEST_CREATE_AND_DESTROY` priority).
- Leave no state behind: delete what you made with `new` yourself, restore any global, config or subsystem value you changed, and don't depend on another test's leftovers.
- Unit tests can't create a `/client`, and there is no mock client. To test code that holds client references, use stand-in datums with the same vars; see [`test_hard_delete_client_refs.dm`](test_hard_delete_client_refs.dm).
- To prove no reference is left, compare `refcount(thing)` against a baseline taken before the code under test runs (same file).
- A bug fix should come with a test that fails without the fix.

## Running

- CI builds with `-DUNIT_TESTS -DCIBUILDING` (`.github/workflows/setup_build_artifact_unit_tests.yml`), loads the `test_tiny` map, starts MariaDB with every migration, and runs the server (`.github/workflows/run_unit_tests.yml`, `tools/ci/run_server.sh`). The run passes when `data/clean_run.lk` exists.
- Locally: uncomment `LOCAL_UNIT_TESTS` in `code/_compile_options.dm`, build and start the server; results go to `data/test_run-[DATE].log`. Never commit `LOCAL_UNIT_TESTS` uncommented. The `tools/build/build.sh dm-test` target (`bin/test.cmd`) doesn't work today: it doesn't define `UNIT_TESTS` and looks for `data/logs/ci/clean_run.lk`, not `data/clean_run.lk`.
- Map tests are a separate build with `-DMAP_TESTS`.
