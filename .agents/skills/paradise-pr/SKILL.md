---
name: paradise-pr
description: Use when opening or updating a pull request in this repo, writing or fixing a PR title, body or changelog block, or getting a branch ready to push ("open a PR", "write the PR description", "add a changelog", "prepare this for review"). Not for running the checks themselves (use dm-checks) and not for commit messages, which are plain English.
---

# Pull request

The rules (Russian title and body, template sections, the `:cl:` block, UpdatePaths, Map Merge, `master220`) are in the root `AGENTS.md`, section "Pull requests and commits"; read it first. This is the order of work and what that section doesn't cover.

## Before pushing

1. Run the checks: load `dm-checks`.
2. An UpdatePaths script needs the PR number: open the PR first, then add the script.
3. Map Merge runs from the pre-commit hook once installed: `tools/hooks/Install.bat` (Windows) or `tools/hooks/install.sh`.

## Title

Add `[IDB IGNORE]` or `[MDB IGNORE]` to switch off IconDiffBot2 or MapDiffBot2, and `[DNM]` for a PR that must not be merged yet (AI reviewers skip it too).

## Body

Copy `.github/PULL_REQUEST_TEMPLATE.md` and write under each heading, above its comments:

- «Что этот ПР делает»: for a bug fix, the report link or the steps to reproduce.
- «Почему именно так»: name at least one alternative you considered and why you dropped it, or say there was none for a trivial change; reviewers judge the approach from this.
- A port from tgstation, directly or through another codebase: in «Почему именно так», the donor PRs and the donor commit the code was taken at; add or update its row in `.github/guides/PORTING_REGISTRY.md` ([porting guide](../../../.github/guides/PORTING.md)).
- «Демонстрация изменений»: screenshots or video inside the `<details>` block when sprites, maps or UI change; otherwise say none are needed.
- «Список изменений»: check each tag against `tools/pull_request_hooks/changelogConfig.js`.

## After opening

The `greptile` label can start an external review, as can a direct mention of the bot. Surface Qodo's suggestion or recommend the second review when the change touches security, SQL or per-tick code. Apply the label or post the mention only if the user requested that review. Check each finding against the code before making changes.
