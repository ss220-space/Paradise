---
name: dm-checks
description: Use when about to push or open a PR in this repo, after changing DM, TGUI, JSON, map or icon files, or when CI's "Run Linters" job failed and you want to reproduce it locally ("run the linters", "check before push", "why did CI fail"). Not for unit tests (use dm-unit-test) and not for writing the PR text (use paradise-pr).
---

# Run CI's checks locally

The checks are the steps of `.github/workflows/run_linters.yml`; that file is the source of truth. Run everything from the repo root. PRs regularly fail CI on a linter nobody ran locally.

## Python linters

Python 3.13, as in CI. Once: `pip install -r tools/requirements.txt` (`avulto` and `pygit2` come from it; three linters fail to import without them). Where the interpreter is `python3`, as on most Linux systems, set `PY=python3` before the loop.

Run the Python steps from the workflow in Bash or Git Bash. These commands use simple arguments, with `.` in place of `${GITHUB_WORKSPACE}`.

```bash
(
	python_bin=${PY:-python}
	commands=$(grep -oE 'python tools/ci/[A-Za-z0-9_]+\.py[^"]*' .github/workflows/run_linters.yml) || exit 1
	out=$(mktemp) || exit 1
	trap 'rm -f -- "$out"' EXIT

	failed=0
	while IFS= read -r cmd; do
		cmd=${cmd//'${GITHUB_WORKSPACE}'/.}
		read -r -a args <<< "$cmd"
		if ! "$python_bin" "${args[@]:1}" >"$out" 2>&1; then
			printf 'FAILED: %s\n' "$cmd"
			tail -n 20 "$out"
			failed=1
		fi
	done <<< "$commands"
	exit "$failed"
)
```

Exit code zero means every Python linter passed. A failing linter still allows the remaining linters to run.

## Other steps, when the change touches them

- JSON files: `bash tools/ci/check_json.sh`.
- `html/changelogs/`: the branch must not touch it; a bot writes it after merge. Check that `git diff --stat origin/master220...HEAD -- html/changelogs` and `git status --porcelain html/changelogs` print nothing. Don't run `tools/ci/check_changelogs.sh` locally: it compiles any yml there into `html/changelogs/archive/` and deletes the yml.
- Maps (`.dmm`, `tools/maplint/`, `tools/mapmerge2/`): `tools/bootstrap/python -m mapmerge2.dmm_test` and `tools/bootstrap/python -m tools.maplint.source`.
- Icons (`.dmi`): `tools/bootstrap/python -m dmi.test`.
- TGUI: `tools/build/build.sh --ci lint tgui-test` (Biome lint, `tsc`, `bun test`). On Windows use Git Bash or `tools\build\build.bat --ci lint tgui-test` from the repo root. Format changed files as needed.

## DreamChecker

- Linux: `bash tools/ci/install_dreamchecker.sh` downloads the version CI uses (`SPACEMANDMM_TAG` in `_build_dependencies.sh`) to `~/dreamchecker`. Windows: the tracked `dreamchecker.exe` in the repo root.
- Run it from the repo root; it reads `SpacemanDMM.toml`.
- It doesn't see `code/tests/`: those files sit behind `#ifdef UNIT_TESTS`, and only the unit-test build compiles them.

## Compile

- `tools/build/build.sh` (Linux) or `BUILD.cmd` (Windows) compiles DM and TGUI. Never build from the Dream Maker IDE.
- CI also compiles with OpenDream (`DMCompiler paradise.dme --suppress-unimplemented --define=CIBUILDING`), so code BYOND accepts can still fail there.

## Report

List each failing check with its file and line, fix them, and run the failed checks again before pushing.
