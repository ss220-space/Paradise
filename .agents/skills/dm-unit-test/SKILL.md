---
name: dm-unit-test
description: Use when adding or changing a unit test under code/tests, when a bug fix needs a regression test, or when a test fails and needs running locally ("write a test for this", "add a unit test", "the unit tests failed in CI"). Not for the linters (use dm-checks).
---

# Unit test

Read `code/tests/AGENTS.md` first: it holds the rules (layout, `allocate()`, no leftover state, `causes_sql_errors` for tests that make SQL fail, client stand-ins, `refcount()` baselines) and how tests run locally and in CI. This is the order of work.

1. Write the test as its "Layout" and "Writing a test" sections say, including the `#include` in `code/tests/unit_tests.dm`.
2. For a bug fix, verify that the regression test fails on the previous behavior and passes with the fix. Use an isolated checkout for the baseline if reverting would disturb other edits.
3. Use the local build flags in the "Running" section and read the fresh test log.
4. For a CI failure, open the failed `run_unit_tests.yml` job. The log names the test and the assertion.
