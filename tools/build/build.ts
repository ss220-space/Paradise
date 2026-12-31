#!/usr/bin/env node

/**
 * Build script for /tg/station 13 codebase.
 *
 * This script uses Juke Build, read the docs here:
 * https://github.com/stylemistake/juke-build
 */

import fs from 'node:fs';
import Bun from 'bun';
import Juke from './juke/index.js';
import { bun } from './lib/bun';
import {
  DreamDaemon,
  DreamMaker,
  getDmIdentity,
  NamedVersionFile,
} from './lib/byond';
import { downloadFile } from './lib/download';
import { formatDeps } from './lib/helpers';
import { prependDefines } from './lib/tgs';

export const TGS_MODE = process.env.CBT_BUILD_MODE === 'TGS';

/**
 * Fails when a running DreamDaemon holds a build output (Windows locks open
 * files), the same check DreamMaker() makes on the files it writes.
 */
function assertOutputNotLocked(name: string): void {
  try {
    fs.closeSync(fs.openSync(name, 'r+'));
  } catch (err: unknown) {
    const code =
      err && typeof err === 'object' && 'code' in err ? err.code : undefined;
    if (code === 'EBUSY') {
      Juke.logger.error(`File '${name}' is locked by the DreamDaemon process.`);
      Juke.logger.error('Stop the currently running server and try again.');
      throw new Juke.ExitCode(1);
    }
  }
}

/**
 * Puts a finished build output in place with a single rename, so a server
 * that starts during a build reads either the old file or the new one,
 * never a missing or half-written one.
 */
function replaceBuildOutput(from: string, to: string): void {
  try {
    fs.renameSync(from, to);
  } catch (err: unknown) {
    const code =
      err && typeof err === 'object' && 'code' in err ? err.code : undefined;
    if (code === 'EBUSY' || code === 'EPERM' || code === 'EACCES') {
      Juke.logger.error(`File '${to}' is in use by another process.`);
      Juke.logger.error('Stop the currently running server and try again.');
      throw new Juke.ExitCode(1);
    }
    throw err;
  }
}

export const DME_NAME = 'paradise';

Juke.chdir('../..', import.meta.url);

const dependencies: Record<string, string> = await Bun.file(
  '_build_dependencies.sh',
)
  .text()
  .then(formatDeps)
  .catch((err) => {
    Juke.logger.error(
      'Failed to read _build_dependencies.sh, please ensure it exists and is formatted correctly.',
    );
    Juke.logger.error(err);
    throw new Juke.ExitCode(1);
  });

// Canonical path for the cutter exe at this moment
function getCutterPath() {
  const ver = dependencies.CUTTER_VERSION;
  const suffix = process.platform === 'win32' ? '.exe' : '';
  const file_ver = ver.split('.').join('-');

  return `tools/icon_cutter/cache/hypnagogic${file_ver}${suffix}`;
}

const cutter_path = getCutterPath();

const define_params_file = 'data/last_define_params.json';

/**
 * The CLI defines and the compiler of a DM build. The compiler is not a juke
 * input, so a BYOND upgrade with no code change would otherwise skip the build.
 */
async function buildParameters(
  defines: string[],
  namedDmVersion: string | null,
): Promise<string> {
  return JSON.stringify({ defines, dm: await getDmIdentity(namedDmVersion) });
}

// Have the build parameters changed since the last successful build?
async function buildParametersChanged(params: string): Promise<boolean> {
  const params_file = Bun.file(define_params_file);
  if (!(await params_file.exists())) {
    return true;
  }
  return (await params_file.text()) !== params;
}

/**
 * Records the parameters of a build whose outputs are in place. Called only after
 * a successful build: a failed compile keeps the old outputs, and a marker
 * written earlier would let the next run with the same parameters skip as up to date.
 */
async function saveBuildParameters(params: string): Promise<void> {
  await Bun.file(define_params_file).write(params);
}

export const DefineParameter = new Juke.Parameter({
  type: 'string[]',
  alias: 'D',
});

export const PortParameter = new Juke.Parameter({
  type: 'string',
  alias: 'p',
});

export const DmVersionParameter = new Juke.Parameter({
  type: 'string',
});

