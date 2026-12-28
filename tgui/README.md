# tgui

## Introduction

tgui is a robust user interface framework of /tg/station.

tgui is very different from most UIs you will encounter in BYOND programming.
It is heavily reliant on Javascript and web technologies as opposed to DM.
If you are familiar with NanoUI (a library which can be found on almost
every other SS13 codebase), tgui should be fairly easy to pick up.

## Learn tgui

People come to tgui from different backgrounds and with different
learning styles. Whether you prefer a more theoretical or a practical
approach, we hope you’ll find this section helpful.

### Practical Tutorial

If you are completely new to frontend and prefer to **learn by doing**,
start with our [practical tutorial](docs/tutorial-and-examples.md).

### Guides

This project uses React. Take your time to read the guide:

- [React guide](https://react.dev/learn)

Components come from [tgui-core](https://tgstation.github.io/tgui-core/); check its storybook before writing a new one.

## Pre-requisites

- [Git Bash](https://git-scm.com/downloads) or another POSIX shell on Windows (optional; `bin/*.cmd` wrappers work from `cmd`).
- Nothing else: the build script uses `bun` from `PATH`, or installs the version pinned in `_build_dependencies.sh`, then installs the packages from `bun.lock`.

## Usage

Run these from the repo root. On Windows, `bin/tgui-build.cmd` and `bin/tgui-dev.cmd` wrap the first two.

- `tools/build/build.sh tgui` — build the bundles into `tgui/public/` (Rspack).
- `tools/build/build.sh tgui-dev` — start the development server, which rebuilds on change and hot-reloads open tgui windows. Pass `--reload` to reload the windows once and exit.
- `tools/build/build.sh --ci lint tgui-test` — what CI runs: Biome lint, `tsc` and `bun test`.
- `bun run tgui:fix` (repo root) — apply Biome formatting and fixes, including unsafe ones (`--unsafe`): review the diff. CI doesn't check formatting.
- `tools/build/build.sh tgui-analyze` — open the bundle size analyzer.
- `tools/build/build.sh tgui-clean` — remove `node_modules`, build output and caches.

A full game build (`tools/build/build.sh`, `BUILD.cmd`) builds tgui too.

> The bundles in `tgui/public/` are build output and are ignored by git. Never commit a `*.bundle.js` or `*.bundle.css`.

## Troubleshooting

**Development server isn't attaching to the game**
Make sure that you have a tgui window open before you run the dev server. Then,
once it's running, you may need to press F5 to refresh the page.

**Development server doesn't find my BYOND cache!**

This happens if your Documents folder in Windows has a custom location, for
example in `E:\Libraries\Documents`. Development server tries its best to find
this non-standard location (searches for a Windows Registry key), but it can
fail. You have to run the dev server with an additional environmental
variable, with a full path to BYOND cache.

```
BYOND_CACHE="E:/Libraries/Documents/BYOND/cache"
```

**The build errors out with cryptic messages after a dependency update**

Run `tools/build/build.sh tgui-clean` and build again.

## Browser Developer Tools

WebView2 is chromium based, so you can access the dev tools much easier than its
predecessor. Simply go to debug tab in your stat panel and click "Allow Browser
Inspection". You can then f12 to open the standard chrome dev tools.

## Developer Tools

When developing with `tgui-dev-server`, you will have access to certain
development only features.

**Debug Logs.**
The development server prints debug logs and time spent on rendering. Use this information to optimize your
code, and try to keep re-renders below 16ms.

**Kitchen Sink.**
Press `F12` to open the KitchenSink interface. This interface is a
playground to test various tgui components.

**Layout Debugger.**
Press `F11` to toggle the _layout debugger_. It will show outlines of
all tgui elements, which makes it easy to understand how everything comes
together, and can reveal certain layout bugs which are not normally visible.

## Project Structure

- `/packages` - Each folder here is a self-contained package (Bun workspace): `tgui` (interfaces), `tgui-panel` (chat and stat panel), `tgui-say` (say box), `tgui-dev-server`, `tgfont` (icon font) and others.
- `/packages/common` - Helper functions
- `/packages/tgui/index.tsx` - Application entry point.
- `/packages/tgui/components` - Basic UI building blocks.
- `/packages/tgui/interfaces` - Actual in-game interfaces.
  Interface takes data via the `state` prop and outputs an html-like stucture,
  which you can build using existing UI components.
- `/packages/tgui/layouts` - Root level UI components, that affect the final
  look and feel of the browser window. They usually hold various window
  elements, like the titlebar and resize handlers, and control the UI theme.
- `/packages/tgui/routes.tsx` - This is where tgui decides which interface to
  pull and render.
- `/packages/tgui/styles/main.scss` - CSS entry point.
- `/packages/tgui/styles/functions.scss` - Useful SASS functions.
  Stuff like `lighten`, `darken`, `luminance` are defined here.
- `/packages/tgui/styles/components` - CSS classes which are used
  in UI components. These stylesheets closely follow the
  [BEM](https://en.bem.info/methodology/) methodology.
- `/packages/tgui/styles/interfaces` - Custom stylesheets for your interfaces.
  Add stylesheets here if you really need a fine control over your UI styles.
- `/packages/tgui/styles/layouts` - Layout-related styles.
- `/packages/tgui/styles/themes` - Contains all the various themes you can
  use in tgui.

## Component Reference

See: [Component Reference](docs/component-reference.md).

## License

Source code is covered by /tg/station's parent license - **AGPL-3.0**
(see the main [README](../README.md)), unless otherwise indicated.

Some files are annotated with a copyright header, which explicitly states
the copyright holder and license of the file. Most of the core tgui
source code is available under the **MIT** license.

The Authors retain all copyright to their respective work here submitted.
