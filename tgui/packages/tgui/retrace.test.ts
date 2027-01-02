import { afterEach, beforeEach, describe, expect, it } from 'bun:test';
import { retraceStack } from './retrace';

const bundleUrl = 'https://assets.test/tgui.bundle.js';
const mapUrl = 'https://assets.test/tgui.bundle.js.map';
const originalFetchDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'fetch',
);
const originalByondDescriptor = Object.getOwnPropertyDescriptor(
  globalThis,
  'Byond',
);
let fetchAttempts: number;

describe('retraceStack', () => {
  beforeEach(() => {
    fetchAttempts = 0;
    Object.defineProperty(globalThis, 'Byond', {
      configurable: true,
      value: { sourceMaps: { [bundleUrl]: mapUrl } },
    });
    Object.defineProperty(globalThis, 'fetch', {
      configurable: true,
      value: async () => {
        fetchAttempts++;
        if (fetchAttempts === 1) {
          throw new Error('Temporary network failure');
        }
        return new Response(
          JSON.stringify({
            version: 3,
            sources: ['webpack:///packages/tgui/Example.tsx'],
            names: [],
            mappings: 'AAAA,KAAU',
          }),
        );
      },
    });
  });

  afterEach(() => {
    if (originalFetchDescriptor) {
      Object.defineProperty(globalThis, 'fetch', originalFetchDescriptor);
    } else {
      Reflect.deleteProperty(globalThis, 'fetch');
    }
    if (originalByondDescriptor) {
      Object.defineProperty(globalThis, 'Byond', originalByondDescriptor);
    } else {
      Reflect.deleteProperty(globalThis, 'Byond');
    }
  });

  it('retries failed map loads and caches a successful retry', async () => {
    const stack = `Error: test\n    at first (${bundleUrl}:1:5)\n    at second (${bundleUrl}:1:6)`;
    const retraced = `Error: test\n    at first (packages/tgui/Example.tsx:1:1)\n    at second (packages/tgui/Example.tsx:1:11)`;

    expect(await retraceStack(stack)).toBe(stack);
    expect(await retraceStack(stack)).toBe(retraced);
    expect(await retraceStack(stack)).toBe(retraced);
    expect(fetchAttempts).toBe(2);
  });
});
