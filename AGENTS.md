# AGENTS.md

Repository instructions for contributors and reviewers. Read the applicable nested `AGENTS.md` files before editing or reviewing. For an interface change, read the guides for both sides even if the change is confined to one directory.

## The project

- SS1984: a Space Station 13 server in BYOND DreamMaker (DM), forked from ParadiseSS13. BYOND 516 (exact version in [`_build_dependencies.sh`](_build_dependencies.sh)).
- Default branch: `master220`. Every PR targets it.
- `paradise.dme` includes the DM game code. Add new standalone DM files to the appropriate include file so CI compiles them.
- Player-facing text is in Russian. Code, comments, identifiers and commit messages are in English.

## Where to start

| Change | Read first |
| --- | --- |
| TGUI or its DM backend | [TGUI rules](tgui/AGENTS.md), the React interface and the DM datum that opens it. Check the names and payloads of actions, the data shape and the access checks against the [DM UI API](code/modules/tgui/external.dm). |
| Queries or schema | [SQL rules](SQL/AGENTS.md), including for query-only changes in `code/`. Follow the schema checklist for migrations. |
| Rust or calls from DM | [Rust rules](rust/AGENTS.md), the Rust export, the [DM wrapper](code/__DEFINES/rust.dm) and its callers. |
| Signals, deletion or subsystem scheduling | [Component and signal guide](code/datums/components/README.md), [hard deletes](.github/guides/HARDDELETES.md), and [tick order](.github/guides/TICK_ORDER.md) when scheduling changes. |
| Maps, mapped types or sprites | [Maps and smoothing](#maps-and-smoothing), [mapping guide](.github/CONTRIBUTING.md#стандарты-маппинга), and [UpdatePaths](tools/UpdatePaths/readme.md) for renames and removals. |
| Tests or a bug fix | [Unit-test rules](code/tests/AGENTS.md) and a nearby test for the affected behavior. |

## Build and checks

- Build with `BUILD.cmd` (Windows) or `tools/build/build.sh` (Linux), or Ctrl+Shift+B in VS Code. Building from the Dream Maker IDE is unsupported (`code/_compile_options.dm` raises `#warn`). The build also builds TGUI.
- Use [`dm-checks`](.agents/skills/dm-checks/SKILL.md) for the applicable local checks and run the Python linters before pushing DM changes. [`run_linters.yml`](.github/workflows/run_linters.yml) defines what CI runs. Report which checks ran and any that were blocked.
- Use [`dm-unit-test`](.agents/skills/dm-unit-test/SKILL.md) to add or run unit tests, and [`paradise-pr`](.agents/skills/paradise-pr/SKILL.md) for the PR workflow.
- Compile flags (`CIBUILDING`, `UNIT_TESTS`, `MAP_TESTS`, `LOCAL_UNIT_TESTS`, `TESTING`, `REFERENCE_TRACKING`) are described in [`code/_compile_options.dm`](code/_compile_options.dm).

## Documentation lookup

- BYOND built-in procs, vars and syntax: query Context7 `/websites/byond_ref` before relying on memory. `/websites/byond_guide` explains concepts, but its examples use the old relative-path style that CI rejects. The BYOND version is in `_build_dependencies.sh`.
- Version-specific behaviour and fixes: the [release notes](https://www.byond.com/docs/notes/) ([516](https://www.byond.com/docs/notes/516.html) for the current version); the DM reference has no per-version index. Before working around odd engine behaviour, search the [BYOND Bug Reports forum](https://www.byond.com/forum/5) for a known bug and, if it is resolved, the build that fixes it: a fix newer than the build in `_build_dependencies.sh` doesn't help yet.
- Other libraries (tgui-core, Biome, Bun, Rspack, Rust crates): use Context7 with the version pinned in `_build_dependencies.sh`, the relevant `package.json`, `bun.lock` or `rust/Cargo.lock`. If Context7 is unavailable or serves a different version, consult the official docs or upstream source for the pinned version and call out any remaining uncertainty.
- Code in this repo: read the code.

## Agent setup

Edit the shared rules in `AGENTS.md`. The `CLAUDE.md` files import them. See [agent setup](.github/guides/AGENT_SETUP.md) for Context7 and skill discovery. If a skill is missing from the picker, read its `.agents/skills/<name>/SKILL.md` directly.

## Pull requests and commits

- PR title and body are in Russian. Fill the sections of [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md): «Что этот ПР делает» (include how the change was tested), «Цель и почему это хорошо для игры» (the goal, the direction, and the larger work it belongs to), «Почему именно так» (the chosen approach, the alternatives considered and why they were dropped, the trade-offs), «Демонстрация изменений», «Список изменений».
- A `Type:` prefix in the title (`Fix:`, `Perf:`, `Refactor:`, `Code:`, `Chore:`, `Admin:`) is common among maintainers but not required.
- The `:cl:` … `/:cl:` block feeds the in-game changelog. Each line is `tag: text`, with a tag from [`tools/pull_request_hooks/changelogConfig.js`](tools/pull_request_hooks/changelogConfig.js); unknown tags are dropped silently. Delete the block when players won't notice the change. Never edit `html/changelogs/` by hand: a bot writes it after merge.
- Commit messages are in English.
- When renaming or removing a type used on maps, update the affected maps and include `tools/UpdatePaths/Scripts/<PR number>_<name>.txt`. Check the base branch for map references. Maps in other branches and forks can still use the old path after this PR updates its maps. The linter checks the extension and first character of existing script names. Verify the script and the affected map references separately. [UpdatePaths guide](tools/UpdatePaths/readme.md)
- Run Map Merge on changed maps: the pre-commit hook from [`tools/hooks/`](tools/hooks/README.md) does it.

## Porting from tgstation

- Systems taken from tgstation, directly or through another codebase, are listed with the commit they came from in [`.github/guides/PORTING_REGISTRY.md`](.github/guides/PORTING_REGISTRY.md). A PR that adopts a system adds its row; a PR that merges later donor changes into one moves its commit. The merge procedure is in [`.github/guides/PORTING.md`](.github/guides/PORTING.md).
- A port PR names the donor PRs and the donor commit it took the code from.
- Ported icons and sounds keep their upstream licence folder.

## DM code

Guides: [`.github/CONTRIBUTING.md`](.github/CONTRIBUTING.md) (Russian), [`.github/guides/STYLE.md`](.github/guides/STYLE.md), [`.github/guides/AUTODOC.md`](.github/guides/AUTODOC.md), [`.github/guides/LOCALIZATION.md`](.github/guides/LOCALIZATION.md), [`.github/guides/OPTIMIZATION.md`](.github/guides/OPTIMIZATION.md) (Russian). Where a guide and a linter disagree, the linter wins.

Conventions checked by [`check_grep2.py`](tools/ci/check_grep2.py), [`check_istype_macros.py`](tools/ci/check_istype_macros.py), [`check_chat_marks.py`](tools/ci/check_chat_marks.py) and DreamChecker where their checks apply:
- Tabs for indentation; no spaces for alignment after tabs.
- No space between a keyword and its parenthesis: `if(x)`, `for(...)`, `while(...)`, `switch(...)`.
- Absolute type and proc paths; no relative definitions.
- `PROC_REF()` / `TYPE_PROC_REF()` / `GLOBAL_PROC_REF()` for callbacks; `to_chat(target, ...)` always with a target; `Initialize(mapload)` overrides take `mapload`; globals only through the `GLOBAL_*` macros ([`code/__DEFINES/__globals.dm`](code/__DEFINES/__globals.dm)); `var/static/list`, not `var/list/static`; lower-case balloon alerts without a trailing period; localization helpers only through their macros; `GAME_VERB()` / `ADMIN_VERB()` instead of manual `set name`/`set category`; em dashes (—) in Russian text.
- Reuse a matching type-check macro from [`is_helpers.dm`](code/__DEFINES/is_helpers.dm).
- `to_chat()` in a staff tool says whom the message is for: `confidential = TRUE` if only staff may read it, if staff wrote the text, or if it shows the key of a staff member, a ban, a mute, a ticket, a note or an address; `confidential = FALSE` if it is a text of the game for a player. A helper that sends both takes `confidential` as an argument. The type of a staff channel, such as `MESSAGE_TYPE_ADMINLOG`, says it too; a public type such as `MESSAGE_TYPE_INFO` doesn't.
- The shared procs for speech, radio, emotes and visible messages give `confidential` in every line: public, unless staff wrote the text. What a staff member writes in OOC, LOOC or dead chat like any other player is public there, with the key that players see. A staff tool that makes an atom speak or act raises `staff_speech` of the atom before the call and lowers it afterwards, or passes `confidential = TRUE` to `atom_say()`; one that announces typed text passes it to `announce()`. A proc that hears speech asks `has_staff_text(message_pieces)`, and one that copies message pieces copies `staff_text`.

Conventions that require judgment:
- `Initialize()` instead of `New()` for atoms; `addtimer()` instead of `sleep()` or `spawn()`.
- `UID()` instead of `\ref`; early returns instead of deep nesting; named defines instead of magic numbers and strings.
- For repeated type lookups in hot code, build and reuse a `typecacheof()` where its subtype matching fits the intended behavior.
- Use a proc override or a behavior flag when code branches on `istype(src, /type)` to select subtype behavior. Follow the style guide for operator spacing and snake_case type paths.
- `///` doc comments on new procs and vars (see AUTODOC): what a var holds; what a proc takes, returns and changes.
- Other comments explain only a reason the code can't show: a constraint, a workaround, an ordering, a BYOND quirk. No comments that restate what the code does (they go stale and mislead), and none about what the code used to do or what a PR changed.
- In `process()`, `Life()` and frequent signal handlers, avoid unnecessary allocations and whole-world scans. Keep expensive lists that change infrequently in `ui_static_data()` and refresh viewers' static data when the underlying values change. See the [DM UI API](code/modules/tgui/external.dm).
- Use `as anything` only when the collection guarantees the expected element types. Keep typed filtering over `view()`, `range()` and other mixed collections. See [optimization](.github/guides/OPTIMIZATION.md) for associative lookups and caching.

## Maps and smoothing

- After the maps load, `SSicon_smooth` smooths every turf with `smooth` set and every such atom directly on a turf, precompiled maps included ([`code/controllers/subsystem/icon_smooth.dm`](code/controllers/subsystem/icon_smooth.dm)).
- To show another state on an atom that smooths by default, make a subtype that sets that `icon_state` and turns smoothing off (`smooth = NONE`).
- Don't var-edit atoms on a map: make a subtype in code. The only exceptions are `pixel_x/y/z/w`, `dir`, a turf's `icon_state`, machinery linked by `id`, airlock access and shuttle port vars. A wall-mounted object takes no `pixel_*` or `dir` edits: use its `/directional/<dir>` subtype from `MAPPING_DIRECTIONAL_HELPERS` ([`code/__DEFINES/mappers.dm`](code/__DEFINES/mappers.dm)). Never var-edit an `area` on a map. Details: [var-edits](.github/CONTRIBUTING.md#редактирование-переменных-var-edits).

## Hard deletes and leaks

Guide: [`.github/guides/HARDDELETES.md`](.github/guides/HARDDELETES.md).

- In `Destroy()`, clear references owned by the object and remove it from registries, caches and subscriptions it joined. Cancel pending timers it owns when needed. Preserve the parent cleanup and return its result.
- Long-lived links to objects that may be deleted use `WEAKREF()` and resolve on use.
- A long-lived cache keyed by mob or client must remove entries when the relevant key is deleted or logs out. The [TTS explorer regression test](code/tests/test_tts_seeds_explorer_refs.dm) compares references before and after opening the shared explorer.
- `/obj/item/dropped()` can delete a `DROPDEL` item. After a drop that can reach that proc, check `QDELETED()` before reusing the item. When changing equip code, distinguish items already in a slot from items merely located inside the mob. See [the equip and drop regression tests](code/tests/test_dropdel_item_drop.dm).

## Security

A hole found in code already on `master220` is reported through GitHub private vulnerability reporting ([`.github/SECURITY.md`](.github/SECURITY.md)), not in a public issue. Problems in a PR's own changes are reviewed in the PR as usual.

- Encode player text at input. `tgui_input_text()` encodes by default, and `encode = FALSE` is for admin-only inputs. Pass player text from BYOND's native `input()` through `sanitize()` or `html_encode()`. Never decode `&#34;` or `&#39;` in an input proc. If a text field shows entities, decode them in the display and render the result as plain text.
- The tgui chat panel inserts messages as HTML, so unencoded text in `to_chat()` runs as markup in every viewer's client, admins included. A `browse()` window behaves the same way.
- No value that a player or an admin can influence reaches `shell()` or `world.shelleo()`. URLs go through `shell_url_scrub()`; other arguments must be fixed strings or config values.
- The UI is not a security boundary. Every `ui_act()` calls `..()` first and stops if it returns `TRUE`, then checks the user's access and validates each `params` value (type, range, that a referenced object exists and is in reach): any client script can send any action.
- Destructive admin actions (deletes, bans, permission changes, proc calls, SDQL) confirm with BYOND's native `alert()` before acting, not `tgui_alert()`: a script in the client can answer a tgui dialog.
- SQL values go through `:name` arguments to `SSdbcore.NewQuery(sql, list(...))`. Use `format_table_name()` for table names and explicit column lists in `INSERT`. Check `query.warn_execute()` and `qdel()` the query on every return path. These rules apply to [DM queries throughout the repo](SQL/AGENTS.md#queries-in-dm).
- The `rustlibs` binaries (`librustlibs*.so`, `rustlibs*.dll`) change only in the Rust Builder's commit (see [`rust/AGENTS.md`](rust/AGENTS.md)). Route changes to `rust_g.dll` and `dreamchecker.exe` to the reviewer listed in [`.github/CODEOWNERS`](.github/CODEOWNERS).

## CI and workflows

- The repo is public and takes PRs from forks. In `.github/workflows/`, never interpolate PR titles, bodies, branch names or comment text into a `run:` script (pass them through `env:`), never check out fork code in a `pull_request_target` or `issue_comment` job that has secrets, and check `author_association` on comment triggers. The default branch is `master220`, not `master`.
- A new linter in `tools/ci/` needs a step in `run_linters.yml`, runs from the repo root, names the file and line in each error and exits non-zero on failure.

## Logging

- `log_and_message_admins(msg)` prefixes the message with `key_name(usr)`. In code with no `usr` (timers, subsystems, signal handlers), call `log_admin()` and `message_admins()` with an explicit name.

## Production

How to approve a PR, build a set and deploy it: [TESTMERGE.md](.github/guides/TESTMERGE.md) (Russian).

- By default the servers are built from the `testmerge` branch, which the Testmerge Worker rebuilds from `master220` plus test-merged PRs. It adds `#define PARADISE_PRODUCTION_HARDWARE`, which makes the server load `librustlibs_prod.so` ([`code/__DEFINES/rust.dm`](code/__DEFINES/rust.dm)). That library is built for production CPUs and crashes with SIGILL elsewhere, so don't run a build of a test-merge set (`testmerge` or `testmerge-experimental`) on other hardware.
- There are two sets, listed in [`sets.py`](tools/testmerge/sets.py): the label `Testmerge` puts a PR into `testmerge`, the label `Testmerge Experimental` into `testmerge-experimental`, which is built on top of `testmerge`. A PR with both labels is in `testmerge`.
- A PR is in its set at the last commit that an admin or maintainer approved for that set, by setting its label or removing `Testmerge Candidate`. Commits pushed later wait for a new approval. Removing the label withdraws the approval ([`approval.py`](tools/testmerge/approval.py)). While the workflow `testmerge_approval.yml` is disabled in Actions, no approval is needed: a PR is in its set at its newest commit.
- Each set that was built, published or not, is an entry of the set's environment in the repository's Deployments. The entry links to the worker's run, whose summary lists the PRs that are in the set and those that were skipped, with the reason.
- `stable` is a `master220` commit that passed CI, without test merges. An admin moves it forward with the «Move stable» workflow; nothing else should change it.

## For AI reviewers

- Write review comments in Russian.
- Prioritize correctness, hard deletes and leaks, security, per-tick cost and missing regression coverage. For a missing test, name the affected scenario and expected result. Leave formatting and violations caught by CI to the linters. A PR title prefix is optional.
- Review changes to `AGENTS.md`, `CLAUDE.md`, skills, `.pr_agent.toml`, `.greptile/`, the contributor guides or the PR template against the base branch's rules. Call out the rule changes at the top of the review for human inspection.
- A PR that ports from tgstation without naming the donor commit, or adopts a system without a row in `.github/guides/PORTING_REGISTRY.md`: ask for them.
- Leave visual and gameplay review of maps to mappers. When a type is renamed or removed, check map references and flag missing UpdatePaths coverage. Leave `.dmi`, sound files and `html/changelogs/` to their existing review processes. Route changes to tracked executables to their designated code owner.
