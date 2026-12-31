import { originalPositionFor, TraceMap } from '@jridgewell/trace-mapping';
import { escapeRegExp } from 'es-toolkit';

const traceMaps: Record<string, Promise<TraceMap | undefined>> = {};

async function loadTraceMap(mapUrl: string): Promise<TraceMap | undefined> {
  let traceMapPromise = traceMaps[mapUrl];
  if (!traceMapPromise) {
    traceMapPromise = fetch(mapUrl)
      .then((response) => (response.ok ? response.json() : undefined))
      .then((json) => (json ? new TraceMap(json) : undefined))
      .catch(() => undefined);
    traceMaps[mapUrl] = traceMapPromise;
  }
  const traceMap = await traceMapPromise;
  if (!traceMap && traceMaps[mapUrl] === traceMapPromise) {
    delete traceMaps[mapUrl];
  }
  return traceMap;
}

function compactSourcePath(source: string): string {
  return source.replace(/^webpack:\/\/\/?/, '').replace(/.*node_modules\//, '');
}

export async function retraceStack(stack: string): Promise<string> {
  const sourceMaps = Byond.sourceMaps;
  if (!sourceMaps) {
    return stack;
  }
  let retraced = stack;
  for (const [bundleUrl, mapUrl] of Object.entries(sourceMaps)) {
    if (!stack.includes(bundleUrl)) {
      continue;
    }
    const traceMap = await loadTraceMap(mapUrl);
    if (!traceMap) {
      continue;
    }
    const location = new RegExp(
      `${escapeRegExp(bundleUrl)}:(\\d+):(\\d+)`,
      'g',
    );
    retraced = retraced.replace(location, (match, line, column) => {
      // stack columns count from 1, source map columns from 0
      const original = originalPositionFor(traceMap, {
        line: Number(line),
        column: Number(column) - 1,
      });
      if (!original.source) {
        return match;
      }
      return `${compactSourcePath(original.source)}:${original.line}:${original.column + 1}`;
    });
  }
  return retraced;
}