export const CiParameter = new Juke.Parameter({ type: 'boolean' });

export const ForceRecutParameter = new Juke.Parameter({
  type: 'boolean',
  name: 'force-recut',
});

export const SkipIconCutter = new Juke.Parameter({
  type: 'boolean',
  name: 'skip-icon-cutter',
});

export const WarningParameter = new Juke.Parameter({
  type: 'string[]',
  alias: 'W',
});

export const NoWarningParameter = new Juke.Parameter({
  type: 'string[]',
  alias: 'I',
});

export const CutterTarget = new Juke.Target({
  onlyWhen: () => {
    const files = Juke.glob(cutter_path);
    return files.length === 0;
  },
  executes: async () => {
    const repo = dependencies.CUTTER_REPO;
    const ver = dependencies.CUTTER_VERSION;
    const suffix = process.platform === 'win32' ? '.exe' : '';
    const download_from = `https://github.com/${repo}/releases/download/${ver}/hypnagogic${suffix}`;
    // We're delaying "comitting" to the final filename here in case downloading fails/is interrupted
    const temp_path = `${cutter_path}_temp`; // yes this means its file extension is .exe_temp I don't really care
    await downloadFile(download_from, temp_path);
    fs.copyFileSync(temp_path, cutter_path);
    fs.rmSync(temp_path);
    if (process.platform !== 'win32') {
      await Juke.exec('chmod', ['+x', cutter_path]);
    }
  },
});

export const IconCutterTarget = new Juke.Target({
  parameters: [ForceRecutParameter],
  dependsOn: () => [CutterTarget],
  inputs: () => {
    const standard_inputs = [
      `icons/**/*.png.toml`,
      `icons/**/*.dmi.toml`,
      `cutter_templates/**/*.toml`,
      cutter_path,
    ];
    // Alright we're gonna search out any existing toml files and convert
    // them to their matching .dmi or .png file
    const existing_configs = [
      ...Juke.glob(`icons/**/*.png.toml`),
      ...Juke.glob(`icons/**/*.dmi.toml`),
    ];
    return [
      ...standard_inputs,
      ...existing_configs.map((file) => file.replace('.toml', '')),
    ];
  },
  outputs: ({ get }) => {
    if (get(ForceRecutParameter)) return [];
    const folders = [
      ...Juke.glob(`icons/**/*.png.toml`),
      ...Juke.glob(`icons/**/*.dmi.toml`),
    ];
    return folders
      .map((file) => file.replace(`.png.toml`, '.dmi'))
      .map((file) => file.replace(`.dmi.toml`, '.png'));
  },
  executes: async () => {
    await Juke.exec(cutter_path, [
      '--dont-wait',
      '--templates',
      'cutter_templates',
      'icons',
    ]);
  },
});

