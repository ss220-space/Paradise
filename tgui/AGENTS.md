# TGUI

Applies to `tgui/`. The repo-wide rules are in the root [`AGENTS.md`](../AGENTS.md). Parts of [`README.md`](README.md) in this folder describe an older toolchain; where it disagrees with this file, trust this file and `package.json`.

## Toolchain

- Bun (package manager and test runner), Rspack (bundler, [`rspack.config.ts`](rspack.config.ts)), Biome ([`../biome.json`](../biome.json); CI runs `biome lint` only, so apply formatting yourself with `bun run tgui:fix`), TypeScript, React.
- Components come from `tgui-core`; its storybook is at <https://tgstation.github.io/tgui-core/>. Use those components before writing new ones.
- UIs live in [`packages/tgui/interfaces/`](packages/tgui/interfaces/); the chat panel is in `packages/tgui-panel/`, the say box in `packages/tgui-say/`.
- Commands, from the repo root: `tools/build/build.sh tgui` (build), `tools/build/build.sh tgui-dev` (dev server), `tools/build/build.sh tgui-lint tgui-test` (what CI runs: Biome lint, `tsc`, `bun test`). Windows wrappers are in `bin/` (`tgui-build.cmd`, `tgui-dev.cmd`).

## Rules

- Bundles in `tgui/public/` are build output and are ignored by git, except the few tracked `*.html` and `*.min.*` files there. Never commit a `*.bundle.js` or `*.bundle.css`.
- The UI is not a security boundary. Every `ui_act()` on the DM side calls `..()` first and stops if it returns `TRUE`, then checks the user's access and validates each `params` value (type, range, that a referenced object exists and is in reach), since any client script can send any action.
- Text sent to a UI through `ui_data()` is shown escaped by React. Don't build HTML from player text in TypeScript; if a display shows `&#39;`, decode it there, not in the DM input.
- The chat panel inserts server messages as HTML (`packages/tgui-panel/chat/renderer.tsx`). Encoding happens on the DM side; see the Security section of the root guide.
- `ui_data()` runs on every UI update; keep heavy, static lists in `ui_static_data()`.
