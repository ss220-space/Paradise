---
name: dm-unit-test
description: Use when adding or changing a unit test under code/tests, when a bug fix needs a regression test, or when a test fails and needs running locally ("write a test for this", "add a unit test", "the unit tests failed in CI"). Not for the linters (use dm-checks).
---

# Unit test

Read `code/tests/AGENTS.md` first: it holds the rules (layout, `allocate()`, no leftover state, client stand-ins, `refcount()` baselines) and how tests run locally and in CI. This is the order of work.

1. Write the test as its "Layout" and "Writing a test" sections say, including the `#include` in `code/tests/unit_tests.dm`.
2. For a bug fix: revert the fix, run the test and see it fail; restore the fix and see it pass.
3. Run it locally as its "Running" section says, and read the log it names.
4. Before committing: `git diff code/_compile_options.dm` shows no `LOCAL_UNIT_TESTS` change.
5. A CI failure: open the failed `run_unit_tests.yml` job; the log names the test and the assert.