export const DmMapsIncludeTarget = new Juke.Target({
  executes: async () => {
    const folders = [
      ...Juke.glob('_maps/map_files/**/*.dmm'),
      ...Juke.glob('_maps/minigames/**/*.dmm'),
      ...Juke.glob('_maps/templates/**/*.dmm'),
    ];
    const content = `${folders
      .map((file) => file.replace('_maps/', ''))
      .map((file) => `#include "${file}"`)
      .join('\n')}\n`;
    fs.writeFileSync('_maps/templates.dm', content);
  },
});

export const BehaviorTreeCompilerTarget = new Juke.Target({
  inputs: ['code/**/*.bt.json', 'code/__DEFINES/**/*.dm', 'tools/build_bt.py'],
  outputs: () => {
    return Juke.glob('code/**/*.bt.json').map((file) => {
      const rel = file.replace(/\.bt\.json$/, '');
      return `build/behavior_trees/${rel}.bt.compiled.json`;
    });
  },
  executes: async () => {
    const suffix = process.platform == 'win32' ? '.bat' : '';
    await Juke.exec(`tools/bootstrap/python${suffix}`, ['tools/build_bt.py']);
  },
});

export const DmTarget = new Juke.Target({
  parameters: [
    DefineParameter,
    DmVersionParameter,
    WarningParameter,
    NoWarningParameter,
    SkipIconCutter,
  ],
  dependsOn: ({ get }) => [
    get(DefineParameter).includes('ALL_MAPS') && DmMapsIncludeTarget,
    !get(SkipIconCutter) && IconCutterTarget,
  ],
  inputs: [
    '_maps/map_files/generic/**',
    'maps/**/*.dm',
    'code/**',
    'html/**',
    'icons/**',
    'interface/**',
    'sound/**',
    'tgui/public/tgui.html',
    `${DME_NAME}.dme`,
    NamedVersionFile,
  ],
  outputs: async ({ get }) => {
    let params: string;
    try {
      params = await buildParameters(
        get(DefineParameter),
        get(DmVersionParameter),
      );
    } catch {
      // An unknown --dm-version throws here; executes() reports it as a target failure.
      return [];
    }
    if (await buildParametersChanged(params)) {
      return [];
    }
    return [`${DME_NAME}.dmb`, `${DME_NAME}.rsc`];
  },
  executes: async ({ get }) => {
    // DreamDaemon looks for the .rsc under the .dmb's own base name, so the
    // pair is compiled under a temporary name and both files are renamed.
    const buildName = `${DME_NAME}.build`;
    const params = await buildParameters(
      get(DefineParameter),
      get(DmVersionParameter),
    );
    // Fail before a long compile, not after it, when a server holds the outputs.
    assertOutputNotLocked(`${DME_NAME}.dmb`);
    assertOutputNotLocked(`${DME_NAME}.rsc`);
    Juke.rm(`${buildName}.*`);
    fs.copyFileSync(`${DME_NAME}.dme`, `${buildName}.dme`);
    try {
      await DreamMaker(`${buildName}.dme`, {
        defines: ['CBT', ...get(DefineParameter)],
        warningsAsErrors: get(WarningParameter).includes('error'),
        ignoreWarningCodes: get(NoWarningParameter),
        namedDmVersion: get(DmVersionParameter),
      });
    } finally {
      Juke.rm(`${buildName}.dme`);
    }
    // Once an output changes, a failed rename or save must not leave the old marker looking current.
    Juke.rm(define_params_file);
    replaceBuildOutput(`${buildName}.rsc`, `${DME_NAME}.rsc`);
    replaceBuildOutput(`${buildName}.dmb`, `${DME_NAME}.dmb`);
    await saveBuildParameters(params);
  },
});

export const DmTestTarget = new Juke.Target({
  parameters: [
    DefineParameter,
    DmVersionParameter,
    WarningParameter,
    NoWarningParameter,
  ],
  dependsOn: ({ get }) => [
    get(DefineParameter).includes('ALL_MAPS') && DmMapsIncludeTarget,
    IconCutterTarget,
  ],
  executes: async ({ get }) => {
    fs.copyFileSync(`${DME_NAME}.dme`, `${DME_NAME}.test.dme`);
    await DreamMaker(`${DME_NAME}.test.dme`, {
      defines: ['CBT', 'CIBUILDING', ...get(DefineParameter)],
      warningsAsErrors: get(WarningParameter).includes('error'),
      ignoreWarningCodes: get(NoWarningParameter),
      namedDmVersion: get(DmVersionParameter),
    });
    Juke.rm('data/logs/ci', { recursive: true });
    const options = {
      dmbFile: `${DME_NAME}.test.dmb`,
      namedDmVersion: get(DmVersionParameter),
    };
    await DreamDaemon(
      options,
      '-close',
      '-trusted',
      '-verbose',
      '-params',
      'log-directory=ci',
    );
    Juke.rm('*.test.*');
    try {
      const cleanRun = fs.readFileSync('data/logs/ci/clean_run.lk', 'utf-8');
      console.log(cleanRun);
    } catch (err) {
      Juke.logger.error('Test run was not clean, exiting');
      throw new Juke.ExitCode(1);
    }
  },
});

export const AutowikiTarget = new Juke.Target({
  parameters: [
    DefineParameter,
    DmVersionParameter,
    WarningParameter,
    NoWarningParameter,
  ],
  dependsOn: ({ get }) => [
    get(DefineParameter).includes('ALL_TEMPLATES') && DmMapsIncludeTarget,
    IconCutterTarget,
  ],
  outputs: ['data/autowiki_edits.txt'],
  executes: async ({ get }) => {
    fs.copyFileSync(`${DME_NAME}.dme`, `${DME_NAME}.test.dme`);
    await DreamMaker(`${DME_NAME}.test.dme`, {
      defines: ['CBT', 'AUTOWIKI', ...get(DefineParameter)],
      warningsAsErrors: get(WarningParameter).includes('error'),
      ignoreWarningCodes: get(NoWarningParameter),
      namedDmVersion: get(DmVersionParameter),
    });
    Juke.rm('data/autowiki_edits.txt');
    Juke.rm('data/autowiki_files', { recursive: true });
    Juke.rm('data/logs/ci', { recursive: true });

    const options = {
      dmbFile: `${DME_NAME}.test.dmb`,
      namedDmVersion: get(DmVersionParameter),
    };
    await DreamDaemon(
      options,
      '-close',
      '-trusted',
      '-verbose',
      '-params',
      'log-directory=ci',
    );
    Juke.rm('*.test.*');
    if (!fs.existsSync('data/autowiki_edits.txt')) {
      Juke.logger.error('Autowiki did not generate an output, exiting');
      throw new Juke.ExitCode(1);
    }
  },
});

export const BunTarget = new Juke.Target({
  parameters: [CiParameter],
  inputs: ['tgui/**/package.json'],
  executes: () => {
    return bun('./tgui', 'install', '--frozen-lockfile', '--ignore-scripts');
  },
});

export const BiomeInstallTarget = new Juke.Target({
  dependsOn: [BunTarget],
  inputs: ['package.json', 'bun.lock'],
  executes: () => {
    return bun('.', 'install');
  },
});

export const TgFontTarget = new Juke.Target({
  dependsOn: [BunTarget],
  inputs: [
    'tgui/packages/tgfont/**/*.+(js|ts|svg)',
    'tgui/packages/tgfont/package.json',
    'tgui/bun.lock',
  ],
  outputs: [
    'tgui/packages/tgfont/dist/tgfont.css',
    'tgui/packages/tgfont/dist/tgfont.woff2',
  ],
  executes: () => bun('./tgui/packages/tgfont', 'tgfont:build'),
});

const TGUI_OUTPUT_FILES = [
  'tgui.bundle.css',
  'tgui.bundle.js',
  'tgui.bundle.js.map',
  'tgui-vendor.bundle.js',
  'tgui-vendor.bundle.js.map',
  'tgui-interfaces.bundle.js',
  'tgui-interfaces.bundle.js.map',
  'tgui-panel.bundle.css',
  'tgui-panel.bundle.js',
  'tgui-panel.bundle.js.map',
  'tgui-say.bundle.css',
  'tgui-say.bundle.js',
  'tgui-chat-dark.bundle.css',
  'tgui-chat-dark.bundle.js',
  'tgui-escape-menu.bundle.css',
  'tgui-escape-menu.bundle.js',
  'transparency_checkerboard.svg',
];

export const TguiTarget = new Juke.Target({
  dependsOn: [BunTarget, BiomeInstallTarget],
  inputs: [
    'tgui/rspack.config.ts',
    'tgui/bun.lock',
    'tgui/**/package.json',
    'tgui/packages/**/*.+(js|cjs|ts|tsx|jsx|scss)',
  ],
  outputs: TGUI_OUTPUT_FILES.map((name) => `tgui/public/${name}`),
  executes: async () => {
    // rspack overwrites bundles in place, and a server starting mid-build
    // would hash an empty file into the asset cache.
    const stagingDir = 'tgui/public/.build';
    Juke.rm(stagingDir, { recursive: true });
    await bun('./tgui', 'tgui:build', '--outputPath', 'public/.build');
    const stagedOutputs = new Set(fs.readdirSync(stagingDir));
    for (const name of TGUI_OUTPUT_FILES) {
      if (!stagedOutputs.has(name)) {
        Juke.logger.error(`Rspack did not emit expected TGUI output '${name}'.`);
        throw new Juke.ExitCode(1);
      }
    }
    for (const name of stagedOutputs) {
      replaceBuildOutput(`${stagingDir}/${name}`, `tgui/public/${name}`);
    }
    Juke.rm(stagingDir, { recursive: true });
  },
});

export const TguiTscTarget = new Juke.Target({
  dependsOn: [BunTarget],
  executes: () => bun('./tgui', 'tgui:tsc'),
});

export const TguiTestTarget = new Juke.Target({
  parameters: [CiParameter],
  dependsOn: [BunTarget],
  executes: () => bun('./tgui', 'tgui:test'),
});

export const BiomeCheckTarget = new Juke.Target({
  dependsOn: [BunTarget, BiomeInstallTarget],
  executes: () => bun('.', 'tgui:lint'),
});

export const TguiLintTarget = new Juke.Target({
  dependsOn: [BunTarget, BiomeCheckTarget, TguiTscTarget],
});

export const TguiDevTarget = new Juke.Target({
  dependsOn: [BunTarget],
  executes: ({ args }) => bun('./tgui', 'tgui:dev', ...args),
});

export const TguiAnalyzeTarget = new Juke.Target({
  dependsOn: [BunTarget],
  executes: () => bun('./tgui', 'tgui:analyze'),
});

export const TestTarget = new Juke.Target({
  dependsOn: [DmTestTarget, TguiTestTarget],
});

export const LintTarget = new Juke.Target({
  dependsOn: [TguiLintTarget],
});

export const BuildTarget = new Juke.Target({
  dependsOn: [TguiTarget, TgFontTarget, DmTarget],
});

export const ServerTarget = new Juke.Target({
  parameters: [DmVersionParameter, PortParameter],
  dependsOn: [BuildTarget],
  executes: async ({ get }) => {
    const port = get(PortParameter) || '1337';
    const options = {
      dmbFile: `${DME_NAME}.dmb`,
      namedDmVersion: get(DmVersionParameter),
    };
    await DreamDaemon(options, port, '-trusted');
  },
});

export const AllTarget = new Juke.Target({
  dependsOn: [TestTarget, LintTarget, BuildTarget],
});

export const TguiCleanTarget = new Juke.Target({
  executes: async () => {
    Juke.rm('node_modules', { recursive: true });
    Juke.rm('tgui/public/.tmp', { recursive: true });
    Juke.rm('tgui/public/.build', { recursive: true });
    Juke.rm('tgui/public/*.map');
    Juke.rm('tgui/public/*.{chunk,bundle,hot-update}.*');
    Juke.rm('tgui/packages/tgfont/dist', { recursive: true });
    Juke.rm('tgui/node_modules', { recursive: true });
    Juke.rm('tgui/packages/*/node_modules', { recursive: true });
  },
});

export const CleanTarget = new Juke.Target({
  dependsOn: [TguiCleanTarget],
  executes: async () => {
    Juke.rm('*.{dmb,rsc}');
    Juke.rm('_maps/templates.dm');
  },
});

/**
 * Removes more junk at the expense of much slower initial builds.
 */
export const CleanAllTarget = new Juke.Target({
  dependsOn: [CleanTarget],
  executes: async () => {
    Juke.logger.info('Cleaning up data/logs');
    Juke.rm('data/logs', { recursive: true });
  },
});

export const TgsTarget = new Juke.Target({
  dependsOn: [TguiTarget, TgFontTarget],
  executes: async () => {
    Juke.logger.info('Prepending TGS define');
    prependDefines('TGS');
  },
});

// Bun exits with this code when a target never settles and nothing else is left to run.
process.exitCode = 1;

Juke.setup({ file: import.meta.url }).then((code) => {
  // We're using the currently available quirk in Juke Build, which
  // prevents it from exiting on Windows, to wait on errors.
  if (code !== 0 && process.argv.includes('--wait-on-error')) {
    Juke.logger.error('Please inspect the error and close the window.');
    return;
  }

  if (TGS_MODE) {
    // workaround for ESBuild process lingering
    // Once https://github.com/privatenumber/esbuild-loader/pull/354 is merged and updated to, this can be removed
    setTimeout(() => process.exit(code), 10000);
  } else {
    process.exit(code);
  }
});

export default TGS_MODE ? TgsTarget : BuildTarget;
