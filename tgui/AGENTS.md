# TGUI

Applies to `tgui/`. The repo-wide rules are in the root [`AGENTS.md`](../AGENTS.md). Commands and project layout are in [`README.md`](README.md).

## Toolchain

- Bun (package manager and test runner), Rspack (bundler, [`rspack.config.ts`](rspack.config.ts)), Biome ([`../biome.json`](../biome.json); CI runs `biome lint` only, so apply formatting yourself with `bun run tgui:fix`), TypeScript, React.
- Components come from `tgui-core`; its storybook is at <https://tgstation.github.io/tgui-core/>. Use those components before writing new ones.
- UIs live in [`packages/tgui/interfaces/`](packages/tgui/interfaces/); the chat panel is in `packages/tgui-panel/`, the say box in `packages/tgui-say/`.
- Before pushing: `tools/build/build.sh tgui-lint tgui-test` (what CI runs); other commands are in the README.

## Rules

- Bundles in `tgui/public/` are build output and are ignored by git, except the few tracked `*.html` and `*.min.*` files there. Never commit a `*.bundle.js` or `*.bundle.css`.
- Text sent to a UI through `ui_data()` is shown escaped by React. Don't build HTML from player text in TypeScript; if a display shows `&#39;`, decode it there, not in the DM input.
- The chat panel inserts server messages as HTML (`packages/tgui-panel/chat/renderer.tsx`). Encoding happens on the DM side. The DM-side rules (`ui_act()` validation, `ui_static_data()`) are in the root guide, so they apply to `.dm` files.
