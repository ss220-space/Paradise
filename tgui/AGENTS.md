# TGUI

Applies to `tgui/`. The repo-wide rules are in the root [`AGENTS.md`](../AGENTS.md). Commands and project layout are in [`README.md`](README.md).

## Toolchain

- Bun (package manager and test runner), Rspack (bundler, [`rspack.config.ts`](rspack.config.ts)), Biome ([`../biome.json`](../biome.json)), TypeScript, React.
- Components come from `tgui-core`; its storybook is at <https://tgstation.github.io/tgui-core/>. Use those components before writing new ones.
- UIs live in [`packages/tgui/interfaces/`](packages/tgui/interfaces/); the chat panel is in `packages/tgui-panel/`, the say box in `packages/tgui-say/`.
- Use [`dm-checks`](../.agents/skills/dm-checks/SKILL.md) for the CI checks. Keep formatting changes scoped to the files you edit. See the README for local commands.

## Rules

- Bundles in `tgui/public/` are build output and are ignored by git, except the few tracked `*.html` and `*.min.*` files there. Never commit a `*.bundle.js` or `*.bundle.css`.
- Ordinary React text rendering escapes strings from `ui_data()`. If a text field shows an entity such as `&#39;`, decode it at that display and render the result as text.
- The [chat panel](packages/tgui-panel/chat/renderer.tsx) inserts server messages as HTML, so the DM code must encode player text before sending it there. See the root guide for DM-side `ui_act()` validation and `ui_static_data()` rules.
